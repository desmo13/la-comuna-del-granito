--@ module=true
local native=reqscript('internal/comuna/bienestar_df')
local homes=reqscript('internal/comuna/hogares')
local textile=reqscript('internal/comuna/textiles_df')
local policy=reqscript('internal/comuna/constitucion')
local art=reqscript('internal/comuna/graficos')
local dialogs=dfhack.screen and dfhack.screen.paintTile and reqscript('internal/comuna/pizarra').forSection('bienestar',false) or require('gui.dialogs')
local function enc(s) return (s:gsub('[^\n]+',dfhack.utf2df)) end
local function row(text,cb) return {text=enc(text),on_select=cb} end
local function menu(title,lines,items,back,search)
    items[#items+1]=row('Volver',back)
    dialogs.showListPrompt(enc(title),art.heading('bienestar',enc(table.concat(lines,'\n'))),COLOR_WHITE,items,nil,back,nil,search)
end
local function name(p)
    local u=df.unit.find(p.id)
    return u and dfhack.df2utf(dfhack.translation.translateName(dfhack.units.getVisibleName(u))) or 'Ausente'
end
local filters={{'Todos los ciudadanos',function() return true end},
    {'Sin dormitorio',function(p) return p.homeless end},
    {'Estrés elevado',function(p) return p.mood<=1 end},
    {'Falta de ropa o desgaste',function(p) return p.missing>0 or p.wear>0 end},
    {'Permisos vigentes',function(p) return p.resting end}}
function attach(state,dayNumber,save)
    local d=state.welfare or {arrivals={},managed={},leave={},nextRest={},
        textile=reqscript('internal/comuna/textiles').settings()}
    state.welfare=d
    local c={}
    function c.tick(priority)
        local day=dayNumber()
        if d.day==day then return end
        local rows=native.daily(state,d,day,priority)
        save()
        return rows
    end
    function c.needs()
        local _,byId=native.census(d,dayNumber())
        return byId
    end
    function c.workshop(id,back)
        local rows=native.census(d,dayNumber())
        textile.open(d.textile,id,rows,save,back)
    end
    function c.open(back)
        local function home() c.open(back) end
        local day=dayNumber()
        local rows,_,free=native.census(d,day)
        local s=homes.summary(rows)
        local lines={
            ('Bienestar %d/100 · Satisfacción %d/100 · Desigualdad %d/100'):format(s.wellbeing,s.satisfaction,s.gini),
            ('Vivienda %d%% · %d de %d con dormitorio · Libres %d'):format(s.coverage,s.housed,s.total,#free),
            ('Cobertura básica %d%% · Hambre %d · Sed %d · Sin ropa adecuada %d'):format(s.basic,s.hungry,s.thirsty,s.clothes),
            ('Estrés elevado %d · Necesidades desatendidas %d de %d'):format(s.stressed,s.unmet,s.needs),
        }
        local function sheet(p,leave)
            local body={p.room and ('Dormitorio %d · %d casillas · %d muebles'):format(p.room.id,p.room.area,p.room.furniture)
                or 'Sin dormitorio con cama',('Estado de ánimo %d/6 · Prendas que faltan %d · Desgastadas %d'):format(p.mood,p.missing,p.wear),
                ('Hambre grave: %s · Sed grave: %s'):format(p.hungry and 'sí' or 'no',p.thirsty and 'sí' or 'no')}
            if p.newcomer then body[#body+1]='Primera estación en la colonia.' end
            local items={row('Consultar necesidades individuales',function()
                local list={'Atención necesaria a partir de -1000 puntos de enfoque.'}
                table.sort(p.details,function(a,b) return a.focus<b.focus end)
                for _,n in ipairs(p.details) do list[#list+1]=('%s%s  %d'):format(n.focus<=-1000 and '* ' or '',n.label,n.focus) end
                dialogs.showMessage(enc(name(p)),enc(table.concat(list,'\n')),COLOR_WHITE,function() sheet(p,leave) end)
            end)}
            if p.resting then
                body[#body+1]=p.resting.reason..' · Días restantes: '..(p.resting.finish-day)
                items[#items+1]=row('Finalizar el permiso',function() native.restore(d,tostring(p.id));save();home() end)
            elseif p.adult and not p.duty then
                items[#items+1]=row('Conceder dos días de descanso',function()
                    if not native.leave(d,p,day,'Permiso del comisariado',2) then
                        return dialogs.showMessage('Permiso aplazado',enc('Espera a que termine el trabajo con herramienta.'),COLOR_WHITE,home)
                    end
                    save();home()
                end)
            end
            if p.homeless and p.adult and free[1] then
                items[#items+1]=row('Asignar el mejor dormitorio libre',function()
                    if not native.house(d,p,free[1]) then
                        return dialogs.showMessage('Vivienda',enc('El dormitorio ya no se puede asignar.'),COLOR_WHITE,home)
                    end
                    save();home()
                end)
            end
            menu(name(p),body,items,leave)
        end
        local function inspect(f)
            local list={}
            for _,p in ipairs(rows) do
                if f[2](p) then
                    list[#list+1]=row(('%s · %s · %d necesidades'):format(name(p),
                        p.room and ('Dormitorio '..p.room.id) or 'Sin dormitorio',p.unmet),
                        function() sheet(p,function() inspect(f) end) end)
                end
            end
            table.sort(list,function(a,b) return a.text<b.text end)
            menu(f[1],{'Ciudadanos: '..#list},list,home,#list>12)
        end
        local items={}
        for _,f in ipairs(filters) do items[#items+1]=row(f[1],function() inspect(f) end) end
        local function toggle(target,key,label,law)
            local mandated=law and policy.active(state,law)
            local status=mandated and 'por ley' or target[key] and 'sí' or 'no'
            items[#items+1]=row(label..' · '..status,function()
                if mandated then
                    return dialogs.showMessage('Mandato legal',enc('Para cambiarlo, propón derogar la ley en Legislación.'),COLOR_WHITE,home)
                end
                target[key]=not target[key]
                if key=='auto' and target[key] then textile.dispatch(d.textile,rows) end
                save();home()
            end)
        end
        toggle(d,'house','Asignar dormitorios libres','bienes')
        toggle(d,'equal','Mejorar primero los alojamientos más modestos','bienes')
        toggle(d,'rest','Descansos por estrés','jornada')
        toggle(d.textile,'auto','Reposición textil general')
        items[#items+1]=row('Repartir ahora los dormitorios disponibles',function()
            homes.assign(rows,free,{house=true,equal=d.equal or policy.active(state,'bienes'),welcome=policy.active(state,'acogida')},
                function(p,r) return native.house(d,p,r) end)
            save();home()
        end)
        menu('Comisariado de Bienestar Social',lines,items,back)
    end
    return c
end
