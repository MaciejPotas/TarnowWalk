extends RefCounted

# Zydowska 19, measured east edge running from the drain at Kreta 10.
const A=Vector3(369.05,0.,-130.38)
const B=Vector3(365.41,0.,-145.41)
const UPPER=[1.29,3.588,5.936,8.243,11.771,14.093]
const ENTRIES=[[1.747,1.116,2],[11.238,1.339,0],[14.014,1.178,1]]
const RUN=.327
const RISE=.139
var d
var base=A
var axis=A.direction_to(B)
var normal=axis.cross(Vector3.UP)
var yaw=atan2(-axis.z,axis.x)
var length=A.distance_to(B)
var mesh=preload("res://v660/models.gd").new()
var cream
var red
var wood
var iron
var stone
var ivory
var dark
var brown
var sills=[]
var openings=[]

func at(x,y,z):
 return base+axis*x+Vector3.UP*y+normal*z

func box(x,y,z,w,h,t,mat):
 d.box(at(x,y,z),Vector3(w,h,t),mat,yaw)

func floor_y(x,z):
 return preload("res://v660/promenade.gd").floor_sample(d,at(x,0.,z))

func register_bay(level,i,x,y,w,h,door=false):
 var p=at(x,y,0.)
 openings.append([level,i,x,y,w,h,door])
 if d.measuring:d.survey_bays.append(["DCF6",7,level,i,door,p.x,p.z,y,w,h])
 if door:
  d.entrance_points["DCF6"].append([p,normal,axis,h])
  if d.measuring:d.survey_doors.append(["DCF6",p,normal,axis,h,w,7,i])

func surround(x,y,w,h,z,mat,t):
 for s in [-1,1]:
  box(x+s*(w-t)*.5,y,z,t,h,.059,mat)
  box(x,y+s*(h-t)*.5,z,w,t,.059,mat)

func upper(level,i):
 var x=UPPER[i]
 var y=9.244 if level==1 else 12.417
 var w=1.177
 var h=1.963 if level==1 else 1.882
 register_bay(level,i,x,y,w,h)
 box(x,y,.135,w+.132,h+.116,.062,brown)
 box(x,y,.174,w+.052,h+.046,.052,dark)
 box(x,y,.204,w-.094,h-.105,.028,d.panes[(level+i)%2])
 surround(x,y,w,h,.226,ivory,.062)
 box(x,y,.233,.059,h,.043,ivory)
 box(x,y+h*.192,.235,w,.064,.043,ivory)
 box(x,y-h*.5-.056,.238,w+.183,.092,.259,stone)
 box(x,y-h*.5-.109,.347,w+.193,.045,.043,iron)

func stairs(i,x,width,count,mat):
 var low=floor_y(x,.193+RUN*count+.049)
 sills.append([i,x,width,count,low,low+RISE*count])
 if count==0:return low
 var body=StaticBody3D.new()
 body.name="Z19_"+str(i)
 d.add_child(body)
 for j in count:
  var y=low+RISE*(j+1)
  var depth=.374+j*RISE
  var z=.169+(count-j-.5)*RUN
  var w=width-j*.053
  box(x,y-depth*.5,z,w,depth,RUN,mat)
  box(x,y-.025,z,w+.036,.05,RUN+.024,mat)
  var cs=CollisionShape3D.new()
  cs.shape=BoxShape3D.new()
  cs.shape.size=Vector3(w,depth,RUN)
  cs.rotation.y=yaw
  cs.position=at(x,y-depth*.5,z)
  body.add_child(cs)
 return low+RISE*count

func door(i,y):
 var x=ENTRIES[i][0]
 var w=ENTRIES[i][1]
 var h=(6.884 if i==0 else 6.546)-y
 var mid=y+h*.5
 register_bay(0,i,x,mid,w,h,true)
 if i==1:
  box(x,mid+.019,.13,w+.366,h+.294,.083,ivory)
  for s in [-1,1]:box(x+s*(w*.5+.101),mid,.292,.173,h+.081,.332,ivory)
  box(x,mid+h*.5+.113,.283,w+.364,.18,.347,ivory)
 box(x,mid,.186,w+.061,h,.075,dark)
 box(x,mid,.233,w-.111,h-.109,.046,d.panes[0] if i==0 else brown)
 surround(x,mid,w,h,.253,wood,.086)
 if i>0:
  if i==2:
   for k in 6:box(x+(k-2.5)*w*.142,mid,.263,.021,h-.089,.025,dark)
  else:
   box(x,mid,.262,w-.175,h-.159,.034,wood)
   for z in [.713,1.732]:
    surround(x,y+z,w-.332,.787,.299,brown,.056)
  for dy in [.194,h-.576]:box(x,y+dy,.269,w,.086,.051,wood)
 else:
  box(x,y+.357,.267,w-.106,.631,.045,wood)
  box(x,y+h-.465,.287,w,.084,.051,wood)
 box(x+w*.344,y+1.179,.314,.043,.389,.072,iron)
 box(x+w*.306,y+1.149,.365,.124,.033,.055,iron)

