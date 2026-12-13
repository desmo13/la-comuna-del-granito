--@ module=true
local court=reqscript('internal/comuna/tribunal')
local law=reqscript('internal/comuna/constitucion')
local archive=reqscript('internal/comuna/archivo')
local economy=reqscript('internal/comuna/quinquenio')
local person=archive.person
roles={'juez','control','plan','vivienda','registro'}
names={juez='Judicatura',control='Control Obrero',plan='Intervención del plan',vivienda='Vivienda',registro='Registro público',secretaria='Secretaría'}
functions={
    juez='Resuelve las vistas y los recursos. Se aparta si tiene intereses en el caso.',
    control='Instruye causas, fiscaliza el plan y propone revocaciones y reformas.',
    plan='Evita el aplazamiento de órdenes del plan por saturación y permite auditar cada semana.',
    vivienda='Revisa el reparto de dormitorios. El riesgo de favoritismo depende de la persona designada.',
    registro='Publica balances cada 28 días, agiliza los trámites y documenta las resoluciones.',
}
indicators={{'eficiencia','Eficiencia administrativa'},{'carga','Burocratización'},{'apertura','Transparencia'},
    {'corrupcion','Corrupción acreditada'},{'igualdad','Igualdad material'},{'confianza','Confianza institucional'},
    {'poder','Concentración de poder'},{'independencia','Independencia judicial'}}
local function clamp(n) return math.max(0,math.min(100,math.floor(n))) end
local function active(e,k) return e.s.charter.laws[k] end
function office(e,k)
    local o=k=='secretaria' and e.s.secretariat or e.d.offices[k]
    if o and (not o.finish or o.finish>e.day) and not court.restricted(e.s,o.id) then return e.people[o.id] end
end
function merit(v)
    local a=v.profile.signals
    return clamp((a.traits.DUTIFULNESS+a.traits.ALTRUISM+100+a.values.FAIRNESS+a.values.LAW)/4+(v.leadership or 0))
end
function risk(e,v)
    local a=v.profile.signals
    local x=e.d.privilege[tostring(v.id)]
    return clamp(75-merit(v)+a.values.POWER//2+(100-a.traits.ALTRUISM)//4+
        math.min(15,x and x.days or 0)+(e.d.stats and e.d.stats.poder or 0)//6-
        (e.d.reforms.turnos and 20 or 0)-(e.official('control') and 10 or 0))
end
function tally(e,fn)
    local r=law.scrutinize(e.s,e.roll,fn)
    return r.pass,('Votos %d/%d · consejos %d/%d · escrutinio %d/%d'):format(r.yes,r.total,r.sy,r.st,r.forVotes,r.seats)
end
function appoint(e,k,v)
    local d,s=e.d,e.s
    if not functions[k] or not v or not e.people[v.id] or not court.eligible(s,v.id,e.day) or
        s.foreign and not reqscript('internal/comuna/exterior').eligible(s,v.id) then return 'Candidatura no habilitada.' end
    local head=e.official('secretaria')
    if s.secretariat and s.secretariat.id==v.id and not head then return 'Secretaría suspendida.' end
    if d.reforms.turnos and head and head.id==v.id then return 'La rotación impide acumular la secretaría y otra competencia.' end
    local judicial=k=='juez' or k=='control'
    local elect=judicial and s.charter.system~='central'
    local previous=d.offices[k]
    if previous and previous.id==v.id then return 'Ya ocupa este puesto.' end
    if judicial and head and head.id==v.id then return 'La secretaría no puede fiscalizarse a sí misma.' end
    for other,o in pairs(d.offices) do
        if other~=k and o.id==v.id and (judicial or other=='juez' or other=='control' or d.reforms.turnos) then
            return 'Incompatibilidad de cargos. Hay que relevar al titular anterior.'
        end
    end
    local msg='Nombramiento ejecutivo'
    if elect then
        local pass
        pass,msg=tally(e,function(u)
            return u.id==v.id or merit(v)+(u.profile.ideology==v.profile.ideology and 9 or 0)
                >=38+u.profile.conviction//7
        end)
        if not pass then
            e.log('eleccion','Candidatura rechazada · '..names[k],v.name..'. '..msg,{person(v)})
            return 'Rechazada. '..msg
        end
    elseif judicial and not head then return 'Hace falta una secretaría electa para el nombramiento.' end
    local o=person(v)
    o.day,o.finish=e.day,e.day+s.charter.term*84
    d.offices[k]=o
    local tie=head and not elect and e.link(head,v)
    if not elect and head and (head.id==v.id or tie) then
        local best=merit(v)
        for _,u in ipairs(e.roll) do
            if u.id~=head.id and court.eligible(s,u.id,e.day) and not e.link(head,u)
                and (not s.foreign or reqscript('internal/comuna/exterior').eligible(s,u.id)) then
                local can=true
                for role,a in pairs(d.offices) do
                    if a.id==u.id and (judicial or role=='juez' or role=='control' or d.reforms.turnos) then can=false end
                end
                if can then best=math.max(best,merit(u)) end
            end
        end
        local key='cargo/'..head.id..'/'..k..'/'..e.day..'/'..v.id
        local title=head.id==v.id and 'Abuso de autoridad' or tie=='familia' and 'Nepotismo' or 'Favoritismo'
        court.signal(e,key,head,title,'acta',names[k]..' para '..v.name..' · '..(tie or 'autodesignación'),false,v)
        local gap=best-merit(v)
        court.signal(e,key,head,title,'baremo',('Mérito %d frente a %d de la mejor alternativa sin vínculos.'):format(merit(v),best),
            gap>=15 or head.id==v.id and gap>0)
    end
    e.log(elect and 'eleccion' or 'control',names[k]..' · '..v.name,msg,{person(v)})
    return msg..' · '..v.name
