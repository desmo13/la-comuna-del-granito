--@ module=true
local groups=reqscript('internal/comuna/facciones')
local law=reqscript('internal/comuna/constitucion')
local science=reqscript('internal/comuna/ciencia')
local economy=reqscript('internal/comuna/quinquenio')
local politics=reqscript('internal/comuna/ideologia')
local campaign=reqscript('internal/comuna/campaign')
local cargo=reqscript('internal/comuna/cargo')
local archive=reqscript('internal/comuna/archivo')
local ui=reqscript('internal/comuna/tribuna')
local row,menu,show=ui.row,ui.menu,ui.message
local function tally(r)
    return ('Ciudadanos %d/%d · Consejos %d/%d · Escrutinio %d/%d.'):format(r.yes,r.total,r.sy,r.st,r.forVotes,r.seats)
end
local function result(r) return (r.pass and 'Aprobada. ' or 'Rechazada. ')..tally(r) end
local function agenda(k,g)
    if g.demand then return law.law(g.demand).name end
    for _,s in ipairs(economy.sectors) do
        if s.key==groups.programs[k].sector then return 'Prioridad en '..s.name end
    end
end
function open(ctx,back,onlyGroups)
    local s,day=ctx.state,ctx.day()
    local roll=ctx.voters()
    local byId=ui.identify(roll)
    local f=groups.organize(s,roll,day)
    local c=groups.session(s,day)
    local office=s.secretariat
    local function home() open(ctx,back,onlyGroups) end
    local function log(title,body,people,kind)
        local entry=archive.add(ctx.book,day,kind or 'congreso',title,body,people)
        if kind=='eleccion' then entry.elected=s.secretariat~=nil end
        ctx.save()
    end
    local function nominate(v,source)
        if not v then return home() end
        local title=source or 'Candidatura individual'
        ui.confirm(title,'¿Votar la candidatura de '..v.name..'? Si se rechaza, habrá que esperar a la próxima estación.',function()
            local current=cargo.holder()
            local msg,r=groups.elect(s,day,roll,v,current and current.id==v.id,
                function() return cargo.appoint(df.unit.find(v.id)) end,politics.supportsCandidate)
            if r then
                if r.pass then ctx.voters('congreso') end
                local body=title..'. '..tally(r)
                if r.pass then body=body..' Mandato de '..(s.secretariat.until_season-day//84)..' estaciones.' end
                log((r.pass and 'Nueva secretaría · ' or 'Candidatura rechazada · ')..v.name,body,{archive.person(v)},'eleccion')
                msg=msg..'\n'..tally(r)
            end
            show('Acta del congreso',msg or 'Candidatura no disponible.',home)
        end,home)
    end
    local eligible=c and campaign.canNominate(s,day//84)
    local function factions(leave)
        local rows,participants={},0
        local function refresh() factions(leave) end
        for _,k in ipairs(groups.order) do
            local g,program=f.groups[k],groups.programs[k]
            if g then
                participants=participants+#g.members
                local leader=byId[g.leader]
                rows[#rows+1]=row(('%s · %d (%+d) · influencia %d%%'):format(program.name,#g.members,g.change,g.influence),function()
                    local details={'Portavoz · '..leader.name,program.aim..'.','Reivindicación · '..agenda(k,g),
                        ('Satisfacción media %d/100 · Hambre o sed grave %d'):format(g.support,g.need)}
                    local choices={}
                    if eligible then choices[#choices+1]=row('Presentar a '..leader.name,function() nominate(leader,program.name) end) end
                    choices[#choices+1]=row('Consultar programa y objetivos',function()
                        local lines={program.aim}
                        for _,id in ipairs(program.laws) do
                            lines[#lines+1]=(law.active(s,id) and 'Vigente · ' or 'Pendiente · ')..law.law(id).name
                        end
                        for _,sector in ipairs(economy.sectors) do
                            if sector.key==program.sector then lines[#lines+1]='Sector preferente · '..sector.name end
                        end
                        show(program.name,table.concat(lines,'\n'),refresh)
                    end)
                    for _,id in ipairs(g.members) do
                        local v=byId[id]
                        choices[#choices+1]=row(v.name..' · '..politics.label(v.profile.ideology),function() ctx.profile(v,refresh) end)
                    end
                    menu('congreso',program.name,details,choices,refresh)
                end)
            end
        end
        menu('congreso','Facciones políticas',{'Afiliación y variación diaria · '..(#roll-participants)..' sin afiliar',
            eligible and 'Elige una agrupación para presentar a su portavoz.' or 'Los portavoces representan a sus afiliados en el congreso.'},rows,leave)
    end
    if onlyGroups then return factions(back) end
    local sys=s.charter and law.systems[s.charter.system]
    local body={sys and sys.name or 'Votación directa por mayoría simple.',sys and sys.rule or 'Sin constitución vigente.'}
    if office and office.promise then
        body[#body+1]='Compromiso · '..law.law(office.promise.key).name..' · '..(office.checked or archive.date(office.promise.due))
    end
    local rows={}
    if s.justice and s.justice.pending.kind then
        rows[#rows+1]=row('Convocar congreso extraordinario · crisis',function() ctx.justice(5,home) end)
    end
    if s.local_editions==0 then
        body[#body+1]='Imprime el primer número de La Voz del Granito para abrir el congreso.'
    elseif not c then
        rows[#rows+1]=row('Convocar el pleno anual',function()
            if groups.convene(s,day) then log('Apertura del congreso anual',#roll..' votantes presentes. '..body[1]) end
            home()
        end)
    end
    if office then
        body[#body+1]=('Secretaría · %s · %d estaciones restantes'):format(office.name,office.until_season-day//84)
    elseif c and not eligible then body[#body+1]='Se admitirán candidaturas la próxima estación.' end
    rows[#rows+1]=row(eligible and 'Candidaturas de las facciones' or 'Facciones y programas',function() factions(home) end)
    if eligible then
        rows[#rows+1]=row('Presentar una candidatura individual',function()
            local choices={}
            for _,v in ipairs(roll) do choices[#choices+1]=row(v.name..' · '..politics.label(v.profile.ideology),function() nominate(v) end) end
            menu('congreso','Elección de la secretaría',body,choices,home)
        end)
    end
    if office and office.manifesto=='unused' then
        rows[#rows+1]=row('Encargar un manifiesto de autogobierno',function()
            if campaign.commissionManifesto(s) then ctx.save() end
            home()
        end)
    elseif office then body[#body+1]=office.manifesto=='queued' and 'Manifiesto pendiente de impresión.' or 'Manifiesto publicado.' end
    if c then
        if not c.evaluation then
            rows[#rows+1]=row('Evaluar al gobierno',function()
                local r=groups.evaluate(s,day,roll)
                if r then log('Evaluación del gobierno',('Satisfacción media %d/100. Hambre o sed grave en %d de %d adultos.'):format(r.support,r.need,r.total)) end
                home()
            end)
        else
            body[#body+1]=('Evaluación · %d/100 · Necesidad grave %d/%d'):format(c.evaluation.support,c.evaluation.need,c.evaluation.total)
            if office and not c.confidence then
                rows[#rows+1]=row('Moción de confianza',function()
                    ui.confirm('Moción de confianza','¿Votar la continuidad de '..office.name..'? Si pierde, cesa el mandato y el cargo queda provisional.',function()
                        local r=groups.confidence(s,day,roll)
                        if not r then return home() end
                        local title=(r.pass and 'Ratificación de ' or 'Fin del mandato de ')..office.name
                        log(title,tally(r),{archive.person(byId[office.id] or office)},'gobierno')
                        show('Moción de confianza',title..'\n'..tally(r),home)
                    end,home)
                end)
            end
        end
        if s.regime=='commune' then
            rows[#rows+1]=row(s.charter and 'Debatir reformas y leyes' or 'Debatir la constitución',function() ctx.laws(home) end)
        end
        if c.pact then
            body[#body+1]='Acuerdo firmado · '..law.law(c.pact.key).name
        elseif s.charter then
            rows[#rows+1]=row('Negociar un acuerdo entre facciones',function()
                local choices={}
                for _,a in ipairs(groups.order) do
                    for _,b in ipairs(groups.order) do
                        local key=groups.terms(s,day,a,b)
                        if key then
                            local title=groups.programs[a].name..' y '..groups.programs[b].name
                            local subject=law.law(key).name
                            choices[#choices+1]=row(title..' · '..subject,function()
                                ui.confirm('Acuerdo anual',title..'. ¿Presentar «'..subject..'» a cambio de apoyo electoral mutuo? Los más convencidos mantienen su voto.',function()
                                    if groups.agree(s,day,a,b) then
                                        log('Pacto · '..title,'Ambas delegaciones presentan la ley «'..subject..'».',
                                            {archive.person(byId[f.groups[a].leader]),archive.person(byId[f.groups[b].leader])})
                                    end
                                    home()
                                end,home)
                            end)
                        end
                    end
                end
                menu('congreso','Acuerdos',{'La segunda facción propone la medida. Sin demanda común, la influencia de la primera permite salvar entre 20 y 45 puntos de diferencia de satisfacción.',
                    s.charter.bill and 'Resuelve primero la propuesta en curso.' or #choices==0 and 'Sin socios con demandas compatibles.' or 'Puedes firmar un pacto al año.'},choices,home)
            end)
        end
        local function motion(kind,key,name)
            ui.confirm('Votar en el pleno','¿Elevar a prioridad alta «'..name..'»? Esta votación agota el turno anual del área.',function()
                local r=groups.motion(s,day,roll,kind,key)
                if not r then return home() end
                log('Prioridad · '..name,result(r))
                show(name,result(r),home)
            end,home)
        end
        if not c.economy and s.planning and s.planning.active then
            rows[#rows+1]=row('Revisar prioridades económicas',function()
                local choices={}
                for _,sector in ipairs(economy.sectors) do
                    local g=s.planning.active.goals[sector.key]
                    if g.target>0 and g.priority<3 then
                        choices[#choices+1]=row(sector.name..' · '..economy.priorities[g.priority],function() motion('economy',sector.key,sector.name) end)
                    end
                end
                menu('congreso','Plan quinquenal',{'Un sector por año. Las metas se conservan.',#choices==0 and 'Todos los objetivos tienen prioridad alta.' or 'Elige un sector para votar.'},choices,home)
            end)
        end
        if not c.research then
            rows[#rows+1]=row('Proponer una investigación',function()
                local choices={}
                for _,branch in ipairs(science.branches) do
                    for _,key in ipairs(branch.nodes) do
                        local p,w=science.projects[key],s.science.work[key]
                        if not s.science.done[key] and not science.missing(s.science,p) and not (w and w.priority==3) then
                            choices[#choices+1]=row(p.name,function() motion('research',key,p.name) end)
                        end
                    end
                end
                menu('congreso','Mandato científico',{'El proyecto aprobado se inicia o reanuda en la Academia.',
                    #choices==0 and 'No quedan proyectos elegibles.' or 'Se mantienen los requisitos de personal, sala y materiales.'},choices,home)
            end)
        end
    end
    rows[#rows+1]=row('Consultar las actas del archivo',function() ctx.history(home) end)
    menu('congreso','Congreso del partido · '..day//336,body,rows,back)
end
