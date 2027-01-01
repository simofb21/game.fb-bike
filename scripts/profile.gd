extends RefCounted
const R=preload("res://data/rules.gd")
const PATH="user://profile.json"
const LOOK_LIMITS=[5,3,4,4,3,3,3,6]
const DEFAULT={"version":3,"last_active":0,"streak":0,"rest_used":0,"streak_bank":0,"best_streak":0,"week":0,"tours":0,"jersey":0,"livery":0,"climbs":0,"longest":0,"stages":[0,0,0,0,0,0,0],"day":0,"daily_a":0,"daily_b":0,"daily_c":0,"daily_mask":0,"bonus_xp":0,"records":{},"ghosts":{},"dark":false,"close_camera":true,"female":false,"glasses":0,"designs":{},"collected":0,"last_coins":0,"best_coins":0,"danger_coins":0,"best_bonuses":0,"claimed":[],"coins":0,"total":0,"time":0,"best":0,"peak":0,"runs":0,"powers":0,"owned":[],"awards":[],"equip":[0,0,0,0,0],"look":[1,1,0,0,0,1,1,5],"settings":[0,1,7,3,7,1],"first":true}
var p=DEFAULT.duplicate(true)
var error=false
var locked=false
var demo=false
func _init(developer_demo=OS.has_feature("dev_demo")):
 demo=developer_demo
 if not demo: return
 p.first=false
 p.coins=99999
 for i in range(1,R.GLASSES.size()): p.owned.append("glasses-%d"%i)
 for c in R.NAMES.size():
  p.equip[c]=R.NAMES[c].size()-1
  for i in range(1,R.NAMES[c].size()):
   p.owned.append("%d-%d"%[c,i])

func read_save():
 if demo: return
 if not FileAccess.file_exists(PATH): return
 var raw=JSON.parse_string(FileAccess.get_file_as_string(PATH))
 if typeof(raw)!=TYPE_DICTIONARY:
  error=true
  return
 if str(raw.get("version",1)).to_float()>DEFAULT.version:
  locked=true
  error=true
  return
 for k in DEFAULT:
  var v=raw.get(k)
  if k!="version" and typeof(DEFAULT[k])==TYPE_INT and typeof(v)==TYPE_FLOAT and v>=0 and v<1e15: p[k]=int(v) if k in ["runs","coins","powers","collected","last_coins","best_coins","danger_coins","best_bonuses","glasses"] else v
  elif typeof(v)==TYPE_BOOL and k in ["first","female","close_camera","dark"]: p[k]=v
  elif typeof(v)==TYPE_ARRAY and typeof(DEFAULT[k])==TYPE_ARRAY:
   if k=="stages":
    for i in mini(v.size(),7):
     if typeof(v[i])==TYPE_FLOAT: p.stages[i]=clampi(v[i],0,STAGES[i][2])
    continue
   if k in ["owned","awards","claimed"]:
    for id in v:
     if typeof(id)==TYPE_STRING: p[k].append(id)
   elif v.size()==DEFAULT[k].size() or (k=="look" and v.size()==7):
    var limits={"look":LOOK_LIMITS,"settings":[2,3,11,11,11,2],"equip":[10,5,6,5,20]}
    for i in v.size():
     if typeof(v[i])==TYPE_FLOAT and v[i]>=0 and v[i]<limits[k][i]: p[k][i]=int(v[i])
 if raw.get("records") is Dictionary:
  for i in 10:
   var best=raw.records.get(str(i))
   if typeof(best)==TYPE_FLOAT and best>0 and best<3600: p.records[str(i)]=best
 if raw.get("ghosts") is Dictionary:
  for key in p.records:
   var samples=raw.ghosts.get(key)
   if not samples is Array or samples.size()<6 or samples.size()>108003: continue
   if samples.size()!=3*(ceili(p.records[key]*10.-1e-7)+1): continue
   if samples.all(func(v):return typeof(v)==TYPE_FLOAT and absf(v)<=200001):
    p.ghosts[key]=samples
 p.best_coins=maxi(p.best_coins,p.last_coins)
 for i in 5:
  if not owned(i,p.equip[i]): p.equip[i]=0
 if raw.get("glasses",0)!=p.glasses or not owns_glasses(p.glasses): p.glasses=0
 var designs=raw.get("designs")
 if typeof(designs)==TYPE_DICTIONARY:
  for c in 5:
   for i in R.NAMES[c].size():
    var key="%d-%d"%[c,i]
    var design=designs.get(key)
    if owned(c,i) and valid_design(design):
     design[2]=int(design[2])
     p.designs[key]=design
 if raw.get("version",1)==1:
  # Recover pickups from the old ledger, excluding achievement rewards.
  var earned=p.coins
  for c in R.PRICES.size():
   for i in R.PRICES[c].size():
    if R.PRICES[c][i]>0 and owned(c,i): earned+=R.PRICES[c][i]
  for km in [1,5,10,25,50,100,250,500,1000]: # Original v1 milestones.
   if str(km)+" km" in p.awards: earned-=100
  p.collected=maxi(0,earned)
