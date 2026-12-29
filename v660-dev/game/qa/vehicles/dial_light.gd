extends SceneTree
# Inspect actual dial meshes, including the red range and numeric labels.
const Models = preload("res://v660/models.gd")

func _initialize():
 var ticks=0
 var labels=0
 for i in Models.TYPES.size():
  var car=Models.car(i)
  var mesh=car.get_node("shell/interior").mesh
  var white=PackedVector3Array()
  var red=PackedVector3Array()
  for j in mesh.get_surface_count():
   var mat=mesh.surface_get_material(j)
   if not mat is StandardMaterial3D or not mat.emission_enabled:continue
   if mat.emission_energy_multiplier<.1 or mat.emission_energy_multiplier>.6:continue
   var points=mesh.surface_get_arrays(j)[Mesh.ARRAY_VERTEX]
   if mat.emission.r>.8 and mat.emission.g<.2:red.append_array(points)
   elif mat.emission.r>.7 and mat.emission.g>.7 and mat.emission.b>.7:white.append_array(points)
  for side in [-1.,1.]:
   var center=Models.cluster(i,side)+Vector3.BACK*.045
   for mark in 29:
    var angle=PI*(1.249-mark*1.492/28.)
    var direction=Vector3(cos(angle),sin(angle),0.)
    var ink=red if mark>=25 else white
    if near_point(ink,center+direction*.061,.002):ticks+=1
    if mark%4==0 and near_point(white,center+direction*.039,.006):labels+=1
  car.free()
 print("DIAL ticks=",ticks," labels=",labels)
 quit(0 if ticks==464 and labels==128 else 1)

func near_point(points:PackedVector3Array,target:Vector3,radius:float)->bool:
 for p in points:
  if p.distance_squared_to(target)<radius*radius:return true
 return false
