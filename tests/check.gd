extends SceneTree
const Race=preload("res://scripts/race.gd")
const Profile=preload("res://scripts/profile.gd")
const R=preload("res://data/rules.gd")
var checks=0
var failures=0
func check(ok,msg):
 checks+=1
 if not ok:
  failures+=1
  printerr("FAIL ",msg)
func idle():
 var r=Race.new()
 r.next=1e9
 return r
func _initialize():
 var all_rewards=Profile.new(true)
 all_rewards.refresh_day(Profile.today())
 all_rewards.p.daily_a=5000
 all_rewards.p.streak_bank=100
 all_rewards.claim_all()
 var paid_balance=all_rewards.p.coins
 all_rewards.claim_all()
 check(paid_balance==100199 and all_rewards.p.coins==paid_balance,"claim all once")
 var sprint=Race.new()
 sprint.begin_task(0,20.)
 sprint.pickups=30
 sprint.update_task(.01,0)
 sprint.begin_task(1,20.)
 sprint.update_task(.01,5)
 check(sprint.combo_xp==60 and sprint.combo==2,"stack challenge XP")
 sprint.begin_task(4,5.)
 sprint.lane=1
 sprint.update_task(.01,0)
 check(sprint.combo==0 and sprint.combo_xp==60,"break combo only")
 var weekly=Profile.new(true)
 weekly.refresh_day(20003)
 var stage=Race.new()
 stage.meters=5100
 stage.time=260
 stage.first_km=70
 stage.climbs=4
 stage.pickups=155
 weekly.advance_week(stage)
 check(weekly.stages_done()==1,"only Monday available")
 weekly.refresh_day(20009)
 weekly.advance_week(stage)
 stage.configure(0)
 stage.time=55
 stage.end="finish"
 for i in 3: weekly.advance_week(stage)
 check(weekly.p.tours==1 and weekly.p.bonus_xp==925,"catch up and award tour once")
 check(weekly.wear(9) and not weekly.wear(10),"exclusive tour jersey")
 check(weekly.race_colours().has("4-19") and weekly.p.designs.is_empty(),"preserve paint")
 check(weekly.wear(0) and weekly.race_colours().is_empty(),"restore kit")
 weekly.refresh_day(20010)
 check(weekly.stages_done()==0 and weekly.p.tours==1,"Monday reset")
 var dailies=Profile.new(true)
 var ride_today=Race.new()
 ride_today.meters=3400
 ride_today.bonuses=15
 ride_today.longest_exposed=181
 dailies.advance_daily(ride_today,20000)
 for slot in 3: check(dailies.take_daily(slot,20000) and not dailies.take_daily(slot,20000),"daily paid once")
 check(dailies.p.bonus_xp==150,"daily set bonus")
 dailies.refresh_day(20001)
 check(dailies.p.daily_mask==0 and not dailies.daily_done(0),"daily reset")
 dailies.advance_daily(ride_today,20002)
 dailies.advance_daily(ride_today,20002)
 check(dailies.p.streak==2 and dailies.p.rest_used==1 and dailies.p.streak_bank==150,"single rest day")
 check(dailies.claim_streak() and not dailies.claim_streak(),"series payout once")
 dailies.advance_daily(ride_today,20004)
 check(dailies.p.streak==1 and dailies.p.best_streak==2,"reset after second rest")
 var career=Profile.new(true)
 career.p.total=36000
 check(career.level()==10 and career.rank_name()=="Esordiente","distance grants legacy levels")
 check(career.choose_livery(2) and not career.choose_livery(3),"level livery gate")
 check(career.race_colours().has("0-9") and career.race_colours().has("3-4"),"matching bike and helmet")
 check(career.choose_livery(0) and career.race_colours().is_empty(),"livery removable")
 career.p.bonus_xp=50000
 check(career.level()==100 and career.rank_name()=="Leggenda","rank cap")
 check(career.choose_livery(6),"last livery available at level cap")
 test_routes()
 var r=idle()
 r.tick(.01)
 check(absf(r.meters-r.speed*r.pace/360)<.00001 and r.energy<100,"integral")
 var scenery=idle()
 scenery.time=57.
 check(is_equal_approx(scenery.scenery(),.5),"smooth landscape")
 scenery.time=180.
 check(scenery.scenery()==3.,"snow by time")
 var launch=idle()
 for i in 120: launch.tick(1./60)
 print("launch 2s: ",launch.meters," m")
 check(launch.meters>21.5 and launch.meters<23,"rolling start")
 for a in [1,-1,-1]:
  r.action(a)
  for i in 40: r.tick(.01)
  check(r.x==r.lane*3,"lane")
 for k in 15:
  for action in [0,2,3]:
   r=idle()
   r.action(action)
   for i in 40: r.tick(.01)
   r.add(k,0,r.meters)
   r.tick(.01)
   var safe=(action==2 and k in [7,8,11,12]) or (action==3 and k in [13,14])
   check((r.end=="")==safe,[k,action])
 var chrono=idle()
 chrono.equip([R.CRONO_BIKE,0,0,0,0])
 for k in [13,14]:
  for i in 150: chrono.tick(.01)
  chrono.add(k,0,chrono.meters)
  chrono.tick(.01)
  check(chrono.tucked and chrono.end=="","automatic tuck under "+Race.TYPES[k])
 chrono.action(3)
 chrono.action(2)
 check(chrono.jump>0 and chrono.tucked,"time trial bike can still jump")
 chrono.add(4,0,chrono.meters)
 chrono.tick(.01)
 check(chrono.end=="truck","ordinary trucks still block the time trial bike")
 for d in [0.,40.,52.]:
  var standard=idle()
  var tucked=idle()
  standard.time=d
  tucked.time=d
  tucked.action(3)
  standard.tick(.05)
  tucked.tick(.05)
  var ratio=(tucked.speed-R.SPEED)/(standard.speed-R.SPEED)
  check(absf(ratio-(1.0001 if d==52 else 1.))<1e-8,"downhill tuck")
  print("grade ",Race.grade(d)," acceleration ratio ",ratio)
 for action in [0,2]:
  r=idle()
  r.action(action)
  for i in 35: r.tick(.01)
  r.add(21,0,r.meters)
  r.tick(.01)
  check(r.end=="" and (r.speed<R.SPEED*.8)==(action==0),"bump")
  var slowed=r.speed
  for i in 60: r.tick(.01)
  if action==0: check(r.speed>slowed,"recovery")
 r=Race.new()
 r.generate()
 for k in [2,6,4,7,21]:
  check(r.items.any(func(o): return o.k==k),"opening traffic")
 for b in 5:
  r=idle()
  r.energy=81
  r.add(16+b,0,0.)
  r.tick(.01)
  check(r.power==b and (b!=0 or r.energy==100),b)
  r.add(4,0,r.meters)
  r.tick(.01)
  check((r.end=="")==(b in [2,4]),"protection")
  r=idle()
  r.collect(b)
  for i in 1100: r.tick(.01)
  r.add(2,0,r.meters)
  r.tick(.01)
  check(r.end=="car" and r.height==0,"expiry")
 r=idle()
 while r.end=="": r.tick(.02)
 check(r.end=="energy" and r.speed==0 and r.watts==0,"fatigue")
 r=Race.new()
 r.rng.seed=1234
 var last=-100.
 var start=Time.get_ticks_msec()
 for j in 10000:
  r.time=j*.1
  r.generate()
  var lanes={}
  for o in r.items:
   if o.k>=15 and o.k!=21: continue
   if not lanes.has(o.d):
    check((o.d-last-7)/(R.MAX_SCROLL)>3./9.+.18,"reaction")
    last=o.d
    lanes[o.d]={}
   lanes[o.d][o.l]=true
  for d in lanes: check(lanes[d].size()<3,"free lane")
  r.items.clear()
  r.meters=r.next-144
 print("waves ",r.waves," / ",r.meters," m in ",Time.get_ticks_msec()-start," ms")
 var f=Profile.new()
 check(not f.choose(0,9),"insufficient")
 f.p.coins=1500
 check(not f.choose(0,1) and f.p.coins==1500,"distance required")
 f.p.total=1000
 check(f.choose(0,1) and f.choose(0,1) and f.p.coins==0,"duplicate")
 f.p.total=0
 check(f.choose(0,1),"keep legacy bike")
 f.p.female=true
 f.p.look[1]=2
 f.p.look[7]=3
 r.meters=5010
 r.coins=18
 f.finish(r)
 var before_demo=FileAccess.get_file_as_string(Profile.PATH)
 var demo=Profile.new(true)
 demo.read_save()
 for i in R.GLASSES.size():
  check(demo.owns_glasses(i),"demo owns all glasses")
 check(not demo.choose_glasses(4,2),"demo respects time trial visor")
 check(demo.choose(3,0) and demo.choose_glasses(4,2) and demo.p.coins==99999,"demo free frames")
 demo.choose(3,4)
 check(demo.p.equip==[9,4,5,4,19] and not demo.p.first,"demo equipment")
 for c in R.NAMES.size():
  for i in R.NAMES[c].size():
   check(demo.owned(c,i) and demo.choose(c,i),"demo catalog")
 var color=demo.design_for(0,9)
 color[0]="ff3311ff"
 check(demo.paint(0,9,color),"demo paint")
 demo.finish(r)
 check(FileAccess.get_file_as_string(Profile.PATH)==before_demo,"demo never writes career")
 check(Profile.new(true).p.designs.is_empty() and not Profile.new().owned(0,9),"fresh profiles")
 var g=Profile.new()
 g.read_save()
 check(g.p.female,"female athlete saved")
 check(g.p.look[7]==3 and g.p.look[1]==2 and g.p.equip[0]==1 and g.p.coins==218 and g.owned(4,6),"persist")
 check(g.p.collected==18 and g.p.last_coins==18,"career pickups")
 var previous=g.p.duplicate(true)
 check(not g.choose_glasses(4,2) and g.p==previous,"insufficient funds for K")
 check(g.choose_glasses(1,2) and g.p.coins==118,"buy Deka")
 check(g.choose_glasses(0,5) and g.choose_glasses(1,3) and g.p.coins==118,"free reuse and tint")
 g=Profile.new()
 g.read_save()
 check(typeof(g.p.glasses)==TYPE_INT and g.p.glasses==1 and g.p.look[7]==3 and g.owns_glasses(1),"saved model and tint")
 for i in range(1,R.GLASSES.size()):
  check(R.GLASSES_PRICES[i]>R.GLASSES_PRICES[i-1],"ascending eyewear prices")
 var file=FileAccess.open(Profile.PATH,FileAccess.WRITE)
 file.store_string('{"version":1,"look":[3,2,1,3,1,2,0],"coins":120,"owned":["0-1"],"awards":["250 km"]}')
 file.close()
 g=Profile.new()
 g.read_save()
 check(not g.p.female,"legacy profile defaults to male")
 check(not g.p.dark,"legacy profile opens in light mode")
 g.p.dark=true
 check(g.p.look==[3,2,1,3,1,2,0,5],"legacy rider retains appearance")
 check(g.p.collected==1520 and g.p.coins==120,"migrate collected coins")
 g.choose(2,1)
 g=Profile.new()
 g.read_save()
 check(g.p.collected==1520 and g.p.coins==20,"purchase does not reduce career pickups")
 check(g.p.dark,"dark theme persists after save and reload")
 test_designs()
 file=FileAccess.open(Profile.PATH,FileAccess.WRITE)
 file.store_string('{"look":[null],"equip":7,"coins":-5}')
 file.close()
 f=Profile.new()
 f.read_save()
 check(f.p.coins==0 and f.p.look.size()==8,"bad data")
 for i in range(1,20):
  var outfit=R.stats([0,0,0,0,i])
  check(outfit[1]>0 or outfit[2]>0,"kit performance")
 for c in 5: check(R.NAMES[c].size()==R.PRICES[c].size(),"prices")
 var a=idle()
 var b=idle()
 b.stats=R.stats([9,4,5,4,14])
 for i in 3000:
  a.tick(.01)
  b.tick(.01)
 check(b.meters>a.meters and a.energy!=b.energy,"gear")
 test_missions()
 test_ride_events()
 test_low_clearance()
 test_physics()
 call_deferred("scene_test")
