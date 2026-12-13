-- Lua 5.3 · ejecutar desde la raíz. Sin acceder a una partida.
local mods={}
local function loadmod(name,extra)
    local env=setmetatable(extra or {},{__index=_G})
    env.reqscript=function(k) return assert(mods[k],k) end
    local path='internal/comuna/'..name
    assert(loadfile('comuna_del_granito/scripts_modactive/'..path..'.lua','t',env))()
    mods[path]=env
    return env
end
local law=loadmod('constitucion')
local archive=loadmod('archivo')
local economy=loadmod('quinquenio')
local homes=loadmod('hogares')
local court=loadmod('tribunal')
local admin=loadmod('control')
local crises=loadmod('crisis')
mods['internal/comuna/tribuna']={}
local native=loadmod('justicia_df',{df={crime_type={[4]='Murder'},unit={find=function() end}}})
local function setup(system)
    local s={regime='commune',charter={system=system or 'consejos',term=4,laws={},history={}},
        unions={minas={members={2,3,4},rep=2}},secretariat={id=1,name='Urist 1'},factions={groups={}}}
    local e={s=s,d=court.init(s),people={},roll={},day=10,seat={},events={},alert=function() end}
    e.log=function(k,title,body) table.insert(e.events,{k,title,body}) end
    e.official=function(k) return admin.office(e,k) end
    e.link=function(a,b) if a.id+b.id==7 and (a.id==1 or b.id==1) then return 'familia' end end
    for i=1,8 do
        local v={id=i,name='Urist '..i,hf=100+i,leadership=4,profile={satisfaction=60,conviction=50,ideology='reforma',
            signals={traits={DUTIFULNESS=80,ALTRUISM=80},values={LAW=20,FAIRNESS=20,POWER=0}}}}
        e.people[i]=v
        table.insert(e.roll,v)
    end
    admin.measure(e)
    return e