func shop():
 var y=stairs(0,2.788,3.954,2,d.material("943e2d",.93))
 var h=6.884-y
 var mid=y+h*.5
 box(2.814,mid,.132,4.049,h+.108,.061,dark)
 door(0,y)
 var w=2.158
 register_bay(0,3,3.444,mid,w,h)
 box(3.444,mid,.207,w,h,.063,d.panes[1])
 surround(3.444,mid,w,h,.252,iron,.089)
 for x in [2.478,3.46,4.418]:box(x,mid,.273,.072,h,.046,wood)
 box(3.444,y+.243,.27,w,.469,.056,brown)
 box(3.444,6.419,.28,w,.077,.054,wood)
 for s in [-1,1]:
  var x=2.829+s*1.808
  surround(x,mid,.313,h,.356,iron,.034)
  for dy in [-.764,.764]:
   box(x+s*.149,mid+dy,.236,.093,.122,.282,iron)
   box(x+s*.158,mid+dy,.35,.066,.213,.061,wood)
  for j in 9:
   var p=at(x,mid+(j-4)*h/9.,.373)
   for a in [-1,1]:
    for b in [-1,1]:
     mesh.tube(p+axis*.14*a,p+Vector3.UP*(h/18.)*b,.011,Color("282626"),1,5,false)
 var signboard=Label3D.new()
 signboard.name="Zydowska19"
 signboard.text="S T Y L"
 signboard.font_size=114
 signboard.pixel_size=.00815
 signboard.outline_size=0
 signboard.modulate=Color("2a201c")
 signboard.position=at(2.798,7.483,.219)
 signboard.rotation.y=yaw
 signboard.visibility_range_end=66.
 signboard.double_sided=false
 d.add_child(signboard)

func north_wall():
 # The narrow north return has a clipped corner. Chainage starts after the clip.
 var old_axis=axis
 var old_normal=normal
 var corner=Vector3(364.88,0.,-145.89)
 var end=Vector3(359.81,0.,-145.31)
 for ends in [[B,corner],[corner,end]]:
  base=ends[0]
  axis=base.direction_to(ends[1])
  normal=axis.cross(Vector3.UP)
  yaw=atan2(-axis.z,axis.x)
  var w=base.distance_to(ends[1])
  var top=14.381 if base==B else 14.31
  box(w*.5,(top+2.843)*.5,.075,w+.087,top-2.843,.054,red)
  box(w*.5,3.546,.122,w+.124,1.128,.057,brown)
  box(w*.5,top-.172,.221,w+.209,.227,.258,brown)
  box(w*.5,top-.049,.418,w+.358,.116,.147,iron)
  if base==B:continue
  for i in 3:
   var x=4.282 if i==0 else 1.262
   var y=[5.581,9.244,12.417][i]
   var h=[1.749,1.963,1.882][i]
   var span=.951 if i==0 else 1.042
   var p=at(x,y,0.)
   if d.measuring:d.survey_bays.append(["DCF6",1,i,0,false,p.x,p.z,y,span,h])
   box(x,y,.147,span+.103,h+.087,.067,brown)
   box(x,y,.201,span,h,.051,d.panes[0])
   var frame=wood if i==0 else ivory
   surround(x,y,span,h,.237,frame,.062)
   box(x,y,.24,.048,h,.048,frame)
   box(x,y+h*.192,.245,span,.058,.043,frame)
   box(x,y-h*.5-.056,.242,span+.166,.111,.259,stone)
   if i==0:
    for j in 7:box(x+(j-3)*.146,y,.311,.024,h,.041,iron)
    for j in 4:box(x,y+(j-1.5)*.49,.317,span,.026,.048,iron)
  for x in [.859,2.638]:
   var y=floor_y(x,.24)+.164
   box(x,y,.176,.597,.223,.059,dark)
   for i in 4:box(x+(i-1.5)*.14,y,.215,.022,.228,.029,iron)
  mesh.tube(at(w-.095,3.266,.253),at(w-.095,14.322,.253),.082,Color("3c302b"),1,12)
 base=A
 axis=old_axis
 normal=old_normal
 yaw=atan2(-axis.z,axis.x)

