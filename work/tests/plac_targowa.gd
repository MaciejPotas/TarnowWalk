extends SceneTree
var failures=0
func check(ok,msg):
 print("PASS " if ok else "FAIL ",msg)
 if not ok:failures+=1
func _initialize():call_deferred("run")
func run():
 change_scene_to_file("res://world/walk.tscn")
 for i in 12:await process_frame
 var a=current_scene.get_node("CityLife").environment
 a.study.prepare(a)
 a.study.apply_stage(a,true)
 var c=a.detail.frames
 print(c.mullions," ",c.lintels)
 check(c.fitted!=null,"twelve oak frames")
 if not c.fitted:quit(1);return
 var glass=c.original.surface_get_arrays(12)[0]
 var facade=c.node.get_active_material(1)
 var trim=a.detail.stonework.targowa_trim
 check(trim.is_visible_in_tree() and trim.mesh.get_surface_count()==1,"DC6D limestone in a single batch")
 check(trim.mesh.surface_get_material(0).shader.get_shader_uniform_list().size()==1,"Limestone shading compiled")
 var vertices=c.TARGOWA.affine_inverse()*trim.global_transform*trim.mesh.get_faces()
 var clear=true
 var carved=true
 for x in [1.811,4.537,7.35,10.322,13.153,15.808]:
  for y in [8.82,13.68]:
   for d in [-.76,.76]:
    if depth(vertices,x+d,y)>-.28:clear=false
  # Frieze centre, outer reveal and carved stone console.
  if depth(vertices,x,10.56)<.235 or depth(vertices,x+.864,8.69)<.181 or depth(vertices,x-.942,10.63)<.319:carved=false
 check(clear,"Light reaches both leaves of every glazed opening")
 check(carved,"Six raised friezes and their consoles over original stone")
 check(depth(vertices,1.811,10.91)>.39 and depth(vertices,1.811,11.154)<0.,"Straight cap beside palace")
 check(depth(vertices,4.537,11.254)>.35,"Fifth bay triangular peak")
 # At 77 cm off the centre the sloping rake has already ended, but
 # the same point on the curved hood still lies inside its outer lip.
 check(depth(vertices,4.537+.77,11.111)<0. and depth(vertices,7.35+.77,11.111)>.17,"Segmental and triangular silhouettes differ")
 # A continuous clear strip separates the folded heads from all console
 # heels. Check the actual triangles, including the hidden rear corners.
 var clean=true
 for i in range(0,vertices.size(),3):
  var low=minf(vertices[i].y,minf(vertices[i+1].y,vertices[i+2].y))
  var high=maxf(vertices[i].y,maxf(vertices[i+1].y,vertices[i+2].y))
  if low<11.540 and high>11.302:clean=false
 check(clean,"Clear separation across the full width of all six hoods")
 var pairs=true
 for x in [1.811,4.537,7.35,10.322,13.153,15.808]:
  for side in [-1.,1.]:
   if depth(vertices,x+side*.755,11.659)<.12:pairs=false
  if depth(vertices,x,11.658)>.0 or depth(vertices,x,11.837)<.21:pairs=false
 check(pairs,"Paired consoles under the rolled stone course, clear centreline")
 a.study.apply_stage(a,false)
 var previous=c.node.get_active_material(10)
 for j in 2:
  a.study.apply_stage(a,true)
  check(c.node.mesh==c.fitted and c.node.get_active_material(10)==c.finish,"joinery enabled")
  check(c.node.get_active_material(1)==facade,"facade retained")
  check(c.node.mesh.surface_get_arrays(12)[0]==glass,"glass retained")
  var p=c.TARGOWA.affine_inverse()*c.node.global_transform*c.node.mesh.surface_get_arrays(10)[0]
  var continuous=true
  for v in p:
   var y=v.y-(12.22 if v.y>11. else 7.104)
   if y>2.36 and y<3.048:continuous=false
  check(continuous,"continuous top lights")
  a.study.apply_stage(a,false)
  check(c.node.mesh==c.original and c.node.get_active_material(10)==previous,"F9 restores frame")
  check(not trim.is_visible_in_tree(),"F9 hides raised ornament")
 quit(1 if failures else 0)

func depth(vertices:PackedVector3Array,x:float,y:float)->float:
 var start=Vector3(x,y,.59)
 var end=Vector3(x,y,-.28)
 for i in range(0,vertices.size(),3):
  var a=vertices[i]
  var b=vertices[i+1]
  var c=vertices[i+2]
  if x<minf(a.x,minf(b.x,c.x)) or x>maxf(a.x,maxf(b.x,c.x)):continue
  var hit=Geometry3D.segment_intersects_triangle(start,end,a,b,c)
  if hit!=null:end.z=hit.z
 return end.z
