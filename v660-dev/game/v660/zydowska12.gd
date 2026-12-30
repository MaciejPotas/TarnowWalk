extends RefCounted

# Zydowska 12. Dimensions in metres, measured against the cadastral wall.
const A=Vector3(333.32,0.,-170.07)
const B=Vector3(333.88,0.,-164.86)
const C=Vector3(336.19,0.,-149.1)
const D=Vector3(346.22,0.,-150.28)
const FRONT=[1.409,3.813,6.248,8.698]
const WEST=[2.911,4.728,8.634,11.948,15.487,19.034]
const IRON=Color("342821")
const COPPER=Color("793729")
const TILE=Color("9d4731")
var craft=preload("res://v660/models.gd").new()
var d
var start
var ax
var n
var yaw
var length
var stone
var render
var wood
var bronze
var dark
var white
var red
var holes=[]
var door
var rng=RandomNumberGenerator.new()

func frame(a,b):
 start=a
 ax=a.direction_to(b)
 n=ax.cross(Vector3.UP)
 yaw=atan2(-ax.z,ax.x)
 length=a.distance_to(b)

func pt(x,y,z):
 return start+x*ax+y*Vector3.UP+z*n

func box(x,y,z,w,h,t,mat):
 d.box(pt(x,y,z),Vector3(w,h,t),mat,yaw)

func wall(top,base):
 box(length*.5,(top+3.1)*.5,.098,length+.019,top-3.1,.084,render)
 box(length*.5,(base+3.13)*.5,.131,length+.045,base-3.13,.061,stone)

func cornice(top,skip=0.):
 for band in [[.112,.193,.221],[.248,.064,.305],[.319,.046,.273],[.378,.083,.177]]:
  box((length+skip)*.5,top-band[0],.084+band[2]*.5,length-skip+.132,band[1],band[2],white)
 box((length+skip)*.5,top-.036,.364,length-skip+.209,.101,.142,bronze)

func downpipe(x,y):
 var p=pt(x,0.,.248)
 var ground=preload("res://v660/promenade.gd").floor_sample(d,p)
 craft.tube(pt(x,ground-.04,.248),pt(x,y-.399,.248),.071,COPPER,1,10)
 craft.tube(pt(x,y-.399,.248),pt(x,y-.018,.361),.071,COPPER,1,10)
 for k in 5:box(x,ground+.548+2.16*k,.201,.18,.043,.178,bronze)

func opening(side,i,level,x,y,w,h,grille=false,offset=0.,entry=false):
 var p=pt(x,y,0.)
 holes.append([side,i,level,x,y,w,h,grille,entry])
 if d.measuring:d.survey_bays.append(["E08F",side,level,i,entry,p.x,p.z,y,w,h])
 if entry:
  door=p
  d.entrance_points["E08F"].append([p,n,ax,h])
  if d.measuring:d.survey_doors.append(["E08F",p,n,ax,h,w,side,i])
 var right=w*.5
 var top=y+h*.5
 var low=y-h*.5
 box(x,y,offset+.182,w+.157,h+.101,.127,dark)
 box(x,y,offset+.246,w-.086,h-.084,.051,wood if entry else d.panes[(side+i+level)%3])
 for s in [-1,1]:
  box(x+s*(right-.009),y,offset+.279,.079,h,.089,wood)
  box(x+s*(right+.072),y,offset+.172,.069,h+.196,.222,render)
  box(x,y+s*(h*.5-.028),offset+.282,w+.061,.067,.082,wood)
 if not entry:box(x,low-.059,offset+.257,w+.218,.066,.247,bronze)
 if h<.62:
  box(x,y,offset+.279,.048,h,.044,wood)
  return
 box(x,y,offset+.302,.068,h,.071,wood)
 box(x,top-.522,offset+.304,w,.074,.073,wood)
 if entry:
  box(x,top-.263,.281,w-.134,.392,.024,d.panes[0])
  for s in [-1,1]:
   for k in [0,1]:
    box(x+s*w*.249,low+.542+k*.969,.296,w*.38,.86,.074,dark)
    box(x+s*w*.249,low+.542+k*.969,.334,w*.296,.739,.039,wood)
  box(x+.115,low+1.106,.371,.038,.303,.103,bronze)
  box(x+.172,low+1.182,.427,.161,.038,.056,bronze)
  box(x,low-.021,.222,w+.138,.156,.347,stone)
 if grille:
  for k in 8:
   var dx=(k-3.5)*w/7.
   craft.tube(pt(x+dx,low-.041,offset+.417),pt(x+dx,top+.033,offset+.417),.018,IRON,1,6,false)
  for dy in [-.367,.0,.367]:
   box(x,y+h*dy,offset+.411,w+.176,.039,.037,bronze)
   for s in [-1,1]:box(x+s*(right+.071),y+h*dy,offset+.296,.038,.04,.293,bronze)

