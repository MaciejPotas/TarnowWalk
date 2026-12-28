# Supplemental cameras independent of the street-facing view manifest.
func run(controller):
 process_mode=PROCESS_MODE_ALWAYS
 hub=controller
 t=get_tree()
 dir=OS.get_executable_path().get_base_dir()+"/captures"
 DirAccess.make_dir_recursive_absolute(dir)
 log=FileAccess.open(dir+"/telemetry.jsonl",FileAccess.WRITE)
 for i in 12:await t.process_frame
 await hub.begin(4,0)
 await tick(8)
 hub.ui.hide()
 hub.ride.active=false
 hub.a.walker.hide()
 var rig=Camera3D.new()
 rig.near=.04
 rig.far=1600.
 add_child(rig)
 rig.make_current()
 var source=load("res://v660/north.gd")
 if not source or not source.can_instantiate():
  t.quit(1)
  return
 for i in 4:
  var r=source.FRONT[i]
  var a=Transform3D(Basis(Vector3.UP,r[4]),Vector3(r[0],r[1],r[2]))
  var L=r[3]
  var dist=[15.8,14.4,14.2,17.1][i]
  var y=7.21 if i==0 else 6.26
  for j in 6:
   var p=[[.5,1.63,dist,63.],[-.335,1.55,dist*.897,69.],[1.39,1.707,dist*.76,77.],[.54,1.532,dist*.488,54.],[.275,8.588,dist*.777,67.],[.701,1.59,6.51,57.]][j]
   if i==0 and j==1:p=[-.039,1.627,8.,94.]
   if i==0 and j==2:p=[1.376,1.634,6.799,99.]
   rig.global_position=a*Vector3(L*p[0],p[1],p[2])
   var target=a*Vector3(L*(.534 if i==0 else .5),y if j<5 else 1.94,.0)
   rig.look_at(target)
   rig.fov=p[3]
   rig.reset_physics_interpolation()
   await shot(str(r[5])+"-"+["front","left","right","detail","control","portal"][j])
 var more=[
  [[230.,8.987,-117.6],[255.,9.2,-125.],64.],
  [[258.3,9.12,-127.],[228.6,9.589,-116.7],69.],
  [[272.126,8.979,-135.791],[268.4,13.4,-142.4],79.],
  [[252.,9.002,-95.12],[246.,13.4,-120.],59.],
  [[268.071,9.026,-109.19],[244.,13.257,-121.39],69.],
  [[254.816,23.812,-98.674],[243.,14.,-120.],52.]]
 for i in more.size():
  var p=more[i]
  rig.global_position=Vector3(p[0][0],p[0][1],p[0][2])
  rig.look_at(Vector3(p[1][0],p[1][1],p[1][2]))
  rig.fov=p[2]
  rig.reset_physics_interpolation()
  await shot("north_%d"%i)
 log.close()
 t.quit(1 if bad else 0)
