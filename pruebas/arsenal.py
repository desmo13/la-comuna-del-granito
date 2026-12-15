"""Pruebas reproducibles del catálogo y los atlas. No requieren el juego."""
from pathlib import Path
import re
import sys
import tempfile
from PIL import Image

root=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(root/'arte'))
import yunque as y
from talla import layout

mod=y.MOD
with tempfile.TemporaryDirectory() as tmp:
    y.MOD=Path(tmp)
    for folder in ('objects','graphics'):
        (y.MOD/folder).mkdir()
    y.build()
    for f in y.MOD.rglob('*.txt'):
        assert f.read_text('cp437')==(mod/f.relative_to(y.MOD)).read_text('cp437'),f
    y.MOD=mod

def raw(name):
    return (mod/'objects'/(name+'_comuna_yunque.txt')).read_text('cp437')
items=raw('item')
creatures=raw('creature')
permissions=raw('entity')
recipes=raw('reaction')
gfx=(mod/'graphics/graphics_comuna_yunque.txt').read_text('cp437')
ids=re.findall(r'\[ITEM_(?:TOOL|WEAPON|AMMO):(\w+)\]',items)
assert len(ids)==len(set(ids))==21
assert len(y.EQUIPO)==4 and len(y.MOVILES)==6 and len(y.ESPECIES)==8
assert len(y.PUEBLOS)==9 and len(y.AJUAR)==5
for key,*_ in y.EQUIPO:
    assert f'[RANGED:CROSSBOW:CG191_{key}]' in items
    assert items.count(f'[CLASS:CG191_{key}]')==1
    for cat,part in [('WEAPON',key),('AMMO','GEMA_'+key)]:
        token=f'ITEM_{cat}_CG191_{part}'
        assert token in ids and token in gfx
        assert recipes.count(':'+token+':GET_MATERIAL_FROM_REAGENT:roca:NONE]')==1
        assert f'[PERMITTED_REACTION:CG191_{part}]' in permissions
blocks=recipes.split('[REACTION:')[1:]
assert len(blocks)==recipes.count('[PRESERVE_REAGENT]')==18
for b in blocks:
    token=b.partition(']')[0]
    assert permissions.count(f'[PERMITTED_REACTION:{token}]')==1
    assert '[BUILDING:COMUNA_ARSENAL:NONE]' in b and '[REAGENT:sello:1:TOOL:' in b
    assert all(t in ids for t in re.findall(r'ITEM_\w+',b))
    assert re.search(r'\[REAGENT:roca:[1-9]\d*:BLOCKS:',b)
for i,(k,name,desc,_,size,essence,_,_,cost) in enumerate(y.MOVILES+y.ESPECIES):
    token='CG191_'+k
    assert creatures.count('[CREATURE:'+token+']')==1
    assert desc in creatures and f'[CREATURE_GRAPHICS:{token}]' in gfx
    assert ('ITEM_TOOL_CG191_ANIMA_'+k in ids)==bool(cost)
    assert ('[CDI:TOKEN:CG191_DESTELLO_'+k+']' in creatures)==bool(essence)
    assert cost or f'[ANIMAL_TOKEN:{token}]' in permissions
for k in re.findall(r'\[ANIMAL_TOKEN:(\w+)\]',permissions):
    assert f'[CREATURE:{k}]' in creatures
for name,count in [('guardianes',14),('talla',25)]:
    with Image.open(mod/'graphics/images'/(name+'.png')) as im:
        assert im.size==(32*count,32) and im.mode=='RGBA'
        tiles=set()
        for i in range(count):
            tile=im.crop((i*32,0,i*32+32,32))
            folder,keys,*_=layout()[name]
            with Image.open(root/'arte'/folder/(keys[i]+'.png')) as source:
                assert tile.tobytes()==source.tobytes()
            tiles.add(tile.tobytes())
        assert len(tiles)==count
print('OK · Catálogo reproducible, 21 objetos, 18 recetas, 14 unidades, 9 permisos de entidad y 39 imágenes distintas.')
