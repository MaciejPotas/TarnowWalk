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
var display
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
 if builder.display:builder.display.finish(builder)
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
 box(x,mid,.129,w+.19,h+.159,.091,LIME)
 if door:
  box(x,mid,.227,w,h,.087,frame_color)
  box(x,mid,.282,w-.149,h-.173,.062,Color("352b29"))
  for s in SIDES:
   var px=x+s*w*.239
   d.box(f*Vector3(px,mid+.206,.334),Vector3(w*.406,h-.599,.047),d.panes[int(kind==2)],yaw)
   box(px,base+.24,.337,w*.411,.276,.063,frame_color)
   box(px,base+.24,.377,w*.335,.197,.025,BRASS if kind==2 else ASH)
   box(x+s*.092,base+1.065,.421,.036,.313,.081,BRASS)
   for y in [.935,1.195]:box(x+s*.092,base+y,.389,.036,.039,.096,BRASS)
  box(x,mid,.373,.069,h-.086,.066,frame_color)
  box(x,top-.489,.378,w,.079,.093,frame_color)
  threshold(x,w,h,base)
 else:
  if not glass:
   glass=ShaderMaterial.new()
   glass.shader=preload("res://v660/shops.gdshader")
   glass.set_shader_parameter("powder",d.a.detail.fields.powder)
   display=preload("res://v660/walowa_shops.gd").new()
  display.window(x,base,w,h,kind)
  d.box(f*Vector3(x,mid,.52),Vector3(w-.124,h-.064,.013),glass,yaw)
  for s in SIDES:
   box(x+s*(w*.5-.041),mid,.354,.089,h,.372,frame_color)
   box(x+s*(w*.5-.056),mid,.544,.017,h,.019,BRASS if kind in [1,2] else ASH)
  if kind!=2:box(x,mid,.54,.045,h,.051,frame_color)
  box(x,top-.37,.535,w,.067,.042,frame_color)
  box(x,top-.037,.351,w,.074,.401,frame_color)
  box(x,base-.053,.361,w+.16,.121,.407,ASH)
  box(x,base+.037,.519,w,.076,.059,frame_color)
  if kind==2:
   for j in 5:box(x+(j-2)*w*.17,top-.181,.541,.026,.316,.035,BRASS)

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
  fluting(11.562,7.198,1.457,3.948)
  for j in 2:
   var px=12.719+j*.805
   box(px,6.531,.166,.436,.282,.066,ASH)
   box(px,6.531,.201,.397,.247,.033,SAND)
   for k in 3:box(px,6.482+k*.048,.221,.243-.028*k,.014,.012,IRON)
  pipe(3.616)
  d.wall_lamp(f*Vector3(10.,8.675,0.),f.basis.x,f.basis.z,yaw)
 else:
  # Wałowa. OSM shop positions are used to order the two premises.
  for row in [[2.122,2.407,2,false],[4.379,1.321,2,true],[6.282,1.667,2,false],[8.314,1.333,3,true],[11.051,3.232,3,false]]:
   shop(row[0],row[1],row[2],row[3])
  box(4.034,8.597,.286,6.277,.721,.275,Color("592e31"))
  for s in SIDES:
   box(4.034,8.597+s*.291,.434,6.162,.026,.035,BRASS)
   box(4.034+s*3.072,8.597,.434,.026,.59,.035,BRASS)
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
  if j==3 and index==7:
   # The two framed openings above the fluted pier are blind.
   fluting(x,11.587,1.45,2.608)
   fluting(x,15.711,1.441,2.358)
   continue
  box(x,10.031,.126,1.594,.238,.136,SAND)

func fluting(x,y,w,h):
 box(x,y,.271,w,h,.071,SAND)
 for j in 8:
  var px=x+w*((j+.5)/8.-.5)
  box(px,y,.31,.063,h-.055,.024,Color("b19c76"))
  box(px-.037,y,.326,.022,h-.063,.021,Color("d9c99f"))
 for s in SIDES:box(x,y+s*(h*.5-.025),.308,w+.021,.055,.091,ASH)

func ivory(index):
 var side=index==1
 var rhythm=[2.141,5.363,8.364,11.417,14.475,17.549,20.692,23.318] if side else ([1.844,4.59,7.368,10.228,13.025] if index==12 else [1.775,4.463,7.249,10.087,13.682,16.54,19.373,22.407])
 for j in rhythm.size():
  var x=rhythm[j]
  upper(x,11.596,1.286,2.318,true,false,(j+index)%4==2)
  upper(x,15.968,1.249,2.161,true,false,(j+index)%5==3)
 if side:
  # Follow the slope from Wałowa up to the Basteja. Leave the door clear.
  var stones=ceili(span/.46)
  var step=span/stones
  for k in stones:
   var center=(k+.5)*step
   if absf(center-rhythm[3])<.75+step*.5:continue
   var y=grade(center)
   box(center,y+.186,.162,step-.004,.638,.108,ASH)
   box(center,y+.489,.183,step-.005,.054,.126,Color("998771"))
  for j in rhythm.size():
   var x=rhythm[j]
   var h=8.94-grade(x)-.973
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
 cartouche(x)
 sculpture(x,grade(x))

func ornament(m,title,pos,angle):
 var node=MeshInstance3D.new()
 node.name=title
 node.mesh=m.bake()["shell"]
 node.transform=f*Transform3D(Basis(Vector3.UP,angle),pos)
 node.visibility_range_end=78.
 d.add_child(node)

