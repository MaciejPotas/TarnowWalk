extends RefCounted
# Burek. Coordinates use the market hall's longitudinal axis. The side
# pavilions follow their surveyed wall segments, including the rear yards.
const O=Vector3(182.39,-7.12,116.1)
const A=.44
const S=[-1.,1.]
const FE=Color(.34,.369,.406)
const PALE=Color(.58,.615,.637)
const ZINC=Color("858b91")
const SIGN=Color("172340")
const INK=Color("f7c74d")
const WOOD=Color(.722,.559,.387)
const SNOW=Color(.898,.926,.953)
const DARK=Color(.154,.168,.185)
const BRICK=Color(.567,.31,.217)
const GOODS=["ca4d34","86a543","e69527","d2b776","702439","74934c"]
const PETALS=["dd5033","e2a72f","e3d6c6","9f4b77"]
const GRASS=["42692f","2b5432","749443","7f9542"]
var d
var m=preload("res://v660/models.gd").new()
var rng=RandomNumberGenerator.new()
var b=Basis(Vector3.UP,A)
var fruit=[]
var colors=[]
var winter_nodes=[]
var shop_index=0
var crate_origin=Vector3.ZERO
var crate_rotation=Basis.IDENTITY
var crate_shift=Transform3D.IDENTITY
var tall_stacks=0
var baskets=0
var awnings=0
var glass

static func build(district,loader=null):
 var generator=new()
 await generator.install(district,loader)

func pos(x,y,z):
 return O+b*Vector3(x,y,z)

func level(x,z):
 var p=pos(x,0.,z)
 return d.height(p.x,p.z)-O.y

func bx(x,y,z,w,h,depth,c:Color,kind=1,rx=0.,rz=0.):
 m.box(crate_shift*pos(x,y,z),Vector3(w,h,depth),c,kind,0.,crate_rotation*Basis.from_euler(Vector3(rx,A,rz)))

func pipe(a:Vector3,q:Vector3,r:float,c=FE,n=10):
 m.tube(O+b*a,O+b*q,r,c,2,n,true)

func signboard(xyz:Vector3,yaw,words:String,size):
 var label=Label3D.new()
 label.text=words
 label.font_size=72
 label.pixel_size=size/58.
 label.outline_size=0
 label.double_sided=false
 label.modulate=Color("f7c74d") if size<.12 else Color("f6e1ab")
 label.visibility_range_end=38.
 label.position=xyz
 label.rotation.y=yaw
 d.add_child(label)
 return label

# Reference for the paired directional signs and bolted capitals:
# https://s.inyourpocket.com/gallery/162989.jpg
# The sequence is illustrative. Individual vendor assignments are unknown.
func aisle_sign(x,z,index,side):
 var dir=-side
 var y=3.417
 var face=z+.155*dir
 bx(x,y,face,.856,.181,.034,SIGN)
 for turn in S:
  var at=x+turn*.31
  bx(at,y,face+.021*dir,.103,.015,.013,INK)
  for slope in S:
   bx(at+.036*turn,y+.019*slope,face+.021*dir,.062,.015,.013,INK,1,0.,-turn*slope*.721)
 var k=1+index*2+(30 if side>0. else 0)
 var text=signboard(pos(x,y,face+.028*dir),A+(0. if dir>0. else PI),"%02d, %02d"%[k,k+1],.106)
 text.name="BurekPair_%02d"%k

func column(x,z,floor_y,i,side):
 var base=Vector3(x,floor_y-.14,z)
 var top=Vector3(x,4.217,z)
 m.tube(O+b*base,O+b*top,.127,ZINC,1,20)
 for pair in [[floor_y,.159,.376],[floor_y+.227,.167,.041],[3.32,.154,.224],[3.418,.207,.054],[4.091,.167,.146]]:
  pipe(Vector3(x,pair[0]-pair[2]*.5,z),Vector3(x,pair[0]+pair[2]*.5,z),pair[1],PALE,16)
 for k in 8:
  var t=k*PI*.25
  var u=Vector3(x+cos(t)*.177,3.396,z+sin(t)*.177)
  pipe(u,u-Vector3.UP*.1,.015,FE,6)
 var body=StaticBody3D.new()
 body.name="BurekColumn_%02d"%(i+(16 if side>0. else 0))
 body.position=O+b*((base+top)*.5)
 var collision=CollisionShape3D.new()
 var shape=CylinderShape3D.new()
 shape.height=top.y-base.y
 shape.radius=.127
 collision.shape=shape
 body.add_child(collision)
 d.add_child(body)

func install(owner,loader=null):
 d=owner
 rng.seed=660128
 glass=d.material("bdc4c6",.479,.048)
 glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 glass.albedo_color=Color(.745,.788,.829,.53)
 roof()
 await stalls(loader)
 await pavilions(loader)
 if loader and loader.budget_spent():await loader.stage(82,"Sprzedawcy i klienci")
 preload("res://v660/burek_people.gd").new().setup(owner,self)
 print("TW_MARKET counters ",JSON.stringify([tall_stacks,baskets,awnings,fruit.size()]))
 if loader and loader.budget_spent():await loader.stage(82,"Hala targowa")
 var parts=m.bake()
 for group in parts:
  var block=MeshInstance3D.new()
  block.name="Burek_"+group
  block.mesh=parts[group]
  block.visibility_range_end=69. if group=="Towar" else 148.
  d.add_child(block)
  if group=="Snow":winter_nodes.append(block)
 var mm=MultiMesh.new()
 var fruit_mesh=SphereMesh.new()
 fruit_mesh.radial_segments=7
 fruit_mesh.rings=4
 fruit_mesh.material=d.material("ffffff",.56)
 mm.use_colors=true
 mm.transform_format=MultiMesh.TRANSFORM_3D
 mm.mesh=fruit_mesh
 mm.instance_count=fruit.size()
 for i in fruit.size():
  mm.set_instance_transform(i,fruit[i])
  mm.set_instance_color(i,colors[i])
 var node=MultiMeshInstance3D.new()
 node.multimesh=mm
 node.visibility_range_end=57.
 d.add_child(node)
 var timer=Timer.new()
 timer.wait_time=.35
 var list=winter_nodes
 timer.timeout.connect(func():
  for n in list:n.visible=owner.winter
 )
 owner.add_child(timer)
 timer.start()

