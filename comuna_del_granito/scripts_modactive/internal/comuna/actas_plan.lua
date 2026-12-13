-- Paneles de consulta y edición de la Comisión Estatal de Planificación.
--@ module=true
local model=reqscript('internal/comuna/quinquenio')
local art=reqscript('internal/comuna/graficos')
local dialogs=dfhack.screen and dfhack.screen.paintTile and reqscript('internal/comuna/pizarra').forSection('comision',false) or require('gui.dialogs')
local function enc(s) return (s:gsub('[^\n]+',dfhack.utf2df)) end
local title='Comisión Estatal de Planificación'
local function row(text,action) return {text=enc(text),on_select=action} end
local function menu(name,body,rows,back)
    rows[#rows+1]=row('Volver',back)
    local label=enc(body)
    if name==title then label=art.heading('comision',label) end
    dialogs.showListPrompt(enc(name),label,COLOR_WHITE,rows,nil,back)
end
local function show(name,body,back) dialogs.showMessage(enc(name),enc(body),COLOR_WHITE,back) end
local function rate(n,goal)
    return goal>0 and ('%d / %d (%d%%)'):format(n,goal,model.percent(n,goal)) or ('%d · sin meta'):format(n)
end
local function reserves(s)
    if not s then return 'Sin observaciones de existencias.' end
    local lines={
        ('Ciudadanos: %d. Comida disponible: %d. Bebidas: %d.'):format(s.pop,s.food,s.drink),
        ('Con hambre grave: %d. Con sed grave: %d.'):format(s.hungry,s.thirsty),
        ('Alimentos: %s. Bebida: %s.'):format(s.foodLow and 'escasez' or 'suficiente',s.drinkLow and 'escasez' or 'suficiente'),
        ('Madera: %d. Piedra sin mineral: %d. Mineral: %d.'):format(s.wood,s.stone,s.ore),
        ('Barras de metal: %d. Combustible: %d.'):format(s.metal,s.fuel),
        ('Cuero: %d. Tela: %d. Hilo: %d. Recipientes vacíos: %d.'):format(s.leather,s.cloth,s.thread,s.containers),
    }
    if s.brewable then lines[#lines+1]=('Plantas aptas para elaborar bebida: %d.'):format(s.brewable) end
    local missing={}
    for _,r in ipairs({{'wood','madera'},{'ore','mineral'},{'metal','metal'},{'fuel','combustible'},
        {'cloth','tela'},{'thread','hilo'},{'leather','cuero'},{'containers','recipientes vacíos'}}) do
        if s[r[1]]==0 then missing[#missing+1]=r[2] end
    end
    if #missing>0 then lines[#lines+1]='Sin existencias: '..table.concat(missing,', ')..'.' end
    lines[#lines+1]='Hay escasez con menos de una ración por ciudadano'
    lines[#lines+1]='o si alguien sufre hambre o sed graves.'
    return table.concat(lines,'\n')
end
local function report(p,r,annual,back)
    local name=('Plan %d · %s'):format(p.number,annual and ('Año '..r.year) or 'Informe final')
    local lines={r.verdict,('Cumplimiento ponderado: %d%%. Balance material: %d/100.'):format(r.output,r.balance),
        ('Días observados: %d de %d.'):format(r.days,annual and 336 or 1680),
        ('Días con escasez de comida: %d. De bebida: %d.'):format(r.foodDays,r.drinkDays)}
    if not annual and p.external then
        lines[#lines+1]=('Comercio · %d recibidas y %d entregadas, fuera de las cuotas.'):format(p.external.imports,p.external.exports)
    end
    for _,s in ipairs(model.sectors) do
        local goal=p.goals[s.key].target
        local result=rate(r.totals[s.key],annual and model.milestone(goal,r.year) or goal)
        if annual then result=('%d este año · %s'):format(r.counts[s.key] or 0,result) end
        lines[#lines+1]=s.name..': '..result
    end
    if annual then
        menu(name,table.concat(lines,'\n'),{row('Existencias al cierre',function()
            show(name,reserves(r.stock),function() report(p,r,true,back) end)
        end)},back)
    else show(name,table.concat(lines,'\n'),back) end
end
local function evolution(p,back)
    local entries={}
    local function again() evolution(p,back) end
    for _,r in ipairs(p.years) do
        entries[#entries+1]=row(('Año %d · %s · balance %d/100'):format(r.year,r.verdict,r.balance),
            function() report(p,r,true,again) end)
    end
    if p.result then entries[#entries+1]=row('Leer el informe final',function() report(p,p.result,false,again) end) end
    menu('Evolución económica anual',#p.years==0 and 'El primer balance llegará en el aniversario del plan.'
        or 'Selecciona un ejercicio para ver su producción y sus existencias.',entries,back)
end
local function history(book,back)
    local rows={}
    for i=#book.history,1,-1 do
        local p=book.history[i]
        rows[#rows+1]=row(('Plan %d · %s'):format(p.number,p.result.verdict),
            function() evolution(p,function() history(book,back) end) end)
    end
    menu('Historial de planes anteriores',#rows==0 and 'Aún no ha concluido ningún quinquenio.'
        or 'Elige un quinquenio para consultar sus actas.',rows,back)
end
local function editSector(s,g,draft,status,save,back,book)
    local function again() editSector(s,g,draft,status,save,back,book) end
    local rows={}
    if draft then
        local function ask(hint)
            dialogs.showInputPrompt(enc(s.name),enc(hint),COLOR_WHITE,tostring(g.target),function(value)
                local n=tonumber(value:match('^%s*(%d+)%s*$'))
                local maximum=s.manual and book.remaining or 99999
                if not n or n>maximum then return ask('Introduce un entero entre 0 y '..maximum..'.') end
                g.target=math.floor(n)
                if n==0 then g.auto=false end
                save(); again()
            end,again)
        end
        rows[#rows+1]=row('Fijar objetivo de cinco años',function() ask(s.manual and ('Nuevos descubrimientos (0 a '..book.remaining..').') or 'Trabajos terminados en cinco años (0 a 99999).') end)
    end
    if draft or book.revision then
        rows[#rows+1]=row('Elegir prioridad',function()
            local choices={}
            for i,label in ipairs(model.priorities) do
                choices[#choices+1]=row(label,function() g.priority=i; save(); again() end)
            end
            menu('Prioridad del sector','Pondera el balance y el turno de las órdenes.',choices,again)
        end)
    end
    if not s.manual and g.target>0 then rows[#rows+1]=row(g.auto and 'Desactivar encargos automáticos' or 'Activar encargos automáticos',
        function() g.auto=not g.auto; save(); again() end) end
    local lines={s.unit,('Meta quinquenal: %d. Prioridad: %s.'):format(g.target,model.priorities[g.priority]),
        'Encargo opcional: '..s.order..'.','Automatización: '..(g.auto and 'activada' or 'desactivada')..'.'}
    if s.manual then
        lines[3],lines[4]='Cuenta cada proyecto terminado durante el plan.',nil
        rows[#rows+1]=row('Abrir la Academia',function() reqscript('comuna').academy.open(again) end)
    end
    if g.auto and status then lines[#lines+1]='Última revisión: '..status..'.' end
    menu(s.name,table.concat(lines,'\n'),rows,back)
end
function open(book,log,day,save,approve,refresh,back,readStock)
    local rows,lines={},{}
    local p=book.active
    if p then
        local y=model.year(p,day)
        local b=log.years[y]
        lines[1]=('Plan %d · Año %d de 5 · Día %d de 336'):format(p.number,y,(day-p.start)%336+1)
        lines[2]='Producción acumulada / objetivo quinquenal'
        if b.stock then
            lines[3]=('Comida: %s · Bebida: %s'):format(b.stock.foodLow and 'escasez' or 'suficiente',
                b.stock.drinkLow and 'escasez' or 'suficiente')
        end
        if p.external then
            lines[#lines+1]=('Comercio · %d recibidas · %d entregadas'):format(p.external.imports,p.external.exports)
        end
        for _,s in ipairs(model.sectors) do
            local g=p.goals[s.key]
            local n=model.total(log,s.key,y)
            rows[#rows+1]=row(s.name..' · '..rate(n,g.target),
                function() editSector(s,g,false,log.status and log.status[s.key],save,refresh,book) end)
        end
        rows[#rows+1]=row('Existencias y escasez de materiales',function() show('Existencias disponibles',reserves(b.stock),refresh) end)
        rows[#rows+1]=row('Evolución económica anual',function() evolution(p,refresh) end)
    elseif book.draft then
        lines={'Borrador del siguiente quinquenio. Una meta de 0 deja el sector sin cuota.',
            'Las metas quedan fijas. Un pacto sindical puede elevar una prioridad baja.'}
        for _,s in ipairs(model.sectors) do
            local g=book.draft[s.key]
            rows[#rows+1]=row(('%s · %d · %s'):format(s.name,g.target,model.priorities[g.priority]),
                function() editSector(s,g,true,nil,save,refresh,book) end)
        end
        rows[#rows+1]=row('Aprobar el plan quinquenal',function()
            if approve() then refresh() else show(title,'Fija al menos un objetivo mayor que cero.',refresh) end
        end)
    else
        lines[1]='La comisión puede presentar un plan para los próximos cinco años.'
        rows[#rows+1]=row('Elaborar un plan quinquenal',function() book.draft=model.goals(); save(); refresh() end)
        local last=book.history[#book.history]
        if last then rows[#rows+1]=row('Informe del último quinquenio',function() report(last,last.result,false,refresh) end) end
    end
    if not p then rows[#rows+1]=row('Consultar existencias actuales',function()
        show('Existencias disponibles',reserves(readStock()),refresh)
    end) end
    rows[#rows+1]=row('Historial de planes anteriores',function() history(book,refresh) end)
    menu(title,table.concat(lines,'\n'),rows,back)
end
