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
local dialogs = dfhack.screen and dfhack.screen.paintTile and reqscript('internal/comuna/pizarra').forSection('actas',false) or require('gui.dialogs')
local key = 'comuna_del_granito'
local archiveKey=key..'/archivo'
local context
local diplomacy=reqscript('internal/comuna/exterior_df')
local history=reqscript('internal/comuna/archivo')
local library=reqscript('internal/comuna/hemeroteca')
local groups=reqscript('internal/comuna/facciones')
local congress=reqscript('internal/comuna/congreso')
local chronicler=reqscript('internal/comuna/cronista')
local ui=reqscript('internal/comuna/tribuna')
local function enc(text)
    return (text:gsub('[^\n]+',dfhack.utf2df))
end

local function site()
    if dfhack.isMapLoaded() and dfhack.world.isFortressMode() then
        return dfhack.world.getCurrentSite()
    end
end

local function save()
    history.sync(book,state)
    if book.dirty then
        book.dirty=nil
        dfhack.persistent.saveSiteData(archiveKey,book)
    end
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
    local day=dayNumber()
    ui.identify(roll)
    council.tick(roll)
    local justice,board,priority
    if state.regime=='commune' and state.charter then
        justice=reqscript('internal/comuna/justicia_df')
        board=justice.context(context(),roll)
        priority=function(queue,free) return reqscript('internal/comuna/control').priority(board,queue,free) end
    end
    local rows=welfare.tick(priority)
    local stock=foreign.tick(roll,rows)
    if not state.observation or state.observation.day<day then
        stock=stock or economy.stocks()
        chronicler.observe(state,book,day,stock)
    end
    if df.global.plotinfo and df.global.plotinfo.invasions and (not state.defense or state.defense.last~=day) then
        reqscript('internal/comuna/defensa_df').daily(context(),roll,stock)
        save()
    end
    academy.daily(roll,stock)
    if board and board.d.last~=day then
        groups.organize(state,roll,day)
        if not rows then rows=reqscript('internal/comuna/bienestar_df').census(state.welfare,day) end
        justice.daily(board,rows)
        save()
    end
    if planner then planner.tick(stock) end
    if stock or not state.factions then
        groups.organize(state,roll,day)
        if state.local_editions>0 and state.congressNotice~=day//336 then
            state.congressNotice=day//336
            announce('Se puede convocar el congreso anual desde el libro de actas.')
        end
        save()
    end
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
        local outgoing=state.secretariat
        local titular = currentAgent(outgoing.id)
        local message = campaign.reviewMandate(state, seasonId(), titular and dfhack.units.isAlive(titular))
        if message then
            history.add(book,day,'gobierno','Termina el mandato de '..outgoing.name,message,{history.person(outgoing)})
            save()
            announce(message)
        elseif titular and not (state.justice and state.justice.barred[tostring(titular.id)]) then
            cargo.appoint(titular)
        end
    end
    if board then justice.substitute(board,save) end
    return roll
end

local function printed(reaction, product, worker, inputs, reagents, outputs)
    if reaction.code ~= 'COMUNA_IMPRIMIR_HOJA' or #outputs == 0 then return end
    local roll=updateCalendar()
    local message, event = campaign.printEdition(state,dayNumber())
    if event=='prensa' then
        local authors=ui.identify(roll)
        history.issue(book,state,dayNumber(),authors[state.editor] or worker and authors[worker.id],roll)
    end
    voters(event)
    save()
    announce(message)
end

local function attach()
    local current = site()
    if not current or attached_site == current.id then return end
    state = dfhack.persistent.getSiteData(key, campaign.newCampaign())
    book=dfhack.persistent.getSiteData(archiveKey,history.new())
    attached_site = current.id
    council=unions.attach(state,dayNumber,save,function(message,kind,k,g,v)
        announce(message)
        if not kind then return end
        local title=reqscript('internal/comuna/consejos').names[k]
        local body=message
        if v then
            body=v.name..' presenta una herida nueva sin atacante ni síndrome tras actividad laboral reciente. La causa no está confirmada.'
            title=message
        else
            local claim=g.claim
            local subject=claim and claim.project and science.projects[claim.project]
            body=message..' Afiliados: '..#g.members..'.'..(subject and ' Proyecto: '..subject.name..'.' or '')
            title=title..' · '..(kind=='huelga' and (g.stop and 'Comienza la huelga' or 'Fin de la huelga')
                or claim and claim.start==dayNumber() and 'Nueva reivindicación' or 'Reivindicación satisfecha')
        end
        history.add(book,dayNumber(),kind,title,body,v and {history.person(v)} or {})
    end)
    foundry=smelters.attach(state,dayNumber)
    welfare=welfareModule.attach(state,dayNumber,save)
    planner=commission.attach(state,dayNumber,save,function(plan,report,day)
        population.census(state,day,function() end,'balance_plan',function(p,u)
            return planModel.impact(p,economy.occupation(u),report,plan)
        end)
    end,announce,foundry.managed,function(day,plan,previous,current)
        if history.supplyReport(book,day,plan.number,planModel.sectors,previous,current) then save() end
    end)
    academy=research.attach(state,dayNumber,save,announce,function(p,record)
        history.discovery(book,p,record)
        if planner then planner.discovery(p.key,record.day) end
        population.census(state,record.day,function() end,'ciencia_'..p.key,function(profile)
            if science.preferences[profile.ideology]==p.branch then return 2+profile.conviction/20 end
        end)
    end)
    foreign=diplomacy.attach(context())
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
        if foreign then foreign.close();foreign=nil end
        council,welfare=nil,nil
        if planner then planner.close(); planner=nil end
        eventful.onReactionComplete[key] = nil
        state, attached_site, book = nil, nil, nil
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

