extends SceneTree
# Test the production meshes, not a 2D approximation of the wheel.
const Models = preload("res://v660/models.gd")

func blocked(triangles:PackedVector3Array, eye:Vector3, target:Vector3) -> bool:
 for j in range(0,triangles.size(),3):
  if Geometry3D.segment_intersects_triangle(eye,target,triangles[j],triangles[j+1],triangles[j+2])!=null:
   return true
 return false

func _initialize():
 var errors=0
 for i in Models.TYPES.size():
  var car=Models.car(i)
  var shell=car.get_node("shell")
  var wheel=shell.get_node("steering")
  var eye=Models.cockpit(i)
  var triangles=wheel.transform*wheel.mesh.get_faces()
  Models.occupy(car,true)
  for part in ["Grip0","Grip1","Sleeve0","Sleeve1"]:
   var node=shell.get_node("Motorist/"+part)
   triangles.append_array(node.transform*node.mesh.get_faces())
  var hidden=[]
  for key in ["speed","rpm"]:
   var center=shell.get_node(key).position
   var hits=0
   for mark in 29:
    var theta=PI*(1.249-mark*1.492/28.)
    var tip=center+Vector3(cos(theta),sin(theta),0.)*.058
    if blocked(triangles,eye,tip):hits+=1
   hidden.append(hits)
   if blocked(triangles,eye,center):
    hidden.append("center")
    errors+=1
   if hits>0:errors+=1
  print("DIAL ",i," hidden ",hidden)
  car.free()
 quit(1 if errors else 0)
