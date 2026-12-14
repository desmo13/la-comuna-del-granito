"""Genera los iconos políticos, científicos y textiles originales a resolución nativa."""
from pathlib import Path
from PIL import Image, ImageDraw

dest = Path(__file__).parent / 'edificios'
dark, iron, grey, steel, shine = '#182029','#353941','#596169','#95a5a4','#cbe0ce'
brown, wood, oak, gold, light = '#514135','#976942','#bd8954','#d6a960','#f0ce84'
maroon, ruby, red, coral, paper = '#602c35','#92363d','#ba4344','#df6550','#fff0ce'
blue, teal, cyan = '#284551','#57828a','#8db3b5'


def canvas():
    global im, draw
    im = Image.new('RGBA',(32,32))
    draw = ImageDraw.Draw(im)


def rect(x,y,r,b,color,edge=None):
    draw.rectangle((x,y,r,b),color,edge)


def stroke(coords,color,size=1):
    draw.line(coords,color,size)


def poly(coords,color,edge=None):
    draw.polygon(coords,color,edge)


def save(name):
    im.save(dest / (name+'.png'))


# Constitución: códice encuadernado en rojo con sello de lacre y pluma.
canvas()
poly([(1,10),(12,10),(16,12),(21,10),(30,10),(30,26),(19,27),(17,29),(14,29),(12,27),(1,26)],maroon,dark)
for x in [2,17]:
    rect(x,12,x+12,25,ruby)
    stroke([(x,25),(x+11,25)],red)
for side in range(2):
    def page(points,color,edge=None):
        poly([(31-x if side else x,y) for x,y in points],color,edge)
    page([(2,9),(10,9),(15,11),(15,26),(10,24),(2,24)],oak,dark)
    page([(3,8),(10,8),(15,10),(15,24),(11,22),(3,22)],light)
    page([(4,7),(10,7),(14,9),(14,22),(10,20),(4,20)],paper)
    for y in (10,13,15,17):
        stroke([(19 if side else 6,y),(24 if side else 11,y)],ruby if y==10 else wood)
rect(15,11,16,25,brown)
poly([(8,22),(12,22),(13,29),(10,27),(7,29)],red,maroon)
draw.ellipse((6,18,13,25),red,maroon)
rect(8,20,11,22,gold)
stroke([(17,20),(28,2)],dark,3)
poly([(20,15),(21,9),(25,4),(30,2),(29,8),(26,9),(27,10),(22,15)],teal,dark)
stroke([(21,12),(25,6),(28,4)],shine,2)
stroke([(17,20),(26,8)],gold)
save('leyes')

# Bienestar: casa de piedra, tejado rojo, dintel de latón y corazón.
canvas()
rect(4,13,27,27,iron,dark)
for row in range(4):
    for x in range(5,27,5):
        rect(x,14+row*3,min(26,x+3),15+row*3,grey if row%2 else steel)
rect(22,4,26,12,grey,dark)
rect(21,3,27,5,steel,dark)
poly([(1,13),(15,2),(17,2),(30,13),(30,16),(16,8),(1,16)],maroon,dark)
for dx in range(13):
    y=4+dx*3//4
    for x in (15-dx,16+dx):
        rect(x,y,x,y+3,ruby)
        rect(x,y,x,y,coral)
        rect(x,y+3,x,y+3,gold)
rect(8,13,23,26,brown,dark)
rect(9,12,22,25,maroon)
poly([(10,15),(12,13),(14,13),(16,15),(18,13),(20,13),(22,15),(22,18),(16,24),(10,18)],red)
stroke([(11,16),(13,14),(14,14)],coral)
rect(15,15,17,20,paper)
rect(13,17,19,18,paper)
for x in (4,24):
    rect(x,14,x+3,26,wood,brown)
    rect(x,13,x+3,15,gold)
    rect(x+1,16,x+1,24,oak)
rect(3,26,28,29,grey,dark)
rect(5,26,26,26,steel)
rect(11,26,20,28,wood)
stroke([(11,26),(20,26)],light)
save('bienestar')

# Textil: carrete de hilo azul, aguja y cabo rojo.
canvas()
rect(10,3,17,28,oak,dark)
rect(6,7,21,25,brown,dark)
for y in (5,23):
    rect(3,y,23,y+4,wood,dark)
    rect(4,y+1,22,y+1,gold)
    rect(6,y+1,13,y+1,light)
    rect(6,y+3,19,y+3,brown)
rect(5,9,21,22,blue,dark)
for y in range(10,22,2):
    stroke([(6,y+1),(19,y-1)],teal,2)
    stroke([(8,y),(14,y-1)],cyan)
    stroke([(9,y),(10,y)],shine)
