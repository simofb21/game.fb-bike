extends Node3D
const Race=preload("race.gd")
const World=preload("world.gd")
const Rider=preload("rider.gd")
const Profile=preload("profile.gd")
const R=preload("res://data/rules.gd")
var profile=Profile.new()
var p
var sound=preload("sound.gd").new()
var world=World.new()
var rider
var cam=Camera3D.new()
var sun=DirectionalLight3D.new()
var ui=CanvasLayer.new()
var race=Race.new()
var state="home"
var hud=[]
var angle=1.19
var category=0
var index=0
var gesture=null
var tuck=0.
var news=[]
var fallen=0.
var clock=0.
const LIME="c0ff32"
const INK="101824"
const MUTED="b0c1cd"
const POWERS=["Borraccia|Water Bottle","Boccettino|Power Gel","Ammiraglia|Team Car","Discesa|Downhill Boost","Ali|Wings"]
func t(s):
 return s.get_slice("|",p.settings[0]) if "|" in s else s
func _ready():
 profile.read_save()
 p=profile.p
 add_child(sound)
 sound.setup(p.settings)
 add_child(world)
 world.setup()
 add_child(cam)
 add_child(sun)
 add_child(ui)
 var env=Environment.new()
 env.background_mode=Environment.BG_SKY
 env.sky=Sky.new()
 var sky=ProceduralSkyMaterial.new()
 sky.sky_top_color=Color("175996")
 sky.sky_curve=.36
 sky.sky_horizon_color=Color("b1d5e9")
 sky.ground_horizon_color=Color("fcebd1")
 sky.ground_bottom_color=Color("77854d")
 env.sky.sky_material=sky
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("fff6ec")
 env.ambient_light_sky_contribution=0.
 env.ambient_light_energy=.36
 env.fog_enabled=true
 env.fog_density=.0028
 env.fog_light_color=Color("a8cee3")
 cam.environment=env
 cam.far=440
 sun.rotation_degrees=Vector3(-46,-38,0)
 sun.light_color=Color("fff0d6")
 sun.light_energy=.77
 sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
 sun.directional_shadow_max_distance=39
 quality()
 home()
func quality():
 var q=p.settings[1]
 world.quality=q
 get_viewport().scaling_3d_scale=[.56,.8,1.][q]
 sun.shadow_enabled=q>0
 get_viewport().msaa_3d=Viewport.MSAA_2X if q==2 else Viewport.MSAA_DISABLED
func preview(e):
 if rider: rider.queue_free()
 rider=Rider.new()
 add_child(rider)
 rider.setup(e,p.look)
func clear(s):
 state=s
 gesture=null
 for n in ui.get_children():
  ui.remove_child(n)
  n.queue_free()
 hud=[]
func place(n,x,y,w,h):
 ui.add_child(n)
 n.position=Vector2(x,y)
 n.size=Vector2(w,h)
 n.mouse_filter=Control.MOUSE_FILTER_IGNORE
 return n
func rect(x,y,w,h,c="101824ec"):
 var n=ColorRect.new()
 n.color=Color(c)
 return place(n,x,y,w,h)
func label(s,x,y,w=400,h=42,size=23,c="ffffff"):
 var n=Label.new()
 n.text=t(s)
 n.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 n.add_theme_font_size_override("font_size",size)
 n.add_theme_color_override("font_color",Color(c))
 return place(n,x,y,w,h)
func button(s,x,y,w,h,fn,primary=false):
 var n=Button.new()
 n.text=t(s)
 n.focus_mode=Control.FOCUS_NONE
 n.add_theme_font_size_override("font_size",21)
 for mode in ["normal","hover","pressed"]:
  var style=StyleBoxFlat.new()
  style.bg_color=Color((LIME if primary else "253346") if mode=="normal" else ("dbff88" if primary else "39516a"))
  style.set_corner_radius_all(7)
  n.add_theme_stylebox_override(mode,style)
  n.add_theme_color_override("font_"+("" if mode=="normal" else mode+"_")+"color",Color(INK if primary else "ffffff"))
 place(n,x,y,w,h)
 n.mouse_filter=Control.MOUSE_FILTER_STOP
 n.pressed.connect(sound.click)
 n.pressed.connect(fn)
 return n
