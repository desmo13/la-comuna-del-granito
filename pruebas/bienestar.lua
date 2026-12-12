local function module(name,env)
    env=setmetatable(env or {},{__index=_G})
    assert(loadfile('comuna_del_granito/scripts_modactive/internal/comuna/'..name..'.lua','t',env))()
    return env
end
local homes=module('hogares')
local textile=module('textiles')
local function citizen(id,mood)
    return {id=id,adult=true,mood=mood,unmet=0,needs=1,missing=0,
        good={ARMOR=1,PANTS=1,SHOES=2},newcomer=false}
end
local a,b,c=citizen(1,1),citizen(2,5),citizen(3,3)
local rows={a,b,c}
a.spouse,b.spouse=2,1
b.newcomer=true
c.room={score=4}
local s=homes.summary(rows)
assert(s.coverage==33 and s.gini>0 and s.stressed==1 and s.satisfaction==50)
assert(homes.summary({}).wellbeing==0)
local assigned={}
local function move(p,room) assigned[p.id]=room.score;return true end
assert(homes.assign(rows,{{score=9},{score=12}},{house=true,welcome=true,equal=true},move)==1)
assert(assigned[2]==12 and not assigned[1] and not assigned[3])
c.managed=true
assert(homes.assign(rows,{{score=3},{score=9},{score=5}},{equal=true},move)==1)
assert(assigned[3]==5)
assert(not homes.reason(a,{},0))
local _,duration=homes.reason(a,{jornada=true},0)
assert(duration==2)
a.duty=true
assert(not homes.reason(a,{rest=true},0))
b.prayer=true
assert(homes.reason(b,{culto=true},1))
b.nextRest=7
assert(not homes.reason(b,{culto=true},6))
c.squad=true
assert(homes.reason(c,{servicio=true},8))
local u={job={current_job={job_type=5}},status={labors={[0]=true,true,false}},flags4={only_do_assigned_jobs=false}}
local native=module('bienestar_df',{reqscript=function() return {} end,
    df={unit={find=function() return u end},job_type={[5]='Dig'},unit_labor={_last_item=2,[0]='MINE','SURGERY','FISH'}},
    dfhack={units={isAlive=function() return true end}}})
local data={leave={},nextRest={}}
a.duty=false
assert(not native.leave(data,a,1,'Prueba',2) and u.status.labors[0])
u.job.current_job=nil
assert(native.leave(data,a,1,'Prueba',2) and not u.status.labors[0] and u.status.labors[1])
assert(data.leave['1'].finish==3 and data.nextRest['1']==8 and u.flags4.only_do_assigned_jobs)
native.restore(data,'1')
assert(u.status.labors[0] and not u.status.labors[2] and not u.flags4.only_do_assigned_jobs)
local cfg=textile.settings()
local stock={plants=1,wool=0,thread={cloth=1,yarn=0,silk=0},fabric={cloth=1,yarn=0,silk=0},
    ARMOR=0,PANTS=0,SHOES=0}
local shops={{id=1,kind='Farmers'},{id=2,kind='Loom'},{id=3,kind='Clothiers'},{id=4,kind='Clothiers'}}
a.good.ARMOR,b.good.ARMOR,c.good.SHOES=0,0,1
local need=textile.requirements(rows)
assert(need.ARMOR==2 and need.PANTS==0 and need.SHOES==1)
local orders,busy={},{}
local function run()
    return textile.schedule(cfg,need,stock,shops,busy,function(o)
        assert(o.amount_total==1 and o.frequency=='OneTime')
        orders[#orders+1]=o
        return true
    end)
end
run()
assert(#orders==0)
cfg.auto=true
cfg.shops['4']=false
local status=run()
assert(#orders==3 and orders[1].job=='ProcessPlants' and orders[2].job=='WeaveCloth')
assert(orders[3].item_subtype=='ITEM_ARMOR_SHIRT' and status['4']=='Desactivada')
stock.fabric.cloth=1
busy.MakeShoes=true
run()
assert(#orders==3)
busy={}
stock.ARMOR,stock.SHOES=2,2
run()
assert(#orders==3)
cfg.minimum.Farmers=2
stock.plants,stock.wool=0,1
run()
assert(#orders==4 and orders[4].job=='SpinThread')
print('Vivienda, permisos, cobertura, desgaste y reservas textiles verificados.')
