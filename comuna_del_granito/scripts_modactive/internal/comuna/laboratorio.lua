--@ module=true
local science=reqscript('internal/comuna/ciencia')
local economy=reqscript('internal/comuna/economia_df')
local eventful=require('plugins.eventful')
local key='comuna_del_granito/academia'
local function clock() return df.global.cur_year*403200+df.global.cur_year_tick end
local function finished(b) return b:getBuildStage()==b:getMaxBuildStage() end

function suitable(state,z)
    return z and df.building_civzonest:is_instance(z) and z.type==df.civzone_type.MeetingHall
        and z.location_id<0 and not (state.justice and reqscript('internal/comuna/tribunal').reserved(state,z.id)) and z.spec_sub_flag.active
        and not (state.foreign and state.foreign.hall and state.foreign.hall.id==z.id)
        and not (state.archiveHall and state.archiveHall.id==z.id)
        and not (state.memoria and state.memoria.halls[tostring(z.id)])
        and not (state.unions and state.unions.hall and state.unions.hall.id==z.id)
end
function facilities(state)
    local d=state.science
    local z=d.hall and df.building.find(d.hall.id)
    if not suitable(state,z) then return 0 end
    local tables=0
    for _,b in ipairs(z.contained_buildings) do
        if b:getType()==df.building_type.Table and finished(b) then tables=tables+1 end
    end
    return tables
end
function setHall(state,z)
    if z and not suitable(state,z) then return false end
    local d=state.science
    if d.hall then
        local b=df.building.find(d.hall.id)
        if b and b.name=='Academia de Ciencias' then b.name=dfhack.utf2df(d.hall.old) end
        d.hall=nil
    end
    d.present,d.day={},nil
    if z then
        d.hall={id=z.id,old=dfhack.df2utf(z.name)}
        z.name='Academia de Ciencias'
    end
    return true
end
local function member(u,state)
    if not u or not dfhack.units.isAlive(u) or not dfhack.units.isActive(u) or not dfhack.units.isAdult(u)
        or not dfhack.units.isCitizen(u,true) or not u.status.current_soul then return end
    local function skill(name) return dfhack.units.getNominalSkill(u,df.job_skill[name]) end
    local person={id=u.id,hf=u.hist_figure_id,skills={},name=dfhack.df2utf(
        dfhack.translation.translateName(dfhack.units.getVisibleName(u))),
        logic=skill('LOGIC'),stressed=dfhack.units.getStressCategory(u)<=1}
    for _,b in ipairs(science.branches) do person.skills[b.skill]=skill(b.skill) end
    if state.welfare and state.welfare.leave[tostring(u.id)] then person.reason='De permiso'
    elseif df.profession.attrs[u.profession].military then person.reason='De servicio'
    elseif u.counters2.hunger_timer>75000 or u.counters2.thirst_timer>50000 then person.reason='Hambre o sed graves'
    elseif u.job.current_job then person.reason='Con otra tarea'
    elseif u.counters.unconscious>0 then person.reason='Inconsciente' end
    return person
