--@ module=true
-- La agrupación se recalcula a partir del voto individual, sin cambiar su ideología.
local law=reqscript('internal/comuna/constitucion')
local sci=reqscript('internal/comuna/ciencia')
local campaign=reqscript('internal/comuna/campaign')
order={'consejos','central','anarquia','reforma','corona','abasto'}
programs={
    consejos={name='Consejos Unidos',aim='Dar voz a los talleres',laws={'autonomia','jornada','bienes'},sector='industria'},
    central={name='Bloque de la Forja',aim='Coordinar la producción',laws={'reparto','bienes','jornada'},sector='metal'},
    anarquia={name='Talleres Libres',aim='Rotar los cargos y limitar la autoridad',laws={'mandato','autonomia','prensa'},sector='campo'},
    reforma={name='Tribuna Social',aim='Extender los derechos civiles',laws={'prensa','acogida','culto'},sector='sanidad'},
    corona={name='Liga de la Corona',aim='Preservar las tradiciones',laws={'culto','jornada'},sector='vivienda'},
    abasto={name='Pan y Techo',aim='Garantizar el sustento y la vivienda',laws={'reparto','bienes','jornada'},sector='bebidas'},
}
local function membership(p,old)
    local need=p.signals.hungry or p.signals.thirsty
    local threshold=old=='abasto' and 48 or 37
    if (need or p.satisfaction<threshold) and (p.conviction<55 or p.ideology=='apolitico') then return 'abasto' end
    if p.ideology~='apolitico' and (p.awareness+p.conviction>=30 or p.satisfaction<45) then return p.ideology end
end

