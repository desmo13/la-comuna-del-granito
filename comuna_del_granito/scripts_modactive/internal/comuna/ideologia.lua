-- Modelo de campaña. Las entradas nativas y las reglas de juego están separadas.
--@ module=true

currents = {
    {key='consejos', label='Comunismo consejista', independence=.85},
    {key='central', label='Comunismo centralista', independence=.70},
    {key='anarquia', label='Anarcocomunismo', independence=.90},
    {key='reforma', label='Socialismo reformista', independence=.18},
    {key='corona', label='Monarquismo', independence=-.95},
    {key='apolitico', label='Apoliticismo', independence=0},
}
local byKey = {}
for _,c in ipairs(currents) do byKey[c.key]=c end
function label(k) return byKey[k].label end
local function clamp(x,lo,hi) return math.max(lo,math.min(hi,x)) end
local function pct(x) return clamp(x,0,100) end
function rounded(x) return math.floor(x+.5) end

-- Escalas nativas: valores de -50 a 50 y facetas de 0 a 100.
local function basis(s)
    local v,t = {},{}
    local strength = 0
    for k,n in pairs(s.values) do
        v[k]=clamp(n/50,-1,1)
        strength=math.max(strength,math.abs(v[k]))
    end
    for k,n in pairs(s.traits) do t[k]=clamp((n-50)/50,-1,1) end
    local liberty=(v.INDEPENDENCE+v.COOPERATION-v.POWER-v.TRADITION)/4
    local assembly=(v.COOPERATION+v.FAIRNESS+t.GREGARIOUSNESS-v.POWER)/4
    return v,t,strength,liberty,assembly
end

local function direction(s,ctx)
    local v,t,intensity,liberty,assembly=basis(s)
    local hardship=((s.hungry and 1 or 0)+(s.thirsty and 1 or 0)+s.unmet/math.max(1,s.needs))/3
    local mood=(s.mood-3)/3 -- DFHack: 0 miserable, 3 conforme, 6 eufórico.
    local pressure=clamp(hardship+s.loss*.45-mood*.25-s.comfort*.30,0,1)
    local press=math.min(1,math.log(1+ctx.local_editions)/math.log(9))
    local public=ctx.inquiry and ctx.inquiry.status=='public'
    local sealed=ctx.inquiry and ctx.inquiry.status=='sealed'
    local edict=ctx.petition=='local' and 1 or
        (ctx.petition=='royal' or ctx.petition=='royal_due') and -1 or 0
    local policy=edict*liberty+(public and assembly*.65 or 0)+(sealed and (v.LAW+v.POWER-v.INDEPENDENCE)*.22 or 0)
    local governing=(ctx.regime=='commune' and 1 or -1)*liberty
    local scores = {
        consejos=(3*v.COOPERATION+v.FAIRNESS+t.GREGARIOUSNESS+t.ALTRUISM-v.POWER)/7,
        central=(2*v.COOPERATION+2*v.POWER+v.LAW+t.DUTIFULNESS-v.INDEPENDENCE)/7,
        anarquia=(3*v.INDEPENDENCE+v.FAIRNESS+t.ALTRUISM-v.POWER-v.LAW)/7,
        reforma=(2*v.FAIRNESS+2*v.HARMONY+v.LAW+t.TOLERANT+t.ALTRUISM)/7,
        corona=(3*v.TRADITION+2*v.LOYALTY+v.POWER+v.LAW-v.INDEPENDENCE)/8,
        apolitico=.18-.60*intensity-.20*t.CURIOUS-.14*t.ASSERTIVENESS-.08*t.GREGARIOUSNESS,
    }
    -- La penuria amplifica prioridades personales: puede favorecer tanto la ayuda mutua como la autoridad.
    scores.consejos=scores.consejos+pressure*(v.COOPERATION+t.GREGARIOUSNESS)*.13
    scores.central=scores.central+pressure*(v.POWER+t.DUTIFULNESS)*.13
    scores.anarquia=scores.anarquia+pressure*(v.INDEPENDENCE-v.POWER)*.13
    scores.reforma=scores.reforma+pressure*(v.FAIRNESS+v.HARMONY)*.13
    scores.corona=scores.corona+pressure*(v.TRADITION+v.LOYALTY)*.13
    scores.apolitico=scores.apolitico-.07*press+.08*pressure*(-t.ASSERTIVENESS)
    if public then scores.consejos=scores.consejos+.10*assembly end
    if sealed then scores.central=scores.central+.10*(v.LAW+v.POWER)/2 end
    scores.corona=scores.corona-.08*edict*(v.TRADITION+v.LOYALTY)/2
    local satisfaction=pct(50+20*mood-27*hardship+10*s.comfort-12*s.loss+16*governing+11*policy)
    if ctx.charter then
        local affinity=scores[ctx.charter.system] or 0
        satisfaction=pct(satisfaction+18*affinity)
    end
    local awareness=pct(25+34*intensity+12*t.CURIOUS+9*t.ASSERTIVENESS+12*press+13*pressure)
    return scores,satisfaction,awareness
end

