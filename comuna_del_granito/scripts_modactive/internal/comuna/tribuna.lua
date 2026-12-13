--@ module=true
local art=reqscript('internal/comuna/graficos')
local dialogs=dfhack.screen and dfhack.screen.paintTile and reqscript('internal/comuna/pizarra').forSection('congreso',false) or require('gui.dialogs')
local function wrap(s)
    return (s:gsub('[^\n]+',function(line)
        local width=0
        return (dfhack.utf2df(line):gsub('%S+',function(word)
            if width>0 and width+#word>66 then width=#word+1;return '\n'..word end
            width=width+#word+1
            return word
        end))
    end))
end
function row(text,action)
    local label=dfhack.utf2df(text)
    if #label>70 then label=label:sub(1,67)..'...' end
    return {text=label,on_select=action}
end
function menu(icon,title,body,items,back)
    items[#items+1]=row('Volver',back)
    if dialogs.section then return dialogs.section(icon,title,body,items,back) end
    dialogs.showListPrompt(dfhack.utf2df(title),art.heading(icon,wrap(table.concat(body,'\n'))),
        COLOR_WHITE,items,nil,back,nil,#items>14)
end
function message(title,text,back)
    dialogs.showMessage(dfhack.utf2df(title),wrap(text),COLOR_WHITE,back)
end
function confirm(title,text,fn,back)
    menu('congreso',title,{text},{row('Confirmar',fn)},back)
end
function name(u)
    local n=dfhack.df2utf(dfhack.translation.translateName(dfhack.units.getVisibleName(u)))
    return n~='' and n or 'Ciudadano '..u.id
end
function identify(roll)
    local lookup={}
    for _,v in ipairs(roll) do
        v.name=name(v.unit)
        v.hf=v.unit.hist_figure_id
        v.leadership=dfhack.units.getNominalSkill(v.unit,df.job_skill.LEADERSHIP)
        lookup[v.id]=v
    end
    return lookup
end
