--@ module=true
-- La jurisdicción de la comuna se limita al ejercicio de los cargos públicos.
-- Las referencias de Justicia de DF tienen un índice aparte y nunca pasan por act().
local archive=reqscript('internal/comuna/archivo')
local person=archive.person

labels={sospecha='Sospecha',instruccion='Instrucción',acusacion='Acusación',defensa='Defensa presentada',
    fallo='Condena recurrible',recurso='En revisión',absuelto='Absolución',archivo='Sobreseimiento',
    firme='Condena firme',reintegrado='Reinserción'}
function init(s)
    s.justice=s.justice or {cases={},index={},native={},crises={},cool={},offices={},reports={},samples={},
        barred={},privilege={},reforms={},halls={},pending={},trust=0}
    return s.justice
end
function reserved(s,id)
    local halls=s.justice.halls
    return halls.tribunal and halls.tribunal.id==id or halls.control and halls.control.id==id
end
function eligible(s,id,day)
    local j=s.justice
    return not restricted(s,id) and not (j and j.recalled and (j.recalled[tostring(id)] or 0)>day)
end
function restricted(s,id)
    local j=s.justice
    return j and j.barred[tostring(id)]~=nil
end
local function note(e,c,msg,public)
    table.insert(c.steps,{day=e.day,text=msg})
    if public then
        local people={c.subject}
        if c.agent then people[#people+1]=c.agent end
        if c.judge then people[#people+1]=c.judge end
        if c.reviewer then people[#people+1]=c.reviewer end
        e.log('justicia','Expediente '..c.id..' · '..labels[c.stage],c.subject.name..' · '..msg,people)
    end
    return msg
end

-- Sólo se añade prueba documental cuando existe una segunda observación distinta.
-- Un vínculo, una vivienda o una denuncia por sí solos nunca acreditan un abuso.
function signal(e,key,v,title,source,text,breach,witness,explanation)
    local d=e.d
    local c=d.cases[d.index[key]]
    if not c then
        c={id=#d.cases+1,subject=person(v),title=title,day=e.day,stage='sospecha',
            documents={},submitted=0,steps={},observers={},instructors={},testimony={},explanation=explanation}
        d.cases[c.id],d.index[key]=c,c.id
        note(e,c,'Indicio registrado. Falta contrastar los hechos.')
    end
    if c.stage~='sospecha' and c.stage~='instruccion' then return c end
    if explanation then c.explanation=explanation end
    for _,r in ipairs(c.documents) do if r.source==source then return c end end
    table.insert(c.documents,{source=source,text=text,day=e.day,breach=breach or false})
    if witness and witness.id~=v.id then
        c.observers[tostring(witness.id)]={person=person(witness),text=text,day=e.day}
    end
    return c
end

local function proof(c)
    local violation=false
    for i=1,c.submitted do
        if c.documents[i].breach then violation=true end
    end
    return violation and c.submitted>=2
end
function recused(e,c,v)
    if not v or v.id==c.subject.id or c.observers[tostring(v.id)] or c.instructors[tostring(v.id)] then return true end
    local u=e.people[c.subject.id]
    return u and e.link(u,v)~=nil
end
local function sentence(e,c)
    c.stage,c.untilDay='firme',e.day+84
    local k=tostring(c.subject.id)
    e.d.barred[k]=(e.d.barred[k] or 0)+1
    e.d.trust=math.max(-20,e.d.trust-4)
    return note(e,c,'Hecho acreditado · '..c.title..'. Se suspenden las competencias durante 84 días. Cabe solicitar la revocación.',true)
end
function tick(e)
    local d=e.d
    for _,c in ipairs(d.cases) do
        if c.stage=='fallo' and e.day>c.deadline then sentence(e,c)
        elseif c.stage=='firme' and e.day>=c.untilDay then
            local k=tostring(c.subject.id)
            if d.barred[k]==1 then d.barred[k]=nil else d.barred[k]=d.barred[k]-1 end
            c.stage='reintegrado'
            note(e,c,'Finalizada la suspensión. Recupera la elegibilidad y las competencias que conserve.',true)
        end
    end
end

function act(e,c,action,id)
    local d,day=e.d,e.day
    if not c or d.cases[c.id]~=c or c.stage==nil then return 'El expediente no pertenece a esta jurisdicción.' end
    local stage=c.stage
    local judge=e.official('juez')
    local inspector=e.official('control')
    if action=='investigar' and stage=='sospecha' then
        if not inspector or inspector.id==c.subject.id or c.observers[tostring(inspector.id)] or e.link(inspector,c.subject) then
            return 'Hace falta un responsable de Control sin vínculos con la persona investigada.'
        end
        c.instructors[tostring(inspector.id)]=true
        c.stage,c.agent,c.began='instruccion',person(inspector),day
        c.due=day+math.max(1,6-e.d.stats.eficiencia//25-(e.seat.control and 1 or 0))
        return note(e,c,inspector.name..' abre diligencias. '..archive.date(c.due)..' para presentar pruebas.')
    elseif action=='testigo' and (stage=='instruccion' or stage=='acusacion') then
        local t=c.observers[tostring(id)]
        if t and e.people[id] and not c.testimony[tostring(id)] then
            c.testimony[tostring(id)]=t
            return note(e,c,t.person.name..' ratifica su intervención en el registro del día '..(t.day%336+1)..'.')
        end
    elseif stage=='instruccion' then
        if day<c.due then return 'Diligencias en curso hasta '..archive.date(c.due) end
        if not inspector or inspector.id==c.subject.id or c.observers[tostring(inspector.id)] or e.link(inspector,c.subject) then return 'Designa un instructor sin conflicto de intereses.' end
        c.instructors[tostring(inspector.id)]=true
        c.agent=person(inspector)
        if action=='prueba' and c.submitted<#c.documents then
            c.submitted=c.submitted+1
            return note(e,c,'Aportado · '..c.documents[c.submitted].text)
        elseif action=='acusar' and c.submitted>0 then
            if c.submitted<#c.documents then return 'Faltan documentos por presentar, incluidos posibles descargos.' end
            c.stage='acusacion'
            return note(e,c,'Acusación por '..c.title..'. Se presume la inocencia.',true)
        elseif action=='archivar' then
            if proof(c) or c.submitted<#c.documents then return 'Presenta los documentos disponibles. Si acreditan una infracción, procede el juicio.' end
            c.stage='archivo'
            return note(e,c,'Sin base documental suficiente para continuar.',true)
        end
    elseif stage=='acusacion' and (action=='impugnar' or action=='atenuante') then
        c.stage,c.defense='defensa',action
        c.hearing=day+(e.seat.tribunal and 1 or 3)
        return note(e,c,action=='impugnar' and 'La defensa impugna la suficiencia de las pruebas.' or
            'La defensa alega circunstancias atenuantes y solicita reparación.')
    elseif stage=='defensa' and action=='juzgar' then
        if day<c.hearing then return 'Vista prevista para '..archive.date(c.hearing) end
        if recused(e,c,judge) then return 'Designa un juez independiente de las partes y de la instrucción.' end
        c.judge=person(judge)
        if not proof(c) or c.defense=='impugnar' and c.explanation then
            c.stage='absuelto'
            return note(e,c,'Prueba insuficiente o contradicha. Sin sanción.',true)
        end
        c.stage,c.deadline='fallo',day+14
        return note(e,c,'Condena provisional. Recurso ante un juez distinto hasta '..archive.date(c.deadline)..'. Sin suspensión todavía.',true)
    elseif stage=='fallo' and action=='recurrir' and day<=c.deadline then
        c.stage='recurso'
        return note(e,c,'Recurso admitido. Se mantiene la presunción de inocencia.',true)
    elseif stage=='recurso' and action=='revisar' then
        if recused(e,c,judge) or judge.id==c.judge.id then
            return 'El recurso requiere otro juez imparcial. Renueva la judicatura.'
        end
        c.reviewer=person(judge)
        note(e,c,'Revisión de '..judge.name)
        if not proof(c) or c.explanation or (next(c.observers) and not next(c.testimony)) then
            c.stage='absuelto'
            return note(e,c,'Revocada por descargo o por falta de ratificación del testigo.',true)
        end
        return sentence(e,c)
    elseif stage=='firme' and action=='reparar' and not c.repair and e.people[c.subject.id] then
        c.repair=day
        c.untilDay=math.min(c.untilDay,math.max(day+7,c.untilDay-(c.defense=='atenuante' and 42 or 21)))
        return note(e,c,'Rectificación pública de '..c.subject.name..'. Rehabilitación prevista para '..archive.date(c.untilDay)..'.',true)
    end
    return 'Trámite no disponible en esta fase.'
end

-- Registro de solo lectura. Nunca se consulta la identidad secreta del autor.
function import(e,crimes)
    for _,r in ipairs(crimes) do
        local k=tostring(r.id)
        local old=e.d.native[k]
        if not old or not old.resolved and r.resolved then
            e.log('justicia',(r.resolved and 'Resolución de la fortaleza · ' or 'Justicia de la fortaleza · ')..r.title,
                'Registro nativo '..k..'. '..r.result,r.accused and {r.accused} or {})
        end
        e.d.native[k]=r
    end
end
