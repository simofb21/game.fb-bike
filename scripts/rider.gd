extends "res://scripts/art.gd"
var legs=[]
var arms=[]
var wheels=[]
var wings=[]
var body
var spider
var phase=.54
var tt=false
var size_factor=1.
var build=1.
var skin
var cut=0
func setup(e,a,detail=true,designs={}):
 var b=e[0]
 cut=R.KITS[e[4]][0]
 tt=b==9
 var kit="213449" if e[4]==0 else R.COLORS[e[4]]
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
  paintable(wheels.back().get_child(1),1)
  for j in [-1,1]:
   var axle=hub+Vector3(j*.057,0,0)
   if side>0:
    paintable(pipe(self,frame,axle,crank,.022),0)
    paintable(pipe(self,frame,axle,top,.019),0)
   else: paintable(pipe(self,frame,axle,head,.032,1+width*8),0)
 pipe(self,DARK,saddle,crank,.035)
 paintable(pipe(self,frame,top,crank,width),0)
 paintable(pipe(self,frame,head,crank,width,1.35),0)
 paintable(pipe(self,frame,top,head if b!=5 else head.lerp(crank,.42),width),0)
 ball(self,DARK,0,.92,saddle.z,.155,.066,.26)
 spider=group(self,crank+Vector3(.091,0,0))
 hoop(spider,"343943",Vector3.ZERO,.095,.019).scale.y=.38
 hoop(spider,SILVER,Vector3.ZERO,.096,.005)
 for j in 5:
  var bolt=Vector3(0,.08*sin(j*TAU/5),.08*cos(j*TAU/5))
  pipe(spider,DARK,Vector3.ZERO,bolt,.022)
  ball(spider,SILVER,.01,bolt.y,bolt.z,.008,.012,.012)
 if detail:
  for z in [-.54,.54]:
   box(self,DARK,-.057,.403,z+.032,.031,.064,.042).rotation.x=.47
  for s in [-1,1]:
   var cable=Vector3(.19*s,.9,-.53)
   for j in 8:
    var t=(j+1)/8.
    var end=Vector3(.19*s,.9,-.53).lerp(head.lerp(crank,.15),t)+Vector3(0,-.076,-.084)*sin(t*PI)
    pipe(self,"26282d",cable,end,.005)
    cable=end
  pipe(self,SILVER,top,top.lerp(saddle,.16),width+.008)
  pipe(self,DARK,head,head.lerp(Vector3(0,.905,-.49),.31),width+.01)
 var sprocket=Vector3(.093,.34,.54)
 var guide=sprocket+Vector3(0,-.074,.022)
 var tension=guide+Vector3(0,-.071,-.065)
 var chain=[Vector3(.093,.4,.06),sprocket+Vector3(0,.045,0),guide+Vector3(0,0,.019),tension-Vector3(0,.019,0),Vector3(.093,.22,.06)]
 for i in chain.size()-1:
  pipe(self,"404650",chain[i],chain[i+1],.01)
  if detail: pipe(self,SILVER,chain[i]+Vector3.RIGHT*.004,chain[i+1]+Vector3.RIGHT*.004,.004)
 for j in 7:
  var ring=Vector3(.068+j*.005,.34,.54)
  pipe(self,SILVER if j%2==0 else DARK,ring,ring+Vector3(.005,0,0),.14-j*.015)
 for pulley in [guide,tension]:
  pipe(self,DARK,pulley-Vector3.RIGHT*.009,pulley+Vector3.RIGHT*.009,.046)
  ball(self,SILVER,pulley.x+.01,pulley.y,pulley.z,.009,.014,.014)
 pipe(self,DARK,sprocket,guide,.024)
 pipe(self,"3b414d",guide,tension,.018)
 var axis=(head-crank).normalized()
 var bidon=crank.lerp(head,.35)+Vector3(0,-axis.z,axis.y)*(.053+width*.65)
 pipe(self,WHITE,bidon,bidon+axis*.154,.073)
 pipe(self,DARK,bidon+axis*.14,bidon+axis*.155,.075)
 pipe(self,accent,bidon+axis*.155,bidon+axis*.177,.058)
 pipe(self,DARK,bidon+axis*.177,bidon+axis*.19,.021)
 for side in [-1,1]:
  pipe(self,DARK,bidon+Vector3.RIGHT*.039*side,bidon+Vector3.RIGHT*.039*side+axis*.103,.008)
  var decal=Label3D.new()
  decal.text="FB-BIKE"
  decal.font_size=42
  decal.pixel_size=.00078
  decal.outline_size=4
  decal.modulate=Color(DARK if Color(frame).get_luminance()>.55 else WHITE)
  decal.outline_modulate=Color(WHITE if decal.modulate==Color(DARK) else DARK)
  decal.position=crank.lerp(head,.61)+Vector3(width*.52*side,0,0)
  decal.rotation=Vector3(0,side*PI/2,side*atan2(axis.y,-axis.z))
  add_child(decal)
 var bar=Vector3(0,.905,-.49)
 pipe(self,DARK,head,bar,.04)
 box(self,DARK,0,.905,-.49,.42,.032,.03)
 skin=["da9671","b87450","955639","673921","412419"][a[0]]
 size_factor=.94+a[5]*.06
 build=[.9,1.,1.16][a[6]]
 body=group(self)
 dress(e,a,kit,accent)
 for s in [-1,1]:
  var hand=Vector3(s*(.11 if tt else .2),.9,-.68 if tt else -.53)
  pipe(self,DARK,Vector3(s*.2,.905,-.49),hand,.037)
  pipe(self,DARK,hand,hand+Vector3(0,-.13,.05),.031)
  ball(self,DARK,hand.x,.9,hand.z,.079,.081,.11)
  ball(self,kit,hand.x,.923,hand.z,.081,.052,.098)
  for finger in 4:
   ball(self,skin,hand.x+(finger-1.5)*.016,.883,hand.z-.043,.015,.037,.021)
  pipe(self,SILVER,hand+Vector3(0,-.02,-.034),hand+Vector3(0,-.116,-.014),.012)
  var winter=cut==3
  arms.append([s,hand,make_limb(false,kit,accent,winter)])
  finishes[4].append(arms.back()[2])
  var drop=hand+Vector3(0,-.13,.05)
  for j in 6:
   var p1=float(j)*PI/6
   var p2=float(j+1)*PI/6
   pipe(self,DARK,drop+Vector3(0,.057*sin(p1),.057*cos(p1)),drop+Vector3(0,.057*sin(p2),.057*cos(p2)),.029)
  var shoe=group(self)
  var upper=[WHITE,DARK,WHITE,SILVER,WHITE,WHITE][e[2]]
  paintable(tailored(shoe,"upper",upper,[
   [0,.83,2.51,-.14],[.13,.97,2.46,-.15],[.36,1.,2.34,-.13],
   [.54,.94,2.13,-.07],[.72,.84,1.71,.04],[.94,.76,1.24,.15],
   [1,.62,1.17,.16]],Vector3(0,.008,-.021),Vector3(.108,.096,.106)),2)
  ball(shoe,DARK,0,-.041,-.036,.109,.029,.27)
  box(shoe,SILVER,0,-.056,-.043,.067,.012,.056)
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
  if e[2]==5: ball(shoe,SILVER,s*.046,.026,-.027,.023,.032,.032)
  if detail:
   for j in 4:
    ball(shoe,"485466",s*.053,-.01,-.064-j*.012,.004,.006,.006)
  legs.append([s,shoe,make_limb(true,"101421",accent,winter),pipe(self,SILVER,crank,Vector3.ZERO,.023)])
  var wing=group(body,Vector3(.15*s,.38,.1))
  wings.append(wing)
  for j in 9:
   ball(wing,WHITE,s*(.63-j*.044),.2-j*.053,.09,.16,1.42-j*.09,.073).rotation.z=-s*(1.12+j*.077)
 for c in 5:
  var key="%d-%d"%[c,e[c]]
  if designs.has(key): apply_finish(c,designs[key])
 animate(0,0,0,0,false,false)
