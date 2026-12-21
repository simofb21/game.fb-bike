extends RefCounted
const R=preload("res://data/rules.gd")
const PATH="user://profile.json"
const DEFAULT={"version":2,"collected":0,"last_coins":0,"coins":0,"total":0,"time":0,"best":0,"peak":0,"runs":0,"powers":0,"owned":[],"awards":[],"equip":[0,0,0,0,0],"look":[1,1,0,0,0,1,1],"settings":[0,1,7,3,7,1],"first":true}
var p=DEFAULT.duplicate(true)
var error=false
var locked=false
func read_save():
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
  if k!="version" and typeof(DEFAULT[k])==TYPE_INT and typeof(v)==TYPE_FLOAT and v>=0 and v<1e15: p[k]=int(v) if k in ["runs","coins","powers","collected","last_coins"] else v
  elif typeof(v)==TYPE_BOOL and k=="first": p.first=v
  elif typeof(v)==TYPE_ARRAY and typeof(DEFAULT[k])==TYPE_ARRAY:
   if k in ["owned","awards"]:
    for id in v:
     if typeof(id)==TYPE_STRING: p[k].append(id)
   elif v.size()==DEFAULT[k].size():
    var limits={"look":[5,3,4,4,3,3,3],"settings":[2,3,11,11,11,2],"equip":[10,5,6,5,20]}
    for i in v.size():
     if typeof(v[i])==TYPE_FLOAT and v[i]>=0 and v[i]<limits[k][i]: p[k][i]=int(v[i])
 for i in 5:
  if not owned(i,p.equip[i]): p.equip[i]=0
 if raw.get("version",1)==1:
  # Recover pickups from the old ledger, excluding achievement rewards.
  var earned=p.coins
  for c in R.PRICES.size():
   for i in R.PRICES[c].size():
    if R.PRICES[c][i]>0 and owned(c,i): earned+=R.PRICES[c][i]
  for km in R.MILE:
   if str(km)+" km" in p.awards: earned-=100
  p.collected=maxi(0,earned)
func save():
 if locked: return
 var f=FileAccess.open(PATH+".tmp",FileAccess.WRITE)
 error=f==null
 if error: return
 f.store_string(JSON.stringify(p))
 f.close()
 error=DirAccess.rename_absolute(PATH+".tmp",PATH)!=OK
func owned(c,i):
 return i==0 or ("%d-%d"%[c,i]) in p.owned or (R.PRICES[c][i]<0 and p.total>=-1000*R.PRICES[c][i])
func choose(c,i):
 var cost=R.PRICES[c][i]
 if not owned(c,i):
  if cost<0 or cost>p.coins: return false
  p.coins-=cost
  p.owned.append("%d-%d"%[c,i])
 p.equip[c]=i
 save()
 return true
func finish(r):
 var news=[]
 p.runs+=1
 p.total+=r.meters
 p.time+=r.time
 p.coins+=r.coins
 p.collected+=r.coins
 p.last_coins=r.coins
 p.best=maxf(p.best,r.meters)
 p.peak=maxf(p.peak,r.peak)
 p.powers+=r.bonuses
 for km in R.MILE:
  var id=str(km)+" km"
  if p.total>=1000*km and not p.awards.has(id):
   p.awards.append(id)
   p.coins+=100
   news.append(id+"  +100 FB")
   if km in [1,5,10]: news.append(R.NAMES[4][R.PRICES[4].find(-km)])
 save()
 return news