func cartouche(x):
 var m=preload("res://v660/models.gd").new()
 var out=Vector3.BACK
 var o=Vector3.ZERO
 m.tube(o,out*.21,.641,LIME,1,36)
 m.tube(out*.21,out*.236,.499,Color("d9cdb7"),1,36)
 m.ring(out*.226,out,.526,.061,LIGHT,1,36)
 m.ring(out*.243,out,.397,.018,LIME,1,32)
 for j in 18:
  var dir=Vector3(cos(j*TAU/18.),sin(j*TAU/18.),0.)
  m.tube(dir*.604+out*.144,dir*.604+out*.26,.059,LIGHT,1,8)
 for s in SIDES:
  # Raised scrolls, with the bottom folds turned away from the ribbons.
  for row in 2:
   var pivot=Vector3(s*.667,.366-row*.762,.236)
   var last=pivot+Vector3(s*.193,0.,0.)
   for j in range(1,20):
    var a=j*.397
    var pt=pivot+Vector3(s*cos(a),sin(a)*(1.-2.*row),0.)*(.193-.008*j)
    m.tube(last,pt,.035,LIGHT,1,8)
    last=pt
  for j in 4:
   var offset=Vector3(s*(.576+.059*j),.137-.114*j,.193)
   m.box(offset,Vector3(.157,.349,.134),LIME,1,.054,Basis(out,s*.515))
  m.box(Vector3(s*.45,-.66,.196),Vector3(.495,.147,.156),LIGHT,1,.046,Basis(out,-s*.408))
  m.box(Vector3(s*.171,-.669,.247),Vector3(.089,.464,.092),LIME,1,.031,Basis(out,s*.076))
  m.box(Vector3(s*.189,.726,.167),Vector3(.086,.311,.133),LIGHT,1,.03,Basis(out,-s*.297))
 m.box(Vector3(0,.676,.192),Vector3(.473,.137,.159),LIGHT,1,.039)
 m.box(Vector3(0,.8,.18),Vector3(.105,.259,.129),LIME,1,.04)
 for j in 3:
  var tip=Vector3((j-1)*.231,.894-.043*abs(j-1),.251)
  m.tube(tip,tip+out*.061,.065,LIGHT,1,10)
 ornament(m,"RybnaCartouche",Vector3(x,13.674,.251),0.)

func sculpture(x,ground):
 # Simplified street sculpture. Back of coat meets the curved wall.
 var m=preload("res://v660/models.gd").new()
 var bronze=Color("65675c")
 var edge=Color("93876e")
 var shadow=Color("404842")
 for s in SIDES:
  var shoe=Vector3(s*.102,.079,.065+s*.083)
  var knee=Vector3(s*.078,.486,.137+s*.091)
  var hip=Vector3(s*.103,.934,-.041)
  m.box(shoe+Vector3(0.,-.011,.044),Vector3(.127,.131,.299),bronze,2,.058,Basis(Vector3.UP,s*.147))
  m.tube(shoe,knee,.082,bronze,2,12)
  m.tube(knee,hip,.103,bronze,2,12)
  m.tube(knee-Vector3.UP*.036,knee+Vector3.UP*.058,.093,bronze,2,12)
  m.tube(shoe+Vector3.UP*.055,shoe+Vector3.UP*.099,.086,shadow,2,12)
 m.box(Vector3(0,1.202,-.027),Vector3(.442,.602,.331),bronze,2,.127,Basis(Vector3.RIGHT,.105))
 m.box(Vector3(0,.954,-.057),Vector3(.479,.307,.377),bronze,2,.097,Basis(Vector3.RIGHT,-.112))
 m.tube(Vector3(0,1.435,0),Vector3(0,1.602,.048),.086,bronze,2,12)
 for s in SIDES:
  var elbow=Vector3(s*.263,1.153,.038)
  var hand=Vector3(-.087,1.308,.338) if s<0. else Vector3(.231,.916,.166)
  m.tube(Vector3(s*.174,1.407,-.018),elbow,.091,bronze,2,12)
  m.tube(elbow,hand,.071,bronze,2,12)
  m.box(hand,Vector3(.11,.104,.115),edge,2,.044)
  m.tube(Vector3(s*.131,1.469,.105),Vector3(0,1.173,.157),.022,edge,2)
  m.box(Vector3(s*.114,1.391,.12),Vector3(.071,.154,.038),shadow,2,.013,Basis(Vector3.BACK,-s*.339))
 # Folded paper hanging from the forearm, with shallow ridges in the bronze.
 var fold=Basis(Vector3.RIGHT,-.238)*Basis(Vector3.BACK,.099)
 var paper=Vector3(.024,1.023,.261)
 m.box(paper,Vector3(.361,.61,.038),shadow,2,.017,fold)
 for j in 14:
  var length=.213+.019*((j*3)%5)
  m.box(paper+fold*Vector3(0,.249-j*.038,.02),Vector3(length,.011,.007),bronze,2,0.,fold)
 m.box(Vector3(.008,1.637,.044),Vector3(.225,.285,.248),bronze,2,.109)
 m.box(Vector3(.014,1.622,.168),Vector3(.043,.079,.051),bronze,2,.018)
 m.box(Vector3(.004,1.758,.044),Vector3(.315,.097,.308),shadow,2,.047,Basis(Vector3.BACK,.078))
 m.box(Vector3(.005,1.787,.038),Vector3(.259,.093,.26),bronze,2,.045)
 ornament(m,"RybnaBronze",Vector3(x,ground,.591),.176)
