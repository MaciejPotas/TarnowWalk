extends RefCounted

# Both parcels must have the same surveyed edge, opposite interiors and
# the nominated body exactly on that edge. Do not extend these matches
# to adjoining doors, setbacks or unrelated walls in the same mesh.
const PAIRS={
 "E154":{0:["DDB4",4],11:["DDB4",5]},
 "D7CC":{1:["DC6E",0],2:["DC6E",9],4:["DC6E",5],20:["D72C",2],21:["D72C",1]},
 "D888":{1:["D889",5]},
 "D773":{12:["D63B",1],13:["D63C",0],14:["D63C",1]},
 "DECB":{9:["E023",3],10:["E023",4],12:["E023",6]},
 "D946":{2:["E15E",0]},
 "D7CA":{6:["D7C9",6],7:["D7C9",5]}
}
const LEVELS=[.31,.88,1.41,1.94,2.38]
const FLOOR=preload("res://v660/promenade.gd")

static func probe(world,space,district,query,rings,key,i):
 var owner=PAIRS[key][i][0]
 var j=PAIRS[key][i][1]
 var path="OldTownEast/"+("Shell_" if owner in ["D7C9","D889"] else "Lot_")+owner
 if owner=="DDB4":path="OldTownEast/MarketWing_DDB4"
 var target=world.get_node_or_null(path)
 var outline=rings[key]
 var other=rings[owner]
 var a=outline[i-1]
 var b=outline[i]
 var u=other[j-1]
 var v=other[j]
 var error=minf(maxf(a.distance_to(u),b.distance_to(v)),maxf(a.distance_to(v),b.distance_to(u)))
 var result={"owner":path,"edge":j,"error":error,"valid":false,"data":[]}
 if not target or error>.008 or a.distance_to(b)<1.:return result
 var unit=(b-a).normalized().orthogonal()
 var normal=Vector3(unit.x,0.,unit.y)
 var old_faces=query.hit_back_faces
 var old_exclude=query.exclude
 query.hit_back_faces=true
 var okay=true
 for n in range(1,20):
  var q=a.lerp(b,n*.05)
  var mask=0
  for side in [-1,1]:
   var pt=q+unit*side*.16
   var self_side=Geometry2D.is_point_in_polygon(pt,outline)
   var partner=Geometry2D.is_point_in_polygon(pt,other)
   if self_side==partner:okay=false
   if self_side:mask+=side
  if absi(mask)!=1:okay=false
  var xy=Vector3(q.x,0.,q.y)
  var level=FLOOR.floor_sample(district,xy)
  var heights=[]
  for h in LEVELS:
   var line=[]
   for side in [-1.,1.]:
    var center=xy+Vector3.UP*(level+h)
    query.from=center+normal*side*.16
    query.to=center-normal*side*.16
    var skip=old_exclude.duplicate()
    var offset=INF
    for attempt in 8:
     query.exclude=skip
     var hit=space.intersect_ray(query)
     if not hit or skip.has(hit.rid):break
     if hit.collider==target and absf(hit.normal.dot(normal))>.999:
      offset=hit.position.distance_to(center)
      break
     skip.append(hit.rid)
    if offset>.009:okay=false
    line.append(snappedf(offset,.00001) if is_finite(offset) else -1.)
   heights.append(line)
  result.data.append([n,mask,level,heights])
 query.hit_back_faces=old_faces
 query.exclude=old_exclude
 result.valid=okay
 return result

