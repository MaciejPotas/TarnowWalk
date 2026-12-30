extends RefCounted

# Regression cameras are attached to production vehicle roots.
# No teleporting vehicles or substituting meshes for captures.
var rig:Camera3D
var qa
var ride
var walker

func follow(actor:Node3D,p:Vector3,q:Vector3,fov:float,id:String):
 if rig.get_parent()!=actor:
  if rig.get_parent():rig.get_parent().remove_child(rig)
  actor.add_child(rig)
 rig.position=p
 rig.look_at(actor.to_global(q))
 rig.fov=fov
 rig.reset_physics_interpolation()
 rig.make_current()
 await qa.shot("fleet/"+id)

# Follow the model's slope, but not the rim's spin. Axle1 is the
# right front wheel visible from +X. Keep the same camera for both shots.
const WHEEL_FOV = 54.0

static func wheel_eye(axle:Node3D) -> Vector3:
 return axle.position+Vector3(1.09,.12,.125)

static func wheel_fits(camera:Camera3D, rim:MeshInstance3D) -> bool:
 # A 5% inset on each edge corresponds to +/-0.9 in normalized coordinates.
 var projection=camera.get_camera_projection()
 var points=rim.mesh.get_faces()
 if points.is_empty():return false
 var world=rim.global_transform
 var view=camera.get_camera_transform().affine_inverse()*world
 for vertex in points:
  var point=view*vertex
  if -point.z<=camera.near or -point.z>=camera.far:return false
  var clip=projection*Vector4(point.x,point.y,point.z,1.)
  if not clip.is_finite() or maxf(absf(clip.x),absf(clip.y))>.9*clip.w:
   return false
 return true

func climate(season):
 var a=qa.hub.a
 var v=a.city.settings.values
 v.time=1
 v.season=season
 v.weather=0
 a.quick_dusk=false
 a.seasonal(v)
 a.update_light(.1,v,qa.get_viewport().get_camera_3d(),true)
 await qa.tick(9)
 qa.check("fleet_climate_"+str(season),ride.snow==(season==2))

