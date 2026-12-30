extends RefCounted

# Zydowska 17. Distances run west from no. 19 across three survey planes.
const CORNERS=[Vector3(359.81,0.,-145.31),Vector3(354.83,0.,-144.68),Vector3(347.38,0.,-144.22),Vector3(342.99,0.,-143.72)]
const GATE=Vector3(347.35,0.,-124.10)
const END=Vector3(350.77,0.,-124.88)
const UPPER=[1.061,3.376,5.935,8.314,10.711,13.286,15.542]
const LOWER=[1.061,3.376,5.935,8.314,10.931,13.251,15.287]
const EAVES=[15.044,15.024,14.694,14.644]
const CHARCOAL=Color("302923")
const ZINC=Color("574f4d")
var d
var mesh=preload("res://v660/models.gd").new()
var base
var axis
var n
var yaw
var length
var edge
var offset
var cream
var ground
var white
var pale
var shadow
var oak
var iron
var stone
var glass
var bays=[]
var doors=[]
var vents=[]
var rng=RandomNumberGenerator.new()

func frame(i,a,b,start):
 edge=i
 offset=start
 base=a
 axis=a.direction_to(b)
 n=axis.cross(Vector3.UP)
 yaw=atan2(-axis.z,axis.x)
 length=a.distance_to(b)

func at(x,y,z):
 return base+axis*(x-offset)+Vector3.UP*y+n*z

func box(x,y,z,w,h,t,mat):
 d.box(at(x,y,z),Vector3(w,h,t),mat,yaw)

func line(x,y,z,x2,y2,z2,r,col=CHARCOAL):
 mesh.tube(at(x,y,z),at(x2,y2,z2),r,col,1,7)

func level(x):
 return preload("res://v660/promenade.gd").floor_sample(d,at(x,0.,.434))

func bay(k,i,x,y,w,h,door=false):
 var p=at(x,y,0.)
 bays.append([edge,k,i,x,y,w,h,door])
 if d.measuring:d.survey_bays.append(["DCF7",edge,k,i,door,p.x,p.z,y,w,h])
 if door:
  doors.append([edge,i,p.x,p.z,y,h])
  d.entrance_points["DCF7"].append([p,n,axis,h])
  if d.measuring:d.survey_doors.append(["DCF7",p,n,axis,h,w,edge,i])

func label(value,x,y,z,size,ink):
 var node=Label3D.new()
 node.text=value
 node.position=at(x,y,z)
 node.rotation.y=yaw
 node.font_size=96
 node.pixel_size=size/96.
 node.outline_size=0
 node.double_sided=false
 node.modulate=ink
 node.visibility_range_end=38.
 d.add_child(node)

func pipe(x,y):
 var low=level(x)
 line(x,low-.031,.316,x,y-.276,.316,.073,ZINC)
 line(x,y-.276,.316,x,y,.458,.074,ZINC)
 line(x,low-.031,.316,x,low+1.116,.316,.099,CHARCOAL)
 for i in 5:box(x,low+1.127+i*1.963,.253,.227,.059,.203,iron)

func inset(x,y,w,h,mat):
 box(x,y,.173,w+.105,h+.079,.108,shadow)
 for side in [-1,1]:
  box(x+side*(w*.5+.083),y,.223,.139,h+.148,.244,mat)
 box(x,y+h*.5+.066,.226,w+.266,.132,.241,mat)

func window(k,i,x,low,w,h):
 var mid=low+h*.5
 bay(k,i,x,mid,w,h)
 inset(x,mid,w,h,pale if k==1 else cream)
 box(x,mid,.228,w-.095,h-.054,.055,d.panes[(k+i)%3])
 for side in [-1,1]:
  box(x+side*(w*.5-.043),mid,.269,.078,h,.068,white)
  box(x,mid+side*(h*.5-.032),.267,w,.066,.061,white)
 box(x,mid,.267,.059,h,.071,white)
 box(x,low+h*.682,.274,w,.067,.078,white)
 if k==1:box(x,low+h*.337,.272,w,.047,.067,white)
 box(x,low-.044,.277,w+.167,.078,.342,iron)
 if k==1:box(x,low-.138,.225,w+.145,.116,.237,pale)

