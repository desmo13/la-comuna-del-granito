-- Retratos y dedicatorias de los dirigentes de esta fortaleza.
--@ module=true

local dialogs = dfhack.screen and dfhack.screen.paintTile and reqscript('internal/comuna/pizarra').forSection('memoria',false) or require('gui.dialogs')
local cargo = reqscript('internal/comuna/cargo')
local art = reqscript('internal/comuna/graficos')
local enc, utf = dfhack.utf2df, dfhack.df2utf
local title = 'Casa de la Memoria'

local function figureName(fig)
    local name = utf(dfhack.translation.translateName(fig.name))
    return name ~= '' and name or ('Dirigente %d'):format(fig.id)
end

-- Las actas nativas también permiten recuperar titulares de la versión 0.5.0.
local function archive(state, save)
    local data = state.memoria or {leaders={}, halls={}, last_event=-1}
    local entity,pos,a = cargo.manager()
    local dirty = not state.memoria
    local function remember(id)
        if id and id >= 0 and not data.leaders[tostring(id)] and df.historical_figure.find(id) then
            data.leaders[tostring(id)] = {id=id}
            dirty = true
        end
    end
    for _,r in pairs(state.defense and state.defense.records or {}) do
        if r.medal or r.funeral then
            remember(r.hf)
            local p=data.leaders[tostring(r.hf)]
            if p then p.service=r.funeral and 'funeral civil' or 'veterano' end
        end
    end
    for _,record in ipairs(state.science and state.science.history or {}) do
        for _,author in ipairs(record.authors) do
            remember(author.hf)
            local person=data.leaders[tostring(author.hf)]
            if person and not person.scientist then person.scientist=true;dirty=true end
        end
    end
    if entity and pos then
        if a then
            remember(a.histfig)
            remember(a.histfig2)
        end
        local events = df.global.world.history.events
        for i=#events-1,0,-1 do
            local ev = events[i]
            if ev.id <= data.last_event then break end
            if df.history_event_add_hf_entity_linkst:is_instance(ev) and ev.civ == entity.id
                and ev.link_type == df.histfig_entity_link_type.POSITION and ev.position_id == pos.id then
                remember(ev.histfig)
            end
        end
        local latest = #events > 0 and events[#events-1].id or -1
        if latest ~= data.last_event then data.last_event,dirty = latest,true end
    end
    state.memoria = data
    if dirty then save() end
    return data
end

local function pending(leader)
    if not leader.order then return end
    for _,order in ipairs(df.global.world.manager_orders.all) do
        if order.id == leader.order and order.job_type == df.job_type.ConstructStatue
            and order.art_spec.type == df.job_art_specifier_type.HistoricalFigure
            and order.art_spec.id == leader.id and order.amount_left > 0 then return order end
    end
end

local function commission(leader, save)
    if pending(leader) then return 'El encargo de este retrato sigue pendiente.' end
    if not df.historical_figure.find(leader.id) then return 'La figura histórica ya no está disponible.' end
    local id = df.global.world.manager_orders.manager_order_next_id
    reqscript('workorder').create_orders({{id=0, job='ConstructStatue', amount_total=1,
        frequency='OneTime', material='INORGANIC', art={type='HistoricalFigure',id=leader.id}}},true)
    leader.order = id
    save()
    return 'La estatua está en la lista de órdenes. Hace falta un taller de cantería y piedra disponible. Cuando esté lista, colócala con el menú de construcción.'
end

local function meeting(zone)
    return zone and df.building_civzonest:is_instance(zone) and zone.type == df.civzone_type.MeetingHall
        and zone.location_id < 0
end

local function roomName(zone)
    return zone.name ~= '' and utf(zone.name) or ('Zona de reunión %d'):format(zone.zone_num)
end

local function hasPortrait(zone, id)
    for _,b in ipairs(df.global.world.buildings.other.STATUE) do
        if b.z == zone.z and b:getBuildStage() == b:getMaxBuildStage()
            and dfhack.buildings.containsTile(zone,b.centerx,b.centery) then
            for _,part in ipairs(b.contained_items) do
                local item = part.item
                if df.item_statuest:is_instance(item) then
                    local art = item.image
                    local chunk = art.id >= 0 and df.art_image_chunk.find(art.id)
                    local slot = chunk and art.subid >= 0 and art.subid < #chunk.images and chunk.images[art.subid]
                    local img = slot and slot.art_image
                    if img then
                        for _,element in ipairs(img.elements) do
                            if df.art_image_element_creaturest:is_instance(element) and element.histfig == id then return true end
                        end
                    end
                end
            end
        end
    end
    return false
end

local function row(label, action)
    return {text=enc(label),on_select=action}
end

local function message(text, back)
    dialogs.showMessage(title,art.heading('memoria',enc(text)),COLOR_WHITE,back)
end

