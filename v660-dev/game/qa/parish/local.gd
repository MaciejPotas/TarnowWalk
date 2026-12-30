extends CanvasLayer

# Only this church. No world scene, streaming, pedestrians or vehicles.
func _ready():
 var args=OS.get_cmdline_user_args()
 if OS.get_environment("TW660_ISOLATED")!="1" or args.size()!=2 or args[0]!="--parish-local":
  get_tree().quit(2)
  return
 call_deferred("probe",args[1])

func probe(folder):
 var started=Time.get_ticks_msec()
 if DisplayServer.get_name()=="headless":
  var nave=preload("res://v660/misjonarzy/nave.gd").new()
  add_child(nave)
  nave.furnish()
  var review=preload("res://v660/verify.gd").new()
  add_child(review)
  if not review.route(nave):
   get_tree().quit(3)
   return
  print("PARISH local route PASS ms=",Time.get_ticks_msec()-started)
 else:
  if get_window().mode!=Window.MODE_WINDOWED or get_window().size!=Vector2i(384,216):
   get_tree().quit(4)
   return
  var portal=preload("res://v660/misjonarzy/portal.gd").new()
  add_child(portal)
  portal.process_mode=PROCESS_MODE_ALWAYS
  portal.set_process_input(false)
  portal.hint=Label.new()
  portal.add_child(portal.hint)
  portal.enter()
  portal.cam.position=Vector3(0,1.66,11.8)
  portal.cam.rotation=Vector3(.215,0,0)
  portal.cam.fov=53
  for frame in 5:await RenderingServer.frame_post_draw
  var image=get_viewport().get_texture().get_image()
  if image==null or image.get_size()!=Vector2i(1920,1080):
   get_tree().quit(5)
   return
  var dark=0
  var light=0
  for y in range(0,image.get_height(),24):
   for x in range(0,image.get_width(),24):
    var value=image.get_pixel(x,y).get_luminance()
    if value<.28:dark+=1
    if value>.45:light+=1
  print("PARISH nave samples ",dark," ",light)
  if dark<180 or light<90 or image.save_jpg(folder.path_join("nave.jpg"),.93)!=OK:
   get_tree().quit(5)
   return
  print("PARISH local nave PASS ms=",Time.get_ticks_msec()-started)
 get_tree().quit()
