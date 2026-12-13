--@ module=true
local diplomacy=reqscript('internal/comuna/exterior')
local trade=reqscript('internal/comuna/intercambio')
local economy=reqscript('internal/comuna/economia_df')
local archive=reqscript('internal/comuna/archivo')
local ui=reqscript('internal/comuna/tribuna')

local function name(obj,fallback)
    local n=dfhack.df2utf(dfhack.translation.translateName(obj.name))
    return n~='' and n or fallback..' '..obj.id
end
function contacts()
    local rows,seen={},{}
    local me=df.global.plotinfo.civ_id
    local function add(id,war)
        local e=df.historical_entity.find(id)
        if not e or e.type~=df.historical_entity_type.Civilization or seen[id] then return end
        seen[id]=true
        if id~=me then
            for _,r in ipairs(e.relations.diplomacy.state) do
                if r.group_id==me and r.relation==1 then war=true end
            end
        end
        local key='c'..id
        rows[#rows+1]={key=key,civ=id,name=name(e,'Civilización'),war=war,crown=id==me}
        local sites={}
        for _,link in ipairs(e.site_links) do
            local site=df.world_site.find(link.target)
            if site and site.civ_id==id and site.id~=df.global.plotinfo.site_id and not sites[site.id] then
                sites[site.id]=true
                rows[#rows+1]={key=key..'s'..site.id,civ=id,site=site.id,parent=key,name=name(site,'Asentamiento')}
            end
        end
    end
    add(me,false)
    local origin=df.historical_entity.find(me)
    if origin then
        for _,r in ipairs(origin.relations.diplomacy.state) do add(r.group_id,r.relation==1) end
    end
    for _,car in ipairs(df.global.plotinfo.caravans) do add(car.entity,false) end
    return rows
end

local function depot()
    for _,b in ipairs(df.global.world.buildings.other.TRADE_DEPOT) do
        if b:getBuildStage()==b:getMaxBuildStage() then return b end
    end
end
local function caravans(d)
    local peers,active={},nil
    for _,car in ipairs(df.global.plotinfo.caravans) do
        local t=df.caravan_state.T_trade_state
        if not car.flags.tribute and (car.trade_state==t.Approaching or car.trade_state==t.AtDepot) then
            local p=d.partners['c'..car.entity]
            peers[#peers+1]=p or {civ=car.entity,name='Contacto pendiente'}
            active=car
        end
    end
    return peers,active
end
local function valid(item,common,animal,wood)
    local f=item.flags
    return not (f.artifact or f.in_job or f.forbid or f.dump or f.owned or f.in_building
        or f.trader or f.hostile or f.garbage_collect or f.removed or f.on_fire or f.rotten or f.encased)
        and not dfhack.items.isSquadEquipment(item)
        and dfhack.items.checkMandates(item) and dfhack.items.canTrade(item)
        and (not animal or not item:isAnimalProduct()) and (not wood or not common.has_wood(item))
end
local function safe(i,common,animal,wood)
    local item=i.item
    if item.flags.in_inventory or dfhack.items.getContainer(item) or dfhack.items.getHolderBuilding(item)
        or not valid(item,common,animal,wood) then return false end
    local contents=dfhack.items.getContainedItems(item)
    if not i.parts then return #contents==0 end
    if not trade.complete(i) or #contents~=i.expected or not dfhack.items.canTradeWithContents(item) then return false end
    for _,part in ipairs(i.parts) do
        local u=part.item
        if dfhack.items.getContainer(u)~=item or #dfhack.items.getContainedItems(u)>0
            or u:getStackSize()~=part.size or not valid(u,common,animal,wood) then return false end
    end
    return true
end
local function prepare(s,day,candidates,emit)
    local d=s.foreign
    local peers,car=caravans(d)
    local first=peers[1]
    if not first or first.civ~=d.visit then
        d.visit,d.sent,d.prepared=first and first.civ,0,{}
    end
    d.caravan=first and first.name
    local reason=trade.allowed(d,peers,day)
    if reason then d.status=reason;return end
    local b=depot()
    if not b then d.status='Falta un depósito comercial terminado';return end
    local common=reqscript('internal/caravan/common')
    local animal,wood=common.is_animal_lover_caravan(car),common.is_tree_lover_caravan(car)
    for _,i in ipairs(candidates) do
        i.requested=dfhack.items.isRequestedTradeGood(i.item,car) and true or false
    end
    local units,status=trade.dispatch(s,peers,day,candidates,function(i)
        local item=i.item
        if not safe(i,common,animal,wood) then return false end
        local ok=dfhack.items.markForTrade(item,b)
        return ok==true or item.flags.in_job
    end)
    d.status=status
    if units>0 then
        emit('comercio','Se prepara una expedición',first.name..'. '..units..' unidades destinadas al depósito. La venta sigue pendiente.')
    end
end

local kinds={FOOD='food',DRINK='drink',WOOD='wood',CLOTH='cloth',THREAD='thread',SKIN_TANNED='leather',
    MEAT='food',CHEESE='food',FISH='food',EGG='food',RING='craft',FIGURINE='craft',AMULET='craft',
    CROWN='craft',SCEPTER='craft',EARRING='craft',BRACELET='craft'}
local function snapshot(item)
    if not item or item.flags.removed or item.flags.garbage_collect then return end
    local t=df.item_type[item:getType()]
    local kind=kinds[t]
    if t=='PLANT' or t=='PLANT_GROWTH' then
        local m=dfhack.matinfo.decode(item)
        if m and m.material.flags.EDIBLE_RAW then kind='food' end
    elseif t=='BARREL' or (t=='TOOL' and item:hasToolUse(df.tool_uses.FOOD_STORAGE)) then
        kind='containers'
    elseif t=='BAR' or t=='BOULDER' then
        local m=dfhack.matinfo.decode(item)
        if t=='BAR' and m then
            kind=m.material.flags.IS_METAL and 'metal' or m.material.id=='COAL' and 'fuel' or nil
        elseif t=='BOULDER' then
            kind=m and m.inorganic and #m.inorganic.metal_ore.mat_index>0 and 'ore' or 'stone'
        end
    end
    return {type=t,kind=kind,trader=item.flags.trader,size=item:getStackSize()}
end

function attach(ctx)
    local s=ctx.state
    local d=s.foreign or diplomacy.new()
    s.foreign=d
    local session,watching,closed
    local controller={}
    local function emit(kind,title,body,people)
        archive.add(ctx.book,ctx.day(),kind,title,body,people)
        if kind=='diplomacia' then ctx.announce(title..' · '..body) end
    end
    function controller.scan()
        local items,groups={},{}
        local scan=d.auto and #df.global.plotinfo.caravans>0
        local stock=economy.stocks(scan and function(item,k)
            if not (d.enabled[k] or k=='food' and d.aid) then return end
            local entry={id=item.id,size=item:getStackSize(),kind=k,item=item}
            if not item.flags.in_inventory then
                items[#items+1]=entry
            elseif d.packed and (k=='food' or k=='drink') then
                local parent=dfhack.items.getContainer(item)
                if not parent then return end
                local t=df.item_type[parent:getType()]
                if t=='BARREL' or (t=='TOOL' and parent:hasToolUse(df.tool_uses.FOOD_STORAGE)) then
                    trade.pack(groups,entry,parent,#dfhack.items.getContainedItems(parent))
                end
            end
        end or nil)
        for _,g in pairs(groups) do if trade.complete(g) then items[#items+1]=g end end
        trade.balance(s,stock)
        prepare(s,ctx.day(),items,emit)
        return stock
    end
    function controller.tick(roll,rows)
        local day=ctx.day()
        if d.day==day then return end
        diplomacy.contacts(d,contacts(),day,emit)
        diplomacy.review(s,day,emit)
        local people,homes={},{}
        for _,p in ipairs(rows or {}) do homes[p.id]=p.room~=nil end
        for _,v in ipairs(roll) do
            local u=v.unit
            people[#people+1]={id=u.id,hf=u.hist_figure_id,name=ui.name(u),
                arrival=s.welfare.arrivals[tostring(u.id)],housed=homes[u.id],
                hard=v.profile.signals.hungry or v.profile.signals.thirsty}
        end
        diplomacy.welcome(s,people,day,emit)
        local stock=controller.scan()
        ctx.save()
        return stock
    end
    local function finish()
        if session and not closed then
            local r=trade.settle(s,session,ctx.day(),function(id) return snapshot(df.item.find(id)) end,emit)
            if r then ctx.save() end
        end
    end
    -- Recoger la oferta al entrar y comprobar la propiedad también al cerrar
    -- la pantalla, incluso si la fortaleza continúa en pausa.
    function controller.observe()
        if watching or closed then return end
        watching=true
        local function sample()
            if closed or not dfhack.isMapLoaded() then return end
            finish()
            -- La confirmación de DFHack toma el foco, pero el trueque nativo
            -- sigue abierto hasta que el mercader responde o cerramos el trato.
            local t=df.global.game.main_interface.trade
            if not t.open then
                session,watching=nil,false
                return
            end
            if t.mer then
                if not session or session.civ~=t.mer.entity then
                    local id=t.mer.entity
                    local p=d.partners['c'..id]
                    session={civ=id,name=p and p.name or 'Civilización '..id,items={}}
                end
                for side=0,1 do
                    for _,item in ipairs(t.good[side]) do
                        if item and not session.items[item.id] then
                            session.items[item.id]=snapshot(item)
                            for _,child in ipairs(dfhack.items.getContainedItems(item)) do
                                session.items[child.id]=session.items[child.id] or snapshot(child)
                            end
                        end
                    end
                end
            end
            dfhack.timeout(10,'frames',sample)
        end
        sample()
    end
    function controller.close() closed=true;session=nil end
    function controller.open(tab,back)
        reqscript('internal/comuna/cancilleria').open(ctx,tab,back,emit)
    end
    return controller
end
