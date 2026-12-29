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
 var seen={}
 for object in hub.ext.get_parent().find_children("*","MeshInstance3D",true,false):
  if not object.mesh:continue
  var tags=[]
  for i in object.mesh.get_surface_count():
   var mat=object.mesh.surface_get_material(i)
   if mat:tags.append(mat.resource_name)
  var desc=(str(object.name)+" "+str(tags)).to_lower()
  for word in ["linden","tree","bark","lea","spruc","fir","folia","pine","twig","branch","krzew","evergreen","ornament","lights"]:
   if desc.contains(word):
    var parent=object.get_parent().name
    if not seen.has(word):seen[word]=0
    if seen[word]<13:print("TREE_TOP ",object.get_path()," ",tags," ",object.global_position," ",object.get_aabb()," ",object.visible)
    seen[word]+=1
    break
 print("TREE_ALL ",seen)
 var source=load("res://v660/south.gd")
 if not source or not source.can_instantiate():
  t.quit(1)
  return
 for r in source.MORE:
  var a=Transform3D(Basis(Vector3.UP,r[4]),Vector3(r[0],r[1],r[2]))
  var L=r[3]
  var dist=maxf(12.,r[6]*1.09)
  for j in 6:
   var p=[[.5,1.633,dist,63.],[-.335,1.55,dist*.897,69.],[1.39,1.707,dist*.76,77.],[.54,1.532,dist*.488,54.],[.275,8.588,dist*.777,67.],[.701,1.59,6.51,57.]][j]
   if j==0 and r[7]==24:p[2]=22.
   if r[7]==24 and j==1:p=[-.093,1.58,5.971,82.]
   if r[7]==12 and j==1:p=[-.051,1.58,5.523,87.]
   if r[7]==12 and j==4:p=[.497,14.835,12.673,64.]
   if r[7]==22 and j==0:p=[.318,1.68,13.835,67.]
   if r[7]==22 and j==2:p=[.905,1.65,7.36,88.]
   if r[7]==22 and j==4:p=[.127,9.816,14.334,61.]
   if r[7]==9 and j in [0,4]:p=[.501,3.126 if j==0 else 13.77,17.937,67.]
   if r[7]==8 and j==4:p=[.421,17.306,19.254,66.]
   rig.global_position=a*Vector3(L*p[0],p[1],p[2])
   var target=a*Vector3(L*.5,r[6]*(.587 if r[7]==9 else .491) if j<5 else 1.94,.0)
   rig.look_at(target)
   rig.fov=p[3]
   rig.reset_physics_interpolation()
   await shot(str(r[5])+"-"+["front","left","right","detail","control","portal"][j])
 var more=[
  [[221.,9.2,-89.],[196.,13.7,-110.],64.],
  [[223.,9.12,-94.],[215.,10.4,-121.7],69.],
  [[180.126,9.133,-101.791],[199.4,11.4,-115.4],79.],
  [[176.1,9.13,-116.16],[185.21,13.07,-116.4],77.],
  [[257.,30.12,-79.12],[250.,14.4,-37.],57.],
  [[254.071,8.026,-65.19],[266.,10.257,-46.39],69.],
  [[263.316,7.712,-68.674],[284.,9.,-56.],62.],
  [[301.146,6.915,-67.683],[297.465,9.437,-58.527],79.],
  [[298.193,6.954,-72.147],[305.357,9.347,-66.486],84.],
  [[299.825,7.145,-65.373],[304.364,8.925,-58.312],87.],
  [[310.744,7.237,-75.627],[314.026,9.34,-69.314],81.],
  [[319.381,7.417,-78.588],[324.526,10.36,-72.497],87.],
  [[329.583,7.303,-79.577],[312.521,8.926,-68.615],67.],
  [[302.217,7.035,-71.946],[305.317,9.115,-66.428],79.],
  [[329.433,7.303,-79.577],[334.581,9.446,-75.604],85.],
  [[328.721,7.123,-81.431],[321.684,12.284,-83.703],82.],
  [[318.388,7.431,-74.141],[313.617,12.154,-78.807],92.],
  [[327.684,7.196,-87.015],[320.957,11.263,-85.531],91.]]
 for i in more.size():
  var p=more[i]
  rig.global_position=Vector3(p[0][0],p[0][1],p[0][2])
  rig.look_at(Vector3(p[1][0],p[1][1],p[1][2]))
  rig.fov=p[2]
  rig.reset_physics_interpolation()
  await shot("south_%d"%i)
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
 for screen in [Vector2(368.,564.),Vector2(224.,852.),Vector2(127.,989.),Vector2(112.,643.),Vector2(139.,634.),Vector2(151.,631.),Vector2(145.,633.),Vector2(1724.,483.)]:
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
