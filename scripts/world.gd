extends "res://scripts/art.gd"
const Race=preload("res://scripts/race.gd")
const Rider=preload("res://scripts/rider.gd")
var segments=[]
var pool={}
var active={}
var visible_items={}
var rng=RandomNumberGenerator.new()
var asphalt
var quality=1
var landscape
var foliage
var leaves
var distant_leaves
var verge
var team
var soil=[]
var terrain=[]
var fields=[]
var last_section=null
var last_quality=-1
var skyline
var finish_line
var last_palette=-1.

func setup():
 while not team: prepare_step()

# Build one section at a time so WebGL can process input between sections.
func prepare_step():
 if not asphalt:
  prepare_materials()
 elif segments.size()<14:
  prepare_segment(segments.size())
 elif not team:
  prepare_team()

func prepare_materials():
 asphalt=ShaderMaterial.new()
 asphalt.shader=preload("kit/road.gdshader")
 var grain=FastNoiseLite.new()
 grain.seed=8707
 grain.frequency=.29
 grain.fractal_octaves=3
 var image=grain.get_seamless_image(256,256)
 image.generate_mipmaps()
 asphalt.set_shader_parameter("gravel",ImageTexture.create_from_image(image))
 terrain=[
  ["#175996","#b1d5e9","#77854d","#a8cee3","#998653","#b9a065","#738048","#8b8b4b","#988552","#899357","#263238"],
  ["#476d9a","#c0d5e3","#82905c","#b5cad5","#8d8052","#aa9a63","#78794c","#938759","#9c8b58","#888b53","#424548"],
  ["#245f84","#bfd7e2","#586d62","#a9c5cf","#65734e","#7a885b","#566e4e","#777e56","#8a8959","#657c50","#242b32"],
  ["#b4c9d8","#e5edf0","#cbd7de","#d8e4e9","#d3dce2","#c3d1d9","#dce4e7","#b9c9d1","#e0e5e6","#c9d6dc","#77838c"],
  ["#315f76","#c4d2c8","#415443","#9eaea3","#687b47","#71824d","#435e3c","#72844a","#657946","#859155","#28322d"],
  ["#172b4d","#8196b5","#273448","#526884","#3a5139","#45583c","#304b35","#566444","#47583a","#364b32","#15191e"]
 ]
 finish_line=group(self)
 finish_line.visible=false
 for side in [-1,1]: box(finish_line,ACCENT,side*4.85,2.,0,.18,4.,.18)
 for i in 16:
  for j in 2: box(finish_line,WHITE if (i+j)%2 else DARK,(i-7.5)*.62,4.+j*.55,0,.62,.55,.18)
 batch_rigid(finish_line)
 skyline=build_ridge()
 rng.seed=528
 leaves=canopy()
 distant_leaves=canopy(true)
 verge=grass()

func prepare_segment(i):
 var seg=group(self)
 segments.append(seg)
 for j in 4:
  var slab=group(seg)
  box(slab,"595959",0,-.093,0,11.4,.18,5.01).material_override=asphalt
 for s in [-1,1]:
  for j in 3:
   var tuft=ball(seg,["948344","887539","a59550"][j],s*(6.09+j*.71),-.08,-.2,1.,1.,1.)
   tuft.mesh=verge
   tuft.rotation.y=PI if (i+j)%2 else 0.
  for j in 14:
   var bush_x=rng.randf_range(6.7,9.1)*s
   if rng.randf()<.52:
    ball(seg,"58662d",bush_x,.07,rng.randf_range(-10,10),1.6,rng.randf_range(.62,1.8),2.2).mesh=leaves
  if (i+s)%3==0:
   for row in 6:
    var x=s*(10.3+row*2.35)
    for post in 5:
     box(seg,"776549",x,.34,post*4.8-9.6,.096,1.52,.096)
    for vine in 9:
     ball(seg,"6f792f",x,.62,vine*2.2-8.8,.89,1.27,2.77).mesh=leaves
  for j in 6:
   var tree=group(seg,Vector3(s*rng.randf_range(6.7,30),-.41,rng.randf_range(-10,10)))
   var h=rng.randf_range(3.,8.)
   pipe(tree,"584439",Vector3.ZERO,Vector3.UP*h*.62,.19+h*.019)
   if j%2:
    for tier in 3:
     var size=1.48-.39*tier
     ball(tree,"374732",0,h*(.42+.226*tier),0,size,h*.513,size).mesh=leaves
   else:
    for k in 5:
     var end=Vector3(sin(k*2.4)*1.23,h*(.57+.061*k),cos(k*2.4)*1.28)
     pipe(tree,"49382a",Vector3.UP*h*.285,end,.139)
     ball(tree,["49512a","646e3a","464e2b","697442","78804a"][k],end.x,end.y,end.z,3.38,2.77,3.04).mesh=leaves
  if (i+s)%5==0:
   var farm=group(seg,Vector3(26*s,0,0))
   box(farm,"e8ce9a",0,2,0,8,5,11)
   box(farm,"a58a69",0,.05,0,8.15,.85,11.12)
   box(farm,"654a35",0,4.41,0,8.68,.19,11.61)
   for k in [-1,1]:
    box(farm,"9e4832",2.15*k,5,0,4.7,.32,11.8).rotation.z=-k*.29
    for j in 24:
     box(farm,"8c4838",2.15*k,5.165,j*.49-5.67,4.69,.046,.09).rotation.z=-k*.29
    for z in [-4,0,4]:
     for y in [1.18,3.24]:
      var window=group(farm,Vector3(4*k,y,z))
      window.rotation.y=k*PI/2
      farmhouse_window(window)
    for x in [-2,2]:
     var window=group(farm,Vector3(x,3.24,5.5*k))
     window.rotation.y=PI if k<0 else 0
     farmhouse_window(window)
    box(farm,"49372b",0,.9,5.51*k,1.59,2.48,.13)
   box(farm,"cfb393",2,5.5,3,.75,2,.75)
   box(farm,"74412e",2,6.53,3,.97,.18,.97)
  for z in [-8,0,8]:
   box(seg,WHITE,5.23*s,.32,z,.13,.93,.15)
   box(seg,"b23429",5.23*s,.68,z,.14,.15,.16)
  if i%3==0:
   for edge in [-1,1]:
    box(seg,"888e90",5.23*s,.49+edge*.074,0,.055,.16,20.).rotation.z=edge*s*.48
    box(seg,"c1c6c6",5.18*s,.49+edge*.15,0,.065,.028,20.)
   for j in 5:
    box(seg,"656665",s*5.31,.24,j*4-8,.09,.63,.1)
 if i%4==0: warning_sign(seg)
 batch(seg)
 # Ground follows the same recycled section as the trees, including pitch.
 for side in [-1,1]:
  var field=box(seg,"998653",side*38,-.64,0,70,1.04,21.)
  if soil.size()<6:
   var surface=landscape.duplicate()
   surface.set_shader_parameter("ground",true)
   soil.append(surface)
  field.material_override=soil[fields.size()%6]
  fields.append(field)

