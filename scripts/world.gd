extends "res://scripts/art.gd"
const Race=preload("res://scripts/race.gd")
const Rider=preload("res://scripts/rider.gd")
var segments=[]
var pool={}
var active={}
var rng=RandomNumberGenerator.new()
var asphalt
var quality=1
var landscape
var leaves
var team

func setup():
 asphalt=ShaderMaterial.new()
 asphalt.shader=Shader.new()
 asphalt.shader.code="""shader_type spatial;
 varying vec3 pos;
 void vertex(){pos=VERTEX;}
 void fragment(){
 float grit=fract(sin(dot(floor(pos.xz*85.),vec2(12.9898,78.233)))*43758.54);
 float track=abs(fract(pos.x/3.)-.5);
 ALBEDO=vec3(.112,.118,.128)+(grit-.5)*.043*(1.-smoothstep(2.,42.,-VERTEX.z))-.017*smoothstep(.22,.26,track);
 ROUGHNESS=.92;
 }"""
 rng.seed=528
 leaves=canopy()
 for i in 14:
  var seg=group(self)
  segments.append(seg)
  for j in 4:
   var slab=group(seg)
   box(slab,"595959",0,-.093,0,10,.18,5.04).material_override=asphalt
   for s in [-1,1]:
    box(slab,WHITE,s*4.53,.002,0,.115,.008,5.03)
    box(slab,"e2dfce",s*1.5,.003,0,.11,.008,2.4)
    box(slab,"b8a689",s*5.25,-.11,0,1.1,.16,5.1)
  for s in [-1,1]:
   for j in 14:
    var bush_x=rng.randf_range(6.7,9.1)*s
    if rng.randf()<.52:
     ball(seg,"58662d",bush_x,.07,rng.randf_range(-10,10),1.6,rng.randf_range(.62,1.8),2.2).mesh=leaves
   var field=["adab52","c0a444","81934c","97a64a","b59747","899746"][rng.randi()%6]
   box(seg,field,s*38,-.55,0,65,.4,22)
   for j in 8:
    box(seg,"9b893e",s*(11+j*1.3),-.293,0,.33,.13,20)
   for j in 6:
    var tree=group(seg,Vector3(s*rng.randf_range(6.7,30),-.41,rng.randf_range(-10,10)))
    var h=rng.randf_range(3.,8.)
    pipe(tree,"624734",Vector3.ZERO,Vector3.UP*h*.62,.32)
    if j%2:
     ball(tree,"304c29",0,h*.62,0,1.46,h,1.45).mesh=leaves
    else:
     for k in 4:
      ball(tree,["516b2b","617c36","465f28","698436"][k],sin(k*2)*1.1,h*.67+rng.randf(),cos(k*2),3.7,3.8,3.4).mesh=leaves
   if (i+s)%5==0:
    var farm=group(seg,Vector3(26*s,0,0))
    box(farm,"e8ce9a",0,2,0,8,5,11)
    for k in [-1,1]:
     box(farm,"9e4832",2.15*k,5,0,4.7,.32,11.8).rotation.z=-k*.29
     for z in [-4,0,4]:
      for y in [1,3.3]: box(farm,"394638",4*k,y,z,.1,1.34,1.43)
    box(farm,"cfb393",2,5.5,3,.75,2,.75)
   for z in [-8,0,8]:
    box(seg,WHITE,5.23*s,.32,z,.13,.93,.15)
    box(seg,"b23429",5.23*s,.68,z,.14,.15,.16)
   if i%3==0: box(seg,SILVER,5.23*s,.48,0,.13,.24,19.8)
  pipe(seg,SILVER,Vector3(5.6,0,-6),Vector3(5.6,2.3,-6),.077)
  for k in 2:
   pipe(seg,"b9342a" if not k else WHITE,Vector3(5.6,2.3,-6+k*.04),Vector3(5.6,2.3,-5.95+k*.04),.83-k*.17)
  box(seg,DARK,5.6,2.36,-5.87,.069,.29,.04)
  box(seg,DARK,5.6,2.12,-5.87,.073,.075,.04)
  batch(seg)
 team=vehicle(2,LIME)
 for s in [-1,1]:
  box(team,DARK,s*.46,1.59,0,.06,.12,2.5)
  for j in [-1,1]: wheel(team,j*.54,1,false).position=Vector3(s*.46,1.98,j*.54)
 team.visible=false
func point(d,origin,x=0.):
 return Vector3(Race.center(d)-Race.center(origin)+x,Race.elevation(d)-Race.elevation(origin),origin-d)
func road(m):
 var first=floori(m/20)-1
 for i in 14:
  var d=(first+i)*20.
  var seg=segments[posmod(first+i,14)]
  seg.visible=i<10+quality*2
  seg.position=point(d,m)
  seg.rotation.x=Race.grade(d)
  for j in 4:
   var slab=seg.get_child(j)
   var z=d+j*5-7.5
   var delta=point(z+2.5,d)-point(z-2.5,d)
   slab.transform=Transform3D(Basis(Vector3.RIGHT,-seg.rotation.x),Vector3.ZERO)*Transform3D(Basis(Vector3.RIGHT,Vector3.UP,-delta/5),point(z,d))
