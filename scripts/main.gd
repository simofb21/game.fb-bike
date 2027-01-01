extends Node3D
const Race=preload("race.gd")
const World=preload("world.gd")
const Rider=preload("rider.gd")
const Profile=preload("profile.gd")
const R=preload("res://data/rules.gd")
var words=JSON.parse_string(FileAccess.get_file_as_string("res://data/text.json"))
var profile=Profile.new()
var p
var sound=preload("sound.gd").new()
var world=World.new()
var rider
var ghost
var cam=Camera3D.new()
var sun=DirectionalLight3D.new()
var studio=preload("studio.gd").new()
var shopping=false
var ui=CanvasLayer.new()
var race=Race.new()
var state="home"
var hud=[]
var angle=1.19
var category=0
var index=0
var gesture=null
var home_pointer=-1
var tuck=0.
var chase=Vector3(0,2.46,4.55)
var news=[]
var pending_missions=[]
var mission_queue=[]
var mission_until=0.
var mission_banner
var mission_text
var event_banner
var event_text
var biome_palette
var fallen=0.
var clock=0.
var pause_on_blur=true
var slow_frames=0
var reduced_ride=false
var software_web=false
const ACCENT=R.ACCENT
const INK="064e3b"
const MUTED="bce8d9"
const POWERS=["@water_bottle","@power_gel","@team_car","@downhill_boost","@wings"]
func t(s):
 return words[s][p.settings[0]] if words.has(s) else s
func _ready():
 # Avoid compositor stalls on Linux. Browsers own their frame scheduling.
 if OS.get_name()=="Linux" and DisplayServer.get_name()!="headless":
  DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
  Engine.max_fps=60
 if OS.has_feature("android"): Engine.max_fps=30
 if OS.has_feature("web"):
  software_web=bool(JavaScriptBridge.eval("""(() => {
   const gl=document.getElementById('canvas').getContext('webgl2');
   const ext=gl && gl.getExtension('WEBGL_debug_renderer_info');
   return !!ext && /swiftshader|llvmpipe|software rasterizer/i.test(gl.getParameter(ext.UNMASKED_RENDERER_WEBGL));
  })()"""))
 profile.read_save()
 p=profile.p
 add_child(sound)
 sound.setup(p.settings)
 add_child(world)
 if not OS.has_feature("web"): world.setup()
 add_child(cam)
 add_child(sun)
 add_child(ui)
 var env=Environment.new()
 env.background_mode=Environment.BG_SKY
 env.sky=Sky.new()
 if OS.has_feature("android"):
  env.sky.radiance_size=Sky.RADIANCE_SIZE_32
  env.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
 var sky=ProceduralSkyMaterial.new()
 sky.sky_energy_multiplier=.59
 sky.ground_energy_multiplier=.38
 sky.sky_top_color=Color("175996")
 sky.sky_curve=.36
 sky.sky_horizon_color=Color("b1d5e9")
 sky.ground_horizon_color=Color("fcebd1")
 sky.ground_bottom_color=Color("77854d")
 biome_palette=sky
 env.sky.sky_material=sky
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("fff6ec")
 env.ambient_light_sky_contribution=0.
 env.ambient_light_energy=.36
 env.fog_enabled=true
 env.fog_density=.0045
 env.fog_light_color=Color("a8cee3")
 cam.environment=env
 cam.far=440
 sun.rotation_degrees=Vector3(-46,-38,0)
 sun.light_color=Color("fff0d6")
 sun.light_energy=.64
 sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
 sun.directional_shadow_max_distance=39
 add_child(studio)
 studio.setup(self)
 quality()
 get_window().size_changed.connect(resize_screen,CONNECT_DEFERRED)
 resize_screen()
 home()
func adapt_ride(dt):
 if p.settings[1]!=1: return
 if reduced_ride:
  slow_frames=slow_frames+1 if dt<.035 else 0
  if slow_frames>=150:
   slow_frames=0
   reduced_ride=false
   quality()
  return
 slow_frames=slow_frames+1 if dt>.042 else maxi(0,slow_frames-1)
 if slow_frames>=30:
  slow_frames=0
  reduced_ride=true
  quality()
func quality():
 var q=0 if reduced_ride or (software_web and p.settings[1]==1) else p.settings[1]
 world.quality=q
 var viewport=get_viewport()
 var scale_3d=[.56,.8,1.][q]
 var light_render=OS.has_feature("android") or (OS.has_feature("web") and (q<2 or state=="look"))
 if OS.has_feature("web") or OS.has_feature("android"):
  var pixels=maxf(1.,float(get_window().size.x)*get_window().size.y)
  scale_3d=minf([.68,.92,1.][q],sqrt([380000.,850000.,1500000.][q]/pixels))

 if OS.has_feature("web") and q<2:
  # Bound fragment work on high-DPI screens and software WebGL.
  scale_3d=minf(scale_3d,.52 if q==0 else .76)
  if software_web and state=="ride": scale_3d=minf(scale_3d,sqrt(130000./maxf(1.,get_window().size.x*get_window().size.y)))
 viewport.scaling_3d_scale=scale_3d
 sun.shadow_enabled=q==2 and not light_render
 viewport.msaa_3d=Viewport.MSAA_2X if q==2 and not light_render else Viewport.MSAA_DISABLED

func preview(e):
 if rider: rider.queue_free()
 rider=Rider.new()
 add_child(rider)
 var appearance=p.look.duplicate()
 var colours=profile.livery()
 if state in ["home","ride","look"] and not colours.is_empty(): appearance[7]=colours[6]
 rider.female=p.female
 rider.portrait=state=="look" and portrait
 rider.glasses_model=p.glasses
 if state=="glasses":
  appearance[7]=tint_preview
  rider.glasses_model=glasses_preview
 if state=="home": rider.phase=-1.24
 rider.setup(e,appearance,not ((OS.has_feature("web") or OS.has_feature("android")) and state in ["home","ride"] and p.settings[1]<2),profile.race_colours() if state in ["home","ride","look"] else p.designs,state!="ride")
 if state in ["home","ride"]: rider.batch_bike()
 if state in ["workshop","paint"]:
  rider.phase=-1.24 if not closeup else (-.17 if category==0 else .54)
  rider.animate(0,0,0,0,false,false)
func mark_home_ready():
 await RenderingServer.frame_post_draw
 if state=="home":
  JavaScriptBridge.eval("document.getElementById('canvas').dataset.screen='home'")

func clear(s):
 if ghost and s not in ["ride","pause","fall"]:
  ghost.queue_free()
  ghost=null
 if s not in ["ride","over","pause","fall"]:
  slow_frames=0
  if reduced_ride:
   reduced_ride=false
   quality()
 var previous=state
 state=s
 if rider: rider.visible=state not in ["board","missions","loading"]
 if OS.has_feature("web"):
  if s=="home": mark_home_ready.call_deferred()
  else: JavaScriptBridge.eval("document.getElementById('canvas').dataset.screen='"+s+"'")
  OS.low_processor_usage_mode=s=="look"
  if previous in ["look","home","ride"] or s in ["look","home","ride"]: quality()
 if s=="ride": sky_step=-1.
 studio.show_scene(self,s not in ["ride","over","pause","fall"])
 gesture=null
 home_pointer=-1
 for n in ui.get_children():
  ui.remove_child(n)
  n.queue_free()
 hud=[]
 layout_controls.call_deferred()
func place(n,x,y,w,h):
 ui.add_child(n)
 n.position=Vector2(x,y)
 n.size=Vector2(w,h)
 n.mouse_filter=Control.MOUSE_FILTER_IGNORE
 return n
func tone(light,night):
 return night if p.dark else light

func surface_color(role):
 match role:
  "panel": return tone("ffffff","101e1c")
  "card": return tone("effaf5","1b332f")
  "line": return tone("cbe9df","34544c")
  "done": return tone("cff4e4","10533f")
 return role

func rect(x,y,w,h,c="panel"):
 var n=ColorRect.new()
 n.color=Color(surface_color(c))
 return place(n,x,y,w,h)

func text_color(c):
 if c=="on_green": return "ffffff"
 if c in [ACCENT,"ffce57","ffdf89"]: return tone("057653","73f2c6")
 if c in [MUTED,"a4b9ce"]: return tone("42695e","bce8d9")
 if c in ["ff8963","ff916b","ff926b"]: return tone("ac381f","ffad91")
 return tone(INK,"f2fff9")

func label(s,x,y,w=400,h=42,size=23,c="ffffff"):
 var n=Label.new()
 n.text=t(s)
 n.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 n.add_theme_font_size_override("font_size",size)
 n.add_theme_color_override("font_color",Color(text_color(c)))
 return place(n,x,y,w,h)
func button(s,x,y,w,h,fn,primary=false):
 var n=Button.new()
 n.text=t(s)
 n.focus_mode=Control.FOCUS_NONE
 n.add_theme_font_size_override("font_size",21)
 for mode in ["normal","hover","pressed"]:
  var style=StyleBoxFlat.new()
  var fill=ACCENT if primary else surface_color("card")
  if mode!="normal": fill="087654" if primary else tone("d4f4e7","285348")
  style.bg_color=Color(fill)
  style.set_corner_radius_all(15)
  style.set_border_width_all(1)
  style.border_color=Color(ACCENT if primary or mode!="normal" else surface_color("line"))
  n.add_theme_stylebox_override(mode,style)
  n.add_theme_color_override("font_"+("" if mode=="normal" else mode+"_")+"color",Color("ffffff" if primary else text_color(INK)))
 var disabled=n.get_theme_stylebox("normal").duplicate()
 disabled.bg_color=Color(surface_color("line"))
 n.add_theme_stylebox_override("disabled",disabled)
 n.add_theme_color_override("font_disabled_color",Color(text_color(MUTED)))
 place(n,x,y,w,h)
 n.mouse_filter=Control.MOUSE_FILTER_STOP
 n.pressed.connect(sound.click)
 n.pressed.connect(fn)
 return n
func back():
 button("‹   Menu",48,628,167,57,home)
func icon(id,x,y,side=28,c=ACCENT):
 var mark=preload("icon.gd").new()
 mark.id=id
 mark.ink=Color("ffffff" if c=="on_green" else tone(ACCENT,"73f2c6"))
 return place(mark,x,y,side,side)
func title(s,x,y,size_px,w=460):
 var n=label(s,x,y,w,size_px*1.35,size_px)
 var font=FontVariation.new()
 font.base_font=ThemeDB.fallback_font
 font.variation_embolden=.78
 font.variation_transform=Transform2D(Vector2(1,.15),Vector2.DOWN,Vector2.ZERO)
 n.add_theme_font_override("font",font)
 return n
