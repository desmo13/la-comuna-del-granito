-- Configura las reservas de la cocina o destilería seleccionada.
--@ module=true

local dialogs = dfhack.screen and dfhack.screen.paintTile and reqscript('internal/comuna/pizarra').forSection('reservas',true) or require('gui.dialogs')
local widgets = require('gui.widgets')
local overlay = require('plugins.overlay')
local function enc(s) return (s:gsub('[^\n]+',dfhack.utf2df)) end
local key = 'comuna_del_granito/reservas'

local recipes = {
    Kitchen = {
        {name='Comida sencilla', ingredients=2},
        {name='Comida elaborada', ingredients=3},
        {name='Comida suntuosa', ingredients=4},
    },
    Still = {
        {name='Vino enano', reaction='COMUNA_VINO_ENANO', plant='MUSHROOM_HELMET_PLUMP'},
        {name='Cerveza enana', reaction='COMUNA_CERVEZA_ENANA', plant='GRASS_WHEAT_CAVE'},
        {name='Hidromiel', reaction='MAKE_MEAD', material='CREATURE_MAT:HONEY_BEE:MEAD'},
        {name='Bebida de plantas', reaction='BREW_DRINK_FROM_PLANT', input='PLANT'},
        {name='Bebida de fruta', reaction='BREW_DRINK_FROM_PLANT_GROWTH', input='PLANT_GROWTH'},
    },
}

local function productMaterial(recipe)
    if recipe.plant then return 'PLANT_MAT:' .. recipe.plant .. ':DRINK' end
    return recipe.material
end

local function workshopKind(building)
    if not building or building:getType() ~= df.building_type.Workshop
        or building:getBuildStage() ~= building:getMaxBuildStage() then return end
    local kind = df.workshop_type[building:getSubtype()]
    if recipes[kind] then return kind end
end

local function siteId()
    if dfhack.isMapLoaded() and dfhack.world.isFortressMode() then
        local site = dfhack.world.getCurrentSite()
        return site and site.id
    end
end

local function recipeKey(recipe)
    return recipe.reaction or ('comida_' .. recipe.ingredients)
end

local function orderSpec(id, recipe, minimum)
    local stock = {condition='LessThan', value=minimum, flags={'unrotten'},
        item_type=recipe.ingredients and 'FOOD' or 'DRINK', material=productMaterial(recipe)}
    local conditions = {stock}
    if recipe.ingredients then
        table.insert(conditions, {condition='AtLeast', value=1, flags={'unrotten','cookable','solid'}})
        table.insert(conditions, {condition='AtLeast', value=recipe.ingredients, flags={'unrotten','cookable'}})
    else
        table.insert(conditions, {condition='AtLeast', value=1, flags={'empty','food_storage'}})
        local input = {condition='AtLeast', value=1, flags={'unrotten'}}
        if recipe.plant then
            input.item_type = 'PLANT'
            input.material = 'PLANT_MAT:' .. recipe.plant .. ':STRUCTURAL'
        elseif recipe.input then
            input.item_type = recipe.input
            input.reaction_product = 'DRINK_MAT'
        else
            input.item_type = 'LIQUID_MISC'
            input.material = 'CREATURE_MAT:HONEY_BEE:HONEY'
        end
        table.insert(conditions, input)
    end
    return {id=0, workshop_id=id, job=recipe.ingredients and 'PrepareMeal' or 'CustomReaction',
        meal_ingredients=recipe.ingredients, reaction=recipe.reaction,
        frequency='Daily', amount_total=1, item_conditions=conditions}
end

-- Solo se edita la condición de existencias de una orden que creó este taller.
-- La comisión pide una sola tanda con los mismos requisitos de ingredientes.
function planBatch(workshopId,sector)
    local recipe=sector=='campo' and recipes.Kitchen[1] or recipes.Still[4]
    local spec=orderSpec(workshopId,recipe,1)
    table.remove(spec.item_conditions,1)
    spec.frequency='OneTime'
    return spec
