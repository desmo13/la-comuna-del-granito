--@ module=true
-- Votaciones y mandatos. El expediente sólo almacena identificadores y enteros.
systems={
    consejos={name='República de consejos obreros',term=4,days=7,rule='Mayoría de ciudadanos y de consejos con afiliados.'},
    central={name='República socialista centralizada',term=6,days=3,rule='La secretaría electa suma un voto por cada cinco ciudadanos.'},
    anarquia={name='Comuna libertaria y autogestionada',term=2,days=10,rule='Asamblea directa. Se exige un 60 % de votos favorables.'},
    reforma={name='República socialista parlamentaria',term=4,days=5,rule='Cada corriente decide por mayoría y vota con todos sus escaños.'},
}
order={'consejos','central','anarquia','reforma'}
-- Afinidad inicial por corriente. La convicción, el sector y las necesidades
-- concretas determinan después la postura individual.
laws={
    {key='jornada',name='Jornada protegida',effect='Concede dos días de descanso por estrés grave, con una semana entre permisos.',
        groups='minas metal vivienda transporte',votes={3,-1,3,2,-2,0}},
    {key='culto',name='Libertad de culto',effect='Reserva un día libre para rezar o meditar cuando la necesidad sea acuciante.',
        groups='sanidad',votes={0,-3,2,2,3,0}},
    {key='bienes',name='Parque colectivo de vivienda',effect='Activa el reparto de dormitorios libres y las mejoras para los hogares peor alojados.',
        groups='vivienda industria',votes={3,2,2,0,-3,-1}},
    {key='autonomia',name='Autonomía sindical',effect='Los consejos eligen cada 42 días y pueden pactar 28 días incluso en crisis. Sus demandas pesan más al desempatar proyectos científicos.',
        groups='minas metal industria transporte',votes={3,-3,3,1,-2,0}},
    {key='reparto',name='Prioridad de subsistencia',effect='El plan adelanta alimentos y bebidas y aplaza otros encargos no sanitarios durante la escasez. La Academia adelanta los proyectos de abastecimiento activos.',
        groups='campo sanidad transporte',votes={2,2,1,2,-2,0}},
    {key='mandato',name='Mandatos breves',effect='Limita las nuevas secretarías electas a dos estaciones. Se respeta el mandato actual.',
        groups='transporte',votes={2,-3,3,1,-2,-1}},
    {key='servicio',name='Servicio voluntario y licencia civil',effect='Los miembros de escuadras fuera de servicio reciben un día de licencia civil por semana. El plan deja los encargos militares en manos del jugador.',
        groups='milicia',votes={1,-3,3,2,-2,0}},
    {key='acogida',name='Derecho de acogida',effect='Reserva la primera asignación de dormitorios libres a recién llegados sin vivienda durante su primera estación.',
        groups='transporte vivienda',votes={2,-1,2,3,-2,-1}},
    {key='prensa',name='Libertad de prensa',effect='Cada hoja impresa durante el debate adelanta la votación dos días. El expediente se abre a testigos. La redacción puede destacar conflictos y publicar su opinión.',
        groups='industria',votes={2,-3,3,3,-2,0}},
}
local index={consejos=1,central=2,anarquia=3,reforma=4,corona=5,apolitico=6}
local definitions={}
for _,law in ipairs(laws) do definitions[law.key]=law end
function law(key) return definitions[key] end
function active(state,key)
    local c=state.charter
    return state.regime=='commune' and c and c.laws[key] or false
end

function found(state,key,day,roll)
    if state.regime~='commune' or state.charter or not systems[key] or #roll==0 then return false end
    local totals={consejos=0,central=0,anarquia=0,reforma=0}
    for _,v in ipairs(roll) do
        local p=v.profile
        local vote=systems[p.ideology] and p.ideology or p.ideology=='corona' and 'central' or key
        if p.conviction<25 then vote=key end
        totals[vote]=totals[vote]+1
    end
    local winner=key
    for _,k in ipairs(order) do if totals[k]>totals[winner] then winner=k end end
    state.charter={system=winner,term=systems[winner].term,day=day,nominee=key,totals=totals,laws={},history={}}
    return true
end
function propose(state,key,day)
    local c=state.charter
    if state.regime~='commune' or not c or not definitions[key] or c.bill then return false end
    c.bill={key=key,repeal=c.laws[key] or false,start=day,due=day+systems[c.system].days}
    return true