func badge(x,y):
 rect(x,y,161,49,"panel")
 icon("coin",x+13,y+10,29,"ffce57")
 label("%d FB"%p.coins,x+47,y,114,49,mini(20,165/("%d FB"%p.coins).length()))
func panel(w):
 rect(0,0,w,720,"panel")
 rect(w,0,1,720,"line")
func dashboard_font(weight,width=100):
 var font=FontVariation.new()
 font.base_font=preload("res://assets/UbuntuSans.ttf")
 font.variation_opentype={"weight":weight,"width":width}
 return font
var display_face=dashboard_font(800,82)
var text_face=dashboard_font(550)
var number_face=dashboard_font(700,90)
func dash(text,x,y,w,h,px,face,color="ffffff",align=HORIZONTAL_ALIGNMENT_LEFT):
 var n=label(text,x,y,w,h,px,color)
 n.add_theme_font_override("font",face)
 n.horizontal_alignment=align
 return n

func brand(x,y,side):
 var logo=TextureRect.new()
 logo.texture=preload("res://assets/fb-bike.svg")
 logo.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 place(logo,x,y,side,side)

func home():
 profile.refresh_day(Profile.today())
 clear("home")
 race=Race.new()
 if world.team: world.draw(race,0)
 angle=2.16
 preview(p.equip)
 if tall:
  mobile_home()
  return
 var dial=preload("instruments.gd").new()
 dial.track=Color(surface_color("line"))
 dial.peak=p.peak
 var goal=R.MILE.back()
 var prev=0
 for distance in R.MILE:
  goal=distance
  if p.total<distance*1000 or distance==R.MILE.back(): break
  prev=distance
 dial.progress=clampf((p.total/1000.-prev)/(goal-prev),0.,1.)
 place(dial,0,0,660,720)
 var center=HORIZONTAL_ALIGNMENT_CENTER
 rect(0,0,1280,86,"panel")
 rect(0,85,1280,1,"line")
 brand(36,15,54)
 dash("FB-BIKE",98,8,205,66,44,display_face)
 if profile.demo: dash("DEV DEMO",265,19,162,48,19,number_face,ACCENT)
 button(tr2("Carriera","Career")+"   Lv. %d"%profile.level(),385,13,215,56,career)
 rect(393,73,199,4,"line")
 rect(393,73,199*xp_fraction(),4,ACCENT)
 reward_shortcut(614,13,203,56)
 icon("coin",831,27,32,"ffce57")
 dash("%d FB"%p.coins,875,14,174,56,25,number_face,"ffdf89")
 var lang=button("IT   /   EN",1050,17,116,53,language)
 lang.add_theme_font_override("font",number_face)
 button("",1180,17,60,53,settings)
 icon("tune",1195,28,30,"ffffff")
 dash(tr2("BICI ATTIVA","ACTIVE BIKE"),48,106,492,34,19,number_face,ACCENT)
 dash(R.NAMES[0][p.equip[0]].to_upper(),44,134,550,99,76,display_face)
 var stats_list=[["@top_speed","%d km/h"%roundi(dial.peak)],["Record","%d m"%p.best],["@rides",str(p.runs)],["@collected",str(p.collected)],["@last_coins","%d FB"%p.last_coins],[tr2("Distanza","Distance"),"%06d m"%int(p.total)]]
 for i in 6:
  var x=48+174*(i%3)
  var y=238+75*int(i/3)
  dash(stats_list[i][0],x,y,171,26,17,text_face,"a4b9ce")
  dash(stats_list[i][1],x,y+24,171,40,28,number_face)
 bike_target(48,397,470)
 dash(tr2("Traguardi  ›","Milestones  ›"),48,482,190,43,21,number_face,ACCENT)
 dash("%.2f / %d km"%[p.total/1000.,goal],235,482,283,43,22,number_face,"ffffff",HORIZONTAL_ALIGNMENT_RIGHT)
 var link=button("",42,477,484,76,goals)
 link.flat=true
 rect(0,596,1280,124,"panel")
 rect(0,596,1280,1,"line")
 for i in 5:
  var x=14+132*i
  var tab=button("",x,610,126,94,[workshop,shop,look,daily,tour][i])
  tab.add_theme_stylebox_override("normal",StyleBoxEmpty.new())
  icon(["bike","cart","user","chart","cup"][i],x+44,620,37)
  dash(["@workshop","@shop","@rider",daily_name(),tour_name()][i],x,658,126,39,19,display_face,"f0f4f6",center)
  if i>0: rect(x-5,628,1,58,"line")
 mode_buttons(700,612,553,92)
 if profile.error: label("@save_error",650,98)
func language():
 p.settings[0]=1-p.settings[0]
 if OS.has_feature("web"):
  JavaScriptBridge.eval("localStorage.setItem('fb-bike-language', '%s')"%["it","en"][p.settings[0]])
 profile.save()
 home()
func start(course=-1):
 if ghost:
  ghost.queue_free()
  ghost=null
 if course>=0 and not profile.unlocked(course): return
 if not world.team:
  clear("loading")
  var width=720 if tall else 1280
  var progress=label("",0,screen_h*.5-44,width,88,31)
  progress.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
  while not world.team:
   progress.text=tr2("Preparo il percorso","Preparing route")+"   %d%%"%int(world.segments.size()*100/14.)
   await get_tree().process_frame
   if state!="loading": return
   # A slow WebGL frame can cost more than several section builds.
   var deadline=Time.get_ticks_msec()+32
   world.prepare_step()
   while not world.team and Time.get_ticks_msec()<deadline:
    world.prepare_step()
 clear("ride")
 race=Race.new()
 pending_missions=R.MISSIONS.keys().filter(func(id):return not profile.mission_complete(id))
 if course>=0: pending_missions.clear()
 mission_queue.clear()
 mission_until=0.
 race.tutorial=p.first and course<0
 if course>=0:
  race.configure(course)
  if p.ghosts.has(str(course)): create_ghost()
 race.equip(p.equip)
 preview(p.equip)
 tuck=1. if race.tucked else 0.
 fallen=0
 chase=Vector3(0,2.95,5.75) if tall else Vector3(0,2.46,4.55)
 cam.position=chase
 world.set_tilt(0.)
 cam.fov=46 if tall else 67
 build_hud()
func build_hud():
 challenge_strip=rect(18 if tall else 341,screen_h-88 if tall else 646,684 if tall else 598,58)
 challenge_text=label("",challenge_strip.position.x,challenge_strip.position.y,challenge_strip.size.x,58,23 if tall else 20,ACCENT)
 challenge_text.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 challenge_strip.visible=false
 challenge_text.visible=false
 if tall:
  mobile_hud()
  return
 rect(24,22,360,87)
 rect(896,22,270,87)
 hud=[label("",42,23,200,58,33),label("",210,31,171,44,21),rect(44,83,320,9,ACCENT),label("",912,25,244,42,26),label("",913,67,244,30,18,ACCENT),label("",411,24,470,55,24,INK)]
 hud[5].horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 mission_banner=rect(24,118,360,43)
 mission_text=label("",39,118,340,43,18,ACCENT)
 mission_banner.visible=false
 mission_text.visible=false
 event_banner=rect(896,118,343,43)
 event_text=label("",909,118,318,43,19,"ffce57")
 event_banner.visible=false
 event_text.visible=false
 button("",1182,22,73,73,pause)
 icon("pause",1201,41,35,"ffffff")
 if race.tutorial:
  rect(230,574,820,122)
  hud.append(label("",253,585,770,91,23))
  button("@skip_guide",1061,613,186,60,skip)
func skip():
 race.tutorial=false
 race.next=race.meters+33
 p.first=false
 profile.save()
 clear("ride")
 build_hud()
func update_mission_banner():
 for i in range(pending_missions.size()-1,-1,-1):
  var id=pending_missions[i]
  if profile.mission_complete(id,race):
   mission_queue.append(id)
   pending_missions.remove_at(i)
 if race.time>=mission_until and not mission_queue.is_empty():
  if mission_until>0.: mission_queue.pop_front()
  mission_until=race.time+2.6 if not mission_queue.is_empty() else 0.
 mission_banner.visible=not mission_queue.is_empty()
 mission_text.visible=mission_banner.visible
 if mission_text.visible: mission_text.text=t("@mission_done")%t(mission_queue.front())

func update_hud():
 if race.route<0: show_challenge()
 update_mission_banner()
 var r=race
 event_banner.visible=r.ride_event!=""
 event_text.visible=event_banner.visible
 if event_text.visible:
  var factor=" ×%d"%r.gold_multiplier() if r.ride_event=="@gold_rush" else " +12%"
  event_text.text=t(r.ride_event)+factor+"   %d s"%ceili(r.event_until-r.time)
 hud[0].text="%d km/h"%round(r.speed)
 hud[1].text="%d W   %+d%%"%[roundi(r.watts),roundi(100*r.slope_now())]
 hud[2].size.x=3.2*r.energy
 hud[2].color=Color("ff513a" if r.energy<22 else ("ffbc48" if r.energy<60 else ACCENT))
 hud[3].text="%d m    /    %d FB"%[r.meters,r.coins]
 var size=mini(24 if tall else 26,340/hud[3].text.length())
 if hud[3].get_theme_font_size("font_size")!=size: hud[3].add_theme_font_size_override("font_size",size)
 hud[4].text="Record   %d m"%maxf(r.meters,p.best)
 if r.time<r.reward_until: hud[4].text="%d m   +%d FB"%[floori(r.meters/250.)*250,r.distance_reward]
 hud[5].text=t(POWERS[r.power])+"   %.1f s"%r.left if r.power else (t("@low_energy") if r.energy<22 else (t("@speed_bump")+"   −28%" if r.bump>0 else ""))
 if r.drink>0 and not r.power: hud[5].text=t(POWERS[0])+"   +36%"
 if r.route>=0:
  hud[3].text="%.2f s    %d m"%[r.time,ceili(r.length_m-r.meters)]
  challenge_strip.visible=true
  challenge_text.visible=true
  challenge_text.text=tr2("Spinta","Boost")+"  ×%d      +%.1f km/h"%[r.bottles,r.speed-r.pedal_speed]
  var flash=smoothstep(.35,1.,r.boost_flash)
  challenge_strip.color=Color(surface_color("panel")).lerp(Color(surface_color("done")),flash)
  challenge_text.add_theme_color_override("font_color",Color(text_color(ACCENT)))
  hud[4].text="%s    < %d s"%[Race.ROUTES[r.route][0],Race.ROUTES[r.route][2]]
 if ghost:
  event_banner.visible=true
  event_text.visible=true
  event_text.text=tr2("Fantasma","Ghost")+"   %+.1f m  •  %.2f s"%[r.meters-ghost_position().x,p.records[str(r.route)]]
 if hud.size()>6:
  if not r.tutorial: skip()
  else:
   var touch=DisplayServer.is_touchscreen_available()
   hud[6].text=t((["@swipe_right","@swipe_up","@swipe_down"] if touch else ["@d_change_lane","@w_jump","@s_tuck"])[r.step] if r.step<3 else ["@collect_the_gold_coin_for_the_shop","@bottle_guide","@gel_guide"][r.step-3])
