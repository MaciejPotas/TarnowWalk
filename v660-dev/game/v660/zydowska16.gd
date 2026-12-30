extends RefCounted

# Dawny Dom Wycieczkowy PTTK, Zydowska 16. Keep the courtyard intact.
const START=Vector3(355.66,0.,-150.33)
const END=Vector3(363.75,0.,-151.19)
const AXES=[1.863,4.396,6.879]
const GATES=[1.731,5.691]
var d
var axis=START.direction_to(END)
var normal=axis.cross(Vector3.UP)
var yaw=atan2(-axis.z,axis.x)
var length=START.distance_to(END)
var craft=preload("res://v660/models.gd").new()
var plaster
var paint
var dark
var oak
var iron
var stone
var sand
var bays=[]
var doors=[]
const SHADE=Color("2d211b")
const BOARD=Color("5d4637")
const METAL=Color("342e26")

func pt(x,y,z):
 return START+axis*x+Vector3.UP*y+normal*z

func box(x,y,z,w,h,t,mat,roll=0.):
 d.box(pt(x,y,z),Vector3(w,h,t),mat,yaw,Color.WHITE,0.,roll)

func opening(i,x,bottom,top,w,door):
 var h=top-bottom
 var p=pt(x,bottom+h*.5,0.)
 var k=0 if door else 1
 bays.append([i,x,bottom,top,w,door])
 if d.measuring:d.survey_bays.append(["E090",7,k,i,door,p.x,p.z,p.y,w,h])
 if door:
  doors.append([p.x,p.z,bottom])
  d.entrance_points["E090"].append([p,normal,axis,h])
  if d.measuring:d.survey_doors.append(["E090",p,normal,axis,h,w,7,i])

func window(i,x):
 var top=10.758
 var low=8.688
 var y=(top+low)*.5
 var w=1.239
 var h=top-low
 opening(i,x,low,top,w,false)
 box(x,y,.147,w+.113,h+.101,.094,stone)
 box(x,y,.197,w+.082,h+.057,.053,dark)
 box(x,y,.228,w-.067,h-.082,.03,d.panes[0])
 for s in [-1,1]:
  box(x+s*(w*.5-.031),y,.264,.063,h,.057,paint)
  box(x,y+s*(h*.5-.031),.265,w,.064,.057,paint)
 box(x,y,.271,.092,h,.047,paint)
 box(x,y+.388,.273,w,.089,.059,paint)
 box(x,y-.344,.273,w,.046,.048,paint)
 box(x,low-.056,.244,w+.138,.083,.276,iron)

func label(text_,x,y,z,size,tone):
 var signboard=Label3D.new()
 signboard.text=text_
 signboard.position=pt(x,y,z)
 signboard.rotation.y=yaw
 signboard.font_size=112
 signboard.pixel_size=size/112.
 signboard.modulate=tone
 signboard.outline_size=0
 signboard.visibility_range_end=57.
 signboard.double_sided=false
 d.add_child(signboard)

func arch_height(dx,hw,rise):
 return rise*sqrt(maxf(0.,1.-dx*dx/(hw*hw)))

