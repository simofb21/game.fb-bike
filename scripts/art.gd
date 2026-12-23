extends Node3D
const R=preload("res://data/rules.gd")
const DARK="161b25"
const WHITE="f5f4ed"
const SILVER="a6b0bd"
const ACCENT=R.ACCENT
static var materials={}
static var plain_materials={}
static var meshes={}
static var lightweight=OS.has_feature("web") or OS.has_feature("android")
func group(parent,pos=Vector3.ZERO):
 var g=Node3D.new()
 parent.add_child(g)
 g.position=pos
 return g
func shape(p,type,c,v,s):
 if not meshes.has(type):
  var primitive
  match type:
   0: primitive=BoxMesh.new()
   1:
    primitive=SphereMesh.new()
    primitive.radial_segments=9 if lightweight else 14
    primitive.rings=5 if lightweight else 8
   2,3:
    primitive=CylinderMesh.new()
    primitive.radial_segments=7 if lightweight else 12
    if type==3: primitive.top_radius=.04
   4:
    primitive=TorusMesh.new()
    primitive.inner_radius=.305
    primitive.outer_radius=.34
    primitive.rings=36 if lightweight else 72
    primitive.ring_segments=8
  meshes[type]=primitive
 if not materials.has(c):
  var m=StandardMaterial3D.new()
  m.albedo_color=Color(c)
  m.roughness=.82
  if c==SILVER or c in R.COLORS:
   m.metallic=.45
   m.roughness=.32
  materials[c]=m
  plain_materials[m]=true
 var n=MeshInstance3D.new()
 n.mesh=meshes[type]
 n.material_override=materials[c]
 p.add_child(n)
 n.position=v
 n.scale=s
 return n
func box(p,c,x,y,z,w,h,d):
 return shape(p,0,c,Vector3(x,y,z),Vector3(w,h,d))
func ball(p,c,x,y,z,w,h,d):
 return shape(p,1,c,Vector3(x,y,z),Vector3(w,h,d))
func rod(n,a,b,w,f=1.):
 n.position=(a+b)*.5
 n.quaternion=Quaternion(Vector3.UP,(b-a).normalized())
 n.scale=Vector3(w,a.distance_to(b)*(.5 if n.mesh is CylinderMesh else 1.),w*f)
func pipe(p,c,a,b,w,f=1.):
 var n=shape(p,2,c,a,Vector3.ONE)
 rod(n,a,b,w,f)
 return n
func wheel(p,z,index,detail,aero=false,disc=false):
 var g=group(p,Vector3(0,.34,z))
 var rim=shape(g,4,"191a1c",Vector3.ZERO,Vector3.ONE)
 rim.rotation.z=PI/2
 var depth=[.02,.035,.075,.06,.085][index]
 if aero and index==0: depth=.054
 var inner=shape(g,4,"23252b" if aero and index==0 else [SILVER,"505565","202531","333847","524734"][index],Vector3.ZERO,Vector3.ONE)
 inner.mesh=inner.mesh.duplicate()
 inner.mesh.outer_radius=.315
 inner.mesh.inner_radius=.315-depth
 inner.rotation.z=PI/2
 inner.scale.y=.027/depth
 pipe(g,SILVER,Vector3(-.07,0,0),Vector3(.07,0,0),.04)
 if disc:
  var shield=ball(g,"191b22",0,0,0,.062,.609,.609)
  shield.name="CarbonDisc"
  if not meshes.has("disc"):
   var lens=SphereMesh.new()
   lens.radial_segments=24
   lens.rings=46
   meshes["disc"]=lens
  shield.mesh=meshes["disc"]
  shield.material_override=ShaderMaterial.new()
  shield.material_override.shader=preload("kit/disc.gdshader")
 var spokes=0 if disc else (24 if detail else 8)
 for i in spokes:
  var angle=i*TAU/spokes
  var flange=angle+(.58 if i%4<2 else -.58)
  var start=Vector3(.028*(-1 if i%2 else 1),.023*sin(flange),.023*cos(flange))
  pipe(g,"515460",start,Vector3(0,sin(angle),cos(angle))*(.32-depth),.0025)
 if detail:
  hoop(g,"655442" if index in [0,4] and not aero else "414449",Vector3.ZERO,.328,.016).scale.y=2.24
  for s in [-1,1]:
   pipe(g,"3e454c",Vector3(s*.024,0,0),Vector3(s*.032,0,0),.056)
  if depth>.048 and not disc:
   for s in [-1,1]:
    for j in 3:
     var a=j*TAU/3+.28
     var mark=Label3D.new()
     mark.text="FB  //  50"
     mark.font_size=35
     mark.pixel_size=.00073
     mark.outline_size=0
     mark.modulate=Color("aeb6bd")
     mark.position=Vector3(s*.014,.0,.0)+Vector3(0,cos(a),sin(a))*(.315-depth*.5)
     mark.quaternion=Quaternion(Vector3.RIGHT,a)*Quaternion(Vector3.UP,s*PI/2)
     g.add_child(mark)
  var rotor=Vector3(-.043,0,0)
  hoop(g,SILVER,rotor,.081,.013).scale.y=.28
  for i in 6:
   var a=i*TAU/6
   pipe(g,"697482",rotor,rotor+Vector3(0,.073*sin(a),.073*cos(a)),.009)
  pipe(g,SILVER,Vector3(0,.294-depth,0),Vector3(0,.319-depth,0),.006)
 return g