func arch(z):
 return 5.631-.051*z*z

func roof():
 m.group="Kratownica"
 for side in S:
  var z=side*5.15
  for y in [3.421,4.137]:
   bx(0.,y,z,42.22,.11,.13,FE,2)
  pipe(Vector3(-21.,4.061,z+side*.196),Vector3(21.,4.061,z+side*.196),.094,PALE)
  for i in 16:
   var x=-21.+2.8*i
   var floor_y=level(x,z)
   column(x,z,floor_y,i,side)
   for brace in S:
    if (brace<0. and i==0) or (brace>0. and i==15):continue
    bx(x+brace*.372,3.784,z,.982,.103,.136,ZINC,1,0.,brace*.764)
    bx(x+brace*.211,3.643,z,.096,.399,.141,ZINC)
   if i==15:continue
   aisle_sign(x+1.4,z,i,side)
   # Slight sag in the cable beneath the gutter. Clamps are on the posts.
   for j in 4:
    var u=j*.25
    var v=u+.25
    pipe(Vector3(x+2.8*u,3.97-.074*sin(PI*u),z-side*.156),Vector3(x+2.8*v,3.97-.074*sin(PI*v),z-side*.156),.014,DARK,6)
   bx(x,3.977,z-side*.163,.071,.091,.087,ZINC)
   for k in 4:
    bx(x+.35+k*.7,3.78,z,.969,.083,.086,FE,2,0.,(.793 if k%2==0 else -.793))
    bx(x+.35+k*.7,3.781,z,.953,.044,.099,PALE,2,0.,(.793 if k%2==0 else -.793))
 for i in 16:
  var x=-21.+2.8*i
  for j in range(-9,9):
   var z=(j+.5)*.586
   var pitch=atan(.102*z)
   var run=.586/cos(pitch)
   var y=arch(z)
   bx(x,y,z,.121,.156,run+.009,FE,2,pitch)
   bx(x,y-.081,z-.007,.164,.027,run+.008,PALE,2,pitch)
   if i<15:
    d.box(pos(x+1.4,y+.065,z),Vector3(2.795,.022,run),glass,A,Color.WHITE,pitch)
   if j in [-9,8]:
    m.group="Snow"
    if i<15:
     bx(x+1.4,y+.127,z,2.788,.061,run*.967,SNOW,6,pitch)
    m.group="Kratownica"
  if i%3==0:
   bx(x,4.13,0.,.079,.081,10.384,FE,2)
   for j in range(-6,6):
    var z=j*.832
    var z1=(j+1)*.832
    pipe(Vector3(x,4.13,z if j%2==0 else z1),Vector3(x,arch(z1 if j%2==0 else z)-.037,z1 if j%2==0 else z),.039,FE,6)
  if i%2==0:
   var z=1.97 if i%4==0 else -1.97
   pipe(Vector3(x,4.19,z),Vector3(x,arch(z),z),.023)
   bx(x,4.187,z,.331,.091,.163,FE)
   d.box(pos(x,4.125,z),Vector3(.299,.048,.131),d.lit,A)
   var lamp=OmniLight3D.new()
   lamp.position=pos(x,4.027,z)
   lamp.light_color=Color("ffd4a3")
   lamp.omni_range=7.51
   lamp.light_energy=2.86
   lamp.shadow_enabled=i in [2,8,12]
   lamp.distance_fade_enabled=true
   lamp.distance_fade_begin=27.
   lamp.distance_fade_length=19.
   d.add_child(lamp)
 for j in range(-9,10):
  var z=j*.586
  bx(0.,arch(z)+.014,z,42.077,.052,.061,FE,2)
 for s in S:
  var z=s*3.516
  bx(0.,arch(z)-.139,z,42.05,.116,.094,ZINC)
  bx(0.,arch(z)-.197,z,42.05,.024,.178,PALE,2)
  pipe(Vector3(-21.,arch(z)-.119,z+.089),Vector3(21.,arch(z)-.119,z+.089),.019,DARK,7)
  for i in 16:
   bx(-21.+2.8*i,arch(z)-.096,z,.054,.2,.238,FE,2)


func ball(x,y,z,diameter,h,c):
 var v=Vector3(diameter,h,diameter)
 fruit.append(Transform3D(Basis.IDENTITY.scaled(v),crate_shift*pos(x,y,z)))
 colors.append(c)

