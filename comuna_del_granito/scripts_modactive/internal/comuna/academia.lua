--@ module=true
local science=reqscript('internal/comuna/ciencia')
local lab=reqscript('internal/comuna/laboratorio')
local art=reqscript('internal/comuna/graficos')
local politics=reqscript('internal/comuna/ideologia')
local dialogs=dfhack.screen and dfhack.screen.paintTile and reqscript('internal/comuna/pizarra').forSection('academia',false) or require('gui.dialogs')
local title='Academia de Ciencias'
local levels={'Baja','Media','Alta'}
local function enc(s) return (s:gsub('[^\n]+',dfhack.utf2df)) end
local function row(text,action) return {text=enc(text),on_select=action} end
local function menu(name,lines,items,back,icon)
    items[#items+1]=row('Volver',back)
    dialogs.showListPrompt(enc(name),art.heading(icon or 'academia',enc(table.concat(lines,'\n'))),
        COLOR_WHITE,items,nil,back)
end
local function tell(text,back)
    dialogs.showMessage(title,enc(text),COLOR_WHITE,back)
end
local function status(d,p)
    if d.done[p.key] then return 'Hecho' end
    if science.missing(d,p) then return 'Cerrado' end
    local w=d.work[p.key]
    if not w then return 'Libre' end
    if w.priority==0 then return 'Pausa' end
    if w.study>=p.cost then return 'Muestra' end
    return ('%d%%'):format(w.study*100//p.cost)
end
local function line(d,b)
    local nodes={}
    for _,key in ipairs(b.nodes) do
        local p=science.projects[key]
        nodes[#nodes+1]=p.short..' ['..status(d,p)..']'
    end
    return table.concat(nodes,' > ')
end
local function benefit(p)
    local lines,part={},''
    for word in p.benefit:gmatch('%S+') do
        if #part+#word>58 then lines[#lines+1]=part;part='' end
        part=part=='' and word or part..' '..word
    end
    lines[#lines+1]=part
    return table.concat(lines,'\n')
end

function open(state,save,back)
    local d=state.science
    local function home() open(state,save,back) end
    local function history()
        local items={}
        for i=#d.history,1,-1 do
            local r=d.history[i]
            local p=science.projects[r.key]
            items[#items+1]=row(('Año %d · %s · %s'):format(r.day//336,p.name,r.authors[1].name),function()
                local body={('Año %d · día %d'):format(r.day//336,r.day%336+1),benefit(p),'Autores · Tiempo observado y contribución'}
                for _,a in ipairs(r.authors) do body[#body+1]=('%s · %.2f jornadas · %d%%'):format(a.name,a.ticks/1200,a.study*100//p.cost) end
                menu(p.name,body,{row('Homenajes en la Casa de la Memoria',function()
                    reqscript('internal/comuna/memoria').open(state,save,history)
                end)},history,'rama_'..p.branch)
            end)
        end
        menu('Registro histórico de descubrimientos',{'Descubrimientos registrados · '..#items},items,home)
    end
    local function team()
        local rows={}
        for _,u in ipairs(lab.roster(state)) do
            local id=tostring(u.id)
            local best,rank='Lógica',u.logic
            for _,b in ipairs(science.branches) do
                if u.skills[b.skill]>rank then best,rank=b.label,u.skills[b.skill] end
            end
            local label=('%s %s · %s %d · %s'):format(d.team[id] and '[+]' or '[ ]',u.name,best,rank,u.reason or 'Disponible')
            rows[#rows+1]=row(label,function()
                local lines={('Lógica %d · %s'):format(u.logic,u.stressed and 'Estrés alto · ritmo reducido' or u.reason or 'Disponible')}
                for _,b in ipairs(science.branches) do lines[#lines+1]=b.label..' · '..u.skills[b.skill] end
                menu(u.name,lines,{row(d.team[id] and 'Retirar del equipo' or 'Designar investigador',function()
                    if d.team[id] then d.team[id]=nil else d.team[id]=u.name end
                    if d.present then d.present[id]=nil end
                    save();team()
                end)},team)
            end)
        end
        local absent={}
        for id,name in pairs(d.team) do
            local u=df.unit.find(tonumber(id))
            if not u or not dfhack.units.isActive(u) or not dfhack.units.isCitizen(u,true) then absent[#absent+1]=id end
        end
        for _,id in ipairs(absent) do
            rows[#rows+1]=row('Retirar del equipo · '..d.team[id]..' · Ausente',function() d.team[id]=nil;save();team() end)
        end
        menu('Equipo investigador',{'Elige un nombre para ver capacidades y cambiar la asignación.',
            'Se aprovechan intervalos libres sin interrumpir otros trabajos.'},rows,home)
    end
    local function rooms()
        local rows={}
        for _,z in ipairs(df.global.world.buildings.other.ACTIVITY_ZONE) do
            if lab.suitable(state,z) and (not d.hall or d.hall.id~=z.id) then
                local id=z.id
                local name=z.name~='' and dfhack.df2utf(z.name) or 'Zona de reunión '..z.zone_num
                rows[#rows+1]=row(('%s · %d, %d, %d'):format(name,z.centerx,z.centery,z.z),function()
                    local zone=df.building.find(id)
                    if zone and lab.setHall(state,zone) then save() end
                    home()
                end)
            end
        end
        if d.hall then rows[#rows+1]=row('Liberar la sede actual',function() lab.setHall(state,nil);save();home() end) end
        menu('Sede de la Academia',{'Dibuja una zona de reunión libre con una mesa terminada.',
            'La sede toma el nombre de la Academia hasta su traslado.'},rows,home)
    end
    local function project(p,previous)
        local function refresh() project(p,previous) end
        local w=d.work[p.key]
        local done=d.done[p.key]
        local r=science.recipes[p.prototype]
        local body={benefit(p),('Especialidad · %s · %d %s de estudio básico'):format(p.field,p.cost//1200,p.cost==1200 and 'día' or 'días'),
            ('Tandas de muestra · %s · %d/%d'):format(r[4],done and p.count or w and w.samples or 0,p.count),
            'Coste del encargo · '..p.count..' de '..(r[5]=='stone' and 'piedra' or 'madera'),
            ('Jornadas equivalentes · %.2f de %d · %s'):format((done and p.cost or w and w.study or 0)/1200,p.cost//1200,status(d,p))}
        local rows={}
        for _,k in ipairs(p.requires) do
            local parent=science.projects[k]
            body[#body+1]=(d.done[k] and '[+] ' or '[ ] ')..'Requiere '..parent.name
            if not d.done[k] then rows[#rows+1]=row('Ir a '..parent.name,function() project(parent,refresh) end) end
        end
        if w and w.priority==0 then
            body[#body+1]='Elige una prioridad para reanudar el proyecto.'
        end
        if not done and d.agenda then
            local a=d.agenda
            if a.petitions[p.key] then body[#body+1]='Reivindicación sindical pendiente.' end
            if w and w.priority>0 then
                body[#body+1]='Respaldo para desempates · '..science.backing(d,p)
            end
        end
        if w and next(w.authors) then
            rows[#rows+1]=row('Ver participantes y jornadas',function()
                local names={}
                for _,a in pairs(w.authors) do
                    names[#names+1]=('%s · %.2f jornadas · %d%% del estudio'):format(a.name,a.ticks/1200,a.study*100//p.cost)
                end
                table.sort(names)
                tell(table.concat(names,'\n'),refresh)
            end)
        end
        if w and w.priority>0 and w.samples<p.count then
            body[#body+1]='También sirven trabajos manuales del mismo tipo.'
            if w.notice then body[#body+1]=w.notice end
        end
        if done then
            body[#body+1]=('Descubierto en el año %d · día %d'):format(done//336,done%336+1)
            for _,r in ipairs(d.history) do
                if r.key==p.key then
                    body[#body+1]='Autor principal · '..r.authors[1].name
                end
            end
            if p.branch=='yunque' then
                local forge=reqscript('internal/comuna/yunque')
                body[#body+1]='El arsenal conserva el sello al completar cada encargo.'
                rows[#rows+1]=row('Emitir o localizar el sello',function()
                    tell(forge.issue(state,p.key),refresh)
                end)
                if p.key=='anima' then
                    local used,limit=forge.capacity()
                    body[#body+1]=('Guardianes locales · %d/%d. Uno inicial y otro por cada 25 adultos, hasta ocho.'):format(used,limit)
                    for _,heart in ipairs(forge.hearts()) do
                        rows[#rows+1]=row('Despertar · '..heart.name..' · '..heart.count,function()
                            tell(forge.wake(state,heart.id),refresh)
                        end)
                    end
                    body[#body+1]='Corazones libres y visibles en el suelo o en el arsenal.'
                end
            end
            local kit=science.kits[p.key]
            if kit then
                local parts={}
                for _,k in ipairs(kit.items) do parts[#parts+1]=science.recipes[k][4] end
                body[#body+1]=('Receta · %d troncos · %s'):format(#parts,table.concat(parts,' + '))
                rows[#rows+1]=row('Encargar · '..kit.name,function() tell(lab.assemble(state,p.key),refresh) end)
            end
            if p.reserve then
                local current=d.reserves[p.key]
                body[#body+1]=current and (d.messages[p.key] or 'Revisión pendiente') or 'Reserva desactivada'
                local function ask()
                    dialogs.showInputPrompt(enc('Reserva · '..science.recipes[p.reserve][4]),enc('Mínimo de '..science.recipes[p.reserve][4]..
                        ' (1 a 999). Con 0 se desactiva.'),COLOR_WHITE,tostring(current or 0),function(value)
                        local n=value:match('^%d+$') and tonumber(value)
                        if not n or n>999 then return ask() end
                        d.reserves[p.key]=n>0 and n or nil
                        d.messages[p.key]=nil
                        save();refresh()
                    end,refresh)
                end
                rows[#rows+1]=row('Fijar reserva automática · '..(current or 0),ask)
            end
            rows[#rows+1]=row('Consultar el registro histórico',history)
        elseif not science.missing(d,p) then
            if w and w.priority>0 then
                body[#body+1]='Prioridad · '..levels[w.priority]
                if w.samples<p.count then rows[#rows+1]=row('Encargar muestras al gestor',function()
                    tell(lab.prototype(state,p,save),refresh)
                end) end
                rows[#rows+1]=row('Pausar y conservar el trabajo',function() science.request(d,p.key,0);save();refresh() end)
            end
            for i=3,1,-1 do
                if not w or w.priority~=i then
                    rows[#rows+1]=row('Investigar · prioridad '..levels[i],function()
                        science.request(d,p.key,i);save();refresh()
                    end)
                end
            end
        end
        menu(p.name,body,rows,previous,'rama_'..p.branch)
    end
    local function branch(b)
        local rows,body={}, {line(d,b),'Especialidad · '..b.label}
        local support=d.agenda and d.agenda.branches[b.key]
        if support then
            body[#body+1]=('Ciudadanos afines %d · Prioridad sectorial %s'):format(support.votes,levels[support.level] or 'Sin meta')
        end
        for _,v in ipairs(politics.currents) do
            if science.preferences[v.key]==b.key then body[#body+1]='Preferencia · '..v.label end
        end
        for _,k in ipairs(b.nodes) do
            local p=science.projects[k]
            rows[#rows+1]=row(p.name..' · '..status(d,p),function() project(p,function() branch(b) end) end)
        end
        menu(b.name,body,rows,home,'rama_'..b.key)
    end
    local tables=lab.facilities(state)
    local count,ready=0,0
    for _,u in ipairs(lab.roster(state)) do
        if d.team[tostring(u.id)] then
            count=count+1
            if not u.reason then ready=ready+1 end
        end
    end
    local total=0
    for _ in pairs(science.projects) do total=total+1 end
    local body={('Mesas %d · Investigadores disponibles %d de %d'):format(tables,ready,count),
        ('Descubrimientos %d de %d'):format(#d.history,total)}
    if d.cooperation then body[#body+1]='Cooperación científica exterior · 10% más estudio por jornada' end
    local active=science.current(d)
    if active then
        local w=d.work[active.key]
        body[#body+1]=('En estudio · %s · %s'):format(active.name,status(d,active))
        body[#body+1]=('Jornadas %.2f/%d · Muestras %d/%d'):format(w.study/1200,active.cost//1200,w.samples,active.count)
    elseif #science.queue(d)>0 then body[#body+1]='Estudio completo · revisa las muestras pendientes.' end
    if d.agenda and d.agenda.urgent then body[#body+1]='Escasez · la ley da preferencia al abastecimiento.' end
    if tables<1 then body[#body+1]='Falta sede activa con mesa terminada.'
    elseif count==0 then body[#body+1]='Designa al menos un investigador.'
    elseif ready==0 then body[#body+1]='El equipo está ocupado.' end
    local rows={row('Gestionar la sede',rooms),row('Designar investigadores',team)}
    local q=science.queue(d)
    if #q>0 then
        rows[#rows+1]=row('Cola de investigación · '..#q,function()
            local choices={}
            for _,p in ipairs(q) do
                local w=d.work[p.key]
                local mandate=d.agenda and d.agenda.petitions[p.key] and ' · Sindicato' or ''
                choices[#choices+1]=row(('%s · %s · %s · %d/%d'):format(levels[w.priority],p.name..mandate,
                    status(d,p),w.samples,p.count),function() project(p,home) end)
            end
            menu('Prioridades científicas',{'La prioridad más alta se atiende primero salvo emergencia.',
                'Desempatan población, gobierno, sindicatos y plan.',
                'Al terminar el estudio, la mesa pasa al siguiente proyecto.'},choices,home)
        end)
    end
    rows[#rows+1]=row('Registro histórico de descubrimientos',history)
    rows[#rows+1]=row('Ver árbol tecnológico',function()
        reqscript('internal/comuna/arbol').open(d,status,project,home)
    end)
    for _,b in ipairs(science.branches) do
        local n=0
        for _,k in ipairs(b.nodes) do if d.done[k] then n=n+1 end end
        rows[#rows+1]=row(('%d/%d · %s'):format(n,#b.nodes,b.name),function() branch(b) end)
    end
    menu(title,body,rows,back)
end
