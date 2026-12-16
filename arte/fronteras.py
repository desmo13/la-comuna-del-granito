"""Definiciones de los pueblos de frontera y referencias a los atlas independientes."""
from pathlib import Path


MOD = Path(__file__).resolve().parents[1] / 'comuna_del_granito'
# Identificador, anatomía de referencia, nombres, descripción.
PEOPLE = [
    ('ORCO','HUMAN','orco del pedregal','orcos del pedregal','Un caminante de piel verde. Los jefes de sus clanes llevan un manto rojo y cuentan los inviernos con anillas de cobre.'),
    ('RATA','RAT_MAN','ratero de la sal','rateros de la sal','Un humanoide de hocico alargado. Conserva los pactos de su casa en tablillas de sal.'),
    ('UMBRIO','DWARF','enano de la escoria','enanos de la escoria','Un enano de tez cenicienta y barba blanca. Lleva en el cinto el sello de los hornos del sur.'),
    ('KOBOLD','KOBOLD','kobold de las postas','kobolds de las postas','Este kobold de orejas cobrizas viste los colores del consejo de correos de las colinas.'),
    ('SAURIO','LIZARD_MAN','saurio del estuario','saurios del estuario','Un hombre lagarto de cresta azul. Su gente levanta ciudades sobre los bancos de limo.'),
    ('OGRO','OGRE','ogro de la turbera','ogros de la turbera','Una mole de largos brazos y pelo apelmazado por el barro de las turberas.'),
    ('GIGANTE','GIANT','gigante de los riscos','gigantes de los riscos','Un gigante de piel azul y barba de hielo. Su voz retumba entre los riscos.'),
    ('RELOJ','COLOSSUS_BRONZE','coloso de cuerda','colosos de cuerda','Una estatua viviente de bronce. Un reloj de esmalte azul late bajo el peto.'),
    ('CIEGO','BLIND_CAVE_OGRE','devorador de pizarra','devoradores de pizarra','Un habitante ciego de las simas profundas con vetas de cristal violeta en el lomo.'),
]
# Lengua, hábitat, estación, población por asentamiento, cultura.
POLITIES = [
    ('GOBLIN','ANY_SHRUBLAND','AUTUMN',65,'POWER'),
    ('HUMAN','ANY_GRASSLAND','SUMMER',80,'COMMERCE'),
    ('DWARF','ANY_LAND','WINTER',55,'CRAFTSMANSHIP'),
    ('GOBLIN','ANY_SAVANNA','SPRING',60,'COOPERATION'),
    ('ELF','ANY_WETLAND','SUMMER',70,'NATURE'),
]

def creature(row):
    key,base,name,plural,desc=row
    tags=['NAME','DESCRIPTION','CASTE_NAME','GENERAL_BABY_NAME','GENERAL_CHILD_NAME','CHILDNAME','BABYNAME','ARENA_RESTRICTED']
    if key in ('RATA','SAURIO'):
        tags+=['BIOME','LARGE_ROAMING','FREQUENCY','POPULATION_NUMBER','CLUSTER_NUMBER','SAVAGE','UNDERGROUND_DEPTH']
    if key=='KOBOLD':
        tags+=['UTTERANCES','FLEEQUICK']
    out=['[CREATURE:CG19_'+key+']','[COPY_TAGS_FROM:'+base+']']
    out.extend('[CV_REMOVE_TAG:'+t+']' for t in tags)
    out+=['[APPLY_CURRENT_CREATURE_VARIATION]','[GO_TO_START]',f'[NAME:{name}:{plural}:{name}]',
          f'[CASTE_NAME:{name}:{plural}:{name}]',f'[DESCRIPTION:{desc}]',
          f'[GENERAL_BABY_NAME:cria de {name}:crias de {name}]',f'[GENERAL_CHILD_NAME:joven {name}:jovenes {plural}]']
    if key=='KOBOLD': out+=['[CAN_SPEAK]']
    if key in ('RELOJ','GIGANTE'):
        out+=['[CV_REMOVE_TAG:ATTACK_TRIGGER]','[APPLY_CURRENT_CREATURE_VARIATION]','[GO_TO_END]','[ATTACK_TRIGGER:5:5:5]']
    return '\n'.join(out)

