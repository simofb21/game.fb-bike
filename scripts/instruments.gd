extends Control
# Instrument panel drawn at viewport resolution, independent of 3D quality.
var peak=0.
var sweep=0.
var progress=0.
func _ready():
 var tween=create_tween()
 tween.tween_method(animate,0.,1.,.84).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT)
func animate(f):
 sweep=f
 queue_redraw()
func _draw():
 for i in 180:
  var fade=1.-smoothstep(100.,179.,i)
  draw_rect(Rect2(i*4,0,4,720),Color(.033,.06,.10,fade*.99))
 draw_rect(Rect2(48,531,470,6),Color("314255"))
 draw_rect(Rect2(48,531,470*progress*sweep,6),Color("60edac"))
