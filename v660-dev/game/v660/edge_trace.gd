extends RefCounted

# Independent long casts supplement the narrow registration test. Never
# count a hit on an adjacent lot or change the score from these distances.
static func edges(world,space,query,district,key,ring,gaps):
 var ground=preload("res://v660/promenade.gd")
 var old=query.hit_back_faces
 query.hit_back_faces=true
 var data={}
 for i in ring.size():
  if i not in gaps and key not in ["D7D1","E0B4","D888","D889","D887"]:continue
  var a=ring[i-1]
  var b=ring[i]
  if a.distance_to(b)<1.:continue
  var n=(b-a).normalized().orthogonal()
  if Geometry2D.is_point_in_polygon((a+b)*.5+n*.12,ring):n=-n
  var outward=Vector3(n.x,0.,n.y)
  var measures=[]
  for u in [.25,.5,.75]:
   var point=a.lerp(b,u)
   var base=Vector3(point.x,0.,point.y)
   base.y=ground.floor_sample(district,base)+1.41
   var hits=[]
   for sign_x in [1.,-1.]:
    query.from=base+outward*1.48*sign_x
    query.to=base-outward*1.48*sign_x
    var hit=space.intersect_ray(query)
    if not hit:hits.append(null)
    else:hits.append([snappedf(outward.dot(hit.position-base),.001),snappedf(absf(hit.normal.dot(outward)),.001),str(world.get_path_to(hit.collider))])
   measures.append(hits)
  data[str(i)]=measures
 query.hit_back_faces=old
 print("TW660 edge ",key," ",JSON.stringify(data))

static func hall_profile(world,space,ring):
 var q=PhysicsRayQueryParameters3D.new()
 q.collision_mask=1
 q.hit_back_faces=true
 # Use three horizontal cuts. At window height, retain any recess.
 for edge in [3,4,5,6]:
  var a=ring[edge-1]
  var b=ring[edge]
  var n=(b-a).normalized().orthogonal()
  var normal=Vector3(n.x,0.,n.y)
  var hits=[]
  for i in range(1,20):
   var xy=a.lerp(b,i*.05)
   for y in [7.1,7.88,10.05]:
    var p=Vector3(xy.x,y,xy.y)
    q.from=p+normal*1.6
    q.to=p-normal*1.6
    var hit=space.intersect_ray(q)
    hits.append([str(world.get_path_to(hit.collider)),normal.dot(hit.position-p),absf(normal.dot(hit.normal))] if hit else null)
  print("TW660 hall profile ",JSON.stringify([edge,hits]))
 # Sideways rays at the foot of the tower start inside the hall.
 # Approach the junction from the square, normal to the north wall.
 var junction=[]
 # Also test the actual origins of the six transverse rays at the seam.
 # These are separate from the historical 18 samples and never replace them.
 var origins=[]
 var side=(ring[4]-ring[3]).normalized().orthogonal()
 var outward=Vector3(-10.23,0.,-25.43).normalized()
 for station in [18,19]:
  for delta in [.68,.93,1.24,1.6]:
   var pt=ring[3].lerp(ring[4],station*.05)+side*delta
   for y in [7.1,7.88,10.05]:
    var p=Vector3(pt.x,y,pt.y)
    q.from=p+outward*2.35
    q.to=p
    var hit=space.intersect_ray(q)
    var target=origins if delta==1.6 else junction
    target.append([station,delta,y,str(world.get_path_to(hit.collider)),outward.dot(hit.position-p),absf(hit.normal.dot(outward))] if hit else null)
 print("TW660 hall origins ",JSON.stringify(origins))
 print("TW660 hall junction ",JSON.stringify(junction))

static func west(world,space,query,district,rings):
 var old=query.hit_back_faces
 query.hit_back_faces=true
 var overlap=0.
 var key="osm-221182520"
 for region in Geometry2D.intersect_polygons(rings[key],rings["D749"]):
  overlap+=area(region)
 # Keep the OSM notch in the raw survey. Sample the shared GML face
 # separately so that the two maps can be compared on the same release.
 var result={"areas":[area(rings[key]),area(rings["D749"]),overlap],"edges":{}}
 for job in [["D749",8],["D760",0],["D760",1],["D760",2]]:
  var a=rings[job[0]][job[1]-1]
  var b=rings[job[0]][job[1]]
  var n=(b-a).normalized().orthogonal()
  var delta=Vector3(n.x,0.,n.y)*.17
  var data=[]
  for i in range(1,20):
   var pt=a.lerp(b,i*.05)
   var base=Vector3(pt.x,0.,pt.y)
   base.y=preload("res://v660/promenade.gd").floor_sample(district,base)
   var rays=[]
   for y in [.31,1.41,2.38]:
    for sign_x in [1.,-1.]:
     var point=base+Vector3.UP*y
     query.from=point+delta*sign_x
     query.to=point-delta*sign_x
     var hit=space.intersect_ray(query)
     rays.append([str(world.get_path_to(hit.collider)),point.distance_to(hit.position),absf(hit.normal.dot(delta.normalized()))] if hit else null)
   data.append([i,base.y,rays])
  result.edges[job[0]+"-"+str(job[1])]=data
 result["entries"]={}
 for row in [["D760",-251.34,45.06,-249.37,40.14,-.928347,-.371716],["D749",-313.72,93.19,-312.49,97.95,.968198,-.250186],["D7CC",251.785,-173.568,245.205,-172.388,-.17651,-.9843]]:
  var a=Vector3(row[1],0.,row[2])
  var b=Vector3(row[3],0.,row[4])
  var axis=(b-a).normalized()
  var out=Vector3(row[5],0.,row[6]).normalized()
  var checks=[]
  for lateral in [-.42,0.,.42]:
   var c=a.lerp(b,.25)+axis*lateral
   var samples=[]
   for distance in [2.4,1.8,1.2,.65]:
    var u=c+out*distance
    u.y=preload("res://v660/promenade.gd").floor_sample(district,u)
    query.from=u+Vector3.UP*.52
    query.to=u-Vector3.UP*.49
    var hit=space.intersect_ray(query)
    samples.append([hit.position.y,hit.normal.y] if hit else null)
   var passable=[]
   for y in [.34,1.75]:
    query.from=c+out*2.4
    query.from+=Vector3.UP*(preload("res://v660/promenade.gd").floor_sample(district,query.from)+y)
    query.to=c+out*.62
    query.to+=Vector3.UP*(preload("res://v660/promenade.gd").floor_sample(district,query.to)+y)
    var hit=space.intersect_ray(query)
    passable.append(str(world.get_path_to(hit.collider)) if hit else "")
   checks.append([lateral,samples,passable])
  result.entries[row[0]]=checks
 query.hit_back_faces=old
 print("TW660 west survey ",JSON.stringify(result))

