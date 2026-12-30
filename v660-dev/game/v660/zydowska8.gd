extends RefCounted

# The south entrance and the centre on the north return share a parcel.
const C=Vector3(305.745,0.,-144.078)
const D=Vector3(316.015,0.,-145.588)
const K=Vector3(312.825,0.,-157.938)
const E=Vector3(311.875,0.,-162.718)
const F=Vector3(309.735,0.,-162.158)
const G=Vector3(308.255,0.,-169.878)
const H=Vector3(300.845,0.,-167.968)
const DOORS=[1.298,4.173,7.982]
const WINDOWS=[1.586,4.876,8.314]
const BROWN=Color("4b3224")
const PIPE=Color("41352f")
const CREAM=Color("ede6d7")
var d
var ax
var n
var a
var yaw
var width
var rose
var warm
var stone
var iron
var dark
var oak
var white
var detail=preload("res://v660/models.gd").new()
var bays=[]
var doors=[]
var steps=[]

func frame(start,stop):
 a=start
 ax=a.direction_to(stop)
 n=ax.cross(Vector3.UP)
 yaw=atan2(-ax.z,ax.x)
 width=start.distance_to(stop)

func at(x,y,z):
 return a+ax*x+Vector3.UP*y+n*z

func box(x,y,z,w,h,t,mat):
 d.box(at(x,y,z),Vector3(w,h,t),mat,yaw)

func base(x,z):
 return preload("res://v660/promenade.gd").floor_sample(d,at(x,0.,z))

func bay(side,k,i,x,y,w,h,door=false):
 var p=at(x,y,0.)
 bays.append([side,k,i,x,y,w,h,door])
 if d.measuring:d.survey_bays.append(["E08D",side,k,i,door,p.x,p.z,y,w,h])
 if door:
  doors.append([side,i,p.x,p.z,y,h])
  d.entrance_points["E08D"].append([p,n,ax,h])
  if d.measuring:d.survey_doors.append(["E08D",p,n,ax,h,w,side,i])

func wall(top):
 box(width*.5,(top+3.546)*.5,.098,width+.056,top-3.546,.072,rose)
 for band in [[.052,.101,.184],[.191,.139,.116]]:
  box(width*.5,top-band[0],.139+band[2]*.5,width+.113,band[1],band[2],warm)
 box(width*.5,top+.011,.318,width+.182,.099,.149,iron)

func pipe(x,top):
 var y=base(x,.266)
 detail.tube(at(x,y-.07,.266),at(x,top-.291,.266),.069,PIPE,1,10)
 detail.tube(at(x,top-.291,.266),at(x,top,.362),.07,PIPE,1,10)
 detail.tube(at(x,y-.07,.266),at(x,y+.957,.266),.092,PIPE,1,10)
 for k in 4:box(x,y+.98+1.972*k,.205,.211,.046,.183,iron)

func window(side,k,i,x,low,w,h,arch=false):
 var mid=low+h*.5
 var rise=.191 if arch else 0.
 var spring=low+h-rise
 bay(side,k,i,x,mid,w,h)
 box(x,mid-rise*.5,.162,w+.141,h-rise+.03,.099,dark)
 box(x,mid-rise*.5,.214,w,h-rise,.061,d.panes[(i+k)%3])
 for s in [-1,1]:
  box(x+s*(w*.5-.031),mid-rise*.5,.259,.079,h-rise,.071,white)
  box(x+s*(w*.5+.066),mid-rise*.5,.181,.093,h-rise+.083,.211,rose)
 box(x,low+.031,.262,w,.078,.073,white)
 box(x,low-.048,.249,w+.233,.096,.289,iron)
 var cross=low+h*.662
 box(x,cross,.269,w,.086,.084,white)
 if arch:
  box(x,(low+cross)*.5,.263,.077,cross-low,.087,white)
  for j in 12:
   var u=float(j)/12.
   var v=(j+1)/12.
   var l=at(x+w*(u-.5),spring,.244)
   var r=at(x+w*(v-.5),spring,.244)
   var f=l+Vector3.UP*(.023+rise*4.*u*(1.-u))
   var g=r+Vector3.UP*(.023+rise*4.*v*(1.-v))
   detail.layer(1).quad(l,r,g,f,n,Color("79828a"))
   detail.tube(f,g,.045,CREAM,1,7)
   detail.layer(1).quad(f,g,g-n*.154,f-n*.154,Vector3.DOWN,BROWN)
   detail.tube(f+Vector3.UP*.082-n*.026,g+Vector3.UP*.082-n*.026,.057,BROWN,1,6)
 else:
  box(x,low+h-.031,.262,w,.078,.073,white)
  box(x,mid,.263,.069,h,.081,white)
  box(x,low+h*.334,.267,w,.052,.059,white)

