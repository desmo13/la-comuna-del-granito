--@ module=true
-- Catálogo declarativo. Una muestra de tiempo equivale a 100 ticks libres.
branches={
    {key='metal',name='Industria y metalurgia',skill='SMELT',label='Fundición'},
    {key='campo',name='Agricultura y abastecimiento',skill='PLANT',label='Agricultura'},
    {key='gestion',name='Administración y planificación',skill='ORGANIZATION',label='Organización'},
    {key='defensa',name='Defensa y logística militar',skill='LEADERSHIP',label='Liderazgo'},
    {key='yunque',name='Arsenal de la milicia',skill='MECHANICS',label='Mecánica'},
}
-- Tarea, producto, taller, nombre en castellano y recurso.
recipes={
    banco={'ConstructThrone','CHAIR','Carpenters','silla'},
    mesa={'ConstructTable','TABLE','Carpenters','mesa'},
    barril={'MakeBarrel','BARREL','Carpenters','barril'},
    cubo={'MakeBucket','BUCKET','Carpenters','cubo'},
    arcon={'ConstructChest','BOX','Carpenters','cofre'},
    cajon={'ConstructBin','BIN','Carpenters','cajón'},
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
        cost=days*1200,prototype=prototype,count=count,benefit=benefit,reserve=effect,requires=requires}
    b.nodes[#b.nodes+1]=key
end
add(1,'series','Piezas normalizadas','Piezas',3,'cajon',1,'Reserva automática de mecanismos de piedra.','mecanismo')
add(1,'carbon','Carbonización controlada','Carbón',6,'mecanismo',2,'Reserva de combustible con hornos de leña.','carbon')
add(1,'turnos','Turnos de fundición','Turnos',9,'carbon',3,'Revisa hornos automáticos dos veces más a menudo.',nil,'censo')
add(2,'silos','Conservación de cosechas','Silos',2,'barril',1,'Repone barriles según recipientes vacíos.','barril')
add(2,'molienda','Molienda descentralizada','Molinos',5,'cubo',2,'Reserva de molinos manuales de piedra.','molino')
add(2,'raciones','Raciones por habitante','Raciones',8,'molino',1,'El plan repone comida y bebida por habitante.',nil,'censo')
add(3,'censo','Censo de almacenes','Censo',2,'mesa',1,'Reserva automática de cajones de transporte.','cajon')
add(3,'revision','Revisión del quinquenio','Revisión',5,'cajon',2,'Permite cambiar prioridades con el plan en marcha.')
add(3,'ritmo','Nivelación de cargas','Ritmo',9,'arcon',3,'Asigna antes los encargos con mayor retraso relativo.',nil,'series')
add(4,'intendencia','Intendencia de campaña','Intendencia',3,'cajon',2,'Habilita el capote y la mochila de marcha.',nil,'censo')
add(4,'socorro','Puestos de socorro','Socorro',5,'cubo',2,'Repone férulas según pacientes y reservas del puesto.')
add(4,'relevo','Turnos de retaguardia','Relevos',8,'arcon',2,'Coordina relevos y repone mochilas de reserva.',nil,'series')
add(5,'alba','Sello del alba','Alba',4,'mecanismo',1,'Da acceso al revólver de ecos y a la carabina de aurora.',nil,'intendencia')
add(5,'eco','Sello del eco','Eco',6,'mecanismo',2,'Desbloquea el fusil avanzado y la ametralladora de centellas.',nil,'series')
add(5,'anima','Sello del ánima','Ánima',10,'mecanismo',3,'Permite esculpir corazones y despertar constructos.',nil,'relevo')
-- Recetas de conjunto. El gestor produce las piezas mediante trabajos nativos.
kits={
    series={name='Almacén de piezas',items={'cajon','arcon'}},
    silos={name='Estación de trasiego',items={'barril','cubo'}},
    censo={name='Puesto de contabilidad',items={'cajon','mesa','banco'}},
}
preferences={consejos='gestion',central='metal',anarquia='campo',reforma='gestion',corona='metal',apolitico='campo'}
interests={minas='metal',metal='metal',campo='campo',industria='metal',vivienda='gestion',
    transporte='gestion',sanidad='campo',milicia='defensa'}
local sectors={yunque={'milicia'},defensa={'milicia'},metal={'metal','minas','industria'},campo={'campo','bebidas'},gestion={'vivienda','sanidad'}}
local governments={central='metal',anarquia='campo',reforma='gestion'}
-- Las urnas y los pactos desempatan las prioridades fijadas por el jugador.
function agenda(state,roll,shortage)
    local vote={}
    for _,b in ipairs(branches) do vote[b.key]=0 end
    local system=state.charter and state.charter.system
    local laws=state.charter and state.charter.laws or {}
    local plan=state.planning and state.planning.active
    for _,v in ipairs(roll) do
        local k=preferences[v.profile.ideology]
        local d=state.defense
        if d and (d.general or d.economy) and (v.profile.ideology=='central' or v.profile.ideology=='consejos') then k='defensa' end
        if k and vote[k] then vote[k]=vote[k]+1 end
    end
    local result={urgent=shortage and laws.reparto or false,shortage=shortage,branches={},petitions={}}
    for _,b in ipairs(branches) do
        local level=0
        if plan then
            for _,k in ipairs(sectors[b.key] or {}) do
                local goal=plan.goals[k]
                if goal and goal.target>0 then level=math.max(level,goal.priority) end
            end
        end
        local share=vote[b.key]*100//math.max(1,#roll)
        local score=share+level*20+(governments[system]==b.key and 25 or 0)
        if b.key=='campo' and shortage then score=score+60 end
        result.branches[b.key]={votes=vote[b.key],level=level,score=score}
    end
    for sector in pairs(interests) do
        local g=state.unions and state.unions[sector]
        local c=g and g.claim
        if c and c.kind=='ciencia' and not c.rejected and projects[c.project] then
            local weight=30+(system=='consejos' and 30 or 0)+(laws.autonomia and 20 or 0)+(c.agreed and 40 or 0)
            result.petitions[c.project]=(result.petitions[c.project] or 0)+weight
        end
    end
    return result
end
function backing(d,p)
    local a=d.agenda
    if not a or not a.branches[p.branch] then return 0 end
    return a.branches[p.branch].score+(a.petitions[p.key] or 0)
end
function new()
    return {version=1,team={},work={},done={},history={},reserves={},messages={}}
end
function missing(d,p)
    for _,k in ipairs(p.requires) do if not d.done[k] then return projects[k] end end
end
function request(d,key,priority)
    local p=projects[key]
    if not p or d.done[key] or missing(d,p) or math.type(priority)~="integer" or priority<0 or priority>3 then return false end
    local w=d.work[key] or {study=0,samples=0,authors={}}
    w.priority=priority
    if priority==0 then
        w.follow=nil
        for id,project in pairs(d.present or {}) do if project==key then d.present[id]=nil end end
    end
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
        if d.agenda and d.agenda.urgent and (a.branch=='campo')~=(b.branch=='campo') then
            return a.branch=='campo'
        end
        if x.priority~=y.priority then return x.priority>y.priority end
        local ax,bx=backing(d,a),backing(d,b)
        if ax~=bx then return ax>bx end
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
function slots(d,tables) return tables end
function current(d)
    for _,p in ipairs(queue(d)) do
        if d.work[p.key].study<p.cost then return p end
    end
end
-- Cada turno se comprueba en sus dos extremos. No se recupera tiempo
-- de una pausa, ausencia o periodo sin sede.
function step(d,now,tables,people,day,discover)
    if d.last and now<d.last+100 then return false end
    local prior=(d.last and now-d.last==100) and d.present or nil
    d.last,d.present=now,{}
    if tables<1 then return false end
    local p=current(d)
    local changed=false
    if p then
        local w=d.work[p.key]
        local ready={}
        for _,u in ipairs(people) do
            local key=tostring(u.id)
            d.present[key]=p.key
            if prior and prior[key]==p.key then ready[#ready+1]=u end
        end
        for i=1,math.min(slots(d,tables),#ready) do
            if w.study>=p.cost then break end
            local u=ready[i]
            local k=tostring(u.id)
            local efficiency=100+math.min(80,5*u.skills[p.skill])+math.min(20,2*u.logic)
            if d.cooperation then efficiency=efficiency*110//100 end
            if u.stressed then efficiency=efficiency//2 end
            local amount=math.min(p.cost-w.study,efficiency)
            local a=w.authors[k] or {id=u.id,hf=u.hf,name=u.name,study=0,ticks=0}
            a.study,a.ticks=a.study+amount,a.ticks+100
            w.authors[k]=a
            w.study=w.study+amount
            changed=true
        end
    end
    for _,p in ipairs(queue(d)) do
        local w=d.work[p.key]
        if w.study>=p.cost and w.samples>=p.count then
            local authors={}
            for _,a in pairs(w.authors) do authors[#authors+1]=a end
            table.sort(authors,function(a,b)
                if a.study~=b.study then return a.study>b.study end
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