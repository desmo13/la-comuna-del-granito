--@ module=true
local fronts=reqscript('internal/comuna/frentes')
local charter=reqscript('internal/comuna/constitucion')
local function pct(n) return math.max(0,math.min(100,math.floor(n))) end
local function person(u) return {id=u.id,hf=u.hf,name=u.name} end
kinds={milicia='Milicia popular',profesional='Ejército profesional',reserva='Reservistas'}
function ensure(d,v)
    local k=tostring(v.id)
    if not d.records[k] then
        local r=person(v)
        r.history,r.battles,r.training,r.service,r.grief,r.together={},0,0,0,0,0
        d.records[k]=r
    end
    return d.records[k]
end
function record(r,day,text)
    table.insert(r.history,{day=day,text=text})
end
function battle(s,day,id,people,won)
    local d=s.defense
    if not d then return end
    for _,v in ipairs(people) do
        local r=ensure(d,v)
        if r.lastBattle~=id then
            r.battles=r.battles+1
            r.lastBattle=id
            record(r,day,'Batalla de DF '..id..(won and ' · victoria' or ' · derrota'))
        end
    end
end
function squad(d,id)
    local key=tostring(id)
    d.squads[key]=d.squads[key] or {id=id,kind='milicia'}
    return d.squads[key]
end
function eligible(s,u,q)
    if q.kind=='reserva' and not s.defense.general then return false end
    if q.kind=='milicia' and not fronts.conflict(s.defense) then return false end
    if charter.active(s,'servicio') and not (u.duty or u.volunteer) then return false end
    return not u.wounded and not u.absent
