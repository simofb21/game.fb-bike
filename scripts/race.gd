extends RefCounted
const R=preload("res://data/rules.gd")
const TYPES=["rival","slow","car","van","truck","moto","scooter","hole","cone","fence","works","rock","log","gate","trailer"]
var stats=R.stats([0,0,0,0,0])
var meters=0.
var time=0.
var speed=R.SPEED
var peak=R.SPEED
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
static func elevation(d):
 return 2.7*sin(d*.019)-1.35*sin(.038*d)
static func grade(d):
 return .0513*(cos(.019*d)-cos(.038*d))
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
 var target=minf(R.MAX_SPEED,R.SPEED+meters*.023+time*.025)
 target+=stats[1]*.006*target-slope*(95.-stats[5]*5 if slope>0 else 115.+stats[6]*6)+R.BOOST[power]
 var acceleration=6+stats[3]*.6
 target*=.88 if energy<15 else 1.
 if low>0 and slope<0 and speed<target: acceleration*=1.+R.TUCK_DESCENT
 speed=move_toward(speed,target,dt*acceleration)
 drink=maxf(0,drink-dt)
 bump=maxf(0,bump-dt)
 peak=maxf(peak,speed)
 meters+=speed*dt/3.6
 energy=maxf(0,energy-dt*(.53+speed*.019+minf(time/650,.32))*maxf(.38,1+slope*6)*(.85+stats[0]*.013-stats[2]*.019)*R.COST[power])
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
