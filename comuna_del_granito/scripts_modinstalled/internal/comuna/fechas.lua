--@ module=true
-- La versión Windows de DFHack entrega FILETIME en intervalos de 100 ns.
function unix(t)
    if not t or t<=0 then return end
    if t>10000000000000000 then t=t//10000000-11644473600 end
    if t>=0 and t<32503680000 then return math.floor(t) end
end

function elapsed(now,t)
    if not t then return 'Sin fecha' end
    local delta=now-t
    if delta<0 then return 'Revisar el reloj' end
    if delta<60 then return 'Hace menos de un minuto' end
    for _,u in ipairs{{86400,'día'},{3600,'hora'},{60,'minuto'}} do
        if delta>=u[1] then
            local n=delta//u[1]
            return ('Hace %d %s%s'):format(n,u[2],n>1 and 's' or '')
        end
    end
end

function key(header,folder)
    if header and folder and folder~='' then
        return ('%s-%s/%s'):format(header.id1,header.id2,folder)
    end
end

function details(saved,session,now)
    local when=session and unix(session.time)
    local function stamp(t) return t and os.date('%d/%m/%Y %H:%M',t) or 'sin fecha' end
    local ref=when or saved
    return (when and 'Sesión más reciente  '..stamp(when) or 'Sin registro de sesión')..
        '   ·   '..elapsed(now,ref)..(not when and ref and ' desde el guardado' or ''),
        'Guardado  '..stamp(saved)..(session and session.version and '   ·   Comuna '..session.version or '')
end

function hovered(y,height,scroll,size)
    if size==0 then return end
    local offset=(y or -1)-(height//2+2)
    if offset>=0 and offset%3<2 and offset//3+scroll<size then return scroll+offset//3 end
    return math.min(scroll,size-1)
end
