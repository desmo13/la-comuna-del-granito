--@ module=true
local court=reqscript('internal/comuna/tribunal')
local admin=reqscript('internal/comuna/control')
local crises=reqscript('internal/comuna/crisis')
local archive=reqscript('internal/comuna/archivo')
local ui=reqscript('internal/comuna/tribuna')
local crimes={ProductionOrderViolation='Incumplimiento del mandato de producción',ExportViolation='Exportación prohibida',
    JobOrderViolation='Incumplimiento de una orden',ConspiracyToSlowLabor='Conspiración laboral',Murder='Asesinato',
    DisorderlyBehavior='Alteración del orden',BuildingDestruction='Destrucción de edificios',Vandalism='Vandalismo',
    Theft='Hurto',Robbery='Robo',BloodDrinking='Consumo de sangre',Embezzlement='Malversación',
    AttemptedMurder='Tentativa de asesinato',Kidnapping='Secuestro',AttemptedKidnapping='Tentativa de secuestro',
    AttemptedTheft='Tentativa de hurto',Treason='Traición',Espionage='Espionaje',Bribery='Soborno'}
local function citizen(id)
    if not id or id<0 then return end
    local u=df.unit.find(id)
    return {id=id,hf=u and u.hist_figure_id,name=u and ui.name(u) or 'Persona '..id}
end
function records(all,site)
    local result={}
    for _,r in ipairs(all) do
        if r.site==site and r.flags.discovered then
            local x={id=r.id,mode=df.crime_type[r.mode],title=crimes[df.crime_type[r.mode]] or 'Delito registrado',
                year=r.event_year,resolved=r.flags.sentenced,accused=citizen(r.accused),witnesses={},
                result='Pendiente de resolución en Justicia.'}
            if x.resolved then
                local p=r.punishment
                local a={'Resuelto por la fortaleza'}
                if p.prison_time>0 then table.insert(a,p.prison_time..' meses de prisión') end
                for _,pair in ipairs({{'exiled','destierro'},{'death_sentence','pena capital'},{'beating','castigo corporal'},
                    {'no_prison_available','sin celda disponible'}}) do
                    if p.flags[pair[1]] then table.insert(a,pair[2]) end
                end
                x.result=table.concat(a,' · ')
            end
            for _,w in ipairs(r.witnesses) do
                if w and w.witness_id>=0 and w.reported_year>=0 then
                    table.insert(x.witnesses,{person=citizen(w.witness_id),reported=w.reported_year,accused=citizen(w.accused_id)})
                end
            end
            result[#result+1]=x
        end
    end
    return result
end
local function connections(v,cache)
    if cache[v.id] then return cache[v.id] end
    local u=v.unit
    local r=u.relationship_ids
    local t={mother=r.Mother,father=r.Father,spouse=r.Spouse,friends={}}
    local hf=v.hf and v.hf>=0 and df.historical_figure.find(v.hf)
    local links=hf and hf.info and hf.info.relationships
    if links then
        for _,f in ipairs(links.hf_visual) do
            if f.rank==df.vague_relationship_type.childhood_friend then t.friends[f.histfig_id]=true end
            for _,a in ipairs(f.attitude) do
                if a==df.reputation_type.Friendly then t.friends[f.histfig_id]=true end
            end
        end
    end
    cache[v.id]=t
    return t
end
local function relative(r,id,other)
    return r.spouse==id or r.mother==id or r.father==id or
        r.mother>=0 and r.mother==other.mother or r.father>=0 and r.father==other.father
end

halls={tribunal='Tribunal Popular',control='Comisión de Control Obrero'}
local function valid(z)
    return z and df.building_civzonest:is_instance(z) and z.type==df.civzone_type.MeetingHall
        and z.spec_sub_flag.active and z.location_id<0
end
function available(s,z)
    if not valid(z) or s.memoria and s.memoria.halls[tostring(z.id)] then return false end
    for _,a in pairs({s.archiveHall,s.science and s.science.hall,s.unions and s.unions.hall,s.foreign and s.foreign.hall,
        s.justice.halls.tribunal,s.justice.halls.control}) do
        if a and a.id==z.id then return false end
    end
    return true
end
function assign(e,k,id)
    local z=id and df.building.find(id)
    if id and not available(e.s,z) then return 'La zona ya no está disponible.' end
    local title=dfhack.utf2df(halls[k])
    local h=e.d.halls[k]
    local old=h and df.building.find(h.id)
    if valid(old) and old.name==title then old.name=dfhack.utf2df(h.name) end
    e.d.halls[k]=nil
    if z then e.d.halls[k]={id=id,name=dfhack.df2utf(z.name)};z.name=title end
    return z and 'Sede asignada.' or 'Sede liberada.'
end

function context(ctx,roll)
    local s=ctx.state
    local e={s=s,d=court.init(s),day=ctx.day(),roll=roll,people=ui.identify(roll),alert=ctx.announce,seat={}}
    local cache={}
    function e.link(a,b)
        local u,v=e.people[a.id],e.people[b.id]
        if not u or not v or a.id==b.id then return end
        local x,y=connections(u,cache),connections(v,cache)
        if relative(x,v.id,y) or relative(y,u.id,x) then return 'familia' end
        if x.friends[v.hf] or y.friends[u.hf] then return 'amistad' end
    end
    function e.log(kind,title,body,people) archive.add(ctx.book,e.day,kind,title,body,people) end
    function e.official(k) return admin.office(e,k) end
    for k,h in pairs(e.d.halls) do
        if valid(df.building.find(h.id)) then e.seat[k]=h.id end
    end
    return e
end

function refresh(e)
    local ok,items=pcall(function() return records(df.global.world.crimes.all,dfhack.world.getCurrentSite().id) end)
    if ok then court.import(e,items);e.d.unavailable=nil else e.d.unavailable=true end
end
-- El mandato político y el puesto de gerente de DF se gestionan por separado.
function substitute(e,save)
    local d,s=e.d,e.s
    local id=d.replace or s.secretariat and court.restricted(s,s.secretariat.id) and s.secretariat.id
    if not id then return end
    local cargo=reqscript('internal/comuna/cargo')
    local current=cargo.holder()
    if not current or current.id~=id then
        if d.replace then d.replace=nil;save() end
        return
    end
    local best
    for _,v in ipairs(e.roll) do
        if v.id~=id and court.eligible(s,v.id,e.day) and cargo.canAppoint(v.unit)
            and not (d.offices.juez and d.offices.juez.id==v.id or d.offices.control and d.offices.control.id==v.id)
            and (not s.foreign or reqscript('internal/comuna/exterior').eligible(s,v.id))
            and (not best or admin.merit(v)>admin.merit(best)) then best=v end
    end
    if best and cargo.appoint(best.unit) then
        d.replace=nil
        e.log('control','Secretaría provisional',best.name..' valida las órdenes durante la suplencia.',{archive.person(best)})
        save()
    end
end
function daily(e,rows)
    if e.d.last==e.day then return end
    e.rows=rows
    refresh(e)
    admin.daily(e)
    crises.daily(e)
end
