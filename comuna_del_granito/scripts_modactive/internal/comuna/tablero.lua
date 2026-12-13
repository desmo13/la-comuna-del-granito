--@ module=true
-- Geometría en celdas y filtrado de filas. Las cadenas ya usan la página de DF.
function layout(w,h,dock)
    local wide=w>=90 and not dock
    local aside=wide and math.min(44,w//3) or 0
    local top=wide and 6 or math.max(6,math.min(13,h//2))
    local bottom=h-5
    return {aside=aside,top=top,bottom=bottom,width=w-aside,
        height=math.max(1,bottom-top),summary=wide and math.max(1,h-11) or math.max(1,top-5)}
end
function clip(s,w)
    if w<1 then return '' end
    if #s<=w then return s end
    if w<4 then return s:sub(1,w) end
    return s:sub(1,w-3)..'...'
end
function lines(body,width)
    local out={}
    width=math.max(1,width)
    for line in (body..'\n'):gmatch('(.-)\n') do
        while #line>width do
            local cut=line:sub(1,width+1):match('^.*() ') or width+1
            if cut<=1 then cut=width+1 end
            out[#out+1]=line:sub(1,cut-1)
            line=line:sub(cut):gsub('^ +','')
        end
        out[#out+1]=line
    end
    return out
end
function filter(rows,query,order)
    local view={}
    for i,r in ipairs(rows) do
        if query=='' or r.text:lower():find(query:lower(),1,true) then
            view[#view+1]={index=i,row=r}
        end
    end
    if order~=0 then
        table.sort(view,function(a,b)
            local x,y=a.row,b.row
            local l,r=x.text:lower(),y.text:lower()
            if order==2 then l,r=x.metric or -1,y.metric or -1 end
            if l==r then return a.index<b.index end
            if order==2 then return l>r end
            return l<r
        end)
    end
    return view
end
function bar(value,width)
    local n=math.min(width,math.max(0,math.floor(width*value/100+.5)))
    return string.rep(string.char(219),n)..string.rep(string.char(176),width-n)
end
