-- Lectura de ciudadanos y actualización del censo persistente de la fortaleza.
--@ module=true
local model = reqscript('internal/comuna/ideologia')

valueNames={COOPERATION='cooperación',FAIRNESS='equidad',INDEPENDENCE='independencia',POWER='poder',
    LAW='ley',TRADITION='tradición',HARMONY='armonía',LOYALTY='lealtad'}
traitNames={GREGARIOUSNESS='sociabilidad',ALTRUISM='altruismo',DUTIFULNESS='sentido del deber',
    TOLERANT='tolerancia',CURIOUS='curiosidad',ASSERTIVENESS='asertividad'}
local losses={Death='pérdida de un allegado',WitnessDeath='muerte presenciada',Trauma='muerte o lesión',
    Conflict='conflicto',Cavein='derrumbe',LostPet='pérdida de una mascota'}
local living={Hungry='hambre',Starving='inanición',Thirsty='sed',Dehydrated='deshidratación',
    BedroomQuality='dormitorio',DiningQuality='comedor',SleptFloor='dormir en el suelo',
    SleptRoughFloor='dormir sobre piedra',Evicted='desalojo',AteRotten='comida en mal estado',
    Uncovered='falta de ropa',SatisfiedAtWork='trabajo terminado'}

local function experiences(personality,day)
    local loss,good,bad=0,0,0
    local lossLabel,goodLabel,badLabel
    for _,e in ipairs(personality.emotions) do
        local thought=df.unit_thought_type[e.thought]
        if (losses[thought] or living[thought]) and e.year>=0 and e.year_tick>=0 then
            local age=day-(e.year*336+e.year_tick//1200)
            if age>=0 and age<84 then
                local weight=1-age/84
                local sign=df.emotion_type.attrs[e.type].divider
                if losses[thought] and sign>0 and weight>loss then loss,lossLabel=weight,losses[thought] end
                if living[thought] then
                    if sign<0 and weight>good then good,goodLabel=weight,living[thought] end
                    if sign>0 and weight>bad then bad,badLabel=weight,living[thought] end
                end
            end
        end
    end
    return loss,good-bad,lossLabel,goodLabel,badLabel
end

function signals(unit,day)
    local personality=unit.status.current_soul.personality
    local personal,values,traits={},{},{}
    for _,v in ipairs(personality.values) do personal[df.value_type[v.type]]=v.strength end
    local culture=df.cultural_identity.find(personality.cultural_identity)
    local civ=not culture and df.historical_entity.find(personality.civ_id)
    local inherited=culture and culture.values or civ and civ.resources.values
    for key in pairs(valueNames) do values[key]=personal[key] or (inherited and inherited[key]) or 0 end
    for key in pairs(traitNames) do traits[key]=personality.traits[key] end
    local needs,unmet=0,0
    for _,n in ipairs(personality.needs) do
        needs=needs+1
        if n.focus_level<=-1000 then unmet=unmet+1 end
    end
    local loss,comfort,lossLabel,goodLabel,badLabel=experiences(personality,day)
    return {values=values,traits=traits,mood=dfhack.units.getStressCategory(unit),
        hungry=unit.counters2.hunger_timer>75000,thirsty=unit.counters2.thirst_timer>50000,
        needs=needs,unmet=unmet,loss=loss,comfort=comfort,lossLabel=lossLabel,goodLabel=goodLabel,badLabel=badLabel}
end

-- DFHack guarda JSON con la configuración regional del proceso. Conservamos
-- cuatro decimales como enteros para que el archivo se lea en cualquier idioma.
local function profileFormat(profile,reading)
    local function convert(n)
        if reading then return n/10000 end
        return math.floor(n*10000+.5)
    end
    local result={}
    for k,v in pairs(profile) do result[k]=v end
    for _,k in ipairs({'satisfaction','awareness','conviction','event_effect'}) do
        if profile[k] then result[k]=convert(profile[k]) end
    end
    result.scores={}
    for k,v in pairs(profile.scores) do result.scores[k]=convert(v) end
    result.signals={}
    for k,v in pairs(profile.signals) do result.signals[k]=v end
    result.signals.loss=convert(profile.signals.loss)
    result.signals.comfort=convert(profile.signals.comfort)
    return result
end

function census(state,day,save,event,assessment)
    local data=state.politics or {version=1,profiles={},events={}}
    local roll,changed={},false
    local apply=event and data.events[event]~=day
    for _,unit in ipairs(dfhack.units.getCitizens(true,true)) do
        if dfhack.units.isAdult(unit) and dfhack.units.isAlive(unit) and dfhack.units.isActive(unit)
            and dfhack.units.isCitizen(unit,true) and unit.status.current_soul then
            local fallback='u'..unit.id
            local key=unit.hist_figure_id>=0 and ('h'..unit.hist_figure_id) or fallback
            if key~=fallback and data.profiles[fallback] and not data.profiles[key] then
                data.profiles[key],data.profiles[fallback]=data.profiles[fallback],nil
                changed=true
            end
            local stored=data.profiles[key]
            local p=stored and profileFormat(stored,true)
            local observe=not p or day>p.day
            if observe then
                p=model.observe(p,signals(unit,day),day,state,unit.id)
            end
            if apply and assessment then
                local previous=p.satisfaction
                local change=assessment(p,unit)
                if change then
                    p.satisfaction=math.max(0,math.min(100,previous+change))
                    p.last_event,p.event_day,p.event_effect=event,day,p.satisfaction-previous
                end
            elseif apply then model.react(p,event,day) end
            if observe or apply then
                data.profiles[key]=profileFormat(p,false)
                p=profileFormat(data.profiles[key],true)
                changed=true
            end
            table.insert(roll,{id=unit.id,profile=p,unit=unit})
        end
    end
    if apply then data.events[event]=day; changed=true end
    if changed then state.politics=data; save() end
    return roll
end
