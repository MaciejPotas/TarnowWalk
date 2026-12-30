extends RefCounted

# Hotel frontage on the lane, followed clockwise to the south gable.
const A=Vector3(385.59,0.,-92.55)
const B=Vector3(387.51,0.,-82.04)
const C=Vector3(395.32,0.,-82.94)
const D=Vector3(394.76,0.,-90.03)
const WEST=[1.149,3.126,7.648,9.544]
const ENTRY=5.389
const BLUE=Color("2d456c")
const DARK=Color("2c2d31")
const LIGHT=Color("ece9e1")
var d
var base
var axis
var n
var yaw
var span
var side
var shell=preload("res://v660/models.gd").new()
var bays=[]
var planters=[]
var door
var ivory
var cornice
var iron
var bronze
var oak
var teak
var recess
var metal
var zinc
var glass
var blue

func frame(edge,a,b):
 side=edge
 base=a
 axis=a.direction_to(b)
 n=axis.cross(Vector3.UP)
 yaw=atan2(-axis.z,axis.x)
 span=a.distance_to(b)

func at(x,y,z):
 return base+axis*x+Vector3.UP*y+n*z

func level(x,z):
 return preload("res://v660/promenade.gd").floor_sample(d,at(x,0.,z))

func box(x,y,z,w,h,t,mat,roll=0.):
 d.box(at(x,y,z),Vector3(w,h,t),mat,yaw,Color.WHITE,0.,roll)

func bay(k,i,x,y,w,h,entry=false):
 var p=at(x,y,0.)
 bays.append([side,k,i,x,y,w,h,entry])
 if d.measuring:d.survey_bays.append(["E6DF",side,k,i,entry,p.x,p.z,y,w,h])
 if entry:
  door=[p.x,p.y,p.z,h]
  d.entrance_points["E6DF"].append([p,n,axis,h])
  if d.measuring:d.survey_doors.append(["E6DF",p,n,axis,h,w,side,i])

func lettering(text,x,y,z,size,mat,depth=.038):
 var letters=TextMesh.new()
 letters.font=ThemeDB.fallback_font
 letters.text=text
 letters.depth=depth
 letters.font_size=96
 letters.pixel_size=size/96.
 var node=MeshInstance3D.new()
 node.mesh=letters
 node.material_override=mat
 node.position=at(x,y,z)
 node.rotation.y=yaw
 node.visibility_range_end=56.
 d.add_child(node)

func twig(x,y,z,size):
 var origin=at(x,y,z)
 var v=Vector3.UP
 var layer=shell.layer(1)
 for sign_x in [-1,1]:
  var t=axis*size*sign_x
  var start=origin
  for i in 4:
   var u=float(i)/4.
   var end=origin+t*(u+.245)+v*size*(.197*sin((u+.245)*PI)+.198*u)
   shell.tube(start,end,.014,BLUE,1,7)
   var up=1. if i%2 else -1.
   var tip=end+t*.364+v*size*.294*up
   var mid=end.lerp(tip,.5)
   var radius=(v-t.normalized()*up)*size*.092
   layer.quad(end,mid-radius,tip,mid+radius,n,BLUE)
   shell.tube(end,tip,.037*size,BLUE,1,7)
   start=end

func opening(x,y,z,w,h,mat):
 box(x,y,z,w+.077,h+.062,.073,recess)
 for direction in [-1,1]:
  box(x+direction*(w*.5+.068),y,z+.081,.136,h+.119,.202,mat)
 box(x,y+h*.5+.061,z+.081,w+.149,.117,.207,mat)

func window(k,i,x,y,w,h,z=.171):
 bay(k,i,x,y,w,h)
 opening(x,y,z,w,h,ivory if k!=2 or side!=3 else zinc)
 box(x,y,z+.046,w-.061,h-.061,.036,d.panes[(k+i)%3])
 for direction in [-1,1]:
  box(x+direction*(w*.5-.056),y,z+.093,.103,h,.081,oak)
  box(x,y+direction*(h*.5-.061),z+.092,w,.103,.086,oak)
 var split=y+h*.204
 box(x,split,z+.093,w,.113,.09,oak)
 if k or side==4:
  box(x,y-h*.148,z+.094,.102,h*.685,.089,oak)
 else:
  var centre=y-h*.211
  box(x,centre,z+.269,w+.113,h*.531,.012,glass)
  for s in [-1,1]:
   for dy in [-.191,.191]:box(x+s*(w*.5+.05),centre+h*dy,z+.256,.053,.106,.064,metal)
  lettering("Zakątna",x,y+.042,z+.155,.122,ivory,.012)
 box(x,y-h*.5-.038,z+.173,w+.177,.074,.252,iron)

