-- Calendario, contabilidad e incidencia política. Todas las cifras guardadas son enteras.
--@ module=true
sectors={
    {key='campo',name='Agricultura y alimentación',unit='Cosechas y tandas alimentarias',order='Comida sencilla'},
    {key='bebidas',name='Producción de bebidas',unit='Tandas de destilería',order='Bebida de plantas'},
    {key='minas',name='Minería',unit='Excavaciones y extracciones',order='Recogida de arcilla en zona designada'},
    {key='metal',name='Metalurgia',unit='Fundiciones y trabajos de metal',order='Fundición de mena disponible'},
    {key='industria',name='Industria y artesanía',unit='Tandas de manufactura y artesanía',order='Barril de madera'},
    {key='vivienda',name='Construcción y vivienda',unit='Construcciones terminadas y camas fabricadas',order='Cama de madera'},
    {key='sanidad',name='Sanidad',unit='Actos clínicos y tandas de material sanitario',order='Férula de madera'},
    {key='milicia',name='Producción militar',unit='Tandas de equipamiento militar',order='Carcaj de cuero'},
    {key='ciencia',name='Ciencia y educación',unit='Descubrimientos de la Academia',order='Investigación en la Academia',manual=true},
}
priorities={'Baja','Media','Alta'}
local function bounded(n,lo,hi) return math.max(lo,math.min(hi,n)) end
function percent(actual,goal) return goal>0 and (100*actual+goal//2)//goal or 0 end
function goals()
    local result={}
    for _,s in ipairs(sectors) do result[s.key]={target=0,priority=2,auto=false} end
    return result
end
function approve(book,regime,day)
    if regime~='commune' or book.active or not book.draft then return false end
    local any=false
    for _,s in ipairs(sectors) do
        local g=book.draft[s.key]
        if not g or math.type(g.target)~='integer' or g.target<0 or g.target>99999
            or s.manual and (g.auto or g.target>(book.remaining or 18))
            or math.type(g.priority)~='integer' or g.priority<1 or g.priority>3 then return false end
        any=any or g.target>0
    end
    if not any then return false end
    book.active={number=#book.history+1,start=day,goals=book.draft,years={}}
    book.draft=nil
    return true
end
function year(plan,day) return (day-plan.start)//336+1 end
function milestone(target,y) return (target*y+4)//5 end
function ledger(start)
    local log={start=start,years={},lastDay=-1}
    for y=1,5 do log.years[y]={counts={},days=0,foodDays=0,drinkDays=0,hardDays=0} end
    return log
end
function sample(plan,log,day,stock)
    local y=year(plan,day)
    if y<1 or y>5 or day<=log.lastDay then return false end
    local b=log.years[y]
    log.lastDay=day
    b.days=b.days+1
    b.foodDays=b.foodDays+(stock.foodLow and 1 or 0)
    b.drinkDays=b.drinkDays+(stock.drinkLow and 1 or 0)
    b.hardDays=b.hardDays+((stock.foodLow or stock.drinkLow) and 1 or 0)
    b.stock=stock
    return true
end
function count(plan,log,day,tick,jobId,sector)
    local y=year(plan,day)
    if not sector or y<1 or y>5 or y<=#plan.years then return false end
    if log.tick~=tick then log.tick,log.ids=tick,{} end
    local id=tostring(jobId)
    if log.ids[id] then return false end
    log.ids[id]=true
    local b=log.years[y]
    b.counts[sector]=(b.counts[sector] or 0)+1
    return true
end
function total(log,key,y)
    local n=0
    for i=1,y do
        local b=log.years[i]
        n=n+(b and b.counts[key] or 0)
    end
    return n
end
local function conclude(report,sum,weights)
    report.output=weights>0 and sum//weights or 0
    local pressure=percent(report.hardDays,report.days)
    report.balance=math.max(0,report.output-pressure)
    if report.days==0 then report.verdict='Sin observaciones'
    elseif pressure>=25 then report.verdict='Crisis de abastecimiento'
    elseif report.days<(report.year and 168 or 840) then report.verdict='Observación parcial'
    elseif report.balance>=90 then report.verdict='Favorable'
    elseif report.balance>=65 then report.verdict='Cumplimiento parcial'
    else report.verdict='Desfavorable' end
    return report
end
function evaluate(plan,log,y)
    local b=log.years[y]
    local r={year=y,counts=b.counts,days=b.days,hardDays=b.hardDays,foodDays=b.foodDays,
        drinkDays=b.drinkDays,stock=b.stock,totals={},rates={}}
    local sum,weights=0,0
    for _,s in ipairs(sectors) do
        local k=s.key
        local g=plan.goals[k]
        r.totals[k]=total(log,k,y)
        local expected=milestone(g.target,y)
        r.rates[k]=percent(r.totals[k],expected)
        if expected>0 then
            sum=sum+g.priority*math.min(100,r.rates[k])
            weights=weights+g.priority
        end
    end
    return conclude(r,sum,weights)
end
function archive(book)
    local p=book.active
    assert(#p.years==5)
    local last=p.years[5]
    local r={days=0,hardDays=0,foodDays=0,drinkDays=0,totals=last.totals,rates=last.rates}
    for _,v in ipairs(p.years) do
        for _,k in ipairs({'days','hardDays','foodDays','drinkDays'}) do r[k]=r[k]+v[k] end
    end
    p.result=conclude(r,last.output,1)
    table.insert(book.history,p)
    book.active=nil
end

local outlook={
    consejos={'campo','vivienda'},central={'metal','industria'},anarquia={'campo','sanidad'},
    reforma={'vivienda','sanidad'},corona={'milicia','metal'},apolitico={'campo','bebidas'},
}
function impact(profile,occupation,report,plan)
    if report.days==0 then return 0 end
    local function grade(key)
        if not key or plan.goals[key].target==0 then return 0 end
        return (math.min(100,report.rates[key])-65)/35
    end
    local interests=outlook[profile.ideology]
    local s=profile.signals
    local politics=(grade(interests[1])+grade(interests[2]))*(profile.conviction/100)
    local welfare=report.hardDays/report.days
    local effect=(report.output-65)/20+politics+2*grade(occupation)-9*welfare
        -(s.hungry and 4 or 0)-(s.thirsty and 4 or 0)-s.unmet/math.max(1,s.needs)
    if report.verdict=='Crisis de abastecimiento' then effect=math.min(-1,effect) end
    return bounded(effect,-12,8)*math.min(1,report.days/336)
end
