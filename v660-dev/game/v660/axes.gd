extends RefCounted

# A continuous chainage along each recorded street. Include both directions
# even on short foot connections, plus interior samples for longer routes.
static func along(points,s):
 var remaining=s
 for j in range(1,points.size()):
  var n=points[j-1].distance_to(points[j])
  if n<.005:continue
  if remaining<=n:return points[j-1].lerp(points[j],remaining/n)
  remaining-=n
 return points[-1]

static func run(qa,c,space):
 var ways=JSON.parse_string(FileAccess.get_file_as_string("res://v660/ways.json"))
 DirAccess.make_dir_recursive_absolute(qa.dir+"/axes")
 var index=FileAccess.open(qa.dir+"/axes.jsonl",FileAccess.WRITE)
 var count=0
 var subset=[]
 for flag in OS.get_cmdline_user_args():
  if flag.begins_with("--roads="):subset=Array(flag.trim_prefix("--roads=").split(","))
 for key in ways:
  if not subset.is_empty() and not key in subset:continue
  var row=ways[key]
  var points=[]
  var length=0.
  for pt in row[2]:
   var p=Vector3(pt[0],0.,pt[1])
   if points.size():length+=points[-1].distance_to(p)
   points.append(p)
  if length<.1:
   qa.record("SHORT "+str(key))
   continue
  var parts=ceili(length/90.)
  for side in [1,-1]:
   for step in parts:
    var s=(step+.15)*length/parts
    if side<0:s=length-s
    var a=along(points,s)
    var b=along(points,clampf(s+side*minf(16.,length*.67),0.,length))
    var origin=11.94 if key in ["913956783","913956784","913967054"] else 13.
    var ray=PhysicsRayQueryParameters3D.create(a+Vector3.UP*origin,a-Vector3.UP*24.,1,[qa.hub.a.walker.get_rid()])
    var hit=space.intersect_ray(ray)
    var id="axes/"+str(key)+("-f" if side==1 else "-r")+str(step)
    if not hit or hit.normal.y<.56 or a.distance_to(b)<.04:
     qa.record("NO FLOOR "+id)
     continue
    var p=hit.position+Vector3.UP*1.654
    var rise=0.
    ray.from=b+Vector3.UP*origin
    ray.to=b-Vector3.UP*24.
    var other=space.intersect_ray(ray)
    if other and other.normal.y>.65:rise=clampf(other.position.y-hit.position.y,-.086*a.distance_to(b),.086*a.distance_to(b))
    c.global_position=p
    c.fov=67.
    c.look_at(p+b-a+Vector3.UP*(rise+.086*a.distance_to(b)))
    c.reset_physics_interpolation()
    await qa.shot(id)
    var rot=c.global_rotation
    index.store_line(JSON.stringify({"id":id,"way":key,"name":row[0],"kind":row[1],"length":length,"station":s,"direction":side,"camera":[p.x,p.y,p.z],"angles":[rot.x,rot.y,rot.z],"fov":c.fov}))
    count+=1
  index.flush()
 index.close()
 qa.log.close()
 print("TW660 AXES ",count," images from ",ways.size()," ways")
 qa.t.quit()