func back():
 button("‹   Menu",48,628,167,57,home)
func home():
 clear("home")
 race=Race.new()
 world.draw(race,0)
 angle=1.18
 preview(p.equip)
 rect(0,0,480,720)
 rect(48,58,66,8,LIME)
 label("FB-BIKE",44,75,430,89,80)
 label("G A M E    /    G R A N   F O N D O",51,164,420,40,19,LIME)
 button("GIOCA    ›|RIDE    ›",48,243,383,77,start,true)
 for i in 6:
  button(["Garage","Negozio|Shop","Ciclista|Rider","Statistiche|Statistics","Obiettivi|Goals","Impostazioni|Settings"][i],48+i%2*197,337+int(i/2)*75,186,63,[garage,shop,look,stats,goals,settings][i])
 button("IT   /   EN",48,602,126,56,language)
 label("%d   FB    /    %d m"%[p.coins,p.best],195,605,275,50,21)
 if profile.error: label("Errore salvataggio|Save error",48,665)
func language():
 p.settings[0]=1-p.settings[0]
 profile.save()
 home()
func start():
 clear("ride")
 race=Race.new()
 race.tutorial=p.first
 race.stats=R.stats(p.equip)
 preview(p.equip)
 tuck=0
 fallen=0
 cam.position=Vector3(0,2.77,5.25)
 cam.fov=61
 build_hud()
func build_hud():
 rect(24,22,360,87)
 rect(896,22,270,87)
 hud=[label("",42,23,200,58,33),label("",229,31,155,44,21),rect(44,83,320,9,LIME),label("",912,25,244,42,26),label("",913,67,244,30,18,LIME),label("",411,24,470,55,24,INK)]
 hud[5].horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 button("II",1182,22,73,73,pause)
 if race.tutorial:
  rect(230,574,820,122)
  hud.append(label("",253,585,770,91,23))
  button("Salta guida|Skip guide",1061,613,186,60,skip)
func skip():
 race.tutorial=false
 race.next=race.meters+48
 p.first=false
 profile.save()
 clear("ride")
 build_hud()
func update_hud():
 var r=race
 hud[0].text="%d km/h"%round(r.speed)
 hud[1].text="%d kJ   %+.0f%%"%[ceil(r.energy),100*Race.grade(r.meters)]
 hud[2].size.x=3.2*r.energy
 hud[2].color=Color("ff513a" if r.energy<22 else LIME)
 hud[3].text="%d m    /    %d FB"%[r.meters,r.coins]
 hud[4].text="Record   %d m"%maxf(r.meters,p.best)
 hud[5].text=t(POWERS[r.power])+"   %.1f s"%r.left if r.power else (t("Energia bassa|Low energy") if r.energy<22 else "")
 if hud.size()>6:
  if not r.tutorial: skip()
  else:
   var touch=DisplayServer.is_touchscreen_available()
   hud[6].text=t((["Scorri a destra|Swipe right","Scorri in alto|Swipe up","Scorri in basso|Swipe down"] if touch else ["D  /  →    Cambia corsia|D  /  →    Change lane","W  /  ↑    Salta|W  /  ↑    Jump","S  /  ↓    Abbassati|S  /  ↓    Tuck"])[r.step] if r.step<3 else ["Raccogli la moneta dorata per il negozio.|Collect the gold coin for the shop.","Borraccia blu   +36 kJ. A zero la corsa termina.|Blue bottle   +36 kJ. At zero your ride ends.","Gel rosso   +14 km/h. I bonus si attivano da soli.|Red gel   +14 km/h. Bonuses activate automatically."][r.step-3])
func pause():
 if state!="ride": return
 clear("pause")
 rect(430,210,420,307)
 label("Pausa|Paused",475,239,350,55,38)
 button("Riprendi|Resume",475,315,330,70,resume,true)
 button("Termina|Finish",475,401,330,65,finish)
func resume():
 clear("ride")
 build_hud()