func window_row(side,i,x,offset=0.):
 var short=i<2 and side!=5
 opening(side,i,1,x,9.52 if short else 9.591,1.103 if short else 1.174,1.703 if short else 2.062,false,offset)
 opening(side,i,2,x,12.919 if short else 13.348,1.108 if short else 1.164,1.628 if short else 1.958,false,offset)
 opening(side,i,3,x,15.014 if short else 15.183,.756,.397,false,offset)

func front():
 frame(C,D)
 wall(16.327,7.596)
 cornice(16.327)
 downpipe(length-.142,16.303)
 box(length*.5,14.666,.172,length+.143,.111,.168,white)
 box(length*.5,14.553,.146,length+.086,.082,.143,white)
 for i in 4:
  var x=FRONT[i]
  window_row(5,i,x)
  if i==1:
   var foot=preload("res://v660/promenade.gd").floor_sample(d,pt(x,0.,.417))
   opening(5,i,0,x,foot+1.302,1.296,2.604,false,0.,true)
  else:opening(5,i,0,x,6.429,1.31,1.989,true)
 box(4.843,7.112,.184,.348,.277,.112,white)
 var number=Label3D.new()
 number.text="12"
 number.position=pt(4.843,7.112,.246)
 number.rotation.y=yaw
 number.font_size=96
 number.pixel_size=.0021
 number.outline_size=0
 number.modulate=IRON
 number.visibility_range_end=38.
 number.double_sided=false
 d.add_child(number)

func west():
 frame(A,B)
 wall(15.891,7.523)
 box(3.441,6.025,.361,6.981,3.516,.541,render)
 box(3.441,15.675,.198,6.981,.336,.228,white)
 box(3.441,15.863,-.136,7.045,.076,.984,bronze)
 box(3.441,15.858,.309,7.041,.103,.155,bronze)
 for i in 2:
  var x=WEST[i]
  window_row(2,i,x)
  opening(2,i,0,x,6.124,1.102,1.721,true,.508)
 # Short return around the pair of barred windows.
 var roof=craft.layer(1)
 var left=pt(-.106,7.789,.91)
 var right=pt(6.979,7.789,.91)
 var up=Vector3.UP*.396-n*.774
 roof.quad(left,right,right+up,left+up,Vector3.UP,TILE)
 var base=Vector3.DOWN*.026
 roof.quad(left+base,right+base,right+up+base,left+up+base,Vector3.DOWN,COPPER)
 for j in 32:
  var x=.005+j*.221
  craft.tube(pt(x,7.823,.91),pt(x,8.219,.136),.112,TILE.lightened(.018*(j%4)),1,8)
 craft.tube(left,right,.076,COPPER,1,9)
 craft.tube(right,pt(6.983,7.658,.269),.071,COPPER,1,9)
 frame(B,C)
 wall(15.897,7.549)
 box((length+1.805)*.5,16.062,.098,length-1.785,.498,.084,render)
 cornice(16.311,1.805)
 downpipe(1.805,16.315)
 box((length+1.805)*.5,14.724,.163,length-1.784,.124,.147,white)
 for i in range(2,6):
  var x=WEST[i]-A.distance_to(B)
  if i==3:
   for j in 3:opening(4,i,j,x,[7.216,11.602,13.498][j],.991,[2.13,1.603,1.512][j])
   opening(4,i,3,x,15.192,.793,.411)
  else:
   window_row(4,i,x)
   if i!=5:opening(4,i,0,x,6.176,1.078,1.768,true)
 for i in 2:opening(4,4+i,4,9.861+i*2.507,17.274,.936,1.582)
 for x in [14.389,15.142]:
  box(x,6.214,.274,.682,.953,.339,white)
  box(x,6.214,.459,.591,.862,.047,stone)
  box(x+.214,6.214,.483,.033,.125,.068,bronze)
 box(6.981,5.326,.19,.427,.498,.144,white)
 gable()

# Captured vertices of the 27 sloped triangles used by the local and city scenes.
const P=[
 Vector3(335.6999, 18.6739, -152.4706),
 Vector3(346.2194, 16.3439, -150.2809),
 Vector3(336.189, 16.3141, -149.1),
 Vector3(345.7694, 16.5539, -150.5403),
 Vector3(346.1992, 16.534, -150.5602),
 Vector3(345.4298, 20.6439, -156.4409),
 Vector3(337.26, 20.6941, -155.5705),
 Vector3(334.889, 18.7441, -157.961),
 Vector3(340.1392, 16.3439, -161.7106),
 Vector3(337.8394, 18.6539, -158.3712),
 Vector3(340.1095, 16.0541, -162.0909),
 Vector3(345.4892, 16.384, -162.1807),
 Vector3(345.6697, 18.4939, -159.3601),
 Vector3(345.2589, 18.484, -159.3301),
 Vector3(334.4295, 16.3939, -161.0809),
 Vector3(337.1994, 18.664, -164.2507),
 Vector3(334.0293, 16.3239, -163.8105),
 Vector3(338.0591, 16.4641, -170.1401),
 Vector3(336.8694, 18.6441, -167.7309),
 Vector3(334.1089, 16.074, -170.0802),
 Vector3(338.7893, 16.534, -170.1401),
 Vector3(333.6791, 15.334, -166.7209),
 Vector3(333.3193, 15.2739, -170.0703),
 Vector3(333.8797, 15.3739, -164.8604),
 Vector3(334.0293, 15.434, -163.8105),
 Vector3(339.5693, 15.7741, -170.1501)]
