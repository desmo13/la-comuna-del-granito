--@ module=true
local model=reqscript('internal/comuna/constitucion')
local councils=reqscript('internal/comuna/consejos')
local politics=reqscript('internal/comuna/ideologia')
local art=reqscript('internal/comuna/graficos')
local dialogs=dfhack.screen and dfhack.screen.paintTile and reqscript('internal/comuna/pizarra').forSection('leyes',false) or require('gui.dialogs')
local function enc(s)
    return (s:gsub('[^\n]+',function(line)
        local width=0
        local wrapped=dfhack.utf2df(line):gsub('%S+',function(word)
            local length=#word
            if width>0 and width+length>64 then width=length+1;return '\n'..word end
            width=width+length+1
            return word
        end)
        return wrapped
    end))
end
local function row(s,fn) return {text=enc(s),on_select=fn} end
local function menu(title,lines,items,back)
    items[#items+1]=row('Volver',back)
    dialogs.showListPrompt(enc(title),art.heading('leyes',enc(table.concat(lines,'\n'))),COLOR_WHITE,items,nil,back)
end
local function show(title,text,back) dialogs.showMessage(enc(title),enc(text),COLOR_WHITE,back) end
local function tally(r)
    return ('Ciudadanos %d/%d · Consejos %d/%d · Voto final %d/%d'):format(
        r.yes,r.total,r.sy,r.st,r.forVotes,r.seats)
end
local function motion(b) return (b.repeal and 'Derogar · ' or 'Aprobar · ')..model.law(b.key).name end

function open(state,dayNumber,voters,needs,save,back)
    if state.regime~='commune' then return show('Congreso constituyente','Primero proclama la independencia.',back) end
    local day=dayNumber()
    local function home() open(state,dayNumber,voters,needs,save,back) end
    local c=state.charter
    local rows={}
    if not c then
        for _,k in ipairs(model.order) do
            local sys=model.systems[k]
            rows[#rows+1]=row(sys.name,function()
                local prompt=('%s\n%s\nMandato de %d estaciones. Debate de %d días.\n\nLa propuesta orienta a los indecisos y desempata.\nGana el sistema más votado. La constitución será definitiva.'):format(
                    sys.name,sys.rule,sys.term,sys.days)
                menu('Congreso constituyente',{prompt},{row('Convocar y aceptar el resultado',function()
                    if not model.found(state,k,day,voters()) then
                        return show('Congreso constituyente','Faltan votantes o ya existe una constitución.',back)
                    end
                    save()
                    home()
                end)},home)
            end)
        end
        return menu('Congreso constituyente',{'La independencia permite convocar el congreso.',
            'Elige una propuesta para consultar sus reglas antes de votar.'},rows,back)
    end
    local sys=model.systems[c.system]
    local lines={sys.name,sys.rule,('Mandato siguiente: %d estaciones · Debate ordinario: %d días'):format(
        model.active(state,'mandato') and 2 or sys.term,sys.days)}
    local b=c.bill
    if b then
        local roll=voters()
        local snapshot=needs(roll)
        local preview=model.count(state,roll,snapshot)
        if b.hearing then
            lines[#lines+1]=b.hearing=='publica' and 'Tribuna pública abierta' or 'Audiencia sindical abierta'
        end
        lines[#lines+1]=motion(b)
        lines[#lines+1]='Previsión · '..tally(preview)
        lines[#lines+1]=preview.pass and 'Con estos votos se aprobaría.' or 'Con estos votos se rechazaría.'
        rows[#rows+1]=row('Consultar el debate y las posturas',function()
            local body={model.law(b.key).effect,'','Apoyo por corriente'}
            for _,p in ipairs(politics.currents) do
                local bloc=preview.party[p.key]
                if bloc then body[#body+1]=('%s  %d/%d'):format(p.label,bloc.yes,bloc.total) end
            end
            body[#body+1]='';body[#body+1]='Consejos obreros · afiliados a favor'
            for _,k in ipairs(councils.groups) do
                local u=preview.unions[k]
                if u then body[#body+1]=('%s  %d/%d · %s'):format(councils.names[k],u.yes,u.total,u.support and 'Apoya' or 'Rechaza') end
            end
            show(motion(b),table.concat(body,'\n'),home)
        end)
        if not b.hearing then
            local function debate(kind) if model.debate(state,kind,dayNumber()) then save() end;home() end
            rows[#rows+1]=row('Abrir tribuna pública · escuchar a los indecisos',function() debate('publica') end)
            rows[#rows+1]=row('Audiencia sindical · dos días adicionales',function() debate('sindicatos') end)
        elseif day<b.due then
            lines[#lines+1]=('Debate en curso · faltan %d días para votar.'):format(b.due-day)
        else
            rows[#rows+1]=row('Celebrar la votación',function()
                local present=voters()
                local r=model.resolve(state,dayNumber(),present,needs(present))
                if not r then return show('Votación','No hay quórum o sigue abierto el debate.',home) end
                reqscript('internal/comuna/poblacion').census(state,dayNumber(),function() end,'ley',function(p,u)
                    return (r.votes[u.id]==r.pass and 1 or -1)*(2+p.conviction/20)
                end)
                save()
                show('Acta legislativa',motion(b)..'\n'..tally(r)..'\n'..(r.pass and 'Propuesta aprobada.' or 'Propuesta rechazada.'),home)
            end)
        end
        rows[#rows+1]=row('Retirar la propuesta',function() c.bill=nil;save();home() end)
    else
        for _,l in ipairs(model.laws) do
            local enabled=model.active(state,l.key)
            rows[#rows+1]=row((enabled and '[Vigente] ' or '[Proponer] ')..l.name,function()
                local title=(enabled and 'Derogación · ' or 'Proyecto · ')..l.name
                local text={'Efecto de la ley vigente',l.effect}
                if enabled then text[#text+1]='La derogación cesa los efectos futuros.' else text[1]='Efecto propuesto' end
                menu(title,text,{row(enabled and 'Proponer derogación' or 'Presentar al debate',function()
                    if model.propose(state,l.key,dayNumber()) then save() end
                    home()
                end)},home)
            end)
        end
    end
    rows[#rows+1]=row('Constitución y actas legislativas',function()
        local body={'Congreso constituyente · '..sys.name}
        for _,k in ipairs(model.order) do body[#body+1]=model.systems[k].name..' · '..c.totals[k] end
        for j=#c.history,1,-1 do
            local h=c.history[j]
            body[#body+1]=('\nAño %d, día %d · %s'):format(h.day//336,h.day%336+1,motion(h))
            body[#body+1]=(h.pass and 'Aprobada · ' or 'Rechazada · ')..tally(h)
        end
        show('Actas legislativas',table.concat(body,'\n'),home)
    end)
    menu('Legislación de la comuna',lines,rows,back)
end