# Large cut flowers in the pale raised boxes in the hall photograph.
# https://s.inyourpocket.com/gallery/162989.jpg
func flowers(x,y,z,tall=false):
 for j in 3:
  var cx=x+(j-1)*.243
  var pot=Color("c68a5c") if j==1 else Color("dbc296")
  var height=rng.randf_range(.368,.42) if tall else rng.randf_range(.218,.341)
  var size=rng.randf_range(.151,.211)
  if tall:
   var cream=Color("dfd0ac")
   bx(cx,y+height*.5,z,.201,height,.296,cream)
   for s in S:
    for t in S:bx(cx+.092*s,y+height*.5,z+.142*t,.037,height+.024,.035,cream.lightened(.18))
    bx(cx,y+height-.021,z+.152*s,.217,.037,.026,cream.lightened(.14))
    bx(cx,y+.039,z+.152*s,.216,.047,.021,cream.darkened(.13))
  elif j==0:
   pipe(Vector3(cx,y,z),Vector3(cx,y+height,z),size*.5,pot,12)
   pipe(Vector3(cx,y+height-.021,z),Vector3(cx,y+height+.021,z),size*.56,pot.lightened(.14),12)
  else:
   bx(cx,y+height*.5,z,size,height,size,pot)
   bx(cx,y+height,z,size+.021,.027,size+.021,pot.lightened(.14))
  bx(cx,y+height+.024,z,size*.74,.009,size*.74,Color("422f29"))
  for k in 12:
   var phi=k*2.399
   var h=rng.randf_range(.67,.976) if tall else rng.randf_range(.27,.65)
   var dx=sin(phi)*.143
   var dz=cos(phi)*.14
   var a=Vector3(cx+.104*dx,y+height-.013,z+.104*dz)
   var q=Vector3(cx+dx,y+height+h,z+dz)
   var green=Color(GRASS[k%4])
   var half=Vector3(-dz,0.,dx)*.134
   var mid=a.lerp(q,.51)+Vector3.UP*.048
   if k%3!=0:
    for s in S:
     m.layer(1).quad(O+b*a,O+b*(mid-half),O+b*q,O+b*(mid+half),b*Vector3.RIGHT*s,green)
   else:
    m.tube(O+b*a,O+b*q,.007,green,1,5,false)
    var tint=Color("bc2424") if tall and j!=0 else Color(PETALS[j])
    for n in 5:
     var t=TAU*n/5.
     ball(q.x+.023*cos(t),q.y+.02,q.z+.024*sin(t),.039,.063,tint.lightened(.027*n))
    ball(q.x,q.y+.044,q.z,.042,.033,Color("f3bb5c"))

func basket(x,y,z,palette):
 baskets+=1
 var straw=Color("c39758")
 var centre=Vector3(x,y,z)
 for k in 14:
  var a=k*TAU/14.
  var next=(k+1)*TAU/14.
  var spoke=Vector3(cos(a),0.,sin(a))
  var end=Vector3(cos(next),0.,sin(next))
  pipe(centre+spoke*.184,centre+Vector3.UP*.159+spoke*.266,.011,straw,5)
  for row in 5:
   var p=centre+Vector3.UP*(.023+.036*row)
   var r=.19+.019*row
   pipe(p+spoke*r,p+end*r,.019,straw.darkened(.034*(row%3)),6)
 pipe(centre+Vector3.UP*.025,centre+Vector3.UP*.113,.196,Color("835735"),12)
 for i in 12:
  var a=PI*i/12.
  var c=PI*(i+1)/12.
  pipe(centre+Vector3(.25*cos(a),.154+.291*sin(a),0.),centre+Vector3(.25*cos(c),.154+.291*sin(c),0.),.017,straw,6)
 for i in 25:
  var r=.041*sqrt(i)
  var angle=i*2.399
  ball(x+r*cos(angle),y+.24-r*.38,z+r*sin(angle),.089,.091,Color(GOODS[palette]).lightened(.15*rng.randf()))

# Filled plastic crates and wooden apple boxes with irregular stacks.
# https://s.inyourpocket.com/gallery/162990.jpg
func crate(x,y,z,palette,filled,angle=0.):
 crate_origin=pos(x,y,z)
 crate_rotation=Basis(Vector3.UP,angle)
 crate_shift=Transform3D(crate_rotation,crate_origin-crate_rotation*crate_origin)
 crate_body(x,y,z,palette,filled)
 crate_rotation=Basis.IDENTITY
 crate_shift=Transform3D.IDENTITY

func crate_body(x,y,z,palette,filled):
 var plastic=palette%3==0 or palette==4
 var tints=["328461","3084a4","398165","23654d","2c3940"]
 var c=Color(tints[absi(roundi(x*7.+z*11.))%5]) if plastic else WOOD.darkened(.076*(palette%4))
 bx(x,y+.017,z,.779,.034,.563,c)
 for s in S:
  for t in S:bx(x+.364*s,y+.116,z+.251*t,.041,.223,.041,c.darkened(.16))
  for j in 3:
   bx(x,y+.065*j+.053,z+.282*s,.78,.047,.021,c)
   bx(x+.387*s,y+.065*j+.053,z,.019,.047,.566,c)
 if plastic:
  for s in S:
   bx(x,y+.221,z+.282*s,.793,.037,.04,c.lightened(.094))
   bx(x+s*.386,y+.221,z,.028,.037,.569,c.lightened(.094))
   for j in 17:
    bx(x+(j-8)*.04,y+.121,z+s*.284,.011,.162,.024,c)
   for j in 12:
    bx(x+s*.386,y+.121,z+(j-5.5)*.043,.022,.162,.011,c)
 if not filled:return
 bx(x,y+.094,z,.726,.094,.529,Color("805833"))
 if palette==6:
  for i in 4:
   for j in 3:
    var leafy=Color("99af5e").lightened(rng.randf_range(.04,.31))
    var cx=x+(i-1.5)*.167
    var cz=z+(j-1)*.157
    ball(cx,y+.212,cz,.169,.179,leafy)
    for k in 5:
     var phi=k*1.257
     ball(cx+.047*cos(phi),y+.194,cz+.047*sin(phi),.092,.157,leafy.darkened(.12+.02*k))
  return
 var tint=Color("513859") if palette==7 else Color(GOODS[palette%6])
 for u in 7:
  for v in 5:
   var scale_m=rng.randf_range(.083,.099)
   var a=x+(u-3)*.10+rng.randf_range(-.008,.008)
   var h=y+.183+rng.randf_range(-.008,.007)
   var q=z+(v-2)*.094+rng.randf_range(-.011,.011)
   ball(a,h,q,scale_m,scale_m*(.84 if palette%2==0 else 1.14),tint.lightened(.159*rng.randf()))
   if u>0 and v>0 and rng.randf()<.426:
    ball(a-.046,h+.051,q-.042,scale_m,scale_m,tint.darkened(.187*rng.randf()))

