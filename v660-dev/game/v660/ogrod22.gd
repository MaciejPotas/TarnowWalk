extends RefCounted

# Żydowska 22. The high end wall is visible from the enclosed garden.
# Keep the original survey roof, the wall adjoining DD16 and its ridge.
const A=Vector3(375.6,0.,-132.21)
const CORNER=Vector3(378.654,0.,-121.428)
const BEND=Vector3(384.702,0.,-122.965)
const TREE=Vector3(382.628,0.,-124.201)
const GATE=3.993
var d
var axis
var face
var base
var yaw
var lime
var sand
var brick
var iron
var chalk
var ash
var cream
var beam
var wood
var frame=preload("res://v660/models.gd").new()
var rng=RandomNumberGenerator.new()
var tips=[]
var grate_count=0
var clear_width=0.
var ridge_y=0.
var front_bays=[]
var groups=[]

func orient(a,b):
 base=a
 axis=a.direction_to(b)
 face=axis.cross(Vector3.UP)
 yaw=atan2(-axis.z,axis.x)

func at(x,y,z):
 return base+axis*x+Vector3.UP*y+face*z

func box(x,y,z,w,h,t,mat,rx=0.,rz=0.):
 d.box(at(x,y,z),Vector3(w,h,t),mat,yaw,Color.WHITE,rx,rz)

func floor_y(x,z):
 return preload("res://v660/promenade.gd").floor_sample(d,at(x,0.,z))

func pane(x,y,w,h,coat):
 box(x,y,.132,w+.14,h+.179,.08,coat)
 box(x,y,.181,w+.02,h+.043,.067,iron)
 box(x,y,.224,w-.12,h-.128,.033,d.panes[0])
 for dx in [-1,0,1]:
  box(x+dx*(w*.5-.045),y,.245,.067,h,.057,coat)
 for dy in [-.477,.182,.477]:
  box(x,y+h*dy,.255,w,.069,.055,coat)
 box(x,y-h*.5-.084,.191,w+.238,.095,.246,beam)

func end_wall():
 var b=Vector3(384.05,0.,-134.88)
 orient(A,b)
 var l=A.distance_to(b)
 # The two surveyed rakes above the horizontal structural panel.
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var points=[at(0.,1.55,.091),at(l,1.55,.091),at(l,21.41393,.091),at(2.549,16.414,.091),at(0.,15.074,.091)]
 for i in [0,2,1,0,3,2,0,4,3]:
  st.set_normal(face)
  st.add_vertex(points[i])
 var node=MeshInstance3D.new()
 node.name="Z22_Gable"
 node.mesh=st.commit()
 ridge_y=node.mesh.get_aabb().end.y
 node.material_override=lime
 d.add_child(node)
 box(l*.5,5.651,.11,l,7.93,.042,sand)
 box(l*.5,9.631,.122,l,.068,.071,ash)
 for n in 29:
  var x=rng.randf_range(.15,l-.17)
  var y=rng.randf_range(4.,9.318)
  if (absf(x-2.184)<.76 or absf(x-4.613)<.76) and y>6.48:continue
  box(x,y,.134,.21+rng.randf()*.279,.097,.022,ash)
 for cx in [2.184,4.613]:
  box(cx,7.618,.149,1.08,1.644,.049,beam)
  box(cx,7.61,.189,.933,1.494,.052,ash)
  for i in 12:
   var t=(i-5.5)*.084
   box(cx+t,8.398-.524*t*t,.196,.091,.092,.073,brick,0.,-atan(t))
 pane(6.357,15.151,.942,1.447,wood)
 pane(7.451,11.284,.909,1.315,chalk)
 for side in [-1,1]:
  box(7.451+side*.438,11.24,.287,.045,.58,.087,iron)
 box(7.451,10.96,.28,.958,.053,.08,iron)
 orient(Vector3(383.73,0.,-136.0),Vector3(387.01,0.,-137.14))
 for h in [13.416,9.994]:
  box(1.039,h,.052,1.128,1.52,.118,sand)
 for h in [4.23,7.035,9.83,12.641,15.422,17.989]:
  box(.176,h,.123,.149,.061,.282,iron)
 pane(1.039,13.416,.961,1.326,wood)
 pane(1.039,9.994,.961,1.286,wood)
 box(.176,10.457,.179,.104,16.134,.109,beam)