func vehicle(k,c):
 var g=group(self)
 var big=k in [4,14]
 var h=2.95 if big else (2.24 if k==3 else 1.49)
 var length=6. if big else 4.
 var w=2.2 if big else 1.86
 if k==14:
  box(g,c,0,2.39,0,w,1.78,length)
  for s in [-1,1]:
   box(g,DARK,s*1.02,.86,0,.18,1.58,length)
   box(g,LIME,0,1.56,2.99,2.2,.12,.08)
   box(g,WHITE,s*.17,1.92,3.03,.47,.105,.05).rotation.z=s*.67
 else:
  box(g,c,0,.62,0,w,.78,length)
  box(g,"253446",0,1.19,.1,w*.92,.57,length*.65)
  box(g,c,0,1.5,.1,w*.94,.11,length*.66)
  for s in [-1,1]:
   box(g,c,s*.44*w,1.23,.23,.09,.64,.12)
   box(g,c,s*w*.54,1.12,-.97,.23,.13,.23)
  if k==2:
   for s in [-1,1]:
    box(g,"253446",0,1.18,s*1.40,1.66,.08,.91).rotation.x=s*.72
    box(g,c,0,.955,s*1.64,1.84,.13,.69).rotation.x=s*.09
    for j in [-1,1]:
     box(g,c,j*.82,1.17,s*1.39,.075,.09,.91).rotation.x=s*.72
     box(g,SILVER,j*.932,.89,s*.62,.03,.044,.23)
  if k==4:
   box(g,c,0,1.6,-2.16,w,2.4,1.69)
   box(g,"1b3249",0,2.03,-3.02,1.96,.81,.048)
   box(g,"262b32",0,1.18,-3.02,1.63,.65,.062)
   for line in 5: box(g,SILVER,0,.95+line*.11,-3.06,1.47,.029,.045)
   for j in [-1,1]:
    box(g,DARK,j*1.22,2.2,-2.92,.17,.53,.19)
    box(g,"1b3249",j*1.11,2.03,-2.27,.033,.81,1.17)
    box(g,"ffaf23",j*.87,2.72,-3.04,.26,.087,.024)
   h=3.35
  if k in [3,4]: box(g,c,0,h*.5+.23,.81,w,h-.28,length-1.6)
  if k in [3,4]:
   for j in [-1,1]:
    box(g,"353b41",j*.44,1.56,length*.5+.03,.043,1.47,.047)
    box(g,SILVER,j*.57,1.28,length*.5+.05,.21,.059,.047)
    box(g,"ffae20",j*w*.506,.78,.85,.035,.086,length-1.74)
   box(g,SILVER,0,h+.075,.81,w,.086,length-1.53)
  for s in [-1,1]:
   box(g,"fff3bd",s*.31*w,.81,-length*.5,.48,.19,.06)
   box(g,"df251a",s*.31*w,.81,length*.5,.48,.19,.06)
  box(g,DARK,0,.54,-length*.5,.82,.33,.06)
  box(g,WHITE,0,.42,-length*.5-.04,.46,.12,.035)
 for s in [-1,1]:
  for j in [-1,1]:
   var v=Vector3(s*w*.47,.344,j*length*.33)
   pipe(g,DARK,v-Vector3.RIGHT*.14,v+Vector3.RIGHT*.14,.69)
   pipe(g,SILVER,v-Vector3.RIGHT*.15,v+Vector3.RIGHT*.15,.38)
 return g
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
   for s in [-1,1]: wheel(g,s*.64,2,false)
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
   ball(g,WHITE,0,1.66,0,.38,.43,.43)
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
     box(g,"655e58",rim.x,.038,rim.z,chip,.062,chip*.63).rotation.y=j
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
   for j in 5: ball(g,"796757",j*.3-.6,.13,sin(j)*.25,.48,.39,.43)
  12:
   pipe(g,"734129",Vector3(-1,.21,0),Vector3(1,.21,0),.42)
   for s in [-1,1]:
    pipe(g,"d39a61",Vector3(s,.21,0),Vector3(s*1.015,.21,0),.36)
    hoop(g,"a96b43",Vector3(s*1.016,.21,0),.115,.012)
   for j in 7:
    var at=Vector3(0,.21+.2*sin(j*.47),.2*cos(j*.47))
    pipe(g,"512f22",at-Vector3(.96,0,0),at+Vector3(.94,0,0),.039)
  15:
   pipe(g,"ffab08",Vector3(0,0,-.055),Vector3(0,0,.055),.61)
   for s in [-1,1]:
    hoop(g,"ffeb78",Vector3(0,0,s*.056),.277,.026).rotation.y=PI/2
    box(g,"fff695",0,0,s*.06,.084,.41,.018).rotation.z=-.32
    box(g,"fff695",0,.09,s*.06,.28,.072,.018)
  16,17:
   var c="08cbfc" if k==16 else "ff4522"
   pipe(g,c,Vector3(0,-.4,0),Vector3(0,.28,0),.39)
   pipe(g,WHITE,Vector3(0,.24,0),Vector3(0,.36,0),.32)
   pipe(g,DARK,Vector3(0,.35,0),Vector3(0,.45,0),.17)
   pipe(g,c,Vector3(0,.45,0),Vector3(0,.495,0),.115)
   for y in [-.34,.185]:
    pipe(g,WHITE,Vector3(0,y,0),Vector3(0,y+.024,0),.4)
   if k==16:
    ball(g,WHITE,0,-.076,.194,.193,.196,.035)
    shape(g,3,WHITE,Vector3(0,.015,.194),Vector3(.18,.099,.034))
   else:
    for s in [-1,1]:
     box(g,"fffaad",s*.034,s*.056,.199,.085,.185,.029).rotation.z=-.49
  18:
   var car=vehicle(2,LIME)
   car.reparent(g,false)
   car.scale=Vector3.ONE*.29
   car.position.y=-.23
  19,20:
   for s in [-1,1]:
    if k==19:
     for j in 3:
      box(g,LIME,s*.174,.29-j*.262,0,.43,.115,.126).rotation.z=s*.58
    else:
     for j in 5:
      ball(g,WHITE if j%2==0 else "afeaff",s*(.33-j*.032),.21-j*.111,0,.148,.82-j*.087,.124).rotation.z=-s*(.84+j*.099)
 # A luminous ring keeps pickups legible against traffic.
 if k in [16,17,18,19,20]:
  var halo=hoop(g,["36eaff","ff5939",LIME,"ceff36","a6eeff"][k-16],Vector3(0,0,-.12),.665,.041)
  halo.rotation.y=PI/2
  halo.material_override=halo.material_override.duplicate()
  halo.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 return g
