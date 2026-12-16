--@ module=true
-- Lotes propios de la comuna. Cada orden produce un objeto nativo de DF.
lots={
    {key='uniforme',name='Capote de brigada',icon='capote',tech='intendencia',job='MakeArmor',shop='Clothiers',
        sub='ITEM_ARMOR_COAT',material='cloth',item='CLOTH',cost='Una pieza de tela vegetal',effect='Vestir el capote suma 3 de preparación.'},
    {key='proteccion',name='Coraza de la comuna',icon='coraza',tech='series',job='MakeArmor',shop='Leatherworks',
        sub='ITEM_ARMOR_LEATHER',material='leather',item='SKIN_TANNED',cost='Una piel curtida',effect='Protección nativa de cuero. La armadura equipada suma 8 de preparación.'},
    {key='mochila',name='Equipo de marcha',icon='mochila',tech='intendencia',job='MakeBackpack',shop='Leatherworks',
        material='leather',item='SKIN_TANNED',cost='Una piel curtida',effect='Mochila nativa para víveres. Llevarla suma 4 de preparación.'},
    {key='sanidad',name='Reserva de férulas',icon='bienestar',tech='socorro',job='ConstructSplint',shop='Carpenters',
        material='wood',item='WOOD',cost='Una unidad de madera',effect='Material de inmovilización para el hospital de DF.'},
}
local replacement={Cama='ConstructBed',Puerta='ConstructDoor',Mesa='ConstructTable',Asiento='ConstructThrone',Cofre='ConstructChest'}
function restore(b)
    if not replacement[b.name] then return end
    return {name=b.name,job=replacement[b.name],material='wood',shop='Carpenters',item='WOOD',key='reposicion'}
end
function reserves(d)
    if not d or not (d.economy or d.general or next(d.native)) then return {} end
    local n=d.deployed or 0
    local emergency=d.economy and math.max(1,(d.stock.pop or 0)//2) or 0
    return {food=n+emergency,drink=n+emergency,leather=(n+3)//4,metal=emergency//3,
        cloth=(n+2)//3+emergency//4,thread=(n+3)//4+emergency//5,wood=emergency//4}
end
function plan(k,d,day)
    if d and d.economy then
        if k=='sanidad' then return 6 end
        if k=='metal' or k=='milicia' then return 5 end
        if k=='industria' and day%2==1 then return -1 end
    end
    if d and d.lastSiege and day-d.lastSiege<28 and #d.damage>0 and k=='vivienda' then return 5 end
    return 0
end
function spec(s,lot,stock,busy,shop,fiber)
    if not lot then return nil,'Reposición manual en el mapa.' end
    if lot.tech and not s.science.done[lot.tech] then return nil,'Falta la investigación indicada.' end
    if not shop then return nil,'Falta un taller terminado.' end
    if busy then return nil,'Ya existe una orden o un trabajo de este tipo.' end
    if (stock[lot.material] or 0)<1 or lot.material=='cloth' and not fiber then return nil,'Falta material libre.' end
    local condition={condition='AtLeast',value=1,item_type=lot.item}
    if lot.material=='cloth' then condition.flags={'plant'} end
    return {id=0,job=lot.job,workshop_id=shop,frequency='OneTime',amount_total=1,
        material_category={lot.material},item_conditions={condition},item_type=lot.sub and 'ARMOR',item_subtype=lot.sub}
end
function order(e,lot)
    local shop
    for _,b in ipairs(df.global.world.buildings.other.WORKSHOP_ANY) do
        if b:getType()==df.building_type.Workshop and df.workshop_type[b:getSubtype()]==lot.shop
            and b:getBuildStage()==b:getMaxBuildStage() then shop=b.id;break end
    end
    local id=df.job_type[lot.job]
    if not id then return 'Trabajo no disponible en esta versión.' end
    if not shop then return "Falta un taller terminado." end
    for _,o in ipairs(df.global.world.manager_orders.all) do
        if o.job_type==id then return 'Ya existe una orden o un trabajo de este tipo.' end
    end
    for _,j in require('utils').listpairs(df.global.world.jobs.list) do
        if j.job_type==id then return 'Ya existe una orden o un trabajo de este tipo.' end
    end
    -- El parte del día ya contiene el inventario. La orden manual requiere lectura actual.
    local stock=e.currentStock or reqscript('internal/comuna/economia_df').stocks()
    local fiber=lot.material~='cloth' or reqscript('internal/comuna/textiles_df').stock().fabric.cloth>0
    local o,msg=spec(e.s,lot,stock,false,shop,fiber)
    if not o then return msg end
    local ok=pcall(reqscript('workorder').create_orders,{o},true)
    if not ok then return 'El gestor rechazó la orden.' end
    for _,entry in ipairs(df.global.world.manager_orders.all) do
        if entry.job_type==id and entry.workshop_id==shop then
            e.log('servicio','Encargo de Intendencia · '..lot.name,'Una unidad. Orden de trabajo '..entry.id..'.')
            return 'Orden registrada · '..entry.id,true
        end
    end
    return 'No se confirmó la orden en el gestor.'
end

-- El puesto coordina talleres nativos. No hay un almacén ficticio.
function duty(e)
    local d=e.d
    local staff=d.staff or {}
    local first
    local allowed=e.s.science.done.relevo and 2 or 1
    if not e.post then return nil,'Construye un puesto de socorro.' end
    for i=1,allowed do
        local k=staff[i]
        local person=k and e.operators[tostring(k)]
        if person and person.free then
            if not first or i==1+e.day%allowed then first=person end
        end
    end
    if not first then return nil,'Falta un responsable disponible.' end
    return first
end
function targets(e)
    local stock=e.stock
    local n=math.min(12,math.max(1,(stock.pop+39)//40,e.civil.wounded))
    local m=math.min(10,((e.d.deployed or 0)+3)//4)
    return n,m
end
function coordinate(e,submit)
    local d=e.d
    if not d.automatic then return 'Reposición desactivada.' end
    if not e.s.science.done.socorro then return 'Investiga Puestos de socorro.' end
    local operator,reason=duty(e)
    if not operator then return reason end
    if d.lastSupply==e.day then return d.supplyStatus end
    local n,m=targets(e)
    local lot
    if (e.stock.splints or 0)<n then
        if e.stock.wood<=5 then return 'Se conservan cinco troncos para la población.' end
        lot=lots[4]
    elseif e.s.science.done.relevo and (e.stock.packs or 0)<m then
        if e.stock.leather<=2 then return 'Se conservan dos pieles para la población.' end
        lot=lots[3]
    else return 'Reservas cubiertas.' end
    local msg,ok=submit(e,lot)
    if ok then
        d.lastSupply=e.day
        d.supplyStatus=operator.name..' · '..msg
        return d.supplyStatus
    end
    return msg
end