stroke([(6,11),(19,18),(6,21)],gold)
stroke([(17,26),(28,4)],dark,3)
stroke([(17,26),(28,4)],shine)
draw.ellipse((24,2,30,10),steel,dark)
stroke([(26,8),(28,4)],blue,2)
stroke([(20,14),(23,11),(24,7),(27,6),(30,9),(29,16),(26,18),(27,23),(24,26)],red,2)
stroke([(21,13),(24,9),(24,7),(26,6)],coral)
save('textil')

# Observatorio de la Academia. Cúpula de cobre y telescopio sobre el pórtico.
canvas()
draw.ellipse((5,5,26,25),blue,dark)
draw.arc((7,6,24,24),182,330,cyan,2)
draw.arc((11,5,21,24),175,350,teal,2)
stroke([(16,16),(27,4)],dark,6)
stroke([(16,16),(27,4)],gold,4)
stroke([(15,15),(26,4)],light)
stroke([(23,2),(29,8)],dark,3)
stroke([(23,2),(29,8)],cyan)
rect(3,14,28,18,iron,dark)
rect(4,15,27,15,light)
rect(5,18,26,27,brown,dark)
for x in (6,10,19,23):
    rect(x,18,x+2,26,grey)
    rect(x,18,x,25,shine)
rect(13,17,18,25,ruby)
stroke([(13,17),(17,17),(17,22)],red)
poly([(15,18),(17,20),(15,22),(14,20)],light)
rect(3,26,28,28,grey,dark)
rect(1,28,30,30,iron,dark)
stroke([(3,29),(25,29)],steel)
for x,y in [(4,5),(12,2)]:
    stroke([(x-1,y),(x+1,y)],light)
    stroke([(x,y-1),(x,y+1)],paper)
save('academia')


def badge():
    canvas()
    poly([(3,8),(16,1),(29,8),(29,22),(16,30),(3,22)],dark,dark)
    poly([(4,9),(16,2),(28,9),(28,21),(16,29),(4,21)],blue,gold)
    poly([(6,20),(16,25),(26,20),(16,28)],maroon)
    stroke([(7,21),(16,26),(25,21)],red)


badge()
for x,y in [(8,19),(17,19),(12,13)]:
    poly([(x-2,y),(x,y-5),(x+6,y-5),(x+8,y),(x+6,y+2),(x,y+2)],iron,dark)
    poly([(x,y-4),(x+5,y-4),(x+7,y-1),(x-1,y-1)],steel)
    stroke([(x,y-4),(x+5,y-4)],paper)
    stroke([(x,y),(x+6,y)],coral)
save('rama_metal')

badge()
for i in range(3):
    x=11+4*i
    stroke([(x,21),(x+1,9)],gold,2)
    for y in range(11-i,19,3):
        stroke([(x,y),(x-3,y-3)],light,2)
        stroke([(x+1,y),(x+3,y-3)],gold,2)
stroke([(10,18),(22,18)],red,3)
stroke([(11,17),(20,17)],coral)
save('rama_campo')

badge()
rect(8,11,24,21,paper,dark)
rect(11,10,21,11,steel,dark)
rect(14,7,18,9,light,dark)
rect(14,12,17,19,red)
rect(12,14,19,17,red)
stroke([(15,12),(15,18)],coral)
save('rama_sanidad')

badge()
for x,y in [(8,17),(17,17),(12,12),(17,7)]:
    rect(x,y,x+7,y+4,grey,dark)
    stroke([(x+1,y+3),(x+1,y+1),(x+6,y+1)],shine)
stroke([(8,9),(21,22)],dark,4)
stroke([(8,9),(21,22)],oak,2)
stroke([(6,12),(13,5)],dark,5)
stroke([(6,12),(13,5)],steel,3)
stroke([(5,11),(12,4)],shine)
save('rama_vivienda')

badge()
poly([(6,11),(12,10),(16,12),(21,10),(26,11),(26,21),(16,23),(6,21)],ruby,dark)
for x in [7,17]:
    rect(x,11,x+7,19,paper)
    for y in [13,15,17]:
        stroke([(x+1,y),(x+5,y)],oak)
stroke([(15,13),(15,19)],gold)
stroke([(16,6),(16,9)],light)
stroke([(14,7),(18,7)],paper)
save('rama_ciencia')

badge()
rect(7,8,24,22,brown,dark)
for y,n in [(11,2),(15,3),(19,1)]:
    stroke([(8,y),(23,y)],steel)
    for i in range(4):
        x=9+3*i+(3 if i>=n else 0)
        rect(x,y-1,x+1,y+1,light if i<n else coral)
save('rama_gestion')

# Pliego doblado, cabecera a dos tintas y columnas.
canvas()
rect(5,6,29,28,oak,dark)
rect(3,3,26,26,paper,dark)
rect(5,5,24,9,ruby)
for x in [7,10,14,18,21]:
    rect(x,6,x+1,8,light)
