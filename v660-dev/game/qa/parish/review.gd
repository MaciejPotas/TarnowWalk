extends Node

func run(h):
 process_mode=PROCESS_MODE_ALWAYS
 await h.begin(1,0)
 var window=get_window()
 print("PARISH window ",window.size," no_focus=",window.unfocusable," active=",window.has_focus()," mode=",window.mode)
 if not OS.has_environment("TW660_ISOLATED") or window.size!=Vector2i(384,216) or not window.unfocusable or window.has_focus() or window.mode!=Window.MODE_WINDOWED:
  get_tree().quit(2)
  return
 var portal=h.a.city.get_parent().get_node("Parish")
 h.a.walker.global_position=Vector3(-608,-12.4,368)
 var key=InputEventKey.new()
 key.pressed=true
 key.keycode=KEY_F
 portal._input(key)
 if not portal.view or not get_tree().paused:
  push_error("Could not enter church")
  get_tree().quit(3)
  return
 var passed=route(portal.nave)
 portal._input(key)
 if portal.view or get_tree().paused or not passed:
  push_error("Parish route or exit failed")
 else:print("PARISH route PASS")
 await get_tree().process_frame
 h.ui.hide()
 h.ride.active=false
 h.a.walker.hide()
 var dir=OS.get_cmdline_user_args()[-1]+"/"
 var cam=Camera3D.new()
 get_tree().current_scene.add_child(cam)
 cam.make_current()
 cam.far=1500
 for shot in [["front",0,9,53,0,26,0,65],["air",60,53,33,0,23,-21,56],["side",-37,5,-36,0,13,-21,60],["gable",-40,7,-34,0,20,-32,56],["street",-33,3,-54,-6,16,-24,67],["entry",0,2,13,0,5,0,56],["apse",19,18,-57,4,14,-49,55],["rear",25,26,-67,0,12,-32,67]]:
  var rot=Basis(Vector3.UP,.6299)
  var p=Vector3(-610,-12.5,365.5)
  cam.global_position=p+rot*Vector3(shot[1],shot[2],shot[3])
  cam.look_at(p+rot*Vector3(shot[4],shot[5],shot[6]))
  cam.fov=shot[7]
  for j in 4:await RenderingServer.frame_post_draw
  save(dir,shot[0])

 portal.enter()
 portal.hub=null
 portal.hint.hide()
 for shot in [["door",0,15.7,0,.12,71],["nave",0,11.8,0,.215,53],["mid",0,2,0,.22,71],["choir",0,-10,PI,.18,71],["altar",0,-13,0,.39,71],["vault",0,-8.7,0,1.46,73],["west",0,-10,PI/2,.45,72],["organ",0,3,PI,.44,63],["aisle",-5.8,9,0,.21,67],["chapel",-7,-18,0,.32,58],["passage",-9.37,-12,0,.24,72],["shrine",10.08,-11,PI,.22,67],["confession",-3.12,15.48,PI/2,-.08,64],["glass",5,-10,-PI/2,.65,65]]:
  portal.cam.position=Vector3(shot[1],1.66,shot[2])
  portal.cam.rotation=Vector3(shot[4],shot[3],0)
  portal.cam.fov=shot[5]
  for j in 4:await RenderingServer.frame_post_draw

  save(dir,shot[0])
 portal.leave()
 get_tree().quit()

func save(dir,id):
 var img=get_viewport().get_texture().get_image()
 print("PARISH frame ",id," ",img.get_size())
 if img.save_jpg(dir+id+".jpg",.95)!=OK:push_error("Cannot save "+id)
 img.resize(864,486,Image.INTERPOLATE_LANCZOS)
 if img.save_jpg(dir+id+"_small.jpg",.91)!=OK:push_error("Cannot save thumbnail "+id)

func route(nave):
 var path=[Vector3(0,0,15.7),Vector3(0,0,-10),Vector3(-9.38,0,-10),Vector3(-9.38,0,-24.3),Vector3(-7.5,0,-24.3)]
 for trip in 2:
  for i in range(1,path.size()):
   for j in 321:
    var p=path[i-1].lerp(path[i],j/320.)
    if not nave.clear_at(p) or not is_equal_approx(nave.eye_height(p),1.66):
     push_error("Blocked or unexpected step at "+str(p))
     return false
  path.reverse()
 for p in [Vector3(2,0,2),Vector3(-7,0,-16),Vector3(-8,0,-17.2),Vector3(0,0,-18.5),Vector3(4,0,-3),Vector3(-6,0,-20),Vector3(-6.67,0,15.2),Vector3(10,0,-4)]:
  if nave.clear_at(p):
   push_error("Unexpected opening at "+str(p))
   return false
 return is_equal_approx(nave.eye_height(Vector3(0,0,-18)),2.02)
