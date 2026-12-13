-- Pesca, ordeño y recipientes de la fortaleza.
--@ module=true

local dialogs = dfhack.screen and dfhack.screen.paintTile and reqscript('internal/comuna/pizarra').forSection('reservas',true) or require('gui.dialogs')
local cargo = reqscript('internal/comuna/cargo')
local enc = dfhack.utf2df
local key = 'comuna_del_granito/recipientes'
local containers = {
    {label='Cubos', item='BUCKET', job='MakeBucket'},
    {label='Barriles', item='BARREL', job='MakeBarrel'},
}

local function stockRule(kind, orderId)
    if not orderId then return end
    for _,order in ipairs(df.global.world.manager_orders.all) do
        if order.id == orderId then
            if order.job_type == df.job_type[kind.job] and order.frequency == df.workquota_frequency_type.Daily
                and order.workshop_id < 0 and order.material_category.wood then
                for _,c in ipairs(order.item_conditions) do
                    if c.item_type == df.item_type[kind.item] and c.compare_type == df.logic_condition_type.LessThan
                        and c.flags1.empty then return c end
                end
            end
            return nil, 'La orden ha cambiado en el gestor. Puedes editarla allí o borrarla para crear otra.'
        end
    end
end

function setContainer(kind, minimum)
    local data = dfhack.persistent.getSiteData(key, {})
    local cond,err = stockRule(kind, data[kind.item])
    if err then return err end
    if cond then
        cond.compare_val = minimum
    elseif minimum > 0 then
        local orderId = df.global.world.manager_orders.manager_order_next_id
        reqscript('workorder').create_orders({{
            id=0, job=kind.job, frequency='Daily', amount_total=1, material_category={'wood'},
            item_conditions={
                {condition='LessThan', value=minimum, item_type=kind.item, flags={'empty'}},
                {condition='AtLeast', value=1, item_type='WOOD'},
            },
        }}, true)
        data[kind.item] = orderId
        dfhack.persistent.saveSiteData(key, data)
    end
end

local function number(title, prompt, default, min, max, accept, cancel, invalid)
    local hint = invalid and ('Escribe un entero entre %d y %d.\n%s'):format(min,max,prompt) or prompt
    dialogs.showInputPrompt(enc(title), enc(hint), COLOR_WHITE, tostring(default), function(value)
        local digits = value:match('^%s*(%d+)%s*$')
        local n = digits and tonumber(digits)
        if n and n >= min and n <= max then return accept(n) end
        number(title,prompt,default,min,max,accept,cancel,true)
    end, cancel)
end

local function fishSettings()
    return dfhack.persistent.getSiteData('autofish', {})
end

local function fishing(back)
    local s = fishSettings()
    number('Pesca', 'Reanudar por debajo de cuántos peces (1 a 99998).\nEscribe 0 para desactivar el control.',
        s.s_minFish or 15,0,99998,function(low)
            if low == 0 then
                if s.enabled then dfhack.run_script('autofish','disable') end
                return back()
            end
            number('Pesca', 'Detener la pesca al alcanzar esta cantidad.', math.max(low+1,s.s_maxFish or 30),
                low+1,99999,function(high)
                    dfhack.run_script('autofish',tostring(high),tostring(low))
                    dfhack.run_script('autofish','enable')
                    back()
                end,back)
        end,back)
end

local function milkSettings()
    return dfhack.persistent.getSiteData('husbandry', {enabled=false,milking=true,shearing=true})
end

local function toggleMilk()
    local s = milkSettings()
    local restoreKey = 'comuna_del_granito/restaurar_esquila'
    if s.enabled and s.milking then
        dfhack.run_script('husbandry','unset','milking')
        if not s.shearing then
            dfhack.run_command('disable','husbandry')
            if dfhack.persistent.getSiteData(restoreKey,false) then
                dfhack.run_script('husbandry','set','shearing')
            end
        end
        dfhack.persistent.saveSiteData(restoreKey,false)
    else
        -- Una ganadería que ya esquila mantiene sus ajustes de esquila y pastoreo.
        if not s.enabled then
            dfhack.persistent.saveSiteData(restoreKey,s.shearing)
            dfhack.run_script('husbandry','unset','shearing')
        end
        dfhack.run_script('husbandry','set','milking')
        if not s.enabled then dfhack.run_command('enable','husbandry') end
    end
