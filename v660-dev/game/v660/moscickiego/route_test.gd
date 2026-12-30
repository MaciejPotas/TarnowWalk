extends RefCounted

# Sample the playable collision world, including the original perimeter.
# A clear line is a prerequisite for, not a substitute for, a controller run.
static func sample(report):
 var d=report.hub.ext
 var space=d.get_world_3d().direct_space_state
 var axis=report.hub.mos_axis
 var out=[]
 var sweep=PhysicsShapeQueryParameters3D.new()
 var capsule=CapsuleShape3D.new()
 capsule.radius=.38
 capsule.height=1.76
 sweep.shape=capsule
 sweep.collision_mask=1
 var roads=JSON.parse_string(FileAccess.get_file_as_string("res://v660/moscickiego/roads.json"))
 for side in [-1,0,1]:
  var last=null
  var count=0
  var missing=0
  var issues=[]
  for part in roads.parts:
   for i in range(int(part[1]),int(part[2])):
    var start=axis[i]
    var delta=axis[i+1]-start
    var normal=Vector3(delta.x,0.,delta.y).normalized().cross(Vector3.UP)
    var steps=ceili(delta.length())
    for k in steps:
     var q=start+delta*(float(k)/steps)
     var foot=Vector3(q.x,0.,q.y)
     if side:
      foot=preload("res://v660/moscickiego/life.gd").footway(foot,normal,side)
      q=Vector2(foot.x,foot.z)
     foot.y=preload("res://v660/promenade.gd").floor_sample(d,foot)
     var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(foot+Vector3.UP*1.35,foot-Vector3.UP*.46))
     if hit.is_empty():
      missing+=1
      issues.append([i,q.x,q.y,"floor"])
     else:
      # Krakowska retains original paved surfaces above the district height grid.
      foot.y=hit.position.y
      # Check the footprint on sloping or overlapping roads. A step within
      # the walk controller's 19 cm limit supports the leading foot.
      var support=foot.y
      for offset in [Vector3.LEFT,Vector3.RIGHT,Vector3.FORWARD,Vector3.BACK]:
       var sample_point=foot+offset*.24
       var lip=space.intersect_ray(PhysicsRayQueryParameters3D.create(sample_point+Vector3.UP*.2,sample_point-Vector3.UP*.12,1))
       if lip and lip.normal.y>.85 and lip.position.y-foot.y<=.19:
        support=maxf(support,lip.position.y)
      foot.y=support
     if last!=null:
      sweep.transform=Transform3D(Basis.IDENTITY,last+Vector3.UP*.97)
      sweep.motion=foot-last
      var sweep_hit=space.cast_motion(sweep)
      sweep.motion=Vector3.ZERO
      var overlap=space.intersect_shape(sweep,1)
      if not overlap.is_empty() or sweep_hit[0]<1.:
       if overlap.is_empty():
        sweep.transform.origin+= (foot-last)*minf(1.,sweep_hit[0]+.025)
        overlap=space.intersect_shape(sweep,1)
       var label=str(overlap[0].collider.get_path()) if overlap else "sweep"
       var info=space.get_rest_info(sweep)
       var origin=overlap[0].collider.global_position if overlap else null
       issues.append([i,q.x,q.y,label,foot.y,origin,info.get("point"),info.get("normal")])
      var rise=Vector3.UP*.76
      var obstruction=space.intersect_ray(PhysicsRayQueryParameters3D.create(last+rise,foot+rise))
      if obstruction:
       issues.append([i,q.x,q.y,str(obstruction.collider.get_path())])
     last=foot
     count+=1
  print("TW_MOS routes ",side," samples ",count," missing ",missing," issues ",issues.size())
  report.verify(not missing and issues.is_empty(),"Mościckiego route "+str(side))
  out.append({"offset":side,"samples":count,"missing":missing,"issues":issues})
 var file=FileAccess.open(report.output.path_join("mos-route.json"),FileAccess.WRITE)
 file.store_string(JSON.stringify(out,"  "))
 file.close()

static func metrics(index):
 print("TW_MOS frame ",index," ",JSON.stringify({
  "fps":Performance.get_monitor(Performance.TIME_FPS),
  "process_ms":Performance.get_monitor(Performance.TIME_PROCESS)*1000.,
  "nodes":Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
  "draw_calls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
  "primitives":Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
  "static_bytes":Performance.get_monitor(Performance.MEMORY_STATIC),
  "video_bytes":Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)}))
