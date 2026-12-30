extends RefCounted

# Sample the playable collision world, including the original perimeter.
# A clear line is a prerequisite for, not a substitute for, a controller run.
static func sample(report):
 var d=report.hub.ext
 var space=d.get_world_3d().direct_space_state
 var axis=report.hub.mos_axis
 var out=[]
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
     var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(foot+Vector3.UP*.46,foot-Vector3.UP*.46))
     if hit.is_empty():
      missing+=1
      issues.append([i,q.x,q.y,"floor"])
     if last!=null:
      var rise=Vector3.UP*.76
      var obstruction=space.intersect_ray(PhysicsRayQueryParameters3D.create(last+rise,foot+rise))
      if obstruction:
       issues.append([i,q.x,q.y,str(obstruction.collider.get_path())])
     last=foot
     count+=1
  print("TW_MOS routes ",side," samples ",count," missing ",missing," issues ",issues.size())
  if side==0:report.verify(issues.is_empty(),"centreline collision")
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
