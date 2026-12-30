extends RefCounted

# Independent check of the through route. Do not equate upper-floor lines
# with ground-level barriers. Sample the live collision and visible spans.
const ROOT=Vector3(150.636,0.,-52.845)
const BATCH="approaches/A602 Plac Kazimierza Wielkiego 2"

static func run(world,space,rings):
 var axis=Vector3(35.077,0.,-7.246).normalized()
 var cross_axis=Vector3(-axis.z,0.,axis.x)
 var q=PhysicsRayQueryParameters3D.new()
 q.collision_mask=1
 q.hit_back_faces=true
 var spans={}
 for key in ["D888","D889","D887"]:
  var ring=rings[key]
  var name0=BATCH if key!="D887" else "Rynek/Rynek 04"
  var node=world.get_node(name0)
  var marks={}
  var top=-INF
  var bottom=INF
  var sample_points=[]
  var limits=Rect2(ring[0],Vector2.ZERO)
  for p in ring:limits=limits.expand(p)
  for i in 12:
   for j in 12:
    var pt=limits.position+limits.size*Vector2((i+.5)/12.,(j+.5)/12.)
    if Geometry2D.is_point_in_polygon(pt,ring):sample_points.append(pt)
  var cover={}
  var triangles=node.mesh.get_faces()
  var transform=node.global_transform
  for i in range(0,triangles.size(),3):
   var a=transform*triangles[i]
   var b=transform*triangles[i+1]
   var c=transform*triangles[i+2]
   var normal=(b-a).cross(c-a)
   if normal.length_squared()<.0000001:continue
   for v in [a,b,c]:
    var point=Vector2(v.x,v.z)
    if not limits.grow(.36).has_point(point):continue
    for j in ring.size():
     if ring[j].distance_squared_to(point)<.36*.36:
      marks[j]=true
      top=maxf(top,v.y)
      bottom=minf(bottom,v.y)
   if absf(normal.y)<.22*normal.length() or maxf(a.y,maxf(b.y,c.y))<14.:continue
   var box0=Rect2(Vector2(a.x,a.z),Vector2.ZERO).expand(Vector2(b.x,b.z)).expand(Vector2(c.x,c.z))
   if not limits.intersects(box0):continue
   for j in sample_points.size():
    var point=sample_points[j]
    if not box0.has_point(point):continue
    var hit=Geometry3D.ray_intersects_triangle(Vector3(point.x,48.,point.y),Vector3.DOWN,a,b,c)
    if hit!=null and hit.y>14.:cover[j]=maxf(hit.y,cover.get(j,0.))
  spans[key]=[name0,node.is_visible_in_tree(),marks.keys(),bottom,top,sample_points.size(),cover.size(),cover.values()]
  for j in sample_points.size():
   if not cover.has(j):print("TW660 uncovered point ",JSON.stringify([key,j,sample_points[j].x,sample_points[j].y]))
 print("TW660 passage mesh ",JSON.stringify(spans))
 for offset in [-.63,0.,.63]:
  var data=[]
  var previous=null
  for i in 141:
   var along=-16.+.5*i
   var p=ROOT+axis*along+cross_axis*offset
   q.from=p+Vector3.UP*7.42
   q.to=p+Vector3.UP*3.5
   var floor_hit=space.intersect_ray(q)
   if not floor_hit:
    data.append(null)
    previous=null
    continue
   var base=floor_hit.position
   var row=[along,base.y,floor_hit.normal.y,str(world.get_path_to(floor_hit.collider))]
   for side in [-1,1]:
    q.from=base+Vector3.UP*1.41
    q.to=q.from+cross_axis*side*6.
    var face=space.intersect_ray(q)
    row.append([q.from.distance_to(face.position),str(world.get_path_to(face.collider))] if face else null)
   var barriers=[]
   if previous!=null:
    for y in [.18,.87,1.43,1.94]:
     q.from=previous+Vector3.UP*y
     q.to=base+Vector3.UP*y
     var block=space.intersect_ray(q)
     if block:barriers.append([y,str(world.get_path_to(block.collider))])
   q.from=base+Vector3.UP*.1
   q.to=base+Vector3.UP*2.08
   var ceiling=space.intersect_ray(q)
   if ceiling:barriers.append([ceiling.position.y-base.y,str(world.get_path_to(ceiling.collider))])
   row.append(barriers)
   data.append(row)
   previous=base
  for first in range(0,141,12):
   print("TW660 passage lane ",JSON.stringify([offset,first,data.slice(first,first+12)]))
 return spans
