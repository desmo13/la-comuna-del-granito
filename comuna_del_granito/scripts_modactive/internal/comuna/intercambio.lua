--@ module=true
local diplomacy=reqscript('internal/comuna/exterior')
goods={
    {'food','Alimentos','campo'},{'drink','Bebidas','bebidas'},{'wood','Madera','vivienda'},
    {'stone','Piedra','industria'},{'metal','Barras de metal','metal'},{'ore','Mineral','metal'},
    {'fuel','Combustible','metal'},{'cloth','Tela','sanidad'},{'thread','Hilo','sanidad'},
    {'leather','Cuero','industria'},{'containers','Recipientes','bebidas'},
    {'craft','Artesanía ornamental','industria'},
}
local function priority(plan,key)
    local g=plan and plan.goals[key]
    return g and g.target>0 and g.priority or 0
end
function balance(s,stock)
    local d=s.foreign
    local plan=s.planning and s.planning.active
    local counts={}
    local settlers=0
    for _,r in pairs(d.people) do
        if r.present and not r.citizen and (d.reception or r.protected) then settlers=settlers+1 end
    end
    local reserve=(s.science.done.raciones and 3 or 2)*stock.pop+settlers
    local extra=s.defense and reqscript('internal/comuna/intendencia').reserves(s.defense) or {}
    local base={food=reserve,drink=reserve,cloth=stock.pop//3,thread=stock.pop//5,
        wood=5,metal=5,stone=5,leather=2,ore=5,fuel=3,containers=2,craft=0}
    for _,g in ipairs(goods) do
        local k=g[1]
        local level=priority(plan,g[3])
        local safe=base[k]+(extra[k] or 0)+(k=='craft' and 0 or level*2)
        if k=='wood' then safe=safe+priority(plan,'industria') end
        if k=='food' or k=='drink' then
            if stock[k..'Low'] then safe=math.max(safe,stock[k]+stock.pop) end
        end
        local floor=math.max(safe,d.floor[k] or 0)
        local n=stock[k] or 0
        counts[k]={stock=n,minimum=floor,automatic=safe,surplus=math.max(0,n-floor),need=math.max(0,floor-n)}
    end
    d.counts=counts
    return counts
end

-- Agrupa por envase. No se admite un lote si falta siquiera una pila
-- (contenido ajeno, reservado, prohibido o de otra categoría).
function pack(groups,entry,parent,count)
    local g=groups[parent.id]
    if not g then
        g={item=parent,id=parent.id,kind=entry.kind,size=0,parts={},expected=count}
        groups[parent.id]=g
    end
    if entry.kind~=g.kind then g.mixed=true end
    g.size=g.size+entry.size
    g.parts[#g.parts+1]=entry
end
function complete(g)
    return not g.mixed and #g.parts==g.expected and g.expected>0
end

function allowed(d,delegations,day)
    if not d.auto then return 'Preparación desactivada' end
    if #delegations==0 then return 'Sin caravana comercial' end
    if #delegations>1 then return 'Varias caravanas comparten el depósito. Elige los lotes a mano.' end
    local p=delegations[1]
    if diplomacy.blocked(d,p,day) then return 'Intercambio suspendido' end
    local aid=d.partners[d.aid]
    if aid and aid.civ==p.civ and not diplomacy.blocked(d,aid,day) then return nil,aid end
    if not diplomacy.agreement(d,p,'trade',day) then return 'Falta un acuerdo comercial' end
end

-- El presupuesto de cada visita se descuenta por lotes completos. El motor
-- comprueba el objeto de nuevo justo antes de ordenar el transporte.
function dispatch(s,peers,day,items,mark)
    local d=s.foreign
    local reason,aid=allowed(d,peers,day)
    if reason then return 0,reason end
    local p=peers[1]
    local limit=d.limit
    if (d.concession or 0)>day then limit=limit//2 end
    local remaining=limit-(d.sent or 0)
    if remaining<=0 then return 0,'Cupo de la visita cubierto' end
    local pool={}
    for k,c in pairs(d.counts) do pool[k]=c.surplus end
    table.sort(items,function(a,b)
        if a.requested~=b.requested then return a.requested==true end
        return a.id<b.id
    end)
    local units=0
    for _,i in ipairs(items) do
        if remaining<=0 then break end
        local k=i.kind
        local size=i.size
        local select=aid and k=='food' and size<=5 or not aid and d.enabled[k]
        if select and size>0 and size<=(pool[k] or 0) and not d.prepared[tostring(i.id)] and mark(i) then
            d.prepared[tostring(i.id)]={kind=k,day=day,civ=p.civ,aid=aid and aid.key}
            remaining=remaining-1
            d.sent=(d.sent or 0)+1
            pool[k]=pool[k]-size
            units=units+size
            if aid then aid.aid=false;d.aid=nil;break end
        end
    end
    if units==0 then return 0,'Sin lotes libres que respeten las reservas y los mandatos' end
    return units,'Unidades encargadas para el depósito · '..units
end

-- Se exige observar el mismo identificador al otro lado de la transacción.
-- Una orden de acarreo, una oferta o la desaparición del objeto no son ventas.
function settle(s,session,day,read,emit)
    local d=s.foreign
    local result={day=day,civ=session.civ,name=session.name,imports=0,exports=0,goods={}}
    for id,prior in pairs(session.items) do
        local actual=read(id)
        if actual and prior.trader~=actual.trader and prior.type==actual.type and prior.size==actual.size then
            local field=prior.trader and 'imports' or 'exports'
            local kind=prior.kind or 'other'
            local row=result.goods[kind] or {imports=0,exports=0}
            result.goods[kind]=row
            row[field]=row[field]+prior.size
            result[field]=result[field]+prior.size
            local prepared=d.prepared[tostring(id)]
            if not prior.trader and prepared and prepared.civ==session.civ and prepared.aid then
                local ally=d.partners[prepared.aid]
                if ally then
                    ally.relation=diplomacy.clamp(ally.relation+8)
                    result.aid=ally.name
                    prepared.aid=nil
                end
            end
            prior.trader=actual.trader
        end
    end
    if result.imports+result.exports==0 then return end
    local p=d.partners['c'..session.civ]
    if p then
        p.relation=diplomacy.clamp(p.relation+(p.embargo and -5 or 2))
    end
    local plan=s.planning and s.planning.active
    if plan and day>=plan.start and day<plan.start+1680 then
        result.plan=plan.number
        plan.external=plan.external or {imports=0,exports=0}
        for _,k in ipairs({'imports','exports'}) do plan.external[k]=plan.external[k]+result[k] end
    end
    d.ledger[#d.ledger+1]=result
    emit('comercio','Intercambio con '..session.name,
        ('Unidades recibidas: %d. Unidades entregadas: %d.'):format(result.imports,result.exports)..
            (result.aid and ' Remesa de ayuda para '..result.aid..'.' or ''))
    return result
end
