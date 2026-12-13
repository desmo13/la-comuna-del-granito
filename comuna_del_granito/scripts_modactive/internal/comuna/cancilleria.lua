--@ module=true
local model=reqscript('internal/comuna/exterior')
local trade=reqscript('internal/comuna/intercambio')
local archive=reqscript('internal/comuna/archivo')
local ui=reqscript('internal/comuna/pizarra')
local dialogs=require('gui.dialogs')
local item,page=ui.item,ui.page
local tabs={'Relaciones','Comercio','Acogida','Crisis','Registro'}
local icons={'exterior','comercio','acogida','exterior','archivo'}
local function number(label,default,max,save,back)
    dialogs.showInputPrompt(dfhack.utf2df(label),dfhack.utf2df('Número entero de 0 a '..max),COLOR_WHITE,tostring(default),
        function(value)
            if value:match('^%d+$') and tonumber(value)<=max then return save(tonumber(value)) end
            number(label,default,max,save,back)
        end,back)
end
local function sorted(t,fn)
    local list={}
    for _,v in pairs(t) do if fn(v) then list[#list+1]=v end end
    table.sort(list,function(a,b)
        if not not a.crown~=not not b.crown then return a.crown end
        if a.name==b.name then return (a.id or a.key)<(b.id or b.key) end
        return a.name<b.name
    end)
    return list
end
local function tag(p)
    return p.crown and 'Corona' or p.site and 'Asentamiento' or 'Civilización'
end
local function status(d,p,day)
    if not p.live then return 'Sin contacto' end
    if model.country(d,p).war then return 'Guerra del reino' end
    if model.blocked(d,p,day) then return 'Suspensión' end
    if p.recognition then return 'Reconocimiento' end
    if p.friend then return 'Amistad' end
    return 'Contacto'
end
local function confirm(title,body,act,back,icon)
    page(title,body,{item('Confirmar',act),item('Cancelar',back)},back,icon)
end
function open(ctx,tab,back,emit)
    local s,d,day=ctx.state,ctx.state.foreign,ctx.day()
    local rows,body,sections={},{},{}
    local function home() open(ctx,tab,back,emit) end
    local function commit(nextPage)
        model.review(s,day,emit)
        ctx.save()
        return (nextPage or home)()
    end
    for i,label in ipairs(tabs) do
        sections[i]={label=label,fn=function() open(ctx,i,back,emit) end}
    end
    local pending=0
    for _ in pairs(d.cases) do pending=pending+1 end
    local options={tab=tab,tabs=sections,subtitle=archive.date(day)..'   /   Asuntos pendientes · '..pending}
    local function partner(p,leave)
        local function refresh() partner(p,leave) end
        local details={tag(p)..' · '..status(d,p,day),'Relación municipal · '..p.relation..'/100',
            'Civilización '..p.civ..(p.site and ' · Lugar '..p.site or ''),
            p.parent and 'Pertenece a '..d.partners[p.parent].name or 'Los acuerdos afectan a la política local de la comuna.'}
        local list={}
        if not p.site then
            local sites=sorted(d.partners,function(q) return q.live and q.parent==p.key end)
            list[#list+1]=item('Asentamientos vinculados · '..#sites,function()
                local function towns()
                    local choices={}
                    for _,q in ipairs(sites) do
                        choices[#choices+1]=item(q.name,function() partner(q,towns) end,
                            status(d,q,day)..' · Lugar '..q.site,{percent=q.relation,metric=q.relation})
                    end
                    page(p.name,{'Selecciona un asentamiento para negociar un acuerdo local.'},choices,refresh,'exterior',{metric='Relación'})
                end
                towns()
            end)
        end
        for _,a in ipairs(model.actions) do
            local why=model.reason(s,p,a.key,day)
            local label=(p[a.key] and a.key~='recognition' and 'Retirar · ' or '')..a.label
            local active=p[a.key] and 'Vigente' or why and 'Pendiente' or 'Disponible'
            list[#list+1]=item(label,function()
                confirm(label,{p.name,a.help,'Se registrará en el archivo histórico.'},function()
                    model.act(s,p,a.key,day,emit)
                    commit(refresh)
                end,refresh,'exterior')
            end,why or a.help,{value=active,disabled=why~=nil})
        end
        page(p.name,details,list,leave,'exterior',{header='Negociación'})
    end
    if tab==1 then
        local civs=sorted(d.partners,function(p) return p.live and not p.site end)
        local sites=0
        for _,q in pairs(d.partners) do if q.live and q.site then sites=sites+1 end end
        body={s.regime=='commune' and 'Comuna independiente' or 'Colonia del reino',
            #civs..' civilizaciones · '..sites..' asentamientos',
            'Reconocimientos · '..(d.recognized or 0),
            s.science.cooperation and 'Convenio científico activo' or 'Sin convenio científico',
            'Las relaciones locales se simulan sobre contactos reales. Guerra y paz del reino se consultan en el juego.',
            'Abre una delegación para ver sus asentamientos y negociar.'}
        options.metric,options.header='Relación','Delegación y estado'
        for _,p in ipairs(civs) do
            rows[#rows+1]=item((p.crown and 'Corona · ' or '')..p.name..'   /   '..status(d,p,day),
                function() partner(p,home) end,'Negociar con '..p.name..' · Relación '..p.relation..'/100',
                {metric=p.relation,percent=p.relation})
        end
        rows[#rows+1]=item('Asignar sede del comisariado',function()
            local choices={}
            local function suitable(z)
                return z and df.building_civzonest:is_instance(z) and z.type==df.civzone_type.MeetingHall
                    and z.location_id<0 and not (s.justice and reqscript('internal/comuna/tribunal').reserved(s,z.id)) and z.spec_sub_flag.active and not (s.memoria and s.memoria.halls[tostring(z.id)])
                    and not (s.archiveHall and s.archiveHall.id==z.id)
                    and not (s.science.hall and s.science.hall.id==z.id)
                    and not (s.unions.hall and s.unions.hall.id==z.id)
            end
            local title=dfhack.utf2df('Comisariado de Asuntos Exteriores')
            local function set(id)
                local z=id and df.building.find(id)
                if id and not suitable(z) then return home() end
                local old=d.hall and df.building.find(d.hall.id)
                if suitable(old) and old.name==title then old.name=dfhack.utf2df(d.hall.old) end
                d.hall=nil
                if z then d.hall={id=id,old=dfhack.df2utf(z.name)};z.name=title end
                commit()
            end
            for _,z in ipairs(df.global.world.buildings.other.ACTIVITY_ZONE) do
                if suitable(z) and (not d.hall or d.hall.id~=z.id) then
                    local id=z.id
                    choices[#choices+1]=item(('Sala %d · %d, %d, %d'):format(z.zone_num,z.centerx,z.centery,z.z),function() set(id) end)
                end
            end
            if d.hall then choices[#choices+1]=item('Liberar sede',function() set(nil) end) end
            page('Sede diplomática',{'Dibuja una zona de reunión libre.'},choices,home,'exterior')
        end,'Reservar una zona de reunión libre para la institución.')
    elseif tab==2 then
        local total,needs=0,0
        for _,g in ipairs(trade.goods) do
            local k=g[1]
            local c=d.counts[k]
            if c then
                total=total+c.surplus
                if c.need>0 then needs=needs+1 end
                local function edit()
                    local info={'Existencias · '..c.stock,'Reserva efectiva · '..c.minimum,'Protección automática · '..c.automatic,
                        'Mínimo manual · '..(d.floor[k] or 0),'Excedente · '..c.surplus,'Importación aconsejada · '..c.need}
                    page(g[2],info,{
                        item(d.enabled[k] and 'Excluir del envío' or 'Autorizar el excedente',function()
                            d.enabled[k]=not d.enabled[k];commit()
                        end,'Solo lotes completos. El envío de recipientes llenos requiere permiso adicional.'),
                        item('Fijar reserva estratégica',function()
                            number('Reserva de '..g[2],d.floor[k] or 0,99999,function(n)
                                d.floor[k]=n
                                c.minimum=math.max(c.automatic,n)
                                c.need,c.surplus=math.max(0,c.minimum-c.stock),math.max(0,c.stock-c.minimum)
                                commit()
                            end,edit)
                        end),
                    },home,'comercio',{dock=true})
                end
                rows[#rows+1]=item((d.enabled[k] and '[+] ' or '    ')..g[2],edit,
                    ('Disponibles %d · reserva %d · excedente %d · faltan %d. Abre para ajustar.'):format(c.stock,c.minimum,c.surplus,c.need),
                    {metric=c.need,value=('%5d  %5d  %+6d'):format(c.stock,c.minimum,c.stock-c.minimum),
                     pen=c.need>0 and COLOR_LIGHTRED or c.surplus>0 and COLOR_LIGHTGREEN or COLOR_WHITE})
            end
        end
        options.metric,options.header,options.trade='Déficit','Recurso',true
        body={d.caravan or 'Sin caravana',d.status or 'Pendiente de inventario',
            ('Lotes de la visita · %d/%d'):format(d.sent or 0,(d.concession or 0)>day and d.limit//2 or d.limit),needs..' recursos por importar',
            total..' unidades sobre reserva','[+] Exportación autorizada',
            'El plan y la población fijan los mínimos. Las compras no cuentan como producción.',
            'La negociación y el cierre de la operación son manuales.'}
        if d.aid then body[#body+1]='Ayuda comprometida · '..d.partners[d.aid].name end
        table.insert(rows,1,item(d.auto and 'Desactivar preparación' or 'Activar preparación automática',function()
            d.auto=not d.auto
            d.status=d.auto and 'Se revisará en el próximo recuento' or 'Preparación desactivada'
            commit()
        end,'Requiere depósito y una caravana con acuerdo. La ayuda se autoriza por separado.'))
        rows[#rows+1]=item('Barriles y vasijas con un solo tipo de provisión',function()
            d.packed=not d.packed;commit()
        end,'Se enviará también el recipiente. Se revisan todas las pilas y se descartan envases mixtos.',{value=d.packed and 'Sí' or 'No'})
        rows[#rows+1]=item('Límite de lotes por visita · '..d.limit,function()
            number('Lotes por visita',d.limit,100,function(n) d.limit=n;commit() end,home)
        end)
        rows[#rows+1]=item('Recontar y preparar ahora',function() ctx.scan();commit() end,
            'Con la automatización activa, crea trabajos de transporte al depósito.')
    elseif tab==3 then
        local settlers=sorted(d.people,function(r) return r.present end)
        local function toggle(k,text)
            rows[#rows+1]=item(text,function() d[k]=not d[k];commit() end,nil,{value=d[k] and 'Sí' or 'No'})
        end
        toggle('reception','Acogida y prioridad de vivienda')
        toggle('asylum','Asilo automático')
        local citizens,refugees=0,0
        options.metric,options.header='Integración','Padrón municipal'
        for _,r in ipairs(settlers) do
            if r.citizen then citizens=citizens+1 end
            if r.refugee then refugees=refugees+1 end
            local label=r.citizen and 'Ciudadanía' or r.protected and 'Asilo' or r.refugee and 'Solicitud de asilo' or 'Integración'
            rows[#rows+1]=item(r.name..' · '..label,function()
                local list={}
                local function act(asylum) model.admit(s,r.id,day,asylum,emit);commit() end
                if r.refugee and not r.protected and not r.citizen then list[#list+1]=item('Conceder asilo',function() act(true) end) end
                if not r.citizen and r.progress>=50 then list[#list+1]=item('Conceder ciudadanía anticipada',function() act(false) end) end
                list[#list+1]=item('Consultar la ficha política',function()
                    for _,v in ipairs(ctx.voters()) do if v.id==r.id then return ctx.profile(v,home) end end
                    home()
                end)
                page(r.name,{label,'Llegada · '..archive.date(r.day),'Integración · '..r.progress..'%',
                    r.citizen and 'Ciudadanía · '..archive.date(r.citizen) or 'Ciudadanía anticipada desde el 50%.'},list,home,'acogida')
            end,'La vivienda y la acogida favorecen la integración.',{metric=r.progress,percent=r.progress,unit=r.id})
        end
        body={'Personas en el padrón · '..#settlers,'Con ciudadanía municipal · '..citizens,'Casos de refugio simulado · '..refugees,
            'Se inscriben adultos que llegan después del primer censo. La ciudadanía habilita la candidatura a la secretaría.',
            'La protección municipal no altera la pertenencia nativa al reino.'}
    elseif tab==4 then
        body={'Asuntos pendientes · '..pending,'Cada expediente admite una respuesta en 14 días. El vencimiento equivale a rechazar.',
            'Las crisis diplomáticas son sucesos simulados por la comuna.'}
        for id,c in pairs(d.cases) do
            local yes=c.kind=='corona' and 'Reducir a la mitad los envíos durante 84 días' or c.kind=='disputa' and 'Levantar el embargo' or 'Abrir un corredor de acogida por 84 días'
            local no=c.kind=='disputa' and 'Romper el acuerdo y suspender 42 días' or 'Suspender los acuerdos durante 84 días'
            rows[#rows+1]=item(c.title,function()
                local function act(v) model.decide(s,id,v,day,emit);commit() end
                page(c.title,{d.partners[c.partner].name,c.body,'Quedan '..(c.due-day)..' días.'},
                    {item(yes,function() act(true) end),item(no,function() act(false) end)},home,'exterior')
            end,c.body,{value=(c.due-day)..' días'})
        end
        if (d.concession or 0)>day then body[#body+1]='Concesión a la corona hasta '..archive.date(d.concession) end
        if (d.corridor or 0)>day then body[#body+1]='Corredor abierto hasta '..archive.date(d.corridor) end
    else
        local imports,exports=0,0
        rows[1]=item('Abrir el archivo histórico',function() ctx.history(home) end)
        for i=#d.ledger,1,-1 do
            local r=d.ledger[i]
            imports,exports=imports+r.imports,exports+r.exports
            rows[#rows+1]=item(archive.date(r.day)..' · '..r.name,function()
                local lines={r.name,archive.date(r.day),r.plan and 'Plan '..r.plan or 'Fuera del plan','Recibidas / entregadas'}
                local function add(k,label)
                    local g=r.goods[k]
                    if g then lines[#lines+1]=label..' · '..g.imports..' / '..g.exports end
                end
                for _,g in ipairs(trade.goods) do add(g[1],g[2]) end
                add('other','Otros bienes')
                page('Registro de intercambio',lines,{item('Volver',home)},home,'comercio')
            end,nil,{value='+'..r.imports..'  -'..r.exports,metric=r.imports+r.exports})
        end
        body={'Importaciones · '..imports,'Exportaciones · '..exports,'Se registran cambios de posesión observados durante el trueque. Se omiten objetos desaparecidos y pilas divididas.'}
        options.metric='Volumen'
    end
    page('Comisariado de Asuntos Exteriores',body,rows,back,icons[tab],options)
end
