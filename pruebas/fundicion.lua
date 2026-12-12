local root='comuna_del_granito/scripts_modactive/internal/comuna/'
local function module(name,env)
    env=setmetatable(env or {},{__index=_G})
    assert(loadfile(root..name..'.lua','t',env))()
    return env
end
local model=module('reparto')
local function furnace(id,magma)
    local f={cfg=model.config(),id=id,kind=magma and 'MagmaSmelter' or 'Smelter',
        magma=magma,hot=true,coal=1,access={HEMATITE=3,EXTRA=4}}
    f.cfg.enabled=true
    return f
end
local a,b=furnace(1),furnace(2,true)
local iron={id='HEMATITE',label='Hematita',metals={IRON='Hierro'},Smelter={amount=1,fuel=true},MagmaSmelter={amount=1}}
local extra={id='EXTRA',label='Otro mineral',metals={EXTRA_METAL='Otro metal'},Smelter={amount=2,code='OTRO_MOD'}}
local ores={EXTRA=extra,HEMATITE=iron}
local function run(pool,turn)
    local orders={}
    model.dispatch({b,a},ores,pool,turn or 0,function(f,c)
        orders[#orders+1]=model.order(f,c)
        return true
    end)
    return orders
end
a.cfg.reserve.HEMATITE=1
local orders=run({stock={HEMATITE=2},fuel=1})
assert(#orders==1 and orders[1].workshop_id==1 and orders[1].item_conditions[1].value==2)
assert(run({stock={HEMATITE=2},fuel=1},1)[1].workshop_id==2)
assert(#run({stock={HEMATITE=3},fuel=1})==2)
local shared={stock={HEMATITE=3},fuel=1,lots={HEMATITE={{n=1,linked={[1]=true,[2]=true}}}}}
a.access.HEMATITE,b.access.HEMATITE=1,1
assert(#run(shared)==1 and b.access.HEMATITE==0)
a.access.HEMATITE,b.access.HEMATITE=3,3
b.hot=false
assert(#run({stock={HEMATITE=3},fuel=0})==0)
assert(a.status:find('combustible') and b.status:find('Magma'))
assert(#run({stock={HEMATITE=3},fuel=1,strike=true})==0)
assert(#run({stock={HEMATITE=3},fuel=1,manual=true})==0)
a.cfg.metals.IRON=true
orders=run({stock={HEMATITE=2,EXTRA=4},fuel=1})
assert(orders[1].material=='INORGANIC:HEMATITE')
a.cfg.all=false
assert(#run({stock={HEMATITE=2,EXTRA=4},fuel=1})==0)
a.cfg.selected.EXTRA=true
orders=run({stock={HEMATITE=2,EXTRA=4},fuel=1})
assert(#orders==1 and orders[1].reaction=='OTRO_MOD' and orders[1].item_conditions[1].value==2)
a.busy=true
assert(#run({stock={EXTRA=4},fuel=1})==0)
a.busy=false
a.cfg.enabled=false
assert(#run({stock={EXTRA=4},fuel=1})==0)
print('OK: reparto entre hornos, reservas compartidas, prioridades, energía, turnos y pausas.')

-- Vectores de DF con índices de cero y longitudes explícitas.
local function vector(...)
    local t={...}
    local n=#t
    for i=1,n do t[i-1]=t[i] end
    t[n]=nil
    return setmetatable(t,{__len=function() return n end})
end
local function ipairs0(t)
    return function(_,i) if i+1<#t then return i+1,t[i+1] end end,t,-1
end
local rocks=vector()
local function rock(id,output)
    return {id=id,material={flags={IS_METAL=true},state_name={Solid=id}},metal_ore={mat_index=vector(output)}}
end
rocks=vector(rock('IRON'),rock('HEMATITE',0),rock('EXTRA'),rock('EXTRA_METAL'))
local input={item_type=1,mat_type=0,mat_index=2,quantity=2,flags={}}
local reaction={code='OTRO_MOD',building={type=vector(5),subtype=vector(1)},reagents=vector(input),
    products=vector({item_type=2,mat_type=0,mat_index=3}),flags={FUEL=true}}
local instance={is_instance=function() return true end}
local native=module('hornos_df',{df={global={world={raws={inorganics={all=rocks},reactions={reactions=vector(reaction)}}}},
    item_type={BOULDER=1,BAR=2},building_type={Furnace=5},furnace_type={[1]='Smelter'},
    reaction_reagent_itemst=instance,reaction_product_itemst=instance},
    dfhack={df2utf=function(s) return s end},reqscript=function() return {} end,ipairs=ipairs0})
local catalog,index,custom=native.catalog()
assert(index[1].id=='HEMATITE' and catalog.HEMATITE.metals.IRON=='Hierro')
assert(custom.OTRO_MOD.id=='EXTRA' and catalog.EXTRA.Smelter.fuel and catalog.EXTRA.metals.EXTRA_METAL)
reaction.products=vector({item_type=1},{item_type=2,mat_type=0,mat_index=3})
native.df.item_type[1],native.df.item_type[2]='BOULDER','BAR'
native.dfhack.matinfo={decode=function(_,idx) return rocks[idx] end}
local economy=module('economia_df',{df=native.df,dfhack=native.dfhack,ipairs=ipairs0})
assert(economy.reactionMap().OTRO_MOD=='metal')
reaction.reagents=vector(input,input)
assert(not native.catalog().EXTRA)
print('OK: catálogo nativo, reacciones externas de una mena y exclusión de mezclas.')
