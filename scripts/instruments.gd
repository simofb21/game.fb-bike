extends Control
# Instrument panel drawn at viewport resolution, independent of 3D quality.
const GREEN=Color("befb36")
const STEEL=Color("81949d")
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
 for i in 164:
  var fade=1.-smoothstep(68.,163.,i)
  draw_rect(Rect2(i*4,0,4,720),Color(.019,.032,.05,fade*.96))
 var c=Vector2(224,307)
 var font=ThemeDB.fallback_font
 var value=peak/100.*sweep
 for ring in 6:
  draw_arc(c,174-ring,deg_to_rad(143),deg_to_rad(397),144,Color("263743").lightened(.024*ring),1.25,true)
 draw_circle(c,161,Color("0d141cf5"))
 draw_circle(c,118,Color("080e16"))
 draw_arc(c,118,0,TAU,128,Color("253442"),1.4,true)
 for i in 101:
  var v=i/100.
  var d=arc_at(v)
  var col=GREEN if v<=value else (Color("ff6841") if i>=85 else Color("51636d"))
  draw_line(c+d*156,c+d*167,col,4.,true)
  if i%2==0:
   draw_line(c+d*151,c+d*(137 if i%10==0 else 145),Color.WHITE if i%10==0 else STEEL,2.,true)
  if i%10==0:
   draw_string(font,c+d*126+Vector2(-20,6),str(i),HORIZONTAL_ALIGNMENT_CENTER,40,15,Color("c9d5de"))
 var arrow=arc_at(value)
 var point=c+arrow*157
 var cross=arrow.orthogonal()
 draw_colored_polygon(PackedVector2Array([point+arrow*10,point-arrow*35+cross*5,point-arrow*35-cross*5]),GREEN)
 draw_line(Vector2(50,462),Vector2(540,462),Color("35444f"),1.)
 for i in 49:
  draw_rect(Rect2(50+i*10,554,8,7),GREEN if i<49*progress*sweep else Color("30404a"))