end

function remove(e,k,reason)
    local o=k=='secretaria' and e.s.secretariat or e.d.offices[k]
    if not o then return end
    if k=='secretaria' then
        e.s.secretariat=nil
        e.s.last_nomination=nil
        e.d.replace=o.id
    else e.d.offices[k]=nil end
    e.log('control',reason..' · '..names[k],o.name,{person(o)})
    return true
end
function recall(e,k)
    local o=k=='secretaria' and e.s.secretariat or e.d.offices[k]
    local inspector=e.official('control')
    if not o or not inspector or inspector.id==o.id or e.link(inspector,o) then
        return 'Se requiere un responsable de Control imparcial.'
    end
    if e.s.charter.system=='central' and not court.restricted(e.s,o.id) and not e.d.reforms.abierta then
        return 'El sistema central exige condena firme o reforma de fiscalización abierta.'
    end
    local pass,msg=tally(e,function(v,union)
        return v.id~=o.id and (court.restricted(e.s,o.id) or v.profile.satisfaction<40
            or union and e.s.unions[union].stop or e.d.stats.poder>=70 and v.profile.ideology=='anarquia')
    end)
    e.log('control','Solicitud de revocación · '..o.name,msg,{person(o)})
    if pass then
        remove(e,k,'Revocación aprobada')
        e.d.recalled=e.d.recalled or {}
        e.d.recalled[tostring(o.id)]=e.day+28
    end
    return (pass and 'Revocación aprobada. ' or 'Solicitud rechazada. ')..msg
end

-- El turno ordinario ya está ordenado por necesidad. Sólo se mueve un puesto
-- elegible si alguien quedaría efectivamente sin dormitorio. Nunca se desaloja.
function priority(e,queue,free)
    local v=e.official('vivienda') or e.official('secretaria')
    if not v or #free==0 or #free>=#queue or e.d.reforms.turnos or risk(e,v)<55 then return end
    local first=queue[1]
    if first.room or first.protected or not e.people[first.id] then return end
    for i=#free+1,#queue do
        local p=queue[i]
        local w=e.people[p.id]
        local self=p.id==v.id
        local tie=w and (self or e.link(v,w))
        if tie and not p.room and p.spouse~=first.id and not p.protected and
            (p.mood>first.mood or active(e,'acogida') and first.newcomer and not p.newcomer) then
            table.remove(queue,i)
            table.insert(queue,1,p)
            return function(room)
                local key='turno/'..e.day..'/'..room.id
                local title=self and 'Apropiación de vivienda colectiva' or 'Favoritismo en el reparto'
                local bypass=active(e,'acogida') and first.newcomer and not p.newcomer
                court.signal(e,key,v,title,'asignación','Dormitorio '..room.id..' asignado a '..w.name..' · '..(self and 'uso propio' or tie),false,w)
                court.signal(e,key,v,title,'cola',e.people[first.id].name..' tenía prioridad por '..(bypass and 'la ley de acogida.' or 'estrés.'),true,e.people[first.id])
                if bypass then court.signal(e,key,v,title,'ley','Se omitió el derecho de acogida vigente.',true) end
            end
        end
    end
end