func stalls(loader=null):
 for j in 28:
  if loader and loader.budget_spent():await loader.stage(82,"Stragany na Burku")
  m.group="Stragany"
  var x=(j%14)*2.85-18.5
  # Widen the gap across both rows for the mapped north-south footway.
  if j%14==7:x+=.273
  var z=2.833 if j<14 else -2.833
  var y=level(x,z)
  var h=.758+(j%3)*.017
  for s in S:
   for end in S:
    var g=level(x+s*.449,z+end*1.15)
    bx(x+s*.449,(y+h+g-.137)*.5,z+end*1.15,.065,y+h-g+.137,.061,ZINC)
    bx(x+s*.449,g+.035,z+end*1.15,.083,.19,.075,DARK)
   bx(x+.458*s,y+h-.035,z,.043,.074,2.578,ZINC)
   bx(x,y+h-.035,z+1.27*s,.914,.074,.038,ZINC)
   bx(x+.448*s,y+.202,z,.062,.047,2.386,FE,2)
  for n in 15:
   var tone=WOOD.lightened(.113*sin(float(n*5+j*17))+.025)
   bx(x,y+h-.021,z+(n-7)*.169,.883,.054,.164,tone)
   bx(x,y+.235,z+(n-7)*.16,.876,.041,.156,tone.darkened(.212))
   for s in S:bx(x+s*.39,y+h+.006,z+(n-7)*.169,.014,.003,.014,FE,2)
  var stand=d.barrier(pos(x,y+(h-.14)*.5,z),Vector3(.959,h+.152,2.578))
  stand.rotation.y=A
  stand.name="BurekTable_%02d"%j
  m.group="Towar"
  if j%3!=0:crate(x,y+.264,z-.4,0,false)
  if j%7!=0 and j%2!=0:
   var edge=-1. if z>0. else 1.
   var px=x+(.266 if j%4==1 else -.25)
   pipe(Vector3(px,y+h,z+edge*.979),Vector3(px,y+h+.43,z+edge*.979),.011,WOOD,5)
   bx(px,y+h+.414,z+edge*.979,.223,.126,.017,DARK)
   signboard(pos(px,y+h+.417,z+edge*.995),PI+A if z>0. else A,["4,50","6,00","8,50","12 zł","9,00"][j%5],.057)
  if j in [0,5,14,21]:
   var side=1. if z>0. else -1.
   if j==14 or j==5:
    flowers(x,y+h+.009,z+side*.684,true)
    basket(x,y+h+.009,z-side*.772,0)
   else:
    crate(x,y+h+.009,z+side*.769,6,true,PI*.5)
    basket(x,y+h+.009,z,3)
    crate(x,y+h+.009,z-side*.768,7,true,-.093)
   continue
  for k in [-1,0,1]:
   if j%7==0:
    if k==0:continue
    crate(x,y+h+.009,z+k*.738,3,false)
    continue
   if (k==0 and j in [2,8,11,15,20,25]) or (k==1 and j in [3,18,23]):
    var layers=3 if j in [2,15,25] else 2
    for level_index in layers:
     crate(x,y+h+.009+.239*level_index,z+k*.748,3 if level_index%2==0 else 0,false)
    crate(x,y+h+.009+.239*layers,z+k*.748,[6,4,0,7][j%4],true,.031)
    tall_stacks+=1
    continue
   if (j+k)%6==0:
    if j%3!=0:basket(x,y+h+.009,z+k*.742,j%6)
    continue
   if j%4==1 or (j+k)%9==2:
    flowers(x,y+h+.006,z+k*.755)
   else:
    var high=(j+k)%5==0
    var shake=rng.randf_range(-.036,.036)
    if high:crate(x,y+h+.009,z+k*.748,3,false)
    crate(x+shake,y+h+(.249 if high else .009),z+k*.748,(j+k+8)%8,true,.068*sin(2.81*j+k))


# The survey traces both eaves across footway 1013386055. Set the kiosk
# end walls back under the eaves along the mapped pedestrian centre line.
static func wall_ring(id,ring):
 if id not in ["E424","E3B4"]:return ring
 var output=[]
 var origin=Vector2(179.676,109.462)
 var across=Vector2(3.749,-1.583).normalized()
 for pt in ring:
  var point=Vector2(pt[0],pt[1])
  var dist=(point-origin).dot(across)
  if id=="E424" and dist> -1.32:point+=across*(-1.32-dist)
  if id=="E3B4" and dist<1.32:point+=across*(1.32-dist)
  output.append([point.x,point.y])
 return output

