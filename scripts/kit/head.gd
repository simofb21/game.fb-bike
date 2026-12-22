extends RefCounted

# Horizontal sections in mm, measured from the eye line. Each section gives
# height, half breadth, depth at the front and back, and depth at the temples.
const SECTIONS=[
 [-116.,0.,-76.,-76.,-76.],[-115.,15.,-85.,-62.,-74.],
 [-113.,24.,-90.,-48.,-68.],[-109.,34.,-94.,-33.,-57.],
 [-103.,44.,-96.,-18.,-43.],[-96.,52.,-96.,-6.,-31.],
 [-88.,57.,-96.5,5.,-22.],[-79.,60.,-98.,15.,-17.],
 [-69.,62.,-100.,26.,-12.],[-51.,66.,-101.,55.,-6.],
 [-35.,69.,-98.,78.,-3.],
 [-17.,71.,-97.,93.,-1.],[0.,71.,-96.,99.,0.],
 [16.,72.,-99.,100.,1.],[32.,73.,-98.,98.,2.],
 [52.,71.,-92.,92.,3.],[71.,63.,-80.,81.,4.],
 [87.,49.,-61.,65.,4.],[99.,30.,-37.,42.,4.],
 [105.,14.,-16.,22.,3.],[107.,1.,2.,4.,3.]]
static var meshes={}

static func bump(x,y,w,h):
 return exp(-x*x/(w*w)-y*y/(h*h))

static func relief(x,y,female):
 # Orbital rim, socket, globe and the upper and lower folds of the eyelid.
 var u=x-31.
 var v=y-.065*u
 var z=3.7*bump(u,v-12.,23.,7.)-6.2*bump(u,v,20.,10.)
 if female:
  z+=2.6*bump(u,v,19.,12.)-2.*bump(u,v-12.,23.,8.)
  z+=2.8*bump(x-39.,y+26.,21.,21.)+2.*bump(x-47.,y+51.,16.,18.)
 z+=4.5*bump(u,v,12.,5.6)
 z+=1.2*bump(u,v-4.+.019*u*u,13.,1.9)
 z+=1.3*bump(u,v+4.-.016*u*u,13.,2.2)
 z+=4.8*bump(x-41.,y+22.,20.,16.)-2.8*bump(x-48.,y+49.,14.,16.)
 # Bridge, rounded tip, nostril wings and philtrum.
 var nose=14.*bump(x,y+20.,10.,29.)+12.8*bump(x,y+36.,11.,10.)
 nose+=9.1*bump(x-11.,y+40.,6.1,6.1)-4.*bump(x-9.,y+42.,3.,1.8)
 nose+=5.2*bump(x,y+43.,4.,5.5)
 z+=nose*(.73 if female else 1.)
 z+=1.3*bump(x-4.,y+54.,2.8,7.)
 # Muzzle and two lips meeting at a recessed seam, with a fold above the chin.
 var lip=y+69.-1.4*exp(-pow((x-6.)/5.,2.))-.004*x*x
 if female: lip-=.006*x*x
 z+=6.6*bump(x,y+61.,30.,18.)
 z+=(1.45 if female else 1.)*(2.7*bump(x,lip-3.,18.,4.)+3.5*bump(x,lip+3.4,17.,4.7))
 z-=1.4*bump(x-21.,lip,4.,3.)+1.*bump(x,lip,17.,1.)
 z+=2.6*bump(x,y+98.,25.,12.)-.8*bump(x,y+82.,19.,5.)
 return z

static func mesh(female):
 if meshes.has(female): return meshes[female]
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var row=0
 # Denser samples on the front half of the head, especially around the nose.
 const FRONT=100
 const COUNT=132
 for i in SECTIONS.size()-1:
  var a=SECTIONS[maxi(i-1,0)]
  var b=SECTIONS[i]
  var c=SECTIONS[i+1]
  var d=SECTIONS[mini(i+2,SECTIONS.size()-1)]
  var steps=ceili((c[0]-b[0])/(1.35 if b[0]<16 else 4.))
  for k in range(steps+int(i==SECTIONS.size()-2)):
   var ring=[]
   for j in 5: ring.append(cubic_interpolate(b[j],c[j],a[j],d[j],float(k)/steps))
   var y=ring[0]
   var jaw=1.-smoothstep(-105.,-16.,y)
   var width=ring[1]*(1.-(.023+.056*jaw if female else 0.))
   if female:
    width*=1.-.065*exp(-pow((y+77.)/25.,2.))
   for j in COUNT:
    var angle=PI*(float(j)/FRONT-.5) if j<FRONT else PI*(.5+float(j-FRONT)/(COUNT-FRONT))
    var x=width*sin(angle)
    var z=ring[4]
    if j<FRONT:
     # A slightly flattened front plane gives both eyes a forward gaze.
     var f=maxf(0.,cos(angle))
     z+=(ring[2]-ring[4])*pow(f,.68+.23*jaw)
     if y<40. and y> -116.:
      z-=relief(absf(x),y,female)*smoothstep(.15,.55,f)
    else:
     z-=(ring[3]-ring[4])*cos(angle)
    # The jaw turns under the ear rather than extending horizontally.
    var lower=1.-smoothstep(-116.,-68.,y)
    var under=smoothstep(-76.,-12.,z)*(1.-smoothstep(-100.,-51.,y))
    # Shorten the lower face without moving the mouth or the eye line.
    var height=y+under*9.+lower*(13. if female else 7.)
    if female:
     z+=3.*lower*(1.-smoothstep(-90.,-40.,z))
    st.set_uv(Vector2(x,y))
    st.add_vertex(Vector3(x,height,z)*.001)
    if row:
     var n=row*COUNT+j
     var next=row*COUNT+(j+1)%COUNT
     for index in [n-COUNT,next-COUNT,n,next-COUNT,next,n]: st.add_index(index)
   row+=1
 st.generate_normals()
 meshes[female]=st.commit()
 return meshes[female]