func grate(x,y,w,h,bulge):
 for side in [-1,1]:
  for dy in [-.368,.368]:
   box(x+side*w*.464,y+h*dy,.251,.049,.058,.202,iron)
 for j in 9:
  var dx=(j-4)*w*.116
  box(x+dx,y+.096,.337,.025,h-.192,.028,iron)
  box(x+dx,y-h*.5+.094,.337+bulge*.5,.025,.253,.026,iron,-atan2(bulge,.192))
 for k in 8:
  box(x,y-h*.47+h*k*.134,.345,w,.025,.033,iron)
 for j in 4:
  for k in 6:
   var p=at(x+(j-1.5)*w*.219,y+h*(k-2.5)*.154,.368)
   for sign_ in [-1,1]:
    frame.tube(p-axis*.114,p+Vector3.UP*.14*sign_,.012,Color("483a32"),1,5)
    frame.tube(p+axis*.114,p+Vector3.UP*.14*sign_,.012,Color("483a32"),1,5)

func frontage():
 var north=Vector3(371.52,0.,-146.61)
 orient(north,A)
 var l=north.distance_to(A)
 var bays=[1.149,2.994,5.541,7.442,9.382,11.921,13.719]
 box(l*.5,8.303,.092,l,13.454,.034,cream)
 box(l*.5,4.676,.127,l,4.81,.056,sand)
 for j in 14:box(l*.5,3.546+j*.262,.163,l,.018,.02,ash)
 for data in [[6.928,.139,.256],[7.09,.088,.334],[7.35,.212,.235],[10.911,.176,.162],[14.437,.087,.227],[14.59,.188,.334],[14.762,.084,.406],[14.905,.203,.48]]:
  box(l*.5,data[0],.109+data[2]*.5,l+.077,data[1],data[2],chalk if data[0]>14. else beam)
 for x in [.213,l-.208]:
  box(x,9.092,.261,.113,11.803,.122,beam)
  for j in 6:box(x,4.02+j*1.877,.269,.171,.089,.16,iron)
 for group in [[0,1],[2,4],[5,6]]:
  var center=(bays[group[0]]+bays[group[1]])*.5
  var span=bays[group[1]]-bays[group[0]]+1.655
  groups.append([center,span])
  for band in [[7.973,.141,.434],[10.592,.143,.439],[10.695,.088,.486],[11.552,.127,.403]]:
   box(center,band[0],.106+band[2]*.5,span,band[1],band[2],beam)
   box(center,band[0]+band[1]*.512,.123+band[2]*.5,span+.039,.035,band[2],sand)
  box(center,10.421,.187,span-.058,.179,.137,sand)
 for i in bays.size():
  var x=bays[i]
  for y in [9.141,12.767]:
   pane(x,y,1.151,2.203,chalk)
   if d.measuring:d.survey_bays.append(["E092",4,1 if y<11. else 2,i,false,at(x,0.,0.).x,at(x,0.,0.).z,y,1.151,2.203])
   for side in [-1,1]:
    box(x+side*.669,y,.211,.116,2.398,.159,beam)
   box(x,y+1.241,.204,1.549,.177,.22,beam)
   if y>11.:
    box(x,y+1.417,.237,.248,.291,.203,beam)
    box(x,y-1.284,.258,1.474,.062,.293,iron)
   else:
    box(x,y-1.581,.168,1.403,.576,.103,beam)
    box(x,y-1.592,.239,1.239,.436,.089,sand)
    box(x,y-1.602,.303,1.117,.321,.083,cream)
  var foot=floor_y(x,.52)
  if i==1:
   var pos=at(x,foot+1.251,0.)
   box(x,foot+1.246,.188,1.321,2.56,.082,iron)
   box(x,foot+1.186,.248,1.123,2.348,.065,wood)
   for leaf in [-1,1]:
    box(x+leaf*.253,foot+1.149,.292,.423,1.999,.049,iron)
   box(x+.149,foot+1.083,.35,.063,.295,.073,chalk)
   d.entrance_points["E092"].append([pos,face,axis,2.502])
   if d.measuring:d.survey_doors.append(["E092",pos,face,axis,2.502,1.321,4,i])
   var label=Label3D.new()
   label.text="22"
   label.font_size=44
   label.pixel_size=.301/44.
   label.modulate=Color("2e2018")
   label.outline_size=0
   label.position=at(x-.975,foot+2.124,.225)
   label.rotation.y=yaw
   label.visibility_range_end=32.
   d.add_child(label)
  elif i==4:
   # The photograph shows a tall, dark opening. Its use is uncertain.
   var h=6.639-foot
   box(x,foot+h*.5,.189,1.254,h,.066,wood)
   box(x,foot+h*.5,.235,1.103,h-.054,.055,iron)
   box(x,6.682,.173,1.398,.128,.241,sand)
   for side in [-1,1]:
    box(x+side*.625,foot+h*.5,.244,.114,h,.195,cream)
   for dy in [6.127,6.492]:box(x,dy,.279,1.085,.06,.037,wood)
   box(x,foot+.044,.287,1.132,.093,.261,ash)
  else:
   var h=1.926 if i<5 else 1.736
   var y=5.188
   pane(x,y,1.064,h,wood)
   if i in [0,2,3,6]:grate(x,y,1.102,h,.142)
   if i==3:
    box(x,6.545,.228,2.273,.554,.124,iron)
    box(x,6.545,.312,2.169,.47,.058,ash)
   if i>4:
    for side in [-1,1]:box(x+side*.628,5.193,.232,.207,2.071,.212,sand)
  front_bays.append([x,foot,6.639-foot if i==4 else 0.])
  if d.measuring:
   var cy=foot+1.251 if i==1 else ((foot+6.639)*.5 if i==4 else 5.188)
   var width=1.321 if i==1 else (1.254 if i==4 else 1.064)
   var height=2.502 if i==1 else (6.639-foot if i==4 else (1.926 if i<5 else 1.736))
   d.survey_bays.append(["E092",4,0,i,i==1,at(x,0.,0.).x,at(x,0.,0.).z,cy,width,height])

