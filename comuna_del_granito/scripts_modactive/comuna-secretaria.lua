-- Abre la secretaría desde la pantalla de órdenes o la de nobles.
--@ module=true

local overlay = require('plugins.overlay')
local widgets = require('gui.widgets')
local function openPanel()
    dfhack.run_script('comuna','secretario')
end

SecretariaOverlay = defclass(SecretariaOverlay, overlay.OverlayWidget)
SecretariaOverlay.ATTRS {
    desc=dfhack.utf2df('Abre la secretaría del partido.'),
    default_enabled=true, default_pos={x=2,y=-5}, frame={w=23,h=1},
    viewscreens={'dwarfmode/Info/WORK_ORDERS/Default','dwarfmode/Info/ADMINISTRATORS/Default'},
}

function SecretariaOverlay:init()
    self:addviews{widgets.BannerPanel{frame={l=0,r=0,h=1},subviews={
        widgets.HotkeyLabel{frame={l=1},key='CUSTOM_CTRL_G',label=dfhack.utf2df('Secretaría'),on_activate=openPanel},
    }}}
end

OVERLAY_WIDGETS = {panel=SecretariaOverlay}
if not dfhack_flags.module then openPanel() end
