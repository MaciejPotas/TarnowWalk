extends Node
func run(a):
 process_mode=PROCESS_MODE_ALWAYS
 var tree=get_tree()
 for i in 12:await tree.process_frame
 a.city.get_parent().get_node("Interface").choose_start(false)
 for i in 6:await tree.physics_frame
 var world=a.city.get_parent()
 world.get_node("Interface").hide()
 for i in 3:world.get_node("K63/TW_Facade_0%d"%i).hide()
 var path=OS.get_executable_path().get_base_dir()
 var f=FileAccess.open(path+"/site.txt",FileAccess.WRITE)
 var space=a.get_world_3d().direct_space_state
 var q=PhysicsRayQueryParameters3D.create(Vector3.ZERO,Vector3.DOWN,1,[a.walker.get_rid()])
 for z in range(170,267):
  var row=[]
  for x in range(-568,-517):
   q.from=Vector3(x,-6,z)
   q.to=Vector3(x,-22,z)
   var hit=space.intersect_ray(q)
   row.append(snappedf(hit.position.y,.01) if hit else -99.)
  f.store_line(JSON.stringify(row))
 f.close()
 var cam=Camera3D.new()
 world.add_child(cam)
 cam.current=true
 cam.near=.04
 print("RIG ",a.city.settings.values," ",DisplayServer.window_get_mode()," ",RenderingServer.get_video_adapter_name()," ",RenderingServer.get_current_rendering_method()," ",get_viewport().size)
 preload("res://v660/swit.gd").build(world)
 var views=[
 [Vector3(-542.,-10.56,264.),Vector3(-542.,-5.,236.),52.],
 [Vector3(-528.,-10.56,248.),Vector3(-540.,-4.,236.),64.],
 [Vector3(-518.,-7.86,175.),Vector3(-542.,-4.,182.),62.],
 [Vector3(-550.,18.,263.),Vector3(-541.,-2.,216.),46.],
 [Vector3(-548.,-10.,251.),Vector3(-538.,-4.,236.),55.],
 [Vector3(-543.,-9.61,171.),Vector3(-541.,-6.,185.),61.],
 [Vector3(-519.,-9.53,223.),Vector3(-526.,-5.,211.),69.],
 [Vector3(-561.,-9.93,241.),Vector3(-555.,-5.,229.),62.],
 [Vector3(-534.,-10.38,241.),Vector3(-535.,-10.03,236.),60.], [Vector3(-542.,-10.32,281.),Vector3(-541.,-4.1,236.),34.]]
 for i in views.size():
  cam.position=views[i][0]
  cam.look_at(views[i][1])
  cam.fov=views[i][2]
  for j in 6:await RenderingServer.frame_post_draw
  var file=path.path_join("swit-%d.jpg"%i)
  get_viewport().get_texture().get_image().save_jpg(file,.95)
  print("SAVED ",file," ",cam.global_transform," ",cam.fov)
 tree.quit()



