extends Control
# Instrument panel drawn at viewport resolution, independent of 3D quality.
var track=Color.WHITE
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
 draw_rect(Rect2(48,531,470,6),track)
 draw_rect(Rect2(48,531,470*progress*sweep,6),Color("0e9f6e"))