func pause():
 if state!="ride": return
 clear("pause")
 rect(430,210,420,307)
 label("@paused",475,239,350,55,38)
 button("@resume",475,315,330,70,resume,true)
 button("@finish",475,401,330,65,finish)
func resume():
 clear("ride")
 build_hud()
func finish():
 if race.route>=0:
  trial_over()
  return
 race.stop_event()
 var before=profile.xp()
 news=profile.finish(race)
 label("+%d XP    •    Lv. %d"%[profile.xp()-before,profile.level()],50,180,400,34,20,"ffce57")
 var completed=pending_missions.filter(func(id):return profile.mission_complete(id))
 if not mission_queue.is_empty(): completed.append_array(mission_queue)
 pending_missions.clear()
 clear("over")
 rect(0,0,485,720)
 label("@ride_over",47,53,400,75,50)
 var causes=["@ride_ended","@out_of_energy","@collision"]
 label(causes[0 if race.end=="" else (1 if race.end=="energy" else 2)],50,134,400,48,25,ACCENT)
 label("%d m     /     %d FB"%[race.meters,race.coins],48,218,430,60,35)
 label("Record    %d m\nMax        %.1f km/h"%[p.best,race.peak],50,293,420,85,25)
 label("\n".join(news),50,388,430,94,20,ACCENT)
 if not completed.is_empty():
  if completed.size()>6:
   var extra=completed.size()-5
   completed=completed.slice(0,5)
   completed.append(t("@more_missions")%extra)
  rect(510,26,470,68+38*completed.size())
  for i in completed.size():
   label(t("@mission_done")%t(completed[i]) if completed[i].begins_with("@") else completed[i],530,36+i*38,440,36,21,ACCENT)
 if available_rewards()>0: button(mission_title(),528,610,350,62,missions,true)
 button("@retry",48,499,381,74,start,true)
 button("Menu",48,590,381,65,home)
func _notification(what):
 if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED]:
  home_pointer=-1
  if pause_on_blur: pause()
 if what==NOTIFICATION_OS_MEMORY_WARNING and is_node_ready():
  slow_frames=0
  reduced_ride=true
  quality()
  world.release_idle_models()
func drag_home(e):
 var touch=e is InputEventScreenTouch or e is InputEventScreenDrag
 if not touch and not (e is InputEventMouseButton or e is InputEventMouseMotion): return
 if touch and e.index!=0: return
 if e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT: return
 # A touch can also generate mouse events. Follow only the original pointer.
 var pointer=1 if touch else 0
 if home_pointer!=-1 and home_pointer!=pointer: return
 var area=Rect2(0,208,720,screen_h-628) if tall else Rect2(660,86,620,510)
 var pos=e.position-ui.offset
 if e is InputEventScreenTouch or e is InputEventMouseButton:
  home_pointer=pointer if e.pressed and area.has_point(pos) else -1
  gesture=pos
 elif home_pointer==pointer:
  if not touch and not (e.button_mask&MOUSE_BUTTON_MASK_LEFT):
   home_pointer=-1
   return
  angle=wrapf(angle+(pos.x-gesture.x)*TAU/area.size.x,0.,TAU)
  gesture=pos

func _input(e):
 if e is InputEventKey and e.pressed and not e.echo:
  if state=="home" and e.keycode in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:
   start()
  elif e.keycode==KEY_ESCAPE:
   if state=="inspect": display()
   elif state=="paint": display()
   elif state=="glasses" and not glasses_catalog: look(true)
   elif state=="pause": resume()
   elif state=="ride": pause()
   elif state!="home": home()
  elif state=="ride":
   match e.keycode:
    KEY_A,KEY_LEFT: race.action(-1)
    KEY_D,KEY_RIGHT: race.action(1)
    KEY_UP,KEY_W,KEY_SPACE: race.action(2)
    KEY_S,KEY_DOWN: race.action(3)
  get_viewport().set_input_as_handled()
 if state=="home":
  drag_home(e)
  return
 if e is InputEventScreenTouch or e is InputEventMouseButton:
  if e is InputEventScreenTouch and e.index!=0: return
  gesture=e.position if e.pressed else null
 if gesture!=null and (e is InputEventScreenDrag or e is InputEventMouseMotion):
  var d=e.position-gesture
  if state=="ride" and d.length()>(32 if tall else 45):
   race.action(signi(int(d.x)) if absf(d.x)>absf(d.y) else (2 if d.y<0 else 3))
   gesture=null
  elif state=="inspect" or (state in ["workshop","look","paint","glasses"] and (gesture.y<ui.offset.y+screen_h-panel_height() if tall else gesture.x>ui.offset.x+530)):
   turn(d.x*.009/.44)
   gesture=e.position
func _process(dt):
 if state=="loading": return
 if state=="home" and not world.team: world.prepare_step()
 process_scene(dt)
 if state in ["ride","fall","pause","over"]: return
 if not tall:
  # Preserve the showroom framing when more space opens vertically.
  if ui.offset.y>0 and state not in ["board","missions"]:
   var height_scale=1.+ui.offset.y/360.
   cam.fov=rad_to_deg(2*atan(tan(deg_to_rad(cam.fov)*.5)*height_scale))
  return
 cam.h_offset=0.
 var span=2.*cam.position.distance_to(Vector3(0,.84,0))*tan(deg_to_rad(cam.fov)*.5)
 if state=="look" and portrait: span=2.*1.55*tan(deg_to_rad(cam.fov)*.5)
 elif state=="glasses": span=2.*tan(deg_to_rad(cam.fov)*.5)
 elif state in ["workshop","paint","inspect"]:
  var distance=1. if state=="inspect" and bar_view else (5.8 if not closeup or category==0 else 3.43)
  span=2.*distance*tan(deg_to_rad(cam.fov)*.5)
 var center=(screen_h-230.)*.5/screen_h if state=="home" else (.5 if state=="inspect" else .5*(screen_h-panel_height())/screen_h)
 var available_h=screen_h-panel_height()
 if state in ["workshop","paint"]:
  available_h-=310
  center=(73+available_h*.5)/screen_h
 if state in ["look","glasses"]:
  available_h-=100.
  center=(available_h*.5+22.)/screen_h
 if state!="inspect":
  var required=520. if state in ["home","workshop","paint"] else 650.
  if state=="home": available_h=screen_h-800.
  var zoom=maxf(1.,required/maxf(available_h,120.))
  cam.fov=rad_to_deg(2*atan(tan(deg_to_rad(cam.fov)*.5)*zoom))
  span*=zoom
 cam.v_offset=(ui.offset.y+center*screen_h-get_window().content_scale_size.y*.5)*span/720.
func process_scene(dt):
 if not rider: return
 clock+=dt
 sound.update(dt,race,state=="ride")
 if state in ["pause","over"]: return
 if state=="fall":
  fallen+=dt
  rider.rotation.z=1.43*smoothstep(0,.52,fallen)
  rider.position.y=.2*fallen
  if fallen>.75: finish()
  return
 if state in ["workshop","paint","inspect"]:
  store_camera()
  return
 if state=="glasses" or (state=="look" and portrait):
  var head=rider.body.get_node("Head").global_position
  if state=="look":
   var target=head-Vector3.UP*.026
   cam.position=target+Vector3(1.55*sin(angle),.027,1.55*cos(angle))
   cam.look_at(target)
   cam.fov=13.
   cam.h_offset=-.126
   cam.v_offset=0.
  else:
   cam.position=head+Vector3(sin(angle),.065,cos(angle))
   cam.look_at(head)
   cam.fov=19
   cam.h_offset=-.12
   cam.v_offset=0.
  return
 if state!="ride":
  cam.fov=(43 if tall else 44) if state=="home" else 36
  cam.position=Vector3(3.43*sin(angle),1.26,3.43*cos(angle))
  cam.look_at(Vector3(0,.84,0))
  cam.h_offset=-1.05 if state=="home" else -.74
  cam.v_offset=-.12 if state=="home" else 0
  return
 adapt_ride(dt)
 cam.h_offset=0
 var r=race
 dt=minf(dt,.25)
 if r.route>=0:
  r.reserve_time+=dt
  while r.reserve_time>=1./90.:
   r.tick(1./90.)
   r.reserve_time-=1./90.
 else:
  var parts=ceili(dt*90)
  for i in parts: r.tick(dt/parts)
 draw_ride(dt,r.slope_now())
 update_hud()
 if r.end=="finish": finish()
 elif r.end!="":
  clear("fall")
  sound.effect("impact",.68)
  if r.end=="energy": finish()

# Exaggerate the grade only in the renderer. The route and pedal model use rise/run.
static func road_pitch(grade):
 var fraction=clampf(grade/.1,-1.,1.)
 return deg_to_rad(75.)*fraction*(.45+.55*absf(fraction))