const PLAN=[[0,1,2],[0,3,1],[3,4,1],[0,5,3],[6,5,0],[7,6,0],[8,9,10],[11,9,8],[12,13,11],[13,9,11],[9,7,14],[5,9,13],[5,7,9],[5,6,7],[15,14,16],[15,9,14],[17,18,19],[20,18,17],[19,21,22],[19,23,21],[19,24,23],[19,15,24],[18,15,19],[10,20,25],[9,20,10],[9,18,20],[9,15,18]]

func gable():
 var a=pt(3.614,16.256,.151)
 var b=pt(7.172,20.672,.151)
 var c=pt(12.273,20.672,.151)
 var e=pt(length,16.256,.151)
 var face=craft.layer(1)
 face.quad(a,b,c,e,n,Color("eedbcc"))
 var top=[a,b,c,e]
 var back=[P[14],P[7],P[0],P[2]]
 for j in 3:
  var u=top[j]
  var v=top[j+1]
  face.quad(u,v,back[j+1],back[j],Vector3.UP,TILE)
  craft.tube(u,v,.084,COPPER,1,9)
  craft.tube(u-Vector3.UP*.15,v-Vector3.UP*.15,.097,Color("eadbc9"),1,9)
 face.quad(b,c,P[0],P[6],Vector3.UP,TILE)
 face.quad(b,P[6],P[7],b,Vector3.UP,TILE)
 craft.tube(b,P[6],.096,COPPER,1,8)
 craft.tube(c,P[6],.096,COPPER,1,8)
func tiles():
 var skin=craft.layer(1)
 # The measured roof steps down 89 cm at the wing. Close the exposed cheek.
 var lift=Vector3.UP*.071
 skin.quad(P[24]+lift,P[16]+lift,P[15]+lift,P[24]+lift,Vector3.FORWARD,COPPER)
 skin.quad(P[24]+lift,P[16]+lift,P[15]+lift,P[24]+lift,Vector3.BACK,COPPER)
 craft.tube(P[16]+lift,P[15]+lift,.072,COPPER,1,7)
 for tri in PLAN:
  var corners=[P[tri[0]],P[tri[1]],P[tri[2]]]
  corners.sort_custom(func(a,b):return a.y<b.y)
  var a=corners[0]+Vector3.UP*.049
  var b=corners[1]+Vector3.UP*.049
  var c=corners[2]+Vector3.UP*.049
  var mid=a.lerp(c,(b.y-a.y)/(c.y-a.y))
  for half in [[a,a,b,mid],[b,mid,c,c]]:
   var rise=half[2].y-half[0].y
   if rise<.001:continue
   var rows=ceili(rise/.154)
   var count=maxi(1,ceili(maxf(half[0].distance_to(half[1]),half[2].distance_to(half[3]))/.29))
   for j in rows:
    var s=float(j)/rows
    var t=float(j+1)/rows
    var u=half[0].lerp(half[2],s)
    var v=half[1].lerp(half[3],s)
    var w=half[1].lerp(half[3],t)
    var r=half[0].lerp(half[2],t)
    for k in count:
     var f=float(k)/count
     var g=float(k+1)/count
     var tone=TILE.lerp(Color("ce734d"),rng.randf_range(.04,.698))
     var left=u.lerp(v,f)
     var right=u.lerp(v,g)
     skin.quad(left+Vector3.UP*.024,right+Vector3.UP*.024,r.lerp(w,g),r.lerp(w,f),Vector3.UP,tone)
    var outward=(u-r).slide(Vector3.UP).normalized()
    skin.quad(u,v,v+Vector3.UP*.024,u+Vector3.UP*.024,outward,COPPER)
 for pair in [[18,15],[15,9],[18,19],[18,20],[5,6],[9,13]]:
  craft.tube(P[pair[0]]+Vector3.UP*.098,P[pair[1]]+Vector3.UP*.098,.116,TILE,1,9)
 for p in [Vector3(336.946,18.442,-163.12),Vector3(337.861,19.317,-159.413)]:
  d.box(p,Vector3(.899,3.257,1.441),red,.126)
  d.box(p+Vector3.UP*1.633,Vector3(1.007,.122,1.563),bronze,.126)
  for i in [-1,0,1]:
   var tip=p+Vector3.UP*1.641+Vector3(.051,0.,.409)*i
   craft.tube(tip,tip+Vector3.UP*.253,.089,IRON,1,8)

