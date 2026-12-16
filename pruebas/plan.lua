-- Desde la raíz del proyecto: lua pruebas/plan.lua
local base='comuna_del_granito/scripts_modactive/internal/comuna/'
local modules={}
local function loadModule(name,env)
    env=setmetatable(env or {},{__index=_G})
    env.reqscript=function(path) return assert(modules[path:match('[^/]+$')],path) end
    assert(loadfile(base..name..'.lua','t',env))()
    modules[name]=env
    return env
end
local function copy(t)
    if type(t)~='table' then return t end
    local result={}
    for k,v in pairs(t) do result[k]=copy(v) end
    return result
end
local model=loadModule('quinquenio')
local book={history={},draft=model.goals()}
assert(not model.approve(book,'commune',111))
for _,g in pairs(book.draft) do g.target=10 end
assert(not model.approve(book,'commune',111))
book.draft.ciencia.target=9
assert(not model.approve(book,'colony',111))
assert(model.approve(book,'commune',111) and not model.approve(book,'commune',111))
local p=book.active
local log=model.ledger(p.start)
local abundant={foodLow=false,drinkLow=false}
local hungry={foodLow=true,drinkLow=false}
for day=111,111+1679 do
    local y=model.year(p,day)
    assert(model.sample(p,log,day,y==1 and hungry or abundant))
    assert(not model.sample(p,log,day,abundant))
    if (day-111)%336<2 then
        for id,s in ipairs(model.sectors) do
            assert(model.count(p,log,day,day*1200,id,s.key))
            assert(not model.count(p,log,day,day*1200,id,s.key))
        end
    end
    if (day-111)%336==335 then p.years[y]=model.evaluate(p,log,y) end