func test_low_clearance():
 for kind in [13,14]:
  for generated_first in [true,false]:
   var run=idle()
   run.meters=3000.
   run.speed=R.MAX_SPEED
   run.next_event=1e9
   var center=run.meters+40.
   if not generated_first: run.start_event("@danger_zone")
   run.add(kind,0,center)
   run.add(15,1,center-8.)
   run.items.back().other=0
   if generated_first: run.start_event("@danger_zone")
   else: run.add_event_items(center,1,0)
   check(not run.items.any(func(o):return o.k==8 and o.l==0),"no cone at passage exit")
   var entered=false
   for frame in 240:
    if center-run.meters<9. and not entered:
     run.action(3)
     entered=true
    run.tick(1./120.)
    if run.meters>center+5. or run.end!="": break
   check(entered and run.end=="" and run.meters>center+5.,"top speed underpass exit")
   run.action(2)
   check(run.jump>0,"jump available after clearance")
  var slow=idle()
  slow.speed=12.
  slow.add(kind,0,0.)
  slow.low=.03
  for frame in 300:
   slow.tick(.01)
   if slow.meters>4. or slow.end!="": break
  check(slow.end=="" and slow.meters>4. and not slow.tucked,"hold tuck until trailing edge")
  slow.add(8,0,slow.meters)
  slow.tick(.001)
  check(slow.end=="cone","later cones still collide")

