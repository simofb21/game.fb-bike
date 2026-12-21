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
 var r=idle()
 r.tick(.01)
 check(absf(r.meters-r.speed/360)<.00001 and r.energy<100,"integral")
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
 for d in [0.,52.,165.]:
  var standard=idle()
  var tucked=idle()
  standard.meters=d
  tucked.meters=d
  tucked.action(3)
  standard.tick(.05)
  tucked.tick(.05)
  var ratio=(tucked.speed-25)/(standard.speed-25)
  check(absf(ratio-(1.0001 if d==165 else 1.))<1e-8,"downhill tuck")
  print("grade ",Race.grade(d)," acceleration ratio ",ratio)
 for action in [0,2]:
  r=idle()
  r.action(action)
  for i in 35: r.tick(.01)
  r.add(21,0,r.meters)
  r.tick(.01)
  check(r.end=="" and (r.speed<20)==(action==0),"bump")
  var slowed=r.speed
  for i in 60: r.tick(.01)
  if action==0: check(r.speed>slowed,"recovery")
 r=Race.new()
 r.generate()
 for k in [2,6,4,7,21]:
  check(r.items.any(func(o): return o.k==k),"opening traffic")
 for b in 5:
  r=idle()
  r.energy=80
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
 check(r.end=="energy","fatigue")
 r=Race.new()
 r.rng.seed=1234
 var last=-100.
 var start=Time.get_ticks_msec()
 for j in 10000:
  r.generate()
  var lanes={}
  for o in r.items:
   if o.k>=15 and o.k!=21: continue
   if not lanes.has(o.d):
    check((o.d-last-7)/(87./3.6)>6./9.,"reaction")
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
 check(f.choose(0,1) and f.choose(0,1) and f.p.coins==0,"duplicate")
 f.p.look[1]=2
 r.meters=5010
 r.coins=18
 f.finish(r)
 var g=Profile.new()
 g.read_save()
 check(g.p.look[1]==2 and g.p.equip[0]==1 and g.p.coins==218 and g.owned(4,6),"persist")
 var file=FileAccess.open(Profile.PATH,FileAccess.WRITE)
 file.store_string('{"look":[null],"equip":7,"coins":-5}')
 file.close()
 f=Profile.new()
 f.read_save()
 check(f.p.coins==0 and f.p.look.size()==7,"bad data")
 for c in 5: check(R.NAMES[c].size()==R.PRICES[c].size(),"prices")
 var a=idle()
 var b=idle()
 b.stats=R.stats([9,4,5,4,14])
 for i in 3000:
  a.tick(.01)
  b.tick(.01)
 check(b.meters>a.meters and a.energy!=b.energy,"gear")
 call_deferred("scene_test")
func scene_test():
 var main=load("res://scenes/main.tscn").instantiate()
 root.add_child(main)
 await process_frame
 for c in 5:
  main.catalog(c)
  for j in R.NAMES[c].size():
   main.cycle(1)
   await process_frame
 for k in 22:
  var n=main.world.model(k)
  n.queue_free()
 main.teach()
 for act in [1,2,3]:
  main.race.action(act)
  for i in 15: main._process(.08)
 for i in 50: main._process(.08)
 check(not main.race.tutorial and main.race.coins>0,"tutorial")
 main.pause()
 main.resume()
 main.race.add(4,1,main.race.meters)
 for i in 20: main._process(.08)
 check(main.state=="over","over")
 main.start()
 check(main.race.coins==0 and main.race.meters==0,"restart")
 main.language()
 main.settings()
 main.stats()
 main.goals()
 main.look()
 main.home()
 print(checks," checks, ",failures," failures")
 quit(1 if failures else 0)