func save():
 if demo or locked: return
 var f=FileAccess.open(PATH+".tmp",FileAccess.WRITE)
 error=f==null
 if error: return
 f.store_string(JSON.stringify(p))
 f.close()
 error=DirAccess.rename_absolute(PATH+".tmp",PATH)!=OK
func owned(c,i):
 return i==0 or ("%d-%d"%[c,i]) in p.owned or (R.PRICES[c][i]<0 and p.total>=-1000*R.PRICES[c][i])
func owns_glasses(i):
 return i>=0 and i<R.GLASSES.size() and (i==0 or "glasses-%d"%i in p.owned)
func choose_glasses(i,tint):
 if locked or p.equip[3]==R.CRONO_HELMET: return false
 if i<0 or i>=R.GLASSES.size() or tint<0 or tint>=LOOK_LIMITS[7]: return false
 var cost=0 if owns_glasses(i) else R.GLASSES_PRICES[i]
 if cost>p.coins: return false
 var previous=p.duplicate(true)
 if not owns_glasses(i):
  p.coins-=cost
  p.owned.append("glasses-%d"%i)
 p.glasses=i
 p.look[7]=tint
 return commit_change(previous)
func choose(c,i):
 if locked: return false
 var previous=p.duplicate(true)
 var cost=R.PRICES[c][i]
 if not owned(c,i):
  if c==0 and p.total<R.BIKE_KM[i]*1000: return false
  if cost<0 or cost>p.coins: return false
  p.coins-=cost
  p.owned.append("%d-%d"%[c,i])
 p.equip[c]=i
 return commit_change(previous)
func commit_change(previous):
 save()
 if not error: return true
 p.merge(previous,true)
 return false
func valid_design(d):
 if typeof(d)!=TYPE_ARRAY or d.size()!=4: return false
 for j in 2:
  if typeof(d[j])!=TYPE_STRING or d[j].length()!=8 or not d[j].is_valid_html_color(): return false
 if typeof(d[2]) not in [TYPE_INT,TYPE_FLOAT] or d[2]!=floor(d[2]) or d[2]<0 or d[2]>=R.MOTIFS.size(): return false
 return typeof(d[3])==TYPE_STRING and d[3].length()==64 and d[3].replace("0","").replace("1","")==""
func design_for(c,i):
 return p.designs.get("%d-%d"%[c,i],R.original(c,i)).duplicate()
func paint_quote(c,i,d):
 if not owned(c,i) or not valid_design(d): return -1
 var before=design_for(c,i)
 var base_changed=d[0]!=before[0]
 var graphic_changed=d[2]!=before[2] or (d[2]!=0 and d[1]!=before[1]) or (d[2]==4 and d[3]!=before[3])
 return int(base_changed)*R.PAINT_COST+int(graphic_changed)*R.DESIGN_COST
func paint(c,i,d):
 if locked: return false
 var cost=paint_quote(c,i,d)
 if cost<=0 or cost>p.coins or (d[2]==4 and d[3]==R.EMPTY_GRID): return false
 var previous=p.duplicate(true)
 var applied=d.duplicate()
 if applied[2]==0: applied[1]=R.original(c,i)[1]
 if applied[2]!=4: applied[3]=R.EMPTY_GRID
 p.designs["%d-%d"%[c,i]]=applied
 p.coins-=cost
 return commit_change(previous)
func mission_progress(id,ride=null):
 var mission=R.MISSIONS[id]
 var value=p[mission.metric]
 # An active ride contributes to the preview only. Runs count at finish.
 if ride!=null:
  match mission.metric:
   "best": value=maxf(value,ride.meters)
   "best_coins": value=maxi(value,ride.coins)
   "best_bonuses": value=maxi(value,ride.bonuses)
   "danger_coins": value+=ride.danger_coins
   "total": value+=ride.meters
   "collected": value+=ride.coins
 return mini(int(value),mission.target)

func mission_complete(id,ride=null):
 return mission_progress(id,ride)==R.MISSIONS[id].target

func claim_mission(id):
 if locked or not R.MISSIONS.has(id) or id in p.claimed or not mission_complete(id): return false
 var previous=p.duplicate(true)
 p.claimed.append(id)
 p.coins+=R.MISSIONS[id].reward
 return commit_change(previous)