static func area(ring):
 var twice=0.
 for i in ring.size():twice+=(ring[i-1]-ring[0]).cross(ring[i]-ring[0])
 return absf(twice)*.5

static func arcades(world,space,query):
 # Measure the walkable recess and its real rear face independently
 # of the cadastral lines that cross the interior of the houses.
 for number in [19,21]:
  var front=world.get_node("OldTownEast/MarketContact_"+str(number))
  var width=14.22923 if number==21 else 9.18085
  var stations=[width*.254-1.088,width*.254,width*.254+1.088,width*.704,width-1.071] if number==21 else [width*.251,width*.37,width*.75]
  var rays=[]
  for u in stations:
   for y in [.47,1.43,2.03]:
    query.from=front.to_global(Vector3(u,y,1.5))
    query.to=front.to_global(Vector3(u,y,-4.18))
    var hit=space.intersect_ray(query)
    rays.append([u,y,str(hit.collider.name) if hit else "",front.to_local(hit.position).z if hit else null])
  var aisle=[]
  for z in [-1.32,-1.93]:
   for y in [.38,1.77]:
    query.from=front.to_global(Vector3(.82,y,z))
    query.to=front.to_global(Vector3(width-.81,y,z))
    var hit=space.intersect_ray(query)
    aisle.append([z,y,str(hit.collider.name) if hit else ""])
  print("TW660 market arcade ",JSON.stringify([number,rays,aisle]))

static func basztowa(space,query):
 var entry=Vector3(220.313,0.,-194.018)
 var exit_point=Vector3(221.764,0.,-177.682)
 var axis=(exit_point-entry).normalized()
 var cross_axis=Vector3(axis.z,0.,-axis.x)
 var samples=[]
 for i in range(-1,18):
  var p=entry.lerp(exit_point,i/16.)
  var row=[]
  for dx in [-.62,0.,.62]:
   var q=p+cross_axis*dx
   query.from=q+Vector3.UP*11.92
   query.to=q+Vector3.UP*4.
   var floor_hit=space.intersect_ray(query)
   if not floor_hit:
    row.append(null)
    continue
   var floor_point=floor_hit.position
   query.from=floor_point+Vector3.UP*.1
   query.to=floor_point+Vector3.UP*6.
   var roof_hit=space.intersect_ray(query)
   var free=[]
   for dy in [.26,1.77]:
    query.from=floor_point+Vector3.UP*dy-axis*.54
    query.to=query.from+axis*1.08
    free.append(space.intersect_ray(query).is_empty())
   row.append([floor_point.y,floor_hit.normal.y,roof_hit.position.y-floor_point.y if roof_hit else null,free])
  samples.append(row)
 print("TW660 basztowa ",JSON.stringify(samples))
 for i in samples.size():
  for j in 3:
   var s=samples[i][j]
   if not s or s[1]<.93 or not s[3][0] or not s[3][1]:return false
   if i>=2 and i<=16 and (s[2]==null or s[2]<2.7 or s[2]>4.1):return false
   if i>0 and absf(samples[i-1][j][0]-s[0])>.16:return false
 return true

# Either the jamb or the overhead masonry must span each registered
# point. Match both surfaces of the 109 mm wall to the same segment.
static func portal_edge(space,query,a,b,index):
 var n=(b-a).normalized().orthogonal()
 var delta=Vector3(n.x,0.,n.y)*.17
 for fraction in [.18,.5,.82]:
  var at=a.lerp(b,fraction)
  var center=Vector3(at.x,13.18,at.y)
  var body=null
  for side in [1.,-1.]:
   query.from=center+delta*side
   query.to=center-delta*side
   var hit=space.intersect_ray(query)
   if not hit or hit.collider.get_meta("portal_edge",-1)!=index:return false
   if hit.collider.get_meta("address","")!="OldTownEast/Lot_E0B4":return false
   if absf(hit.position.distance_to(center)-.0545)>.003:return false
   if body!=null and hit.collider!=body:return false
   body=hit.collider
 return true
