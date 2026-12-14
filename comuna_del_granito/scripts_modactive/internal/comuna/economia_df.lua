-- Traduce datos de DF a sectores. Las compras y los movimientos de almacén no son producción.
--@ module=true
local byJob={}
local function register(sector,names)
    for name in names:gmatch('%S+') do byJob[name]=sector end
end
register('campo','HarvestPlants GatherPlants Fish PrepareMeal ButcherAnimal PrepareRawFish MillPlants MakeCheese MilkCreature SlaughterAnimal CollectHiveProducts')
register('minas','Dig DigChannel CarveUpwardStaircase CarveDownwardStaircase CarveUpDownStaircase CarveRamp CollectClay CollectSand')
register('metal','SmeltOre MeltMetalObject ForgeAnvil ExtractMetalStrands')
register('industria','ProcessPlants WeaveCloth SpinThread')
register('vivienda','ConstructBuilding ConstructBed')
register('sanidad','ConstructSplint ConstructCrutch ConstructTractionBench')
register('milicia','MakeWeapon MakeShield MakeAmmo MakeQuiver ConstructCatapultParts ConstructBallistaParts ConstructBoltThrowerParts MakeBallistaArrowHead AssembleSiegeAmmo MakeTrapComponent')
local productSector={DRINK='bebidas',FOOD='campo',CHEESE='campo',MEAT='campo',FISH='campo',
    WEAPON='milicia',AMMO='milicia',SHIELD='milicia',QUIVER='milicia',SPLINT='sanidad',CRUTCH='sanidad',BED='vivienda'}
local clothing={ARMOR=true,PANTS=true,HELM=true,GLOVES=true,SHOES=true}
local function wearable(typ,sub)
    if not sub or sub<0 then return 'industria' end
    local def=dfhack.items.getSubtypeDef(typ,sub)
    return def and def.armorlevel>0 and 'milicia' or 'industria'
end
function reactionMap()
    local map={}
    for _,r in ipairs(df.global.world.raws.reactions.reactions) do
        for _,p in ipairs(r.products) do
            if df.reaction_product_itemst:is_instance(p) then
                local name=df.item_type[p.item_type]
                local sector=productSector[name]
                if name=='TOOL' and r.code:match('^CG191_ANIMA_') then sector='milicia' end
                if name=='BAR' then
                    local mat=dfhack.matinfo.decode(p.mat_type,p.mat_index)
                    if mat and mat.material.flags.IS_METAL then sector='metal' end
                elseif clothing[name] then sector=wearable(p.item_type,p.item_subtype) end
                -- Una reacción externa puede enumerar escoria antes que las barras.
                if sector=='metal' then map[r.code]=sector;break end
                map[r.code]=map[r.code] or sector or 'industria'
            end
        end
    end
    return map
end
function sector(job,reactions)
    local name=df.job_type[job.job_type]
    if name=='CustomReaction' then return reactions[job.reaction_name] end
    if byJob[name] then return byJob[name] end
    local a=df.job_type.attrs[job.job_type]
    local class=df.job_type_class[a.type]
    if class=='Medicine' then return 'sanidad' end
    if class=='Manufacture' or class=='Improvement' or name=='SpinThread' then
        if clothing[df.item_type[a.item]] then return wearable(a.item,job.item_subtype) end
        if job.mat_type>=0 then
            local m=dfhack.matinfo.decode(job.mat_type,job.mat_index)
            if m and m.material.flags.IS_METAL then return 'metal' end
        end
        return 'industria'
    end
end

local trades={MINER='minas',BREWER='bebidas',FARMER='campo',FISHERY_WORKER='campo',HUNTER='campo',
    DOCTOR='sanidad',METALSMITH='metal',FURNACE_OPERATOR='metal',STRAND_EXTRACTOR='metal',WEAPONSMITH='milicia',
    ARMORER='milicia',BOWYER='milicia',SIEGE_ENGINEER='milicia',MASON='vivienda',CARPENTER='vivienda',
    WOODWORKER='industria',STONEWORKER='industria',CRAFTSMAN='industria',JEWELER='industria',ENGINEER='industria'}
function occupation(unit)
    local id=unit.profession
    local attr=df.profession.attrs[id]
    return trades[df.profession[id]] or (attr.military and 'milicia') or trades[df.profession[attr.parent]]
end

local edible={FOOD=true,MEAT=true,FISH=true,CHEESE=true,EGG=true}
local plants={PLANT=true,PLANT_GROWTH=true}
local materials={SPLINT='splints',BACKPACK='packs',FIGURINE='craft',AMULET='craft',BRACELET='craft',CROWN='craft',RING='craft',EARRING='craft',SCEPTER='craft',WOOD='wood',SKIN_TANNED='leather',CLOTH='cloth',THREAD='thread',DRINK='drink'}
local function available(item)
    local f=item.flags
    return not (f.forbid or f.dump or f.trader or f.garbage_collect or f.removed or f.rotten or f.on_fire
        or f.in_building or f.construction or f.owned or f.hostile or f.in_job)
end
function accessible(item)
    while item do
        if not available(item) or dfhack.items.getHolderUnit(item) then return false end
        local container=dfhack.items.getContainer(item)
        if not container then
            local x,y,z=dfhack.items.getPosition(item)
            return x and dfhack.maps.isTileVisible(x,y,z)
        end
        item=container
    end
end
function stocks(visit)
    local s={splints=0,packs=0,craft=0,food=0,drink=0,wood=0,stone=0,ore=0,metal=0,fuel=0,leather=0,cloth=0,thread=0,
        containers=0,brewable=0,pop=0,hungry=0,thirsty=0}
    for _,u in ipairs(dfhack.units.getCitizens(true,true)) do
        s.pop=s.pop+1
        if u.counters2.hunger_timer>75000 then s.hungry=s.hungry+1 end
        if u.counters2.thirst_timer>50000 then s.thirsty=s.thirsty+1 end
    end
    for _,item in ipairs(df.global.world.items.other.IN_PLAY) do
        local typ=df.item_type[item:getType()]
        local k=materials[typ] or (edible[typ] and 'food')
        if (k or plants[typ] or typ=='BAR' or typ=='BOULDER' or typ=='BARREL' or typ=='TOOL') and accessible(item) then
            if plants[typ] or typ=='BAR' or typ=='BOULDER' then
                local m=dfhack.matinfo.decode(item)
                if typ=='PLANT' and m then
                    for _,product in ipairs(m.material.reaction_product.id) do
                        if product.value=='DRINK_MAT' then s.brewable=s.brewable+item:getStackSize(); break end
                    end
                end
                if plants[typ] and m and m.material.flags.EDIBLE_RAW then k='food'
                elseif typ=='BOULDER' then
                    if m and m.inorganic and #m.inorganic.metal_ore.mat_index>0 then
                        k='ore'
                        s.oreToken=s.oreToken or m:getToken()
                    else k='stone' end
                elseif typ=='BAR' and m then
                    if m.material.flags.IS_METAL then k='metal'
                    elseif m.material.id=='COAL' then k='fuel' end
                end
            elseif typ=='BARREL' or typ=='TOOL' then
                if (typ=='BARREL' or item:hasToolUse(df.tool_uses.FOOD_STORAGE))
                    and #dfhack.items.getContainedItems(item)==0 then k='containers' end
            end
            if k then
                s[k]=s[k]+item:getStackSize()
                if visit then visit(item,k) end
            end
        end
    end
    s.foodLow=s.food<s.pop or s.hungry>0
    s.drinkLow=s.drink<s.pop or s.thirsty>0
    return s
end
