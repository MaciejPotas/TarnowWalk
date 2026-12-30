extends RefCounted

# D648 and DBAB. Clockwise ground rings, +Z in the wall frame points out.
# The district owns measured collision triangles and the roof. Only these
# street edges replace generic joinery. See docs/v660/historic.md.
const EDGES={"D648":[0,1,12],"DBAB":[0,1,7]}
const LIME=Color("f3e7d0")
const LIGHT=Color("fbf6ec")
const ASH=Color("73685d")
const SAND=Color("cab78e")
const CORAL=Color("c56859")
const OAK=Color("523329")
const IRON=Color("32383b")
const BRASS=Color("b19a63")
const SIDES=[-1.,1.]
var d
var f:Transform3D
var yaw:float
var span:float
var sill:float
var eave:float
var glass
var parcel
var arc_points=[]
var arc_normals=[]
var surface
var entries=0
var axes=0

static func panel(district,key,index,u,v,low,high,front):
 if not EDGES.has(key) or index not in EDGES[key]:return false
 var builder=new()
 builder.d=district
 builder.parcel=key
 builder.sill=low
 builder.eave=high
 builder.frame(u,v)
 assert(builder.f.basis.z.dot(front)>.999)
 if key=="DBAB" and index==0:
  builder.corner(u,v)
 else:
  builder.wall(key=="DBAB",false)
  if key=="DBAB":builder.red(index)
  else:builder.ivory(index)
 if district.measuring:
  print("TW660 walowa27 ",JSON.stringify([key,index,u.x,u.y,v.x,v.y,low,high,builder.axes,builder.entries]))
 return true

func frame(u,v):
 var vec=v-u
 span=vec.length()
 yaw=atan2(-vec.y,vec.x)
 f=Transform3D(Basis(Vector3.UP,yaw),Vector3(u.x,0.,u.y))

func box(x,y,z,w,h,depth,tone,tilt=0.):
 d.box(f*Vector3(x,y,z),Vector3(w,h,depth),d.plaster,yaw,tone,0.,tilt)

func band(y,z,h,depth,tone,over=.0):
 if not surface:
  box(span*.5,y,z,span+over,h,depth,tone)
  return
 # Adjacent curved sections share vertices exactly. There are no overlapping
 # horizontal caps where the ledges and stone bands wrap around the corner.
 var rise=Vector3.UP*h
 for j in range(1,arc_points.size()):
  var n=arc_normals[j-1]
  var m=arc_normals[j]
  var a=arc_points[j-1]+n*(z+depth*.5)+Vector3.UP*(y-h*.5)
  var b=arc_points[j]+m*(z+depth*.5)+Vector3.UP*(y-h*.5)
  var c=a-n*depth
  var e=b-m*depth
  surface.quad(a,b,b+rise,a+rise,n+m,tone,[n,m,m,n])
  surface.quad(a+rise,b+rise,e+rise,c+rise,Vector3.UP,tone)
  surface.quad(c,e,b,a,Vector3.DOWN,tone)

func grade(x):
 var p=f*Vector3(x,0.,.27)
 return d.height(p.x,p.z)

func label(x,y,z,value,size,col):
 var sign=Label3D.new()
 sign.text=value
 sign.font_size=84
 sign.pixel_size=size/74.
 sign.modulate=col
 sign.outline_size=0
 sign.double_sided=false
 sign.visibility_range_end=43.
 sign.visibility_range_end_margin=6.
 sign.transform=f*Transform3D(Basis.IDENTITY,Vector3(x,y,z))
 d.add_child(sign)

func wall(salmon,curve):
 var over=.075 if curve else .012
 band((sill+eave)*.5,-.008,eave-sill,.144,CORAL if salmon else Color("e1d6be"),over)
 var shoulder=9.18 if salmon else 9.38
 var bottom=5.28 if salmon else 6.01
 band((sill+shoulder)*.5,.075,shoulder-sill,.07,SAND if salmon else Color("c9b99b"),over)
 band((bottom+sill)*.5,.122,bottom-sill,.094,ASH,over)
 if salmon:
  for j in 4:band(5.586+.962*j,.119,.468,.062,LIGHT,over)
 else:
  for j in 7:band(6.23+.46*j,.117,.037,.044,ASH,over)
 band(shoulder,.118,.15,.235,LIME,over)
 band(shoulder+.128,.136,.112,.31,LIGHT,over)
 if not salmon:
  band(13.875,.079,.186,.142,LIME,over)
  band(14.03,.099,.085,.184,LIGHT,over)
 band(eave-.714,.089,.37,.136,LIME,over)
 band(eave-.489,.118,.098,.257,SAND,over)
 band(eave-.337,.147,.207,.334,LIGHT,over)
 band(eave-.161,.211,.171,.414,LIME,over)
 band(eave-.046,.25,.081,.485,IRON,over)
 if not curve:
  var n=maxi(1,floori(span/.57))
  for j in n:
   box((j+.5)*span/n,eave-.671,.207,.192,.251,.188,LIGHT)

