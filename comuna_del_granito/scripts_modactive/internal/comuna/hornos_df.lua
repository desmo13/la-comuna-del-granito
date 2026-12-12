--@ module=true
-- Catálogo de mundo e inventario limitado a rocas y barras.
local native=reqscript('internal/comuna/economia_df')
local spanish={HEMATITE='Hematita',LIMONITE='Limonita',GARNIERITE='Garnierita',NATIVE_GOLD='Oro nativo',
    NATIVE_SILVER='Plata nativa',NATIVE_COPPER='Cobre nativo',MALACHITE='Malaquita',GALENA='Galena',
    SPHALERITE='Esfalerita',CASSITERITE='Casiterita',NATIVE_PLATINUM='Platino nativo',TETRAHEDRITE='Tetraedrita',
    HORN_SILVER='Clorargirita',BISMUTHINITE='Bismutinita',MAGNETITE='Magnetita',NATIVE_ALUMINUM='Aluminio nativo',
    IRON='Hierro',COPPER='Cobre',GOLD='Oro',SILVER='Plata',PLATINUM='Platino',ZINC='Zinc',NICKEL='Níquel',
    TIN='Estaño',ALUMINUM='Aluminio',LEAD='Plomo',BISMUTH='Bismuto'}
function label(raw)
    return spanish[raw.id] or dfhack.df2utf(raw.material.state_name.Solid)
end
function kind(b)
    if not b or b:getType()~=df.building_type.Furnace then return end
    local name=df.furnace_type[b:getSubtype()]
    if name=='Smelter' or name=='MagmaSmelter' then return name end
end

function catalog()
    local raws=df.global.world.raws
    local rocks=raws.inorganics.all
    local ores,byIndex,reactions={},{},{}
    local function ore(i)
        local m=rocks[i]
        if not byIndex[i] then
            local o={id=m.id,label=label(m),index=i,metals={}}
            byIndex[i],ores[o.id]=o,o
        end
        return byIndex[i]
    end
    for i,m in ipairs(rocks) do
        if #m.metal_ore.mat_index>0 then
            local o=ore(i)
            for _,idx in ipairs(m.metal_ore.mat_index) do
                local metal=rocks[idx]
                o.metals[metal.id]=label(metal)
            end
            o.Smelter={amount=1,fuel=true}
            o.MagmaSmelter={amount=1,fuel=false}
        end
    end
    -- Sólo reacciones inequívocas de una mena concreta. No consumir por
    -- accidente ingredientes de aleaciones, materiales genéricos ni catalizadores.
    for _,r in ipairs(raws.reactions.reactions) do
        local a=#r.reagents==1 and r.reagents[0]
        if a and df.reaction_reagent_itemst:is_instance(a) and a.item_type==df.item_type.BOULDER
            and a.mat_type==0 and a.mat_index>=0 and a.quantity>0 and not a.flags.PRESERVE_REAGENT then
            for j,t in ipairs(r.building.type) do
                local k=t==df.building_type.Furnace and df.furnace_type[r.building.subtype[j]]
                if k=='Smelter' or k=='MagmaSmelter' then
                    for _,p in ipairs(r.products) do
                        if df.reaction_product_itemst:is_instance(p) and p.item_type==df.item_type.BAR
                            and p.mat_type==0 and p.mat_index>=0 and rocks[p.mat_index].material.flags.IS_METAL then
                            local o=ore(a.mat_index)
                            local recipe={amount=a.quantity,code=r.code,fuel=k=='Smelter' and r.flags.FUEL}
                            reactions[r.code]={id=o.id,amount=a.quantity}
                            if not o[k] or o[k].code==r.code then
                                o[k]=recipe
                                local metal=rocks[p.mat_index]
                                o.metals[metal.id]=label(metal)
                            end
                        end
                    end
                end
            end
        end
    end
    return ores,byIndex,reactions
end

local function hot(b)
    for x=b.x1,b.x2 do
        for y=b.y1,b.y2 do
            local d=dfhack.maps.getTileFlags(x,y,b.z-1)
            if d and d.liquid_type and d.flow_size>=4 then
                local tile=dfhack.maps.getTileType(x,y,b.z)
                local shape=tile and df.tiletype.attrs[tile].shape
                if shape==df.tiletype_shape.EMPTY or shape==df.tiletype_shape.RAMP_TOP then return true end
            end
        end
    end
    return false