local function survey(e)
    local d=e.d
    local values,rooms={},{}
    local homeless=0
    for _,p in ipairs(e.rows) do
        if p.adult then
            rooms[p.id]=p.room
            if not p.room then homeless=homeless+1 else values[#values+1]=p.room.score end
        end
    end
    table.sort(values)
    local median=values[(#values+1)//2] or 0
    d.median,d.homeless=median,homeless
    local seen={}
    for _,k in ipairs({'secretaria','juez','control','plan','vivienda','registro'}) do
        local u=e.official(k)
        if u and not seen[u.id] then
            seen[u.id]=true
            local room=rooms[u.id]
            local key=tostring(u.id)
            local a=d.privilege[key] or {days=0}
            a.score=room and room.score or 0
            local luxury=a.score>=math.max(18,median*2) and homeless>0
            a.days=math.max(0,math.min(84,a.days+(luxury and 1 or -1)))
            d.privilege[key]=a
            if luxury and a.days>=7 then
                local token='lujo/'..key..'/'..room.id..'/'..e.day//84
                court.signal(e,token,u,'Posible privilegio de vivienda','catastro',
                    ('Dormitorio %d · valor %d, mediana %d. Sin dormitorio %d.'):format(room.id,a.score,median,homeless),false)
            end
        end
    end
    for key in pairs(d.privilege) do
        if not seen[tonumber(key)] then d.privilege[key]=nil end
    end
    local h=e.official('secretaria')
    local mandate=e.s.secretariat
    if h and mandate.promise and not mandate.checked then
        local p=mandate.promise
        if active(e,p.key) then mandate.checked='cumplido'
        elseif e.day>=p.due then
            mandate.checked='pendiente'
            local key='promesa/'..h.id..'/'..p.due
            court.signal(e,key,h,'Compromiso electoral incumplido','programa',law.law(p.key).name,false)
            local debated=false
            for _,r in ipairs(e.s.charter.history) do
                if r.day>=p.start and r.key==p.key and not r.repeal then debated=true end
            end
            local bill=e.s.charter.bill
            debated=debated or bill and bill.key==p.key
            court.signal(e,key,h,'Compromiso electoral incumplido','pleno',
                debated and 'La medida sí llegó al pleno.' or 'No consta propuesta al vencer el plazo.',not debated,
                nil,not debated and bill and bill.start<=p.start and 'El pleno estuvo ocupado durante todo el plazo.' or nil)
        end
    end
end

function measure(e)
    local d,s=e.d,e.s
    local support,offices,counts,max,open=0,0,{},0,0
    for _,v in ipairs(e.roll) do support=support+v.profile.satisfaction end
    local n=math.max(1,#e.roll)
    local function count(id)
        counts[id]=(counts[id] or 0)+1
        max=math.max(max,counts[id])
    end
    local head=e.official('secretaria')
    if head then count(head.id) end
    local capacity=18
    for _,k in ipairs(roles) do
        local v=e.official(k)
        if v then
            offices=offices+1
            count(v.id)
            capacity=capacity+4+merit(v)//10+(k=='registro' and 6 or 0)
        elseif head then count(head.id) end
    end
    local convicted=0
    for _,c in ipairs(d.cases) do
        if c.stage=='firme' then convicted=convicted+1
        elseif c.stage~='absuelto' and c.stage~='archivo' and c.stage~='reintegrado' then open=open+1 end
    end
    local units=0
    for _,u in pairs(s.unions or {}) do if type(u)=='table' and u.members and #u.members>0 then units=units+1 end end
    for _,a in ipairs({'science','planning','foreign','archiveHall','welfare'}) do if s[a] then units=units+1 end end
    for _,on in pairs(s.charter.laws) do if on then units=units+1 end end
    local load=10+n//4+units*2+open*3+offices
    local power=clamp(max*100/6)
    local judge=e.official('juez')
    local check=e.official('control')
    local access=clamp(10+(active(e,'prensa') and 25 or 0)+(check and 15 or 0)+(d.reforms.abierta and 20 or 0)+
        (d.published and e.day-d.published<=28 and 30 or 0))
    local independent=judge and clamp((s.charter.system=='central' and 40 or 75)+(check and 15 or 0)
        +(d.reforms.abierta and 10 or 0)-(head and e.link(head,judge) and 35 or 0)) or 0
    local corruption=clamp(convicted*100/math.max(1,offices+(head and 1 or 0)))
    d.stats={eficiencia=clamp(100*capacity/load),carga=clamp(100*load/(load+capacity)),
        apertura=access,corrupcion=corruption,igualdad=d.equality or 100,
        confianza=clamp(support/n+(access-50)//5-corruption//4+d.trust),poder=power,independencia=independent}
    d.load,d.capacity,d.open=load,capacity,open
    d.delay=(not e.official('plan') and load>capacity*2) or (d.stoppage or 0)>e.day
    return d.stats
end
function publish(e)
    local d=e.d
    if d.published==e.day then return 'Ya existe un parte de hoy.' end
    if not e.official('control') and not e.official('registro') then return 'Designa a Control o al Registro.' end
    if e.s.charter.system=='central' and not (d.reforms.abierta or active(e,'prensa') or e.official('secretaria')) then
        return 'Sin autorización ejecutiva. Hace falta libertad de prensa o fiscalización abierta.'
    end
    d.published=e.day
    local a=measure(e)
    local references=0
    for _,r in pairs(d.native) do
        if r.mode=='Embezzlement' or r.mode=='Bribery' then references=references+1 end
    end
    local msg=('Carga %d/%d · causas abiertas %d · corrupción acreditada %d%% · igualdad %d%% · confianza %d%%.'):format(
        d.load,d.capacity,d.open,a.corrupcion,a.igualdad,a.confianza)
    if references>0 then
        msg=msg..' Registros nativos de soborno o malversación · '..references..'. Se tramitan exclusivamente en Justicia DF.'
    end
    for _,l in ipairs(law.laws) do
        if d.gaps and d.gaps[l.key] then
            msg=msg..' '..l.name..' · permisos por verificar '..d.gaps[l.key]..'. Puede haber un trabajo incompatible.'
        end
    end
    table.insert(d.reports,{day=e.day,title='Informe de transparencia',text=msg})
    e.log('control','Informe de transparencia',msg)
    return msg
end
function audit(e,p,r)
    local d=e.d
    if not e.official('control') then return 'Se necesita un responsable de Control.' end
    if not p or not r or r.days==0 then return 'Faltan observaciones del plan.' end
    if d.nextAudit and e.day<d.nextAudit then return 'Próxima auditoría · '..archive.date(d.nextAudit) end
    d.nextAudit=e.day+(e.official('plan') and 7 or 14)
    local title='Auditoría del plan '..p.number
    local lines={('%d días observados · %d de escasez · balance %d%%.'):format(r.days,r.hardDays,r.balance)}
    for _,a in ipairs(economy.sectors) do
        local goal=p.goals[a.key]
        if goal.target>0 then
            lines[#lines+1]=('%s · %d de %d · prioridad %d'):format(a.name,r.totals[a.key] or 0,goal.target,goal.priority)
        end
    end
    if r.hardDays*4>=r.days then
        lines[#lines+1]='Alerta de abastecimiento. Se recomienda prioridad de subsistencia.'
        d.alert=e.day+28
    end
    local text=table.concat(lines,'\n')
    table.insert(d.reports,{day=e.day,title=title,text=text})
    e.log('control',title,text)
    return lines[1]
end
-- Un balance administrativo completo se hace una vez por día de juego.
function daily(e)
    local d=e.d
    if d.last==e.day then return end
    d.last=e.day
    court.tick(e)
    for _,k in ipairs(roles) do
        local o=d.offices[k]
        if o and (not e.people[o.id] or e.day>=o.finish or e.s.secretariat and
            o.id==e.s.secretariat.id and (k=='juez' or k=='control')) then remove(e,k,'Fin del cargo') end
    end
    if e.rows then
        local gaps={}
        local w=e.s.welfare
        if w and w.day==e.day then
            for _,p in ipairs(e.rows) do
                local id=tostring(p.id)
                if p.adult and not p.duty and not p.resting and not w.leave[id] and e.day>=(p.nextRest or 0) then
                    local k=p.mood<=1 and active(e,'jornada') and 'jornada'
                        or p.prayer and active(e,'culto') and 'culto'
                        or p.squad and active(e,'servicio') and 'servicio'
                    if k then gaps[k]=(gaps[k] or 0)+1 end
                end
            end
        end
        d.gaps=gaps
        d.equality=clamp(100-reqscript('internal/comuna/hogares').summary(e.rows).gini)
        survey(e)
    end
    measure(e)
    if e.official('registro') and e.day-(d.published or -28)>=28 then publish(e) end
    if not d.samples[1] or e.day-d.samples[#d.samples].day>=7 then
        table.insert(d.samples,{day=e.day,stats=d.stats})
        if #d.samples>12 then table.remove(d.samples,1) end
        if d.trust~=0 then d.trust=d.trust+(d.trust<0 and 1 or -1) end
    end
end
