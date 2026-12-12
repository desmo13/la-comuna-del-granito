-- Desde la raíz del proyecto: lua pruebas/reservas.lua "<ruta a hack/scripts/workorder.lua>"
local nativeScript = arg and arg[1] or os.getenv('DFHACK_WORKORDER')
assert(nativeScript, 'Indica la ruta a workorder.lua de DFHack 53.17-r1.')
local mod = 'comuna_del_granito/scripts_modactive/comuna-reservas.lua'
local function enum(names)
    local t = {}
    for i,k in ipairs(names) do t[k], t[i] = i, k end
    return t
end
local function vector()
    return {insert=function(self, _, item) table.insert(self, item) end}
end
local orders = {all=vector(), manager_order_next_id=90}
local reactions = {}
for _,code in ipairs({'COMUNA_VINO_ENANO','COMUNA_CERVEZA_ENANA','MAKE_MEAD',
        'BREW_DRINK_FROM_PLANT','BREW_DRINK_FROM_PLANT_GROWTH'}) do
    table.insert(reactions, {code=code})
end
local buildings, selected, site = {}, nil, 7
local df = {
    building_type=enum({'Workshop'}), workshop_type=enum({'Kitchen','Still','Other'}),
    job_type=enum({'PrepareMeal','CustomReaction'}), item_type=enum({'FOOD','DRINK','PLANT','PLANT_GROWTH','LIQUID_MISC'}),
    logic_condition_type=enum({'AtLeast','LessThan'}), workquota_frequency_type=enum({'Daily','OneTime'}),
    building={find=function(id) return buildings[id] end},
    global={world={manager_orders=orders, raws={reactions={reactions=reactions}}}},
    manager_order={new=function() return {item_conditions=vector(),mat_index=-1} end},
    manager_order_condition_item={new=function()
        return {mat_type=0, mat_index=-1, flags1={unrotten=false, cookable=false, solid=false},
            flags2={empty=false, food_storage=false}, flags3={}}
    end},
}
local function building(id, kind)
    local b = {id=id, stage=1, getType=function() return df.building_type.Workshop end,
        getSubtype=function() return df.workshop_type[kind] end,
        getMaxBuildStage=function() return 1 end, getBuildStage=function(self) return self.stage end}
    buildings[id] = b
    return b
end
local materials = {}
for i,material in ipairs({'PLANT_MAT:MUSHROOM_HELMET_PLUMP:DRINK','PLANT_MAT:MUSHROOM_HELMET_PLUMP:STRUCTURAL',
        'PLANT_MAT:GRASS_WHEAT_CAVE:DRINK','PLANT_MAT:GRASS_WHEAT_CAVE:STRUCTURAL','CREATURE_MAT:HONEY_BEE:MEAD',
        'CREATURE_MAT:HONEY_BEE:HONEY'}) do materials[material]={type=20+i,index=100+i} end