end

local function stockCondition(orderId, id, recipe)
    if not orderId then return end
    for _,order in ipairs(df.global.world.manager_orders.all) do
        if order.id == orderId and order.workshop_id == id then
            local matches = recipe.ingredients and order.job_type == df.job_type.PrepareMeal
                and order.mat_type == recipe.ingredients
                or recipe.reaction and order.job_type == df.job_type.CustomReaction
                and order.reaction_name == recipe.reaction
            if not matches or order.frequency ~= df.workquota_frequency_type.Daily then return nil, true end
            local material = productMaterial(recipe)
            local mat = material and dfhack.matinfo.find(material)
            local itemType = recipe.ingredients and df.item_type.FOOD or df.item_type.DRINK
            for _,condition in ipairs(order.item_conditions) do
                if condition.compare_type == df.logic_condition_type.LessThan and condition.item_type == itemType
                    and (not material and condition.mat_index == -1 and (condition.mat_type == -1 or condition.mat_type == 0)
                        or mat and mat.type == condition.mat_type
                        and mat.index == condition.mat_index) then return condition end
            end
            return nil, true
        end
    end
end

local function message(text,back)
    dialogs.showMessage('Reservas del taller', enc(text), COLOR_WHITE,back)
end

local function saveRule(site, id, kind, recipe, minimum,back)
    if siteId() ~= site or workshopKind(df.building.find(id)) ~= kind then
        message('Este taller ya no está disponible.')
        return
    end
    local data = dfhack.persistent.getSiteData(key, {})
    local rules = data[tostring(id)] or {}
    local code = recipeKey(recipe)
    local condition, changed = stockCondition(rules[code], id, recipe)
    if changed then
        message('La orden se ha modificado en el gestor. Puedes editarla allí o borrarla para crear otra aquí.',back)
        return
    elseif condition then
        condition.compare_val = minimum
    elseif minimum > 0 then
        local orders = df.global.world.manager_orders
        local nextId = orders.manager_order_next_id
        reqscript('workorder').create_orders({orderSpec(id, recipe, minimum)}, true)
        rules[code] = nextId
        data[tostring(id)] = rules
        dfhack.persistent.saveSiteData(key, data)
    end
    message(minimum == 0 and 'Reserva desactivada. Una tanda ya encargada puede terminar.'
        or ('Reserva guardada. El taller encargará ' .. recipe.name:lower()
            .. ' cuando las existencias bajen de ' .. minimum .. '.'),back)
end

local function askMinimum(site, id, kind, recipe, current,back)
    local stock = recipe.ingredients and 'todos los platos preparados'
        or productMaterial(recipe) and recipe.name:lower() or 'todas las bebidas'
    local prompt = ('Existencias de %s.\nMínimo de 1 a 99999. Escribe 0 para desactivar.'):format(stock)
    local function ask(hint, initial)
        dialogs.showInputPrompt(enc(recipe.name), enc(hint), COLOR_WHITE, initial, function(value)
            local digits = value:match('^%s*(%d+)%s*$')
            local minimum = digits and tonumber(digits)
            if not minimum or minimum > 99999 then
                ask('Introduce un número entero entre 0 y 99999.\n' .. prompt, '')
                return
            end
            saveRule(site, id, kind, recipe, minimum,back)
        end,back)
    end
    ask(prompt, current and tostring(current) or '')
end

