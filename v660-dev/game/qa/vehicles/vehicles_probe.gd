extends Node
const Models=preload("res://v660/models.gd")
# Check the actual shell generator over millimetre-spaced longitudinal sections.
# All vertices up to the shoulder must strictly rise away from each arch.
func arch_check(id:int)->bool:
 var geometry=Models.new()
 geometry.set_type(id)
 var gap=1.
 for index in range(1+roundi(geometry.l*2000.)):
  var z=-geometry.l+index*.001
  var points=geometry.section(z,1.)
  for j in 6:
   gap=minf(gap,points[j+1].y-points[j].y)
 print("ARCH ",id," minimum vertical spacing (m): ",gap)
 return gap>.0001

func run(a):
 process_mode=PROCESS_MODE_ALWAYS
 var tree=get_tree()
 for i in 12:await tree.process_frame
 a.city.get_parent().get_node("Interface").choose_start(false)
 for i in 6:await tree.physics_frame
 var view=Node3D.new()
 tree.root.add_child(view)
 view.position=Vector3(0.,80.,0.)
 var plinth=MeshInstance3D.new()
 plinth.mesh=BoxMesh.new()
 plinth.mesh.size=Vector3(64.,2.,64.)
 var mat=StandardMaterial3D.new()
 mat.albedo_color=Color(.44,.45,.46)
 mat.roughness=.41
 plinth.material_override=mat
 plinth.position.y=-1.
 view.add_child(plinth)
 var key=DirectionalLight3D.new()
 key.rotation_degrees=Vector3(-39.,24.,0.)
 key.light_energy=1.18
 key.shadow_enabled=true
 view.add_child(key)
 var fill=DirectionalLight3D.new()
 fill.rotation_degrees=Vector3(-56.,-159.,0.)
 fill.light_energy=.77
 view.add_child(fill)
 var cam=Camera3D.new()
 view.add_child(cam)
 cam.current=true
 a.city.get_parent().get_node("Interface").hide()
 cam.near=.04
 var path=OS.get_executable_path().get_base_dir()
 print("RIG ",a.city.settings.values," ",DisplayServer.window_get_mode()," ",RenderingServer.get_video_adapter_name()," ",RenderingServer.get_current_rendering_method()," ",get_viewport().size)
 for id in [2,0,1,3,4,5,6,7,-1]:
  if id>=0 and not arch_check(id):
   push_error("Fold in wheel arch profile %d"%id)
   tree.quit(1)
   return
  var t=Time.get_ticks_msec()
  var model=Models.board() if id<0 else Models.car(id)
  view.add_child(model)
  print("MODEL ",id," ",Time.get_ticks_msec()-t)
  for shot in 3:
   var obj=Vector3.UP*(.064 if id<0 else Models.dimensions(id).y*.466)
   cam.position=obj+(Vector3(4.,1.56,-4.8) if shot==0 else Vector3(-4.3,.94,4.62))*(.15 if id<0 else 1.)
   cam.fov=36. if id in [5,7] else 34.
   if shot==2 and id<0:
    model.rotation.z=PI
    model.position.y=.158
   if shot==2 and id>=0:
    cam.position=Models.cockpit(id)
    obj=cam.position+Vector3(0.,-.255,-1.)
    cam.fov=72.
   cam.look_at(view.position+obj)
   Models.pose(model,.406,.189,shot==1,shot==1,.0,.0,.0,[],.0)
   Models.parked(model,shot==1)
   for i in 3:await RenderingServer.frame_post_draw
   var file=path.path_join("type-%d-%d.jpg"%[id,shot])
   get_viewport().get_texture().get_image().save_jpg(file,.95)
   print("SAVED ",file," ",cam.global_transform," ",cam.fov)
  model.queue_free()
  await tree.process_frame
 tree.quit()



