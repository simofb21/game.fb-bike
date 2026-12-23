extends Node
const RATE=22050
var voices={}
var settings
var ready_audio=false
var timer=0.
var beat=0
var prev=-1
func setup(s):
 var baked=FileAccess.open("res://assets/web-audio.bin",FileAccess.READ) if OS.has_feature("web") else null
 settings=s
 for id in ["road","wind","motor","chain","free","ui","cash","impact","tired","bonus","note"]:
  var player=AudioStreamPlayer.new()
  add_child(player)
  voices[id]=player
  var wav=AudioStreamWAV.new()
  wav.mix_rate=RATE
  wav.format=AudioStreamWAV.FORMAT_16_BITS
  var loop=id in ["road","wind","motor","chain","free"]
  var length=RATE if loop else int(RATE*.46)
  if baked:
   wav.data=baked.get_var()
  else:
   var bytes=PackedByteArray()
   bytes.resize(length*2)
   var filter=0.
   var rng=RandomNumberGenerator.new()
   rng.seed=673
   for i in length:
    var t=i/float(RATE)
    var noise=rng.randf_range(-1,1)
    filter=lerpf(filter,noise,.063)
    var v=0.
    match id:
     "wind": v=filter
     "road": v=noise*.17+filter*.56
     "motor": v=.22*sin(91*TAU*t+sin(25*TAU*t))+.1*sin(182*TAU*t)
     "chain","free": v=noise*.34*exp(-9*fmod(t*(23 if id=="chain" else 52),1))
     "cash": v=sin(TAU*t*(980 if t<.064 else 1470))*exp(-10*t)
     "bonus": v=sin(TAU*t*(370+790*t))*sin(t*6.8)*.55
     "ui": v=sin(TAU*t*710)*exp(-55*t)
     "impact": v=(noise+sin(TAU*74*t))*.48*exp(-9*t)
     "tired": v=filter*3*sin(t*7)
     "note": v=(sin(TAU*220*t)+.32*sin(TAU*440*t))*.56*exp(-7*t)
    bytes.encode_s16(i*2,int(clampf(v,-1,1)*30000))
   wav.data=bytes
  if loop:
   wav.loop_mode=AudioStreamWAV.LOOP_FORWARD
   wav.loop_end=length
  player.stream=wav
func effect(id,vol=.32,pitch=1.):
 if not ready_audio: return
 var voice=voices[id]
 voice.volume_db=linear_to_db(maxf(.00001,vol*settings[2]*settings[4]*.01))
 voice.pitch_scale=pitch
 voice.play()
func click():
 ready_audio=true
 effect("ui",.17)
func update(dt,r,playing):
 if not ready_audio:
  r.events.clear()
  return
 timer-=dt
 if timer<=0:
  timer=.32
  beat=(beat+1)%16
  var n=voices.note
  n.volume_db=linear_to_db(maxf(.00001,settings[2]*settings[3]*.002))
  n.pitch_scale=pow(2.,[0,7,12,15,7,10,12,7,-5,2,7,10,-3,4,9,4][beat]/12.)
  n.play()
  if playing and r.energy<22 and beat%4==0: effect("tired",.49)
 var near=0.
 if playing:
  for o in r.items:
   if o.k in [2,3,4,5,6]: near=maxf(near,1-absf(r.depth(o))/30)
  for event in r.events:
   if event==-2: effect("impact",.38,.63)
   elif event<0: effect("cash",.24)
   else: effect("bonus",.4,.85+event*.16)
  r.events.clear()
 var fast=r.speed/60.
 var free=r.watts<20.
 for id in ["road","wind","motor","chain","free"]:
  var v=voices[id]
  if not playing:
   if v.playing: v.stop()
   continue
  var intensity={"road":.23 if r.height<.1 else 0.,"wind":fast*.59,"motor":near*.61,"chain":0. if free else .22,"free":.31 if free else 0.}
  v.volume_db=linear_to_db(maxf(.00001,intensity[id]*settings[2]*settings[4]*.01))
  v.pitch_scale=.64+.54*fast
  if not v.playing: v.play()
