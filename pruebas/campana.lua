local key = 'comuna_del_granito'
local base = 'comuna_del_granito/scripts_modactive/'
local function scriptEnv()
    return setmetatable({}, {__index=_G})
end
local campaign = scriptEnv()
assert(loadfile(base .. 'internal/comuna/campaign.lua', 't', campaign))()
local state = campaign.newCampaign()
assert(not campaign.openWinter(state, 1, 2))
assert(campaign.openWinter(state, 1, 3))
assert(not campaign.openWinter(state, 1, 3))
assert(not campaign.decide(state, 'other'))
assert(campaign.decide(state, 'local'))
assert(not campaign.decide(state, 'royal_due'))
assert(not campaign.vote(state, 7, 1, 0))
campaign.printEdition(state)
assert(not campaign.vote(state, 7, 0, 0))
assert(campaign.vote(state, 7, 2, 2) and state.regime == 'colony')
assert(not campaign.vote(state, 7, 3, 1))
assert(campaign.vote(state, 8, 3, 1) and state.regime == 'commune')
assert(not campaign.openWinter(state, 2, 3))
assert(not campaign.vote(state, 9, 3, 1))
print('OK: calendario, edicto, empate, nueva convocatoria y mayoria.')

local archives={}
local data, reports, shown, message, day = {}, {}, nil, nil, nil
local currentSite, citizens = 101, {}
local hooks = {onReactionComplete={}}
local function clone(obj)
    if type(obj) ~= 'table' then return obj end
    local copy = {}
    for k, v in pairs(obj) do copy[k] = clone(v) end
    return copy
end
df = {job_skill={LEADERSHIP=0},global={cur_year=100, cur_year_tick=0, cur_season=0}, value_type={COOPERATION=1, TRADITION=2}}
df.unit = {find=function(id)
    for _, unit in ipairs(citizens) do if unit.id == id then return unit end end
end}
SC_MAP_LOADED, SC_MAP_UNLOADED, SC_WORLD_UNLOADED = 2, 3, 1
dfhack = {
    utf2df=function(s) return s end, df2utf=function(s) return s end, onStateChange={},
    isMapLoaded=function() return currentSite ~= nil end,
    world={
        isFortressMode=function() return true end,
        getCurrentSite=function() return currentSite and {id=currentSite} end,
    },
    persistent={
        getSiteData=function(k, default)
            if k==key.."/archivo" then return clone(archives[currentSite] or default) end
            assert(k == key)
            return clone(data[currentSite] or default)
        end,
        saveSiteData=function(k, v)
            if k==key.."/archivo" then archives[currentSite]=clone(v);return end
            assert(k == key and currentSite)
            data[currentSite] = clone(v)
        end,
    },
    gui={showAnnouncement=function(s) table.insert(reports, s) end},
    translation={translateName=function(name) return name end},
    units={
        getNominalSkill=function() return 0 end,
        getCitizens=function(exclude_residents) assert(exclude_residents) return citizens end,
        isAdult=function(unit) return unit.adult end,
        isAlive=function(unit) return not unit.dead end,
        isActive=function(unit) return df.unit.find(unit.id) ~= nil end,
        isCitizen=function(unit) return not unit.visitor end,
        getVisibleName=function(unit) return unit.name or ('Ciudadano ' .. unit.id) end,
    },
}
local deps = {
    ['plugins.eventful']=hooks,
    ['repeat-util']={
        scheduleEvery=function(k, n, unit, fn)
            if k==key..'/ciencia' or k==key..'/turnos' or k==key..'/hornos' or k==key..'/paros' then return end
            assert(k == key and n == 1 and unit == 'days')
            day = fn
            fn()
        end,
        cancel=function(k) if k==key then day=nil end end,
    },
    ['gui.dialogs']={
        showListPrompt=function(title, text, color, rows, selectRow)
            shown = {text=text, rows=rows, selectRow=selectRow}
        end,
        showYesNoPrompt=function(_,_,_,action) action() end,
        showMessage=function(title, text) message = text end,
    },
}
local appointed, acceptAppointment = {}, true
local openedSecretary
local model = scriptEnv()
assert(loadfile(base .. 'internal/comuna/ideologia.lua', 't', model))()
local pop = scriptEnv()
pop.reqscript = function() return model end
assert(loadfile(base .. 'internal/comuna/poblacion.lua', 't', pop))()
function pop.signals(u)
    local coop,trad = table.unpack(u.beliefs)
    local values = {COOPERATION=coop,TRADITION=trad,LOYALTY=trad,POWER=trad/2,LAW=0,
        FAIRNESS=coop/2,INDEPENDENCE=coop/2,HARMONY=0}
    local traits = {}
    for k in pairs(pop.traitNames) do traits[k]=50 end
    return {values=values,traits=traits,mood=3,unmet=0,needs=1,loss=0,comfort=0}