func prepare_team():
 team=vehicle(2,ACCENT)
 for s in [-1,1]:
  box(team,DARK,s*.46,1.59,0,.06,.12,2.5)
  for j in [-1,1]: wheel(team,j*.54,1,false).position=Vector3(s*.46,1.98,j*.54)
 batch_rigid(team)
 team.visible=false
func farmhouse_window(w):
 box(w,"e1d5b9",0,0,.03,1.23,1.57,.14)
 box(w,"283333",0,0,.11,1.05,1.39,.06)
 box(w,"ae946b",0,0,.15,.057,1.4,.04)
 box(w,"c5b696",0,-.8,.12,1.35,.1,.33)
 for side in [-1,1]:
  box(w,"394435",side*.84,0,.09,.49,1.45,.12).rotation.y=-side*.16

func warning_sign(seg):
 pipe(seg,SILVER,Vector3(5.6,0,-6),Vector3(5.6,2.3,-6),.077)
 for k in 2:
  pipe(seg,"b9342a" if not k else WHITE,Vector3(5.6,2.3,-6+k*.04),Vector3(5.6,2.3,-5.95+k*.04),.83-k*.17)
 box(seg,DARK,5.6,2.36,-5.87,.069,.29,.04)
 box(seg,DARK,5.6,2.12,-5.87,.073,.075,.04)
func point(d,origin,x=0.):
 return Vector3(Race.center(d)-Race.center(origin)+x,0.,origin-d)
func set_tilt(angle):
 rotation.x=angle
 asphalt.set_shader_parameter("road_axis",basis.z)
func road(m,phase):
 var key=floori(phase)
 var blend=phase-key
 if last_palette!=key+blend:
  last_palette=key+blend
  var current=posmod(key,terrain.size())
  var following=posmod(key+1,terrain.size())
  var heights=[12.,24.,62.,73.,19.,15.]
  skyline.scale.y=lerpf(heights[current],heights[following],blend)
  var alpine=smoothstep(25.,60.,skyline.scale.y)
  var hills=Color("658057").lerp(Color("acc2d8"),alpine)
  skyline.material_override.albedo_color=hills
  skyline.material_override.emission_enabled=true
  skyline.material_override.emission=Color("527080").lerp(Color("1d3043"),float(current==5)*(1.-blend)+float(following==5)*blend)
  var biome=terrain[current]
  var next_biome=terrain[following]
  asphalt.set_shader_parameter("biome_tint",Color(biome[10]).lerp(Color(next_biome[10]),blend))
  for i in soil.size():
   var gradient=Color(biome[4+i]).lerp(Color(next_biome[4+i]),blend)
   soil[i].set_shader_parameter("soil_color",gradient)
 asphalt.set_shader_parameter("distance_offset",fposmod(m,280.))
 skyline.position.x=-Race.center(m)*.65-12.*sin(m*.003)
 var first=floori(m/20)-1
 var rebuild=first!=last_section or quality!=last_quality
 last_section=first
 last_quality=quality
 var origin=point(m,0.)
 for i in 14:
  var d=(first+i)*20.
  var seg=segments[posmod(first+i,14)]
  if not rebuild:
   if seg.visible: seg.position=seg.get_meta("anchor")-origin
   continue
  seg.visible=i<8+quality*3
  if not seg.visible: continue
  for child in seg.get_children():
   if child is MultiMeshInstance3D:
    child.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if quality==2 and i<4 and child.name!="Grass" else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  var near=quality>0 and i<(3 if quality==1 else 5)
  seg.get_node("Grass").visible=quality>0 and i<2+quality
  var trees=seg.get_node("Trees").multimesh
  var level=leaves if near else distant_leaves
  if trees.mesh!=level: trees.mesh=level
  var anchor=point(d,0.)
  seg.set_meta("anchor",anchor)
  seg.position=anchor-origin
  for j in 4:
   var slab=seg.get_child(j)
   var z=d+j*5-7.5
   var delta=point(z+2.5,d)-point(z-2.5,d)
   slab.transform=Transform3D(Basis(Vector3.RIGHT,Vector3.UP,-delta/5),point(z,d))