func finish(r):
 var news=[]
 advance_daily(r,today())
 advance_week(r)
 p.bonus_xp+=r.combo_xp+r.bonuses*5+int(r.route>=0)*75
 p.climbs+=r.climbs
 p.longest=maxf(p.longest,r.time)
 p.runs+=1
 p.total+=r.meters
 p.time+=r.time
 p.coins+=r.coins
 p.collected+=r.coins
 p.last_coins=r.coins
 p.best_coins=maxi(p.best_coins,r.coins)
 p.best=maxf(p.best,r.meters)
 p.peak=maxf(p.peak,r.peak)
 p.powers+=r.bonuses
 p.best_bonuses=maxi(p.best_bonuses,r.bonuses)
 p.danger_coins+=r.danger_coins
 for km in R.MILE:
  var id=str(km)+" km"
  if p.total>=1000*km and not p.awards.has(id):
   p.awards.append(id)
   p.coins+=100
   news.append(id+"  +100 FB")
   if km in [1,5,10]: news.append(R.NAMES[4][R.PRICES[4].find(-km)])
 save()
 return news

func unlocked(i):
 if i<0 or i>=10: return false
 for j in i:
  if p.records.get(str(j),INF)>=preload("race.gd").ROUTES[j][2]: return false
 return true

func trial_result(r):
 if r.end!="finish" or not unlocked(r.route) or r.meters<r.length_m: return false
 var key=str(r.route)
 var improved=r.time<p.records.get(key,INF)
 if improved:
  p.records[key]=r.time
  p.ghosts[key]=r.trace.duplicate()
 finish(r)
 return improved

func xp():
 return floori(p.total/10.)+int(p.bonus_xp)

func level():
 return mini(100,1+xp()/400)

func rank_name():
 var titles=[["Amatore","Amateur"],["Esordiente","Rookie"],["Dilettante","Club rider"],["Professionista","Professional"],["Capitano","Captain"],["Campione","Champion"],["Fuoriclasse","Elite"],["Leggenda","Legend"]]
 var tier=0
 for threshold in [10,20,30,40,50,75,100]:
  if level()>=threshold: tier+=1
 return titles[tier][p.settings[0]]

const DAILY_KEYS=["daily_a","daily_b","daily_c"]
const PRIZES=[100,200,350]
const DAILY=[
 ["Metri totali","Total metres",3000],["Monete raccolte","Coin pickups",100],
 ["Bonus raccolti","Power-ups",14],["Ostacoli saltati","Jumped hazards",15],
 ["Secondi senza scudi di fila","Seconds without shields in a row",180],
 ["Metri in una corsa","Metres in one ride",3200]]

static func today():
 return int(Time.get_unix_time_from_datetime_dict(Time.get_date_dict_from_system())/86400)

func refresh_day(day):
 if day<=p.day: return
 if day-p.last_active>2-int(p.rest_used):
  p.streak=0
  p.rest_used=0
 p.day=day
 var monday=day-posmod(day+3,7)
 if p.week!=monday:
  p.week=monday
  p.stages.fill(0)
 p.daily_mask=0
 for key in DAILY_KEYS: p[key]=0

func task(i):
 return 2*i+((int(p.day)>>i)&1)

func daily_done(i):
 return p[DAILY_KEYS[i]]>=DAILY[task(i)][2]

func advance_daily(r,day):
 refresh_day(day)
 var values=[r.meters,r.pickups,r.bonuses,r.hurdles,r.longest_exposed,r.meters]
 for i in 3:
  var key=DAILY_KEYS[i]
  var value=values[task(i)]
  p[key]=minf(DAILY[task(i)][2],maxf(p[key],value) if i==2 else p[key]+value)
 if day>p.last_active and (daily_done(0) or daily_done(1) or daily_done(2)):
  if day-p.last_active==2 and p.streak>0: p.rest_used=1
  p.last_active=day
  p.streak+=1
  p.best_streak=maxi(p.best_streak,p.streak)
  p.streak_bank+=STREAK_REWARDS[(int(p.streak)-1)%7]

func take_daily(i,day):
 refresh_day(day)
 if locked or i<0 or i>2 or not daily_done(i) or int(p.daily_mask)&(1<<i): return false
 var previous=p.duplicate(true)
 credit_daily(i)
 return commit_change(previous)

func credit_daily(i):
 p.daily_mask=int(p.daily_mask)|(1<<i)
 p.coins+=PRIZES[i]
 if p.daily_mask==7: p.bonus_xp+=150

const STREAK_REWARDS=[50,100,150,200,300,400,500]
func claim_streak():
 if locked or p.streak_bank<=0: return false
 var previous=p.duplicate(true)
 p.coins+=int(p.streak_bank)
 p.streak_bank=0
 return commit_change(previous)

