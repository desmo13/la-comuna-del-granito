--@ module=true
-- La misma mesa admite fichas, secciones y tablas con selección, teclado y ratón.
local gui=require('gui')
local widgets=require('gui.widgets')
local native=require('gui.dialogs')
local art=reqscript('internal/comuna/graficos')
local layout=reqscript('internal/comuna/tablero')
local enc=dfhack.utf2df
local function translate(s) return (s:gsub('[^\n]+',enc)) end
local function pen(fg,bg) return {fg=fg,bg=bg or COLOR_BLACK} end
local gold,ivory,moss,amber=COLOR_YELLOW,COLOR_WHITE,COLOR_LIGHTGREEN,COLOR_BROWN
local function portrait(dc,id,x,y)
    if not id or not dfhack.screen.inGraphicsMode() then return end
    local u=df.unit.find(id)
    if not u then return end
    local t=u.portrait_texpos
    if t<=0 then t=u.sheet_icon_texpos end
    if t<=0 then
        for i=0,1 do for j=0,1 do
            if u.texpos_currently_in_use[i][j] and u.texpos[i][j]>0 then t=u.texpos[i][j] end
        end end
    end
    if t>0 then dc:seek(x,y):tile(32,t,ivory) end
end
Board=defclass(Board,gui.ZScreenModal)
Board.ATTRS{focus_path='comuna/panel',spec=DEFAULT_NIL}
function Board:init()
    self.tab,self.selected,self.order,self.offset,self.query=1,1,0,0,''
    self.hit={}
    self.win=widgets.Window{frame={w=100,h=32},draggable=false,frame_inset=1,
        frame_style=gui.INTERIOR_MEDIUM_FRAME,no_force_pause_badge=true,
        on_render=function(dc) self:draw(dc) end}
    self:addviews{self.win}
    self:update()