# Successive sections run from the front bumper to the tailgate.
func bodywork(g,colour,sections,glass=false):
 var surface=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var perimeter=[[-.82,0],[.82,0],[.97,.07],[1.,.32],[.992,.69],[.945,.83],[.84,.96],[.58,1.],[-.58,1.],[-.84,.96],[-.945,.83],[-.992,.69],[-1.,.32],[-.97,.07]]
 var count=perimeter.size()
 for section in sections:
  for corner in perimeter:
   var taper=1.-(.16*corner[1] if glass else 0.)
   surface.add_vertex(Vector3(corner[0]*section[1]*taper,lerpf(section[2],section[3],corner[1]),section[0]))
 for j in sections.size()-1:
  for i in count:
   var a=j*count+i
   var b=j*count+(i+1)%count
   for index in [a,a+count,b,b,a+count,b+count]: surface.add_index(index)
 for i in range(1,count-1):
  var end=(sections.size()-1)*count
  for index in [0,i,i+1,end,end+i+1,end+i]: surface.add_index(index)
 surface.generate_normals()
 var part=box(g,colour,0,0,0,1,1,1)
 part.mesh=surface.commit()
 var finish=part.material_override.duplicate()
 finish.metallic=.61 if glass else .34
 finish.roughness=.13 if glass else .27
 finish.clearcoat_enabled=true
 finish.clearcoat=.67
 part.material_override=finish

func saloon(g,c):
 bodywork(g,c,[[-2.,.77,.32,.78],[-1.95,.87,.24,.84],[-1.68,.936,.23,.92],[-1.16,.94,.22,1.02],[-.6,.918,.22,1.03],[.82,.926,.22,1.068],[1.41,.94,.23,1.065],[1.87,.915,.28,1.02],[2.,.822,.34,.95]])
 bodywork(g,"22303a",[[-1.18,.844,.88,1.01],[-.54,.858,.902,1.449],[-.37,.858,.918,1.517],[.65,.855,.94,1.52],[.96,.859,.94,1.449],[1.51,.85,.94,1.012]],true)
 bodywork(g,c,[[-.55,.59,1.424,1.47],[-.32,.68,1.466,1.539],[.61,.68,1.477,1.55],[.97,.63,1.421,1.485]])
 for side in [-1,1]:
  for z in [-.47,.62]:
   box(g,SILVER,side*.927,.861,z,.022,.035,.175)
  pipe(g,c,Vector3(side*.812,1.,-1.17),Vector3(side*.625,1.466,-.51),.066)
  pipe(g,c,Vector3(side*.81,1.,1.45),Vector3(side*.65,1.46,.86),.128)
  box(g,DARK,side*.914,.295,0,.051,.098,2.44)
  box(g,"932323",side*.689,.41,1.978,.245,.05,.039)
 box(g,DARK,0,.349,1.985,1.52,.126,.052)
 box(g,"e5e3d9",0,.626,2.011,.473,.132,.029)
 box(g,"ab2019",0,1.447,1.003,.43,.034,.045)
 box(g,SILVER,0,.814,2.007,.152,.048,.028)

func shuttle(g,c):
 # One continuous window belt and a short sloping nose.
 bodywork(g,c,[[-2.,.76,.33,.79],[-1.88,.9,.24,1.01],[-1.43,.93,.23,1.15],[1.68,.93,.24,1.18],[1.98,.85,.31,1.12]])
 bodywork(g,"193440",[[-1.52,.88,1.,1.14],[-.91,.91,1.,1.94],[-.65,.91,1.,2.08],[1.66,.91,1.,2.08],[1.95,.85,1.,1.95]],true)
 bodywork(g,"edf4ef",[[-.94,.66,1.93,2.01],[-.64,.78,2.,2.17],[1.64,.8,2.,2.18],[1.98,.72,1.91,2.09]])
 for side in [-1,1]:
  pipe(g,c,Vector3(.84*side,1.11,-1.47),Vector3(.69*side,1.99,-.87),.078)
  for z in [-.21,1.02,1.82]:
   pipe(g,c,Vector3(.89*side,1.1,z),Vector3(.72*side,2.05,z),.1)
  box(g,DARK,.92*side,.36,0,.065,.13,2.48)
  box(g,"e5efe9",.93*side,.8,0,.018,.059,3.54)
  for z in [-.39,.17]: box(g,DARK,.928*side,.95,z,.039,.043,.19)
  box(g,"951821",.757*side,1.15,1.973,.145,.83,.078)
  box(g,"ff433e",.78*side,1.19,2.018,.042,.72,.025)
  ball(g,c,1.01*side,1.21,-1.19,.25,.165,.22)
 box(g,"1e2b30",0,.353,1.98,1.71,.19,.111)
 box(g,WHITE,0,.64,2.,.47,.132,.04)
 box(g,"ea2725",0,1.951,2.,.62,.052,.025)
 box(g,DARK,0,1.14,1.971,.78,.036,.03).rotation.z=.085