func draw_ride(dt,grade):
 var r=race
 update_biome(r.scenery())
 var pitch=road_pitch(grade)
 world.set_tilt(pitch)
 world.draw(r,dt)
 if ghost: draw_ghost(dt)
 rider.position=Vector3(r.x,r.height,0).rotated(Vector3.RIGHT,pitch)
 rider.rotation.x=pitch
 tuck=move_toward(tuck,1. if r.tucked else 0.,dt*10)
 rider.animate(dt*r.pace,r.speed,tuck,clampf((r.x-r.lane*3)*.17,-.28,.28),r.energy<22,r.power==4,r.watts)
 var bend=(Race.center(r.meters+12.)-Race.center(r.meters))*smoothstep(1.,16.,r.meters) if p.close_camera else 0.
 var sway=p.settings[5]*sin(rider.phase)*.036*smoothstep(0.,80.,r.watts)*smoothstep(1.,8.,r.meters)
 var view=Vector3(r.x*.72-bend*.38+sway,2.42 if tall else 2.05,4.76 if tall else 3.92)
 if not p.close_camera: view=Vector3(r.x*.64,2.95 if tall else 2.46,5.75 if tall else 4.55)
 view.y+=r.height*.76
 chase=chase.lerp(view,minf(1,dt*7))
 # Keep a visible angle between the view and the road without dipping below it.
 var follow=pitch*(.80 if pitch>0. else .86)
 var pivot=Vector3.UP*(1.01+r.height*.64)
 var anchor=pivot.rotated(Vector3.RIGHT,pitch)
 cam.position=anchor+(chase-pivot).rotated(Vector3.RIGHT,follow)
 cam.fov=lerpf(cam.fov,(42 if tall else 63)+r.speed*.105+(3 if r.power else 0),dt*2)
 cam.look_at(anchor+Vector3(r.x*.62+bend*.42,0,-5).rotated(Vector3.RIGHT,follow))
 cam.v_offset=p.settings[5]*(.008*sin(clock*34)+.052*r.bump*sin(28*r.bump))
 studio.surface.set_shader_parameter("pan",clampf(.012*bend+.004*chase.x,-.032,.032))
 studio.surface.set_shader_parameter("offset_y",.335-.26*follow+r.height*.014)
 sun.basis=world.basis*studio.road_light

var sky_step=-1.
func update_biome(phase):
 if world.terrain.is_empty(): return
 var segment=floori(phase)
 var blend=phase-segment
 if segment+blend==sky_step: return
 sky_step=segment+blend
 var weather=[Vector3.ZERO,Vector3.ZERO,Vector3(.15,0,0),Vector3.RIGHT,Vector3.UP,Vector3.BACK]
 var mood=weather[segment%6].lerp(weather[(segment+1)%6],blend)
 studio.surface.set_shader_parameter("weather",mood)
 world.foliage.set_shader_parameter("weather",mood)
 sun.light_color=Color("fff0d6").lerp(Color("acc8ff"),mood.z)
 sun.light_energy=.64-.30*mood.z
 cam.environment.fog_light_energy=.64-.23*mood.z
 var a=world.terrain[posmod(segment,world.terrain.size())]
 var b=world.terrain[posmod(segment+1,world.terrain.size())]
 biome_palette.sky_top_color=Color(a[0]).lerp(Color(b[0]),blend)
 biome_palette.sky_horizon_color=Color(a[1]).lerp(Color(b[1]),blend)
 biome_palette.ground_bottom_color=Color(a[2]).lerp(Color(b[2]),blend)
 biome_palette.ground_horizon_color=Color(a[3]).lerp(Color(b[3]),blend)
 cam.environment.fog_light_color=Color(a[3]).lerp(Color(b[3]),blend)

const DETAIL_ANGLES=[PI/2,1.55,1.91,2.48,2.51]
var catalog_scroll: ScrollContainer
var portrait=false
var available=[]
var closeup=true
var bar_view=false
var bar_angle=2.15
func workshop():
 shopping=false
 catalog(0)
func shop():
 shopping=true
 catalog(0)
func toggle_store():
 shopping=not shopping
 catalog(category)
func catalog(c):
 category=c
 if c==R.CATEGORY.size():
  open_glasses(true)
  return
 available=[]
 for i in R.NAMES[c].size():
  if shopping or profile.owned(c,i): available.append(i)
 index=p.equip[c]
 if shopping:
  for i in available:
   if not profile.owned(c,i) and R.PRICES[c][i]>0:
    index=i
    break
 angle=DETAIL_ANGLES[c]
 closeup=shopping or c!=0
 if not closeup: angle=2.56
 display()
func select_item(i):
 if i in available:
  index=i
  display()
func cycle(d):
 select_item(available[wrapi(available.find(index)+d,0,available.size())])
func purchase():
 if profile.choose(category,index):
  if shopping:
   shopping=false
   closeup=false
   angle=2.56
  available=available.filter(func(i):return profile.owned(category,i))
 display()
func item_name(i):
 return t(R.NAMES[category][i])
func price_tag(i):
 if p.equip[category]==i: return t("@equipped")
 if profile.owned(category,i): return t("@owned")
 var price=R.PRICES[category][i]
 return "%d FB"%price if price>0 else "%d km"%-price
func toggle_detail():
 closeup=not closeup
 angle=DETAIL_ANGLES[category] if closeup else 2.56
 if state=="paint": edit_finish()
 else: display()
func store_camera():
 rider.cyclist.visible=not (category==0 and closeup)
 if state=="inspect" and bar_view:
  var focus=Vector3(0,.866,-.586) if index==9 else Vector3(0,.87,-.511)
  cam.fov=43 if index==9 else 38
  cam.position=focus+Vector3(.67*sin(bar_angle),.74,.67*cos(bar_angle))
  cam.look_at(focus)
  cam.h_offset=0.
  cam.v_offset=0.
  return
 var span=3.43
 var target=Vector3(0,.79,0)
 if closeup:
  span=[2.14,1.49,.89,.86,1.65][category]
  target=[Vector3(0,.49,0),Vector3(0,.35,.54),rider.legs[1][1].position,rider.body.get_node("Head").global_position,rider.body.global_position+Vector3(0,.21,-.19)][category]
 var expanded=state=="inspect"
 if expanded and not tall: span*=.595 if not closeup else .59
 var distance=5.8 if not closeup or category==0 else 3.43
 cam.fov=rad_to_deg(2*atan(span/(2.*distance)))
 cam.position=target+Vector3(distance*sin(angle),.01 if closeup and category==0 else .19,distance*cos(angle))
 cam.look_at(target)
 cam.h_offset=0. if expanded else -span*.354
 cam.v_offset=0. if expanded else -span*.136
func inspect_model(bars=false):
 clear("inspect")
 bar_view=bars
 if category==0:
  button("@full_view" if bars else "@handlebar",1014,22,244,58,inspect_model.bind(not bars))
 button("‹   "+t("@shop" if shopping else "@workshop"),22,22,222,58,display)
 for i in 2:
  var x=24+i*1164
  button("",x,326,68,68,turn.bind(i*2-1))
  icon("left" if i==0 else "right",x+17,343,34)
 store_camera()

func catalog_header(selected):
 title(t("@shop" if shopping else "@workshop").to_upper(),30,18,35)
 badge(318,18)
 var step=77
 var icons=["bike","wheel","shoe","helmet","kit","glasses"]
 for i in icons.size():
  var x=29+i*step
  var tab=button("",x,85,step-8,57,catalog.bind(i),selected==i)
  tab.tooltip_text=t(R.CATEGORY[i] if i<R.CATEGORY.size() else "@glasses")
  icon(icons[i],x+(step-40)*.5,97,32,"on_green" if selected==i else ACCENT)

func display():
 clear("workshop")
 var e=p.equip.duplicate()
 e[category]=index
 preview(e)
 panel(510)
 catalog_header(category)
 label(t(R.CATEGORY[category]).to_upper(),32,154,300,42,18,ACCENT)
 label("%02d / %02d"%[available.find(index)+1,available.size()],364,154,113,42,17,MUTED).horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
 catalog_scroll=place(ScrollContainer.new(),28,206,454,396)
 catalog_scroll.mouse_filter=Control.MOUSE_FILTER_STOP
 catalog_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 var bar=catalog_scroll.get_v_scroll_bar()
 bar.custom_minimum_size.x=23
 for mode in ["grabber","grabber_highlight","grabber_pressed","scroll"]:
  var style=StyleBoxFlat.new()
  style.bg_color=Color(surface_color("line") if mode=="scroll" else ACCENT)
  style.set_corner_radius_all(8)
  bar.add_theme_stylebox_override(mode,style)
 var rows=Control.new()
 rows.custom_minimum_size=Vector2(423,available.size()*65-8)
 catalog_scroll.add_child(rows)
 for pos in available.size():
  var i=available[pos]
  var selected=i==index
  var row=button("",0,pos*65,423,57,select_item.bind(i),selected)
  row.reparent(rows,false)
  label(item_name(i),14,0,263,57,18,"on_green" if selected else INK).reparent(row,false)
  var price_label=label(price_tag(i),277,0,132,57,17,"on_green" if selected else ("ffce57" if not profile.owned(category,i) else MUTED))
  price_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
  price_label.reparent(row,false)
 catalog_scroll.set_deferred("scroll_vertical",maxi(0,available.find(index)-2)*65)
 button("‹   Menu",28,628,190,61,home)
 button("@workshop" if shopping else "@shop",230,628,252,61,toggle_store)
 preview_controls()
 button("3D",1014,14,67,49,inspect_model)
 rect(510,466,770,254,"panel")
 label("@comparison",538,475,711,31,16,MUTED)
 var a=R.stats(p.equip)
 var b=R.stats(e)
 for i in 7:
  var x=539+375*(i%2)
  var y=512+27*int(i/2)
  label(["@weight_kg","Aero","@efficiency","@acceleration","@agility","@climb","@descent"][i],x,y,180,25,17)
  var better=b[i]<a[i] if i==0 else b[i]>a[i]
  var col=MUTED if is_equal_approx(float(a[i]),float(b[i])) else (ACCENT if better else "ff916b")
  label("%.1f   ›   %.1f"%[a[i],b[i]],x+182,y,155,25,17,col)
 var price=R.PRICES[category][index]
 if profile.error: label("@save_error",535,637,690,49,21,"ff8963")
 elif profile.owned(category,index):
  if p.equip[category]!=index: button("@equip",535,631,347,60,purchase,true)
  else: label("@equipped",539,631,340,60,22,ACCENT)
  button("@customize",900,631,348,60,open_paint,true)
 elif category==0 and (p.total<R.BIKE_KM[index]*1000 or price>p.coins):
  label(tr2("Totale","Total")+"   %d / %d m     •     %d / %d FB"%[p.total,R.BIKE_KM[index]*1000,p.coins,price],539,624,700,34,20)
  label(bike_status(index),539,659,700,40,23,"ffce57")
 elif price<0: label(t("@unlock_at")+"   %d km"%-price,535,630,686,60,21,ACCENT)
 elif price>p.coins:
  label(t("@shortfall")+"   %d FB"%(price-p.coins),535,631,380,60,21,"ffce57")
  label(t("@price")+"   %d FB"%price,941,631,311,60,21)
 else: button(t("@buy_equip")+"    /    %d FB"%price,535,631,713,60,purchase,true)
func rotate_buttons():
 icon("rotate",874,640,31)
 button("‹",749,628,80,56,turn.bind(-1))
 button("›",952,628,80,56,turn.bind(1))