func grille(x,y,w,h):
 for j in 17:
  var u=x+(j-8)*w/16.
  line(u,y,.334,u,y+h,.334,.015)
 for j in 5:box(x,y+.051+j*(h-.102)*.25,.354,w,.045,.072,iron)
 for s in [-1,1]:
  for j in 5:
   var cy=y+h*(j+.5)/5.
   for r in [-1,1]:
    line(x+s*.041,cy,.368,x+s*w*.25,cy+r*h*.096,.368,.019)
    line(x+s*(w*.5-.034),cy,.368,x+s*w*.25,cy+r*h*.096,.368,.019)
 box(x,y+h*.5,.356,.072,h,.068,iron)

func sill(i,x,top):
 var w=1.197
 var low=5.188
 var h=top-low
 var mid=(low+top)*.5
 bay(0,i,x,mid,w,h)
 inset(x,mid,w,h,ground)
 box(x,mid,.232,w-.103,h-.064,.051,d.panes[0])
 box(x,mid+.437,.276,w,.069,.061,iron)
 box(x,mid,.258,.049,h,.063,iron)
 box(x,low-.033,.285,w+.143,.075,.319,pale)
 if i==0:
  for j in 8:
   var u=x-.534+j*.153
   line(u,low,.332,u,top,.332,.018)
  for dy in [.314,1.18,1.529]:box(x,low+dy,.333,w,.038,.053,iron)
 for j in 8:
  var u=x+(j-3.5)*.136
  line(u,low,.401,u,low+.306,.401,.014)
  line(u-.032,low+.253,.401,u+.032,low+.295,.401,.012)
 line(x-.584,low+.235,.401,x+.584,low+.235,.401,.019)

func tiles(x,y,w,h,cols,rows,seed):
 var layer=mesh.layer(1)
 for j in rows:
  for k in cols:
   var cx=x+((k+.5)/cols-.5)*w
   var cy=y+((j+.5)/rows-.5)*h
   var v=Vector3.UP*(.5*h/rows-.004)
   var u=axis*(.5*w/cols-.005)
   var c=at(cx,cy,seed)
   var tint=Color("754c3b").lerp(Color("ac7c5e"),rng.randf_range(.032,.931))
   layer.quad(c-u-v,c+u-v,c+u+v,c-u+v,n,tint)

func portal(i,x):
 var low=level(x)
 var top=[0.,7.084,0.,0.,7.189,7.127][i]
 var h=top-low
 var mid=(top+low)*.5
 var w=1.349 if i==1 else 1.124
 bay(0,i,x,mid,w,h,true)
 inset(x,mid,w,h,ground)
 box(x,low-.042,.245,w+.112,.113,.351,stone)
 if i==1:
  box(x,mid,.217,w,h,.067,oak)
  grille(x,low+.015,w,h-.015)
  box(x+.924,low+1.374,.211,.144,.364,.179,iron)
  return
 for side in [-1,1]:
  box(x+side*(w*.5+.131),mid,.242,.224,h,.247,stone)
  tiles(x+side*(w*.5+.131),mid,.224,h,2,13,.37)
 box(x,top+.121,.263,w+.493,.236,.214,stone)
 tiles(x,top+.121,w+.493,.236,8,2,.375)
 box(x,mid,.238,w-.028,h,.075,oak)
 box(x,top-.281,.28,w-.128,.433,.051,glass)
 if i==4:
  for j in 3:
   box(x,low+.387+j*.707,.293,w-.196,.598,.068,shadow)
   box(x,low+.387+j*.707,.333,w-.286,.508,.038,oak)
  box(x-1.018,top+.196,.205,.251,.273,.142,iron)
  label("17",x-1.018,top+.196,.29,.145,Color.WHITE)
 else:
  box(x,mid-.094,.286,w-.165,h-.752,.056,glass)
 box(x-.381,low+1.152,.361,.057,.342,.109,iron)