func cargo_truck(g,c):
 # Cab, aerodynamic fairing and insulated cargo box on separate chassis rails.
 box(g,"263035",0,.59,0,1.82,.38,5.84)
 bodywork(g,c,[[-3.,.94,.41,1.58],[-2.87,1.07,.35,1.69],[-1.34,1.08,.35,1.69]])
 bodywork(g,"1a3542",[[-2.99,1.,1.46,1.61],[-2.78,1.05,1.46,2.48],[-1.4,1.04,1.46,2.49]],true)
 bodywork(g,c,[[-2.84,.85,2.31,2.47],[-2.57,.96,2.36,2.73],[-1.42,1.04,2.36,3.21]])
 bodywork(g,"e4e9e5",[[-1.3,1.04,.79,3.26],[-1.22,1.1,.74,3.35],[2.91,1.1,.74,3.35],[3.,1.06,.78,3.29]])
 box(g,DARK,0,1.22,-3.,1.55,.53,.052)
 for i in 4: box(g,"849499",0,1.05+i*.105,-3.035,1.42,.022,.03)
 box(g,"43525b",0,1.985,3.,2.06,2.5,.04)
 for side in [-1,1]:
  pipe(g,c,Vector3(.98*side,1.48,-2.945),Vector3(.84*side,2.48,-2.74),.101)
  box(g,c,.936*side,1.96,-1.62,.155,1.,.4)
  pipe(g,DARK,Vector3(.93*side,2.32,-2.65),Vector3(1.21*side,2.32,-2.73),.05)
  box(g,DARK,1.2*side,2.14,-2.74,.146,.436,.165)
  box(g,"f9b743",side*.75,2.5,-2.828,.18,.049,.048)
  box(g,"eef1ea",side*.502,1.99,3.033,.961,2.37,.054)
  box(g,"637279",side*.28,1.99,3.075,.055,2.31,.048)
  box(g,DARK,side*.37,1.4,3.109,.25,.07,.057)
  for y in [1.01,2.04,2.99]: box(g,"819097",side*.946,y,3.073,.16,.07,.06)
  box(g,c,1.101*side,1.42,.84,.026,.29,4.14)
  box(g,c,.503*side,1.06,3.07,.95,.11,.031)
  for z in [-1.,.8,2.73]: box(g,"ffa92b",side*1.092,.94,z,.05,.077,.156)
 box(g,"354554",0,.55,2.985,2.16,.31,.16)
 box(g,WHITE,0,.55,3.078,.46,.13,.025)

func vehicle(k,c):
 var g=group(self)
 var big=k in [4,14]
 var length=6. if big else 4.
 var w=2.2 if big else 1.86
 if k==14:
  box(g,c,0,2.39,0,w,1.78,length)
  for s in [-1,1]:
   box(g,DARK,s*1.02,.86,0,.18,1.58,length)
   box(g,WHITE,s*.17,1.92,3.03,.47,.105,.05).rotation.z=s*.67
  box(g,ACCENT,0,1.56,2.99,2.2,.12,.08)
 else:
  if k==2:
   saloon(g,c)
   for s in [-1,1]:
    box(g,DARK,s*.78,1.23,.23,.09,.54,.11)
    ball(g,c,s*.988,1.12,-.97,.23,.13,.23)
   box(g,"64121a",0,.789,2.011,1.56,.092,.032)
   box(g,"ff433b",0,.804,2.031,1.52,.024,.016)
  elif k==3: shuttle(g,c)
  else: cargo_truck(g,c)
  for s in [-1,1]:
   var x=s*.316*w
   var z=-length*.5
   box(g,"162330",x,.738,z,.478,.144,.069)
   box(g,"e0fafb",x,.769,z-.041,.41,.047,.03)
   box(g,"ecfafa",x+s*.186,.718,z-.041,.039,.085,.03)
   if k==3: continue
   var lamp=Vector3(s*.341*w,.793 if k==2 else .557,-z+.066)
   box(g,"372329",lamp.x,lamp.y,lamp.z,.413,.176,.059)
   box(g,"a31017",lamp.x,lamp.y,lamp.z+.034,.384,.142,.042)
   box(g,"ff6451",lamp.x,lamp.y+.04,lamp.z+.061,.346,.024,.016)
   box(g,"f5c080",lamp.x+.105*s,lamp.y-.031,lamp.z+.061,.116,.037,.018)
  box(g,DARK,0,.54,-length*.5,.82,.33,.06)
  box(g,WHITE,0,.42,-length*.5-.04,.46,.12,.035)
 for s in [-1,1]:
  for j in [-1,1]:
   var v=Vector3(s*w*.47,.344,j*length*.33)
   pipe(g,DARK,v-Vector3.RIGHT*.14,v+Vector3.RIGHT*.14,.69)
   pipe(g,SILVER,v-Vector3.RIGHT*.15,v+Vector3.RIGHT*.15,.437)
   var hub=v+Vector3.RIGHT*.157*s
   pipe(g,DARK,hub,hub+Vector3.RIGHT*.01*s,.38)
   for spoke in 5:
    var angle=spoke*TAU/5
    pipe(g,SILVER,hub,hub+Vector3(0,.202*sin(angle),.202*cos(angle)),.046)
   ball(g,SILVER,hub.x,hub.y,hub.z,.08,.113,.113)
 return g
