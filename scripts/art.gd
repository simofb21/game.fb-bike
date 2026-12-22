extends Node3D
const R=preload("res://data/rules.gd")
const DARK="161b25"
const WHITE="f5f4ed"
const SILVER="a6b0bd"
const LIME="bdff24"
static var materials={}
static var meshes={}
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
    primitive.radial_segments=14
    primitive.rings=8
   2,3:
    primitive=CylinderMesh.new()
    primitive.radial_segments=12
    if type==3: primitive.top_radius=.04
   4:
    primitive=TorusMesh.new()
    primitive.inner_radius=.305
    primitive.outer_radius=.34
    primitive.rings=40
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
func wheel(p,z,index,detail):
 var g=group(p,Vector3(0,.34,z))
 var rim=shape(g,4,DARK,Vector3.ZERO,Vector3.ONE)
 rim.rotation.z=PI/2
 var depth=[.02,.035,.075,.06,.085][index]
 var inner=shape(g,4,[SILVER,"505565","202531","333847","524734"][index],Vector3.ZERO,Vector3.ONE)
 inner.mesh=inner.mesh.duplicate()
 inner.mesh.outer_radius=.315
 inner.mesh.inner_radius=.315-depth
 inner.rotation.z=PI/2
 inner.scale.y=.027/depth
 pipe(g,SILVER,Vector3(-.07,0,0),Vector3(.07,0,0),.04)
 for i in (18 if detail else 6):
  var angle=i*TAU/(18 if detail else 6)
  pipe(g,"515460",Vector3(.03*(-1 if i%2 else 1),0,0),Vector3(0,.31*sin(angle),.31*cos(angle)),.004)
 if detail:
  var rotor=Vector3(-.043,0,0)
  hoop(g,SILVER,rotor,.081,.013).scale.y=.28
  for i in 6:
   var a=i*TAU/6
   pipe(g,"697482",rotor,rotor+Vector3(0,.073*sin(a),.073*cos(a)),.009)
  pipe(g,SILVER,Vector3(0,.279,0),Vector3(0,.317,0),.006)
 return g

func hoop(parent,colour,at,radius,thickness):
 var ring=shape(parent,4,colour,at,Vector3.ONE)
 ring.mesh=ring.mesh.duplicate()
 ring.mesh.inner_radius=radius-thickness
 ring.mesh.outer_radius=radius
 ring.rotation.z=PI/2
 return ring
