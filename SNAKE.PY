# Orchard Run - Python ][ 3.9
import apple

def tile(u,v,c):
    apple.color(c)
    apple.plot(u,v)
    apple.plot(u+1,v)
    apple.plot(u,v+1)
    apple.plot(u+1,v+1)

def fruit(u,v):
    tile(u,v,1)
    apple.color(9)
    apple.plot(u,v)
    apple.color(12)
    apple.plot(u+1,v)

def keypress():
    k=apple.key()
    if k>=97 and k<=122:
        k=k-32
    return k

def board():
    apple.gr()
    apple.color(2)
    apple.line(0,0,39,0)
    apple.line(0,39,39,39)
    apple.line(0,0,0,39)
    apple.line(39,0,39,39)
    apple.color(6)
    for j in range(10):
        apple.plot(j*4,0)
        apple.plot(39-j*4,39)
        apple.plot(0,39-j*4)
        apple.plot(39,j*4)
    for j in range(4):
        tile(11+j*2,19,12)
    tile(17,19,15)
    fruit(25,19)
    print("ORCHARD RUN    SNAKE    PYTHON ][")
    print("WASD / ARROWS    P PAUSE    Q QUIT")
    print("SPACE TO START    EAT 60 TO WIN")

xs=[0 for i in range(64)]
ys=[0 for i in range(64)]
best=0
seed=7
again=1
while again:
    board()
    k=0
    while k!=32 and k!=81:
        seed=(seed+1)%361
        k=keypress()
    if k==81:
        break
    for i in range(4):
        xs[i]=11+2*i
        ys[i]=19
    x=17
    y=19
    dx=2
    dy=0
    tail=0
    head=3
    score=0
    fx=25
    fy=19
    delay=14
    print("SCORE 0    BEST",best)
    while score<60:
        k=0
        for j in range(delay):
            t=apple.key()
            if t:
                k=t
        if k>=97 and k<=122:
            k=k-32
        if k==81:
            again=0
            break
        if k==80:
            print("PAUSED    SPACE TO RESUME")
            k=0
            while k!=32 and k!=81:
                k=keypress()
            if k==81:
                again=0
                break
            print("SCORE",score," BEST",best," P PAUSE Q QUIT")
        if dx:
            if k==87 or k==11:
                dx=0
                dy=-2
            elif k==83 or k==10:
                dx=0
                dy=2
        else:
            if k==65 or k==8:
                dx=-2
                dy=0
            elif k==68 or k==21:
                dx=2
                dy=0
        nx=x+dx
        ny=y+dy
        if nx<1 or nx>37 or ny<1 or ny>37:
            break
        eat=nx==fx and ny==fy
        if not eat:
            tile(xs[tail],ys[tail],0)
            tail=(tail+1)%64
            if apple.pixel(nx,ny):
                break
        tile(x,y,12)
        x=nx
        y=ny
        head=(head+1)%64
        xs[head]=x
        ys[head]=y
        tile(x,y,15)
        if eat:
            apple.tone(55,38)
            score+=1
            if score>best:
                best=score
            if delay>3:
                delay-=1
            print("SCORE",score," BEST",best," P PAUSE Q QUIT")
            while True:
                seed=(seed*39+17)%361
                fx=1+2*(seed%19)
                fy=1+2*(seed//19)
                if not apple.pixel(fx,fy):
                    break
            fruit(fx,fy)
    if again:
        if score==60:
            print("ORCHARD CLEARED!")
            apple.tone(45,100)
        else:
            apple.tone(175,54)
            print("GAME OVER    SCORE",score)
        print("R REPLAY    Q QUIT")
        k=0
        while k!=82 and k!=81:
            k=keypress()
        if k==81:
            again=0
apple.text()
print("ORCHARD RUN    BEST",best)