# Keep source vertices on the CPU. Reading back a SphereMesh forces WebGL
# to wait for outstanding GPU work when the first road is being prepared.
func sphere_triangles(sides,rings):
 var points=PackedVector3Array()
 var triangles=PackedVector3Array()
 for row in range(rings+2):
  var lat=PI*(float(row)/(rings+1)-.5)
  for col in sides:
   var angle=TAU*col/sides
   points.append(.5*Vector3(cos(lat)*cos(angle),sin(lat),cos(lat)*sin(angle)))
 for row in range(rings+1):
  for col in sides:
   var a=row*sides+col
   var b=row*sides+(col+1)%sides
   if row>0:
    triangles.append(points[a])
    triangles.append(points[b])
    triangles.append(points[a+sides])
   if row<rings:
    triangles.append(points[b])
    triangles.append(points[b+sides])
    triangles.append(points[a+sides])
 return triangles

var stone
func stone_mesh():
 if stone: return stone
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 st.set_smooth_group(-1)
 for vertex in sphere_triangles(7,4):
  st.add_vertex(vertex*(1.+.27*sin(vertex.x*24+vertex.z*7+vertex.y*14)))
 st.generate_normals()
 stone=st.commit()
 return stone

func polished(n,metal,rough):
 var finish=n.material_override.duplicate()
 finish.metallic=metal
 finish.roughness=rough
 n.material_override=finish

# Turn a radius/height profile into a single smooth moulded bottle.
func flask(parent,colour,water):
 var key="flask" if water else "gel"
 if not meshes.has(key):
  var profile=[[0.,-.43],[.14,-.43],[.181,-.419],[.194,-.384],[.194,.036],
   [.191,.071],[.163,.098],[.155,.123],[.161,.151],[.188,.17],[.194,.207],
   [.193,.232],[.173,.261],[.133,.273],[0.,.273]] if water else [
   [0.,-.42],[.133,-.42],[.172,-.404],[.183,-.37],[.184,.093],
   [.175,.155],[.144,.188],[.096,.219],[.093,.261],[0.,.261]]
  var st=SurfaceTool.new()
  st.begin(Mesh.PRIMITIVE_TRIANGLES)
  for row in profile:
   for j in 28:
    var angle=j*TAU/28
    st.add_vertex(Vector3(row[0]*cos(angle),row[1],row[0]*sin(angle)))
  for i in profile.size()-1:
   for j in 28:
    var a=i*28+j
    var b=i*28+(j+1)%28
    for v in [a,b,a+28,b,b+28,a+28]: st.add_index(v)
  st.generate_normals()
  meshes[key]=st.commit()
 var n=box(parent,colour,0,0,0,1,1,1)
 n.mesh=meshes[key]
 polished(n,.16,.25)

