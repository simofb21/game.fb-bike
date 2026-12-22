extends RefCounted

static var parts={}
const SIDES=24

# Sections in millimetres. Transport the section axes through the bend.
static func sweep(parent,key,path,radii,axis,side=1):
 if not parts.has(key):
  var surface=SurfaceTool.new()
  surface.begin(Mesh.PRIMITIVE_TRIANGLES)
  var previous=path[0]
  var length=0.
  var ring=0
  for i in range(path.size()-1):
   var steps=12 if key=="Wing" else 6
   for k in range(steps+int(i==path.size()-2)):
    var t=float(k)/steps
    var a=path[i]
    var b=path[i+1]
    var before=path[maxi(0,i-1)] if i else a+(a-b)
    var after=path[mini(i+2,path.size()-1)] if i+2<path.size() else b+(b-a)
    var center=a.cubic_interpolate(b,before,after,t)
    var tangent=(a.cubic_interpolate(b,before,after,t+.001)-a.cubic_interpolate(b,before,after,t-.001)).normalized()
    axis=axis.slide(tangent).normalized()
    var up=tangent.cross(axis)
    length+=center.distance_to(previous)
    previous=center
    var size=radii[i].lerp(radii[i+1],smoothstep(0.,1.,t))
    for j in SIDES+1:
     var u=float(j)/SIDES
     var x=cos(u*TAU)
     var y=sin(u*TAU)
     var power=.47 if key=="Stem" else lerpf(.58,1.,smoothstep(105.,148.,length)) if key=="Wing" else .85
     var dx=axis*signf(x)
     var dy=up*signf(y)
     surface.set_normal((dx*pow(absf(x),2.-power)/size.x+dy*pow(absf(y),2.-power)/size.y).normalized())
     surface.set_uv(Vector2(u,length))
     surface.add_vertex((center+dx*size.x*pow(absf(x),power)+dy*size.y*pow(absf(y),power))*.001)
     if ring and j:
      var n=ring*(SIDES+1)+j
      for index in [n-SIDES-2,n-1,n-SIDES-1,n-SIDES-1,n-1,n]:
       surface.add_index(index)
    ring+=1
  var finish=ShaderMaterial.new()
  finish.shader=preload("cockpit.gdshader")
  finish.set_shader_parameter("wing",key=="Wing")
  finish.set_shader_parameter("rubber",key=="Hood")
  surface.set_material(finish)
  parts[key]=surface.commit()
 var piece=MeshInstance3D.new()
 piece.mesh=parts[key]
 piece.scale.x=side
 parent.add_child(piece)
 return piece

static func build(bike,head,detail):
 var base=head.z+.016
 var stem=sweep(bike,"Stem",[Vector3(0,905,25),Vector3(0,905,20),Vector3(0,905,0),Vector3(0,905,-64),Vector3(0,905,-99)],
  [Vector2(.2,.2),Vector2(19,13),Vector2(22,14),Vector2(19,12),Vector2(32,10)],Vector3.RIGHT)
 stem.position.z=base
 stem.scale.z=(base+.49)/.099
 if detail:
  var cap=Vector3(0,.919,base)
  bike.pipe(bike,"303338",cap,cap+Vector3.UP*.0015,.028)
  bike.pipe(bike,"090b0e",cap,cap+Vector3.UP*.002,.007)
 else:
  bike.pipe(bike,"16191e",head,Vector3(0,.905,base),.036)
 for s in [-1,1]:
  sweep(bike,"Wing",[Vector3(0,905,-490),Vector3(74,905,-486),Vector3(139,905,-481),Vector3(171,905,-484),Vector3(197,904,-502),Vector3(206,899,-540),Vector3(210,872,-573),Vector3(215,825,-584),Vector3(220,784,-566),Vector3(224,761,-521),Vector3(228,747,-432)],
   [Vector2(30,11),Vector2(26,10),Vector2(20,11),Vector2(16,16),Vector2(16,16),Vector2(16,16),Vector2(16,16),Vector2(16,16),Vector2(16,16),Vector2(16,16),Vector2(16,16)],Vector3.FORWARD,s)
  sweep(bike,"Hood",[Vector3(205,900,-524),Vector3(207,899,-550),Vector3(207,903,-575),Vector3(205,924,-590),Vector3(203,946,-596),Vector3(203,956,-597)],
   [Vector2(14,14),Vector2(18,19),Vector2(20,26),Vector2(19,21),Vector2(16,16),Vector2(.3,.3)],Vector3.RIGHT,s)
  sweep(bike,"Lever",[Vector3(208,913,-594),Vector3(210,893,-605),Vector3(213,852,-616),Vector3(217,814,-618),Vector3(220,790,-612),Vector3(220,786,-611)],
   [Vector2(13,10),Vector2(11,8),Vector2(8,5),Vector2(8,4),Vector2(10,5),Vector2(.2,.2)],Vector3.RIGHT,s)
  var end=Vector3(s*.228,.747,-.432)
  bike.pipe(bike,"36393d",end-Vector3.BACK*.003,end+Vector3.BACK*.004,.033)
  if detail:
   bike.pipe(bike,"101216",end,end+Vector3.BACK*.005,.028)
   bike.ball(bike,"54565b",s*.225,.909,-.591,.005,.009,.009)