func turn(d):
 if state=="inspect" and bar_view: bar_angle+=d*.44
 else: angle+=d*.44
func set_sex(female):
 if not profile.locked:
  var previous=p.duplicate(true)
  p.female=female
  profile.commit_change(previous)
 look(true)
func look(zoom=true):
 portrait=zoom
 if state!="look" and not (state=="glasses" and not glasses_catalog):
  angle=PI if zoom else 2.56
 clear("look")
 preview(p.equip)
 rect(0,0,514,720)
 dash("@rider",43,10,224,64,39,display_face)
 button("@full_view" if portrait else "@portrait",274,18,193,49,look.bind(not zoom))
 dash("@sex",47,83,100,49,21,text_face)
 button("@male",148,83,154,49,set_sex.bind(false),not p.female)
 button("@female",311,83,156,49,set_sex.bind(true),p.female)
 if profile.error: label("@save_error",535,24,690,49,21,"ff8963")
 for i in 7:
  var name=t(["@skin","@face","@hair_colour","@length","@hairstyle","@height","@build"][i])
  var value=str(p.look[i]+1) if i<6 else t(["@lean","@athletic","@strong"][p.look[i]])
  button(name+"     /     "+value,47,145+56*i,420,48,modify.bind(i))
 if p.equip[3]==R.CRONO_HELMET:
  helmet_notice(542)
 else:
  button(t("@glasses")+"     /     "+t(R.GLASSES[p.glasses]),47,546,420,54,open_glasses)
 back()
 button("@workshop",230,628,237,57,workshop)
 rotate_buttons()
var glasses_preview=0
var tint_preview=0
const TINTS=["@ocean","@amber","@ruby","@smoke","@jade","@factory_tint"]
func helmet_notice(y):
 var note=label("",47,y,420,68,20,"ffce57")
 note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 note.text=t("@change_helmet")
var glasses_catalog=false
func open_glasses(from_catalog=false):
 if not from_catalog and p.equip[3]==R.CRONO_HELMET: return
 glasses_catalog=from_catalog
 if not from_catalog: shopping=false
 if from_catalog or state!="look": angle=2.86
 tint_preview=p.look[7]
 var initial=p.glasses
 if shopping and p.equip[3]!=R.CRONO_HELMET:
  for i in R.GLASSES.size():
   if not profile.owns_glasses(i):
    initial=i
    break
 glasses_preview=p.glasses
 show_glasses(initial)
func show_glasses(model):
 var blocked=p.equip[3]==R.CRONO_HELMET
 if blocked and not glasses_catalog: return
 if glasses_catalog and not shopping and not profile.owns_glasses(model): return
 if model!=glasses_preview: tint_preview=p.look[7] if model==p.glasses else TINTS.size()-1
 glasses_preview=model
 clear("glasses")
 preview(p.equip)
 panel(514)
 if glasses_catalog:
  catalog_header(R.CATEGORY.size())
  label(t("@glasses").to_upper(),32,148,300,36,18,ACCENT)
 else:
  dash("@glasses",42,20,255,65,41,display_face)
  badge(311,29)
 var row=0
 for i in R.GLASSES.size():
  if glasses_catalog and not shopping and not profile.owns_glasses(i): continue
  var status=t("@equipped") if p.glasses==i and not blocked else (t("@owned") if profile.owns_glasses(i) else "%d FB"%R.GLASSES_PRICES[i])
  var y=186+row*58 if glasses_catalog else 103+row*65
  row+=1
  var selected=i==model and not blocked
  button("",42,y,430,53,show_glasses.bind(i),selected).disabled=blocked
  dash(R.GLASSES[i],60,y,185,56,23,number_face,"on_green" if selected else INK)
  dash(status,244,y,209,56,19,text_face,"on_green" if selected else MUTED,HORIZONTAL_ALIGNMENT_RIGHT)
 if glasses_catalog:
  button("‹   Menu",28,628,190,61,home)
  button("@workshop" if shopping else "@shop",230,628,252,61,toggle_store)
 else:
  button("‹   "+t("@rider"),42,628,207,57,look.bind(true))
  button("@workshop",264,628,208,57,workshop)
 rotate_buttons()
 if blocked:
  helmet_notice(472)
  button("@helmets",42,553,430,56,open_owned_helmets,true)
  return
 button(t("@colour")+"    /    "+t(TINTS[tint_preview]),42,482 if glasses_catalog else 442,430,56,cycle_tint)
 var cost=0 if profile.owns_glasses(model) else R.GLASSES_PRICES[model]
 if profile.error: label("@save_error",535,24,690,49,21,"ff8963")
 if cost>p.coins:
  label(t("@shortfall")+"   %d FB"%(cost-p.coins),42,553,430,56,22,"ffce57")
 elif cost>0:
  button(t("@buy_equip")+"    /    %d FB"%cost,42,553,430,56,apply_glasses,true)
 elif p.glasses!=model or p.look[7]!=tint_preview:
  button("@apply",42,553,430,56,apply_glasses,true)
 else: label("@equipped",42,553,430,56,22,ACCENT)
func open_owned_helmets():
 shopping=false
 catalog(3)
func cycle_tint():
 tint_preview=(tint_preview+1)%TINTS.size()
 show_glasses(glasses_preview)
func apply_glasses():
 profile.choose_glasses(glasses_preview,tint_preview)
 show_glasses(glasses_preview)
func modify(i):
 if i<0 or i>=7: return
 p.look[i]=(p.look[i]+1)%profile.LOOK_LIMITS[i]
 profile.save()
 look(i<5)
func available_rewards():
 var count=0
 for id in R.MISSIONS:
  if profile.mission_complete(id) and id not in p.claimed: count+=1
 return count

func mission_title():
 var count=available_rewards()
 return t("@missions")+("  ·  %d"%count if count else "")

func collect_reward(id):
 profile.claim_mission(id)
 missions(mission_page)

const PAGE_SIZE=6
var mission_page=0
func missions(page=-1):
 var ids=R.MISSIONS.keys()
 var pages=ceili(float(ids.size())/PAGE_SIZE)
 if page<0:
  page=0
  for i in ids.size():
   if ids[i] not in p.claimed and profile.mission_complete(ids[i]):
    page=floori(float(i)/PAGE_SIZE)
    break
 mission_page=posmod(page,pages)
 clear("missions")
 rect(0,0,1280,720,"panel")
 title(t("@missions").to_upper(),48,19,40)
 label(t("@available")+"   %d"%available_rewards(),505,22,430,54,22,MUTED)
 badge(1036,24)
 var y=92
 for id in ids.slice(mission_page*PAGE_SIZE,(mission_page+1)*PAGE_SIZE):
  var m=R.MISSIONS[id]
  var progress=profile.mission_progress(id)
  var done=progress==m.target
  var paid=id in p.claimed
  var ready=done and not paid
  rect(48,y,1184,80,"card")
  label(id,70,y+5,415,34,22)
  label(t(m.description)%m.target,70,y+39,440,32,18,MUTED)
  label("%d / %d"%[progress,m.target],532,y+7,230,38,21)
  rect(532,y+51,223,6,"line")
  rect(532,y+51,223.*progress/m.target,6,ACCENT)
  label("+%d FB"%m.reward,810,y+14,148,50,23,ACCENT if ready else MUTED)
  if ready:
   button("@claim",986,y+13,221,54,collect_reward.bind(id),true).disabled=profile.locked
  else:
   label("@claimed" if paid else "@in_progress",1010,y+14,200,50,21,ACCENT if paid else MUTED)
  y+=87
 back()
 button("‹",747,628,82,57,missions.bind(posmod(mission_page-1,pages)))
 var tier=label("%s   %d/%d"%[t(["@tier0","@tier1","@tier2","@tier3","@tier4","@tier5","@tier6","@tier7","@tier8","@tier9"][mission_page]),mission_page+1,pages],829,628,310,57,23,ACCENT)
 tier.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 button("›",1139,628,82,57,missions.bind(mission_page+1))
 if profile.error or profile.locked: label("@save_error",490,625,250,60,15,"ff8963")

func stats():
 clear("stats")
 rect(0,0,544,720)
 label("@statistics",45,46,450,75,42)
 for i in 7:
  label(["@distance","Record","@rides","@time","Bonus","@top_speed","@balance"][i],49,153+i*60,260,50,23,MUTED)
  label(["%d m"%p.total,"%d m"%p.best,str(p.runs),"%d min"%(p.time/60),str(p.powers),"%.1f km/h"%p.peak,"%d FB"%p.coins][i],299,153+i*60,240,50,24)
 button(mission_title(),232,628,263,57,missions,available_rewards()>0)
 back()
func goals():
 clear("goals")
 rect(0,0,536,720)
 label("@goals",44,38,440,66,42)
 label(tr2("+100 FB per ogni distanza totale","+100 FB per distance milestone"),49,100,460,38,21,ACCENT)
 label("%d m"%p.total,49,134)
 for i in 9:
  var km=R.MILE[i]
  var id=str(km)+" km"
  label(("✓   " if id in p.awards else "")+id+("    "+R.NAMES[4][R.PRICES[4].find(-km)] if i<3 else ""),48,177+i*46,460,40,24,ACCENT if id in p.awards else MUTED)
 button(mission_title(),232,628,263,57,missions,available_rewards()>0)
 back()
func settings():
 clear("settings")
 rect(0,0,520,720)
 for i in 6:
  var v=p.settings[i]
  var s=["@language","@quality","Volume","@music","@effects","@camera_shake"][i]
  var value=[["IT","EN"][p.settings[0]],t(["@low","@medium","@high"][p.settings[1]]),str(v),str(v),str(v),["Off","On"][p.settings[5]]][i]
  var y=9+i*60
  button("−",32,y,62,53,change.bind(i,-1))
  label(s,110,y,212,60,19)
  label(value,312,y,102,60,19,ACCENT).horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
  button("+",428,y,62,53,change.bind(i,1))
  if i in [2,3,4]:
   rect(110,y+51,304,4,"line")
   rect(110,y+51,30.4*v,4,ACCENT)
 var view=tr2("Dinamica","Dynamic") if p.close_camera else tr2("Classica","Classic")
 button(tr2("Visuale","Camera")+"    /    "+view,32,373,458,49,toggle_camera)
 var theme_name=tr2("Scuro","Dark") if p.dark else tr2("Chiaro","Light")
 button(tr2("Tema","Theme")+"    /    "+theme_name,32,429,458,49,toggle_theme,true)
 button("Tutorial",45,485,421,57,teach)
 button("@reset_progress",45,554,421,57,confirm_reset)
 back()