func entrance():
 var x=ENTRY
 var low=level(x,.434)
 var h=3.084
 var w=1.422
 var top=low+h
 bay(0,4,x,low+h*.5,w,h,true)
 opening(x,low+h*.5,.146,w,h,ivory)
 box(x,low-.027,.258,w+.152,.095,.421,cornice)
 box(x,top-.24,.214,w-.113,.434,.063,d.panes[1])
 box(x,low+1.29,.21,w-.107,2.576,.098,teak)
 for j in 9:
  var cy=low+.329+.234*j
  for s in [-1,1]:
   box(x+s*.268,cy,.262,.672,.016,.023,oak,s*.646)
 for s in [-1,1]:
  box(x+s*.663,low+h*.5,.237,.097,h,.114,oak)
 box(x,top-.495,.236,w,.111,.111,oak)
 box(x-.473,low+1.103,.308,.036,.161,.083,metal)
 box(x-.392,low+1.161,.361,.188,.032,.039,metal)
 box(x-.716,low+1.563,.373,.103,.211,.087,iron)
 for i in 2:
  var xx=x-1.452+i*.387
  var height=1.279+i*.414
  var bottom=level(xx,.406)
  box(xx,bottom+height*.5,.342,.382,height,.225,metal)
  box(xx,bottom+height*.5,.468,.321,height-.122,.026,zinc if i else cornice)
  box(xx,bottom+.707,.494,.042,.101,.031,iron)
  if i:box(xx,bottom+1.301,.497,.183,.313,.021,iron)
 var plaque=x+1.126
 box(plaque,low+1.846,.394,.585,.898,.181,cornice)
 for dx in [-.242,.242]:
  for dy in [-.401,.401]:box(plaque+dx,low+1.846+dy,.497,.032,.032,.051,metal)
 lettering("Zakątna",plaque,low+2.033,.49,.112,blue,.014)
 lettering("19",plaque,low+1.729,.49,.125,blue,.014)
 box(x,top+.209,.372,w+.224,.537,.481,cornice)
 lettering("Zakątna",x,top+.283,.628,.219,blue,.021)
 lettering("APARTHOTEL",x,top+.114,.628,.086,blue,.021)
 for s in [-1,1]:twig(x+s*.611,top+.194,.633,.124)

func wall(top):
 box(span*.5,(top+2.056)*.5,.108,span+.052,top-2.056,.073,ivory)
 if side==3:
  var left=ENTRY-.719
  var right=ENTRY+.719
  box((left-.03)*.5,3.239,.223,left+.03,1.467,.193,iron)
  box((right+span+.03)*.5,3.239,.223,span-right+.03,1.467,.193,iron)
 else:
  box(span*.5,3.239,.223,span+.059,1.467,.193,iron)
 for item in [[7.257,.137,.164],[7.363,.062,.243],[7.441,.061,.192]]:
  box(span*.5,item[0],.289+item[2]*.5,span+.089,item[1],item[2],cornice)


# Segment the outer plaster so the frame sits inside the reveal.
func finish_band(low,top,holes):
 var previous=0.
 var paint=ivory
 for hole in holes:
  var left=hole[0]-hole[1]*.5-.036
  var right=hole[0]+hole[1]*.5+.036
  var a=hole[2]-.056
  var b=hole[3]+.052
  box((previous+left)*.5,(top+low)*.5,.248,left-previous,top-low,.182,paint)
  if a>low:box(hole[0],(low+a)*.5,.248,right-left,a-low,.182,paint)
  if b<top:box(hole[0],(top+b)*.5,.248,right-left,top-b,.182,paint)
  previous=right
 box((previous+span)*.5,(top+low)*.5,.248,span-previous,top-low,.182,paint)

func gravel():
 var layer=shell.layer(1)
 for j in 35:
  var x0=.044+j*.216
  var x1=x0+.216
  var a=at(x0,level(x0,.301)+.019,.301)
  var b=at(x1,level(x1,.301)+.019,.301)
  var c=at(x1,level(x1,1.017)+.019,1.017)
  var e=at(x0,level(x0,1.017)+.019,1.017)
  layer.quad(a,b,c,e,Vector3.UP,Color("584f44").lightened((j%3)*.035))
  box(x0+.108,level(x0+.108,1.086)-.035,1.086,.215,.146,.138,cornice)
 box(span-.607,8.118,.446,.14,.223,.275,iron)
 box(span-.607,8.053,.517,.111,.049,.156,ivory)

