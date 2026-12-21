extends "res://scripts/art.gd"
var legs=[]
var arms=[]
var wheels=[]
var wings=[]
var body
var phase=0.
var tt=false
var size_factor=1.
var build=1.
var skin
func setup(e,a,detail=true):
 var b=e[0]
 tt=b==9
 var kit=R.COLORS[e[4]]
 var accent=[LIME,"2148bf","ef3634",WHITE][e[4]%4]
 var frame=R.COLORS[[8,1,7,5,4,9,6,14,15,19][b]]
 var width=[.028,.04,.05,.077,.034,.079,.062,.058,.032,.084][b]
 var saddle=Vector3(0,.92,.19 if not tt else .09)
 var crank=Vector3(0,.31,.06)
 var head=Vector3(0,.84-b*.006,-.4)
 var top=saddle.lerp(crank,[.12,.19,.3,.16,.2,.55,.37,.24,.14,.08][b])
 for side in [-1,1]:
  var hub=Vector3(0,.34,.54*side)
  wheels.append(wheel(self,hub.z,e[1],detail))
  for j in [-1,1]:
   var axle=hub+Vector3(j*.057,0,0)
   if side>0:
    pipe(self,frame,axle,crank,.022)
    pipe(self,frame,axle,top,.019)
   else: pipe(self,frame,axle,head,.032,1+width*8)
 pipe(self,DARK,saddle,crank,.035)
 pipe(self,frame,top,crank,width)
 pipe(self,frame,head,crank,width,1.35)
 pipe(self,frame,top,head if b!=5 else head.lerp(crank,.42),width)
 ball(self,DARK,0,.92,saddle.z,.155,.066,.26)
 pipe(self,SILVER,Vector3(.085,.31,.06),Vector3(.106,.31,.06),.19)
 for i in [-1,1]:
  pipe(self,DARK,Vector3(.096,.31+i*.09,.06),Vector3(.096,.34+i*.04,.54),.012)
 var bar=Vector3(0,.905,-.49)
 pipe(self,DARK,head,bar,.04)
 box(self,DARK,0,.905,-.49,.42,.032,.03)
 skin=["ffcfac","d99a70","ae6844","78422a","482a21"][a[0]]
 size_factor=.94+a[5]*.06
 build=[.9,1.,1.16][a[6]]
 body=group(self)
 ball(body,DARK,0,0,0,.34*build,.26,.29)
 ball(body,kit,0,.255,0,.354*build,.62,.285)
 ball(body,kit,0,.45,0,.426*build,.29,.298)
 for j in 3:
  box(body,accent if j==1 else kit,(j-1)*.093,.19,.132,.088,.148,.035)
 box(body,accent,0,.385,.142,.27,.024,.016)
 var skull=group(body,Vector3(0,.69,-.066))
 skull.name="Head"
 ball(body,skin,0,.57,0,.14,.19,.14)
 ball(skull,skin,0,0,0,.173+.013*a[1],.25,.214)
 ball(skull,skin,0,-.013,-.106,.037,.052,.043)
 ball(skull,"173951",0,.02,-.072,.206,.067,.115)
 var hair=["261812","663723","dfb362","b54c25","aba5a2"][a[2]]
 ball(skull,hair,0,.02,.055,.2,.19,.15)
 for i in a[3]+1:
  ball(skull,hair,0,-i*.05,.105+i*.025,.055+.04*a[4],.087,.08)
 var helm=e[3]
 ball(skull,[WHITE,DARK,"ea5030",LIME,SILVER][helm],0,.102,.018,.234,.163,[.28,.33,.264,.296,.45][helm])
 for j in [3,1,5,6,2][helm]:
  var offset=(j-([3,1,5,6,2][helm]-1)*.5)*.029
  ball(skull,"374350",offset,.18-offset*offset*3,.02,.016,.018,.15)
 for s in [-1,1]:
  var hand=Vector3(s*(.11 if tt else .2),.9,-.68 if tt else -.53)
  pipe(self,DARK,Vector3(s*.2,.905,-.49),hand,.037)
  pipe(self,DARK,hand,hand+Vector3(0,-.13,.05),.031)
  ball(self,DARK,hand.x,.9,hand.z,.079,.081,.11)
  var winter=e[4] in [10,11]
  arms.append([s,hand,ball(self,kit,0,0,0,1,1,1),ball(self,kit if winter else skin,0,0,0,1,1,1)])
  var shoe=group(self)
  ball(shoe,[WHITE,DARK,WHITE,SILVER,WHITE,WHITE][e[2]],0,0,-.02,.108,.107,.253)
  box(shoe,DARK,0,-.035,-.02,.096,.028,.208)
  for j in (5 if e[2]==4 else 2):
   box(shoe,DARK if e[2]!=1 else WHITE,0,.041,-.015-j*.014,.085,.011,.009)
  if e[2]==5: ball(shoe,SILVER,s*.05,.02,0,.032,.032,.032)
  legs.append([s,shoe,ball(self,DARK,0,0,0,1,1,1),ball(self,DARK if winter else skin,0,0,0,1,1,1),pipe(self,SILVER,crank,Vector3.ZERO,.023),ball(self,WHITE,0,0,0,1,1,1)])
  var wing=group(body,Vector3(.15*s,.38,.1))
  wings.append(wing)
  for j in 9:
   ball(wing,WHITE,s*(.63-j*.044),.2-j*.053,.09,.16,1.42-j*.09,.073).rotation.z=-s*(1.12+j*.077)
 animate(0,0,0,0,false,false)
func animate(dt,speed,tuck,lean,tired,fly):
 phase+=dt*(4.6+speed*.074)*(.73 if tired else 1.)
 for w in wheels: w.rotation.x-=dt*speed/1.224
 rotation.z=lerpf(rotation.z,lean,minf(1,dt*11))
 body.position=Vector3(.013*sin(phase),1.01+.012*cos(2*phase),.11 if tt else .19)
 body.scale.y=size_factor
 body.rotation.x=-(1.0 if tt else .76)-tuck*(.39 if tt else .63)-(.07 if tired else 0.)
 body.get_node("Head").rotation.x=-body.rotation.x*.83
 for i in 2:
  var leg=legs[i]
  var s=leg[0]
  wings[i].visible=fly
  wings[i].rotation.z=s*.31*sin(phase)
  var foot=Vector3(s*.116,.35+s*.17*sin(phase),.06+s*.17*cos(phase))
  leg[1].position=foot
  var hip=body.position+Vector3(.091*s,0,0)
  var line=foot-hip
  var knee=(foot+hip)*.5+Vector3(0,-line.z,line.y).normalized()*sqrt(maxf(.003,.438*.438-line.length_squared()*.25))
  rod(leg[2],hip.lerp(knee,-.12),knee.lerp(hip,-.12),.154*build,1.17)
  rod(leg[3],knee.lerp(foot,-.09),foot,.094*build,1.19)
  rod(leg[5],foot,foot.lerp(knee,.36),.084)
  rod(leg[4],Vector3(s*.104,.31,.06),foot-Vector3(0,.04,0),.027)
  var arm=arms[i]
  var shoulder=body.transform*Vector3(.174*s*build,.443,0)
  var elbow=(shoulder+arm[1])*.5+Vector3(s*.055,-.05,.076+tuck*.11)
  rod(arm[2],shoulder.lerp(elbow,-.16),elbow.lerp(shoulder,-.14),.113*build)
  rod(arm[3],elbow.lerp(arm[1],-.14),arm[1],.079*build)
