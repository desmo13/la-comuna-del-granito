-- Abre la asamblea de La Comuna del Granito.
--@ module=true

local campaign = reqscript('internal/comuna/campaign')
local cargo = reqscript('internal/comuna/cargo')
local supplies = reqscript('internal/comuna/abastecimiento')
local memoria = reqscript('internal/comuna/memoria')
local politics = reqscript('internal/comuna/ideologia')
local population = reqscript('internal/comuna/poblacion')
local politicalBook = reqscript('internal/comuna/actas_politicas')
local commission = reqscript('internal/comuna/comision')
local planModel = reqscript('internal/comuna/quinquenio')
local economy = reqscript('internal/comuna/economia_df')
local unions = reqscript('internal/comuna/sindicatos')
local smelters = reqscript('internal/comuna/fundicion')
local welfareModule = reqscript('internal/comuna/bienestar')
local research = reqscript('internal/comuna/laboratorio')
local science = reqscript('internal/comuna/ciencia')
local legislation = reqscript('internal/comuna/legislacion')
local eventful = require('plugins.eventful')
local repeatutil = require('repeat-util')
local dialogs = require('gui.dialogs')
local key = 'comuna_del_granito'
local function enc(text)
    return (text:gsub('[^\n]+',dfhack.utf2df))
end

local function site()
    if dfhack.isMapLoaded() and dfhack.world.isFortressMode() then
        return dfhack.world.getCurrentSite()
    end
end

local function save()
    dfhack.persistent.saveSiteData(key, state)
end

local function announce(message)
    dfhack.gui.showAnnouncement(enc(message), COLOR_YELLOW)
end

local function dayNumber()
    return df.global.cur_year * 336 + df.global.cur_year_tick // 1200
end

local function eligible(unit)
    return unit and unit.status.current_soul and dfhack.units.isAdult(unit)
end

local function voters(event)
    return population.census(state, dayNumber(), save, event)
end

local function currentAgent(id)
    local unit = df.unit.find(id)
    if eligible(unit) and dfhack.units.isActive(unit) and dfhack.units.isCitizen(unit) then
        return unit
    end
end

local function seasonId()
    return 4 * df.global.cur_year + df.global.cur_season
end

local function updateCalendar()
    cargo.rename()
    local roll = voters()
    council.tick(roll)
    welfare.tick()
    academy.daily(roll)
    if planner then planner.tick() end
    if campaign.openWinter(state, df.global.cur_year, df.global.cur_season) then
        save()
        announce('La corona exige publicar su edicto sobre la cerveza. Abre «comuna» en DFHack.')
    end
    if campaign.inquiryStatus(state) == 'investigating' then
        local message = campaign.advanceInvestigation(state, dayNumber(), currentAgent(state.inquiry.agent_id))
        if message then
            if campaign.inquiryStatus(state) == 'sealed' then roll=voters('reservado') end
            save()
            announce(message)
        end
    end
    if state.secretariat then
        local titular = currentAgent(state.secretariat.id)
        local message = campaign.reviewMandate(state, seasonId(), titular and dfhack.units.isAlive(titular))
        if message then
            save()
            announce(message)
        elseif titular then
            cargo.appoint(titular)
        end
    end
    return roll
end

local function printed(reaction, product, worker, inputs, reagents, outputs)
    if reaction.code ~= 'COMUNA_IMPRIMIR_HOJA' or #outputs == 0 then return end
    updateCalendar()
    local message, event = campaign.printEdition(state,dayNumber())
    voters(event)
    save()
    announce(message)
end

local function attach()
    local current = site()
    if not current or attached_site == current.id then return end
    state = dfhack.persistent.getSiteData(key, campaign.newCampaign())
    attached_site = current.id
    council=unions.attach(state,dayNumber,save,announce)
    foundry=smelters.attach(state,dayNumber)
    welfare=welfareModule.attach(state,dayNumber,save)
    planner=commission.attach(state,dayNumber,save,function(plan,report,day)
        population.census(state,day,function() end,'balance_plan',function(p,u)
            return planModel.impact(p,economy.occupation(u),report,plan)
        end)
    end,announce,foundry.managed)
    academy=research.attach(state,dayNumber,save,announce,function(p,record)
        if planner then planner.discovery(p.key,record.day) end
        population.census(state,record.day,function() end,'ciencia_'..p.key,function(profile)
            if science.preferences[profile.ideology]==p.branch then return 2+profile.conviction/20 end
        end)
    end)
    eventful.onReactionComplete[key] = printed
    repeatutil.scheduleEvery(key, 1, 'days', updateCalendar)
    repeatutil.scheduleEvery(key..'/hornos',600,'ticks',foundry.tick)
    local half=false
    repeatutil.scheduleEvery(key..'/turnos',300,'ticks',function()
        if half and state.science.done.turnos then foundry.tick() end
        half=not half
    end)
    repeatutil.scheduleEvery(key..'/ciencia',100,'ticks',academy.tick)
    repeatutil.scheduleEvery(key..'/paros',100,'ticks',council.enforce)
