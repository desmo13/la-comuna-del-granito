--@ module=true
local model=reqscript('internal/comuna/consejos')
local politics=reqscript('internal/comuna/ideologia')
local native=reqscript('internal/comuna/economia_df')
local art=reqscript('internal/comuna/graficos')
local dialogs=dfhack.screen and dfhack.screen.paintTile and reqscript('internal/comuna/pizarra').forSection('sindicatos',false) or require('gui.dialogs')
local utils=require('utils')
local function enc(s) return (s:gsub('[^\n]+',dfhack.utf2df)) end
local function name(id)
    local u=df.unit.find(id)
    return u and dfhack.df2utf(dfhack.translation.translateName(dfhack.units.getVisibleName(u))) or 'Ausente'
end
local function sector(job,reactions)
    if not job then return end
    local kind=df.job_type_class[df.job_type.attrs[job.job_type].type]
    if kind=='Hauling' then return 'transporte' end
    local k=native.sector(job,reactions)
    return k=='bebidas' and 'campo' or k
end
local function freeHall(state,z)
    return z and df.building_civzonest:is_instance(z) and z.type==df.civzone_type.MeetingHall
        and z.location_id<0 and not (state.justice and reqscript('internal/comuna/tribunal').reserved(state,z.id)) and not (state.science and state.science.hall and state.science.hall.id==z.id)
        and not (state.foreign and state.foreign.hall and state.foreign.hall.id==z.id)
        and not (state.archiveHall and state.archiveHall.id==z.id)
        and not (state.memoria and state.memoria.halls[tostring(z.id)])
