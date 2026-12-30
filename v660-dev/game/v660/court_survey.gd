extends RefCounted

# Independent sections of the imported geometry. Keep the primary survey
# on the original OSM polygon, including any unresolved measurements.
const MAPS={"CEA2":"osm-221182652","E195":"osm-221182580","DEC6":"osm-221182648","0F02":"osm-221183206","E16D":"osm-213811558"}
const EDGES={"CEA2":[9,10],"E195":[6,10,13],"DEC6":[7,17,18],"0F02":[0,8,9],"E16D":[4,5,9,10,11],"CD2C":[3],"0EF9":[1],"DE05":[2]}
const GRADE=preload("res://v660/promenade.gd")
const TRACE=preload("res://v660/edge_trace.gd")

static func section(world,space,q,d,a,b,key):
 var pt=Vector3(a.x,0.,a.y)
 var end=Vector3(b.x,0.,b.y)
 var n=(end-pt).normalized().cross(Vector3.UP)
 var stations=[]
 for i in range(1,20):
  var at=pt.lerp(end,i*.05)
  at.y=GRADE.floor_sample(d,at)
  var rays=[]
  var levels=[.31,1.41,2.38] if key!="DE05" else [.12,.28,.45,.65,.90,1.1,1.41]
  for y in levels:
   var c=at+Vector3.UP*y
   for sign_x in [-1.,1.]:
    q.from=c+n*.153*sign_x
    q.to=c-n*.153*sign_x
    var hit=space.intersect_ray(q)
    if hit:
     rays.append([str(world.get_path_to(hit.collider)),c.distance_to(hit.position),absf(hit.normal.dot(n))])
    else:rays.append(null)
  stations.append([i,at.y,rays])
 return stations

static func footprints(world,d):
 var rows={}
 for row in [["1591",-647.45,393.05,4.1],["1590",-666.46,454.15,3.8],["795",-327.45,219.88,2.8],["1194",-469.8,264.67,7.]]:
  var node=world.get_node("Krakowska/wall650_"+row[0])
  var triangles=node.mesh.get_faces()
  var faces=[]
  for i in range(0,triangles.size(),3):
   var a=node.to_global(triangles[i])
   var b=node.to_global(triangles[i+1])
   var c=node.to_global(triangles[i+2])
   var u=Vector2(row[1],row[2])
   if minf(Vector2(a.x,a.z).distance_to(u),minf(Vector2(b.x,b.z).distance_to(u),Vector2(c.x,c.z).distance_to(u)))>row[3]:continue
   var points=[]
   for v in [a,b,c]:points.append([v.x,v.y,v.z])
   faces.append(points)
  rows[row[0]]=[GRADE.floor_sample(d,Vector3(row[1],0.,row[2])),faces]
 print("TW660 court walls ",JSON.stringify(rows))

static func run(world,space,d,rings):
 var q=PhysicsRayQueryParameters3D.new()
 q.collision_mask=1
 q.hit_back_faces=true
 var data={"areas":{},"faces":{},"yard":[]}
 for key in MAPS:
  var a=rings[key]
  var b=rings[MAPS[key]]
  var overlap=0.
  for part in Geometry2D.intersect_polygons(a,b):overlap+=TRACE.area(part)
  data.areas[key]=[TRACE.area(a),TRACE.area(b),overlap]
 for key in EDGES:
  var ring=rings[key]
  for edge in EDGES[key]:
   data.faces[key+"-"+str(edge)]=section(world,space,q,d,ring[edge-1],ring[edge],key)
 # Interior of the additional OSM rectangle. A vertical hit on terrain
 # alone is not evidence that the game contains a roof.
 for rect in [[-225.47,161.59,-220.75,159.23,-227.343,156.975,-222.911,155.279],[-328.42,220.98,-326.55,220.81,-328.531,219.035,-326.679,218.874]]:
  var samples=[]
  for i in range(1,8):
   var a=Vector2(rect[0],rect[1]).lerp(Vector2(rect[2],rect[3]),i*.125)
   var b=Vector2(rect[4],rect[5]).lerp(Vector2(rect[6],rect[7]),i*.125)
   for j in range(1,8):
    var p=a.lerp(b,j*.125)
    var c=Vector3(p.x,0.,p.y)
    c.y=GRADE.floor_sample(d,c)
    q.from=c+Vector3.UP*24.
    q.to=c-Vector3.UP*.55
    var h=space.intersect_ray(q)
    samples.append([c.x,c.z,c.y,h.position.y,str(world.get_path_to(h.collider))] if h else null)
  data.yard.append(samples)
 print("TW660 court survey ",JSON.stringify(data))
 skyline(world,data.yard)
 footprints(world,d)

# Only collision meshes participate in intersect_ray. Check the visible
# solid roof batches separately, including uncollidable eaves.
static func skyline(world,grids):
 var output=[]
 for grid in grids:
  var results=[]
  var low=Vector3(INF,INF,INF)
  var high=Vector3(-INF,-INF,-INF)
  for row in grid:
   if not row:continue
   var p=Vector3(row[0],row[2],row[1])
   low=low.min(p)
   high=high.max(p)
  if not low.is_finite():continue
  var area0=AABB(low+Vector3.UP*.51,high-low+Vector3.UP*24.)
  var candidates=[]
  var objects=world.get_node("Krakowska").get_children()
  objects.append(world.get_node("OldTownEast/Lot_osm-1034601500/Envelope"))
  for node in objects:
   if not node is MeshInstance3D or not node.mesh or not node.is_visible_in_tree():continue
   if not area0.intersects(node.global_transform*node.get_aabb()):continue
   var triangles=node.mesh.get_faces()
   var tf=node.global_transform
   for i in range(0,triangles.size(),3):
    var a=tf*triangles[i]
    var b=tf*triangles[i+1]
    var c=tf*triangles[i+2]
    if not area0.intersects(AABB(a,Vector3.ZERO).expand(b).expand(c).grow(.001)):continue
    if absf((b-a).cross(c-a).normalized().y)<.44:continue
    candidates.append([a,b,c,str(node.name)])
  for row in grid:
   var tallest=null
   if row:
    var p=Vector3(row[0],row[2],row[1])
    for tri in candidates:
     var pt=Geometry3D.ray_intersects_triangle(p+Vector3.UP*24.,Vector3.DOWN,tri[0],tri[1],tri[2])
     if pt!=null and pt.y>p.y+.51 and (not tallest or pt.y>tallest[0]):
      tallest=[pt.y,tri[3]]
   results.append(tallest)
  output.append(results)
 print("TW660 courtyard cover ",JSON.stringify(output))