func test_ride_events():
 var sim=Race.new()
 sim.rng.seed=42
 sim.meters=499.
 sim.update_event()
 check(sim.ride_event=="" and sim.next_event==500.,"no early event")
 sim.meters=500.
 sim.next=520.
 sim.generate()
 check(sim.ride_event=="" and sim.items.any(func(o):return o.k==23),"optional gold")
 for k in R.EVENT_PICKUPS:
  var choice=idle()
  choice.add(k,1,0.)
  choice.tick(.01)
  check(choice.ride_event=="","avoid event")
  choice.add(k,0,choice.meters)
  choice.tick(.01)
  check(choice.ride_event==R.EVENT_PICKUPS[k] and choice.event_until==choice.time+15.,"collect event")
  choice.tick(.01)
  if k==22: check(choice.pace>1.11,"accelerated danger")
 var gold=idle()
 gold.time=59.
 gold.start_event("@gold_rush")
 for second in [59.,60.,74.]:
  gold.time=second
  gold.add(15,0,gold.meters)
  gold.tick(.001)
 check(gold.coins==19,"live gold multiplier and expiry")
 gold.time=120.
 gold.start_event("@gold_rush")
 check(gold.gold_multiplier()==18,"third minute gold")
 var reward=idle()
 reward.meters=999.99
 reward.tick(.01)
 reward.tick(.01)
 check(reward.coins==200,"stack distance bonuses once")
 for id in R.RIDE_EVENTS:
  sim=Race.new()
  sim.rng.seed=12
  sim.generate()
  var baseline=sim.items.duplicate(true)
  sim.start_event(id)
  var count=sim.items.size()
  sim.start_event("@gold_rush")
  check(sim.ride_event==id and count>baseline.size() and sim.items.size()==count,"exclusive event")
  var extra_obstacles=0
  for item in sim.items:
   if not item.has("temporary") or item.k==15: continue
   extra_obstacles+=1
   check(baseline.any(func(o):return o.has("other") and o.d==item.d-12. and o.l!=item.l),"clear event lane")
  check((extra_obstacles>0)==(id=="@danger_zone"),"danger only")
  sim.time=R.RIDE_EVENTS[id].seconds
  sim.update_event()
  check(sim.items==baseline and sim.ride_event=="","restore road after "+id)
  sim.start_event(id)
  check(sim.ride_event=="" and sim.rest_until>sim.time,"mandatory break")
  sim.time=sim.rest_until
  sim.start_event(id)
  sim.add(4,0,0.)
  sim.tick(.01)
  check(sim.end=="truck" and sim.ride_event=="" and not sim.items.any(func(o):return o.has("temporary")),"event ends on crash")

func test_missions():
 var previous_save=FileAccess.get_file_as_string(Profile.PATH)
 var file=FileAccess.open(Profile.PATH,FileAccess.WRITE)
 file.store_string('{"version":3,"last_coins":37,"coins":91,"best":1100,"total":4300,"collected":162,"runs":4,"awards":["1 km"]}')
 file.close()
 var f=Profile.new()
 f.read_save()
 check(f.mission_complete("@first_km") and f.p.best_coins==37,"previous career progress")
 check(not f.claim_mission("@collector") and not f.claim_mission("@invalid"),"reject unearned rewards")
 check(f.p.coins==91 and f.p.claimed.is_empty(),"no automatic mission credit")
 var ride=idle()
 ride.meters=700
 ride.coins=38
 check(f.mission_complete("@five_km",ride) and f.mission_complete("@collector",ride),"live cumulative progress")
 check(not f.mission_complete("@regular",ride) and not f.mission_complete("@coin_sprint",ride),"runs and coins do not accumulate early")
 f.finish(ride)
 check(f.mission_complete("@regular") and f.p.coins==229,"existing milestone reward")
 ride.coins=50
 ride.meters=2500
 f.finish(ride)
 f.finish(idle())
 var saved=Profile.new()
 saved.read_save()
 check(R.MISSIONS.size()==60,"ten mission tiers")
 for id in R.MISSIONS.keys().slice(0,6):
  check(saved.mission_complete(id),"persisted mission "+id)
 var trial=Profile.new(true)
 for id in R.MISSIONS.keys().slice(6):
  var m=R.MISSIONS[id]
  trial.p[m.metric]=m.target-1
  check(not trial.claim_mission(id),"threshold "+id)
  trial.p[m.metric]=m.target
  var before=trial.p.coins
  check(trial.claim_mission(id) and trial.p.coins==before+m.reward and not trial.claim_mission(id),"single reward "+id)
 var danger=idle()
 danger.start_event("@danger_zone")
 danger.add(15,0,0.)
 danger.tick(.001)
 danger.stop_event()
 danger.add(15,0,danger.meters)
 danger.tick(.001)
 check(danger.coins==2 and danger.danger_coins==1,"danger pickups only while active")
 var challenge=idle()
 challenge.bonuses=10
 challenge.danger_coins=51
 check(saved.mission_complete("@best_bonuses_10",challenge) and saved.mission_complete("@danger_coins_50",challenge),"live challenges")
 saved.finish(challenge)
 saved=Profile.new()
 saved.read_save()
 check(saved.p.best_bonuses==10 and saved.p.danger_coins==51,"challenge records persisted")
 check(saved.p.best_coins==50 and saved.p.last_coins==0,"single ride record survives shorter rides")
 var balance=saved.p.coins
 var pickups=saved.p.collected
 saved.locked=true
 check(not saved.claim_mission("@first_km"),"locked profile")
 saved.locked=false
 check(saved.claim_mission("@first_km") and not saved.claim_mission("@first_km"),"claim exactly once")
 var restored=Profile.new()
 restored.read_save()
 check(not restored.claim_mission("@first_km") and restored.p.coins==balance+50,"claim survives reload")
 check(restored.p.collected==pickups,"reward is not a pickup")
 file=FileAccess.open(Profile.PATH,FileAccess.WRITE)
 file.store_string(previous_save)
 file.close()