func solid(x,y,w,h,depth,name_):
 var body=StaticBody3D.new()
 body.name=name_
 var cs=CollisionShape3D.new()
 cs.shape=BoxShape3D.new()
 cs.shape.size=Vector3(w,h,depth)
 cs.position=at(x,y,-depth*.5)
 cs.rotation.y=yaw
 body.add_child(cs)
 d.add_child(body)

func piece(start,end,low,top):
 var width=end-start
 if width<.02:return
 var center=(start+end)*.5
 box(center,(low+top)*.5,-.177,width,top-low,.354,lime)
 solid(center,(low+top)*.5,width,top-low,.354,"GardenPier"+str(roundi(start*100.)))

func scars(length):
 # Thin, irregular islands of old lime plaster. Keep the four openings clear.
 var weather=RandomNumberGenerator.new()
 weather.seed=126022
 for k in 86:
  var cx=weather.randf_range(.27,length-.176)
  var cy=weather.randf_range(3.736,6.536)
  var rx=weather.randf_range(.08,.422)
  if cx>9.9:rx*=1.412
  rx=minf(rx,minf(cx,length-cx)*.85)
  var ry=minf(weather.randf_range(.094,.483),(6.75-cy)*.8)
  var clear=true
  for x in [1.617,GATE,6.435,8.738]:
   if absf(x-cx)<.734+rx and cy-ry<6.129 and (x==GATE or cy+ry>4.382):clear=false
  if not clear:continue
  var tint=Color("948070").lerp(Color("c3afa2"),weather.randf_range(.0,.8))
  var z=.006+.00032*k
  var center=at(cx,cy,z)
  var first=at(cx+rx,cy,z)
  var prev=first
  for j in range(1,21):
   var a=TAU*j/20.
   var f=weather.randf_range(.572,1.)
   var p=at(cx+rx*f*cos(a),cy+ry*f*sin(a),z) if j!=20 else first
   frame.layer(1).quad(center,prev,p,center,face,tint)
   prev=p
 for part in [[0.,GATE-.679],[GATE+.679,length]]:
  var n=ceili((part[1]-part[0])/.437)
  var step=(part[1]-part[0])/n
  for j in n:
   var x=part[0]+step*(j+.5)
   var floor_at=floor_y(x,.084)
   box(x,floor_at+.034,.041,step-.009,.261,.115,beam if j%4 else ash)

