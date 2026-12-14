--@ module=true
-- La entidad histórica del reino nunca cambia de dueño. La política municipal
-- usa claves distintas para cada civilización y cada asentamiento.
function new()
    return {partners={},people={},cases={},floor={},enabled={},ledger={},batches={},
        prepared={},counts={},asylum=false,reception=false,limit=8,auto=false}
end
function clamp(n) return math.max(0,math.min(100,n)) end
function country(d,p) return p.parent and d.partners[p.parent] or p end
function blocked(d,p,day)
    if not p then return true end
    local c=country(d,p)
    return not c or not p.live or not c.live or c.war or c.front or c.embargo or p.embargo
        or (c.freeze or 0)>day or (p.freeze or 0)>day
end
function agreement(d,p,key,day)
    if blocked(d,p,day) then return false end
    if p[key] then return true end
    for _,q in pairs(d.partners) do
        if q.parent==p.key and q[key] and not blocked(d,q,day) then return true end
    end
    return false
end

local function incident(d,p,kind,day,title,msg,emit)
    local id=p.key..':'..kind
    if d.cases[id] then return end
    d.cases[id]={key=id,partner=p.key,kind=kind,title=title,body=msg,start=day,due=day+14}
    emit('diplomacia',title,p.name..'. '..msg..' Plazo de respuesta de 14 días.')
end

function contacts(d,rows,day,emit)
    for _,p in pairs(d.partners) do p.live=false end
    for _,r in ipairs(rows) do
        local p=d.partners[r.key]
        if not p then
            p={key=r.key,relation=r.crown and 45 or r.war and 10 or 50}
            d.partners[r.key]=p
        elseif r.war and not p.war then
            incident(d,p,'crisis',day,'Crisis internacional','El juego registra hostilidades. Los acuerdos quedan suspendidos.',emit)
        elseif p.war and not r.war then
            emit('diplomacia','Cesan las hostilidades',r.name..' vuelve a figurar en paz en el registro del reino.')
        end
        p.name,p.civ,p.site,p.parent,p.live=r.name,r.civ,r.site,r.parent,true
        p.war,p.crown=r.war,r.crown
        if r.crown then d.crown=p.key end
    end
end
actions={
    {key='friend',label='Tratado de amistad',min=45,help='Facilita el reconocimiento y abre la vía al intercambio científico.'},
    {key='trade',label='Acuerdo comercial',min=50,help='Autoriza expediciones automáticas de excedentes para esta civilización.'},
    {key='recognition',label='Reconocer la independencia',min=60,help='Requiere independencia. Reduce la presión de la antigua corona.'},
    {key='science',label='Cooperación científica',min=60,help='Requiere amistad. Mejora el estudio con personal presente y prototipos propios.'},
    {key='aid',label='Ayuda humanitaria',help='Reserva una remesa de hasta cinco alimentos sobrantes para su caravana. Tú decides la entrega.'},
    {key='embargo',label='Embargo',help='Detiene la preparación automática. La interfaz nativa sigue bajo tu control.'},
    {key='mission',label='Enviar una delegación',help='Una gestión por estación. Aumenta la relación en diez puntos.'},
}
local definitions={}
for _,action in ipairs(actions) do definitions[action.key]=action end
function reason(s,p,k,day)
    local d=s.foreign
    local a=definitions[k]
    if not a or not p or not p.live then return 'Contacto no disponible' end
    if k=='embargo' or p[k] and k~='recognition' then return end
    if k=='recognition' and p.recognition then return 'Independencia reconocida' end
    if k=='mission' then
        if p.visit and day-p.visit<84 then return 'Próxima delegación en '..(84-day+p.visit)..' días' end
        if p.relation==100 then return 'Relación máxima' end
        return
    end
    if blocked(d,p,day) then return 'Embargo, crisis o guerra en vigor' end
    if k=='recognition' and s.regime~='commune' then return 'Primero proclama la independencia' end
    if k=='science' and not p.friend then return 'Hace falta un tratado de amistad' end
    if k=='aid' and d.aid and d.aid~=p.key then return 'Ya hay una remesa comprometida' end
    if a.min and p.relation<a.min then return 'Relación mínima de '..a.min end
end
function act(s,p,k,day,emit)
    if reason(s,p,k,day) then return false end
    local d=s.foreign
    if k=='mission' then
        p.visit=day
        p.relation=clamp(p.relation+10)
    else
        p[k]=not p[k]
        if k=='friend' then
            p.relation=clamp(p.relation+(p.friend and 10 or -10))
            if not p.friend then p.science=false end
        elseif k=='aid' then d.aid=p.aid and p.key or nil
        elseif k=='embargo' and p.embargo then
            p.relation=clamp(p.relation-10)
            if p.trade then incident(d,p,'disputa',day,'Disputa comercial','El embargo contradice el acuerdo comercial vigente.',emit) end
        end
    end
    local label=k=='mission' and 'Delegación enviada' or definitions[k].label..(p[k] and ' · aprobado' or ' · retirado')
    emit('diplomacia',label,p.name..'. Relación diplomática local de '..p.relation..'/100.')
    return true
