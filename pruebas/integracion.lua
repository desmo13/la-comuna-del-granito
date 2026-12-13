-- Ejecutar desde la consola Lua de DFHack con la fortaleza en pausa.
-- Solo inspecciona el estado. No encarga operaciones ni modifica la partida.
assert(dfhack.isMapLoaded() and dfhack.world.isFortressMode() and df.global.pause_state,
    'Abre una fortaleza y pausa la partida.')
local c=reqscript('comuna')
local s=assert(c.state,'Falta la campaña activa')
local science=reqscript('internal/comuna/ciencia')
local lab=reqscript('internal/comuna/laboratorio')
local art=reqscript('internal/comuna/graficos')
local d=assert(s.science)
local saved=dfhack.persistent.getSiteData('comuna_del_granito')
assert(#science.branches==3 and d.version==1)
local seen,areas={},{}
for i,r in ipairs(d.history) do
    local p=assert(science.projects[r.key])
    assert(d.done[r.key]==r.day and not seen[r.key] and not d.work[r.key] and #r.authors>0)
    for _,k in ipairs(p.requires) do assert(seen[k]) end
    local study=0
    for _,a in ipairs(r.authors) do
        assert(a.name and a.id and a.hf and a.study>0 and a.ticks>0 and a.ticks%100==0)
        study=study+a.study
    end
    assert(study==p.cost and saved.science.history[i].key==r.key)
    seen[r.key],areas[p.branch]=true,true
end
local n=0
for id in pairs(d.done) do assert(seen[id]) end
for _,b in ipairs(science.branches) do
    assert(#b.nodes==3)
    if areas[b.key] then n=n+1 end
    assert(df.job_skill[b.skill])
    if dfhack.screen.inGraphicsMode() then assert(art.icon('rama_'..b.key)) end
end
for _,r in pairs(science.recipes) do
    assert(df.job_type[r[1]] and df.item_type[r[2]] and (df.workshop_type[r[3]] or df.furnace_type[r[3]]),r[4])
end
for key,w in pairs(d.work) do
    local p=science.projects[key]
    assert(w.samples<=p.count and w.study<=p.cost and not science.missing(d,p))
end
for id in pairs(d.reserves) do assert(d.done[id] and science.projects[id].reserve) end
assert(s.welfare and s.unions and c.welfare and c.council and c.foundry and c.academy)
if d.hall then
    assert(not s.unions.hall or s.unions.hall.id~=d.hall.id)
    assert(not s.memoria or not s.memoria.halls[tostring(d.hall.id)])
end
if s.planning and s.planning.active then
    local plan=s.planning.active
    local log=dfhack.persistent.getSiteData('comuna_del_granito/diario_quinquenal')
    assert(log.start==plan.start and plan.goals.ciencia)
    local total=0
    for k in pairs(log.discoveries or {}) do assert(seen[k] and d.done[k]>=plan.start);total=total+1 end
    assert(reqscript('internal/comuna/quinquenio').total(log,'ciencia',5)==total)
    print('Descubrimientos del quinquenio',total)
end
print('Academia verificada. Mesas, ciudadanos, descubrimientos y ramas',lab.facilities(s),#lab.roster(s),#d.history,n)

local b=assert(c.book)
local archive=dfhack.persistent.getSiteData('comuna_del_granito/archivo',{events={},issues={}})
assert(#archive.events==#b.events and #archive.issues==#b.issues and b.cursor<=#b.events)
local published={}
for i,e in ipairs(b.events) do assert(e.id==i and e.title and e.body and e.day) end
for _,issue in ipairs(b.issues) do
    assert(#issue.articles>0 and issue.number<=s.local_editions)
    for _,a in ipairs(issue.articles) do
        if a.ref then
            assert(b.events[a.ref] and not published[a.ref] and a.ref<=b.cursor)
            published[a.ref]=true
        end
    end
end
for i=1,b.cursor do assert(published[i]) end
if s.factions then
    for k,g in pairs(s.factions.groups) do
        assert(s.factions.affiliation[tostring(g.leader)]==k)
        for _,id in ipairs(g.members) do assert(s.factions.affiliation[tostring(id)]==k) end
    end
end
if s.archiveHall then
    assert(not d.hall or s.archiveHall.id~=d.hall.id)
    assert(not s.unions.hall or s.archiveHall.id~=s.unions.hall.id)
    assert(not s.memoria or not s.memoria.halls[tostring(s.archiveHall.id)])
end
if dfhack.screen.inGraphicsMode() then
    for _,key in ipairs({'archivo','congreso','prensa'}) do assert(art.icon(key)) end
end
print('Actas y ediciones verificadas',#b.events,#b.issues)

local foreign=assert(s.foreign)
assert(c.foreign and saved.foreign and saved.foreign.day==foreign.day)
local civs,sites,goods=0,0,0
for key,p in pairs(foreign.partners) do
    assert(key==p.key and p.relation>=0 and p.relation<=100)
    if p.live then
        assert(df.historical_entity.find(p.civ))
        if p.site then
            local site=assert(df.world_site.find(p.site))
            assert(site.civ_id==p.civ and foreign.partners[p.parent].civ==p.civ)
            sites=sites+1
        else civs=civs+1 end
    end
end
assert(foreign.partners[foreign.crown].civ==df.global.plotinfo.civ_id)
for k,row in pairs(foreign.counts) do
    assert(row.stock-row.minimum==row.surplus-row.need and row.surplus*row.need==0)
    assert(row.minimum>=row.automatic and row.minimum>=(foreign.floor[k] or 0))
    goods=goods+1
end
assert(goods==#reqscript('internal/comuna/intercambio').goods)
assert(#foreign.ledger==#saved.foreign.ledger)
for _,rec in ipairs(foreign.ledger) do
    local n,m=0,0
    for _,v in pairs(rec.goods) do n,m=n+v.imports,m+v.exports end
    assert(rec.imports==n and rec.exports==m and n+m>0)
end
if dfhack.screen.inGraphicsMode() then
    for _,key in ipairs({'exterior','comercio','acogida','actas','reservas'}) do assert(art.icon(key)) end
end
print('Exteriores. Civilizaciones, asentamientos, recursos e intercambios',civs,sites,goods,#foreign.ledger)
