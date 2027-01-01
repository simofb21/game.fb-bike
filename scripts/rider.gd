extends "res://scripts/art.gd"
var glasses_model=0
var female=false
var portrait=false
var legs=[]
var arms=[]
var wheels=[]
var wings=[]
var body
var cyclist
var spider
var phase=.54
var pelvis
# Shoe-local attachment points, in metres.
const CLEAT=Vector3(0,-.06,-.045)
const ANKLE=Vector3(0,.068,.035)
const LEG_SEGMENT=.438
var tt=false
var size_factor=1.
var build=1.
var skin
var cut=0
# Loft in local Y. The X axis spans the bike and Z controls tube depth.
func frame_tube(colour,start,end,diameter,depth,kind):
 var n=contour(self,kind,colour,{
  "fork":[[0,.65,1,0],[.09,.58,1.27,-.11],[.36,.63,1.5,-.17],[.8,.87,1.31,-.07],[1,1.,1.,0]],
  "down":[[0,1.14,1.,0],[.09,1.,.96,0],[.35,.93,1.,0],[.78,.92,1.,0],[.933,1.01,1.,0],[1,1.17,1.04,0]],
  "top":[[0,1.1,1.,0],[.16,.85,.85,0],[.54,.8,.86,-.056],[.9,.926,.992,0],[1,1.19,1.14,0]],
  "blade":[[0,.91,.92,0],[.12,.88,1.,0],[.53,.84,.83,-.044],[.81,.94,.93,0],[1,1.08,1.13,0]],
  "seat":[[0,1.,1.,0],[.4,.91,1.,0],[.86,1.,1.15,0],[1,1.19,1.17,0]]
 }[kind])
 var axis=(end-start).normalized()
 var forward=Vector3.RIGHT.cross(axis).normalized()
 n.transform=Transform3D(Basis(axis.cross(forward)*diameter,axis*start.distance_to(end),forward*depth),(start+end)*.5)
 paintable(n,0)

# Seat height, saddle setback, head height, head setback, seat junction,
# stay drop, tube width, down tube depth, top tube depth and fork depth.
const ROAD_FRAMES={
 3:[.945,.253,.83,-.35,.235,.155,.077,.077*1.12,.027,.059],
 4:[.954,.257,.834,-.355,.285,.158,.057,.068,.023,.049],
 5:[.943,.248,.822,-.366,.249,.267,.068,.079,.031,.056],
 6:[.949,.25,.826,-.344,.222,.193,.072,.089,.03,.067],
 7:[.951,.249,.804,-.353,.225,.229,.075,.096,.029,.068],
 8:[.957,.26,.822,-.351,.224,.19,.063,.078,.024,.054],
 9:[.969,.16,.769,-.366,.304,.544,.079,.105,.019,.082]
}

func extensions(side,hand):
 var base=Vector3(side*.096,.785,-.467)
 pipe(self,DARK,base,Vector3(side*.096,.875,-.473),.045)
 ball(self,"22252c",side*.096,.885,-.478,.103,.044,.116)
 var grip=hand+Vector3(0,.01,.062)
 pipe(self,"555354",base+Vector3(0,.083,0),grip,.027)
 pipe(self,DARK,grip,hand+Vector3(0,.018,-.015),.032)
 var brake=Vector3(side*.205,.748,-.657)
 pipe(self,DARK,Vector3(side*.205,.785,-.467),brake,.029)
 pipe(self,DARK,brake,brake+Vector3(0,-.041,-.015),.024)
 pipe(self,"48474c",brake+Vector3(0,-.041,-.015),brake+Vector3(0,-.055,.052),.012)

func dropped_stay(frame,axle,end,model):
 var side=signf(axle.x)
 if model in [5,7,9]:
  var bend=Vector3(side*.046,end.y,.368 if model==9 else .317)
  frame_tube(frame,axle,bend,.026,.046 if model==9 else .029,"down")
  frame_tube(frame,bend,end,.026,.033 if model==9 else .024,"blade")
  paintable(ball(self,frame,bend.x,bend.y,bend.z,.027,.03,.037),0)
  for j in 3:
   var at=bend.lerp(axle,.08+.068*j)
   box(self,["0ca16f",WHITE,"c72332"][j],at.x+.014*side,at.y,at.z,.003,.012,.038).rotation.x=.64
 else:
  frame_tube(frame,axle,end,.023,.021 if model in [4,8] else .031,"top")