func run(controller):
 qa=controller
 ride=qa.hub.ride
 DirAccess.make_dir_recursive_absolute(qa.dir+"/fleet")
 for j in 12:await qa.t.process_frame
 await qa.hub.begin(7,0)
 await qa.tick(8)
 qa.check("fleet_display",DisplayServer.window_get_mode()==3 and qa.hub.ui.config.get_value("display","quality")==2 and qa.hub.a.city.settings.values.quality==2)
 # Keep the location and entry prompts out of the inspection images only.
 qa.hub.ui.hide()
 walker=qa.hub.a.walker
 rig=Camera3D.new()
 rig.near=.023
 rig.far=1600.
 qa.add_child(rig)
 if "--fleet-context" in OS.get_cmdline_user_args():
  DirAccess.make_dir_recursive_absolute(qa.dir+"/context")
 await climate(2)
 for i in 8:
  var parked=ride.cars[i]
  var tag="car%d_"%i
  var model=parked.get_child(0)
  var side=1. if i in [1,2,7] else -1.
  qa.check(tag+"snow",model.get_node("shell/snow").is_visible_in_tree() and model.get_meta("index")==i)
  await follow(parked,Vector3(side*3.92,2.741,-4.76),Vector3(0.,.973 if i==7 else .782,0.),41. if i in [3,5,7] else 38.,tag+"snow")
  await follow(parked,Vector3(-side*2.39,3.951,-4.19),Vector3(0.,.79,0.),48.,tag+"snow_2")
 await climate(0)
 for i in 8:
  var parked=ride.cars[i]
  var tag="car%d_"%i
  ride.start(0)
  var side=1. if i in [1,2,7] else -1.
  var door_side=-1.634 if i==3 else 1.634
  walker.restart_at(parked.to_global(Vector3(door_side,.075,0.)),parked.rotation.y,.0)
  walker.reset_physics_interpolation()
  await qa.tick(4)
  var model=parked.get_child(0)
  if i in [5,6] and "--fleet-context" in OS.get_cmdline_user_args():
   if rig.get_parent()!=parked:rig.reparent(parked)
   rig.position=Vector3(.32,12.663,2.4)
   rig.look_at(parked.to_global(Vector3(0.,0.,-.59)))
   rig.make_current()
   rig.fov=71.
   rig.reset_physics_interpolation()
   await qa.shot("context/"+tag+"overhead")
  var start_pos=parked.global_position
  qa.check(tag+"summer",not model.get_node("shell/snow").is_visible_in_tree())
  var mid=Vector3(0.,.98 if i==7 else .777,0.)
  await follow(parked,Vector3(3.9 if i==7 else -3.9,2.411,-4.61),mid,46. if i==7 else 41.,tag+"front")
  if i!=3:
   if i==7:
    # Under four metres from the south wall. Use a nearer lens on that side.
    await follow(parked,Vector3(3.193,1.55,-.117),mid,72.,tag+"side")
   else:
    await follow(parked,Vector3(side*4.85,1.688,.012),mid,43.,tag+"side")
   await follow(parked,Vector3(-side*4.048,1.64,.182),mid,49.,tag+"side_2")
   await follow(parked,Vector3(side*3.862,2.221,4.939),mid,39.,tag+"rear")
   await follow(parked,Vector3(-side*3.326,1.84,4.782),mid,42.,tag+"rear_2")
  rig.clear_current()
  ride.start(1)
  await qa.tick(3)
  qa.check(tag+"mode",ride.mode==1 and ride.body==parked)
  if ride.mode!=1 or ride.body!=parked:continue
  var ax=model.get_node("Axle1")
  var neutral=ax.basis
  ride.command(KEY_L)
  Input.action_press("forward")
  await qa.tick(15)
  await follow(parked,Vector3(-2.532 if i==0 else 3.911,1.391,-4.681),mid,42. if i==7 else 36.,tag+"lights")
  var eye=preload("res://v660/models.gd").cockpit(i)
  var eye_side=Vector3(-1.18,.014,-.482)
  if i in [3,5,6]:eye_side=Vector3(-1.336,.068,-.237)
  await follow(parked,eye+eye_side,eye+Vector3(.0,-.133,-.145),37.,tag+"pilot")
  qa.check(tag+"driving",model.get_node("shell/Motorist/Face").is_visible_in_tree() and ride.speed>.25)
  await qa.tick(5)
  var rim=ax.get_node("wheel")
  await follow(model,wheel_eye(ax),ax.position,WHEEL_FOV,tag+"wheel")
  qa.check(tag+"wheel_frame",wheel_fits(rig,rim))
  qa.check(tag+"spinning",not ax.basis.is_equal_approx(neutral))
  var old=ax.basis
  await qa.tick(4)
  await qa.shot("fleet/"+tag+"wheel_b")
  qa.check(tag+"wheel_frame_b",wheel_fits(rig,rim))
  qa.check(tag+"motion",not ax.basis.is_equal_approx(old) and absf(ride.speed)>.3)
  ride.camera.make_current()
  ride.command(KEY_C)
  await qa.tick(8)
  await qa.shot("fleet/"+tag+"driver")
  qa.check(tag+"cockpit",ride.cockpit and ride.lights and not model.get_node("shell/Motorist/Face").visible)
  ride.command(KEY_C)
  if i==3:
   # The occupied adjacent bay and kiosk hide both sides when parked.
   # Advance under throttle until the whole quarter panel is in the open.
   for n in 64:
    if parked.global_position.distance_to(start_pos)>7.1:break
    await qa.tick(1)
   Input.action_release("forward")
   await follow(parked,Vector3(4.85,1.56,.012),mid,42.,tag+"side")
   await follow(parked,Vector3(-4.42,1.99,.022),mid,45.,tag+"side_2")
   await follow(parked,Vector3(-3.59,2.14,4.947),mid,39.,tag+"rear")
   await follow(parked,Vector3(3.094,1.47,4.833),mid,42.,tag+"rear_2")
  Input.action_release("forward")
  # Compare velocities immediately across the input event. Car 3 needs
  # extra running room between the cockpit and side views to clear its bay.
  var brake_speed=ride.speed
  qa.record("brake_begin/car%d"%i)
  Input.action_press("backward")
  await qa.tick(4)
  await follow(parked,Vector3(3.48 if i==7 else -3.3,1.412,4.84),mid,38.,tag+"brake")
  var decelerating=brake_speed>.25 and ride.speed<brake_speed-.15
  Input.action_release("backward")
  await qa.tick(2)
  qa.check(tag+"distance",start_pos.distance_to(parked.global_position)>.42 and decelerating)
  ride.camera.make_current()
 await qa.hub.begin(3,2)
 await qa.tick(6)
 qa.check("skate_mode",ride.mode==2)
 if ride.mode==2:
  var actor=ride.board
  var start=actor.global_position
  Input.action_press("forward")
  await qa.tick(15)
  await follow(actor,Vector3(1.111,.233,-.397),Vector3(0.,.128,0.),34.,"skate_roll")
  var axle=actor.get_child(0).get_node("Axle0")
  var before=axle.basis
  await qa.tick(2)
  await qa.shot("fleet/skate_roll_b")
  qa.check("board_rolling",not before.is_equal_approx(axle.basis) and ride.speed>.24)
  Input.action_press("jump")
  await qa.tick(7)
  Input.action_release("jump")
  await follow(actor,Vector3(2.54,.581,-.734),Vector3(0.,.782,0.),52.,"skate_air")
  qa.check("skate_ollie",not ride.grounded)
  await follow(actor,Vector3(.754,-.185,.071),Vector3(.0,.072,.0),42.,"skate_trucks")
  Input.action_release("forward")
  await qa.tick(44)
  await follow(actor,Vector3(-2.51,.737,1.26),Vector3(0.,.811,0.),51.,"skate_land")
  qa.check("skate_travel",start.distance_to(actor.global_position)>.35 and ride.grounded)
  ride.camera.make_current()
  ride.command(KEY_B)
  await qa.tick(5)
  qa.check("skate_dismount",ride.mode==0)
 if "--fleet-context" in OS.get_cmdline_user_args():await streetscape()
 rig.queue_free()
 qa.log.close()
 print("QA_FLEET ",qa.bad)
 qa.t.quit(1 if qa.bad else 0)


