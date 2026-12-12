-- Lua 5.3, desde la raíz del proyecto.
local function module(name,env,dir)
    env=setmetatable(env or {},{__index=_G})
    assert(loadfile('comuna_del_granito/'..(dir or 'scripts_modactive')..'/internal/comuna/'..name..'.lua','t',env))()
    return env
end

local date=module('fechas',{},'scripts_modinstalled')
assert(date.unix(133236421854072081)==1679168585)
assert(not date.unix(-1) and date.unix(1679168585)==1679168585)
assert(date.hovered(35,67,0,3)==0 and date.hovered(39,67,0,3)==1 and date.hovered(41,67,2,6)==4)
assert(date.hovered(nil,67,0,0)==nil)
local line,save=date.details(100,nil,3700)
assert(line:find('1 hora desde el guardado') and not save:find('Comuna'))
line,save=date.details(100,{time=3520,version='0.10.0'},3700)
assert(line:find('3 minutos') and save:find('Comuna 0.10.0',1,true))
assert(date.key({id1=5,id2=1},'a')~=date.key({id1=5,id2=2},'a'))
print('OK: sesión, FILETIME, fecha de respaldo, filas desplazadas y versión por partida.')

local councils=module('consejos')
local function member(id,ideology)
    return {id=id,skill=1,ideology=ideology,support=52,mood=3,comfort=0,awareness=60,conviction=80}
end
local group={member(4,'corona'),member(7,'reforma'),member(8,'reforma')}
local book,events={},{}
local plan={goals={metal={priority=3,target=100}}}
local function day(d)
    return councils.tick(book,d,{metal=group},plan,function(v) events[#events+1]=v end)
end
day(0)
local g=book.metal
assert(g.rep==7 and g.votes==2 and g.influence==100 and g.dist.reforma==2 and g.priority==3)
local initial=g.satisfaction
group[1].hungry=true
day(1)
assert(g.claim.kind=='alimentos' and g.satisfaction<initial)
assert(councils.negotiate(g,1,'pacto') and not councils.negotiate(g,1,'pacto'))
group[1].hungry=false
day(2);day(2);day(3)
assert(g.claim.good==2 and day(4)[7]==8.75 and not g.claim)
group[1].injured=true
day(26)
assert(g.claim.kind=='seguridad')
group[1].injured=false
assert(councils.negotiate(g,26,'rechazar'))
assert(day(27)[4]<0 and g.stop==30)
day(30)
assert(not g.stop)
group[3].mood=0
day(45)
assert(g.claim.kind=='descanso' and councils.negotiate(g,45,'pacto'))
assert(day(59)[7]==-12.5 and g.stop==64)
table.remove(group,2)
day(60)
assert(g.rep~=7 and g.elected==60)
day(144)
assert(g.elected==144)
group={}
day(145)
assert(not g.rep and not g.stop and not g.claim)
print('OK: voto, vacante, prioridad, reivindicaciones, pactos, huelga y fin del mandato.')

local jobs={}
for i=1,4 do jobs[i]={id=i,job_type=1,flags={suspend=i==2},worker=i==3} end
jobs[4].job_type=2
local api={['internal/comuna/consejos']=councils,['internal/comuna/economia_df']={sector=function() return 'minas' end}}
local union=module('sindicatos',{
    df={job_type={attrs={{type=1},{type=2}}},job_type_class={'Digging','Medicine'},global={world={jobs={list=jobs}}}},
    dfhack={job={getWorker=function(job) return job.worker end,checkBuildingsNow=function() end,checkDesignationsNow=function() end}},
    reqscript=function(k) return api[k] end,require=function() return {listpairs=ipairs} end})
local strike={minas={stop=98},held={}}
assert(union.enforce(strike,{},97))
assert(jobs[1].flags.suspend and jobs[2].flags.suspend and not jobs[3].flags.suspend and not jobs[4].flags.suspend)
assert(union.enforce(strike,{},98))
assert(not jobs[1].flags.suspend and jobs[2].flags.suspend and not next(strike.held))
print('OK: se respetan las pausas previas, los trabajos empezados y la atención clínica.')

local zones={{id=1,type=87,location_id=-1,name='Sala oeste',zone_num=1,centerx=4,centery=5,z=0},
    {id=2,type=87,location_id=-1,name='Casa de la Memoria'},{id=3,type=87,location_id=3,name='Templo'}}
local state={unions=book,memoria={halls={['2']={figure=10}}}}
local rows
local dialog={showListPrompt=function(_,_,_,items) rows=items end,
    showYesNoPrompt=function(_,_,_,yes) yes() end}
local function identity(s) return s end
api['internal/comuna/graficos']={heading=function(_,s) return s end}
api['internal/comuna/economia_df'].reactionMap=function() return {} end
local room=module('sindicatos',{df={global={world={buildings={other={ACTIVITY_ZONE=zones}}}},
    building={find=function(id) return zones[id] end},building_civzonest={is_instance=function() return true end},
    civzone_type={MeetingHall=87}},dfhack={utf2df=identity,df2utf=identity},
    reqscript=function(k) return api[k] end,require=function() return dialog end})
local controller=room.attach(state,function() return 145 end,function() end,function() end)
controller.open(function() end)
rows[9].on_select()
assert(#rows==1 and rows[1].text:find('Sala oeste'))
rows[1].on_select()
assert(book.hall.id==1 and zones[1].name=='Casa de los Sindicatos')
rows[9].on_select()
rows[1].on_select()
assert(not book.hall and zones[1].name=='Sala oeste')
print('OK: sede, restitución del nombre y exclusión de templos y salas dedicadas.')