func setup(e,a,detail=true,designs={},indoor=false):
 cyclist=group(self)
 var b=e[0]
 var aero=ROAD_FRAMES.has(b)
 var geo=ROAD_FRAMES.get(b,[])
 cut=R.KITS[e[4]][0]
 tt=b==R.CRONO_BIKE
 var kit=R.original(4,e[4])[0].left(6)
 var accent=[ACCENT,"2148bf","ef3634",WHITE][e[4]%4]
 skin=["da9671","b87450","955639","673921","412419"][a[0]]
 size_factor=.94+a[5]*.06
 build=[.9,1.,1.16][a[6]]*(.93 if female else 1.)
 body=group(cyclist)
 dress(e,a,kit,accent,indoor)
 if portrait:
  # Only the jersey and head are visible in the portrait camera.
  var kit_key="4-%d"%e[4]
  if designs.has(kit_key): apply_finish(4,designs[kit_key])
  body.position=Vector3(0,1.01,.19)
  body.scale.y=size_factor
  body.rotation.x=-.14
  pose_head(0.)
  return
 var frame=R.original(0,b)[0].left(6)
 var width=geo[6] if aero else [.028,.04,.05][b]
 var junction_ref=Vector3(0,geo[0],geo[1]) if aero else Vector3(0,.92,.19)
 var crank=Vector3(0,.31,.06)
 var head=Vector3(0,geo[2],geo[3]) if aero else Vector3(0,.84-b*.006,-.4)
 var crown=head.lerp(Vector3(0,.34,-.54),.305 if aero else .24)
 var top=junction_ref.lerp(crank,geo[4] if aero else [.12,.19,.3][b])
 # Adjust the exposed post without stretching the frame triangle.
 var saddle=Vector3(0,1.005 if tt else .997,junction_ref.z+.016)
 pelvis=saddle+Vector3(0,.12,-.043 if tt else -.013)
 var stay=top.lerp(crank,geo[5]) if aero else top
 for side in [-1,1]:
  var hub=Vector3(0,.34,.54*side)
  wheels.append(wheel(self,hub.z,e[1],detail,aero,tt and side>0))
  paintable(wheels.back().get_child(1),1)
  for j in [-1,1]:
   var axle=hub+Vector3(j*.057,0,0)
   if side>0:
    paintable(pipe(self,frame,axle,crank,.033 if aero else .022,1.28 if aero else 1.),0)
    if b>3: dropped_stay(frame,axle,stay,b)
    else: paintable(pipe(self,frame,axle,stay,.019),0)
   else:
    frame_tube(frame,axle,crown+Vector3(j*.024,0,0),.043 if aero else .032,geo[9] if aero else .036+width*.25,"fork")
    if tt:
     var lower=crown+Vector3(j*.024,0,0)
     pipe(self,"c12029",axle,axle.lerp(lower,.385),.039,1.96)
    if detail: pipe(self,DARK,axle,axle+Vector3(j*.014,0,0),.034)
 pipe(self,DARK,saddle,top,.036 if aero else .029,1.34 if aero else 1.)
 if b>3:
  var post_width=.052 if tt else .043
  var post_depth=[.047,.063,.071,.074,.047,.093][b-4]
  frame_tube(frame,top,crank,post_width,post_depth,"blade")
  var collar=top.lerp(saddle,.064)
  pipe(self,"272832",top,collar,post_width+.002,post_depth/post_width)
  if b in [6,7,8]:
   var stripe=WHITE if b==7 else "282a2d"
   var line=top.lerp(crank,.21)
   pipe(self,stripe,line,line.lerp(crank,.026),post_width*.98,post_depth/post_width)
  if tt:
   pipe(self,"1a1b20",saddle,top,.048,1.54)
   var bridge=crank.lerp(head.lerp(crown,.68),(stay.y-crank.y)/(head.lerp(crown,.68).y-crank.y))
   frame_tube(frame,stay,bridge,.048,.025,"blade")
   var fairing=tailored(self,"aero storage","25272c",[
    [0,.9,1.31,0],[.24,1.,1.62,-.09],[.86,1.,2.74,-.21],[1,.98,2.88,-.25]],
    Vector3(0,stay.y-.061,.028),Vector3(.058,.111,.072))
   paintable(fairing,0)
  if b==5: frame_tube(frame,stay,head.lerp(top,.61)-Vector3.UP*.006,.034,.033,"top")
 elif aero: pipe(self,"16191e",top,crank,.044,1.28)
 else: frame_tube(frame,top,crank,width,width*1.14,"seat")
 var joint=head.lerp(crown,.68)
 frame_tube(frame,crank,joint,width,geo[7] if aero else width*1.39,"down")
 if b>3:
  var gusset=head.lerp(top,.095 if not tt else .145)
  frame_tube(frame,joint,gusset-Vector3.UP*.011,width*.71,.047 if not tt else .055,"blade")
 frame_tube(frame,top,head,.038 if aero else width,geo[8] if aero else width*.82,"top")
 paintable(pipe(self,frame,crown,head,maxf(.046,width*.93),1.42 if aero else 1.),0)
 paintable(ball(self,frame,crown.x,crown.y,crown.z,.082,.043,.054),0)
 pipe(self,DARK,crank-Vector3.RIGHT*.042,crank+Vector3.RIGHT*.042,.066)
 var platform=saddle+Vector3(0,.005,.012)
 ball(self,"3a3b3e",0,saddle.y-.022,saddle.z,.055,.028,.054)
 var seat=tailored(self,"saddle",DARK,[
  [0,.08,1,0],[.06,.22,.85,0],[.38,.29,.71,0],[.62,.73,.32,0],
  [.81,1.,.25,.04],[.92,.963,.246,.08],[1,.65,.27,.12]],platform,Vector3(.151,.265,.123))
 seat.rotation.x=PI/2
 for side in [-1,1]:
  var rail=Vector3(side*.022,saddle.y-.025,saddle.z)
  pipe(self,"626976",rail,rail+Vector3(0,.027,.096),.007)
  pipe(self,"626976",rail,rail+Vector3(0,.027,-.081),.007)
 spider=group(self,crank+Vector3(.091,0,0))
 pipe(spider,"252831",Vector3(-.035,0,0),Vector3(.029,0,0),.055)
 pipe(spider,SILVER,Vector3(.029,0,0),Vector3(.031,0,0),.019)
 hoop(spider,"343943",Vector3.ZERO,.095,.019).scale.y=.38
 if detail: sprocket_mesh(spider,Vector3.ZERO,.099,.085,48)
 for j in 5:
  var bolt=Vector3(0,.08*sin(j*TAU/5),.08*cos(j*TAU/5))
  pipe(spider,DARK,Vector3.ZERO,bolt,.022)
  ball(spider,SILVER,.01,bolt.y,bolt.z,.008,.012,.012)
 if detail:
  for z in [-.54,.54]:
   box(self,DARK,-.057,.403,z+.032,.031,.064,.042).rotation.x=.47
  for s in ([] if aero else [-1,1]):
   var cable=Vector3(.204*s,.89,-.54)
   for j in 8:
    var t=(j+1)/8.
    var end=Vector3(.204*s,.89,-.54).lerp(joint.lerp(crank,.067),t)+Vector3(0,-.076,-.084)*sin(t*PI)
    pipe(self,"26282d",cable,end,.005)
    cable=end
  if not aero: pipe(self,SILVER,top,top.lerp(saddle,.16),width+.008)
  var stem=head+Vector3(0,(.785 if tt else .905)-head.y,.016)
  pipe(self,DARK,head,stem,.036)
  for spacer in 3:
   var p=head.lerp(stem,.12+.12*spacer)
   pipe(self,"48505a",p,p+Vector3.UP*.004,.041)
 var sprocket=Vector3(.093,.34,.54)
 var guide=sprocket+Vector3(0,-.074,.022)
 var tension=guide+Vector3(0,-.071,-.065)
 var chain=[Vector3(.093,.4,.06),sprocket+Vector3(0,.045,0),guide+Vector3(0,0,.019),tension-Vector3(0,.019,0),Vector3(.093,.22,.06)]
 for i in chain.size()-1:
  pipe(self,"404650",chain[i],chain[i+1],.01)
  if detail: pipe(self,SILVER,chain[i]+Vector3.RIGHT*.004,chain[i+1]+Vector3.RIGHT*.004,.004)
 for j in 7:
  var ring=Vector3(.068+j*.005,.34,.54)
  var radius=.071-j*.0075
  pipe(self,"44494e",ring,ring+Vector3(.005,0,0),radius*1.72)
  if detail: sprocket_mesh(self,ring,radius,radius*.79,33-j*3)
 for pulley in [guide,tension]:
  pipe(self,DARK,pulley-Vector3.RIGHT*.009,pulley+Vector3.RIGHT*.009,.046)
  ball(self,SILVER,pulley.x+.01,pulley.y,pulley.z,.009,.014,.014)
 pipe(self,DARK,sprocket,guide,.024)
 pipe(self,"3b414d",guide,tension,.018)
 var axis=(joint-crank).normalized()
 var bidon=crank.lerp(joint,.35)+Vector3(0,-axis.z,axis.y)*(.053+width*.65)
 pipe(cyclist,"193f87",bidon,bidon+axis*.154,.073)
 pipe(cyclist,DARK,bidon+axis*.14,bidon+axis*.155,.075)
 pipe(cyclist,accent,bidon+axis*.155,bidon+axis*.177,.058)
 pipe(cyclist,DARK,bidon+axis*.177,bidon+axis*.19,.021)
 for side in [-1,1]:
  pipe(cyclist,DARK,bidon+Vector3.RIGHT*.039*side,bidon+Vector3.RIGHT*.039*side+axis*.103,.008)
  var decal=Label3D.new()
  decal.text="FB-BIKE"
  decal.font_size=42
  decal.pixel_size=.00168 if aero else .00078
  decal.outline_size=4
  decal.modulate=Color.WHITE
  decal.outline_modulate=Color("0e9f6e")
  decal.position=crank.lerp(joint,.513 if aero else .61)+Vector3(width*.484*side,0,0)
  decal.rotation=Vector3(0,side*PI/2,side*atan2(axis.y,-axis.z))
  add_child(decal)
 if tt:
  var bar=Vector3(0,.785,-.467)
  pipe(self,DARK,Vector3(0,bar.y,head.z+.016) if detail else head,bar,.037)
  pipe(self,DARK,bar-Vector3.RIGHT*.206,bar+Vector3.RIGHT*.206,.031)
  pipe(self,"30353c",bar-Vector3.RIGHT*.024,bar+Vector3.RIGHT*.024,.046)
 else:
  preload("kit/cockpit.gd").build(self,head,detail)
 for s in [-1,1]:
  # Wrist and palm are separate: the palm rests on the rubber hood,
  # while the fingertips wrap over the pivot, leaving the blade clear.
  var wrist=Vector3(s*.088,.971,-.729) if tt else Vector3(s*.207,.943,-.511)
  var hand=wrist if tt else Vector3(s*.207,.929,-.557)
  if tt: extensions(s,hand)
  ball(cyclist,skin,hand.x,hand.y+.019,hand.z,.082,.052,.098).rotation.x=.28
  ball(cyclist,skin,hand.x-.031*s,hand.y+.002,hand.z-.005,.024,.044,.052).rotation.x=.34
  ball(cyclist,kit,hand.x,hand.y+.036,hand.z+.018,.081,.033,.074).rotation.x=.36
  for finger in 4:
   var tip=hand+Vector3((finger-1.5)*.016,0,(-.048 if tt else -.057)+.003*absf(finger-1.5))
   ball(cyclist,skin,tip.x,hand.y+.005,tip.z,.015,.048,.021).rotation.x=-.26
   ball(cyclist,skin,tip.x,hand.y-.015,tip.z+.009,.014,.017,.027).rotation.x=.47
  var winter=cut==3
  arms.append([s,wrist,make_limb(false,kit,accent,winter)])
  finishes[4].append(arms.back()[2])
  var shoe=group(cyclist)
  var upper=[WHITE,DARK,WHITE,SILVER,WHITE,WHITE][e[2]]
  paintable(tailored(shoe,"upper",upper,[
   [0,.83,2.51,-.14],[.13,.97,2.46,-.15],[.36,1.,2.34,-.13],
   [.54,.94,2.18,.01],[.72,.84,1.93,.19],[.88,.8,1.48,.37],
   [1,.76,1.15,.51]],Vector3(0,.008,-.021),Vector3(.108,.096,.106)),2)
  # The sock overlaps the articulated shin and sits inside the heel cup.
  ball(shoe,"f6f7fa",0,.055,.034,.064,.091,.077)
  paintable(tailored(shoe,"collar",upper,[
   [0,.99,1.16,0],[.65,1.,1.16,0],[1,.91,1.15,0]],
   Vector3(0,.054,.033),Vector3(.083,.012,.082)),2)
  tailored(shoe,"sole","20232a",[
   [0,.35,1.43,0],[.05,.78,.821,-.14],[.16,.986,.49,-.13],
   [.31,1.,.38,-.05],[.6,.775,.49,0],[.81,.853,.52,.028],
   [.95,.671,.64,.04],[1,.21,1.6,.03]],Vector3(0,-.039,-.041),Vector3(.107,.263,.041)).rotation.x=PI/2
  box(shoe,"4a505b",0,-.052,-.043,.067,.014,.056)
  var pedal_unit=group(self)
  box(pedal_unit,"252a31",0,-.004,0,.074,.016,.059)
  pipe(pedal_unit,"7b8086",Vector3(-.037,0,0),Vector3(.037,0,0),.022)
  ball(pedal_unit,"363a40",0,0,0,.036,.034,.036)
  var trim=accent if e[2]==2 else ("8794a2" if e[2]==1 else DARK)
  tailored(shoe,"heel",DARK,[
   [0,.83,.62,0],[.32,1.,.73,0],[.72,.92,.61,.06],[1,.77,.44,.12]],
   Vector3(0,-.009,.045),Vector3(.099,.059,.11))
  for j in (5 if e[2]==4 else 2):
   var z=-.04-j*(.012 if e[2]==4 else .033)
   var y=.049+(z+.04)*.51
   var strap=.005 if e[2]==4 else .017
   box(shoe,trim,0,y,z,.073,.007,strap).rotation.x=-.47
   for side in [-1,1]:
    pipe(shoe,trim,Vector3(side*.035,y,z),Vector3(side*.051,.002,z+.011),.005,strap/.005)
  if detail:
   for side in [-1,1]:
    pipe(shoe,trim,Vector3(side*.048,-.023,.052),Vector3(side*.054,.008,-.011),.007)
    pipe(shoe,trim,Vector3(side*.054,.008,-.011),Vector3(side*.053,-.015,-.029),.007)
  if e[2]==5:
   for j in 2:
    var dial=Vector3(s*.047,.029-j*.016,-.035-j*.041)
    pipe(shoe,DARK,dial,dial+Vector3.RIGHT*s*.009,.029)
    pipe(shoe,SILVER,dial+Vector3.RIGHT*s*.009,dial+Vector3.RIGHT*s*.011,.019)
  if detail:
   for j in 4:
    ball(shoe,"485466",s*.053,-.01,-.064-j*.012,.004,.006,.006)
  legs.append([s,shoe,make_limb(true,"101421",accent,winter),pipe(self,"282b32",crank,Vector3.ZERO,.029),pedal_unit])
  var wing=group(body,Vector3(.15*s,.38,.1))
  wings.append(wing)
  for j in 9:
   ball(wing,WHITE,s*(.63-j*.044),.2-j*.053,.09,.16,1.42-j*.09,.073).rotation.z=-s*(1.12+j*.077)
 for c in 5:
  var key="%d-%d"%[c,e[c]]
  if designs.has(key): apply_finish(c,designs[key])
 animate(0,0,0,0,false,false)
