-- Lectura de la escena de prueba. No crea ni altera unidades o equipo.
assert(dfhack.world.isArena() and dfhack.isMapLoaded() and df.global.pause_state,
    'Ejecuta esta comprobación con la arena de pruebas en pausa.')
local w=df.global.world
local expected,seen,icons={},{},{}
for _,c in ipairs(w.raws.creatures.all) do
    local name=c.creature_id
    if name:match('^CG19_') or name:match('^CG191_') then
        local tile=c.graphics.list_icon_texpos
        assert(tile>0 and not icons[tile],name)
        icons[tile]=true
        expected[name]=true
    end
end
local n,total=0,0
for _,u in ipairs(w.units.active) do
    local name=dfhack.units.getRaceName(u)
    if expected[name] then
        if not seen[name] then
            n=n+1
            seen[name]=true
        end
        assert(dfhack.maps.isTileVisible(u.pos),name)
        print(name,u.pos.x,u.pos.y,u.pos.z,dfhack.df2utf(w.raws.creatures.all[u.race].name[0]))
    end
end
for k in pairs(expected) do
    total=total+1
    assert(seen[k],'Falta una unidad de '..k)
end
assert(n==23 and total==23)
print('OK · Las 23 especies están en el mapa y tienen iconos de lista distintos.')