func model(k):
 if k<2:
  var n=Rider.new()
  add_child(n)
  n.setup([1,0,0,0,7+k],[1,1,1,0,0,1,1],false)
  return n
 if k in [2,3,4,14]: return vehicle(k,["b93929","f2e7d4","58739a"][rng.randi()%3])
 var g=group(self)
 match k:
  5,6:
   for s in [-1,1]:
    var tyre=wheel(g,s*.64,2,false)
    tyre.scale.x=3.3
    pipe(g,"293139",Vector3(.108*s,.34,.64),Vector3(.108*s,.46,0),.096)
    pipe(g,SILVER,Vector3(.108*s,.34,-.64),Vector3(.108*s,1.,-.44),.061)
    ball(g,"e9912a",.19*s,.693,.739,.083,.061,.068)
   ball(g,DARK,0,.911,.159,.512,.129,.892)
   box(g,"252526",0,.672,.722,.342,.312,.082).rotation.x=.18
   box(g,"d6d3bc",0,.619,.78,.246,.112,.033)
   ball(g,"a5161c",0,.804,.697,.336,.131,.218)
   box(g,"ff563e",0,.808,.804,.23,.034,.014)
   pipe(g,"596269",Vector3(.216,.337,.11),Vector3(.216,.474,.724),.127)
   pipe(g,DARK,Vector3(.216,.474,.724),Vector3(.216,.48,.747),.092)
   var enamel="d93127" if k==5 else "2c91a9"
   ball(g,enamel,0,.64,0,.57,.66,1.41)
   ball(g,enamel,0,.77,-.53,.61,.89,.41)
   ball(g,"283949",0,1.05,-.56,.54,.42,.18)
   box(g,DARK,0,1.06,-.44,.86,.06,.065)
   for side in [-1,1]:
    pipe(g,SILVER,Vector3(.34*side,1.06,-.42),Vector3(.46*side,1.29,-.45),.026)
    ball(g,DARK,side*.46,1.3,-.45,.17,.12,.08)
    pipe(g,DARK,Vector3(side*.24,.91,0),Vector3(side*.24,.37,-.16),.172)
    ball(g,"fd9321",side*.24,.79,-.67,.106,.08,.09)
   ball(g,DARK,0,1.15,.1,.56,.82,.49)
   ball(g,"9c9b93",0,1.66,0,.35,.389,.405)
   ball(g,DARK,0,1.565,.021,.344,.165,.367)
   box(g,"aaa798",0,1.314,.323,.334,.041,.039)
   for side in [-1,1]:
    ball(g,"474d52",side*.209,1.346,.077,.155,.209,.266)
    ball(g,DARK,side*.243,.378,-.168,.147,.129,.305)
   ball(g,"173049",0,1.67,-.143,.36,.19,.23)
   ball(g,"fffabc",0,.85,-.735,.32,.27,.25)
   for s in [-1,1]: pipe(g,DARK,Vector3(.23*s,1.36,0),Vector3(.31*s,.94,-.5),.135)
  7:
   # Broken asphalt, exposed gravel, shaded wall and recessed centre.
   var local=RandomNumberGenerator.new()
   local.seed=621
   var rings=[]
   for j in 28:
    var angle=j*TAU/28.
    var radius=local.randf_range(.8,1.14)
    rings.append(Vector3(cos(angle)*.99,0,sin(angle)*.91)*radius)
   var st=SurfaceTool.new()
   st.begin(Mesh.PRIMITIVE_TRIANGLES)
   var widths=[1.09,1.,.91,.79,.64,0.]
   var heights=[.016,.039,.083,.045,.02,.02]
   for j in 28:
    var a=rings[j]
    var b=rings[(j+1)%28]
    for layer in 5:
     var shade=Color(["353639","988c7c","50483e","201e20","08090b"][layer])
     if layer<4:
      shade=shade.darkened(local.randf()*.31)
      if layer>=2 and a.z>0: shade=shade.darkened(.65)
     var outer_a=a*widths[layer]+Vector3.UP*heights[layer]
     var outer_b=b*widths[layer]+Vector3.UP*heights[layer]
     var inner_a=a*widths[layer+1]+Vector3.UP*heights[layer+1]
     var inner_b=b*widths[layer+1]+Vector3.UP*heights[layer+1]
     st.set_color(shade)
     st.add_vertex(outer_a)
     st.add_vertex(outer_b)
     st.add_vertex(inner_b)
     if layer<4:
      st.add_vertex(outer_a)
      st.add_vertex(inner_b)
      st.add_vertex(inner_a)
    if j%2==0:
     var rim=a*1.03
     var chip=local.randf_range(.047,.14)
     var rubble=ball(g,"655e58",rim.x,.038,rim.z,chip,.062,chip*.63)
     rubble.mesh=stone_mesh()
     rubble.rotation.y=j
     if j%4==0:
      var bend=rim*1.17+Vector3.UP*.022
      var twist=Vector3(-rim.z,0,rim.x)*.14
      pipe(g,"161518",rim+Vector3.UP*.036,bend,.033)
      pipe(g,"161518",bend,bend*1.23+twist,.019)
      pipe(g,"201e20",bend,bend*1.14-twist,.013)
   var pothole=MeshInstance3D.new()
   var mat=StandardMaterial3D.new()
   mat.cull_mode=BaseMaterial3D.CULL_DISABLED
   mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
   mat.vertex_color_use_as_albedo=true
   mat.vertex_color_is_srgb=true
   pothole.mesh=st.commit()
   pothole.material_override=mat
   g.add_child(pothole)
  21:
   for j in 9:
    var x=(j-4)*.288
    pipe(g,"f9bd08" if j%2 else DARK,Vector3(x-.145,-.232,0),Vector3(x+.145,-.232,0),.82)
    box(g,WHITE,x,.138,.146,.1,.016,.06).rotation.x=.34
  8:
   box(g,DARK,0,.045,0,.53,.09,.53)
   for j in 5:
    var cone=pipe(g,WHITE if j in [1,3] else "ff5814",Vector3(0,.09+j*.13,0),Vector3(0,.22+j*.13,0),.46)
    cone.mesh=cone.mesh.duplicate()
    cone.mesh.bottom_radius=.5-j*.086
    cone.mesh.top_radius=.5-(j+1)*.086
  9,10,13:
   var y=1.69 if k==13 else .86
   for s in [-1,1]: box(g,SILVER,s*1.05,y*.5,0,.12,y,.17)
   box(g,"ff641a",0,y,0,2.39,.38,.18)
   for j in 6: box(g,WHITE,j*.37-.94,y,.1,.17,.39,.02).rotation.z=-.42
   for s in [-1,1]:
    box(g,DARK,s*1.05,.053,0,.32,.106,.64)
    ball(g,"ffbf19",s*1.05,y+.265,0,.17,.17,.14)
   if k==10: box(g,"edb632",0,.35,0,2.4,.69,.66)
  11:
   for j in 9:
    var rock=ball(g,["736557","655a4a","524d48"][j%3],j*.166-.66,.062,sin(j)*.25,.46,.292+.147*sin(j*7),.437)
    rock.rotation=Vector3(.32*j,1.67*j,.93*j)
    rock.mesh=stone_mesh()
  12:
   pipe(g,"734129",Vector3(-1,.21,0),Vector3(1,.21,0),.42)
   for s in [-1,1]:
    pipe(g,"d39a61",Vector3(s,.21,0),Vector3(s*1.015,.21,0),.36)
    hoop(g,"a96b43",Vector3(s*1.016,.21,0),.115,.012)
   for j in 16:
    var at=Vector3(0,.21+.201*sin(j*.39),.201*cos(j*.39))
    pipe(g,["512f22","6b4025","845638"][j%3],at-Vector3(.96,0,0),at+Vector3(.94,0,0),.023+.019*absf(sin(j)))
   pipe(g,"5a3c24",Vector3(-.4,.344,0),Vector3(-.52,.539,-.112),.106)
  15:
   var coin=pipe(g,"eb9d18",Vector3(0,0,-.047),Vector3(0,0,.047),.61)
   coin.mesh=coin.mesh.duplicate()
   coin.mesh.radial_segments=40
   polished(coin,.62,.28)
   for s in [-1,1]:
    var lip=hoop(g,"ffdc66",Vector3(0,0,s*.046),.298,.025)
    lip.rotation.y=PI/2
    polished(lip,.58,.24)
    box(g,"fff695",0,0,s*.06,.084,.41,.018).rotation.z=-.32
    box(g,"fff695",0,.09,s*.06,.28,.072,.018)
  22,23:
   var trim="ff542e" if k==22 else "ffcc32"
   box(g,"192339",0,0,0,1.05,1.05,.14).rotation.z=PI/4
   for side in [-1,1]:
    for row in [-1,1]:
     box(g,trim,.36*side,.36*row,.08,1.04,.08,.08).rotation.z=-side*row*PI/4
   if k==22:
    box(g,WHITE,0,.1,.12,.15,.49,.06)
    ball(g,WHITE,0,-.27,.12,.18,.18,.08)
   else:
    pipe(g,trim,Vector3(0,0,.1),Vector3(0,0,.17),.79)
    for side in [-1,1]:
     box(g,"693410",0,0,.19,.48,.1,.04).rotation.z=side*PI/4
  16,17:
   var c="079ecb" if k==16 else "dc3317"
   flask(g,c,k==16)
   var neck=.346 if k==16 else .211
   pipe(g,DARK,Vector3(0,.262,0),Vector3(0,.354,0),neck)
   pipe(g,"9aabae",Vector3(0,.272,0),Vector3(0,.285,0),neck+.005)
   pipe(g,WHITE,Vector3(0,.35,0),Vector3(0,.392,0),neck*.69)
   pipe(g,c,Vector3(0,.39,0),Vector3(0,.462,0),.121)
   pipe(g,DARK,Vector3(0,.457,0),Vector3(0,.473,0),.133)
   for y in [-.326,-.296,.036]:
    pipe(g,WHITE,Vector3(0,y,0),Vector3(0,y+.016,0),.391 if k==16 else .371)
   if k==16:
    ball(g,WHITE,0,-.14,.194,.193,.196,.035)
    shape(g,3,WHITE,Vector3(0,-.052,.194),Vector3(.18,.099,.034))
   else:
    for s in [-1,1]:
     box(g,"fffaad",s*.034,s*.056-.124,.184,.085,.185,.029).rotation.z=-.49
  18:
   var car=vehicle(2,ACCENT)
   car.reparent(g,false)
   car.scale=Vector3.ONE*.29
   car.position.y=-.23
  19,20:
   for s in [-1,1]:
    if k==19:
     for j in 3:
      box(g,ACCENT,s*.174,.29-j*.262,0,.43,.115,.126).rotation.z=s*.58
    else:
     for j in 5:
      ball(g,WHITE if j%2==0 else "afeaff",s*(.33-j*.032),.21-j*.111,0,.148,.82-j*.087,.124).rotation.z=-s*(.84+j*.099)
 # A luminous ring keeps pickups legible against traffic.
 if k in [16,17,18,19,20]:
  var halo=hoop(g,["36eaff","ff5939",ACCENT,"ceff36","a6eeff"][k-16],Vector3(0,0,-.12),.665,.041)
  halo.rotation.y=PI/2
  halo.material_override=halo.material_override.duplicate()
  halo.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 return g