end
for _,sys in ipairs(law.order) do
    local e=setup(sys)
    local function appoint(k,i) return admin.appoint(e,k,e.people[i]) end
    local msg=appoint('juez',2)
    assert(msg:find(sys=='central' and 'Nombramiento' or 'Votos'))
    appoint('control',3)
    appoint('registro',2)
    assert(not e.d.offices.registro)
    e.people[6].profile.signals.traits={DUTIFULNESS=10,ALTRUISM=5}
    appoint('plan',6)
    local c=e.d.cases[1]
    assert(c.title=='Nepotismo' and #c.documents==2 and c.stage=='sospecha')
    local function act(k,id) return court.act(e,c,k,id) end
    act('juzgar')
    assert(c.stage=='sospecha')
    act('investigar');act('prueba')
    assert(c.submitted==0)
    e.day=c.due
    act('prueba');act('prueba');act('testigo',7)
    assert(not next(c.testimony))
    act('testigo',6);act('acusar');act('juzgar')
    assert(c.stage=='acusacion' and c.testimony['6'])
    act('atenuante');act('juzgar')
    assert(c.stage=='defensa')
    e.day=c.hearing
    act('juzgar');assert(c.stage=='fallo' and not court.restricted(e.s,1))
    act('recurrir');act('revisar')
    assert(c.stage=='recurso')
    appoint('juez',4);act('revisar')
    assert(c.stage=='firme' and court.restricted(e.s,1))
    admin.recall(e,'secretaria')
    assert(not e.s.secretariat)
    act('reparar')
    assert(c.untilDay==e.day+42)
    e.day=c.untilDay
    court.tick(e)
    assert(c.stage=='reintegrado' and not court.restricted(e.s,1))
end
print('OK · cuatro constituciones, recusación, defensa, recurso, revocación y reinserción')
local e=setup()
local a=admin.appoint
a(e,'juez',e.people[2]);a(e,'control',e.people[3])
local c=court.signal(e,'lujo',e.people[1],'Lujo','vivienda','Dormitorio mayor',false)
court.signal(e,'lujo',e.people[1],'Lujo','vivienda','Duplicado',false)
assert(#c.documents==1)
court.act(e,c,'investigar');e.day=c.due
court.act(e,c,'prueba');court.act(e,c,'acusar');court.act(e,c,'impugnar');e.day=c.hearing
court.act(e,c,'juzgar');assert(c.stage=='absuelto')
-- La falta de ratificación puede anular una condena. Ningún instructor puede juzgar.
local f=setup()
a(f,'control',f.people[3])
local x=court.signal(f,'turno',f.people[1],'Reparto','acta','Se altera el turno',true,f.people[5])
court.signal(f,'turno',f.people[1],'Reparto','censo','Cola observada',false)
court.act(f,x,'investigar')
f.day=x.due
a(f,'control',f.people[4])
court.act(f,x,'prueba');court.act(f,x,'acusar')
assert(x.stage=='instruccion')
court.act(f,x,'prueba');court.act(f,x,'acusar');court.act(f,x,'impugnar')
f.day=x.hearing
for _,i in ipairs({3,5,6}) do
    a(f,'juez',f.people[i]);court.act(f,x,'juzgar');assert(x.stage=='defensa')
end
a(f,'juez',f.people[2]);court.act(f,x,'juzgar');court.act(f,x,'recurrir')
a(f,'juez',f.people[7]);court.act(f,x,'revisar')
assert(x.stage=='absuelto' and not court.restricted(f.s,1))
local before=#e.events
local r={id=7,site=2,mode=4,event_year=100,flags={discovered=false,sentenced=false},witnesses={}}
assert(#native.records({r},2)==0)
r.flags.discovered=true
assert(#native.records({r},1)==0)
r.witnesses={{witness_id=3,reported_year=101,accused_id=4}}
court.import(e,native.records({r},2));court.import(e,native.records({r},2))
assert(#e.events==before+1 and not e.d.native['7'].accused)
r.flags.sentenced=true;r.punishment={prison_time=2,flags={}}
court.import(e,native.records({r},2))
assert(#e.events==before+2 and #e.d.cases==1 and e.d.native['7'].resolved)
assert(e.d.native['7'].witnesses[1].person.id==3)
print('OK · absolución, registros nativos visibles, testigos y resolución sin duplicar la causa')
e=setup()
local function priority(queue,rooms) return admin.priority(e,queue,rooms) end
e.people[1].profile.signals={traits={DUTIFULNESS=0,ALTRUISM=0},values={POWER=50,FAIRNESS=-50,LAW=-50}}
local rows={{id=1,adult=true,mood=5},{id=5,adult=true,mood=0,protected=true,newcomer=true}}
local function allocate()
    local winner
    homes.assign(rows,{{id=11,score=20}},{house=true,welcome=true,priority=priority},function(p) winner=p.id;return true end)
    return winner
end
assert(allocate()==5 and #e.d.cases==0)
rows[2].protected=false
e.s.charter.laws.acogida=true
assert(allocate()==1 and #e.d.cases[1].documents==3)
assert(select(2,crises.reform(e,'turnos'))==nil)
a(e,'control',e.people[3])
assert(select(2,crises.reform(e,'turnos')))
assert(allocate()==5)
e.s.secretariat.promise={key='prensa',start=1,due=11}
e.rows={}
e.day=11;admin.daily(e);admin.daily(e)
assert(#e.d.cases==2 and #e.d.samples==1)
local plan={number=1,goals=economy.goals()}
plan.goals.campo.target=40
admin.audit(e,plan,{days=40,hardDays=12,balance=30,totals={campo=10}})
assert(e.d.alert and e.d.reports[1].text:find('10 de 40'))
assert(admin.audit(e,plan,{days=1}):find('Próxima'))
admin.publish(e);admin.publish(e);assert(#e.d.reports==2)
print('OK · turno de vivienda, protección, ley de acogida, compromisos, auditoría y parte único')
for _,kind in ipairs({'protesta','confianza','poder','corona','constitucion','choque','escandalo','escision','dimision','reforma'}) do
    e=setup()
    local x=e.d.stats
    if kind=='protesta' then e.s.unions.minas.stop={};e.s.unions.minas.claim={};x.confianza=45
    elseif kind=='confianza' or kind=='dimision' then
        x.confianza=22
        if kind=='dimision' then e.people[1].profile.satisfaction=30 end
    elseif kind=='poder' then x.poder=85
    elseif kind=='corona' then e.s.factions.groups.corona={influence=40,support=35};x.confianza=43
    elseif kind=='constitucion' then e.d.open=1
    elseif kind=='choque' then a(e,'juez',e.people[2]);e.d.open=1;x.independencia=20
    elseif kind=='escandalo' then x.corrupcion=30
    elseif kind=='escision' then e.s.factions.groups={central={influence=30,support=40},consejos={influence=40,support=30}}
    elseif kind=='reforma' then e.s.factions.groups.reforma={influence=55,support=90};x.apertura=25 end
    crises.daily(e)
    if not e.d.pending.kind then
        e.day=e.day+(kind=='constitucion' and 28 or kind=='poder' and 21 or 7)
        if kind~='poder' then x.poder=40 end
        crises.daily(e)
    end
    assert(e.d.pending.kind==kind,kind..' / '..tostring(e.d.pending.kind))
    if kind=='protesta' then crises.resolve(e,'ley');assert(e.s.charter.bill.hearing=='sindicatos')
    elseif kind=='dimision' then crises.resolve(e,'dimision');assert(not e.s.secretariat)
    elseif kind=='poder' then e.day=e.day+14;crises.daily(e);assert(e.d.stoppage==e.day+14)
    elseif kind=='reforma' then crises.resolve(e,'abierta');assert(e.d.reforms.abierta)
    else crises.resolve(e,'congreso') end
    assert(not e.d.pending.kind and #e.d.crises==1)
end
print('OK · diez causas políticas y alternativas con consecuencias')
e=setup()
e.s.charter.laws.jornada=true
e.rows={{id=1,room={id=11,score=50},adult=true,missing=0,unmet=0,needs=1,mood=0},
    {id=2,room={id=12,score=8},adult=true,missing=0,unmet=0,needs=1,mood=4},
    {id=3,adult=true,missing=1,unmet=1,needs=1,mood=2}}
e.s.welfare={leave={}}
for day=10,100 do
    e.day=day;e.s.welfare.day=day
    admin.daily(e)
    if day==15 then assert(#e.d.cases==0) end
    if day==16 then assert(#e.d.cases==1 and e.d.stats.corrupcion==0) end
end
assert(#e.d.samples==12 and e.d.homeless==1 and e.d.median==8 and e.d.gaps.jornada==1)
assert(e.d.stats.igualdad<100 and e.d.stats.poder==100)
print('OK · privilegios sostenidos, permisos por verificar y serie acotada de doce semanas')