end
function Board:preUpdateLayout(rect)
    if not self.win then return end
    local w=math.min(rect.width,self.spec.dock and 68 or 122)
    local n=#self.spec.rows
    local h=math.min(rect.height,math.max(self.spec.graph and 32 or w<92 and 28 or 25,
        math.min(47,15+n),math.min(46,15+#layout.lines(self.spec.body,36))))
    self.win.frame={w=w,h=h,r=self.spec.dock and 0 or nil}
end
function Board:update()
    self.view=layout.filter(self.spec.rows,self.query,self.order)
    self.selected,self.offset=1,0
end
function Board:exit(fn)
    self:dismiss()
    if fn then fn() end
end
function Board:choose(i)
    local v=self.view[i]
    if not v then return end
    local r=v.row
    if r.disabled then return end
    if self.spec.pick then return self:exit(function() self.spec.pick(v.index,r) end) end
    self:exit(r.on_select or r[2])
end
function Board:change(i)
    local t=self.spec.tabs and self.spec.tabs[i]
    if t and t.fn then self:exit(t.fn) end
end
function Board:scroll(delta)
    self.offset=math.max(0,math.min(self.maxOffset or 0,self.offset+delta))
end
function Board:sort()
    self.order=(self.order+1)%(self.spec.metric and 3 or 2)
    self:update()
end
function Board:draw(dc)
    local w,h=dc.width,dc.height
    local spec=self.spec
    local g=layout.layout(w,h,spec.dock)
    local mx,my=self.win:getMousePos()
    self.hit={}
    local function draw(x,y,s,fg,bg)
        dc:seek(x,y):string(s,pen(fg,bg))
    end
    local function pad(s,n)
        local text=layout.clip(s,n)
        return text..string.rep(' ',math.max(0,n-#text))
    end
    local function button(x,y,width,label,fn,active)
        if width<1 then return end
        local over=my==y and mx>=x and mx<x+width
        table.insert(self.hit,{x=x,y=y,w=width,fn=fn})
        draw(x,y,pad(label,width),over and COLOR_BLACK or active and ivory or gold,
            over and COLOR_CYAN or active and COLOR_RED or COLOR_BLACK)
        return over
    end
    local function line(y)
        draw(0,y,string.rep(string.char(196),w),amber)
    end
    art.paint(dc,spec.icon,0,0)
    draw(6,0,layout.clip(spec.title,w-19),gold)
    draw(6,1,layout.clip(spec.subtitle or enc('La Comuna del Granito'),w-19),COLOR_GREY)
    button(w-12,0,12,' Esc Volver ',function() self:exit(spec.back) end)
    local tabs=spec.tabs
    if tabs then
        local width=math.max(1,w//#tabs)
        for i,t in ipairs(tabs) do
            button((i-1)*width,3,width-1,' '..enc(t.label),function() self:change(i) end,i==spec.tab)
        end
    else line(3) end
    local aside=g.aside>0 and g.width+2 or 1
    local limit=g.aside>0 and g.aside-3 or w-3
    local info=layout.lines(spec.body,limit)
    self.maxOffset=math.max(0,#info-g.summary)
    self.offset=math.min(self.offset,self.maxOffset)
    if g.aside>0 then
        for y=5,h-5 do draw(g.width,y,string.char(179),amber) end
        draw(aside,5,enc('INFORME'),gold)
    end
    local iy=g.aside>0 and 6 or 4
    for i=1,g.summary do
        local s=info[i+self.offset]
        if s then
            local pct=s:match('%((%d+)%%%)')
            if pct and g.aside>0 and #s<=limit-6 then
                draw(aside+limit-6,iy+i-1,layout.bar(tonumber(pct),6),amber)
            end
            draw(aside,iy+i-1,s,i==1 and COLOR_LIGHTCYAN or ivory)
        end
    end
    if spec.graph and g.aside>0 and #info+7<=g.summary then
        local y=iy+#info+1
        draw(aside,y,enc('Evolución semanal'),gold)
        local width=math.max(1,math.min(3,limit//12))
        for i,v in ipairs(spec.graph) do
            for j=1,5 do
                local full=v>(5-j)*20
                draw(aside+(i-1)*width,y+j,string.rep(string.char(full and 219 or 176),width-1>0 and width-1 or 1),
                    full and COLOR_LIGHTCYAN or COLOR_DARKGREY)
            end
        end
    end
    if self.maxOffset>0 then
        local y=g.aside>0 and 5 or 2
        button(w-15,y,6,' - Inf',function() self:scroll(-g.summary) end)
        button(w-8,y,7,' + Inf',function() self:scroll(g.summary) end)
    end
    local header=g.top-1
    local label=self.search and enc('Buscar · ')..self.query..'_' or self.query~='' and '/'..self.query or spec.header or enc('OPCIONES')
    local column=g.width-20
    if spec.trade and not self.search and self.query=='' then
        draw(1,header,enc('Recurso'),COLOR_LIGHTCYAN)
        draw(g.width-20,header,enc('Exist.   Mín.  Saldo'),COLOR_LIGHTCYAN)
        column=g.width-40
    else draw(1,header,pad(label,column-2),self.search and gold or COLOR_LIGHTCYAN) end
    if #spec.rows>1 then
        local sort=({spec.metric or 'Orden','A-Z','Mayor primero'})[self.order+1]
        button(column,header,18,' [O] '..sort,function() self:sort() end)
    end
    local total=#self.view
    local first=math.max(1,math.min(self.selected-g.height//2,total-g.height+1))
    self.page=g.height
    local current=self.view[self.selected]
    if total==0 then draw(2,g.top,enc('Sin entradas'),COLOR_GREY) end
    for i=first,math.min(total,first+g.height-1) do
        local y=g.top+i-first
        local row=self.view[i].row
        local hot=mx and mx<g.width and my==y
        if hot then current=self.view[i] end
        local bg=hot and COLOR_CYAN or self.selected==i and COLOR_BLUE or COLOR_BLACK
        local fg=hot and COLOR_BLACK or row.disabled and COLOR_GREY or self.selected==i and gold or row.pen or ivory
        local n=g.width-2
        local value=row.value
        local extra=row.percent and 16 or value and math.min(24,#value+1) or 0
        local text=pad((self.selected==i and '> ' or '  ')..((row.unit or row.sprite) and '  ' or '')..row.text,n-extra)
        draw(1,y,text,fg,bg)
        if row.percent then
            local quality=row.inverse and 100-row.percent or row.percent
            local color=hot and COLOR_BLACK or quality<35 and COLOR_LIGHTRED or quality>=70 and moss or gold
            draw(g.width-17,y,(' %3d%% '):format(row.percent)..layout.bar(row.percent,10),color,bg)
        elseif value then draw(g.width-extra-1,y,pad(' '..value,extra),hot and COLOR_BLACK or COLOR_LIGHTCYAN,bg) end
        if row.unit then portrait(dc,row.unit,2,y)
        elseif row.sprite and row.sprite>0 and dfhack.screen.inGraphicsMode() then
            dc:seek(3,y):tile(32,row.sprite,ivory)
        end
        table.insert(self.hit,{x=1,y=y,w=n,fn=function() self:choose(i) end})
    end
    if w>=78 then draw(w-26,h-1,enc('En pausa'),COLOR_GREY) end
    line(h-5)
    if current then
        local r=current.row
        local tip=r.tip or r.text
        if #r.text>g.width-5 and r.tip then tip=r.text..enc(' · ')..tip end
        local context=layout.lines(tip,w-3)
        draw(1,h-4,context[1] or '',COLOR_LIGHTCYAN)
        draw(1,h-3,context[2] or '',COLOR_GREY)
    end
    button(1,h-1,16,enc(' Intro · Abrir '),function() self:choose(self.selected) end,true)
    button(18,h-1,13,enc(' / Buscar'),function() self.search=true end)
    if tabs and w>=60 then draw(33,h-1,enc('Tab · Secciones'),COLOR_GREY) end
    draw(w-11,h-1,('%d / %d'):format(total>0 and self.selected or 0,total),gold)
end
function Board:onInput(k)
    if self.search then
        if k.LEAVESCREEN or k._MOUSE_R then self.search=false;self.query=''
        elseif k.SELECT then self.search=false;return true
        elseif k._STRING==0 or k.CUSTOM_BACKSPACE then self.query=self.query:sub(1,-2)
        elseif k._STRING and k._STRING>=32 and k._STRING<256 then self.query=self.query..string.char(k._STRING)
        else return true end
        self:update()
    elseif k.LEAVESCREEN or k._MOUSE_R then self:exit(self.spec.back)
    elseif k._MOUSE_L then
        local x,y=self.win:getMousePos()
        for _,b in ipairs(self.hit) do
            if y==b.y and x>=b.x and x<b.x+b.w then b.fn();break end
        end
    elseif k.SELECT then self:choose(self.selected)
    elseif k.CUSTOM_O then self:sort()
    elseif k._STRING==47 or k.CUSTOM_CTRL_F then self.search=true
    elseif self.spec.tabs and (k.CHANGETAB or k.SEC_CHANGETAB or k.CURSOR_LEFT or k.CURSOR_RIGHT) then
        local n=#self.spec.tabs
        self:change((self.spec.tab-1+((k.SEC_CHANGETAB or k.CURSOR_LEFT) and -1 or 1))%n+1)
    elseif k.CURSOR_RIGHT then self:scroll(1)
    elseif k.CURSOR_LEFT then self:scroll(-1)
    else
        local down=k.STANDARDSCROLL_DOWN or k.CURSOR_DOWN or k.CONTEXT_SCROLL_DOWN
        local up=k.STANDARDSCROLL_UP or k.CURSOR_UP or k.CONTEXT_SCROLL_UP
        local delta=down and 1 or up and -1 or k.STANDARDSCROLL_PAGEDOWN and self.page or k.STANDARDSCROLL_PAGEUP and -self.page
        if delta then
            local x=self.win:getMousePos()
            if self.maxOffset>0 and x and x>=self.win.frame_body.width*2//3 and (k.CONTEXT_SCROLL_UP or k.CONTEXT_SCROLL_DOWN) then self:scroll(delta)
            else self.selected=math.max(1,math.min(#self.view,self.selected+delta)) end
        end
    end
    return true
end
function open(spec)
    return Board{spec=spec}:show()
end
function item(text,fn,tip,more)
    local r=more or {}
    r.text,r.on_select,r.tip=enc(text),fn,tip and translate(tip)
    if r.value then r.value=enc(r.value) end
    return r
end
function page(title,body,rows,back,icon,options)
    local s=options or {}
    s.title,s.body,s.rows,s.back,s.icon=enc(title),translate(table.concat(body,'\n')),rows,back,icon
    if s.header then s.header=enc(s.header) end
    if s.subtitle then s.subtitle=enc(s.subtitle) end
    if s.metric then s.metric=enc(s.metric) end
    return open(s)
end
-- Adaptación de los paneles existentes. Conserva los índices originales al filtrar.
function forSection(icon,dock)
    local api={showInputPrompt=native.showInputPrompt,showYesNoPrompt=native.showYesNoPrompt,showMessage=native.showMessage}
    function api.showListPrompt(title,body,color,choices,pick,back)
        if type(body)=='table' then
            local parts={}
            for _,token in ipairs(body) do if type(token)=='string' then parts[#parts+1]=token end end
            body=table.concat(parts):gsub('\n  ','\n'):gsub('^  ','')
        end
        local metric
        for _,r in ipairs(choices) do
            local n,goal=r.text:match('(%d+)%s*/%s*(%d+)')
            if n and tonumber(goal)>0 and not r.percent then
                r.metric=tonumber(n)*100//tonumber(goal)
                r.percent=math.min(100,r.metric)
            end
            if r.metric then metric=enc(icon=='acogida' and 'Satisfacción' or 'Valor') end
        end
        return open{title=title,body=body or '',rows=choices,icon=icon,back=back,pick=pick,dock=dock,metric=metric}
    end
    function api.section(symbol,title,body,items,back)
        return page(title,body,items,back,symbol)
    end
    function api.assembly(lines,choices)
        local labels={'Gobierno','Producción','Sociedad','Exterior','Memoria'}
        local icons={'actas','comision','bienestar','exterior','archivo'}
        local districts={{},{},{},{},{}}
        local order={['Comisión Estatal']=2,['Academia']=2,['Reservas']=2,['Comisariado de Bienestar']=3,
            ['Estado político']=3,['Casa de los Sindicatos']=3,['Acogida']=3,['Comisariado de Asuntos']=4,
            ['Comercio']=4,['Casa de la Memoria']=5,['La Voz']=5,['Archivo']=5}
        for _,r in ipairs(choices) do
            local k=1
            for pattern,index in pairs(order) do if r.text:find(enc(pattern),1,true)==1 then k=index;break end end
            table.insert(districts[k],r)
        end
        local function section(i)
            local tabs={}
            for j,label in ipairs(labels) do tabs[j]={label=label,fn=function() section(j) end} end
            return page('La Comuna del Granito',lines,districts[i],nil,icons[i],
                {tabs=tabs,tab=i,header='LIBRO DE ACTAS',subtitle='Asamblea de la fortaleza'})
        end
        return section(1)
    end
    return api
end
