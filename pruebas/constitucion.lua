local function module(name,env)
    env=setmetatable(env or {},{__index=_G})
    assert(loadfile('comuna_del_granito/scripts_modactive/internal/comuna/'..name..'.lua','t',env))()
    return env
end
local m=module('constitucion')
local campaign=module('campaign')
local function citizen(id,party)
    return {id=id,name='Votante '..id,profile={signals={mood=3},ideology=party,
        conviction=100,awareness=60,satisfaction=50}}
end
local all={citizen(1,'consejos'),citizen(2,'consejos'),citizen(3,'consejos')}
local opposed={citizen(1,'corona'),citizen(2,'corona'),citizen(3,'corona')}
local s=campaign.newCampaign()
assert(not m.found(s,'central',1,all))
s.regime='commune'
assert(not m.found(s,'central',1,{}))
assert(m.found(s,'central',1,all) and s.charter.system=='consejos')
assert(not m.found(s,'central',1,opposed))
assert(#m.laws==9 and m.propose(s,'jornada',3) and not m.propose(s,'culto',3))
assert(not m.resolve(s,30,all,{}))
assert(m.debate(s,'sindicatos',31) and not m.debate(s,'publica',31))
assert(s.charter.bill.due==40 and not m.resolve(s,39,all,{}))
assert(m.resolve(s,40,all,{}).pass and m.active(s,'jornada'))
assert(m.propose(s,'jornada',41) and s.charter.bill.repeal)
assert(m.debate(s,'publica',41) and m.resolve(s,48,opposed,{}).pass)
assert(not m.active(s,'jornada') and #s.charter.history==2)
local roll={all[1],all[2],all[3],citizen(4,'corona'),citizen(5,'corona')}
s.unions={minas={members={1,4},rep=4},metal={members={2,3,5},rep=2}}
assert(m.propose(s,'jornada',49) and m.debate(s,'publica',49))
local r=m.count(s,roll,{})
assert(r.yes==3 and r.sy==1 and not r.pass)
s.unions.minas.rep=1
assert(m.count(s,roll,{}).pass)
s.charter.system='central'
s.secretariat={id=5}
assert(not m.count(s,roll,{}).pass)
s.secretariat.id=1
assert(m.count(s,roll,{}).forVotes==4)
s.charter.system='anarquia'
assert(m.count(s,roll,{}).pass)
roll[6]=citizen(6,'corona')
assert(not m.count(s,roll,{}).pass)
s.charter.system='reforma'
s.unions={}
for _,v in ipairs(roll) do v.profile.ideology='central' end
for i=1,4 do roll[i].profile.signals.mood=1 end
r=m.resolve(s,56,roll,{})
assert(r.yes==4 and r.forVotes==6 and r.pass)
for _,key in ipairs(m.order) do
    local x=campaign.newCampaign()
    x.regime='commune'
    x.local_editions=1
    assert(m.found(x,key,1,{citizen(1,key)}))
    campaign.electSecretary(x,9,all[1],all,nil,function() return true end)
    local finish=9+m.systems[key].term
    x.charter.laws.mandato=true
    assert(x.secretariat.until_season==finish)
    x.secretariat=nil
    campaign.electSecretary(x,finish,all[1],all,nil,function() return true end)
    assert(x.secretariat.until_season==finish+2)
    x.charter.laws.prensa=true
    assert(m.propose(x,'bienes',9) and m.debate(x,'publica',9))
    campaign.printEdition(x,10)
    assert(x.charter.bill.due==9+m.systems[key].days-2 and x.inquiry.status=='public')
end
local plan=module('quinquenio')
local orders=module('ordenes_plan',{reqscript=function(k) return k:find('quinquenio') and plan or {} end})
local goals=plan.goals()
goals.milicia.auto,goals.milicia.target=true,100
goals.metal.auto,goals.metal.target=true,100
local blocked=orders.dispatch({start=0,goals=goals},{years={}},0,{foodLow=true},{},false,{servicio=true,reparto=true})
assert(blocked.metal:find('escasez') and blocked.milicia:find('manuales'))
print('Constitución, debates, sindicatos, mandatos y efectos sobre el plan verificados.')