func gate(i):
 var x=GATES[i]
 var low=preload("res://v660/promenade.gd").floor_sample(d,pt(x,0.,.384))
 var broad=i==1
 var r=1.293 if broad else .641
 var spring=6.578 if broad else 5.933
 var rise=1.161 if broad else .604
 var h=spring-low
 opening(i,x,low,spring+rise,r*2.,true)
 var count=24 if broad else 14
 var boards=craft.layer(1)
 var depth=normal*(.132 if broad else .248)
 for j in count:
  var left=(2.*j/count-1.)*r
  var right=(2.*(j+1)/count-1.)*r
  var a=pt(x+left,spring+arch_height(left,r,rise),.211)
  var b=pt(x+right,spring+arch_height(right,r,rise),.211)
  var c=pt(x+right,0.,.211)
  var e=pt(x+left,0.,.211)
  c.y=preload("res://v660/promenade.gd").floor_sample(d,c)-.018
  e.y=preload("res://v660/promenade.gd").floor_sample(d,e)-.018
  var tint=BOARD.lightened(.019*(j*7%5)) if broad else SHADE
  boards.quad(a,b,c,e,normal,tint)
  if broad:craft.tube(a,e,.006,SHADE,1,5,false)
  var u=axis*(left*.094/r)+Vector3.UP*(a.y-spring)*.105
  var v=axis*(right*.094/r)+Vector3.UP*(b.y-spring)*.105
  boards.quad(a,b,b+depth,a+depth,Vector3.DOWN,SHADE)
  boards.quad(a+depth,b+depth,b+depth+v,a+depth+u,normal,METAL if broad else Color("ad8d72"))
  boards.quad(a+depth+u,b+depth+v,b+v-normal*.133,a+u-normal*.133,(u+v).normalized(),Color("886f61"))
 for s in [-1,1]:
  if broad:
   box(x+s*(r+.048),low+h*.5-.057,.249,.119,h+.114,.201,iron)
  else:
   box(x+s*(r+.137),low+h*.5-.048,.299,.292,h+.096,.399,stone)
   box(x+s*(r+.058),low+h*.5-.038,.307,.121,h+.076,.296,stone)
   box(x+s*(r+.137),spring-.042,.314,.347,.127,.496,stone)
  if broad:
   for y in [low+.381,low+1.694,low+2.227,spring-.053]:
    box(x+s*r*.516,y,.264,r*.952,.102,.114,iron)
    box(x+s*(r-.081),y,.314,.144,.349,.089,iron)
    box(x+s*1.319,y,.321,.079,.297,.133,iron)
    for dx in [.163,.357,.959]:
     craft.tube(pt(x+s*dx,y,.318),pt(x+s*dx,y,.352),.026,METAL,1,7)
   craft.ring(pt(x+s*.193,low+1.262,.363),normal,.109,.019,METAL,1,16)
   box(x+s*.193,low+1.343,.281,.063,.229,.147,iron)
 if broad:
  box(x,low+h*.5+rise*.5,.239,.045,h+rise,.041,iron)
 else:
  box(x+.378,low+1.149,.249,.093,.316,.085,iron)
  box(x+.327,low+1.206,.315,.171,.037,.103,oak)
  box(x,spring-.076,.248,1.289,.091,.081,oak)
  for side in [-1,1]:
   for k in 10:
    var height=low+.122+k*.159
    craft.tube(pt(x,height,.219),pt(x+.602*side,height+.276,.219),.01,BOARD,1,5,false)
  box(x,low-.044,.262,1.327,.158,.219,stone)

func fittings():
 # Number plate, flat wall tie and vent between the two openings.
 var x=3.012
 box(x,6.311,.169,.274,.261,.103,paint)
 label("16",x,6.311,.234,.168,SHADE)
 for s in [-1,1]:
  box(x+s*.092,6.859,.162,.042,.501,.059,iron,-s*.386)
 box(x,6.592,.161,.048,.207,.064,iron)
 box(.423,5.753,.198,.414,.633,.162,iron)
 for i in 5:box(.423,5.842-i*.071,.286,.303,.015,.022,stone)
 for i in 3:
  var light=pt(.314+.109*i,5.975,.274)
  craft.tube(light,light+normal*.05,.041,Color("d1231f"),1,9)
 var panel=d.material("92623b",.829)
 box(2.952,4.163,.23,.422,.516,.126,panel)
 box(2.952,4.432,.234,.469,.056,.167,iron)
 box(3.073,4.173,.302,.038,.071,.032,iron)
 box(3.683,5.479,.203,.492,.729,.149,iron)
 for i in 8:box(3.683,5.723-i*.072,.284,.357,.012,.018,stone)
 box(1.731,6.899,.193,.196,.165,.157,iron)
 var globe=MeshInstance3D.new()
 var bulb=SphereMesh.new()
 bulb.radius=.146
 bulb.height=.292
 bulb.radial_segments=16
 bulb.rings=8
 globe.mesh=bulb
 globe.material_override=d.lit
 globe.position=pt(1.731,6.843,.395)
 globe.name="PodMurami_Globe"
 globe.visibility_range_end=57.
 d.add_child(globe)
 box(1.731,7.387,.239,.326,.263,.246,stone)
 box(1.731,7.311,.364,.266,.045,.02,dark)
 for i in 17:
  var a=PI*i/17.
  var b=PI*(i+1)/17.
  var p=pt(5.691+1.434*cos(a),6.578+1.331*sin(a),.177)
  var q=pt(5.691+1.434*cos(b),6.578+1.331*sin(b),.177)
  craft.tube(p,q,.047,Color("947665"),1,6)