func upper(x,y,w,h,white,salmon,lit):
 axes+=1
 var frame_color=Color("eae2ca") if white else Color("594b40")
 var head=y+.5*h
 var foot=y-.5*h
 # A recessed dark bed sits behind the leaves, side reveals and projecting sill.
 box(x,y,.097,w+.196,h+.215,.098,ASH)
 box(x,y,.162,w,h,.061,frame_color)
 d.box(f*Vector3(x,y,.197),Vector3(w-.145,h-.153,.039),d.panes[int(lit)],yaw)
 box(x,y,.227,.072,h-.038,.054,frame_color)
 box(x,y+.204*h,.235,w,.084,.063,frame_color)
 if white:
  for s in SIDES:box(x+s*w*.225,y+.35*h,.24,.036,h*.238,.041,frame_color)
 for s in SIDES:
  box(x+s*(w*.5+.086),y,.156,.162,h+.137,.173,LIME)
  box(x+s*(w*.5+.154),y,.19,.04,h+.175,.117,LIGHT)
 box(x,foot-.088,.213,w+.504,.141,.378,LIGHT)
 box(x,foot+.004,.222,w+.526,.035,.394,ASH)
 box(x,head+.123,.147,w+.393,.224,.19,LIME)
 if salmon:
  box(x,head+.319,.149,w+.509,.185,.238,LIGHT)
  for s in SIDES:
   box(x+s*w*.48,head+.15,.229,.113,.242,.085,SAND)
   box(x+s*w*.445,foot-.241,.145,.154,.172,.177,LIME)
 else:
  box(x,head+.274,.181,w+.551,.084,.315,LIGHT)
  box(x,head+.188,.252,.204,.163,.119,LIGHT)
  if y<13.:box(x,foot-.328,.088,w-.107,.273,.074,LIME)

func shop(x,w,kind,door):
 var floor_y=grade(x)
 var top=8.13
 var base=floor_y+(.009 if door else .317)
 var h=top-base
 var mid=base+h*.5
 var frame_color=[Color("344a3c"),OAK,Color("573331"),IRON][kind]
 box(x,mid,.155,w+.19,h+.159,.117,LIME)
 box(x,mid,.227,w,h,.087,frame_color)
 box(x,mid,.282,w-.149,h-.173,.062,Color("352b29"))
 if door:
  for s in SIDES:
   var px=x+s*w*.239
   d.box(f*Vector3(px,mid+.206,.334),Vector3(w*.406,h-.599,.047),d.panes[int(kind==2)],yaw)
   box(px,base+.24,.337,w*.411,.276,.063,frame_color)
   box(x+s*.092,base+1.065,.421,.036,.313,.081,BRASS)
  box(x,mid,.373,.069,h-.086,.066,frame_color)
  box(x,top-.489,.378,w,.079,.093,frame_color)
  threshold(x,w,h,base)
 else:
  if not glass:
   glass=ShaderMaterial.new()
   glass.shader=preload("res://v660/shops.gdshader")
   glass.set_shader_parameter("powder",d.a.detail.fields.powder)
  var colors=[Color("b8a95c"),Color("be6557"),Color("8caab2"),Color("8c9566"),Color("e1c4a4")]
  if kind==1:
   # Three garment forms and a brass rail.
   box(x,top-.47,.36,w-.152,.052,.075,BRASS)
   for j in 3:
    var px=x+(j-1)*w*.268
    box(px,mid+.213,.354,.047,h-.798,.043,BRASS)
    box(px,mid-.094,.386,w*.212,.94,.068,colors[(j+1)%5])
    for s in SIDES:box(px+s*w*.103,mid+.151,.399,.108,.532,.057,colors[(j+1)%5],s*.34)
  else:
   var count=clampi(roundi(w/.29),4,10)
   for j in 2:
    var sy=base+.314+j*.575
    box(x,sy,.382,w-.103,.066,.136,OAK if kind==2 else SAND)
    for k in count:
     var a=(k+.5)/count-.5
     var hh=.133+.044*((j*7+k*3+kind)%5)
     box(x+a*(w-.227),sy+.033+hh*.5,.377,(w-.234)*.77/count,hh,.093,colors[(j*3+k+kind)%5])
  d.box(f*Vector3(x,mid,.48),Vector3(w-.124,h-.134,.016),glass,yaw)
  for s in SIDES:box(x+s*(w*.5-.041),mid,.373,.083,h,.286,frame_color)
  box(x,mid,.492,.069,h,.059,frame_color)
  box(x,top-.45,.513,w,.074,.053,frame_color)
  box(x,base-.053,.361,w+.16,.121,.38,ASH)

