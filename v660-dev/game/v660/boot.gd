extends CanvasLayer

const WORLD="res://world/walk.tscn"
const PHOTO="res://v660/panorama.jpg"
var panel
var readout
var task
var bar
var backdrop
var snowfall
var elapsed=0.
var previous_frame=0
var worst_gap=0
var last_step=""
var drawn_step=""
var completed=0
var interactive=false
var output=""

func _ready():
 process_mode=PROCESS_MODE_ALWAYS
 if OS.has_environment("TW660_ISOLATED") and DisplayServer.get_name()!="headless":
  print("TW_WINDOW ",DisplayServer.window_get_mode()," position=",DisplayServer.window_get_position())
 var args=OS.get_cmdline_user_args()
 var rendered=DisplayServer.get_name()!="headless"
 interactive=rendered and not OS.has_environment("TW660_ISOLATED") and args.is_empty()
 # Legacy probes build their own district or bypass Explore entirely.
 if not rendered or "--tw-probe" in args or "--sobieski" in args or "--sobieski-walk" in args:
  set_process(false)
  call_deferred("direct")
  return
 if "--qa-startup" in args:
  output=OS.get_executable_path().get_base_dir().path_join("Startup")
  DirAccess.make_dir_recursive_absolute(output)
 get_viewport().disable_3d=true
 build_screen()
 next(0,"Przygotowanie zimowego spaceru")
 call_deferred("open_world")

func direct():
 if get_tree().change_scene_to_file(WORLD)!=OK:
  push_error("Could not load walk scene")
  get_tree().quit(2)

func _input(event):
 if panel and completed<100 and (event is InputEventKey or event is InputEventMouse):
  get_viewport().set_input_as_handled()

func label_at(parent,caption,font_size,tint):
 var l=Label.new()
 l.text=caption
 l.add_theme_color_override("font_color",Color(tint))
 l.add_theme_font_size_override("font_size",font_size)
 parent.add_child(l)
 return l

func build_screen():
 panel=Control.new()
 add_child(panel)
 panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 var fill=ColorRect.new()
 fill.color=Color("173542")
 panel.add_child(fill)
 fill.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 if FileAccess.file_exists(PHOTO):
  var source=Image.new()
  if source.load_jpg_from_buffer(FileAccess.get_file_as_bytes(PHOTO))==OK:
   backdrop=TextureRect.new()
   backdrop.texture=ImageTexture.create_from_image(source)
   backdrop.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
   backdrop.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
   panel.add_child(backdrop)
   backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
   backdrop.offset_left=-28
   backdrop.offset_right=28
 var night=Gradient.new()
 night.offsets=PackedFloat32Array([0.,.44,.78,1.])
 night.colors=PackedColorArray([Color("05182222"),Color("0518220f"),Color("03151fde"),Color("03151ffa")])
 var shade=GradientTexture2D.new()
 shade.gradient=night
 shade.fill_to=Vector2(0.,1.)
 var veil=TextureRect.new()
 veil.texture=shade
 veil.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 panel.add_child(veil)
 veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 snowfall=Control.new()
 panel.add_child(snowfall)
 snowfall.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 snowfall.draw.connect(snow)
 var stack=VBoxContainer.new()
 panel.add_child(stack)
 stack.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
 stack.anchor_left=.068
 stack.anchor_right=.932
 stack.offset_top=-239
 stack.offset_bottom=-54
 stack.add_theme_constant_override("separation",8)
 label_at(stack,"M A Ł O P O L S K A     /     Z I M A",13,"f2ce90")
 var title=label_at(stack,"Tarnów Walk 3D",54,"fffaf0")
 var serif=SystemFont.new()
 serif.font_names=PackedStringArray(["Georgia","DejaVu Serif","serif"])
 title.add_theme_font_override("font",serif)
 var gap=Control.new()
 gap.custom_minimum_size.y=9.
 stack.add_child(gap)
 var row=HBoxContainer.new()
 stack.add_child(row)
 task=label_at(row,"",17,"e3edf2")
 task.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 readout=label_at(row,"",17,"ffda9a")
 var line=ColorRect.new()
 line.color=Color("e3eefa36")
 line.custom_minimum_size.y=3.
 stack.add_child(line)
 bar=ColorRect.new()
 bar.color=Color("f4c884")
 line.add_child(bar)
 bar.anchor_bottom=1.
 label_at(stack,str(ProjectSettings.get_setting("application/config/version"))+"     /     "+str(ProjectSettings.get_setting("application/config/checkpoint","")),12,"9eb7c2")

