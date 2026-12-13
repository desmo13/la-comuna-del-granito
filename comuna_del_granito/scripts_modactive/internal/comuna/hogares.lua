--@ module=true
-- Decisiones de vivienda y descanso independientes de los punteros del juego.
function summary(rows)
    local s={total=#rows,housed=0,hungry=0,thirsty=0,stressed=0,clothes=0,unmet=0,needs=0}
    local comfort,material,values=0,0,{}
    for _,p in ipairs(rows) do
        if p.room then s.housed=s.housed+1 end
        if p.hungry then s.hungry=s.hungry+1 end
        if p.thirsty then s.thirsty=s.thirsty+1 end
        if p.mood<=1 then s.stressed=s.stressed+1 end
        if p.missing>0 then s.clothes=s.clothes+1 end
        s.unmet=s.unmet+p.unmet
        s.needs=s.needs+p.needs
        comfort=comfort+p.mood
        local score=(p.room and p.room.score or 0)+4-p.missing
        values[#values+1]=score
        material=material+score
    end
    table.sort(values)
    local weighted=0
    for i,x in ipairs(values) do weighted=weighted+(2*i-s.total-1)*x end
    local function pct(n,d) return math.floor(n*100/math.max(1,d)+.5) end
    s.gini=pct(weighted,s.total*material)
    s.coverage=pct(s.housed,s.total)
    s.satisfaction=pct(comfort,6*s.total)
    s.basic=pct(3*s.total-s.hungry-s.thirsty-s.clothes,3*s.total)
    s.wellbeing=math.floor((s.coverage+s.satisfaction+s.basic)/3+.5)
    return s
end

function assign(rows,rooms,options,move)
    local queue,done={},{}
    for _,p in ipairs(rows) do
        if p.adult and not p.room and (options.house or p.protected or options.welcome and p.newcomer)
            or p.adult and p.room and p.managed and options.equal then
            queue[#queue+1]=p
        end
    end
    table.sort(queue,function(a,b)
        if (a.room==nil)~=(b.room==nil) then return not a.room end
        if not a.room and not b.room and not not a.protected~=not not b.protected then return a.protected end
        if not a.room and options.welcome and a.newcomer~=b.newcomer then return a.newcomer end
        if a.room and a.room.score~=b.room.score then return a.room.score<b.room.score end
        if a.mood~=b.mood then return a.mood<b.mood end
        return a.id<b.id
    end)
    table.sort(rooms,function(a,b)
        if a.score~=b.score then return a.score>b.score end
        return a.id<b.id
    end)
    local receipt=options.priority and options.priority(queue,rooms)
    local count=0
    for _,p in ipairs(queue) do
        if #rooms==0 then break end
        if not done[p.id] then
            local choice=rooms[1]
            if p.room then
                -- Mejorar primero la peor habitación, sin crear una nueva élite.
                choice=nil
                for j=#rooms,1,-1 do
                    if rooms[j].score>p.room.score then choice=rooms[j];break end
                end
            end
            if choice and move(p,choice) then
                if receipt and p==queue[1] then receipt(choice) end
                done[p.id]=true
                if p.spouse then done[p.spouse]=true end
                for j,r in ipairs(rooms) do if r==choice then table.remove(rooms,j);break end end
                count=count+1
            end
        end
    end
    return count
end

function reason(p,policy,day)
    if not p.adult or p.duty or p.resting or day<(p.nextRest or 0) then return end
    if p.mood<=1 and (policy.rest or policy.jornada) then return 'Estrés elevado',2 end
    if policy.culto and p.prayer then return 'Oración o meditación',1 end
    if policy.servicio and p.squad then return 'Licencia civil',1 end
end
