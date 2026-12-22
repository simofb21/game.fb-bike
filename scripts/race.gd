extends RefCounted
const R=preload("res://data/rules.gd")
const TYPES=["rival","slow","car","van","truck","moto","scooter","hole","cone","fence","works","rock","log","gate","trailer"]
var stats=R.stats([0,0,0,0,0])
var meters=0.
var time=0.
var speed=R.SPEED
var peak=R.SPEED
var watts=330.
var energy=100.
var drink=0.
var coins=0
var bonuses=0
var lane=0
var x=0.
var jump=0.
var low=0.
var height=0.
var power=0
var left=0.
var grace=0.
var bump=0.
var training_car=-1.
var end=""
var next=33.
var waves=0
var items=[]
var events=[]
var tutorial=false
var step=0
var rng=RandomNumberGenerator.new()
static func center(d):
 return 5*sin(d*.016)+2*sin(d*.032)
# Synthetic loop from the 1st, 5th, 10th, 25th, 75th, 90th, 95th and
# 99th grade percentiles at 100 m spacing. No route or coordinates stored.
const GRADES=[0.,0.,.0269,.0551,.0269,0.,-.0257,-.0506,-.0637,-.0257,0.,.0654,.0833,.0269,.0182,-.0864,-.0506,0.]
const SPACING=100.
static func elevation(d):
 var sector=fposmod(d/SPACING,GRADES.size())
 var index=floori(sector)
 var t=sector-index
 var h=0.
 for i in index:
  h+=.5*(GRADES[i]+GRADES[i+1])
 # Integral of smoothstep, so the road and the physics share one grade.
 var change=GRADES[(index+1)%GRADES.size()]-GRADES[index]
 return SPACING*(h+GRADES[index]*t+change*t*t*t*(1.-.5*t))
static func grade(d):
 var sector=fposmod(d/SPACING,GRADES.size())
 var i=floori(sector)
 return lerpf(GRADES[i],GRADES[(i+1)%GRADES.size()],smoothstep(0.,1.,sector-i))

func pedal(dt,slope):
 var v=speed/3.6
 var mass=70.+stats[0]
 var effort=330.+64.*smoothstep(0.,.059,slope)
 effort+=stats[5]*2.*smoothstep(.0,.04,slope)
 if power==1: effort+=R.GEL_WATTS
 if energy<15.: effort*=.76+.24*energy/15.
 # Ease off as the descent carries the bike past pedalling speed.
 watts=effort*(1.-smoothstep(47.,65.,speed)*smoothstep(.0,.035,-slope))
 var drag_area=.305-.0032*stats[1]
 if power==2: drag_area*=.66
 if slope<0.:
  drag_area*=1.-.009*stats[6]
  if power==3: drag_area*=.74
 if power==4: drag_area*=.81
 var drive=watts*.975/maxf(2.,v)
 var rolling=.0042-.00007*stats[2]
 var resistance=mass*9.81*(slope+rolling)/sqrt(1.+slope*slope)+.6*drag_area*v*v
 var acceleration=(drive-resistance)/(mass+2.-.16*stats[3])
 if low>0 and slope<0 and acceleration>0: acceleration*=1.+R.TUCK_DESCENT
 var limit=lerpf(R.FLAT_LIMIT,R.MAX_SPEED,smoothstep(0.,.08,-slope))
 speed=clampf(speed+acceleration*3.6*dt,0.,limit)
func action(a):
 if a==1 or a==-1: lane=clampi(lane+a,-1,1)
 if a==2 and jump<=0 and low<=0 and power!=4: jump=.86
 if a==3 and jump<=0 and power!=4: low=1.2
 if tutorial and step<3 and a==[1,2,3][step]: step+=1
func add(k,l,d,rate=1.,air=false):
 items.append({"k":k,"l":l,"d":d,"rate":rate,"air":air})