rect(5,11,14,17,blue)
poly([(5,16),(9,12),(11,15),(13,14),(14,17),(5,17)],teal)
for x,h in [(5,19),(16,11)]:
    for y in range(h,25,2):
        stroke([(x,y),(x+8-(y%3),y)],brown)
poly([(21,26),(26,21),(26,26)],gold,wood)
save('prensa')

# Estrado con tres delegados y estandartes de los talleres.
canvas()
for x,c in [(4,ruby),(13,red),(22,ruby)]:
    rect(x,2,x+6,15,c,dark)
    rect(x+2,4,x+4,6,gold)
for x,y,c in [(8,12,teal),(24,12,teal),(16,9,coral)]:
    rect(x-4,y+4,x+4,22,c,dark)
    rect(x-3,y,x+3,y+6,wood,dark)
    rect(x-2,y+1,x+2,y+3,light)
    rect(x-1,y+4,x+1,y+6,brown)
rect(2,20,29,26,brown,dark)
rect(3,21,28,22,oak)
rect(10,18,21,29,ruby,dark)
rect(11,19,20,20,gold)
poly([(16,21),(17,23),(19,23),(17,25),(18,27),(16,26),(13,27),(14,25),(12,23),(15,23)],light)
save('congreso')

# Asuntos exteriores. Globo de cobre entre dos banderas sobre pie de granito.
canvas()
for x,c in [(2,ruby),(24,teal)]:
    rect(x,3,x+1,26,gold,dark)
    rect(x+1,4,x+5,16,c,dark)
    rect(x+2,5,x+4,6,light)
rect(6,25,25,28,grey,dark)
rect(12,21,19,25,oak,dark)
draw.ellipse((4,2,27,24),brown,dark)
draw.ellipse((5,3,26,23),blue,gold)
draw.ellipse((10,4,21,22),None,cyan)
stroke([(7,9),(24,9)],teal)
stroke([(6,15),(25,15)],teal)
poly([(8,7),(14,6),(15,9),(12,11),(14,14),(10,13),(8,11)],light)
poly([(18,12),(21,10),(24,12),(22,18),(18,20),(19,16),(16,14)],gold)
stroke([(5,20),(26,6)],maroon,3)
stroke([(5,19),(26,5)],red)
save('exterior')

# Balanza del depósito.
canvas()
rect(5,25,26,29,wood,dark)
rect(8,24,23,26,gold,dark)
rect(14,3,17,25,oak,dark)
for x in [6,25]:
    stroke([(x-5,17),(x,7),(x+5,17)],gold)
    poly([(x-6,17),(x+6,17),(x+3,21),(x-3,21)],teal,dark)
    stroke([(x-5,18),(x+4,18)],shine)
rect(4,6,27,8,light,brown)
poly([(16,1),(20,6),(16,11),(11,6)],red,maroon)
rect(15,5,16,7,paper)
save('comercio')

# Acogida. Portal de sillería con lámpara y un camino encendido.
canvas()
rect(3,10,28,27,iron,dark)
for y in (11,16,21):
    for x in (4,21):
        rect(x,y,x+6,y+4,grey,dark)
        stroke([(x+1,y+1),(x+4,y+1)],steel)
rect(11,10,20,26,brown)
rect(13,13,18,24,oak)
poly([(1,12),(15,1),(30,12),(28,15),(15,6),(3,15)],red,dark)
rect(13,5,18,10,light,maroon)
poly([(12,23),(19,23),(25,30),(6,30)],gold,dark)
stroke([(12,26),(19,26)],light)
save('acogida')

# Libro de actas, engranaje y sello de la comuna.
badge()
rect(6,7,24,22,maroon,dark)
rect(7,8,23,20,ruby)
rect(9,8,10,20,light)
rect(13,10,21,11,gold)
rect(13,13,19,14,oak)
draw.ellipse((15,15,23,23),gold,brown)
rect(18,18,20,20,ruby)
save('actas')

# Almacén de provisiones.
canvas()
for x,y,c in [(4,14,wood),(15,14,brown),(9,3,oak)]:
    rect(x,y,x+12,y+13,c,dark)
    rect(x+2,y+2,x+10,y+11,None,gold)
    stroke([(x+2,y+11),(x+10,y+2)],light)
    rect(x+4,y+4,x+8,y+8,ruby,maroon)
save('reservas')

# Control Obrero. Libro de cuentas, columna de lacre y lupa de latón.
canvas()
rect(2,4,22,28,brown,dark)
rect(3,3,21,26,ruby,dark)
rect(5,4,20,24,paper)
rect(6,5,7,23,red)
rect(9,2,16,5,gold,dark)
for y in (8,12,16,20):
    stroke([(9,y),(18,y)],wood)
    stroke([(9,y+1),(13,y+1)],light)
