extends SceneTree
# Test the production meshes, not a 2D approximation of the wheel.
const Models = preload("res://v660/models.gd")

static func blocked(triangles:PackedVector3Array, eye:Vector3, target:Vector3) -> bool:
 for j in range(0,triangles.size(),3):
  if Geometry3D.segment_intersects_triangle(eye,target,triangles[j],triangles[j+1],triangles[j+2])!=null:
   return true
 return false

# Sample both directions up to the low-speed steering limit in mobility.gd.
const ANGLES = [-.61, -.45, -.30, -.15, 0., .15, .30, .45, .61]

static func check_pose(car:Node3D, eye:Vector3, angle:float) -> int:
 Models.pose(car,0.,angle)
 var shell=car.get_node("shell")
 var wheel=shell.get_node("steering")
 var triangles=wheel.transform*wheel.mesh.get_faces()
 var driver=shell.get_node("Motorist")
 for part in ["Grip0","Grip1","Sleeve0","Sleeve1"]:
  var node=driver.get_node(part)
  triangles.append_array((driver.transform*node.transform)*node.mesh.get_faces())
 var hits=0
 for key in ["speed","rpm"]:
  var center=shell.get_node(key).position
  if blocked(triangles,eye,center):hits+=1
  for mark in 29:
   var theta=PI*(1.249-mark*1.492/28.)
   var tip=center+Vector3(cos(theta),sin(theta),0.)*.058
   if blocked(triangles,eye,tip):hits+=1
 return hits

static func verify() -> int:
 var errors=0
 var poses=0
 for i in Models.TYPES.size():
  var car=Models.car(i)
  Models.occupy(car,true)
  for angle in ANGLES:
   var hits=check_pose(car,Models.cockpit(i),angle)
   if hits:
    print("BLOCKED car=",i," steer=",angle," rays=",hits)
    errors+=hits
   poses+=1
  car.free()
 print("DIAL poses=",poses," blocked=",errors)
 return 1 if errors or poses!=72 else 0

func _initialize():
 quit(verify())