func toggle_theme():
 var previous=p.duplicate(true)
 p.dark=not p.dark
 profile.commit_change(previous)
 settings()

func toggle_camera():
 p.close_camera=not p.close_camera
 profile.save()
 settings()
func change(i,direction=1):
 var limit=[2,3,11,11,11,2][i]
 var next=p.settings[i]+direction
 p.settings[i]=posmod(next,limit) if limit==2 else clampi(next,0,limit-1)
 quality()
 profile.save()
 settings()
func teach():
 p.first=true
 start()
func confirm_reset():
 clear("reset")
 rect(0,0,520,720)
 button("@confirm_reset",48,289,410,80,reset)
 back()
func reset():
 profile=Profile.new()
 p=profile.p
 sound.settings=p.settings
 profile.save()
 quality()
 home()

func preview_controls():
 rect(510,0,770,78,"panel")
 title(("FB-BIKE " if category==0 else "")+item_name(index),538,15,27,445)
 if category==4:
  label(R.CUT_NAMES[R.KITS[index][0]],906,16,108,42,15,ACCENT)
 button("@full_view" if closeup else "@zoom",1095,14,161,49,toggle_detail)
 for i in 2:
  var x=531+i*665
  button("",x,228,60,67,turn.bind(i*2-1))
  icon("left" if i==0 else "right",x+15,246,30)
var draft=[]
var paint_tab=0
var picker: ColorPicker
var opacity: HSlider
var coverage: Label
var price_line
var pay_button
var swatch
var hex_value
var tiles=[]
var draw_bit="1"
var last_tile=-1
func open_paint():
 if not profile.owned(category,index): return
 draft=profile.design_for(category,index)
 paint_tab=0
 closeup=true
 if category==0: angle=PI/2
 edit_finish()
func edit_layer(tab):
 paint_tab=tab
 if tab==2: draft[2]=4
 edit_finish()
func change_motif(id):
 draft[2]=id
 paint_tab=2 if id==4 else int(id!=0)
 edit_finish()
func color_preset(rgb):
 draft[paint_tab]=rgb+"ff"
 edit_finish()
func restore_paint():
 draft=R.original(category,index)
 paint_tab=0
 edit_finish()
func clear_grid():
 draft[3]=R.EMPTY_GRID
 refresh_finish()
func edit_finish():
 clear("paint")
 panel(510)
 title(t("@workshop").to_upper(),30,18,35)
 badge(318,18)
 tiles=[]
 last_tile=-1
 for i in 3:
  var tab=button(["@colour","@ink","@draw"][i],27+154*i,87,146,52,edit_layer.bind(i),paint_tab==i)
  tab.add_theme_font_size_override("font_size",18)
 if paint_tab!=2:
  var value=Color(draft[paint_tab])
  picker=ColorPicker.new()
  picker.add_theme_constant_override("sv_height",200)
  picker.color_mode=ColorPicker.MODE_HSV
  picker.picker_shape=ColorPicker.SHAPE_HSV_RECTANGLE
  picker.sampler_visible=false
  picker.color_modes_visible=false
  picker.sliders_visible=false
  picker.hex_visible=false
  picker.presets_visible=false
  picker.color=value
  place(picker,29,153,454,222)
  picker.mouse_filter=Control.MOUSE_FILTER_STOP
  picker.color_changed.connect(update_paint)
  label("@opacity",30,382,114,44,18,MUTED)
  opacity=HSlider.new()
  opacity.max_value=255
  opacity.value=value.a8
  place(opacity,149,382,262,44)
  opacity.mouse_filter=Control.MOUSE_FILTER_STOP
  coverage=label(str(value.a8),427,382,59,44,20)
  opacity.value_changed.connect(change_opacity)
  for j in 8:
   var rgb=["e93932","ff791e","ffcf20",ACCENT,"1bd9bd","326cff","f4f5f8","121622"][j]
   button("",29+j*58,440,48,46,color_preset.bind(rgb))
   rect(34+j*58,445,38,36,rgb)
  swatch=rect(30,504,85,49)
  hex_value=label("",131,505,338,46,22)
  if paint_tab==1 and draft[2]==0: label("@pick_motif",32,555,462,44,17,ACCENT)
 else:
  var grid=Control.new()
  place(grid,73,157,360,360)
  grid.mouse_filter=Control.MOUSE_FILTER_STOP
  grid.gui_input.connect(paint_grid)
  for j in 64:
   tiles.append(rect(74+(j%8)*45,158+int(j/8)*45,43,43))
  button("@erase_grid",73,536,360,51,clear_grid)
 button("@cancel",28,628,212,59,display)
 button("@factory",252,628,230,59,restore_paint)
 preview_controls()
 rect(510,466,770,254,"panel")
 label(t("@colour")+"   %d FB      /      "%R.PAINT_COST+t("@graphics")+"   %d FB"%R.DESIGN_COST,536,477,713,35,18,MUTED)
 for j in R.MOTIFS.size():
  var b=button(R.MOTIFS[j],536+144*j,520,136,51,change_motif.bind(j),draft[2]==j)
  b.add_theme_font_size_override("font_size",17)
 price_line=label("",536,579,718,43,20)
 pay_button=button("",536,630,714,62,confirm_finish,true)
 pay_button.add_theme_stylebox_override("disabled",pay_button.get_theme_stylebox("normal"))
 pay_button.add_theme_color_override("font_disabled_color",Color(text_color(INK)))
 refresh_finish()
func paint_grid(event):
 if event is InputEventMouseButton and event.button_index!=MOUSE_BUTTON_LEFT: return
 if not (event is InputEventMouseButton or event is InputEventMouseMotion): return
 var pt=event.position
 if not Rect2(0,0,360,360).has_point(pt): return
 var tile=int(pt.y/45)*8+int(pt.x/45)
 if event is InputEventMouseButton:
  if not event.pressed:
   last_tile=-1
   return
  draw_bit="0" if draft[3][tile]=="1" else "1"
 elif last_tile==-1 or not (event.button_mask & MOUSE_BUTTON_MASK_LEFT): return
 if tile==last_tile: return
 last_tile=tile
 draft[3][tile]=draw_bit
 refresh_finish()
func change_opacity(value):
 var colour=picker.color
 colour.a8=int(value)
 picker.color=colour
 coverage.text=str(int(value))
 update_paint(colour)
func update_paint(colour):
 draft[paint_tab]=colour.to_html(true)
 refresh_finish()
func refresh_finish():
 rider.apply_finish(category,draft)
 if paint_tab==2:
  for j in 64: tiles[j].color=Color(draft[1]) if draft[3][j]=="1" else Color("273444")
 else:
  swatch.color=Color(draft[paint_tab])
  hex_value.text="#"+draft[paint_tab].to_upper()
 var cost=profile.paint_quote(category,index,draft)
 var blank=draft[2]==4 and draft[3]==R.EMPTY_GRID
 var remaining=p.coins-cost
 price_line.text=t("@after")+"   %d FB"%remaining if remaining>=0 else t("@shortfall")+"   %d FB"%-remaining
 pay_button.text=t("@apply")+"    /    %d FB"%cost
 if cost==0: pay_button.text=t("@no_changes")
 if blank: pay_button.text=t("@draw_first")
 if profile.error: price_line.text=t("@save_error")
 pay_button.disabled=cost<=0 or blank or remaining<0 or profile.locked
 pay_button.modulate=Color("9298a8") if pay_button.disabled else Color.WHITE
func confirm_finish():
 if profile.paint(category,index,draft): display()
 else: refresh_finish()

var tall=false
var screen_h=720
func resize_screen():
 var window=get_window()
 if window.size.x<=0 or window.size.y<=0: return
 var was_tall=tall
 tall=window.size.y>window.size.x
 var previous_height=screen_h
 screen_h=maxi(1100,roundi(720.*window.size.y/window.size.x)) if tall else 720
 var target=Vector2i(720,screen_h)
 # Fill the desktop viewport while retaining the 1280 × 720 safe area.
 var aspect=float(window.size.x)/window.size.y
 if not tall:
  target=Vector2i(maxi(1280,roundi(720*aspect)),maxi(720,roundi(1280/aspect)))
 var stretch=Window.CONTENT_SCALE_ASPECT_KEEP if tall else Window.CONTENT_SCALE_ASPECT_IGNORE
 if window.content_scale_aspect!=stretch: window.content_scale_aspect=stretch
 ui.offset=Vector2.ZERO if tall else (Vector2(target)-Vector2(1280,720))*.5
 if tall and OS.has_feature("android"):
  var safe=DisplayServer.get_display_safe_area().intersection(Rect2i(window.position,window.size))
  if safe.has_area():
   var ratio=720./window.size.x
   ui.offset.y=ceilf((safe.position.y-window.position.y)*ratio)
   screen_h=floori(safe.size.y*ratio)-1
 if window.content_scale_size==target and screen_h==previous_height:
  quality()
  return
 window.content_scale_size=target
 quality()
 if not rider: return
 if not tall and not was_tall:
  layout_controls.call_deferred()
  return
 if state=="home": home()
 elif state=="ride":
  clear("ride")
  build_hud()
 else: layout_controls.call_deferred()

func panel_height():
 if state=="workshop": return minf(920.,maxf(540.,screen_h-600.))
 if state=="paint": return minf(920.,screen_h*.55)
 return minf(950.,screen_h*.64)

