--@ module=true
-- Cinco vistas del mismo registro. Las filas conservan el identificador al ordenar.
local board=reqscript('internal/comuna/pizarra')
local item=board.item
local court=reqscript('internal/comuna/tribunal')
local control=reqscript('internal/comuna/control')
local native=reqscript('internal/comuna/justicia_df')
local crisis=reqscript('internal/comuna/crisis')
local law=reqscript('internal/comuna/constitucion')
local archive=reqscript('internal/comuna/archivo')
local date=archive.date
local tips={
    eficiencia='Capacidad de los titulares frente a la carga. Delegar en personas diligentes acelera la instrucción.',
    carga='Población, organismos, sindicatos, leyes y causas pendientes frente a los recursos de la administración.',
    apertura='Prensa libre, fiscalización, reformas y publicación de un informe en los últimos 28 días.',
    corrupcion='Condenas firmes vigentes por cada cien puestos cubiertos. Se excluyen sospechas.',
    igualdad='Cien menos el índice de Gini de vivienda y ropa del Comisariado de Bienestar.',
    confianza='Apoyo ciudadano ajustado por transparencia, condenas y respuestas a las crisis.',
    poder='Mayor proporción de las seis competencias en una misma mano. Las vacantes sobrecargan la secretaría.',
    independencia='Elección de jueces, ausencia de vínculos con el ejecutivo y contrapesos de Control.',
}
local labels={'Tribunal','Justicia DF','Control','Cargos','Crisis'}
local names={'Tribunal Popular','Justicia de la fortaleza','Comisión de Control Obrero','Administración pública','Crisis de la república'}
local icons={'tribunal','tribunal','control','actas','congreso'}
local reforms={abierta='Fiscalización abierta',turnos='Rotación y turnos protegidos'}
local effects={abierta='Permite fiscalizar sin autorización ejecutiva, refuerza la independencia y abre la revocación en el modelo central.',
    turnos='Separa los cargos acumulados y protege el orden de asignación de los dormitorios.'}

