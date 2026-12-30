extends RefCounted

# Kręta 10, DCF3. Two surveyed street edges, no change to the roof mesh.
const WEST=Vector3(360.57,0.,-110.88)
const CORNER=Vector3(373.67,0.,-114.7)
const NORTH=Vector3(369.05,0.,-130.38)
const EAST_BAYS=[2.19,6.21,8.398,11.891,14.206]
const SOUTH_BAYS=[2.464,6.774,10.608]
const DOORS=[[0,0,2.464,2],[1,0,2.19,2],[1,1,6.21,1],[1,3,11.891,2]]
const RUN=.306
const RISE=.149
var d
var axis
var face
var base
var yaw
var width
var side
var clay
var ochre
var stone
var charcoal
var paint
var wood
var bronze
var maroon
var bars
var panes=[]
var steps=[]
var vents=[]
var mesh=preload("res://v660/models.gd").new()

func orient(k):
 side=k
 base=WEST if k==0 else CORNER
 var target=CORNER if k==0 else NORTH
 width=base.distance_to(target)
 axis=base.direction_to(target)
 face=axis.cross(Vector3.UP)
 yaw=atan2(-axis.z,axis.x)

func at(x,y,z):
 return base+Vector3.UP*y+axis*x+face*z

func box(x,y,z,w,h,t,mat,rx=0.,rz=0.):
 d.box(at(x,y,z),Vector3(w,h,t),mat,yaw,Color.WHITE,rx,rz)

func floor_y(x,z):
 return preload("res://v660/promenade.gd").floor_sample(d,at(x,0.,z))

func bay(i,floor_,x,y,w,h,door=false):
 var p=at(x,y,0.)
 panes.append([side,floor_,i,door,x,y])
 if d.measuring:d.survey_bays.append(["DCF3",side,floor_,i,door,p.x,p.z,y,w,h])
 if door:
  d.entrance_points["DCF3"].append([p,face,axis,h])
  if d.measuring:d.survey_doors.append(["DCF3",p,face,axis,h,w,side,i])

func grille(x,y,w,h):
 for j in 8:
  var cx=x+(j-3.5)*w/8.
  box(cx,y,.313,.021,h,.031,bars)
 for j in 6:
  box(x,y+(j-2.5)*h*.18,.338,w,.028,.026,bars)
 for k in [-1,1]:
  for j in [-1,1]:box(x+w*.45*k,y+h*.45*j,.237,.044,.051,.23,bars)
 for j in 5:
  for k in 6:
   var p=at(x+(j-2)*w*.193,y+(k-2.5)*h*.152,.359)
   for sx in [-1,1]:
    for sy in [-1,1]:
     mesh.tube(p+axis*.096*sx,p+Vector3.UP*.13*sy,.009,Color("3c3530"),1,4,false)

func window(i,x,upper):
 var h=2.286 if upper else 1.928
 var w=1.332 if upper else 1.079
 var y=10.386 if upper else 6.036
 var rim=paint if upper else wood
 bay(i,int(upper),x,y,w,h)
 box(x,y,.151,w+.157,h+.123,.091,stone if upper else ochre)
 box(x,y,.181,w+.083,h+.067,.06,charcoal)
 box(x,y,.222,w-.083,h-.072,.033,d.panes[(i+side)%d.panes.size()])
 for sx in [-1,1]:
  box(x+sx*(w*.5-.036),y,.245,.092,h,.064,rim)
  box(x,y+sx*(h*.5-.038),.251,w,.084,.053,rim)
 box(x,y+.284-h*.25,.258,.082,h*.5+.568,.065,rim)
 box(x,y+.568,.263,w,.094,.069,rim)
 box(x,y-h*.5-.059,.254,w+.186,.101,.273,stone)
 if upper:
  box(x,y+.867,.25,w,.053,.041,paint)
  if side==1 and i>0:
   for ledge in [[1.229,.136,.21],[1.326,.054,.308],[1.385,.066,.381]]:
    box(x,y+ledge[0],.133+ledge[2]*.5,w+.386,ledge[1],ledge[2],stone)
  else:
   box(x,y+1.329,.198,w+.164,.347,.071,paint)
   box(x,y+1.329,.257,w-.032,.188,.057,clay)
 elif side==1:grille(x,y,w+.076,h)

