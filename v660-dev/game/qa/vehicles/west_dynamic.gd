# Supplemental cameras independent of the street-facing view manifest.
func run(controller):
 process_mode=PROCESS_MODE_ALWAYS
 hub=controller
 t=get_tree()
 dir=OS.get_executable_path().get_base_dir()+"/captures"
 DirAccess.make_dir_recursive_absolute(dir)
 log=FileAccess.open(dir+"/telemetry.jsonl",FileAccess.WRITE)
 for i in 12:await t.process_frame
 await hub.begin(4,0)
 await tick(8)
 hub.ui.hide()
 hub.ride.active=false
 hub.a.walker.hide()
 var rig=Camera3D.new()
 rig.near=.04
 rig.far=1600.
 add_child(rig)
 rig.make_current()
 var source=load("res://v660/west.gd")
 if not source or not source.can_instantiate():
  t.quit(1)
  return
 for r in source.WEST:
  var a=Transform3D(Basis(Vector3.UP,r[4]),Vector3(r[0],r[1],r[2]))
  var L=r[3]
  var dist=maxf(12.,r[6]*1.09)
  for j in 6:
   var p=[[.5,1.633,dist,63.],[-.335,1.55,dist*.897,69.],[1.39,1.707,dist*.76,77.],[.54,1.532,dist*.488,54.],[.275,8.588,dist*.777,67.],[.701,1.59,6.51,57.]][j]
   if j==2 and r[7]==6:p=[1.205,1.768,8.616,76.]
   rig.global_position=a*Vector3(L*p[0],p[1],p[2])
   var target=a*Vector3(L*.5,r[6]*.491 if j<5 else 1.94,.0)
   rig.look_at(target)
   rig.fov=p[3]
   rig.reset_physics_interpolation()
   await shot(str(r[5])+"-"+["front","left","right","detail","control","portal"][j])
 var more=[
  [[221.,9.2,-89.],[191.,13.7,-77.],64.],
  [[228.3,9.12,-67.],[191.,10.4,-61.7],69.],
  [[210.126,8.979,-110.791],[192.4,11.4,-91.4],79.],
  [[245.,24.12,-69.12],[225.,14.4,-35.],57.],
  [[223.071,9.026,-55.19],[229.,10.257,-32.39],69.],
  [[202.316,7.712,-63.674],[182.,8.,-59.],62.]]
 for i in more.size():
  var p=more[i]
  rig.global_position=Vector3(p[0][0],p[0][1],p[0][2])
  rig.look_at(Vector3(p[1][0],p[1][1],p[1][2]))
  rig.fov=p[2]
  rig.reset_physics_interpolation()
  await shot("west_%d"%i)
 var routes=[[175.,-57.88,186.,-60.1],[135.,-49.71,151.,-52.9],[201.94,-63.28,185.7,-60.09],[181.62,-59.25,189.,-60.77],[157.,-54.185,184.,-59.7],[191.,-61.21,200.,-62.89]]
 for k in routes.size():
  var row=routes[k]
  var x=row[0]
  var z=row[1]
  var amount=clampf((x-96.)/78.,0.,1.)
  var y=lerpf(.014596393*x-.026496755*z,-.011364231*x-.022961532*z+7.30742,amount)+.035+1.64
  rig.global_position=Vector3(x,y,z)
  rig.look_at(Vector3(row[2],y+.416,row[3]))
  rig.fov=69.
  rig.reset_physics_interpolation()
  await shot("E1CB-"+["front","left","right","detail","control","portal"][k])
 # Re-create the comparison view and identify every intersecting surface.
 await hub.begin(7,0)
 await tick(8)
 var car=hub.ride.cars[3]
 var original=car.global_transform
 original.origin=Vector3(-549.78,-12.124,245.05)
 rig.global_position=original*Vector3(0.,33.,7.)
 rig.look_at(original*Vector3(0.,0.,-24.))
 rig.fov=72.
 rig.reset_physics_interpolation()
 rig.make_current()
 await shot("road_surface")
 var p=rig.global_position
 for screen in [Vector2(368.,564.),Vector2(224.,852.),Vector2(127.,989.),Vector2(112.,643.),Vector2(1724.,483.)]:
  var v=(rig.global_basis*Vector3((screen.x-960.)/743.246,(540.-screen.y)/743.246,-1.)).normalized()
  for obj in hub.ext.get_parent().find_children("*","MeshInstance3D",true,false):
   if not obj.mesh or not obj.is_visible_in_tree():continue
   var bounds=obj.global_transform*obj.get_aabb()
   if bounds.intersects_ray(p,v)==null:continue
   var t0=obj.global_transform.affine_inverse()
   var local=t0*p
   var dir_local=t0.basis*v
   for i in obj.mesh.get_surface_count():
    var arr=obj.mesh.surface_get_arrays(i)
    var points=arr[Mesh.ARRAY_VERTEX]
    var indices=arr[Mesh.ARRAY_INDEX]
    if indices==null or indices.is_empty():indices=PackedInt32Array(range(points.size()))
    for j in range(0,indices.size(),3):
     var a=points[indices[j]]
     var b=points[indices[j+1]]
     var c=points[indices[j+2]]
     var hit=Geometry3D.ray_intersects_triangle(local,dir_local,a,b,c)
     if hit==null:continue
     print("TRI_HIT ",screen," ",obj.name," ",i," ",obj.global_transform*hit," ",a," ",b," ",c," ",obj.get_active_material(i)," ",arr[Mesh.ARRAY_COLOR][indices[j]] if arr[Mesh.ARRAY_COLOR]!=null else "none")
 log.close()
 t.quit(1 if bad else 0)