def polity(row,settings):
    key=row[0]
    language,biome,season,limit,value=settings
    # Umbrales nativos de progreso. Dependen también de la dificultad del mundo.
    pop,prod,trade={'KOBOLD':(3,0,0),'RATA':(4,0,0),'ORCO':(4,0,0),
                    'SAURIO':(5,0,0),'UMBRIO':(5,0,0)}[key]
    ethics='REQUIRED' if key in ('ORCO','UMBRIO') else 'ONLY_IF_SANCTIONED'
    lines=[f'[ENTITY:CG19_{key}]',f'[CREATURE:CG19_{key}]',f'[TRANSLATION:{language}]',
           '[FRIENDLY_COLOR:6:0:1]','[DEFAULT_SITE_TYPE:CITY]','[LIKES_SITE:CITY]','[TOLERATES_SITE:CITY]',
           f'[START_BIOME:{biome}]','[BIOME_SUPPORT:ALL_MAIN:1]',f'[ACTIVE_SEASON:{season}]',
           '[MAX_STARTING_CIV_NUMBER:1]','[MAX_POP_NUMBER:1200]',f'[MAX_SITE_POP_NUMBER:{limit}]',
           '[RELIGION:PANTHEON]','[VARIABLE_POSITIONS:ALL]','[SITE_VARIABLE_POSITIONS:ALL]',
           '[STONE_PREF]','[OUTDOOR_WOOD]','[BUILDS_OUTDOOR_FORTIFICATIONS]','[SIEGER]',
           f'[PROGRESS_TRIGGER_POPULATION:{pop}]','[PROGRESS_TRIGGER_PRODUCTION:0]','[PROGRESS_TRIGGER_TRADE:0]',
           f'[PROGRESS_TRIGGER_POP_SIEGE:{pop}]',
           f'[PROGRESS_TRIGGER_PROD_SIEGE:{prod}]',f'[PROGRESS_TRIGGER_TRADE_SIEGE:{trade}]',
           f'[VALUE:{value}:35]','[ETHIC:KILL_ENTITY_MEMBER:PUNISH_EXILE]',f'[ETHIC:KILL_NEUTRAL:{ethics}]',
           '[ETHIC:KILL_ENEMY:ACCEPTABLE]','[ETHIC:THEFT:PUNISH_EXILE]','[ETHIC:ASSAULT:PUNISH_EXILE]']
    lines+=['[PERMITTED_JOB:'+j+']' for j in ('MINER','FURNACE_OPERATOR','CARPENTER','MASON','PLANTER','COOK','BREWER','WEAVER','CLOTHIER','LEATHERWORKER','BONE_CARVER','STONECRAFTER','WOODCRAFTER')]
    return '\n'.join(lines)

def build():
    def raw(folder,name,kind,content):
        path=MOD/folder/(name+'.txt')
        path.write_text(name+'\n\n[OBJECT:'+kind+']\n\n'+'\n\n'.join(content)+'\n',encoding='ascii',newline='\n')
    raw('objects','creature_comuna_fronteras','CREATURE',[creature(r) for r in PEOPLE])
    raw('objects','entity_comuna_fronteras','ENTITY',[polity(r,p) for r,p in zip(PEOPLE,POLITIES)])
    pages=[]
    for page,name,w,h in [('CG19_FRONTERAS','fronteras',288,32),('CG192_MAPA','habitantes',192,32),
                         ('CG192_MANTOS','mantos',160,32),('CG192_GRANDES','gigantes',288,384)]:
        pages.append(f'[TILE_PAGE:{page}]\n[FILE:images/{name}.png]\n[TILE_DIM:32:32]\n[PAGE_DIM_PIXELS:{w}:{h}]')
    raw('graphics','tile_page_comuna_fronteras','TILE_PAGE',pages)
    refs=[]
    for i,r in enumerate(PEOPLE):
        layers=[f'[CREATURE_GRAPHICS:CG19_{r[0]}]',f'[LIST_ICON:CG19_FRONTERAS:{i}:0:AS_IS]']
        if i<5:
            layers+=['[LAYER_SET:DEFAULT]','[LAYER_GROUP]',f'[LAYER:MANTO:CG192_MANTOS:{i}:0]',
                '[CONDITION_ITEM_WORN:BY_CATEGORY:BODY_UPPER:ARMOR:ITEM_ARMOR_CLOAK:ITEM_ARMOR_CAPE]',
                '[END_LAYER_GROUP]','[LAYER_GROUP]',f'[LAYER:CUERPO:CG192_MAPA:{i}:0]','[END_LAYER_GROUP]']
        else:
            x,y=(i-5)%3*3,(i-5)//3*2
            layers.append(f'[DEFAULT:CG192_GRANDES:LARGE_IMAGE:{x}:{y}:{x+2}:{y+1}:AS_IS]')
        refs.append('\n'.join(layers))
    raw('graphics','graphics_comuna_fronteras','GRAPHICS',refs)

if __name__=='__main__':build()
