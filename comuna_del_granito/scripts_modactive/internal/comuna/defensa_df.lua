--@ module=true
local fronts=reqscript('internal/comuna/frentes')
local army=reqscript('internal/comuna/ejercito')
local law=reqscript('internal/comuna/constitucion')
local archive=reqscript('internal/comuna/archivo')
local ui=reqscript('internal/comuna/tribuna')
local function skill(u,k) return dfhack.units.getNominalSkill(u,df.job_skill[k]) end
-- Las heridas antiguas también incluyen cicatrices. Usar peticiones médicas y pérdida actual de sangre.
function injured(u)
    local f=u.health and u.health.flags
    return (f and (f.needs_healthcare or f.rq_diagnosis or f.rq_dressing or f.rq_surgery or f.rq_suture
        or f.rq_setting or f.rq_immobilize or f.rq_cleaning)) or (#u.body.wounds>0 and u.body.blood_count<u.body.blood_max)
end
local function dress(u)
    local armor,coat,pack=false,false,false
    for _,v in ipairs(u.inventory) do
        if v.item and v.mode==df.inv_item_role_type.Worn and v.item:getWear()<3 then
            local t=v.item:getType()
            if t==df.item_type.ARMOR then
                local def=dfhack.items.getSubtypeDef(t,v.item:getSubtype())
                if def and def.armorlevel>0 then armor=true end
                if def and def.id=='ITEM_ARMOR_COAT' then coat=true end
            elseif t==df.item_type.BACKPACK then pack=true end
        end
    end
    return armor,coat,pack
end
local function garrison(e,people)
    local fort=df.global.plotinfo.main.fortress_entity
    for _,id in ipairs(fort.squads) do
        local q=df.squad.find(id)
        if q and q.entity_id==fort.id then
            local row={id=id,name=dfhack.df2utf(dfhack.military.getSquadName(id)),members={},
                routine=q.cur_routine_idx,capacity=#q.positions,orders=#q.orders,months=0,
                away=q.assigned_army_controller_id>=0,places=0}
            if row.name=='' then row.name='Escuadra '..id end
            if row.routine>=0 and row.routine<#q.schedule.routine then
                local schedule=q.schedule.routine[row.routine]
                for i=0,11 do
                    for _,a in ipairs(schedule.month[i].orders) do
                        if a.order and df.squad_order_trainst:is_instance(a.order) then row.months=row.months+1;break end
                    end
                end
            end
            for i,pos in ipairs(q.positions) do
                local hf=pos.occupant>=0 and df.historical_figure.find(pos.occupant)
                local v=hf and people[hf.unit_id]
                if v then
                    local u=v.unit
                    local a,b,c=dress(u)
                    local combat=u.reports.log.Combat
                    local p=v.profile
                    local duty=df.profession.attrs[u.profession].military
                    local trained=#u.reports.log.Sparring>0 and u.reports.last_year.Sparring==df.global.cur_year
                        and u.reports.last_year_tick.Sparring//1200==df.global.cur_year_tick//1200
                    row.members[#row.members+1]={id=v.id,name=v.name,hf=v.hf,command=i==0,position=i,
                        wounded=injured(u),skill=skill(u,'MELEE_COMBAT'),leadership=v.leadership,
                        mood=p.signals.mood,satisfaction=math.floor(p.satisfaction),exhaustion=u.counters2.exhaustion,
                        duty=duty,volunteer=v.willing,training=trained,protected=a,uniform=b,pack=c,
                        combat=#combat>0 and combat[#combat-1] or -1}
                elseif pos.occupant<0 and i>0 then row.places=row.places+1
                elseif hf then row.absent=(row.absent or 0)+1 end
            end
            e.squads[#e.squads+1]=row
        end
    end
end
local function enemies(e)
    local byId={}
    for _,x in ipairs(df.global.plotinfo.invasions.list) do
        if x.flags.active and x.flags.siege then
            local p=e.s.foreign.partners['c'..x.civ_id]
            local v={id=x.id,civ=x.civ_id,parley=x.flags.want_parley and not x.flags.parley,
                origin=x.origin_master_army_controller_id,name=p and p.name or 'Fuerza sin identificar',
                total=0,experience=0,discipline=0,armored=0,creatures=0}
            byId[x.id],e.sieges[tostring(x.id)]=v,v
        end
    end
    if next(byId) then
        for _,u in ipairs(df.global.world.units.active) do
            local v=byId[u.invasion_id]
            if v and dfhack.units.isInvader(u) and not dfhack.units.isHidden(u) and dfhack.units.isActive(u)
                and not dfhack.units.isDead(u) and not u.flags1.caged and not u.flags1.chained then
                v.total=v.total+1
                if dfhack.units.isAnimal(u) then v.creatures=v.creatures+1 end
                if dress(u) then v.armored=v.armored+1 end
                if u.status.current_soul then
                    v.experience=v.experience+skill(u,'MELEE_COMBAT')
                    v.discipline=v.discipline+skill(u,'DISCIPLINE')
                end
            end
        end
        for _,v in pairs(byId) do
            v.experience=v.experience//math.max(1,v.total)
            v.discipline=v.discipline//math.max(1,v.total)
        end
    end
end
local function profiles(e)
    local sites={}
    for _,p in pairs(e.s.foreign.partners) do
        if p.live and p.parent then sites[p.parent]=(sites[p.parent] or 0)+1 end
    end
    for key,p in pairs(e.s.foreign.partners) do
        if p.live and not p.site then
            local entity=df.historical_entity.find(p.civ)
            if entity and entity.entity_raw then
                local seen=e.d.observed and e.d.observed[key]
                local res=entity.resources
                e.profiles[key]=fronts.profile(entity.entity_raw.code,sites[key] or 0,seen,
                    {metals=#res.metals,pack=#res.animals.pack_animal_races,mounts=#res.animals.mount_races})
            end
        end
    end
end
local kinds={Workshop='Taller',Furnace='Horno',Bed='Cama',Door='Puerta',Bridge='Puente',
    TradeDepot='Depósito comercial',Table='Mesa',Chair='Asiento',Box='Cofre'}
local function buildings()
    local t={}
    for _,b in ipairs(df.global.world.buildings.all) do
        local k=kinds[df.building_type[b:getType()]]
        if k and b:getBuildStage()==b:getMaxBuildStage() then
            t[tostring(b.id)]={id=b.id,name=k,x=b.centerx,y=b.centery,z=b.z}
        end
    end
    return t
end
local function alerts(e)
    local s=df.global.plotinfo
    local a=s.alerts
    e.alarm=a.civ_alert_idx~=0
    local selected={}
    if #a.list>1 then
        for _,id in ipairs(a.list[1].burrows) do selected[id]=true end
    end
    local safe={}
    for _,b in ipairs(s.burrows.list) do
        e.zones[#e.zones+1]={id=b.id,empty=#b.block_x==0,name=b.name~='' and dfhack.df2utf(b.name) or 'Zona '..b.id,active=selected[b.id]}
        if selected[b.id] then safe[#safe+1]=b end
    end
    local x={children=0,wounded=0,inSafe=0,vulnerable=0,hospitals=0,outside={}}
    for _,l in ipairs(dfhack.world.getCurrentSite().buildings) do
        if df.abstract_building_hospitalst:is_instance(l) and l:getContents() and #l:getContents().building_ids>0 then
            x.hospitals=x.hospitals+1
        end
    end
    for _,u in ipairs(dfhack.units.getCitizens(true,true)) do
        if dfhack.units.isAlive(u) and dfhack.units.isActive(u) then
            local k=tostring(u.id)
            local p={id=u.id,hf=u.hist_figure_id,name=ui.name(u)}
            e.census[k]=p
            local child,injured=not dfhack.units.isAdult(u),injured(u)
            if child then x.children=x.children+1 end
            if injured then x.wounded=x.wounded+1 end
            if child or injured then
                local inside=false
                for _,b in ipairs(safe) do
                    if dfhack.burrows.isAssignedTile(b,u.pos) then inside=true;break end
                end
                x.vulnerable=x.vulnerable+1
                if inside then x.inSafe=x.inSafe+1 else x.outside[#x.outside+1]=p end
            end
        end
    end
    e.civil=x
end
function alarm(e,id)
    local api=reqscript('gui/civ-alert')
    if id then
        if e.alarm then return 'Levanta la alerta antes de cambiar los refugios.' end
        for _,b in ipairs(e.zones) do
            if b.id==id then
                if b.empty and not b.active then return 'El área aún no contiene casillas.' end
                if b.active then api.remove_civalert_burrow(id) else api.add_civalert_burrow(id) end
                return 'Refugios actualizados en la alerta civil de DFHack.'
            end
        end
        return 'Zona no disponible.'
    end
    if api.can_clear_alarm() then
        if df.global.plotinfo.alerts.civ_alert_idx~=1 then return 'Otra alerta está en curso.' end
        api.clear_alarm()
    elseif api.can_sound_alarm() then
        local usable=false
        for _,b in ipairs(e.zones) do if b.active and not b.empty then usable=true end end
        if not usable then return 'Dibuja casillas en los refugios antes de activar la alerta.' end
        api.sound_alarm()
    else return 'Selecciona primero una zona de refugio con casillas asignadas.' end
    local title=api.can_clear_alarm() and 'Alerta civil activada' or 'Fin de la alerta civil'
    e.log('asedio',title,'Orden de la fortaleza.')
    return title
end
function enlist(e,q,v)
    local native=df.squad.find(q.id)
    if not native or native.entity_id~=df.global.plotinfo.group_id or native.assigned_army_controller_id>=0
        or #native.positions<2 or native.positions[0].occupant<0 or #native.orders>0 then return 'Escuadra no disponible o sin mando.' end
    local u=df.unit.find(v.id)
    if not u or not dfhack.units.isCitizen(u) or u.military.squad_id~=-1 or not dfhack.units.isActive(u)
        or not dfhack.units.isAlive(u) or not dfhack.units.isAdult(u) or injured(u) or u.hist_figure_id<0 then return 'Alta no disponible.' end
    if law.active(e.s,'servicio') and not v.willing then return 'La ley exige servicio voluntario.' end
    for i,pos in ipairs(native.positions) do
        if i>0 and pos.occupant<0 then
            if dfhack.military.addToSquad(v.id,q.id,i) and u.military.squad_id==q.id then
                e.d.reserve[tostring(v.id)]={id=q.id,slot=i,hf=u.hist_figure_id}
                e.log('servicio','Alta en '..q.name,v.name..' se incorpora a la escuadra de DF.',{archive.person(v)})
                return 'Alta confirmada en DF.'
            end
            break
        end
    end
    return 'Sin vacante o alta rechazada por DFHack.'
end
function release(e,id)
    if fronts.conflict(e.d) then return 'La desmovilización se permite en paz.' end
    local k=tostring(id)
    local entry=e.d.reserve[k]
    local q=entry and df.squad.find(entry.id)
    local u=df.unit.find(id)
    if not q or not u or q.entity_id~=df.global.plotinfo.group_id or u.military.squad_id~=q.id or entry.slot<1
        or entry.slot>=#q.positions or q.positions[entry.slot].occupant~=entry.hf or u.hist_figure_id~=entry.hf
        or q.assigned_army_controller_id>=0 or #q.orders>0 or not dfhack.units.isActive(u) then return 'El puesto ha cambiado o hay una misión en curso.' end
    dfhack.military.removeFromSquad(id)
    if u.military.squad_id~=-1 then return 'DFHack no confirmó la baja.' end
    e.d.reserve[k]=nil
    e.log('servicio','Desmovilización',ui.name(u)..' regresa al trabajo civil.',{{id=id,hf=entry.hf,name=ui.name(u)}})
    return 'Baja confirmada en DF.'
end
local function relief(e)
    e.operators={}
    for _,v in ipairs(e.roll) do
        local u=v.unit
        local free=not injured(u) and not u.job.current_job and u.military.squad_id<0
            and not u.flags1.caged and not u.flags1.chained and v.profile.signals.mood>=2
        e.operators[tostring(v.id)]={id=v.id,name=v.name,free=free}
    end
    for _,b in ipairs(df.global.world.buildings.other.WORKSHOP_ANY) do
        if b:getType()==df.building_type.Workshop and b:getCustomType()>=0 and b:getBuildStage()==b:getMaxBuildStage() then
            local def=df.building_def_workshopst.find(b:getCustomType())
            if def and def.code=='COMUNA_SOCORRO' then e.post=b.id;break end
        end
    end
end
-- El parte diario solo necesita identificadores en tiempo de paz.
-- Los nombres se guardan al abrir un censo real de asedio.
local function dailyCensus(e)
    local tracked=next(e.sieges) or next(e.d.native)
    local wounded=0
    for _,u in ipairs(dfhack.units.getCitizens(true,true)) do
        if dfhack.units.isAlive(u) and dfhack.units.isActive(u) then
            local k=tostring(u.id)
            e.census[k]=tracked and {id=u.id,hf=u.hist_figure_id,name=ui.name(u)} or true
            if e.d.automatic and injured(u) then wounded=wounded+1 end
        end
    end
    e.civil={wounded=wounded}
end
function snapshot(ctx,roll,stock,dailyOnly)
    local s,day=ctx.state,ctx.day()
    local d=fronts.init(s,day)
    local e={s=s,d=d,day=day,roll=roll,squads={},sieges={},profiles={},census={},zones={},buildings=buildings,alert=ctx.announce}
    function e.log(kind,title,text,people) archive.add(ctx.book,day,kind,title,text,people) end
    function e.dead(id) local u=df.unit.find(id);return u and dfhack.units.isDead(u) end
    if not dailyOnly or #df.global.plotinfo.main.fortress_entity.squads>0 or d.automatic then
        local people=ui.identify(roll)
        for _,v in ipairs(roll) do
            local p=v.profile
            v.willing=p.satisfaction+p.signals.traits.DUTIFULNESS>=110 and p.signals.mood>=2
        end
        garrison(e,people)
    end
    enemies(e)
    if dailyOnly then
        e.currentStock=stock
        dailyCensus(e)
        if d.automatic then relief(e) end
        e.prepareProfiles=profiles
    else
        profiles(e)
        alerts(e)
        relief(e)
    end
    if stock then
        local industry=0
        for _,b in ipairs(df.global.world.buildings.other.FURNACE_ANY) do
            if b:getBuildStage()==b:getMaxBuildStage() then industry=industry+1 end
        end
        e.stock={splints=stock.splints,packs=stock.packs,pop=stock.pop,wealth=df.global.plotinfo.tasks.wealth.total,metal=stock.metal,industry=industry,
            short=stock.foodLow or stock.drinkLow,food=stock.food,drink=stock.drink,cloth=stock.cloth,
            thread=stock.thread,wood=stock.wood,leather=stock.leather}
    else e.stock=d.stock end
    return e
end
function daily(ctx,roll,stock)
    local d=fronts.init(ctx.state,ctx.day())
    if d.last==ctx.day() then return end
    local e=snapshot(ctx,roll,stock or reqscript('internal/comuna/economia_df').stocks(),true)
    if army.service(e) and d.automatic then
        local supply=reqscript('internal/comuna/intendencia')
        d.supplyStatus=supply.coordinate(e,supply.order)
    end
end
