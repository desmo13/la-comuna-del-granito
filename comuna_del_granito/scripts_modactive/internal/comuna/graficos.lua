-- Sprites de salas y paneles. Las coordenadas se resuelven en el mundo cargado.
--@ module=true
local columns={memoria=0,comision=1,sindicatos=2,archivo=3,tribunal=4,leyes=5,bienestar=6,textil=7,
    academia=8,rama_metal=9,rama_campo=10,rama_sanidad=11,rama_vivienda=12,rama_ciencia=13,rama_gestion=14,prensa=15,congreso=16,
    exterior=17,comercio=18,acogida=19,actas=20,reservas=21,control=22,defensa=23,capote=24,coraza=25,mochila=26,rama_yunque=25,rama_defensa=23,intendencia=25,socorro=6}
local widthPixels=864

-- Las páginas exclusivas de la interfaz no reciben identificadores de DF.
-- Conservamos los manejadores y consultamos la textura al dibujar.
local sheets={}
local function texture(name,width,x,y)
    local col=columns[name]
    if not col or not dfhack.screen.inGraphicsMode() then return end
    if sheets[width]==nil then
        local ok,handles=pcall(function()
            local base=require('script-manager').getModSourcePath('comuna_del_granito')
            if not base then return end
            local file=width==32 and 'mapa_instituciones.png' or 'instituciones.png'
            return dfhack.textures.loadTileset(base..'graphics/images/'..file,
                width,width==32 and 32 or 16,true)
        end)
        sheets[width]=ok and handles or false
    end
    local offset=(y*widthPixels+col*32)//width+x+1
    local handle=sheets[width] and sheets[width][offset]
    local tile=handle and dfhack.textures.getTexposByHandle(handle)
    if tile and tile>0 then return tile end
end

function paint(dc,name,x,y)
    for row=0,1 do
        for col=0,3 do
            local tile=texture(name,8,col,row)
            if tile then dc:seek(x+col,y+row):tile(32,tile,COLOR_WHITE) end
        end
    end
end

function icon(name)
    return texture(name,32,0,0)
end

-- Cuatro columnas de 8 px por dos filas de 16 px forman el distintivo completo.
function heading(name,text)
    if not dfhack.screen.inGraphicsMode() then return text end
    local tokens={}
    local first,rest=text:match('^([^\n]*)\n?(.*)$')
    for y=0,1 do
        for x=0,3 do
            local tile=texture(name,8,x,y)
            if not tile or tile<=0 then return text end
            tokens[#tokens+1]={tile=tile}
        end
        if y==0 then tokens[#tokens+1]='  '..first..'\n'
        elseif rest~='' then tokens[#tokens+1]='  '..rest end
    end
    return tokens
end

-- En salas en L o divididas, el centro del rectángulo puede caer fuera.
function anchor(zone,previous)
    local cx,cy=zone.centerx,zone.centery
    local contains=dfhack.buildings.containsTile
    if contains(zone,cx,cy) then return cx,cy end
    if previous and previous.id==zone.id and previous.cx==cx and previous.cy==cy
        and contains(zone,previous.x,previous.y) then return previous.x,previous.y end
    local best,xpos,ypos
    for y=zone.y1,zone.y2 do
        for x=zone.x1,zone.x2 do
            local distance=(x-cx)^2+(y-cy)^2
            if (not best or distance<best) and contains(zone,x,y) then
                best,xpos,ypos=distance,x,y
            end
        end
    end
    return xpos,ypos
end