end

dfhack.onStateChange[key] = function(change)
    if change == SC_MAP_LOADED then
        attach()
    elseif change == SC_MAP_UNLOADED or change == SC_WORLD_UNLOADED then
        repeatutil.cancel(key)
        repeatutil.cancel(key..'/hornos')
        repeatutil.cancel(key..'/paros')
        if foundry then foundry.close();foundry=nil end
        repeatutil.cancel(key..'/ciencia')
        repeatutil.cancel(key..'/turnos')
        if academy then academy.close();academy=nil end
        council,welfare=nil,nil
        if planner then planner.close(); planner=nil end
        eventful.onReactionComplete[key] = nil
        state, attached_site = nil, nil
        dfhack.onStateChange[key] = nil
    end
end

local function countVotes(roll)
    local yes, no = 0, 0
    for _, voter in ipairs(roll) do
        if politics.favorsCommune(voter.profile, state) then
            yes = yes + 1
        else
            no = no + 1
        end
    end
    return yes, no
end

local petitionText = {
    none='La corona enviará un edicto en invierno.',
    pending='El rey quiere publicar un edicto sobre la requisa de cerveza.\n¿Quién decide lo que se imprime en la colonia?',
    royal_due='La próxima hoja se imprimirá para la corona.',
    royal='La imprenta ha cumplido el encargo de la corona.',
    ['local']='El comité ha reservado la imprenta para el periódico obrero.',
}

local function lineOfVotes(yes, no)
    return ('%d por la comuna, %d por el reino.'):format(yes, no)
end

local function chooseCitizen(title, notice, onPick, onReturn, currents)
    local choices = {}
    for _, unit in ipairs(dfhack.units.getCitizens(true)) do
        if eligible(unit) then
            local name = dfhack.translation.translateName(dfhack.units.getVisibleName(unit))
            if name == '' then name = ('Ciudadano %d'):format(unit.id) end
            local label = currents and currents[unit.id]
            table.insert(choices, {id=unit.id, name=name, text=label and (name..enc(' · '..label)) or name})
        end
    end
    if #choices == 0 then
        dialogs.showMessage(enc(title), enc('Hace falta un ciudadano adulto disponible.'), COLOR_WHITE, onReturn)
        return
    end
    table.sort(choices, function(a, b) return a.text < b.text end)
    dialogs.showListPrompt(enc(title), enc(notice), COLOR_WHITE,
        choices, function(_, choice)
            local unit = currentAgent(choice.id)
            if unit then onPick(unit.id, dfhack.df2utf(choice.name)) else onReturn() end
        end, onReturn)
end

