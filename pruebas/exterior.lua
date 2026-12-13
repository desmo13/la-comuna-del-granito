-- Ejecutar con Lua 5.3 desde la raíz del repositorio.
local modules={}
local function loadmod(name)
    local env=setmetatable({},{__index=_G})
    env.reqscript=function(k) return assert(modules[k],k) end
    local path='internal/comuna/'..name
    assert(loadfile('comuna_del_granito/scripts_modactive/'..path..'.lua','t',env))()
    modules[path]=env
    return env
end
local m,t,ui=loadmod('exterior'),loadmod('intercambio'),loadmod('tablero')
local d=m.new()
local s={foreign=d,science={done={}},charter={laws={}},regime='colony'}
local log={}
local function emit(kind,title,body)
    assert(kind and title and body)
    log[#log+1]=title
end
local rows={{key='c1',civ=1,crown=true,name='Reino'},{key='c2',civ=2,name='Islas'},
    {key='c2s3',civ=2,site=3,parent='c2',name='Puerto'}}
m.contacts(d,rows,0,emit)
local king,p,q=d.partners.c1,d.partners.c2,d.partners.c2s3
assert(not d.auto and not d.reception and not d.asylum)
local function act(target,k,day) return m.act(s,target,k,day or 1,emit) end
assert(not act(p,'science') and act(p,'friend') and act(p,'science'))
assert(not act(p,'recognition') and act(q,'trade') and m.agreement(d,p,'trade',1))
assert(act(q,'mission') and not act(q,'mission',84) and act(q,'mission',85))
s.regime='commune'
m.review(s,2,emit)
assert(king.relation==30 and s.science.cooperation and act(p,'recognition',2))
m.review(s,8,emit)
assert(d.recognized==1 and not next(d.cases))
m.review(s,9,emit)
assert(d.cases['c1:corona'].due==23)
assert(m.decide(s,'c1:corona',true,10,emit) and d.concession==94)
assert(m.opinion(d,42,'reforma',11)>m.opinion(d,42,'central',11))
m.review(s,11,emit)
assert(not next(d.cases))
assert(act(p,'trade',12) and act(p,'embargo',12))
m.review(s,13,emit)
assert(m.blocked(d,q,13) and not s.science.cooperation)
assert(m.decide(s,'c2:disputa',true,13,emit) and not p.embargo)
assert(act(q,'embargo',14))
m.review(s,28,emit)
assert(not q.trade and q.freeze==70 and not next(d.cases))
rows[2].war=true
m.contacts(d,rows,30,emit)
m.review(s,30,emit)
assert(d.war and d.cases['c2:crisis'] and m.blocked(d,q,30))
local census={{id=1,arrival=-1,name='Fundador'},{id=9,arrival=30,name='Migrant',housed=true}}
m.welcome(s,census,30,emit)
assert(not d.people['1'] and not m.eligible(s,9) and d.people['9'].refugee)
assert(m.admit(s,9,30,true,emit) and not m.admit(s,9,30,false,emit))
local r=d.people['9']
m.welcome(s,census,30,emit)
assert(r.progress==1 and r.protected)
s.charter.laws.acogida=true
d.reception=true
for day=31,43 do m.welcome(s,census,day,emit) end
assert(r.progress==53 and m.admit(s,9,43,false,emit) and m.eligible(s,9))
assert(m.decide(s,'c2:crisis',true,43,emit) and d.corridor==127)
rows[2].war=false
m.contacts(d,rows,44,emit)
m.review(s,44,emit)
assert(s.science.cooperation and not d.war)
m.welcome(s,{{id=11,name='Urist',arrival=44,hard=true}},44,emit)
assert(not r.present and d.people['11'].protected and d.people['11'].progress==1)
local plan={start=1,number=1,goals={campo={target=30,priority=2}}}
s.planning={active=plan}
s.science.done.raciones=12
d.floor.wood=9
local counts=t.balance(s,{pop=5,wood=13,food=30,drink=10,drinkLow=true})
assert(counts.wood.surplus==4 and counts.food.minimum==20 and counts.drink.need==6)
assert(t.allowed(d,{p},50))
d.auto,d.enabled.wood,d.limit=true,true,4
assert(t.allowed(d,{p,king},50) and t.allowed(d,{},50) and not t.allowed(d,{p},50))
local list={{kind='wood',size=2,id=5},{kind='wood',size=3,id=8,requested=true},{kind='wood',size=1,id=3}}
local marked={}
local function mark(i) marked[#marked+1]=i.id;return true end
assert(t.dispatch(s,{p},50,list,mark)==4 and marked[1]==8 and marked[2]==3)
assert(t.dispatch(s,{p},51,list,mark)==0 and #marked==2)
assert(t.dispatch(s,{p},99,{list[1]},mark)==0)
local groups={}
t.pack(groups,{kind='drink',size=2},{id=1},2)
assert(not t.complete(groups[1]))
t.pack(groups,{kind='food',size=2},{id=1},2)
assert(not t.complete(groups[1]))
t.pack(groups,{kind='drink',size=4},{id=2},1)
assert(t.complete(groups[2]) and groups[2].size==4)
assert(act(p,'aid',99))
assert(t.dispatch(s,{p},99,{{kind='food',size=5,id=21}},mark)==5 and not d.aid)
local session={name=p.name,civ=2,items={
    [21]={trader=false,type='FOOD',kind='food',size=5},
    [22]={trader=true,type='CLOTH',kind='cloth',size=3},
    [23]={trader=true,type='CLOTH',size=7},
    [24]={trader=false,type='FOOD',size=1}}}
local after={[21]={trader=true,type='FOOD',size=5},[22]={trader=false,type='CLOTH',size=3},
    [23]={trader=false,type='CLOTH',size=2}}
local function read(id) return after[id] end
local result=t.settle(s,session,100,read,emit)
assert(result.aid==p.name and result.exports==5 and result.imports==3 and plan.external.imports==3)
assert(not t.settle(s,session,100,read,emit) and #d.ledger==1 and result.goods.food.exports==5)
m.contacts(d,{rows[1]},102,emit)
m.review(s,102,emit)
assert(m.blocked(d,p,102) and not s.science.cooperation)
local choices={{text='Piedra',metric=2},{text='Bebida',metric=8},{text='Tela',metric=5}}
assert(ui.filter(choices,'',1)[1].index==2 and ui.filter(choices,'a',2)[2].index==3)
assert(ui.filter(choices,'PIED',0)[1].index==1 and #ui.filter(choices,'%',0)==0)
for _,size in ipairs({{56,19},{80,24},{120,42}}) do
    local g=ui.layout(size[1],size[2])
    assert(g.height>0 and g.top+g.height<=size[2]-5 and g.width+g.aside==size[1])
end
assert(#ui.bar(175,10)==10 and #ui.bar(-20,10)==10 and #ui.clip('Granito',5)==5)
for _,line in ipairs(ui.lines('Texto largo sinfin1234',4)) do assert(#line<=4) end
print('OK: diplomacia, plazos, asilo, ciudadanía, cupos, reservas, envases, registro y navegación.')

-- Una confirmación de DFHack puede ocultar la pantalla sin cerrar el trato.
local function unit(id,owner)
    return {id=id,flags={trader=owner},getStackSize=function() return 1 end,getType=function() return 1 end}
end
local trader,localGood=unit(11,true),unit(22,false)
local screen={open=true,mer={entity=2},good={[0]={trader},[1]={localGood}}}
local frame,saves,events=nil,0,0
modules['internal/comuna/economia_df']={}
modules['internal/comuna/tribuna']={}
modules['internal/comuna/archivo']={add=function() events=events+1 end}
local adapter=loadmod('exterior_df')
adapter.df={global={game={main_interface={trade=screen}}},item_type={'WOOD'},
    item={find=function(id) return id==11 and trader or localGood end}}
adapter.dfhack={isMapLoaded=function() return true end,
    items={getContainedItems=function() return {} end},
    gui={matchFocusString=function() return false end},
    timeout=function(_,mode,fn) assert(mode=='frames');frame=fn end}
local state={foreign=m.new()}
local ctrl=adapter.attach{state=state,day=function() return 100 end,save=function() saves=saves+1 end}
ctrl.observe()
frame()
assert(#state.foreign.ledger==0)
trader.flags.trader,localGood.flags.trader=false,true
frame()
frame()
screen.open=false
frame()
assert(#state.foreign.ledger==1 and saves==1 and events==1)
local entry=state.foreign.ledger[1]
assert(entry.imports==1 and entry.exports==1)
ctrl.close()
print('OK: el registro sobrevive al diálogo de confirmación y solo contabiliza una vez.')
