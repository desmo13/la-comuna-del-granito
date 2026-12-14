-- Lua 5.3. Sin una partida abierta ni acceso a DFHack.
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
local foreign=loadmod('exterior')
local fronts=loadmod('frentes')
local army=loadmod('ejercito')
local supply=loadmod('intendencia')
local trade=loadmod('intercambio')
local function setup()
    local s={regime='commune',foreign=foreign.new(),science={done={}}}
    local d=fronts.init(s,0)
    local p={key='c1',name='Corona',civ=1,crown=true,live=true,relation=10}
    local ally={key='c2',name='Aliado',civ=2,friend=true,live=true,relation=67}
    s.foreign.independence,s.foreign.rejectedCrown=0,true
    s.foreign.partners={c1=p,c2=ally}
    d.stock={pop=60,wealth=230000,industry=5,metal=30,food=170,drink=160}
    local log,alerts={},{}
    local e={s=s,d=d,stock=d.stock,day=84,roll={},squads={},sieges={},census={},events=log,alerts=alerts,
        profiles={c1=fronts.profile('MOUNTAIN',3),c2=fronts.profile('PLAINS',5)},
        buildings=function() return {} end,dead=function() return false end,
        log=function(...) log[#log+1]={...} end,alert=function(msg) alerts[#alerts+1]=msg end}
    return e,d,p,ally
end

do
    local e,d,p=setup()
    e.day=83;fronts.review(e);assert(not d.active)
    d.stock.pop=19;e.day=84;fronts.review(e);assert(not d.active)
    d.stock.pop=60;e.day=85;p.recognition=true;fronts.review(e);assert(not d.active)
    e.day=86;p.recognition=nil;fronts.review(e)
    local f=assert(d.active)
    assert(f.phase=='ultimatum' and f.size<=20 and #e.alerts==1)
    fronts.review(e);assert(#e.alerts==1)
    e.day=f.due;fronts.review(e)
    assert(not d.active and e.s.foreign.concession==e.day+84 and #d.history==1)
    e.day=e.day+1;fronts.review(e);assert(not d.active)
    assert(not p.war and not p.front)
end
do
    local e,d,p,ally=setup()
    p.crown=false;p.war=true
    e.profiles.c1=fronts.profile('DARK_FORTRESS',0)
    fronts.review(e);assert(not d.active)
    e.day=85;e.profiles.c1=fronts.profile('DARK_FORTRESS',3)
    fronts.review(e);assert(d.active.kind=='Frontera')
    fronts.decide(e,'rechazar')
    assert(foreign.blocked(e.s.foreign,p,e.day))
    fronts.allies(e,ally);assert(fronts.aid(e,d.active)==6 and ally.relation==62)
    ally.embargo=true;assert(fronts.aid(e,d.active)==0)
    fronts.mobilize(e,false);fronts.mobilize(e,true);assert(d.general and d.economy)
    local n=trade.balance(e.s,d.stock).food.minimum
    fronts.decide(e,'tregua');assert(not d.economy and not d.general and not fronts.conflict(d))
    assert(n>trade.balance(e.s,d.stock).food.minimum)
    fronts.decide(e,'paz');assert(d.peace.c1==e.day+336 and not p.front and p.war)
    assert(foreign.blocked(e.s.foreign,p,e.day))
end
do
    local e,d,p=setup()
    local a=e.profiles.c1
    local pressure,size,gap=fronts.pressure(d,p,a)
    local seen={total=10,armored=7,creatures=3,experience=9,discipline=7}
    assert(fronts.profile('FOREST',1,seen).seen==seen)
    assert(fronts.profile('OTRA',2).name=='Otra civilización')
    d.stock.wealth,d.stock.industry,d.stock.metal=0,0,0
    local x,y,z=fronts.pressure(d,p,a)
    assert(x<pressure and y<size and z>gap)
    for pop=20,360 do
        d.stock.pop=pop
        local score,amount,delay=fronts.pressure(d,p,a)
        assert(score<=100 and amount<=pop//3 and delay>=84)
    end
end
for _,strong in ipairs{true,false} do
    local e,d=setup()
    fronts.review(e);fronts.decide(e,'rechazar')
    d.ready,d.deployed=strong and 90 or 0,strong and 20 or 0
    for _=1,3 do e.day=d.active.due;fronts.review(e) end
    assert(not d.active and #d.history[1].parts==3 and d.deaths==0)
    assert(strong and d.standing>0 or not strong and d.standing<0)
    assert(not next(d.native) and (strong or e.s.foreign.concession==e.day+168))
end
print('OK · Protección inicial, presión, tregua, aliados, paz, reservas y desenlaces de campaña.')
local function soldier(id)
    return {id=id,hf=100+id,name='Ciudadano '..id,leadership=5,satisfaction=70,mood=5,skill=6,exhaustion=0,
        wounded=false,combat=-1,volunteer=true,command=id==1}
end
do
    local e,d=setup()
    fronts.review(e);fronts.decide(e,'rechazar')
    e.s.charter={system='anarquia',laws={servicio=true}}
    for i=1,5 do e.roll[i]={id=i,profile={satisfaction=i<=2 and 80 or 10,ideology='consejos'}} end
    fronts.mobilize(e,false);assert(not d.general)
    e.roll[3].profile.satisfaction=70;fronts.mobilize(e,false);assert(d.general)
    local v=soldier(1)
    local q=army.squad(d,5)
    v.volunteer=false;assert(not army.eligible(e.s,v,q))
    v.duty=true;assert(army.eligible(e.s,v,q))
    q.kind='reserva';d.general=false;assert(not army.eligible(e.s,v,q))
    d.general=true;assert(army.eligible(e.s,v,q))
    local r=army.ensure(d,v)
    local high,base=army.readiness(r,v,v)
    v.protected,v.uniform,v.pack=true,true,true
    local _,equipped=army.readiness(r,v,v)
    assert(equipped-base==15 and equipped<100)
    v.exhaustion=2600;r.grief=12
    local low=army.readiness(r,v,v)
    assert(low<high)
    v.wounded=true;local _,zero=army.readiness(r,v,v);assert(zero==0)
    assert(fronts.opinion(d,1,'anarquia')<fronts.opinion(d,2,'central'))
end
do
    local e,d=setup()
    local a,b=soldier(1),soldier(2)
    e.census={['1']=a,['2']=b,['3']=soldier(3)}
    local q={id=5,name='Plantilla',members={a,b}}
    e.squads={q}
    local siege={id=7,name='Uno',civ=1,total=5}
    local other={id=8,name='Dos',civ=2,total=2}
    e.sieges={['7']=siege}
    local assets={['3']={id=3,name='Cama',x=1,y=4,z=9}}
    e.buildings=function() return assets end
    assert(army.service(e) and not army.service(e) and #e.alerts==1)
    assert(not d.active and d.deployed==2)
    local r=d.records['1']
    assert(r.service==1 and not r.engagements)
    a.combat=15;e.day=85;e.sieges['8']=other;army.service(e)
    e.day=86;e.sieges['7']=nil;assets={};a.combat=-1;army.service(e)
    assert(r.engagements==1 and #d.damage==0 and #d.reports==1)
    q.members={a};e.census['2']=nil;e.census['3']=nil
    e.dead=function(id) return id==2 end
    e.day=87;e.sieges={};army.service(e)
    assert(d.lost['2'] and d.missing['3'] and d.deaths==1 and d.damage[1].name=='Cama')
    assert(r.grief==7 and d.lastSiege==87 and #d.reports==2 and #e.alerts==2)
    army.honor(e,d.records['2']);army.honor(e,d.records['2']);assert(r.grief==3)
    army.honor(e,r);assert(r.medal==87)
    e.day=88;e.census['3']=soldier(3);army.service(e)
    assert(not next(d.missing) and not d.population and d.deaths==1)
    army.battle(e.s,88,31,{a},false);army.battle(e.s,88,31,{a},false)
    assert(r.battles==1)
    local group=army.squad(d,5)
    group.kind='profesional';group.practice=7
    army.muster(e,false);assert(d.deployed==0 and group.practice==7)
    a.training=true
    for day=89,95 do e.day=day;army.service(e) end
    assert(group.practice==0 and r.training==7 and d.deployed==1)
end
print('OK · Voto, servicio, moral, instrucción, censo, bajas, funerales y dos oleadas solapadas.')
do
    local e,d=setup()
    for _,lot in ipairs(supply.lots) do
        local x={[lot.material]=1}
        e.s.science.done[lot.tech]=nil
        assert(not supply.spec(e.s,lot,x,false,3,true))
        e.s.science.done[lot.tech]=13
        assert(not supply.spec(e.s,lot,x,true,3,true))
        assert(not supply.spec(e.s,lot,{},false,3,true))
        assert(not supply.spec(e.s,lot,x,false,nil,true))
        local order=assert(supply.spec(e.s,lot,x,false,3,true))
        assert(order.workshop_id==3 and order.amount_total==1 and order.job==lot.job)
    end
    assert(not supply.restore({name='Puente'}))
    assert(supply.restore({name='Cama'}).job=='ConstructBed')
    d.economy=true
    assert(supply.plan('industria',d,1)<0 and supply.plan('sanidad',d,2)>supply.plan('metal',d,2))
    assert(not supply.spec(e.s,supply.lots[1],{cloth=1},false,3,false))
end
print('OK · Intendencia, requisitos, existencias, prioridad y exclusión de duplicados.')

do
    local e,d,p=setup()
    local baseline=fronts.difficulty(d)
    assert(baseline.factor==100)
    fronts.configure(e,1)
    e.day=420
    fronts.review(e)
    assert(not d.active)
    e.day=421
    fronts.configure(e,2)
    local _,small=fronts.pressure(d,p,e.profiles.c1)
    d.stock.pop=34
    fronts.review(e)
    assert(not d.active)
    d.stock.pop=60
    fronts.configure(e,4)
    local _,large=fronts.pressure(d,p,e.profiles.c1)
    assert(small<large)
    e.day=422
    fronts.review(e)
    local f=assert(d.active)
    fronts.configure(e,1)
    assert(f==d.active and f.size==large)
    for _,key in ipairs{'ORCO','RATA','UMBRIO','KOBOLD','SAURIO'} do
        local code='CG19_'..key
        local a=fronts.profile(code,2)
        local b=fronts.profile(code,2,nil,{metals=8,pack=2,mounts=3})
        assert(a.name~='Otra civilización' and b.weight==a.weight+3 and not b.seen)
    end
    assert(fronts.profile('EVIL',1).name=='Goblins')
    local w,v=setup()
    v.lastSiege=83
    fronts.review(w)
    assert(not v.active)
    w.day=167
    fronts.review(w)
    assert(v.active)
end
do
    local e,d=setup()
    d.staff={1,2}
    e.operators={['1']={name='Urist',free=true},['2']={name='Nina',free=true}}
    e.civil={wounded=3}
    e.stock.wood,e.stock.leather=6,3
    d.deployed=8
    local count=0
    local function submit(ctx,lot)
        count=count+1
        return lot.key,true
    end
    assert(supply.coordinate(e,submit):find('desactivada'))
    d.automatic=true
    assert(supply.coordinate(e,submit):find('Investiga'))
    e.s.science.done.socorro=20
    assert(supply.coordinate(e,submit):find('Construye'))
    e.post=45
    e.operators['1'].free=false
    assert(supply.coordinate(e,submit):find('responsable'))
    e.s.science.done.relevo=40
    assert(supply.coordinate(e,submit)=='Nina · sanidad' and count==1)
    supply.coordinate(e,submit)
    assert(count==1)
    e.day=85
    e.stock.wood=5
    assert(supply.coordinate(e,submit):find('troncos'))
    e.stock.splints=3
    assert(supply.coordinate(e,submit)=='Nina · mochila' and count==2)
    e.operators['1'].free=true
    e.day=86
    assert(supply.duty(e).name=='Urist')
    e.stock.packs=2
    assert(supply.coordinate(e,submit):find('cubiertas') and count==2)
end
print('OK · Configuración, perfiles, recuperación tras asedio, turnos y reservas de socorro.')
