"""Catálogo de fantasía y generador de raws de La Comuna para DF 53.17.
Los valores son unidades internas del juego. No modelan mecanismos físicos.
"""
from pathlib import Path


MOD=Path(__file__).resolve().parents[1]/'comuna_del_granito'
PREFIX='CG191_'
# Código, nombre, plural, clase de gema, sello, coste del taller, atributos del juego.
EQUIPO=[
    ('REVOLVER','revólver de ecos','revólveres de ecos','eco de sal','ALBA',2,260,850,155,4,1,14),
    ('CARABINA','carabina de aurora','carabinas de aurora','chispa de aurora','ALBA',3,380,1030,185,3,2,12),
    ('FUSIL','fusil avanzado de runas','fusiles avanzados de runas','runa de zafiro','ECO',4,640,1190,215,3,5,8),
    ('AMETRALLADORA','ametralladora de centellas','ametralladoras de centellas','centella violeta','ECO',5,980,920,160,6,1,18),
]
# Código, nombre, descripción, referencia a anatomía nativa, tamaño de juego,
# esencia de la interacción fantástica, alcance en casillas, espera en ticks, coste en barras.
MEC='COLOSSUS_BRONZE'
MOVILES=[
    ('GATLING','ametralladora Gatling de luciérnagas','Un carro de bronce con ojos de luciérnaga. Despierta con el canto del yunque.',MEC,120000,'OLIVINE',6,85,5),
    ('CAMPO','cañón de campaña del alba','Una fragua ambulante de la que brotan fragmentos de sol.',MEC,175000,'MICROCLINE',10,185,6),
    ('MORTERO','mortero de los sueños','Un caldero animado por los sueños del maestro de la forja. Exhala perlas de sal.',MEC,145000,'ROCK_SALT',9,210,6),
    ('PESADO','cañón pesado de asedio','Una mole con el corazón de una montaña. Escupe cristales de mármol.',MEC,310000,'MARBLE',12,370,10),
    ('VIROTES','lanzavirotes industrial','Una araña de fundición que invoca espinas de cristal azul.',MEC,155000,'MICROCLINE',8,130,6),
    ('ARIETE','ariete reforzado','Un toro de bronce que embiste con la voluntad de un espíritu de la roca.',MEC,275000,None,0,0,7),
]
ESPECIES=[
    ('ARTILLERO','coloso artillero','Una estatua de bronce con un astro atrapado en el pecho. Proyecta fragmentos de luz mineral.',MEC,225000,'MALACHITE',9,240,8),
    ('AUTOMATA','autómata ametrallador','Autómata ligero de latón. Su enjambre de chispas verdes se renueva con cada latido.',MEC,65000,'OLIVINE',5,73,4),
    ('BASTION','bastión ambulante','Un pequeño castillo de bronce habitado por un coro de espíritus de granito.',MEC,355000,'MARBLE',7,350,10),
    ('GOLEM','gólem de asedio','Un guardián de bronce y arcilla con dos enormes manos de campanero.',MEC,240000,None,0,0,7),
    ('OGRO','ogro bombardero','Un ogro con una enorme garganta de cristal. Al cantar desprende lágrimas azules.','OGRE',180000,'MICROCLINE',7,185,0),
    ('BESTIA','bestia lanzavirotes','Una criatura de seis patas con un espinazo de espinas de cristal violeta.','GIANT_BEETLE',125000,'JET',8,150,0),
    ('UMBRIO','coloso umbrío','Un autómata de las galerías profundas que invoca pedazos de noche.',MEC,185000,'OBSIDIAN',8,270,0),
    ('ESCARABAJO','escarabajo blindado','Un insecto colosal de las marismas. La coraza de quitina lleva incrustaciones de malaquita.','GIANT_BEETLE',210000,None,0,0,0),
]
# El territorio y la IA del mundo deciden la presencia real.
PUEBLOS={
    'MOUNTAIN':([],['GOLEM','ARIETE']),
    'CG19_UMBRIO':(['FUSIL','AMETRALLADORA'],['UMBRIO','GATLING','PESADO','MORTERO']),
    'CG19_ORCO':([],['OGRO','ARIETE']),
    'CG19_RATA':(['REVOLVER'],['AUTOMATA']),
    'CG19_KOBOLD':(['CARABINA'],['BESTIA']),
    'CG19_SAURIO':([],['ESCARABAJO','VIROTES']),
    'EVIL':([],['OGRO','BESTIA','BASTION']),
    'FOREST':([],['ESCARABAJO']),
    'PLAINS':(['CARABINA'],['ARTILLERO','CAMPO']),
}
# Objetos ya definidos por el juego para los cinco pueblos de frontera.
AJUAR={
    'CG19_ORCO':('AXE_GREAT','BREASTPLATE','HELM','GREAVES','SHIELD'),
    'CG19_RATA':('DAGGER_LARGE','TUNIC','HOOD','PANTS','BUCKLER'),
    'CG19_UMBRIO':('HAMMER_WAR','MAIL_SHIRT','HELM','GREAVES','SHIELD'),
    'CG19_KOBOLD':('DAGGER_LARGE','LEATHER','CAP','LEGGINGS','BUCKLER'),
    'CG19_SAURIO':('SPEAR','MAIL_SHIRT','HELM','LEGGINGS','SHIELD'),
}
SELLOS={'ALBA':'alba','ECO':'eco','ANIMA':'ánima'}
def tool(key,name):
    return f"""[ITEM_TOOL:ITEM_TOOL_CG191_{key}]
    [NAME:{name}:piezas de {name}]
    [VALUE:{1 if key in SELLOS else 8}][TILE:15][SIZE:200][HARD_MAT]
    [NO_DEFAULT_JOB][UNIMPROVABLE]"""

