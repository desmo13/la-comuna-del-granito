--@ module=true
-- Campañas del mapa político. Nunca se crean unidades ni se cambia la diplomacia de DF.
local law=reqscript('internal/comuna/constitucion')
local diplomacy=reqscript('internal/comuna/exterior')
local function clamp(n,a,b) return math.max(a,math.min(b,math.floor(n))) end
function init(s,day)
    s.defense=s.defense or {since=day,history={},records={},squads={},cool={},peace={},native={},reports={},
        calls={},stock={},burden=0,standing=0,damage={},reserve={},deaths=0}
    return s.defense
end
function conflict(d) return d.active and d.active.phase=='guerra' or next(d.native)~=nil end
function important(d)
    return next(d.native)~=nil or d.active and d.active.phase=='guerra' and
        (d.active.size>=10 or d.active.round>0)
end
difficulties={
    {name='Diplomática',factor=0,wait=0,grace=0,pop=0},
    {name='Cauta',factor=70,wait=252,grace=168,pop=35},
    {name='Ordinaria',factor=100,wait=168,grace=84,pop=20},
    {name='Exigente',factor=125,wait=112,grace=84,pop=20},
}
function difficulty(d) return difficulties[d.difficulty] or difficulties[3] end
function configure(e,i)
    if not difficulties[i] then return 'Nivel desconocido.' end
    e.d.difficulty=i
    e.log('campana','Dificultad · '..difficulty(e.d).name,'La decisión se aplica a nuevas campañas simuladas.')
    return 'Dificultad actualizada para futuros frentes.'
