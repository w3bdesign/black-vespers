from PIL import Image,ImageDraw,ImageColor
import random,math,wave,struct
random.seed(44)
r=random.randint
def canvas(w=64,h=64,c=None):
 global im,d,P,B,L,E
 im=Image.new('RGBA',(w,h),c)
 d=ImageDraw.Draw(im);P=d.polygon;B=d.rectangle;L=d.line;E=d.ellipse
def save(name):im.save('art/'+name+'.png')
def tint(c,v):return tuple(max(0,min(255,a+v)) for a in ImageColor.getrgb(c))
for n,c in [('stone','#524960'),('floor','#42394a'),('vault','#392f43'),('gold','#9a6942')]:
 canvas(c='#1f1929')
 for y in range(0,64,16):
  for x in range(-32+(y%32),64,32):
   a=r(-10,10)
   B((x,y,x+30,y+14),tint(c,a-23))
   B((x,y,x+29,y+12),tint(c,a+18))
   B((x+1,y+1,x+29,y+12),tint(c,a))
   for i in range(12):
    xx=x+r(1,26);yy=y+r(2,12)
    L((xx,yy,xx+r(0,3),yy),tint(c,a+r(-17,11)))
 for x in range(64):
  for y in range(64):
   u=im.getpixel((x,y));im.putpixel((x,y),tuple(max(0,i+r(-5,5)) for i in u[:3]))
 save(n)
# symmetrical pixel portraits, from the shadow shapes to the highlights
ink='#110e1d';bronze='#b37d47';light='#ffda8c'
for k,col in enumerate(['#39d3ae','#bf72f7','#f05843','#becdeb','#78a390','#f9da88','#ffac55','#6afdaa']):
 canvas(64,80)
 def poly(points,c):
  P(points,c);P([(63-x,y) for x,y in points],c)
 def line(points,c):
  L(points,c);L([(63-x,y) for x,y in points],c)
 def t(a):return tint(col,a)
 E((6,72,57,79),'#100c19ac')
 poly([(31,21),(14,27),(9,44),(16,49),(9,73),(24,75),(32,71)],ink)
 poly([(31,28),(19,41),(12,70),(21,62),(23,72),(31,68)],t(-105))
 poly([(31,28),(15,69),(24,56),(26,66),(31,61)],t(-68))
 line([(31,39),(20,61),(26,54)],t(-20))
 poly([(31,30),(24,39),(31,62)],ink)
 line([(31,34),(27,46),(31,57)],bronze)
 poly([(31,29),(15,25),(6,31),(3,46),(12,42),(23,46),(31,39)],ink)
 poly([(31,31),(14,26),(5,38),(14,35),(28,44)],t(-95))
 poly([(28,31),(13,25),(5,34),(16,31),(24,37)],t(-44))
 line([(29,30),(13,24),(5,33)],light)
 line([(28,37),(15,33),(9,37)],bronze)
 poly([(31,3),(22,7),(16,17),(15,28),(24,36),(32,39)],ink)
 poly([(31,4),(22,8),(17,18),(17,29),(24,33),(22,18),(31,12)],t(-68))
 line([(31,4),(22,9),(17,21)],col)
 if k in (2,3,6,7):
  poly([(31,5),(21,10),(19,20),(30,21),(31,30)],t(-28))
  poly([(31,10),(22,12),(20,17),(29,15)],t(10))
  poly([(22,23),(30,25),(30,33),(25,30)],t(-64))
  line([(24,25),(25,29)],ink)
  line([(27,26),(28,31)],ink)
 else:
  poly([(31,9),(21,16),(19,30),(24,21),(31,17)],t(-26))
  line([(31,13),(23,17),(20,25)],light)
  if k==0:
   poly([(31,17),(24,20),(25,26),(28,27),(28,30),(31,31)],'#c0c4aa')
   poly([(31,24),(29,27),(31,26)],ink)
   line([(29,29),(29,31)],ink)
 if k in (0,1,2,6):
  poly([(23,17),(13,13),(8,2),(9,16),(20,25)],ink)
  poly([(23,18),(14,15),(9,5),(11,16),(20,23)],bronze)
  line([(22,17),(14,14),(9,4)],light)
  line([(14,12),(12,17)],'#593644')
 if k in (5,6):
  poly([(31,2),(26,11),(20,4),(22,16),(31,19)],bronze)
  line([(31,2),(26,11),(20,4)],light)
 poly([(23,20),(30,22),(29,25),(25,24)],ink)
 line([(25,22),(28,23)],col)
 line([(26,22),(27,22)],'#ffffff')
 P([(31,31),(37,37),(31,46),(26,37)],bronze)
 P([(31,33),(35,37),(31,42),(28,37)],col)
 L((31,34,30,37),'white')
 poly([(13,40),(6,42),(6,54),(15,54),(18,48)],ink)
 line([(7,44),(14,42),(16,48)],bronze)
 if k>=3:
  B((9,22,11,66),bronze);L((9,24,9,66),light)
  P([(10,8),(5,20),(10,28),(15,20)],col);L((10,10,8,20),'white')
 save(str(k))
