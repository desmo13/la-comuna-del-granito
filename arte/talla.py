"""Miniaturas originales sobre cuadrícula de 16, ampliadas a 32 sin interpolar."""
from yunque import MOD, Image, ImageDraw, MOVILES, ESPECIES, build

inks=['#ffd56a','#87e5ed','#ea97fb','#aeef68','#95b8ff','#ff9573']
outline='#1d1723'
shadow='#603436'
metal='#b96b3d'
light='#f7b762'
red='#ce3342'
grey='#84959f'

def sprite(i,unit):
    a=Image.new('RGBA',(16,16))
    d=ImageDraw.Draw(a)
    def box(x,y,w,h,c):d.rectangle((x,y,x+w-1,y+h-1),c)
    def line(c,*pts):d.line(pts,c)
    def jewel(x,y,c):
        d.polygon([(x,y-2),(x+1,y),(x,y+2),(x-1,y)],c)
        box(x,y-1,1,1,'white')
    def plate(x,y,w,h,c=metal):
        box(x,y,w,h,shadow)
        box(x,y,w,h-1,c)
        box(x,y,w,1,light)
    c=inks[i%6]
    if unit:
        if i in (0,1,2,3,4,5):
            for x in (4,11):
                d.ellipse((x-2,9,x+2,13),shadow,grey)
                box(x,11,1,1,light)
            plate(3,8,10,3)
            if i==0:
                for y in (3,5,7):box(1,y,8,1,grey);box(1,y,1,1,c)
                plate(7,3,5,6)
            if i in (1,3):
                for t in range(8):box(1+t,2+t//2,2,2+i//3,grey);box(1+t,2+t//2,1,1,light)
                if i==3:plate(10,2,4,7);box(11,3,2,3,red)
                plate(6,6,5,3)
            if i==2:
                d.polygon([(2,4),(12,4),(10,9),(5,9)],metal)
                box(2,4,11,1,light);jewel(6,3,c)
            if i==4:
                line(grey,2,1,5,6,2,10);line(light,1,6,12,6)
                for x in (5,10):line(metal,x,8,x+3,10,x+4,13)
            if i==5:
                plate(1,5,13,4)
                line(light,1,6,2,3,4,2,3,5);box(2,7,2,1,red)
            jewel(9,7,c)
        elif i in (11,13):
            for x in (3,7,11):
                line(light,x,8,x-2,11,x-2,13);line(metal,x,8,x+2,11,x+2,13)
            d.ellipse((3,4,14,11), '#307969' if i==13 else '#67497a')
            for x in (6,9,12):
                line(c,x,5,x-1,9)
                if i==11:line('#d298ff',x,6,x+2,2)
            box(2,7,4,4,shadow);box(2,8,2,1,'white')
            line(light,1,10,1,7,2,6)
        else:
            body={10:'#779643',12:'#59516b',7:grey}.get(i,metal)
            for x in (4,9):plate(x,10,3,4,body)
            plate(4,5,8,6,body);plate(5,2,6,4,body)
            for x in (1,11):plate(x,5,4,3 if i==7 else 5,body)
            box(5,4,6,1,outline);box(6,4,3,1,c)
            if i==8:
                plate(2,3,12,5)
                for x in (2,7,12):plate(x,1,2,4)
                box(4,5,8,1,outline)
            if i in (9,10):plate(1,8,4,4,body);plate(11,8,4,4,body)
            if i==10:box(6,5,4,2,shadow);box(6,5,1,1,'white');box(9,5,1,1,'white')
            if i==12:line(c,3,1,5,5,10,5,12,1)
            if i==6:jewel(2,3,'#9bffbe');box(2,7,2,1,red)
            if i==7:box(1,8,3,1,c);box(1,10,3,1,c)
            jewel(7,8,c)
    elif i<3 or i>=15:
        d.polygon([(7,1),(13,5),(12,11),(7,14),(2,11),(1,5)],shadow,light)
        box(4,5,7,6,red if i<3 else '#36425b')
        jewel(7,7,c)
        for x in range(1+i%3):box(5+x*2,11,1,1,c)
        if i>=15:
            box(3,3,2,2,grey);box(10,3,2,2,grey)
            if i>=21:line(light,3,5,7,3,11,5)
    else:
        k,j=divmod(i-3,3)
        c=inks[k]
        if j:
            for t in range(3+k):
                x,y=(7,10-t) if j==1 else (5+t,10-t)
                box(x-1,y,3,2,metal);box(x,y,1,1,light)
            jewel(x,y-1,c)
            if k>1:box(5,11,2,2,c)
        else:
            for t in range([6,9,11,10][k]):
                box(3+t,9-t//2,2,3,grey);box(3+t,9-t//2,1,1,light)
            line(metal,4,10,2,13,4,13,6,10)
            plate(5,7,4,4)
            if k==2:line(c,5,5,9,3)
            if k==3:plate(8,8,4,4);box(11,2,2,3,red)
            jewel(6,8,c)
    result=Image.new('RGBA',a.size)
    for x in range(16):
        for y in range(16):
            if a.getpixel((x,y))[3]:
                ImageDraw.Draw(result).rectangle((x-1,y-1,x+1,y+1),outline)
    result.alpha_composite(a)
    return result.resize((32,32),Image.Resampling.NEAREST)

if __name__=='__main__':
    build()
    for name,n in [('talla',25),('guardianes',len(MOVILES+ESPECIES))]:
        sheet=Image.new('RGBA',(32*n,32))
        for i in range(n):sheet.paste(sprite(i,name=='guardianes'),(i*32,0))
        sheet.save(MOD/'graphics/images'/(name+'.png'))
