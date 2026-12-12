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
    assert atlas.size == (256,32)
print("OK: dimensiones, arte editable, fases, coordenadas y páginas de instituciones.")