func dormer(x):
 var foot=12.597
 var h=1.537
 var z=-1.118
 var rise=.452
 box(x,foot+h*.5-.155,z-1.196,1.628,h+.312,2.389,paint)
 box(x,foot+.734,z+.029,1.144,1.348,.092,dark)
 box(x,foot+.738,z+.094,1.049,1.235,.065,d.panes[0])
 box(x,foot+.738,z+.145,.051,1.235,.055,paint)
 box(x,foot+.952,z+.146,1.05,.061,.054,paint)
 box(x,foot+.071,z+.094,1.294,.099,.311,stone)
 var top=pt(x,foot+h+rise,z)
 for side in [-1,1]:
  var corner=pt(x+side*.821,foot+h,z)
  var wing=pt(x+side*.967,foot+h-.041,z+.153)
  var apex=top+normal*.153+Vector3.UP*.047
  var left=top-Vector3.UP*rise
  craft.layer(1).quad(corner,top,left,corner,normal,BOARD)
  for i in 6:
   var delta=(i+.39)/6.
   var mid=left.lerp(corner,delta)+normal*.017
   craft.tube(mid,mid+Vector3.UP*(rise*(1.-delta)),.037,SHADE,1,6,false)
  craft.tube(corner,top,.062,SHADE,1,7)
  craft.tube(left,corner,.058,SHADE,1,7)
  var extrude=-normal*3.314
  craft.layer(1).quad(wing,apex,apex+extrude,wing+extrude,Vector3.UP,Color("773428"))
  var below=Vector3.DOWN*.058
  craft.layer(1).quad(wing+below,apex+below,apex+extrude+below,wing+extrude+below,Vector3.DOWN,SHADE)
  craft.tube(apex,wing,.062,METAL,1,7)
  craft.tube(wing,wing+extrude,.057,METAL,1,7)
  for i in 10:
   var delta=extrude*i/10.
   craft.tube(wing+delta,apex+delta,.024,Color("974f3b"),1,6,false)
 craft.tube(top+normal*.218+Vector3.UP*.08,top-normal*3.161+Vector3.UP*.08,.079,Color("983e2a"),1,8)

func roof():
 # The measured trapezoid rises from 11.704 to 18.344. The eastern
 # hip returns into No.18 after 5.922 m.
 var left=pt(0.,11.761,0.)
 var right=pt(length,11.761,0.)
 var ridge=pt(-.846,18.403,-9.644)
 var corner=pt(8.061,15.843,-5.922)
 var shade=Color("954b34")
 var rng=RandomNumberGenerator.new()
 rng.seed=160135
 var layer=craft.layer(1)
 for j in 35:
  var f=float(j)/35.
  var g=(j+1)/35.
  var a=left.lerp(ridge,f)+Vector3.UP*.032
  var b=right.lerp(corner,f)+Vector3.UP*.032
  var c=right.lerp(corner,g)
  var e=left.lerp(ridge,g)
  for i in 38:
   var s=float(i)/38.
   var t=(i+1)/38.
   var p=a.lerp(b,s)
   var q=a.lerp(b,t)
   var u=e.lerp(c,t)
   var v=e.lerp(c,s)
   var col=shade.lerp(Color("bd6b47"),rng.randf_range(.032,.833))
   var down=Vector3.DOWN*.039
   layer.quad(p,q,u,v,Vector3.UP,col)
   layer.quad(p,q,q+down,p+down,normal,col.darkened(.331))
   layer.quad(p,v,v+down,p+down,axis,col.darkened(.241))
 craft.tube(ridge,corner,.111,shade,1,7)
 craft.tube(left,ridge,.076,METAL,1,7)
 craft.tube(right,corner,.076,METAL,1,7)
 for x in [4.293,6.789]:dormer(x)