end
function roster(state)
    local result={}
    for _,u in ipairs(dfhack.units.getCitizens(true,true)) do
        local m=member(u,state)
        if m then result[#result+1]=m end
    end
    table.sort(result,function(a,b) return a.name<b.name end)
    return result
end
local function available(state,now)
    local ready={}
    for id in pairs(state.science.team) do
        local m=member(df.unit.find(tonumber(id)),state)
        if m and not m.reason then ready[#ready+1]=m end
    end
    table.sort(ready,function(a,b) return a.id<b.id end)
    -- Rotación de los puestos para que todos puedan contribuir.
    local shift=now//100%math.max(1,#ready)
    local list={}
    for i=1,#ready do list[i]=ready[1+(i-1+shift)%#ready] end
    return list
end
local function inventory(stock)
    -- Reservar prototipos en un saldo privado, sin descontar dos veces del plan.
    local balance={}
    for k,v in pairs(stock or economy.stocks()) do balance[k]=v end
    local s={stock=balance,busy={},shops={},products={}}
    for _,group in ipairs({'WORKSHOP_ANY','FURNACE_ANY'}) do
      for _,b in ipairs(df.global.world.buildings.other[group]) do
        local kind=b:getType()
        if (kind==df.building_type.Workshop or kind==df.building_type.Furnace) and finished(b) then
            local e=kind==df.building_type.Workshop and df.workshop_type or df.furnace_type
            local k=e[b:getSubtype()]
            if k and #b.jobs==0 then s.shops[k]=b.id end
        end
      end
    end
    local function mark(job)
        local k=df.job_type[job.job_type]
        if k then s.busy[k]=true end
    end
    for _,o in ipairs(df.global.world.manager_orders.all) do mark(o) end
    for _,job in require('utils').listpairs(df.global.world.jobs.list) do mark(job) end
    return s
end
local workshop={Carpenters='carpintería',Masons='cantería',WoodFurnace='horno de leña',Mechanics='mecánica'}
local function order(s,k,n)
    local r=science.recipes[k]
    local res=r[5] or 'wood'
    if s.busy[r[1]] then return 'Ya hay un encargo equivalente' end
    local id=s.shops[r[3]]
    if not id then return 'Falta taller libre de '..workshop[r[3]] end
    n=math.min(s.stock[res],n)
    if n<1 then return res=='wood' and 'Falta madera' or 'Falta piedra libre' end
    local spec={id=0,job=r[1],workshop_id=id,amount_total=n,frequency='OneTime'}
    if res=='wood' and k~='carbon' then spec.material_category={'wood'} end
    if res=='stone' then spec.material='INORGANIC' end
    local ok,err=pcall(reqscript('workorder').create_orders,{spec},true)
    if not ok then dfhack.printerr(err);return 'Orden rechazada por el gestor' end
    s.busy[r[1]]=true
    s.stock[res]=s.stock[res]-n
    return 'Tandas encargadas: '..n,spec.job
end
function assemble(state,key)
    local kit=science.kits[key]
    if not kit or not state.science.done[key] then return 'Falta el descubrimiento.' end
    local s=inventory()
    if not s.shops.Carpenters then return 'Falta una carpintería libre.' end
    if s.stock.wood<#kit.items then return 'Falta madera para el conjunto completo.' end
    local specs={}
    for i,k in ipairs(kit.items) do
        local r=science.recipes[k]
        if s.busy[r[1]] then return 'Ya se está produciendo una pieza del conjunto.' end
        specs[i]={id=i,job=r[1],workshop_id=s.shops.Carpenters,amount_total=1,
            frequency='OneTime',material_category={'wood'}}
    end
    local ok,err=pcall(reqscript('workorder').create_orders,specs,true)
    if not ok then dfhack.printerr(err);return 'Revisa las órdenes del gestor.' end
    return 'Conjunto encargado · '..kit.name
end
function prototype(state,p,save)
    local w=state.science.work[p.key]
    if not w or w.priority==0 or w.samples>=p.count then return 'Sin muestras pendientes' end
    if facilities(state)==0 then return 'Hace falta una sede con mesa.' end
    -- DF puede reutilizar un único trabajo para toda una orden. Encadenar
    -- muestras unitarias garantiza una finalización observable por prototipo.
    local id=df.global.world.manager_orders.manager_order_next_id
    local message,submitted=order(inventory(),p.prototype,1)
    if submitted then
        w.order=id
        w.follow,w.notice=nil,nil
        if save then save() end
        if p.count-w.samples>1 then return 'Muestras en serie. Cada tanda se valida por separado.' end
    end
    return message
end
local function count(s,k)
    if k=='barril' then return s.stock.containers end
    if k=='carbon' then return s.stock.fuel end
    local typ=science.recipes[k][2]
    if not s.products[typ] then
        local n=0
        for _,item in ipairs(df.global.world.items.other[typ]) do
            if item:getType()==df.item_type[typ] and economy.accessible(item) then n=n+item:getStackSize() end
        end
        s.products[typ]=n
    end
    return s.products[typ]
end
function replenish(state,day,stock)
    local d=state.science
    if not next(d.reserves) then return end
    local s=inventory(stock)
    for _,b in ipairs(science.branches) do
        for _,key in ipairs(b.nodes) do
            local k=science.projects[key].reserve
            if k and d.done[key] and d.reserves[key] then
                local have,goal=count(s,k),d.reserves[key]
                local reason=have>=goal and 'Cubierta' or order(s,k,math.min(3,goal-have))
                d.messages[key]=('%d/%d · %s'):format(have,goal,reason)
            end
        end
    end
end
function attach(state,dayNumber,save,announce,discovered)
    local d=state.science and state.science.version==1 and state.science or science.new()
    d.present={} -- Tras cargar hay que observar un intervalo completo de trabajo.
    state.science=d
    local c={}
    function c.close() eventful.onJobCompleted[key]=nil end
    eventful.enableEvent(eventful.eventType.JOB_COMPLETED,0)
    eventful.onJobCompleted[key]=function(job)
        if not next(d.work) or (job.completion_timer or 0)>0 or not d.hall then return end
        local jobName=df.job_type[job.job_type]
        local owner
        for k,w in pairs(d.work) do
            if w.order and w.order==job.order_id then owner=k;w.order=nil;break end
        end
        for k,w in pairs(d.work) do
            if w.priority>0 and science.recipes[science.projects[k].prototype][1]==jobName then
                if facilities(state)>0 then
                    local result=science.specimen(d,jobName,clock(),job.id,owner)
                    if result and result==owner and d.work[owner].samples<science.projects[owner].count then
                        d.work[owner].follow=true
                    end
                    if result or owner then save() end
                end
                return
            end
        end
    end
    function c.tick()
        if not next(d.work) or not d.hall or #science.queue(d)==0 then return end
        local now=clock()
        local tables=facilities(state)
        if tables==0 then return end
        for k,w in pairs(d.work) do
            if w.follow then
                w.follow=nil
                if w.priority>0 and w.samples<science.projects[k].count then
                    w.notice=prototype(state,science.projects[k])
                end
                save()
            end
        end
        if science.step(d,now,tables,available(state,now),dayNumber(),function(p,record)
            discovered(p,record)
            announce('Descubrimiento · '..p.name..' · '..record.authors[1].name)
        end) then save() end
    end
    function c.daily(roll,observed)
        local day=dayNumber()
        if d.day==day then return end
        d.day=day
        if not d.hall and not next(d.work) and not next(d.reserves) then return end
        local stock=observed or economy.stocks()
        d.agenda=science.agenda(state,roll,stock.foodLow or stock.drinkLow)
        if next(d.reserves) then replenish(state,day,stock) end
        save()
    end
    function c.open(back)
        reqscript('internal/comuna/academia').open(state,save,back)
    end
    return c
end
