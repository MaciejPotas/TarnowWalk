extends Node
var t
var hub
var d
var vp
var bad=[]
var out
var data=[]
func check(ok,label):
 if not ok:
  bad.append(label)
  print("C105 FAIL ",label)

func key(k,shift=false):
 var e=InputEventKey.new()
 e.keycode=k
 e.pressed=true
 e.shift_pressed=shift
 Input.parse_input_event(e)
 Input.flush_buffered_events()
 e=e.duplicate()
 e.pressed=false
 Input.parse_input_event(e)
 Input.flush_buffered_events()

func wait_frames(n):
 for i in n:await RenderingServer.frame_post_draw

func same_state(first):
 var other=d.state()
 return first==other and d.rollback_errors==0

func save(name,obj):
 var f=FileAccess.open(out.path_join(name),FileAccess.WRITE)
 f.store_string(JSON.stringify(obj,"  "))
 f.close()

func spawn(index):
 hub.places.select(index)
 hub.choose(0)
 await hub.launch()
 for i in 18:await t.physics_frame
 var p=hub.a.walker.global_position
 var dest=hub.PLACES[index]
 print("C105 START ",index," ",p)
 check(hub.a.walker.is_on_floor() and Vector2(p.x,p.z).distance_to(Vector2(dest[1],dest[3]))<1.5,"start "+str(index))

func run(start):
 process_mode=PROCESS_MODE_ALWAYS
 t=get_tree()
 hub=start
 d=hub.a.diagnostics
 vp=get_viewport()
 out=OS.get_executable_path().get_base_dir().path_join("Diagnostics")
 DirAccess.make_dir_recursive_absolute(out)
 if DisplayServer.get_name()=="headless":
  t.quit(2)
  return
 await wait_frames(6)
 if "--qa660" in OS.get_cmdline_user_args():
  var qa=load("res://v660/verify.gd").new()
  add_child(qa)
  await qa.run(hub)
  check(qa.bad==0,"qa660")
 if "--diag-test" in OS.get_cmdline_user_args():await switches()
 if "--diag-bench" in OS.get_cmdline_user_args():await load("res://v660/diag_bench.gd").new().run(self)
 print("C105 END ",bad)
 t.quit(1 if bad else 0)

func switches():
 for index in [14,15,13]:
  await spawn(index)
  await wait_frames(4)
  vp.get_texture().get_image().save_png(out.path_join("start%d.png"%index))
 key(KEY_F1)
 check(is_instance_valid(hub.help_layer),"F1")
 key(KEY_F1)
 key(KEY_1)
 check(not d.saving,"hidden")
 key(KEY_F2)
 check(d.panel.visible,"F2")
 await wait_frames(10)
 var base=d.state()
 print("C105 BASE ",JSON.stringify(base))
 for i in 23:
  var cam=vp.get_camera_3d()
  var pose=cam.global_transform
  var player=hub.a.walker.global_transform
  if i:key(KEY_F3)
  check(i==d.active and pose==cam.global_transform and player==hub.a.walker.global_transform,"switch "+str(i))
  await wait_frames(4)
  d.verify()
  check(d.edits.size()==d.verified,"readback "+str(i))
  var s=d.state()
  data.append({"id":i,"name":d.title(),"state":s})
  print("C105 VAR ",i," ",s.changes," ",s.notes)
  if i in [0,5]:
   vp.get_texture().get_image().save_png(out.path_join("panel%d.png"%i))
   key(KEY_1 if i==0 else KEY_5)
   await wait_frames(3)
   check(not d.saving and FileAccess.file_exists(out.path_join("report.html")),"save")
  if i:
   key(KEY_F4)
   check(d.active==0 and same_state(base),"A "+str(i))
   key(KEY_F4)
   check(d.active==i and d.state()==s,"B "+str(i))
 key(KEY_F3)
 check(d.active==0,"wrap")
 key(KEY_F3,true)
 check(d.active==22,"back")
 key(KEY_F8)
 check(d.active==23 and hub.a.stability,"F8")
 await wait_frames(3)
 key(KEY_F8)
 check(d.active==22 and not hub.a.stability,"F8 back")
 key(KEY_F4,true)
 check(d.active==0 and same_state(base),"reset")
 key(KEY_F2)
 key(KEY_F7)
 await wait_frames(8)
 key(KEY_F3)
 await wait_frames(8)
 key(KEY_F7)
 key(KEY_F4,true)
 for k in [KEY_F5,KEY_F6,KEY_F10]:
  var old=[hub.a.quick_dusk,hub.a.photo.enabled,hub.a.refine]
  key(k)
  await wait_frames(2)
  check(old!=[hub.a.quick_dusk,hub.a.photo.enabled,hub.a.refine],"key "+str(k))
  key(k)
  await wait_frames(2)
 await spawn(13)
 await wait_frames(25)
 t.paused=true
 hub.a.flakes.hide()
 d.hide()
 var capture_index=0
 for pass_id in [0,0,1,2,11,12,14,15,16,17,20,22,0]:
  d.apply(pass_id,false)
  await wait_frames(25)
  if pass_id==0:
   var name=["before","control","restored"][capture_index]
   capture_index+=1
   vp.get_texture().get_image().save_png(out.path_join(name+".png"))
 t.paused=false
 d.show()
 save("switches.json",{"variants":data,"failures":bad})