func build(scene):
 d=scene
 plaster=d.material("bfae9c",.968)
 paint=d.material("f1e4ce",.922)
 sand=d.material("c2ab96",.951)
 dark=d.material("392b25",.787)
 iron=d.material("302722",.546,.313)
 oak=d.material("543324",.667)
 stone=d.material("a08c75",.945)
 if not d.entrance_points.has("E090"):d.entrance_points["E090"]=[]
 box(length*.5,7.044,.061,length+.043,9.309,.067,plaster)
 box(length*.5,5.206,.094,length+.027,5.471,.059,sand)
 for i in 3:window(i,AXES[i])
 for band in [[11.261,.084,.162],[11.407,.206,.253],[11.569,.121,.367]]:
  box(length*.5,band[0],.07+band[2]*.5,length+.126,band[1],band[2],paint)
 box(length*.5,11.665,.425,length+.172,.116,.147,iron)
 for i in 2:gate(i)
 box(5.691,3.575,.136,2.644,.395,.101,dark)
 fittings()
 roof()
 label("DOM WYCIECZKOWY PTTK",2.828,8.231,.168,.346,SHADE)
 label("„POD MURAMI”",2.828,7.876,.168,.339,SHADE)
 for span in [[0.,.778],[2.665,4.301],[7.103,length]]:
  box((span[0]+span[1])*.5,3.751,.123,span[1]-span[0],.997,.083,stone)
 box(3.496,3.958,.185,.516,.581,.073,dark)
 box(3.496,3.954,.239,.421,.477,.051,iron)
 for x in [7.942]:
  var p=pt(x,0.,.276)
  var foot=preload("res://v660/promenade.gd").floor_sample(d,p)
  craft.tube(pt(x,foot,.267),pt(x,11.371,.267),.073,METAL,1,11)
  craft.tube(pt(x,11.371,.267),pt(x,11.668,.419),.073,METAL,1,11)
  for y in [4.857,7.376,10.691]:box(x,y,.189,.179,.038,.176,iron)
 preload("res://v660/skwer.gd").new().build(d,craft)
 var node=MeshInstance3D.new()
 node.name="PodMurami_trim"
 node.mesh=craft.bake()["shell"]
 node.visibility_range_end=108.
 d.add_child(node)
 if "--spot660" in OS.get_cmdline_user_args() or d.measuring:
  print("TW_16 ",JSON.stringify([bays,doors]))

static func probes(space):
 var ax=START.direction_to(END)
 var n=ax.cross(Vector3.UP)
 var shape=CapsuleShape3D.new()
 shape.height=1.79
 shape.radius=.348
 var q=PhysicsShapeQueryParameters3D.new()
 q.shape=shape
 q.collision_mask=1
 var lanes=[]
 var checks=[]
 for reach in [.581,1.235]:
  var row=[]
  for j in 52:
   var p=START+ax*(.045+j*.157)+n*reach
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*5.953,p+Vector3.UP*2.568,1))
   if not hit:return false
   q.transform=Transform3D(Basis.IDENTITY,hit.position+Vector3.UP*.94)
   if not space.intersect_shape(q,1).is_empty():
    push_error("Zydowska 16 obstructed "+str(p))
    return false
   row.append(hit.position.y)
  lanes.append(row)
 for x in GATES:
  var origin=START+ax*x
  for dx in [-.394,0.,.394]:
   var p=origin+ax*dx+Vector3.UP*5.147
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+n*1.418,p-n*.25,1))
   if not hit or hit.collider.name!="Lot_E090":return false
   checks.append([x,dx,hit.position.distance_to(p)])
 print("TW_16_LANES ",JSON.stringify([lanes,checks]))
 return true
