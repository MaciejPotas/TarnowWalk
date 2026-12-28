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
 var stone=a.detail.stonework
 var relief=stone.palace_brackets
 check(relief.is_visible_in_tree() and relief.mesh.get_surface_count()==1,"D658 carved spandrels in one draw")
 check(relief.mesh.surface_get_material(0).shader.get_shader_uniform_list().size()==1,"D658 grain shader compiled")
 var vertices=stone.PALACE.affine_inverse()*relief.global_transform*relief.mesh.get_faces()
 var facade=stone.PALACE.affine_inverse()*stone.detail.global_transform*stone.detail.mesh.get_faces()
 for x in [13.628,16.804,20.149,23.58]:
  var filled=true
  for j in range(1,5):
   if depth(facade,x,.934+.332*j)<.136:filled=false
  check(filled,"Mortar behind the courses on pier "+str(x))
 var solid=true
 for x in [13.628,16.804,20.149,23.58]:
  var cap=depth(vertices,x,4.157)
  var stem=depth(vertices,x,3.376)
  var foot=depth(vertices,x,2.77)
  if cap<.5 or stem<.30 or foot<.234:solid=false
  for side in [-1.,1.]:
   if depth(vertices,x+.111*side,3.464)<.286:solid=false
   if depth(vertices,x+.366*side,3.359)>.15:solid=false
 check(solid,"Four returned caps, pairs of leaves, hanging pendants and bare stone either side")
 var clear=true
 for arch in [[15.257,.964,2.719],[18.49,1.106,2.558],[21.779,1.078,2.586]]:
  for j in 17:
   var theta=PI*(j+.5)/17.
   var x=arch[0]+cos(theta)*(arch[1]-.01)
   var y=arch[2]+sin(theta)*(arch[1]-.01)
   if depth(vertices,x,y)>.0:clear=false
 check(clear,"All three arch openings remain clear")
 check(depth(facade,16.284,2.669)>.15 and depth(facade,14.18,2.684)>.15,"Stone closes both bright jamb ends at ATM")
 var rooted=true
 for end in [14.14,16.375]:
  for level in [2.59,2.66,2.71,2.74]:
   if depth(facade,end,level)<.156:rooted=false
 check(rooted,"ATM spring stones reach the impost with the same face")
 var gate=true
 for x in [34.353,36.654]:
  if depth(facade,x,3.027)<.108:gate=false
 for i in range(1,14):
  var angle=i*PI/14.
  if depth(facade,35.5055+1.273*cos(angle),1.868+1.273*sin(angle))<.142:gate=false
 check(gate,"Dark spandrels and continuous stone on the carriage gate")
 check(depth(facade,35.35,1.379)<-.12 and depth(facade,35.77,2.854)<-.1,"Recessed oak within the arch")
 var reveals=true
 for y in [5.519,6.269,6.99,9.491,10.655]:
  if depth(facade,27.816,y)<.041 or depth(facade,28.021,y)>.0:reveals=false
  if depth(facade,28.733,y)<.041 or depth(facade,28.568,y)>.0:reveals=false
 check(reveals,"Limestone return reaches both lantern windows without blocking glazing")
 check(stone.d658_aligned!=null and stone.d658_wall.mesh==stone.d658_aligned,"Lantern bay trim active")
 for layer in [8,9]:
  var before=stone.d658_before.surface_get_arrays(layer)[Mesh.ARRAY_VERTEX]
  var after=stone.d658_wall.mesh.surface_get_arrays(layer)[Mesh.ARRAY_VERTEX]
  var aligned=true
  var moved=0
  var to_bay=stone.PALACE.affine_inverse()*stone.d658_wall.global_transform
  for i in before.size():
   if before[i]==after[i]:continue
   var prior=to_bay*before[i]
   var shift=to_bay*after[i]-prior
   if prior.x<27.36 or prior.x>28.8 or absf(shift.x-.216)>.002:aligned=false
   moved+=1
  check(aligned and moved>0,"Front and return aligned on surface %d"%layer)
 var joints=true
 for arch in [[15.257,.964,2.719],[18.49,1.106,2.558],[21.779,1.078,2.586]]:
  for k in range(1,15):
   var theta=PI*(k+.004)/15.
   if depth(vertices,arch[0]+cos(theta)*(arch[1]+.114),arch[2]+sin(theta)*(arch[1]+.114))<.14:
    joints=false
 check(joints,"Dark mortar beyond all bright archived joints")
 check(depth(vertices,15.257,3.97)>.25 and depth(vertices,21.779,3.97)>.25,"Flutes on exposed keys")
 a.study.apply_stage(a,false)
 check(stone.d658_wall.mesh==stone.d658_before,"F9 restores D658 facade")
 check(not relief.is_visible_in_tree(),"F9 hides all D658 spandrel additions")
 a.study.apply_stage(a,true)
 check(relief==stone.palace_brackets and relief.is_visible_in_tree(),"F9 restores the same geometry")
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