func layout_controls():
 cam.keep_aspect=Camera3D.KEEP_WIDTH if tall else Camera3D.KEEP_HEIGHT
 if state=="board":
  for n in ui.get_children():
   if not n.has_meta("origin"): n.set_meta("origin",n.position)
   var at=n.get_meta("origin")
   n.position=at+Vector2(0 if tall else 280,(screen_h-720)*.5 if tall else 0)
  return
 if state in ["home","ride"]:
  if not tall:
   for n in ui.get_children():
    if not n.has_meta("anchor_pos"): n.set_meta("anchor_pos",n.position)
    var pos=n.get_meta("anchor_pos")
    n.position=pos
    if state=="home" and n.size.y<720:
     if n is ColorRect and pos.x==0:
      n.position.x=-ui.offset.x
      n.size.x=1280+2*ui.offset.x
     if pos.y<86: n.position.y-=ui.offset.y
     elif pos.y>=596: n.position.y+=ui.offset.y
    elif state=="ride":
     if pos.y<180:
      n.position.y-=ui.offset.y
      if pos.x<400: n.position.x-=ui.offset.x
      elif pos.x>880: n.position.x+=ui.offset.x
     elif pos.y>550: n.position.y+=ui.offset.y
  return
 if state in ["fall","loading"]: return
 for n in ui.get_children():
  if not n.has_meta("desktop"):
   n.set_meta("desktop",n.position)
   if state=="missions" or n is ScrollContainer: n.set_meta("desktop_size",n.size)
  if n.has_meta("desktop_size"): n.size=n.get_meta("desktop_size")
  var pos=n.get_meta("desktop")
  var factor=1.
  var offset=Vector2.ZERO
  if tall:
   var height=panel_height()
   var top=screen_h-height
   if state=="pause":
    factor=1.45
    offset=Vector2(360,screen_h*.5)-Vector2(640,360)*factor
   elif state=="inspect":
    offset.x=-560 if pos.x>640 else 0
    if pos.y>300: offset.y=screen_h*.5-360
   elif state=="missions":
    factor=minf(1.,screen_h/1290.)
    offset.x=360-360*factor
    if n is ColorRect and pos==Vector2.ZERO:
     n.size=Vector2(1280,screen_h/factor)
     offset.x=0.
    elif pos.y<92:
     if pos.x>980: offset.x-=510*factor
     elif pos.x>480: offset+=Vector2(-455,63)*factor
    elif pos.y>=620:
     offset.y=495*factor
     if pos.x>=747: offset+=Vector2(-625,76)*factor
     elif pos.x>480: offset.x-=200*factor
    else:
     var row=floori((pos.y-92)/87.)
     offset.y=(60+row*72)*factor
     if pos.x<50:
      n.size=Vector2(640,150)
     elif pos.x>=980: offset+=Vector2(-545,68)*factor
     elif pos.x>=800: offset+=Vector2(-520,68)*factor
     elif pos.x>=530: offset+=Vector2(-462,72)*factor
   elif state=="over":
    factor=minf(1.35,screen_h/1100.)
    offset=Vector2(360-245*factor,0)
    if pos.x>=500:
     offset+=Vector2(-500,720 if pos.y<600 else 400)*factor
   elif pos.x>=510 and not (pos.x==510 and n.size.x==1):
    factor=720./770.
    offset.x=-510*factor
    if state in ["workshop","paint"]:
     if pos.y>=466: offset.y=top-720*factor
     elif pos.y>100: offset.y=(top-254*factor)*.5-251*factor
    elif pos.y>500: offset.y=top-710*factor
   else:
    factor=height/720.
    if state=="workshop":
     # Reduce visible rows on short screens, keeping the tabs and buttons legible.
     factor=maxf(1.12,factor)
     var trim=720.-height/factor
     if n is ScrollContainer: n.size.y-=trim
     elif pos.y>=620: pos.y-=trim
    offset=Vector2(360-263*factor,top)
  n.scale=Vector2.ONE*factor
  n.position=pos*factor+offset

func bike_target(x,y,w):
 var i=1
 while i<R.BIKE_KM.size() and profile.owned(0,i): i+=1
 var complete=i==R.BIKE_KM.size()
 button("",x,y,w,82,workshop if complete else shop)
 var heading=tr2("Collezione completa","Collection complete") if complete else tr2("Prossima bici","Next bike")+"   /   "+R.NAMES[0][i]
 dash(heading,x+19,y+5,w-70,36,26 if tall else 22,display_face)
 dash(tr2("Apri officina","Open garage") if complete else bike_status(i),x+19,y+39,w-56,34,23 if tall else 19,number_face,ACCENT)
 dash("›",x+w-39,y,36,78,38,display_face)

func bike_status(i):
 var meters=maxi(0,ceili(R.BIKE_KM[i]*1000-p.total))
 var coins=maxi(0,R.PRICES[0][i]-p.coins)
 var missing=[]
 if meters: missing.append("%d m"%meters)
 if coins: missing.append("%d FB"%coins)
 if missing.is_empty(): return tr2("Acquista","Buy")+"   ·   %d FB"%R.PRICES[0][i]
 return tr2("Mancano ","Still needed  ")+"  +  ".join(missing)

func mobile_home():
 button(tr2("Carriera","Career")+"   Lv. %d"%profile.level(),24,119,330,76,career)
 rect(30,197,318,6,"line")
 rect(30,197,318*xp_fraction(),6,ACCENT)
 reward_shortcut(368,119,328,76)
 rect(0,0,720,104)
 brand(22,21,62)
 dash("FB-BIKE",94,16,187,70,43,display_face)
 badge(286,28)
 button("IT / EN",470,16,128,72,language)
 button("",614,16,82,72,settings)
 icon("tune",636,33,38,"ffffff")
 var y=screen_h-420
 dash(R.NAMES[0][p.equip[0]].to_upper(),24,210,672,76,48,display_face,"ffffff",HORIZONTAL_ALIGNMENT_CENTER)
 bike_target(24,y-94,672)
 rect(0,y,720,420,"panel")
 dash("%d km/h   ·   Record  %d m"%[p.peak,p.best],24,y+8,363,68,25,number_face)
 button(tr2("Traguardi","Milestones")+"  ·  %.2f km  ›"%(p.total/1000.),396,y+10,300,65,goals)
 for i in 5:
  var x=10+i*140
  button("",x,y+88,134,137,[workshop,shop,look,daily,tour][i])
  icon(["bike","cart","user","chart","cup"][i],x+43,y+105,48)
  dash(["@workshop","@shop","@rider",daily_name(),tour_name()][i],x,y+160,134,55,22,display_face,"ffffff",HORIZONTAL_ALIGNMENT_CENTER)
 mode_buttons(22,y+246,676,135)
 if profile.error: label("@save_error",35,210)
 if profile.demo: label("DEV DEMO",35,210)

func mobile_hud():
 rect(0,0,720,138)
 hud=[label("",22,10,170,70,37),label("",198,14,185,62,23),rect(22,96,320,14,ACCENT),label("",365,13,242,55,24),label("",365,69,240,40,22,ACCENT),label("",16,200,688,66,33,INK)]
 if race.route>=0: hud[0].add_theme_font_size_override("font_size",32)
 hud[5].horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 mission_banner=rect(8,139,356,54)
 mission_text=label("",15,139,345,54,18,ACCENT)
 event_banner=rect(366,139,346,54)
 event_text=label("",373,139,333,54,18,"ffce57")
 button("",607,18,96,96,pause)
 icon("pause",630,41,50,"ffffff")
 if race.tutorial:
  rect(0,screen_h-255,720,255)
  var hint=label("",30,screen_h-247,660,116,29)
  hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
  hint.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
  hud.append(hint)
  button("@skip_guide",178,screen_h-120,364,84,skip)
 update_hud()

func tr2(it,en):
 return it if p.settings[0]==0 else en

func board(heading,leave=Callable()):
 clear("board")
 rect(-320,-1000,1360,3000,"panel")
 rect(22,25,6,43,ACCENT)
 dash(heading,45,11,490,68,34,display_face)
 button("‹  Menu" if leave.is_null() else tr2("‹  Indietro","‹  Back"),548,15,150,56,home if leave.is_null() else leave)

func trials(page=0):
 board(tr2("A TEMPO","TIME TRIAL"))
 label(tr2("Borracce e gel aumentano la velocità fino al traguardo.","Bottles and gels build speed until the finish."),25,82,680,38,21,MUTED)
 label(tr2("Evita gli urti e batti il limite per sbloccare la prossima.","Avoid crashes and beat the target to unlock the next course."),25,119,680,38,20,ACCENT)
 for i in range(page*5,page*5+5):
  var row=Race.ROUTES[i]
  var y=172+86*(i%5)
  rect(22,y,676,78,"card")
  label("%02d   %s"%[i+1,row[0]],38,y+3,315,38,23)
  label("%d m     < %d s"%[row[1],row[2]],38,y+39,305,34,18,MUTED)
  var best=p.records.get(str(i),0.)
  label("%.2f s"%best if best else "—",338,y,150,78,22,ACCENT)
  if profile.unlocked(i): button(tr2("Parti","Start"),510,y+9,174,60,start.bind(i),true)
  else: label(tr2("Bloccato","Locked"),542,y,146,78,20,MUTED)
 button("01 – 05",23,623,327,68,trials.bind(0),page==0)
 button("06 – 10",367,623,327,68,trials.bind(1),page==1)

func trial_over():
 var i=race.route
 var before=profile.xp()
 var improved=profile.trial_result(race)
 var valid=race.end=="finish"
 board(Race.ROUTES[i][0])
 var result=tr2("Prova annullata","Run void")
 if valid: result=tr2("Nuovo record","New record") if improved else tr2("Arrivo","Finish")
 label(result,46,114,630,65,36,ACCENT if valid else "ff926b")
 dash("%.2f s"%race.time,42,183,632,120,84,display_face)
 label("%d / %d m     •     %s < %d s"%[race.meters,race.length_m,tr2("Limite","Target"),Race.ROUTES[i][2]],46,312,630,60,26)
 var best=p.records.get(str(i),0.)
 label("Record    %.2f s"%best if best else "—",46,379,620,53,24,MUTED)
 if profile.error: label("@save_error",46,435)
 elif valid: label("+%d XP   •   +%d FB"%[profile.xp()-before,race.coins],46,431,600,42,21,ACCENT)
 if profile.unlocked(i+1): button(tr2("Continua","Continue")+"   ›   "+Race.ROUTES[i+1][0],35,478,650,80,start.bind(i+1),true)
 button("@retry",35,582,313,84,start.bind(i))
 button(tr2("Percorsi","Courses"),372,582,313,84,trials.bind(i/5))

func create_ghost():
 ghost=Rider.new()
 world.add_child(ghost)
 ghost.setup(p.equip,p.look,false,p.designs,false)
 ghost.batch_bike()
 var ice=StandardMaterial3D.new()
 ice.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 ice.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 ice.albedo_color=Color(.19,.89,1.,.29)
 for part in ghost.find_children("*","GeometryInstance3D",true,false):
  part.material_override=ice
  part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func ghost_position():
 var key=str(race.route)
 return Race.replay(p.ghosts[key],p.records[key],race.time)

func draw_ghost(dt):
 var sample=ghost_position()
 var lead=sample.x-race.meters
 ghost.visible=lead> -2. and lead<95. and race.time<=p.records[str(race.route)]
 if not ghost.visible: return
 ghost.position=world.point(sample.x,race.meters,sample.y)+Vector3.UP*sample.z
 ghost.animate(dt,race.speed,0.,0.,false,false)

