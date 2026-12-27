extends RefCounted
const R=preload("res://data/rules.gd")
const TYPES=["rival","slow","car","van","truck","moto","scooter","hole","cone","fence","works","rock","log","gate","trailer"]
var stats=R.stats([0,0,0,0,0])
var meters=0.
var time=0.
var ride_time=0.
var pace=1.
var safe_lane=0
var missed_supply=false
const TOP=preload("res://data/rules.gd").TOP_EQUIPMENT
static var reference=R.stats(TOP)
var speed=R.SPEED
var peak=R.SPEED
var watts=R.CRUISE_WATTS
var energy=100.
var drink=0.
var distance_reward=0
var reward_until=0.
var coins=0
var pickups=0
var hurdles=0
var climbs=0
var was_climbing=false
var first_km=0.
var exposed=0.
var longest_exposed=0.
var bonuses=0
var danger_coins=0
var lane=0
var x=0.
var jump=0.
var auto_tuck=false
var low=0.
var passage=null
var tucked: bool:
 get: return auto_tuck or low>0. or passage!=null
var height=0.
var power=0
var left=0.
var grace=0.
var bump=0.
var training_car=-1.
var end=""
var next=33.
var waves=0
static var item_serial=0
var items=[]
var events=[]
var ride_event=""
var event_until=0.
var next_pickup=23
var next_event=R.EVENT_START
var rest_until=0.
var tutorial=false
var step=0
var rng=RandomNumberGenerator.new()
# Name, metres, qualifying seconds, climb, descent and repeats.
const ROUTES=[
 ["Riviera",600,63,.025,.04,1],["Colli",750,76,.035,.05,2],
 ["Pineta",900,89,.045,.055,2],["Valle Bianca",1050,101,.05,.065,1],
 ["Lago",1200,113,.035,.05,3],["Notturna",1350,124,.055,.07,2],
 ["Passo Alto",1500,136,.065,.08,2],["Dolomiti",1650,145,.07,.085,3],
 ["Ghiacciaio",1800,156,.075,.09,2],["Cima FB",2000,170,.08,.09,4]]
# Only time trials use this boost. Keep pedal physics independent of pickups.
const TRIAL_LIMIT=132.
const TRIAL_HAZARDS=[2,3,4,7,8,9,10,11,12,13,14]
var bottles=0
var pedal_speed=R.SPEED
var boost_flash=0.
var route=-1
var length_m=0.
var reserve_time=0.
# Ten samples per second, in centimetres. The final interval can be shorter.
var trace=[0,0,0]
func record_position():
 trace.append(roundi(meters*100.))
 trace.append(roundi(x*100.))
 trace.append(roundi(height*100.))

static func replay(samples,best,seconds):
 var at=clampf(seconds,0.,best)
 var i=mini(floori(at*10.),samples.size()/3-2)
 var weight=clampf((at-i*.1)/maxf(.00001,minf(.1,best-i*.1)),0.,1.)
 var j=3*i
 return Vector3(samples[j],samples[j+1],samples[j+2]).lerp(Vector3(samples[j+3],samples[j+4],samples[j+5]),weight)*.01

func configure(i):
 route=i
 length_m=ROUTES[i][1]
 rng.seed=8027+i

func slope_now():
 if route<0: return 0. if tutorial else grade(time)
 var spec=ROUTES[route]
 var u=fposmod(meters/length_m*spec[5],1.)
 return spec[3]*(smoothstep(.1,.18,u)-smoothstep(.39,.47,u))-spec[4]*(smoothstep(.5,.58,u)-smoothstep(.83,.91,u))

func generate_trial():
 while next<minf(length_m-7.,meters+145.):
  var side=safe_lane
  safe_lane=(-1 if rng.randi()%2 else 1) if side==0 else 0
  # Both closed lanes are dangerous. The opening always moves one lane.
  var hazard=TRIAL_HAZARDS[rng.randi()%TRIAL_HAZARDS.size()]
  add(hazard,side,next)
  add(TRIAL_HAZARDS[rng.randi()%TRIAL_HAZARDS.size()],-side-safe_lane,next)
  # Red gels reward a late switch. Blue bottles are on the coin line.
  if waves%2==1: add(17,side,next-10.5)
  elif waves%4==0: add(16,safe_lane,next-2.)
  for j in 5: add(15,safe_lane,next-8.+3*j)
  waves+=1
  next+=rng.randf_range(18.,21.)