end
function readiness(r,u,leader,training,staff)
    local trust=leader and pct(25+leader.leadership*3+leader.satisfaction//3) or 10
    local fatigue=math.min(25,u.exhaustion//100)
    local cohesion=math.min(16,r.together//4)
    local morale=pct(u.mood*7+u.satisfaction//4+trust//4+cohesion-fatigue-r.grief-(u.wounded and 25 or 0))
    local experience=math.min(30,u.skill*2+math.min(10,r.battles*2))
    local ready=pct(morale//2+experience+(u.protected and 8 or 0)+(u.uniform and 3 or 0)
        +(u.pack and 4 or 0)+(training and 2 or 0)+(staff and 3 or 0))
    return morale,(u.wounded or u.absent) and 0 or ready,trust
end
function muster(e,advance)
    local d=e.d
    local active,total=0,0
    local seen={}
    for _,q in ipairs(e.squads) do
        local a=squad(d,q.id)
        a.name=q.name
        local strength,score,spirit=0,0,0
        -- La reserva de instrucción solo descuenta jornadas observadas por DF.
        local practicing=false
        for _,u in ipairs(q.members) do if u.training then practicing=true end end
        if advance and practicing and (a.practice or 0)>0 then
            a.practice=a.practice-1
            if a.practice==0 then
                e.log('servicio','Instrucción completada · '..q.name,'Se han observado prácticas de la escuadra en siete jornadas.')
            end
        end
        local trainingLeave=(a.practice or 0)>0 and not d.general and not next(d.native)
        local leader,officer
        for _,u in ipairs(q.members) do
            if u.command then leader=u end
            if u.id==a.officer and not u.wounded then officer=u end
        end
        if not officer then a.officer=nil end
        for _,u in ipairs(q.members) do
            seen[tostring(u.id)]=true
            local r=ensure(d,u)
            if r.squad~=q.id then
                r.squad,r.together=q.id,0
                record(r,e.day,'Alta · '..q.name)
            end
            if advance then
                r.service=r.service+1
                r.together=r.together+1
                if u.training then r.training=r.training+1 end
                if r.wounded~=nil and r.wounded~=u.wounded then
                    record(r,e.day,u.wounded and 'Herida observada' or 'Recuperación observada')
                end
                if u.combat and u.combat>=0 and u.combat~=r.combat then
                    if r.combat then
                        r.engagements=(r.engagements or 0)+1
                        record(r,e.day,'Actividad de combate registrada por DF')
                    end
                    r.combat=u.combat
                elseif r.combat==nil then r.combat=-1 end
                if r.grief>0 and e.day%7==0 then r.grief=r.grief-1 end
                if not trainingLeave and d.active and d.active.phase=='guerra' and eligible(e.s,u,a) and r.lastFront~=d.active.day then
                    r.lastFront=d.active.day
                    record(r,e.day,'Servicio de campaña · '..d.active.name..' (simulación)')
                end
            end
            r.wounded,r.lastSquad=u.wounded,q.name
            r.morale,r.ready,r.trust=readiness(r,u,leader,u.training,officer)
            r.volunteer=u.volunteer
            spirit=spirit+r.morale
            if not trainingLeave and eligible(e.s,u,a) then
                strength,score=strength+1,score+r.ready
            end
        end
        a.morale=spirit//math.max(1,#q.members)
        a.ready=score//math.max(1,#q.members)
        a.strength=strength
        total,active=total+score,active+strength
    end
    d.ready,d.deployed=total//math.max(1,active),active
    if not advance then return end
    for k,r in pairs(d.records) do
        if not seen[k] and r.squad and not r.dead and e.census[k] then
            record(r,e.day,'Baja de la escuadra · '..r.lastSquad)
            r.squad=nil
        end
    end
end
local function loss(e,r)
    local d=e.d
    r.dead=e.day
    d.deaths=d.deaths+1
    record(r,e.day,'Fallecimiento confirmado por el censo')
    e.log('servicio','Fallece un miembro del ejército · '..r.name,
        'La causa del fallecimiento no se atribuye automáticamente al combate.',{person(r)})
    if r.squad then
        for _,other in pairs(d.records) do
            if not other.dead and other.squad==r.squad then other.grief=math.min(20,other.grief+7) end
        end
    end
end
function honor(e,r)
    if r.dead and not r.funeral then
        r.funeral=e.day
        for _,other in pairs(e.d.records) do
            if not other.dead and r.squad and other.squad==r.squad then other.grief=math.max(0,other.grief-4) end
        end
        record(r,e.day,'Funeral civil')
        e.log('servicio','Funeral civil · '..r.name,'La Casa de la Memoria inscribe el homenaje.',{person(r)})
        return 'Funeral celebrado. Se alivia el duelo de la escuadra.'
    elseif not r.dead and not r.medal and (r.battles>0 or (r.engagements or 0)>0 or r.service>=84) then
        r.medal=e.day
        record(r,e.day,'Medalla de la Comuna')
        e.log('servicio','Medalla de la Comuna · '..r.name,'Reconocimiento de servicio y acceso a la Casa de la Memoria.',{person(r)})
        return 'Condecoración concedida.'
    end
    return 'Hace falta una estación de servicio o participación en combate registrada.'
end
function damage(before,after)
    local lost={}
    for id,b in pairs(before) do if not after[id] then lost[#lost+1]=b end end
    table.sort(lost,function(a,b) return a.id<b.id end)
    return lost
end
-- Una ola nativa se identifica por el id de invasión. El fin no prueba victoria.
function sieges(e)
    local d=e.d
    for key,v in pairs(e.sieges) do
        local a=d.native[key]
        if not a then
            if not next(d.native) then
                d.before=e.buildings()
                d.population={}  -- Vincular los identificadores, sin compartir la tabla del censo diario.
                d.missing={}
                d.lost={}
            end
            a={id=v.id,name=v.name,civ=v.civ,day=e.day,peak=0}
            d.native[key]=a
            e.log('asedio','Asedio anunciado · '..v.name,'Invasión de DF '..v.id..'. Se inicia el censo civil.')
            e.alert('Asedio de DF · revisa los refugios y la alerta civil en Defensa.')
        end
        a.peak=math.max(a.peak,v.total)
        a.visible=v.total
        if v.total>0 then
            a.army=v
            d.observed=d.observed or {}
            d.observed['c'..v.civ]=v
        end
        for _,q in ipairs(e.squads) do
            for _,u in ipairs(q.members) do
                local r=ensure(d,u)
                a.roster=a.roster or {}
                if not a.roster[tostring(u.id)] then
                    record(r,e.day,'En plantilla durante el asedio de '..v.name..' · DF '..v.id)
                    a.roster[tostring(u.id)]=true
                end
            end
        end
    end
    if not next(d.native) then return end
    for k,p in pairs(e.census) do if not d.population[k] then d.population[k]=p end end
    for key,a in pairs(d.native) do
        if not e.sieges[key] then
            a.finish=e.day
            table.insert(d.reports,a)
            e.log('asedio','Termina el asedio de '..a.name,
                'Invasión de DF '..a.id..'. Máximo visible simultáneo · '..a.peak..'. Sin inferir el vencedor.')
            d.native[key]=nil
        end
    end
    if not next(d.native) then
        local lost=damage(d.before,e.buildings())
        for _,b in ipairs(lost) do d.damage[#d.damage+1]=b end
        d.before=nil
        d.lastSiege=e.day
        e.log('asedio','Recuento tras el asedio',#lost..' edificios ausentes desde el inicio. La demolición voluntaria también cuenta. Revisa las ubicaciones.')
        if not fronts.conflict(d) then d.general,d.economy=false,false end
    end
end
function census(e)
    local d=e.d
    for k,r in pairs(d.records) do
        if not r.dead and not e.census[k] and e.dead(r.id) then loss(e,r) end
    end
    if not d.population then return end
    local missing,lost={},{}
    for k,v in pairs(d.population) do
        if not e.census[k] then
            if e.dead(v.id) then lost[k]=v else missing[k]=v end
        end
    end
    d.missing,d.lost=missing,lost
    if not next(d.native) and not next(missing) then d.population=nil end
end
function service(e)
    local d=e.d
    if d.last==e.day then return false end
    d.stock=e.stock
    sieges(e)
    census(e)
    muster(e,true)
    fronts.review(e)
    if not fronts.conflict(d) then d.economy,d.general=false,false end
    d.burden=math.max(0,math.min(84,d.burden+(d.general and 1 or 0)+(d.economy and 1 or 0)
        -((not d.general and not d.economy) and 2 or 0)))
    if e.day%14==0 and d.standing~=0 then d.standing=d.standing+(d.standing<0 and 1 or -1) end
    d.last=e.day
    return true
end