func pavilions(loader=null):
 m.group="Pawilony"
 var footprints={}
 var lots=JSON.parse_string(FileAccess.get_file_as_string("res://v660/blocks.json"))
 for row in lots:
  var id=row[0]
  if id not in ["E3B3","E3B4","E424","DDC3","E2B5"]:continue
  if loader and loader.budget_spent():await loader.stage(82,"Pawilony na Burku")
  var pts=PackedVector2Array()
  for p in row[1]:pts.append(Vector2(p[0],p[1]))
  footprints[id]=Geometry2D.offset_polygon(pts,.075)[0]
  gables(id,row[2],row[2]+row[3])
  pts.clear()
  for p in wall_ring(id,row[1]):pts.append(Vector2(p[0],p[1]))
  var area=0.
  for i in pts.size():area+=pts[i-1].cross(pts[i])
  for i in pts.size():
   var a=pts[i-1]
   var q=pts[i]
   var len_m=a.distance_to(q)
   var run=Vector3(q.x-a.x,0.,q.y-a.y).normalized()
   var out=Vector3(run.z,0.,-run.x)*signf(area)
   var yaw=atan2(out.x,out.z)
   var axis=Basis(Vector3.UP,yaw)
   var center=Vector3((a.x+q.x)*.5,0.,(a.y+q.y)*.5)
   var ground=d.height(center.x,center.z)
   var top=maxf(row[2]+row[3],ground+2.35)
   var across=absf(run.dot(b.x))<.8
   var inward=out.dot((O-center).normalized())>.02
   var face=Transform3D(axis,center+Vector3.UP*ground)
   var h=top-ground
   var c=Color("934131") if id in ["E424","E3B3","E3B4"] else Color("8c4933")
   panel(face,0.,h-.084,.117,len_m+.039,.179,.19,c.darkened(.21))
   panel(face,0.,.132,.132,len_m,.65,.131,FE)
   panel(face,0.,h-.243,.127,len_m+.056,.136,.183,WOOD)
   if len_m<.87:continue
   var pitch=minf(2.433,h-.253)
   var eave=.958 if inward and not across else .373
   if h>pitch+.42:
    for band in floori((h-pitch-.32)/.111):
     panel(face,0.,h-.339-.111*band,.127,len_m-.027,.104,.063,WOOD.darkened(.116+.038*(band%3)))
   var awning=face.translated_local(Vector3(0.,pitch+.146,eave*.46))
   awning.basis*=Basis(Vector3.RIGHT,.266)
   panel(awning,0.,0.,0.,len_m+.035,.083,eave,c)
   for band in range(1,ceili(eave/.314)):
    panel(awning,0.,.052,eave*.5-band*.314,len_m-.013,.038,.054,c.darkened(.166))
   for step in ceili(len_m/.184):
    panel(awning,-len_m*.5+.084+step*.184,.044,0.,.066,.054,eave+.014,c.lightened(.107))
   m.group="Snow"
   panel(awning,0.,.072,0.,len_m,.047,eave*.899,SNOW,6)
   m.group="Pawilony"
   panel(face,0.,pitch+.034,eave*.964,len_m,.099,.103,FE,2)
   for s in S:
    var x=s*(len_m*.5-.066)
    panel(face,x,pitch*.45,.168,.13,pitch*1.185,.186,c)
    if len_m>3.1 and s>0:
     m.tube(face*Vector3(x,-.14,.36),face*Vector3(x,pitch+.01,.36),.054,FE,2,9)
     for y in [.33,1.43,pitch-.27]:
      panel(face,x,y,.308,.162,.041,.217,PALE,2)
   if len_m<1.53:
    for n in 14:panel(face,0.,pitch-.12-n*.138,.129,len_m-.233,.133,.079,WOOD)
    continue
   var count=maxi(1,roundi(len_m/2.63))
   for j in count:
    var sector=face.translated_local(Vector3(len_m*((j+.5)/count-.5),0.,0.))
    kiosk(sector,len_m/count-.1,pitch,inward,across,int(i+j+absi(hash(id))%7))
    if not across and inward and pitch>2.31 and (j+i)%3==1:
     fabric(sector,len_m/count-.155,pitch,(j+i)%2==0)
    if not across and id in ["E424","E3B3","E3B4"] and out.dot(b.z)<-.86:
     stripe(sector,minf(2.151,len_m/count-.327),pitch)

 retire_background(footprints)

func panel(f:Transform3D,x,y,z,w,h,depth,tint:Color,kind=1):
 m.box(f*Vector3(x,y,z),Vector3(w,h,depth),tint,kind,.0,f.basis)

# Short teal and striped canvas fronts under the fixed metal eaves.
# https://s.inyourpocket.com/gallery/162987.jpg
func fabric(f,width,h,striped):
 awnings+=1
 var pitch=f.translated_local(Vector3(0.,h-.012,1.083))
 pitch.basis*=Basis(Vector3.RIGHT,.16)
 var step=width/9.
 for i in 9:
  var tint=Color("317368").darkened(.032*(i%2))
  if striped:tint=Color("426e99") if i%2 else Color("f0e2c6")
  var x=(i-4)*step
  panel(pitch,x,0.,0.,step,.033,.736,tint)
  panel(f,x,h-.115,1.438,step,.104,.033,tint)
 for side in S:
  var x=(width*.5-.061)*side
  m.tube(f*Vector3(x,h-.238,.378),f*Vector3(x,h-.097,1.425),.014,FE,2,7)

func stripe(f:Transform3D,width:float,h:float):
 var slope=f.translated_local(Vector3(0.,h-.017,.713))
 slope.basis*=Basis(Vector3.RIGHT,.342)
 var width_step=width/7.
 for i in 7:
  var c=Color("396d9e") if i%2!=0 else Color("f1e7d8")
  var x=width_step*(i-3)
  panel(slope,x,0.,0.,width_step,.031,1.176,c)
  panel(f,x,h-.273,1.265,width_step,.139,.032,c)
  var p=f*Vector3(x,h-.324,1.25)
  m.tube(p,p+f.basis.z*.032,width_step*.473,c,1,16,true)
 for s in S:
  m.tube(f*Vector3(width*.46*s,h-.589,.284),f*Vector3(width*.46*s,h-.229,1.147),.026,PALE,2,7)
 
