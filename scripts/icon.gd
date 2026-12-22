extends Control
var id
var ink
func line(points):
 var poly=PackedVector2Array()
 for i in range(0,points.size(),2): poly.append(Vector2(points[i],points[i+1]))
 draw_polyline(poly,ink,1.9,true)
func ring(x,y,r):
 draw_arc(Vector2(x,y),r,0,TAU,32,ink,1.8,true)
func _draw():
 draw_set_transform(Vector2.ZERO,0,size/32.)
 match id:
  "bike":
   ring(7,21,5.5)
   ring(25,21,5.5)
   line([7,21,12,11,22,11,16,21,7,21,12,11,16,21])
   line([25,21,21,6,26,6])
   line([9,8,15,8])
  "cart":
   line([3,5,7,5,11,21,26,21,29,10,9,10])
   ring(13,26,2)
   ring(24,26,2)
  "user":
   ring(16,10,6)
   line([5,28,6,23,10,20,16,19,22,20,26,23,27,28])
  "chart":
   line([4,5,4,27,29,27])
   for i in 3: line([10+i*7,23,10+i*7,16-i*6])
  "cup":
   line([9,5,23,5,22,15,19,19,16,20,13,19,10,15,9,5])
   line([9,8,4,8,5,13,11,16])
   line([23,8,28,8,27,13,21,16])
   line([16,20,16,26,10,27,22,27])
  "tune":
   for i in 3:
    var x=[10,22,14][i]
    var y=7+9*i
    line([3,y,x-3,y])
    ring(x,y,3)
    line([x+3,y,29,y])
  "wheel":
   ring(16,16,13)
   ring(16,16,10)
   for i in 4:
    var v=Vector2(10,0).rotated(i*PI/4)
    line([16-v.x,16-v.y,16+v.x,16+v.y])
  "shoe":
   line([4,10,10,13,16,9,21,16,28,19,29,24,3,24,4,10])
   line([4,21,28,21])
   line([19,13,15,16])
  "glasses":
   line([2,10,6,9,16,10,26,9,30,10,28,21,24,23,19,23,16,16,13,23,8,23,4,21,2,10])
   line([3,13,16,14,29,13])
  "helmet":
   line([2,18,6,10,14,7,22,8,28,13,30,18,8,18,9,24,5,24,2,18])
   line([10,14,16,11,22,12])
  "kit": line([10,5,14,8,18,8,22,5,30,10,27,16,23,14,23,28,9,28,9,14,5,16,2,10,10,5])
  "play": draw_colored_polygon(PackedVector2Array([Vector2(8,4),Vector2(28,16),Vector2(8,28)]),ink)
  "coin":
   ring(16,16,13)
   line([12,23,16,10,23,10])
   line([11,16,20,16])
  "left": line([20,6,10,16,20,26])
  "right": line([12,6,22,16,12,26])
  "check": line([4,16,13,25,28,7])
  "rotate":
   draw_arc(Vector2(16,16),10,-PI*.92,PI*.78,32,ink,2,true)
   line([4,5,6,14,14,10])
  "pause":
   line([11,6,11,26])
   line([21,6,21,26])