func garden_wall():
 orient(A,CORNER)
 var length=A.distance_to(CORNER)
 var start=0.
 var i=0
 for x in [1.617,GATE,6.435,8.738]:
  var w=1.339 if i==1 else 1.218
  var left=x-w*.5
  var right=x+w*.5
  piece(start,left,2.369,6.768)
  piece(left,right,6.116,6.768)
  if i!=1:
   grate_count+=1
   piece(left,right,2.369,4.428)
   box(x,4.419,-.141,w+.026,.092,.424,ash)
   for j in 10:box(left+.071+j*(w-.142)/9.,5.262,-.14,.029,1.719,.041,iron)
   for y in [4.614,5.838]:box(x,y,-.132,w,.038,.045,iron)
   solid(x,5.266,w,1.737,.152,"GardenBars"+str(i))
  else:
   clear_width=right-left
  for j in 15:
   var dx=(j-7)*w/15.
   var height=.054+.349*dx*dx
   box(x+dx,6.12-height*.5,-.169,w/15.+.002,height,.339,lime)
  start=right
  i+=1
 piece(start,length,2.369,6.768)
 for j in range(0,ceili(length/.287)):
  var courses=clampi(roundi(3.+2.7*sin(j*.47)+1.4*cos(j*1.16)+rng.randf_range(-1.,1.)),0,7)
  for k in courses:
   var x=.149+j*.286+.142*(k%2)
   if x>length-.116 or absf(x-GATE)<.811:continue
   if k>0 and rng.randf()<.183:continue
   box(x,3.319+.093*k,.012,.273,.086,.038,brick if j%3 else ash)
 box(length*.5,6.834,-.164,length+.06,.106,.521,brick,.252)
 for k in 63:box(.08+k*length/63.,6.913,-.161,.098,.067,.538,brick if k%4 else beam,.252)
 scars(length)
 var gate=at(GATE,0.,0.)
 orient(CORNER,BEND)
 var width=CORNER.distance_to(BEND)
 box(width*.5,4.636,-.167,width,4.304,.338,sand)
 solid(width*.5,4.636,width,4.304,.336,"GardenSouth")
 box(width*.5,6.843,-.167,width+.088,.132,.52,brick,.238)
 for k in 34:box(.089+k*width/34.,6.918,-.157,.092,.06,.561,brick,.238)
 for k in 33:
  for j in 15:
   var x=width-.149-j*.301-.132*(k%2)
   if x<1.78+.12*sin(k*.82):continue
   var shade=Color.WHITE.darkened(rng.randf_range(.04,.37))
   d.box(at(x,3.396+k*.101,-.356+rng.randf_range(-.012,.003)),Vector3(.289,.092,.071),brick,yaw,shade,.023*sin(j),.014*cos(k+j))
 for x in [.52,1.348]:
  box(x,4.643,-.342,.617,2.234,.053,beam)
  box(x,4.616,-.371,.543,2.122,.027,ash)
  for j in 9:
   var dx=(j-4)*.078
   box(x+dx,5.791-.773*dx*dx,-.389,.082,.115,.156,brick,0.,-atan(1.546*dx))
 return gate