end
local profiles={
    EVIL={'Goblins',2,2,5,'Contingentes mixtos'},SKULKING={'Kobolds',1,3,2,'Compañías dispersas'},
    CG19_ORCO={'Orcos del pedregal',2,3,5,'Clanes de temporada'},
    CG19_RATA={'Rateros de la sal',4,2,4,'Casas mercantes'},
    CG19_UMBRIO={'Enanos de la escoria',5,4,2,'Liga de fundidores'},
    CG19_KOBOLD={'Kobolds de las postas',3,4,1,'Consejos de correos'},
    CG19_SAURIO={'Saurios del estuario',2,4,3,'Ciudades fluviales'},
    MOUNTAIN={'Enanos',4,4,2,'Cuerpos regulares'},DARK_FORTRESS={'Goblins',2,2,5,'Contingentes mixtos'},
    FOREST={'Elfos',2,4,3,'Compañías pequeñas'},PLAINS={'Humanos',3,3,4,'Levas regionales'},
}
-- Una estimación logística para la campaña. Nunca altera atributos de criaturas.
function profile(code,sites,seen,resources)
    local p=profiles[code] or {'Otra civilización',2,3,2}
    local economy=math.min(8,sites)
    local strength=p[2]+p[3]+math.min(5,p[4]+sites//3)+economy
    local x={name=p[1],code=code,sites=sites,weight=strength,estimate=p[5],
        -- Cohesión, logística y volumen relativo. Unidades de la simulación.
        cohesion=p[3],logistics=p[2],volume=p[4]}
    if seen and seen.total>0 then
        x.seen=seen
        x.estimate=nil
        x.cohesion=clamp(1+seen.discipline//3,1,6)
        x.logistics=clamp(1+seen.armored*4//seen.total,1,5)
        x.volume=clamp(1+seen.total//6,1,6)
        x.weight=clamp(strength//2+seen.experience//2+seen.discipline//3+
            (seen.armored*5+seen.creatures*3)//seen.total,3,30)
    end
    if resources then
        x.resources=resources
        x.weight=x.weight+math.min(4,resources.metals//4+resources.pack//2)
    end
    return x
end
function pressure(d,p,a)
    local x=d.stock
    local wealth=clamp((x.wealth or 0)//15000,0,20)
    local industry=clamp((x.industry or 0)*2+(x.metal or 0)//10,0,20)
    local enmity=clamp((55-p.relation)//2,0,28)
    local past=math.min(12,(d.calls[p.key] or 0)*3)
    local score=clamp(x.pop//3+wealth+industry+enmity+past+(p.war and 16 or 0),0,100)
    local difficultyFactor=difficulty(d).factor
    local size=clamp((2+score*(a.weight+a.volume)//80)*difficultyFactor//100,2,math.max(2,x.pop//3))
    return score,size,math.max(84,252-score*2)
end
local function start(e,p,a)
    local d=e.d
    local pressureValue,size=pressure(d,p,a)
    local kind=p.crown and 'Independencia' or 'Frontera'
    d.active={key=p.key,civ=p.civ,name=p.name,kind=kind,day=e.day,due=e.day+14,phase='ultimatum',
        size=size,pressure=pressureValue,profile=a,round=0,balance=0,parts={}}
    d.calls[p.key]=(d.calls[p.key] or 0)+1
    e.log('campana','Ultimátum militar · '..p.name,kind..' · exige limitar las exportaciones por una estación. Plazo de 14 días. Campaña simulada.')
    e.alert('Ultimátum militar de '..p.name..'. Abre Defensa para responder.')
end
local function mood(d,amount) d.standing=clamp(d.standing+amount,-20,15) end
local function finish(e,result,delta)
    local d=e.d
    local f=d.active
    local p=e.s.foreign.partners[f.key]
    if p then
        p.front=nil
        p.relation=diplomacy.clamp(p.relation+delta)
        local _,_,interval=pressure(d,p,f.profile)
        d.cool[f.key]=e.day+interval
    end
    if result=='Paz negociada' then d.peace[f.key]=e.day+336 end
    f.finish,f.result=e.day,result
    table.insert(d.history,f)
    d.active=nil
    if not conflict(d) then d.economy=false;d.general=false end
    e.log('campana',result..' · '..f.name,'Campaña simulada de '..(e.day-f.day)..' días. Balances de campaña · '..f.round..'.')
end
function decide(e,k)
    local d=e.d
    local f=d.active
    if not f then return 'No hay un frente abierto.' end
    local p=e.s.foreign.partners[f.key]
    if not p or not p.live then return 'El contacto ya no está disponible.' end
    if f.phase=='ultimatum' then
        if k=='ceder' then
            e.s.foreign.concession=math.max(e.s.foreign.concession or 0,e.day+84)
            finish(e,'Acuerdo de exportación',12)
            mood(d,-2)
            return 'Se reducen las exportaciones automáticas durante 84 días.'
        elseif k=='rechazar' then
            f.phase,f.due='guerra',e.day+28
            p.front=true
            p.relation=diplomacy.clamp(p.relation-10)
            e.log('campana','Guerra · '..f.kind,p.name..'. Se interrumpe el comercio bilateral de la comuna. Conflicto simulado.')
            return 'Se abre el frente. Primer balance en 28 días.'
        end
    elseif k=='tregua' and f.phase=='guerra' and (f.pauseUntil or 0)<=e.day then
        f.phase,f.due,f.pauseUntil='tregua',e.day+42,e.day+126
        if not next(d.native) then d.economy,d.general=false,false end
        e.s.foreign.concession=math.max(e.s.foreign.concession or 0,f.due)
        e.log('campana','Tregua de 42 días · '..f.name,'Concesión comercial temporal. Las hostilidades nativas siguen su curso.')
        return 'Tregua acordada. Puedes negociar la paz.'
    elseif k=='paz' and f.phase~='ultimatum' then
        if f.phase~='tregua' and f.balance<2 and f.round<4 then return 'Negocia una tregua o espera un balance favorable.' end
        if f.balance<1 then
            e.s.foreign.concession=math.max(e.s.foreign.concession or 0,e.day+84)
            mood(d,-2)
        else mood(d,4) end
        finish(e,'Paz negociada',20)
        return 'Tratado local por un año. La paz nativa depende de DF.'
    end
    return 'Decisión no disponible.'
end
function allies(e,p)
    local f=e.d.active
    if not f or f.phase~='guerra' or f.ally or not p or p.site or p.key==f.key or p.crown
        or not diplomacy.agreement(e.s.foreign,p,'friend',e.day) or p.relation<55 then
        return 'Hace falta un aliado disponible con amistad y relación de al menos 55.'
    end
    f.ally=p.key
    p.relation=p.relation-5
    e.log('campana','Cooperación de '..p.name,'Apoyo logístico en los balances simulados del frente de '..f.name..'.')
    return 'Acuerdo de ayuda firmado.'
end
function aid(e,f)
    local p=f.ally and e.s.foreign.partners[f.ally]
    return p and diplomacy.agreement(e.s.foreign,p,'friend',e.day) and 6 or 0
end
local function round(e,f)
    local d=e.d
    local x=d.stock
    local effort=math.min(30,(d.deployed or 0)*30//math.max(1,f.size))
    local support=aid(e,f)
    local ours=effort+(d.ready or 0)//3+support+(d.economy and 5 or 0)-(x.short and 12 or 0)
    local endurance=math.min(f.round,f.profile.logistics+f.profile.cohesion)
    local theirs=16+f.profile.cohesion+f.profile.weight+f.size//3+endurance
    local delta=ours>=theirs+4 and 1 or ours<=theirs-4 and -1 or 0
    f.round,f.balance=f.round+1,f.balance+delta
    local title=delta==1 and 'Avance' or delta==-1 and 'Retroceso' or 'Estancamiento'
    local text=('%s · capacidad %d frente a presión %d. Ayuda %d. Simulación sin bajas generadas.'):format(f.name,ours,theirs,support)
    table.insert(f.parts,{day=e.day,title=title,text=text})
    e.log('campana',title..' · '..f.kind,text)
    f.due=e.day+28
    if f.balance>=3 then
        mood(d,6)
        finish(e,'Victoria política',10)
    elseif f.balance<=-3 then
        mood(d,-8)
        e.s.foreign.concession=math.max(e.s.foreign.concession or 0,e.day+168)
        finish(e,'Derrota política',-8)
    end
end
function review(e)
    local d,s=e.d,e.s
    if d.reviewed==e.day then return end
    d.reviewed=e.day
    local f=d.active
    if f then
        local p=s.foreign.partners[f.key]
        if not p or not p.live then finish(e,'Contacto perdido',0)
        elseif e.day>=f.due then
            if f.phase=='ultimatum' then decide(e,'ceder')
            elseif f.phase=='tregua' then
                f.phase,f.due='guerra',e.day+28
                e.log('campana','Fin de la tregua',f.name..' · se reanuda el conflicto simulado.')
            else round(e,f) end
        end
        return
    end
    -- Protección de la colonia y de la primera etapa de la república.
    local settings=difficulty(d)
    if settings.factor==0 or s.regime~='commune' or not s.foreign.independence or d.stock.pop<settings.pop or
        e.day-s.foreign.independence<settings.grace or e.day-d.since<settings.grace or next(d.native) or
        d.lastSiege and e.day-d.lastSiege<84 then return end
    if e.prepareProfiles then e.prepareProfiles(e) end
    local best,highest
    for key,p in pairs(s.foreign.partners) do
        local crown=p.crown and s.foreign.rejectedCrown and not p.recognition
        local border=not p.crown and (p.war or p.embargo and p.relation<=20)
        local a=e.profiles[key]
        if p.live and not p.site and a and (crown or border and a.sites>0) and
            e.day>=(d.cool[key] or 0) and e.day>=(d.peace[key] or 0) then
            local score=pressure(d,p,a)
            if score>=25 and (not highest or score>highest or score==highest and key<best.key) then best,highest=p,score end
        end
    end
    if best and e.day>=(d.nextFront or 0) then
        start(e,best,e.profiles[best.key])
        d.nextFront=e.day+settings.wait
    end
end

function mobilize(e,economy)
    local d=e.d
    local k=economy and 'economy' or 'general'
    if not d[k] then
        if not conflict(d) or economy and not important(d) then return 'Falta un conflicto de entidad suficiente.' end
        if e.s.charter then
            local r=law.scrutinize(e.s,e.roll,function(v)
                local p=v.profile
                return next(d.native)~=nil or p.satisfaction>=45 and (p.ideology~='corona' or not d.active
                    or d.active.kind~='Independencia') or p.ideology=='central' and not d.stock.short
            end)
            if not r.pass then return ('Rechazada · %d de %d votos.'):format(r.yes,r.total) end
        end
    end
    d[k]=not d[k]
    local title=(economy and 'Economía de guerra' or 'Movilización general')..(d[k] and ' activada' or ' desactivada')
    e.log('campana',title,'La decisión afecta a la administración local. Las órdenes de las escuadras se mantienen.')
    return title
end
function opinion(d,id,ideology)
    local n=d.standing//2-d.burden//5
    if d.general and ideology=='anarquia' then n=n-4 end
    if d.economy and ideology=='central' and not d.stock.short then n=n+3 end
    if d.active and d.active.kind=='Independencia' and ideology=='corona' then n=n-6 end
    if d.stock.short and conflict(d) then n=n-5 end
    local rec=d.records[tostring(id)]
    if rec then n=n+(rec.medal and 3 or 0)-(rec.grief or 0) end
    return n
end