func batch_bike():
 batch_rigid(self,[legs[0][3],legs[1][3]])

func pose_head(tuck):
 # Cancel torso stretch before rotating the skull so height cannot shear the face.
 var head_angle=-body.rotation.x*(1. if portrait else .77)
 # Extend the neck in the tuck so the head stays above the shoulders.
 if not portrait: body.get_node("Head").position.z=-.052+tuck*(.046 if tt else .026)
 body.get_node("Head").basis=Basis.from_scale(Vector3(1.,1./size_factor,1.))*Basis(Vector3.RIGHT,head_angle)

func animate(dt,speed,tuck,lean,tired,fly,watts=330.):
 var cadence=clampf(7.43+speed*.052,7.65,10.36)
 phase+=dt*cadence*smoothstep(0.,75.,watts)*(.83 if tired else 1.)
 spider.rotation.x=-phase
 for w in wheels: w.rotation.x-=dt*speed/1.224
 var drive=smoothstep(0.,380.,watts)*(1.-.7*tuck) if speed>0. else 0.
 var stroke=sin(phase)*drive
 rotation.z=lerpf(rotation.z,lean+.057*stroke,minf(1,dt*11))
 body.position=pelvis+Vector3(.009*sin(phase)+.012*stroke,(.003+.003*drive)*cos(2*phase),0)
 body.scale.y=size_factor
 body.rotation.y=.065*stroke-.35*lean
 body.rotation.z=-.048*stroke-.48*lean
 body.rotation.x=-(1.25 if tt else 1.145)-tuck*(.14 if tt else .23)-(.07 if tired else 0.)
 pose_head(tuck)
 for i in 2:
  var leg=legs[i]
  var s=leg[0]
  wings[i].visible=fly
  wings[i].rotation.z=s*.31*sin(phase)
  leg[1].rotation.x=-.205+.14*s*cos(phase)+.025*s*sin(phase)
  var pedal=Vector3(s*.116,.31+s*.17*sin(phase),.06+s*.17*cos(phase))
  var foot=pedal-leg[1].quaternion*CLEAT
  leg[4].position=pedal
  leg[4].rotation.x=leg[1].rotation.x
  leg[1].position=foot
  var ankle=leg[1].transform*ANKLE
  var hip=body.position+Vector3(.091*s,0,0)
  var line=ankle-hip
  var forward=Vector3(0,-line.z,line.y).normalized()
  var knee=(ankle+hip)*.5+forward*sqrt(maxf(0.,LEG_SEGMENT*LEG_SEGMENT-line.length_squared()*.25))
  pose(leg[2],hip,knee,ankle)
  rod(leg[3],Vector3(s*.104,.31,.06),pedal,.027)
  var arm=arms[i]
  var shoulder=body.transform*Vector3(.148*s*build,.423,.023)
  var elbow=Vector3(s*.096,.926,-.458)
  if not tt:
   # Solve the two bone lengths in the plane of the grip, with a little flare.
   var reach=arm[1]-shoulder
   var along=.5+(.325*.325-.275*.275)/(2.*reach.length_squared())
   var flex=sqrt(maxf(0.,.325*.325-reach.length_squared()*along*along))
   var direction=Vector3(.045*s,reach.z,-reach.y).slide(reach.normalized()).normalized()
   elbow=shoulder+reach*along+direction*flex
  pose(arm[2],shoulder,elbow,arm[1])