func threshold(x,w,h,base):
 var pt=f*Vector3(x,base+h*.5,0.)
 var key=parcel
 if not d.entrance_points.has(key):d.entrance_points[key]=[]
 d.entrance_points[key].append([pt,f.basis.z,f.basis.x,h])
 box(x,base+.009,.283,w+.097,.088,.503,ASH)
 entries+=1

func gate(x,w):
 var base=grade(x)
 var rise=w*.5
 var y=base+2.464
 box(x,(base+y)*.5,.186,w,y-base,.159,OAK)
 for j in 24:
  var dx=(j-11.5)*w/24.
  var hh=sqrt(maxf(0.,rise*rise-dx*dx))
  box(x+dx,y+hh*.5,.19,w/24.,hh,.142,IRON)
 for j in 19:
  var angle=(j+.5)*PI/19.
  var r=rise+.134
  box(x+cos(angle)*r,y+sin(angle)*r,.228,.177 if j!=9 else .209,.317 if j!=9 else .44,.29,LIGHT if j%2==0 else SAND,angle-PI*.5)
 for s in SIDES:
  box(x+s*(rise+.126),y-1.232,.196,.282,2.533,.242,LIME)
  box(x+s*(rise+.126),y,.245,.407,.138,.319,LIGHT)
  box(x+s*.102,base+1.13,.345,.051,.23,.112,BRASS)
  for j in 3:
   box(x+s*w*.244,base+.437+j*.764,.295,w*.382,.657,.11,Color("734a39"))
   box(x+s*w*.244,base+.437+j*.764,.35,w*.307,.517,.049,OAK)
 threshold(x,w,2.47,base)

func pipe(x):
 var a=grade(x)+.11
 box(x,(eave+a)*.5,.285,.128,eave-a,.157,IRON)
 for j in 5:box(x,a+.83+j*2.35,.298,.164,.071,.174,ASH)

func red(index):
 if index==7:
  # Rybna. The carriage gate is at the southern end.
  gate(1.973,2.387)
  for x in [5.083,8.243]:upper(x,6.912,1.321,2.256,false,false,false)
  box(11.562,11.762,.155,1.457,13.254,.202,SAND)
  for j in 10:box(11.562,5.473+j*1.225,.266,1.465,.056,.067,LIME)
  for j in 4:box(11.104+j*.304,7.127,.31,.095,3.456,.09,LIGHT)
  pipe(3.616)
  d.wall_lamp(f*Vector3(10.,8.675,0.),f.basis.x,f.basis.z,yaw)
 else:
  # Wałowa. OSM shop positions are used to order the two premises.
  for row in [[2.122,2.407,2,false],[4.379,1.321,2,true],[6.282,1.667,2,false],[8.314,1.333,3,true],[11.051,3.232,3,false]]:
   shop(row[0],row[1],row[2],row[3])
  box(4.034,8.597,.286,6.277,.721,.275,Color("592e31"))
  label(4.034,8.592,.443,"G R A N D A",.357,LIME)
  box(10.211,8.594,.283,5.342,.725,.242,Color("384657"))
  label(10.211,8.59,.424,"GRY I KARTY",.315,LIGHT)
  pipe(13.208)
  d.wall_lamp(f*Vector3(7.352,8.52,0.),f.basis.x,f.basis.z,yaw)
 var rhythm=[1.994,5.083,8.243,11.562] if index==7 else [1.681,4.963,8.389,11.753]
 for j in rhythm.size():
  var x=rhythm[j]
  upper(x,11.587,1.446,2.605,false,true,j==1)
  upper(x,15.711,1.438,2.355,false,true,j==3)
  if j==3 and index==7:continue
  box(x,10.031,.126,1.594,.238,.136,SAND)

func ivory(index):
 var side=index==1
 var rhythm=[2.141,5.363,8.364,11.417,14.475,17.549,20.692,23.318] if side else ([1.844,4.59,7.368,10.228,13.025] if index==12 else [1.775,4.463,7.249,10.087,13.682,16.54,19.373,22.407])
 for j in rhythm.size():
  var x=rhythm[j]
  upper(x,11.596,1.286,2.318,true,false,(j+index)%4==2)
  upper(x,15.968,1.249,2.161,true,false,(j+index)%5==3)
 if side:
  for j in rhythm.size():
   var x=rhythm[j]
   var h=8.94-grade(x)-.343
   if j==3:
    shop(x,1.347,0,true)
   else:
    upper(x,8.81-h*.5,1.163,h-.14,false,false,false)
  d.wall_lamp(f*Vector3(11.071,9.079,0.),f.basis.x,f.basis.z,yaw)
  pipe(span-.392)
 elif index==0:
  for row in [[2.157,2.67,false],[4.64,1.407,true],[7.38,3.212,false],[10.732,2.874,false]]:
   shop(row[0],row[1],0,row[2])
  box(6.497,8.62,.274,11.529,.843,.254,Color("247348"))
  label(6.497,8.578,.432,"Żabka",.449,LIGHT)
  gate(14.944,2.593)
  for x in [18.32,21.777]:upper(x,7.534,1.419,2.057,false,false,false)
  pipe(.345)
  pipe(span-.352)
  d.wall_lamp(f*Vector3(12.991,8.472,0.),f.basis.x,f.basis.z,yaw)
 else:
  for row in [[2.03,2.775,false],[5.415,3.279,false],[8.403,1.571,true],[11.743,3.849,false]]:
   shop(row[0],row[1],1,row[2])
  box(7.198,8.682,.255,13.144,.829,.236,Color("51414b"))
  label(7.198,8.66,.399,"S E S I L",.399,LIME)
  d.wall_lamp(f*Vector3(.456,8.545,0.),f.basis.x,f.basis.z,yaw)

