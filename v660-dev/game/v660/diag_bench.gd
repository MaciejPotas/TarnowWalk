extends RefCounted
const Walk=preload("res://k63/photo_walk.gd")
const Timing=preload("res://k63/photo_benchmark.gd")
const ROUTES=["Sobieski / spacer","Krakowska / deska","Rynek / obrót","Wałowa / elewacja","Basteja / statycznie","Zakręt / okna","Za zakrętem / obrót","Bernardyńska / spacer","Świt / auto"]
var paths=[]
var cam
var q
var folder
var frames=12
var timed=24
var warm=10
var traces=[]

func line(pos,yaw,pitch,step,spin):
 var path=[]
 for i in maxi(timed,frames):
  var transform=Transform3D(Basis.from_euler(Vector3(pitch,yaw+spin*i,0.)),pos+step*i)
  path.append([transform,73.,.075,1600.])
 paths.append(path)

func stage():
 var hub=q.hub
 var a=hub.a
 var n=maxi(frames,timed)
 paths.append(await Walk.trace(hub,2,0,n))
 paths.append(await Walk.trace(hub,3,2,n))
 line(Vector3(206,8.8,-87),-1.42,.12,Vector3.ZERO,.0026)
 line(Vector3(171,7.3,-234),2.95,.16,Vector3(.034,0,-.004),0.)
 line(Vector3(213.57,7.285,-234.47),2.68,.17,Vector3.ZERO,0.)
 line(Vector3(245.44,6.84,-244.108),-1.9,.13,Vector3(.028,0,0),0.)
 line(Vector3(311.86,5.1,-233.89),-1.96,.07,Vector3.ZERO,-.0026)
 paths.append(await Walk.trace(hub,12,0,n))
 paths.append(await Walk.trace(hub,7,1,n))
 for i in paths.size():
  if paths[i].size()!=n:
   q.check(false,"missing trajectory "+ROUTES[i])
   return false
  var dist=paths[i][0][0].origin.distance_to(paths[i][-1][0].origin)
  print("C105 PATH ",ROUTES[i]," ",dist)
  if i in [0,1,7,8]:q.check(dist>.015,"motion "+ROUTES[i])
  var points=[]
  for sample in paths[i]:points.append([q.d.vec(sample[0].origin),q.d.vec(sample[0].basis.get_euler()),sample[1],sample[2],sample[3]])
  traces.append(points)
 q.save("trajectories.json",traces)
 q.t.paused=true
 a.elapsed=0.
 a.update_light(0.,a.city.settings.values,q.vp.get_camera_3d(),true)
 for actor in a.city.people.actors:
  if is_instance_valid(actor):actor.hide()
 for agent in hub.ride.traffic_priority.controllers:
  for car in agent.vehicles:
   if is_instance_valid(car.node):car.node.hide()
 a.flakes.emitting=false
 a.flakes.hide()
 hub.ride.body.hide()
 hub.ride.board.hide()
 a.walker.hide()
 for canvas in q.t.root.find_children("*","CanvasLayer",true,false):canvas.hide()
 cam=Camera3D.new()
 cam.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF
 a.city.get_parent().add_child(cam)
 cam.make_current()
 return true

func settle(path):
 cam.global_transform=path[0][0]
 cam.fov=path[0][1]
 cam.reset_physics_interpolation()
 await q.wait_frames(warm)

func run(controller):
 q=controller
 folder=q.out.path_join("benchmark")
 DirAccess.make_dir_recursive_absolute(folder)
 if "--long" in OS.get_cmdline_user_args():
  frames=30
  timed=120
  warm=32
 if not await stage():
  q.check(false,"benchmark staging")
  return
 preload("res://v660/geometry_cache.gd").write(q.hub.a.city.get_parent(),folder)
 var log=FileAccess.open(folder.path_join("cases.jsonl"),FileAccess.WRITE)
 for id in 23:
  q.d.apply(id,false)
  for j in paths.size():
   var path=paths[j]
   if id!=11:
    cam.near=path[0][2]
    cam.far=path[0][3]
   await settle(path)
   var samples=await Timing.replay(cam,path,timed)
   await settle(path)
   var stem="%02d-%02d"%[id,j]
   var output=FileAccess.open(folder.path_join(stem+".rgb"),FileAccess.WRITE)
   for i in frames:
    cam.global_transform=path[i][0]
    cam.fov=path[i][1]
    await RenderingServer.frame_post_draw
    var image=q.vp.get_texture().get_image()
    var size=image.get_size()
    if image.is_empty() or size.x<640 or size.y<360:
     q.check(false,"invalid image")
     return
    if i==0 and id==0:image.save_jpg(folder.path_join(stem+".jpg"),.94)
    var crop=image.get_region(Rect2i(size/2-Vector2i(320,180),Vector2i(640,360)))
    crop.convert(Image.FORMAT_RGB8)
    output.store_buffer(crop.get_data())
   output.close()
   q.d.verify()
   q.check(q.d.verified==q.d.edits.size(),"bench readback "+stem)
   log.store_line(JSON.stringify({"file":stem,"id":id,"name":q.d.title(),"route":ROUTES[j],"frames":frames,"warm":warm,"times":samples,"state":q.d.state()}))
   log.flush()
  print("C105 BENCH ",id," ",Time.get_ticks_msec())
  q.d.apply(0,false)
 log.close()
