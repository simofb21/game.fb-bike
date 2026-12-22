extends RefCounted

# Horizontal sections in mm, measured from the eye line. Each section gives
# height, half breadth, depth at the front and back, and depth at the temples.
const SECTIONS=[
 [-116.,1.,-79.,-77.,-78.],[-115.,12.,-87.,-63.,-75.],
 [-111.,23.,-94.,-40.,-62.],[-104.,33.,-94.,-22.,-52.],
 [-94.,46.,-94.,-3.,-37.],[-83.,55.,-94.,11.,-23.],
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
 z+=4.5*bump(u,v,12.,5.6)
 z+=1.2*bump(u,v-4.+.019*u*u,13.,1.9)
 z+=1.3*bump(u,v+4.-.016*u*u,13.,2.2)
 z+=4.8*bump(x-41.,y+22.,20.,16.)-2.8*bump(x-48.,y+49.,14.,16.)
 # Bridge, rounded tip, nostril wings and philtrum.
 var nose=14.*bump(x,y+20.,10.,29.)+12.8*bump(x,y+36.,11.,10.)
 nose+=9.1*bump(x-11.,y+40.,6.1,6.1)-4.*bump(x-9.,y+42.,3.,1.8)
 nose+=5.2*bump(x,y+43.,4.,5.5)
 z+=nose*(.87 if female else 1.)
 z+=1.3*bump(x-4.,y+54.,2.8,7.)
 # Muzzle and two lips meeting at a recessed seam, with a fold above the chin.
 var lip=y+69.-1.4*exp(-pow((x-6.)/5.,2.))-.004*x*x
 z+=6.6*bump(x,y+61.,30.,18.)
 z+=(1.2 if female else 1.)*(2.7*bump(x,lip-3.,18.,4.)+3.5*bump(x,lip+3.4,17.,4.7))
 z-=1.4*bump(x-21.,lip,4.,3.)+1.*bump(x,lip,17.,1.)
 z+=2.3*bump(x,y+98.,21.,12.)-1.6*bump(x,y+82.,16.,4.)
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
  var steps=ceili((c[0]-b[0])/(1.35 if b[0]>=-82 and b[0]<16 else 4.))
  for k in range(steps+int(i==SECTIONS.size()-2)):
   var ring=[]
   for j in 5: ring.append(cubic_interpolate(b[j],c[j],a[j],d[j],float(k)/steps))
   var y=ring[0]
   var jaw=1.-smoothstep(-105.,-16.,y)
   var width=ring[1]*(1.-(.023+.056*jaw if female else 0.))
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
    var under=smoothstep(-87.,-24.,z)*(1.-smoothstep(-104.,-51.,y))
    st.add_vertex(Vector3(x,y+under*12.,z)*.001)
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