def especie(row):
    key,name,desc,base,size,material,tiles,wait,_=row
    remove=['NAME','CASTE_NAME','DESCRIPTION','MEGABEAST','SEMIMEGABEAST','FANCIFUL','DIFFICULTY',
        'ATTACK_TRIGGER','BIOME','LARGE_ROAMING','LARGE_PREDATOR','POPULATION_NUMBER','CLUSTER_NUMBER',
        'ARENA_RESTRICTED','BUILDINGDESTROYER','FREQUENCY','EVIL','SAVAGE','EQUIPS','NOTHOUGHT','PETVALUE',
        'PET','PET_EXOTIC','BODY_SIZE','CHANGE_BODY_SIZE_PERC','TRAINABLE_WAR','TRAINABLE','MOUNT','MOUNT_EXOTIC']
    if base==MEC:
        # El coloso deja una estatua magistral y tiene inmunidad al aturdimiento.
        remove+=['NOSTUN','NOEXERT','ITEMCORPSE','ITEMCORPSE_QUALITY','GAIT','LAIR','EXTRAVISION']
    plural={'ARTILLERO':'colosos artilleros','AUTOMATA':'autómatas ametralladores','BASTION':'bastiones ambulantes',
        'GOLEM':'gólems de asedio','OGRO':'ogros bombarderos','BESTIA':'bestias lanzavirotes','UMBRIO':'colosos umbríos',
        'ESCARABAJO':'escarabajos blindados','GATLING':'ametralladoras Gatling de luciérnagas','CAMPO':'cañones de campaña del alba',
        'MORTERO':'morteros de los sueños','PESADO':'cañones pesados de asedio','VIROTES':'lanzavirotes industriales','ARIETE':'arietes reforzados'}[key]
    out=[f'[CREATURE:CG191_{key}]',f'[COPY_TAGS_FROM:{base}]']
    out.extend(f'[CV_REMOVE_TAG:{tag}]' for tag in remove)
    out+=['[APPLY_CURRENT_CREATURE_VARIATION]','[GO_TO_START]',f'[NAME:{name}:{plural}:{name}]',
        f'[CASTE_NAME:{name}:{plural}:{name}]',f'[DESCRIPTION:{desc}]',
        '[CREATURE_CLASS:CG191_FANTASIA]','[GO_TO_END]','[SELECT_CASTE:ALL]',f'[BODY_SIZE:0:0:{size}]',
        '[PET_EXOTIC][PETVALUE:200][TRAINABLE_WAR]']
    if base==MEC:
        speed=1800 if size>=200000 else 1350
        out+=['[ITEMCORPSE:BLOCKS:NO_SUBTYPE:INORGANIC:MICROCLINE]',
              f'[APPLY_CREATURE_VARIATION:STANDARD_BIPED_GAITS:{speed}:{speed*3//4}:{speed//2}:{speed//3}:2900:3900]']
    if key in ('GOLEM','ARIETE','BASTION'):out+=['[BUILDINGDESTROYER:2]']
    if base=='GIANT_BEETLE':
        out+=['[ATTACK:BASH:BODYPART:BY_CATEGORY:HEAD]',
            '[ATTACK_SKILL:STANCE_STRIKE][ATTACK_VERB:embestir:embiste]',
            '[ATTACK_CONTACT_PERC:80][ATTACK_PREPARE_AND_RECOVER:4:5][ATTACK_PRIORITY:MAIN]']
    if material:
        out+=['[CAN_DO_INTERACTION:MATERIAL_EMISSION]',f'[CDI:TOKEN:CG191_DESTELLO_{key}]',
            '[CDI:ADV_NAME:Invocar fragmentos de luz]','[CDI:USAGE_HINT:ATTACK]',
            f'[CDI:MATERIAL:INORGANIC:{material}:SOLID_GLOB]',
            '[CDI:VERB:invocar un fragmento:invoca un fragmento:NA]',
            '[CDI:TARGET:C:LINE_OF_SIGHT]',f'[CDI:TARGET_RANGE:C:{tiles}]',
            '[CDI:MAX_TARGET_NUMBER:C:1]',f'[CDI:WAIT_PERIOD:{wait*3//2}]']
    return '\n'.join(out)

