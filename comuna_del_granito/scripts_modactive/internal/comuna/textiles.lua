--@ module=true
stages={Farmers='Hilo',Loom='Tela',Clothiers='Confección'}
garments={
    {key='ARMOR',label='Camisas',job='MakeArmor',sub='ITEM_ARMOR_SHIRT',count=1},
    {key='PANTS',label='Pantalones',job='MakePants',sub='ITEM_PANTS_PANTS',count=1},
    {key='SHOES',label='Pares de zapatos',job='MakeShoes',sub='ITEM_SHOES_SHOES',count=2},
}
local fibers={'cloth','yarn','silk'}
function settings()
    return {shops={},minimum={Farmers=0,Loom=0,Clothiers=0},status={}}
end
function enabled(cfg,id)
    local mode=cfg.shops[tostring(id)]
    if mode~=nil then return mode end
    return cfg.auto==true
end
function requirements(rows)
    local needs={ARMOR=0,PANTS=0,SHOES=0}
    for _,p in ipairs(rows) do
        for _,g in ipairs(garments) do
            if (p.good[g.key] or 0)<g.count then needs[g.key]=needs[g.key]+1 end
        end
    end
    return needs
end
local function choose(stock)
    for _,key in ipairs(fibers) do if stock[key]>0 then return key end end
end
local function total(stock)
    return stock.cloth+stock.silk+stock.yarn
end
local function spec(shop,job,category,cond)
    return {id=0,workshop_id=shop.id,job=job,amount_total=1,frequency='OneTime',
        material_category=category and {category},item_conditions={cond}}
end
local function condition(kind,flag)
    return {item_type=kind,condition='AtLeast',value=1,flags={flag=='cloth' and 'plant' or flag}}
end

-- El gestor y los talleres pueden referirse al mismo encargo. Un conjunto por
-- etapa y prenda basta para ceder el turno sin contabilizar dos veces.
function schedule(cfg,need,stock,shops,busy,submit)
    local report,deficit={},0
    local gaps={}
    for _,g in ipairs(garments) do
        local missing=math.max(0,need[g.key]+cfg.minimum.Clothiers-stock[g.key]//g.count)
        gaps[g.key]=missing
        deficit=deficit+missing
    end
    local clothGap=math.max(0,deficit+cfg.minimum.Loom-total(stock.fabric))
    local threadGap=math.max(0,clothGap+cfg.minimum.Farmers-total(stock.thread))
    table.sort(shops,function(a,b) return a.id<b.id end)
    for _,f in ipairs(shops) do
        local k=f.kind
        local order,reason
        if not enabled(cfg,f.id) then reason='Desactivada'
        elseif f.busy then reason='Taller ocupado'
        elseif k=='Farmers' then
            if threadGap==0 then reason='Hilo suficiente'
            elseif busy.ProcessPlants or busy.SpinThread then reason='Ya se está produciendo hilo'
            elseif stock.plants>0 then
                order=spec(f,'ProcessPlants',nil,condition('PLANT','processable'))
            elseif stock.wool>0 then
                order=spec(f,'SpinThread','strand',{condition='AtLeast',value=1,flags={'unrotten','body_part','hair_wool'}})
            else reason='Faltan plantas textiles o lana' end
        elseif k=='Loom' then
            local fiber=choose(stock.thread)
            if clothGap==0 then reason='Tela suficiente'
            elseif busy.WeaveCloth then reason='Hay un encargo de tejido'
            elseif not fiber then reason='Faltan madejas completas'
            else
                local cond=condition('THREAD',fiber)
                table.insert(cond.flags,'collected')
                order=spec(f,'WeaveCloth',fiber=='cloth' and 'plant' or fiber,cond)
            end
        elseif k=='Clothiers' then
            local fiber=choose(stock.fabric)
            local target
            for _,g in ipairs(garments) do
                if gaps[g.key]>0 and not busy[g.job] and (not target or gaps[g.key]>gaps[target.key]) then target=g end
            end
            if deficit==0 then reason='Vestuario cubierto'
            elseif not target then reason='Ya hay encargos de esas prendas'
            elseif not fiber then reason='Falta tela libre'
            else
                order=spec(f,target.job,fiber,condition('CLOTH',fiber))
                order.item_type=target.key
                order.item_subtype=target.sub
            end
        end
        if order then
            if submit(order) then
                busy[order.job]=true
                if k=='Clothiers' then
                    local fiber=order.material_category[1]
                    stock.fabric[fiber]=stock.fabric[fiber]-1
                end
                reason='Tanda encargada'
            else reason='El gestor rechazó el encargo' end
        end
        report[tostring(f.id)]=reason
    end
    return report
end
