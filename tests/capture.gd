extends SceneTree
var game
func _initialize():
 call_deferred("launch")
func capture(id):
 await RenderingServer.frame_post_draw
 var img=root.get_texture().get_image()
 print(id," ",img.get_size())
 img.save_png(("/tmp/" if id.begins_with("review-") or id=="drawing" or id.begins_with("slope") or id.begins_with("traffic") else "res://promo/")+id+".png")
func launch():
 game=preload("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 game.profile.locked=true
 game.pause_on_blur=false
 game.p.equip=[0,0,0,0,0]
 if "--bench" in OS.get_cmdline_user_args():
  await benchmark()
  return
 game.p.settings[1]=2
 game.quality()
 if "--pedal" in OS.get_cmdline_user_args():
  game.home()
  await create_timer(.9).timeout
  await capture("review-pedal-home")
  game.set_process(false)
  game.ui.visible=false
  game.cam.position=Vector3(-3.43,.88,0)
  game.cam.look_at(Vector3(0,.88,0))
  game.cam.h_offset=0.
  game.cam.v_offset=0.
  game.cam.fov=31
  for bike in [0,5,9]:
   game.p.equip[0]=bike
   game.preview(game.p.equip)
   await process_frame
   for step in 8:
    game.rider.phase=step*PI/4
    game.rider.animate(0,0,0,0,false,false)
    await capture("review-pedal%d-%d"%[bike,step])
  quit()
  return
 if "--themes" in OS.get_cmdline_user_args():
  for size in [Vector2i(1040,730),Vector2i(1280,540),Vector2i(360,640)]:
   root.size=size
   await create_timer(.4).timeout
   for night in [false,true]:
    game.p.dark=night
    for page in ["home","settings","career","shop"]:
     game.call(page)
     await process_frame
     await process_frame
     await capture("review-%s-%d-%d"%[page,size.x,int(night)])
  root.size=Vector2i(1280,720)
  await create_timer(.4).timeout
  game.p.first=false
  game.start()
  game.set_process(false)
  for direction in [1.,2.]:
   game.race.items.clear()
   for i in 3: game.race.add(2+i,i-1,(7.+i)/direction,direction)
   game.draw_ride(.12,0.)
   game.update_hud()
   await capture("review-traffic%d"%direction)
  quit()
  return
 if "--faces" in OS.get_cmdline_user_args():
  for sex in 2:
   game.p.female=sex==1
   game.p.look[3]=3 if sex else 0
   game.look(true)
   for i in 3:
    game.angle=[PI,2.38,PI*.5][i]
    await process_frame
    await process_frame
    await capture("review-face%d-%d"%[sex,i])
   game.look(false)
   await process_frame
   await process_frame
   await capture("review-rider%d"%sex)
  quit()
  return
 if "--slopes" in OS.get_cmdline_user_args():
  game.p.first=false
  game.start()
  game.set_process(false)
  for sample in [[0,0.],[200,.0269],[600,-.0257],[1200,.0833],[1500,-.0864],[0,.1],[0,-.1]]:
   game.race.meters=sample[0]
   game.race.items.clear()
   game.race.add(4,1,sample[0]+22.)
   game.race.add(15,-1,sample[0]+12.)
   game.draw_ride(.016,sample[1])
   game.update_hud()
   game.hud[1].text="330 W   %+d%%"%roundi(100*sample[1])
   await process_frame
   await capture("slope-%+d"%roundi(100*sample[1]))
  quit()
  return
 if "--glasses" in OS.get_cmdline_user_args():
  game.shop()
  await process_frame
  await process_frame
  await capture("review-shop-tabs")
  game.workshop()
  await process_frame
  await process_frame
  await capture("review-garage-tabs")
  game.p.coins=600
  game.open_glasses()
  for i in game.R.GLASSES.size():
   game.show_glasses(i)
   await process_frame
   await process_frame
   await capture("review-glasses%d"%i)
  game.shop()
  game.catalog(5)
  await process_frame
  await process_frame
  await capture("review-shop-glasses")
  game.p.equip[3]=game.R.CRONO_HELMET
  game.catalog(5)
  await process_frame
  await process_frame
  await capture("review-shop-visor")
  game.look(true)
  await process_frame
  await process_frame
  await capture("review-glasses-crono")
  quit()
  return
 if "--models" in OS.get_cmdline_user_args():
  await models()
  return
 if "--review" in OS.get_cmdline_user_args():
  await review()
  return
 game.home()
 await create_timer(1.).timeout
 await process_frame
 if "--home" in OS.get_cmdline_user_args():
  await capture("review-home")
  game.p.settings[0]=1
  game.p.peak=78.6
  game.p.total=38240
  game.p.best=12345
  game.p.collected=12345
  game.p.runs=123
  game.p.last_coins=123
  game.home()
  await create_timer(1.).timeout
  await capture("review-home-en")
  game.p.settings[0]=0
  root.size=Vector2i(360,640)
  await create_timer(.5).timeout
  game.home()
  await process_frame
  await capture("review-portrait")
  for page in ["career","tour","trials","daily","trophies","liveries","streak_page"]:
   game.call(page)
   await process_frame
   await capture("review-"+page)
  game.p.livery=2
  game.home()
  await process_frame
  await capture("review-magma")
  game.p.records["0"]=.2
  game.p.ghosts["0"]=[0,0,0,420,120,0,650,160,0]
  game.start(0)
  game.set_process(false)
  game.process_scene(.18)
  await capture("review-ghost")
  for i in 20: game.race.collect(i%2)
  game.process_scene(.2)
  await capture("review-boost")
  game.p.first=false
  game.start()
  for moment in [0,60,120,180,240,300]:
   game.race.time=moment
   game.draw_ride(.1,0.)
   game.update_hud()
   await capture("review-scenery%d"%moment)
  quit()
  return
 await capture("home")
 if "--promo-home" in OS.get_cmdline_user_args():
  quit()
  return
 game.shop()
 await process_frame
 await capture("shop")
 game.workshop()
 await process_frame
 await capture("garage")
 game.catalog(4)
 game.open_paint()
 game.change_motif(2)
 game.color_preset("1bd9bd")
 await process_frame
 await capture("paint")
 game.change_motif(4)
 game.draft[3]="0000000001111110010000000111100001000000010000000100000000000000"
 game.refresh_finish()
 await process_frame
 await capture("drawing")
 game.p.equip=[0,0,0,0,2]
 game.preview(game.p.equip)
 game.clear("poster")
 game.angle=1.13
 await process_frame
 await capture("poster")
 game.rect(0,0,489,720,"0a101de8")
 game.rect(63,246,93,9,game.ACCENT)
 game.label("FB-BIKE",58,267,450,98,87)
 game.label("G  A  M  E",64,359,420,71,48,game.ACCENT)
 await capture("cover")
 game.p.first=false
 game.start()
 game.race.rng.seed=1234
 for i in 300:
  await process_frame
  if game.race.meters>=24: break
 await capture("ride")
 for j in [1,2,3]:
  game.race.meters=24.+36*j
  game.race.lane=[1,0,-1,1][j]
  game.race.x=game.race.lane*3.
  await process_frame
  await capture("traffic"+str(j))
 for d in [0.,52.,165.]:
  game.race.meters=d
  game.race.items.clear()
  game.race.next=d+65
  await process_frame
  await capture("slope"+str(int(d)))
 await benchmark()
func benchmark():
 game.p.first=false
 game.p.settings[1]=1
 game.quality()
 root.size=Vector2i(1280,720)
 game.start()
 game.race.rng.seed=1234
 await create_timer(.8).timeout
 var start=Time.get_ticks_msec()
 var count=0
 while Time.get_ticks_msec()-start<10000:
  await process_frame
  if game.state!="ride": game.start()
  count+=1
 print("Native ",RenderingServer.get_video_adapter_name()," frames ",count," ms ",Time.get_ticks_msec()-start," size ",root.size," focused ",root.has_focus())
 game.queue_free()
 await process_frame
 await process_frame
 quit()

func review():
 var previous=game.profile
 game.profile=preload("res://scripts/profile.gd").new(true)
 game.p=game.profile.p
 game.p.total=2800
 game.p.best=1400
 game.p.runs=3
 game.p.best_coins=55
 game.p.collected=102
 game.profile.claim_mission("@coin_sprint")
 game.missions()
 await process_frame
 await capture("review-missions")
 game.profile=previous
 game.p=previous.p
 game.shop()
 for category in [0,1,2,3,4]:
  game.catalog(category)
  await process_frame
  await process_frame
  await capture("review-shop"+str(category))
 game.catalog(0)
 game.select_item(3)
 await process_frame
 await capture("review-aero")
 game.inspect_model()
 await process_frame
 await capture("review-side")
 game.workshop()
 await process_frame
 await capture("review-workshop")
 game.open_paint()
 game.color_preset("08767d")
 game.change_motif(3)
 await process_frame
 await capture("review-custom")
 game.look(true)
 await process_frame
 await capture("review-face")
 game.p.owned.append_array(["0-3","1-2","3-3","4-7"])
 game.p.equip=[3,2,0,3,7]
 game.workshop()
 await process_frame
 await capture("review-fit")
 game.inspect_model()
 await process_frame
 await capture("review-front")
 game.angle=PI/2
 await process_frame
 await capture("review-profile")
 game.p.equip=[0,0,0,0,0]
 game.p.first=false
 game.start()
 game.set_process(false)
 game.race.next=200.
 for row in [[7,8,16],[17,19,20],[18,15,7],[2,3,4],[5,11,12]]:
  game.race.items.clear()
  for lane in 3:
   game.race.add(row[lane],lane-1,4.)
  game._process(.001)
  await capture("review-road"+str(row[0]))
 for lane in [-1,0,1]:
  game.race.items.clear()
  game.race.lane=lane
  game.race.x=lane*3.
  game.race.meters=800. if lane!=0 else 300.
  game.race.next=1100.
  for pos in 3: game.race.add(7,pos-1,game.race.meters+6)
  if lane==0: game.race.action(2)
  for step in 12: game._process(.011)
  await capture("review-lane"+str(lane))
  game.race.jump=0.
  game.race.height=0.
 game.queue_free()
 await process_frame
 quit()

func models():
 game.shop()
 game.select_item(3)
 game.inspect_model(true)
 await process_frame
 await capture("review-bars")
 game.closeup=false
 game.store_camera()
 await process_frame
 await capture("review-grip")
 game.shop()
 for category in [0,3]:
  game.catalog(category)
  for i in range(3 if category==0 else 0,game.available.size()):
   game.select_item(i)
   game.inspect_model()
   game.angle=PI/2 if category==0 else 2.34
   game.store_camera()
   await process_frame
   await process_frame
   await capture("review-model%d-%d"%[category,i])
   if category==3:
    game.angle=PI/2
    game.store_camera()
    await process_frame
    await process_frame
    await capture("review-helmet%d"%i)
    game.angle=.26
    game.store_camera()
    await process_frame
    await process_frame
    await capture("review-back%d"%i)
 game.p.owned.append_array(["0-9","3-4"])
 game.p.equip=[9,0,0,4,0]
 game.workshop()
 game.inspect_model()
 game.angle=1.86
 game.store_camera()
 await process_frame
 await process_frame
 await capture("review-chrono-fit")
 game.p.first=false
 game.start()
 game.set_process(false)
 game._process(.01)
 await capture("review-rear")
 game.queue_free()
 await process_frame
 quit()
