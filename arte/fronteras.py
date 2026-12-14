"""Genera los pueblos de la frontera y su atlas original de 32 px."""
from pathlib import Path
from PIL import Image, ImageDraw

MOD = Path(__file__).resolve().parents[1] / 'comuna_del_granito'
# Identificador, anatomía de referencia, nombres, descripción e indumentaria.
PEOPLE = [
    ('ORCO','HUMAN','orco del pedregal','orcos del pedregal','Un caminante de piel verde. Los jefes de sus clanes llevan un manto rojo y cuentan los inviernos con anillas de cobre.','#849354','#963e35'),
    ('RATA','RAT_MAN','ratero de la sal','rateros de la sal','Un humanoide de hocico alargado. Conserva los pactos de su casa en tablillas de sal.','#b68771','#497c86'),
    ('UMBRIO','DWARF','enano de la escoria','enanos de la escoria','Un enano de tez cenicienta y barba blanca. Lleva en el cinto el sello de los hornos del sur.','#716476','#724477'),
    ('KOBOLD','KOBOLD','kobold de las postas','kobolds de las postas','Este kobold de orejas cobrizas viste los colores del consejo de correos de las colinas.','#c47842','#42725f'),
    ('SAURIO','LIZARD_MAN','saurio del estuario','saurios del estuario','Un hombre lagarto de cresta azul. Su gente levanta ciudades sobre los bancos de limo.','#4c9679','#38548b'),
    ('OGRO','OGRE','ogro de la turbera','ogros de la turbera','Una mole de largos brazos y pelo apelmazado por el barro de las turberas.','#90835b','#753d38'),
    ('GIGANTE','GIANT','gigante de los riscos','gigantes de los riscos','Un gigante de piel azul y barba de hielo. Su voz retumba entre los riscos.','#6385a7','#365669'),
    ('RELOJ','COLOSSUS_BRONZE','coloso de cuerda','colosos de cuerda','Una estatua viviente de bronce. Un reloj de esmalte azul late bajo el peto.','#d2974d','#336274'),
    ('CIEGO','BLIND_CAVE_OGRE','devorador de pizarra','devoradores de pizarra','Un habitante ciego de las simas profundas con vetas de cristal violeta en el lomo.','#9e759c','#423d60'),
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
    key,base,name,plural,desc,*_=row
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
    pop,prod,trade={'KOBOLD':(3,1,1),'RATA':(3,1,2),'ORCO':(4,1,1),
                    'SAURIO':(4,2,1),'UMBRIO':(5,2,2)}[key]
    ethics='REQUIRED' if key in ('ORCO','UMBRIO') else 'ONLY_IF_SANCTIONED'
    lines=[f'[ENTITY:CG19_{key}]',f'[CREATURE:CG19_{key}]',f'[TRANSLATION:{language}]',
           '[FRIENDLY_COLOR:6:0:1]','[DEFAULT_SITE_TYPE:CITY]','[LIKES_SITE:CITY]','[TOLERATES_SITE:CITY]',
           f'[START_BIOME:{biome}]','[BIOME_SUPPORT:ALL_MAIN:1]',f'[ACTIVE_SEASON:{season}]',
           '[MAX_STARTING_CIV_NUMBER:1]','[MAX_POP_NUMBER:1200]',f'[MAX_SITE_POP_NUMBER:{limit}]',
           '[RELIGION:PANTHEON]','[VARIABLE_POSITIONS:ALL]','[SITE_VARIABLE_POSITIONS:ALL]',
           '[BUILDS_OUTDOOR_FORTIFICATIONS]','[SIEGER]',f'[PROGRESS_TRIGGER_POP_SIEGE:{pop}]',
           f'[PROGRESS_TRIGGER_PROD_SIEGE:{prod}]',f'[PROGRESS_TRIGGER_TRADE_SIEGE:{trade}]',
           f'[VALUE:{value}:35]','[ETHIC:KILL_ENTITY_MEMBER:PUNISH_EXILE]',f'[ETHIC:KILL_NEUTRAL:{ethics}]',
           '[ETHIC:KILL_ENEMY:ACCEPTABLE]','[ETHIC:THEFT:PUNISH_EXILE]','[ETHIC:ASSAULT:PUNISH_EXILE]']
    lines+=['[PERMITTED_JOB:'+j+']' for j in ('MINER','CARPENTER','MASON','PLANTER','COOK','BREWER','WEAVER','CLOTHIER','LEATHERWORKER','BONE_CARVER','STONECRAFTER','WOODCRAFTER')]
    return '\n'.join(lines)

def sprite(row):
    key,_,_,_,_,skin,coat=row
    dark,shine,brass,cream='#1e1b28','#ffe2a1','#c78f49','#efe3c0'
    im=Image.new('RGBA',(32,32))
    d=ImageDraw.Draw(im)
    def box(x,y,r,b,fill,edge=dark):d.rectangle((x,y,r,b),fill,edge)
    def poly(points,fill,edge=dark):d.polygon(points,fill,edge)
    def dot(x,y,c):d.point((x,y),c)
    if key in ('RATA','KOBOLD','SAURIO'):
        d.line([(19,24),(26,26),(30,22),(29,18)],dark,4)
        d.line([(19,24),(26,26),(30,22),(29,18)],skin,2)
    wide=key in ('GIGANTE','RELOJ','OGRO','CIEGO')
    a=1 if wide else 4
    for x in (8,18):
        box(x,23,x+5,29,'#533732')
        box(x-1,27,x+6,30,'#624637')
        d.line([(x,28),(x+3,28)],brass)
    box(a,14,31-a,22,coat)
    for x in (a,26-a):
        box(x,18,x+5,25,skin)
        box(x,18,x+5,20,brass)
    box(7,14,24,25,coat)
    box(8,21,23,23,'#4d3832')
    box(14,21,17,23,shine,brass)
    if key=='RATA':
        for x in (4,20):d.ellipse((x,2,x+7,10),'#ce9381',dark)
    if key in ('KOBOLD','ORCO'):
        for side in (-1,1):
            poly([(16+7*side,8),(16+15*side,4),(16+11*side,13),(16+6*side,14)],skin)
    if key in ('CIEGO','SAURIO','GIGANTE'):
        for x in (8,13,18):poly([(x,8),(x+4,0),(x+7,8)],'#99d8d1' if key!='CIEGO' else '#df9dee')
    box(7,5,24,15,skin)
    d.line([(9,6),(20,6)],shine)
    box(9,12,22,17,skin)
    if key!='CIEGO':
        for x in (10,18):
            box(x,10,x+3,12,shine)
            dot(x+1,11,cream)
    if key=='RATA':
        poly([(10,13),(21,13),(16,19)],cream)
        box(14,15,17,16,dark)
        for x in (5,20): d.line([(x,16),(x+6,15)],cream)
    elif key in ('UMBRIO','GIGANTE'):
        poly([(7,12),(15,15),(24,12),(21,19),(16,23),(10,19)],'#c0cad2')
        for x in (11,15,19):d.line([(x,15),(x+1,18)],cream)
        box(6,4,25,8,coat)
        box(13,3,18,8,brass)
    elif key=='RELOJ':
        box(5,3,26,8,brass)
        for x in range(8,26,4):dot(x,5,shine)
        d.ellipse((11,14,20,23),coat,shine)
        d.line([(15,15),(15,19),(18,19)],cream)
    elif key in ('ORCO','OGRO','CIEGO'):
        box(10,14,21,16,'#753539')
        for x in (10,19):poly([(x,16),(x+1,12),(x+2,16)],cream,None)
        if key=='CIEGO':d.line([(8,9),(22,9)],'#55265b',2)
    else:
        box(10,13,25,16,skin)
        dot(23,14,dark)
    if key=='KOBOLD':im=im.resize((24,24),Image.Resampling.NEAREST)
    return im

def build():
    def raw(folder,name,kind,content):
        path=MOD/folder/(name+'.txt')
        path.write_text(name+'\n\n[OBJECT:'+kind+']\n\n'+'\n\n'.join(content)+'\n',encoding='ascii',newline='\n')
    raw('objects','creature_comuna_fronteras','CREATURE',[creature(r) for r in PEOPLE])
    raw('objects','entity_comuna_fronteras','ENTITY',[polity(r,p) for r,p in zip(PEOPLE,POLITIES)])
    raw('graphics','tile_page_comuna_fronteras','TILE_PAGE',['[TILE_PAGE:CG19_FRONTERAS]\n[FILE:images/fronteras.png]\n[TILE_DIM:32:32]\n[PAGE_DIM_PIXELS:288:32]'])
    refs=[]
    atlas=Image.new('RGBA',(32*len(PEOPLE),32))
    for i,r in enumerate(PEOPLE):
        im=sprite(r)
        atlas.paste(im,(32*i+(32-im.width)//2,32-im.height))
        refs.append(f'[CREATURE_GRAPHICS:CG19_{r[0]}]\n[DEFAULT:CG19_FRONTERAS:{i}:0:AS_IS]\n[LIST_ICON:CG19_FRONTERAS:{i}:0:AS_IS]')
    raw('graphics','graphics_comuna_fronteras','GRAPHICS',refs)
    atlas.save(MOD/'graphics/images/fronteras.png')

if __name__=='__main__':build()