local function chooseRoom(data, leader, nameOfLeader, save, back, office)
    local site = dfhack.world.getCurrentSite().id
    local target = title .. ' de ' .. nameOfLeader
    local choices = {}
    for _,zone in ipairs(df.global.world.buildings.other.ACTIVITY_ZONE) do
        if meeting(zone) and (not office or office.id~=zone.id) and data.court~=zone.id and data.control~=zone.id and data.foreignRoom~=zone.id and data.archiveRoom~=zone.id and not (data.academy==zone.id) then
            local id, name = zone.id, roomName(zone)
            local label = ('%s  (x %d, y %d, z %d)'):format(name,zone.centerx,zone.centery,zone.z)
            table.insert(choices,row(label,function()
                dialogs.showYesNoPrompt('Dedicar sala',enc(('¿Dedicar «%s» con el nombre\n«%s»?'):format(name,target)),COLOR_WHITE,function()
                    local current = dfhack.world.getCurrentSite()
                    if not current or current.id ~= site then return end
                    local live = df.building.find(id)
                    if not meeting(live) or roomName(live) ~= name then return message('La zona ha cambiado. Vuelve a elegirla.',back) end
                    local key = tostring(id)
                    local previous = data.halls[key]
                    if not previous or previous.figure ~= leader.id then
                        data.halls[key] = {figure=leader.id,year=df.global.cur_year}
                    end
                    live.name = enc(target)
                    save()
                    back()
                end,back)
            end))
        end
    end
    if #choices == 0 then return message('Dibuja una zona de reunión libre en la sala que quieras dedicar. Las zonas adscritas a un templo, taberna u otra institución ya tienen un uso.',back) end
    table.sort(choices,function(a,b) return a.text < b.text end)
    dialogs.showListPrompt('Elegir sala',enc('Elige una zona de reunión. Podrás confirmar su nombre.'),COLOR_WHITE,choices,nil,back)
end

local function portrait(data, leader, save, back, office, ctx)
    local fig = df.historical_figure.find(leader.id)
    if not fig then return message('La figura histórica ya no está disponible.',back) end
    local function refresh() portrait(data,leader,save,back,office,ctx) end
    local name = figureName(fig)
    local site = dfhack.world.getCurrentSite().id
    local lines = {'Homenaje a ' .. name}
    local halls = {}
    for key,hall in pairs(data.halls) do
        if hall.figure == fig.id then
            local zone = df.building.find(tonumber(key))
            if meeting(zone) then
                table.insert(halls,('%s (año %d)\n  %s'):format(roomName(zone),hall.year,
                    hasPortrait(zone,fig.id) and 'Retrato instalado en la sala.' or 'Sin retrato identificado en la sala.'))
            end
        end
    end
    table.sort(halls)
    for _,line in ipairs(halls) do table.insert(lines,line) end
    local choices = {}
    if pending(leader) then
        table.insert(lines,'Hay un retrato de piedra encargado.')
    else
        table.insert(choices,row('Encargar una estatua de piedra',function()
            local current = dfhack.world.getCurrentSite()
            if current and current.id == site then message(commission(leader,save),refresh) end
        end))
    end
    table.insert(choices,row('Dedicar una sala en su honor',function() chooseRoom(data,leader,name,save,refresh,office) end))
    if ctx then
        table.insert(choices,row('Consultar el archivo histórico',function()
            reqscript('internal/comuna/hemeroteca').timeline(ctx,refresh,{name=name,hf=leader.id})
        end))
    end
    table.insert(choices,row('Volver al archivo',back))
    for i,line in ipairs(lines) do lines[i]=(line:gsub('[^\n]+',enc)) end
    dialogs.showListPrompt(title,art.heading('memoria',table.concat(lines,'\n')),COLOR_WHITE,choices,nil,back)
end

function open(state,save,leave,selected,ctx,hf)
    local office=state.unions and state.unions.hall
    local data = archive(state,save)
    data.foreignRoom=state.foreign and state.foreign.hall and state.foreign.hall.id
    local rooms=state.justice and state.justice.halls or {}
    data.court=rooms.tribunal and rooms.tribunal.id
    data.control=rooms.control and rooms.control.id
    data.archiveRoom=state.archiveHall and state.archiveHall.id
    data.academy=state.science and state.science.hall and state.science.hall.id
    local _,_,a = cargo.manager()
    local choices = {}
    local function refresh() open(state,save,leave,nil,ctx) end
    if hf then
        local leader=data.leaders[tostring(hf)]
        if leader then return portrait(data,leader,save,leave,office,ctx) end
        return message('No consta un mandato ni una investigación de esta persona.',leave)
    end
    local hall=meeting(selected) and data.halls[tostring(selected.id)]
    local owner=hall and data.leaders[tostring(hall.figure)]
    if owner and df.historical_figure.find(owner.id) then
        return portrait(data,owner,save,refresh,office,ctx)
    end
    for _,leader in pairs(data.leaders) do
        local fig = df.historical_figure.find(leader.id)
        if fig then
            local status = a and a.histfig == fig.id and 'titular actual' or leader.service or leader.scientist and 'investigación' or 'antiguo titular'
            table.insert(choices,row(figureName(fig) .. '  (' .. status .. ')',function() portrait(data,leader,save,refresh,office,ctx) end))
        end
    end
    if #choices == 0 then return message('Aún no consta ningún dirigente ni investigador. Nombra al secretario provisional desde Secretaría del partido.',leave) end
    table.sort(choices,function(a,b) return a.text < b.text end)
    dialogs.showListPrompt(title,art.heading('memoria',enc('Elige a quién rendirá homenaje la fortaleza.')),COLOR_WHITE,choices,nil,leave)
end
