-- Ejecutar desde la raíz con Lua 5.3. No toca una partida.
local modules={}
local function module(name,extra)
    local env=setmetatable(extra or {},{__index=_G})
    env.reqscript=function(k) return assert(modules[k],k) end
    local path='internal/comuna/'..name
    assert(loadfile('comuna_del_granito/scripts_modactive/'..path..'.lua','t',env))()
    modules[path]=env
    return env
end
local law=module('constitucion')
local sci=module('ciencia')
local campaign=module('campaign')
local plan=module('quinquenio')
local a=module('archivo')
local f=module('facciones')
local function citizen(id,key,support)
    return {id=id,hf=id+100,name='Votante '..id,leadership=id,profile={
        ideology=key,satisfaction=support,signals={mood=4},awareness=60,conviction=50}}
end
local roll={citizen(1,'consejos',62),citizen(2,'central',55),citizen(3,'central',55),
    citizen(4,'reforma',45),citizen(5,'apolitico',50)}
local s=campaign.newCampaign()
assert(not f.convene(s,0))
s.regime,s.local_editions='commune',1
assert(law.found(s,'central',1,roll) and s.charter.system=='central')
assert(f.convene(s,2) and not f.convene(s,3))
local g=f.organize(s,roll,2)
assert(g.groups.central.leader==3 and not g.affiliation['5'])
roll[5].profile.satisfaction=30
g=f.organize(s,roll,3)
assert(g.affiliation['5']=='abasto' and g.groups.abasto.change==1)
roll[5].profile.satisfaction=44
assert(f.organize(s,roll,4).affiliation['5']=='abasto')
roll[5].profile.satisfaction=62
assert(not f.organize(s,roll,5).groups.abasto)
assert(f.terms(s,5,'central','consejos')=='autonomia')
assert(f.agree(s,5,'central','consejos') and not f.agree(s,5,'central','reforma'))
assert(s.charter.bill.pact and law.count(s,roll,{}).votes[2])
local _,r=f.elect(s,5,roll,roll[3],false,function() return true end,function() return false end)
assert(r.yes==3 and r.pass and s.secretariat.id==3)
assert(not f.confidence(s,5,roll))
assert(f.evaluate(s,5,roll) and not f.evaluate(s,5,roll))
s.science=sci.new()
s.planning={history={},draft=plan.goals()}
s.planning.draft.campo.target=30
assert(plan.approve(s.planning,s.regime,5))
assert(not f.motion(s,5,roll,'research','turnos'))
assert(f.motion(s,5,roll,'research','series').pass and s.science.work.series.priority==3)
assert(not f.motion(s,5,roll,'research','silos'))
assert(f.motion(s,5,roll,'economy','campo').pass and s.planning.active.goals.campo.priority==3)
for _,v in ipairs(roll) do v.profile.satisfaction=10 end
local vote=f.confidence(s,6,roll)
assert(vote.seats==6 and not vote.pass and not s.secretariat and not f.confidence(s,6,roll))
assert(f.convene(s,336) and not s.congress.pact and not s.congress.evaluation)
local function yes(v) return v.id<=3 end
s.unions={minas={members={4,5},rep=4}}
s.charter.system='consejos'
assert(not law.scrutinize(s,roll,yes).pass)
s.charter.system='anarquia'
assert(law.scrutinize(s,roll,yes).pass)
s.charter.system='reforma'
assert(law.scrutinize(s,roll,yes).pass)
print('OK: afiliación, portavoces, acuerdos, cuatro constituciones, prioridades, mandato y censura.')

