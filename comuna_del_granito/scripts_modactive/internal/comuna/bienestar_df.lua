--@ module=true
local homes=reqscript('internal/comuna/hogares')
local textile=reqscript('internal/comuna/textiles_df')
local laws=reqscript('internal/comuna/constitucion')
local labels={'Socializar','Beber alcohol','Rezar o meditar','Mantenerse ocupado','Crear','Buscar emociones',
    'Aprender','Estar con la familia','Estar con amigos','Escuchar un discurso','Mantener tradiciones',
    'Reflexionar','Celebrar','Practicar artesanía','Entrenar','Practicar una habilidad','Descansar',
    'Romance','Ver animales','Ver una gran bestia','Adquirir algo','Comer bien','Combatir','Hacer travesuras',
    'Debatir','Disfrutar de un lujo','Pasear','Ayudar','Pensar','Admirar arte'}
local function usable(zone)
    return zone and df.building_civzonest:is_instance(zone) and zone.type==df.civzone_type.Bedroom
        and zone.spec_sub_flag.active and zone.location_id<0 and zone.retained_owner<0 and #zone.squad_room_info==0
end

local function rooms(data)
    local taken,free={},{}
    for _,z in ipairs(df.global.world.buildings.other.ZONE_BEDROOM) do
        if usable(z) then
            local bed,furniture=false,0
            for _,b in ipairs(z.contained_buildings) do
                if b:getBuildStage()==b:getMaxBuildStage() then
                    furniture=furniture+1
                    if b:getType()==df.building_type.Bed then bed=true end
                end
            end
            if bed then
                local area=0
                for x=z.x1,z.x2 do for y=z.y1,z.y2 do
                    if dfhack.buildings.containsTile(z,x,y) then area=area+1 end
                end end
                local r={id=z.id,score=area+2*furniture,area=area,furniture=furniture}
                local owner=dfhack.buildings.getOwner(z)
                if owner then
                    r.owner=owner.id
                    if not taken[owner.id] or taken[owner.id].score<r.score then taken[owner.id]=r end
                elseif z.assigned_unit_id<0 and z.name=='' then
                    free[#free+1]=r
                end
            end
        end
    end
    return taken,free
end

local function observe(u,data,day,taken)
    local key=tostring(u.id)
    local spouse=u.relationship_ids.Spouse
    local room=taken[u.id] or taken[spouse]
    local first=data.arrivals[key]
    local p={id=u.id,spouse=spouse>=0 and spouse or nil,room=room,adult=dfhack.units.isAdult(u),
        managed=room and room.owner==u.id and data.managed[key]==room.id,
        mood=dfhack.units.getStressCategory(u),hungry=u.counters2.hunger_timer>75000,
        thirsty=u.counters2.thirst_timer>50000,squad=u.military.squad_id>=0,
        duty=df.profession.attrs[u.profession].military,resting=data.leave[key],nextRest=data.nextRest[key],
        newcomer=first and first>=0 and day-first<84 or false,homeless=not room,
        unmet=0,needs=0,details={}}
    p.good,p.missing,p.wear=textile.worn(u)
    for _,n in ipairs(u.status.current_soul.personality.needs) do
        p.needs=p.needs+1
        if n.focus_level<=-1000 then
            p.unmet=p.unmet+1
            if n.id==df.need_type.PrayOrMeditate then p.prayer=true end
        end
        p.details[#p.details+1]={label=labels[n.id+1] or 'Necesidad personal',focus=n.focus_level}
    end
    return p
end
function census(data,day,register)
    local taken,free=rooms(data)
    local rows,byId={},{}
    for _,u in ipairs(dfhack.units.getCitizens(true,true)) do
        if dfhack.units.isAlive(u) and dfhack.units.isActive(u) and dfhack.units.isCitizen(u,true)
            and u.status.current_soul and not dfhack.units.isBaby(u) then
            local key=tostring(u.id)
            if register and not data.arrivals[key] then
                local migrant=dfhack.units.getMiscTrait(u,df.misc_trait_type.Migrant)
                data.arrivals[key]=(migrant or data.day and dfhack.units.isAdult(u)) and day or -1
            end
            local p=observe(u,data,day,taken)
            rows[#rows+1]=p
            byId[u.id]=p
        end
    end
    return rows,byId,free
end

function house(data,p,r)
    local u=df.unit.find(p.id)
    local z=df.building.find(r.id)
    if not u or not usable(z) or dfhack.buildings.getOwner(z) or z.assigned_unit_id>=0 or z.name~='' then return false end
    local previous=p.room and df.building.find(p.room.id)
    if p.room and (not p.managed or not usable(previous) or previous.name~='' or dfhack.buildings.getOwner(previous)~=u) then return false end
    if not dfhack.buildings.setOwner(z,u) then return false end
    if previous and not dfhack.buildings.setOwner(previous,nil) then
        dfhack.buildings.setOwner(z,nil)
        return false
    end
    data.managed[tostring(u.id)]=r.id
    return true
end

-- Retirar la labor durante la excavación puede hacer que se suelte la herramienta.
local withTool={Dig=true,DigChannel=true,CarveUpwardStaircase=true,CarveDownwardStaircase=true,
    CarveUpDownStaircase=true,CarveRamp=true,FellTree=true,Hunt=true,RemoveStairs=true,
    RemoveConstruction=true,RemoveRamp=true}
local essential={DIAGNOSE=true,SURGERY=true,BONE_SETTING=true,SUTURING=true,DRESSING_WOUNDS=true,
    FEED_WATER_CIVILIANS=true,RECOVER_WOUNDED=true}
function leave(data,p,day,reason,duration)
    local u=df.unit.find(p.id)
    local id=tostring(p.id)
    if not u or not p.adult or p.duty or data.leave[id] then return false end
    local job=u.job.current_job
    if job and withTool[df.job_type[job.job_type]] then return false end
    local old={only=u.flags4.only_do_assigned_jobs,labors={},finish=day+duration,reason=reason}
    for i=0,df.unit_labor._last_item do
        local name=df.unit_labor[i]
        if name and not name:match('^UNUSED') and not essential[name] and u.status.labors[i] then
            table.insert(old.labors,i)
            u.status.labors[i]=false
        end
    end
    u.flags4.only_do_assigned_jobs=true
    data.leave[id]=old
    data.nextRest[id]=day+7
    return true
end
function restore(data,id)
    local old=data.leave[id]
    if not old then return end
    local u=df.unit.find(tonumber(id))
    if u and dfhack.units.isAlive(u) then
        for _,i in ipairs(old.labors) do u.status.labors[i]=true end
        u.flags4.only_do_assigned_jobs=old.only
    end
    data.leave[id]=nil
end

function daily(state,data,day,priority)
    for id,r in pairs(data.leave) do if day>=r.finish then restore(data,id) end end
    local rows,_,free=census(data,day,true)
    local function active(k) return laws.active(state,k) end
    local options={house=data.house or active('bienes'),equal=data.equal or active('bienes'),
        welcome=active('acogida') or state.foreign and (state.foreign.reception or (state.foreign.corridor or 0)>day),rest=data.rest,jornada=active('jornada'),culto=active('culto'),servicio=active('servicio')}
    for _,p in ipairs(rows) do
        local r=state.foreign and state.foreign.people[tostring(p.id)]
        p.protected=r and r.protected and not r.citizen
    end
    options.priority=priority
    data.assigned=homes.assign(rows,free,options,function(p,r) return house(data,p,r) end)
    for _,p in ipairs(rows) do
        local reason,duration=homes.reason(p,options,day)
        if reason then leave(data,p,day,reason,duration) end
    end
    textile.dispatch(data.textile,rows)
    data.day=day
    return rows
end
