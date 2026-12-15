"""Importación óptica de las láminas de autor. Solo reduce, recorta y separa sprites.
La reconstrucción normal de los atlas no ejecuta este importador ni toca los originales.
"""
from pathlib import Path
from PIL import Image, ImageFilter, ImageEnhance, ImageChops
from atlas import PAGES

BASE=Path(__file__).resolve().parent
SOURCES=BASE/'originales'
# Límites en píxeles de los originales. Las filas de la imprenta son independientes.
GRID={
    'frontera':([0,394,818,1254],[0,408,807,1254]),
    'bestias':([0,444,890,1336,1774],[0,434,887]),
    'forja':([0,499,1040,1536],[0,483,1024]),
    'talleres':([0,512,1024,1536],[0,509,1024]),
    'reliquias':([0,316,626,944,1254],[0,306,622,942,1254]),
    'casas':([0,309,630,941,1254],[0,313,623,941,1254]),
    'ajuar':([0,363,714,1086,1448],[0,367,720,1086]),
    'corazones':([0,391,789,1198,1600,1983],[0,380,793]),
}
# Tamaño óptico del sujeto en el mapa, no el tamaño de su casilla.
SIZES=[(29,30),(29,27),(26,27),(24,22),(27,29),(43,46),(45,60),(50,56),(48,42),
       (50,45),(55,45),(44,41),(68,57),(57,43),(57,46),
       (53,57),(29,30),(65,56),(51,46),(45,48),(54,39),(48,54),(44,34)]
def cells(name):
    with Image.open(SOURCES/(name+'.png')) as im:
        xs,ys=GRID[name]
        assert im.size==(xs[-1],ys[-1]) and im.mode=='RGBA'
        for j,(top,bottom) in enumerate(zip(ys,ys[1:])):
            xx=[0,501,1018,1536] if name=='forja' and j else xs
            for l,r in zip(xx,xx[1:]):
                if name=='bestias':
                    rect=[(18,3,443,434),(489,4,819,433),(866,5,1330,420),(1342,7,1774,431),
                          (1,434,427,887),(442,520,890,838),(917,439,1290,887),(1304,516,1774,865)][j*4+xx.index(l)]
                    part=im.crop(rect)
                else:
                    part=im.crop((l,top,r,bottom))
                part.putalpha(part.getchannel('A').point(lambda i:255 if i>=137 else 0))
                yield part.crop(part.getbbox())

def export(src,size,canvas=(32,32),floor=False,turn=0,stretch=False):
    if turn:src=src.rotate(turn,expand=True,resample=Image.Resampling.BICUBIC)
    if not stretch:
        ratio=min(size[0]/src.width,size[1]/src.height)
        size=tuple(round(k*ratio) for k in src.size)
    assert all(0<a<b for a,b in zip(size,src.size))
    tile=src.resize(size,Image.Resampling.LANCZOS)
    rgb=tile.convert('RGB')
    # Acentuar separaciones perdidas al pasar a la cuadrícula del juego.
    rgb=ImageEnhance.Brightness(rgb).enhance(1.12)
    rgb=ImageEnhance.Color(rgb).enhance(1.11)
    rgb=rgb.filter(ImageFilter.UnsharpMask(radius=1.05,percent=83,threshold=3))
    mask=tile.getchannel('A').point(lambda p:255 if p>=108 else 0)
    out=Image.new('RGBA',canvas)
    x=(out.width-size[0])//2
    y=(out.height-size[1]-1 if floor else (out.height-size[1])//2)
    rgb=rgb.quantize(42 if max(size)>32 else 32,method=Image.Quantize.MAXCOVERAGE,dither=Image.Dither.NONE).convert('RGB')
    out.paste(rgb,(x,y),mask)
    # Borde de tinta fino solo sobre la máscara real del original.
    alpha=out.getchannel('A')
    ink=Image.new('RGBA',canvas,(29,22,32,255))
    outline=Image.new('L',canvas)
    for dx,dy in ((0,1),(0,-1),(-1,0),(1,0)):
        tmp=Image.new('L',canvas)
        tmp.paste(alpha,(dx,dy))
        outline=ImageChops.lighter(outline,tmp)
    ink.putalpha(outline)
    ink.alpha_composite(out)
    clean=Image.new('RGBA',canvas)
    clean.paste(ink,(0,0),ink)
    return clean

def split(dest):
    for name in ['edificios','fichas','mapa','objetos','capas']:
        (dest/name).mkdir(parents=True,exist_ok=True)
    from fronteras import PEOPLE
    from yunque import MOVILES,ESPECIES
    keys=['CG19_'+r[0] for r in PEOPLE]+['CG191_'+r[0] for r in MOVILES+ESPECIES]
    subjects=list(cells('frontera'))+list(cells('forja'))+list(cells('bestias'))
    for i,(name,src) in enumerate(zip(keys,subjects,strict=True)):
        big=max(SIZES[i])>32
        icon=export(src,(29,29))
        icon.save(dest/'fichas'/(name+'.png'))
        export(src,SIZES[i],(96,64) if big else (32,32),True).save(dest/'mapa'/(name+'.png'))
    goods=list(cells('reliquias'))
    for j,key in enumerate(('ALBA','ECO','ANIMA')):
        export(goods[12+j],(23,25)).save(dest/'objetos'/(key+'.png'))
    from yunque import EQUIPO
    for j,row in enumerate(EQUIPO):
        key=row[0]
        export(goods[j],[(19,18),(26,23),(29,26),(28,26)][j]).save(dest/'objetos'/(key+'.png'))
        for angle,label in [(0,'_recta'),(-45,'_diagonal')]:
            export(goods[4+j],(13,17),turn=angle).save(dest/'objetos'/(key+label+'.png'))
    for row,src in zip((MOVILES+ESPECIES)[:10],cells('corazones'),strict=True):
        export(src,(22,22)).save(dest/'objetos'/('ANIMA_'+row[0]+'.png'))
    def building(key,tile):tile.save(dest/'edificios'/(key+'.png'))
    for j,(key,src) in enumerate(zip(('imprenta','arsenal','socorro','obra_imprenta','obra_arsenal','obra_socorro'),cells('talleres'),strict=True)):
        building(key,export(src,(30,[55,58,53,43,48,42][j]),(32,64),True,stretch=True))
    building('hoja',export(goods[10],(22,20)))
    building('fusil',export(goods[8],(27,22)))
    building('cartuchos',export(goods[9],(10,18)))
    building('cartuchos_diagonal',export(goods[9],(15,15),turn=-45))
    badges=list(cells('casas'))+list(cells('ajuar'))
    for key,src in zip(PAGES['instituciones'][1],badges[:27],strict=True):
        building(key,export(src,(29,29)))
    for key,(width,height,x,y) in zip(keys[:5],[(20,23,11,7),(17,18,10,11),(20,19,10,11),(15,15,12,15),(16,20,10,9)]):
        cloth=export(badges[24],(width,height),(width+2,height+2),stretch=True)
        layer=Image.new('RGBA',(32,32))
        layer.paste(cloth,(x-1,y-1))
        layer.save(dest/'capas'/(key+'.png'))

if __name__=='__main__':
    import sys
    split(Path(sys.argv[1]) if len(sys.argv)>1 else BASE)