end
local api = {
    ['internal/comuna/exterior_df']={attach=function() return {tick=function() end,close=function() end} end},
    ['internal/comuna/comision']={attach=function() return {open=function() end,tick=function() end,close=function() end} end},
    ['internal/comuna/sindicatos']={attach=function() return {tick=function() end,enforce=function() end} end},
    ['internal/comuna/ciencia']={},
    ['internal/comuna/laboratorio']={attach=function(s)
        s.science={done={}}
        return {daily=function() end,tick=function() end,close=function() end}
    end},
    ['internal/comuna/legislacion']={},
    ['internal/comuna/bienestar']={attach=function() return {tick=function() end} end},
    ['internal/comuna/fundicion']={attach=function() return {tick=function() end,close=function() end} end},
    ['internal/comuna/quinquenio']={},['internal/comuna/economia_df']={stocks=function() return {} end},
    ['internal/comuna/cronista']={observe=function(s,b,d) s.observation={day=d} end},
    ['internal/comuna/graficos']={heading=function(_,text) return text end},
    ['internal/comuna/campaign']=campaign,
    ['internal/comuna/cargo']={rename=function() end, holder=function() return df.unit.find(appointed[currentSite]) end, appoint=function(u)
        if not u or not acceptAppointment then return false end
        appointed[currentSite] = u.id
        return true
    end},
    ['internal/comuna/abastecimiento']={panel=function(s) openedSecretary=s end},
    ['internal/comuna/memoria']={},
    ['internal/comuna/poblacion']=pop,
    ['internal/comuna/ideologia']=model,
    ['internal/comuna/actas_politicas']={},
}
for _,name in ipairs({'constitucion','archivo','tribuna','facciones','hemeroteca','congreso'}) do
    local env=scriptEnv()
    env.reqscript=function(k) return assert(api[k],k) end
    env.require=function(k) return assert(deps[k],k) end
    local k='internal/comuna/'..name
    assert(loadfile(base..k..'.lua','t',env))()
    api[k]=env
end
local function fresh()
    local env = scriptEnv()
    env.reqscript = function(name) return assert(api[name]) end
    env.require = function(name) return assert(deps[name]) end
    env.qerror = error
    local run = assert(loadfile(base .. 'comuna.lua', 't', env))
    return function(as_module)
        env.dfhack_flags = {module=as_module}
        run()
    end
end
local run = fresh()
local function pressChoice(text)
    for i, row in ipairs(shown.rows) do
        if row.text:find(text, 1, true) then
            if shown.selectRow then shown.selectRow(i, row) elseif row.on_select then row.on_select() end
            return
        end
    end
    error('No aparece la opción: ' .. text)
end
local function printJob(code, outputs)
    hooks.onReactionComplete[key]({code=code}, nil, nil, nil, nil, outputs)
