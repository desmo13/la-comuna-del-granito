--@ module=true
-- La Academia entrega una única matriz por descubrimiento. El taller la conserva.
local seals={alba='ALBA',eco='ECO',anima='ANIMA'}
local function ready(state,key)
    return state.science.done[key] and reqscript('internal/comuna/laboratorio').facilities(state)>0
end
local function live(it)
    return not (it.flags.garbage_collect or it.flags.removed)
end
function issue(state,key)
    if not seals[key] or not ready(state,key) then return 'Se requiere el estudio terminado y una Academia con mesa.' end
    local typ=df.item_type.TOOL
    local sub=dfhack.items.findSubtype('TOOL:ITEM_TOOL_CG191_'..seals[key])
    if not sub or sub<0 then return 'Los archivos del mundo no incluyen este sello.' end
    for _,it in ipairs(df.global.world.items.other.TOOL) do
        if it:getSubtype()==sub and live(it) then
            local x,y,z=dfhack.items.getPosition(it)
            return ('Ya existe el sello n.º %d.'):format(it.id)..
                (x and (' Posición en el mapa (%d, %d, %d).'):format(x,y,z) or '')
        end
    end
    local mat=dfhack.matinfo.find('INORGANIC:MICROCLINE')
    if not mat then return 'Falta el material de los sellos.' end
    for _,u in ipairs(dfhack.units.getCitizens()) do
        if dfhack.units.isAdult(u) and not u.flags1.caged and dfhack.maps.isTileVisible(u.pos) then
            local list=dfhack.items.createItem(u,typ,sub,mat.type,mat.index)
            local it=list and list[1]
            if not it then break end
            if not it.flags.on_ground and not dfhack.items.moveToGround(it,u.pos) then
                dfhack.items.remove(it)
                break
            end
            return ('Sello n.º %d entregado junto a %s.'):format(it.id,
                dfhack.df2utf(dfhack.translation.translateName(dfhack.units.getVisibleName(u))))
        end
    end
    return 'No se pudo entregar el sello a un adulto.'
end

local function heart(it)
    if not it or it:getType()~=df.item_type.TOOL or not live(it) or not it.flags.on_ground then return end
    local def=dfhack.items.getSubtypeDef(df.item_type.TOOL,it:getSubtype())
    local key=def and def.id:match('^ITEM_TOOL_CG191_ANIMA_([A-Z]+)$')
    if key and reqscript('internal/comuna/economia_df').accessible(it) then
        return 'CG191_'..key
    end
end
function hearts()
    local a,seen={},{}
    for _,it in ipairs(df.global.world.items.other.TOOL) do
        local k=heart(it)
        if k then
            if not seen[k] then
                local def=dfhack.items.getSubtypeDef(df.item_type.TOOL,it:getSubtype())
                seen[k]={id=it.id,name=dfhack.df2utf(def.name),count=0}
                a[#a+1]=seen[k]
            end
            seen[k].count=seen[k].count+1
        end
    end
    table.sort(a,function(x,y) return x.name<y.name end)
    return a
end

local function free(pos)
    local f,o=dfhack.maps.getTileFlags(pos)
    return f and not f.hidden and f.flow_size==0 and not o.unit and not o.unit_grounded
        and o.building==0 and df.tiletype_shape.attrs[df.tiletype.attrs[dfhack.maps.getTileType(pos)].shape].walkable
end
function wake(state,id)
    if not ready(state,'anima') then return 'Falta el sello del ánima o su Academia.' end
    local it=df.item.find(id)
    local token=heart(it)
    if token and not dfhack.maps.isTileVisible(it.pos) then token=nil end
    if not token then return 'El corazón ya no está disponible.' end
    local race
    for i,raw in ipairs(df.global.world.raws.creatures.all) do
        if raw.creature_id==token and raw.caste[0] then race=i;break end
    end
    if not race or not dfhack.units.create then return 'Esta versión del mundo o DFHack no admite el despertar.' end
    local pos=xyz2pos(it.pos.x,it.pos.y,it.pos.z)
    if not free(pos) then return 'Deja el corazón en una casilla libre, seca y transitable.' end
    local civ=df.global.plotinfo.civ_id
    if not dfhack.world.isFortressMode() or civ<0 then return 'Se requiere una fortaleza.' end
    local ok,u=pcall(dfhack.units.create,race,0)
    if not ok or not u then return 'DFHack no pudo crear el constructo. Se conserva el corazón.' end
    u.pos:assign(pos)
    u.civ_id=civ
    u.profession=df.profession.TRAINED_WAR
    u.flags1.tame=true
    u.flags1.inactive=false
    u.training_level=df.animal_training_level.Domesticated
    local _,occ=dfhack.maps.getTileFlags(pos)
    occ.unit=true
    df.global.world.units.active:insert('#',u)
    dfhack.items.remove(it)
    return 'Ha despertado '..dfhack.df2utf(dfhack.units.getCasteRaw(u).caste_name[0])..'.'
end
