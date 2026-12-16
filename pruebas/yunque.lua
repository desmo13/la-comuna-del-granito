-- Simulación aislada de las fronteras entre la Academia y DFHack.
local env=setmetatable({},{__index=_G})
local function run(name)
    assert(loadfile('comuna_del_granito/scripts_modactive/internal/comuna/'..name..'.lua','t',env))()
end
local free,blocked,broken=true,false,false
local state={science={done={}}}
local citizen={flags1={},pos={x=2,y=2,z=0}}
local pos={x=3,y=4,z=0}
local occ={building=0}
local tools={}
local function tool(id,kind)
    local t={id=id,pos=pos,flags={on_ground=true},getType=function()return 1 end,getSubtype=function()return kind end}
    tools[#tools+1]=t
    return t
end
local raw={creature_id='CG191_CAMPO',caste={[0]={}}}
local active={}
env.df={global={plotinfo={civ_id=3},world={items={other={TOOL=tools}},units={active=active},
    raws={creatures={all={raw}}}}},item_type={TOOL=1},item={find=function(id)return tools[id] end},
    profession={TRAINED_WAR=99},animal_training_level={Domesticated=8},
    tiletype={attrs={{shape=1}}},tiletype_shape={attrs={{walkable=true}}}}
function active:insert(_,u) self[#self+1]=u end
env.xyz2pos=function() return pos end
local function yes() return true end
env.dfhack={world={isFortressMode=yes},df2utf=function(s)return s end,
    translation={translateName=function()return 'Urist' end},matinfo={find=function() return {type=0,index=1} end},
    maps={isTileVisible=yes,getTileType=function()return 1 end,getTileFlags=function()
        return {flow_size=free and 0 or 7},occ end},
    items={findSubtype=function() return 7 end,getPosition=function()return 2,2,0 end,
        getSubtypeDef=function(_,k) return k==8 and {id='ITEM_TOOL_CG191_ANIMA_CAMPO',name='corazón'} or {id='ITEM_TOOL_CG191_ALBA'} end,
        createItem=function()return {tool(1,7)} end,remove=function(it)it.flags.removed=true end},
    units={getCitizens=function()return {citizen} end,isAdult=yes,getVisibleName=yes,
        getCasteRaw=function()return {caste_name={[0]='guardián'}} end,
        create=function() if broken then error('Fallo de la API') end
            return {race=1,pos={assign=yes},flags1={}} end,isDead=function(u)return u.dead end}}
env.reqscript=function()return {facilities=function()return 1 end,accessible=function()return not blocked end} end
run('yunque')
env.issue(state,'alba')
assert(#tools==0)
state.science.done.alba=2
env.issue(state,'alba')
env.issue(state,'alba')
assert(#tools==1)
local it=tool(2,8)
env.wake(state,2)
assert(#active==0 and not it.flags.removed)
state.science.done.anima=8
blocked=true
assert(#env.hearts()==0)
env.wake(state,2)
blocked=false
assert(#env.hearts()==1)
free=false
env.wake(state,2)
free=true
broken=true
env.wake(state,2)
assert(#active==0 and not it.flags.removed)
broken=false
env.wake(state,2)
env.wake(state,2)
assert(#active==1 and active[1].civ_id==3 and active[1].flags1.tame and occ.unit)
assert(it.flags.removed and #env.hearts()==0)
local another=tool(3,8)
assert(env.capacity()==1)
assert(env.wake(state,3):find('Cupo') and not another.flags.removed)
active[1].dead=true
occ.unit=false
env.wake(state,3)
assert(another.flags.removed and #active==2)
-- Un producto terminado sigue en el taller hasta que un porteador lo retire.
local shop={centerx=4,centery=4,z=0,getType=function()return 3 end,getCustomType=function()return 4 end}
env.df.building_type={Workshop=3}
env.df.building_def_workshopst={find=function()return {code='COMUNA_ARSENAL'} end}
env.dfhack.items.getHolderBuilding=function() return shop end
env.dfhack.items.getContainer=function() return nil end
env.dfhack.maps.isValidTilePos=yes
env.dfhack.maps.canWalkBetween=yes
local fresh=tool(4,8)
fresh.flags.on_ground=false
active[2].dead=true
assert(#env.hearts()==1 and env.wake(state,4):find('Despeja') and not fresh.flags.removed)
occ.unit=false
assert(env.wake(state,4):find('despertado') and fresh.flags.removed and #active==3)
assert(env.wake(state,4):find('disponible') and #active==3)
local function limit(n)
    local list={}
    for i=1,n do list[i]=citizen end
    env.dfhack.units.getCitizens=function()return list end
    local _,max=env.capacity()
    return max
end
assert(limit(24)==1 and limit(25)==2 and limit(100)==5 and limit(200)==8)
print('OK · Simulación del sello, reserva, bloqueo del estudio, casilla, fallo de creación y consumo único.')
