--@ module=true
-- Reglas de los consejos. Los plazos se expresan en días del calendario de DF.
groups={'minas','metal','campo','industria','vivienda','transporte','sanidad','milicia'}
names={minas='Mineros',metal='Metalúrgicos',campo='Agricultores',industria='Artesanos',
    vivienda='Constructores',transporte='Transportistas',sanidad='Sanitarios',milicia='Milicia'}
claims={ciencia='Completar una investigación del sector',alimentos='Acabar con el hambre y la sed graves',seguridad='Prevenir nuevos accidentes',
    descanso='Reducir el estrés grave',plan='Reconocer el sector en el plan',bienestar='Recuperar la satisfacción laboral'}
local function clamp(n) return math.max(0,math.min(100,math.floor(n+.5))) end

-- Cada votante elige al candidato más afín entre ocho portavoces con experiencia.
local function elect(g,people,day)
    local candidates={}
    for _,p in ipairs(people) do candidates[#candidates+1]=p end
    table.sort(candidates,function(a,b)
        if a.skill~=b.skill then return a.skill>b.skill end
        return a.id<b.id
    end)
    local tally={}
    for _,v in ipairs(people) do
        local chosen,best
        for i=1,math.min(#candidates,8) do
            local c=candidates[i]
            local score=math.min(12,c.skill)+(v.ideology==c.ideology and 6+v.conviction/10 or 0)
                -math.abs(v.support-c.support)/5
            if not best or score>best then chosen,best=c.id,score end
        end
        tally[chosen]=(tally[chosen] or 0)+1
    end
    g.votes=0
    for _,p in ipairs(candidates) do
        if (tally[p.id] or 0)>g.votes then g.rep,g.votes=p.id,tally[p.id] end
    end
    g.elected,g.electorate=day,#people
end

function priority(plan,k)
    if not plan then return 0 end
    local level=0
    for key,goal in pairs(plan.goals) do
        if goal.target>0 and (key==k or k=='transporte' or k=='campo' and key=='bebidas') then
            level=math.max(level,goal.priority)
        end
    end
    return level
end

local function met(c,g,day,science)
    if c.kind=='ciencia' then return science and science.done[c.project] end
    if c.kind=='alimentos' then return g.hungry==0 end
    if c.kind=='seguridad' then return day-(g.incident or c.start)>=7 end
    if c.kind=='descanso' then return g.stressed<c.base or g.stressed==0 end
    if c.kind=='plan' then return g.priority>=2 end
    return g.satisfaction>=55
end

function negotiate(g,day,choice)
    local c=g.claim
    if not c or c.agreed or c.due<=day then return false end
    if choice=='rechazar' then c.due=day+1;c.rejected=true
    elseif choice=='pacto' or choice=='prorroga' then
        if c.rejected or choice=='prorroga' and not g.autonomy and g.satisfaction<30 then return false end
        c.agreed=true
        c.due=day+(choice=='pacto' and 14 or 28)
        c.reward=choice=='pacto' and 7 or 4
    else return false end
    return true
end

function tick(book,day,members,plan,announce,autonomy,science,petition)
    if book.day and day<=book.day then return {} end
    book.day=day
    local impact,total={},0
    for _,k in ipairs(groups) do
        local g=book[k] or {trust=0}
        book[k]=g
        g.autonomy=autonomy
        local rows=members[k] or {}
        local count=#rows
        local level=priority(plan,k)
        g.members,g.dist,g.hungry,g.stressed,g.priority={}, {},0,0,level
        local rep,score,voice=false,0,0
        for _,p in ipairs(rows) do
            g.members[#g.members+1]=p.id
            g.dist[p.ideology]=(g.dist[p.ideology] or 0)+1
            if p.id==g.rep then rep=true end
            if p.injured then g.incident=day end
            if p.hungry then g.hungry=g.hungry+1 end
            if p.mood<=1 then g.stressed=g.stressed+1 end
            score=score+p.support*.55+22+(p.mood-3)*6+(p.hungry and -28 or 0)+p.comfort*8
            voice=voice+50+p.awareness/2
        end
        if count==0 then
            g.rep,g.claim,g.stop,g.satisfaction,g.weight=nil,nil,nil,nil,0
        else
            local function news(msg,kind) announce(names[k]..' · '..msg,kind,k,g) end
            if not rep or day-g.elected>=(autonomy and 42 or 84) then elect(g,rows,day) end
            local accident=g.incident and day-g.incident<28
            local policy=plan and (level==0 and -6 or (level-2)*4) or 0
            g.satisfaction=clamp(score/count+policy+g.trust-(accident and 18 or 0))
            local mandate=g.votes/math.max(1,g.electorate)
            g.weight=math.floor(voice*(1+.1*level+.15*mandate))
            total=total+g.weight
            if g.stop and day>=g.stop then
                g.stop=nil;g.cooldown=day+14;news('Fin de la huelga.','huelga')
            end
            if g.claim then
                local c=g.claim
                if met(c,g,day,science) then c.good=(c.good or 0)+1 else c.good=0 end
                local success=c.good>=3
                if success or day>=c.due then
                    local delta=success and (c.reward or 3) or (c.agreed and -10 or -6)
                    g.trust=math.max(-18,math.min(15,g.trust+delta))
                    for _,p in ipairs(rows) do impact[p.id]=delta end
                    if success then
                        g.last='Reivindicación satisfecha';g.cooldown=day+21
                    else
                        g.stop=day+(c.agreed and 5 or 3)
                        g.last='Huelga de '..(g.stop-day)..' días'
                    end
                    news(g.last..'. '..claims[c.kind]..'.',success and 'demanda' or 'huelga')
                    g.claim=nil
                end
            elseif not g.stop and day>=(g.cooldown or 0) then
                local kind
                local project=petition and petition(science,k)
                if g.hungry>0 then kind='alimentos'
                elseif accident and day-g.incident<7 then kind='seguridad'
                elseif g.stressed*3>=count then kind='descanso'
                elseif plan and level==1 and k~='transporte' and g.satisfaction<45 then kind='plan'
                elseif g.satisfaction<38 then kind='bienestar'
                elseif project and (level==3 or day-g.elected>=14) and day>=(g.nextScience or 0) then
                    kind='ciencia'
                    g.nextScience=day+84
                end
                if kind then
                    g.claim={kind=kind,start=day,due=day+12,base=g.stressed}
                    if kind=='ciencia' then g.claim.project=project;g.claim.due=day+28 end
                    news('Reivindicación pendiente. '..claims[kind]..'.','demanda')
                end
            end
        end
    end
    for _,k in ipairs(groups) do
        local g=book[k]
        g.influence=clamp(g.weight*100/math.max(1,total))
        for _,id in ipairs(g.members) do
            if impact[id] then impact[id]=impact[id]*(1+g.influence/400) end
        end
    end
    return impact
end