func leaf(x,low,w,h,z):
 box(x,low+h*.5,z,w,h,.091,oak)
 for j in 3:
  var y=low+h*(j+.5)/3.
  box(x,y,z+.046,w-.084,h/3.-.079,.057,dark)
  box(x,y,z+.077,w-.197,h/3.-.193,.034,oak)
  box(x,y+h/6.-.067,z+.082,w-.094,.028,.052,iron)
 for y in [low+.243,low+h-.243]:
  box(x,y,z+.103,w+.059,.047,.044,iron)

func entrance(i):
 var x=DOORS[i]
 var low=base(x,.434) if i!=2 else base(x,.949)+.294
 var w=[1.089,1.112,1.687][i]
 var top=8.892 if i!=2 else 9.036
 var h=top-low
 bay(9,0,i,x,low+h*.5,w,h,true)
 box(x,low+h*.5,.161,w+.183,h+.168,.107,dark)
 for s in [-1,1]:
  box(x+s*(w*.5+.113),low+h*.5,.204,.155,h+.212,.236,rose)
  box(x+s*(w*.5-.022),low+h*.5,.235,.093,h,.113,oak)
 box(x,top+.064,.196,w+.389,.186,.205,rose)
 if i==2:
  for s in [-1,1]:
   leaf(x+s*(w*.5+.477),low+.041,.812,h-.042,.321)
   # Fine gilt rules on the painted shutter panels.
   var gilt=Color("c49f50")
   for k in 3:
    var origin=at(x+s*(w*.5+.477),low+.041+(k+.5)*(h-.042)/3.,.418)
    for dy in [-.229,.229]:
     var c=origin+Vector3.UP*dy
     detail.tube(c-ax*.226,c+ax*.226,.009,gilt,1,6)
    for line in 4:
     var c=origin+Vector3.UP*(.108-.072*line)
     var span=.191-.028*((line+k)%3)
     detail.tube(c-ax*span,c+ax*span,.011,gilt,1,5)
   box(x+s*.392,low+h*.5+.014,.241,.694,h-.372,.059,d.panes[0])
   box(x+s*.392,low+h*.5+.014,.286,.699,.078,.061,oak)
  box(x,low+h*.5+.013,.257,.081,h-.026,.097,oak)
  box(x+.151,low+1.303,.327,.055,.328,.152,iron)
  for j in 2:
   var y=low-.147*j
   var z=.369+.364*j
   box(x,y-.162,z,w+.118,.324,.364,stone)
   box(x,y-.023,z,w+.168,.046,.389,warm)
   var body=d.barrier(at(x,y-.162,z),Vector3(w+.118,.324,.364))
   body.name="Z8Step"+str(j)
   body.rotation.y=yaw
   steps.append([j,z,y])
 else:
  leaf(x,low+.019,w-.114,h-.098,.223)
  box(x+.349,low+1.138,.322,.069,.209,.154,iron)
  box(x+.307,low+1.187,.413,.148,.029,.057,iron)
  box(x,low-.026,.184,w+.197,.171,.293,stone)

func street():
 frame(C,D)
 wall(14.135)
 for i in 3:
  window(9,1,i,WINDOWS[i],10.681,1.359,2.127,true)
  entrance(i)
 for x in [2.632,9.912]:
  var w=.411 if x<5. else .229
  var y=base(x,.201)+.455
  box(x,y,.173,w,.535,.162,dark)
  for i in 6:box(x+(i-2.5)*w*.15,y,.265,.022,.493,.05,iron)
 pipe(width-.202,14.114)