func finish():
 news=profile.finish(race)
 clear("over")
 rect(0,0,485,720)
 label("Fine corsa|Ride over",47,53,400,75,50)
 var causes=["Manche conclusa|Ride ended","Energia esaurita|Out of energy","Collisione|Collision"]
 label(causes[0 if race.end=="" else (1 if race.end=="energy" else 2)],50,134,400,48,25,LIME)
 label("%d m     /     %d FB"%[race.meters,race.coins],48,218,430,60,35)
 label("Record    %d m\nMax        %.1f km/h"%[p.best,race.peak],50,293,420,85,25)
 label("\n".join(news),50,388,430,94,20,LIME)
 button("Riprova|Retry",48,499,381,74,start,true)
 button("Menu",48,590,381,65,home)
func _notification(what):
 if what==NOTIFICATION_APPLICATION_FOCUS_OUT: pause()
func _input(e):
 if e is InputEventKey and e.pressed and not e.echo:
  if e.keycode==KEY_ESCAPE:
   if state=="pause": resume()
   elif state=="ride": pause()
   elif state!="home": home()
  elif state=="ride":
   match e.keycode:
    KEY_A,KEY_LEFT: race.action(-1)
    KEY_D,KEY_RIGHT: race.action(1)
    KEY_UP,KEY_W,KEY_SPACE: race.action(2)
    KEY_S,KEY_DOWN: race.action(3)
  get_viewport().set_input_as_handled()
 if e is InputEventScreenTouch or e is InputEventMouseButton:
  if e is InputEventScreenTouch and e.index!=0: return
  gesture=e.position if e.pressed else null
 if gesture!=null and (e is InputEventScreenDrag or e is InputEventMouseMotion):
  var d=e.position-gesture
  if state=="ride" and d.length()>45:
   race.action(signi(int(d.x)) if absf(d.x)>absf(d.y) else (2 if d.y<0 else 3))
   gesture=null
  elif state in ["garage","look"] and gesture.x>530:
   angle+=d.x*.009
   gesture=e.position
func _process(dt):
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
 if state!="ride":
  var a=angle+.09*sin(clock*.45) if state=="home" else angle
  cam.fov=38
  cam.position=Vector3(3.43*sin(a),1.26,3.43*cos(a))
  cam.look_at(Vector3(0,.84,0))
  cam.h_offset=-.82
  cam.v_offset=0
  return
 cam.h_offset=0
 var r=race
 dt=minf(dt,.1)
 var parts=ceili(dt*90)
 for i in parts: r.tick(dt/parts)
 world.draw(r,dt)
 rider.position=Vector3(r.x,r.height,0)
 rider.rotation.x=Race.grade(r.meters)
 tuck=move_toward(tuck,1. if r.low>.08 else 0.,dt*10)
 rider.animate(dt,r.speed,tuck,clampf((r.x-r.lane*3)*.17,-.28,.28),r.energy<22,r.power==4)
 cam.position=cam.position.lerp(Vector3(r.x*.64,2.77+r.height*.76,5.25),minf(1,dt*7))
 cam.fov=lerpf(cam.fov,59+r.speed*.105+(3 if r.power else 0),dt*2)
 cam.look_at(Vector3(cam.position.x*.72,1.01+r.height*.64+Race.grade(r.meters)*9,-5))
 cam.v_offset=p.settings[5]*.008*sin(clock*34)
 update_hud()
 if r.end!="":
  clear("fall")
  sound.effect("impact",.68)
  if r.end=="energy": finish()
func garage(): catalog(0)
func shop(): catalog(1)
func catalog(c):
 category=c
 index=p.equip[c]
 angle=1.62
 display()
func cycle(d):
 index=wrapi(index+d,0,R.NAMES[category].size())
 display()
func purchase():
 profile.choose(category,index)
 display()