# Keep the display in the existing baked goods mesh. Leaf clusters and
# flower heads share the single instanced produce mesh under the canopy.
func herb_rack(f:Transform3D,w,h,n):
 var top=h-.574
 var rod=w*.406
 m.tube(f*Vector3(-rod,top,.513),f*Vector3(rod,top,.513),.013,PALE,2,7)
 for side in S:
  panel(f,side*(rod-.014),top,.412,.027,.049,.245,ZINC,2)
 for k in 6:
  var x=(k-2.5)*rod*.327
  var tie=top-.081-.019*((k+n)%3)
  var stem=f*Vector3(x,tie,.511)
  m.tube(stem,f*Vector3(x,top+.011,.513),.006,WOOD,1,5,false)
  for j in 7:
   var a=j*2.399+k
   var size=.061+.022*((j+k+n)%4)
   var tip=f*Vector3(x+.062*sin(a),tie-size,.511+.056*cos(a))
   m.tube(stem,tip,.004,Color("98a55f"),1,4,false)
   var axis=Basis(Vector3.UP,a)*Basis(Vector3.RIGHT,-.41)
   fruit.append(Transform3D(axis.scaled_local(Vector3(.032,.118,.043)),tip))
   colors.append(Color(GRASS[(k+n+j)%4]).lightened(.061*(k%3)))
   if j%2==0:
    fruit.append(Transform3D(axis.scaled_local(Vector3(.039,.042,.044)),tip-Vector3.UP*.047))
    colors.append(Color(["ad85ad","edc687","c8bf8d"][(n+k)%3]))
  m.tube(stem-Vector3.UP*.019,stem-Vector3.UP*.034,.024,Color("d4b68c"),1,7)

func kiosk(f:Transform3D,w,h,front,across,n):
 var warm=front and n%3!=2
 var door=across or (not front and n%3==0)
 var shade=Color(["513328","613927","51423a","663729"][n%4])
 var yaw=atan2(f.basis.z.x,f.basis.z.z)
 panel(f,0.,h*.46,.155,w-.097,h*1.092,.15,shade)
 for s in S:
  panel(f,(w*.5-.05)*s,h*.46,.25,.078,h*1.09,.106,shade.lightened(.24))
 if door:
  for row in 11:
   panel(f,0.,h-.157-row*.161,.265,w-.164,.148,.061,shade.lightened((row%3)*.035))
  panel(f,0.,h*.464,.318,1.067,h*.931,.074,DARK)
  panel(f,0.,h*.454,.366,.962,h*.894,.051,shade)
  panel(f,0.,h*.624,.396,.818,.858,.038,Color("3c535e"))
  for j in 4:panel(f,0.,h*.624+(j-1.5)*.212,.431,.876,.041,.023,FE)
  panel(f,.357,.988,.449,.037,.27,.078,PALE,2)
  if w>2.49:
   for s in S:
    var span=(w-1.4)*.5
    panel(f,s*(.587+span*.5),h*.613,.316,span,.939,.082,DARK)
    panel(f,s*(.587+span*.5),h*.613,.377,span-.065,.831,.051,Color("758789"))
    panel(f,s*(.587+span*.5),h*.613-.226,.417,span,.059,.042,FE)
  return
 panel(f,0.,h*.471,.249,w-.207,h*.967,.068,DARK)
 var rolls=2+(n%4) if warm else ceili((h+.089)/.109)
 for j in rolls:
  panel(f,0.,h-.098-j*.109,.342,w-.216,.103,.071,FE.lightened(.029*(j%3)),2)
 if not warm:
  panel(f,0.,.426,.392,.224,.056,.065,DARK)
  panel(f,0.,.391,.414,.129,.026,.072,ZINC,2)
  for side in S:
   panel(f,(w*.5-.124)*side,h*.5,.397,.043,h,.042,ZINC,2)
  return
 var slot=n%6
 # The former modulo pair made honey and bread impossible.
 if slot==1 and shop_index%2==1:slot=2
 elif slot==4 and shop_index%2==0:slot=5
 for j in 9:
  panel(f,0.,1.029+j*.116,.292,w-.226,.108,.017,shade.lightened(.243+.044*((j+n)%3)))
 for side in S:
  panel(f,(w*.5-.153)*side,1.435,.367,.067,.932,.178,shade.lightened(.27))
 panel(f,0.,.938,.427,w-.174,.085,.528,WOOD)
 for j in 7:panel(f,0.,.849-j*.13,.346,w-.215,.121,.078,shade.lightened(.1))
 for j in 5:panel(f,(w-.293)*(j-2)*.247,.469,.404,.051,.837,.049,shade.lightened(.204))
 panel(f,0.,.928,.683,w-.167,.048,.036,ZINC,2)
 m.group="Towar"
 if slot==3:herb_rack(f,w,h,n)
 for row in 2:
  var y=1.006+row*.307
  panel(f,0.,y,.342,w-.197,.039,.187,WOOD)
  var count=clampi(int((w-.32)/.168),5,17)
  for k in count:
   var size=.101+rng.randf()*.052
   var x=(w-.36)*((k+.5)/count-.5)
   var item=f*Vector3(x,y+.027,.387)
   var color=Color(GOODS[(n+row+k/3)%6])
   if slot in [2,3]:
    var cap=item+Vector3.UP*size
    m.tube(item,cap,.051,Color("d89e4a") if slot==2 else Color("4a6c45"),1,9)
    m.tube(cap,cap+Vector3.UP*.021,.048,Color("d9b677"),2,9)
    panel(f,x,y+.027+size*.49,.436,.074,.061,.014,Color("edcf98"))
    panel(f,x,y+.035+size*.49,.445,.053,.012,.006,Color("83482c"))
   elif slot==0:
    if k%2!=0:continue
    m.tube(item,item+Vector3.UP*.089,.066,BRICK,1,7)
    for j in 6:
     var a=j*2.39
     var tip=item+Vector3(.048*sin(a),.173+.037*rng.randf(),.042*cos(a))
     m.tube(item+Vector3.UP*.076,tip,.01,Color(GRASS[j%4]),1,4,false)
     fruit.append(Transform3D(Basis.IDENTITY.scaled(Vector3(.048,.026,.046)),tip))
     colors.append(Color(PETALS[(k+j)%4]))
   else:
    for j in 5:
     var loc=item+f.basis*Vector3(.054*sin(2.42*j),.045+.015*j,.042*cos(2.42*j))
     var scale_m=Vector3(.157,.037,.082) if slot==5 else Vector3(.076,.036,.075)
     fruit.append(Transform3D(f.basis.scaled_local(scale_m),loc))
     colors.append(Color("cf9664") if slot==5 else color.lightened(.041*j))
  panel(f,0.,y+.024,.492,w-.213,.048,.038,WOOD)
  for div in [-1,0,1]:
   var x=(w-.312)*div*.318
   panel(f,x,y+.021,.518,.174,.075,.016,Color("eddabc"))
   panel(f,x,y+.026,.529,.127,.013,.008,Color("944c3b"))
   panel(f,x,y+.068,.517,.049,.024,.021,FE,2)
 m.group="Pawilony"
 d.box(f*Vector3(0.,h-.511,.378),Vector3(w*.67,.049,.12),d.lit,yaw)
 if w>1.764:
  var sign_ink=Color(["71464c","3d6047","95552c","334838","7d4938","613e28"][slot])
  panel(f,0.,h-.233,.417,1.477,.293,.051,sign_ink)
  for side in S:
   panel(f,0.,h-.233+side*.134,.443,1.481,.018,.019,WOOD)
  var board=signboard(f*Vector3(0.,h-.235,.448),yaw,["KWIATY","WARZYWA","MIODY","ZIOŁA","OWOCE","PIECZYWO"][slot],.15)
  board.name="BurekShop%02d"%shop_index
  shop_index+=1


