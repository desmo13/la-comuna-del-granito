-- Un controlador por fortaleza. El diario de producción es pequeño e independiente del censo.
--@ module=true
local model=reqscript('internal/comuna/quinquenio')
local native=reqscript('internal/comuna/economia_df')
local orders=reqscript('internal/comuna/ordenes_plan')
local ui=reqscript('internal/comuna/actas_plan')
local eventful=require('plugins.eventful')
local key='comuna_del_granito/diario_quinquenal'

function attach(state,dayNumber,save,assess,announce,managed,shortages)
    local site=dfhack.world.getCurrentSite().id
    local controller={}
    local log,reactions
    local function present()
        local current=dfhack.isMapLoaded() and dfhack.world.getCurrentSite()
        return current and current.id==site and state.regime=='commune'
    end
    local function flush() dfhack.persistent.saveSiteData(key,log) end
    local function watch(plan)
        log=dfhack.persistent.getSiteData(key,{})
        if log.start~=plan.start then log=model.ledger(plan.start) end
        reactions=native.reactionMap()
        eventful.enableEvent(eventful.eventType.JOB_COMPLETED,0)
        eventful.onJobCompleted[key]=function(job)
            if not present() or (job.completion_timer or 0)>0 then return end
            local day=dayNumber()
            local tick=df.global.cur_year*403200+df.global.cur_year_tick
            if model.count(plan,log,day,tick,job.id,native.sector(job,reactions)) then flush() end
        end
    end
    function controller.close()
        eventful.onJobCompleted[key]=nil
        log,reactions=nil,nil
    end
    function controller.tick(observed)
        local book=state.planning
        if not book or not book.active or not present() then return end
        local p=book.active
        if not log then watch(p) end
        local day=dayNumber()
        local y=model.year(p,day)
        local changed=false
        while #p.years<math.min(5,y-1) do
            local r=model.evaluate(p,log,#p.years+1)
            table.insert(p.years,r)
            -- La evaluación modifica a los presentes en su aniversario. No se
            -- inventan reacciones retrospectivas tras una fortaleza retirada.
            if day==p.start+r.year*336 and r.days>0 then assess(p,r,day) end
            announce(('Plan %d, año %d: %s.'):format(p.number,r.year,r.verdict))
            changed=true
        end
        if y>5 then
            model.archive(book)
            controller.close()
            announce('El informe quinquenal está listo. La comisión admite un nuevo plan.')
            save()
            return
        end
        if changed then save() end
        if day<=log.lastDay or y<1 then return end
        local stock=observed or native.stocks()
        model.sample(p,log,day,stock)
        local previous=log.status or {}
        log.status=orders.dispatch(p,log,day,stock,reactions,managed and managed(),state.charter and state.charter.laws,state.science and state.science.done,
            state.justice and state.justice.delay and day%2==1,state.defense)
        if shortages then shortages(day,p,previous,log.status) end
        flush()
    end
    function controller.audit()
        local b=state.planning
        local p=b and b.active
        if p and log and log.start==p.start then
            local y=model.year(p,dayNumber())
            if y>=1 and y<=5 then
                local r=model.evaluate(p,log,y)
                for i=1,y-1 do
                    local a=p.years[i]
                    if a then r.days=r.days+a.days;r.hardDays=r.hardDays+a.hardDays end
                end
                r.balance=math.max(0,r.output-model.percent(r.hardDays,r.days))
                return p,r
            end
        end
        local h=b and b.history
        local last=h and h[#h]
        if last then return last,last.result end
    end
    function controller.discovery(id,day)
        local p=state.planning and state.planning.active
        if not present() or not p then return end
        controller.tick()
        if not log then return end
        log.discoveries=log.discoveries or {}
        if log.discoveries[id] then return end
        if model.count(p,log,day,df.global.cur_year*403200+df.global.cur_year_tick,'ciencia_'..id,'ciencia') then
            log.discoveries[id]=true
            flush()
        end
    end
    function controller.open(back)
        if not present() then return end
        controller.tick()
        local book=state.planning or {history={}}
        local function refreshScience()
            if state.science then
                local remaining=0
                for id in pairs(reqscript('internal/comuna/ciencia').projects) do
                    if not state.science.done[id] then remaining=remaining+1 end
                end
                book.remaining=remaining
                book.revision=state.science.done.revision
            end
        end
        refreshScience()
        local function edit() state.planning=book; save() end
        local function approve()
            refreshScience()
            if not present() or not model.approve(book,state.regime,dayNumber()) then return false end
            edit()
            controller.tick()
            return true
        end
        ui.open(book,log,dayNumber(),edit,approve,function() controller.open(back) end,back,native.stocks)
    end
    return controller
end
