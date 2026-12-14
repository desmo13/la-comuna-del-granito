--@ module=true
local board=reqscript('internal/comuna/pizarra')
local ui=reqscript('internal/comuna/tribuna')
local native=reqscript('internal/comuna/defensa_df')
local army=reqscript('internal/comuna/ejercito')
local fronts=reqscript('internal/comuna/frentes')
local supply=reqscript('internal/comuna/intendencia')
local law=reqscript('internal/comuna/constitucion')
local science=reqscript('internal/comuna/ciencia')
local foreign=reqscript('internal/comuna/exterior')
local labels={'Frentes','Escuadras','Intendencia','Refugios','Veteranos'}
local function count(t) local n=0;for _ in pairs(t or {}) do n=n+1 end;return n end
local function sorted(t)
    local out={}
    for _,v in pairs(t or {}) do out[#out+1]=v end
    table.sort(out,function(a,b) return a.name<b.name end)
    return out
end
local function day(n) return ('Año %d · día %d'):format(n//336,n%336+1) end
local function info(text,value,tip)
    return board.item(text,nil,tip or text,{disabled=true,value=value})
end
local function modal(title,body,rows,back,icon)
    board.page(title,body,rows,back,icon or 'defensa',{subtitle='Comisariado de Defensa'})
end
local function intelligence(p,a,back)
    local v=a.seen
    local body={a.name..' · '..a.sites..' asentamientos conocidos.',
        'Estimación del mod. Las guerras de DF siguen su propio curso.'}
    local rows={info('Relación diplomática',tostring(p.relation)),info('Estado en DF',p.war and 'En guerra' or 'Sin guerra conocida'),
        info('Peso logístico estimado',tostring(a.weight))}
    if p.crown then body[#body+1]='Corona de origen de la fortaleza.' end
    if a.resources then
        rows[#rows+1]=info('Tipos de metal conocidos',tostring(a.resources.metals),'Catálogo de recursos de la entidad. No mide las existencias.')
        rows[#rows+1]=info('Animales de carga',tostring(a.resources.pack),'Especies del catálogo, sin inferir su presencia en el mapa.')
        rows[#rows+1]=info('Monturas',tostring(a.resources.mounts),'Especies conocidas por la civilización.')
    end
    if a.estimate then
        rows[#rows+1]=info('Organización estimada',a.estimate,'Referencia de la simulación. Se revisa con observaciones locales.')
    end
    if v then
        body[#body+1]='Última observación no vacía de una invasión visible. Habilidad y disciplina medias.'
        for _,k in ipairs{{'Unidades visibles',v.total},{'Con armadura',v.armored},{'Animales',v.creatures},
            {'Experiencia',v.experience},{'Disciplina',v.discipline}} do rows[#rows+1]=info(k[1],tostring(k[2])) end
    else body[#body+1]='Sin observaciones de tropas en la fortaleza.' end
    modal(p.name,body,rows,back,'exterior')
end
local function campaign(f,back)
    local rows={}
    for i=#f.parts,1,-1 do
        local v=f.parts[i]
        rows[#rows+1]=info(v.title,day(v.day),v.text)
    end
    modal(f.kind..' · '..f.name,{'Campaña simulada. '..day(f.day),f.result or 'En curso',
        'Fuerza estimada '..f.size..' · balance '..f.balance},rows,back)
end
local function frontsPage(e,add,line,home)
    local d,f=e.d,e.d.active
    line('Asedios de DF · '..count(e.sieges))
    for _,v in ipairs(sorted(e.sieges)) do
        if v.parley then line('Parlamento pendiente en DF · '..v.name) end
        add(v.name..' · '..v.total..' visibles',function() home(nil,4) end,'Asedio de DF. Consultar alerta y refugios.')
    end
    if f then
        line(f.kind..' · '..f.name)
        line('Simulación · '..(f.due-e.day)..' días hasta la revisión.')
        local function answer(k) return function() home(fronts.decide(e,k)) end end
        if f.phase=='ultimatum' then
            line('Sin respuesta se acepta la demanda.')
            add('Aceptar la demanda',answer('ceder'),'Limita las exportaciones automáticas durante 84 días.')
            add('Rechazar el ultimátum',answer('rechazar'),'Abre una campaña simulada e interrumpe el comercio bilateral.')
        else
            if f.phase=='guerra' then
                add('Solicitar tregua',answer('tregua'),'42 días de concesión comercial y suspensión del balance militar.')
                if not f.ally then
                    for _,p in ipairs(sorted(e.s.foreign.partners)) do
                        if not p.site and not p.crown and p.relation>=55 and foreign.agreement(e.s.foreign,p,'friend',e.day) then
                            add('Pedir ayuda a '..p.name,function() home(fronts.allies(e,p)) end,'Gasta 5 de relación por apoyo logístico.')
                        end
                    end
                else line('Ayuda logística · '..fronts.aid(e,f)) end
            else line('Tregua en vigor') end
            add('Firmar la paz',answer('paz'),'Un año de paz local. Si el balance es inferior a 1 se limitan las exportaciones.')
        end
        add('Partes de campaña · '..f.balance,function() campaign(f,home) end,'Consultar cada balance simulado.')
    else
        line('Sin campaña diplomática abierta.')
        line('Las invasiones del mapa dependen de DF.')
    end
    line('Civilizaciones · '..count(e.profiles))
    add('Dificultad de los frentes',function()
        local options={}
        for i,k in ipairs(fronts.difficulties) do
            local msg=k.factor==0 and 'Sin nuevos ultimátums militares simulados.' or
                ('Mínimo de %d habitantes y %d días de gracia. Tamaño estimado al %d%%.'):format(k.pop,k.grace,k.factor)
            options[#options+1]=board.item(k.name,function() home(fronts.configure(e,i)) end,msg,
                {value=k==fronts.difficulty(d) and 'Actual' or ''})
        end
        modal('Dificultad de los frentes',{'Solo afecta a futuras campañas simuladas. Los frentes abiertos y las invasiones de DF se mantienen.'},options,home)
    end,'Configura la presión diplomática de futuras campañas.',{value=fronts.difficulty(d).name})
    add('Pueblos y criaturas',function()
        reqscript('internal/comuna/pueblos').open(home,e.profiles,e.s.foreign.partners)
    end,'Consultar las especies cargadas y los contactos de la fortaleza.')
    add('Consultar escuadras',function() home(nil,2) end,'Plantillas y preparación del Ejército Popular.')
    add('Alerta y defensa civil',function() home(nil,4) end,'Refugios, hospitales y daños.')
    for _,p in ipairs(sorted(e.s.foreign.partners)) do
        local a=e.profiles[p.key]
        if a then
            add(p.name,function() intelligence(p,a,home) end,a.name..' · '..a.sites..' asentamientos. Abrir informe.',
                {value=p.war and 'Guerra de DF' or 'Informe',metric=p.relation})
        end
    end
    for i=#d.reports,1,-1 do
        local v=d.reports[i]
        add('Asedio de DF · '..v.name,function() home(nil,4) end,day(v.day)..' a '..day(v.finish)..' · máximo visible '..v.peak)
    end
    for i=#d.history,1,-1 do
        local h=d.history[i]
        add(h.result..' · '..h.name,function() campaign(h,home) end,day(h.finish))
    end
end
local function dossier(ctx,e,r,back)
    local rows={}
    local function perform(fn) return function() back(fn()) end end
    if not r.funeral and (r.dead or not r.medal) then
        rows[#rows+1]=board.item(r.dead and 'Celebrar funeral civil' or 'Conceder medalla',
            perform(function() return army.honor(e,r) end),'Reconocimiento tras una estación de servicio o actividad de combate registrada.')
    end
    if r.funeral or r.medal then
        rows[#rows+1]=board.item('Casa de la Memoria',function() ctx.memory(back,r.hf) end)
    end
    if e.d.reserve[tostring(r.id)] and not r.dead and not fronts.conflict(e.d) then
        rows[#rows+1]=board.item('Desmovilizar en DF',function()
            ui.confirm('Desmovilización',r.name..' dejará su puesto en la escuadra de DF.',
                perform(function() return native.release(e,r.id) end),back)
        end)
    end
    for _,v in ipairs(e.roll) do
        if v.id==r.id then rows[#rows+1]=board.item('Ficha del ciudadano',function() ctx.profile(v,back) end,'Consultar la ficha política.',{unit=v.id}) end
    end
    for i=#r.history,1,-1 do local h=r.history[i];rows[#rows+1]=info(h.text,day(h.day)) end
    modal(r.name,{r.lastSquad or 'Sin escuadra registrada',r.dead and 'Fallecimiento confirmado' or r.wounded and 'En recuperación' or 'Hoja de servicios',
        'Servicio · '..r.service..' días','Prácticas observadas · '..r.training,'Batallas · '..r.battles,
        'Moral · '..(r.morale or '—'),'Confianza · '..(r.trust or '—'),'Duelo · '..r.grief},rows,back)
end
local function squadPage(ctx,e,q,back)
    local a=army.squad(e.d,q.id)
    local rows={}
    local function add(...) rows[#rows+1]=board.item(...) end
    local function refresh() ctx.save();army.muster(e,false);squadPage(ctx,e,q,back) end
    local leader,officer='Sin identificar','Vacante'
    for _,u in ipairs(q.members) do
        if u.command then leader=u.name end
        if u.id==a.officer then officer=u.name end
        add(u.name,function() dossier(ctx,e,e.d.records[tostring(u.id)],back) end,
            u.wounded and 'En recuperación' or 'Consultar historial militar.',{unit=u.id,percent=e.d.records[tostring(u.id)].ready})
    end
    for _,kind in ipairs{'milicia','profesional','reserva'} do
        add((a.kind==kind and '• ' or '  ')..army.kinds[kind],function() a.kind=kind;refresh() end,
            kind=='milicia' and 'En servicio durante conflictos.' or kind=='reserva' and 'Solo con movilización general.' or 'Servicio permanente en la simulación.')
    end
    add((a.practice or 0)>0 and 'Terminar reserva de instrucción' or 'Reservar siete jornadas de prácticas',function()
        a.practice=(a.practice or 0)>0 and 0 or 7
        refresh()
    end,'Aparta la unidad del frente simulado hasta observar siete días de prácticas en DF. La movilización o un asedio anulan la exención.')
    if leader~='Sin identificar' and q.places>0 and not q.away and q.orders==0 then
        add('Cubrir vacante en DF',function()
            local choices={}
            for _,v in ipairs(e.roll) do
                if v.unit.military.squad_id==-1 and not native.injured(v.unit) and (v.willing or not law.active(e.s,'servicio')) then
                    choices[#choices+1]=board.item(v.name,function()
                        ui.confirm('Alta en DF',v.name..' pasará a formar parte de '..q.name..'.',
                            function() back(native.enlist(e,q,v)) end,back)
                    end,'Incorporar a la plantilla nativa.',{unit=v.id,value=v.willing and 'Voluntario' or 'Disponible'})
                end
            end
            modal('Cubrir vacante',{'Requiere un mando nativo y una plaza libre.',#choices..' candidatos.'},choices,back)
        end,'Requiere confirmación. Solo se pueden desmovilizar altas de la Comuna.')
    end
    for _,u in ipairs(q.members) do
        if not u.wounded then
            add('Oficial de enlace · '..u.name,function() a.officer=a.officer~=u.id and u.id or nil;refresh() end,
                'Designar o retirar al enlace local. El mando nativo se conserva.',{unit=u.id})
        end
    end
    modal(q.name,{army.kinds[a.kind],'Mando de DF · '..leader,'Enlace · '..officer,
        'Prácticas pendientes · '..(a.practice or 0),'Entrenamiento previsto · '..q.months..'/12 meses','Fuera del censo · '..(q.absent or 0),
        'El mando y el calendario se editan en Escuadras de DF.'},rows,back)
end
local function station(e,home)
    local d=e.d
    d.staff=d.staff or {}
    local n,m=supply.targets(e)
    local person,reason=supply.duty(e)
    local body={e.post and 'Puesto terminado · '..e.post or 'Falta un puesto terminado.',
        'Férulas libres · '..(e.stock.splints or 0)..' / '..n,
        e.s.science.done.relevo and 'Mochilas libres · '..(e.stock.packs or 0)..' / '..m or 'Mochilas · investiga Turnos de retaguardia.',
        person and 'De turno · '..person.name or reason,
        d.automatic and (d.supplyStatus or 'Revisión al cambiar el día.') or 'Reposición desactivada.'}
    local rows={}
    rows[1]=board.item(d.automatic and 'Detener reposición' or 'Activar reposición',function()
        if not d.automatic and not e.s.science.done.socorro then return home('Investiga Puestos de socorro en la Academia.') end
        d.automatic=not d.automatic
        d.supplyStatus=nil
        home(d.automatic and 'Reposición activada.' or 'Reposición detenida. Se conservan las órdenes pendientes.')
    end,'Hasta un encargo diario. Primero férulas, después mochilas. Se protegen cinco troncos y dos pieles.')
    for i=1,((e.s.science.done.relevo and d.staff[1]) and 2 or 1) do
        local who=e.operators[tostring(d.staff[i])]
        rows[#rows+1]=board.item((i==1 and 'Responsable · ' or 'Suplente · ')..(who and who.name or 'Vacante'),function()
            local choices={}
            if d.staff[i] then
                choices[#choices+1]=board.item('Dejar vacante',function()
                    table.remove(d.staff,i)
                    home('Turno actualizado.')
                end)
            end
            for _,p in ipairs(sorted(e.operators)) do
                if p.id~=d.staff[3-i] then
                    choices[#choices+1]=board.item(p.name,function()
                        d.staff[i]=p.id
                        home('Responsable asignado · '..p.name)
                    end,'Solo coordina cuando está libre, con buen ánimo y fuera de una escuadra.',{unit=p.id,value=p.free and 'Disponible' or 'Ocupado'})
                end
            end
            modal('Personal de Intendencia',{'El suplente y el titular alternan por días. Si falta uno, cubre el otro.'},choices,home)
        end,'Elegir un ciudadano para coordinar los encargos.')
    end
    modal('Puesto de socorro',body,rows,home,'bienestar')
end
local function quartermaster(e,add,line,home)
    local d=e.d
    line(d.economy and 'Economía movilizada' or 'Economía ordinaria')
    line('Existencias / reserva adicional')
    local floors=supply.reserves(d)
    for _,v in ipairs{{'Comida','food'},{'Bebida','drink'},{'Tela','cloth'},{'Piel','leather'},{'Madera','wood'},{'Metal','metal'}} do
        line(('%s · %d / %d'):format(v[1],d.stock[v[2]] or 0,floors[v[2]] or 0))
    end
    add(d.economy and 'Restablecer economía civil' or 'Activar economía de guerra',function() home(fronts.mobilize(e,true)) end,
        'Prioriza sanidad y metalurgia, protege reservas y retrasa la industria civil. Requiere un conflicto importante.')
    add('Puesto de socorro',function() station(e,home) end,'Personal, turnos y reposición automática.',
        {value=d.automatic and (supply.duty(e) and 'Activo' or 'En espera') or 'Manual'})
    for _,lot in ipairs(supply.lots) do
        local t=science.projects[lot.tech]
        local unlocked=e.s.science.done[lot.tech]
        add(lot.name,function()
            local action=unlocked and board.item('Encargar una unidad en DF',
                function() local msg=supply.order(e,lot);home(msg) end,'Genera una orden de trabajo nativa.')
                or board.item('Volver a Intendencia',home,'Investiga '..t.name..' en la Academia de Ciencias para habilitar el encargo.')
            modal(lot.name,{lot.cost,(unlocked and 'Investigado · ' or 'Pendiente · ')..t.name,lot.effect},{action},home,lot.icon)
        end,t.name..' · '..lot.effect,{value=unlocked and 'Encargar' or 'Investigar'})
    end
    add('Daños y reposiciones',function() home(nil,4) end,'Consultar el último censo y las incidencias sin resolver.')
end
local function shelters(e,add,line,home)
    local x,d=e.civil,e.d
    line(e.alarm and 'Alerta civil activa' or 'Sin alerta civil')
    line('Menores · '..x.children..'   Heridos · '..x.wounded)
    line('A cubierto · '..x.inSafe..' de '..x.vulnerable)
    line('Hospitales con zonas · '..x.hospitals)
    line('Ausentes · '..count(d.missing)..'   Fallecidos · '..count(d.lost))
    line('Daños por revisar · '..#d.damage)
    add(e.alarm and 'Levantar alerta civil' or 'Activar alerta civil',function()
        ui.confirm('Alerta civil de DF','Cambia la restricción de movimiento de la población civil.',
            function() home(native.alarm(e)) end,home)
    end,'Alerta compartida con gui/civ-alert. Revisa las zonas antes de activarla.')
    if #e.zones==0 then line('Dibuja un área restringida en DF para usarla como refugio.') end
    for _,b in ipairs(e.zones) do
        add(b.name,function() home(native.alarm(e,b.id)) end,'Incluir o retirar de la alerta civil.',{value=b.active and 'Refugio' or 'Sin asignar'})
    end
    add('Suministros de Intendencia',function() home(nil,3) end,'Consultar reservas y encargar férulas para los hospitales.')
    for _,group in ipairs{{x.outside,'Fuera del refugio'},{d.missing,'Sin localizar'},{d.lost,'Fallecimiento'}} do
        for _,v in ipairs(sorted(group[1])) do
            add(v.name,nil,group[2]..'. La ausencia del censo no demuestra una muerte en combate.',{value=group[2],disabled=true})
        end
    end
    for i,b in ipairs(d.damage) do
        add('Revisar · '..b.name,function()
            local rows={board.item('Marcar como revisado',function() table.remove(d.damage,i);home('Incidencia revisada.') end)}
            local lot=supply.restore(b)
            if lot then rows[#rows+1]=board.item('Encargar reposición en DF',function() local msg=supply.order(e,lot);home(msg) end) end
            modal(b.name,{('X %d · Y %d · Z %d'):format(b.x,b.y,b.z),'Edificio ausente. Comprueba el mapa y coloca la reposición manualmente.'},rows,home)
        end,'Comparar con el mapa. Incluye posibles demoliciones voluntarias.')
    end
end
function open(ctx,tab,back,id,notice)
    local e=native.snapshot(ctx,ctx.voters())
    local d=e.d
    army.muster(e,false)
    local rows,body,tabs={},{},{}
    local function add(...) rows[#rows+1]=board.item(...) end
    local function line(s) body[#body+1]=s end
    local function home(message,to)
        if message or to then ctx.save() end
        open(ctx,to or tab,back,nil,message)
    end
    if id=='socorro' then return station(e,home) end
    if id and d.records[tostring(id)] then
        return dossier(ctx,e,d.records[tostring(id)],function(msg)
            ctx.save()
            if msg then return open(ctx,tab,back,nil,msg) end
            back()
        end)
    end
    for i,label in ipairs(labels) do tabs[i]={label=label,fn=function() home(nil,i) end} end
    if notice then line(notice) end
    if tab==1 then frontsPage(e,add,line,home)
    elseif tab==2 then
        line('Escuadras de DF · '..#e.squads)
        line('Disponibles · '..d.deployed)
        line('Preparación · '..d.ready..'%')
        line(law.active(e.s,'servicio') and 'Servicio voluntario' or 'Servicio ordinario')
        if #e.squads==0 then line('Crea una escuadra y nombra un mando en el menú de DF.') end
        add(d.general and 'Licenciar a los reservistas' or 'Movilización general',function() home(fronts.mobilize(e,false)) end,
            'Convoca las reservas del mod. Conserva todas las órdenes y horarios de DF.')
        for _,q in ipairs(e.squads) do
            local a=army.squad(d,q.id)
            add(q.name,function() squadPage(ctx,e,q,home) end,
                army.kinds[a.kind]..' · moral '..a.morale..' · '..#q.members..' de '..q.capacity..' plazas.',{percent=a.ready,metric=a.ready})
        end
        add('Historial de servicio',function() home(nil,5) end,'Veteranos, funerales y condecoraciones.')
    elseif tab==3 then quartermaster(e,add,line,home)
    elseif tab==4 then shelters(e,add,line,home)
    else
        line('Historiales · '..count(d.records))
        line('Fallecimientos · '..d.deaths)
        line('Una ausencia del censo se investiga por separado.')
        for _,r in ipairs(sorted(d.records)) do
            add(r.name,function() dossier(ctx,e,r,home) end,r.lastSquad or 'Participación registrada por DF',
                {unit=not r.dead and r.id or nil,metric=r.service,value=r.dead and 'Fallecido' or r.service..' días'})
        end
        add('Casa de la Memoria',function() ctx.memory(home) end,'Homenajes y dedicación de salas.')
    end
    board.page('Comisariado de Defensa',body,rows,back,'defensa',{tabs=tabs,tab=tab,header=labels[tab],
        subtitle=day(e.day)..'   ·   '..(fronts.conflict(d) and 'En conflicto' or 'Sin conflicto activo'),
        metric=({[1]='Relación',[2]='Preparación',[5]='Servicio'})[tab]})
end