# Only remove triangles from the five measured lots. Keep the rest of each
# shared district backdrop, including materials used on neighbouring blocks.
func retire_background(footprints):
 var totals={}
 for id in footprints:totals[id]=0
 for name in ["Survey backdrop 1 -2","Survey backdrop 2 -2"]:
  var old=d.get_parent().get_node("City/"+name)
  var rebuilt=ArrayMesh.new()
  var count=0
  for i in old.mesh.get_surface_count():
   var arrays=old.mesh.surface_get_arrays(i)
   var points=arrays[Mesh.ARRAY_VERTEX]
   var indices=arrays[Mesh.ARRAY_INDEX]
   if indices==null or indices.is_empty():indices=PackedInt32Array(range(points.size()))
   var keep=PackedInt32Array()
   for k in range(0,indices.size(),3):
    var centroid=old.global_transform*((points[indices[k]]+points[indices[k+1]]+points[indices[k+2]])/3.)
    var remove=false
    for id in footprints:
     if Geometry2D.is_point_in_polygon(Vector2(centroid.x,centroid.z),footprints[id]):
      totals[id]+=1
      count+=1
      remove=true
      break
    if not remove:
     keep.append(indices[k])
     keep.append(indices[k+1])
     keep.append(indices[k+2])
   if keep.is_empty():continue
   arrays[Mesh.ARRAY_INDEX]=keep
   rebuilt.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
   rebuilt.surface_set_material(rebuilt.get_surface_count()-1,old.get_active_material(i))
  if count>0:old.mesh=rebuilt
 print("BUREK_CLEARED ",totals)

func gables(id,base,eave):
 var section=SURVEY[id]
 var vertices=PackedVector3Array()
 for point in section[0]:vertices.append(Vector3(point[0],base+point[1],point[2]))
 for loop in section[1]:
  var flat=PackedVector2Array()
  for i in loop:flat.append(Vector2(vertices[i].x,vertices[i].z))
  var tris=Geometry2D.triangulate_polygon(flat)
  for t in range(0,tris.size(),3):
   var u=vertices[loop[tris[t]]]
   var q=vertices[loop[tris[t+1]]]
   var v=vertices[loop[tris[t+2]]]
   m.layer(1).quad(u,q,v,u,Vector3.UP,BRICK)
   m.group="Snow"
   var lift=Vector3.UP*.027
   m.layer(6).quad(u+lift,q+lift,v+lift,u+lift,Vector3.UP,SNOW)
   m.group="Pawilony"
 for edge in section[2]:
  var u=vertices[edge[0]]
  var v=vertices[edge[1]]
  var low_u=Vector3(u.x,eave-.15,u.z)
  var low_v=Vector3(v.x,eave-.15,v.z)
  var outward=Vector3(v.z-u.z,0.,u.x-v.x)
  for sign_f in S:
   m.layer(1).quad(low_u,u,v,low_v,outward*sign_f,Color("be956f"))
  m.tube(u,v,.054,FE,2,7,false)

