extends SceneTree
var fails=0
func _initialize():call_deferred("run")
func check(ok,msg):
 print("PASS " if ok else "FAIL ",msg)
 if not ok:fails+=1
func press(a,keycode):
 var key=InputEventKey.new()
 key.keycode=keycode
 key.pressed=true
 a._unhandled_key_input(key)
func run():
 change_scene_to_file("res://world/walk.tscn")
 for i in 8:await process_frame
 var a=current_scene.get_node("CityLife").environment
 a.study.prepare(a)
 a.study.apply_stage(a,true)
 var c=a.detail.cathedral_corner
 var path=OS.get_environment("TW_K4_CANDIDATE")
 if path:
  c.enable(false)
  c=load(path).new()
  c.setup(current_scene,a.window_nodes[0])
  c.enable(true)
  c.light(1.,.75)
  a.detail.cathedral_corner=c
 check(c.source.mesh==c.fitted and c.windows.mesh==c.adjusted,"Fitted mesh and rooms selected")
 check(c.source.get_active_material(0).shader.get_shader_uniform_list().size()==2,"Plaster compiled")
 check(c.shell.get_surface_count()==c.fitted.get_surface_count(),"Original surface count")
 check(c.reveal_material.shader.get_shader_uniform_list().size()==2,"Entrance threshold and vault material compiled")
 check(c.reveal_material.get_shader_parameter("mineral")!=null,"Interior return reuses stucco grain")
 var src=c.rooms.surface_get_arrays(0)
 var dst=c.adjusted.surface_get_arrays(0)
 check(src[Mesh.ARRAY_TEX_UV2]==dst[Mesh.ARRAY_TEX_UV2] and src[Mesh.ARRAY_INDEX]==dst[Mesh.ARRAY_INDEX] and src[Mesh.ARRAY_TEX_UV]==dst[Mesh.ARRAY_TEX_UV],"All room IDs, UV and indices preserved")
 print("Room changes ",c.moved_panes)
 var test={}
 var local=c.SHORT.affine_inverse()*c.windows.global_transform
 for k in dst[Mesh.ARRAY_VERTEX].size():
  var v=local*dst[Mesh.ARRAY_VERTEX][k]
  var pos=Vector2i(dst[Mesh.ARRAY_TEX_UV2][k]*256.)
  if not test.has(pos):test[pos]=AABB(v,Vector3.ZERO)
  test[pos]=test[pos].expand(v)
 var dd=test[Vector2i(197,1)]
 check(absf(dd.position.z+1.10)<.002 and absf(dd.position.y-2.617)<.002,"Door recessed 1.10 m "+str(dd))
 for id in [196,198]:
  var pane=test[Vector2i(id,1)]
  check(absf(pane.position.y-2.824)<.002 and absf(pane.position.z+.176)<.002,"Raised display "+str(pane))
 # Three adjacent openings share the Efes dining room. Register rays
 # on the actual plane of each fitted pane, including the recessed leaf.
 var mat=c.windows.get_active_material(0)
 check(mat==a.window_mat and mat.shader.get_shader_uniform_list().size()>=14,"K4 glazing shares the compiled city material")
 check(mat.get_shader_parameter("winter_glass") and c.windows.is_visible_in_tree(),"Efes visible in winter profile")
 for row in [[198,1.224,1.216,1.081],[197,3.202,3.219,4.61],[196,5.18,5.136,1.416]]:
  var id=Vector2i(row[0],1)
  var pane=test[id]
  check(absf(pane.get_center().x-row[1])<.002 and absf(pane.size.x-1.1112)<.002 and absf(pane.end.y-5.826)<.002 and pane.size.z<.001,"Arch location and size "+str(id))
  # A line of sight to each front table, or to the counter through the
  # doors, must pass within the opening on both sides of the mullion.
  var visible=true
  for direction in [-1.,1.]:
   var eye=Vector3(row[1]+direction*.315,3.67,3.35)
   var goal=Vector3(row[2]+direction*.214,3.811 if row[0]==197 else 3.465,-row[3])
   var hit=eye.lerp(goal,(pane.position.z-eye.z)/(goal.z-eye.z))
   var lateral=absf(hit.x-pane.get_center().x)
   visible=visible and lateral>.071 and lateral<.422 and hit.y>3.383 and hit.y<4.617
  check(visible,"Clear paired rays through the lower glass "+str(id))
 var saved=current_scene.get_node("CityLife").settings.values.duplicate()
 # prepare() restores the player's preference after applying winter
 # to the survey camera. Exercise the key handlers in live F5 mode.
 var sample=a.study.settings.duplicate()
 sample.interiors=0
 a.seasonal(sample)
 check(not c.windows.is_visible_in_tree(),"Efes follows the interior visibility switch")
 c.light(1.,.75)
 check(is_zero_approx(c.reveal_material.get_shader_parameter("room_light")),"Disabled restaurant does not illuminate the stairs")
 sample.interiors=1
 for level in [0,23,24,100]:
  sample.window_pct=level
  a.seasonal(sample)
  var density=mat.get_shader_parameter("density")
  c.light(.88,.75)
  check(is_equal_approx(c.reveal_material.get_shader_parameter("room_light"),.88 if level>=24 else 0.),"Threshold light agrees with restaurant density "+str(level))
  check(c.windows.is_visible_in_tree() and is_equal_approx(density,level*.01),"Window density "+str(level)+" reaches all three openings")
 sample.season=0
 a.seasonal(sample)
 check(not mat.get_shader_parameter("winter_glass"),"No winter glazing during summer")
 a.seasonal(saved)
 check(mat.get_shader_parameter("winter_glass")==(saved.season==2),"Window profile follows saved season")
 press(a,KEY_F5)
 check(a.quick_dusk and mat.get_shader_parameter("winter_glass"),"Live winter preview activates restaurant glass")
 var rear=c.LONG.affine_inverse()*c.windows.global_transform
 var basement={}
 for k in dst[Mesh.ARRAY_VERTEX].size():
  var v=rear*dst[Mesh.ARRAY_VERTEX][k]
  if v.x>-.53 or v.x< -11.2 or absf(v.z+.176)>.001 or v.y>4.5:continue
  var id=Vector2i(dst[Mesh.ARRAY_TEX_UV2][k]*256.)
  if not basement.has(id):basement[id]=AABB(v,Vector3.ZERO)
  basement[id]=basement[id].expand(v)
 check(basement.size()==4,"Three basement windows and an entrance")
 for id in basement:
  var bounds=basement[id]
  var door=bounds.size.x<1.
  check(absf(bounds.size.y-(2.08 if door else 1.115))<.003 and absf(bounds.position.y-(2.056 if door else 2.363))<.003,"Side opening "+str(id)+" "+str(bounds))
 for j in c.detail.mesh.get_surface_count():
  var mesh=c.detail.mesh.surface_get_arrays(j)
  var v=mesh[Mesh.ARRAY_VERTEX]
  var normal=mesh[Mesh.ARRAY_NORMAL]
  var wrong=0
  for i in range(0,v.size(),3):
   var face=(v[i+2]-v[i]).cross(v[i+1]-v[i])
   if face.dot(normal[i])<=.0:wrong+=1
  check(wrong==0,"Batch "+str(j)+" triangles "+str(v.size()/3)+" mismatches "+str(wrong))
 var mismatches=0
 for i in c.fitted.get_surface_count():
  var original=c.shell.surface_get_arrays(i)
  var rebuilt=c.fitted.surface_get_arrays(i)
  var before=original[Mesh.ARRAY_VERTEX]
  var after=rebuilt[Mesh.ARRAY_VERTEX]
  var ids=original[Mesh.ARRAY_INDEX]
  for k in range(0,ids.size(),3):
   var u=ids[k]
   var v=ids[k+1]
   var w=ids[k+2]
   var n=(before[u]-before[v]).cross(before[w]-before[v])
   var m=(after[u]-after[v]).cross(after[w]-after[v])
   if n.length()>.00001 and n.dot(m)<=.0:
    if mismatches<10:print("flipped ",i," ",k," ",before[u]," ",before[v]," ",before[w])
    mismatches+=1
 check(mismatches==0,"Transformed source triangles facing same way, mismatches "+str(mismatches))
 var space=current_scene.get_viewport().world_3d.direct_space_state
 var shop=a.detail.shop
 for i in 3:await physics_frame
 check(c.cut and c.barrier.shape==c.cut,"Only the passage is cut from District walls")
 check(absf(wall(space,c.SHORT,3.202)+1.008)<.014,"Back of the recessed leaf is solid")
 check(absf(wall(space,c.SHORT,1.224))<.014 and absf(wall(space,c.SHORT,5.18))<.014,"Both side lights still solid")
 check(height(space,c.SHORT,3.202,-.79)>2.57 and height(space,c.SHORT,3.202,-.22)>2.21,"Slope rises to threshold")
 check(shop.steps.collision_layer==1 and absf(height(space,shop.HOTEL,-4.981,.41)-1.997)<.019,"Bank stair remains separate and active")
 var body=CharacterBody3D.new()
 var capsule=CollisionShape3D.new()
 var walker=current_scene.get_node("Walker")
 capsule.shape=walker.get_node("Body").shape
 capsule.transform=walker.get_node("Body").transform
 body.add_child(capsule)
 body.collision_mask=walker.collision_mask
 body.collision_layer=0
 body.floor_snap_length=.17
 current_scene.add_child(body)
 body.global_position=c.SHORT*Vector3(3.202,height(space,c.SHORT,3.202,1.24)+.012,1.24)
 for direction in [-1,1]:
  var air=0
  for i in (146 if direction<0 else 86):
   await physics_frame
   body.velocity=c.SHORT.basis.z*1.72*direction+Vector3.DOWN*.4
   body.move_and_slide()
   if i>5 and not body.is_on_floor():air+=1
  var pos=c.SHORT.affine_inverse()*body.global_position
  print("K4 approach ",pos," air ",air)
  check(air==0,"Continuous stair contact")
  if direction<0:check(pos.z<-.58 and pos.z>-.86 and pos.y>2.51 and pos.y<2.71,"Capsule reaches door without crossing it")
  else:check(pos.z>.97 and pos.y<2.015,"Walker returns to pavement")
 body.queue_free()
 for code in [KEY_F9,KEY_F6]:
  press(a,code)
  for i in 3:await physics_frame
  check(not mat.get_shader_parameter("winter_glass"),"Comparison profile disables detailed restaurant glass")
  check(not c.detail.visible and c.source.mesh==c.shell and c.windows.mesh==c.rooms,"Toggle restores both meshes")
  check(c.barrier.shape==c.whole and absf(wall(space,c.SHORT,3.202))<.014 and height(space,c.SHORT,3.202,-.79)<2.,"Closed wall restored")
  check(shop.steps.collision_layer==0 and height(space,shop.HOTEL,-4.981,1.08)<1.45,"No residual bank collision")
  press(a,code)
  for i in 3:await physics_frame
  check(c.windows.get_active_material(0)==mat and mat.get_shader_parameter("winter_glass"),"Restaurant glazing restored")
  check(c.detail.visible and c.source.mesh==c.fitted and c.windows.mesh==c.adjusted,"Toggle restores fitted openings")
  check(c.barrier.shape==c.cut and absf(wall(space,c.SHORT,3.202)+1.008)<.014,"Entry restored after toggle")
  check(shop.steps.collision_layer==1 and absf(height(space,shop.HOTEL,-4.981,.41)-1.997)<.019,"Bank restored after toggle")
 press(a,KEY_F5)
 check(not a.quick_dusk and mat.get_shader_parameter("winter_glass")==(saved.season==2),"Leaving preview restores seasonal glazing")
 check(a.city.settings.values==saved,"Profile keys preserve saved settings")
 quit(1 if fails else 0)

func height(space,frame,x,z):
 var top=frame*Vector3(x,3.8,z)
 var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(top,top+Vector3.DOWN*4.,1))
 return hit.position.y if hit else -10.

func wall(space,frame,x):
 var top=frame*Vector3(x,3.8,2.)
 var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(top,top-frame.basis.z*4.,1))
 return (frame.affine_inverse()*hit.position).z if hit else -10.