func east():
 frame(D,K)
 wall(14.153)
 for i in 2:
  window(8,1,i,[6.476,9.631][i],10.746,1.243,1.817)
  window(8,2,i,[6.475,9.628][i],14.354,1.119,1.594)
 bay(8,0,0,6.476,8.064,.492,.928)
 box(6.476,8.064,.178,.492,.928,.141,dark)
 box(6.476,7.597,.267,.589,.086,.211,stone)
 for j in 5:box(6.291+j*.091,8.064,.256,.023,.883,.041,iron)
 var peak=at(9.229,17.392,.139)
 var join=at(width,16.029,.139)
 var clay=Color("d9a8a2")
 detail.layer(1).quad(at(-.033,14.141,.139),peak,join,at(width,14.141,.139),n,clay)
 detail.tube(at(-.033,14.169,.151),peak,.061,PIPE,1,7)
 detail.tube(peak,join,.058,PIPE,1,7)
 # Wall ties and the thin, stepped service duct along the gable.
 box(1.539,8.789,.182,3.027,.073,.118,stone)
 box(.137,11.316,.176,.066,5.008,.109,stone)
 box(width-.068,13.418,.189,.092,5.113,.122,stone)
 frame(K,E)
 wall(14.153)
 var edge=at(width,14.187,.137)
 detail.layer(1).quad(join,edge,at(0.,14.124,.137),join,n,clay)
 detail.tube(join,edge,.062,PIPE,1,7)
 box(width*.5,10.832,.171,width,.069,.083,stone)
 box(width-.217,10.535,.183,.196,.796,.161,dark)
 box(width-.217,10.882,.247,.251,.163,.168,iron)
 frame(E,F)
 wall(14.218)
 window(6,1,0,1.097,10.598,.969,1.711)
 window(6,0,0,1.097,8.139,.964,1.608)
 pipe(width-.148,14.271)

func text_label(value,x,y,z,size):
 var label=Label3D.new()
 label.text=value
 label.position=at(x,y,z)
 label.rotation.y=yaw
 label.font_size=112
 label.pixel_size=size/112.
 label.outline_size=0
 label.double_sided=false
 label.modulate=Color("342622")
 label.visibility_range_end=57.
 d.add_child(label)

func centre():
 frame(F,G)
 wall(14.237)
 for i in 2:
  var x=[2.095,5.467][i]
  window(4,1,i,x,10.924,1.262,1.998)
  var low=7.521
  bay(4,0,i,x,low+1.013,1.819,2.026)
  box(x,low+1.013,.191,1.907,2.171,.184,dark)
  box(x,low+1.013,.296,1.724,1.927,.068,d.panes[0])
  for dx in [-.554,0.,.554]:box(x+dx,low+1.013,.329,.074,2.033,.071,iron)
  for dy in [.48,1.39]:box(x,low+dy,.333,1.761,.086,.073,iron)
  for s in [-1,1]:
   box(x+s*1.214,low+1.033,.242,.578,2.063,.133,dark)
   for j in 3:box(x+s*1.214,low+.354+.684*j,.312,.494,.597,.049,iron)
  box(x,low-.014,.239,2.062,.109,.347,stone)
 for x in [.381,7.439]:
  var end=at(x,11.616,1.542)
  detail.tube(at(x,10.452,.131),end,.031,PIPE,1,8)
  box(x,10.451,.16,.193,.231,.135,iron)
 box(width-.318,13.441,.183,.273,.567,.146,iron)
 text_label("JEWISH HERITAGE CENTER",3.807,9.988,.186,.401)
 frame(G,H)
 wall(14.226)
 pipe(width-.189,14.217)
 box(width-.564,13.511,.162,.276,.497,.104,dark)
 for i in 3:
  var x=1.331+i*2.365
  window(1,1,i,x,10.937,1.109,1.897)
  if i==2:
   var low=7.329
   bay(1,0,i,x,low+1.237,1.296,2.474,true)
   leaf(x,low+.006,1.27,2.462,.221)
   box(x-.417,low+1.191,.316,.072,.326,.162,iron)
   box(x-.368,low+1.162,.395,.149,.037,.058,iron)
   box(x,low+.016,.267,1.409,.119,.391,stone)
   box(x-.922,9.475,.227,.279,.268,.24,white)
   text_label("5",x-.922,9.475,.353,.229)
  else:
   window(1,0,i,x,7.842,1.234,1.767,true)
   for k in range(-4,5):
    for sign_x in [-1,1]:
     var left=maxf(-.611,(-.872-.312*k)/1.138)
     var right=minf(.611,(.872-.312*k)/1.138)
     detail.tube(at(x+left*sign_x,8.726+1.138*left+k*.312,.361),at(x+right*sign_x,8.726+1.138*right+k*.312,.361),.014,PIPE,1,6)
   for dy in [-.698,0.,.698]:box(x,8.726+dy,.344,1.402,.038,.071,iron)

