"""Integridad visual de la edición 0.19.2. Comparar con el paquete previo es opcional."""
import argparse
import re
import sys
import zipfile
from pathlib import Path
from PIL import Image

root=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(root/'arte'))
from talla import layout,build
from atlas import PAGES,build as pack

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--anterior',type=Path,help='ZIP de distribución de la 0.19.1')
    args=parser.parse_args()
    mod=root/'comuna_del_granito'
    g=mod/'graphics'
    pages=layout()
    build(verify=True)
    for name,(h,names) in PAGES.items():
        pack(name,h,names,True)
    # Las fichas y los sprites de mapa tienen tamaños y posiciones diferentes.
    refs='\n'.join((g/f'graphics_comuna_{n}.txt').read_text('ascii')
                   for n in ('fronteras','yunque'))
    page_defs='\n'.join(p.read_text('ascii') for p in g.glob('tile_page_*.txt'))
    table={}
    for segment in page_defs.split('[TILE_PAGE:')[1:]:
        page=segment.partition(']')[0]
        assert page not in table,page
        file=re.search(r'\[FILE:images/([a-z_]+)\.png\]',segment)[1]
        rect=re.search(r'\[PAGE_DIM_PIXELS:(\d+):(\d+)\]',segment)
        with Image.open(g/'images'/(file+'.png')) as im:
            assert im.size==tuple(map(int,rect.groups())),page
        table[page]=file
    for name in pages:
        assert name in table.values()
    bodies={}
    for block in refs.split('[CREATURE_GRAPHICS:')[1:]:
        unit=block.partition(']')[0]
        assert unit not in bodies
        bodies[unit]=block
    assert len(bodies)==23
    for page,(folder,names,w,h,cols) in pages.items():
        if folder=='objetos':continue
        for i,k in enumerate(names):
            block=bodies[k]
            code=next(key for key,file in table.items() if file==page)
            if folder=='capas':
                assert f'[LAYER:MANTO:{code}:{i}:0]' in block
                assert '[CONDITION_ITEM_WORN:BY_CATEGORY:BODY_UPPER:ARMOR:ITEM_ARMOR_CLOAK:ITEM_ARMOR_CAPE]' in block
                assert block.index('[LAYER:MANTO:')<block.index('[LAYER:CUERPO:')
            elif folder=='fichas':
                assert f'[LIST_ICON:{code}:{i}:0:AS_IS]' in block
            elif w==96:
                x,y=i%cols*3,i//cols*2
                assert f'[DEFAULT:{code}:LARGE_IMAGE:{x}:{y}:{x+2}:{y+1}:AS_IS]' in block
            elif k.startswith('CG19_'):
                assert f'[LAYER:CUERPO:{code}:{i}:0]' in block
            else:
                assert f'[DEFAULT:{code}:{i}:0:AS_IS]' in block
            with Image.open(root/'arte'/folder/(k+'.png')) as im:
                l,t,r,b=im.getbbox()
                if folder=='mapa':
                    assert l<im.width//2<r and 0<=im.height-b<=1,k
                    assert r-l>=16 and b-t>=18
    print('OK · 23 fichas, 6 cuerpos pequeños, 17 imágenes grandes, 5 mantos y 10 atlas.')
    if args.anterior:
        with zipfile.ZipFile(args.anterior) as z:
            assert b'0.19.1' in z.read('comuna_del_granito/info.txt')
            for d in ['objects','scripts_modactive']:
                a={f:z.read(f) for f in z.namelist() if f.startswith('comuna_del_granito/'+d+'/') and not f.endswith('/')}
                b={f.relative_to(root).as_posix():f.read_bytes() for f in (mod/d).rglob('*') if f.is_file()}
                assert a.keys()==b.keys()
                for k,v in a.items():
                    assert b[k].replace(b'\r\n',b'\n')==v.replace(b'\r\n',b'\n'),k
                print('OK ·',len(a), 'archivos sin cambios en',d)
if __name__=='__main__':main()