func draw(r,dt):
 road(r.meters)
 for id in active.keys():
  if not r.items.has(id):
   active[id].visible=false
   pool[id.k].append(active[id])
   active.erase(id)
 for o in r.items:
  var z=r.depth(o)
  if z>130: continue
  var k=o.k
  if not active.has(o):
   if not pool.has(k): pool[k]=[]
   active[o]=model(k) if pool[k].is_empty() else pool[k].pop_back()
  var n=active[o]
  n.visible=true
  n.position=point(r.meters+z,r.meters,o.l*3)
  n.rotation=Vector3(Race.grade(r.meters+z),PI if o.rate>1 else 0.,0)
  if k<2: n.animate(dt,17,0.,0.,false,false)
  if k>=15 and k!=21:
   n.position.y+=(5.3 if o.air else .94)+.12*sin(4*r.time+o.d)
   n.rotation.y=r.time*3 if k==15 else .48*sin(r.time*4)
 team.visible=r.power==2
 if team.visible:
  var d=10+24*(1-smoothstep(0,1.3,minf(r.left,9-r.left)))
  team.position=point(r.meters+d,r.meters,r.x)
  team.rotation.x=Race.grade(r.meters+d)
func batch(segment):
 var groups={}
 var originals=segment.get_children().slice(4)
 for root in originals:
  var parts=root.find_children("*","MeshInstance3D",true,false)
  if root is MeshInstance3D: parts.append(root)
  for part in parts:
   if not groups.has(part.mesh): groups[part.mesh]=[]
   groups[part.mesh].append(part)
 var mat=landscape_material()
 for mesh in groups:
  var mm=MultiMesh.new()
  mm.transform_format=MultiMesh.TRANSFORM_3D
  mm.use_colors=true
  mm.mesh=mesh
  mm.instance_count=groups[mesh].size()
  for i in mm.instance_count:
   var part=groups[mesh][i]
   mm.set_instance_transform(i,segment.global_transform.affine_inverse()*part.global_transform)
   mm.set_instance_color(i,part.material_override.albedo_color.darkened(.24))
  var node=MultiMeshInstance3D.new()
  node.multimesh=mm
  node.material_override=mat
  segment.add_child(node)
 for root in originals: root.free()

func landscape_material():
 if landscape: return landscape
 landscape=StandardMaterial3D.new()
 landscape.vertex_color_use_as_albedo=true
 landscape.vertex_color_is_srgb=true
 return landscape

func canopy():
 var base=SphereMesh.new()
 base.radial_segments=14
 base.rings=10
 var arrays=base.get_mesh_arrays()
 var vertices=arrays[Mesh.ARRAY_VERTEX]
 var normals=arrays[Mesh.ARRAY_NORMAL]
 var colours=PackedColorArray()
 for i in vertices.size():
  var v=vertices[i]
  var n=sin(v.x*37+v.z*22)*sin(v.y*32+v.x*19)
  vertices[i]=v*(1.+.18*n)
  normals[i]=(v+Vector3(n*.16,n*.09,-n*.15)).normalized()
  colours.append(Color.WHITE*(.83+.17*n+.25*v.y))
  colours[i].a=1.
 arrays[Mesh.ARRAY_VERTEX]=vertices
 arrays[Mesh.ARRAY_NORMAL]=normals
 arrays[Mesh.ARRAY_COLOR]=colours
 var crown=ArrayMesh.new()
 crown.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 return crown
