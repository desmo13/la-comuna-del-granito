--@ module=true
local gui=require('gui')
local widgets=require('gui.widgets')
local science=reqscript('internal/comuna/ciencia')
local art=reqscript('internal/comuna/graficos')
local enc=dfhack.utf2df
local labels={metal='Industria',campo='Abastos',gestion='Gestión',defensa='Defensa',yunque='Arsenal'}
local colors={Hecho=COLOR_LIGHTGREEN,Cerrado=COLOR_GREY,Libre=COLOR_WHITE,Pausa=COLOR_LIGHTRED,Muestra=COLOR_YELLOW}

Tree=defclass(Tree,gui.ZScreenModal)
Tree.ATTRS{focus_path='comuna/arbol',data=DEFAULT_NIL,status=DEFAULT_NIL,
    pick=DEFAULT_NIL,back=DEFAULT_NIL,x=1,y=1}
function Tree:node()
    return science.projects[science.branches[self.y].nodes[self.x]]
end
function Tree:choose()
    local p=self:node()
    self:dismiss()
    self.pick(p,self.x,self.y)
end
function Tree:init()
    local views={}
    local function label(l,t,w,h,text,fn)
        views[#views+1]=widgets.Label{frame={l=l,t=t,w=w,h=h},text=text,on_click=fn}
    end
    label(0,0,65,1,{{text=enc('Rama               Fundamentos      Desarrollo       Aplicación'),pen=COLOR_BROWN}})
    local max=0
    for i,b in ipairs(science.branches) do
        max=math.max(max,#b.nodes)
        local y=(i-1)*4+2
        label(0,y,19,2,art.heading('rama_'..b.key,enc(labels[b.key])))
        for j,k in ipairs(b.nodes) do
            local p=science.projects[k]
            local x=19+17*(j-1)
            local state=self.status(self.data,p)
            local function marked() return self.x==j and self.y==i end
            label(x,y,14,2,{
                {text=function() return (marked() and '> ' or '  ')..enc(p.short) end,
                    pen=function() return marked() and COLOR_YELLOW or COLOR_WHITE end},
                NEWLINE,{text=enc('  '..state),pen=colors[state] or COLOR_LIGHTCYAN}
            },function() self.x,self.y=j,i;self:choose() end)
            if j<#b.nodes then label(x+14,y,3,1,{{text='->',pen=COLOR_BROWN}}) end
        end
    end
    local width=21+17*max
    local bottom=#science.branches*4+2
    label(0,bottom,width-2,1,{{text=function()
        local p=self:node()
        local deps={}
        for _,id in ipairs(p.requires) do deps[#deps+1]=science.projects[id].short end
        return enc(p.name..(#deps>0 and ' · Requiere '..table.concat(deps,' y ') or ' · Inicial'))
    end,pen=COLOR_LIGHTCYAN}})
    label(0,bottom+1,width-2,1,{{text=function() return enc(self:node().benefit) end}})
    label(0,bottom+3,width-2,1,{{text='Hecho  ',pen=COLOR_LIGHTGREEN},{text='Libre  ',pen=COLOR_WHITE},
        {text='Cerrado  ',pen=COLOR_GREY},{text='Pausa  ',pen=COLOR_LIGHTRED},
        {text='Muestra pendiente',pen=COLOR_YELLOW}})
    label(0,bottom+5,width-2,1,enc('Flechas para moverte · Intro o clic para abrir · Esc para volver'))
    self:addviews{widgets.Window{frame={w=width+2,h=bottom+10},frame_title=enc('Academia · árbol tecnológico'),subviews=views}}
end
function Tree:onInput(keys)
    if keys.LEAVESCREEN or keys._MOUSE_R then self:dismiss();self.back()
    elseif keys.SELECT then self:choose()
    elseif keys.CURSOR_LEFT or keys.KEYBOARD_CURSOR_LEFT then self.x=math.max(1,self.x-1)
    elseif keys.CURSOR_RIGHT or keys.KEYBOARD_CURSOR_RIGHT then self.x=self.x+1
    elseif keys.CURSOR_UP or keys.KEYBOARD_CURSOR_UP or keys.STANDARDSCROLL_UP then self.y=math.max(1,self.y-1)
    elseif keys.CURSOR_DOWN or keys.KEYBOARD_CURSOR_DOWN or keys.STANDARDSCROLL_DOWN then self.y=math.min(#science.branches,self.y+1)
    else return Tree.super.onInput(self,keys) end
    self.x=math.min(self.x,#science.branches[self.y].nodes)
    return true
end
function open(data,status,project,back,x,y)
    Tree{data=data,status=status,x=x or 1,y=y or 1,back=back,pick=function(p,col,line)
        project(p,function() open(data,status,project,back,col,line) end)
    end}:show()
end
