extends SceneTree
func _initialize():call_deferred("run")
func run():
 var w=load("res://world/walk.tscn").instantiate()
 root.add_child(w)
 for i in 12:await physics_frame
 var a=Vector3(-99.05162993,0,62.128639985)
 var u=Vector3(-23.42,0,13.38).normalized()
 var n=Vector3(-u.z,0,u.x)
 # n points toward street in game coordinates? derive n=(u.z?):
 n=Vector3(-.496059,0,-.868289)
 var space=w.get_world_3d().direct_space_state
 for x in [-2.4,-.78,0.,.78,2.4]:
  for y in [-1.4,-.4]:
   var start=a+x*u+n*.8+Vector3.UP*y
   var finish=a+x*u-n*13.8+Vector3.UP*y
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(start,finish,1))
   print("x=",x," y=",y," hit=",hit.get("position")," ",hit.collider.name if not hit.is_empty() else "CLEAR")
   if abs(x)<1. and not hit.is_empty():quit(2);return
   if abs(x)>2. and hit.is_empty():quit(3);return
 var cap=CapsuleShape3D.new()
 cap.radius=.32
 cap.height=1.69
 for x in [-2.4,-.54,0.,.54,2.4]:
  var q=PhysicsShapeQueryParameters3D.new()
  q.shape=cap
  q.collision_mask=1
  q.transform=Transform3D(Basis.IDENTITY,a+x*u+n*.8+Vector3.UP*(-1.88))
  q.motion=-n*14.60+Vector3.UP*.205
  var result=space.cast_motion(q)
  print("capsule x=",x," safe/unsafe fraction=",result)
  if abs(x)<1. and result[0]<.999:quit(4);return
  if abs(x)>2. and result[0]>.999:quit(5);return
 for d in [1.0,4.0,8.0,12.0]:
  var p=a-n*d
  var floor=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*(-.3),p+Vector3.UP*(-3.6),1))
  print("grade at depth ",d," ",floor.get("position")," ",floor.collider.name if not floor.is_empty() else "MISS")
  if floor.is_empty():quit(6);return
 quit()