func doorstep(x,i,count):
 var start=floor_y(x,.178+count*RUN+.069)
 var bottom=start+count*RISE
 var tall=7.319-bottom
 var w=1.263 if i==0 else 1.405
 bay(i,0,x,bottom+tall*.5,w,tall,true)
 var red=side==1 and i==0
 box(x,bottom+tall*.5,.152,w+.118,tall+.079,.057,wood)
 box(x,bottom+tall*.5,.194,w-.025,tall,.044,maroon if red else charcoal)
 for dx in [-1,1]:
  box(x+dx*(w*.5-.033),bottom+tall*.5,.227,.072,tall,.058,bars)
 for level in [.418,1.482,tall-.376]:
  box(x,bottom+level,.236,w-.138,.052,.037,wood if red else bars)
 box(x+.359,bottom+1.113,.268,.078,.297,.044,bronze)
 if red:
  for sx in [-1,1]:
   box(x+sx*w*.478,bottom+tall*.5,.286,.043,tall,.061,bars)
   for j in 3:box(x+sx*w*.503,bottom+.153+j*1.356,.227,.098,.16,.241,bars)
  var dx=w*.956/4.
  var dy=tall/10.
  for row in 10:
   for col in 4:
    var from_col=col if (row+col)%2==0 else col+1
    var end=col+1 if from_col==col else col
    var a=at(x+dx*(from_col-2),bottom+dy*row,.327)
    var b=at(x+dx*(end-2),bottom+dy*(row+1),.327)
    mesh.tube(a,b,.016,Color("3b3330"),1,6,false)
  for y in [bottom+.022,bottom+tall-.029]:box(x,y,.294,w,.046,.078,bars)
  box(x-.104,bottom+1.864,.353,.211,.131,.043,paint)
  box(x-.104,bottom+1.869,.382,.138,.016,.018,wood)
 if side==0:
  box(x,7.598,.626,1.865,.086,1.152,bars,.188)
  for sign_ in [-1,1]:
   box(x+sign_*.743,7.249,.577,.041,.046,1.096,bars,-.423)
 var body=StaticBody3D.new()
 body.name="K10_"+str(side)+"_"+str(i)
 d.add_child(body)
 for j in count:
  var y=start+(j+1)*RISE
  var reach=.164+(count-j-.5)*RUN
  var depth=.361+j*RISE
  var span=w+.25-j*.062
  box(x,y-depth*.5,reach,span,depth,RUN,stone)
  box(x,y-.028,reach,span+.021,.056,RUN+.024,paint)
  var cs=CollisionShape3D.new()
  cs.shape=BoxShape3D.new()
  cs.shape.size=Vector3(span,depth,RUN)
  cs.position=at(x,y-depth*.5,reach)
  cs.rotation.y=yaw
  body.add_child(cs)
 steps.append([side,i,x,start,bottom,count])

func finish():
 var height=14.487 if side==0 else 14.417
 box(width*.5,(height+2.86)*.5,.092,width,height-2.86,.047,clay)
 box(width*.5,5.386,.114,width,5.063,.043,ochre)
 for p in [[12.236,.107,.177],[12.31,.048,.207],[height-.431,.086,.238],[height-.253,.139,.341],[height-.121,.106,.404]]:
  box(width*.5,p[0],.118+p[2]*.5,width+.194,p[1],p[2],stone)
 box(width*.5,height-.041,.375,width+.321,.108,.166,bars)
 var n=ceili(width/.253)
 var worn=RandomNumberGenerator.new()
 worn.seed=10+side
 for j in n:
  var x=(j+.5)*width/n
  var y=floor_y(x,.24)
  var h=worn.randf_range(.057,.213)
  box(x,y-.054,.152,width/n,.323,.064,wood)
  if j%5==1:box(x,y+.076,.151,width/n,h,.047,stone)
  if worn.randf()<.431:
   var y2=worn.randf_range(8.158,9.37)
   var shade=Color("c47951").lerp(Color("b69374"),worn.randf_range(.133,.38))
   var a=at(x,y2,.119+.0002*j)
   var extent=minf(x,width-x)-.008
   var prev=a+axis*minf(extent,.371)
   var first=prev
   for k in range(1,13):
    var phi=TAU*k/12.
    var p=a+axis*cos(phi)*minf(extent,worn.randf_range(.152,.414))+Vector3.UP*sin(phi)*worn.randf_range(.112,.484)
    if k==12:p=first
    mesh.layer(1).quad(a,prev,p,a,face,shade)
    prev=p
  if worn.randf()<.251:
   var a=at(x,y+.126,.146+.00023*j)
   var extent=minf(.314,minf(x,width-x)*.91)
   var tint=Color("c69f6a").lerp(Color("877059"),worn.randf_range(.009,.557))
   var prev=a+axis*extent
   var first=prev
   for k in range(1,13):
    var theta=TAU*k/12.
    var p=a+axis*cos(theta)*extent*worn.randf_range(.28,1.)+Vector3.UP*sin(theta)*worn.randf_range(.033,.183)
    if k==12:p=first
    mesh.layer(1).quad(a,prev,p,a,face,tint)
    prev=p
 for door in DOORS:
  if door[0]==side:doorstep(door[2],door[1],door[3])
 if side==1:
  for i in EAST_BAYS.size():
   var x=EAST_BAYS[i]
   window(i,x,true)
   if i in [2,4]:window(i,x,false)
   if i==0:
    box(x,13.139,.148,1.161,.713,.081,stone)
    box(x,13.139,.206,.862,.46,.046,charcoal)
    box(x,13.139,.237,.619,.362,.024,d.panes[0])
    box(x,13.139,.263,.056,.489,.048,paint)
    vents.append([x,13.139])
   else:
    for s in [-1,1]:
     box(x+s*.327,13.069,.152,.457,.514,.074,stone)
     box(x+s*.327,13.066,.196,.347,.411,.037,charcoal)
     vents.append([x+s*.327,13.066])
  box(4.312,6.17,.155,.091,4.914,.077,wood)
  box(7.945,7.838,.179,7.285,.026,.057,bars,0.,.019)
  box(7.811,7.661,.21,.307,.251,.129,stone)
  box(8.277,4.483,.2,.39,.373,.103,bars)
 else:
  for i in SOUTH_BAYS.size():
   window(i,SOUTH_BAYS[i],true)
   if i>0:window(i,SOUTH_BAYS[i],false)
  for x in [3.118,10.579]:
   mesh.tube(at(x,12.866,.137),at(x,12.866,.186),.197,Color("3b2e29"),1,22)
   mesh.ring(at(x,12.866,.197),face,.221,.039,Color("96674e"),1,26)
   vents.append([x,12.866])
  box(6.794,13.273,.156,1.126,1.693,.082,stone)
  box(6.794,13.273,.209,.897,1.414,.054,clay)
  box(11.329,7.294,.158,.646,.173,.041,wood)

