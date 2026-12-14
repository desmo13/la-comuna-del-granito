-- Accesos de la Comuna en Fortaleza y en los paneles nativos.
--@ module=true
local overlay=require('plugins.overlay')
local widgets=require('gui.widgets')
local art=reqscript('internal/comuna/graficos')
local layout=reqscript('internal/comuna/tablero')
local guidm=require('gui.dwarfmode')
local enc=dfhack.utf2df

local actions={
    defensa={'W','Defensa'},
    refugios={'Z','Refugios'},
    intendencia={'N','Intendencia'},
    socorro={'S','Puesto de socorro'},
    tribunal={'T','Tribunal'},
    control={'A','Control'},
    administracion={'Q','Administración'},
    actas={'L','Comuna'},
    exterior={'D','Exteriores'},
    comercio={'M','Comercio'},
    acogida={'N','Acogida'},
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
    local icons={secretario='reservas',politica='acogida',fundicion='rama_metal',facciones='congreso'}
    local symbol=icons[names[1]] or names[1]
    local graphics=widgets.Panel and dfhack.screen.inGraphicsMode()
    local views,left={},graphics and 6 or 1
    for _,name in ipairs(names) do
        local action=actions[name]
        local caption=enc(action[2])
        local width=#caption+8
        table.insert(views,widgets.HotkeyLabel{
            frame={l=left,w=width,h=1},text_pen=COLOR_WHITE,text_hpen=COLOR_YELLOW,key='CUSTOM_CTRL_'..action[1],label=caption,
            on_activate=function() dfhack.run_script('comuna',name) end,
        })
        left=left+width+2
    end
    if graphics then
        local gui=require('gui')
        local width=self.frame.w
        local wrapped=false
        self.preUpdateLayout=function(widget,rect)
            local f=widget.frame
            local available=rect.width-(f.l or f.r or 0)
            if names[1]=='politica' and (f.l==48 or f.l==1) then
                f.l=rect.width>=width+49 and 48 or 1
                f.b=f.l==1 and 8 or 4
                available=rect.width-f.l
            end
            f.w=math.min(width,available)
            local x,y=6,0
            for _,label in ipairs(views) do
                local b=label.frame
                if x+b.w>f.w-2 then x,y=6,y+1 end
                b.l,b.t=x,y
                x=x+b.w+2
            end
            wrapped=y>0
        end
        self:addviews{widgets.Panel{frame={l=0,r=0,h=4},frame_style=gui.INTERIOR_FRAME,
            frame_background=gui.CLEAR_PEN,subviews=views,on_render=function(dc)
                art.paint(dc,symbol,0,0)
                if wrapped then return end
                local text=enc('La Comuna del Granito')
                if names[1]=='fundicion' or names[1]=='textil' then
                    local b=dfhack.gui.getSelectedBuilding(true)
                    if b then text='Taller '..b.id end
                elseif names[1]=='socorro' then
                    local mod=reqscript('comuna')
                    local d=mod.state and mod.state.defense
                    if d then text=enc(d.automatic and (d.supplyStatus or 'Revisión al cambiar el día') or 'Reposición desactivada') end
                elseif names[1]=='comercio' then
                    local mod=reqscript('comuna')
                    local d=mod.state and mod.state.foreign
                    if d then text=enc(d.caravan or 'Sin caravana') end
                end
                dc:seek(6,1):string(text:sub(1,math.max(1,dc.width-7)),COLOR_BROWN)
            end}}
    else self:addviews{widgets.BannerPanel{frame={l=0,r=0,h=1},subviews=views}} end
end

BarraOverlay=defclass(BarraOverlay,overlay.OverlayWidget)
BarraOverlay.ATTRS{
    desc=enc('Libro de actas, secretaría, población y memoria.'),
    viewscreens={'dwarfmode/Default'},default_enabled=true,
    default_pos={x=2,y=-7},frame={w=98,h=4},
}
function BarraOverlay:init()
    buttons(self,{'actas','secretario','politica','memoria','academia'})
end

local function noticeRect()
    local state=overlay.get_state and overlay.get_state()
    local key='gui/notify.panel'
    local entry=state and state.db and state.db[key]
    local config=state and state.config and state.config[key]
    local panel=entry and entry.widget
    if panel and config and config.enabled and panel.visible then return panel.frame_rect end
end

-- DFHack guarda la posición en frame. Desplazamos solo las coordenadas
-- calculadas y dejamos que updateLayout recalcule también las zonas de clic.
function BarraOverlay:computeFrame(parent)
    local rect,body=BarraOverlay.super.computeFrame(self,parent)
    self.anchor={x1=rect.x1,x2=rect.x2,y1=rect.y1,y2=rect.y2}
    local dx,dy=layout.avoidNotice(rect,noticeRect(),parent.width,parent.height)
    self.shiftX,self.shiftY=dx,dy
    if dx and (dx~=0 or dy~=0) then
        for _,r in ipairs({rect,body}) do
            r.x1,r.x2=r.x1+dx,r.x2+dx
            r.y1,r.y2=r.y1+dy,r.y2+dy
        end
    end
    return rect,body
end

local function clearForBar(self)
    local parent=self.frame_parent_rect
    if not parent or not self.anchor or #df.global.world.status.popups>0 then return false end
    local dx,dy=layout.avoidNotice(self.anchor,noticeRect(),parent.width,parent.height)
    if dx~=self.shiftX or dy~=self.shiftY then self:updateLayout() end
    return self.shiftX~=nil
end

function BarraOverlay:render(dc)
    if clearForBar(self) then BarraOverlay.super.render(self,dc) end
end
function BarraOverlay:onInput(keys)
    if not clearForBar(self) then return false end
    return BarraOverlay.super.onInput(self,keys)
end

JusticiaOverlay=defclass(JusticiaOverlay,overlay.OverlayWidget)
JusticiaOverlay.ATTRS{
    desc=enc('Tribunal Popular y Comisión de Control Obrero.'),
    viewscreens={'dwarfmode/Info/JUSTICE'},default_enabled=true,
    visible=function() return not dfhack.gui.matchFocusString('dwarfmode/Info/JUSTICE/Convicting') end,
    default_pos={x=2,y=-5},frame={w=46,h=4},
}
function JusticiaOverlay:init() buttons(self,{'tribunal','control'}) end

SecretariaOverlay=defclass(SecretariaOverlay,overlay.OverlayWidget)
SecretariaOverlay.ATTRS{
    desc=enc('Secretaría del partido, reservas y leyes.'),
    viewscreens={'dwarfmode/Info/WORK_ORDERS/Default','dwarfmode/Info/ADMINISTRATORS'},
    default_enabled=true,default_pos={x=2,y=-5},frame={w=158,h=4},
}
function SecretariaOverlay:init() buttons(self,{'secretario','reservas','leyes','comercio','control','administracion','intendencia'}) end

PoblacionOverlay=defclass(PoblacionOverlay,overlay.OverlayWidget)
PoblacionOverlay.ATTRS{
    desc=enc('Estado político, sindicatos y bienestar de los ciudadanos.'),
    viewscreens={'dwarfmode/Info/CREATURES'},default_enabled=true,
    visible=function() return df.global.game.main_interface.info.creatures.current_mode==0 end,
    default_pos={x=49,y=-5},frame={w=130,h=4},
}
function PoblacionOverlay:init() buttons(self,{'politica','sindicatos','bienestar','facciones','acogida','tribunal'}) end

TextilOverlay=defclass(TextilOverlay,overlay.OverlayWidget)
TextilOverlay.ATTRS{
    desc=enc('Hilo, tela y ropa según las necesidades del censo.'),
    viewscreens={'dwarfmode/ViewSheets/BUILDING'},default_enabled=true,
    default_pos={x=2,y=-5},frame={w=40,h=4},
    visible=function()
        return reqscript('internal/comuna/textiles_df').kind(dfhack.gui.getSelectedBuilding(true))~=nil
    end,
}
function TextilOverlay:init() buttons(self,{'textil'}) end

FundicionOverlay=defclass(FundicionOverlay,overlay.OverlayWidget)
FundicionOverlay.ATTRS{
    desc=enc('Distribuye minerales entre los hornos de fundición.'),
    viewscreens={'dwarfmode/ViewSheets/BUILDING'},default_enabled=true,
    default_pos={x=2,y=-5},frame={w=39,h=4},
    visible=function()
        return reqscript('internal/comuna/hornos_df').kind(dfhack.gui.getSelectedBuilding(true))~=nil
    end,
}
function FundicionOverlay:init() buttons(self,{'fundicion'}) end

SalaOverlay=defclass(SalaOverlay,overlay.OverlayWidget)
SalaOverlay.ATTRS{
    desc=enc('Memoria, academia y sindicatos desde una zona de reunión libre.'),
    viewscreens={'dwarfmode/Zone/Some'},default_enabled=true,
    default_pos={x=2,y=-5},frame={w=102,h=4},
    visible=function()
        local zone=dfhack.gui.getSelectedCivZone(true)
        return zone and zone.type==df.civzone_type.MeetingHall and zone.location_id<0 or false
    end,
}
function SalaOverlay:init() buttons(self,{'memoria','sindicatos','academia','archivo','exterior'}) end

ImprentaOverlay=defclass(ImprentaOverlay,overlay.OverlayWidget)
ImprentaOverlay.ATTRS{
    desc=enc('Libro de actas desde la imprenta obrera.'),
    viewscreens={'dwarfmode/ViewSheets/BUILDING/Workshop'},default_enabled=true,
    default_pos={x=2,y=-5},frame={w=62,h=4},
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
    local consulate=state and state.foreign and state.foreign.hall
    local courts=state and state.justice and state.justice.halls or {}
    local emblem=courts.tribunal and courts.tribunal.id==zone.id and 'tribunal'
        or courts.control and courts.control.id==zone.id and 'control' or consulate and consulate.id==zone.id and 'exterior' or archive and archive.id==zone.id and 'archivo' or school and school.id==zone.id and 'academia' or union and union.id==zone.id and 'sindicatos' or halls and halls[tostring(zone.id)] and 'memoria'
    if not emblem then return end
    local tile=art.icon(emblem)
    if not tile then return end
    local x,y=art.anchor(zone,self.anchor)
    if not x or not dfhack.maps.isTileVisible(x,y,zone.z) then return end
    self.anchor={id=zone.id,cx=zone.centerx,cy=zone.centery,x=x,y=y}
    guidm.renderMapOverlay(function() return {tile=tile,keep_lower=true} end,{x1=x,x2=x,y1=y,y2=y})
end

ComercioOverlay=defclass(ComercioOverlay,overlay.OverlayWidget)
ComercioOverlay.ATTRS{
    desc=enc('Excedentes, importaciones y acuerdos comerciales.'),
    viewscreens={'dwarfmode/ViewSheets/BUILDING/TradeDepot','dwarfmode/AssignTrade','dwarfmode/Trade/Default'},
    default_enabled=true,default_pos={x=2,y=-2},frame={w=48,h=4},
}
function ComercioOverlay:init() buttons(self,{'comercio','exterior'}) end
function ComercioOverlay:onRenderFrame()
    if not dfhack.gui.matchFocusString('dwarfmode/Trade/Default') then return end
    local mod=reqscript('comuna')
    if mod.foreign then mod.foreign.observe() end
end

SocorroOverlay=defclass(SocorroOverlay,overlay.OverlayWidget)
SocorroOverlay.ATTRS{
    desc=enc('Intendencia y refugios desde el puesto de socorro.'),
    viewscreens={'dwarfmode/ViewSheets/BUILDING/Workshop'},default_enabled=true,
    default_pos={x=2,y=-5},frame={w=58,h=4},
    visible=function()
        local b=dfhack.gui.getSelectedBuilding(true)
        if not b or b:getType()~=df.building_type.Workshop or b:getCustomType()<0 then return false end
        local def=df.building_def_workshopst.find(b:getCustomType())
        return def and def.code=='COMUNA_SOCORRO' or false
    end,
}
function SocorroOverlay:init() buttons(self,{'socorro','refugios'}) end
DefensaOverlay=defclass(DefensaOverlay,overlay.OverlayWidget)
DefensaOverlay.ATTRS{
    desc=enc('Comisariado de Defensa, alerta civil y suministros.'),
    viewscreens={'dwarfmode/Squads/Default','dwarfmode/Squads/Equipment/Default','dwarfmode/Squads/Schedule'},
    default_enabled=true,default_pos={x=2,y=-6},frame={w=68,h=4},
}
function DefensaOverlay:init() buttons(self,{'defensa','refugios','intendencia'}) end
FronterasOverlay=defclass(FronterasOverlay,overlay.OverlayWidget)
FronterasOverlay.ATTRS{
    desc=enc('Frentes y relaciones internacionales.'),
    viewscreens={'world/NORMAL','world/CIVILIZATIONS','world/MISSIONS_LIST'},
    default_enabled=true,default_pos={x=2,y=-6},frame={w=46,h=4},
}
function FronterasOverlay:init() buttons(self,{'defensa','exterior'}) end
OVERLAY_WIDGETS={socorro=SocorroOverlay,defensa=DefensaOverlay,fronteras=FronterasOverlay,justicia=JusticiaOverlay,comercio=ComercioOverlay,barra=BarraOverlay,panel=SecretariaOverlay,poblacion=PoblacionOverlay,
    sala=SalaOverlay,memoria=MemoriaOverlay,imprenta=ImprentaOverlay,fundicion=FundicionOverlay,textil=TextilOverlay}
if not dfhack_flags.module then dfhack.run_script('comuna','secretario') end