func display():
 clear("garage")
 var e=p.equip.duplicate()
 e[category]=index
 preview(e)
 rect(0,0,514,720)
 for i in 5: button(R.CATEGORY[i],31+i%3*151,28+int(i/3)*58,145,51,catalog.bind(i),category==i)
 label("%d FB"%p.coins,346,90,160,40,23,LIME)
 button("‹",32,178,57,65,cycle.bind(-1))
 button("›",426,178,57,65,cycle.bind(1))
 label(("FB-BIKE " if category==0 else "")+t(R.NAMES[category][index]),102,177,319,66,23)
 var a=R.stats(p.equip)
 var b=R.stats(e)
 for i in 7:
  label(["Peso (kg)|Weight (kg)","Aero","Efficienza|Efficiency","Accelerazione|Acceleration","Agilità|Agility","Salita|Climb","Discesa|Descent"][i],39,266+i*34,228,33,20,MUTED)
  label("%.1f    →    %.1f"%[a[i],b[i]],287,266+i*34,221,33,21,LIME if a[i]!=b[i] else "ffffff")
 var cost=R.PRICES[category][index]
 var own=profile.owned(category,index)
 var s=t("Equipaggiato|Equipped") if p.equip[category]==index else (t("Equipaggia|Equip") if own else (t("Acquista|Buy")+"   %d FB"%cost if cost>0 else "%d km"%(-cost)))
 if index==p.equip[category] or (not own and (cost<0 or cost>p.coins)):
  label(s,48,535,431,60,24,LIME)
 else: button(s,40,535,430,60,purchase,true)
 back()
 button("Ciclista|Rider",230,628,243,57,look)
 rotate_buttons()
func rotate_buttons():
 button("‹",749,628,80,56,turn.bind(-1))
 button("›",952,628,80,56,turn.bind(1))
func turn(d): angle+=d*.44
func look():
 clear("look")
 preview(p.equip)
 rect(0,0,514,720)
 label("Ciclista|Rider",43,30,440,72,42)
 for i in 7:
  var name=t(["Pelle|Skin","Viso|Face","Colore capelli|Hair colour","Lunghezza|Length","Acconciatura|Hairstyle","Altezza|Height","Fisico|Build"][i])
  var value=str(p.look[i]+1) if i<6 else t(["Magro|Lean","Atletico|Athletic","Robusto|Strong"][p.look[i]])
  button(name+"     /     "+value,47,114+69*i,420,59,modify.bind(i))
 back()
 button("Garage",230,628,237,57,garage)
 rotate_buttons()
func modify(i):
 p.look[i]=(p.look[i]+1)%[5,3,4,4,3,3,3][i]
 profile.save()
 look()
func stats():
 clear("stats")
 rect(0,0,544,720)
 label("Statistiche|Statistics",45,46,450,75,42)
 for i in 7:
  label(["Distanza|Distance","Record","Partite|Rides","Tempo|Time","Bonus","Velocità max|Top speed","Saldo|Balance"][i],49,153+i*60,260,50,23,MUTED)
  label(["%d m"%p.total,"%d m"%p.best,str(p.runs),"%d min"%(p.time/60),str(p.powers),"%.1f km/h"%p.peak,"%d FB"%p.coins][i],299,153+i*60,240,50,24)
 back()
func goals():
 clear("goals")
 rect(0,0,536,720)
 label("Obiettivi|Goals",44,38,440,66,42)
 label("%d m    /    +100 FB"%p.total,49,108)
 for i in 9:
  var km=R.MILE[i]
  var id=str(km)+" km"
  label(id+("    "+R.NAMES[4][R.PRICES[4].find(-km)] if i<3 else ""),48,177+i*46,460,40,24,LIME if id in p.awards else MUTED)
 back()
func settings():
 clear("settings")
 rect(0,0,520,720)
 for i in 6:
  var v=p.settings[i]
  var s=["Lingua|Language","Qualità|Quality","Volume","Musica|Music","Effetti|Effects","Vibrazioni|Camera shake"][i]
  var value=[["IT","EN"][p.settings[0]],t(["Bassa|Low","Media|Medium","Alta|High"][p.settings[1]]),str(v),str(v),str(v),["Off","On"][p.settings[5]]][i]
  button(t(s)+"    /    "+value,45,43+i*73,421,60,change.bind(i))
 button("Tutorial",45,485,421,57,teach)
 button("Azzera progressi|Reset progress",45,554,421,57,confirm_reset)
 back()
func change(i):
 p.settings[i]=(p.settings[i]+1)%[2,3,11,11,11,2][i]
 quality()
 profile.save()
 settings()
func teach():
 p.first=true
 start()
func confirm_reset():
 clear("reset")
 rect(0,0,520,720)
 button("Conferma azzeramento|Confirm reset",48,289,410,80,reset)
 back()
func reset():
 profile=Profile.new()
 p=profile.p
 sound.settings=p.settings
 profile.save()
 quality()
 home()