# The registered eaves almost touch above OSM footway 1013386055.
# Measure the real walls below them and the floor through the lane.
static func aisle(world,space,district,query):
 var origin=Vector3(179.676,0.,109.462)
 var across=Vector3(3.749,0.,-1.583).normalized()
 var along=Vector3(-across.z,0.,across.x)
 var result={"walls":[],"ground":[],"clear":[],"valid":true}
 var saved=query.hit_back_faces
 query.hit_back_faces=true
 for n in 13:
  var p=origin+along*(-2.757+.22*n)
  var y=FLOOR.floor_sample(district,p)
  for side in [-1,1]:
   var expected="OldTownEast/Lot_"+("E424" if side<0 else "E3B4")
   for h in [.347,1.41,1.982]:
    query.from=p+Vector3.UP*(y+h)
    query.to=query.from+across*1.64*side
    var wall=space.intersect_ray(query)
    var name_hit=str(world.get_path_to(wall.collider)) if wall else ""
    var distance=query.from.distance_to(wall.position) if wall else -1.
    result.walls.append([n,side,h,name_hit,distance])
    if name_hit!=expected or absf(distance-1.32)>.002:result.valid=false
 for lane in range(-3,4):
  var start=origin+across*(lane*.207)-along*3.35
  var previous=0.
  var first=0.
  for j in 17:
   var p=start+along*(j*.25)
   var grade=FLOOR.floor_sample(district,p)
   query.from=p+Vector3.UP*(grade+.48)
   query.to=p+Vector3.UP*(grade-.48)
   var floor_hit=space.intersect_ray(query)
   var y=floor_hit.position.y if floor_hit else -99.
   var slope=floor_hit.normal.y if floor_hit else 0.
   result.ground.append([lane,j,y,slope])
   if not floor_hit or slope<.90 or (j>0 and absf(previous-y)>.118):result.valid=false
   if j==0:first=y
   previous=y
  for h in [.342,.943,1.75]:
   query.from=start+Vector3.UP*(first+h)
   query.to=start+Vector3.UP*(previous+h)+along*4.
   var obstacle=space.intersect_ray(query)
   result.clear.append([lane,h,str(world.get_path_to(obstacle.collider)) if obstacle else ""])
   if obstacle:result.valid=false
 query.hit_back_faces=saved
 return result

# The corner at Katedralna used to have a second diagonal collision
# cutting across the walkable strip. Check both wall segments, and
# sample the former diagonal above paving without hitting the return.
static func parish(world,space,query):
 var a=Vector3(121.665,0.,-115.418)
 var b=Vector3(120.845,0.,-109.978)
 var c=Vector3(119.765,0.,-109.998)
 var saved=query.hit_back_faces
 query.hit_back_faces=true
 var data=[]
 var stale=[]
 for segment in 2:
  var begin=a if segment==0 else b
  var end=b if segment==0 else c
  var normal=(end-begin).normalized().cross(Vector3.UP)
  for n in range(1,20):
   var pivot=begin.lerp(end,n*.05)
   for y in [7.03,7.53,8.17,8.91,9.52]:
    var center=pivot+Vector3.UP*y
    for side in [-1,1]:
     query.from=center+normal*side*.101
     query.to=center-normal*side*.101
     var hit=space.intersect_ray(query)
     var owner=str(world.get_path_to(hit.collider)) if hit else ""
     var error=hit.position.distance_to(center) if hit else -1.
     data.append([segment,n,y,side,owner,error])
 for n in range(1,20):
  var old=Vector3(121.669,8.17,-115.418).lerp(Vector3(119.763,8.17,-109.996),n*.05)
  query.from=old-Vector3.RIGHT*.016
  query.to=old+Vector3.RIGHT*.016
  var hit=space.intersect_ray(query)
  stale.append([n,str(world.get_path_to(hit.collider)) if hit else ""])
 query.hit_back_faces=saved
 return [data,stale]

# The registered eave has a kink. The plaster and its collision follow
# the straight plane built in motion_books.return_wall, 0.2065 m out.
static func books(world,space,query,a,b):
 var start=Vector2(143.070404,-119.413162)
 var end=Vector2(110.645,-124.788)
 var along=(end-start).normalized()
 var out=Vector2(-along.y,along.x)
 var unit=Vector3(out.x,0.,out.y)
 var result={"valid":true,"data":[]}
 for n in range(1,20):
  var source=a.lerp(b,n*.05)
  var x=(source-start).dot(along)
  var agreement=start+along*x+out*.2065
  var offset=(agreement-source).dot(out)
  if x<.072 or x>start.distance_to(end)-.072 or offset<.195 or offset>1.085:result.valid=false
  var hits=[]
  for h in [8.29,9.12,9.68,10.38,11.06]:
   var pivot=Vector3(agreement.x,h,agreement.y)
   query.from=pivot+unit*.064
   query.to=pivot-unit*.064
   var hit=space.intersect_ray(query)
   var owner=str(world.get_path_to(hit.collider)) if hit else ""
   var error=hit.position.distance_to(pivot) if hit else -1.
   if owner!="OldTownEast/BiblosNorth" or error<0. or error>.002 or hit.normal.dot(unit)<.999:result.valid=false
   hits.append([h,owner,error])
  result.data.append([n,x,offset,hits])
 return result