local b=a.new()
s.charter.history={{day=7,key='prensa',pass=true,yes=4,total=5,forVotes=4,seats=5}}
a.sync(b,s)
a.sync(b,s)
assert(#b.events==3 and b.events[2].kind=='ley')
local p=s.planning.active
for i=1,5 do p.years[i]={year=i,verdict='Favorable',balance=100,output=100,days=336,hardDays=0,foodDays=0,drinkDays=0} end
plan.archive(s.planning)
a.sync(b,s)
a.sync(b,s)
assert(#b.events==9 and b.events[9].day==1685 and b.plans==1)
a.discovery(b,sci.projects.series,{authors=roll,day=1686})
assert(a.mentions(b.events[10],nil,102))
local stock={food=1,drink=7,pop=5,foodLow=true,drinkLow=false,hungry=0,thirsty=0}
a.shortage(b,1686,stock)
a.shortage(b,1687,stock)
assert(#b.events==11 and b.crises.food==1686)
stock.food,stock.foodLow=6,false
a.shortage(b,1688,stock)
assert(#b.events==12 and not b.crises.food)
a.add(b,1689,'huelga','Paro minero','Tres días.')
local n=a.issue(b,s,1689,roll[2],roll)
assert(n.articles[1].ref==9 and not n.free and #n.articles==13)
assert(n.articles[13].title:match('Parte'))
s.charter.laws.prensa=true
a.add(b,1690,'huelga','Paro minero','Tres días.')
a.add(b,1691,'plan','Objetivo cumplido','Alimentación.')
s.local_editions=2
local second=a.issue(b,s,1691,roll[1],roll)
assert(second.free and second.comment and second.articles[1].ref==14 and #second.articles==2)
assert(not b.issues[1].comment and b.issues[1].author.id==2)
s.local_editions=3
local empty=a.issue(b,s,1692,nil,roll)
assert(not empty.articles[1].ref and #b.events==15 and not empty.author)
local status={metal='Falta mena disponible',industria='Falta un taller apto terminado'}
assert(a.supplyReport(b,1692,1,plan.sectors,{},status) and b.events[16].kind=='material')
assert(not a.supplyReport(b,1693,1,plan.sectors,status,status) and #b.events==16)
assert(not a.issue(b,s,1693,nil,roll) and #b.issues==3)
print('OK: actas sin duplicados, cinco balances, crisis, autoría, portada, libertad de prensa y tirada sin novedades.')

local function vector(t)
    local v={}
    for i,x in ipairs(t) do v[i-1]=x end
    return setmetatable(v,{__len=function() return #t end})
end
local world={status={reports=vector({})},history={event_collections={all=vector({})}}}
local inhabitants={{id=1,hist_figure_id=101},{id=2,hist_figure_id=102},{id=3,hist_figure_id=103}}
local native={global={world=world,plotinfo={site_id=11,group_id=22}},unit={find=function(id) return {dead=id==1} end},
    announcement_type={'MIGRANT_ARRIVAL','BIRTH_CITIZEN','D_NO_MIGRANT_ARRIVAL'},
    battle_outcome_type={ATTACKER_WON=0,DEFENDER_WON=1},
    history_event_collection_battlest={is_instance=function() return true end}}
local hack={units={getCitizens=function() return inhabitants end,isAlive=function() return true end,
    isDead=function(u) return u.dead end},translation={translateName=function() return '' end},df2utf=function(v) return v end}
modules['internal/comuna/tribuna']={name=function(u) return 'Habitante '..u.id end}
local obs=module('cronista',{df=native,dfhack=hack})
local h=a.new()
obs.observe(s,h,10,stock)
assert(#h.events==0)
inhabitants={inhabitants[3],{id=4,birth_year=0,birth_time=13200,hist_figure_id=104}}
world.status.reports=vector({{id=1,type=1,year=0,time=13200,flags={}},{id=2,type=2,year=0,time=13200,flags={}},
    {id=3,type=3,year=0,time=13200,flags={}}})
local battle={id=5,end_year=0,end_seconds=13200,outcome=0,attacker_hf={103},attacker_squad_sites={},attacker_civ={}}
world.history.event_collections.all=vector({battle})
obs.observe(s,h,11,stock)
obs.observe(s,h,11,stock)
obs.observe(s,h,12,stock)
assert(#h.events==4 and h.events[1].people[1].id==1 and h.events[2].kind=='llegada')
assert(h.events[3].people[1].id==4 and h.events[4].kind=='victoria')
battle.outcome=-1
assert(not obs.victory(battle,11,22,{}))
battle.outcome=0
assert(not obs.victory(battle,11,22,{}))
battle.defender_hf={104}
battle.defender_squad_sites={11}
battle.defender_civ={}
assert(obs.victory(battle,11,22,{[104]={id=4}},true)[1].id==4)
print('OK: nacimiento, llegada, muerte confirmada, ausente vivo y victoria vinculada a la fortaleza.')