func animate(dt,speed,tuck,lean,tired,fly):
 phase+=dt*(4.6+speed*.074)*(.73 if tired else 1.)
 spider.rotation.x=-phase
 for w in wheels: w.rotation.x-=dt*speed/1.224
 rotation.z=lerpf(rotation.z,lean,minf(1,dt*11))
 body.position=Vector3(.013*sin(phase),1.01+.006*cos(2*phase),.11 if tt else .19)
 body.scale.y=size_factor
 body.rotation.x=-(1.0 if tt else .885)-tuck*(.39 if tt else .50)-(.07 if tired else 0.)
 body.get_node("Head").rotation.x=-body.rotation.x*.77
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
  pose(leg[2],hip,knee,foot)
  leg[1].rotation.x=-.14+.14*s*cos(phase)
  rod(leg[3],Vector3(s*.104,.31,.06),foot-Vector3(0,.04,0),.027)
  var arm=arms[i]
  var shoulder=body.transform*Vector3(.158*s*build,.412,.009)
  var elbow=(shoulder+arm[1])*.5+Vector3(s*.048,-.066,.118+tuck*.11)
  pose(arm[2],shoulder,elbow,arm[1])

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
    surface.set_uv(Vector2(float(j)/sides,ring[0]))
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
func make_limb(is_leg,colour,accent,winter):
 # Continuous loft from hip to ankle or shoulder to wrist. A narrow
 # transition around t=.5 rotates the cross sections with both bones.
 var profile=[
  [0,.28,1,0],[.025,.84,1,0],[.075,1.,1.04,0],[.13,1.05,1.11,0],
  [.21,1.,1.1,0],[.29,.91,1.16,0],[.375,.77,1.18,0],[.39,.72,1.16,0],
  [.445,.62,1.14,0],[.47,.626,1.12,0],[.486,.64,1.13,0],[.50,.651,1.15,0],[.514,.641,1.139,0],[.53,.61,1.12,0],
  [.568,.55,1.09,0],[.62,.602,1.23,.035],[.67,.62,1.29,.05],
  [.72,.56,1.31,.043],[.78,.44,1.3,.019],[.84,.37,1.23,.006],
  [.912,.329,1.26,0],[.96,.367,1.18,0],[1,.34,1.11,0]] if is_leg else [
  [0,.39,1,0],[.04,.98,1,0],[.10,1.12,1,0],[.16,1.07,1.01,0],
  [.22,.97,1.04,0],[.3,.956,1.06,0],[.38,.83,1.11,0],
  [.39,.80,1.07,0],[.46,.67,1,0],[.50,.72,1.08,0],[.54,.71,1.,0],
  [.622,.80,1.12,0],[.68,.754,1.06,0],[.76,.66,1,0],[.85,.54,.99,0],
  [.91,.49,1,0],[.94,.548,1.,0],[1,.53,1.15,0]]
 var n=contour(self,"leg" if is_leg else "arm",colour,profile)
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
func dress(e,a,kit,accent):
 var bib="101421"
 var torso=tailored(body,"race-fit",kit,[
  [0,.57,.72,0],[.052,.83,.76,0],[.13,.862,.76,0],[.21,.812,.73,.01],
  [.25,.806,.749,.012],[.275,.813,.731,.013],[.31,.796,.73,.019],
  [.38,.783,.748,.022],[.47,.823,.732,.03],[.56,.885,.72,.036],
  [.65,.944,.69,.041],[.73,.973,.69,.046],[.78,1.,.658,.05],
  [.83,.967,.629,.055],[.877,.846,.62,.053],[.93,.568,.751,.027],
  [1,.392,1.,.005]],Vector3(0,.239,0),Vector3(.406*build,.61,.397))
 torso.scale.x*=[1.,1.035,.967,1.065,.95,1.12][cut]
 torso.scale.z*=[1.,1.03,.96,1.08,.945,1.12][cut]
 var weave=ShaderMaterial.new()
 weave.shader=preload("kit/jersey.gdshader")
 weave.set_shader_parameter("skinsuit",cut in [2,4])
 weave.set_shader_parameter("cloth",Color(kit))
 weave.set_shader_parameter("trim",Color(accent))
 torso.material_override=weave
 finishes[4].append(weave)
 ball(body,bib,0,.005,.006,.326*build,.233,.283)
 var patch=Label3D.new()
 jersey_logo=patch
 patch.text="FB"
 patch.font_size=42
 patch.pixel_size=.0022
 patch.modulate=Color("f1f6fc" if e[4] not in [1,11,12] else bib)
 patch.outline_size=0
 patch.position=Vector3(0,.36,.405*torso.scale.z)
 body.add_child(patch)
 var neck=Vector3(0,.585,.005)
 pipe(body,skin,Vector3(0,.514,.006),neck+Vector3(0,.049,-.028),.132)
 paintable(pipe(body,kit,Vector3(0,.513,0),Vector3(0,.551,0),.171),4)
 var skull=group(body,Vector3(0,.666,-.052))
 skull.name="Head"
 tailored(skull,"face",skin,[
  [0,.15,1,-.38],[.038,.43,1.09,-.328],[.103,.624,1.17,-.228],
  [.19,.794,1.16,-.122],[.31,.895,1.14,-.051],[.425,.976,1.12,0],
  [.51,.952,1.16,.037],[.62,.984,1.17,.029],[.737,.981,1.17,.023],
  [.845,.84,1.21,.013],[.945,.58,1.17,0],[1,.04,1,0]],
  Vector3(0,-.002,0),Vector3(.166+.009*a[1],.231,.194))
 ball(skull,skin,0,-.032,-.109,.035,.041,.045).rotation.x=.34
 ball(skull,"823e2b",0,-.065,-.113,.052,.006,.009)
 var hair=["251b18","603921","ae7542","9b4726","807e81"][a[2]]
 ball(skull,hair,0,.023,.064,.186,.166,.134)
 for i in a[3]+1:
  ball(skull,hair,0,-.027-i*.039,.109+i*.026,.057+.029*a[4],.083,.076)
 var lens=a[7] if a.size()>7 else 0
 var frame=[DARK,"ffbc48",WHITE,"9298a1","9fff9c"][lens]
 for s in [-1,1]:
  ball(skull,skin,s*.012,-.043,-.114,.019,.014,.021)
  ball(skull,"643932",s*.011,-.048,-.122,.008,.004,.006)
  ball(skull,skin,s*.086,-.013,.018,.026,.057,.032)
  ball(skull,"80412e",s*.098,-.012,.02,.004,.03,.013)
  pipe(skull,bib,Vector3(s*.088,.045,-.049),Vector3(s*.081,-.079,-.036),.009)
  pipe(skull,bib,Vector3(s*.095,.032,.054),Vector3(s*.081,-.079,-.036),.009)
  pipe(skull,bib,Vector3(s*.081,-.079,-.036),Vector3(s*.036,-.1,-.061),.01)
  pipe(skull,frame,Vector3(s*.092,.015,-.062),Vector3(s*.09,.016,.026),.012)
 # Wraparound, mirrored shield with an upper frame.
 var visor=tailored(skull,"visor","0c3953",[
  [0,.7,.54,-.055],[.12,.88,.68,-.022],[.58,1.,.727,0],
  [.92,1.,.746,0],[1,.94,.73,.004]],Vector3(0,.004,-.074),Vector3(.195,.056,.158))
 var glass=StandardMaterial3D.new()
 glass.albedo_color=Color(["148cc4","ff8312","e41244","424759","04c48b"][lens])
 glass.emission_enabled=true
 glass.emission=glass.albedo_color*.18
 glass.metallic=.61
 glass.roughness=.15
 glass.rim_enabled=true
 glass.rim=.6
 visor.material_override=glass
 ball(skull,frame,0,.033,-.074,.209,.017,.127)
 helmet(skull,e[3],accent)