func west(eave):
 frame(3,A,B)
 wall(eave)
 var ground=[]
 var upper=[]
 for x in WEST:
  ground.append([x,.946,4.003,6.107])
  upper.append([x,.966,8.376,10.46])
 ground.insert(2,[ENTRY,1.422,3.54,6.769])
 finish_band(3.964,7.321,ground)
 finish_band(7.321,eave-.306,upper)
 for i in 4:
  var x=WEST[i]
  window(0,i,x,5.055,.946,2.104)
  window(1,i,x,9.418,.966,2.084)
 for i in 5:
  box(span*.5,eave-.425+.091*i,.328+.032*i,span+.075,.092,.183+.057*i,cornice)
 box(span*.5,eave-.029,.476,span+.098,.131,.207,iron)
 for i in 5:lettering("HOTEL"[i],.325,10.06-i*.437,.418,.521,blue,.055)
 lettering("APART",.325,10.567,.409,.151,blue)
 twig(.493,6.487,.386,.416)
 box(6.056,8.094,.429,.141,.341,.213,bronze)
 for x in [1.052,4.312,6.537,10.091]:
  box(x,7.828,.416,.134,.184,.198,metal)
 entrance()

func south(eave,ridge):
 frame(4,B,C)
 wall(eave)
 var center=span*.5
 finish_band(3.964,7.321,[[center-1.824,1.003,3.99,5.93],[center+1.824,1.003,3.99,5.93]])
 finish_band(7.321,11.337,[[center-1.824,1.037,8.165,10.271],[center+1.824,1.037,8.165,10.271]])
 finish_band(11.337,eave,[[center-.876,.981,11.916,13.748],[center+.876,.981,11.916,13.748]])
 gravel()
 var peak=at(span*.5,ridge,.354)
 var layer=shell.layer(1)
 for direction in [-1,1]:
  var x=span*.5+direction*1.824
  var i=0 if direction<0 else 1
  window(0,i,x,4.96,1.003,1.939)
  window(1,i,x,9.218,1.037,2.106)
  window(2,i,span*.5+direction*.876,12.832,.981,1.831)
  var corner=at(span*.5*(1.+direction),eave,.354)
  layer.quad(corner-Vector3.UP*.172,corner,peak,at(span*.5,eave-.172,.354),n,LIGHT)
  var delta=corner-peak
  box(span*.5+direction*span*.25,(ridge+eave)*.5,.291,delta.length()+.123,.191,.315,iron,direction*atan2(eave-ridge,span*.5))
 lettering("Zakątna",span*.5,9.082,.398,.531,blue,.081)
 lettering("A P A R T H O T E L",span*.5,8.621,.401,.193,blue,.066)
 lettering("T A R N Ó W",span*.5,8.387,.401,.186,blue,.066)
 lettering("APART",6.462,12.948,.402,.327,blue,.067)
 lettering("HOTEL",6.463,12.492,.401,.459,blue,.073)
 twig(7.022,10.593,.377,.717)
 for j in 5:
  var x=.438+j*1.515
  var low=level(x,.687)
  var planter=at(x,low+.196,.687)
  var block=d.barrier(planter,Vector3(.548,.416,.517))
  block.rotation.y=yaw
  planters.append([x,low])
  box(x,low+.166,.687,.559,.464,.525,metal)
  box(x,low+.401,.687,.518,.039,.488,recess)
  for k in 6:
   var u=x-.224+k*.09
   box(u,low+.179,.954,.013,.412,.016,zinc)
   var start=at(x,low+.381,.688)
   var tip=at(u,low+.841-.796*absf(x-u),.688+.104*((k%3)-1))
   shell.tube(start,tip,.014,Color("524639"),1,6)
   for step in 3:
    var origin=start.lerp(tip,.57+.194*step)
    var branch=origin+axis*(.117 if step%2 else -.117)+Vector3.UP*.043
    shell.tube(origin,branch,.044,Color("5d684b"),1,6)

func dormers(eave):
 frame(3,A,B)
 box(span*.5,eave+1.063,.108,span+.052,2.113,.073,zinc)
 for j in 18:box((j+.5)*span/18.,eave+1.089,.154,.026,2.185,.043,iron)
 for i in 4:
  var x=WEST[i]
  var y=eave+1.108
  var w=1.396
  var depth=2.492
  box(x,y,-1.059,w,1.888,depth,zinc)
  window(2,i,x,y,.918,1.426,.223)
  for s in [-1,1]:
   box(x+s*(w*.5-.057),y,.292,.119,1.881,.6,iron)
  box(x,y+.928,-.932,w+.098,.115,depth+.343,iron)
  box(x,y-.898,.314,w,.096,.534,zinc)