# Optional evidence of the neighbouring structures and approach lanes.
# These are additional camera placements of the same scene.
func streetscape():
 rig.reparent(qa)
 rig.make_current()
 qa.hub.ui.hide()
 var shots=[
  ["Museum_01",224.34,10.66,-156.64,229.32,12.611,-139.62,64.],
  ["Museum_02",225.31,10.68,-148.56,234.46,12.981,-150.003,65.],
  ["Museum_03",227.83,10.49,-155.12,234.73,11.186,-160.43,66.],
  ["Museum_04",226.18,10.73,-163.53,232.06,12.69,-168.98,68.],
  ["Museum_05",226.15,10.82,-173.01,234.11,12.62,-170.52,68.],
  ["Museum_06",232.85,10.8,-177.62,234.14,13.191,-170.622,76.],
  ["Museum_07",238.77,10.561,-176.905,234.31,12.617,-170.087,74.],
  ["Museum_08",223.34,11.791,-151.532,239.08,13.33,-147.925,83.],
  ["Museum_09",222.887,10.879,-172.032,226.41,11.31,-138.742,62.],
  ["Museum_10",218.448,30.581,-161.374,237.257,16.002,-154.821,65.],
  ["Museum_11",238.87,36.131,-164.446,236.793,16.739,-151.628,76.],
  ["Museum_12",223.266,10.618,-164.138,221.228,11.598,-171.112,62.],
  ["Swit_rotunda", -550.379,-10.65,255.775,-555.481,-10.661,247.795,65.],
  ["Swit_kiosk", -540.75,-10.48,251.51,-537.1,-10.248,244.72,59.],
  ["Swit_gate", -520.417,-9.27,174.621,-525.036,-11.033,165.482,61.],
  ["DB2A_01",-518.91,-9.41,183.65,-511.74,-6.47,182.73,73.],
  ["DB2A_02",-517.12,-9.71,188.66,-512.5,-8.589,198.92,73.],
  ["DB2A_03",-517.89,-9.38,206.72,-507.565,-6.797,198.625,68.],
  ["DE02_01",-569.97,-9.92,223.94,-568.21,-6.744,216.618,66.],
  ["DE02_02",-559.619,-10.01,188.946,-566.189,-7.314,192.033,74.],
  ["E190_01",-534.421,-10.232,174.59,-534.421,-8.291,167.59,68.],
  ["E190_02",-522.729,-10.232,161.619,-527.42,-7.812,165.969,74.],
  ["Brodzinskiego",251.11,26.345,-382.71,231.13,5.16,-410.34,68.],
  ["Goldhammera",302.35,25.849,-389.13,318.11,6.41,-439.17,64.],
  ["Brodzinskiego_2",250.25,6.514,-395.85,254.12,7.99,-429.21,62.],
  ["Goldhammera_2",315.3,6.19,-401.34,320.31,7.79,-430.08,64.],
  ["Annex_01",195.08,10.204,-135.69,195.71,11.168,-133.02,76.],
  ["Annex_02",197.17,13.89,-134.892,194.64,15.46,-129.69,73.],
  ["Annex_03",192.85,14.4,-135.66,197.44,15.348,-130.765,71.],
  ["Annex_04",194.13,27.653,-139.8,195.37,16.494,-130.71,62.],
  ["Annex_05",249.648,11.263,-148.911,252.413,13.616,-151.82,76.],
  ["Annex_06",249.012,16.743,-151.619,251.273,14.467,-154.84,75.],
  ["Annex_07",249.239,26.054,-151.315,247.514,18.447,-155.84,73.],
  ["Annex_08",233.531,32.671,-139.13,243.151,19.363,-158.238,55.]]
 for row in shots:
  rig.global_position=Vector3(row[1],row[2],row[3])
  rig.look_at(Vector3(row[4],row[5],row[6]))
  rig.fov=row[7]
  rig.reset_physics_interpolation()
  await qa.shot("context/"+row[0])