func test_physics():
 var pressure=0.
 for seconds in [30.,60.,120.,180.,300.,600.,1200.]:
  var current=Race.course_pressure(seconds)
  check(current>pressure and current<=1.,"course keeps tightening")
  pressure=current
 check(Race.progression(60.)>=.5,"first minute acceleration")
 var fast=idle()
 fast.meters=3600.
 fast.time=180.
 var normal=idle()
 fast.tick(.01)
 normal.tick(.01)
 check(is_equal_approx(fast.speed,normal.speed) and is_equal_approx(fast.watts,normal.watts),"pace preserves telemetry")
 check(absf(fast.meters-3600.-normal.meters*R.MAX_TIME_SCALE/normal.pace)<1e-6,"compressed ride")
 var tired=idle()
 tired.energy=30.
 tired.pedal(.1,0.)
 check(tired.watts<R.CRUISE_WATTS and tired.speed<normal.speed,"gradual fatigue")
 for slope in [0.,.0654,-.0637]:
  var top=idle()
  top.stats=R.stats(R.TOP_EQUIPMENT)
  for i in 14400: top.pedal(1./60,slope)
  print("top grade ",slope," speed %.1f km/h, %.0f W"%[top.speed,top.watts])
  var v=top.speed/3.6
  var required=v*(80.3*9.81*(slope+.0035)/sqrt(1.+slope*slope)+.141*v*v)
  check(absf(required-top.watts*.975)<1.,"steady power balance")
 check(Race.grade(40.)>0 and Race.grade(52.)<0 and Race.grade(60.)==0,"timed relief")
 for slope in [0.,.0654,-.0637,-.0864]:
  var rider=idle()
  for i in 5400: rider.pedal(1./60,slope)
  print("steady grade ",slope," speed %.1f km/h, %.0f W"%[rider.speed,rider.watts])
  if slope==0.: check(rider.speed>36. and rider.speed<39.,"flat pace")
  elif slope>0.: check(rider.speed>18. and rider.speed<28.,"climb")
  else: check(rider.speed>53. and rider.speed<=R.MAX_SPEED,"fast only downhill")
 for boost in 5:
  var rider=idle()
  rider.stats=R.stats([9,4,5,4,14])
  rider.power=boost
  for i in 3000: rider.pedal(1./60,0.)
  check(rider.speed<=R.FLAT_LIMIT,"flat speed with bonus")
 var loop=idle()
 var max_flat=0.
 while loop.time<120.:
  loop.energy=100.
  var slope=Race.grade(loop.time)
  loop.tick(1./60)
  if slope>=0: max_flat=maxf(max_flat,loop.speed)
 print("loop mean %.1f peak %.1f max flat/uphill %.1f"%[3.6*loop.meters/loop.ride_time,loop.peak,max_flat])
 check(max_flat<=R.MAX_SPEED and loop.peak>50.,"downhill peaks")
func test_designs():
 var f=Profile.new()
 f.p.coins=500
 var stats=R.stats(f.p.equip)
 var before=f.p.coins
 for c in 5:
  var d=f.design_for(c,0)
  check(f.paint_quote(c,0,d)==0 and not f.paint(c,0,d),"identical paint")
  d[0]="ff2787a3"
  check(f.paint_quote(c,0,d)==R.PAINT_COST,"colour price")
  check(f.paint(c,0,d),"apply paint")
  check(not f.paint(c,0,d),"duplicate paint")
  d[1]="00ffccac"
  d[2]=4
  check(not f.paint(c,0,d),"empty design")
  d[3][c]="1"
  check(f.paint_quote(c,0,d)==R.DESIGN_COST,"motif price")
  check(f.paint(c,0,d),"buy drawing")
  check(not f.paint(c,1,d),"ownership guard")
 var g=Profile.new()
 g.read_save()
 check(g.p.coins==before-5*(R.PAINT_COST+R.DESIGN_COST),"paint ledger")
 check(R.stats(g.p.equip)==stats,"no stats from colour")
 for c in 5:
  var d=g.design_for(c,0)
  check(d[0]=="ff2787a3" and d[1]=="00ffccac" and d[2]==4 and d[3][c]=="1","saved custom pattern")
  check(g.design_for(c,1)==R.original(c,1),"independent gear")
 var original=R.original(0,0)
 check(g.paint_quote(0,0,original)==75,"combined quote")
 g.p.coins=74
 check(not g.paint(0,0,original) and g.p.coins==74,"insufficient paint funds")
 check(not g.valid_design(["invalid","ffffff00",2,""]) and not g.valid_design([]),"reject bad patterns")

func endurance(main):
 main.tall=true
 main.screen_h=1280
 main.shop()
 main.layout_controls()
 var scroll=main.catalog_scroll
 check(scroll.size.y>200 and scroll.position.y+scroll.size.y*scroll.scale.y<main.screen_h-100,"short portrait catalog fits above navigation")
 main.p.first=false
 main.start()
 main.layout_controls()
 main.sound.ready_audio=false
 var sim=main.race
 sim.equip([0,0,0,0,0])
 var models=0
 sim.rng.seed=1234
 var peak_items=0
 var target_lane=0
 var hazards=0
 var depleted=0
 var total=0.
 var elapsed=0.
 # Follow grounded coin trails, using ordinary lane input and no free refills.
 for tick in 36000:
  if tick%6==0:
   for item in sim.items:
    if item.k==15 and not item.air and item.d>=sim.meters:
     target_lane=item.l
     break
   if sim.lane!=target_lane: sim.action(signi(target_lane-sim.lane))
  sim.tick(1./60)
  if tick in [7199,14399,35999]:
   print("ride ",roundi(sim.time),"s ",roundi(sim.meters),"m ",sim.coins," FB, danger ",sim.danger_coins)
  if tick%6==5:
   main.sound.update(.1,sim,true)
   main.draw_ride(.1,Race.grade(sim.time))
   main.update_hud()
   if tick in [17999,35999]:
    models=main.world.active.size()
    for bucket in main.world.pool.values(): models+=bucket.size()
    print("portrait models at ",roundi(sim.time)," s: ",models)
    check(models<180 and sim.events.is_empty(),"bounded scene models and audio queue")
  peak_items=maxi(peak_items,sim.items.size())
  if sim.end!="":
   if sim.end=="energy": depleted+=1
   else: hazards+=1
   total+=sim.meters
   elapsed+=sim.time
   sim=Race.new()
   sim.rng.seed=1234+depleted+hazards
   target_lane=0
 print("600s simulation: ",total+sim.meters," m, ",hazards," crashes, ",depleted," exhaustions, peak ",peak_items)
 check(absf(elapsed+sim.time-600)<.0001,"simulation time")
 check(peak_items<100,"bounded encounters")
 check(depleted==0 and total+sim.meters>8000.,"sustainable supplies")
 check(hazards==0,"follow the coin route")
 var active=main.world.active.size()
 main.notification(Node.NOTIFICATION_OS_MEMORY_WARNING)
 check(main.world.quality==0 and main.world.active.size()==active and main.world.pool.values().all(func(bucket):return bucket.is_empty()),"memory warning preserves active models")
 main.draw_ride(.1,Race.grade(sim.time))