end
function debate(state,choice,day)
    local c=state.charter
    local b=c and c.bill
    if state.regime~='commune' or not b or b.hearing or (choice~='sindicatos' and choice~='publica') then return false end
    b.hearing=choice
    b.due=(day or b.start)+systems[c.system].days
    if choice=='sindicatos' then b.due=b.due+2 end
    return true
end

local function ballot(law,b,p,member,need)
    local a=law.votes[index[p.ideology] or 6]*(.35+p.conviction/100)
    local s=p.signals
    if member and law.groups:find(member,1,true) then a=a+1 end
    local material={
        jornada=s.mood<=1,culto=need.prayer,bienes=need.homeless,
        autonomia=need.claim,reparto=s.hungry or s.thirsty,acogida=need.newcomer,
        servicio=need.squad,mandato=p.satisfaction<40,prensa=p.awareness>=70,
    }
    if material[law.key] then a=a+3 end
    if b.repeal then a=-a end
    -- El debate convence principalmente a indecisos, también al derogar.
    if b.hearing=='publica' then a=a+(100-p.conviction)/85
    elseif b.hearing=='sindicatos' and member then a=a+(100-p.conviction)/65 end
    return a+(p.satisfaction-50)/65>0
end

-- Escrutinio compartido por la legislatura, las elecciones y las mociones.
function scrutinize(state,roll,choice)
    local c=state.charter or {system='colonia'}
    local r={yes=0,total=#roll,sy=0,st=0,party={},votes={},unions={}}
    local membership={}
    for k,g in pairs(state.unions or {}) do
        if type(g)=='table' and g.members and #g.members>0 then
            r.unions[k]={yes=0,total=0}
            for _,id in ipairs(g.members) do membership[id]=k end
        end
    end
    for _,v in ipairs(roll) do
        local p,k=v.profile,membership[v.id]
        local yes=choice(v,k)
        r.votes[v.id]=yes
        if yes then r.yes=r.yes+1 end
        local bloc=r.party[p.ideology] or {yes=0,total=0}
        r.party[p.ideology]=bloc
        bloc.total=bloc.total+1
        if yes then bloc.yes=bloc.yes+1 end
        if k then
            local u=r.unions[k]
            u.total=u.total+1
            if yes then u.yes=u.yes+1 end
        end
    end
    for k,u in pairs(r.unions) do
        local g=state.unions[k]
        local delegate=r.votes[g.rep]
        u.support=u.yes*2>u.total or (u.yes*2==u.total and delegate==true)
        if u.total>0 then
            r.st=r.st+1
            if u.support then r.sy=r.sy+1 end
        end
    end
    r.forVotes,r.seats=r.yes,r.total
    if c.system=='central' then
        local rep=state.secretariat and state.secretariat.id
        if rep and r.votes[rep]~=nil then
            local extra=r.total//5
            r.seats=r.total+extra
            if r.votes[rep] then r.forVotes=r.yes+extra end
        end
    elseif c.system=='reforma' then
        r.forVotes=0
        for _,bloc in pairs(r.party) do
            if bloc.yes*2>bloc.total then r.forVotes=r.forVotes+bloc.total end
        end
    end
    r.pass=r.total>0 and r.forVotes*2>r.seats
    if c.system=='consejos' and r.st>0 then r.pass=r.pass and r.sy*2>r.st end
    if c.system=='anarquia' then r.pass=r.total>0 and r.yes*5>=r.total*3 end
    return r
end
function count(state,roll,needs)
    local c=state.charter
    local b=c.bill
    local l=definitions[b.key]
    return scrutinize(state,roll,function(v,k)
        local p=v.profile
        local n=needs[v.id] or {}
        local g=k and state.unions[k]
        local yes=ballot(l,b,p,k,{prayer=n.prayer,homeless=n.homeless,newcomer=n.newcomer,
            squad=n.squad,claim=g and g.claim})
        if b.pact and not b.repeal and state.factions then
            local bloc=state.factions.affiliation[tostring(v.id)]
            if (bloc==b.pact.a or bloc==b.pact.b) and p.conviction<75 then return true end
        end
        return yes
    end)
end
function resolve(state,day,roll,needs)
    local c=state.charter
    local b=c and c.bill
    if not b or state.regime~='commune' or not b.hearing or day<b.due or #roll==0 then return end
    local r=count(state,roll,needs)
    if r.pass then c.laws[b.key]=not b.repeal end
    local entry={day=day,key=b.key,repeal=b.repeal,pass=r.pass,yes=r.yes,total=r.total,
        sy=r.sy,st=r.st,forVotes=r.forVotes,seats=r.seats,hearing=b.hearing}
    table.insert(c.history,entry)
    c.bill=nil
    return r
end
