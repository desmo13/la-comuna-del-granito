-- Solo para una Arena pequeña desechable y vacía. Sustituye el suelo y divide el mapa.
assert(dfhack.world.isArena() and dfhack.isMapLoaded() and df.global.pause_state)
local utils=require('utils')
local w=df.global.world
local sx,sy=dfhack.maps.getTileSize()
local version,rounds,larga=...
assert(sx==48 and sy==48)
for _,u in ipairs(w.units.active) do assert(not dfhack.units.isActive(u) or dfhack.units.isDead(u),'Sala ocupada') end
assert(version=='192' or version=='193')
local races={}
for i,c in ipairs(w.raws.creatures.all) do races[c.creature_id]=i end
assert(races.CG191_CAMPO)
local equipment={
 {'CROSSBOW','BOLTS'},{'BOW','ARROWS'},{'COMUNA_FUSIL','COMUNA_CARTUCHO'},
 {'CG191_REVOLVER','CG191_GEMA_REVOLVER'},{'CG191_CARABINA','CG191_GEMA_CARABINA'},
 {'CG191_FUSIL','CG191_GEMA_FUSIL'},{'CG191_AMETRALLADORA','CG191_GEMA_AMETRALLADORA'},
 {'AXE_BATTLE'}}
local special={'GATLING','CAMPO','MORTERO','PESADO','VIROTES','ARIETE','ARTILLERO','AUTOMATA','BASTION','GOLEM','OGRO','BESTIA','UMBRIO','ESCARABAJO'}
local function equip(u,t,sub,mat,role,part)
 local m=assert(dfhack.matinfo.find(mat),mat)
 local n=sub and dfhack.items.findSubtype(t..':ITEM_'..t..'_'..sub) or -1
 assert(not sub or n>=0,sub)
 local it=assert(dfhack.items.createItem(u,df.item_type[t],n,m.type,m.index)[1])
 if role then assert(dfhack.items.moveToInventory(it,u,df.inv_item_role_type[role],part)) end
 return it
end
local function spawn(r,x,y,side,loadout,armor)
 local u=assert(dfhack.units.create(races[r],0))
 u.pos:assign(xyz2pos(x,y,0))
 u.enemy.combat_side_id=side
 u.flags1.inactive=false
 local _,occ=dfhack.maps.getTileFlags(u.pos)
 occ.unit=true
 w.units.active:insert('#',u)
 if r=='DWARF' then
  u.birth_year=df.global.cur_year-30
  u.birth_time=0
  u.flags2.calculated_nerves=false
  u.flags2.calculated_bodyparts=false
  u.flags3.body_part_relsize_computed=false
  u.flags3.size_modifier_computed=false
  u.flags3.weight_computed=false
  local skills=u.status.current_soul.skills
  skills:resize(0)
  for _,id in ipairs({'CROSSBOW','BOW','AXE','DODGING','ARMOR','MELEE_COMBAT','RANGED_COMBAT','DISCIPLINE','HAMMER'}) do
   local sk=df.unit_skill:new()
   sk.id=df.job_skill[id];sk.rating=8
   utils.insert_sorted(skills,sk,'id')
  end
  if armor then
   equip(u,'ARMOR','MAIL_SHIRT',armor,'Worn',0)
   for i,p in ipairs(u.body.body_plan.body_parts) do
    if p.flags.HEAD then equip(u,'HELM','HELM',armor,'Worn',i);break end
   end
  end
  equip(u,'WEAPON',loadout[1],'INORGANIC:IRON','Weapon',8)
  if loadout[2] then
   local q=equip(u,'QUIVER',nil,'CREATURE_MAT:COW:LEATHER','Worn',0)
   local ammo=equip(u,'AMMO',loadout[2],loadout[1]:match('^CG191') and 'INORGANIC:COPPER' or 'INORGANIC:IRON')
   ammo.stack_size=20
   assert(dfhack.items.moveToContainer(ammo,q))
   return u,ammo.id
  end
 end
 return u
end
local dx,dy=larga and 11 or 9,larga and 11 or 7
for x=1,46 do for y=1,46 do
 local b=dfhack.maps.getTileBlock(x,y,0)
 b.tiletype[x%16][y%16]=(x%dx==1 or y%dy==1 or x==46 or y==43 and not larga) and df.tiletype.SoilWall or df.tiletype.SoilFloor1
end end
df.global.world.reindex_pathfinding=true
local file='arena-'..version..(larga and '-larga' or '')..'.csv'
assert(not io.open(file,'r'),'Ya existe la serie')
local function write(...)
 local f=assert(io.open(file,'a'))
 f:write(table.concat({...},';'),'\n')
 f:close()
end
write('serie','grupo','proteccion','resultado','ticks','heridas_a','heridas_b','gasto','acciones_a','acciones_b','tam_a','tam_b','fps','gfps','max_heridas_a','max_heridas_b')
local function batch(round)
 local data={}
 local cols=larga and 4 or 5
 for i=1,(larga and 16 or 30) do
  local x,y=(larga and 2 or 3)+((i-1)%cols)*dx,4+((i-1)//cols)*dy
  local gear=equipment[(i-1)%8+1]
  local k=i>16 and 'CG191_'..special[i-16] or 'DWARF'
  local mat=i<=8 and '' or (i<=16 and 'IRON' or 'STEEL')
  local a,ammo=spawn(k,x,y,1,gear)
  local b=spawn('DWARF',x+(larga and 9 or 5),y,2,equipment[8],mat~='' and 'INORGANIC:'..mat or nil)
  table.insert(data,{a=a,b=b,label=k=='DWARF' and gear[1] or k,mat=mat,ammo=ammo,peak={0,0},count={0,0},seen={{},{}}})
 end
 local start=w.frame_counter
 local function sample()
  local elapsed=w.frame_counter-start
  local done=true
  for _,v in ipairs(data) do if not v.done then
   for j,u in ipairs({v.a,v.b}) do
    v.peak[j]=math.max(v.peak[j],#u.body.wounds)
    for _,a in ipairs(u.actions) do
     local name=df.unit_action_type[a.type]
     if (name=='Attack' or name=='Shoot') and not v.seen[j][a.id] then
      v.seen[j][a.id]=true;v.count[j]=v.count[j]+1
     end
    end
   end
   local da,db=dfhack.units.isDead(v.a),dfhack.units.isDead(v.b)
   if da or db or elapsed>=1800 then
    local it=v.ammo and df.item.find(v.ammo)
    write(round,v.label,v.mat,da and (db and 'AB' or 'B') or db and 'A' or '-',elapsed,
     #v.a.body.wounds,#v.b.body.wounds,v.ammo and 20-(it and it:getStackSize() or 0) or '',
     v.count[1],v.count[2],v.a.body.size_info.size_cur,v.b.body.size_info.size_cur,
     df.global.enabler.calculated_fps,df.global.enabler.calculated_gfps,v.peak[1],v.peak[2])
    v.done=true
   else done=false end
  end end
  if not done then dfhack.timeout(2,'ticks',sample);return end
  if round>=tonumber(rounds) then df.global.pause_state=true;return end
  for _,v in ipairs(data) do for _,u in ipairs({v.a,v.b}) do
   if not dfhack.units.isDead(u) then u.animal.vanish_countdown=1 end
  end end
  dfhack.timeout(60,'ticks',function()
   for _,u in ipairs(w.units.active) do
    if dfhack.units.isActive(u) and not dfhack.units.isDead(u) then df.global.pause_state=true;error('Sala ocupada') end
   end
   batch(round+1)
  end)
 end
 dfhack.timeout(2,'ticks',sample)
 df.global.pause_state=false
end
batch(1)