func test_pedal_fit(main):
 var Rider=preload("res://scripts/rider.gd")
 for bike in R.NAMES[0].size():
  var rider=Rider.new()
  main.add_child(rider)
  rider.setup([bike,0,bike%6,0,0],main.p.look,false)
  for step in 72:
   rider.phase=step*TAU/72.
   rider.animate(0,40.,0.,0.,false,false,380.)
   for arm in rider.arms:
    var shoulder=arm[2].get_shader_parameter("root_joint")
    var elbow=arm[2].get_shader_parameter("bend")
    var wrist=arm[2].get_shader_parameter("tip")
    check(wrist.is_equal_approx(arm[1]),"wrist stays on grip during pedal stroke")
    if not rider.tt:
     check(is_equal_approx(shoulder.distance_to(elbow),.325) and is_equal_approx(elbow.distance_to(wrist),.275),"arm lengths stay constant")
    else:
     check(elbow.is_equal_approx(Vector3(arm[0]*.096,.926,-.458)),"time trial elbows stay on pads")
   for leg in rider.legs:
    var hip=leg[2].get_shader_parameter("root_joint")
    var knee=leg[2].get_shader_parameter("bend")
    var ankle=leg[2].get_shader_parameter("tip")
    check((leg[1].transform*Rider.CLEAT).is_equal_approx(leg[4].position),"cleat stays clipped in")
    check((leg[1].transform*Rider.ANKLE).is_equal_approx(ankle),"shin ends inside shoe collar")
    check(is_equal_approx(hip.distance_to(knee),Rider.LEG_SEGMENT) and is_equal_approx(knee.distance_to(ankle),Rider.LEG_SEGMENT),"leg lengths stay constant")
    check(knee.z<(hip.z+ankle.z)*.5-.05,"knee stays flexed forward")
  rider.free()

func test_home_drag(main):
 var initial=main.angle
 main.process_scene(.01)
 var still=main.cam.position
 main.process_scene(.5)
 check(main.cam.position==still,"home stays still without input")
 for touch in [false,true]:
  main.tall=touch
  main.screen_h=1280 if touch else 720
  var press=InputEventScreenTouch.new() if touch else InputEventMouseButton.new()
  var move=InputEventScreenDrag.new() if touch else InputEventMouseMotion.new()
  if not touch:
   press.button_index=MOUSE_BUTTON_LEFT
   move.button_mask=MOUSE_BUTTON_MASK_LEFT
  press.pressed=true
  press.position=main.ui.offset+Vector2(360,40)
  main._input(press)
  move.position=Vector2(500,300)
  main._input(move)
  check(is_equal_approx(main.angle,initial),"home header excluded")
  press.position=main.ui.offset+(Vector2(180,420) if touch else Vector2(740,320))
  main._input(press)
  move.position=press.position+Vector2(180 if touch else 155,0)
  main._input(move)
  check(is_equal_approx(main.angle,initial+PI/2),"quarter turn by drag")
  press.pressed=false
  main._input(press)
  move.position=press.position
  main._input(move)
  main.process_scene(.5)
  check(is_equal_approx(main.angle,initial+PI/2),"release holds angle")
  press.pressed=true
  press.position.x+=180 if touch else 155
  main._input(press)
  main._input(move)
  check(is_equal_approx(main.angle,initial),"reverse home drag")
  press.pressed=false
  main._input(press)
 main.tall=false
 main.screen_h=720

