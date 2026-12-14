-- Ejecutar con Lua 5.3 desde la raíz del proyecto.
local base='comuna_del_granito/scripts_modactive/'
local graphics,loads,zone,building=true,0
local opened={}
local function identity(v) return v end
local modules={
    ['gui.widgets']={BannerPanel=identity,HotkeyLabel=identity},
    ['gui.dwarfmode']={},['plugins.overlay']={OverlayWidget={}},
    ['script-manager']={getModSourcePath=function() return 'mod/' end},
}
local env=setmetatable({
    require=function(k) return assert(modules[k]) end,
    reqscript=function(k) return assert(modules[k]) end,
    dfhack_flags={module=true},
    defclass=function()
        local class={}
        class.ATTRS=function(attrs) class.attrs=attrs end
        return class
    end,
    df={civzone_type={MeetingHall=87},building_type={Workshop=1},
        building_def_workshopst={find=function() return {code='COMUNA_IMPRENTA'} end}},
    dfhack={utf2df=function(s) return (s:gsub('[\128-\191]','')) end,
        run_script=function(name,action) assert(name=='comuna');opened[action]=true end,
        gui={getSelectedCivZone=function() return zone end,getSelectedBuilding=function() return building end},
        screen={inGraphicsMode=function() return graphics end},
        buildings={containsTile=function(_,x,y) return x==1 and y==2 end},
        textures={
            loadTileset=function(file,w,h)
                assert(file=='mod/graphics/images/'..(w==32 and 'mapa_' or '')..'instituciones.png')
                loads=loads+1
                local handles={}
                for i=1,864*32//w//h do handles[i]=i end
                return handles
            end,
            getTexposByHandle=identity,
        },
    },
},{__index=_G})
local function load(name) assert(loadfile(base..name..'.lua','t',env))() end
load('internal/comuna/tablero')
modules['internal/comuna/tablero']=env
load('internal/comuna/graficos')
modules['internal/comuna/graficos']=env
assert(env.icon('memoria')==1 and env.icon('tribunal')==5 and env.icon('control')==23 and env.icon('defensa')==24 and env.icon('mochila')==27)
local t=env.heading('comision','Primero\nSegundo')
assert(t[1].tile==5 and t[6].tile==113 and t[9].tile==116 and t[10]=='  Segundo')
assert(env.icon('leyes')==6 and env.icon('bienestar')==7 and env.heading('textil','Tela')[9].tile==140)
assert(env.icon('academia')==9 and env.heading('rama_gestion','Censo')[9].tile==168)
assert(env.icon('archivo')==4 and env.icon('prensa')==16 and env.heading('congreso','Pleno')[9].tile==176)
assert(env.icon('exterior')==18 and env.icon('comercio')==19 and env.icon('acogida')==20)
assert(loads==2)
graphics=false
assert(env.heading('memoria','Texto')=='Texto' and not env.icon('memoria'))
graphics=true
local x,y=env.anchor({centerx=2,centery=2,x1=1,x2=3,y1=1,y2=3})
assert(x==1 and y==2)
load('comuna-secretaria')
local overlays=env.OVERLAY_WIDGETS
for name,widget in pairs(overlays) do
    local attrs=widget.attrs
    assert(attrs.default_enabled and #attrs.viewscreens>0)
    if name~='memoria' then
        local keys={}
        widget.init({addviews=function(_,panels)
            for _,button in ipairs(panels[1].subviews) do
                assert(not keys[button.key] and button.frame.l+button.frame.w<=attrs.frame.w)
                keys[button.key]=true
                button.on_activate()
            end
        end})
    end
end
for _,name in ipairs({'actas','secretario','politica','memoria','reservas','fundicion','sindicatos','textil','leyes','bienestar','academia','archivo','prensa','congreso','facciones','exterior','comercio','acogida','tribunal','control','administracion','defensa','refugios','intendencia','socorro'}) do assert(opened[name]) end
assert(not overlays.sala.attrs.visible() and not overlays.imprenta.attrs.visible() and not overlays.socorro.attrs.visible())
zone={type=87,location_id=-1}
building={getType=function() return 1 end,getCustomType=function() return 2 end}
assert(overlays.sala.attrs.visible() and overlays.imprenta.attrs.visible())
assert(not overlays.socorro.attrs.visible())
env.df.building_def_workshopst.find=function() return {code='COMUNA_SOCORRO'} end
assert(overlays.socorro.attrs.visible() and not overlays.imprenta.attrs.visible())
zone.location_id=5
assert(not overlays.sala.attrs.visible())
print('OK: accesos, zonas, distintivos, salas irregulares y modo clásico.')

-- El anclaje del jugador no cambia cuando la lista de DFHack crece o se oculta.
local bar=overlays.barra
local key='gui/notify.panel'
local panel={visible=true}
local config={enabled=true}
local mock={db={[key]={widget=panel}},config={[key]=config}}
modules['plugins.overlay'].get_state=function() return mock end
local function rect(x,y,w,h) return {x1=x,y1=y,x2=x+w-1,y2=y+h-1} end
local home=rect(1,57,98,4)
local parent={width=192,height=67}
local function copy(t) return rect(t.x1,t.y1,t.x2-t.x1+1,t.y2-t.y1+1) end
local layouts=0
bar.super={
    computeFrame=function() return copy(home),copy(home) end,
    render=function(self) self.drawn=true end,
    onInput=function(self) return true end,
}
local widget={frame_parent_rect=parent}
function widget:updateLayout()
    layouts=layouts+1
    self.frame_rect,self.body=bar.computeFrame(self,parent)
    assert(self.body.y1==self.frame_rect.y1 and self.body.x1==self.frame_rect.x1)
end
env.df.global={world={status={popups={}}}}
panel.frame_rect=rect(0,57,30,3)
widget:updateLayout()
assert(widget.frame_rect.y2==55 and home.y1==57)
bar.render(widget)
assert(layouts==1 and widget.drawn)
panel.frame_rect=rect(0,53,33,7)
assert(bar.onInput(widget,{}) and widget.frame_rect.y2==51)
panel.visible=false
bar.render(widget)
assert(widget.frame_rect.y1==57)
panel.visible=true
config.enabled=false
bar.render(widget)
assert(widget.frame_rect.y1==57)
config.enabled=true
home=rect(80,4,98,4)
widget:updateLayout()
panel.frame_rect=rect(80,2,35,6)
bar.render(widget)
assert(widget.frame_rect.y1==9)
panel.frame_rect=rect(0,2,35,6)
bar.render(widget)
assert(widget.frame_rect.y1==4 and widget.frame_rect.x1==80)
env.df.global.world.status.popups[1]={}
widget.drawn=false
bar.render(widget)
assert(not widget.drawn and not bar.onInput(widget,{}))
assert(env.avoidNotice(rect(0,0,50,4),rect(0,0,20,6),80,6)==21)
assert(env.avoidNotice(rect(0,0,80,4),rect(0,0,20,6),80,6)==nil)
print('OK: avisos, altura dinámica, posición personalizada, restauración y bloqueo de clics.')