# Rings run from hip or shoulder to the distal joint in local +Y.
static var contours={}
func contour(parent,id,colour,profile):
 if not contours.has(id):
  var surface=SurfaceTool.new()
  surface.begin(Mesh.PRIMITIVE_TRIANGLES)
  var sides=24
  for i in profile.size():
   var ring=profile[i]
   for j in sides:
    var a=TAU*j/sides
    var radius=ring[1]*.5
    surface.set_uv(Vector2(float(j)/sides,ring[0]))
    var v=Vector3(cos(a)*radius,ring[0]-.5,sin(a)*radius*ring[2]+ring[3])
    surface.add_vertex(v)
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
func make_limb(is_leg,colour,accent,winter):
 # Continuous loft from hip to ankle or shoulder to wrist. A narrow
 # transition around t=.5 rotates the cross sections with both bones.
 var profile=[
  [0,.28,1,0],[.025,.84,1,0],[.075,1.,1.04,0],[.13,1.05,1.11,0],
  [.21,1.,1.1,0],[.29,.91,1.16,0],[.375,.77,1.18,0],[.39,.72,1.16,0],
  [.445,.62,1.14,0],[.47,.626,1.12,0],[.486,.64,1.13,0],[.50,.651,1.15,0],[.514,.641,1.139,0],[.53,.61,1.12,0],
  [.568,.55,1.09,0],[.62,.602,1.23,.035],[.67,.62,1.29,.05],
  [.72,.56,1.31,.043],[.78,.44,1.3,.019],[.84,.37,1.23,.006],
  [.912,.354,1.26,0],[.96,.374,1.19,0],[.987,.392,1.14,0],[1,.344,1.13,0]] if is_leg else [
  [0,.39,1,0],[.04,.98,1,0],[.10,1.12,1,0],[.16,1.07,1.01,0],
  [.22,.97,1.04,0],[.3,.956,1.06,0],[.38,.83,1.11,0],
  [.39,.80,1.07,0],[.46,.67,1,0],[.50,.72,1.08,0],[.54,.71,1.,0],
  [.622,.80,1.12,0],[.68,.754,1.06,0],[.76,.66,1,0],[.85,.54,.99,0],
  [.91,.49,1,0],[.94,.548,1.,0],[1,.53,1.15,0]]
 var n=contour(cyclist,"leg" if is_leg else "arm",colour,profile)
 n.custom_aabb=AABB(Vector3(-.6,0,-1),Vector3(1.2,2,2))
 var shader=ShaderMaterial.new()
 shader.shader=preload("kit/racer.gdshader")
 shader.set_shader_parameter("leg",is_leg)
 shader.set_shader_parameter("long_kit",winter)
 shader.set_shader_parameter("sleeve",[.29,.34,.405,.48,.455,.32][cut])
 shader.set_shader_parameter("fit",[1.,1.04,.98,1.08,.96,1.13][cut])
 shader.set_shader_parameter("skin",Color(skin))
 shader.set_shader_parameter("fabric",Color(colour))
 shader.set_shader_parameter("trim",Color(accent))
 shader.set_shader_parameter("width",build)
 n.material_override=shader
 return shader
