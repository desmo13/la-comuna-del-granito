--@ module=true
local model=reqscript('internal/comuna/textiles')
local economy=reqscript('internal/comuna/economia_df')
local art=reqscript('internal/comuna/graficos')
local dialogs=dfhack.screen and dfhack.screen.paintTile and reqscript('internal/comuna/pizarra').forSection('textil',true) or require('gui.dialogs')
local function enc(s) return (s:gsub('[^\n]+',dfhack.utf2df)) end

function kind(b)
    if not b or b:getType()~=df.building_type.Workshop then return end
    local k=df.workshop_type[b:getSubtype()]
    if model.stages[k] then return k end
end
local function clothing(item,k)
    local def=dfhack.items.getSubtypeDef(item:getType(),item:getSubtype())
    return def and def.armorlevel==0 and def.id~='ITEM_SHOES_SOCKS'
        and def.id~='ITEM_ARMOR_CLOAK' and def.id~='ITEM_ARMOR_CAPE'
end
function worn(u)
    local good,wear={ARMOR=0,PANTS=0,SHOES=0},0
    for _,v in ipairs(u.inventory) do
        if v.mode==df.inv_item_role_type.Worn then
            local item=v.item
            local k=df.item_type[item:getType()]
            if good[k] and clothing(item,k) then
                if item:getWear()>=2 then wear=wear+1 else good[k]=good[k]+1 end
            end
        end
    end
    local missing=math.max(0,1-good.ARMOR)+math.max(0,1-good.PANTS)+math.max(0,2-good.SHOES)
    return good,missing,wear
end
local function fiber(item)
    local mat=dfhack.matinfo.decode(item)
    if not mat then return end
    local f=mat.material.flags
    if f.THREAD_PLANT then return 'cloth' elseif f.YARN then return 'yarn' elseif f.SILK then return 'silk' end
end
function stock()
    local items=df.global.world.items.other
    local s={plants=0,wool=0,thread={cloth=0,yarn=0,silk=0},fabric={cloth=0,yarn=0,silk=0}}
    for _,i in ipairs(items.PLANT) do
        if economy.accessible(i) then
            local m=dfhack.matinfo.decode(i)
            if m and m.plant and m.plant.flags.THREAD then s.plants=s.plants+i:getStackSize() end
        end
    end
    for _,i in ipairs(items.CORPSEPIECE) do
        if i.corpse_flags.hair_wool and economy.accessible(i) then s.wool=s.wool+1 end
    end
    for _,typ in ipairs{'THREAD','CLOTH'} do
        local dest=typ=='THREAD' and s.thread or s.fabric
        local size=typ=='THREAD' and 15000 or 10000
        for _,i in ipairs(items[typ]) do
            if not i.flags.spider_web and i:getDimension()>=size and economy.accessible(i) then
                local k=fiber(i)
                if k then dest[k]=dest[k]+i:getDimension()//size end
            end
        end
    end
    for _,g in ipairs(model.garments) do
        local n=0
        for _,i in ipairs(items[g.key]) do
            if i:getWear()<2 and (i.maker_race<0 or i.maker_race==df.global.plotinfo.race_id)
                and economy.accessible(i) and clothing(i,g.key) then n=n+1 end
        end
        s[g.key]=n
    end
    return s
end

function dispatch(cfg,rows)
    local shops={}
    for _,b in ipairs(df.global.world.buildings.all) do
        local k=kind(b)
        if k and model.enabled(cfg,b.id) and b:getBuildStage()==b:getMaxBuildStage() then
            shops[#shops+1]={id=b.id,kind=k,busy=#b.jobs>0}
        end
    end
    if #shops==0 then return end
    local busy={}
    local function mark(job)
        local k=df.job_type[job.job_type]
        if k then busy[k]=true end
    end
    for _,o in ipairs(df.global.world.manager_orders.all) do
        mark(o)
        for _,f in ipairs(shops) do if f.id==o.workshop_id then f.busy=true end end
    end
    for _,j in require('utils').listpairs(df.global.world.jobs.list) do mark(j) end
    cfg.status=model.schedule(cfg,model.requirements(rows),stock(),shops,busy,function(order)
        local ok,err=pcall(reqscript('workorder').create_orders,{order},true)
        if not ok then dfhack.printerr(err) end
        return ok
    end)
end
function open(cfg,id,rows,save,back)
    local b=df.building.find(id)
    local k=kind(b)
    if not k or b:getBuildStage()~=b:getMaxBuildStage() then
        return dialogs.showMessage(enc('Producción automática'),'Termina primero el taller.',COLOR_WHITE,back)
    end
    local function refresh() open(cfg,id,rows,save,back) end
    local key=tostring(id)
    local need,s=model.requirements(rows),stock()
    local active=model.enabled(cfg,id)
    local lines={('Taller %d · %s · %s'):format(id,model.stages[k],active and 'Activo' or 'Inactivo'),
        ('Plantas %d · Lana %d · Hilo %d · Tela %d'):format(s.plants,s.wool,
            s.thread.cloth+s.thread.yarn+s.thread.silk,s.fabric.cloth+s.fabric.yarn+s.fabric.silk)}
    for _,g in ipairs(model.garments) do lines[#lines+1]=('%s · faltan %d · libres %d'):format(
        g.label,need[g.key],s[g.key]//g.count) end
    lines[#lines+1]=active and (cfg.status[key] or 'Revisión diaria pendiente') or 'Producción manual'
    local function minimum()
        dialogs.showInputPrompt(enc('Reserva común'),enc('Unidades adicionales de esta etapa (0 a 999).\nEn confección se aplica a cada tipo de prenda.'),
            COLOR_WHITE,tostring(cfg.minimum[k]),function(s)
                if not s:match('^%d+$') or tonumber(s)>999 then return minimum() end
                cfg.minimum[k]=tonumber(s);save();refresh()
            end,refresh)
    end
    local function set(v)
        cfg.shops[key]=v;cfg.status[key]=nil
        if model.enabled(cfg,id) then dispatch(cfg,rows) end
        save();refresh()
    end
    local buttons={
        {text=enc(active and 'Desactivar en este taller' or 'Activar en este taller'),on_select=function() set(not active) end},
        {text=enc('Seguir el ajuste del comisariado'),on_select=function() set(nil) end},
        {text=enc('Reserva adicional de la etapa · '..cfg.minimum[k]),on_select=minimum},
        {text='Cerrar',on_select=back},
    }
    dialogs.showListPrompt(enc('Producción automática'),art.heading('textil',enc(table.concat(lines,'\n'))),
        COLOR_WHITE,buttons,nil,back)
end