func generate():
 while next<meters+145:
  var difficulty=clampf(next/1600,0,1)
  var safe=rng.randi_range(-1,1)
  var side=wrapi(safe+1,-1,2)
  var kind=rng.randi_range(0,14)
  if waves<6:
   kind=[2,6,4,7,5,3][waves]
   side=[0,-1,1,0,1,-1][waves]
   safe=wrapi(side+1,-1,2)
  elif waves%3==0: kind=rng.randi_range(2,6)
  var rate=1.5 if kind in [0,2,3,4,5,6] else (.76 if kind==1 else 1.)
  add(kind,side,next,rate)
  var other=-safe-side
  if waves==0 or waves%4==2:
   add(21,other,next)
  elif rng.randf()<.32+.54*difficulty:
   add(rng.randi_range(7,14),other,next)
  for i in 5: add(15,safe,next-8+i*3)
  if waves%2==0:
   var roll=rng.randi_range(1,100)
   var b=0
   while b<4 and roll>R.WEIGHTS[b]:
    roll-=R.WEIGHTS[b]
    b+=1
   if b==3 and grade(next+8)>-.04: b=0
   add(16+b,safe,next+8)
  waves+=1
  next+=36. if waves<6 else lerpf(46.,34.,difficulty)+rng.randf()*7
func collect(b):
 bonuses+=1
 events.append(b)
 if b==0:
  drink=1.45
  energy=minf(100,energy+R.WATER)
  return
 if power==4 and b!=4: return
 if power in [2,4]: grace=1.
 power=b
 left=R.DURATION[b]
 if b==4:
  jump=0
  low=0
  for i in 20: add(15,lane,meters+22+i*5,1.,true)
func tick(dt):
 if end!="": return
 time+=dt
 var slope=grade(meters)
 pedal(dt,slope)
 drink=maxf(0,drink-dt)
 bump=maxf(0,bump-dt)
 peak=maxf(peak,speed)
 meters+=speed*dt/3.6
 energy=maxf(0,energy-dt*(.21+watts/315.)*(.85+stats[0]*.013-stats[2]*.019)*R.COST[power])
 x=move_toward(x,lane*3.,dt*(10.+stats[4]*.42))
 jump=maxf(0,jump-dt)
 low=maxf(0,low-dt)
 height=4*jump*(.86-jump)/.74
 grace=maxf(0,grace-dt)
 if power:
  left=maxf(0,left-dt)
  if power==4: height=4.5*smoothstep(0,.95,minf(left,R.DURATION[4]-left))
  if left<=0:
   if power in [2,4]: grace=1.
   power=0
 if tutorial and meters>training_car:
  add([2,4,6][int(meters/32)%3],-1,meters+28,1.5)
  training_car=meters+32
 if tutorial and step>=3 and step<=5 and not items.any(func(item):return item.k>=15):
  add(12+step,lane,meters+10)
 if not tutorial: generate()
 for i in range(items.size()-1,-1,-1):
  var o=items[i]
  var z=depth(o)
  var k=o.k
  if z< -10 or ((k<15 or k==21) and (power==2 and z<14 or (power==4 or grace>0) and z<6)):
   items.remove_at(i)
   continue
  if absf(x-o.l*3)>(1.23 if k in [2,3,4,9,10,13,14] else .78): continue
  if absf(z)>(3.4 if k in [4,14] else (2.3 if k in [2,3] else (1.25 if k<7 else .7))): continue
  if k==21:
   if height<.23:
    bump=.86
    speed*=.72
    events.append(-2)
   items.remove_at(i)
   continue
  if k>=15:
   if o.air!=(height>2.): continue
   if k==15:
    coins+=1
    events.append(-1)
   else: collect(k-16)
   items.remove_at(i)
   if tutorial:
    step+=1
    if step==6:
     tutorial=false
     next=meters+33
   continue
  if k in [7,8,11,12] and height>.48: continue
  if k in [13,14] and low>0: continue
  end=TYPES[k]
 if energy<=0: end="energy"
func depth(o):
 var delta=o.d-meters
 return delta+(o.rate-1)*clampf(delta,-12,32)
