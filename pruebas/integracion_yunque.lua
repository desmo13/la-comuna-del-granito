-- Ejecutar solo con un mapa ya cargado. No escribe en el mundo.
assert(dfhack.isMapLoaded() and df.global.pause_state,'Pausa la arena o la fortaleza.')
local raws=df.global.world.raws
local n,actions,rights,recipes=0,0,0,0
local function sub(kind,key)
    local idx=dfhack.items.findSubtype(kind..':ITEM_'..kind..'_CG191_'..key)
    assert(idx and idx>=0,key)
    return idx
end
for _,c in ipairs(raws.creatures.all) do
    if c.creature_id:match('^CG191_') then
        local b=c.caste[0].body_info
        print(c.creature_id,#b.attacks,#b.interactions,c.graphics.list_icon_texpos)
        assert(#b.attacks>0 and #b.body_parts>0,c.creature_id)
        if dfhack.screen.inGraphicsMode() then assert(c.graphics.list_icon_texpos>0,c.creature_id) end
        n=n+1
        if #b.interactions>0 then actions=actions+1 end
    end
end
assert(n==14 and actions==11)
local permitted={}
for _,e in ipairs(raws.entities.all) do
    local count,objects=0,0
    for _,a in ipairs(e.animal) do
        if a.token:match('^CG191_') then
            assert(a.flags.ALWAYS_PRESENT)
            assert(e.code:match('^CG19_') and a.flags.ALWAYS_SIEGE or
                   not e.code:match('^CG19_') and a.flags.NEVER_SIEGE,e.code)
            count=count+1
        end
    end
    if count>0 then
        rights=rights+1
        for _,id in ipairs(e.equipment.weapon_id) do
            local item=dfhack.items.getSubtypeDef(df.item_type.WEAPON,id)
            local key=item and item.id:match('^ITEM_WEAPON_CG191_(.+)')
            if key then
                local gem=sub('AMMO','GEMA_'..key)
                local found=false
                for _,j in ipairs(e.equipment.ammo_id) do if j==gem then found=true end end
                assert(found and raws.itemdefs.ammo[gem].ammo_class==item.ranged_ammo,key)
                objects=objects+1
            end
        end
        print(e.code,count,objects)
    end
    if e.code=='MOUNTAIN' then
        assert(objects==4)
        for _,idx in ipairs(e.workshops.permitted_reaction_id) do permitted[idx]=true end
    end
end
assert(rights==9,'Faltan permisos de entidades.')
for i,r in ipairs(raws.reactions.reactions) do
    if r.code:match('^CG191_') then
        assert(permitted[i] and #r.reagents==(r.code:match('^CG191_ANIMA_') and 4 or r.code:match('^CG191_GEMA_') and 2 or 3) and #r.products==1,r.code)
        local seal=r.reagents[0]
        assert(seal.flags.PRESERVE_REAGENT and seal.item_subtype>=0,r.code)
        local p=r.products[0]
        assert(p.item_subtype==sub(df.item_type[p.item_type],r.code:sub(7)),r.code)
        recipes=recipes+1
    end
end
assert(recipes==18)
print('OK',n,actions,rights,recipes)
