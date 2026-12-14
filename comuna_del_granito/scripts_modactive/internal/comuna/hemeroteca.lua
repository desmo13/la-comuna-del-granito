--@ module=true
local history=reqscript('internal/comuna/archivo')
local ui=reqscript('internal/comuna/tribuna')
local politics=reqscript('internal/comuna/ideologia')
local row,menu,show=ui.row,ui.menu,ui.message
local title='Archivo histórico de la república'
local function count(n,one,many) return n..' '..(n==1 and one or many) end
local categories={
    {'Asuntos exteriores',{diplomacia=true,acogida=true,comercio=true}},
    {'Gobiernos y elecciones',{gobierno=true,eleccion=true,congreso=true}},
    {'Constitución y leyes',{ley=true,gobierno=true}},
    {'Trabajo y sindicatos',{huelga=true,demanda=true,accidente=true}},
    {'Ciencia y planificación',{plan=true,ciencia=true}},
    {'Justicia y control público',{justicia=true,control=true,crisis_politica=true}},
    {'Crisis de abastecimiento',{crisis=true,recuperacion=true,material=true}},
    {'Defensa y campañas',{servicio=true,asedio=true,campana=true,victoria=true,derrota=true}},
    {'Población',{vida=true,llegada=true}},
}
local function openEvent(ctx,e,leave)
    local choices={}
    local function refresh() openEvent(ctx,e,leave) end
    local citizens=ui.identify(ctx.voters())
    for _,p in ipairs(e.people) do
        if citizens[p.id] then
            choices[#choices+1]=row('Ficha · '..p.name,function() ctx.profile(citizens[p.id],refresh) end)
        end
        choices[#choices+1]=row('Historial · '..p.name,function() timeline(ctx,refresh,p) end)
        if p.hf and p.hf>=0 and (e.kind=='ciencia' or e.kind=='eleccion' and e.elected or e.kind=='gobierno') then
            choices[#choices+1]=row('Casa de la Memoria · '..p.name,function() ctx.memory(refresh,p.hf) end)
        end
    end
    menu('archivo','Acta '..e.id..' · '..history.date(e.day),{e.title,e.body},choices,leave)
end

local edition
function timeline(ctx,leave,person,category)
    local items,matching={},{}
    local function refresh() timeline(ctx,leave,person,category) end
    for _,e in ipairs(ctx.book.events) do
        if (not person or history.mentions(e,person.id,person.hf)) and (not category or category[2][e.kind]) then
            matching[#matching+1]=e
        end
    end
    if person then
        for _,n in ipairs(ctx.book.issues) do
            local u=n.author
            if u and (person.id==u.id or person.hf and person.hf>=0 and person.hf==u.hf) then
                matching[#matching+1]={id=n.number+#ctx.book.events,day=n.day,title='Firma La Voz del Granito · '..n.number,issue=n}
            end
        end
    end
    table.sort(matching,function(a,b)
        if a.day==b.day then return a.id>b.id end
        return a.day>b.day
    end)
    for _,e in ipairs(matching) do
        items[#items+1]=row(history.date(e.day)..' · '..e.title,function()
            if e.issue then return edition(ctx,e.issue,refresh) end
            openEvent(ctx,e,refresh)
        end)
    end
    menu('archivo',person and person.name or category and category[1] or 'Cronología',
        {count(#matching,'acta','actas')..' · de la más reciente a la más antigua','Elige una entrada para leer el acta y consultar sus protagonistas.'},items,leave)
end
local function suitable(s,z)
    return z and df.building_civzonest:is_instance(z) and z.type==df.civzone_type.MeetingHall
        and z.location_id<0 and not (s.justice and reqscript('internal/comuna/tribunal').reserved(s,z.id)) and not (s.memoria and s.memoria.halls[tostring(z.id)])
        and not (s.foreign and s.foreign.hall and s.foreign.hall.id==z.id)
        and not (s.unions.hall and s.unions.hall.id==z.id)
        and not (s.science.hall and s.science.hall.id==z.id)
end

local function rooms(ctx,back)
    local s,choices=ctx.state,{}
    local function set(z)
        if z and not suitable(s,z) then return back() end
        local old=s.archiveHall and df.building.find(s.archiveHall.id)
        if suitable(s,old) and old.name==dfhack.utf2df(title) then old.name=dfhack.utf2df(s.archiveHall.old) end
        s.archiveHall=nil
        if z then
            s.archiveHall={id=z.id,old=dfhack.df2utf(z.name)}
            z.name=dfhack.utf2df(title)
        end
        ctx.save()
        back()
    end
    for _,z in ipairs(df.global.world.buildings.other.ACTIVITY_ZONE) do
        if suitable(s,z) and (not s.archiveHall or s.archiveHall.id~=z.id) then
            local id=z.id
            local name=z.name~='' and dfhack.df2utf(z.name) or 'Zona de reunión '..z.zone_num
            choices[#choices+1]=row(('%s · %d, %d, %d'):format(name,z.centerx,z.centery,z.z),function()
                local live=df.building.find(id)
                if live then set(live) else back() end
            end)
        end
    end
    if s.archiveHall then choices[#choices+1]=row('Liberar la sala',function() set(nil) end) end
    menu('archivo','Sede del archivo',{'Elige una zona de reunión libre.','Los fondos se conservan al cambiar de sede.'},choices,back)
end
function open(ctx,back)
    local s,b=ctx.state,ctx.book
    local function home() open(ctx,back) end
    local choices={row('Consultar toda la cronología',function() timeline(ctx,home) end)}
    for _,cat in ipairs(categories) do
        choices[#choices+1]=row(cat[1],function() timeline(ctx,home,nil,cat) end)
    end
    choices[#choices+1]=row('Hemeroteca · La Voz del Granito',function() press(ctx,home) end)
    choices[#choices+1]=row('Casa de la Memoria',function() ctx.memory(home) end)
    choices[#choices+1]=row('Asignar o cambiar la sede',function() rooms(ctx,home) end)
    local hall=s.archiveHall and df.building.find(s.archiveHall.id)
    local lines={count(#b.events,'acta','actas')..' · '..count(#b.issues,'edición','ediciones'),
        suitable(s,hall) and 'Sede · zona de reunión '..hall.zone_num or 'Sin sala asignada'}
    for _,key in ipairs({'food','drink'}) do
        if b.crises[key] then lines[#lines+1]='Escasez de '..(key=='food' and 'alimentos' or 'bebidas')..' desde '..history.date(b.crises[key]) end
    end
    menu('archivo',title,lines,choices,back)
end
edition=function(ctx,n,back)
    local function home() edition(ctx,n,back) end
    local head={history.date(n.day)..' · '..(n.free and 'Tribuna libre' or 'Edición del comité'),
        n.author and 'Redacción · '..n.author.name..' · '..politics.label(n.ideology) or 'Redacción colectiva'}
    if n.comment then head[#head+1]='Opinión · '..n.comment end
    local rows={}
    for i,a in ipairs(n.articles) do
        local e=ctx.book.events[a.ref]
        rows[#rows+1]=row((i==1 and 'Portada · ' or '')..a.title,function()
            local choices={}
            if e then choices[1]=row('Consultar el acta original',function() openEvent(ctx,e,home) end) end
            menu('prensa','La Voz del Granito · '..n.number,{a.title,
                history.date(e and e.day or n.day),e and e.body or a.body,a.context},choices,home)
        end)
    end
    if n.author then
        rows[#rows+1]=row('Historial de quien firma · '..n.author.name,function() timeline(ctx,home,n.author) end)
    end
    menu('prensa','La Voz del Granito · '..n.number,head,rows,back)
end
function press(ctx,back)
    local s,b=ctx.state,ctx.book
    local people=ui.identify(ctx.voters())
    local editor=people[s.editor]
    local function home() press(ctx,back) end
    local choices={}
    for i=#b.issues,1,-1 do
        local n=b.issues[i]
        choices[#choices+1]=row(('N.º %d · %s · %s'):format(n.number,history.date(n.day),n.articles[1].title),
            function() edition(ctx,n,home) end)
    end
    table.insert(choices,1,row('Designar a quien redacta el periódico',function()
        ctx.choose('Redacción','Su orientación influirá en la portada de próximas ediciones.',function(id)
            s.editor=id
            ctx.save()
            home()
        end,home)
    end))
    if s.editor then table.insert(choices,2,row('Devolver la redacción a la imprenta',function() s.editor=nil;ctx.save();home() end)) end
    menu('prensa','La Voz del Granito',{editor and 'Redacción · '..editor.name or 'Redacta quien imprime la hoja.',
        count(#b.events-b.cursor,'noticia pendiente','noticias pendientes')..' · '..count(#b.issues,'edición','ediciones'),
        'Imprime una hoja en la imprenta obrera. Edictos, circulares y manifiestos tienen su propio turno.'},choices,back)
end
