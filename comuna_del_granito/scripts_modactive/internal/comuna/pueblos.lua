--@ module=true
local board=reqscript('internal/comuna/pizarra')
local fronts=reqscript('internal/comuna/frentes')
local list={'ORCO','RATA','UMBRIO','KOBOLD','SAURIO','OGRO','GIGANTE','RELOJ','CIEGO'}
-- En modo Fortaleza solo se muestran relaciones conocidas por Exteriores.
function catalogue(world,profiles,partners)
    local found={}
    for _,r in ipairs(world.raws.creatures.all) do
        if r.creature_id:sub(1,5)=='CG19_' and #r.caste>0 then
            found[r.creature_id]={name=dfhack.df2utf(r.name[1]),description=dfhack.df2utf(r.caste[0].description),
                sprite=r.graphics.list_icon_texpos,links={}}
        end
    end
    if profiles then
        for key,p in pairs(profiles) do
            local row=found[p.code]
            if row and partners[key] then
                row.links[#row.links+1]={name=partners[key].name,sites=p.sites}
            end
        end
    elseif dfhack.gui.matchFocusString('new_region') then
        for _,v in ipairs(world.entities.all) do
            local row=v.type==df.historical_entity_type.Civilization and v.entity_raw and found[v.entity_raw.code]
            if row then
                local sites={}
                for _,link in ipairs(v.site_links) do
                    local site=df.world_site.find(link.target)
                    if site and site.civ_id==v.id then sites[site.id]=true end
                end
                local n=0
                for _ in pairs(sites) do n=n+1 end
                row.links[#row.links+1]={name=dfhack.df2utf(dfhack.translation.translateName(v.name)),sites=n}
            end
        end
    end
    return found
end
function open(back,profiles,partners)
    local found=catalogue(df.global.world,profiles,partners)
    local rows,n={},0
    local function home() open(back,profiles,partners) end
    for i,k in ipairs(list) do
        local code='CG19_'..k
        local row=found[code]
        if row then
            local sites=0
            for _,p in ipairs(row.links) do sites=sites+p.sites end
            n=n+#row.links
            local name=row.name:gsub('^%l',string.upper)
            local label=i>5 and 'Criatura' or #row.links==0 and 'Sin contacto' or sites..(sites==1 and ' enclave' or ' enclaves')
            rows[#rows+1]=board.item(name,function()
                local body={row.description}
                if i<=5 then body[#body+1]='Tradición local · '..fronts.profile(code,sites).estimate end
                local detail={}
                for _,p in ipairs(row.links) do
                    detail[#detail+1]=board.item(p.name,nil,'Asentamientos registrados por la civilización.',
                        {value=tostring(p.sites),disabled=true,sprite=row.sprite})
                end
                detail[#detail+1]=board.item('Volver al catálogo',home)
                board.page(name,body,detail,home,'exterior',{header='CIVILIZACIONES',subtitle='Atlas de la frontera'})
            end,row.description,{value=label,sprite=row.sprite,metric=sites})
        end
    end
    local body={'Especies cargadas · '..#rows..' / '..#list,'Civilizaciones · '..n}
    if #rows==0 then body[#body+1]='Genera un mundo con la versión 0.19.3 activada.'
    else body[#body+1]=profiles and 'Contactos de Asuntos Exteriores.' or 'Registro de generación del mundo.'
        body[#body+1]='El catálogo de especies no confirma avistamientos en la fortaleza.' end
    board.page('Atlas de la frontera',body,rows,back,'exterior',{header='PUEBLOS Y CRIATURAS',subtitle='Comisariado de Defensa',metric='Enclaves'})
end