func furniture():
 # The open leaf swings into the garden along the right jamb.
 orient(A,CORNER)
 var hinge=GATE+.653
 var bottom=floor_y(hinge,-.77)+.105
 var top=5.876
 for k in 11:
  box(hinge,(bottom+top)*.5,-.398-.121*k,.034,top-bottom,.032,iron)
 for y in [bottom,top,4.416,5.558]:box(hinge,y,-1.003,.049,.043,1.267,iron)
 for h in [bottom+.251,top-.26]:
  box(hinge+.046,h,-.348,.141,.098,.173,iron)
 var plaque=at(hinge-.04,5.126,-1.112)
 frame.tube(plaque,plaque-axis*.056,.267,Color("c99b69"),1,32)
 for side in [-1,1]:
  var pos=plaque+axis*(.009 if side==1 else -.063)
  frame.ring(pos,axis,.247,.006,Color("654031"),1,30)
  var lab=Label3D.new()
  lab.text="OGRÓD\nJEDNEGO DRZEWA"
  lab.font_size=42
  lab.pixel_size=.00115
  lab.modulate=Color("4b2d1f")
  lab.outline_size=0
  lab.position=pos
  lab.rotation.y=yaw+side*PI*.5
  lab.visibility_range_end=17.
  d.add_child(lab)
 var leaf=StaticBody3D.new()
 leaf.name="OpenLeaf"
 var shape=CollisionShape3D.new()
 shape.shape=BoxShape3D.new()
 shape.shape.size=Vector3(.079,top-bottom,1.267)
 shape.position=at(hinge,(top+bottom)*.5,-1.003)
 shape.rotation.y=yaw
 leaf.add_child(shape)
 d.add_child(leaf)
 # Two signs on different faces in the street photographs.
 var pole=7.284
 box(pole,6.476,.191,.054,1.623,.065,iron)
 box(pole,6.267,.257,.541,.497,.069,chalk)
 box(pole,6.761,.257,.414,.421,.069,chalk)
 for j in 3:box(pole,6.153+.094*j,.295,.375-.05*j,.014,.021,ash)
 frame.tube(at(pole,7.372,.198),at(pole,7.372,.259),.34,Color("9e2620"),1,32)
 frame.tube(at(pole,7.372,.265),at(pole,7.372,.276),.27,Color("f7f5ea"),1,32)
 var post=9.789
 box(post,6.031,.382,.056,.06,.801,iron)
 box(post,5.752,.519,.077,.482,.533,wood)
 box(post,5.754,.519,.089,.235,.482,chalk)
 frame.tube(at(post-.037,6.307,.519),at(post+.037,6.307,.519),.237,Color("713a2a"),1,24)
 frame.tube(at(post-.043,6.307,.519),at(post+.043,6.307,.519),.059,Color("c58e61"),1,14)
 orient(A,Vector3(384.05,0.,-134.88))
 var seat=floor_y(2.313,.61)+.454
 for j in 5:box(2.313,seat,.356+.095*j,3.257,.059,.084,wood)
 for j in 4:box(2.313,seat+.164+.105*j,.317,3.257,.094,.051,wood)
 for x in [.972,2.313,3.637]:
  box(x,seat-.031,.371,.063,1.132,.065,iron)
  box(x,seat-.289,.701,.063,.539,.06,iron)
  box(x,seat-.065,.552,.068,.074,.518,iron)
 var bench=StaticBody3D.new()
 bench.name="GardenBench"
 var cs=CollisionShape3D.new()
 cs.shape=BoxShape3D.new()
 cs.shape.size=Vector3(3.256,.902,.544)
 cs.position=at(2.313,seat,.486)
 cs.rotation.y=yaw
 bench.add_child(cs)
 d.add_child(bench)
 for ends in [[at(.17,6.54,.06),TREE+Vector3.UP*6.79],[CORNER+Vector3.UP*6.21,at(5.945,6.486,.15)]]:
  var prev=ends[0]
  for k in range(1,21):
   var t=k/20.
   var p=ends[0].lerp(ends[1],t)-Vector3.UP*1.63*t*(1.-t)
   frame.tube(prev,p,.011,Color("463c38"),1,5,false)
   if k%2:
    frame.tube(p,p-Vector3.UP*.085,.018,Color("3c3834"),1,5)
    frame.tube(p-Vector3.UP*.084,p-Vector3.UP*.146,.036,Color("ffefb6"),1,7)
   prev=p

