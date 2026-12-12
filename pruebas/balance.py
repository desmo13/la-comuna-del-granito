"""Compara los raws de la milicia con DF 53.17 o con la instalación indicada."""
import re
import sys
from pathlib import Path

objects = Path(__file__).resolve().parents[1] / 'comuna_del_granito/objects'


def item(file, kind, name):
    text = file.read_text('cp437')
    block = text.split(f'[ITEM_{kind}:ITEM_{kind}_{name}]', 1)[1].split('[ITEM_', 1)[0]
    return dict(re.findall(r'\[(\w+):([^\]]+)\]', block))


def profile(weapon, ammo):
    assert weapon['RANGED'] == 'CROSSBOW:' + ammo['CLASS']
    kind, area, depth, _, _, _, factor = ammo['ATTACK'].split(':')
    assert kind == 'EDGE'
    return tuple(map(int, [weapon['SHOOT_FORCE'], weapon['SHOOT_MAXVEL'],
                           weapon['AIM_DIFFICULTY'], *weapon['LOADED'].split(':'),
                           weapon['INITIATE_SHOT_TIME'], weapon['SHOT_RECOVERY_TIME'],
                           ammo['SIZE'], area, depth, factor]))


source = objects / 'item_comuna.txt'
current = profile(item(source, 'WEAPON', 'COMUNA_FUSIL'), item(source, 'AMMO', 'COMUNA_CARTUCHO'))
base = (1000, 200, 2, 30, 7, 1, 0, 150, 5, 1000, 1000)
if len(sys.argv) > 1:
    vanilla = Path(sys.argv[1]) / 'data/vanilla/vanilla_items/objects'
    base = profile(item(vanilla/'item_weapon.txt', 'WEAPON', 'CROSSBOW'),
                   item(vanilla/'item_ammo.txt', 'AMMO', 'BOLTS'))

print('Ballesta y virote', base)
print('Milicia', current)
assert current[2] == base[2] and current[7] == base[7]
for i in (0, 1, 9, 10):
    assert base[i] < current[i] <= base[i]*1.25, i
assert base[8]*0.75 <= current[8] < base[8]
assert all(a > b for a,b in zip(current[3:7], base[3:7]))
assert '[PRODUCT:100:15:AMMO:ITEM_AMMO_COMUNA_CARTUCHO:' in (objects/'reaction_comuna.txt').read_text('ascii')
print('OK: perfil, tiempos, clase y lote de la milicia.')