func pose(mat,a,b,c):
 mat.set_shader_parameter("root_joint",a)
 mat.set_shader_parameter("bend",b)
 mat.set_shader_parameter("tip",c)
func tailored(parent,id,colour,profile,at,dimensions):
 var n=contour(parent,id,colour,profile)
 n.position=at
 n.scale=dimensions
 return n
func dress(e,a,kit,accent,indoor):
 var bib="101421"
 # Offset each section along the spine. A single tilted straight tube
 # leaves a hollow above the pelvis and a hard ridge at the shoulders.
 var profile=[
  [0,.57,.72,0],[.052,.83,.76,0],[.13,.862,.76,0],[.21,.812,.73,.01],
  [.25,.806,.749,.012],[.275,.813,.731,.013],[.31,.796,.73,.019],
  [.38,.783,.748,.022],[.47,.823,.732,.03],[.56,.885,.72,.036],
  [.65,.944,.69,.041],[.73,.973,.69,.046],[.78,1.,.658,.05],
  [.83,.967,.629,.055],[.877,.846,.62,.053],[.93,.568,.751,.027],
  [1,.392,1.,.005]]
 if not portrait:
  # Sagittal limits in metres, relative to the hip-to-neck axis.
  var back=[.075,.104,.131,.154,.163,.168,.174,.181,.185,.182,.174,.162,.151,.137,.119,.095,.070]
  var front=[-.084,-.116,-.126,-.117,-.111,-.108,-.106,-.105,-.106,-.111,-.117,-.12,-.12,-.115,-.106,-.092,-.077]
  for i in profile.size():
   var ring=profile[i]
   ring[2]=(back[i]-front[i])/(.397*ring[1])
   ring[3]=(back[i]+front[i])/(2.*.397)
 var torso=tailored(body,"race-fit" if portrait else "road-fit",kit,profile,Vector3(0,.239,0),Vector3(.406*build,.61,.397))
 torso.scale.x*=[1.,1.035,.967,1.065,.95,1.12][cut]
 torso.scale.z*=[1.,1.03,.96,1.08,.945,1.12][cut]
 var weave=ShaderMaterial.new()
 weave.shader=preload("kit/jersey.gdshader")
 weave.set_shader_parameter("skinsuit",cut in [2,4])
 weave.set_shader_parameter("cloth",Color(kit))
 weave.set_shader_parameter("trim",Color(accent))
 torso.material_override=weave
 finishes[4].append(weave)
 tailored(body,"bib shorts",bib,[
  [0,.38,.9,0],[.09,.72,.95,0],[.26,.934,.96,.04],[.45,1.,.959,.047],
  [.62,.98,.963,.036],[.83,.916,.879,.018],[1,.81,.82,.014]],
  Vector3(0,.01,0),Vector3(.326*build,.238,.278))
 weave.set_shader_parameter("badge",preload("res://assets/fb-bike.png"))
 var neck_width=.096 if female else .112
 var neck=tailored(body,"neck",skin,[
  [0,1.18,1.,0],[.25,1.14,1.04,-.03],[.38,.99,1.05,-.09],
  [.55,.95,1.11,-.14],[.75,.9,1.13,-.17],[1.,.68,1.07,-.19]],
  Vector3(0,.588,-.005),Vector3(neck_width,.18,.107))
 var neck_mat=ShaderMaterial.new()
 neck_mat.shader=preload("kit/neck.gdshader")
 neck_mat.set_shader_parameter("complexion",Color(skin))
 neck.material_override=neck_mat
 paintable(pipe(body,kit,Vector3(0,.513,0),Vector3(0,.551,0),.171 if portrait else .144),4)
 var skull=group(body,Vector3(0,.694,-.029) if portrait else Vector3(0,.666,-.052))
 skull.name="Head"
 var face=MeshInstance3D.new()
 face.name="Face"
 face.mesh=preload("kit/head.gd").mesh(female)
 face.scale.x=.95+.05*a[1]
 skull.add_child(face)
 var hair=["251b18","603921","ae7542","9b4726","807e81"][a[2]]
 var complexion=ShaderMaterial.new()
 complexion.shader=preload("kit/skin.gdshader")
 complexion.set_shader_parameter("complexion",Color(skin))
 complexion.set_shader_parameter("female",female)
 complexion.set_shader_parameter("hair",Color(hair))
 complexion.set_shader_parameter("hair_length",a[3])
 complexion.set_shader_parameter("style",a[4])
 face.material_override=complexion
 if portrait and female and a[3]>1:
  var waves=MeshInstance3D.new()
  waves.name="Waves"
  waves.mesh=preload("kit/head.gd").waves(a[3],a[4])
  waves.scale.x=face.scale.x
  var strands=ShaderMaterial.new()
  strands.shader=preload("kit/waves.gdshader")
  strands.set_shader_parameter("hair",Color(hair))
  waves.material_override=strands
  skull.add_child(waves)
 elif a[3]>1:
  var length=.085+.061*(a[3]-2)
  var tail=tailored(skull,"ponytail",hair,[
   [0,.16,.9,.09],[.15,.66,.85,.06],[.44,.85,.89,0],
   [.74,1.,.91,-.07],[.89,.52,.9,-.08],[1.,.41,.84,-.05]],
   Vector3(0,-.005-length*.5,.091),Vector3(.048+.011*a[4],length,.059))
  tail.rotation.x=-.22
  pipe(skull,"21212b",Vector3(0,-.036,.094),Vector3(0,-.028,.092),.038)
 for s in [-1,1]:
  var ear=MeshInstance3D.new()
  ear.mesh=preload("kit/head.gd").ear()
  ear.position=Vector3(s*(.069+.0035*(a[1]-1)-(.002 if female else 0.)),-.021,.001)
  ear.scale.x=s
  ear.rotation=Vector3(.19,s*.4,-s*.18)
  ear.material_override=materials[skin]
  skull.add_child(ear)
 if portrait: return
 var lens=a[7] if a.size()>7 else 0
 var integrated=e[3]==R.CRONO_HELMET
 var frame=["dfb459" if lens!=3 else "1a1b22","17191e","292930","f6f7fa","17171c"][glasses_model]
 for s in [-1,1]:
  var jaw=s*face.scale.x*(.94 if female else 1.)
  var joint=Vector3(jaw*.072,-.056,-.031)
  pipe(skull,bib,Vector3(s*.083,.045,-.04),joint,.008)
  var behind=Vector3(jaw*.072,-.046,.024)
  pipe(skull,bib,Vector3(jaw*.079,.032,.053),behind,.008)
  pipe(skull,bib,behind,joint,.008)
  var buckle=Vector3(jaw*.056,-.087 if female else -.09,-.042)
  pipe(skull,bib,joint,buckle,.009)
  pipe(skull,bib,buckle,Vector3(jaw*.02,-.102 if female else -.108,-.052),.01)
  ball(skull,"42444a",joint.x,joint.y,joint.z,.014,.017,.014)
  if not integrated:
   var wire=glasses_model==0
   var hinge=Vector3(s*.088,.015,-.068)
   var temple=Vector3(s*.086,.012,-.019)
   var width=.0024 if wire else (.016 if glasses_model==1 else .011)
   pipe(skull,frame,hinge,temple,width)
   pipe(skull,"18191d" if wire else frame,temple,Vector3(s*.079,.005,.029),.004 if wire else .007)
   if glasses_model>=2:
    var temple_trim=["","","8b9297","20232a","da3228"][glasses_model]
    pipe(skull,temple_trim,hinge.lerp(temple,.27),hinge.lerp(temple,.48),width+.001)
 var visor
 if integrated:
  visor=tailored(skull,"visor","0c3953",[
   [0,.7,.54,-.055],[.12,.88,.68,-.022],[.58,1.,.727,0],
   [.92,1.,.746,0],[1,.94,.73,.004]],Vector3(0,-.002,-.07),Vector3(.229,.098,.224))
  visor.name="IntegratedVisor"
 else:
  visor=MeshInstance3D.new()
  visor.mesh=glasses_surface()
  visor.name="Glasses"
  skull.add_child(visor)
 var glass=ShaderMaterial.new()
 glass.shader=preload("kit/lens.gdshader")
 glass.set_shader_parameter("model",-1 if integrated else glasses_model)
 glass.set_shader_parameter("rim",Color(frame))
 glass.set_shader_parameter("original",not integrated and lens==5)
 glass.set_shader_parameter("dye",Color("415461" if integrated else ["148cc4","ff8312","e41244","424759","04c48b","ffffff"][lens]))
 glass.set_shader_parameter("surroundings",preload("res://assets/garage.png") if indoor else preload("res://assets/tuscany.png"))
 visor.material_override=glass
 var fit=face.scale.x*(.977 if female else 1.)
 if integrated: visor.scale*=Vector3(.88*fit,.89,.91)
 helmet(skull,e[3],fit)
