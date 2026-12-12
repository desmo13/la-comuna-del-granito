-- Información local de la partida bajo el cursor en el menú original.
--@ module=true
local overlay=require('plugins.overlay')
local manager=require('script-manager')
local json=require('json')
local dates=reqscript('internal/comuna/fechas')
local id='comuna_del_granito'
local file=manager.getModStatePath(id)..'sesiones.json'
local ok,history=pcall(json.decode_file,file)
if not ok or type(history)~='table' then history={} end
local active,lastWrite
local function record()
    local cur=df.global.world.cur_savegame
    local name=cur.save_dir:match('([^/\\]+)$')
    local k=dates.key(cur.world_header,name)
    if not k or name=='current' then return end
    local version
    for _,m in ipairs(manager.get_active_mods()) do
        if m.id==id then version=m.version;break end
    end
    active={key=k,version=version}
end
local function stamp()
    if not active then return end
    lastWrite=os.time()
    history[active.key]={time=lastWrite,version=active.version}
    local success,err=pcall(json.encode_file,history,file)
    if not success then dfhack.printerr('No se pudo guardar la sesión de la Comuna: '..tostring(err)) end
end
local function heartbeat()
    if not dfhack.isMapLoaded() then return end
    if not lastWrite or os.time()-lastWrite>=60 then record(); stamp() end
    dfhack.timeout(1200,'ticks',heartbeat)
end
dfhack.onStateChange['comuna/carga']=function(change)
    if change==SC_MAP_LOADED then
        lastWrite=nil
        heartbeat()
    elseif change==SC_MAP_UNLOADED then
        stamp()
        active=nil
    end
end

local function title()
    local v=dfhack.gui.getDFViewscreen()
    if v and df.viewscreen_titlest:is_instance(v) and not v.deleting_savegame_game
        and not v.deleting_savegame_world and not v.deleting_region then
        if v.mode==df.title_mode_type.CONTINUE_ACTIVE then
            return v.savegame_header_game,v.scroll_position_game_choice
        elseif v.mode==df.title_mode_type.CONTINUE_ACTIVE_WORLD then
            return v.savegame_header_world,v.scroll_position_world_choice,v.savegame_header
        end
    end
end

CargaOverlay=defclass(CargaOverlay,overlay.OverlayWidget)
CargaOverlay.ATTRS{
    desc=dfhack.utf2df('Fechas reales del guardado y la última sesión.'),
    viewscreens={'title'},default_enabled=true,default_pos={x=2,y=5},
    frame={w=76,h=3},visible=function() return title()~=nil end,
}
function CargaOverlay:onRenderBody(dc)
    local list,scroll,world=title()
    if not list then return end
    local _,height=dfhack.screen.getWindowSize()
    local _,y=dfhack.screen.getMousePos()
    local idx=dates.hovered(y,height,scroll,#list)
    if not idx then return end
    local entry=list[idx]
    local now=os.time()
    if self.path~=entry.full_path or self.group~=(world~=nil) or now~=(self.last or 0) then
        self.last,self.path,self.group=now,entry.full_path,world~=nil
        local function read(e)
            return dates.unix(dfhack.filesystem.mtime(e.full_path..'/world.sav'))
        end
        local saved=read(entry)
        if world then
            for _,e in ipairs(world) do
                if e.world_header.id1==entry.world_header.id1 and e.world_header.id2==entry.world_header.id2 then
                    local t=read(e)
                    if t and t>(saved or 0) then entry,saved=e,t end
                end
            end
        end
        local session=history[dates.key(entry.world_header,entry.filename_noext)]
        local a,b=dates.details(saved,session,now)
        self.lines={dfhack.utf2df(world and 'Guardado más reciente  ·  ' or 'Partida  ·  ')..entry.filename_noext,
                    dfhack.utf2df(a),dfhack.utf2df(b)}
    end
    for n,line in ipairs(self.lines) do
        dc:seek(0,n-1):string(line:sub(1,76),n==1 and COLOR_YELLOW or COLOR_WHITE,COLOR_BLACK)
    end
end
OVERLAY_WIDGETS={fechas=CargaOverlay}