func career():
 profile.refresh_day(Profile.today())
 board(tr2("CARRIERA","CAREER"))
 rect(22,96,676,148,"card")
 dash("Lv. %d    %s"%[profile.level(),profile.rank_name()],44,104,550,58,32,display_face)
 label("%d XP"%profile.xp(),490,111,180,44,22,ACCENT).horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
 rect(44,172,624,9,"line")
 rect(44,172,624*(1. if profile.level()==100 else profile.xp()%400/400.),9,ACCENT)
 label(tr2("10 m = 1 XP     •     Bonus +5     •     Crono +75","10 m = 1 XP     •     Pickups +5     •     Finish +75"),44,190,624,42,20,MUTED)
 button(mission_title(),22,265,330,92,missions,available_rewards()>0)
 button("@goals",368,265,330,92,goals)
 button(daily_name(),22,373,330,90,daily)
 button(streak_name(),368,373,330,90,streak_page,p.streak_bank>0)
 button(tour_name(),22,479,330,90,tour)
 button(tr2("Bacheca","Trophies"),368,479,330,90,trophies)
 button("@statistics",22,585,330,90,stats)
 button("@shop",368,585,330,90,shop)

func daily_name():
 var done=0
 for i in 3: done+=int(profile.daily_done(i))
 return tr2("Oggi","Today")+"    %d / 3"%done

func daily():
 profile.refresh_day(Profile.today())
 board(daily_name(),career)
 label(tr2("Riscuoti tutti e tre i premi per +150 XP","Claim all three rewards for +150 XP"),25,87,670,52,24,ACCENT)
 for i in 3:
  var y=156+i*116
  var spec=Profile.DAILY[profile.task(i)]
  var value=p[Profile.DAILY_KEYS[i]]
  rect(22,y,676,105,"card")
  label(spec[p.settings[0]],38,y+4,450,42,21)
  label("%d / %d    •    +%d FB"%[value,spec[2],Profile.PRIZES[i]],38,y+45,420,38,19,MUTED)
  rect(38,y+89,400,5,"line")
  rect(38,y+89,400*value/spec[2],5,ACCENT)
  if int(p.daily_mask)&(1<<i): label("@claimed",478,y+26,205,51,21,ACCENT)
  elif profile.daily_done(i): button("@claim",470,y+18,208,69,claim_day.bind(i),true)
  else: label("@in_progress",478,y+26,205,51,20,MUTED)
 label(tr2("Nuove missioni a mezzanotte locale","New missions at local midnight"),26,520,660,55,21,MUTED)
 button(tr2("Avventura","Adventure"),24,605,672,83,start,true)

func claim_day(i):
 profile.take_daily(i,Profile.today())
 daily()

func streak_name():
 return tr2("Serie","Streak")+"    %d"%p.streak

func streak_page():
 profile.refresh_day(Profile.today())
 board(streak_name(),career)
 label(tr2("Completa una missione al giorno.","Complete one daily mission each day."),26,100,660,50,25)
 label(tr2("Giorno di riposo disponibile","Rest day available") if not p.rest_used else tr2("Riposo già usato","Rest day used"),26,151,650,40,20,ACCENT)
 var current=posmod(int(p.streak)-1,7) if p.streak else -1
 for i in 7:
  var x=24+i*97
  var c=ACCENT if i<=current else MUTED
  rect(x,224,88,143,"done" if i<=current else "card")
  label(str(i+1),x,235,88,50,28,c).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
  label("%d FB"%Profile.STREAK_REWARDS[i],x,295,88,45,17).horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 label(tr2("Record personale","Personal best")+"   %d"%p.best_streak,27,389,640,48,22,MUTED)
 label(tr2("7 giorni  •  Aurora","7 days  •  Aurora"),385,389,305,48,20,ACCENT)
 if p.streak_bank>0: button(t("@claim")+"   +%d FB"%p.streak_bank,25,470,669,80,collect_streak,true)
 button(daily_name(),25,589,669,85,daily)

func collect_streak():
 profile.claim_streak()
 streak_page()

func tour_name():
 return tr2("Giro","Tour")+"   %d / 7"%profile.stages_done()

func tour():
 profile.refresh_day(Profile.today())
 board(tour_name(),career)
 label(tr2("Recupera entro domenica. Ogni tappa vale 75 XP.","Catch up by Sunday. Each stage earns 75 XP."),25,82,670,45,21,MUTED)
 for i in 7:
  var y=136+i*65
  var spec=Profile.STAGES[i]
  var done=p.stages[i]>=spec[2]
  var closed=i>p.day-p.week
  rect(23,y,674,59,"done" if done else "card")
  label(spec[p.settings[0]],34,y,466,54,20,MUTED if closed else "ffffff")
  label("—" if closed else "%d / %d"%[p.stages[i],spec[2]],493,y,185,54,21,ACCENT if done else MUTED).horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
  rect(24,y+54,670.*p.stages[i]/spec[2],4,ACCENT)
 label(tr2("Giri vinti","Tours won")+"    %d    •    +400 XP"%p.tours,29,610,389,66,21,ACCENT)
 button(tr2("A tempo","Time trial"),435,607,258,74,trials,true)

func trophies(page=0):
 board(tr2("BACHECA","TROPHIES"),career)
 var count=0
 for i in Profile.TROPHIES.size(): count+=int(profile.jersey_ready(i))
 label(tr2("Maglie","Jerseys")+"   %d / 12"%count,27,83,300,51,24,ACCENT)
 button(tr2("Usa divisa normale","Use standard kit"),369,78,324,58,wear_jersey.bind(0,page))
 for i in range(page*6,page*6+6):
  var y=151+(i%6)*76
  var spec=Profile.TROPHIES[i]
  var requirement=spec[2]
  if i==2: requirement=tr2("30 salite","30 climbs")
  if i in [3,4]: requirement=("%d "%[3 if i==3 else 10])+tr2("limiti battuti","targets beaten")
  if i==6: requirement=tr2("Serie di 7 giorni","7-day streak")
  if i>=8: requirement=tr2("Giri vinti","Tours won")+"  ×"+spec[2]
  rect(23,y,674,68,"card")
  rect(43,y+13,36,45,spec[3])
  rect(33,y+13,56,19,spec[3])
  rect(43,y+36,36,7,spec[4])
  label(spec[p.settings[0]],104,y,158,68,23)
  label(requirement,264,y,211,68,19,MUTED)
  if p.jersey==i+1: label("@equipped",484,y,194,68,21,ACCENT)
  elif profile.jersey_ready(i): button("@equip",473,y+6,211,56,wear_jersey.bind(i+1,page),true)
  else: label(tr2("Bloccata","Locked"),504,y,169,68,20,MUTED)
 button(tr2("Specialità","Specialties"),22,625,216,68,trophies.bind(0),page==0)
 button(tr2("Serie e Giri","Streak and Tours"),251,625,216,68,trophies.bind(1),page==1)
 button(tr2("Livree","Liveries"),480,625,216,68,liveries)

func wear_jersey(id,page):
 profile.wear(id)
 trophies(page)

var challenge_strip
var challenge_text
func show_challenge():
 var r=race
 challenge_strip.visible=r.task_id>=0 or r.time<r.combo_until
 challenge_text.visible=challenge_strip.visible
 if not challenge_strip.visible: return
 if r.task_id<0:
  challenge_text.text="COMBO  ×%d     +%d XP"%[r.combo,20*r.combo]
  return
 var names=[tr2("Monete","Coins"),tr2("File senza scudo","Rows without shield"),tr2("Oltre 45 km/h","Above 45 km/h"),tr2("Discesa pulita","Clean descent"),tr2("Vola in corsia","Hold flying lane")]
 challenge_text.text="%s   %d/%d%s   •   %d s   ×%d"%[names[r.task_id],r.task_progress,Race.TASK_TARGETS[r.task_id]," s" if r.task_id>=2 else "",ceili(r.task_until-r.time),mini(5,r.combo+1)]

func xp_fraction():
 return 1. if profile.level()==100 else profile.xp()%400/400.

func reward_shortcut(x,y,w,h):
 var count=available_rewards()+int(p.streak_bank>0)
 for i in 3:
  if profile.daily_done(i) and not (int(p.daily_mask)&(1<<i)): count+=1
 if count>0:
  button(tr2("Ritira tutto","Claim all")+"  ·  %d"%count,x,y,w,h,collect_all,true)
 else: button(tr2("Bacheca","Trophies")+"   ›",x,y,w,h,trophies)

func collect_all():
 profile.claim_all()
 home()

func mode_buttons(x,y,w,h):
 var width=(w-14)*.5
 for i in 2:
  var left=x+i*(width+14)
  var c="on_green" if i==0 else INK
  button("",left,y,width,h,start if i==0 else trials,i==0)
  var title_text=tr2("AVVENTURA","ADVENTURE") if i==0 else tr2("A TEMPO","TIME TRIAL")
  var sub=(tr2("Corsa infinita","Endless ride") if tall else tr2("Invio per partire","Enter to start")) if i==0 else tr2("10 percorsi  •  Fantasma","10 courses  •  Ghost")
  dash(title_text,left,y+h*.09,width,h*.49,37 if tall else 30,display_face,c,HORIZONTAL_ALIGNMENT_CENTER)
  dash(sub,left,y+h*.54,width,h*.34,21 if tall else 17,text_face,c if i==0 else ACCENT,HORIZONTAL_ALIGNMENT_CENTER)

func liveries():
 board(tr2("LIVREE","LIVERIES"),trophies)
 label(tr2("Bici, casco e lenti","Bike, helmet and lenses"),26,80,337,58,22,ACCENT)
 button(tr2("Colori originali","Original colours"),369,78,324,58,set_livery.bind(0))
 for i in Profile.LIVERIES.size():
  var spec=Profile.LIVERIES[i]
  var y=151+i*76
  rect(23,y,674,68,"card")
  rect(38,y+12,49,44,spec[3])
  for stripe in 3:
   rect(49+stripe*11,y+17,6,34,spec[4]).rotation=.22
  label(spec[p.settings[0]],104,y,200,68,23)
  label("Lv. %d"%spec[2],312,y,140,68,21,MUTED)
  if p.livery==i+1: label("@equipped",484,y,194,68,21,ACCENT)
  elif profile.level()>=spec[2]: button("@equip",473,y+6,211,56,set_livery.bind(i+1),true)
  else: label(tr2("Bloccata","Locked"),504,y,169,68,20,MUTED)
 button(tr2("Torna alle maglie","Back to jerseys"),23,625,674,68,trophies)

func set_livery(id):
 if profile.choose_livery(id): home()
 else: liveries()
