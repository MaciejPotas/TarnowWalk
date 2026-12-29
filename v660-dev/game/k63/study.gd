extends RefCounted

# A --main-pack run can expose the original project.binary version.
# The build script derives override.cfg from this same identifier.
const BUILD_ID="6.6.0-dev"

# Repeatably frame the sign, the twin lantern and the D658 pediment in the
# 16:9 player recording. This is a separate camera, outside the walker's rig.
const POSITION=Vector3(18.15458,2.61375,-23.43695)
const VIEW=Vector3(.22961,-2.539822,0)
var camera
var settings
var directory
var stages=[]
var showcase=false
var launch_ready=false

func twilight(values):
 var v=values.duplicate()
 v.season=2
 v.weather=2
 v.time=2
 v.interiors=1
 v.window_pct=65
 if showcase:v.quality=2
 return v

func launch_walk(a):
 # Same view as the A/B pair, on the ordinary player rig with real collisions.
 var tree=a.get_tree()
 for i in 12:await tree.process_frame
 var world=a.city.get_parent()
 world.get_node("Interface").choose_start(false)
 for i in 4:await tree.physics_frame
 var player=a.walker
 var pitch=player.rig.get_node("Pitch")
 player.global_position=POSITION-Vector3.UP*(player.rig.position.y-.065)
 player.velocity=Vector3.ZERO
 player.rig.rotation.y=VIEW.y
 player.rig.target_pitch=VIEW.x
 pitch.rotation.x=VIEW.x
 player.avatar.rotation.y=VIEW.y
 player.safe_ground=player.global_position
 player.previous_safe_ground=player.global_position
 player.reset_physics_interpolation()
 showcase=true
 a.quick_dusk=true
 a.seasonal(a.city.settings.values)
 a.update_light(0.,a.city.settings.values,a.get_viewport().get_camera_3d(),true)
 launch_ready=true

func bank_start(a):
 # Face the first three bays from the square. Use the same player and
 # collision as free walking; only the start is positioned explicitly.
 var shop=a.detail.shop
 var player=a.walker
 var facing=shop.HOTEL.basis.z
 player.global_position=shop.HOTEL*Vector3(-shop.AXIS,1.377,7.044)
 player.rig.rotation.y=atan2(facing.x,facing.z)
 player.rig.target_pitch=.241
 player.rig.get_node("Pitch").rotation.x=.241
 player.avatar.rotation.y=player.rig.rotation.y
 player.velocity=Vector3.ZERO
 player.safe_ground=player.global_position
 player.previous_safe_ground=player.global_position
 player.reset_physics_interpolation()

func side_start(a):
 # Looking across the paving, standing clear of the door swing.
 var player=a.walker
 var front=a.detail.corner.STREET.orthonormalized()
 var facing=front.basis.z
 player.global_position=front*Vector3(.86,.06,3.28)
 player.rig.rotation.y=atan2(facing.x,facing.z)
 player.rig.target_pitch=-.14
 player.rig.get_node("Pitch").rotation.x=-.14
 player.avatar.rotation.y=player.rig.rotation.y
 player.velocity=Vector3.ZERO
 player.safe_ground=player.global_position
 player.previous_safe_ground=player.global_position
 player.reset_physics_interpolation()

func side_input(player,tick:int):
 # The player slides along the pavement using the normal strafe input.
 # Look down at the threshold first, then up into the restaurant.
 player.rig.target_pitch=-.14-.19*smoothstep(12.,73.,float(tick))+.51*smoothstep(84.,153.,float(tick))

func route_input(player,tick:int,bank:bool):
 if bank:
  # Lower the gaze to the treads during approach, then look up at
  # the entrance. Never override the body's movement or height.
  player.rig.target_pitch=.241-.577*smoothstep(12.,112.,float(tick))+.36*smoothstep(133.,176.,float(tick))
 else:
  if tick==72:player.rig.target_pitch=.035
  if tick>=72 and tick<148:player.rig.rotation.y+=.009

func renderer_info(a):
 var vp=a.get_viewport()
 return {
  "version":BUILD_ID,
  "adapter":RenderingServer.get_video_adapter_name(),
  "renderer":RenderingServer.get_current_rendering_method(),
  "driver":RenderingServer.get_current_rendering_driver_name(),
  "window":str(vp.get_visible_rect().size),
  "quality":settings.quality,
  "scaling_3d":vp.scaling_3d_scale,
  "taa":vp.use_taa,
  "ssao":a.env.ssao_enabled,
  "ssil":a.env.ssil_enabled,
  "ssr":a.env.ssr_enabled,
  "sun_angle":a.sun.light_angular_distance
 }