func build(scene):
 d=scene
 clay=d.material("c47951",.968)
 ochre=d.material("e4c87f",.941)
 stone=d.material("a58b73",.968)
 charcoal=d.material("231f1e",.793)
 paint=d.material("e1dcd0",.807)
 wood=d.material("5f392c",.737)
 bronze=d.material("a18451",.548,.418)
 maroon=d.material("682e2a",.712)
 bars=d.material("393432",.593,.32)
 if not d.entrance_points.has("DCF3"):d.entrance_points["DCF3"]=[]
 for k in [0,1]:
  orient(k)
  finish()
 var corner_drain=at(.329,0.,.281)
 var offset=CORNER-(face-axis)*.13
 for part in [[3.31,7.909,"dbbe7b"],[7.909,14.279,"bc714e"],[12.199,12.337,"ac9782"],[14.018,14.313,"af9780"]]:
  var r=.331 if part[0] in [3.31,7.909] else .471
  mesh.tube(offset+Vector3.UP*part[0],offset+Vector3.UP*part[1],r,Color(part[2]),1,24)
 mesh.tube(corner_drain+Vector3.UP*3.71,corner_drain+Vector3.UP*14.405,.093,Color("342f2d"),1,12)
 for y in [4.091,6.489,8.398,10.996,13.761]:
  box(.329,y,.199,.176,.056,.304,bars)
 var node=MeshInstance3D.new()
 node.name="Kreta10_trim"
 node.mesh=mesh.bake()["shell"]
 node.visibility_range_end=108.
 d.add_child(node)
 if "--spot660" in OS.get_cmdline_user_args() or d.measuring:
  print("TW_K10 ",JSON.stringify([panes,steps,vents]))

static func probes(space):
 var samples=[]
 var lanes=[]
 var capsule=CapsuleShape3D.new()
 capsule.height=1.77
 capsule.radius=.348
 var query=PhysicsShapeQueryParameters3D.new()
 query.shape=capsule
 query.collision_mask=1
 for door in DOORS:
  var start=WEST if door[0]==0 else CORNER
  var axis_=start.direction_to(CORNER if door[0]==0 else NORTH)
  var normal=axis_.cross(Vector3.UP)
  var origin=start+axis_*door[2]
  var wall=space.intersect_ray(PhysicsRayQueryParameters3D.create(origin+normal*1.41+Vector3.UP*5.678,origin-normal*.21+Vector3.UP*5.678,1))
  if not wall or wall.collider.name!="Lot_DCF3":return false
  var heights=[]
  for j in door[3]+1:
   var p=origin+normal*(.164+(door[3]-j+.5)*RUN)
   var contact=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*5.566,p+Vector3.UP*2.7,1))
   if not contact:return false
   if j>0:
    if contact.collider.name!="K10_"+str(door[0])+"_"+str(door[1]):return false
    var delta=contact.position.y-heights[-1]
    if delta<.098 or delta>.198:return false
   heights.append(contact.position.y)
  samples.append([door[0],door[1],heights,wall.position.distance_to(origin+Vector3.UP*5.678)])
  for offset in [-.39,0.,.39]:
   var track=[]
   for j in door[3]+1:
    var reach=maxf(.423,.164+(door[3]-j+.5)*RUN)
    var p=origin+axis_*offset+normal*reach
    var contact=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*5.566,p+Vector3.UP*2.7,1))
    if not contact:return false
    if j>0 and contact.collider.name!="K10_"+str(door[0])+"_"+str(door[1]):return false
    # Reserve one rise above the tread for toe clearance while stepping up.
    var clearance=.207 if j<door[3] else .027
    query.transform=Transform3D(Basis.IDENTITY,contact.position+Vector3.UP*(.885+clearance))
    if not space.intersect_shape(query,1).is_empty():
     push_error("No body clearance at "+str(p))
     return false
    if j>0 and (contact.position.y-track[-1]<.098 or contact.position.y-track[-1]>.198):return false
    track.append(contact.position.y)
   lanes.append([door[0],door[1],offset,track])
 print("TW_K10_LANES ",JSON.stringify(lanes))
 print("TW_K10_ACCESS ",JSON.stringify(samples))
 return true
