extends RefCounted

# Estimate from the view down Kreta, p. 51 of the municipal survey.
# A low brick edge on existing paving, not a cut through the terrain.
const LINE=[Vector3(351.405,0.,-112.99),Vector3(351.505,0.,-115.09),
 Vector3(352.905,0.,-115.29),Vector3(353.705,0.,-113.79),
 Vector3(355.305,0.,-111.89),Vector3(354.483,0.,-110.602)]
const HEIGHT=[.164,.357,.313,.166,.137,.101]
const KRETA=[Vector3(348.749,0.,-120.791),Vector3(354.797,0.,-115.071),Vector3(359.732,0.,-107.832)]
const IRON=Color("4b4844")
const CLAY=[Color("955e47"),Color("925742"),Color("a37559"),Color("7e5346")]
const FLAG=Color("857b70")

static func point(d,p,h):
 return p+Vector3.UP*(preload("res://v660/promenade.gd").floor_sample(d,p)+h)

static func build(d,shell):
 var points=[]
 for i in LINE.size():
  points.append(point(d,LINE[i],HEIGHT[i]))
 var top=[]
 for i in LINE.size()-1:
  var a=LINE[i]
  var b=LINE[i+1]
  var axis=a.direction_to(b)
  var n=axis.cross(Vector3.UP)
  var length=a.distance_to(b)
  var yaw=atan2(-axis.z,axis.x)
  var count=ceili(length/.287)
  var left=points[i]
  var right=points[i+1]
  var rise=right.y-left.y
  var rail=i>=1
  var width=.279 if i<2 else .193
  var depth=.061
  top.append([left.x,left.y,left.z,right.x,right.y,right.z])
  for j in count:
   var p=left.lerp(right,(j+.5)/count)
   var run=length/count
   d.box(p-Vector3.UP*.268,Vector3(run+.011,.427,width-.033),d.plaster,yaw,Color("968276"))
   for k in (5 if i<2 else 3):
    var stagger=((j+k)%2)*.013
    d.box(p-Vector3.UP*(depth+.042+.08*k)+n*stagger,Vector3(run-.012,.072,width-.016),d.plaster,yaw,CLAY[(i+j+3*k)%4])
   var roll=atan2(rise,length)
   d.box(p-Vector3.UP*.032,Vector3(run+.002,.065,width+.038),d.plaster,yaw,FLAG,0.,roll)
  if i>0:d.box(left-Vector3.UP*.173,Vector3(width,.343,width),d.plaster,yaw,FLAG)
  if rail:
   var panels=ceili(length/1.26)
   for j in panels+1:
    var p=left.lerp(right,float(j)/panels)
    if i==1 and j==0 or j>0:
     shell.tube(p-Vector3.UP*.058,p+Vector3.UP*.853,.028,IRON,1,7)
     shell.tube(p-Vector3.UP*.005,p+Vector3.UP*.054,.063,IRON,1,8)
    if j>0:
     var q=left.lerp(right,float(j-1)/panels)
     shell.tube(q+Vector3.UP*.028,p+Vector3.UP*.417,.017,IRON,1,6)
   for y in [.417,.853]:
    shell.tube(left+Vector3.UP*y,right+Vector3.UP*y,.027 if y>.8 else .018,IRON,1,7)
  var bottom=minf(left.y,right.y)-.532
  var high=maxf(left.y,right.y)+(.881 if rail else 0.)
  var body=d.barrier((a+b)*.5+Vector3.UP*(bottom+high)*.5,Vector3(length+.025,high-bottom,width+.043))
  body.name="W6Edge"+str(i)
  body.rotation.y=yaw
 if d.measuring:print("TW_W6_EDGE ",JSON.stringify(top))

static func routes(space,paths):
 var hits=[]
 for i in LINE.size()-1:
  var p=LINE[i].lerp(LINE[i+1],.5)
  var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*7.42,p+Vector3.UP*3.1,1))
  if not hit:return false
  hits.append([hit.collider.name,hit.position.y])
 for i in 2:
  var a=KRETA[i]
  var b=KRETA[i+1]
  var side=a.direction_to(b).cross(Vector3.UP)
  for delta in [-.42,0.,.42]:
   paths.append([a+side*delta,b+side*delta,79])
 paths.append([Vector3(350.038,0.,-115.206),Vector3(352.056,0.,-110.019),51])
 print("TW_W6_RAIL ",JSON.stringify(hits))
 return true