for name,col in [('shrine','#ffdb76'),('ruin','#81ffc9'),('torch','#ff7f36'),('elixir','#ff335a'),('relic','#9acbff'),('seal','#ff4242')]:
 canvas()
 if name in ['shrine','ruin','seal']:
  for x,y,w in [(10,57,44),(15,51,34),(19,34,26),(13,31,38)]:
   B((x,y,x+w,62 if y==57 else y+17 if y==34 else y+5),ink,bronze)
   L((x+1,y+1,x+w-2,y+1),light)
  for x in range(22,46,6):L((x,37,x,49),bronze)
  for i in range(2):
   x=12+36*i;B((x,22,x+3,30),light);E((x,16,x+3,21),col)
  P([(32,1),(42,16),(32,29),(22,16)],ink,col)
  L((32,6,32,24),col,3);L((26,14,38,14),col,2)
 elif name=='torch':
  B((29,29,34,57),ink,bronze)
  P([(21,27),(43,27),(35,39),(28,39)],bronze)
  P([(22,27),(20,13),(27,19),(32,1),(38,16),(41,11),(40,27)],col)
  P([(26,26),(31,11),(34,20),(38,16),(36,26)],light)
  L((22,28,42,28),light,2)
 else:
  E((19,37,45,62),ink,light);E((22,41,42,60),col)
  B((28,29,36,40),col);B((26,30,38,33),bronze);L((25,47,28,44),'white',2)
 save(name)
# Sound effects
for n,f,end,dur in [('cast',720,62,.32),('hurt',148,37,.28),('chime',440,880,.65),('doom',100,40,1.4),('drone',55,55,8)]:
 with wave.open('art/'+n+'.wav','w') as w:
  w.setparams((1,2,22050,0,'NONE',''));p=0
  for i in range(int(22050*dur)):
   t=i/(22050*dur);p+=math.tau*(f+(end-f)*t)/22050
   a=math.sin(p)+.45*math.sin(p*1.5)+.22*math.sin(p*2.01)
   if n in ['hurt','cast']:a+=random.uniform(-.4,.4)
   w.writeframesraw(struct.pack('h',int(9400*a*min(1,100*t)*(1-t)**1.5)))
canvas()
P([(13,1),(50,1),(50,47),(32,62),(13,47)],'#671834',bronze)
for x in [16,20,43,47]:L((x,3,x,46),'#9e2940')
L((32,9,32,47),light,3);L((22,23,42,23),light,3)
P([(32,4),(37,11),(32,18),(27,11)],light)
L((8,1,55,1),bronze,3)
save('banner')
canvas()
for x in range(64):
 for y in range(64):
  im.putpixel((x,y),(255,124,36,int(155*max(0,1-math.hypot(x-32,y-32)/32)**2)))
save('glow')
canvas(96,96)
# upturned armoured palm
ink='#120e19'; metal='#514256';rim='#cfa367'
P([(95,95),(43,95),(34,60),(13,44),(3,20),(6,11),(12,12),(26,33),(44,38),(35,20),(34,8),(40,5),(47,11),(56,31),(60,8),(67,2),(72,7),(70,34),(84,14),(90,16),(91,29),(77,57)],ink)
for x,y,dx,dy in [(6,14,18,24),(38,9,13,23),(67,6,-3,29),(87,19,-13,25)]:
 for t in [0,.34,.68]:
  a=int(x+dx*t);b=int(y+dy*t)
  L((a,b,a+int(dx*.25),b+int(dy*.25)),metal,6)
  L((a-2,b,a-2+int(dx*.24),b+int(dy*.24)),rim,2)
P([(20,38),(47,44),(63,37),(74,43),(66,54),(38,54)],metal)
P([(41,62),(71,51),(90,95),(54,95)],'#42283d')
for y in [0,15]:
 P([(31+y//2,59+y),(78+y//2,47+y),(86+y//2,62+y),(53+y//2,78+y)],ink, rim)
 L((35+y//2,60+y,76+y//2,50+y),metal,3)
P([(48,57),(59,51),(68,59),(60,70)],rim)
save('hand')
canvas(64,96)
P([(32,1),(56,23),(56,95),(8,95),(8,23)],ink,rim)
for y in range(7,93):
 for x in range(11,54):
  if y<abs(x-32)+6:continue
  i=(x+y)//8;j=(x-y)//8
  if (x+y)%8 and (x-y)%8:
   d.point((x,y),['#954960','#d44b53','#762f5c','#933b55','#ee904d'][(i*i+j*3)%5])
E((17,25,47,55),ink,rim);L((32,31,32,50),'#ffe480',4);L((24,38,40,38),'#ffe480',3)
save('window')
