--@ module=true
-- Catálogo declarativo. Una muestra de tiempo equivale a 100 ticks libres.
branches={
    {key='metal',name='Industria y metalurgia',skill='SMELT',label='Fundición'},
    {key='campo',name='Agricultura y alimentación',skill='PLANT',label='Agricultura'},
    {key='sanidad',name='Medicina y sanidad',skill='DIAGNOSE',label='Diagnóstico'},
    {key='vivienda',name='Ingeniería y construcción',skill='CARPENTRY',label='Carpintería'},
    {key='ciencia',name='Ciencia y educación',skill='KNOWLEDGE_ACQUISITION',label='Aprendizaje'},
    {key='gestion',name='Administración y planificación económica',skill='ORGANIZATION',label='Organización'},
}
-- Tarea, producto, taller, nombre en castellano y recurso.
recipes={
    banco={'ConstructThrone','CHAIR','Carpenters','silla'},
    mesa={'ConstructTable','TABLE','Carpenters','mesa'},
    barril={'MakeBarrel','BARREL','Carpenters','barril'},
    cubo={'MakeBucket','BUCKET','Carpenters','cubo'},
    cama={'ConstructBed','BED','Carpenters','cama'},
    puerta={'ConstructDoor','DOOR','Carpenters','puerta'},
    arcon={'ConstructChest','BOX','Carpenters','cofre'},
    cajon={'ConstructBin','BIN','Carpenters','cajón'},
    ferula={'ConstructSplint','SPLINT','Carpenters','férula'},
    muleta={'ConstructCrutch','CRUTCH','Carpenters','muleta'},
    bloque={'ConstructBlocks','BLOCKS','Masons','bloques','stone'},
    molino={'ConstructQuern','QUERN','Masons','molino manual','stone'},
    mecanismo={'ConstructMechanisms','TRAPPARTS','Mechanics','mecanismo','stone'},
    carbon={'MakeCharcoal','BAR','WoodFurnace','carbón vegetal'},
}
projects={}
local function add(branch,key,title,short,days,prototype,count,benefit,effect,cross)
    local b=branches[branch]
    b.nodes=b.nodes or {}
    local requires={}
    if #b.nodes>0 then requires[1]=b.nodes[#b.nodes] end
    if cross then requires[#requires+1]=cross end
    assert(not projects[key] and recipes[prototype])
    projects[key]={key=key,branch=b.key,name=title,short=short,skill=b.skill,field=b.label,
        cost=days*120,prototype=prototype,count=count,benefit=benefit,reserve=effect,requires=requires}
    b.nodes[#b.nodes+1]=key
end
add(1,'series','Piezas normalizadas','Piezas',3,'cajon',1,'Reserva automática de mecanismos de piedra.','mecanismo')
add(1,'carbon','Carbonización controlada','Carbón',6,'mecanismo',2,'Reserva de combustible con hornos de leña.','carbon')
add(1,'turnos','Turnos de fundición','Turnos',9,'carbon',3,'Revisa hornos automáticos dos veces más a menudo.',nil,'censo')
add(2,'silos','Conservación de cosechas','Silos',2,'barril',1,'Repone barriles según recipientes vacíos.','barril')
add(2,'molienda','Molienda descentralizada','Molinos',5,'cubo',2,'Reserva de molinos manuales de piedra.','molino')
add(2,'raciones','Raciones por habitante','Raciones',8,'molino',1,'El plan repone comida y bebida por habitante.',nil,'censo')
add(3,'higiene','Higiene de las salas','Higiene',2,'cubo',1,'Reserva automática de cubos para el hospital.','cubo')
add(3,'fracturas','Traumatología','Férulas',4,'ferula',1,'Reserva automática de férulas de madera.','ferula')
add(3,'movilidad','Rehabilitación','Muletas',7,'muleta',2,'Reserva automática de muletas de madera.','muleta')
add(4,'modulos','Construcción modular','Bloques',3,'puerta',1,'Reserva automática de bloques de piedra.','bloque')
add(4,'dormitorios','Vivienda obrera','Camas',5,'cama',2,'Reserva de camas según los adultos sin dormitorio.','cama')
add(4,'privacidad','Aislamiento de estancias','Puertas',8,'bloque',3,'Repone puertas para dormitorios sin cerrar.','puerta')
add(5,'aulas','Aulas de formación','Aulas',1,'banco',1,'Admite dos investigadores por mesa en vez de uno.')
add(5,'grupos','Grupos de estudio','Grupos',4,'mesa',2,'Permite trabajar en dos proyectos a la vez.')
add(5,'tutoria','Tutoría científica','Tutoría',7,'arcon',2,'El mejor docente comparte su pericia con el equipo.',nil,'censo')
add(6,'censo','Censo de almacenes','Censo',2,'mesa',1,'Reserva automática de cajones de transporte.','cajon')
add(6,'revision','Revisión del quinquenio','Revisión',5,'cajon',2,'Permite cambiar prioridades con el plan en marcha.')
add(6,'ritmo','Nivelación de cargas','Ritmo',9,'arcon',3,'Asigna antes los encargos con mayor retraso relativo.',nil,'grupos')
-- Recetas de conjunto. El gestor produce las piezas mediante trabajos nativos.
kits={
    aulas={name='Puesto docente',items={'mesa','banco'}},
    silos={name='Estación de trasiego',items={'barril','cubo'}},
    fracturas={name='Puesto de primeros auxilios',items={'ferula','cubo','cama'}},
    movilidad={name='Equipo de rehabilitación',items={'muleta','ferula','banco'}},
    dormitorios={name='Dormitorio equipado',items={'cama','puerta','arcon'}},
    censo={name='Puesto de contabilidad',items={'cajon','mesa','banco'}},
}
preferences={consejos='vivienda',central='metal',anarquia='ciencia',reforma='sanidad',corona='gestion',apolitico='campo'}
interests={minas='metal',metal='metal',campo='campo',industria='ciencia',vivienda='vivienda',
    transporte='gestion',sanidad='sanidad',milicia='sanidad'}
function new()
    return {team={},work={},done={},history={},reserves={},messages={}}
end
function missing(d,p)
    for _,k in ipairs(p.requires) do if not d.done[k] then return projects[k] end end
end
function request(d,key,priority)
    local p=projects[key]
    if not p or d.done[key] or missing(d,p) or priority<0 or priority>3 then return false end
    local w=d.work[key] or {points=0,samples=0,authors={}}
    w.priority=priority
    if priority==0 then w.follow=nil end
    d.work[key]=w
    return true
end
function favored(d,ideology)
    if not d or not d.hall then return false end
    for key,w in pairs(d.work) do
        if w.priority==3 and projects[key].branch==preferences[ideology] then return true end
    end
    return false
end
function queue(d)
    local q={}
    for k,w in pairs(d.work) do
        if w.priority>0 and not d.done[k] then q[#q+1]=projects[k] end
    end
    table.sort(q,function(a,b)
        local x,y=d.work[a.key],d.work[b.key]
        if x.priority~=y.priority then return x.priority>y.priority end
        return a.key<b.key
    end)
    return q
end
function petition(d,sector)
    if not d or not d.hall then return end
    for _,b in ipairs(branches) do
        if b.key==interests[sector] then
            for _,k in ipairs(b.nodes) do
                if not d.done[k] and not missing(d,projects[k]) then return k end
            end
        end
    end
end
-- Una tarea terminada aporta una única muestra, aunque dos proyectos la pidan.
function specimen(d,job,tick,id,owner)
    local stamp=tostring(id)
    if d.tick==tick and d.ids[stamp] then return end
    local candidates=owner and {projects[owner]} or queue(d)
    for _,p in ipairs(candidates) do
        local w=d.work[p.key]
        if w and w.priority>0 and w.samples<p.count and recipes[p.prototype][1]==job then
            if d.tick~=tick then d.tick,d.ids=tick,{} end
            d.ids[stamp]=true
            w.samples=w.samples+1
            return p.key
        end
    end
end
function slots(d,tables) return tables*(d.done.aulas and 2 or 1) end
function step(d,now,tables,people,day,discover)
    if d.last and now<d.last+100 then return false end
    d.last=now
    local q=queue(d)
    if #q==0 or tables<1 then return false end
    local active={}
    for _,p in ipairs(q) do
        if d.work[p.key].points<p.cost then active[#active+1]=p end
        if #active>=(d.done.grupos and 2 or 1) then break end
    end
    local n=math.min(slots(d,tables),#people)
    local bonus=0
    if d.done.tutoria and n>1 then
        for i=1,n do bonus=math.max(bonus,people[i].teach//2+2) end
    end
    local changed=false
    for i=1,n do
        if #active==0 then break end
        local p=active[1+(i-1)%#active]
        local w,u=d.work[p.key],people[i]
        local amount=math.min(p.cost-w.points,10+u.skills[p.skill]+u.logic//2+bonus)
        if amount>0 then
            local k=tostring(u.id)
            local a=w.authors[k] or {id=u.id,hf=u.hf,name=u.name,points=0}
            a.points=a.points+amount
            w.authors[k]=a
            w.points=w.points+amount
            changed=true
        end
    end
    for _,p in ipairs(q) do
        local w=d.work[p.key]
        if w.points>=p.cost and w.samples>=p.count then
            local authors={}
            for _,a in pairs(w.authors) do authors[#authors+1]=a end
            table.sort(authors,function(a,b)
                if a.points~=b.points then return a.points>b.points end
                return a.id<b.id
            end)
            local record={key=p.key,day=day,authors=authors}
            d.history[#d.history+1]=record
            d.done[p.key]=day
            d.work[p.key]=nil
            changed=true
            discover(p,record)
        end
    end
    return changed
end