func boosted_speed():
 # Each pickup closes part of the gap to the limit, even on a descent.
 return lerpf(pedal_speed,TRIAL_LIMIT,1.-pow(.92,bottles))

func scenery():
 if route>=0: return [0,1,4,3,0,5,2,2,3,2][route]+meters/length_m*1.6
 return floor(time/60.)+smoothstep(54.,60.,fposmod(time,60.))

static func center(d):
 return 5*sin(d*.016)+2*sin(d*.032)
# Timed relief, with smooth transitions into the climb and descent.
static func grade(seconds):
 var phase=fposmod(seconds,60.)
 return .055*(smoothstep(36.,39.,phase)-smoothstep(45.,48.,phase)) \
  -.09*(smoothstep(48.,51.,phase)-smoothstep(57.,60.,phase))

static func progression(seconds):
 # Front-load the acceleration, then keep tightening the course.
 var t=clampf(seconds/R.PROGRESSION_SECONDS,0.,1.)
 return 2.*t/(1.+t)

static func course_pressure(seconds):
 var overtime=maxf(0.,seconds-R.PROGRESSION_SECONDS)
 return .8*progression(seconds)+.2*overtime/(overtime+150.)

func gold_multiplier():
 return 6*(1+floori((time+.0000001)/60.)) if ride_event=="@gold_rush" else 1

func pedal(dt,slope):
 var v=speed/3.6
 var mass=70.+stats[0]
 # Estimated effort at the pedals. The GPX contains elevation but no power samples.
 var effort=lerpf(R.CRUISE_WATTS,R.CLIMB_WATTS,smoothstep(0.,.07,slope))
 if power==1: effort+=R.GEL_WATTS
 var fatigue=smoothstep(0.,60.,energy)
 effort*=.36+.64*fatigue
 var coast=smoothstep(42.,60.,speed)*smoothstep(0.,.035,-slope)
 watts=effort*(1.-coast)
 # Still air, reference time-trial setup. Equipment changes losses, not rider watts.
 var drag_area=.235+.005*(reference[1]-stats[1])
 if power==2: drag_area*=.66
 if slope<0.:
  drag_area*=1.+.008*(reference[6]-stats[6])
  if power==3: drag_area*=.74
 if power==4: drag_area*=.81
 var rolling=.0035+.0001*(reference[2]-stats[2])
 var resistance=mass*9.81*(slope+rolling)/sqrt(1.+slope*slope)+.6*drag_area*v*v
 var efficiency=.975+.001*stats[5]*smoothstep(0.,.04,slope)
 var acceleration=(watts*efficiency/maxf(1.,v)-resistance)/(mass+2.-.16*stats[3])
 if tucked and slope<0 and acceleration>0: acceleration*=1.+R.TUCK_DESCENT
 # Preserve momentum over a crest. The final reserve tapers speed even downhill.
 var limit=lerpf(R.FLAT_LIMIT,R.MAX_SPEED,smoothstep(0.,.08,-slope))
 var ceiling=minf(maxf(limit,speed),R.MAX_SPEED*clampf(energy/22.,0.,1.))
 speed=clampf(speed+acceleration*3.6*dt,0.,ceiling)
func equip(equipment):
 stats=R.stats(equipment)
 auto_tuck=equipment[0]==R.CRONO_BIKE

func action(a):
 if a==1 or a==-1: lane=clampi(lane+a,-1,1)
 if a==2 and jump<=0 and low<=0 and (passage==null or auto_tuck) and power!=4: jump=.86
 if a==3 and not auto_tuck and jump<=0 and power!=4: low=1.2
 if tutorial and step<3 and a==[1,2,3][step]: step+=1
func add(k,l,d,rate=1.,air=false):
 item_serial+=1
 items.append({"id":item_serial,"k":k,"l":l,"d":d,"rate":rate,"air":air})
func add_event_items(distance,safe,other):
 var config=R.RIDE_EVENTS[ride_event]
 for offset in config.extra_coins:
  add(15,safe,distance+offset)
  items.back().temporary=true
 if config.hazard>=0:
  # A trailer extends 3.4 m past its centre. A cone at +4 m would
  # overlap its exit. Check both new waves and those staged before the event.
  for obstacle in items:
   if obstacle.l==other and obstacle.k in [13,14] and absf(obstacle.d-distance)<1.:
    return
  add(config.hazard,other,distance+4.)
  items.back().temporary=true

