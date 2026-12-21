extends SceneTree
var game
func _initialize():
 call_deferred("launch")
func capture(id):
 await RenderingServer.frame_post_draw
 var img=root.get_texture().get_image()
 print(id," ",img.get_size())
 img.save_png("res://promo/"+id+".png")
func launch():
 game=preload("res://scenes/main.tscn").instantiate()
 root.add_child(game)
 game.profile.locked=true
 game.p.settings[1]=2
 game.quality()
 game.p.equip=[0,0,0,0,2]
 game.preview(game.p.equip)
 game.clear("poster")
 game.angle=1.13
 await process_frame
 await capture("poster")
 game.rect(0,0,489,720,"0a101de8")
 game.rect(63,246,93,9,"baff26")
 game.label("FB-BIKE",58,267,450,98,87)
 game.label("G  A  M  E",64,359,420,71,48,"baff26")
 await capture("cover")
 game.p.first=false
 game.start()
 game.race.rng.seed=1234
 for i in 200:
  await process_frame
  if game.race.meters>=24: break
 await capture("ride")
 game.p.settings[1]=1
 game.quality()
 root.size=Vector2i(1280,720)
 game.start()
 game.race.rng.seed=1234
 for j in 15: await process_frame
 var start=Time.get_ticks_msec()
 var count=0
 while Time.get_ticks_msec()-start<10000:
  await process_frame
  if game.state!="ride": game.start()
  count+=1
 print("Native ",RenderingServer.get_video_adapter_name()," frames ",count," ms ",Time.get_ticks_msec()-start," size ",root.size)
 quit()
