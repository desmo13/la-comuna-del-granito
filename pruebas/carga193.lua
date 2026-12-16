-- Comparación sintética. Admite el fichero de la etiqueta anterior como argumento.
local file=... or 'comuna_del_granito/scripts_modactive/internal/comuna/defensa_df.lua'
local function yes() return true end
local function empty() return {} end
local function trial(n)
    local people,roll={},{}
    local names,queries=0,0
    local services={
        init=function(s) return s.defense end,
        identify=function() return {} end,
        name=function(u) names=names+1;return 'Habitante '..u.id end,
        profile=empty,
    }
    for i=1,n do
        people[i]={id=i,hist_figure_id=i,body={wounds={}},flags1={},job={},military={squad_id=-1}}
        roll[i]={id=i,unit=people[i],profile={satisfaction=60,signals={mood=2,traits={DUTIFULNESS=50}}}}
    end
    local state={foreign={partners={}},defense={native={},automatic=false}}
    for i=1,20 do state.foreign.partners['c'..i]={live=true,civ=i} end
    local env=setmetatable({
        reqscript=function()return services end,
        dfhack={units={getCitizens=function()return people end,isAdult=yes,isAlive=yes,isActive=yes},
            world={getCurrentSite=function()return {buildings={}} end}},
        df={historical_entity={find=function()
            queries=queries+1
            return {entity_raw={code='MOUNTAIN'},resources={metals={},animals={pack_animal_races={},mount_races={}}}}
        end},global={plotinfo={main={fortress_entity={squads={}}},tasks={wealth={total=0}},
            invasions={list={}},alerts={list={},civ_alert_idx=0},burrows={list={}}},
            world={buildings={other={WORKSHOP_ANY={},FURNACE_ANY={}}}}}},
    },{__index=_G})
    assert(loadfile(file,'t',env))()
    local ctx={state=state,day=function() return 1 end}
    local stock={pop=n}
    local function day() return env.snapshot(ctx,roll,stock,true) end
    local e=day()
    assert(e.census[tostring(n)] and e.stock.pop==n)
    state.defense.native.a={id=3}
    assert(day().census['1'].name=='Habitante 1')
    state.defense.native.a=nil
    state.defense.automatic=true
    assert(day().operators['1'].free)
    state.defense.automatic=false
    assert(env.snapshot(ctx,roll,stock).profiles.c20)
    local measures={}
    for i=1,7 do
        collectgarbage('collect')
        names,queries=0,0
        local start=os.clock()
        for j=1,500 do day() end
        measures[i]=(os.clock()-start)*2000
    end
    table.sort(measures)
    print(n,math.floor(measures[4]+0.5),names//500,queries//500)
end
for _,n in ipairs({50,100,200}) do trial(n) end