func shop(x):
 var w=1.873
 var h=1.838
 var y=6.156
 bay(0,6,x,y,w,h)
 inset(x,y,w,h,pale)
 # Clothes rail behind the dark glass of the boutique.
 box(x,y,.225,w-.122,h-.121,.053,glass)
 line(x-.81,y+.613,.268,x+.81,y+.613,.268,.017,ZINC)
 for j in 5:
  var cx=x+[-.661,-.314,.041,.448,.673][j]
  var color=Color(["62545c","887865","474854","814b42","55545e"][j])
  var centre=at(cx,y+.436,.267)
  var drop=Vector3.UP*(.794+j%3*.141)
  line(cx,y+.612,.269,cx,y+.474,.269,.012,ZINC)
  var u=axis*(.138 if j<3 else .093)
  var v=Vector3.UP*.067
  mesh.layer(1).quad(centre-u-v,centre+u-v,centre+u*.871-drop,centre-u*.871-drop,n,color)
  mesh.layer(1).quad(centre-u-v,centre+u-v,centre+u*.27,centre-u*.27,n,color.lightened(.084))
  line(cx,y+.406,.272,cx,y+.436-drop.y,.272,.009,color.darkened(.21))
 var reflection=d.material("5f7386",.168,.228)
 reflection.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 reflection.albedo_color=Color(.32,.43,.524,.255)
 box(x,y,.301,w-.117,h-.119,.004,reflection)
 box(x+.319,y,.273,.053,h,.073,iron)
 box(x,y-h*.5-.034,.264,w+.223,.101,.348,stone)
 var sign_mesh=TextMesh.new()
 sign_mesh.font=ThemeDB.fallback_font
 sign_mesh.text="F-ASHION"
 sign_mesh.depth=.065
 sign_mesh.font_size=84
 sign_mesh.pixel_size=.00378
 var sign_node=MeshInstance3D.new()
 sign_node.mesh=sign_mesh
 sign_node.material_override=iron
 sign_node.position=at(x-.664,7.557,.204)
 sign_node.rotation.y=yaw
 sign_node.visibility_range_end=61.
 d.add_child(sign_node)
 box(x+.395,4.918,.265,.368,.287,.145,stone)

func facade(j):
 var center=offset+length*.5
 var top=EAVES[j]
 var last=EAVES[j+1]
 var crown=minf(top,last)
 var skin=mesh.layer(1)
 skin.quad(at(offset,14.206,.137),at(offset+length,14.206,.137),at(offset+length,last,.137),at(offset,top,.137),n,Color("e8dac7"))
 box(center,5.622,.101,length+.029,4.073,.067,ground)
 box(center,(7.593+crown)*.5,.101,length+.028,crown-7.593,.067,cream)
 box(center,4.233,.148,length,1.824,.055,stone)
 tiles(center,4.233,length,1.824,ceili(length/.342),10,.179)
 for band in [[7.651,.131,.075],[10.962,.121,.137],[11.047,.062,.157],[crown-.173,.192,.178],[crown-.059,.081,.235]]:
  box(center,band[0],.123+.5*band[2],length+.049,band[1],band[2],pale)
 line(offset,top,.368,offset+length,last,.368,.104,ZINC)
 for i in 7:
  var x=UPPER[i]
  if x<offset or x>=offset+length:continue
  window(1,i,x,8.498,1.072,1.794)
  window(2,i,x,11.846,1.102,1.982)
  var u=LOWER[i]
  if i in [0,2,3]:sill(i,u,7.037)
  elif i==6:shop(u)
  else:portal(i,u)
 if j==0:pipe(.163,top)
 if j==2:pipe(offset+length-.161,last)