local siteData = {}
local dfhack = {utf2df=function(s) return s end, isMapLoaded=function() return true end,
    world={isFortressMode=function() return true end, getCurrentSite=function() return {id=site} end},
    gui={getSelectedBuilding=function() return selected end}, matinfo={find=function(s) return materials[s] end},
    with_onerror=function(_,fn) return fn() end, persistent={
        getSiteData=function(key, default) return (siteData[site] or {})[key] or default end,
        saveSiteData=function(key, data) siteData[site] = siteData[site] or {}; siteData[site][key] = data end,
    },
}
local last, click, attrs
local dialogs = {
    showListPrompt=function(_,_,_,choices,_,back) last={choices=choices,back=back} end,
    showInputPrompt=function(_,prompt,_,initial,submit) last={prompt=prompt,initial=initial,submit=submit} end,
    showMessage=function(_,text) last={message=text} end,
}
local function env(t) return setmetatable(t, {__index=_G}) end
local shared = {df=df, dfhack=dfhack, dfhack_flags={module=true}, qerror=error}
local workorder = env({require=function(module)
    if module == 'json' then return {} end
    assert(module == 'utils')
    return {invert=function(values)
        local t = {}
        for i,k in ipairs(values) do t[k] = i end
        return t
    end}
end})
for k,v in pairs(shared) do workorder[k]=v end
assert(loadfile(nativeScript,'t',workorder))()
local function loadOverlay()
    local api = env({reqscript=function(name) assert(name=='workorder'); return workorder end,
        defclass=function() return {ATTRS=function(t) attrs=t end} end,
        require=function(name)
            if name=='gui.dialogs' then return dialogs end
            if name=='plugins.overlay' then return {OverlayWidget={}} end
            assert(name=='gui.widgets')
            return {BannerPanel=function(t) return t end, HotkeyLabel=function(t) click=t.on_activate; return t end}
        end})
    for k,v in pairs(shared) do api[k]=v end
    assert(loadfile(mod,'t',api))()
    api.OVERLAY_WIDGETS.reservas.init({addviews=function() end})
    assert(attrs.default_enabled and #attrs.viewscreens==2)
    return api
end
local function choose(name)
    click()
    for _,choice in ipairs(last.choices) do
        if choice.text:sub(1,#name)==name then choice.on_select(); return choice.text end
    end
    error('Falta la receta ' .. name)
end
local function supply(name, value)
    choose(name)
    last.submit(tostring(value))
    assert(last.message)
end
local kitchen = building(11,'Kitchen')
local still = building(12,'Still')
local other = building(13,'Still')
loadOverlay()
assert(not attrs.visible())
selected=kitchen
kitchen.stage=0
assert(not attrs.visible())
kitchen.stage=1
assert(attrs.visible())
choose('Comida sencilla')
for _,bad in ipairs({'', '-1', '3.2','1e2','nan','100000'}) do
    last.submit(bad)
    assert(last.submit and #orders.all==0)
end
last.submit(' 30 ')
local meal=orders.all[1]
assert(meal.id==90 and meal.workshop_id==11 and meal.mat_type==2 and meal.amount_total==1 and meal.amount_left==1)
assert(meal.frequency==df.workquota_frequency_type.Daily and meal.job_type==df.job_type.PrepareMeal)
local limit = meal.item_conditions[1]
assert(limit.item_type==df.item_type.FOOD and limit.compare_type==df.logic_condition_type.LessThan)
assert(limit.compare_val==30 and limit.flags1.unrotten and meal.item_conditions[3].compare_val==2)
assert(choose('Comida sencilla'):find('mínimo 30') and last.initial=='30')
click() -- Cancelar la edición volviendo a abrir el panel.
assert(limit.compare_val==30)
supply('Comida sencilla',45)
supply('Comida sencilla',0)
assert(#orders.all==1 and limit.compare_val==0)
supply('Comida sencilla',10)
supply('Comida elaborada',25)
supply('Comida suntuosa',50)
assert(#orders.all==3 and orders.all[2].mat_type==3 and orders.all[3].mat_type==4)

selected=still
supply('Vino enano',50)
local wine=orders.all[4]
assert(wine.workshop_id==12 and wine.reaction_name=='COMUNA_VINO_ENANO')
assert(wine.item_conditions[1].item_type==df.item_type.DRINK and wine.item_conditions[1].mat_type==21)
assert(wine.item_conditions[2].flags2.empty and wine.item_conditions[2].flags2.food_storage)
assert(wine.item_conditions[3].mat_type==22 and wine.item_conditions[3].item_type==df.item_type.PLANT)
supply('Cerveza enana',40)
supply('Hidromiel',20)
supply('Bebida de plantas',70)
supply('Bebida de fruta',80)
assert(orders.all[5].item_conditions[1].mat_type==23 and orders.all[5].item_conditions[3].mat_type==24)
assert(orders.all[6].item_conditions[1].mat_type==25 and orders.all[6].item_conditions[3].mat_type==26)
assert(orders.all[7].item_conditions[1].mat_index==-1 and orders.all[7].item_conditions[3].has_material_reaction_product=='DRINK_MAT')
assert(orders.all[8].item_conditions[3].item_type==df.item_type.PLANT_GROWTH)
loadOverlay()
assert(choose('Vino enano'):find('mínimo 50'))
selected=other
assert(choose('Vino enano'):find('desactivada'))
supply('Vino enano',17)
assert(#orders.all==9 and orders.all[9].workshop_id==13)
selected=still
choose('Cerveza enana')
buildings[12]=nil
last.submit('77')
assert(last.message:find('disponible') and orders.all[5].item_conditions[1].compare_val==40)
buildings[12]=still
choose('Vino enano')
site=8
last.submit('19')
assert(last.message:find('disponible') and choose('Vino enano'):find('desactivada'))
site=7
wine.frequency=df.workquota_frequency_type.OneTime
assert(choose('Vino enano'):find('ver gestor') and last.message and #orders.all==9)
table.remove(orders.all,4)
supply('Vino enano',67)
assert(#orders.all==9 and orders.all[9].id==99 and orders.all[9].item_conditions[1].compare_val==67)
table.remove(reactions,1)
click()
assert(#last.choices==4)
selected=nil
click()
assert(last.message:find('Selecciona'))
print('OK: ocho recetas, órdenes nativas de DFHack, mínimos, pausa, cambios manuales y aislamiento por taller y fortaleza.')
local production=loadOverlay()
df.global.world.buildings={all={still,other,kitchen}}
for _,b in ipairs(df.global.world.buildings.all) do b.centerx,b.centery,b.z=b.id,15,2 end
other.stage=0
production.chooseWorkshop()
assert(#last.choices==2 and last.choices[1].text:find('Cocina #11'))
last.choices[1].on_select()
assert(last.choices[1].text:find('Comida sencilla'))
last.back()
assert(#last.choices==2 and last.choices[2].text:find('Destilería #12'))
still.stage=0
last.choices[2].on_select()
assert(last.message:find('disponible'))
still.stage,other.stage=1,1
local previous=#orders.all
local meal=production.planBatch(11,'campo')
workorder.create_orders({meal},true)
local brew=production.planBatch(12,'bebidas')
workorder.create_orders({brew},true)
assert(#orders.all==previous+2 and orders.all[previous+1].frequency==df.workquota_frequency_type.OneTime)
assert(orders.all[previous+1].mat_type==2 and #orders.all[previous+1].item_conditions==2)
local planBrew=orders.all[previous+2]
assert(planBrew.reaction_name=='BREW_DRINK_FROM_PLANT' and planBrew.item_conditions[1].flags2.empty)
assert(planBrew.item_conditions[2].has_material_reaction_product=='DRINK_MAT' and limit.compare_val==10)
print('OK: las tandas del plan conservan los requisitos nativos y los mínimos de los talleres.')