func release_idle_models():
 for bucket in pool.values():
  for unused in bucket: unused.queue_free()
  bucket.clear()

func draw(r,dt):
 road(r.meters,r.scenery())
 finish_line.visible=r.route>=0 and r.length_m-r.meters<120.
 if finish_line.visible: finish_line.position=point(r.length_m,r.meters)
 # Reconcile by integer ID in linear time, including identical coin positions.
 for o in r.items:
  var z=r.depth(o)
  if z>(85 if quality==0 else 130): continue
  var k=o.k
  var n=active.get(o.id)
  if n==null:
   if not pool.has(k): pool[k]=[]
   if pool[k].is_empty():
    n=model(k)
    n.set_meta("kind",k)
    if k<2: n.batch_bike()
    else: batch_rigid(n)
   else: n=pool[k].pop_back()
   n.visible=true
  else: active.erase(o.id)
  visible_items[o.id]=n
  n.position=point(r.meters+z,r.meters,o.l*3)
  n.rotation=Vector3.ZERO
  if o.rate>1: n.rotate_object_local(Vector3.UP,PI)
  if k<2: n.animate(dt,17,0.,0.,false,false)
  if k>=15 and k!=21:
   n.position.y+=(5.3 if o.air else .94)+.12*sin(4*r.time+o.d)
   n.rotation.y=r.time*3 if k==15 else .48*sin(r.time*4)
 for id in active:
  var unused=active[id]
  unused.visible=false
  pool[unused.get_meta("kind")].append(unused)
 active.clear()
 var scratch=active
 active=visible_items
 visible_items=scratch
 team.visible=r.power==2
 if team.visible:
  var d=10+24*(1-smoothstep(0,1.3,minf(r.left,9-r.left)))
  team.position=point(r.meters+d,r.meters,r.x)