function open(ctx,tab,back,focus,notice)
    local e=native.context(ctx,ctx.voters())
    local d,s=e.d,e.s
    if tab==2 then native.refresh(e);ctx.save() end
    local stats=control.measure(e)
    local rows,body,tabs={},{},{}
    local function go(t) open(ctx,t,back) end
    local function home(msg) open(ctx,tab,back,focus,msg) end
    local function refresh(msg)
        control.measure(e)
        native.substitute(e,ctx.save)
        ctx.save()
        home(msg)
    end
    for i,label in ipairs(labels) do tabs[i]={label=label,fn=function() go(i) end} end
    local function detail(title,lines,items,leave,options)
        return board.page(title,lines,items,leave or home,options and options.symbol or icons[tab],options)
    end
    local function confirm(title,text,fn,leave)
        leave=leave or home
        detail(title,{text},{item('Confirmar',function() refresh(fn()) end),item('Cancelar',leave)},leave)
    end
    local function seat(key)
        local choices={}
        for _,z in ipairs(df.global.world.buildings.other.ACTIVITY_ZONE) do
            if native.available(s,z) then
                local id=z.id
                choices[#choices+1]=item(('Zona %d · %d, %d, %d'):format(z.zone_num,z.centerx,z.centery,z.z),
                    function() refresh(native.assign(e,key,id)) end,dfhack.df2utf(z.name))
            end
        end
        if d.halls[key] then choices[#choices+1]=item('Liberar sede',function() refresh(native.assign(e,key)) end) end
        detail(native.halls[key],{'Selecciona una zona de reunión libre.',
            key=='tribunal' and 'Acorta las vistas de tres días a uno.' or 'Reduce la instrucción en un día.'},choices)
    end
    local function hall(k)
        rows[#rows+1]=item(e.seat[k] and 'Gestionar sede · zona asignada' or 'Asignar sede',function() seat(k) end,
            'Reserva una zona libre. La institución también funciona sin sede.')
    end
    local function case(c,msg)
        local stage=c.stage
        local lines={court.labels[stage]..' · '..c.subject.name,c.title,date(c.day)}
        if msg and msg~=c.steps[#c.steps].text then table.insert(lines,1,msg) end
        if c.agent then lines[#lines+1]='Instrucción · '..c.agent.name end
        if c.judge then lines[#lines+1]='Juez · '..c.judge.name end
        if c.reviewer then lines[#lines+1]='Recurso · '..c.reviewer.name end
        if c.explanation then lines[#lines+1]='Descargo · '..c.explanation end
        local choices={}
        local function action(text,key,tip,id)
            choices[#choices+1]=item(text,function()
                local result=court.act(e,c,key,id)
                control.measure(e)
                native.substitute(e,ctx.save)
                ctx.save()
                case(c,result)
            end,tip)
        end
        if stage=='sospecha' then action('Abrir investigación','investigar','Requiere un instructor sin vínculos.')
        elseif stage=='instruccion' then
            lines[#lines+1]='Diligencias hasta '..date(c.due)
            local n=c.submitted+1
            if c.documents[n] then
                local remaining=math.max(0,c.due-e.day)
                local total=math.max(1,c.due-(c.began or c.day))
                choices[#choices+1]=item('Presentar prueba · '..c.documents[n].source,function()
                    local result=court.act(e,c,'prueba')
                    ctx.save()
                    case(c,result)
                end,c.documents[n].text,{percent=100-math.min(100,remaining*100//total),disabled=remaining>0})
            end
            if c.submitted>0 and c.submitted==#c.documents then action('Formular acusación','acusar','Cierra la presentación de documentos y da traslado a la defensa.') end
            action('Solicitar sobreseimiento','archivar')
        elseif stage=='acusacion' then
            action('Defensa · impugnar pruebas','impugnar','Solicita absolución si hay descargo.')
            action('Defensa · solicitar atenuantes','atenuante','Permite acortar la suspensión mediante rectificación.')
        elseif stage=='defensa' then
            lines[#lines+1]='Vista · '..date(c.hearing)
            action('Celebrar juicio','juzgar','El juez examina las pruebas y la defensa. No elige el jugador el fallo.')
        elseif stage=='fallo' then
            lines[#lines+1]='Recurso hasta '..date(c.deadline)
            action('Interponer recurso','recurrir','Suspende la firmeza hasta que otro juez revise el expediente.')
        elseif stage=='recurso' then action('Resolver recurso','revisar','Requiere un juez diferente, ajeno a la instrucción.')
        elseif stage=='firme' then
            lines[#lines+1]='Suspensión hasta '..date(c.untilDay)
            if not c.repair then action('Rectificación pública y rehabilitación','reparar') end
        end
        if stage=='instruccion' or stage=='acusacion' then
            for key,t in pairs(c.observers) do
                if not c.testimony[key] and e.people[t.person.id] then
                    action('Tomar declaración · '..t.person.name,'testigo',t.text,t.person.id)
                end
            end
        end
        for _,t in pairs(c.testimony) do lines[#lines+1]='Testimonio simulado · '..t.person.name..' · '..t.text end
        for i,r in ipairs(c.documents) do lines[#lines+1]=(i<=c.submitted and 'Aportada · ' or 'Por presentar · ')..r.text end
        for _,r in ipairs(c.steps) do lines[#lines+1]=date(r.day)..' · '..r.text end
        choices[#choices+1]=item('Consultar o renovar cargos',function() go(4) end)
        choices[#choices+1]=item('Volver a los expedientes',home)
        detail('Expediente '..c.id,lines,choices,home,{header='DILIGENCIAS',subtitle=c.title,symbol='tribunal'})
    end
    local function role(k)
        local o=k=='secretaria' and s.secretariat or d.offices[k]
        local choices={}
        local lines={o and o.name or 'Vacante',control.functions[k] or 'Valida las órdenes y asume las competencias no delegadas.'}
        if o then
            local a=d.privilege[tostring(o.id)]
            if a then
                lines[#lines+1]=('Vivienda %d · mediana %d · privilegio acumulado %d días'):format(a.score,d.median or 0,a.days)
            end
            local tie=s.secretariat and e.link(o,s.secretariat)
            if tie then lines[#lines+1]='Vínculo con la secretaría · '..tie end
            if o.finish then lines[#lines+1]='Mandato hasta '..date(o.finish) end
            if court.restricted(s,o.id) then lines[#lines+1]='Competencias suspendidas' end
            choices[#choices+1]=item('Solicitar revocación',function()
                confirm('Votar revocación',law.systems[s.charter.system].rule..' El cese impide nuevas designaciones durante 28 días.',function() return control.recall(e,k) end)
            end)
            choices[#choices+1]=item('Investigar al titular',function()
                local token='denuncia/'..o.id..'/'..e.day//84
                local c=court.signal(e,token,o,'Denuncia sobre el ejercicio del cargo','solicitud',
                    'Solicitud de revisión de '..control.names[k]..'. Por sí sola no acredita una infracción.',false)
                ctx.save()
                case(c)
            end)
            choices[#choices+1]=item('Ver todos sus expedientes',function() open(ctx,1,home,o.id) end)
        end
        if k=='secretaria' then
            choices[#choices+1]=item('Abrir el Congreso del partido',function()
                reqscript('internal/comuna/congreso').open(ctx,home)
            end,'Presenta candidaturas o revisa la confianza en el gobierno.')
        else
            local elect=(k=='juez' or k=='control') and s.charter.system~='central'
            local title=elect and 'Presentar candidatura' or 'Nombrar responsable'
            lines[#lines+1]=elect and law.systems[s.charter.system].rule or 'Designación ejecutiva por el plazo constitucional.'
            for _,v in ipairs(e.roll) do
                if not o or v.id~=o.id then
                    local score=control.merit(v)
                    local tie=s.secretariat and e.link(s.secretariat,v)
                    local note=title..' · '..v.name..' · mérito '..score
                    if tie then note=note..' · '..tie..' con la secretaría' end
                    choices[#choices+1]=item(v.name,function()
                        confirm(title,note,function() return control.appoint(e,k,v) end,function() role(k) end)
                    end,note,{unit=v.id,metric=score,percent=score})
                end
            end
        end
        detail(control.names[k],lines,choices,home,{metric='Mérito',header='TITULAR Y CANDIDATURAS'})
    end
    local function propose(k)
        if not d.reforms[k] then
            rows[#rows+1]=item('Reforma · '..reforms[k],function()
                confirm(reforms[k],effects[k],function()
                    if tab==5 then return crisis.resolve(e,k) end
                    return crisis.reform(e,k)
                end)
            end,effects[k])
        end
    end
    local function officer(k)
        local o=k=='secretaria' and s.secretariat or d.offices[k]
        local label=o and o.name or 'Vacante'
        if o and court.restricted(s,o.id) then label='Suspendido · '..label end
        rows[#rows+1]=item(control.names[k]..' · '..label,function() role(k) end,control.functions[k],
            {unit=o and o.id,metric=o and o.day or -1})
    end
    if notice then body[#body+1]=notice end
    body[#body+1]=law.systems[s.charter.system].name
    if tab==1 then
        body[#body+1]='Causas abiertas · '..d.open
        body[#body+1]='Independencia ('..stats.independencia..'%)'
        body[#body+1]='Las sospechas no generan sanciones. Justicia DF conserva sus propias resoluciones.'
        if focus then
            rows[#rows+1]=item('Consultar causas de la fortaleza',function() open(ctx,2,home,focus) end)
        end
        if focus then rows[#rows+1]=item('Quitar filtro personal',function() go(1) end)
        else officer('juez');officer('control');hall('tribunal') end
        for i=#d.cases,1,-1 do
            local c=d.cases[i]
            if not focus or c.subject.id==focus then
                rows[#rows+1]=item(c.id..' · '..c.subject.name..' · '..c.title,function() case(c) end,
                    c.steps[#c.steps].text,{value=court.labels[c.stage],metric=c.day,unit=c.subject.id})
            end
        end
        if #rows==(focus and 2 or 3) then body[#body+1]='Sin expedientes. Puedes solicitar una investigación desde Cargos.' end
    elseif tab==2 then
        body[#body+1]=d.unavailable and 'Lectura no disponible. Se conserva el último registro.' or 'Delitos descubiertos en este asentamiento.'
        body[#body+1]='Consulta de solo lectura. Los interrogatorios y las penas corresponden al juego.'
        local list={}
        for _,x in pairs(d.native) do table.insert(list,x) end
        table.sort(list,function(a,b) return a.id>b.id end)
        for _,x in ipairs(list) do
            if not focus or x.accused and x.accused.id==focus then
                rows[#rows+1]=item(x.id..' · '..x.title,function()
                    local a={'Año '..x.year,x.result,x.accused and 'Persona acusada · '..x.accused.name or 'Sin acusación registrada'}
                    for _,t in ipairs(x.witnesses) do
                        a[#a+1]='Testigo · '..t.person.name..' · año '..t.reported..(t.accused and ' · señala a '..t.accused.name or '')
                    end
                    detail(x.title,a,{item('Volver al registro',home)})
                end,x.result,{metric=x.id,value=x.resolved and 'Resuelto' or 'Pendiente',unit=x.accused and x.accused.id})
            end
        end
    elseif tab==3 then
        body[#body+1]='Transparencia ('..stats.apertura..'%)'
        if d.median then
            body[#body+1]='Dormitorio mediano · '..d.median..' puntos'
            body[#body+1]='Sin dormitorio · '..d.homeless
        else body[#body+1]='Pendiente del censo de vivienda.' end
        body[#body+1]='Un punto por casilla y dos por mueble. El lujo es un indicio.'
        for _,l in ipairs(law.laws) do
            if d.gaps and d.gaps[l.key] then body[#body+1]=l.name..' · permisos por comprobar '..d.gaps[l.key]..'.' end
        end
        if d.alert and d.alert>e.day and not law.active(s,'reparto') and not s.charter.bill then
            rows[#rows+1]=item('Llevar la alerta de escasez al pleno',function()
                law.propose(s,'reparto',e.day)
                law.debate(s,'sindicatos',e.day)
                refresh('Abierto el debate sobre la prioridad de subsistencia.')
            end)
        end
        officer('control');hall('control')
        rows[#rows+1]=item('Auditar el plan quinquenal',function() refresh(control.audit(e,ctx.audit())) end,
            'Contrasta los partes del plan activo o el último cerrado con sus metas y días de escasez.')
        rows[#rows+1]=item('Publicar informe de transparencia',function() refresh(control.publish(e)) end)
        rows[#rows+1]=item('Denuncias e historial de investigaciones',function() go(1) end)
        rows[#rows+1]=item('Revisar privilegios y solicitar revocación',function() go(4) end)
        propose('abierta');propose('turnos')
        for i=#d.reports,1,-1 do
            local r=d.reports[i]
            rows[#rows+1]=item(r.title..' · '..date(r.day),function()
                detail(r.title,{date(r.day),r.text},{item('Volver',home)})
            end,r.text,{metric=r.day})
        end
    elseif tab==4 then
        body[#body+1]=('Carga %d · capacidad %d'):format(d.load,d.capacity)
        body[#body+1]=d.delay and 'Órdenes no esenciales en días alternos.' or 'Plan sin demora administrativa.'
        body[#body+1]='Selecciona un cargo para nombrar, investigar o pedir la revocación.'
        officer('secretaria')
        for _,k in ipairs(control.roles) do officer(k) end
        for _,r in ipairs(control.indicators) do
            local k=r[1]
            rows[#rows+1]=item(r[2],function()
                local points,graph={},{}
                for _,a in ipairs(d.samples) do
                    local n=a.stats[k]
                    graph[#graph+1]=n
                    points[#points+1]=item(date(a.day),nil,tips[k],{percent=n,metric=n,disabled=true,inverse=k=='poder' or k=='carga' or k=='corrupcion'})
                end
                detail(r[2],{tips[k],'Actual · '..stats[k]..'%'},points,home,{graph=graph,metric='Valor',header='Serie de doce semanas'})
            end,tips[k],{percent=stats[k],metric=stats[k],inverse=k=='poder' or k=='carga' or k=='corrupcion'})
        end
    else
        local x=d.pending
        body[#body+1]='Confianza ('..stats.confianza..'%)'
        if x.kind then
            body[#body+1]=crisis.titles[x.kind]
            body[#body+1]=x.text
            body[#body+1]='Plazo · '..date(x.day+14)..'. Sin acuerdo habrá retrasos.'
            if x.kind=='constitucion' or x.kind=='choque' then
                rows[#rows+1]=item('Revisar cargos e incompatibilidades',function() go(4) end)
            end
            local function decision(k,title,tip)
                rows[#rows+1]=item(title,function()
                    confirm(title,tip,function() return crisis.resolve(e,k) end)
                end,tip)
            end
            decision('congreso','Congreso extraordinario','Vota la confianza con las reglas constitucionales. La derrota cesa al secretario.')
            if s.secretariat and x.head==s.secretariat.id then decision('dimision','Aceptar dimisión','Se abre la sucesión de la secretaría.') end
            local b=crisis.bill(e)
            if b then decision('ley','Debatir · '..b.name,b.effect) end
            propose('abierta');propose('turnos')
            decision('aplazar','Aplazar la respuesta','Pierdes confianza y se retrasa el plan durante catorce días.')
        else body[#body+1]='No hay crisis pendiente de resolución.' end
        for i=#d.crises,1,-1 do
            local a=d.crises[i]
            rows[#rows+1]=item(crisis.titles[a.kind]..' · '..date(a.day),function()
                detail(crisis.titles[a.kind],{a.text,date(a.finish),a.result,'Confianza · '..a.delta},{item('Volver',home)})
            end,a.result,{metric=a.day})
        end
    end
    board.page(names[tab],body,rows,back,icons[tab],{tabs=tabs,tab=tab,subtitle=date(e.day),header=names[tab],
        metric=tab==4 and 'Indicador' or 'Fecha'})
end