func start_event(id):
 if ride_event!="" or time<rest_until: return
 ride_event=id
 event_until=time+R.RIDE_EVENTS[id].seconds
 # The road is generated 145 m ahead. Include existing waves with reaction time.
 for i in items.size():
  var marker=items[i]
  if marker.has("other") and marker.d-meters>=30.:
   add_event_items(marker.d+8.,marker.l,marker.other)

func stop_event():
 if ride_event=="": return
 ride_event=""
 event_until=0.
 rest_until=time+R.EVENT_REST
 for i in range(items.size()-1,-1,-1):
  if items[i].has("temporary"): items.remove_at(i)

func update_event():
 if ride_event!="" and time>=event_until: stop_event()

func generate():
 while next<meters+145:
  var difficulty=course_pressure(time)
  # The indicated opening moves at most one lane, including at maximum pace.
  var safe=safe_lane
  if rng.randf()<.60+.38*difficulty:
   safe=0 if safe_lane!=0 else (-1 if rng.randi()%2==0 else 1)
  var side=wrapi(safe+(1 if rng.randi()%2 else -1),-1,2)
  var kind=rng.randi_range(0,14)
  if waves<6:
   kind=[2,6,4,7,5,3][waves]
   side=[0,-1,1,0,1,-1][waves]
   safe=[1,0,-1,-1,0,1][waves]
  elif waves%3==0: kind=rng.randi_range(2,6)
  safe_lane=safe
  var rate=1.5 if kind in [0,2,3,4,5,6] else (.76 if kind==1 else 1.)
  add(kind,side,next,rate)
  var other=-safe-side
  if waves==0 or waves%7==2:
   add(21,other,next)
  elif rng.randf()<.42+.58*difficulty:
   add(rng.randi_range(7,14),other,next)
  add(15,safe,next-8)
  items.back().other=other
  row_exits.append(next+4.)
  for i in range(1,5): add(15,safe,next-8+i*3)
  if ride_event!="": add_event_items(next,safe,other)
  # In the gap before the trail, with space to jump or switch lanes.
  if next-14.>=next_event and ride_event=="" and time>=rest_until:
   add(next_pickup,safe,next-14.)
   next_pickup=23 if next_pickup==22 else 22
   next_event=next-14.+R.EVENT_INTERVAL
  if waves%3==0:
   var roll=rng.randi_range(1,100)
   var b=0
   while b<4 and roll>R.WEIGHTS[b]:
    roll-=R.WEIGHTS[b]
    b+=1
   if b==3 and grade(time+(next-meters)/maxf(1.,speed*pace/3.6))>-.04: b=0
   if missed_supply and b>1: b=0
   missed_supply=b>1
   add(16+b,safe,next-3)
  waves+=1
  next+=(35. if waves<=3 else lerpf(35.,26.,difficulty))+rng.randf()*2.
