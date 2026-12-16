-- Encargos finitos, con preferencia para las reservas y las órdenes del jugador.
--@ module=true
local model=reqscript('internal/comuna/quinquenio')
local native=reqscript('internal/comuna/economia_df')
local catalog={
    campo={shops={'Kitchen'}},bebidas={shops={'Still'}},
    minas={shops={'Kiln','MagmaKiln'},job='CollectClay'},
    metal={shops={'MagmaSmelter','Smelter'},job='SmeltOre'},
    industria={shops={'Carpenters'},job='MakeBarrel',resource='wood'},
    vivienda={shops={'Carpenters'},job='ConstructBed',resource='wood'},
    sanidad={shops={'Carpenters'},job='ConstructSplint',resource='wood'},
    milicia={shops={'Leatherworks'},job='MakeQuiver',resource='leather'},
}
local function workplaces()
    local result={}
    for _,group in ipairs({'ACTIVITY_ZONE','WORKSHOP_ANY','FURNACE_ANY'}) do
      for _,b in ipairs(df.global.world.buildings.other[group]) do
        local t=b:getType()
        if t==df.building_type.Civzone then
            if b.type==df.civzone_type.ClayCollection and b.spec_sub_flag.active then result.clay=true end
        elseif (t==df.building_type.Workshop or t==df.building_type.Furnace)
            and b:getBuildStage()==b:getMaxBuildStage() then
            local enum=t==df.building_type.Workshop and df.workshop_type or df.furnace_type
            local key=enum[b:getSubtype()]
            if key and not result[key] then result[key]=b.id end
        end
      end
    end
    return result
end
local function inProgress(reactions)
    local busy={}
    for _,o in ipairs(df.global.world.manager_orders.all) do
        local disabled=false
        for _,c in ipairs(o.item_conditions) do
            if c.compare_type==df.logic_condition_type.LessThan and c.compare_val<=0 then disabled=true end
        end
        local k=native.sector(o,reactions)
        if k and not disabled then busy[k]=true end
    end
    for _,job in require('utils').listpairs(df.global.world.jobs.list) do
        local k=native.sector(job,reactions)
        if k then busy[k]=true end
    end
    return busy
end
function spec(key,stock,shops,reactions)
    local c=catalog[key]
    local id,kind
    for _,name in ipairs(c.shops) do
        if shops[name] then id,kind=shops[name],name; break end
    end
    if not id then return nil,'Falta un taller apto terminado' end
    if key=='minas' and not shops.clay then return nil,'Falta una zona de arcilla activa' end
    if key=='metal' and not stock.oreToken then return nil,'Falta mena disponible' end
    if key=='metal' and kind=='Smelter' and stock.fuel==0 then return nil,'Falta combustible' end
    if c.resource and stock[c.resource]==0 then return nil,c.resource=='wood' and 'Falta madera' or 'Falta cuero' end
    if key=='bebidas' then
        if stock.containers==0 then return nil,'Falta un recipiente vacío' end
        if stock.brewable==0 then return nil,'Faltan plantas aptas para destilar' end
        if not reactions.BREW_DRINK_FROM_PLANT then return nil,'Receta no disponible' end
    end
    if key=='campo' or key=='bebidas' then return reqscript('comuna-reservas').planBatch(id,key) end
    local order={id=0,workshop_id=id,job=c.job,amount_total=1,frequency='OneTime'}
    if c.resource then
        order.material_category={c.resource}
        order.item_conditions={{condition='AtLeast',value=1,item_type=c.resource=='wood' and 'WOOD' or 'SKIN_TANNED'}}
    elseif key=='metal' then
        order.material=stock.oreToken
        order.item_conditions={{condition='AtLeast',value=1,item_type='BOULDER',material=stock.oreToken}}
    end
    return order
end
-- A igualdad de prioridad, atiende primero el sector más rezagado.
function dispatch(plan,log,day,stock,reactions,managed,laws,tech,delayed,defense)
    tech=tech or {}
    laws=laws or {}
    local emergency=laws.reparto and (stock.foodLow or stock.drinkLow)
    local y=model.year(plan,day)
    local waiting,status={},{}
    for _,s in ipairs(model.sectors) do
        local g=plan.goals[s.key]
        if not s.manual and g.auto and g.target>0 then
            local n=model.total(log,s.key,y)
            local target=model.milestone(g.target,y)
            local priority=defense and reqscript('internal/comuna/intendencia').plan(s.key,defense,day) or 0
            local relief=tech.raciones and ((s.key=='campo' and stock.food<stock.pop)
                or (s.key=='bebidas' and stock.drink<stock.pop))
            if s.key=='milicia' and laws.servicio then status[s.key]='Servicio voluntario · encargos manuales'
            elseif emergency and s.key~='campo' and s.key~='bebidas' and s.key~='sanidad' then
                status[s.key]='Turno aplazado por escasez de alimentos o bebidas'
            elseif priority<0 and n<target then status[s.key]='Turno civil aplazado por movilización económica'
            elseif delayed and s.key~='campo' and s.key~='bebidas' and s.key~='sanidad' and n<target then
                status[s.key]='Turno aplazado por sobrecarga administrativa'
            elseif n<target or relief then
                table.insert(waiting,{key=s.key,priority=relief and 7 or math.max(g.priority,priority),rate=model.percent(n,target),relief=relief})
            else status[s.key]='Hito anual cubierto' end
        end
    end
    if #waiting==0 then return status end
    table.sort(waiting,function(a,b)
        if tech.ritmo and a.priority<4 and b.priority<4 and a.rate~=b.rate then return a.rate<b.rate end
        if a.priority~=b.priority then return a.priority>b.priority end
        if a.rate~=b.rate then return a.rate<b.rate end
        return a.key<b.key
    end)
    local balance={}
    for k,v in pairs(stock) do balance[k]=v end
    stock=balance
    local shops,busy=workplaces(),inProgress(reactions)
    local assigned={}
    local remainingDays=336-(day-plan.start)%336
    for _,w in ipairs(waiting) do
        local k=w.key
        if k=='metal' and managed then status[k]='El reparto de mineral corresponde a los fundidores y al consejo'
        elseif busy[k] then status[k]='Ya hay una orden, reserva o trabajo del sector'
        else
            local order,reason=spec(k,stock,shops,reactions)
            if not order then status[k]=reason
            elseif assigned[order.workshop_id] then status[k]='Otro sector tiene el turno en este taller'
            else
                local deficit=model.milestone(plan.goals[k].target,y)-model.total(log,k,y)
                order.amount_total=w.relief and 1 or math.min(32767,(deficit+remainingDays-1)//remainingDays)
                local resource=catalog[k].resource
                if resource then order.amount_total=math.min(order.amount_total,stock[resource]) end
                -- En DF una cantidad cero significa repetir indefinidamente.
                if order.amount_total<1 then
                    status[k]='No hay material libre para otra tanda'
                    goto siguiente
                end
                local ok,err=pcall(reqscript('workorder').create_orders,{order},true)
                if ok and resource then stock[resource]=stock[resource]-order.amount_total end
                status[k]=ok and (order.amount_total==1 and 'Tanda encargada' or ('%d tandas encargadas'):format(order.amount_total))
                    or 'El gestor rechazó la orden'
                if not ok then dfhack.printerr(err) end
                assigned[order.workshop_id]=ok
            end
        end
        ::siguiente::
    end
    return status
end
