extends RefCounted

# Keep the physics clock and player bindings unchanged. Record the achieved
# presentation rate from real frames, not the requested rate limit.
static func run(q):
 var prior=Engine.max_fps
 var prior_vsync=DisplayServer.window_get_vsync_mode()
 DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
 var f=FileAccess.open(q.dir+"/cadence.jsonl",FileAccess.WRITE)
 var c=q.hub.ride
 var home=[]
 await q.hub.begin(2,0)
 await q.tick(18)
 for car in c.cars:home.append(car.global_transform)
 for cap in [30,60,120]:
  Engine.max_fps=cap
  for mode in [1,2]:
   c.start(0)
   for i in c.cars.size():
    var body=c.cars[i]
    body.global_transform=home[i]
    body.velocity=Vector3.ZERO
    body.reset_physics_interpolation()
   await q.hub.begin(2 if mode==1 else 3,mode)
   await q.tick(26)
   var start=c.telemetry()
   var frames=Engine.get_frames_drawn()
   var stamp=Time.get_ticks_usec()
   Input.action_press("forward")
   await q.tick(72)
   Input.action_release("forward")
   var seconds=(Time.get_ticks_usec()-stamp)*.000001
   var presentations=Engine.get_frames_drawn()-frames
   var after=c.telemetry()
   var id=("car" if mode==1 else "board")+"_"+str(cap)
   q.check(id,c.mode==mode and after.mps>1. and after.odometer-start.odometer>.51 and presentations>0 and DisplayServer.window_get_mode()==(0 if OS.has_environment("TW660_ISOLATED") else 3) and q.hub.a.city.settings.values.quality==2)
   f.store_line(JSON.stringify({"id":id,"limit":cap,"seconds":seconds,"presentations":presentations,"measured_fps":presentations/seconds,"before":start,"after":after,"distance":after.odometer-start.odometer}))
   f.flush()
   await q.shot(id)
 f.close()
 Engine.max_fps=prior
 DisplayServer.window_set_vsync_mode(prior_vsync)
 print("TW660 CADENCE failures=",q.bad)
 q.log.close()
 q.t.quit(1 if q.bad else 0)