func prepare(a):
 var world=a.city.get_parent()
 var ui=world.get_node("Interface")
 ui.choose_start(false)
 ui.hide()
 ui.process_mode=Node.PROCESS_MODE_DISABLED
 a.city.process_mode=Node.PROCESS_MODE_DISABLED
 a.walker.process_mode=Node.PROCESS_MODE_DISABLED
 a.walker.hide()
 camera=Camera3D.new()
 camera.name="Sobieski"
 world.add_child(camera)
 camera.fov=73.
 camera.near=.075
 camera.far=1600
 camera.global_position=POSITION
 camera.global_rotation=VIEW
 camera.make_current()
 settings=twilight(a.city.settings.values)
 settings.traffic=0
 settings.people=0
 settings.christmas=0
 if "--sobieski-high" in OS.get_cmdline_user_args():settings.quality=2
 var previous=a.city.settings.values.duplicate()
 a.city.settings.values.merge(settings,true)
 a.city.apply(true)
 a.city.settings.values.merge(previous,true)
 camera.make_current()
 Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func apply_stage(a,improved):
 a.blue_enabled=true
 a.plaza_detail=true
 a.refine=improved
 a.last_snow=-1
 a.seasonal(settings)
 a.update_light(0.,settings,camera,true)
 a.flakes.emitting=false
 a.flakes.hide()
 stages.append(improved)

func run(a):
 var tree=a.get_tree()
 for i in 12:await tree.process_frame
 prepare(a)
 var folder="screenshots/Sobieski_"+Time.get_datetime_string_from_system().replace(":","-")+"_"+str(Time.get_ticks_msec())
 directory=OS.get_executable_path().get_base_dir().path_join(folder)
 var dummy=DisplayServer.get_name()=="headless"
 var snapshots={}
 if not dummy and DirAccess.make_dir_recursive_absolute(directory)!=OK:
  directory=OS.get_user_data_dir().path_join(folder)
  if DirAccess.make_dir_recursive_absolute(directory)!=OK:
   OS.alert("Nie udało się utworzyć folderu z porównaniem.")
   tree.quit(1)
   return
 # No transient snowflakes or moving pedestrians between the two exposures.
 for i in 12:await tree.process_frame
 for improved in [false,true]:
  apply_stage(a,improved)
  for i in 26:await tree.process_frame
  snapshots["WIP64x" if improved else "Bazowy"]=renderer_info(a)
  if dummy:
   print("TW study ",improved," ",camera.global_position," ",a.sky.sky_horizon_color," ",a.detail.enabled)
   continue
  await RenderingServer.frame_post_draw
  var frame=camera.get_viewport().get_texture().get_image()
  var path=directory.path_join("02-WIP64x.png" if improved else "01-Bazowy.png")
  if frame==null or frame.is_empty() or frame.save_png(path)!=OK:
   OS.alert("Błąd zapisu obrazu w "+directory)
   tree.quit(1)
   return
 if not dummy:
  var gpu=FileAccess.open(directory.path_join("Render.json"),FileAccess.WRITE)
  if gpu:
   gpu.store_string(JSON.stringify(snapshots,"  "))
   gpu.close()
  var report=FileAccess.open(directory.path_join("Porownanie.html"),FileAccess.WRITE)
  if report:
   report.store_string(COMPARISON)
   report.close()
  OS.shell_open(directory)
 tree.quit()

const COMPARISON="""<!doctype html><html lang="pl"><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Tarnów Walk | Plac Jana III Sobieskiego</title>
<style>
body{background:#101820;color:#f3f5fc;font:16px system-ui;margin:2% auto;width:95%;max-width:1700px}
header,footer{display:flex;align-items:center;justify-content:space-between;gap:8px;flex-wrap:wrap}
h1{font:normal clamp(18px,3vw,34px) Georgia,serif;margin:3px 0 15px}
small{color:#edc78d;letter-spacing:.13em}
figure{position:relative;margin:0;cursor:ew-resize;touch-action:pan-y;user-select:none;--p:48%}
img{display:block;width:100%;pointer-events:none}
#old{position:absolute;inset:0;clip-path:inset(0 calc(100% - var(--p)) 0 0)}
i{position:absolute;inset:0 auto 0 var(--p);width:2px;background:#ffe9cd}
input{width:100%;margin:12px 0;accent-color:#efc694}
button{color:inherit;background:#20313e;border:1px solid #546a79;border-radius:20px;padding:8px 16px;cursor:pointer}
</style><header><h1>Plac Jana III Sobieskiego</h1><small>TARNÓW WALK / ZMIERZCH</small></header>
<figure id="stage"><img src="02-WIP64x.png" alt="Profil aktualny"><img id="old" src="01-Bazowy.png" alt="Profil bazowy"><i></i></figure>
<input id="bar" type="range" min="0" max="100" value="48" aria-label="Udział profilu bazowego">
<footer><button onclick="split(100)">Bazowy</button><button onclick="split(50)">Porównaj</button><button onclick="split(0)">WIP64x</button></footer>
<script>
const s=document.querySelector('figure'),r=document.querySelector('input');
function split(n){r.value=Math.round(n);s.style.setProperty('--p',r.value+'%')}
function drag(e){const b=s.getBoundingClientRect();split((e.clientX-b.left)*100/b.width)}
r.oninput=()=>split(r.value);s.onpointerdown=e=>{s.setPointerCapture(e.pointerId);drag(e)};
s.onpointermove=e=>{if(s.hasPointerCapture(e.pointerId))drag(e)};
</script></html>"""