end
assert(not model.count(p,log,p.start+1680,0,4,'minas'))
local first=p.years[1]
assert(first.verdict=='Crisis de abastecimiento' and first.output==100 and first.balance==0)
assert(p.years[2].verdict=='Favorable' and p.years[2].counts.metal==2 and p.years[2].totals.metal==4)
assert(p.years[5].days==336 and p.years[5].rates.metal==100)
model.archive(book)
assert(not book.active and #book.history==1 and p.result.days==1680 and p.result.foodDays==336 and p.result.balance==80)
book.draft=model.goals()
book.draft.minas.target=3
assert(model.approve(book,'commune',2001) and book.active.number==2)
local blank=model.evaluate(book.active,model.ledger(2001),1)
assert(blank.days==0 and blank.verdict=='Sin observaciones' and blank.totals.minas==0)
local economic={ideology='central',conviction=90,signals={unmet=0,needs=20}}
local crisis=model.impact(economic,'metal',first,p)
assert(crisis<0)
local mixed=copy(p.years[2])
mixed.rates.campo,mixed.rates.vivienda=0,0
local central=model.impact(economic,'metal',mixed,p)
assert(central>model.impact(economic,'campo',mixed,p))
economic.ideology='consejos'
assert(central>model.impact(economic,'metal',mixed,p))
local well=model.impact(economic,'metal',mixed,p)
economic.signals.hungry=true
assert(model.impact(economic,'metal',mixed,p)<well)
assert(model.impact(economic,'campo',blank,book.active)==0)
print('OK: nueve sectores, cinco aniversarios desde la aprobación, escasez, política e historial.')

local function enum(names)
    local e={}
    for i,name in ipairs(names) do e[i],e[name]=name,i end
    return e
end
df={job_type=enum({'PrepareMeal','CustomReaction','Dig','SmeltOre','MakeCrafts','ConstructBed','Suture','MakeQuiver','StoreItemInStockpile','MakeBarrel','ConstructSplint'}),
    job_type_class=enum({'Manufacture','Hauling','Medicine'}),item_type=enum({'NONE','DRINK','FOOD'}),
    logic_condition_type={LessThan=7},building_type={Civzone=1,Workshop=2,Furnace=3},
    workshop_type=enum({'Carpenters','Kitchen','Still','Leatherworks'}),furnace_type=enum({'Smelter','Kiln'}),
    civzone_type={ClayCollection=89},global={cur_year=1,cur_year_tick=0,world={manager_orders={all={}},jobs={list={}},buildings={other={ACTIVITY_ZONE={},WORKSHOP_ANY={},FURNACE_ANY={}}}}}}
df.job_type.attrs={}
for i=1,11 do df.job_type.attrs[i]={type=1,item=1} end
df.job_type.attrs[df.job_type.Suture].type=3
df.job_type.attrs[df.job_type.StoreItemInStockpile].type=2
local native=loadModule('economia_df')
local reactions={BREW_DRINK_FROM_PLANT='bebidas'}
for i,s in ipairs(model.sectors) do
    if not s.manual then assert(native.sector({job_type=i,reaction_name='BREW_DRINK_FROM_PLANT',mat_type=-1},reactions)==s.key) end
end
assert(not native.sector({job_type=9},reactions))
local orders=loadModule('ordenes_plan',{require=function() return {listpairs=ipairs} end})
local created={}
modules.workorder={create_orders=function(spec) table.insert(created,copy(spec[1])) end}
df.global.world.buildings.other.WORKSHOP_ANY={{id=21,getType=function() return 2 end,getSubtype=function() return 1 end,
    getBuildStage=function() return 3 end,getMaxBuildStage=function() return 3 end}}
local production={goals=model.goals(),years={},start=0}
for _,k in ipairs({'industria','vivienda','sanidad'}) do production.goals[k]={auto=true,target=5,priority=1} end
production.goals.industria.priority=3
local log2=model.ledger(0)
local stock={wood=10,foodLow=false,drinkLow=false,containers=1,fuel=1,leather=1,oreToken='INORGANIC:HEMATITE'}
local manual={job_type=df.job_type.MakeBarrel,mat_type=-1,amount_total=9,item_conditions={}}
df.global.world.manager_orders.all={manual}
df.global.world.jobs.list={{job_type=df.job_type.ConstructSplint}}
local delay=orders.dispatch(production,log2,9,stock,reactions,false,{}, {},true)
assert(#created==0 and delay.vivienda:find('sobrecarga') and delay.sanidad:find('Ya hay'))
assert(manual.amount_total==9)
local status=orders.dispatch(production,log2,10,stock,reactions)
assert(#created==1 and created[1].job=='ConstructBed' and created[1].amount_total==1 and created[1].frequency=='OneTime')
assert(stock.wood==10,'El plan ha modificado el inventario diario')
assert(manual.amount_total==9 and manual.item_conditions[1]==nil and status.industria:find('Ya hay',1,true))
df.global.world.manager_orders.all[2]={job_type=df.job_type.ConstructBed,item_conditions={}}
orders.dispatch(production,log2,11,stock,reactions)
assert(#created==1)
manual.item_conditions={{compare_type=7,compare_val=0}} -- reserva desactivada
orders.dispatch(production,log2,12,stock,reactions)
assert(#created==2 and created[2].job=='MakeBarrel' and manual.item_conditions[1].compare_val==0)
assert(model.count(production,log2,12,1200,1,'industria'))
orders.dispatch(production,log2,13,stock,reactions)
assert(#created==2) -- hito cubierto
assert(not orders.spec('metal',stock,{},reactions))
assert(not orders.spec('minas',stock,{Kiln=1},reactions))
assert(orders.spec('minas',stock,{Kiln=1,clay=true},reactions).job=='CollectClay')
assert(orders.spec('metal',stock,{Smelter=6},reactions).material==stock.oreToken)
assert(orders.spec('milicia',stock,{Leatherworks=2},reactions).item_conditions[1].item_type=='SKIN_TANNED')
df.global.world.manager_orders.all={}
df.global.world.jobs.list={}
df.global.world.buildings.other.WORKSHOP_ANY[2]={id=22,getType=function() return 2 end,getSubtype=function() return 4 end,
    getBuildStage=function() return 1 end,getMaxBuildStage=function() return 1 end}
production.goals.milicia={auto=true,target=100,priority=1}
production.goals.industria.target=100
orders.dispatch(production,log2,335,stock,reactions)
assert(#created==4 and created[3].job=='MakeBarrel' and created[3].amount_total==stock.wood)
assert(created[4].job=='MakeQuiver' and created[4].amount_total==stock.leather)
print('OK: prioridades, reserva activa o desactivada, materiales, trabajo en curso y órdenes manuales intactas.')

-- La nivelación invierte el orden cuando el taller compartido tiene otra urgencia.
production.goals.milicia.auto=false
production.goals.sanidad.auto=false
local nextOrder=#created+1
orders.dispatch(production,log2,335,stock,reactions,false,{}, {ritmo=1})
assert(created[nextOrder].job=='ConstructBed')
df.global.world.buildings.other.WORKSHOP_ANY[3]={id=23,getType=function() return 2 end,getSubtype=function() return 2 end,
    getBuildStage=function() return 1 end,getMaxBuildStage=function() return 1 end}
modules['comuna-reservas']={planBatch=function(id) return {workshop_id=id,job='PrepareMeal'} end}
production.goals.campo={auto=true,target=1,priority=1}
model.count(production,log2,335,403000,2,'campo')
stock.food,stock.pop=5,7
nextOrder=#created+1
orders.dispatch(production,log2,335,stock,reactions,false,{}, {raciones=1})
assert(created[nextOrder].job=='PrepareMeal' and created[nextOrder].amount_total==1)

-- Controlador real con reloj, interfaz y almacenamiento sustituibles.
local store,day,site,opinions,saves={},42,9,0,0
local hook={onJobCompleted={},eventType={JOB_COMPLETED=4},enableEvent=function(kind,freq) assert(kind==4 and freq==0) end}
dfhack={isMapLoaded=function() return true end,world={getCurrentSite=function() return {id=site} end},
    persistent={getSiteData=function(k,default) return copy(store[k] or default) end,
        saveSiteData=function(k,v) store[k]=copy(v) end}}
modules.economia_df={reactionMap=function() return reactions end,stocks=function() return copy(stock) end,sector=native.sector}
modules.ordenes_plan={dispatch=function() return {} end}
local displayed
modules.actas_plan={open=function(b,l,dt,save,approve) displayed={b=b,l=l,save=save,approve=approve} end}
local controller=loadModule('comision',{require=function() return hook end})
local state={regime='colony',secretariat={name='Urist'},last_vote_season=42}
local function attach()
    return controller.attach(state,function() return day end,function() saves=saves+1 end,
        function(plan,r,d) assert(d==day and r.days>0); opinions=opinions+1 end,function() end)
end
local c=attach()
c.tick(); c.open()
assert(not displayed and not state.planning and next(store)==nil)
state.regime='commune'
c.open()
displayed.b.draft=model.goals(); displayed.b.draft.minas.target=5; displayed.save()
assert(displayed.approve())
local key='comuna_del_granito/diario_quinquenal'
local job={id=55,job_type=df.job_type.Dig}
hook.onJobCompleted[key](job); hook.onJobCompleted[key](job)
assert(store[key].years[1].counts.minas==1)
c.discovery('censo',day)
c.discovery('censo',day)
assert(store[key].years[1].counts.ciencia==1)
c.close(); assert(not hook.onJobCompleted[key])
state=copy(state); c=attach(); c.tick() -- recarga el mismo día
c.discovery('censo',day)
assert(store[key].years[1].counts.ciencia==1)
hook.onJobCompleted[key](job)
assert(store[key].years[1].counts.minas==1 and store[key].years[1].days==1)
site=8; hook.onJobCompleted[key]({id=56,job_type=df.job_type.Dig})
assert(store[key].years[1].counts.minas==1)
site=9
for i=1,1680 do day=42+i; c.tick(); c.tick() end
assert(opinions==5 and #state.planning.history==1 and not hook.onJobCompleted[key] and not state.planning.active)
assert(state.last_vote_season==42 and state.secretariat.name=='Urist' and saves>0)
c.open()
displayed.b.draft=model.goals(); displayed.b.draft.sanidad.target=1; displayed.save()
assert(displayed.approve()); assert(store[key].start==day and not store[key].years[1].counts.minas)
day=day+2000; c.tick()
assert(opinions==5 and #state.planning.history==2 and state.planning.history[2].years[4].days==0)
print('OK: independencia, recarga, aislamiento, evaluación única, ejercicios sin observaciones y siguiente plan.')

-- Abrir el archivo desde la interfaz, editar el borrador y consultar ambos tipos de balance.
local page
dfhack.utf2df=function(s) return s end
modules.graficos={heading=function(_,text) return text end}
local ui=loadModule('actas_plan',{require=function()
    return {showListPrompt=function(t,b,_,rows) page={title=t,body=b,rows=rows} end,
        showMessage=function(t,b,_,back) page={title=t,body=b,back=back} end,
        showInputPrompt=function(t,b,_,initial,submit) page={title=t,body=b,submit=submit} end}
end})
local archive={history={p}}
local saved=0
local function refresh()
    ui.open(archive,nil,3000,function() saved=saved+1 end,function() return false end,refresh,function() end)
end
local function click(label)
    for _,r in ipairs(page.rows) do if r.text:find(label,1,true) then r.on_select(); return end end
    error(label)
end
refresh(); click('Historial'); click('Plan 1'); click('Año 1')
assert(page.body:find('Crisis de abastecimiento',1,true) and page.body:find('2 este año',1,true))
click('Volver'); click('informe final')
assert(page.body:find('1680 de 1680',1,true))
refresh(); click('Elaborar un plan'); click('Minería'); click('Fijar objetivo')
page.submit('-1'); assert(page.body:find('0 y 99999',1,true)); page.submit('87')
click('Elegir prioridad'); click('Alta'); click('Activar encargos'); click('Volver')
assert(archive.draft.minas.target==87 and archive.draft.minas.priority==3 and archive.draft.minas.auto and saved>=4)
print('OK: edición desde la comisión, validación de cifras y consulta de balances anuales y finales.')

-- Una compra ya entregada abastece a la fortaleza. Un artículo aún en la
-- caravana, prohibido, oculto o transportado por una unidad queda fuera.
df.item_type=enum({'FOOD','DRINK','PLANT','WOOD','BARREL'})
local function item(kind,n,flags)
    return {getType=function() return df.item_type[kind] end,getStackSize=function() return n end,
        flags=flags or {},x=1}
end
local bought=item('FOOD',3,{foreign=true})
local hidden=item('FOOD',9); hidden.x=-1
local bagged=item('DRINK',8); bagged.parent=item('BARREL',1,{forbid=true})
local carried=item('WOOD',40); carried.held=true
local plants=item('PLANT',2)
local availableBarrel=item('BARREL',1)
df.global.world.items={other={IN_PLAY={bought,hidden,bagged,carried,plants,availableBarrel,
    item('DRINK',8,{trader=true}),item('FOOD',3,{rotten=true})}}}
dfhack.maps={isTileVisible=function(x) return x>0 end}
dfhack.items={getPosition=function(it) return it.x,1,1 end,getHolderUnit=function(it) return it.held end,
    getContainer=function(it) return it.parent end,getContainedItems=function() return {} end}
dfhack.matinfo={decode=function() return {material={flags={EDIBLE_RAW=true},reaction_product={id={{value='DRINK_MAT'}}}}} end}
dfhack.units={getCitizens=function() return {{counters2={hunger_timer=75001,thirst_timer=0}}} end}
local inventory=native.stocks()
assert(inventory.food==5 and inventory.drink==0 and inventory.wood==0 and inventory.brewable==2)
assert(inventory.containers==1 and inventory.pop==1 and inventory.hungry==1 and inventory.foodLow and inventory.drinkLow)
print('OK: existencias, compras, almacenes prohibidos y hambre individual con comida disponible.')