func hoop(parent,colour,at,radius,thickness):
 var ring=shape(parent,4,colour,at,Vector3.ONE)
 ring.mesh=ring.mesh.duplicate()
 ring.mesh.inner_radius=radius-thickness
 ring.mesh.outer_radius=radius
 ring.rotation.z=PI/2
 return ring

# A hollow chainring with a machined edge and individual teeth.
func sprocket_mesh(parent,at,outer,inner,teeth):
 var key="gear-%d-%f-%f"%[teeth,outer,inner]
 if not meshes.has(key):
  var surface=SurfaceTool.new()
  surface.begin(Mesh.PRIMITIVE_TRIANGLES)
  for i in teeth*4:
   var angle=i*TAU/(teeth*4)
   var radial=Vector3(0,sin(angle),cos(angle))
   var radius=outer if i%4 in [1,2] else outer-.0036
   for x in [-.0016,.0016]:
    surface.add_vertex(radial*inner+Vector3.RIGHT*x)
    surface.add_vertex(radial*radius+Vector3.RIGHT*x)
  for i in teeth*4:
   var a=i*4
   var b=(i+1)%(teeth*4)*4
   for pair in [[0,1],[1,3],[3,2],[2,0]]:
    var u=pair[0]
    var v=pair[1]
    for index in [a+u,a+v,b+u,b+u,a+v,b+v]: surface.add_index(index)
  surface.generate_normals()
  meshes[key]=surface.commit()
 var gear=box(parent,"78828d",at.x,at.y,at.z,1,1,1)
 gear.mesh=meshes[key]
 gear.material_override=materials[SILVER].duplicate()
 gear.material_override.albedo_color=Color("858b91")
 gear.material_override.cull_mode=BaseMaterial3D.CULL_DISABLED
 return gear

# Batch only rigid siblings. Animated joints keep their own transforms.
func batch_rigid(parent, moving=[]):
 var groups={}
 for child in parent.get_children():
  if not child is Node3D: continue
  if child.get_child_count()>0:
   batch_rigid(child,moving)
   continue
  if not child is MeshInstance3D or child in moving or not child.visible: continue
  var mat=child.material_override
  if not mat is StandardMaterial3D or mat.albedo_texture or mat.transparency!=BaseMaterial3D.TRANSPARENCY_DISABLED: continue
  if mat.cull_mode!=BaseMaterial3D.CULL_BACK or not plain_materials.has(mat): continue
  var key=[child.mesh,mat.metallic,mat.roughness]
  if not groups.has(key): groups[key]=[]
  groups[key].append(child)
 for key in groups:
  var parts=groups[key]
  if parts.size()<3: continue
  var instances=MultiMesh.new()
  instances.transform_format=MultiMesh.TRANSFORM_3D
  instances.use_colors=true
  instances.mesh=key[0]
  instances.instance_count=parts.size()
  var paint=parts[0].material_override.duplicate()
  paint.albedo_color=Color.WHITE
  paint.vertex_color_use_as_albedo=true
  for i in parts.size():
   instances.set_instance_transform(i,parts[i].transform)
   instances.set_instance_color(i,parts[i].material_override.albedo_color)
   parts[i].free()
  var batch_node=MultiMeshInstance3D.new()
  batch_node.material_override=paint
  batch_node.multimesh=instances
  parent.add_child(batch_node)
