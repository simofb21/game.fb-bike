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
var tuck=0.
var news=[]
var fallen=0.
var clock=0.
var pause_on_blur=true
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
 env.fog_density=.0062
 env.fog_light_color=Color("a8cee3")
 cam.environment=env
 cam.far=440
 sun.rotation_degrees=Vector3(-46,-38,0)
 sun.light_color=Color("fff0d6")
 sun.light_energy=.77
 sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
 sun.directional_shadow_max_distance=39
 add_child(studio)
 studio.setup(self)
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
 studio.show_scene(self,s not in ["ride","over","pause","fall"])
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
  style.bg_color=Color((LIME if primary else "182231f5") if mode=="normal" else ("dbff88" if primary else "39516a"))
  style.set_corner_radius_all(9)
  style.set_border_width_all(1)
  style.border_color=Color(LIME if primary or mode!="normal" else "394658")
  n.add_theme_stylebox_override(mode,style)
  n.add_theme_color_override("font_"+("" if mode=="normal" else mode+"_")+"color",Color(INK if primary else "ffffff"))
 place(n,x,y,w,h)
 n.mouse_filter=Control.MOUSE_FILTER_STOP
 n.pressed.connect(sound.click)
 n.pressed.connect(fn)
 return n
func back():
 button("‹   Menu",48,628,167,57,home)
func icon(id,x,y,side=28,c=LIME):
 var mark=preload("icon.gd").new()
 mark.id=id
 mark.ink=Color(c)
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
 rect(x,y,161,49,"0c1018de")
 icon("coin",x+13,y+10,29,"ffce57")
 label("%d FB"%p.coins,x+54,y,125,49,20)
func panel(w):
 rect(0,0,w,720,"080d15f2")
 rect(w,0,1,720,"cedbea33")
func home():
 clear("home")
 race=Race.new()
 world.draw(race,0)
 angle=1.27
 preview(p.equip)
 panel(436)
 for i in 3:
  var stripe=rect(50+16*i,53,10,26,[LIME,LIME,"ffffff"][i])
  stripe.rotation=.39
 label("G R A N   F O N D O",109,46,300,40,17,LIME)
 title("FB-BIKE",38,83,82)
 label("G   A   M   E",47,183,300,27,19)
 button("",44,242,348,79,start,true)
 icon("play",68,263,36,INK)
 title("GIOCA|RIDE",123,259,32).add_theme_color_override("font_color",Color(INK))
 icon("right",339,268,26,INK)
 for i in 6:
  var x=44+i%2*180
  var y=337+int(i/2)*83
  button("",x,y,168,74,[garage,shop,look,stats,goals,settings][i])
  icon(["bike","cart","user","chart","cup","tune"][i],x+13,y+23,28)
  label(["Garage","Negozio|Shop","Ciclista|Rider","Statistiche|Statistics","Obiettivi|Goals","Impostazioni|Settings"][i],x+49,y,119,74,17)
 rect(44,601,348,1,"354151")
 button("IT   /   EN",44,626,118,53,language)
 icon("cup",196,638,26)
 label("%d m"%p.best,236,626,165,53,22)
 badge(1073,37)
 rect(471,649,384,64,"080d15d9")
 rect(471,649,4,68,LIME)
 label("FB-BIKE   /   "+R.NAMES[0][p.equip[0]].to_upper(),493,651,350,34,19)
 label(R.NAMES[4][p.equip[4]],493,680,340,29,16,MUTED)
 if profile.error: label("Errore salvataggio|Save error",477,55)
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
 button("",1182,22,73,73,pause)
 icon("pause",1201,41,35,"ffffff")
 if race.tutorial:
  rect(230,574,820,122)
  hud.append(label("",253,585,770,91,23))
  button("Salta guida|Skip guide",1061,613,186,60,skip)
func skip():
 race.tutorial=false
 race.next=race.meters+33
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
 hud[5].text=t(POWERS[r.power])+"   %.1f s"%r.left if r.power else (t("Energia bassa|Low energy") if r.energy<22 else (t("Dosso|Speed bump")+"   −28%" if r.bump>0 else ""))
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
 if pause_on_blur and what==NOTIFICATION_APPLICATION_FOCUS_OUT: pause()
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
  cam.fov=36
  cam.position=Vector3(3.43*sin(a),1.26,3.43*cos(a))
  cam.look_at(Vector3(0,.84,0))
  cam.h_offset=-.69 if state=="home" else -.74
  cam.v_offset=0
  return
 studio.surface.set_shader_parameter("offset_y",.335-Race.grade(race.meters)*.84+race.height*.014)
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
 cam.v_offset=p.settings[5]*(.008*sin(clock*34)+.052*r.bump*sin(28*r.bump))
 update_hud()
 if r.end!="":
  clear("fall")
  sound.effect("impact",.68)
  if r.end=="energy": finish()
func garage():
 shopping=false
 catalog(0)
func shop():
 shopping=true
 catalog(0)
func catalog(c):
 category=c
 index=p.equip[c]
 angle=1.47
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
 panel(494)
 title("GARAGE" if not shopping else t("NEGOZIO|SHOP"),34,22,36)
 badge(303,23)
 for i in 5:
  button("",34+i*87,97,77,59,catalog.bind(i),category==i)
  icon(["bike","wheel","shoe","helmet","kit"][i],56+i*87,109,34,INK if category==i else "ffffff")
 label(t(R.CATEGORY[category]).to_upper()+"     /     %02d   –   %02d"%[index+1,R.NAMES[category].size()],35,174,410,28,16,LIME)
 title(("FB-BIKE " if category==0 else "")+t(R.NAMES[category][index]),32,207,27)
 rect(35,261,423,1,"364050")
 var a=R.stats(p.equip)
 var b=R.stats(e)
 for i in 7:
  var y=277+i*34
  label(["Peso (kg)|Weight (kg)","Aero","Efficienza|Efficiency","Accelerazione|Acceleration","Agilità|Agility","Salita|Climb","Discesa|Descent"][i],36,y,173,32,18,MUTED)
  rect(196,y+13,103,6,"344050")
  var limit=[14.,18.,10.,8.,9.,10.,8.][i]
  rect(196,y+13,103*b[i]/limit,6,LIME)
  label("%.1f   →   %.1f"%[a[i],b[i]],322,y,140,32,17,LIME if a[i]!=b[i] else "ffffff")
 var cost=R.PRICES[category][index]
 var own=profile.owned(category,index)
 var s=t("Equipaggiato|Equipped") if p.equip[category]==index else (t("Equipaggia|Equip") if own else (t("Acquista|Buy")+"   %d FB"%cost if cost>0 else "%d km"%(-cost)))
 if index==p.equip[category] or (not own and (cost<0 or cost>p.coins)):
  rect(34,541,425,59,"1c2738")
  icon("check" if own else "coin",49,555,30,LIME if own else "ffce57")
  label(s,97,541,353,59,21)
 else: button(s,34,541,425,59,purchase,true)
 button("‹   Menu",34,625,201,57,home)
 button("Ciclista|Rider",246,625,213,57,look)
 for i in 2:
  var x=521+i*674
  button("",x,321,58,77,cycle.bind(i*2-1))
  icon("left" if i==0 else "right",x+13,344,32)
 rotate_buttons()
func rotate_buttons():
 icon("rotate",874,640,31)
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
