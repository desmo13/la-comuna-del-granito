"""Comprobaciones de los raws de la 0.19.3. Ejecutar desde la raíz con Python 3."""
from pathlib import Path
import re
import sys
import zipfile

root = Path(__file__).resolve().parents[1]
mod = root/'comuna_del_granito'
objects = mod/'objects'

def groups(path, header):
    result = {}
    for part in path.read_text('cp437').split('['+header+':')[1:]:
        key, _, content = part.partition(']')
        assert key not in result, key
        result[key] = content
    return result

recipes = {}
for path in objects.glob('reaction_*.txt'):
    rows = groups(path, 'REACTION')
    assert not recipes.keys() & rows.keys()
    recipes.update(rows)
assert len(recipes) == 23
for key, data in recipes.items():
    if 'BUILDING:COMUNA_ARSENAL:' not in data:
        continue
    reagents = re.findall(r'\[REAGENT:([^\]]+)\]', data)
    assert len({r.split(':')[0] for r in reagents}) == len(reagents)
    amount, material = re.search(r'metal:(\d+):BAR:NONE:INORGANIC:(\w+)\]', data).groups()
    assert int(amount) > 0 and int(amount) % 150 == 0
    assert ':GET_MATERIAL_FROM_REAGENT:metal:NONE]' in data
    assert '[SKILL:MECHANICS]' in data
    if key.startswith('CG191_'):
        assert reagents[0].startswith('sello:1:TOOL:ITEM_TOOL_CG191_')
        assert data.count('[PRESERVE_REAGENT]') == 1
        assert data.index('[PRESERVE_REAGENT]') < data.index('REAGENT:metal')
    if ':AMMO:' in data:
        assert int(amount) == 150 and material in {'COPPER','IRON'}
        assert int(re.search(r'PRODUCT:100:(\d+):',data)[1]) <= 18
    else:
        assert ':TRAPPARTS:NONE:NONE:NONE]' in data and '[PRODUCT:100:1:' in data
        if key.startswith('CG191_ANIMA_'):
            assert material == 'BRONZE' and int(amount) >= 600 and ':BLOCKS:' in data
        else:
            assert material == 'IRON' and int(amount) >= 300
assert len(groups(objects/'building_comuna.txt','BUILDING_WORKSHOP')) == 3
creatures = groups(objects/'creature_comuna_yunque.txt','CREATURE')
assert len(creatures) == 14
for name, data in creatures.items():
    if '[COPY_TAGS_FROM:COLOSSUS_BRONZE]' in data:
        for tag in ('ITEMCORPSE','ITEMCORPSE_QUALITY','NOSTUN','NOEXERT','GAIT'):
            assert '[CV_REMOVE_TAG:'+tag+']' in data, name
        assert '[ITEMCORPSE:BLOCKS:' in data
    for wait in re.findall(r'WAIT_PERIOD:(\d+)',data):
        assert int(wait) >= 100
permissions = groups(objects/'entity_comuna_yunque.txt','SELECT_ENTITY')
borders = groups(objects/'entity_comuna_fronteras.txt','ENTITY')
assert len(borders) == 5
for key, entity in borders.items():
    assert '[SIEGER]' in entity
    level = re.search(r'PROGRESS_TRIGGER_POP_SIEGE:([345])\]',entity)[1]
    assert '[PROGRESS_TRIGGER_POPULATION:'+level+']' in entity
    assert '[PROGRESS_TRIGGER_PROD_SIEGE:0]' in entity and '[PROGRESS_TRIGGER_TRADE_SIEGE:0]' in entity
    for token in ('PERMITTED_JOB:FURNACE_OPERATOR','STONE_PREF','OUTDOOR_WOOD'):
        assert '['+token+']' in entity
    for token in ('WEAPON:','ARMOR:','ANIMAL_ALWAYS_SIEGE','PERMITTED_JOB:ARMORER'):
        assert '['+token in permissions[key]
for key in permissions.keys()-borders.keys():
    assert '[ANIMAL_ALWAYS_SIEGE]' not in permissions[key]
if len(sys.argv)>1:
    with zipfile.ZipFile(sys.argv[1]) as z:
        graphics = {f.relative_to(root).as_posix():f.read_bytes() for f in (mod/'graphics').rglob('*') if f.is_file()}
        assert graphics == {n:z.read(n) for n in z.namelist() if n.startswith('comuna_del_granito/graphics/')}
print('OK · 23 recetas, tres talleres, 14 unidades, cinco pueblos y permisos de asedio.')