end

local function openOrders(notice)
    local site = dfhack.world.getCurrentSite().id
    local gui = require('gui')
    local function step(remaining)
        if not dfhack.isMapLoaded() or not dfhack.world.isFortressMode() or dfhack.world.getCurrentSite().id ~= site then return end
        local scr = dfhack.gui.getDFViewscreen(true)
        if not df.viewscreen_dwarfmodest:is_instance(scr) then return notice('Abre este panel desde la fortaleza.') end
        if dfhack.gui.matchFocusString('dwarfmode/Info/WORK_ORDERS',scr) then return end
        if remaining == 0 then return notice('Cierra la ventana abierta y vuelve a elegir Órdenes manuales.') end
        if dfhack.gui.matchFocusString('dwarfmode/Default',scr) then
            gui.simulateInput(scr,'D_ORDERS')
        else
            gui.simulateInput(scr,'LEAVESCREEN')
        end
        dfhack.timeout(1,'frames',function() step(remaining-1) end)
    end
    step(4)
end

function panel(state, chooseCitizen, leave, openPlan)
    local function refresh() panel(state,chooseCitizen,leave,openPlan) end
    local function notice(text) dialogs.showMessage(enc('Secretaría del partido'),enc(text),COLOR_WHITE,refresh) end
    local choices = {}
    local function add(label,fn) table.insert(choices,{text=enc(label),on_select=fn}) end
    local unit = cargo.holder()
    local name = unit and dfhack.df2utf(dfhack.translation.translateName(dfhack.units.getVisibleName(unit)))
    local elected = state.secretariat and unit and unit.id == state.secretariat.id
    local line = name and ((elected and 'Titular elegido: ' or 'Titular provisional: ') .. name)
        or 'Puesto vacante. Nombra a un ciudadano para que valide las órdenes.'
    if not state.secretariat then
        add(unit and 'Cambiar titular provisional' or 'Nombrar titular provisional',function()
            chooseCitizen('Secretaría provisional','El congreso podrá ratificar o relevar a la persona designada.',
                function(id)
                    if state.justice and not reqscript('internal/comuna/tribunal').eligible(state,id,df.global.cur_year*336+df.global.cur_year_tick//1200) then
                        return notice('Suspensión de cargo vigente.')
                    end
                    if not cargo.appoint(df.unit.find(id)) then return notice('El puesto o la candidatura ya no están disponibles.') end
                    refresh()
                end,refresh)
        end)
    end
    add('Órdenes manuales',function() openOrders(notice) end)
    add('Reservas de cocinas y destiladores',function() reqscript('comuna-reservas').chooseWorkshop(refresh) end)
    add('Casa de los Sindicatos',function() reqscript('comuna').council.open(refresh) end)
    add('Academia de Ciencias',function() reqscript('comuna').academy.open(refresh) end)
    add('Comisariado de Bienestar Social',function() reqscript('comuna').welfare.open(refresh) end)
    if state.regime=='commune' and openPlan then
        add('Comisión Estatal de Planificación',function() openPlan(refresh) end)
    end
    local fish, milk = fishSettings(), milkSettings()
    local fishText = fish.enabled and ('reanudar < %d, parar en %d'):format(fish.s_minFish,fish.s_maxFish) or 'desactivada'
    add('Pesca: ' .. fishText,function() fishing(refresh) end)
    add('Ordeño: ' .. (milk.enabled and milk.milking and 'activado' or 'desactivado'),function()
        toggleMilk()
        refresh()
    end)
    local data = dfhack.persistent.getSiteData(key, {})
    for _,kind in ipairs(containers) do
        local c,err = stockRule(kind,data[kind.item])
        local value = c and c.compare_val or 0
        local status = err and 'ver gestor' or value > 0 and ('mínimo ' .. value) or 'desactivado'
        add(kind.label .. ' vacíos: ' .. status,function()
            if err then return notice(err) end
            number(kind.label .. ' vacíos','¿Cuántos quieres mantener? Escribe 0 para desactivar.',value,0,99999,
                function(n)
                    local errorText = setContainer(kind,n)
                    if errorText then return notice(errorText) end
                    refresh()
                end,refresh)
        end)
    end
    add('Volver a la asamblea',leave)
    dialogs.showListPrompt(enc('Secretaría del partido'),enc(line),COLOR_WHITE,choices,nil,leave)
end