func courtyard():
 frame(Vector3(339.57,0.,-170.15),A)
 wall(15.762,7.526)
 downpipe(length-.162,15.557)
 var turns=[D,Vector3(346.2,0.,-150.56),Vector3(345.77,0.,-150.54),Vector3(345.26,0.,-159.33),Vector3(345.67,0.,-159.36),Vector3(345.49,0.,-162.18)]
 for i in 5:
  frame(turns[i],turns[i+1])
  var ceiling=[16.347,16.538,16.514,18.493,16.396][i]
  wall(ceiling,7.56)
  for x in [0.,length]:
   box(x,(ceiling+7.56)*.5,.018,.283,ceiling-7.56,.267,render)
   box(x,5.318,.023,.312,4.478,.284,stone)
  if i==2:
   var ridge=pt(5.914,20.671,.149)
   craft.layer(1).quad(pt(0.,16.493,.149),ridge,pt(length,18.492,.149),pt(length,16.493,.149),n,Color("eedbcc"))
   craft.tube(pt(0.,16.493,.149),ridge,.076,COPPER,1,8)
   craft.tube(pt(length,18.492,.149),ridge,.076,COPPER,1,8)
  if i==4:
   craft.layer(1).quad(pt(0.,16.36,.149),pt(0.,18.49,.149),pt(length,16.397,.149),pt(length,16.36,.149),n,Color("eedbcc"))
 frame(Vector3(345.49,0.,-162.18),Vector3(340.14,0.,-161.71))
 wall(16.341,7.56)
 for k in 2:
  var y=8.186+3.517*k
  box(2.623,y,.68,5.118,.134,1.417,stone)
  for x in [.609,2.603,4.582]:
   craft.tube(pt(x,y-.687,.118),pt(x,y-.054,1.308),.043,IRON,1,7)
  for dy in [.178,.532,1.112]:box(2.623,y+dy,1.375,5.118,.042,.053,bronze)
  for i in 29:box(.103+.18*i,y+.584,1.375,.027,1.116,.035,bronze)
  for x in [.103,5.143]:
   box(x,y+1.102,.743,.064,.043,1.286,bronze)
   for i in 7:box(x,y+.569,.228+.159*i,.028,1.09,.028,bronze)
  for i in 3:
   var x=.991+i*1.613
   opening(11,i,k+1,x,y+1.297,.984,2.351)
 frame(Vector3(340.14,0.,-161.71),Vector3(339.57,0.,-170.15))
 wall(15.762,7.56)
 downpipe(1.738,15.623)

func build(scene):
 d=scene
 rng.seed=13612
 stone=d.material("bfa594",.952)
 render=d.material("ead6cb",.938)
 wood=d.material("4e312a",.702)
 bronze=d.material("392c29",.513,.339)
 dark=d.material("2d2421",.9)
 white=d.material("f5ece0",.933)
 red=d.material("964936",.824)
 d.entrance_points["E08F"]=[]
 west()
 front()
 courtyard()
 tiles()
 var node=MeshInstance3D.new()
 node.name="Zydowska12"
 node.mesh=craft.bake()["shell"]
 node.visibility_range_end=132.
 d.add_child(node)
 if "--spot660" in OS.get_cmdline_user_args() or d.measuring:print("TW_Z12 ",JSON.stringify([holes,[door.x,door.y,door.z]]))

static func probes(space):
 var shape=CapsuleShape3D.new()
 shape.height=1.79
 shape.radius=.351
 var q=PhysicsShapeQueryParameters3D.new()
 q.shape=shape
 q.collision_mask=1
 var lanes=[]
 for pair in [[A,B,1.462,30],[B,C,1.392,88],[C,D,.779,53],[D,Vector3(345.26,0.,-159.33),.986,47]]:
  var row=[]
  var ax_=pair[0].direction_to(pair[1])
  var width=pair[0].distance_to(pair[1])
  for j in pair[3]:
   var p=pair[0]+ax_*width*((j+.5)/pair[3])+ax_.cross(Vector3.UP)*pair[2]
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*6.823,p+Vector3.UP*2.434,1))
   if not hit:return false
   q.transform=Transform3D(Basis.IDENTITY,hit.position+Vector3.UP*.963)
   if not space.intersect_shape(q,1).is_empty():
    push_error("Zydowska 12 obstructed "+str(p))
    return false
   row.append(hit.position.y)
  lanes.append(row)
 print("TW_Z12_FOOT ",JSON.stringify(lanes))
 return true