end
local function office(state,save,home)
    local book=state.unions
    local title='Casa de los Sindicatos'
    local list={}
    local function release()
        if not book.hall then return end
        local old=df.building.find(book.hall.id)
        if freeHall(state,old) and old.name==title then old.name=enc(book.hall.previous) end
        book.hall=nil
    end
    for _,z in ipairs(df.global.world.buildings.other.ACTIVITY_ZONE) do
        if freeHall(state,z) and (not book.hall or book.hall.id~=z.id) then
            local id=z.id
            local label=z.name~='' and dfhack.df2utf(z.name) or 'Zona de reunión '..z.zone_num
            local text=('%s (x %d, y %d, z %d)'):format(label,z.centerx,z.centery,z.z)
            list[#list+1]={text=enc(text),on_select=function()
                dialogs.showYesNoPrompt(title,enc('¿Establecer la sede en '..label..'?'),COLOR_WHITE,function()
                    local live=df.building.find(id)
                    if freeHall(state,live) then
                        release()
                        book.hall={id=id,previous=dfhack.df2utf(live.name)}
                        live.name=title
                        save()
                    end
                    home()
                end,home)
            end}
        end
    end
    if book.hall then
        list[#list+1]={text='Retirar la sede',on_select=function() release();save();home() end}
    end
    if #list==0 then return dialogs.showMessage(title,enc('Dibuja una zona de reunión libre.'),COLOR_WHITE,home) end
    dialogs.showListPrompt(title,enc('Elige una sala para los ocho consejos.'),COLOR_WHITE,list,nil,home)
end
local function member(v,record,day,reactions)
    local u,p=v.unit,v.profile
    local work=sector(u.job.current_job,reactions)
    local trade=native.occupation(u)
    if trade=='bebidas' then trade='campo' end
    if work then record.work,record.seen=work,day end
    local recent=record.seen and day-record.seen<=7 and record.work
    local k=trade
    if df.profession.attrs[u.profession].military then k='milicia'
    elseif recent and (not trade or recent~='transporte') then k=recent end
    if not k and df.profession[u.profession]=='PEASANT' then k='transporte' end
    local injured=false
    -- Sólo heridas nuevas sin atacante observadas durante una actividad laboral.
    local newest=record.wound or -1
    for _,w in ipairs(u.body.wounds) do
        if record.wound and w.id>record.wound and w.attacker_unit_id<0 and w.syndrome_id<0
            and (work or record.seen and day-record.seen<=1) then injured=true end
        newest=math.max(newest,w.id)
    end
    record.wound=newest
    if not k then return end
    local s=p.signals
    return k,{id=u.id,ideology=p.ideology,conviction=p.conviction,awareness=p.awareness,
        support=p.satisfaction,mood=s.mood,hungry=s.hungry or s.thirsty,comfort=s.comfort,injured=injured,
        skill=dfhack.units.getNominalSkill(u,df.job_skill.LEADERSHIP)+dfhack.units.getNominalSkill(u,df.job_skill.PERSUASION)}
end

-- Sólo se reanudan trabajos detenidos por este controlador. Las urgencias
-- médicas y el transporte de pacientes quedan fuera del paro.
function enforce(book,reactions,day)
    local strike={}
    for _,k in ipairs(model.groups) do
        local g=book[k]
        if g and g.stop and day<g.stop then strike[k]=true end
    end
    if not next(strike) and not next(book.held) then return false end
    local held,changed,released={},false,false
    for _,job in utils.listpairs(df.global.world.jobs.list) do
        local id=tostring(job.id)
        local k=sector(job,reactions)
        local cls=df.job_type_class[df.job_type.attrs[job.job_type].type]
        local affected=k and strike[k] and cls~='Medicine' and
            (k~='transporte' or df.job_type[job.job_type]=='StoreItemInStockpile')
        if book.held[id]==job.job_type then
            if affected then held[id]=job.job_type
            else
                job.flags.suspend=false
                released,changed=true,true
            end
        elseif affected and not job.flags.suspend and not dfhack.job.getWorker(job) and not job.flags.special then
            job.flags.suspend=true
            held[id]=job.job_type
            changed=true
        end
    end
    for id in pairs(book.held) do if not held[id] then changed=true end end
    book.held=held
    if released then dfhack.job.checkBuildingsNow();dfhack.job.checkDesignationsNow() end
    return changed
end

function attach(state,dayNumber,save,announce)
    local book=state.unions or {records={},held={}}
    state.unions=book
    local reactions=native.reactionMap()
    local controller={}
    function controller.enforce()
        if enforce(book,reactions,dayNumber()) then save() end
    end
    function controller.tick(roll)
        local day=dayNumber()
        if book.day and book.day>=day then return end
        local members={}
        for _,k in ipairs(model.groups) do members[k]={} end
        for _,v in ipairs(roll) do
            local id=tostring(v.id)
            local rec=book.records[id] or {}
            book.records[id]=rec
            local k,p=member(v,rec,day,reactions)
            if k then
                local d=state.defense
                if d and d.economy and (k=='metal' or k=='industria' or k=='transporte' or k=='sanidad') then
                    p.support=math.max(0,p.support-math.min(18,3+d.burden//5))
                end
                table.insert(members[k],p)
                if p.injured then announce(model.names[k]..' · Posible accidente laboral','accidente',k,nil,v) end
            end
        end
        local result=model.tick(book,day,members,state.planning and state.planning.active,announce,
            state.charter and state.charter.laws.autonomia,state.science,
            state.science and reqscript('internal/comuna/ciencia').petition)
        if next(result) then
            reqscript('internal/comuna/poblacion').census(state,day,function() end,'consejo',function(p,u)
                if result[u.id] then return result[u.id]*(.5+p.awareness/100) end
            end)
        end
        enforce(book,reactions,day)
        save()
    end
    function controller.open(back)
        local day=dayNumber()
        local function row(label,fn) return {text=enc(label),on_select=fn} end
        local function menu(title,body,items,leave)
            items[#items+1]=row('Volver',leave)
            dialogs.showListPrompt(enc(title),art.heading('sindicatos',enc(table.concat(body,'\n'))),
                COLOR_WHITE,items,nil,leave)
        end
        local function home() controller.open(back) end
        local function show(k)
            local g=book[k]
            local function refresh() show(k) end
            local lines={
                ('Representante: %s · %d de %d votos'):format(name(g.rep),g.votes,g.electorate),
                ('Próxima elección en %d días · Influencia %d%%'):format(g.elected+(g.autonomy and 42 or 84)-day,g.influence),
                ('Satisfacción %d/100 · Estrés grave %d · Hambre o sed %d'):format(g.satisfaction,g.stressed,g.hungry),
                ('Prioridad del plan: %s · Confianza %+d'):format(({'Baja','Media','Alta'})[g.priority] or 'Sin objetivo',g.trust),
            }
            if g.incident then lines[#lines+1]=('Último accidente probable hace %d días.'):format(day-g.incident) end
            for _,c in ipairs(politics.currents) do
                lines[#lines+1]=('%s  %d'):format(c.label,g.dist[c.key] or 0)
            end
            local items={row('Consultar afiliados',function()
                local names={}
                for _,id in ipairs(g.members) do names[#names+1]=name(id) end
                table.sort(names)
                dialogs.showMessage(enc(model.names[k]),enc(table.concat(names,'\n')),COLOR_WHITE,refresh)
            end)}
            if g.last then lines[#lines+1]=g.last end
            if g.stop then lines[#lines+1]=('Paro en curso · quedan %d días'):format(g.stop-day) end
            local c=g.claim
            if c then
                local label=c.agreed and 'Compromiso' or c.rejected and 'Rechazada' or 'Reivindicación'
                lines[#lines+1]=label..' · '..model.claims[c.kind]
                lines[#lines+1]=('Plazo: %d días · Días seguidos de cumplimiento: %d/3'):format(c.due-day,c.good or 0)
                if c.kind=='ciencia' then
                    local p=reqscript('internal/comuna/ciencia').projects[c.project]
                    lines[#lines+1]='Descubrir · '..p.name
                    items[#items+1]=row('Abrir la Academia',function() reqscript('comuna').academy.open(refresh) end)
                end
                if c.kind=='descanso' then lines[#lines+1]='Menos de '..c.base..' afiliados con estrés grave.' end
                if c.kind=='bienestar' then lines[#lines+1]='Alcanzar 55 puntos de satisfacción.' end
                if c.kind=='seguridad' then lines[#lines+1]='Pasar siete días sin otro accidente probable.' end
                if not c.agreed and not c.rejected then
                    local function offer(text,key)
                        items[#items+1]=row(text,function()
                            if model.negotiate(g,day,key) then save() end
                            refresh()
                        end)
                    end
                    offer('Firmar un compromiso de 14 días','pacto')
                    if g.autonomy or g.satisfaction>=30 then offer('Negociar 28 días a cambio de menos confianza','prorroga') end
                    offer('Rechazar y afrontar un paro al día siguiente','rechazar')
                end
                if c.kind=='plan' then
                    lines[#lines+1]='Se pide una meta con prioridad media o alta.'
                    local plan=state.planning and state.planning.active
                    local goal=plan and plan.goals[k]
                    if plan and k=='campo' and (not goal or goal.target==0) then goal=plan.goals.bebidas end
                    if goal and goal.target>0 and goal.priority==1 then
                        items[#items+1]=row('Subir a media la prioridad del sector',function()
                            goal.priority=2;save();refresh()
                        end)
                    end
                end
            end
            menu('Consejo · '..model.names[k],lines,items,home)
        end
        local items={}
        for _,k in ipairs(model.groups) do
            local g=book[k]
            local status=g.stop and 'Huelga' or g.claim and (g.claim.agreed and 'Pacto' or 'Demanda') or 'En actividad'
            local tag=#g.members==0 and 'Sin afiliados' or ('%d %s · %d/100 · %s'):format(#g.members,
                #g.members==1 and 'afiliado' or 'afiliados',g.satisfaction,status)
            items[#items+1]={text=enc(model.names[k]..'  '..tag),on_select=function()
                if #g.members>0 then show(k)
                else dialogs.showMessage(enc(model.names[k]),'El consejo se forma al incorporarse trabajadores.',COLOR_WHITE,home) end
            end}
        end
        local seat=book.hall and df.building.find(book.hall.id)
        items[#items+1]=row(freeHall(state,seat) and ('Sede sindical · zona %d · gestionar'):format(seat.zone_num)
            or 'Establecer la sede sindical',function() office(state,save,home) end)
        menu('Casa de los Sindicatos',{book.minas.autonomy and 'Consejos obreros · Elecciones cada 42 días' or 'Consejos obreros · Elecciones cada estación',
            'Consulta afiliados y negocia antes del vencimiento.'},items,back)
    end
    return controller
end