func batch(segment):
 var groups={}
 var originals=segment.get_children().slice(4)
 for root in originals:
  var parts=root.find_children("*","MeshInstance3D",true,false)
  if root is MeshInstance3D: parts.append(root)
  for part in parts:
   if not groups.has(part.mesh): groups[part.mesh]=[]
   groups[part.mesh].append(part)
 if not landscape:
  landscape=landscape_material(false)
  foliage=landscape_material(true)
 for mesh in groups:
  var mm=MultiMesh.new()
  mm.transform_format=MultiMesh.TRANSFORM_3D
  mm.use_colors=true
  mm.mesh=mesh
  mm.instance_count=groups[mesh].size()
  for i in mm.instance_count:
   var part=groups[mesh][i]
   mm.set_instance_transform(i,segment.global_transform.affine_inverse()*part.global_transform)
   mm.set_instance_color(i,part.material_override.albedo_color.darkened(.13))
  var node=MultiMeshInstance3D.new()
  node.multimesh=mm
  if mesh==leaves: node.name="Trees"
  if mesh==verge:
   node.name="Grass"
   node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  node.material_override=foliage if mesh==leaves or mesh==verge else landscape
  segment.add_child(node)
 for root in originals: root.free()

func landscape_material(is_foliage):
 var mat=ShaderMaterial.new()
 mat.shader=preload("kit/countryside.gdshader")
 mat.set_shader_parameter("grain",asphalt.get_shader_parameter("gravel"))
 mat.set_shader_parameter("foliage",is_foliage)
 return mat

# Shared geometry for irregular crowns. Vertex colour bakes in canopy occlusion.
func canopy(distant=false):
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var seedling=RandomNumberGenerator.new()
 seedling.seed=294
 for v in sphere_triangles(7 if distant else 11,3 if distant else 6):
  var n=sin(v.x*37+v.z*22)*sin(v.y*32+v.x*19)
  st.set_normal(v.normalized())
  st.set_uv(Vector2.ZERO)
  st.set_color(Color.WHITE.darkened(.45-.45*v.y))
  st.add_vertex(v*((.99 if distant else .81)+.16*n))
 for j in (0 if distant else (30 if lightweight else 118)):
  var y=seedling.randf_range(-1.,1.)
  var a=j*2.39996
  var axis=Vector3(cos(a)*sqrt(1-y*y),y,sin(a)*sqrt(1-y*y))
  var across=Vector3(-sin(a),0,cos(a))
  var up=axis.cross(across)
  var centre=axis*seedling.randf_range(.33,.51)
  var extent=seedling.randf_range(.073,.181)
  var tone=seedling.randf_range(.64,.95)+y*.22
  for corner in [Vector2(-1,-1),Vector2(1,-1),Vector2(0,1.3)]:
   var offset=(across*corner.x+up*corner.y)*extent
   st.set_color(Color(tone,tone,tone,1))
   st.set_uv(Vector2(.7,0))
   st.set_normal((axis+offset*2.).normalized())
   st.add_vertex(centre+offset)
 return st.commit()

func grass():
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var gen=RandomNumberGenerator.new()
 gen.seed=19
 for j in (180 if OS.has_feature("web") or OS.has_feature("android") else 400):
  var z=gen.randf_range(-10,10)
  var root=Vector3(gen.randf_range(-.39,.39),0,z)
  var height=gen.randf_range(.12,.43)*(.83+.29*sin(z*1.8))
  var span=Vector3(gen.randf_range(.014,.048),0,.017)
  st.set_normal(Vector3(.18,.93,.32).normalized())
  st.set_uv(Vector2.ZERO)
  st.set_color(Color(.33,.37,.31))
  st.add_vertex(root-span)
  st.add_vertex(root+span)
  st.set_color(Color.WHITE)
  st.add_vertex(root+Vector3(gen.randf_range(-.13,.14),height,.08))
 return st.commit()

func build_ridge():
 # One shared height field, scaled as the landscape changes.
 var noise=FastNoiseLite.new()
 noise.seed=186
 noise.frequency=.017
 noise.fractal_octaves=5
 noise.fractal_type=FastNoiseLite.FRACTAL_RIDGED
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for j in 35:
  for i in 121:
   var x=(i-60)*3.
   var z=138.+j*3.
   var stone=noise.get_noise_2d(x,z)
   var ridge=1.-absf(j-23.+6.*sin(x*.057))/27.
   var y=maxf(0.,ridge)*(.73+.34*stone)*smoothstep(0.,10.,j)
   var snow=smoothstep(.67,.90,y+.17*stone)
   var base=Color("2b4853").lerp(Color("738597"),clampf(y,0.,1.))
   var rock=base.lerp(Color("edf6ff"),snow)
   st.set_color(rock.darkened(.22*(1.-stone)))
   st.add_vertex(Vector3(x,y-.04,-z))
   if i>0 and j>0:
    var k=j*121+i
    for v in [k-122,k-121,k,k-122,k,k-1]: st.add_index(v)
 st.generate_normals()
 var node=MeshInstance3D.new()
 node.mesh=st.commit()
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var mat=StandardMaterial3D.new()
 mat.vertex_color_use_as_albedo=true
 mat.albedo_color=Color("adbac5")
 mat.disable_fog=true
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 mat.roughness=1.
 node.material_override=mat
 add_child(node)
 return node
