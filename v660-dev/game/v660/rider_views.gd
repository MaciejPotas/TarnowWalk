extends RefCounted

# Place stationary vehicles at measured road stations. Use the actual gameplay
# camera, allowed orbit range, contact tests, wheel fitting and rider controller.
static func run(qa,d):
 var r=qa.hub.ride
 DirAccess.make_dir_recursive_absolute(qa.dir+"/riders")
 var sewer=d.find_child("Sewer",true,false)
 var drain=d.find_child("Drain",true,false)
 var bench=d.find_child("Bench",true,false)
 var bin=d.find_child("Bin",true,false)
 var ahead=sewer.global_basis.x
 var start=sewer.global_position-ahead*6.28
 var crossing=Vector3(340.51,0.,6.7)
 for mode in [1,2]:
  var car=mode==1
  await qa.hub.begin(3,mode)
  var a=qa.hub.a
  a.quick_dusk=false
  var v=a.city.settings.values
  v.time=1
  v.season=0
  v.weather=0
  a.seasonal(v)
  a.update_light(0.,v,r.camera,true)
  await qa.tick(9)
  qa.check("rider-mode-"+str(mode),r.mode==mode)
  if r.mode!=mode:continue
  var prefix="riders/"+("car-" if car else "board-")
  var lane=Vector3(445.59,0.,156.66) if car else Vector3(472.21,0.,158.98)
  var edge=Vector3(.158,0.,.986) if car else Vector3(.91,0.,-.43)
  var opposite=Vector3(445.8,0.,157.41) if car else Vector3(481.82,0.,154.52)
  var obs=[
   ["sewer",start-ahead*3.84,ahead,sewer.global_position],
   ["drain",start-ahead*3.91,ahead,drain.global_position],
   ["bench",lane,edge,bench.global_position+Vector3.UP*.43],
   ["bin",opposite,edge if car else -edge,bin.global_position+Vector3.UP*.5],
   ["trees",Vector3(-240.14,0.,138.82),Vector3(-.884,0.,.465),Vector3(-250.34,-3.9,151.6)],
   ["crossing",Vector3(349.8,0.,3.18),Vector3(-.936,0.,.354),crossing],
   ["walowa-east",Vector3(306.29,0.,-236.7),Vector3(.933,0.,.358),Vector3(318.,9.,-235.7)],
   ["lwowska",Vector3(622.24,0.,-170.17) if car else Vector3(612.24,0.,-167.82),Vector3(.972,0.,-.231),Vector3(645.,6.21,-182.54)]]
  for stage in obs:
   if car and stage[0]=="walowa-east":continue
   if car and stage[0] in ["bench","bin"]:
    var seat=stage[0]=="bench"
    stage[1]=Vector3(-39.52,0.,22.43) if seat else Vector3(13.45,0.,-5.44)
    stage[2]=Vector3(.874,0.,-.484) if seat else Vector3(.901,0.,-.434)
    var x=-33.692 if seat else 17.875
    var z=10.043 if seat else -4.276
    stage[3]=Vector3(x,d.height(x,z)+.495,z)
   var point=stage[1]
   point.y=d.height(point.x,point.z)
   var floor_hit=r._floor(point,r.body,1.2,2.1)
   if not floor_hit:
    qa.check(prefix+stage[0]+"-floor",false)
    continue
   var dir=stage[2]
   var pose=Transform3D(Basis(Vector3.UP,atan2(-dir.x,-dir.z)),floor_hit.position)
   if not r._pose_clear(pose):
    qa.check(prefix+stage[0]+"-clear",false)
    continue
   r.body.global_transform=pose
   r.body.velocity=Vector3.ZERO
   r._reset_ride()
   r._fit(r.body,r._wheels(r.body),0.,true)
   r.body.reset_physics_interpolation()
   r.cockpit=true
   var delta=stage[3]-pose.origin
   r.look_hold=5.
   r.look=Vector2(clampf(wrapf(atan2(-delta.x,-delta.z)-r.body.rotation.y,-PI,PI),-1.53,1.53),clampf(atan2(delta.y-(1.14 if car else 1.61),Vector2(delta.x,delta.z).length())+(.208 if car else .14),-.92,.48))
   r._camera_tick(0.,true)
   r.camera.reset_physics_interpolation()
   await qa.tick(6)
   qa.check(prefix+stage[0]+"-ground",r.grounded and r.camera.is_current() and r.body.global_position.distance_to(pose.origin)<.55)
   await qa.shot(prefix+stage[0])
   r.cockpit=false
   r.look.x=clampf(r.look.x+(.22 if car else -.39),-PI,PI)
   r.look.y=-.065
   r._camera_tick(0.,true)
   r.camera.reset_physics_interpolation()
   await qa.shot(prefix+stage[0]+"-external")
   if stage[0] in ["drain","sewer"]:
    # Keep the transition frame. A later shot from the same camera must
    # also be reviewed for black facades and delayed lighting updates.
    for j in 18:await qa.t.process_frame
    await qa.shot(prefix+stage[0]+"-external-late")
 qa.log.close()
 qa.t.quit(1 if qa.bad else 0)
