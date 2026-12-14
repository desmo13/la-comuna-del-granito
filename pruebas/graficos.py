"""Comprueba el catálogo y las referencias del paquete con Python 3 y Pillow."""
from pathlib import Path
import re
import subprocess
import sys

from PIL import Image

root = Path(__file__).resolve().parents[1]
mod = root / "comuna_del_granito"
graphics = mod / "graphics"
subprocess.run([sys.executable, str(root / "arte/atlas.py"), "--comprobar"], check=True)
pages = {}
for entry in (graphics / "tile_page_comuna.txt").read_text("ascii").split("[TILE_PAGE:")[1:]:
    name = entry.split("]", 1)[0]
    path = graphics / re.search(r"\[FILE:([^\]]+)\]", entry)[1]
    unit = tuple(map(int, re.search(r"\[TILE_DIM:(\d+):(\d+)\]", entry).groups()))
    size = re.search(r"\[PAGE_DIM(_PIXELS)?:(\d+):(\d+)\]", entry)
    declared = tuple(int(size[i+2]) * (1 if size[1] else unit[i]) for i in range(2))
    with Image.open(path) as image:
        assert image.mode == "RGBA" and image.size == declared, name
    assert name not in pages
    pages[name] = tuple(n // dim for n, dim in zip(declared, unit))

refs = (graphics / "graphics_comuna.txt").read_text("ascii")
stages = {}
for token, page, x, y, suffix in re.findall(r"\[([A-Z_]+):([A-Z_0-9]+):(\d+):(\d+)([^\]]*)\]", refs):
    assert page in pages and int(x) < pages[page][0] and int(y) < pages[page][1], (token, page, x, y)
    if token == "TILE_GRAPHICS":
        _, kind, building, stage, dx, dy = suffix.split(":")
        key = building, int(stage), int(dx), int(dy)
        assert kind == "WORKSHOP_CUSTOM" and key not in stages and page == "COMUNA_TALLERES"
        stages[key] = int(x), int(y)
assert {k[0] for k in stages} == set(re.findall(r"\[BUILDING_WORKSHOP:(\w+)\]", (mod/"objects/building_comuna.txt").read_text("ascii")))
for index, building in enumerate(("COMUNA_IMPRENTA", "COMUNA_ARSENAL")):
    for stage in range(2):
        for dy in range(2):
            assert stages[building, stage, 0, dy] == (index*2 + stage, dy)
for stage in range(2):
    for dy in range(2):
        assert stages['COMUNA_SOCORRO',stage,0,dy] == (5+stage,dy)
assert "[TOOL_GRAPHICS:COMUNA_TALLERES:4:1:ITEM_TOOL_COMUNA_HOJA]" in refs
assert pages['COMUNA_MILICIA'] == (3,1)
for token,x in [('WEAPON_GRAPHICS_DEFAULT',0),('WEAPON_GRAPHICS_MATERIAL',0),
                ('WEAPON_GRAPHICS_ARTIFACT',0),('AMMO_GRAPHICS_STRAIGHT_DEFAULT',1),
                ('AMMO_GRAPHICS_DIAGONAL_DEFAULT',2)]:
    assert f'[{token}:COMUNA_MILICIA:{x}:0]' in refs
with Image.open(graphics/'images/milicia.png') as sheet:
    areas = [sheet.crop((x,0,x+32,32)).getchannel('A').histogram()[255] for x in (0,32,64)]
    assert areas[0] < min(areas[1:]), 'Revisar las siluetas del fusil y de los cartuchos'
with Image.open(graphics/'images/instituciones.png') as atlas:
    assert atlas.size == (864,32)
print("OK: dimensiones, arte editable, fases, coordenadas y páginas de instituciones.")

# El atlas de criaturas se utiliza tanto en DF como en el catálogo de la Comuna.
import importlib.util
spec = importlib.util.spec_from_file_location('fronteras',root/'arte/fronteras.py')
fronteras = importlib.util.module_from_spec(spec)
spec.loader.exec_module(fronteras)
objects = mod/'objects'
creatures = (objects/'creature_comuna_fronteras.txt').read_text('ascii')
entities = (objects/'entity_comuna_fronteras.txt').read_text('ascii')
refs = (graphics/'graphics_comuna_fronteras.txt').read_text('ascii')
sheet = (graphics/'tile_page_comuna_fronteras.txt').read_text('ascii')
assert '[PAGE_DIM_PIXELS:288:32]' in sheet
def codes(text,kind):
    return re.findall(r'\['+kind+r':(CG19_\w+)\]',text)
all_ids=['CG19_'+row[0] for row in fronteras.PEOPLE]
assert len(set(all_ids))==9 and codes(creatures,'CREATURE')==codes(refs,'CREATURE_GRAPHICS')==all_ids
assert codes(entities,'ENTITY')==codes(entities,'CREATURE')==all_ids[:5]
assert '[SELECT_ENTITY:' not in entities and entities.count('[MAX_STARTING_CIV_NUMBER:1]')==5
with Image.open(graphics/'images/fronteras.png') as atlas:
    assert atlas.mode=='RGBA' and atlas.size==(288,32)
    tiles=set()
    for i,row in enumerate(fronteras.PEOPLE):
        assert fronteras.creature(row) in creatures
        if i<5: assert fronteras.polity(row,fronteras.POLITIES[i]) in entities
        for kind in ('LIST_ICON','DEFAULT'):
            assert f'[{kind}:CG19_FRONTERAS:{i}:0:AS_IS]' in refs
        sprite=fronteras.sprite(row)
        tile=Image.new('RGBA',(32,32))
        tile.paste(sprite,((32-sprite.width)//2,32-sprite.height))
        assert tile.tobytes()==atlas.crop((i*32,0,i*32+32,32)).tobytes()
        tiles.add(tile.tobytes())
    assert len(tiles)==9
print('OK · Nueve criaturas, cinco pueblos, iconos, códigos aislados y atlas reproducible.')