const STAGES=[
 ["Lun   Prologo  •  metri totali","Mon   Prologue  •  total metres",2000],
 ["Mar   Pianura  •  monete","Tue   Flat  •  coins",150],
 ["Mer   Collina  •  salite","Wed   Hills  •  climbs",3],
 ["Gio   Crono  •  1 km in 85 s","Thu   Sprint  •  1 km in 85 s",1],
 ["Ven   Montagna  •  secondi di fila","Fri   Mountain  •  seconds in one run",240],
 ["Sab   Regina  •  metri in una corsa","Sat   Queen  •  metres in one run",5000],
 ["Dom   Finale  •  cronometro vinte","Sun   Finale  •  qualifying trials",2]]

func stages_done():
 var count=0
 for i in 7: count+=int(p.stages[i]>=STAGES[i][2])
 return count

func advance_week(r):
 if stages_done()==7: return
 var qualify=r.route>=0 and r.end=="finish" and r.time<r.ROUTES[r.route][2]
 var values=[r.meters,r.pickups,r.climbs,int(r.first_km>0 and r.first_km<=85),r.time,r.meters,int(qualify)]
 for i in clampi(int(p.day-p.week)+1,0,7):
  var old=p.stages[i]
  var value=maxf(old,values[i]) if i in [3,4,5] else old+values[i]
  p.stages[i]=mini(STAGES[i][2],floori(value))
  if old<STAGES[i][2] and p.stages[i]==STAGES[i][2]: p.bonus_xp+=75
 if stages_done()==7:
  p.tours+=1
  p.bonus_xp+=400

# Cosmetic layers are separate from purchased kit and workshop paint.
const TROPHIES=[
 ["Gialla","Yellow","Lv. 25","fadc12","2c2832",0],
 ["Verde","Green","10 000 FB","1ab655","bfff75",1],
 ["Pois","Polka dots","30 ↑","ffffff","e32234",5],
 ["Bianca","White","3 crono","f9ffff","abc8dc",1],
 ["Iridata","Rainbow","10 crono","ffffff","e82832",6],
 ["Nera","Black","300 s","141824","575969",3],
 ["Aurora","Aurora","7","bd59fb","67ffee",3],
 ["Leggenda","Legend","Lv. 100","241d24","ffd552",2],
 ["Giro I","Tour I","1","ff7fa9","762149",1],
 ["Giro II","Tour II","2","0270b5","d9ffff",3],
 ["Giro III","Tour III","3","ed4923","ffca50",2],
 ["Giro IV","Tour IV","4","183749","e1c05e",1]]

func jersey_ready(i):
 match i:
  0: return level()>=25
  1: return p.collected>=10000
  2: return p.climbs>=30
  3: return unlocked(3)
  4: return unlocked(9) and p.records.get("9",INF)<preload("race.gd").ROUTES[9][2]
  5: return p.longest>=300
  6: return p.best_streak>=7
  7: return level()==100
 return i>=8 and i<TROPHIES.size() and p.tours>=i-7

func wear(id):
 if locked or (id!=0 and not jersey_ready(id-1)): return false
 var previous=p.duplicate(true)
 p.jersey=id
 return commit_change(previous)

func race_colours():
 var i=int(p.jersey)-1
 var layers=p.designs.duplicate()
 if jersey_ready(i):
  var spec=TROPHIES[i]
  layers["4-%d"%p.equip[4]]=[spec[3]+"ff",spec[4]+"ff",spec[5],R.EMPTY_GRID]
 var colour=livery()
 if not colour.is_empty():
  for c in [0,3]:
   layers["%d-%d"%[c,p.equip[c]]]=[colour[3]+"ff",colour[4]+"ff",colour[5],R.EMPTY_GRID]
 return layers

func claim_all():
 if locked: return false
 refresh_day(today())
 var previous=p.duplicate(true)
 for id in R.MISSIONS:
  if mission_complete(id) and id not in p.claimed:
   p.claimed.append(id)
   p.coins+=R.MISSIONS[id].reward
 for i in 3:
  if daily_done(i) and not (int(p.daily_mask)&(1<<i)):
   credit_daily(i)
 p.coins+=int(p.streak_bank)
 p.streak_bank=0
 return commit_change(previous)

const LIVERIES=[
 ["Laguna","Lagoon",5,"113553","27ebce",1,4],
 ["Magma","Magma",10,"36141b","ff6232",3,1],
 ["Ghiaccio","Ice",20,"eefaff","2089dc",2,0],
 ["Velodromo","Velodrome",40,"292249","fe3970",1,2],
 ["Titanio","Titanium",50,"b1bfd0","202737",3,3],
 ["Oro rosa","Rose gold",75,"332527","ffa38d",2,1]]

func livery():
 var i=int(p.livery)-1
 if i<0 or i>=LIVERIES.size() or level()<LIVERIES[i][2]: return []
 return LIVERIES[i]

func choose_livery(id):
 if locked or id<0 or id>LIVERIES.size(): return false
 if id>0 and level()<LIVERIES[id-1][2]: return false
 var previous=p.duplicate(true)
 p.livery=id
 return commit_change(previous)