func helmet(skull,model,trim):
 var shell=group(skull,Vector3(0,.065,.01))
 shell.rotation.x=-.114
 shell.scale.z=[1.,1.13,.948,1.02,1.47][model]
 var paint=["263143","bcc8d2","b63723","568614","7f94ac"][model]
 var band=tailored(shell,"helmet liner","080d18",[
  [0,.55,.72,.18],[.21,.85,.85,.103],[.32,.96,.966,.044],
  [.5,1.,1.,0],[.64,.961,.99,.006],[.77,.864,.921,0],
  [.88,.702,.92,0],[.97,.41,1.,0],[1,.03,1.,0]],
  Vector3(0,.012,.006),Vector3(.216,.135,.282))
 band.rotation.x=.15
 var count=[7,5,9,11,5][model]
 for j in count:
  var f=(j-(count-1)*.5)/(count*.5)
  var height=sqrt(1.-f*f)
  var blade=tailored(shell,"fin",paint if absf(f)<.75 else trim,[
   [0,.14,.49,0],[.08,.72,.675,0],[.18,.944,.883,0],
   [.384,1.,1.187,.012],[.67,.93,.97,.014],[.84,.74,.711,0],[1,.08,.23,-.032]],
   Vector3(f*.114,.007+.041*height,.009),Vector3(.207/count,.27*(.73+.27*height),.056*height+.016))
  blade.rotation.x=PI*.5+.09
  paintable(blade,3)
 for s in [-1,1]:
  var edge=ball(shell,paint,s*.091,.006,0,.046,.054,.21)
  edge.rotation.x=.15
  paintable(edge,3)
  ball(shell,"090e17",s*.109,.021,-.021,.009,.014,.113).rotation.x=.15
  ball(shell,WHITE,s*.058,.002,.119,.052,.011,.009).rotation.y=s*.48
  ball(shell,trim,s*.114,.006,.023,.004,.009,.083).rotation.x=.15

# Per-rider materials keep previews independent of the purchased finish.
var finishes=[[],[],[],[],[]]
var jersey_logo
func paintable(n,c):
 var mat=ShaderMaterial.new()
 mat.shader=preload("kit/paint.gdshader")
 mat.set_shader_parameter("original",n.material_override.albedo_color)
 mat.set_shader_parameter("part",c)
 if c==1: mat.set_shader_parameter("rim_width",n.mesh.outer_radius-n.mesh.inner_radius)
 n.material_override=mat
 finishes[c].append(mat)
func apply_finish(c,design):
 if c==4: jersey_logo.visible=design[2]!=4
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
