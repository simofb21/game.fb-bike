extends Control
# Instrument panel drawn at viewport resolution, independent of 3D quality.
const GREEN=Color("befb36")
const STEEL=Color("81949d")
var font: Font
var peak=0.
var sweep=0.
var progress=0.
func _ready():
 var tween=create_tween()
 tween.tween_method(animate,0.,1.,.84).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
func animate(f):
 sweep=f
 queue_redraw()
func arc_at(v):
 return Vector2.from_angle(deg_to_rad(143.+v*254.))
func _draw():
 for i in 190:
  var fade=1.-smoothstep(115.,189.,i)
  draw_rect(Rect2(i*4,0,4,720),Color(.026,.043,.057,fade*.98))
 var c=Vector2(214,294)
 var value=clampf(peak/100.*sweep,0.,1.)
 # Brushed rim, recessed face and the reflection on the upper edge.
 draw_circle(c+Vector2(0,6),178,Color("00000080"),true,-1,true)
 for r in [ [177,"49545d"],[176,"141b22"],[171,"65727a"],[169,"202a32"],[166,"0a1015"],[125,"243039"],[124,"101920"] ]:
  draw_circle(c,r[0],Color(r[1]),true,-1,true)
 for i in 96:
  var a=PI+i*PI/96.
  draw_arc(c,172,a,a+PI/96.,3,Color(.9,.95,1.,.62*pow(sin(a)*sin(a),4)),2.,true)
 for i in 101:
  var v=i/100.
  var d=arc_at(v)
  var col=GREEN if v<=value else (Color("ff6841") if i>=85 else STEEL)
  draw_line(c+d*161,c+d*(144 if i%10==0 else (149 if i%5==0 else 154)),col,3. if i%5==0 else 1.5,true)
  if i%10==0:
   draw_string(font,c+d*127+Vector2(-20,6),str(i),HORIZONTAL_ALIGNMENT_CENTER,40,17,Color("e3eaf0"))
 var arrow=arc_at(value)
 var point=c+arrow*154
 var cross=arrow.orthogonal()
 draw_colored_polygon(PackedVector2Array([point+arrow*10,point-arrow*14+cross*5,point-arrow*14-cross*5]),GREEN)
 draw_rect(Rect2(123,394,182,44),Color("060c10"))
 draw_rect(Rect2(123,394,182,44),Color("38454e"),false,1.)
 draw_line(Vector2(47,474),Vector2(604,474),Color("35444f"),1.)
 draw_rect(Rect2(47,546,557,8),Color("33404a"))
 draw_rect(Rect2(47,546,557*progress*sweep,8),GREEN)