func taper(a,b,r,s,tint,n):
 var dir=a.direction_to(b)
 var u=dir.cross(Vector3.UP if absf(dir.y)<.9 else Vector3.RIGHT).normalized()
 var v=dir.cross(u)
 var layer=frame.layer(1)
 var start=u
 for j in n:
  var end=u*cos(TAU*(j+1)/n)+v*sin(TAU*(j+1)/n)
  layer.quad(a+start*r,b+start*s,b+end*s,a+end*r,start,tint,[start,start,end,end])
  start=end

func branch(root,dir,length,size,level):
 var tip=root+dir*length
 taper(root,tip,size,size*(.684 if level>0 else .058),Color("584437").lightened(rng.randf()*.137),7 if level>1 else 5)
 if level==0:
  tips.append(tip)
  return
 var n=3 if level>1 else 2
 var start=rng.randf_range(-PI,PI)
 for j in n:
  var a=start+TAU*j/n+rng.randf_range(-.303,.303)
  var delta=Vector3(cos(a),rng.randf_range(-.39,.589),sin(a))
  var child=(dir+delta*.812+Vector3.UP*.172).normalized()
  branch(root.lerp(tip,rng.randf_range(.734,1.)),child,length*rng.randf_range(.58,.8),size*.618,level-1)

func foliage():
 var canopy=preload("res://v660/models.gd").new()
 var layer=canopy.layer(1)
 for tip in tips:
  for j in 17:
   var a=rng.randf()*TAU
   var delta=Vector3(cos(a),rng.randf_range(-.86,.97),sin(a))
   var p=tip+delta*rng.randf_range(.057,.617)
   var extent=rng.randf_range(.118,.317)
   var u=Vector3(-sin(a),0.,cos(a))*extent
   var v=Vector3(cos(a),-.46+rng.randf()*.831,sin(a))*extent*1.14
   var c=Color("314221").lerp(Color("87974c"),rng.randf())
   layer.quad(p-u,p-v,p+u,p+v,u.cross(v).normalized(),c)
 var node=MeshInstance3D.new()
 node.name="GardenFoliage"
 node.mesh=canopy.bake()["shell"]
 var mat=node.mesh.surface_get_material(0).duplicate()
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 node.material_override=mat
 node.visible=not d.winter
 node.visibility_range_end=108.
 d.add_child(node)
 d.canopies.append(node)

func maple():
 var origin=TREE+Vector3.UP*preload("res://v660/promenade.gd").floor_sample(d,TREE)
 var fork=origin+Vector3(-.263,2.957,-.169)
 var trunk=Color("4a3b32")
 taper(origin-Vector3.UP*.163,origin+Vector3.UP*.532,.524,.338,trunk,13)
 taper(origin+Vector3.UP*.512,fork,.351,.271,trunk,13)
 for k in 7:
  var a=k*TAU/7.+rng.randf_range(-.28,.28)
  var root=origin+Vector3(cos(a),-.182,sin(a))*rng.randf_range(.71,1.17)
  taper(origin+Vector3.UP*rng.randf_range(.246,.533),root,.209,.029,trunk,8)
 for k in 5:
  var a=k*TAU/5.
  branch(fork-Vector3.UP*(.228*k),Vector3(cos(a)*.441,1.,sin(a)*.441).normalized(),2.581,.163,4)
 var body=StaticBody3D.new()
 body.name="GardenMaple"
 var cs=CollisionShape3D.new()
 cs.shape=CylinderShape3D.new()
 cs.shape.height=3.206
 cs.shape.radius=.357
 cs.position=origin+Vector3(-.076,1.487,-.087)
 body.add_child(cs)
 d.add_child(body)

