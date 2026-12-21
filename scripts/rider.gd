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
 for j in 5:
  var ring=Vector3(.068+j*.007,.34,.54)
  pipe(self,SILVER,ring,ring+Vector3(.008,0,0),.14-j*.017)
 pipe(self,DARK,Vector3(.09,.34,.54),Vector3(.09,.23,.51),.031)
 var bidon=crank.lerp(head,.41)+Vector3(0,.029,.078)
 pipe(self,WHITE,bidon,bidon+Vector3(0,.16,.051),.074)
 pipe(self,accent,bidon+Vector3(0,.16,.051),bidon+Vector3(0,.19,.061),.049)
 var decal=Label3D.new()
 decal.text="FB-BIKE"
 decal.font_size=38
 decal.pixel_size=.00068
 decal.outline_size=2
 decal.position=crank.lerp(head,.55)+Vector3(width*.54,0,0)
 decal.rotation=Vector3(0,PI/2,.84)
 add_child(decal)
 var bar=Vector3(0,.905,-.49)
 pipe(self,DARK,head,bar,.04)
 box(self,DARK,0,.905,-.49,.42,.032,.03)
 skin=["ffcfac","d99a70","ae6844","78422a","482a21"][a[0]]
 size_factor=.94+a[5]*.06
 build=[.9,1.,1.16][a[6]]
 body=group(self)
 ball(body,DARK,0,0,0,.34*build,.26,.29)
 var jersey=contour(body,"jersey",kit,[[0,.1,1,0],[.035,.85,.77,0],[.17,.87,.82,0],[.37,.79,.87,.012],[.64,.94,.76,.018],[.78,1.03,.72,.01],[.89,.94,.66,.01],[1,.33,1,0]])
 jersey.scale=Vector3(.4*build,.53,.42)
 jersey.position.y=.292
 pipe(body,accent,Vector3(0,.543,0),Vector3(0,.567,0),.179)
 pipe(body,DARK,Vector3(0,.078,-.142),Vector3(0,.524,-.14),.008)
 for s in [-1,1]:
  pipe(body,accent,Vector3(s*.138,.14,.086),Vector3(s*.17,.46,.085),.018)
 var mark=Label3D.new()
 mark.text="FB"
 mark.font_size=50
 mark.outline_size=3
 mark.pixel_size=.00175
 mark.modulate=Color(WHITE if e[4] not in [1,11,12] else DARK)
 mark.position=Vector3(0,.339,.173)
 body.add_child(mark)
 for j in 3:
  box(body,accent if j==1 else kit,(j-1)*.093,.19,.132,.088,.148,.035)
 box(body,accent,0,.385,.142,.27,.024,.016)
 var skull=group(body,Vector3(0,.69,-.066))
 skull.name="Head"
 ball(body,skin,0,.57,0,.14,.19,.14)
 for s in [-1,1]:
  ball(skull,skin,s*.09,0,0,.031,.067,.039)
  pipe(skull,DARK,Vector3(s*.096,.067,-.033),Vector3(s*.072,-.089,-.025),.012)
  pipe(skull,DARK,Vector3(s*.088,.059,.054),Vector3(s*.072,-.089,-.025),.012)
  pipe(skull,"17253a",Vector3(s*.098,.024,-.074),Vector3(s*.098,.029,.015),.013)
 ball(skull,skin,0,-.061,-.044,.143,.132,.137)
 ball(skull,"9a513f",0,-.071,-.11,.063,.008,.01)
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
  ball(skull,"374350",offset,.174-offset*offset*3,.02,.019,.023,.174)
 for s in [-1,1]:
  var hand=Vector3(s*(.11 if tt else .2),.9,-.68 if tt else -.53)
  pipe(self,DARK,Vector3(s*.2,.905,-.49),hand,.037)
  pipe(self,DARK,hand,hand+Vector3(0,-.13,.05),.031)
  ball(self,DARK,hand.x,.9,hand.z,.079,.081,.11)
  var winter=e[4] in [10,11]
  arms.append([s,hand,limb(2,kit),limb(3,kit if winter else skin),ball(self,kit if winter else skin,0,0,0,.085,.089,.092),pipe(self,accent,Vector3.ZERO,Vector3.UP,.1)])
  var drop=hand+Vector3(0,-.13,.05)
  for j in 6:
   var p1=float(j)*PI/6
   var p2=float(j+1)*PI/6
   pipe(self,DARK,drop+Vector3(0,.057*sin(p1),.057*cos(p1)),drop+Vector3(0,.057*sin(p2),.057*cos(p2)),.029)
  var shoe=group(self)
  ball(shoe,[WHITE,DARK,WHITE,SILVER,WHITE,WHITE][e[2]],0,0,-.02,.108,.107,.253)
  box(shoe,DARK,0,-.035,-.02,.096,.028,.208)
  for j in (5 if e[2]==4 else 2):
   box(shoe,DARK if e[2]!=1 else WHITE,0,.041,-.015-j*.014,.085,.011,.009)
  if e[2]==5: ball(shoe,SILVER,s*.05,.02,0,.032,.032,.032)
  legs.append([s,shoe,limb(0,DARK),limb(1,DARK if winter else skin),pipe(self,SILVER,crank,Vector3.ZERO,.023),ball(self,WHITE,0,0,0,1,1,1),ball(self,DARK if winter else skin,0,0,0,.109,.126,.118),pipe(self,accent,Vector3.ZERO,Vector3.UP,.1)])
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
  rod(leg[2],hip.lerp(knee,-.12),knee.lerp(hip,.02),.154*build,1.1)
  leg[6].position=knee
  rod(leg[7],hip.lerp(knee,.849),hip.lerp(knee,.903),.12*build,1.15)
  rod(leg[3],knee.lerp(foot,-.09),foot,.094*build,1.19)
  rod(leg[5],foot,foot.lerp(knee,.36),.084)
  rod(leg[4],Vector3(s*.104,.31,.06),foot-Vector3(0,.04,0),.027)
  var arm=arms[i]
  var shoulder=body.transform*Vector3(.174*s*build,.443,0)
  var elbow=(shoulder+arm[1])*.5+Vector3(s*.055,-.05,.076+tuck*.11)
  rod(arm[2],shoulder.lerp(elbow,-.16),elbow.lerp(shoulder,-.14),.113*build)
  rod(arm[3],elbow.lerp(arm[1],-.14),arm[1],.084*build)
  arm[4].position=elbow
  rod(arm[5],shoulder.lerp(elbow,.79),shoulder.lerp(elbow,.87),.096*build)

