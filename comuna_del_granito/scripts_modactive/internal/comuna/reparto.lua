--@ module=true
-- Un solo inventario para todas las colas. Se reservan primero las órdenes
-- existentes y después una tanda por horno, rotando el primer turno.
function config()
    return {enabled=false,all=true,selected={},reserve={},metals={},completed=0}
end

function prefer(cfg,ore)
    for metal in pairs(ore.metals) do if cfg.metals[metal] then return true end end
    return false
end

function arrange(ores,cfg)
    local list={}
    for _,o in pairs(ores) do list[#list+1]=o end
    table.sort(list,function(a,b)
        local x,y=prefer(cfg,a),prefer(cfg,b)
        if x~=y then return x end
        return a.id<b.id
    end)
    return list
end

function choose(f,ores,pool)
    local cfg=f.cfg
    if not cfg.enabled then return nil,'Desactivada' end
    if f.waiting then return nil,'Pendiente de validación por la secretaría' end
    if f.busy then return nil,'Hay trabajos u órdenes pendientes' end
    if pool.strike then return nil,'Huelga de metalúrgicos' end
    if pool.manual then return nil,'Una orden manual reserva mineral sin especificar' end
    if f.magma and not f.hot then return nil,'Magma insuficiente bajo el horno' end
    local why='Sin mineral libre de los tipos elegidos'
    for _,o in ipairs(arrange(ores,cfg)) do
        local n=pool.stock[o.id] or 0
        if n>0 and (cfg.all or cfg.selected[o.id]) then
            local recipe=o[f.kind]
            if not recipe then why='Sin reacción compatible con el horno'
            elseif n-recipe.amount<(pool.floor[o.id] or 0) then why='Reserva mínima o lote incompleto'
            elseif (f.access[o.id] or 0)<recipe.amount then why='Mineral sin acceso o fuera de los almacenes enlazados'
            elseif recipe.fuel and (pool.fuel<1 or f.coal<1) then why='Falta combustible accesible'
            else return {ore=o,recipe=recipe,minimum=pool.floor[o.id] or 0} end
        end
    end
    return nil,why
end

-- Un mismo montón puede abastecer a varios hornos enlazados. Descontar la
-- unidad física en todos ellos evita asignarla dos veces en el mismo turno.
local function claim(pool,list,f,key,n)
    if not pool.lots or not pool.lots[key] then return end
    for _,lot in ipairs(pool.lots[key]) do
        if lot.n>0 and lot.linked[f.id] then
            local take=math.min(n,lot.n)
            lot.n,n=lot.n-take,n-take
            for _,other in ipairs(list) do
                if lot.linked[other.id] then
                    if key=='::fuel' then other.coal=other.coal-take
                    else other.access[key]=other.access[key]-take end
                end
            end
            if n==0 then return end
        end
    end
end

function dispatch(furnaces,ores,pool,turn,submit)
    pool.floor={}
    local list={}
    for _,f in ipairs(furnaces) do
        local c=f.cfg
        if c.enabled then
            list[#list+1]=f
            for id,n in pairs(c.reserve) do pool.floor[id]=math.max(n,pool.floor[id] or 0) end
        else f.status='Desactivada' end
    end
    table.sort(list,function(a,b) return a.id<b.id end)
    for n=1,#list do
        local f=list[(turn+n-1)%#list+1]
        local choice,reason=choose(f,ores,pool)
        if choice and submit(f,choice) then
            local id=choice.ore.id
            pool.stock[id]=pool.stock[id]-choice.recipe.amount
            claim(pool,list,f,id,choice.recipe.amount)
            if choice.recipe.fuel then
                pool.fuel=pool.fuel-1
                claim(pool,list,f,'::fuel',1)
            end
            f.status='Encargado · '..choice.ore.label
        else f.status=reason or 'El gestor rechazó la orden' end
    end
end

function order(f,c)
    local r=c.recipe
    local mat='INORGANIC:'..c.ore.id
    local spec={id=0,workshop_id=f.id,job=r.code and 'CustomReaction' or 'SmeltOre',
        amount_total=1,frequency='OneTime',reaction=r.code,
        item_conditions={{condition='AtLeast',value=c.minimum+r.amount,item_type='BOULDER',material=mat}}}
    if not r.code then spec.material=mat end
    return spec
end
