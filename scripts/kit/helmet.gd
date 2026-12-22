extends RefCounted

# Longitudinal sections in millimetres: distance from head centre,
# half-width, crown height, lower edge. The nose points towards -Z.
const ROAD=[
 [-138,1,55,53],[-130,41,83,49],[-112,71,109,48],
 [-83,94,130,48],[-43,109,146,47],[0,115,152,42],
 [43,113,148,31],[85,103,135,13],[116,85,110,3],
 [136,58,80,2],[145,33,56,4],[148,0,13,13]]
const AERO=[
 [-143,1,56,54],[-137,41,83,49],[-119,72,109,47],
 [-91,94,132,49],[-48,109,150,50],[-3,116,156,46],
 [45,116,151,31],[88,109,140,9],[121,90,120,0],
 [144,66,95,2],[155,42,68,6],[162,0,20,20]]
const VENTED=[
 [-140,1,55,53],[-132,42,84,48],[-113,77,115,46],
 [-86,97,135,48],[-44,114,153,49],[0,118,158,44],
 [47,116,154,29],[90,106,140,6],[119,88,114,-2],
 [138,62,88,-3],[149,36,60,1],[153,0,14,14]]
const TIME_TRIAL=[
 [-155,1,46,44],[-149,43,78,40],[-131,77,108,38],
 [-98,101,135,39],[-65,115,153,41],[-33,122,163,25],
 [-14,124,165,-28],[12,125,166,-55],[48,121,161,-40],
 [86,109,149,-9],[119,90,129,9],[149,70,109,18],
 [176,48,88,28],[192,29,71,35],[201,0,47,47]]
static var cache={}

static func mesh(model,liner):
 var key=model*2+int(liner)
 if cache.has(key): return cache[key]
 var profile=[ROAD,AERO,ROAD,VENTED,TIME_TRIAL][model]
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var sides=48
 var steps=4
 var bands=(profile.size()-1)*steps
 for i in bands+1:
  var n=mini(floori(float(i)/steps),profile.size()-2)
  var t=float(i-n*steps)/steps
  var section=[]
  for k in 4:
   section.append(cubic_interpolate(profile[n][k],profile[n+1][k],profile[maxi(0,n-1)][k],profile[mini(n+2,profile.size()-1)][k],t))
  var z=section[0]
  var along=(z-profile[0][0])/(profile.back()[0]-profile[0][0])
  if liner: z*=.958
  for j in sides+1:
   var u=float(j)/sides
   var a=(u-.5)*PI
   var x=sin(a)*section[1]
   var h=pow(maxf(cos(a),0.),.87)
   var y=lerpf(section[3],section[2],h)
   # Turn the rim inward below the widest point and tuck the foam inside.
   x*=1.-.065*smoothstep(1.34,1.57,absf(a))
   # Round the crown down towards the nape and pull the rim inwards.
   var back=smoothstep(60.,profile.back()[0],section[0])
   x*=1.-.12*back*(1.-h)
   var depth=z-7.*back*(1.-h)*smoothstep(0.,38.,section[1])
   if liner:
    x*=.94
    y-=6.5
   st.set_uv(Vector2(u,along))
   st.add_vertex(Vector3(x,y,depth)*.001)
 for i in bands:
  for j in sides:
   var a=i*(sides+1)+j
   var b=a+sides+1
   for index in [a,a+1,b,b,a+1,b+1]: st.add_index(index)
 if liner:
  # Close the underside of the overhang behind the head.
  for i in bands:
   var a=i*(sides+1)
   var b=a+sides+1
   for index in [a,b,a+sides,b,b+sides,a+sides]: st.add_index(index)
 st.generate_normals()
 cache[key]=st.commit()
 return cache[key]