end
local function reload(site_id)
    currentSite = nil
    dfhack.onStateChange[key](SC_MAP_UNLOADED)
    assert(not hooks.onReactionComplete[key] and not day and not dfhack.onStateChange[key])
    run = fresh()
    run(true)
    currentSite = site_id
    dfhack.onStateChange[key](SC_MAP_LOADED)
end
run(true)
assert(hooks.onReactionComplete[key] and day)
printJob('MAKE_QUIRE', {1})
printJob('COMUNA_IMPRIMIR_HOJA', {})
assert(data[101].local_editions==0 and not archives[101])
run(false)
pressChoice('Secretaría del partido')
assert(openedSecretary.local_editions == 0)
df.global.cur_season = 3
day()
assert(data[101].petition == 'pending')
local reportCount = #reports
day()
assert(#reports == reportCount)
run(false)
pressChoice('Ceder la siguiente')
assert(data[101].petition == 'royal_due')
reload(101)
printJob('COMUNA_IMPRIMIR_HOJA', {1})
assert(data[101].royal_editions == 1 and data[101].local_editions == 0)
printJob('COMUNA_IMPRIMIR_HOJA', {2})
assert(data[101].royal_editions == 1 and data[101].local_editions == 1)
citizens = {
    {id=1, hist_figure_id=101, adult=true, status={current_soul=true}, beliefs={50,0}},
    {id=2, hist_figure_id=102, adult=true, status={current_soul=true}, beliefs={0,50}},
    {id=3, hist_figure_id=103, adult=false, status={current_soul=true}, beliefs={50,0}},
}
run(false)
pressChoice('Votar la independencia')
assert(message:find('1 por la comuna, 1 por el reino', 1, true))
assert(data[101].regime == 'colony')
run(false)
assert(shown.text:find('próxima estación', 1, true))
df.global.cur_year, df.global.cur_season = 101, 0
citizens[3].adult = true
run(false)
pressChoice('Votar la independencia')
assert(data[101].regime == 'commune' and data[101].yes == 2 and data[101].no == 1)
citizens[3].adult = false
reload(202)
run(false)
assert(shown.text:find('colonia del reino', 1, true) and data[202].last_vote_season == -1)
assert(data[202].politics.profiles.h101 and not data[202].politics.events.independencia)
df.global.cur_season = 3
day()
run(false)
pressChoice('Rechazar el edicto')
assert(data[202].petition == 'local')
reload(101)
run(false)
assert(shown.text:find('Última acta: 2 por la comuna, 1 por el reino.', 1, true))
assert(data[101].winter_year == 100)
print('OK: panel, trabajos de imprenta, ambas opciones, censo, acta y aislamiento entre fortalezas.')

-- A saved 0.1.0 fort with a printed newspaper can start the case immediately.
local old = campaign.newCampaign()
old.local_editions, old.petition = 1, 'royal_due'
data[303] = clone(old)
reload(303)
run(false)
pressChoice('Expediente:')
pressChoice('llamamiento')
assert(data[303].inquiry.status == 'appeal')
reload(303)
printJob('COMUNA_IMPRIMIR_HOJA', {})
printJob('MAKE_QUIRE', {1})
assert(data[303].inquiry.status == 'appeal')
printJob('COMUNA_IMPRIMIR_HOJA', {1})
assert(data[303].royal_editions == 1 and data[303].inquiry.status == 'appeal')
printJob('COMUNA_IMPRIMIR_HOJA', {1})
assert(data[303].inquiry.status == 'public' and data[303].local_editions == 1)
run(false)
pressChoice('Expediente:')
assert(shown.text:find('Un testigo', 1, true))
pressChoice('Volver a la asamblea')
printJob('COMUNA_IMPRIMIR_HOJA', {1})
assert(data[303].local_editions == 2)

data[404] = clone(old)
df.global.cur_year_tick = 334 * 1200
reload(404)
run(false)
pressChoice('Expediente:')
pressChoice('policía secreta')
assert(#shown.rows == 2)
pressChoice('Ciudadano 2')
assert(data[404].inquiry.agent_id == 2)
local missing = table.remove(citizens, 2)
day()
assert(data[404].inquiry == nil)
table.insert(citizens, missing)
run(false)
pressChoice('Expediente:')
pressChoice('policía secreta')
pressChoice('Ciudadano 1')
reload(404)
day()
assert(data[404].inquiry.status == 'investigating')
df.global.cur_year, df.global.cur_season, df.global.cur_year_tick = 102, 0, 0
day()
assert(data[404].inquiry.status == 'investigating')
df.global.cur_year_tick = 1200
day()
assert(data[404].inquiry.status == 'sealed' and data[404].inquiry.agent_name == 'Ciudadano 1')
local count = #reports
day()
assert(#reports == count)
reload(404)
run(false)
pressChoice('Expediente:')
assert(shown.text:find('Informe reservado de Ciudadano 1', 1, true))
assert(data[303].inquiry.status == 'public' and data[101].regime == 'commune')
assert(data[303].politics.events.publico and not data[303].politics.events.reservado)
assert(data[404].politics.events.reservado and not data[404].politics.events.publico)
print('OK: partida anterior, prioridad real, testigos, agente, relevo, cambio de año, expediente persistente y voto.')

data[505] = clone(old)
reload(505)
local function nominate(name)
    run(false)
    pressChoice('Congreso del partido')
    if not data[505].congress or data[505].congress.year~=df.global.cur_year then pressChoice('Convocar el pleno') end
    pressChoice('Presentar una candidatura')
    pressChoice(name)
    pressChoice("Confirmar")
end
appointed[505] = 2
nominate('Ciudadano 1')
assert(data[505].last_nomination.yes == 1 and data[505].last_nomination.no == 1)
assert(appointed[505] == 2)
assert(not data[505].secretariat and not campaign.canNominate(data[505], 408))
df.global.cur_season,df.global.cur_year_tick = 1,84*1200
table.insert(citizens, {id=4, hist_figure_id=104, adult=true, status={current_soul=true}, beliefs={48,2}})
acceptAppointment = false
nominate('Ciudadano 1')
assert(not data[505].secretariat and appointed[505] == 2 and campaign.canNominate(data[505],409))
acceptAppointment = true
nominate('Ciudadano 1')
assert(data[505].secretariat.id == 1 and data[505].last_nomination.yes == 2)
assert(appointed[505] == 1)
run(false)
pressChoice('Congreso del partido')
pressChoice('Encargar un manifiesto')
assert(data[505].secretariat.manifesto == 'queued')
run(false)
pressChoice('Expediente:')
pressChoice('llamamiento')
reload(505)
for _, result in ipairs({'edict','appeal','manifesto','paper'}) do
    printJob('COMUNA_IMPRIMIR_HOJA', {1})
    if result == 'edict' then assert(data[505].royal_editions == 1 and data[505].inquiry.status == 'appeal') end
    if result == 'appeal' then assert(data[505].inquiry.status == 'public' and data[505].secretariat.manifesto == 'queued') end
    if result == 'manifesto' then assert(data[505].secretariat.manifesto == 'printed' and data[505].local_editions == 1) end
    if result == 'paper' then assert(data[505].local_editions == 2) end
end
assert(#archives[505].issues==1 and #archives[101].issues==1 and not archives[202])
assert(not campaign.commissionManifesto(data[505]))
df.global.cur_year, df.global.cur_season = 103, 1
day()
assert(not data[505].secretariat and campaign.canNominate(data[505], 413))
assert(appointed[505] == 1)
nominate('Ciudadano 1')
table.remove(citizens, 1)
day()
assert(not data[505].secretariat and campaign.canNominate(data[505], 413))
print('OK: elecciones, desempate aplazado, manifiesto, prioridades, mandato y vacante.')
