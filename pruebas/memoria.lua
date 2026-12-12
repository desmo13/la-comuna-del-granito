-- Desde la raíz del proyecto: lua pruebas/memoria.lua
local function vec(t) -- El historial de DF usa índices desde cero.
    local v = {}
    for i,x in ipairs(t) do v[i-1]=x end
    return setmetatable(v,{__len=function() return #t end})
end
local function kind(name) return {is_instance=function(_,x) return x.kind==name end} end
local function clone(t)
    if type(t)~='table' then return t end
    local c={}
    for k,v in pairs(t) do c[k]=clone(v) end
    return c
end
local events={}
for i,entry in ipairs({{11,8,7},{99,12,7},{99,8,2},{12,8,7}}) do
    events[i]={kind='alta',histfig=entry[1],civ=entry[2],position_id=entry[3],link_type=1,id=i}
end
local zones={{kind='zona',type=3,location_id=-1,id=4,name='Sala oeste',zone_num=1,centerx=2,centery=3,z=1},
    {kind='zona',type=3,location_id=62,id=5,name='Templo',zone_num=2,centerx=2,centery=8,z=1}}
local figures={[11]={id=11,name='Urist Plata'},[12]={id=12,name='Domas Caliza'},[99]={id=99,name='Otro'}}
local all={}
local w={manager_orders={manager_order_next_id=0,all=all},history={events=vec(events)},
    buildings={other={ACTIVITY_ZONE=zones,STATUE={}}}}
local chunk={images={[0]={art_image={elements={{kind='figura',histfig=11}}}}}}
setmetatable(chunk.images,{__len=function() return 500 end})
local df={global={world=w,cur_year=100},historical_figure={find=function(id) return figures[id] end},
    history_event_add_hf_entity_linkst=kind('alta'),histfig_entity_link_type={POSITION=1},
    job_art_specifier_type={HistoricalFigure=2},job_type={ConstructStatue=3},
    building_civzonest=kind('zona'),civzone_type={MeetingHall=3},
    building={find=function(id) for _,z in ipairs(zones) do if z.id==id then return z end end end},
    item_statuest=kind('estatua'),art_image_element_creaturest=kind('figura'),
    art_image_chunk={find=function(id) if id==7 then return chunk end end}}
local function identity(s) return s end
local dfhack={utf2df=identity,df2utf=identity,translation={translateName=identity},
    world={getCurrentSite=function() return {id=30} end},buildings={containsTile=function(z,x,y) return x==z.centerx and y==z.centery end}}
local last
local dialogs={showListPrompt=function(_,body,_,rows) last={body=body,rows=rows} end,
    showYesNoPrompt=function(_,_,_,yes,no) last={yes=yes,no=no} end,
    showMessage=function(_,body,_,back) last={body=body,back=back} end}
local assigned={histfig=12,histfig2=-1}
local services={
    ['internal/comuna/graficos']={heading=function(_,text) return text end},
    ['internal/comuna/cargo']={manager=function() return {id=8},{id=7},assigned end},
    workorder={create_orders=function(specs)
        local s=specs[1]
        assert(s.job=='ConstructStatue' and s.material=='INORGANIC' and s.frequency=='OneTime' and s.amount_total==1)
        assert(s.art.type=='HistoricalFigure')
        table.insert(all,{id=w.manager_orders.manager_order_next_id,job_type=3,art_spec={type=2,id=s.art.id},amount_left=1})
        w.manager_orders.manager_order_next_id=w.manager_orders.manager_order_next_id+1
    end}}
local env=setmetatable({df=df,dfhack=dfhack,reqscript=function(n) return assert(services[n]) end,
    require=function(n) assert(n=='gui.dialogs');return dialogs end},{__index=_G})
assert(loadfile('comuna_del_granito/scripts_modactive/internal/comuna/memoria.lua','t',env))()
local state,stored={},nil
local function open() env.open(state,function() stored=clone(state) end,function() end) end
local function option(label)
    for _,r in ipairs(last.rows) do if r.text:find(label,1,true) then return r.on_select end end
end
local function press(label) assert(option(label),label)() end
open()
assert(#last.rows==2 and not option('Otro'))
press('Urist Plata  (antiguo titular)')
press('Encargar una estatua')
assert(#all==1 and all[1].art_spec.id==11)
last.back()
assert(not option('Encargar') and last.body:find('encargado'))
press('Dedicar una sala')
assert(#last.rows==1 and not option('Templo'))
press('Sala oeste')
last.no()
assert(zones[1].name=='Sala oeste' and not state.memoria.halls['4'])
press('Dedicar una sala'); press('Sala oeste')
zones[1].location_id=60
last.yes()
assert(zones[1].name=='Sala oeste' and not state.memoria.halls['4'])
zones[1].location_id=-1
last.back()
press('Dedicar una sala'); press('Sala oeste'); last.yes()
assert(zones[1].name=='Casa de la Memoria de Urist Plata' and last.body:find('Sin retrato'))
state=clone(stored)
assert(state.memoria.halls['4'].figure==11 and state.memoria.halls['4'].year==100)
local item={kind='estatua',image={id=7,subid=0}}
w.buildings.other.STATUE={{z=2,centerx=2,centery=3,getBuildStage=function() return 1 end,
    getMaxBuildStage=function() return 1 end,contained_items={{item=item}}}}
open(); press('Urist Plata'); assert(last.body:find('Sin retrato'))
w.buildings.other.STATUE[1].z=1
open(); press('Urist Plata'); assert(last.body:find('Retrato instalado'))
chunk.images[0].art_image.elements[1].histfig=12
open(); press('Urist Plata'); assert(last.body:find('Sin retrato'))
table.remove(all,1)
open(); press('Urist Plata'); press('Encargar'); assert(all[1].id==1 and all[1].art_spec.id==11)
df.global.cur_year=101
open(); press('Domas Caliza'); press('Dedicar una sala'); press('Casa de la Memoria de Urist'); last.yes()
assert(zones[1].name=='Casa de la Memoria de Domas Caliza' and last.body:find('Retrato instalado'))
assert(state.memoria.halls['4'].year==101 and state.memoria.halls['4'].figure==12)
env.open(state,function() end,function() end,zones[1])
assert(last.body:find('Homenaje a Domas Caliza'))
press('Volver a los dirigentes')
assert(#last.rows==2)
table.remove(zones,1)
open(); press('Domas Caliza'); assert(not last.body:find('Retrato instalado'))
print('OK: dirigentes locales, encargo histórico, cancelación, dedicatorias, retrato correcto y zona eliminada.')
