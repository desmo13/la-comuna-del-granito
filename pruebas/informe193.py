"""Genera tablas de la Arena a partir de los registros reales conservados."""
from pathlib import Path
from statistics import median
import csv

base = Path(__file__).parent / 'evidencia193'
org = {'CG191_OGRO', 'CG191_BESTIA', 'CG191_ESCARABAJO'}
def read(name, n):
    with (base / ('arena-' + name + '.csv')).open(encoding='utf8') as f:
        rows = list(csv.DictReader(f, delimiter=';'))
    assert len(rows) == len({(r['serie'], r['grupo'], r['proteccion']) for r in rows}) == n
    assert {r['serie'] for r in rows} == set('1234')
    assert all(r['resultado'] in ('A','B','-') and 0 < int(r['ticks']) <= 1800 for r in rows)
    return rows

def select(rows, group, armor=None):
    return [r for r in rows if r['grupo']==group and (armor is None or r['proteccion']==armor)]

def results(rows):
    assert len(rows) == 4
    return '/'.join(str(sum(r['resultado']==k for r in rows)) for k in ('A','B','-'))

def middle(rows, k):
    return str(median(int(r[k]) for r in rows)).removesuffix('.0').replace('.',',')

old, pilot, new, far = [read(k,n) for k,n in [('192',120),('piloto',120),('193',120),('193-larga',64)]]
assert all(sum(r['proteccion']=='STEEL' and r['grupo'] not in org and r['resultado']=='A'
               for r in rows)==n for rows,n in [(old,44),(pilot,4),(new,35)])
print('## Duelos de la Arena\n')
print('Cada celda de resultados indica victorias de A / victorias de B / límite sin muerte. Cada grupo incluye cuatro duelos por condición. B es un enano con hacha de hierro. En las filas de unidades especiales lleva cota y casco de acero. Los tiempos y los máximos de heridas visibles son medianas de la serie final, incluidos los duelos que alcanzan 1800 ticks.\n')
print('| Unidad A | 0.19.2 | Piloto | 0.19.3 | Ticks | Heridas A · B |')
print('|---|---|---|---|---|---|')
for g in sorted({r['grupo'] for r in new if r['proteccion']=='STEEL'}):
    rows = select(new,g)
    stats = [results(select(group,g)) for group in (old,pilot,new)]
    print('|',g.removeprefix('CG191_'),'|',' | '.join(stats),'|',middle(rows,'ticks'),'|',
          middle(rows,'max_heridas_a'),'·',middle(rows,'max_heridas_b'),'|')

print('\nLas filas siguientes corresponden a enanos. Se indica la protección de B. El gasto representa unidades que faltan de la pila inicial de 20. Se mide al final del duelo a cinco casillas y puede incluir pérdidas al morir. Las acciones de ataque registradas por el motor no cubren todos los disparos.\n')
print('| Perfil A | Protección B | 0.19.2 a 5 | 0.19.3 a 5 | 0.19.3 a 9 | Ticks a 5 | Gasto a 5 |')
print('|---|---|---|---|---|---|---|')
for g in sorted({r['grupo'] for r in far}):
    for armor in ('','IRON'):
        rows = select(new,g,armor)
        print('|',g,'|','Hierro' if armor else 'Sin protección','|',
              ' | '.join(results(select(group,g,armor)) for group in (old,new,far)),'|',
              middle(rows,'ticks'),'|',middle(rows,'gasto') if rows[0]['gasto'] else '—','|')
