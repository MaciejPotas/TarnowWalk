extends RefCounted

# Current 126301_1.0250.112_BUD. The much larger 2017 footprint would
# cover open ground. See references/dachy.md for the ALS and ULDK checks.
const KEY="osm-221183006"
const PLAN=[Vector2(-324.914,39.610),Vector2(-324.459,41.308),Vector2(-323.693,44.157),
 Vector2(-320.168,43.223),Vector2(-321.070,39.007)]
const WALK=preload("res://v660/promenade.gd")
const GEO=preload("res://v660/models.gd")

static func vertex(p,h):
 return [p.x,p.y,h]

static func record(d):
 var y=WALK.floor_sample(d,Vector3(-323.13,0,37.93))
 var cap=[]
 var faces=[]
 var trim=GEO.new()
 trim.group="MOS_112_Flashings"
 # Axis of fall normal to the western party wall.
 var east=Vector2(4.547,-1.221).normalized()
 for p in PLAN:
  cap.append(vertex(p,y+3.05-.109*(p-PLAN[0]).dot(east)))
 for i in PLAN.size():
  faces.append(["Wall",[vertex(PLAN[i-1],y),vertex(PLAN[i],y),cap[i],cap[i-1]]])
  var a=Vector3(cap[i-1][0],cap[i-1][2],cap[i-1][1])
  var b=Vector3(cap[i][0],cap[i][2],cap[i][1])
  var along=a.direction_to(b)
  var normal=along.cross(Vector3.UP).normalized()
  var basis=Basis(along,normal.cross(along),normal)
  trim.box((a+b)*.5-Vector3.UP*.021,Vector3(a.distance_to(b)+.03,.107,.076),Color("555054"),1,0.,basis)
  if i==0:
   var edge=Vector3(b.x-a.x,0.,b.z-a.z)
   var front=Vector3(edge.z,0.,-edge.x).normalized()
   var centre=Vector3((a.x+b.x)*.5,y,(a.z+b.z)*.5)
   var frame=Basis(-edge.normalized(),Vector3.UP,front)
   trim.box(centre+front*.018-Vector3.UP*.091,Vector3(edge.length()-.08,.798,.067),Color("928479"),1,0.,frame)
   trim.box(centre+front*.054+Vector3.UP*.314,Vector3(edge.length()-.07,.031,.076),Color("766964"),1,0.,frame)
 # The visible width of the yard is less than 4 m. Keep the two party
 # walls flush. Do not assign a shopfront or a use from the retired outline.
 faces.append(["Roof",cap])
 GEO._add(d,trim.group,trim.bake()[trim.group],100.)
 print("TW_MOS 112 ",JSON.stringify([y,cap]))
 return [y,faces]