stroke([(21,19),(29,28)],dark,6)
stroke([(21,19),(29,28)],ruby,4)
stroke([(23,20),(29,27)],coral)
draw.ellipse((10,5,27,22),brown,dark)
draw.ellipse((11,6,26,21),gold)
draw.ellipse((13,8,24,19),blue,dark)
draw.arc((11,6,26,21),180,290,paper)
stroke([(15,13),(18,16),(23,11)],cyan,2)
stroke([(16,13),(18,15),(22,11)],paper)
save('control')

# Defensa civil. Baluarte de granito y estandarte del Comisariado.
badge()
rect(14,3,15,16,light,dark)
poly([(16,3),(25,4),(22,7),(25,10),(16,9)],red,maroon)
rect(17,4,19,6,light)
rect(7,14,24,21,grey,dark)
for x in (7,18):
    rect(x,10,x+6,21,steel,dark)
    rect(x+2,10,x+4,11,blue)
    rect(x+3,14,x+4,17,iron)
    stroke([(x+1,19),(x+5,19)],grey)
rect(14,17,17,21,maroon,dark)
stroke([(7,22),(24,22)],light)
save('defensa')

# Capote de paño, cuello vuelto, cinturón y doble botonadura.
canvas()
poly([(11,3),(20,3),(27,7),(30,21),(25,23),(23,16),(25,28),(6,28),(8,16),(6,23),(1,21),(4,7)],ruby,dark)
poly([(9,7),(15,12),(15,26),(8,26)],red)
poly([(11,3),(21,3),(16,12)],iron,dark)
for x in (10,20):
    stroke([(x,4),(16,12)],light,2)
    rect(x+1,16,x+2,25,maroon)
for y in (12,15,21,24):
    for x in (13,18): rect(x,y,x+1,y+1,light)
rect(8,17,23,19,brown,dark)
rect(14,17,17,19,wood,light)
save('capote')

# Cuero remachado sobre un forro de paño.
canvas()
poly([(7,3),(12,3),(14,7),(18,7),(20,3),(25,3),(24,11),(27,15),(24,27),(16,30),(7,27),(5,15),(8,11)],wood,dark)
poly([(7,14),(15,17),(15,27),(8,25)],brown)
stroke([(8,5),(11,5),(15,10),(18,10),(21,5),(24,5)],light)
for y in (13,18,23):
    stroke([(7,y),(16,y+3),(25,y)],dark,2)
    for x in (9,21): rect(x,y,x+1,y+1,gold)
poly([(16,12),(20,16),(16,21),(12,16)],red,light)
save('coraza')

# Mochila de marcha y manta enrollada.
canvas()
rect(5,7,26,28,wood,dark)
rect(2,15,6,25,brown,dark)
rect(25,15,29,25,brown,dark)
rect(8,12,23,18,oak,brown)
rect(8,19,23,26,brown,dark)
rect(3,3,28,11,teal,dark)
rect(4,4,27,6,cyan)
draw.ellipse((22,3,29,11),blue,dark)
draw.ellipse((24,5,27,9),teal,cyan)
for x in (9,19):
    rect(x,3,x+2,27,ruby,maroon)
    rect(x-1,15,x+3,18,brown,light)
save('mochila')

# Puesto de socorro. Fachada de piedra y toldo de lona con estrella de cobre.
for phase in (0,1):
    im=Image.new('RGBA',(32,64))
    draw=ImageDraw.Draw(im)
    rect(1,54,30,62,iron,dark)
    for x in range(2,29,6):
        rect(x,56,x+4,60,grey)
    for x in (4,24):
        rect(x,33,x+3,57,wood,dark)
        rect(x,36,x+1,55,oak)
    if phase:
        rect(8,36,23,55,blue,dark)
        rect(8,48,23,55,brown)
        rect(1,47,30,49,oak,dark)
        poly([(1,36),(5,26),(26,26),(30,36)],teal,dark)
        rect(1,36,30,39,blue,dark)
        for x in range(5,28,6):
            stroke([(x,27),(x-2,35)],cyan,2)
        rect(10,25,21,36,paper,dark)
        rect(14,27,17,34,teal)
        rect(12,29,19,32,teal)
        rect(11,42,19,46,paper,brown)
        rect(15,42,16,46,gold)
        rect(7,51,17,59,wood,dark)
        rect(8,54,16,56,gold,dark)
        rect(20,51,29,59,teal,dark)
        rect(21,52,28,53,cyan)
        rect(24,52,25,58,paper)
        rect(22,54,27,55,paper)
    else:
        stroke([(5,53),(26,36)],dark,4)
        stroke([(5,53),(26,36)],oak,2)
        for y in (50,54,58):rect(8,y,24,y+3,wood,dark)
    save('socorro' if phase else 'obra_socorro')
