-- Titular del puesto local que valida las órdenes de trabajo.
--@ module=true

function manager()
    local entity = df.global.plotinfo.main.fortress_entity
    if not entity then return end
    for _,pos in ipairs(entity.positions.own) do
        if pos.code == 'MANAGER' and pos.responsibilities.MANAGE_PRODUCTION then
            for idx,a in ipairs(entity.positions.assignments) do
                if a.position_id == pos.id then return entity, pos, a, idx end
            end
            return entity, pos
        end
    end
end

function rename()
    local _,pos = manager()
    if not pos then return end
    pos.name[0], pos.name[1] = 'secretario del partido', 'secretarios del partido'
    pos.name_male[0], pos.name_male[1] = pos.name[0], pos.name[1]
    pos.name_female[0], pos.name_female[1] = 'secretaria del partido', 'secretarias del partido'
    pos.description = dfhack.utf2df('Valida las órdenes de trabajo de la fortaleza. El congreso elige a su titular por el plazo vigente.')
end

function holder()
    local _,_,a = manager()
    local fig = a and df.historical_figure.find(a.histfig)
    local unit = fig and df.unit.find(fig.unit_id)
    if unit and dfhack.units.isAlive(unit) and dfhack.units.isActive(unit) and dfhack.units.isCitizen(unit) then
        return unit
    end
end

function canAppoint(unit)
    local _,_,a = manager()
    return a and unit and dfhack.units.isCitizen(unit) and dfhack.units.isAdult(unit)
        and dfhack.units.isActive(unit) and dfhack.units.isAlive(unit)
        and df.historical_figure.find(unit.hist_figure_id) ~= nil
end

local function currentLink(fig, entityId, assignmentId)
    if not fig then return end
    for idx,link in ipairs(fig.entity_links) do
        if df.histfig_entity_link_positionst:is_instance(link) and link.entity_id == entityId
            and link.assignment_id == assignmentId then return idx, link end
    end
end

local function record(eventType, entityId, posId, figureId)
    local id = df.global.hist_event_next_id
    df.global.world.history.events:insert('#', {new=eventType, id=id, year=df.global.cur_year,
        seconds=df.global.cur_year_tick, civ=entityId, position_id=posId,
        histfig=figureId, link_type=df.histfig_entity_link_type.POSITION})
    df.global.hist_event_next_id = id + 1
end

function appoint(unit)
    if not canAppoint(unit) then return false end
    local entity,pos,a,idx = manager()
    local fig = df.historical_figure.find(unit.hist_figure_id)
    if a.histfig ~= fig.id then
        local old = df.historical_figure.find(a.histfig)
        local oldIdx,link = currentLink(old, entity.id, a.id)
        if link then
            old.entity_links:insert('#', {new=df.histfig_entity_link_former_positionst, entity_id=entity.id,
                assignment_id=a.id, start_year=link.start_year, end_year=df.global.cur_year, link_strength=100})
            old.entity_links:erase(oldIdx)
            link:delete()
            record(df.history_event_remove_hf_entity_linkst, entity.id, pos.id, old.id)
        end
        if not currentLink(fig, entity.id, a.id) then
            fig.entity_links:insert('#', {new=df.histfig_entity_link_positionst, entity_id=entity.id,
                assignment_id=a.id, assignment_vector_idx=idx, start_year=df.global.cur_year, link_strength=100})
        end
        a.histfig2, a.histfig = a.histfig, fig.id
        record(df.history_event_add_hf_entity_linkst, entity.id, pos.id, fig.id)
    end
    local held = entity.assignments_by_type.MANAGE_PRODUCTION
    for _,existing in ipairs(held) do
        if existing.id == a.id then return true end
    end
    held:insert('#', a)
    return true
end