# One continuous helix folding around the concha, mirrored for the other side.
static func ear():
 if meshes.has("ear"): return meshes.ear
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var rings=[[.01,2.],[.18,3.],[.33,6.],[.44,11.],[.56,9.],[.68,7.],[.8,12.],[.9,13.],[.99,9.],[1.,5.],[.94,-1.],[.75,-7.],[.01,-10.]]
 const SIDES=40
 for i in rings.size():
  for j in SIDES:
   var a=TAU*j/SIDES
   var y=sin(a)*rings[i][0]
   var z=cos(a)*rings[i][0]*(1.+.21*y)
   var lobe=bump(y+.74,z,.27,.68)
   var x=lerpf(rings[i][1],8.,lobe)+6.*bump(y+.15,z+.47,.17,.22)
   st.add_vertex(Vector3(x,29.*y,14.*z)*.001)
   if i:
    var n=i*SIDES+j
    var next=i*SIDES+(j+1)%SIDES
    for k in [n-SIDES,n,next-SIDES,next-SIDES,n,next]: st.add_index(k)
 st.generate_normals()
 meshes.ear=st.commit()
 return meshes.ear

# Swept locks in portrait view. Control points and radii are in millimetres.
static func waves(length,style):
 var key=Vector2i(length,style)
 if meshes.has(key): return meshes[key]
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var start=0
 const SIDES=16
 for side in [-1,1]:
  for layer in 7:
   var depth=layer*26.
   var part=22.-style*19.
   var sweep=side*part
   var path=Curve3D.new()
   path.bake_interval=1.
   var fall=pow((depth-60.)/85.,2.)
   var root=-71.+depth*.89
   var points=[Vector3(sweep,100.-fall*32.,root),Vector3(32.+sweep*.64,99.-fall*31.,root),Vector3(59.,62.-fall*23.,root),Vector3(72.,18.,-52.+depth)]
   if layer==0:
    points[2]=Vector3(52.+sweep*.46,49.+sweep*.55,-84.)
    points[3]=Vector3(68.,13.+sweep*.55,-67.)
   for i in 7:
    var phase=i*1.28+layer*1.1+side*.57
    var y= -23.-i*((24. if length==3 else 14.)+2.7*sin(layer*2.+side))
    points.append(Vector3(76.-maxf(0.,layer-4.)*24.+sin(phase)*(9.+style*2.)+i*2.,y,-46.+depth+cos(phase)*18.))
   for i in points.size():
    var handle=(points[mini(i+1,points.size()-1)]-points[maxi(i-1,0)])/6.
    path.add_point(points[i],-handle,handle)
   var total=path.get_baked_length()
   for i in 65:
    var t=i/64.
    var pos=path.sample_baked(total*t)
    var tangent=(path.sample_baked(minf(total,total*t+1.))-path.sample_baked(maxf(0.,total*t-1.))).normalized()
    var across=tangent.cross(Vector3.BACK).normalized()
    var along=across.cross(tangent)
    var radius=(.6+.4*smoothstep(0.,.16,t))*(1.-.98*smoothstep(.76,1.,t))
    for j in SIDES:
     var a=TAU*j/SIDES
     var v=pos+radius*(across*cos(a)*(14.+2.*sin(t*16.+layer))+along*sin(a)*22.)
     var normal=(across*cos(a)*1.5+along*sin(a)).normalized()
     normal.x*=side
     v.x*=side
     st.set_normal(normal)
     st.set_uv(Vector2(float(j)/SIDES,t))
     st.add_vertex(v*.001)
     if i:
      var n=start+i*SIDES+j
      var next=start+i*SIDES+(j+1)%SIDES
      for index in [n-SIDES,next-SIDES,n,next-SIDES,next,n]: st.add_index(index)
   start+=65*SIDES
 meshes[key]=st.commit()
 return meshes[key]
