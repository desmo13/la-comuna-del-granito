-- Ejecutar desde la raíz con Lua 5.3: lua pruebas/politica.lua
local base='comuna_del_granito/scripts_modactive/internal/comuna/'
local modules={}
local function loadModule(name, env)
    env=env or {}
    env.reqscript=function(path) return assert(modules[path:match('[^/]+$')]) end
    setmetatable(env,{__index=_G})
    assert(loadfile(base..name..'.lua','t',env))()
    modules[name]=env
    return env
end
local function copy(t)
    if type(t)~='table' then return t end
    local clone={}
    for k,v in pairs(t) do clone[k]=copy(v) end
    return clone
end
local model=loadModule('ideologia')
local pop=loadModule('poblacion')
local campaign=loadModule('campaign')
local colony=campaign.newCampaign()
local function signals(values,traits)
    local s={values={},traits={},needs=10,unmet=0,hungry=false,thirsty=false,mood=3,comfort=0,loss=0}
    for key in pairs(pop.valueNames) do s.values[key]=(values or {})[key] or 0 end
    for key in pairs(pop.traitNames) do s.traits[key]=(traits or {})[key] or 50 end
    return s
end
local input={
    consejos=signals({COOPERATION=50,FAIRNESS=30,POWER=-20},{GREGARIOUSNESS=95}),
    central=signals({POWER=50,COOPERATION=40,LAW=40},{DUTIFULNESS=90}),
    anarquia=signals({INDEPENDENCE=50,POWER=-50,LAW=-40}),
    reforma=signals({HARMONY=50,FAIRNESS=50},{TOLERANT=90}),
    corona=signals({TRADITION=50,LOYALTY=50,POWER=40}),
    apolitico=signals(),
}
local profiles={}
for _,c in ipairs(model.currents) do
    local p=model.observe(nil,input[c.key],0,colony)
    assert(p.ideology==c.key,c.label)
    profiles[c.key]=p
end
local baseline=profiles.consejos
local hard=copy(input.consejos)
hard.mood,hard.hungry,hard.thirsty,hard.unmet,hard.loss=0,true,true,10,1
local troubled=copy(baseline)
model.observe(troubled,hard,0,colony)
assert(troubled.satisfaction==baseline.satisfaction)
for day=1,28 do model.observe(troubled,hard,day,colony) end
assert(troubled.satisfaction<baseline.satisfaction and troubled.awareness>baseline.awareness)
assert(troubled.conviction>baseline.conviction)
local nadir=troubled.satisfaction
local good=copy(input.consejos)
good.mood,good.comfort=6,1
for day=29,56 do model.observe(troubled,good,day,colony) end
assert(troubled.satisfaction>nadir and troubled.awareness<model.observe(nil,hard,0,colony).awareness)
local distant=model.observe(copy(baseline),hard,200,colony)
assert(distant.satisfaction==model.observe(copy(baseline),hard,7,colony).satisfaction)
local changed=copy(profiles.apolitico)
for day=1,84 do model.observe(changed,input.corona,day,colony) end
assert(changed.ideology=='corona')
local council,royalist=copy(baseline),copy(profiles.corona)
model.react(council,'real_edicto',1)
model.react(royalist,'real_edicto',1)
assert(council.event_effect<0 and royalist.event_effect>0)
local commune=copy(colony)
commune.regime='commune'
assert(model.observe(nil,input.corona,0,commune).satisfaction<profiles.corona.satisfaction)
assert(model.favorsCommune(council,colony) and not model.favorsCommune(royalist,colony))
assert(model.supportsCandidate({profile=council},{profile=baseline},false))
assert(not model.supportsCandidate({profile=royalist},{profile=baseline},false))
local swing=copy(profiles.apolitico)
swing.satisfaction=5
assert(not model.supportsCandidate({profile=swing},{profile=swing},true))
assert(model.supportsCandidate({profile=swing},{profile=swing},false))
for day=2,90 do
    for event in pairs(model.eventNames) do model.react(council,event,day) end
end
for _,k in ipairs({'satisfaction','awareness','conviction'}) do assert(council[k]>=0 and council[k]<=100) end
for _,v in pairs(council.scores) do assert(math.abs(v)<=1) end
print('OK: seis corrientes, evolución, condiciones de vida, cambio de régimen y voto personal.')

-- Adaptador con las mismas relaciones y campos que reciben las funciones de DFHack.
local units={}
local identity=function(v) return v end
dfhack={utf2df=identity,df2utf=identity,translation={translateName=identity},units={
    getCitizens=function(excludeResidents,all) assert(excludeResidents and all) return units end,
    isAlive=function(u) return not u.dead end,isActive=function(u) return not u.away end,
    isCitizen=function(u,all) assert(all) return not u.visitor end,
    isAdult=function(u) return not u.minor end,getStressCategory=function(u) return u.mood end,
    getVisibleName=function(u) return u.name end}}
df={value_type={[1]='FAIRNESS',[2]='COOPERATION'},unit_thought_type={[1]='Cavein',[2]='BedroomQuality',[3]='AteRotten'},
    emotion_type={attrs={[1]={divider=4},[2]={divider=-8}}},
    cultural_identity={find=function(id) if id==10 then return {values={FAIRNESS=20,TRADITION=10}} end end},
    historical_entity={find=function(id) if id==20 then return {resources={values={LAW=35}}} end end}}
