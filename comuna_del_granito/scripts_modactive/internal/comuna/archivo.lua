--@ module=true
-- Libro independiente del censo. Los artículos apuntan a hechos inmutables.
local law=reqscript('internal/comuna/constitucion')
function new()
    return {events={},issues={},cursor=0,crises={},plans=0,laws=0}
end
function date(day)
    return ('Año %d · día %d'):format(day//336,day%336+1)
end
function person(v)
    return {id=v.id,name=v.name,hf=v.hf}
end
function add(b,day,kind,title,body,people)
    local e={day=day,kind=kind,title=title,body=body,people=people or {},id=#b.events+1}
    b.events[e.id]=e
    b.dirty=true
    return e
end
function mentions(e,id,hf)
    for _,p in ipairs(e.people) do
        if id and id==p.id or hf and hf>=0 and hf==p.hf then return true end
    end
    return false
end

function discovery(b,p,record)
    local names,people={},{}
    for _,author in ipairs(record.authors) do
        names[#names+1]=author.name
        people[#people+1]=person(author)
    end
    add(b,record.day,'ciencia',p.name,'La Academia registra el hallazgo de '..table.concat(names,', ')..'. '..p.benefit,people)
end
local function balance(b,day,p,r,label)
    local body=('Producción ponderada del %d%%. Balance del %d%%. Se observaron %d días de escasez en %d días registrados.'):format(
        r.output,r.balance,r.hardDays,r.days)
    add(b,day,'plan',('Plan %d · %s · %s'):format(p.number,label,r.verdict),body)
end
-- También recoge varios cierres si el calendario salta un aniversario.
function sync(b,s)
    local c=s.charter
    if c and not b.constitution then
        local sys=law.systems[c.system]
        add(b,c.day,'gobierno','Se aprueba la constitución',sys.name..'. '..sys.rule)
        b.constitution=true
    end
    if c then
        for i=b.laws+1,#c.history do
            local r=c.history[i]
            local result=r.pass and (r.repeal and 'Derogada' or 'Aprobada') or (r.repeal and 'Derogación rechazada' or 'Rechazada')
            add(b,r.day,'ley',result..' · '..law.law(r.key).name,
                ('La propuesta recibió %d de %d votos ciudadanos. Resultado constitucional de %d sobre %d.'):format(r.yes,r.total,r.forVotes,r.seats))
            b.laws=i
        end
    end
    local book=s.planning
    if not book then return end
    for i=b.plans+1,#book.history+(book.active and 1 or 0) do
        local p=book.history[i] or book.active
        if b.start~=p.start then
            b.start,b.years=p.start,0
            add(b,p.start,'plan','Se aprueba el plan '..p.number,'La comisión abre un quinquenio de producción.')
        end
        for j=b.years+1,#p.years do
            balance(b,p.start+j*336,p,p.years[j],'Año '..j)
            b.years=j
        end
        if p.result then
            balance(b,p.start+1680,p,p.result,'Cierre')
            b.plans=i
        end
    end
end

function shortage(b,day,s)
    for _,supply in ipairs({{'food','alimentos',s.hungry},{'drink','bebidas',s.thirsty}}) do
        local key,name,need=table.unpack(supply)
        local started=b.crises[key]
        local low=s[key..'Low']
        if low and not started then
            b.crises[key]=day
            add(b,day,'crisis','Escasez de '..name,
                ('El recuento arroja %d unidades disponibles para %d habitantes. Casos graves de %s registrados: %d.'):format(
                    s[key],s.pop,key=='food' and 'hambre' or 'sed',need))
        elseif not low and started then
            b.crises[key]=nil
            add(b,day,'recuperacion','Se recuperan las reservas de '..name,
                ('El periodo de escasez comenzó el día %d del año %d y duró %d días entre observaciones.'):format(
                    started%336+1,started//336,day-started))
        end
    end
end
-- Solo publicamos faltas que han impedido cursar una orden del plan.
local reasons={
    ['Falta mena disponible']='mineral',['Falta combustible']='combustible',
    ['Falta madera']='madera',['Falta cuero']='cuero',
    ['Falta un recipiente vacío']='recipientes vacíos',
    ['Faltan plantas aptas para destilar']='plantas para destilar',
}
function supplyReport(b,day,number,sectors,previous,current)
    local changed=false
    for _,sector in ipairs(sectors) do
        local reason=current[sector.key]
        if reasons[reason] and reason~=previous[sector.key] then
            add(b,day,'material','Escasez de '..reasons[reason],
                ('Plan %d · %s. %s. La comisión no ha podido cursar la orden del sector.'):format(number,sector.name,reason))
            changed=true
        end
    end
    return changed
end
local conflict={asedio=true,campana=true,derrota=true,justicia=true,control=true,crisis_politica=true,material=true,crisis=true,huelga=true,accidente=true,demanda=true}
local interests={
    consejos={huelga=5,demanda=5,congreso=3},central={asedio=6,campana=5,servicio=4,comercio=4,plan=5,ciencia=4,gobierno=4},
    anarquia={control=5,crisis_politica=5,huelga=5,accidente=5,crisis=4},reforma={justicia=5,control=4,acogida=4,ley=5,eleccion=4,demanda=2},
    corona={campana=7,derrota=5,diplomacia=5,gobierno=5,victoria=5,eleccion=4},apolitico={vida=5,crisis=5,llegada=4},
}
local opinion={
    consejos='Que los talleres tengan voz en la próxima decisión.',
    central='Hace falta coordinar los esfuerzos desde la secretaría.',
    anarquia='Dejemos la respuesta en manos de las asambleas locales.',
    reforma='Conviene someter las medidas a debate público.',
    corona='También merecen atención las costumbres del reino.',
    apolitico='Antes de abrir otro debate, atendamos las necesidades cotidianas.',
}
function issue(b,s,day,author,roll)
    if b.issues[#b.issues] and b.issues[#b.issues].number>=s.local_editions then return end
    local free=law.active(s,'prensa')
    local ideology=author and author.profile.ideology
    local focus=interests[ideology] or {}
    local articles={}
    for i=b.cursor+1,#b.events do
        local e=b.events[i]
        local weight=(focus[e.kind] or 0)+(free and conflict[e.kind] and 3 or 0)
        if e.kind=='crisis' and law.active(s,'reparto') or e.kind=='demanda' and law.active(s,'autonomia') then
            weight=weight+6
        end
        local title=e.title
        if conflict[e.kind] and not free then
            weight=weight-9
            title='Parte del comité · '..e.title
        end
        local context
        if e.kind=='crisis' and law.active(s,'reparto') then
            context='La ley de subsistencia da preferencia al abastecimiento en el plan.'
        elseif e.kind=='demanda' and law.active(s,'autonomia') then
            context='La autonomía sindical permite negociar prórrogas de hasta 28 días.'
        elseif e.kind=='accidente' and law.active(s,'jornada') then
            context='La jornada protegida prevé descanso para quienes sufran estrés grave.'
        elseif e.kind=='llegada' and law.active(s,'acogida') then
            context='El derecho de acogida da prioridad a los recién llegados sin dormitorio.'
        elseif e.kind=='huelga' and free then
            context='La redacción recuerda que el paro afecta a los trabajos pendientes del sector.'
        end
        articles[#articles+1]={ref=i,title=title,weight=weight,context=context}
    end
    table.sort(articles,function(x,y)
        if x.weight==y.weight then
            local dx,dy=b.events[x.ref].day,b.events[y.ref].day
            if dx~=dy then return dx>dy end
            return x.ref>y.ref
        end
        return x.weight>y.weight
    end)
    if #articles==0 then
        articles[1]={title='El censo de la fortaleza',body=('Hoy constan %d adultos presentes. No hay nuevas actas desde la tirada anterior.'):format(#roll)}
    end
    local n={number=s.local_editions,day=day,author=author and person(author),ideology=ideology,
        free=free,comment=free and opinion[ideology] or nil,articles=articles}
    b.issues[#b.issues+1]=n
    b.cursor=#b.events
    b.dirty=true
    return n
end