func collect(b):
 bonuses+=1
 events.append(b)
 if route>=0 and b in [0,1]:
  bottles+=1
  energy=minf(100.,energy+(R.WATER if b==0 else R.GEL_ENERGY))
  boost_flash=1.
  speed=boosted_speed()
  peak=maxf(peak,speed)
  return
 if b==0:
  drink=1.45
  energy=minf(100,energy+R.WATER)
  return
 if b==1: energy=minf(100.,energy+R.GEL_ENERGY)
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
 if not tutorial: update_event()
 var slope=slope_now()
 if route>=0: speed=pedal_speed
 pedal(dt,slope)
 if route>=0:
  pedal_speed=speed
  speed=boosted_speed()
  boost_flash=maxf(0.,boost_flash-dt)
 var scale=1. if tutorial or route>=0 else lerpf(1.,R.MAX_TIME_SCALE,progression(time))
 # Keep room for a lane change even in a boosted descent.
 pace=minf(scale,R.MAX_SCROLL/maxf(.01,speed/3.6)/R.DANGER_SCALE)
 if route>=0: pace=1.
 if ride_event=="@danger_zone": pace*=R.DANGER_SCALE
 var ride_dt=dt*pace
 ride_time+=ride_dt
 drink=maxf(0,drink-dt)
 bump=maxf(0,bump-dt)
 peak=maxf(peak,speed)
 var previous_meters=meters
 meters+=speed*ride_dt/3.6
 if meters>=1000 and first_km==0.: first_km=time
 if was_climbing and slope<=0.: climbs+=1
 was_climbing=slope>0.
 if not tutorial and route<0:
  var quarters=floori(meters/250.)-floori(previous_meters/250.)
  if quarters>0:
   distance_reward=50*quarters+150*(floori(meters/1000.)-floori(previous_meters/1000.))
   coins+=distance_reward
   reward_until=time+2.
   events.append(-1)
 energy=maxf(0,energy-dt*(.46+watts/305.)*(.85+stats[0]*.013-stats[2]*.019)*R.COST[power])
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
 if route>=0: generate_trial()
 elif not tutorial: generate()
 var passed=0
 var previous_passage=passage
 passage=null
 for i in range(items.size()-1,-1,-1):
  var o=items[i]
  var z=depth(o)
  var k=o.k
  if z< -10 or ((k<15 or k==21) and (power==2 and z<14 or (power==4 or grace>0) and z<6)):
   items.remove_at(i)
   continue
  var width=1.23 if k in [2,3,4,9,10,13,14] else .78
  if route>=0 and k<15: width+=.23
  if absf(x-o.l*3)>width: continue
  if absf(z)>(3.4 if k in [4,14] else (2.3 if k in [2,3] else (1.25 if k<7 else .7))): continue
  if k==21:
   if height<.23:
    bump=.86
    speed*=.72
    events.append(-2)
   items.remove_at(i)
   continue
  if R.EVENT_PICKUPS.has(k):
   if height<.23 and ride_event=="" and time>=rest_until:
    bonuses+=1
    events.append(1)
    items.remove_at(i)
    start_event(R.EVENT_PICKUPS[k])
   continue
  if k>=15:
   if o.air!=(height>2.): continue
   if k==15:
    coins+=gold_multiplier()
    pickups+=1
    if ride_event=="@danger_zone": danger_coins+=1
    events.append(-1)
   else: collect(k-16)
   items.remove_at(i)
   if tutorial:
    step+=1
    if step==6:
     tutorial=false
     next=meters+33
   continue
  if k in [7,8,11,12] and height>.48:
   if not o.has("cleared"):
    hurdles+=1
    o.cleared=true
   continue
  if k in [13,14] and (auto_tuck or low>0 or is_same(previous_passage,o)):
   # Keep a successful duck only while this obstacle overlaps the rider.
   passage=o
   low=0.
   continue
  end=TYPES[k]
 if not tutorial:
  exposed=0. if power in [2,4] or grace>0 else exposed+dt
  longest_exposed=maxf(longest_exposed,exposed)
 if energy<=0:
  watts=0.
  speed=0.
  end="energy"
 if route>=0 and meters>=length_m and end=="":
  time-=(meters-length_m)*3.6/maxf(speed,.01)
  meters=length_m
  end="finish"
 if route>=0 and (end=="finish" or time+1e-8>=trace.size()/3*.1): record_position()
 if not tutorial and route<0: update_task(dt,passed)
 if end!="": stop_event()
func depth(o):
 var delta=o.d-meters
 return delta+(o.rate-1)*clampf(delta,-12,32)

# Challenges run on the adventure clock and never change the road RNG.
const TASK_TARGETS=[30,5,5,10,5]
var task_id=-1
var task_progress=0.
var task_until=0.
var next_task=6.
var row_exits=[]
var task_lane=0
var task_serial=0
var task_pickups=0
var combo=0
var combo_xp=0
var combo_until=0.

func begin_task(id,duration):
 task_id=id
 task_progress=0.
 task_pickups=pickups
 task_lane=lane
 task_until=time+duration

func update_task(dt,passed):
 if task_id<0:
  if time<next_task: return
  var phase=fposmod(time,60.)
  if power==4 and left>=5.2: begin_task(4,5.2)
  elif phase>=45. and phase<50.: begin_task(2 if int(time/60.)%2==0 else 3,60.-phase)
  elif phase<18.:
   begin_task(task_serial%2,20.)
   task_serial+=1
  return
 match task_id:
  0: task_progress=pickups-task_pickups
  1: task_progress=0. if power in [2,4] or grace>0 else task_progress+passed
  2: task_progress=task_progress+dt if speed>=45 else 0.
  3: task_progress=task_progress+dt if grade(time)<0 and bump<=0 else 0.
  4:
   if lane!=task_lane or power!=4: task_until=time
   else: task_progress+=dt
 if task_progress>=TASK_TARGETS[task_id] and end=="":
  combo=mini(5,combo+1)
  combo_xp+=20*combo
  combo_until=time+2.5
 elif time<task_until and end=="": return
 else: combo=0
 task_id=-1
 next_task=time+6.
