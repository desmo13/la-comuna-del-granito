local function module(name,env)
    env=setmetatable(env or {},{__index=_G})
    assert(loadfile('comuna_del_granito/scripts_modactive/internal/comuna/'..name..'.lua','t',env))()
    return env
end
local m=module('ciencia')
local function person(i,n)
    local p={id=i,hf=100+i,name='Autor '..i,skills={},logic=0,teach=6}
    for _,b in ipairs(m.branches) do p.skills[b.skill]=n end
    return p
end
local people={person(42,0),person(43,8)}
local d=m.new()
d.hall={id=11}
assert(#m.branches==5 and m.slots(d,2)==2)
assert(not m.request(d,'ritmo',3) and not m.request(d,'inexistente',2))
assert(not m.request(d,'silos',nil) and not m.request(d,'series',2.1))
assert(m.request(d,'silos',2) and m.request(d,'series',2))
local roll={{profile={ideology='central'}},{profile={ideology='anarquia'}}}
local state={charter={system='central',laws={}}}
d.agenda=m.agenda(state,roll,false)
assert(m.current(d).key=='series')
state.charter.system='anarquia'
d.agenda=m.agenda(state,roll,false)
assert(m.current(d).key=='silos')
state.charter.system='consejos'
state.unions={campo={claim={kind='ciencia',project='silos',agreed=true}}}
state.charter.laws.autonomia=true
d.agenda=m.agenda(state,roll,false)
assert(d.agenda.petitions.silos==120 and m.current(d).key=='silos')
state.unions=nil
d.agenda=m.agenda(state,{{profile={ideology='apolitico'}}},false)
assert(m.current(d).key=='silos')
state.planning={active={goals={metal={target=5,priority=3}}}}
d.agenda=m.agenda(state,roll,false)
assert(m.current(d).key=='series')
assert(m.request(d,'series',3))
assert(m.favored(d,'central') and not m.favored(d,'apolitico'))
state.charter.laws.reparto=true
d.agenda=m.agenda(state,roll,true)
assert(m.current(d).key=='silos')
assert(m.request(d,'silos',0) and m.current(d).key=='series')
local found=0
local function announce(p,r)
    found=found+1
    assert(r.key==p.key and d.done[p.key]==r.day)
end
assert(not m.step(d,100,0,people,1,announce))
assert(not m.step(d,200,1,{},1,announce))
assert(not m.step(d,300,1,people,1,announce))
assert(m.step(d,400,2,people,1,announce))
assert(d.work.series.study==240 and d.work.silos.study==0)
assert(not m.step(d,401,1,people,1,announce))
assert(not m.step(d,700,1,people,1,announce))
people[1].stressed=true
assert(m.step(d,800,1,people,1,announce))
assert(d.work.series.study==290)
people[1].stressed=nil
assert(m.request(d,'series',0))
assert(not m.specimen(d,'ConstructBin',850,7))
assert(not m.step(d,900,2,people,1,announce))
assert(d.work.series.study==290 and found==0)
assert(m.request(d,'series',3))
for i=10,30 do m.step(d,100*i,2,people,2,announce) end
assert(found==0 and d.work.series.study==m.projects.series.cost)
assert(m.specimen(d,'ConstructBin',3090,7)=='series')
assert(not m.specimen(d,'ConstructBin',3090,7))
m.step(d,3100,1,people,2,announce)
assert(found==1 and not m.request(d,'series',3))
assert(#d.history[1].authors==2 and d.history[1].authors[1].hf==143)
assert(d.history[1].authors[1].ticks>0)
d=m.new()
d.hall={id=11}
assert(m.petition(d,'minas')=='series')
local councils=module('consejos')
local members={minas={{id=1,skill=1,ideology='central',conviction=80,support=70,
    mood=3,comfort=0,awareness=60}}}
local book={}
local function tick(i) return councils.tick(book,i,members,nil,function() end,false,d,m.petition) end
tick(1);tick(15)
local g=book.minas
assert(g.claim.kind=='ciencia' and g.claim.project=='series')
assert(councils.negotiate(g,15,'pacto'))
d.done.series=16
tick(16);tick(17)
assert(tick(18)[1]>0 and not g.claim and not g.stop)
assert(m.petition(d,'minas')=='carbon')

-- Recorre el grafo sin forzar requisitos ni falsificar el registro.
local full,clock=m.new(),0
local size=0
for _,b in ipairs(m.branches) do
    assert(#b.nodes==3)
    for _,k in ipairs(b.nodes) do
        size=size+1
        local p=m.projects[k]
        assert(p.branch==b.key and p.cost>0 and p.count>0 and m.recipes[p.prototype])
        if p.reserve then assert(m.recipes[p.reserve]) end
    end
end
assert(size==15)
local military=m.new()
military.hall={id=5}
assert(not m.request(military,'intendencia',1))
military.done.censo=1
assert(m.petition(military,'milicia')=='intendencia')
assert(m.request(military,'intendencia',2))
assert(not m.request(military,'relevo',3))
local vote=m.agenda({defense={general=true},planning={active={goals={milicia={target=5,priority=3}}}}},roll,false)
assert(vote.branches.defensa.votes==1 and vote.branches.defensa.level==3)
for n=1,size do
    local nextKey
    for id,p in pairs(m.projects) do
        if not full.done[id] and not m.missing(full,p) then nextKey=id;break end
    end
    assert(nextKey and m.request(full,nextKey,2),'Requisitos circulares')
    local p=m.projects[nextKey]
    for j=1,p.count do assert(m.specimen(full,m.recipes[p.prototype][1],clock,j)) end
    for t=1,p.cost//100+2 do
        clock=clock+100
        m.step(full,clock,2,people,clock//1200,function() end)
        if full.done[nextKey] then break end
    end
    assert(full.done[nextKey] and #full.history==n)
end
assert(not next(full.work) and not m.petition(full,'minas'))
local plan=module('quinquenio')
local book2={history={},remaining=2,draft=plan.goals()}
book2.draft.ciencia.target=3
assert(not plan.approve(book2,'commune',1))
book2.draft.ciencia.target=2
book2.draft.ciencia.auto=true
assert(not plan.approve(book2,'commune',1))
book2.draft.ciencia.auto=false
assert(plan.approve(book2,'commune',1))
print('OK: 15 proyectos, costes, tiempo, pausa, prioridades, autoría, constitución, escasez y pactos científicos.')

local jobs,orders={},{}
local raw={job_type={},workshop_type={[0]='Carpenters'},building_type={Workshop=1},
    global={world={manager_orders={all=orders},jobs={list=jobs},buildings={all={
        {id=31,jobs={},getType=function() return 1 end,getSubtype=function() return 0 end,
         getBuildStage=function() return 1 end,getMaxBuildStage=function() return 1 end}
    }}}}}
raw.global.world.buildings.other={WORKSHOP_ANY=raw.global.world.buildings.all,FURNACE_ANY={}}
local stock={wood=1}
local submitted={}
local lab=module('laboratorio',{df=raw,require=function() return {listpairs=ipairs} end,
    reqscript=function(s)
        if s:find('ciencia') then return m end
        if s:find('economia_df') then return {stocks=function() return {wood=stock.wood} end} end
        return {create_orders=function(t) submitted=t end}
    end})
local state={science=m.new()}
stock.wood=30
assert(lab.assemble(state,'censo'):find('Falta el descubrimiento') and #submitted==0)
state.science=full
stock.wood=1
assert(lab.assemble(state,'censo'):find('Falta madera') and #submitted==0)
stock.wood=30
raw.job_type[1]='ConstructTable'
jobs[1]={job_type=1}
assert(lab.assemble(state,'censo'):find('produciendo') and #submitted==0)
jobs[1]=nil
for key,kit in pairs(m.kits) do
    assert(lab.assemble(state,key):find('encargado') and #submitted==#kit.items)
    for i,o in ipairs(submitted) do
        assert(o.id==i and o.job==m.recipes[kit.items[i]][1] and o.amount_total==1 and o.workshop_id==31)
    end
end
-- El motor puede notificar una sola finalización por orden aunque tenga varias tandas.
local hooks={eventType={JOB_COMPLETED=1},onJobCompleted={},enableEvent=function() end}
lab.require=function(name) return name=='plugins.eventful' and hooks or {listpairs=ipairs} end
local repeating=module('laboratorio',{df=raw,reqscript=lab.reqscript,require=lab.require})
repeating.facilities=function() return 1 end
raw.global.cur_year,raw.global.cur_year_tick=23,0
raw.global.world.manager_orders.manager_order_next_id=101
local chain={science=m.new()}
local session=repeating.attach(chain,function() return 0 end,function() end,function() end,function() end)
chain.science.hall={id=11}
chain.science.done.silos=1
raw.job_type[1]='MakeBucket'
assert(m.request(chain.science,'molienda',2) and m.request(chain.science,'censo',3))
repeating.prototype(chain,m.projects.molienda)
local w=chain.science.work.molienda
assert(w.order==101 and submitted[1].amount_total==1)
local finish=hooks.onJobCompleted['comuna_del_granito/academia']
finish({id=1000,job_type=1,order_id=101,completion_timer=12})
assert(w.samples==0)
finish({id=1000,job_type=1,order_id=101,completion_timer=-1})
finish({id=1000,job_type=1,order_id=101,completion_timer=-1})
assert(w.samples==1 and w.follow and chain.science.work.censo.samples==0)
raw.global.world.manager_orders.manager_order_next_id=102
raw.global.cur_year_tick=100
session.tick()
assert(w.order==102 and submitted[1].amount_total==1)
finish({id=1001,job_type=1,order_id=102,completion_timer=-1})
assert(w.samples==2 and not w.follow)
session.close()
assert(not next(hooks.onJobCompleted))
print('OK: muestras unitarias, colisión de prioridades y baja de eventos.')
print('OK: tres recetas de conjunto, bloqueo tecnológico, materiales y encargos duplicados.')
