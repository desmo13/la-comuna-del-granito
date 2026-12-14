--@ module=true
local history=reqscript('internal/comuna/archivo')
local ui=reqscript('internal/comuna/tribuna')
local arrivals={MIGRANT_ARRIVAL=true,MIGRANT_ARRIVAL_NAMED=true,D_MIGRANTS_ARRIVAL=true,
    D_MIGRANT_ARRIVAL=true,D_MIGRANT_ARRIVAL_DISCOURAGED=true}

local function contains(vector,id)
    for _,value in ipairs(vector) do if value==id then return true end end
end
-- Una victoria de la civilización matriz en otra región no es una victoria local.
function victory(e,site,group,figures,loser)
    local side
    if e.outcome==df.battle_outcome_type.ATTACKER_WON then side='attacker'
    elseif e.outcome==df.battle_outcome_type.DEFENDER_WON then side='defender'
    else return end
    if loser then side=side=='attacker' and 'defender' or 'attacker' end
    if not e[side..'_hf'] then return end
    local involved=contains(e[side..'_squad_sites'],site) or contains(e[side..'_civ'],group)
    local people={}
    for _,hf in ipairs(e[side..'_hf']) do
        if figures[hf] then people[#people+1]=figures[hf] end
    end
    if involved or #people>0 then return people end
end
local function battles(t,b,day,figures,state)
    local all=df.global.world.history.event_collections.all
    local function inspect(e)
        if not df.history_event_collection_battlest:is_instance(e) then return end
        local key=tostring(e.id)
        if e.end_year<0 or e.end_seconds<0 then t.pending[key]=true;return end
        t.pending[key]=nil
        local when=e.end_year*336+e.end_seconds//1200
        if when<t.since or when>day then return end
        local people=victory(e,df.global.plotinfo.site_id,df.global.plotinfo.group_id,figures)
        local won=people~=nil
        if not people and state.defense then people=victory(e,df.global.plotinfo.site_id,df.global.plotinfo.group_id,figures,true) end
        if people then
            if state.defense then reqscript('internal/comuna/ejercito').battle(state,when,e.id,people,won) end
            local name=dfhack.df2utf(dfhack.translation.translateName(e.name))
            if name=='' then name='Batalla '..e.id end
            if not won then
                history.add(b,when,'derrota','Derrota · '..name,'El registro de DF identifica al bando derrotado. Batalla '..e.id..'.',people)
                return
            end
            history.add(b,when,'victoria','Victoria · '..name,
                'El registro militar sitúa a fuerzas de la fortaleza en el bando vencedor. Batalla '..e.id..'.',people)
        end
    end
    for key in pairs(t.pending) do
        local e=df.history_event_collection.find(tonumber(key))
        if e then inspect(e) else t.pending[key]=nil end
    end
    for i=#all-1,0,-1 do
        local e=all[i]
        if e.id<=t.collection then break end
        inspect(e)
    end
    if #all>0 then t.collection=all[#all-1].id end
end

function observe(state,b,day,stock)
    local t=state.observation
    if t and t.day>=day then return end
    local world=df.global.world
    local reports=world.status.reports
    local all=world.history.event_collections.all
    local first=not t
    t=t or {since=day,people={},pending={},collection=#all>0 and all[#all-1].id or -1}
    local now,figures,babies={},{},{}
    for _,u in ipairs(dfhack.units.getCitizens(true,true)) do
        if dfhack.units.isAlive(u) then
            local key=tostring(u.id)
            local p=t.people[key] or {id=u.id,hf=u.hist_figure_id,name=ui.name(u)}
            now[key]=p
            if p.hf>=0 then figures[p.hf]=p end
            if not first and not t.people[key] and u.birth_year>=0 and u.birth_time>=0 then
                local born=u.birth_year*336+u.birth_time//1200
                if born>=t.day and born<=day then babies[#babies+1]=p end
            end
        end
    end
    for key,p in pairs(t.people) do
        if not now[key] then
            local u=df.unit.find(p.id)
            if u and dfhack.units.isDead(u) then
                history.add(b,day,'vida','Fallece '..p.name,'El censo confirma el fallecimiento de '..p.name..'. Fecha de comprobación.',{p})
            end
        end
        if p.hf>=0 then figures[p.hf]=p end
    end
    local born,arrival
    if not first then
        for i=#reports-1,0,-1 do
            local r=reports[i]
            if r.id<=t.report then break end
            if not r.flags.continuation then
                local kind=df.announcement_type[r.type]
                local when=r.year*336+r.time//1200
                if arrivals[kind] then arrival=when end
                if kind=='BIRTH_CITIZEN' then born=when end
            end
        end
    end
    if arrival then
        history.add(b,arrival,'llegada','Llegan migrantes','La fortaleza anuncia la llegada de nuevos pobladores.')
    end
    if born then
        local names={}
        for _,p in ipairs(babies) do names[#names+1]=p.name end
        history.add(b,born,'vida','Nacimientos en la fortaleza',#names>0 and
            'Recién nacidos en el censo del día: '..table.concat(names,', ')..'.' or 'Se ha anunciado un nacimiento entre la ciudadanía.',babies)
    end
    battles(t,b,day,figures,state)
    t.report=#reports>0 and reports[#reports-1].id or t.report or -1
    t.people,t.day=now,day
    state.observation=t
    history.shortage(b,day,stock)
end
