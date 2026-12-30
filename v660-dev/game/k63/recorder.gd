extends CanvasLayer

const Clip=preload("res://k63/clip.gd")
var clip=Clip.new()
var label=Label.new()
var worker=Thread.new()
var start_ms=0
var pending=-1
var previous=PackedByteArray()
var hide_ms=0
var gpu=""
var fallback=false
var timeline=[]
func stamp():
 var diag=get_parent().diagnostics
 if diag and (timeline.is_empty() or timeline[-1].id!=diag.active):
  timeline.append({"ms":Time.get_ticks_msec()-start_ms,"id":diag.active,"name":diag.title(),"settings":diag.state()})

func _ready():
 process_mode=Node.PROCESS_MODE_ALWAYS
 layer=110
 label.position=Vector2(12,12)
 label.mouse_filter=Control.MOUSE_FILTER_IGNORE
 label.add_theme_font_size_override("font_size",17)
 label.add_theme_color_override("font_outline_color",Color.BLACK)
 label.add_theme_constant_override("outline_size",6)
 add_child(label)
 gpu=RenderingServer.get_video_adapter_name()
 set_process(false)

func _input(event):
 if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_F7:
  get_viewport().set_input_as_handled()
  if clip.file:stop()
  else:start()

func notice(msg):
 label.text=msg
 hide_ms=Time.get_ticks_msec()+6500
 set_process(true)
 print(msg)

func output_dir():
 return OS.get_executable_path().get_base_dir()

func resolution():
 return Vector2i(get_viewport().get_texture().get_size())

func read_frame():
 return get_viewport().get_texture().get_image()

func start():
 var stem="TarnowWalk_"+Time.get_datetime_string_from_system().replace(":","-")
 var size=resolution()
 fallback=not clip.begin(output_dir(),stem,size)
 if fallback and not clip.begin(OS.get_user_data_dir(),stem,size):
  notice("Błąd zapisu nagrania. Sprawdź uprawnienia i wolne miejsce.")
  return
 start_ms=Time.get_ticks_msec()
 timeline.clear()
 stamp()
 previous=PackedByteArray()
 pending=-1
 set_process(true)
 _process(0.)
 RenderingServer.frame_post_draw.connect(capture)

func _process(_dt):
 var now=Time.get_ticks_msec()
 if clip.file:
  stamp()
  var elapsed=now-start_ms
  if elapsed>=20000:
   stop()
   return
  var a=get_parent()
  label.text="REC  %02d / 20 s    F7 stop    F8 %s    %d FPS    %s"%[int(elapsed*.001),"ON" if a.stability else "OFF",Engine.get_frames_per_second(),gpu]
  if a.diagnostics:label.text+="   "+a.diagnostics.title()
 elif now>=hide_ms:
  label.text=""
  set_process(false)

func collect():
 if not worker.is_started():return true
 var jpg=worker.wait_to_finish()
 # Hold the last frame for missed slots instead of accelerating the walk.
 while clip.sizes.size()<pending:
  if not clip.append(previous if not previous.is_empty() else jpg):return false
 previous=jpg
 return clip.append(jpg)

func capture():
 var slot=int((Time.get_ticks_msec()-start_ms)*.001*Clip.RATE)
 if slot<=pending or worker.is_alive():return
 if not collect() or slot>=Clip.LIMIT:
  stop()
  return
 var image=read_frame()
 if image==null or image.is_empty() or worker.start(Clip.encode.bind(image,clip.pixels))!=OK:
  stop("Przerwano przechwytywanie. ")
  return
 pending=slot

func stop(prefix=""):
 if not clip.file:return
 RenderingServer.frame_post_draw.disconnect(capture)
 collect()
 var dest=clip.path if fallback else clip.path.get_file()
 var ok=clip.finish()
 if ok and not timeline.is_empty():
  var f=FileAccess.open(clip.path+".json",FileAccess.WRITE)
  if f:f.store_string(JSON.stringify(timeline,"  "))
  if get_parent().diagnostics:get_parent().diagnostics.video(clip.path,timeline)
 previous=PackedByteArray()
 notice(prefix+("Zapisano "+dest if ok else "Błąd nagrania. Sprawdź wolne miejsce."))

func _exit_tree():
 if clip.file:stop()