context=function()
    local ctx={state=state,book=book,day=dayNumber,save=save,voters=voters,choose=chooseCitizen,announce=announce,scan=function() foreign.scan() end}
    function ctx.defense(tab,back,id) reqscript('internal/comuna/defensa').open(ctx,tab,back,id) end
    function ctx.audit() return planner.audit() end
    function ctx.justice(tab,back,id)
        if not state.charter or state.regime~='commune' then
            return dialogs.showMessage('Tribunal Popular',enc('Proclama la independencia y aprueba una constitución para abrir las instituciones de justicia.'),COLOR_WHITE,back)
        end
        reqscript('internal/comuna/audiencia').open(ctx,tab,back,id)
    end
    function ctx.profile(v,back) politicalBook.sheet(v,ui.name(v.unit),back,ctx) end
    function ctx.history(back) library.open(ctx,back) end
    function ctx.memory(back,hf) memoria.open(state,save,back,nil,ctx,hf) end
    function ctx.laws(back) legislation.open(state,dayNumber,voters,welfare.needs,save,back) end
    return ctx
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
        if state.charter then
            add('Tribunal Popular',function() context().justice(1,assembly) end)
            add('Comisión de Control Obrero',function() context().justice(3,assembly) end)
            add('Administración pública',function() context().justice(4,assembly) end)
            if state.justice and state.justice.pending.kind then
                add('Crisis · '..reqscript('internal/comuna/crisis').titles[state.justice.pending.kind],function() context().justice(5,assembly) end)
            end
        end
        add('Comisión Estatal de Planificación',function() planner.open(assembly) end)
    end
    add('Comisariado de Defensa',function() context().defense(1,assembly) end)
    add('Comisariado de Asuntos Exteriores',function() foreign.open(1,assembly) end)
    add('Comercio exterior y caravanas',function() foreign.open(2,assembly) end)
    add('Acogida y ciudadanía',function() foreign.open(3,assembly) end)
    add('Academia de Ciencias',function() academy.open(assembly) end)
    add('Comisariado de Bienestar Social',function() welfare.open(assembly) end)
    add('Reservas de cocinas y destiladores',function() reqscript('comuna-reservas').chooseWorkshop(assembly) end)
    add('Estado político de la población', function() politicalBook.open(voters,assembly,context()) end)
    add('Casa de los Sindicatos',function() council.open(assembly) end)
    add('Casa de la Memoria', function() context().memory(assembly) end)
    add('La Voz del Granito',function() library.press(context(),assembly) end)
    add('Archivo histórico de la república',function() library.open(context(),assembly) end)
    add('Facciones políticas',function() congress.open(context(),assembly,true) end)
    add('Congreso del partido',function() congress.open(context(),assembly) end)
    if campaign.inquiryStatus(state) ~= 'unavailable' then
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
                history.add(book,dayNumber(),'gobierno',state.regime=='commune' and 'Independencia de la comuna' or 'Continúa el gobierno real',lineOfVotes(ballotYes,ballotNo))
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
    if dialogs.assembly then return dialogs.assembly(lines,choices) end
    dialogs.showListPrompt('La Comuna del Granito', enc(table.concat(lines, '\n')),
        COLOR_WHITE, choices)
end

attach()
if dfhack_flags.module then return end
if not attached_site then qerror('Abre una fortaleza con La Comuna del Granito activa.') end
local offices={exterior=1,comercio=2,acogida=3}
local benches={tribunal=1,justicia=2,control=3,administracion=4,crisis=5}
local military={socorro=3,defensa=1,escuadras=2,intendencia=3,refugios=4,veteranos=5}
if military[(...)] then
    updateCalendar()
    context().defense(military[(...)],assembly,(...)=='socorro' and 'socorro' or nil)
elseif benches[(...)] then
    updateCalendar()
    context().justice(benches[(...)],assembly)
elseif offices[(...)] then
    updateCalendar()
    foreign.open(offices[(...)],assembly)
elseif (...)=='prensa' or (...)=='archivo' or (...)=='congreso' or (...)=='facciones' then
    updateCalendar()
    if (...)=='prensa' then library.press(context(),assembly)
    elseif (...)=='archivo' then library.open(context(),assembly)
    else congress.open(context(),assembly,(...)=='facciones') end
elseif (...) == 'academia' then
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
    updateCalendar()
    politicalBook.open(voters,assembly,context())
elseif (...) == 'memoria' then
    updateCalendar()
    memoria.open(state,save,assembly,dfhack.gui.getSelectedCivZone(true),context())
elseif (...) == 'secretario' then
    updateCalendar()
    supplies.panel(state,chooseCitizen,assembly,planner.open)
else
    assembly()
end