local function partyCongress(onReturn)
    local choices, lines = {}, {}
    local last, office = state.last_nomination, state.secretariat
    if last then
        table.insert(lines, ('Última candidatura: %s. A favor: %d. En contra: %d.'):format(last.name, last.yes, last.no))
    end
    if office then
        table.insert(lines, ('Secretaría: %s. Restan %d estaciones.'):format(office.name, office.until_season - seasonId()))
        if office.manifesto == 'unused' then
            table.insert(choices, {text='Encargar un manifiesto de autogobierno', on_select=function()
                if campaign.commissionManifesto(state) then save() end
                onReturn()
            end})
        elseif office.manifesto == 'queued' then
            table.insert(lines, 'Manifiesto encargado. Ordena imprimir una hoja en la imprenta.')
        else
            table.insert(lines, 'El manifiesto circula por la fortaleza hasta el fin del mandato.')
        end
    elseif campaign.canNominate(state, seasonId()) then
        table.insert(lines, 'El congreso valora la corriente de la candidatura. La convicción\ny la satisfacción con el titular también influyen en el voto.')
        table.insert(choices, {text='Presentar una candidatura', on_select=function()
            local currents = {}
            for _,v in ipairs(voters()) do currents[v.id]=politics.label(v.profile.ideology) end
            chooseCitizen('Candidatura a la secretaría', 'Al elegir un nombre se celebra la votación.',
                function(id, name)
                    local roll = voters()
                    for _, candidate in ipairs(roll) do
                        if candidate.id == id then
                            candidate.name = name
                            local holder = cargo.holder()
                            local incumbent = holder and holder.id == id
                            local result = campaign.electSecretary(state, seasonId(), candidate, roll,
                                function() return cargo.appoint(currentAgent(id)) end,
                                function(v) return politics.supportsCandidate(v,candidate,incumbent) end)
                            if result then
                                if state.secretariat then voters('congreso') end
                                save()
                                announce(result)
                                dialogs.showMessage('Acta del congreso', enc(result), COLOR_WHITE, onReturn)
                                return
                            end
                        end
                    end
                    onReturn()
                end, onReturn, currents)
        end})
    else
        table.insert(lines, 'Se admitirán candidaturas la próxima estación.')
    end
    table.insert(choices, {text='Volver a la asamblea', on_select=onReturn})
    dialogs.showListPrompt('Congreso del partido', enc(table.concat(lines, '\n')), COLOR_WHITE, choices, nil, onReturn)
end

local function openDossier(onReturn)
    local status = campaign.inquiryStatus(state)
    local body
    local choices = {}
    if status == 'open' then
        body = 'Tras la primera tirada faltan las actas de la asamblea.\n' ..
            'En la imprenta solo queda el cordel que sujetaba el pliego.\n\n' ..
            'Un agente puede seguir el rastro durante tres días.\n' ..
            'Un llamamiento a testigos ocupará la siguiente tirada libre.'
        table.insert(choices, {text=enc('Encargar el caso a la policía secreta'),
            on_select=function()
                chooseCitizen('Nombrar agente', 'El informe estará listo en tres días.', function(id, name)
                    if campaign.appointInvestigator(state, id, name, dayNumber()) then save() end
                    onReturn()
                end, onReturn)
            end})
        table.insert(choices, {text='Imprimir un llamamiento a testigos', on_select=function()
            if campaign.requestWitnesses(state) then save() end
            onReturn()
        end})
    elseif status == 'investigating' then
        body = ('Agente: %s\nDías hasta la entrega del informe: %d'):format(
            state.inquiry.agent_name, math.max(0, state.inquiry.due_day - dayNumber()))
    elseif status == 'appeal' then
        body = 'El llamamiento espera su turno. Ordena imprimir una hoja.\n' ..
            'La imprenta atenderá primero cualquier edicto real comprometido.'
    elseif status == 'sealed' then
        body = 'Informe reservado de ' .. state.inquiry.agent_name .. '\n' ..
            'Las actas aparecieron entre los libros de entregas del almacén.\n' ..
            'La reacción depende del valor que cada ciudadano dé a la ley, al poder y a la independencia.'
    elseif status == 'public' then
        body = 'Testimonio publicado en la imprenta obrera\n' ..
            'Un testigo devolvió las actas que se habían archivado en el almacén.\n' ..
            'La investigación pública gana apoyo entre quienes valoran la cooperación.'
    else
        return onReturn()
    end
    table.insert(choices, {text='Volver a la asamblea', on_select=onReturn})
    dialogs.showListPrompt('Las actas desaparecidas', enc(body), COLOR_WHITE, choices, nil, onReturn)
end