# Coordinates in metres from GUGiK 1263, horizon.json.gz LoD2, verticals
# relative to the official lot bases. Vertex pool, roof planes, fascia edges.
const SURVEY={
 "E3B3":[[[189.36,3.2,101.67],[190.58,4.02,101.1],[193.48,3.78,99.74],[194.51,3.09,99.25],[195.54,3.78,98.77],[200.86,3.77,96.27],[201.35,3.45,96.04],[202.63,3.31,98.77],[202.59,3.34,98.79],[196.14,3.35,101.83],[195.75,3.09,102.01],[195.23,3.44,102.25],[191.04,3.48,104.22],[190.69,3.24,104.39],[193.15,4.31,101.12],[191.54,4.38,101.73],[200.5,4.24,97.55],[196.64,4.25,99.36]],[[12,11,14,15],[9,8,16,17],[0,13,12,15,1],[10,9,17,4,3],[11,10,3,2,14],[2,1,15,14],[5,4,17,16],[8,7,6,5,16]],[[0,1],[1,2],[2,3],[3,4],[4,5],[5,6],[6,7],[7,8],[8,9],[9,10],[10,11],[11,12],[12,13],[13,0]]],
 "E3B4":[[[189.36,2.94,101.67],[190.69,2.9,104.39],[190.06,3.32,104.68],[185.89,3.34,106.64],[185.85,3.35,106.66],[185.44,3.07,106.85],[184.89,3.45,107.11],[184.79,3.45,107.16],[179.06,3.46,109.81],[178.24,4.36,108.0],[177.82,3.89,107.07],[182.95,3.88,104.67],[183.54,3.48,104.39],[184.16,3.06,104.1],[184.63,3.38,103.88],[185.06,3.66,103.68],[187.94,3.88,102.33],[187.8,4.23,103.43],[186.27,4.18,104.31],[182.7,4.35,105.92]],[[4,3,2,17,18],[8,7,6,19,9],[0,16,17,2,1],[15,14,13,5,4,18],[11,10,9,19],[13,12,11,19,6,5],[16,15,18,17]],[[0,1],[1,2],[2,3],[3,4],[4,5],[5,6],[6,7],[7,8],[8,9],[9,10],[10,11],[11,12],[12,13],[13,14],[14,15],[15,16],[16,0]]],
 "DDC3":[[[186.74,3.88,121.59],[187.16,3.88,121.39],[188.15,4.72,123.47],[204.29,4.71,115.8],[203.9,4.38,114.97],[205.93,4.38,114.01],[206.62,4.09,113.69],[206.02,4.09,112.41],[206.45,3.91,112.21],[210.83,3.91,121.52],[210.42,4.08,121.7],[209.82,4.08,120.43],[209.1,4.38,120.77],[207.1,4.38,121.71],[206.71,4.72,120.88],[190.49,4.75,128.4],[191.48,3.9,130.47],[191.08,3.89,130.7],[188.93,5.74,126.19],[204.26,5.75,118.95]],[[12,19,18,17,16,15,14,13],[5,19,12,11,10,9,8,7,6],[5,4,3,2,1,0,18,19]],[[0,1],[1,2],[2,3],[3,4],[4,5],[5,6],[6,7],[7,8],[8,9],[9,10],[10,11],[11,12],[12,13],[13,14],[14,15],[15,16],[16,17],[17,18],[18,0]]],
 "E424":[[[164.67,3.6,116.6],[164.64,3.63,116.54],[163.42,3.64,113.85],[163.92,3.97,113.62],[166.69,4.14,112.32],[167.48,3.62,111.95],[168.12,3.19,111.64],[168.57,3.49,111.43],[169.16,3.88,111.16],[171.99,3.87,109.83],[173.2,3.02,109.26],[174.26,3.73,108.77],[177.23,3.74,107.38],[177.51,3.74,107.24],[177.91,4.19,108.12],[178.75,3.26,109.97],[174.93,3.31,111.77],[174.53,3.03,111.96],[173.96,3.43,112.23],[173.88,3.43,112.27],[169.82,3.44,114.17],[169.79,3.44,114.19],[169.41,3.19,114.37],[168.8,3.59,114.65],[168.72,3.59,114.69],[171.81,4.3,111.02],[170.24,4.3,111.75],[175.4,4.2,109.35],[166.61,4.47,113.42],[165.06,4.42,114.29]],[[21,20,19,18,25,26],[27,11,10,17,16],[22,21,26,8,7,6],[0,24,23,28,29,1],[10,9,25,18,17],[14,13,12,11,27],[23,22,6,5,4,28],[16,15,14,27],[9,8,26,25],[3,2,1,29],[4,3,29,28]],[[0,1],[1,2],[2,3],[3,4],[4,5],[5,6],[6,7],[7,8],[8,9],[9,10],[10,11],[11,12],[12,13],[13,14],[14,15],[15,16],[16,17],[17,18],[18,19],[19,20],[20,21],[21,22],[22,23],[23,24],[24,0]]],
 "E2B5":[[[164.27,3.93,134.27],[163.48,3.94,132.6],[163.47,3.93,132.57],[168.01,3.93,130.43],[168.99,4.77,132.5],[185.13,4.76,124.9],[184.15,3.92,122.82],[184.54,3.92,122.63],[186.72,5.79,127.23],[188.87,3.92,131.76],[188.45,3.92,131.96],[187.45,4.8,129.82],[177.33,4.8,134.59],[171.28,4.8,137.45],[172.29,3.91,139.59],[167.81,3.92,141.69],[167.78,3.9,141.71],[164.9,3.93,135.6],[170.11,5.79,135.05]],[[17,16,15,18,1,0],[3,2,1,18,8,7,6,5,4],[15,14,13,12,11,10,9,8,18]],[[0,1],[1,2],[2,3],[3,4],[4,5],[5,6],[6,7],[7,8],[8,9],[9,10],[10,11],[11,12],[12,13],[13,14],[14,15],[15,16],[16,17],[17,0]]]
}