def write(folder,stem,kind,values):
    f=MOD/folder/(stem+'.txt')
    f.write_text(stem+'\n\n[OBJECT:'+kind+']\n\n'+'\n\n'.join(values)+'\n',encoding='cp437',newline='\n')

def build():
    items,reactions,graphics=[],[],[]
    def reaction(key,desc,seal,kind,cost,count=1):
        product=f'{kind}:ITEM_{kind}_CG191_{key}'
        # Una barra equivale a 150 unidades. El sello es reutilizable.
        material='COPPER' if kind=='AMMO' else 'BRONZE' if kind=='TOOL' else 'IRON'
        parts=0 if kind=='AMMO' else (1 if kind=='WEAPON' else 1+cost//4)
        extras=f'\n    [REAGENT:maquina:{parts}:TRAPPARTS:NONE:NONE:NONE]' if parts else ''
        if kind=='TOOL':
            extras+=f'\n    [REAGENT:base:{cost//2}:BLOCKS:NONE:NONE:NONE]'
        reactions.append(f"""[REACTION:CG191_{key}]
    [NAME:{desc}]
    [BUILDING:COMUNA_ARSENAL:NONE]
    [REAGENT:sello:1:TOOL:ITEM_TOOL_CG191_{seal}:NONE:NONE]
        [PRESERVE_REAGENT]
    [REAGENT:metal:{150*cost}:BAR:NONE:INORGANIC:{material}]{extras}
    [PRODUCT:100:{count}:{product}:GET_MATERIAL_FROM_REAGENT:metal:NONE]
    [SKILL:MECHANICS]""")
    def icon(key,x):
        graphics.append(f'[TOOL_GRAPHICS:CG191_TALLA:{x}:0:ITEM_TOOL_CG191_{key}]')
    for i,(seal,name) in enumerate(SELLOS.items()):
        items.append(tool(seal,'sello del yunque de '+name))
        icon(seal,i)
    for i,(key,name,plural,gem,seal,cost,size,force,vel,aim,recovery,batch) in enumerate(EQUIPO):
        items.append(f"""[ITEM_WEAPON:ITEM_WEAPON_CG191_{key}]
    [NAME:{name}:{plural}]
    [SIZE:{size}][SKILL:HAMMER][RANGED:CROSSBOW:CG191_{key}]
    [AIM_DIFFICULTY:{aim}][LOADED:30:7]
    [INITIATE_SHOT_TIME:{1 if i==3 else 2}][SHOT_RECOVERY_TIME:{recovery}]
    [SHOOT_FORCE:{force}][SHOOT_MAXVEL:{vel}]
    [TWO_HANDED:{0 if i>0 else 50000}][MINIMUM_SIZE:20000][MATERIAL_SIZE:{cost}]
    [ATTACK:BLUNT:1000:200:golpear:golpea:NO_SUB:400]
        [ATTACK_PREPARE_AND_RECOVER:4:4]

[ITEM_AMMO:ITEM_AMMO_CG191_{key}]
    [NAME:{gem}:gemas de {gem}]
    [CLASS:CG191_{key}][SIZE:{[100,110,140,90][i]}]
    [ATTACK:BLUNT:{[12,10,8,15][i]}:100:impactar:impacta:NO_SUB:{[880,960,1100,800][i]}]
        [ATTACK_PREPARE_AND_RECOVER:3:3]""")
        reaction(key,'montar '+name,seal,'WEAPON',cost)
        reaction('GEMA_'+key,'tallar gemas de '+gem,seal,'AMMO',1,batch)
        # La clase nativa de munición se comparte solo con el artículo correspondiente.
        items[-1]=items[-1].replace('ITEM_AMMO_CG191_'+key,'ITEM_AMMO_CG191_GEMA_'+key)
        j=3+3*i
        graphics.append(f"""[WEAPON_GRAPHICS:ITEM_WEAPON_CG191_{key}]
    [WEAPON_GRAPHICS_DEFAULT:CG191_TALLA:{j}:0]
    [WEAPON_GRAPHICS_MATERIAL:CG191_TALLA:{j}:0]
    [WEAPON_GRAPHICS_ARTIFACT:CG191_TALLA:{j}:0]
[AMMO_GRAPHICS:ITEM_AMMO_CG191_GEMA_{key}]
    [AMMO_GRAPHICS_STRAIGHT_DEFAULT:CG191_TALLA:{j+1}:0]
    [AMMO_GRAPHICS_DIAGONAL_DEFAULT:CG191_TALLA:{j+2}:0]""")
    for i,row in enumerate(MOVILES+ESPECIES):
        key,name,_,_,_,_,_,_,cost=row
        idx=4+i-int(i>7)
        x,y=idx%3*3,idx//3*2
        place='CG192_MAPA:5:0' if key=='AUTOMATA' else f'CG192_GRANDES:LARGE_IMAGE:{x}:{y}:{x+2}:{y+1}'
        graphics.append(f"""[CREATURE_GRAPHICS:CG191_{key}]
    [DEFAULT:{place}:AS_IS]
    [LIST_ICON:CG191_GUARDIANES:{i}:0:AS_IS]""")
        if cost:
            items.append(tool('ANIMA_'+key,'corazón de '+name))
            icon('ANIMA_'+key,15+i)
            reaction('ANIMA_'+key,'esculpir corazón de '+name,'ANIMA','TOOL',cost)
    entities=[]
    for civ,(gear,allies) in PUEBLOS.items():
        out=[f'[SELECT_ENTITY:{civ}]']
        if civ in AJUAR:
            main,body,head,legs,shield=AJUAR[civ]
            out+=['[PERMITTED_JOB:ARMORER]','[PERMITTED_JOB:WEAPONSMITH]',
                  f'[ARMOR:ITEM_ARMOR_{body}:COMMON]',f'[HELM:ITEM_HELM_{head}:COMMON]',
                  f'[PANTS:ITEM_PANTS_{legs}:COMMON]',f'[SHIELD:ITEM_SHIELD_{shield}]',
                  f'[WEAPON:ITEM_WEAPON_{main}]']
        if civ=='MOUNTAIN':
            gear=[r[0] for r in EQUIPO]
            for r in reactions:out.append('[PERMITTED_REACTION:'+r.split(':',1)[1].split(']')[0]+']')
        for k in gear:
            out+=[f'[WEAPON:ITEM_WEAPON_CG191_{k}]',f'    [AMMO:ITEM_AMMO_CG191_GEMA_{k}]']
        for k in allies:
            out+=['[ANIMAL]',f'    [ANIMAL_TOKEN:CG191_{k}]','    [ANIMAL_ALWAYS_PRESENT]',
                '    [ANIMAL_ALWAYS_SIEGE]' if civ in AJUAR else '    [ANIMAL_NEVER_SIEGE]',
                '    [ANIMAL_NEVER_MOUNT]','    [ANIMAL_NEVER_WAGON_PULLER]','    [ANIMAL_NEVER_PACK_ANIMAL]','    [ANIMAL_NEVER_PET]']
        entities.append('\n'.join(out))
    write('objects','item_comuna_yunque','ITEM',items)
    write('objects','reaction_comuna_yunque','REACTION',reactions)
    write('objects','entity_comuna_yunque','ENTITY',entities)
    write('objects','creature_comuna_yunque','CREATURE',list(map(especie,MOVILES+ESPECIES)))
    write('graphics','graphics_comuna_yunque','GRAPHICS',graphics)
    write('graphics','tile_page_comuna_yunque','TILE_PAGE',[
        f'[TILE_PAGE:CG191_{k}]\n[FILE:images/{p}.png]\n[TILE_DIM:32:32]\n[PAGE_DIM_PIXELS:{n*32}:32]'
        for k,p,n in [('TALLA','talla',25),('GUARDIANES','guardianes',14)]])

if __name__=='__main__':build()