# Curved optical surface shared across riders. The lens shader cuts the outline.
static var eyewear_mesh
static func glasses_surface():
 if eyewear_mesh: return eyewear_mesh
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in 65:
  var x=i/32.-1.
  for y in [-1.,1.]:
   st.set_normal(Vector3(1.46*x,.16*y,-1).normalized())
   st.set_uv(Vector2(x,y))
   st.add_vertex(Vector3(.092*x,.003+.038*y,-.136+.069*x*x))
  if i:
   var j=2*i
   for k in [j-2,j,j-1,j-1,j,j+1]: st.add_index(k)
 eyewear_mesh=st.commit()
 return eyewear_mesh

const Helmet=preload("kit/helmet.gd")
func helmet(skull,model,fit):
 var shell=group(skull)
 shell.name="Helmet"
 shell.scale=Vector3(.825*fit,.855,.87)
 var foam=box(shell,"11141b",0,0,0,1,1,1)
 foam.mesh=Helmet.mesh(model,true)
 var cover=box(shell,WHITE,0,0,0,1,1,1)
 cover.mesh=Helmet.mesh(model,false)
 var coat=ShaderMaterial.new()
 coat.shader=preload("kit/helmet.gdshader")
 coat.set_shader_parameter("original",Color(R.original(3,model)[0]))
 coat.set_shader_parameter("model",model)
 cover.material_override=coat
 finishes[3].append(coat)
 if model!=R.CRONO_HELMET:
  # Retention cradle follows the skull just below the shell.
  for side in [-1,1]:
   pipe(shell,"202630",Vector3(side*.072,.014,.082),Vector3(side*.046,-.016,.12),.011)
   pipe(shell,"202630",Vector3(side*.046,-.016,.12),Vector3(0,-.019,.134),.011)
  ball(shell,"10151d",0,-.019,.134,.036,.034,.013)
  ball(shell,"68727b",0,-.019,.14,.023,.022,.005)

# Per-rider materials keep previews independent of the purchased finish.
var finishes=[[],[],[],[],[]]
func paintable(n,c):
 var mat=ShaderMaterial.new()
 mat.shader=preload("kit/paint.gdshader")
 mat.set_shader_parameter("original",n.material_override.albedo_color)
 mat.set_shader_parameter("part",c)
 if c==1: mat.set_shader_parameter("rim_width",n.mesh.outer_radius-n.mesh.inner_radius)
 n.material_override=mat
 finishes[c].append(mat)
func apply_finish(c,design):
 var texture
 if design[2]==4:
  var img=Image.create_empty(8,8,false,Image.FORMAT_R8)
  for j in 64:
   img.set_pixel(j%8,int(j/8),Color.WHITE if design[3][j]=="1" else Color.BLACK)
  texture=ImageTexture.create_from_image(img)
 for mat in finishes[c]:
  mat.set_shader_parameter("base_ink",Color(design[0]))
  mat.set_shader_parameter("graphic_ink",Color(design[1]))
  mat.set_shader_parameter("motif",int(design[2]))
  if texture: mat.set_shader_parameter("stamp",texture)