func scene_test():
 var main=load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 for key in main.words:
  var entry=main.words[key]
  check(entry.size()==2 and entry[0]!="" and entry[1]!="","translations "+key)
 for path in ["res://scripts/main.gd","res://data/rules.gd"]:
  var regex=RegEx.new()
  regex.compile("@[a-z0-9_]+")
  for result in regex.search_all(FileAccess.get_file_as_string(path)):
   check(main.words.has(result.get_string()),result.get_string())
 main.shop()
 check(main.index==1 and main.price_tag(1)=="1500 FB","shop opens on priced bike")
 await process_frame
 await process_frame
 check(main.catalog_scroll.get_v_scroll_bar().visible,"bike scrollbar")
 check(not main.rider.cyclist.visible,"isolated bike in shop")
 main.catalog_scroll.scroll_vertical=250
 check(main.catalog_scroll.scroll_vertical>0,"scroll catalog")
 main.p.coins=1500
 main.p.total=1000
 main.purchase()
 check(not main.shopping and main.p.coins==0 and main.p.equip[0]==1,"buy and fit")
 main.catalog(4)
 check(main.available==[0,2],"workshop lists owned items")
 main.shop()
 for c in 5:
  main.catalog(c)
  for j in R.NAMES[c].size():
   main.cycle(1)
   if c==3:
    var head=main.rider.body.get_node("Head")
    var shell=head.get_node("Helmet")
    var bounds=shell.get_child(1).mesh.get_aabb()
    var breadth=bounds.size.x*shell.scale.x
    var skull=head.get_node("Face")
    var ratio=breadth/(skull.mesh.get_aabb().size.x*skull.scale.x)
    check(ratio>1.16 and ratio<1.42,"helmet width relative to skull")
    check(bounds.end.z*shell.scale.z<(.18 if main.index==4 else .145),"compact rear overhang")
    check(head.has_node("IntegratedVisor")==(main.index==4),"integrated time trial shield")
    if main.index==R.CRONO_HELMET:
     var shield=head.get_node("IntegratedVisor")
     var span=shield.mesh.get_aabb().size.x*shield.scale.x
     check(span>breadth*.85 and span<breadth*1.1,"visor fits helmet")
    check(main.rider.finishes[3][0].get_shader_parameter("model")==main.index,"helmet finish follows model")
   if c==0:
    check(main.rider.wheels[1].has_node("CarbonDisc")==(main.index==9),"rear disc only on time trial bike")
   check(main.index==(j+2)%R.NAMES[c].size() if c!=0 else main.index==(j+3)%10,"browse "+str(c))
   await process_frame
 main.workshop()
 main.inspect_model()
 check(main.rider.cyclist.visible and not main.closeup,"front three-quarter workshop")
 var full_angle=main.angle
 main.inspect_model(true)
 for step in 16:
  main.turn(TAU/16./.44)
  main.store_camera()
  for side in [-1,1]:
   for point in [Vector3(side*.228,.747,-.432),Vector3(side*.22,.786,-.611),Vector3(side*.203,.956,-.597)]:
    check(main.cam.is_position_in_frustum(point),"handlebar fits during rotation")
 main.inspect_model()
 check(not main.bar_view and main.angle==full_angle,"restore full view angle")
 var selected=main.index
 for j in 16:
  main.turn(PI/8.)
  main.store_camera()
  for point in [main.rider.body.get_node("Head").global_position,Vector3(0,0,.54),Vector3(0,0,-.54)]:
   check(main.cam.is_position_in_frustum(point),"expanded rider fits viewport")
 main.display()
 check(main.index==selected and main.state=="workshop","return from 3D")
 main.p.coins=100
 main.open_paint()
 main.color_preset("ef341a")
 main.opacity.value=254
 check(main.draft[0]=="ef341afe" and main.p.coins==100,"slider preview")
 await process_frame
 check(main.picker.position.y+main.picker.size.y<=main.opacity.position.y,"picker fits above opacity")
 check(main.picker.color_mode==ColorPicker.MODE_HSV and not main.picker.sliders_visible,"HSV picker")
 main.picker.color_changed.emit(Color.from_hsv(1./3.,1.,1.,254./255.))
 check(main.draft[0]=="00ff00fe" and main.swatch.color.g==1.,"HSV preview")
 main.edit_layer(1)
 main.picker.color_changed.emit(Color.BLUE)
 check(main.draft[1]=="0000ffff" and main.draft[0]=="00ff00fe","independent ink")
 main.display()
 check(main.p.designs.is_empty() and main.p.coins==100,"cancel paint")
 main.open_paint()
 main.color_preset("00ff99")
 main.change_motif(4)
 var click=InputEventMouseButton.new()
 click.button_index=MOUSE_BUTTON_LEFT
 click.position=Vector2(70,70)
 click.pressed=true
 main.paint_grid(click)
 check(main.draft[3][9]=="1" and not main.pay_button.disabled,"drawing input")
 main.confirm_finish()
 check(main.p.coins==25 and main.state=="workshop","paint payment")
 main.start()
 check(main.rider.finishes[0][0].get_shader_parameter("motif")==4,"drawing on road")
 check(main.cam.position.is_equal_approx(Vector3(0,2.46,4.55)) and main.cam.fov==67,"original rear camera")
 main._process(.01)
 check(is_zero_approx(main.cam.position.x) and is_zero_approx(main.cam.rotation.y),"straight rear sight line")
 check(is_equal_approx(rad_to_deg(main.road_pitch(.1)),75.),"steep visual grade")
 check(is_equal_approx(main.road_pitch(-.1),-main.road_pitch(.1)),"symmetric grade")
 for d in [0.,200.,600.,1200.,1500.]:
  main.race.meters=d
  main.race.time=d/30.
  var grade=main.race.slope_now()
  main.draw_ride(.16,grade)
  main.update_hud()
  var tangent=Vector3.FORWARD
  check((main.world.basis*tangent).is_equal_approx(-main.rider.basis.z),"bike follows road pitch")
  check(main.hud[1].text.ends_with("%+d%%"%roundi(100*grade)),"grade matches road")
  check(main.world.to_local(main.cam.position).y>0,"camera above road")
  if d==0.: check(main.world.soil[0].get_shader_parameter("soil_color")==Color(main.world.terrain[0][4]),"field uses soil palette")
  for i in main.world.fields.size():
   var field=main.world.fields[i]
   check(field.get_parent()==main.world.segments[i/2],"terrain follows its own road section")
   check(field.is_visible_in_tree()==field.get_parent().is_visible_in_tree(),"ground visibility follows trees")
 for slope in [-.1,0.,.1]:
  main.race.meters=0.
  for h in [0.,1.,4.5]:
   main.race.height=h
   main.draw_ride(.16,slope)
   check(main.cam.is_position_in_frustum(main.rider.position),"wheels in view %s %s"%[slope,h])
   check(main.cam.is_position_in_frustum(main.rider.body.get_node("Head").global_position),"head in view %s %s"%[slope,h])
   for lane in [-3.,0.,3.]:
    check(main.cam.is_position_in_frustum(main.world.to_global(Vector3(lane,.5,-18))),"approaching lanes visible")
 main.race.height=0.
 main.draw_ride(.16,0.)
 main.race.speed=64
 main.update_hud()
 check(main.hud[0].text=="64 km/h" and main.race.speed==64,"HUD follows simulation")
 check(main.hud[1].text.begins_with("245 W"),"power readout")
 main.race.speed=28.8
 main.update_hud()
 check(main.hud[0].text=="29 km/h","HUD shows slowdown")
 main.race.speed=40
 for k in 22:
  var n=main.world.model(k)
  n.queue_free()
 main.trials()
 main.p.records["0"]=.2
 main.p.ghosts["0"]=[0,0,0,110,0,0,220,0,0]
 main.start(0)
 main.process_scene(.05)
 check(main.ghost.visible and main.event_text.visible,"ghost playback")
 main.pause()
 main.finish()
 check(main.ghost==null and main.p.records["0"]==.2,"ghost survives withdrawal")
 main.start(0)
 main.start()
 check(main.ghost==null and main.race.route<0,"adventure clears ghost")
 main.p.records.clear()
 main.p.ghosts.clear()
 main.teach()
 main.race.rng.seed=1234
 for act in [1,2,3]:
  main.race.action(act)
  for i in 15: main._process(.08)
 for i in 50: main._process(.08)
 check(not main.race.tutorial and main.race.coins>0,"tutorial")
 main.pause()
 main.resume()
 main.race.power=0
 main.race.grace=0
 main.race.add(4,1,main.race.meters)
 for i in 20: main._process(.08)
 check(main.state=="over","over")
 var previous_bike=main.p.equip[0]
 main.p.equip[0]=R.CRONO_BIKE
 main.start()
 main._process(.1)
 check(main.tuck==1. and main.race.tucked,"time trial riding posture")
 main.p.equip[0]=previous_bike
 main.start()
 check(main.tuck==0. and not main.race.tucked,"manual tuck restored")
 main.p.settings[1]=1
 main.reduced_ride=false
 main.slow_frames=0
 main.quality()
 for i in 6: main.adapt_ride(.11)
 check(main.world.quality==1,"ignore short stalls")
 for i in 24: main.adapt_ride(.11)
 check(main.world.quality==0 and main.p.settings[1]==1,"slow ride keeps quality preference")
 for i in 150: main.adapt_ride(1./30.)
 check(main.world.quality==1,"restore after stable frames")
 check(main.race.coins==0 and main.race.meters==0,"restart")
 main.p.settings[0]=0
 check(main.t("@water_bottle")=="Borraccia","italiano")
 main.language()
 check(main.t("@water_bottle")=="Water Bottle","english")
 main.p.peak=76.3
 main.p.total=7525.
 main.p.collected=840
 main.p.last_coins=36
 main.p.coins=260
 main.home()
 test_home_drag(main)
 test_pedal_fit(main)
 check(main.world.quality==1,"restore studio quality")
 var dash=main.ui.get_child(0)
 for lang in 2:
  main.p.settings[0]=lang
  main.home()
  for n in main.ui.get_children():
   if n is Label:
    check(n.get_theme_font("font") is FontVariation,"dashboard typeface")
    check(n.position.x+n.get_minimum_size().x<=1280,"dashboard text fits "+n.text)
 check(is_equal_approx(dash.progress,.505) and dash.peak==76.3,"speed and goal readouts")
 for value in ["260 FB","840","36 FB","007525 m"]:
  check(main.ui.get_children().any(func(n): return n is Label and n.text==value),"dashboard "+value)
 main.settings()
 main.stats()
 main.goals()
 main.look()
 check(main.rider.wheels.is_empty() and main.rider.legs.is_empty(),"portrait skips bike and limbs")
 var default_face=main.rider.body.get_node("Head/Face").mesh
 check(main.portrait and not main.rider.body.has_node("Head/Helmet"),"clear face preview")
 var original_look=main.p.look.duplicate()
 var balance=main.p.coins
 main.set_sex(true)
 check(main.rider.female and main.rider.body.get_node("Head/Face").mesh!=default_face,"female face geometry")
 check(main.p.coins==balance and main.p.look==original_look,"switch preserves customization")
 main.p.look[3]=3
 main.look()
 check(main.rider.body.has_node("Head/Waves"),"long hair in portrait")
 main.look(false)
 check(not main.rider.body.has_node("Head/Waves"),"loose hair clear of helmet")
 main.look()
 main.turn(1.7)
 var face_angle=main.angle
 for feature in [2,3,4,0,1,5,6,4]:
  var old_value=main.p.look[feature]
  main.modify(feature)
  check(main.p.look[feature]!=old_value and main.angle==face_angle,"editing preserves rotation")
 main.set_sex(false)
 check(main.angle==face_angle,"rider switch preserves rotation")
 main.look(false)
 check(main.rider.body.has_node("Head/Helmet"),"helmet restored for full view")
 var old_width=main.p.look[1]
 var widths=[]
 for width in 3:
  main.p.look[1]=width
  main.look(false)
  widths.append(main.rider.body.get_node("Head/Helmet").scale.x)
 check(widths[0]<widths[1] and widths[1]<widths[2],"helmet follows face width")
 main.p.look[1]=old_width
 for female in [true,false]:
  main.set_sex(female)
  for bike in [0,9]:
   var equipment=main.p.equip.duplicate()
   equipment[0]=bike
   main.look(false)
   for height in 3:
    main.p.look[5]=height
    main.preview(equipment)
    main.rider.animate(.016,38.,1.,.1,false,false)
    var basis=main.rider.body.get_node("Head").global_basis
    check(basis.is_equal_approx(basis.orthonormalized()),"height preserves head shape")
    check(main.rider.female==female,"preview respects sex")
 main.p.look=original_look
 main.look()
 var before=main.p.duplicate(true)
 main.turn(-.6)
 face_angle=main.angle
 main.open_glasses()
 for model in R.GLASSES.size():
  main.show_glasses(model)
  var glasses=main.rider.body.get_node("Head/Glasses")
  check(glasses.material_override.get_shader_parameter("model")==model,"preview lens shape")
 main.cycle_tint()
 check(main.angle==face_angle,"glasses preserve face rotation")
 check(main.p==before,"preview never charges or changes rider")
 main.p.equip[3]=R.CRONO_HELMET
 main.look()
 main.open_glasses()
 check(main.state=="look" and main.ui.get_children().any(func(n): return n is Label and n.text==main.t("@change_helmet")),"helmet warning")
 check(not main.rider.body.has_node("Head/Glasses"),"no frames under TT visor")
 main.p.equip[3]=0
 main.look()
 check(main.rider.glasses_model==before.glasses and main.p.look[7]==before.look[7],"restore glasses")
 main.shop()
 var tabs=main.ui.get_children().filter(func(n): return n is Button and n.tooltip_text==main.t("@glasses"))
 check(tabs.size()==1,"shop has glasses tab")
 tabs[0].pressed.emit()
 main.sound.ready_audio=false
 check(main.state=="glasses" and main.shopping,"open glasses from shop")
 main.p.coins=350
 main.show_glasses(3)
 check(main.p.coins==350 and not main.profile.owns_glasses(3),"shop preview is free")
 main.apply_glasses()
 check(main.p.coins==0 and main.p.glasses==3,"buy Icons in shop")
 main.look()
 main.open_glasses()
 check(not main.shopping and main.glasses_preview==3 and main.profile.owns_glasses(3),"shared rider inventory")
 main.p.equip[3]=R.CRONO_HELMET
 main.shop()
 main.catalog(5)
 for model in R.GLASSES:
  check(main.ui.get_children().any(func(n): return n is Label and n.text==main.t(model)),"visor keeps shop listing")
 check(main.ui.get_children().any(func(n): return n is Label and n.text==main.t("@change_helmet")),"shop helmet message")
 main.open_owned_helmets()
 check(not main.shopping and main.category==3,"open owned helmets")
 var garage_tabs=main.ui.get_children().filter(func(n): return n is Button and n.tooltip_text==main.t("@glasses"))
 check(garage_tabs.size()==1,"workshop has glasses tab")
 garage_tabs[0].pressed.emit()
 main.sound.ready_audio=false
 check(main.state=="glasses" and main.glasses_catalog and not main.shopping,"open workshop glasses")
 check(main.ui.get_children().any(func(n): return n is Label and n.text==main.t("@change_helmet")),"workshop visor warning")
 main.open_owned_helmets()
 main.select_item(0)
 main.purchase()
 main.catalog(5)
 check(main.glasses_preview==3 and main.p.equip[3]==0,"restore equipped glasses after switching helmet")
 for i in R.GLASSES.size():
  var shown=main.ui.get_children().any(func(n): return n is Label and n.text==main.t(R.GLASSES[i]))
  check(shown==main.profile.owns_glasses(i),"workshop lists owned glasses only")
 main.show_glasses(0)
 main.cycle_tint()
 main.apply_glasses()
 check(main.p.glasses==0 and main.p.look[7]==0 and main.p.coins==0,"workshop equips and tints for free")
 main.toggle_store()
 check(main.shopping and main.state=="glasses","switch to glasses shop")
 main.toggle_store()
 check(not main.shopping and main.state=="glasses" and main.tint_preview==0,"return to configured glasses")
 main.profile=Profile.new(true)
 main.p=main.profile.p
 main.p.runs=4
 main.home()
 var keyboard=InputEventKey.new()
 keyboard.pressed=true
 keyboard.keycode=KEY_ENTER
 main._input(keyboard)
 check(main.state=="ride","keyboard starts adventure from home")
 keyboard.keycode=KEY_RIGHT
 main._input(keyboard)
 check(main.race.lane==1,"right arrow steers after keyboard launch")
 main.race.meters=1000.
 main.race.coins=50
 main.race.start_event("@gold_rush")
 main.update_hud()
 main.update_hud()
 check(main.mission_queue.size()==2 and main.mission_banner.visible,"simultaneous notifications without duplicates")
 main.pause()
 main.resume()
 main.race.time=3.
 main.update_hud()
 check(main.mission_queue.size()==1,"second banner after pause")
 check(main.event_banner.visible and main.event_text.text.ends_with("12 s"),"event timer survives pause")
 main.race.time=6.
 main.update_hud()
 check(not main.mission_banner.visible,"banner expiry")
 main.finish()
 check(main.race.ride_event=="","manual finish clears event")
 check(main.available_rewards()==3,"finish counts fifth ride")
 main.stats()
 var access=main.ui.get_children().filter(func(n):return n is Button and n.text==main.mission_title())
 check(access.size()==1,"profile missions entry")
 access[0].pressed.emit()
 var rewards=main.ui.get_children().filter(func(n):return n is Button and n.text==main.t("@claim"))
 check(main.state=="missions" and rewards.size()==3,"claim buttons")
 var wallet=main.p.coins
 rewards[0].pressed.emit()
 check(main.p.coins==wallet+50 and main.available_rewards()==2,"claim via profile")
 main.missions()
 var prev=main.ui.get_children().filter(func(n):return n is Button and n.text=="‹")
 prev[0].pressed.emit()
 main.sound.ready_audio=false
 for voice in main.sound.voices.values(): voice.stop()
 check(main.mission_page==9,"back from first page opens sprint")
 for page in 10:
  main.missions(page)
  check(main.mission_page==page,"mission page")
  for id in R.MISSIONS.keys().slice(6*page,6*page+6):
   check(main.ui.get_children().any(func(n):return n is Label and n.text==main.t(id)),"mission row "+id)
 main.missions(10)
 check(main.mission_page==0,"mission pages wrap")
 main.start()
 main.race.meters=1100.
 main.race.coins=51
 main.update_hud()
 check(main.mission_queue.is_empty(),"no banner for old achievements")
 endurance(main)
 main.home()
 await create_timer(.65).timeout
 print(checks," checks, ",failures," failures")
 quit(1 if failures else 0)