const P=[
 Vector3(308.2789, 14.2841, -169.7703),
 Vector3(306.0697, 14.254, -169.3108),
 Vector3(308.2595, 14.234, -169.8806),
 Vector3(300.8488, 14.2739, -167.9707),
 Vector3(300.8997, 14.4041, -167.6612),
 Vector3(302.3898, 17.5039, -160.4507),
 Vector3(304.2794, 17.3341, -153.1101),
 Vector3(309.7399, 14.314, -162.16),
 Vector3(309.8997, 14.244, -162.2012),
 Vector3(303.8097, 17.4939, -153.5112),
 Vector3(302.9393, 17.5039, -157.7811),
 Vector3(312.8291, 15.994, -157.9405),
 Vector3(311.2192, 14.184, -162.5505),
 Vector3(311.8789, 14.1541, -162.7205),
 Vector3(313.7092, 17.3241, -154.5113),
 Vector3(305.7489, 14.2241, -144.08),
 Vector3(316.02, 14.2039, -145.5901)]
const PLAN=[[0,1,2],[0,3,1],[0,4,3],[5,4,0],[6,7,8],[7,5,0],[6,5,7],[9,10,6],[10,5,6],[11,12,13],[11,8,12],[11,6,8],[14,6,11],[15,14,16],[9,6,15],[6,14,15]]

func tiles():
 var skin=detail.layer(1)
 for tri in PLAN:
  var corners=[P[tri[0]],P[tri[1]],P[tri[2]]]
  corners.sort_custom(func(u,v):return u.y<v.y)
  var l=corners[0]+Vector3.UP*.049
  var mid=corners[1]+Vector3.UP*.049
  var r=corners[2]+Vector3.UP*.049
  var centre=l.lerp(r,(mid.y-l.y)/(r.y-l.y))
  for half in [[l,l,mid,centre],[mid,centre,r,r]]:
   var rise=half[2].y-half[0].y
   if rise<.001:continue
   var rows=ceili(rise/.138)
   var columns=maxi(1,ceili(maxf(half[0].distance_to(half[1]),half[2].distance_to(half[3]))/.29))
   for j in rows:
    var s=float(j)/rows
    var t=float(j+1)/rows
    var start=half[0].lerp(half[2],s)
    var end=half[1].lerp(half[3],s)
    var top=half[1].lerp(half[3],t)
    var next=half[0].lerp(half[2],t)
    for k in columns:
     var u=float(k)/columns
     var v=float(k+1)/columns
     var shade=Color("894333").lerp(Color("ac5f4b"),((k*3+j*5)%11)*.081)
     skin.quad(start.lerp(end,u)+Vector3.UP*.018,start.lerp(end,v)+Vector3.UP*.018,next.lerp(top,v),next.lerp(top,u),Vector3.UP,shade)
    if start.distance_to(end)>.029:detail.tube(start,end,.018,Color("683027"),1,6,false)
 for pair in [[14,6],[5,0],[5,6],[6,7],[6,11]]:
  detail.tube(P[pair[0]]+Vector3.UP*.089,P[pair[1]]+Vector3.UP*.089,.096,Color("894333"),1,8)
 for pos in [Vector3(306.331,16.186,-162.336),Vector3(304.935,16.823,-163.457),Vector3(307.834,15.863,-165.534)]:
  d.box(pos,Vector3(.774,3.668,.691),warm,.221)
  d.box(pos+Vector3.UP*1.873,Vector3(.898,.122,.787),iron,.221)

func build(scene):
 d=scene
 rose=d.material("d9a8a2",.946)
 warm=d.material("c8af9d",.933)
 stone=d.material("948572",.919)
 iron=d.material("38322e",.624,.311)
 dark=d.material("2c211c",.826)
 oak=d.material("4c3021",.772)
 white=d.material("f3eee1",.91)
 d.entrance_points["E08D"]=[]
 street()
 east()
 centre()
 tiles()
 preload("res://v660/rybny.gd").new().build(d,detail)
 var body=MeshInstance3D.new()
 body.name="Zydowska8"
 body.mesh=detail.bake()["shell"]
 body.visibility_range_end=132.
 d.add_child(body)
 if d.measuring:print("TW_Z8 ",JSON.stringify([bays,doors,steps]))