const P=[
 Vector3(395.32,14.144,-82.9406),
 Vector3(389.4497,15.9939,-93.3711),
 Vector3(394.7691,13.824,-89.87009),
 Vector3(391.3993,15.9939,-82.4909),
 Vector3(394.7599,13.904,-90.0304),
 Vector3(393.8295,16.0639,-94.3006),
 Vector3(387.5092,14.2339,-82.04),
 Vector3(385.5892,14.214,-92.5507)]
const PLAN=[[0,1,2],[3,1,0],[1,4,2],[1,5,4],[1,6,7],[1,3,6]]

func roof():
 var skin=shell.layer(1)
 var metal_roof=Color("4b4d51")
 var up=Vector3.UP*.067
 for tri in PLAN:
  var corners=[P[tri[0]]+up,P[tri[1]]+up,P[tri[2]]+up]
  skin.quad(corners[0],corners[1],corners[2],corners[2],Vector3.UP,metal_roof)
  for j in 22:
   var z=-94.16+.587*j
   var cuts=[]
   for k in 3:
    var a=corners[k-1]
    var b=corners[k]
    if (a.z<=z)==(b.z<=z):continue
    cuts.append(a.lerp(b,(z-a.z)/(b.z-a.z)))
   if cuts.size()==2 and cuts[0].distance_to(cuts[1])>.014:
    shell.tube(cuts[0],cuts[1],.022,DARK,1,6,false)
 for pair in [[1,3],[7,6],[0,2],[2,4],[4,5],[5,1],[1,7]]:
  var a=P[pair[0]]+up
  var b=P[pair[1]]+up
  shell.tube(a,b,.084,DARK,1,8)
  if pair[0]!=1 or pair[1]!=3:
   var v=Vector3.UP*2.52
   skin.quad(a,b,b-v,a-v,(b-a).cross(Vector3.UP),metal_roof)
 var fascia=B.direction_to(C).cross(Vector3.UP)*.422
 var peak=(B+C)*.5+Vector3.UP*16.174+fascia
 for j in [6,0]:
  var end=(B if j==6 else C)+Vector3.UP*14.299+fascia
  skin.quad(P[j]+up,P[3]+up,peak,end,Vector3.UP,metal_roof)
 for p in [P[0],P[6]]:
  shell.tube(p+up,p+Vector3.UP*.074+B.direction_to(C).cross(Vector3.UP)*.264,.081,DARK,1,7)

func east(top):
 frame(0,C,D)
 wall(top)
 var width=3.54
 var depth=2.22
 # Glazed connector. Approximate depth behind the south corner.
 box(width*.5,3.717,depth*.5,width,2.526,depth,cornice)
 var collision=d.barrier(at(width*.5,7.77,depth*.5),Vector3(width,10.628,depth))
 collision.name="HotelLink"
 collision.rotation.y=yaw
 var low=4.969
 var pane=d.material("66818e",.149,.234)
 pane.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 pane.albedo_color=Color(.28,.443,.513,.449)
 box(width*.5,(low+top)*.5,.216,width-.086,top-low,.094,zinc)
 for i in 4:
  var h=(top-low)/4.
  var y=low+(i+.5)*h
  for j in 2:
   box(width*(j+.5)*.5,y,depth,width*.5-.041,h-.046,.015,pane)
   box(0.,y,depth*(j+.5)*.5,.015,h-.046,depth*.5-.041,pane)
   box(width,y,depth*(j+.5)*.5,.015,h-.046,depth*.5-.041,pane)
  box(width*.5,y-h*.5,depth,width,.081,.132,iron)
  for sx in [0.,width]:box(sx,y-h*.5,depth*.5,.135,.081,depth,iron)
  var sign_x=1. if i%2==0 else -1.
  var landing_x=.418 if i%2==0 else width-.418
  box(landing_x,y-h*.5,depth*.51,.686,.156,depth-.198,cornice)
  if i==3:continue
  var sz=.784 if i%2==0 else 1.618
  for k in 12:
   var step_x=landing_x+sign_x*(.427+.168*k)
   var step_y=y-h*.5+(k+1)*h/12.
   box(step_x,step_y-.016,sz,.173,.205,.799,metal)
   if k%3==0:box(step_x,step_y+.406,sz+.383,.031,.862,.037,iron)
  box(width*.5,y+.909,sz+.383,3.052,.043,.041,iron,sign_x*atan2(h,2.016))
 for cx in [0.,width*.5,width]:
  box(cx,(top+low)*.5,depth,.113,top-low,.147,iron)
 for cx in [0.,width]:
  for cz in [.143,depth*.5]:
   box(cx,(top+low)*.5,cz,.113,top-low,.113,iron)
 box(width*.5,4.929,depth*.5,width+.113,.098,depth+.134,zinc)
 box(width*.5,2.923,depth*.5,width+.032,.765,depth+.041,iron)
 box(width*.5,top,depth*.5,width+.113,.189,depth+.141,iron)
 for i in 2:
  for k in 2:
   window(k,i,4.471+i*1.728,5.031+k*4.226,.94,1.854)