func corner(u,v):
 # Curve between measured end points. Midpoint is 22 cm outside the
 # bevel, keeping the visible wall close to the surveyed collision.
 var control=u.lerp(v,.5)+Vector2(f.basis.z.x,f.basis.z.z)*.44
 var shell=preload("res://v660/models.gd").new()
 surface=shell.layer(1)
 for j in 11:
  var t=j*.1
  var a=u.lerp(control,t)
  var b=control.lerp(v,t)
  var pt=a.lerp(b,t)
  arc_points.append(Vector3(pt.x,0.,pt.y))
  arc_normals.append(Vector3(a.y-b.y,0.,b.x-a.x).normalized())
 wall(true,true)
 var node=MeshInstance3D.new()
 node.name="RybnaCurve"
 node.mesh=shell.bake()["shell"]
 node.visibility_range_end=148.
 d.add_child(node)
 surface=null
 var x=span*.5
 var y=13.2
 box(x,y,.355,.813,1.077,.177,LIME)
 box(x,y,.455,.702,.821,.078,SAND)
 for j in 22:
  var angle=j*TAU/22.
  box(x+.495*cos(angle),y+.629*sin(angle),.464,.161,.119,.162,LIGHT,angle)
 for s in SIDES:
  for j in 3:
   box(x+s*(.488+j*.068),y+.244-j*.196,.526,.161,.248,.18,LIME,-s*.55)
  box(x+s*.199,y-.761,.479,.586,.144,.139,LIGHT,s*.384)
 box(x,y+.814,.466,.317,.286,.245,LIGHT,.785)
 # Original, unlettered bronze street sculpture, simplified features.
 sculpture(x,grade(x))

func sculpture(x,ground):
 var m=preload("res://v660/models.gd").new()
 var bronze=Color("4c5049")
 var edge=Color("797464")
 var shadow=Color("383f40")
 m.box(Vector3(0,.026,0),Vector3(.686,.085,.474),shadow,2,.028)
 for s in SIDES:
  var shoe=Vector3(s*.163,.132,.066*s)
  var knee=Vector3(s*.122,.542,.066*s+.056)
  m.box(shoe,Vector3(.141,.143,.322),bronze,2,.062)
  m.tube(shoe,knee,.089,bronze,2,12)
  m.tube(knee,Vector3(s*.116,.973,-.035),.116,bronze,2,12)
 m.box(Vector3(0,1.129,-.034),Vector3(.505,.765,.361),bronze,2,.142)
 m.box(Vector3(0,.876,-.043),Vector3(.581,.354,.427),bronze,2,.094)
 for s in SIDES:
  var elbow=Vector3(s*.303,1.136,.045)
  var hand=Vector3(s*.157,1.262,.273)
  m.tube(Vector3(s*.207,1.413,-.034),elbow,.103,bronze,2,12)
  m.tube(elbow,hand,.092,bronze,2,12)
  m.box(hand,Vector3(.093,.132,.086),edge,2,.038)
  m.tube(Vector3(s*.14,1.469,.131),Vector3(0,1.168,.167),.033,edge,2)
 m.box(Vector3(.015,1.649,.009),Vector3(.278,.359,.291),bronze,2,.129)
 m.tube(Vector3(0,1.794,.007),Vector3(.026,1.877,.005),.19,shadow,2,16)
 m.box(Vector3(.036,1.78,.139),Vector3(.213,.043,.151),edge,2,.019)
 m.box(Vector3(0,1.242,.306),Vector3(.271,.174,.059),bronze,2,.024)
 var node=MeshInstance3D.new()
 node.name="RybnaBronze"
 node.mesh=m.bake()["shell"]
 node.transform=f*Transform3D(Basis(Vector3.UP,.18),Vector3(x,ground,.697))
 node.visibility_range_end=78.
 d.add_child(node)

