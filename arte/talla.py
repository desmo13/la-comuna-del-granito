"""Atlas de las unidades, sus iconos y objetos. No dibuja ni reescala sprites."""
from PIL import Image
from atlas import HERE,output

def layout():
    from fronteras import PEOPLE
    from yunque import EQUIPO,MOVILES,ESPECIES
    p=['CG19_'+r[0] for r in PEOPLE]
    g=['CG191_'+r[0] for r in MOVILES+ESPECIES]
    o=['ALBA','ECO','ANIMA']
    o.extend(r[0]+s for r in EQUIPO for s in ('','_recta','_diagonal'))
    o.extend('ANIMA_'+r[0] for r in MOVILES+ESPECIES if r[-1])
    return {'fronteras':('fichas',p,32,32,9),'guardianes':('fichas',g,32,32,14),
            'talla':('objetos',o,32,32,25),'habitantes':('mapa',p[:5]+[g[7]],32,32,6),
            'mantos':('capas',p[:5],32,32,5),
            'gigantes':('mapa',p[5:]+g[:7]+g[8:],96,64,3)}
def build(verify=False):
    for name,(folder,ids,width,height,columns) in layout().items():
        sheet=Image.new('RGBA',(width*columns,height*((len(ids)+columns-1)//columns)))
        for i,k in enumerate(ids):
            with Image.open(HERE/folder/(k+'.png')) as im:
                assert im.size==(width,height) and im.mode=='RGBA',k
                assert {k for n,k in im.getchannel('A').getcolors()}=={0,255}
                sheet.paste(im,(i%columns*width,i//columns*height))
        output(name,sheet,verify)

if __name__=='__main__':build()