func test_routes():
 for count in [0,30]:
  var delayed=Race.new()
  delayed.configure(0)
  for i in count: delayed.collect(0)
  delayed.add(17,0,0.)
  delayed.add(4,0,10.5)
  for i in 10: delayed.tick(1./90.)
  delayed.action(1)
  for i in 85: delayed.tick(1./90.)
  check(delayed.end==("truck" if count else ""),"same delayed input only crashes at speed")
 var rush=Race.new()
 rush.configure(0)
 for i in 16:
  var old=rush.speed
  rush.collect(i%2)
  check(rush.speed>old,"each flask adds speed")
 check(rush.speed>105 and rush.power==0,"stacked speed")
 rush.add(4,0,9.)
 for i in 40: rush.tick(1./90.)
 check(rush.end=="truck","late switch crashes")
 var plain=Race.new()
 plain.collect(0)
 check(plain.bottles==0 and plain.speed==R.SPEED,"adventure water unchanged")
 var f=Profile.new()
 for i in 10:
  check(f.unlocked(i) and not f.unlocked(i+1),"sequential qualification")
  var r=Race.new()
  r.configure(i)
  r.equip(R.TOP_EQUIPMENT)
  while r.end=="" and r.time<300:
   for item in r.items:
    if item.k in [15,17] and item.d>=r.meters:
     if item.l!=r.lane: r.action(signi(item.l-r.lane))
     break
   r.tick(1./90.)
  print("Trial ",i," ",r.end," ",r.time," peak ",r.peak," bottles ",r.bottles," rows ",r.waves)
  check(r.waves>=r.length_m/22. and r.peak>105.,"dense fast trial")
  check(r.pace==1. and r.end=="finish" and r.time<Race.ROUTES[i][2],"qualifying route "+str(i))
  check(f.trial_result(r),"store best")
  var trace=f.p.ghosts[str(i)]
  check(absf(Race.replay(trace,r.time,r.time).x-r.length_m)<.02,"ghost finish")
  check(trace.size()==3*(ceili(r.time*10.)+1),"ghost samples")
  r.end="car"
  check(not f.trial_result(r),"void crash")
 f.save()
 var saved_trials=Profile.new()
 saved_trials.read_save()
 check(saved_trials.p.ghosts.size()==10 and saved_trials.p.records.size()==10,"reload every ghost")
 check(saved_trials.unlocked(9) and saved_trials.jersey_ready(4),"persist time trial trophies")