function organize(state,roll,day)
    local previous=state.factions or {affiliation={},groups={}}
    local f={affiliation={},groups={},day=day}
    local total=0
    for _,v in ipairs(roll) do
        local p,id=v.profile,tostring(v.id)
        local k=membership(p,previous.affiliation[id])
        if k then
            local g=f.groups[k] or {members={},weight=0,support=0,score=-1,need=0}
            f.groups[k]=g
            f.affiliation[id]=k
            g.members[#g.members+1]=v.id
            g.support=g.support+math.floor(p.satisfaction+.5)
            if p.signals.hungry or p.signals.thirsty then g.need=g.need+1 end
            local voice=math.floor(50+p.awareness+p.conviction/2)
            g.weight,total=g.weight+voice,total+voice
            local score=voice+4*(v.leadership or 0)
            if score>g.score or score==g.score and v.id<g.leader then g.leader,g.score=v.id,score end
        end
    end
    for k,g in pairs(f.groups) do
        local prior=previous.groups[k]
        g.change=#g.members-(prior and #prior.members or 0)
        if previous.day==day and prior then g.change=g.change+prior.change end
        g.influence=(100*g.weight+total//2)//total
        g.support=g.support//#g.members
        local program=programs[k]
        if g.need>0 and not law.active(state,'reparto') then g.demand='reparto' end
        local d=state.defense
        if not g.demand and d and d.general and (k=='anarquia' or k=='reforma') and not law.active(state,'servicio') then
            g.demand='servicio'
        elseif not g.demand and d and d.economy and k=='consejos' and not law.active(state,'jornada') then
            g.demand='jornada'
        end
        for _,id in ipairs(program.laws) do
            if not g.demand and not law.active(state,id) then g.demand=id end
        end
    end
    state.factions=f
    return f
end

function session(s,day)
    if s.congress and s.congress.year==day//336 then return s.congress end
end
function convene(s,day)
    if s.local_editions<1 or session(s,day) then return false end
    s.congress={year=day//336,day=day}
    return true
end
function evaluate(s,day,roll)
    local c=session(s,day)
    if not c or c.evaluation or #roll==0 then return end
    local score,need=0,0
    for _,v in ipairs(roll) do
        local p=v.profile
        score=score+p.satisfaction
        if p.signals.hungry or p.signals.thirsty then need=need+1 end
    end
    c.evaluation={support=math.floor(score/#roll+.5),need=need,total=#roll}
    return c.evaluation
end

-- El socio exige llevar una medida pendiente al pleno. El acuerdo dura hasta fin de año.
function terms(s,day,a,b)
    local c=session(s,day)
    if not c or c.pact or not s.charter or s.charter.bill or a==b then return end
    local x,y=s.factions.groups[a],s.factions.groups[b]
    if not x or not y or not y.demand or law.active(s,y.demand) then return end
    -- Una delegación grande puede atraer socios más distantes.
    local margin=20+math.min(25,x.influence//2)
    if x.demand==y.demand or math.abs(x.support-y.support)<=margin then return y.demand end
end
function agree(s,day,a,b)
    local key=terms(s,day,a,b)
    if not key or not law.propose(s,key,day) then return false end
    s.congress.pact={a=a,b=b,key=key}
    s.charter.bill.pact=s.congress.pact
    return true
end
local function partner(s,day,k)
    local c=session(s,day)
    local p=c and c.pact
    if p and (p.a==k or p.b==k) and (law.active(s,p.key) or
        s.charter.bill and s.charter.bill.pact and s.charter.bill.key==p.key) then
        return p.a==k and p.b or p.a
    end
end

function elect(s,day,roll,candidate,incumbent,appoint,support)
    if s.justice and not reqscript('internal/comuna/tribunal').eligible(s,candidate.id,day) then
        return 'Candidatura suspendida por condena o revocación reciente.'
    end
    if s.foreign and not reqscript('internal/comuna/exterior').eligible(s,candidate.id) then
        return 'Se necesita la ciudadanía municipal. Consulta la sección de acogida.'
    end
    local k=s.factions.affiliation[tostring(candidate.id)]
    local ally=k and partner(s,day,k)
    local r=law.scrutinize(s,roll,function(v)
        local bloc=s.factions.affiliation[tostring(v.id)]
        if candidate.id==v.id or k and k==bloc then return true end
        if ally and ally==bloc and v.profile.conviction<75 then return true end
        return support(v,candidate,incumbent)
    end)
    local previous=s.last_nomination
    local msg=campaign.electSecretary(s,day//84,candidate,roll,appoint,function(v) return r.votes[v.id] end,r)
    if s.last_nomination~=previous then
        if s.secretariat then
            s.secretariat.hf=candidate.hf
            local g=k and s.factions.groups[k]
            if s.charter and g and g.demand then
                s.secretariat.promise={key=g.demand,start=day,due=day+56}
            end
            if s.justice then
                s.justice.replace=nil
                for role,o in pairs(s.justice.offices) do
                    if candidate.id==o.id and (role=='juez' or role=='control' or s.justice.reforms.turnos) then
                        s.justice.offices[role]=nil
                    end
                end
            end
        end
        return msg,r
    end
    return msg
end

function confidence(s,day,roll)
    local c=session(s,day)
    local office=s.secretariat
    if not c or not office or not c.evaluation or c.confidence or #roll==0 then return end
    local k=s.factions.affiliation[tostring(office.id)]
    local ally=k and partner(s,day,k)
    local r=law.scrutinize(s,roll,function(v)
        local bloc=s.factions.affiliation[tostring(v.id)]
        local threshold=k and bloc==k and 40 or ally and bloc==ally and 45 or 50
        return v.id==office.id or v.profile.satisfaction>=threshold
    end)
    c.confidence={pass=r.pass,id=office.id,yes=r.yes,total=r.total}
    if not r.pass then s.secretariat=nil end
    return r
end

-- El pleno puede elevar un único sector al año. La revisión libre sigue
-- requiriendo el descubrimiento científico correspondiente.
function motion(s,day,roll,kind,key)
    local c=session(s,day)
    if not c or c[kind] or #roll==0 then return end
    local p=sci.projects[key]
    local g=s.planning and s.planning.active and s.planning.active.goals[key]
    if kind=='research' then
        if not p or s.science.done[key] or sci.missing(s.science,p) or
            s.science.work[key] and s.science.work[key].priority==3 then return end
    elseif kind=='economy' then
        if not g or g.target<=0 or g.priority==3 then return end
    else return end
    local r=law.scrutinize(s,roll,function(v)
        local prof=v.profile
        local k=s.factions.affiliation[tostring(v.id)]
        local basic=prof.signals.hungry or prof.signals.thirsty
        if basic then return kind=='research' and p.branch=='campo' or key=='campo' or key=='bebidas' end
        if kind=='research' and sci.preferences[prof.ideology]==p.branch then return true end
        if kind=='economy' and k and programs[k].sector==key then return true end
        return prof.satisfaction>=45 or prof.conviction<40
    end)
    c[kind]={key=key,pass=r.pass}
    if r.pass then
        if kind=='research' then sci.request(s.science,key,3) else g.priority=3 end
    end
    return r
end