# Rings run from hip or shoulder to the distal joint in local +Y.
static var contours={}
func contour(parent,id,colour,profile):
 if not contours.has(id):
  var surface=SurfaceTool.new()
  surface.begin(Mesh.PRIMITIVE_TRIANGLES)
  var sides=20
  for i in profile.size():
   var ring=profile[i]
   for j in sides:
    var a=TAU*j/sides
    var radius=ring[1]*.5
    surface.add_vertex(Vector3(cos(a)*radius,ring[0]-.5,sin(a)*radius*ring[2]+ring[3]))
  for i in profile.size()-1:
   for j in sides:
    var a=i*sides+j
    var b=i*sides+(j+1)%sides
    for v in [a,b,a+sides,b,b+sides,a+sides]: surface.add_index(v)
  surface.generate_normals()
  contours[id]=surface.commit()
 var n=ball(parent,colour,0,0,0,1,1,1)
 n.mesh=contours[id]
 return n
func limb(kind,colour):
 var profiles=[
 [[0,.01,1,0],[.05,.84,1,0],[.2,1.08,1.05,0],[.45,1.04,1.1,0],[.72,.87,1.12,0],[.93,.7,1,0],[1,.01,1,0]],
 [[0,.01,1,0],[.07,.86,1,0],[.22,.93,1.08,0],[.36,1.08,1.14,0],[.53,.96,1.13,0],[.8,.64,1,0],[.96,.68,1,0],[1,.01,1,0]],
 [[0,.01,1,0],[.13,.97,1,0],[.31,1.07,1.06,0],[.61,.91,1,0],[.91,.73,1,0],[1,.01,1,0]],
 [[0,.1,1,0],[.09,.92,1,0],[.27,1.06,1.04,0],[.5,.89,1,0],[.88,.62,1,0],[1,.52,1,0]]]
 return contour(self,kind,colour,profiles[kind])