local function citizen(id)
    return {id=id,hist_figure_id=id+100,name='Domas '..id,mood=3,counters2={hunger_timer=75000,thirst_timer=50000},
        status={current_soul={personality={values={{type=1,strength=0},{type=2,strength=42}},
        traits=copy(input.consejos.traits),emotions={},needs={{focus_level=-1000},{focus_level=-999}},
        cultural_identity=10,civ_id=20}}}}
end
local u=citizen(1)
local native=u.status.current_soul.personality
native.emotions={{year=1,year_tick=0,thought=1,type=1},{year=1,year_tick=1200,thought=2,type=2},
    {year=0,year_tick=0,thought=3,type=1}}
local first=pop.signals(u,338)
assert(first.values.FAIRNESS==0 and first.values.TRADITION==10 and first.values.COOPERATION==42)
assert(not first.hungry and not first.thirsty and first.unmet==1 and first.needs==2)
assert(first.comfort>0 and first.loss>0 and first.goodLabel and first.lossLabel and not first.badLabel)
assert(pop.signals(u,422).loss==0 and pop.signals(u,422).comfort==0)
u.counters2.hunger_timer,u.counters2.thirst_timer=75001,50001
native.cultural_identity=-1
local second=pop.signals(u,338)
assert(second.values.LAW==35 and second.hungry and second.thirsty)
local s={regime='colony',petition='royal',local_editions=7,yes=10,no=8,secretariat={id=5},memoria={sala=12}}
local writes=0
local function save() writes=writes+1 end
local child,dead,visitor,absent=citizen(2),citizen(3),citizen(4),citizen(5)
child.minor,dead.dead,visitor.visitor,absent.away=true,true,true,true
u.hist_figure_id=-1
units={u,child,dead,visitor,absent}
local roll=pop.census(s,338,save)
assert(#roll==1 and writes==1 and s.politics.profiles.u1)
assert(s.secretariat.id==5 and s.memoria.sala==12 and s.yes==10 and s.no==8 and s.local_editions==7)
local once=pop.census(s,338,save,'real_edicto')[1].profile
assert(writes==2)
local reloaded=copy(s)
local twice=pop.census(reloaded,338,save,'real_edicto')[1].profile
assert(writes==2 and once.satisfaction==twice.satisfaction and once.event_effect==twice.event_effect)
-- Un número fraccionario o un float "1,0" rompe el JSON nativo con coma decimal.
local function integers(t)
    for _,v in pairs(t) do
        if type(v)=='table' then integers(v)
        elseif type(v)=='number' then assert(math.type(v)=='integer','Decimal en el archivo persistente') end
    end
end
integers(reloaded.politics)
u.hist_figure_id=101
child.minor=false
roll=pop.census(reloaded,339,save)
assert(#roll==2 and not reloaded.politics.profiles.u1 and roll[1].profile.last_event=='real_edicto')
assert(roll[2].profile.last_event==nil)
u.away=true
assert(#pop.census(reloaded,340,save)==1 and reloaded.politics.profiles.h101)
u.away=false
assert(pop.census(reloaded,350,save)[1].profile.last_event=='real_edicto')
local other=campaign.newCampaign()
assert(not pop.census(other,350,save)[1].profile.last_event and other.politics~=reloaded.politics)
print('OK: valores personales y culturales, recuerdos fechados, madurez, ausencias, migración y guardado portable.')

local aggregate=model.summary({{profile={ideology='central',satisfaction=56,awareness=60}},
    {profile={ideology='central',satisfaction=44,awareness=30}},
    {profile={ideology='corona',satisfaction=55,awareness=0}}})
assert(aggregate.support==1 and aggregate.unhappy==1 and aggregate.awareness==30 and aggregate.distribution.central==2)
local empty=model.summary({})
assert(empty.total==0 and empty.support==0 and empty.unhappy==0 and empty.awareness==0)
loadModule('ciencia')
local dialog={}
local ui=loadModule('actas_politicas',{require=function()
    return {showListPrompt=function(title,body,_,choices) dialog={title=title,body=body,choices=choices} end,
        showMessage=function(title,body,_,back) dialog={title=title,body=body,back=back} end}
end})
local function getRoll() return pop.census(reloaded,350,save) end
local returned=false
ui.open(getRoll,function() returned=true end)
assert(dialog.title=='Estado político de la población' and #dialog.choices==3)
for _,c in ipairs(model.currents) do assert(dialog.body:find(c.label,1,true)) end
dialog.choices[1].on_select()
assert(dialog.body:find('Preferencia científica'))
assert(dialog.title==u.name and dialog.body:find('Convicción',1,true) and dialog.body:find('requisa',1,true))
dialog.back()
dialog.choices[#dialog.choices].on_select()
assert(returned)
ui.open(function() return {} end,function() end)
assert(#dialog.choices==1 and dialog.body:find('sin censo',1,true))
print('OK: distribución, apoyo, conciencia, descontento, consulta de fichas y censo vacío.')
