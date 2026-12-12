-- Accesos de la Comuna en Fortaleza y en los paneles nativos.
--@ module=true
local overlay=require('plugins.overlay')
local widgets=require('gui.widgets')
local art=reqscript('internal/comuna/graficos')
local guidm=require('gui.dwarfmode')
local enc=dfhack.utf2df

local actions={
    actas={'L','Comuna'},
    secretario={'E','Secretaría'},
    politica={'P','Población'},
    memoria={'O','Memoria'},
    reservas={'R','Reservas'},
    sindicatos={'Y','Sindicatos'},
    fundicion={'U','Fundición automática'},
    bienestar={'B','Bienestar'},
    leyes={'I','Leyes'},
    academia={'G','Academia'},
    prensa={'V','La Voz'},
    archivo={'H','Archivo'},
    congreso={'J','Congreso'},
    facciones={'F','Facciones'},
    textil={'X','Producción automática'},
}

local function buttons(self,names)
    local views,left={},1
    for _,name in ipairs(names) do
        local action=actions[name]
        local caption=enc(action[2])
        local width=#caption+8
        table.insert(views,widgets.HotkeyLabel{
            frame={l=left,w=width,h=1},key='CUSTOM_CTRL_'..action[1],label=caption,
            on_activate=function() dfhack.run_script('comuna',name) end,
        })
        left=left+width+2
    end
    self:addviews{widgets.BannerPanel{frame={l=0,r=0,h=1},subviews=views}}
end

BarraOverlay=defclass(BarraOverlay,overlay.OverlayWidget)
BarraOverlay.ATTRS{
    desc=enc('Libro de actas, secretaría, población y memoria.'),
    viewscreens={'dwarfmode/Default'},default_enabled=true,
    default_pos={x=2,y=-7},frame={w=90,h=1},
}
function BarraOverlay:init()
    buttons(self,{'actas','secretario','politica','memoria','academia'})
end

SecretariaOverlay=defclass(SecretariaOverlay,overlay.OverlayWidget)
SecretariaOverlay.ATTRS{
    desc=enc('Secretaría del partido, reservas y leyes.'),
    viewscreens={'dwarfmode/Info/WORK_ORDERS/Default','dwarfmode/Info/ADMINISTRATORS/Default'},
    default_enabled=true,default_pos={x=2,y=-5},frame={w=54,h=1},
}
function SecretariaOverlay:init() buttons(self,{'secretario','reservas','leyes'}) end

PoblacionOverlay=defclass(PoblacionOverlay,overlay.OverlayWidget)
PoblacionOverlay.ATTRS{
    desc=enc('Estado político, sindicatos y bienestar de los ciudadanos.'),
    viewscreens={'dwarfmode/Info/CREATURES/CITIZEN'},default_enabled=true,
    default_pos={x=2,y=-5},frame={w=77,h=1},
}
function PoblacionOverlay:init() buttons(self,{'politica','sindicatos','bienestar','facciones'}) end

TextilOverlay=defclass(TextilOverlay,overlay.OverlayWidget)
TextilOverlay.ATTRS{
    desc=enc('Hilo, tela y ropa según las necesidades del censo.'),
    viewscreens={'dwarfmode/ViewSheets/BUILDING'},default_enabled=true,
    default_pos={x=2,y=-5},frame={w=32,h=1},
    visible=function()
        return reqscript('internal/comuna/textiles_df').kind(dfhack.gui.getSelectedBuilding(true))~=nil
    end,
}
function TextilOverlay:init() buttons(self,{'textil'}) end

FundicionOverlay=defclass(FundicionOverlay,overlay.OverlayWidget)
FundicionOverlay.ATTRS{
    desc=enc('Distribuye menas entre los hornos de fundición.'),
    viewscreens={'dwarfmode/ViewSheets/BUILDING'},default_enabled=true,
    default_pos={x=2,y=-5},frame={w=31,h=1},
    visible=function()
        return reqscript('internal/comuna/hornos_df').kind(dfhack.gui.getSelectedBuilding(true))~=nil
    end,
}
function FundicionOverlay:init() buttons(self,{'fundicion'}) end

SalaOverlay=defclass(SalaOverlay,overlay.OverlayWidget)
SalaOverlay.ATTRS{
    desc=enc('Memoria, academia y sindicatos desde una zona de reunión libre.'),
    viewscreens={'dwarfmode/Zone/Some'},default_enabled=true,
    default_pos={x=2,y=-5},frame={w=73,h=1},
    visible=function()
        local zone=dfhack.gui.getSelectedCivZone(true)
        return zone and zone.type==df.civzone_type.MeetingHall and zone.location_id<0 or false
    end,
}
function SalaOverlay:init() buttons(self,{'memoria','sindicatos','academia','archivo'}) end

ImprentaOverlay=defclass(ImprentaOverlay,overlay.OverlayWidget)
ImprentaOverlay.ATTRS{
    desc=enc('Libro de actas desde la imprenta obrera.'),
    viewscreens={'dwarfmode/ViewSheets/BUILDING/Workshop'},default_enabled=true,
    default_pos={x=2,y=-5},frame={w=54,h=1},
    visible=function()
        local b=dfhack.gui.getSelectedBuilding(true)
        if not b or b:getType()~=df.building_type.Workshop or b:getCustomType()<0 then return false end
        local def=df.building_def_workshopst.find(b:getCustomType())
        return def and def.code=='COMUNA_IMPRENTA' or false
    end,
}
function ImprentaOverlay:init() buttons(self,{'prensa','congreso','actas'}) end

MemoriaOverlay=defclass(MemoriaOverlay,overlay.OverlayWidget)
MemoriaOverlay.ATTRS{
    desc=enc('Identifica la Casa de la Memoria y la sede sindical al seleccionar la sala.'),
    viewscreens={'dwarfmode/Zone/Some'},default_enabled=true,frame={w=1,h=1},
}

function MemoriaOverlay:onRenderFrame()
    local zone=dfhack.gui.getSelectedCivZone(true)
    if not zone or zone.type~=df.civzone_type.MeetingHall or zone.location_id>=0 or zone.z~=df.global.window_z then return end
    local site=dfhack.world.getCurrentSite()
    if not site then return end
    if not self.campaign or self.campaign.attached_site~=site.id then self.campaign=reqscript('comuna') end
    local state=self.campaign.state
    local halls=state and state.memoria and state.memoria.halls
    local union=state and state.unions and state.unions.hall
    local school=state and state.science and state.science.hall
    local archive=state and state.archiveHall
    local emblem=archive and archive.id==zone.id and 'archivo' or school and school.id==zone.id and 'academia' or union and union.id==zone.id and 'sindicatos' or halls and halls[tostring(zone.id)] and 'memoria'
    if not emblem then return end
    local tile=art.icon(emblem)
    if not tile then return end
    local x,y=art.anchor(zone,self.anchor)
    if not x or not dfhack.maps.isTileVisible(x,y,zone.z) then return end
    self.anchor={id=zone.id,cx=zone.centerx,cy=zone.centery,x=x,y=y}
    guidm.renderMapOverlay(function() return {tile=tile,keep_lower=true} end,{x1=x,x2=x,y1=y,y2=y})
end

OVERLAY_WIDGETS={barra=BarraOverlay,panel=SecretariaOverlay,poblacion=PoblacionOverlay,
    sala=SalaOverlay,memoria=MemoriaOverlay,imprenta=ImprentaOverlay,fundicion=FundicionOverlay,textil=TextilOverlay}
if not dfhack_flags.module then dfhack.run_script('comuna','secretario') end
