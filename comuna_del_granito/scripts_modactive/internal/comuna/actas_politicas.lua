-- Página del libro de actas y fichas individuales.
--@ module=true
local model=reqscript('internal/comuna/ideologia')
local population=reqscript('internal/comuna/poblacion')
local dialogs=dfhack.screen and dfhack.screen.paintTile and reqscript('internal/comuna/pizarra').forSection('acogida',false) or require('gui.dialogs')
local enc=dfhack.utf2df
local title=enc('Estado político de la población')
local mood={'miserable','infeliz','disgustado','conforme','satisfecho','feliz','eufórico'}

local function strongest(values,labels,center)
    local rows={}
    for key,value in pairs(values) do table.insert(rows,{label=labels[key],value=value}) end
    table.sort(rows,function(a,b)
        local x,y=math.abs(a.value-center),math.abs(b.value-center)
        if x==y then return a.label<b.label end
        return x>y
    end)
    return ('%s %d, %s %d'):format(rows[1].label,rows[1].value,rows[2].label,rows[2].value)
end

function sheet(v,name,back,ctx)
    local p,s=v.profile,v.profile.signals
    local lines={
        model.label(p.ideology),
        ('Convicción %d/100 · Conciencia %d/100'):format(model.rounded(p.conviction),model.rounded(p.awareness)),
        ('Satisfacción con el gobierno %d/100'):format(model.rounded(p.satisfaction)),
        '', 'Valores: '..strongest(s.values,population.valueNames,0),
        'Personalidad: '..strongest(s.traits,population.traitNames,50),
        ('Estado de ánimo: %s. Necesidades desatendidas: %d de %d.'):format(mood[s.mood+1],s.unmet,s.needs),
        'Hambre grave: '..(s.hungry and 'sí' or 'no')..'. Sed grave: '..(s.thirsty and 'sí' or 'no')..'.',
    }
    local research=reqscript('internal/comuna/ciencia')
    for _,b in ipairs(research.branches) do
        if b.key==research.preferences[p.ideology] then lines[#lines+1]='Preferencia científica · '..b.name end
    end
    if s.goodLabel then table.insert(lines,'Experiencia favorable: '..s.goodLabel..'.') end
    if s.badLabel then table.insert(lines,'Experiencia desfavorable: '..s.badLabel..'.') end
    if s.lossLabel then table.insert(lines,'Recuerdo adverso: '..s.lossLabel..'.') end
    if p.last_event then
        local label=p.last_event=='balance_plan' and 'Evaluación económica anual'
            or p.last_event=='consejo' and 'Resolución del consejo obrero'
            or p.last_event=='ley' and 'Votación legislativa' or p.last_event:match('^ciencia_') and 'Descubrimiento científico' or model.eventNames[p.last_event]
        table.insert(lines,('Hecho político reciente: %s.'):format(label))
        table.insert(lines,('Cambio de satisfacción en aquel momento: %+.1f.'):format(p.event_effect))
    end
    for i,line in ipairs(lines) do lines[i]=enc(line) end
    if ctx then
        local migration=ctx.state.foreign and ctx.state.foreign.people[tostring(v.id)]
        if migration then lines[#lines+1]=enc(migration.citizen and 'Ciudadanía municipal' or 'Integración · '..migration.progress..'%') end
        local k=ctx.state.factions.affiliation[tostring(v.id)]
        lines[#lines+1]=enc(k and 'Facción · '..reqscript('internal/comuna/facciones').programs[k].name or 'Sin afiliación')
        local choices={{text=enc('Consultar historial personal'),on_select=function()
            reqscript('internal/comuna/hemeroteca').timeline(ctx,back,{name=name,id=v.id,hf=v.unit.hist_figure_id})
        end},{text='Volver',on_select=back}}
        if ctx.defense and ctx.state.defense and ctx.state.defense.records[tostring(v.id)] then
            table.insert(choices,1,{text=enc('Historial militar'),on_select=function()
                ctx.defense(5,function() sheet(v,name,back,ctx) end,v.id)
            end})
        end
        if ctx.justice and ctx.state.charter then
            table.insert(choices,1,{text=enc('Consultar expedientes judiciales'),on_select=function()
                ctx.justice(1,function() sheet(v,name,back,ctx) end,v.id)
            end})
        end
        return dialogs.showListPrompt(enc(name),table.concat(lines,'\n'),COLOR_WHITE,choices,nil,back)
    end
    dialogs.showMessage(enc(name),table.concat(lines,'\n'),COLOR_WHITE,back)
end

function open(getRoll,leave,ctx)
    local roll=getRoll()
    local s=model.summary(roll)
    local function refresh() open(getRoll,leave,ctx) end
    local function percent(n) return model.rounded(n*100/math.max(1,s.total)) end
    local lines={('Ciudadanos adultos presentes: %d'):format(s.total)}
    for _,c in ipairs(model.currents) do
        local n=s.distribution[c.key]
        table.insert(lines,('%s: %d (%d%%)'):format(c.label,n,percent(n)))
    end
    table.insert(lines,('Apoyo al gobierno: %d (%d%%)'):format(s.support,percent(s.support)))
    table.insert(lines,('Descontento social: %d (%d%%)'):format(s.unhappy,percent(s.unhappy)))
    table.insert(lines,('Posición intermedia: %d'):format(s.total-s.unhappy-s.support))
    table.insert(lines,('Conciencia política media: %s'):format(s.total>0 and (model.rounded(s.awareness)..'/100') or 'sin censo'))
    local choices={}
    for _,v in ipairs(roll) do
        local name=dfhack.df2utf(dfhack.translation.translateName(dfhack.units.getVisibleName(v.unit)))
        if name=='' then name='Ciudadano '..v.id end
        table.insert(choices,{text=enc(name..' · '..model.label(v.profile.ideology)),unit=v.id,
            percent=model.rounded(v.profile.satisfaction),metric=model.rounded(v.profile.satisfaction),
            tip=enc(('Satisfacción %d · Convicción %d · Conciencia %d'):format(model.rounded(v.profile.satisfaction),
                model.rounded(v.profile.conviction),model.rounded(v.profile.awareness))),on_select=function() sheet(v,name,refresh,ctx) end})
    end
    table.sort(choices,function(a,b) return a.text<b.text end)
    table.insert(choices,{text='Volver a la asamblea',on_select=leave})
    for i,line in ipairs(lines) do lines[i]=enc(line) end
    dialogs.showListPrompt(title,table.concat(lines,'\n'),COLOR_WHITE,choices,nil,leave,nil,#roll>12)
end
