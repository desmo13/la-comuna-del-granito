--@ module=true
local native=reqscript('internal/comuna/hornos_df')
local model=reqscript('internal/comuna/reparto')
local dialogs=dfhack.screen and dfhack.screen.paintTile and reqscript('internal/comuna/pizarra').forSection('rama_metal',true) or require('gui.dialogs')
local eventful=require('plugins.eventful')
local key='comuna_del_granito/fundicion'
local function enc(s) return (s:gsub('[^\n]+',dfhack.utf2df)) end
local function row(text,action) return {text=enc(text),on_select=action} end
local function menu(title,lines,items,back)
    items[#items+1]=row('Volver',back)
    dialogs.showListPrompt(enc(title),enc(table.concat(lines,'\n')),COLOR_WHITE,items,nil,back)
end

function attach(state,dayNumber)
    local data=dfhack.persistent.getSiteData(key,{shops={},turn=0,pending={}})
    local controller={}
    local ores,byIndex,reactions
    local function save() dfhack.persistent.saveSiteData(key,data) end
    local function load()
        if ores then return end
        ores,byIndex,reactions=native.catalog()
        eventful.enableEvent(eventful.eventType.JOB_COMPLETED,0)
        eventful.onJobCompleted[key]=function(job)
            local id=tostring(job.order_id)
            local p=data.pending[id]
            if not p or job.completion_timer>0 then return end
            if (not p.code and job.job_type==df.job_type.SmeltOre and job.mat_index==p.index)
                or (p.code and job.job_type==df.job_type.CustomReaction and p.code==job.reaction_name) then
                local cfg=data.shops[p.shop]
                if cfg then cfg.completed=cfg.completed+1;cfg.last=p.ore end
                data.pending[id]=nil
                save()
            end
        end
    end
    local function halted()
        local g=state.unions and state.unions.metal
        return g and g.stop and dayNumber()<g.stop
    end
    function controller.managed()
        if halted() then return true end
        for id,cfg in pairs(data.shops) do
            if cfg.enabled and native.kind(df.building.find(tonumber(id))) then return true end
        end
        return false
    end
    local function submit(f,c)
        local id=df.global.world.manager_orders.manager_order_next_id
        local ok,err=pcall(reqscript('workorder').create_orders,{model.order(f,c)},true)
        if not ok then dfhack.printerr(err);return false end
        data.pending[tostring(id)]={shop=tostring(f.id),index=c.ore.index,ore=c.ore.label,code=c.recipe.code}
        return true
    end
    local function scan(preview)
        load()
        local list,pool,seen=native.inspect(data.shops,byIndex,reactions,halted())
        if not preview then
            for key,p in pairs(data.pending) do
                if seen[tonumber(key)] then p.lost=nil
                elseif not p.lost then p.lost=dayNumber()
                elseif dayNumber()>p.lost then data.pending[key]=nil end
            end
        end
        local stock={}
        for id,n in pairs(pool.stock) do stock[id]=n end
        for _,f in ipairs(list) do f.availableFuel=f.coal end
        model.dispatch(list,ores,pool,data.turn,preview and function() return true end or submit)
        if not preview then data.turn=data.turn+1;save() end
        return list,stock,pool.floor
    end
    function controller.tick()
        if controller.managed() or next(data.pending) then scan(false) end
    end
    function controller.close() eventful.onJobCompleted[key]=nil end
    if next(data.pending) then load() end

    function controller.open(id,leave)
        local b=df.building.find(id)
        if not native.kind(b) or b:getBuildStage()~=b:getMaxBuildStage() then
            return dialogs.showMessage(enc('Fundición automática'),enc('Primero termina el horno.'),COLOR_WHITE,leave)
        end
        local k=tostring(id)
        local cfg=data.shops[k] or model.config()
        data.shops[k]=cfg
        local function home() controller.open(id,leave) end
        local list,stock,floor=scan(true)
        local f
        for _,entry in ipairs(list) do if entry.id==id then f=entry end end
        if not f then return end
        local pending,total=0,0
        for token,n in pairs(stock) do
            if ores[token][f.kind] and (cfg.all or cfg.selected[token]) then
                pending=pending+math.max(0,n-math.max(floor[token] or 0,cfg.reserve[token] or 0))
            end
            total=total+n
        end
        local function chooseOres()
            local items={}
            for _,o in ipairs(model.arrange(ores,cfg)) do
                if o[f.kind] then
                    local selected=cfg.all or cfg.selected[o.id]
                    local text=('%s %s · libres %d · reserva %d'):format(selected and '[x]' or '[ ]',o.label,
                        stock[o.id] or 0,cfg.reserve[o.id] or 0)
                    items[#items+1]=row(text,function()
                        local function input()
                            dialogs.showInputPrompt(enc('Reserva de '..o.label),enc('Cantidad mínima de 0 a 99999.'),
                                COLOR_WHITE,tostring(cfg.reserve[o.id] or 0),function(value)
                                    if not value:match('^%d+$') or tonumber(value)>99999 then return input() end
                                    cfg.reserve[o.id]=tonumber(value);save();chooseOres()
                                end,chooseOres)
                        end
                        local metals={}
                        for _,label in pairs(o.metals) do metals[#metals+1]=label end
                        table.sort(metals)
                        menu(o.label,{'Metales: '..table.concat(metals,', '),
                            'El máximo de las reservas activas protege la existencia común.'},{
                            row(selected and 'Excluir del horno' or 'Incluir en el horno',function()
                                if cfg.all then
                                    cfg.all=false
                                    for token in pairs(ores) do cfg.selected[token]=true end
                                end
                                cfg.selected[o.id]=not selected;save();chooseOres()
                            end),row('Cambiar la reserva mínima',input)},chooseOres)
                    end)
                end
            end
            menu('Minerales y reservas',{'Elige el mineral para incluirlo, excluirlo o reservarlo.'},items,home)
        end
        local function metals()
            local all,rows={},{}
            for _,o in pairs(ores) do
                if o[f.kind] then for code,label in pairs(o.metals) do all[code]=label end end
            end
            for code,label in pairs(all) do
                rows[#rows+1]=row((cfg.metals[code] and '[x] ' or '[ ] ')..label,function()
                    cfg.metals[code]=not cfg.metals[code];save();metals()
                end)
            end
            table.sort(rows,function(a,b) return a.text<b.text end)
            menu('Metales prioritarios',{'Se atienden primero sus minerales disponibles.'},rows,home)
        end
        local lines={('Horno %d · %s'):format(id,f.magma and 'Magma' or 'Combustible'),
            ('Minerales libres: %d · Pendientes: %d · Trabajos: %d · órdenes: %d'):format(total,pending,f.active,f.orders),
            f.magma and (f.hot and 'Magma disponible' or 'Sin calor de magma') or 'Combustible accesible: '..f.availableFuel,
            ('Tandas automáticas terminadas: %d'):format(cfg.completed)..(cfg.last and ' · '..cfg.last or ''),
            (f.status:gsub('^Encargado','Próxima tanda'))}
        menu('Fundición automática',lines,{
            row(cfg.enabled and 'Desactivar este horno' or 'Activar este horno',function()
                cfg.enabled=not cfg.enabled;save()
                if cfg.enabled then controller.tick() end
                home()
            end),
            row(cfg.all and 'Modo: todos los minerales · pasar a selección' or 'Modo: selección · fundir todos',function()
                cfg.all=not cfg.all;save();home()
            end),
            row('Minerales y reservas',chooseOres),row('Priorizar metales',metals),
            row('Actualizar el informe',home)},leave)
    end
    return controller
end
