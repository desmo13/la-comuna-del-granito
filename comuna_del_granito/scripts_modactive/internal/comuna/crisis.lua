--@ module=true
local admin=reqscript('internal/comuna/control')
local court=reqscript('internal/comuna/tribunal')
local law=reqscript('internal/comuna/constitucion')

titles={escandalo='Escándalo de corrupción',confianza='Crisis de confianza',protesta='Protesta popular',
    choque='Conflicto institucional',poder='Concentración excesiva de poder',corona='Movimiento de restauración monárquica',
    constitucion='Crisis constitucional',escision='División interna del partido',reforma='Demanda de reforma democrática',
    dimision='Dimisión de un dirigente'}
local function start(e,k,text)
    local d=e.d
    if d.pending.kind or (d.cool[k] or 0)>e.day then return false end
    d.pending={kind=k,day=e.day,text=text,head=e.s.secretariat and e.s.secretariat.id}
    e.log('crisis_politica',titles[k],text)
    e.alert(titles[k]..' · Consulta el libro de actas.')
    return true
end
function daily(e)
    local d,s=e.d,e.s
    local a=d.stats
    if d.reviewed==e.day then return end
    d.reviewed=e.day
    if d.pending.kind then
        if e.day-d.pending.day>=14 then resolve(e,'aplazar');admin.measure(e) end
        return
    end
    local head=e.official('secretaria')
    local strikes,demands=0,0
    for _,g in pairs(s.unions or {}) do
        if type(g)=='table' and g.members then
            if g.stop then strikes=strikes+1 end
            if g.claim then demands=demands+1 end
        end
    end
    local groups=s.factions and s.factions.groups or {}
    local royal=groups.corona
    local reform=(groups.reforma and groups.reforma.influence or 0)+(groups.anarquia and groups.anarquia.influence or 0)
    local divided=0
    for k,g in pairs(groups) do
        if k~='corona' and g.influence>=20 and g.support<50 then divided=divided+1 end
    end
    local function sustained(key,condition,days)
        d.since=d.since or {}
        d.since[key]=condition and (d.since[key] or e.day) or nil
        return d.since[key] and e.day-d.since[key]>=days
    end
    local blocked=sustained('vacante',d.open>0 and (not e.official('juez') or not e.official('control')),28)
    local monopoly=sustained('poder',a.poder>=80 and #e.roll>=5,21)
    local low=sustained('confianza',a.confianza<35,7)
    if a.corrupcion>0 and start(e,'escandalo','Hay condenas firmes en vigor. Se solicita una revisión de los cargos.') then return end
    if blocked and start(e,'constitucion','Hay causas abiertas y una vacante judicial o de Control desde hace 28 días.') then return end
    if head and low and head.profile.signals.traits.DUTIFULNESS>=65 and head.profile.satisfaction<40
        and start(e,'dimision',head.name..' ofrece su dimisión tras una semana sin confianza.') then return end
    if royal and royal.influence>=30 and a.confianza<45 and
        start(e,'corona','La Liga de la Corona reúne un '..royal.influence..'% de influencia con la confianza por debajo del 45%.') then return end
    if strikes>0 and demands>0 and a.confianza<55 and start(e,'protesta',strikes..' sectores en huelga y '..demands..' demandas pendientes.') then return end
    if d.open>0 and e.official('juez') and a.independencia<50 and
        start(e,'choque','La judicatura tramita denuncias con una independencia del '..a.independencia..'%.') then return end
    if monopoly and start(e,'poder','Tres semanas con al menos cinco competencias en una misma mano.') then return end
    if low and start(e,'confianza','La confianza institucional lleva una semana por debajo del 35%.') then return end
    if divided>=2 and start(e,'escision',divided..' facciones de peso mantienen un apoyo inferior al 50%.') then return end
    if reform>=45 and a.apertura<40 and not d.reforms.abierta then
        start(e,'reforma','Tribuna Social y Talleres Libres suman un '..reform..'% de influencia con escasa transparencia.')
    end
end
function reform(e,k)
    local d=e.d
    if k~='abierta' and k~='turnos' or d.reforms[k] then return 'Reforma no disponible.' end
    if not e.official('control') and not d.pending.kind then return 'Hace falta una propuesta de Control.' end
    local pass,tally=admin.tally(e,function(v,u)
        local p=v.profile
        return p.ideology=='reforma' or p.ideology=='anarquia' or u and p.ideology=='consejos'
            or p.satisfaction<45 or p.signals.values.FAIRNESS>=10 or p.conviction<35
    end)
    if pass then
        d.reforms[k]=true
        if k=='turnos' then
            local seen={}
            if e.s.secretariat then seen[e.s.secretariat.id]=true end
            for _,role in ipairs(admin.roles) do
                local o=d.offices[role]
                if o and seen[o.id] then admin.remove(e,role,'Rotación de cargos')
                elseif o then seen[o.id]=true end
            end
        end
    end
    local msg=(k=='abierta' and 'Fiscalización abierta' or 'Rotación y turnos protegidos')..
        (pass and ' aprobada. ' or ' rechazada. ')..tally
    e.log('control','Reforma administrativa',msg)
    return msg,pass
end
local decisions={protesta='reparto',corona='culto',escision='autonomia',constitucion='mandato',
    escandalo='prensa',confianza='prensa',choque='prensa',poder='mandato',reforma='prensa'}
function bill(e)
    local k=decisions[e.d.pending.kind]
    if k and not law.active(e.s,k) and not e.s.charter.bill then return law.law(k) end
end
function resolve(e,choice)
    local d,s=e.d,e.s
    local x=d.pending
    local k=x.kind
    if not k then return 'Sin crisis pendiente.' end
    local msg,delta
    if choice=='congreso' then
        -- Sesión adicional independiente. No se reinician los límites del pleno anual.
        local pass,tally=admin.tally(e,function(v,u)
            local p=v.profile
            return p.satisfaction>=50 and not (u and s.unions[u].stop) and not
                (k=='corona' and p.ideology=='corona') and not (s.secretariat and court.restricted(s,s.secretariat.id))
        end)
        msg='Congreso extraordinario · '..tally
        if not pass and s.secretariat then
            admin.remove(e,'secretaria','Cese por pérdida de confianza')
            msg=msg..'. Se abre la elección de la secretaría.'
        elseif pass then msg=msg..'. Confianza ratificada.' end
        delta=pass and 4 or 1
        e.log('congreso','Congreso extraordinario',msg)
    elseif choice=='dimision' and s.secretariat and x.head==s.secretariat.id then
        admin.remove(e,'secretaria','Dimisión')
        msg,delta='Dimisión aceptada. Se abre la sucesión.',3
    elseif choice=='ley' and bill(e) then
        local l=bill(e)
        if not law.propose(s,l.key,e.day) then return 'La mesa ya está ocupada.' end
        law.debate(s,k=='protesta' and 'sindicatos' or 'publica',e.day)
        msg,delta='Pasa a debate · '..l.name,2
    elseif choice=='abierta' or choice=='turnos' then
        local pass
        msg,pass=reform(e,choice)
        delta=pass and 6 or -3
    elseif choice=='aplazar' then
        msg,delta='Sin acuerdo. Retraso administrativo durante 14 días y pérdida de confianza.',-8
        d.stoppage=e.day+14
    else return 'Esta vía de resolución ya no está disponible.' end
    d.trust=math.max(-20,math.min(20,d.trust+delta))
    x.finish,x.result,x.delta,x.choice=e.day,msg,delta,choice
    table.insert(d.crises,x)
    d.cool[k]=e.day+84
    d.pending={}
    e.log('crisis_politica',titles[k]..' · resolución',msg)
    return msg
end

function opinion(s,id,ideology,day)
    local d=s.justice
    if not d or not d.stats then return 0 end
    local a=d.stats
    local value=d.trust//2-a.corrupcion//8
    if ideology=='central' then value=value+(a.eficiencia-65)//12
    elseif ideology=='anarquia' then value=value+(50-a.poder)//8
    elseif ideology=='reforma' then value=value+(a.independencia+a.apertura-100)//16
    elseif ideology=='consejos' then value=value+(a.igualdad-70)//10 end
    local k=d.pending.kind
    if k then value=value-(k=='corona' and ideology=='corona' and 10 or 4) end
    local last=d.crises[#d.crises]
    if last and day-last.finish<28 and last.kind=='corona' and ideology=='corona' then
        value=value+(last.choice=='ley' and 6 or -4)
    end
    return math.max(-18,math.min(12,value))
end