# The narrow service court has no documented street entrance.
func yard():
 for row in [[10,Vector3(350.37,0.,-130.08),Vector3(355.81,0.,-131.81),17.494],[12,Vector3(355.69,0.,-132.95),Vector3(360.55,0.,-134.05),17.871]]:
  frame(row[0],row[1],row[2],0.)
  var hi=row[3]
  box(length*.5,(hi+3.685)*.5,.099,length,hi-3.685,.055,cream)
  for i in 2:
   for k in 4:
    window(k,i,(i+.5)*length*.5,5.498+k*2.965,.969,1.589)
  var high=17.831 if edge==10 else 18.409
  var low=17.469 if edge==10 else 17.973
  var left=low if edge==10 else high
  var right=high if edge==10 else low
  line(0.,left,.338,length,right,.338,.103,ZINC)
  pipe(length-.213,lerpf(right,left,.213/length))

func rear():
 frame(6,GATE,END,0.)
 var x=length*.5
 box(x,9.054,.103,length,11.86,.079,cream)
 box(x,14.938,.246,length+.074,.163,.308,pale)
 box(x,15.019,.344,length+.092,.157,.211,iron)
 window(1,0,x,10.384,1.197,2.284)
 var low=level(x)
 var spring=low+2.118
 var rise=.754
 var r=1.114
 var h=spring+rise-low
 bay(0,0,x,low+h*.5,2.*r,h,true)
 box(x,low+1.059,.205,2.*r,2.118,.113,shadow)
 for s in [-1,1]:
  box(x+s*r,low+1.059,.246,.076,2.118,.081,iron)
  box(x+s*.457,low+1.046,.274,.821,2.078,.041,oak)
 for j in 28:
  var u=PI*j/28.
  var v=PI*(j+1)/28.
  var a=at(x+r*cos(u),spring+rise*sin(u),.267)
  var b=at(x+r*cos(v),spring+rise*sin(v),.267)
  mesh.layer(1).quad(at(x+r*cos(u),spring-.011,.267),at(x+r*cos(v),spring-.011,.267),b,a,n,CHARCOAL)
  mesh.layer(1).quad(a,b,b-n*.153,a-n*.153,Vector3.DOWN,ZINC)
  mesh.tube(a,b,.046,CHARCOAL,1,7)
 for j in 19:
  var delta=(j-9)/9.
  line(x+delta*r,low,.339,x+delta*r,spring+rise*sqrt(maxf(0.,1.-delta*delta)),.339,.016)
 for y in [.254,1.028,1.894,2.21]:
  box(x,low+y,.348,2.135,.045,.072,iron)
 box(x,low+h+.602,.211,.926,.302,.143,stone)
 label("UL. KRĘTA",x,low+h+.602,.291,.181,CHARCOAL)
 box(x,low+h+.336,.217,.279,.201,.153,iron)
 label("8",x,low+h+.336,.304,.151,Color.WHITE)

func eyebrow(x,y):
 vents.append([x,y])
 var layer=mesh.layer(1)
 for j in 24:
  var a=PI*j/24.
  var b=PI*(j+1)/24.
  var l=at(x+.633*cos(a),y+.641*sin(a),-1.337)
  var r=at(x+.633*cos(b),y+.641*sin(b),-1.337)
  layer.quad(at(x+.633*cos(a),y-.244,-1.337),at(x+.633*cos(b),y-.244,-1.337),r,l,n,CHARCOAL)
  layer.quad(l,r,r-n*1.398,l-n*1.398,Vector3.UP,ZINC)
  mesh.tube(l,r,.047,ZINC,1,7)
 for j in 4:
  var dy=.068+j*.113
  box(x,y+dy,-1.299,2.*sqrt(.365-dy*dy),.041,.051,iron)