end

function decide(s,id,yes,day,emit)
    local d=s.foreign
    local c=d.cases[id]
    if not c or yes and day>=c.due then return false end
    local p=d.partners[c.partner]
    local body
    if c.kind=='corona' then
        d.rejectedCrown=not yes
        if yes then
            d.concession=day+84
            body='Se reserva la mitad de cada expedición automática durante 84 días como concesión a la corona.'
        else
            p.freeze=day+84
            body='La corona suspende los acuerdos durante 84 días.'
        end
    elseif c.kind=='disputa' then
        if yes then p.embargo=false;body='Se levanta el embargo para conservar el acuerdo.'
        else p.trade=false;p.freeze=day+42;body='Se rompe el acuerdo y se suspenden las relaciones durante 42 días.' end
    else
        if yes then d.corridor=day+84;body='Se abre un corredor de acogida durante 84 días.'
        else p.freeze=day+84;body='Se suspende el intercambio durante 84 días.' end
    end
    p.relation=clamp(p.relation+(yes and 10 or -15))
    d.response=yes and 'dialogo' or 'ruptura'
    d.responseEnd=day+42
    d.cases[id]=nil
    emit('diplomacia',c.title..(day>=c.due and ' · plazo vencido' or ' · resolución'),p.name..'. '..body)
    return true
end

function review(s,day,emit)
    local d=s.foreign
    for id,c in pairs(d.cases) do if day>=c.due then decide(s,id,false,day,emit) end end
    local p=d.partners[d.crown]
    if s.regime=='commune' and p and p.live and not d.independence then
        d.independence=day
        p.relation=clamp(p.relation-15)
    end
    local recognized,science,war=0,false,false
    for _,q in pairs(d.partners) do
        if q.live and q.war then war=true end
        if q.live and q.recognition and not q.site then recognized=recognized+1 end
        if q.science and not blocked(d,q,day) then science=true end
    end
    if d.independence and day>=d.independence+7 and p and p.live and not d.demanded then
        d.demanded=true
        if not p.recognition and recognized<3 then
            incident(d,p,'corona',day,'Ultimátum de la corona','La antigua monarquía exige limitar los envíos durante una estación.',emit)
        end
    end
    d.recognized,d.war=recognized,war
    if s.science then s.science.cooperation=science end
end

-- La ciudadanía aquí es municipal. Nunca cambia la especie, lealtad ni
-- pertenencia nativa de una unidad. La primera observación forma la línea base.
function welcome(s,rows,day,emit)
    local d=s.foreign
    if d.day and day<=d.day then return end
    for _,r in pairs(d.people) do r.present=false end
    for _,p in ipairs(rows) do
        local key=tostring(p.id)
        local r=d.people[key]
        if not r and p.arrival and p.arrival>=0 then
            r={id=p.id,name=p.name,hf=p.hf,day=p.arrival,progress=0,
                refugee=d.war or next(d.cases)~=nil or (d.corridor or 0)>day}
            d.people[key]=r
            emit('acogida',r.refugee and 'Solicitud de asilo municipal' or 'Alta en el padrón',p.name..' se incorpora al programa de acogida.',{p})
        end
        if r then
            r.present=true
            if r.refugee and not r.protected and (d.asylum or (d.corridor or 0)>day) then r.protected=true end
            if not r.citizen then
                local law=s.charter and s.charter.laws.acogida
                local rate=1+(p.housed and 1 or 0)+(d.reception and 1 or 0)+(law and 1 or 0)
                if p.hard or r.refugee and not r.protected then rate=1 end
                r.progress=math.min(100,r.progress+rate)
                if r.progress==100 then
                    r.citizen=day
                    emit('acogida','Ciudadanía municipal',p.name..' obtiene el derecho a presentar su candidatura a la secretaría.',{p})
                end
            end
        end
    end
    d.day=day
end
function eligible(s,id)
    local r=s.foreign and s.foreign.people[tostring(id)]
    return not r or r.citizen~=nil
end
function admit(s,id,day,protection,emit)
    local r=s.foreign.people[tostring(id)]
    if not r or not r.present or r.citizen then return false end
    if protection then
        if not r.refugee or r.protected then return false end
        r.protected=true
    else
        if r.progress<50 then return false end
        r.citizen,r.progress=day,100
    end
    emit('acogida',protection and 'Asilo concedido' or 'Ciudadanía anticipada',r.name..' recibe el acuerdo municipal.',{{id=r.id,name=r.name,hf=r.hf}})
    return true
end
function opinion(d,id,ideology,day)
    local r=d.people[tostring(id)]
    local effect=r and (r.citizen and 4 or r.protected and 3 or r.refugee and -8 or d.reception and 2 or -3) or 0
    if (d.responseEnd or 0)>day then
        local harmony=ideology=='reforma' or ideology=='corona' or ideology=='apolitico'
        effect=effect+((d.response=='dialogo')==harmony and 4 or -4)
    end
    if (d.recognized or 0)>0 and ideology~='corona' then effect=effect+math.min(4,d.recognized) end
    return effect
end
