extends SceneTree
# Geometry only. A complete frame can still be occluded by the environment.
const Fleet = preload("res://v660/fleet_views.gd")
const Models = preload("res://v660/models.gd")

func _initialize():
 call_deferred("run")

func run():
 var viewport=SubViewport.new()
 root.add_child(viewport)
 var camera=Camera3D.new()
 camera.near=.023
 camera.far=1600.
 var tested=0
 var failed=0
 var clipped=0
 for i in Models.TYPES.size():
  var car=Models.car(i)
  viewport.add_child(car)
  car.add_child(camera)
  var axle=car.get_node("Axle1")
  var rim=axle.get_node("wheel")
  for size in [Vector2i(1280,960),Vector2i(1920,1080)]:
   viewport.size=size
   for slope in [Vector3.ZERO,Vector3(.18,0.,-.12),Vector3(-.18,0.,.12)]:
    car.rotation=slope
    Models.pose(car,0.,0.)
    camera.position=Fleet.wheel_eye(axle)
    camera.look_at(axle.global_position)
    camera.fov=Fleet.WHEEL_FOV
    for angle in [-.61,0.,.61]:
     for travel in [0.,.16]:
      Models.pose(car,travel,angle)
      if not Fleet.wheel_fits(camera,rim):
       print("CLIPPED ",i," ",size," ",slope," ",angle," ",travel)
       failed+=1
      tested+=1
    camera.fov=20.
    if not Fleet.wheel_fits(camera,rim):clipped+=1
  car.remove_child(camera)
  car.free()
 camera.free()
 viewport.free()
 print("WHEEL poses=",tested," failed=",failed," negative_controls=",clipped)
 quit(0 if tested==288 and failed==0 and clipped==48 else 1)