const P=[
 Vector3(355.9894,20.184,-136.4906),
 Vector3(360.5499,17.9041,-134.0503),
 Vector3(356.7897,17.7841,-133.2008),
 Vector3(361.9698,17.9141,-134.3306),
 Vector3(361.3796,20.1041,-137.3109),
 Vector3(345.1899,20.9441,-133.8104),
 Vector3(350.7695,15.004,-124.8801),
 Vector3(347.3494,14.954,-124.1002),
 Vector3(350.6493,15.534,-125.7502),
 Vector3(348.83,20.8741,-134.4106),
 Vector3(347.3794,14.6941,-144.2206),
 Vector3(342.9899,14.6441,-143.7201),
 Vector3(354.83,15.0241,-144.6806),
 Vector3(359.8096,15.044,-145.31),
 Vector3(348.6498,20.2841,-135.3401),
 Vector3(348.83,19.7941,-134.4106),
 Vector3(351.3198,15.1541,-125.9402),
 Vector3(350.6493,15.1141,-125.7502),
 Vector3(350.37,17.3941,-130.0804),
 Vector3(355.8099,17.7541,-131.8104),
 Vector3(355.6897,18.354,-132.9506),
 Vector3(356.7897,18.3741,-133.2008)]
const PLAN=[[0,1,2],[0,3,1],[0,4,3],[5,6,7],[5,8,6],[5,9,8],[10,5,11],[12,5,10],[13,5,12],[4,0,13],[0,14,13],[14,5,13],[9,5,14],[15,16,17],[15,18,16],[15,19,18],[15,20,19],[15,21,20],[15,0,21],[14,0,15]]

func roof():
 var skin=mesh.layer(1)
 var metal=Color("645f60")
 var up=Vector3.UP*.075
 for tri in PLAN:
  var a=P[tri[0]]+up
  var b=P[tri[1]]+up
  var c=P[tri[2]]+up
  skin.quad(a,b,c,c,Vector3.UP,metal)
 for e in [[5,9],[5,14],[14,0],[0,4],[5,11],[5,7],[13,4]]:
  mesh.tube(P[e[0]]+up,P[e[1]]+up,.089,ZINC,1,7)
 for pair in [[9,15,8,17],[9,15,14,14],[2,21,0,0]]:
  skin.quad(P[pair[0]]+up,P[pair[1]],P[pair[3]],P[pair[2]]+up,Vector3.RIGHT,metal)
 # Skirts under the broken eaves, including the 59 cm step above the court.
 for pair in [[7,6],[6,8],[17,16],[16,18],[18,19],[19,20],[20,21],[2,1],[1,3]]:
  var a=P[pair[0]]+up
  var b=P[pair[1]]+up
  var normal=(b-a).cross(Vector3.UP).normalized()
  skin.quad(a,b,b-Vector3.UP*1.093,a-Vector3.UP*1.093,normal,Color("d9cdb6"))
 # Close the triangular area above the shared side walls.
 for tri in [[11,5,7],[13,4,3]]:
  skin.quad(P[tri[0]],P[tri[1]]+up,P[tri[2]],P[tri[2]]-up,Vector3.LEFT if tri[1]==5 else Vector3.RIGHT,Color("d4caba"))
 for pos in [Vector3(359.477,20.043,-137.555),Vector3(350.166,20.204,-135.964),Vector3(346.161,20.404,-134.124)]:
  d.box(pos,Vector3(1.412,3.713,.746),stone,.101)
  for j in 8:
   d.box(pos+Vector3.UP*(.548+j*.161),Vector3(1.448,.143,.776),oak,.101)
  d.box(pos+Vector3.UP*1.863,Vector3(1.651,.132,.942),iron,.101)

 # Intersect sheet seams with each surveyed triangle. Both ends of
 # a seam then coincide across changes in slope and direction.
 for tri in PLAN:
  var corners=[P[tri[0]]+up,P[tri[1]]+up,P[tri[2]]+up]
  for j in 36:
   var x=343.11+j*.539
   var cuts=[]
   for k in 3:
    var a=corners[k-1]
    var b=corners[k]
    if (a.x<=x)==(b.x<=x):continue
    cuts.append(a.lerp(b,(x-a.x)/(b.x-a.x)))
   if cuts.size()==2 and cuts[0].distance_to(cuts[1])>.015:
    mesh.tube(cuts[0],cuts[1],.018,ZINC,1,6,false)