local function classify(p)
    local winner=p.ideology or 'apolitico'
    for _,c in ipairs(currents) do
        p.scores[c.key]=clamp(p.scores[c.key],-1,1)
    end
    for _,c in ipairs(currents) do
        if p.scores[c.key]>p.scores[winner] then winner=c.key end
    end
    -- Una ventaja mínima conserva la postura anterior hasta que la tendencia se consolide.
    if p.ideology and p.scores[winner]-p.scores[p.ideology]<.035 then winner=p.ideology end
    p.ideology=winner
    local nextBest=-2
    for _,c in ipairs(currents) do
        if c.key~=winner then nextBest=math.max(nextBest,p.scores[c.key]) end
    end
    p.conviction=pct(10+55*math.max(0,p.scores[winner])+55*math.max(0,p.scores[winner]-nextBest))
end

local function blend(old,target,days,halfLife)
    return target+(old-target)*.5^(days/halfLife)
end

function observe(p,s,day,ctx,id)
    if p and p.day>=day then return p end
    local scores,satisfaction,awareness=direction(s,ctx)
    if p and ctx.defense then
        satisfaction=pct(satisfaction+reqscript('internal/comuna/frentes').opinion(ctx.defense,id,p.ideology))
    end
    if p and ctx.justice then
        satisfaction=pct(satisfaction+reqscript('internal/comuna/crisis').opinion(ctx,id,p.ideology,day))
    end
    if p and ctx.foreign and id then
        satisfaction=pct(satisfaction+reqscript('internal/comuna/exterior').opinion(ctx.foreign,id,p.ideology,day))
    end
    if p and ctx.science and ctx.science.hall and reqscript('internal/comuna/ciencia').favored(ctx.science,p.ideology) then
        satisfaction=pct(satisfaction+4)
    end
    if not p then
        p={scores=scores,satisfaction=satisfaction,awareness=awareness}
    else
        -- No reconstruir años de ausencia a partir de una sola observación al regreso.
        local days=math.min(7,day-p.day)
        for _,c in ipairs(currents) do p.scores[c.key]=blend(p.scores[c.key],scores[c.key],days,28) end
        p.satisfaction=blend(p.satisfaction,satisfaction,days,7)
        p.awareness=blend(p.awareness,awareness,days,14)
    end
    p.day,p.signals=day,s
    classify(p)
    return p
end

eventNames={local_edicto='Rechazo de la requisa', real_edicto='Aceptación de la requisa',
    real_impreso='Publicación del edicto real', prensa='Edición obrera', publico='Llamamiento a testigos',
    reservado='Informe de la policía secreta', manifiesto='Manifiesto de autogobierno',
    congreso='Elección de la secretaría', independencia='Proclamación de la comuna', reino='Votación favorable al reino'}

function react(p,event,day)
    local v,t,_,liberty,assembly=basis(p.signals)
    local affinity={
        local_edicto=liberty, real_edicto=-liberty, real_impreso=-liberty*.5,
        prensa=(v.COOPERATION+t.CURIOUS)/2, publico=assembly,
        reservado=(v.LAW+v.POWER-v.INDEPENDENCE)/3, manifiesto=liberty, congreso=assembly,
        independencia=byKey[p.ideology].independence, reino=-byKey[p.ideology].independence,
    }
    local response=assert(affinity[event])
    local previous=p.satisfaction
    p.satisfaction=pct(p.satisfaction+7*response)
    p.awareness=pct(p.awareness+2+3*math.abs(response))
    if event=='publico' or event=='congreso' then p.scores.consejos=p.scores.consejos+.055*assembly
    elseif event=='reservado' then p.scores.central=p.scores.central+.055*response
    elseif event=='real_edicto' or event=='local_edicto' then
        p.scores.corona=p.scores.corona+.055*(v.TRADITION-liberty)/2
        p.scores.anarquia=p.scores.anarquia+.055*(v.INDEPENDENCE+liberty)/2
    end
    p.last_event,p.event_day,p.event_effect=event,day,p.satisfaction-previous
    classify(p)
end

function favorsCommune(p,ctx)
    local policy=ctx.secretariat and ctx.secretariat.manifesto=='printed' and .08 or 0
    return byKey[p.ideology].independence*(.2+.8*p.conviction/100)
        +(50-p.satisfaction)/65+policy > 0
end

function supportsCandidate(voter,candidate,incumbent)
    local p,c=voter.profile,candidate.profile
    local gap=math.max(0,p.scores[p.ideology]-p.scores[c.ideology])
    local administration=(p.satisfaction-50)/100
    return .17-gap*(.55+p.conviction/100)+(incumbent and administration or -administration)*.45 >= 0
end

function summary(roll)
    local result={total=#roll,distribution={},support=0,unhappy=0,awareness=0}
    for _,c in ipairs(currents) do result.distribution[c.key]=0 end
    for _,v in ipairs(roll) do
        local p=v.profile
        result.distribution[p.ideology]=result.distribution[p.ideology]+1
        local satisfaction=rounded(p.satisfaction)
        if satisfaction>55 then result.support=result.support+1 end
        if satisfaction<45 then result.unhappy=result.unhappy+1 end
        result.awareness=result.awareness+p.awareness
    end
    result.awareness=result.awareness/math.max(1,result.total)
    return result
end