local function openPanel(building,back)
    local site = siteId()
    local b = site and (building or dfhack.gui.getSelectedBuilding(true))
    local kind = workshopKind(b)
    if not kind then
        message('Selecciona una cocina o una destilería terminada.')
        return
    end
    local id = b.id
    local function refresh()
        if siteId()~=site then return end
        local live=df.building.find(id)
        if workshopKind(live)==kind then openPanel(live,back)
        elseif back then back() end
    end
    local data = dfhack.persistent.getSiteData(key, {})
    local rules = data[tostring(id)] or {}
    local available = {}
    for _,r in ipairs(df.global.world.raws.reactions.reactions) do available[r.code] = true end
    local choices = {}
    for _,recipe in ipairs(recipes[kind]) do
        if not recipe.reaction or available[recipe.reaction] then
            local condition, changed = stockCondition(rules[recipeKey(recipe)], id, recipe)
            local minimum = condition and condition.compare_val
            local status = changed and 'ver gestor' or minimum and minimum > 0 and ('mínimo ' .. minimum) or 'desactivada'
            table.insert(choices, {text=enc(recipe.name .. '  (' .. status .. ')'), on_select=function()
                if changed then message('Esta orden se ha modificado. Revísala en el gestor de órdenes.',refresh)
                else askMinimum(site, id, kind, recipe, minimum,refresh) end
            end})
        end
    end
    dialogs.showListPrompt(enc(kind == 'Kitchen' and 'Reservas de cocina' or 'Reservas de destilería'),
        enc(('Taller %d. Elige la receta que quieres reponer.'):format(id)), COLOR_WHITE, choices,nil,back)
end

function chooseWorkshop(back)
    local site=siteId()
    if not site then return end
    local function refresh() chooseWorkshop(back) end
    local choices={}
    for _,building in ipairs(df.global.world.buildings.all) do
        local kind=workshopKind(building)
        if kind then
            local id=building.id
            local label=kind=='Kitchen' and 'Cocina' or 'Destilería'
            if building.name and building.name~='' then label=label..' · '..dfhack.df2utf(building.name) end
            local text=('%s #%d   (x %d, y %d, z %d)'):format(label,id,building.centerx,building.centery,building.z)
            table.insert(choices,{text=enc(text),on_select=function()
                if siteId()~=site then return end
                local live=df.building.find(id)
                if workshopKind(live)~=kind then return message('El taller ya no está disponible.',refresh) end
                openPanel(live,refresh)
            end})
        end
    end
    if #choices==0 then return message('Termina una cocina o destilería para configurar sus reservas.',back) end
    table.sort(choices,function(a,b) return a.text<b.text end)
    dialogs.showListPrompt('Reservas de talleres',enc('Elige dónde reponer comida o bebida.'),
        COLOR_WHITE,choices,nil,back,nil,#choices>8)
end

ReservasOverlay = defclass(ReservasOverlay, overlay.OverlayWidget)
ReservasOverlay.ATTRS {
    desc=enc('Configura las reservas de la cocina o la destilería seleccionada.'),
    default_enabled=true, default_pos={x=2, y=-5}, frame={w=31, h=4},
    viewscreens={'dwarfmode/ViewSheets/BUILDING/Workshop/Kitchen','dwarfmode/ViewSheets/BUILDING/Workshop/Still'},
    visible=function() return workshopKind(dfhack.gui.getSelectedBuilding(true)) ~= nil end,
}

function ReservasOverlay:init()
    if widgets.Panel and dfhack.screen.inGraphicsMode() then
        local gui=require('gui')
        local art=reqscript('internal/comuna/graficos')
        self:addviews{widgets.Panel{frame={l=0,r=0,h=4},frame_style=gui.INTERIOR_FRAME,frame_background=gui.CLEAR_PEN,
            on_render=function(dc)
                art.paint(dc,'reservas',0,0)
                local b=dfhack.gui.getSelectedBuilding(true)
                if b then dc:seek(6,1):string('Taller '..b.id,COLOR_BROWN) end
            end,subviews={widgets.HotkeyLabel{frame={l=6,t=0},key='CUSTOM_CTRL_R',label='Reservas',on_activate=function() openPanel() end}}}}
        return
    end
    self:addviews{widgets.BannerPanel{frame={l=0, r=0, h=1}, subviews={
        widgets.HotkeyLabel{frame={l=1}, key='CUSTOM_CTRL_R', label='Reservas', on_activate=function() openPanel() end},
    }}}
end

OVERLAY_WIDGETS = {reservas=ReservasOverlay}

if not dfhack_flags.module then openPanel() end