func install(scene):
 d=scene
 d.entrance_points["E6DF"]=[]
 ivory=d.material("f5f2e9",.966)
 cornice=d.material("dbd9d4",.944)
 iron=d.material("343235",.819,.162)
 oak=d.material("985229",.755)
 teak=d.material("643721",.826)
 bronze=d.material("8c291c",.671)
 metal=d.material("a6a6a3",.721,.187)
 zinc=d.material("4e5056",.644,.198)
 glass=d.material("c4e7ea",.138,.256)
 glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 glass.albedo_color=Color(.671,.812,.874,.227)
 blue=d.material("314b6a",.268,.252)
 recess=d.material("37302b",.944)
 west(12.103)
 dormers(12.103)
 south(14.201,16.082)
 east(14.064)
 roof()
 var model=MeshInstance3D.new()
 model.mesh=shell.bake()["shell"]
 model.name="Zakatna19"
 model.visibility_range_end=132.
 d.add_child(model)
 if d.measuring:print("TW_HOTEL ",JSON.stringify([bays,door,planters]))

static func probes(space):
 var tracks=[]
 var capsule=CapsuleShape3D.new()
 capsule.radius=.348
 capsule.height=1.77
 var q=PhysicsShapeQueryParameters3D.new()
 q.shape=capsule
 q.collision_mask=1
 var west=A.direction_to(B).cross(Vector3.UP)
 var south=B.direction_to(C).cross(Vector3.UP)
 var pivot=B+(west+south)*1.063/(1.+west.dot(south))
 var start=A+west*.905
 var end=C+south*1.758
 var origin=A+A.direction_to(B)*ENTRY
 var routes=[[start,pivot,91],[pivot,B+south*1.758,18],[B+south*1.758,end,61]]
 for dx in [-.391,0.,.391]:
  var pos=origin+A.direction_to(B)*dx
  routes.append([pos+west*.787,pos+west*1.36,8])
 var along=C.direction_to(D)
 var outward=along.cross(Vector3.UP)
 var forward=C+outward*3.149
 var first=C+outward*.428-along*1.109
 var turn=forward-along*1.109
 routes.append([end,first,10])
 routes.append([first,turn,25])
 routes.append([turn,forward+along*4.452,45])
 var middle=C+outward*3.188+along*1.796+Vector3.UP*4.551
 var link=space.intersect_ray(PhysicsRayQueryParameters3D.create(middle,middle-outward*1.628,1))
 if not link or link.collider.name!="HotelLink":return false
 var depths=[]
 for dx in [-.392,0.,.392]:
  var pos=origin+A.direction_to(B)*dx+Vector3.UP*4.826
  var contact=space.intersect_ray(PhysicsRayQueryParameters3D.create(pos+west*.787,pos-west*.18,1))
  if not contact or contact.collider.name!="Lot_E6DF":return false
  depths.append(pos.distance_to(contact.position))
 print("TW_HOTEL_ACCESS ",JSON.stringify([middle.distance_to(link.position),depths]))
 for route in routes:
  var track=[]
  for j in route[2]:
   var pos=route[0].lerp(route[1],float(j)/(route[2]-1))
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(pos+Vector3.UP*5.602,pos+Vector3.UP*1.097,1))
   if not hit:return false
   q.transform=Transform3D(Basis.IDENTITY,hit.position+Vector3.UP*.931)
   var blockers=space.intersect_shape(q,1)
   if not blockers.is_empty():
    print("Zakatna 19 obstruction ",pos," ",blockers[0].collider.name)
    return false
   track.append(hit.position.y)
  tracks.append(track)
 print("TW_HOTEL_WALK ",JSON.stringify(tracks))
 return true