end

local function machine(b,cfg,k)
    local f={id=b.id,kind=k,cfg=cfg,magma=k=='MagmaSmelter',access={},coal=0,active=#b.jobs,orders=0,
        piles=b.profile.links.take_from_pile,areas={}}
    f.hot=not f.magma or hot(b)
    f.busy=f.active>0
    for x=b.x1-1,b.x2+1 do
        for y=b.y1-1,b.y2+1 do
            local group=dfhack.maps.getWalkableGroup{x=x,y=y,z=b.z}
            if group and group>0 then f.areas[group]=true end
        end
    end
    return f
end

local function reachable(f,item,pos,group)
    if not f.areas[group] then return false end
    if #f.piles==0 then return true end
    for _,pile in ipairs(f.piles) do
        if pos.z==pile.z and dfhack.buildings.containsTile(pile,pos.x,pos.y) then return true end
    end
    return false
end

function inspect(configs,byIndex,reactions,stop)
    local pool={stock={},fuel=0,strike=stop,lots={}}
    local furnaces,byId,seen={},{},{}
    for key,cfg in pairs(configs) do
        local b=df.building.find(tonumber(key))
        local k=kind(b)
        if k and b:getBuildStage()==b:getMaxBuildStage() then
            local f=machine(b,cfg,k)
            furnaces[#furnaces+1]=f
            byId[f.id]=f
        end
    end
    local function add(item,o)
        if item.flags.artifact or item.flags.in_inventory or not native.accessible(item) then return end
        local x,y,z=dfhack.items.getPosition(item)
        local pos={x=x,y=y,z=z}
        local group=dfhack.maps.getWalkableGroup(pos)
        if not group or group==0 then return end
        local n=item:getStackSize()
        if o then pool.stock[o.id]=(pool.stock[o.id] or 0)+n else pool.fuel=pool.fuel+n end
        local linked={}
        for _,f in ipairs(furnaces) do
            if reachable(f,item,pos,group) then
                if o then f.access[o.id]=(f.access[o.id] or 0)+n else f.coal=f.coal+n end
                linked[f.id]=true
            end
        end
        if next(linked) and #furnaces>1 then
            local key=o and o.id or '::fuel'
            local lots=pool.lots[key] or {}
            lots[#lots+1]={n=n,linked=linked}
            pool.lots[key]=lots
        end
    end
    local world=df.global.world
    for _,item in ipairs(world.items.other.BOULDER) do
        local o=byIndex[item:getMaterialIndex()]
        if o and item:getMaterial()==0 then add(item,o) end
    end
    for _,item in ipairs(world.items.other.BAR) do
        if item:getMaterial()==df.builtin_mats.COAL then add(item) end
    end
    local function deduct(order,n,b)
        local o
        if order.job_type==df.job_type.SmeltOre then
            o=byIndex[order.mat_index]
            if not o then pool.manual=true end
        elseif order.job_type==df.job_type.CustomReaction then
            o=reactions[order.reaction_name]
        end
        if o then
            local count=n*(o.amount or 1)
            pool.stock[o.id]=math.max(0,(pool.stock[o.id] or 0)-count)
            if not b or kind(b)~='MagmaSmelter' then pool.fuel=math.max(0,pool.fuel-n) end
        end
    end
    for _,ord in ipairs(world.manager_orders.all) do
        local f=byId[ord.workshop_id]
        if f then
            f.busy=true;f.orders=f.orders+1
            if not ord.status.validated then f.waiting=true end
        end
        seen[ord.id]=true
        deduct(ord,ord.amount_total==0 and 100000000 or ord.amount_left,
            ord.workshop_id>=0 and df.building.find(ord.workshop_id))
    end
    for _,b in ipairs(world.buildings.all) do
        if kind(b) then
            for _,job in ipairs(b.jobs) do
                if not seen[job.order_id] then deduct(job,1,b) end
            end
        end
    end
    return furnaces,pool,seen
end