func build(scene):
 d=scene
 rng.seed=17139
 d.entrance_points["DCF7"]=[]
 cream=d.material("e8dac7",.963)
 ground=d.material("efe4bf",.964)
 pale=d.material("e8e0d1",.957)
 white=d.material("fff9e3",.834)
 shadow=d.material("302923",.955)
 stone=d.material("a58c78",.932)
 oak=d.material("754332",.872)
 iron=d.material("373333",.714,.191)
 glass=d.material("353940",.321,.092)
 var start=0.
 for j in 3:
  frame(j+2,CORNERS[j],CORNERS[j+1],start)
  facade(j)
  if j==0:eyebrow(1.117,15.743)
  if j==1:eyebrow(8.202,15.721)
  start+=length
 rear()
 yard()
 roof()
 var body=MeshInstance3D.new()
 body.name="Zydowska17"
 body.mesh=mesh.bake()["shell"]
 body.visibility_range_end=135.
 d.add_child(body)
 if d.measuring:print("TW_Z17 ",JSON.stringify([bays,doors,vents]))

static func probes(space):
 var tracks=[]
 var capsule=CapsuleShape3D.new()
 capsule.radius=.348
 capsule.height=1.77
 var q=PhysicsShapeQueryParameters3D.new()
 q.shape=capsule
 q.collision_mask=1
 # Require the return wall at the original C139 contact. Test the actual
 # pavement at both offsets through its bend, keeping the same capsule.
 var contact=Vector3(350.601,0.,-124.0435)
 var floor_hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(contact+Vector3.UP*6.341,contact+Vector3.UP*2.581,1))
 if not floor_hit:return false
 q.transform=Transform3D(Basis.IDENTITY,floor_hit.position+Vector3.UP*.923)
 var witness=false
 for obstacle in space.intersect_shape(q,8):
  if obstacle.collider.name=="Lot_DCF3":witness=true
 if not witness:return false
 print("TW_Z17_CORNER Lot_DCF3")
 var end=Vector3(351.45,0.,-119.63)
 var side_normal=END.direction_to(end).cross(Vector3.UP)
 for side in 4:
  var a=CORNERS[side] if side<3 else GATE
  var b=CORNERS[side+1] if side<3 else END
  var normal=a.direction_to(b).cross(Vector3.UP)
  for delta in [.778,1.293]:
   var track=[]
   var count=ceili(a.distance_to(b)/.145)
   var start=a+normal*delta
   var finish=b+normal*delta
   if side==3:finish=END+(normal+side_normal)*delta/(1.+normal.dot(side_normal))
   var turn=31 if side==3 else 0
   for j in count+turn:
    var pos=start.lerp(finish,(j+.5)/count)
    if j>=count:pos=finish.lerp(end+side_normal*delta,float(j-count)/turn)
    var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(pos+Vector3.UP*6.341,pos+Vector3.UP*2.581,1))
    if not hit:return false
    q.transform=Transform3D(Basis.IDENTITY,hit.position+Vector3.UP*.923)
    var blockers=space.intersect_shape(q,1)
    if not blockers.is_empty():
     print("Z17 obstruction ",side," ",pos," ",blockers[0].collider.name)
     return false
    track.append(hit.position.y)
   tracks.append(track)
 print("TW_Z17_FOOT ",JSON.stringify(tracks))
 return true