local function assembly()
    local roll = updateCalendar()
    local independent = state.regime == 'commune'
    local lines = {
        independent and 'Gobierno local: Comuna del Granito' or 'Gobierno local: colonia del reino',
        ('Tiradas del comité: %d    Tiradas reales: %d'):format(state.local_editions, state.royal_editions),
    }
    if not independent then table.insert(lines, petitionText[state.petition]) end
    local yes, no = countVotes(roll)
    if not independent then table.insert(lines, 'Intención de voto: ' .. lineOfVotes(yes, no)) end
    if state.last_vote_season >= 0 then
        table.insert(lines, 'Última acta: ' .. lineOfVotes(state.yes, state.no))
    end
    local choices = {}
    local function add(label, callback)
        table.insert(choices, {text=enc(label), on_select=callback})
    end
    local function decision(option)
        if campaign.decide(state, option) then
            voters(option == 'local' and 'local_edicto' or 'real_edicto')
            save()
        end
        assembly()
    end
    add('Secretaría del partido', function() supplies.panel(state,chooseCitizen,assembly,planner.open) end)
    if independent then
        add(state.charter and 'Legislación de la comuna' or 'Convocar el congreso constituyente',
            function() legislation.open(state,dayNumber,voters,welfare.needs,save,assembly) end)
        add('Comisión Estatal de Planificación',function() planner.open(assembly) end)
    end
    add('Academia de Ciencias',function() academy.open(assembly) end)
    add('Comisariado de Bienestar Social',function() welfare.open(assembly) end)
    add('Reservas de cocinas y destilerías',function() reqscript('comuna-reservas').chooseWorkshop(assembly) end)
    add('Estado político de la población', function() politicalBook.open(voters,assembly) end)
    add('Casa de los Sindicatos',function() council.open(assembly) end)
    add('Casa de la Memoria', function() memoria.open(state,save,assembly) end)
    if campaign.inquiryStatus(state) ~= 'unavailable' then
        add('Congreso del partido', function() partyCongress(assembly) end)
        add('Expediente: Las actas desaparecidas', function() openDossier(assembly) end)
    else
        table.insert(lines, 'Construye la imprenta obrera e imprime tu primera hoja.')
    end
    if state.petition == 'pending' and not independent then
        add('Ceder la siguiente tirada a la corona', function() decision('royal_due') end)
        add('Rechazar el edicto y respaldar al comité', function() decision('local') end)
    end
    local block = campaign.votingBlock(state, seasonId(), yes + no)
    if not block then
        add('Votar la independencia de la colonia', function()
            local ballotYes, ballotNo = countVotes(voters())
            local voted, result = campaign.vote(state, seasonId(), ballotYes, ballotNo)
            if voted then
                voters(state.regime == 'commune' and 'independencia' or 'reino')
                save()
                announce(result)
                result = result .. '\n' .. lineOfVotes(ballotYes, ballotNo)
            end
            dialogs.showMessage('Acta de la asamblea', enc(result), COLOR_WHITE)
        end)
    elseif not independent then
        table.insert(lines, block)
    end
    add('Cerrar el libro de actas', function() end)
    dialogs.showListPrompt('La Comuna del Granito', enc(table.concat(lines, '\n')),
        COLOR_WHITE, choices)
end

attach()
if dfhack_flags.module then return end
if not attached_site then qerror('Abre una fortaleza con La Comuna del Granito activa.') end
if (...) == 'academia' then
    updateCalendar()
    academy.open(assembly)
elseif (...) == 'leyes' then
    updateCalendar()
    legislation.open(state,dayNumber,voters,welfare.needs,save,assembly)
elseif (...) == 'bienestar' then
    updateCalendar()
    welfare.open(assembly)
elseif (...) == 'textil' then
    local b=dfhack.gui.getSelectedBuilding(true)
    if not b then qerror(enc('Selecciona un taller textil.')) end
    welfare.workshop(b.id,function() end)
elseif (...) == 'sindicatos' then
    updateCalendar()
    council.open(assembly)
elseif (...) == 'fundicion' then
    local b=dfhack.gui.getSelectedBuilding(true)
    if not b then qerror(enc('Selecciona un horno de fundición.')) end
    foundry.open(b.id,function() end)
elseif (...) == 'plan' then
    if state.regime~='commune' then qerror(enc('La comisión se constituye tras proclamar la independencia.')) end
    planner.open(assembly)
elseif (...) == 'reservas' then
    reqscript('comuna-reservas').chooseWorkshop(assembly)
elseif (...) == 'politica' then
    politicalBook.open(voters,assembly)
elseif (...) == 'memoria' then
    updateCalendar()
    memoria.open(state,save,assembly,dfhack.gui.getSelectedCivZone(true))
elseif (...) == 'secretario' then
    updateCalendar()
    supplies.panel(state,chooseCitizen,assembly,planner.open)
else
    assembly()
end