func build(scene):
 d=scene
 red=d.material("a7513b",.963)
 cream=d.material("ded0a3",.945)
 wood=d.material("392b24",.793)
 brown=d.material("563c2d",.86)
 dark=d.material("201e1c",.814)
 ivory=d.material("e4dfd1",.716)
 stone=d.material("93877a",.937)
 iron=d.material("302e2c",.678,.388)
 if not d.entrance_points.has("DCF6"):d.entrance_points["DCF6"]=[]
 box(length*.5,8.527,.075,length,11.526,.054,red)
 box(length*.5,5.403,.101,length,5.258,.037,cream)
 for i in 6:
  upper(1,i)
  upper(2,i)
 for v in [[13.936,.088,.181],[14.035,.119,.237],[14.165,.151,.323]]:
  box(length*.5,v[0],.099+v[2]*.5,length,v[1],v[2],brown)
 box(length*.5,14.265,.422,length,.114,.138,iron)
 for x in [.143,length-.217]:
  var y=floor_y(x,.266)
  mesh.tube(at(x,y,.247),at(x,14.292,.247),.089,Color("282724"),1,12)
  for k in 6:box(x,y+.427+k*1.867,.213,.222,.056,.179,iron)
 for k in 47:
  var x=(k+.5)*length/47.
  if x>.615 and x<4.968 or absf(x-11.238)<1.056 or absf(x-14.014)<.974:continue
  box(x,floor_y(x,.152)-.094,.13,length/47.,.603,.095,stone)
 shop()
 door(1,stairs(1,11.238,1.51,0,stone))
 door(2,stairs(2,14.014,1.392,1,stone))
 register_bay(0,4,8.959,5.388,.773,.834)
 box(8.959,5.388,.156,.847,.895,.071,dark)
 box(8.959,5.388,.203,.634,.723,.062,d.panes[0])
 surround(8.959,5.388,.773,.834,.223,wood,.064)
 box(8.959,4.914,.251,.914,.118,.275,ivory)
 box(8.777,4.033,.159,.966,.743,.066,stone)
 surround(8.777,4.033,.977,.752,.19,brown,.039)
 box(9.133,4.045,.217,.049,.091,.029,iron)
 for x in [9.857,13.119]:
  box(x,6.388,.147,.311,.217,.061,stone)
  box(x,6.388,.182,.264,.141,.029,ivory)
  for k in 3:box(x,6.434-.046*k,.205,.168-.029*k,.012,.018,brown)
 d.wall_lamp(at(10.006,7.209,.181),axis,normal,yaw)
 box(10.006,7.209,.226,.139,.462,.241,iron)
 north_wall()
 var node=MeshInstance3D.new()
 node.name="Zydowska19_iron"
 node.mesh=mesh.bake()["shell"]
 node.visibility_range_end=92.
 d.add_child(node)
 if "--spot660" in OS.get_cmdline_user_args() or d.measuring:
  print("TW_Z19 ",JSON.stringify([openings,sills]))

static func probes(space):
 var ax=A.direction_to(B)
 var n=ax.cross(Vector3.UP)
 var capsule=CapsuleShape3D.new()
 capsule.radius=.348
 capsule.height=1.77
 var q=PhysicsShapeQueryParameters3D.new()
 q.shape=capsule
 q.collision_mask=1
 var lanes=[]
 var curb=[]
 for i in ENTRIES.size():
  var step=ENTRIES[i][2]
  var origin=A+ax*ENTRIES[i][0]
  for dx in [-.364,0.,.364]:
   var track=[]
   for j in step+1:
    var p=origin+ax*dx+n*maxf(.411,.169+(step-j+.5)*RUN)
    var c=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*5.777,p+Vector3.UP*2.19,1))
    if not c or (j>0 and c.collider.name!="Z19_"+str(i)):return false
    q.transform=Transform3D(Basis.IDENTITY,c.position+Vector3.UP*(1.088 if j<step else .919))
    if not space.intersect_shape(q,1).is_empty():return false
    track.append(c.position.y)
   lanes.append([i,dx,track])
 for j in 78:
  var p=A+ax*(.047+j*.199)+n*1.332
  var c=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*5.777,p+Vector3.UP*2.19,1))
  if not c:return false
  q.transform=Transform3D(Basis.IDENTITY,c.position+Vector3.UP*.919)
  if not space.intersect_shape(q,1).is_empty():return false
  curb.append(c.position.y)
 print("TW_Z19_TRACES ",JSON.stringify([lanes,curb]))
 return true