func snow():
 var size=snowfall.size
 if size.y<=1.:return
 for i in 102:
  var depth=.32+fmod(i*.618,.68)
  var x=fmod(i*113.13+sin(elapsed*.39+i)*16.+24.,size.x)
  var y=fmod(i*97.54+elapsed*depth*69.,size.y)
  snowfall.draw_circle(Vector2(x,y),depth*1.95,Color(1.,.98,.93,.6*depth),true,-1.,true)

func _process(dt):
 if not panel:return
 elapsed+=dt
 var now=Time.get_ticks_msec()
 if previous_frame:
  var gap=now-previous_frame
  worst_gap=maxi(worst_gap,gap)
  # A resumed coroutine can already have announced the next stage.
  # Report the caption the player actually saw during this interval.
  if gap>350:print("TW_BOOT stall ",gap," ms ",drawn_step)
 drawn_step=last_step
 previous_frame=now
 if backdrop:backdrop.position.x=-28.+sin(elapsed*.11)*22.
 snowfall.queue_redraw()

func next(percent,caption):
 completed=maxi(completed,clampi(int(percent),0,100))
 readout.text=str(completed)+"%"
 bar.anchor_right=completed*.01
 task.text=caption
 if last_step!=caption:
  print("TW_BOOT ",JSON.stringify({"ms":Time.get_ticks_msec(),"percent":completed,"task":caption,"max_gap_ms":worst_gap}))
  last_step=caption

# process_frame resumes coroutines before _process. Measure from the last
# resume, not the previous display tick (30 FPS QA would yield per mesh).
var resumed_at=0
func budget_spent():
 return Time.get_ticks_msec()-resumed_at>=22

func stage(percent,caption):
 next(percent,caption)
 await get_tree().process_frame
 resumed_at=Time.get_ticks_msec()

func error():
 task.text="Nie udało się wczytać miasta. Sprawdź pliki instalacji."
 push_error("Could not load "+WORLD)
 if not interactive:get_tree().quit(2)

func open_world():
 await RenderingServer.frame_post_draw
 print("TW_BOOT first_draw_ms=",Time.get_ticks_msec())
 if output:get_viewport().get_texture().get_image().save_jpg(output.path_join("loading.jpg"),.88)
 if ResourceLoader.load_threaded_request(WORLD,"PackedScene")!=OK:
  error()
  return
 while true:
  var progress=[]
  var state=ResourceLoader.load_threaded_get_status(WORLD,progress)
  if state==ResourceLoader.THREAD_LOAD_LOADED:break
  if state!=ResourceLoader.THREAD_LOAD_IN_PROGRESS:
   error()
   return
  next(1.+23.*float(progress[0] if progress else 0.),"Wczytywanie miasta i materiałów")
  await get_tree().process_frame
 var scene=ResourceLoader.load_threaded_get(WORLD)
 await stage(24,"Przygotowanie ulic i oświetlenia")
 var world=scene.instantiate()
 if not world:
  error()
  return
 await stage(27,"Przygotowanie placów i kamienic")
 # Keep the original root path and let the existing CityLife bootstrap run.
 get_tree().root.add_child(world)
 get_tree().current_scene=world
 await stage(30,"Oświetlenie i pogoda")

func finish():
 get_viewport().disable_3d=false
 await stage(98,"Przygotowanie pierwszego widoku")
 await RenderingServer.frame_post_draw
 next(100,"Wybierz miejsce startu")
 print("TW_BOOT ready_ms=",Time.get_ticks_msec()," max_gap_ms=",worst_gap)
 await RenderingServer.frame_post_draw
 panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
 if interactive:
  var tween=create_tween()
  tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
  tween.tween_property(panel,"modulate:a",0.,.32)
  await tween.finished
 queue_free()