func build(scene,street_only=false):
 d=scene
 rng.seed=220125
 lime=d.material("d0c0a9",.968)
 sand=d.material("bfa686",.934)
 brick=d.material("974d38",.902)
 iron=d.material("40332f",.671,.24)
 chalk=d.material("fbf6ed",.87)
 ash=d.material("978576",.964)
 cream=d.material("e8c996",.884)
 beam=d.material("816045",.805)
 wood=d.material("654031",.733)
 if not d.entrance_points.has("E092"):d.entrance_points["E092"]=[]
 if not street_only:end_wall()
 frontage()
 if street_only:
  var fascia=MeshInstance3D.new()
  fascia.mesh=frame.bake()["shell"]
  d.add_child(fascia)
  print("TW_22_JOIN ",JSON.stringify([front_bays,groups]))
  return
 var gate=garden_wall()
 furniture()
 maple()
 foliage()
 var node=MeshInstance3D.new()
 node.name="Garden_Boughs"
 node.mesh=frame.bake()["shell"]
 node.visibility_range_end=119.
 d.add_child(node)
 if "--spot660" in OS.get_cmdline_user_args() or d.measuring:
  print("TW_22_FACADE ",JSON.stringify([front_bays,groups]))
  print("TW_22_GARDEN ",JSON.stringify([gate.x,gate.z,grate_count,snappedf(clear_width,.001),snappedf(ridge_y,.001),node.mesh.get_faces().size(),tips.size()]))

static func probes(space):
 var along=A.direction_to(CORNER)
 var out=along.cross(Vector3.UP)
 var gate=A+along*GATE
 var checks=[]
 for u in [1.617,GATE-.492,GATE,GATE+.492,6.435,8.738]:
  var p=A+along*u+Vector3.UP*5.061
  var ray=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+out,p-out,1))
  if (absf(u-GATE)>.59)!=(not ray.is_empty()):return false
  if ray and not str(ray.collider.name).begins_with("GardenBars"):return false
  checks.append([u,not ray.is_empty()])
 for target in [[gate+along*.653-out,along,"OpenLeaf"],[A+A.direction_to(Vector3(384.05,0.,-134.88))*2.313+along*.398,-along,"GardenBench"]]:
  var t=target[0]+Vector3.UP*3.99
  var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(t-target[1]*.846,t,1))
  if not hit or hit.collider.name!=target[2]:
   push_error("Missing "+target[2])
   return false
 var capsule=CapsuleShape3D.new()
 capsule.radius=.348
 capsule.height=1.77
 var q=PhysicsShapeQueryParameters3D.new()
 q.shape=capsule
 q.collision_mask=1
 var heights=[]
 var north=Vector3(371.52,0.,-146.61)
 var door=north+north.direction_to(A)*2.994
 var path=[door+out*.62,door+out*2.7,gate+out*2.7,gate-out*2.6,Vector3(380.795,0.,-125.078)]
 for j in range(1,path.size()):
  var n=ceili(path[j].distance_to(path[j-1])/.216)
  for k in range(0 if j==1 else 1,n+1):
   var p=path[j-1].lerp(path[j],float(k)/n)
   var ray=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*5.,p+Vector3.UP,1))
   if not ray:return false
   q.transform=Transform3D(Basis.IDENTITY,ray.position+Vector3.UP*.983)
   if not space.intersect_shape(q,1).is_empty():
    push_error("Garden access blocked at "+str(p))
    return false
   heights.append(ray.position.y)
 var tree_hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(TREE+Vector3.UP*4.77+Vector3.RIGHT,TREE+Vector3.UP*4.77,1))
 if not tree_hit or tree_hit.collider.name!="GardenMaple":return false
 print("TW_22_ACCESS ",JSON.stringify([checks,heights,str(tree_hit.collider.name),["OpenLeaf","GardenBench"]]))
 return true
