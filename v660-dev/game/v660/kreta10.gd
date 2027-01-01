extends RefCounted

# Kręta 10, DCF3. Street and alley elevations retain the surveyed roof.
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

const BEND=Vector3(351.45,0.,-119.63)
const ALLEY=Vector3(350.77,0.,-124.88)
const ENTRY=2.15

func west_lamp():
 var iron=Color("302c2a")
 var x=width-.354
 box(x,7.526,.198,.096,.771,.117,bars)
 for h in [7.591,7.831]:
  mesh.tube(at(x,h,.236),at(x,7.919,.814),.033,iron,1,8)
 for j in 3:
  var r=.126-.024*j
  mesh.ring(at(x,7.88-r,.39+j*.167),axis,r,.018,iron,1,14)
 var o=at(x,7.92,.814)
 var light=OmniLight3D.new()
 light.light_color=Color("ffbf7e")
 light.omni_range=7.6
 light.light_energy=1.48
 light.omni_attenuation=1.44
 light.distance_fade_enabled=true
 light.distance_fade_begin=28.
 light.distance_fade_length=22.
 light.position=o-Vector3.UP*.172+face*.246
 d.add_child(light)
 for j in 4:
  var a=axis.rotated(Vector3.UP,j*PI*.5)
  var b=Vector3.UP.cross(a)
  var start=o+(a+b)*.128
  var end=o+(a+b)*.208+Vector3.UP*.681
  mesh.tube(start,end,.024,iron)
  mesh.tube(end,o+Vector3.UP*.83,.028,iron)
  mesh.layer(1).quad(end,end-b*.416,o+Vector3.UP*.83,o+Vector3.UP*.83,a+Vector3.UP,iron)
 for j in 17:
  var span=.256+.01*j
  box(x,7.94+.04*j,.814,span,.04,span,d.lit)
 box(x,7.922,.814,.318,.074,.318,bars)
 box(x,7.885,.814,.238,.018,.238,d.lit)
 box(x,8.611,.814,.486,.06,.486,bars)
 mesh.tube(o+Vector3.UP*.68,o+Vector3.UP*.94,.048,iron)
 for q in [-1,1]:box(x-.056,11.798,.177,.034,1.127,.059,bars,0.,q*.387)

func plaster_repair(line):
 # Thin mortar repairs run across the sill line in the courtyard photos.
 var layer=mesh.layer(1)
 for i in range(1,line.size()):
  var a=line[i-1]
  var b=line[i]
  var tangent=Vector2(b.x-a.x,b.y-a.y).normalized()
  var n=(axis*tangent.y-Vector3.UP*tangent.x)
  var p=at(a.x,a.y,.133)
  var q=at(b.x,b.y,.133)
  layer.quad(p-n*a.z,p+n*a.z,q+n*b.z,q-n*b.z,face,Color("b1a691"))

func west_wall(edge,records):
 side=edge
 base=ALLEY if edge==7 else BEND
 var target=BEND if edge==7 else WEST
 axis=base.direction_to(target)
 width=base.distance_to(target)
 face=axis.cross(Vector3.UP)
 yaw=atan2(-axis.z,axis.x)
 var short=edge==7
 var lime=d.material("e8cf99" if short else "ead9ac",.966)
 var shade=d.material("cab78f",.965)
 var zinc=d.material("777776",.531,.33)
 var oak=d.material("48302a",.857)
 var trim=d.material("eeeae2",.813)
 # The two streetside tracks pass close to the plinth. Keep the
 # finished plaster at 13 cm and the low sills within 18 cm.
 box(width*.5,8.67,.061,width,10.96,.041,shade)
 var slots=[[[.691,ENTRY,4.118],[.721,2.456,4.174],[.456,1.112,2.129,2.785]],
            [[1.89,4.013,6.598,10.115],[1.89,4.013,6.598,10.115],[1.822,4.081,6.594,9.808,10.443]]][edge-7]
 for k in 3:
  var bottom=[3.19,8.62,12.181][k]
  var top=[8.62,12.181,14.15][k]
  var prev=.014 if short else -.058
  for i in slots[k].size():
   var x=slots[k][i]
   var entry=short and not k and i==1
   var small=not short and i>1
   var vent=k==2
   var blind=(not k and not entry) or (small and (not vent or i==2))
   var w=(.849 if small and i==2 else .323) if vent else (1.287 if entry else (.761 if small else .965))
   var h=.454 if vent else (.911 if small else 1.912)
   var y=13.043 if vent else (10.13 if k else (6.773 if small else 6.561))
   if entry:
    var floor_=floor_y(x,.326)
    h=7.563-floor_
    y=floor_+h*.5
   var left=x-w*.5
   box((prev+left)*.5,(top+bottom)*.5,.098,left-prev,top-bottom,.064,lime)
   prev=x+w*.5
   for segment in [[bottom,y-h*.5],[y+h*.5,top]]:
    box(x,(segment[0]+segment[1])*.5,.098,w,segment[1]-segment[0],.064,lime)
   var kind="niche" if blind else ("vent" if vent else ("door" if entry else "window"))
   records.append([side,k,i,x,y,w,h,kind])
   if not blind and not vent:
    var p=at(x,y,0.)
    if d.measuring:d.survey_bays.append(["DCF3",side,k,i,entry,p.x,p.z,y,w,h])
    if entry:
     d.entrance_points["DCF3"].append([p,face,axis,h])
     if d.measuring:d.survey_doors.append(["DCF3",p,face,axis,h,w,side,i])
   if not vent and not entry:box(x,y-h*.5-.021,.127,w+.049,.043,.104,bars if k else stone)
   if blind:continue
   box(x,y,.089,w,h,.014,oak if entry else charcoal)
   if vent:
    for j in 4:box(x-.117+j*.078,y,.113,.015,h,.017,zinc)
   elif entry:
    for q in [-1,1]:
     box(x+q*.309,y,.103,.597,h-.083,.021,wood)
     for dy in [-.658,.613]:box(x+q*.309,y+dy,.116,.494,1.096,.016,oak)
    box(x+.121,y-.288,.148,.157,.041,.067,bronze)
   else:
    box(x,y,.098,w-.073,h-.071,.016,d.panes[i%d.panes.size()])
    if short:
     for j in 14:box(x,y-.832+.097*j,.11,w-.111,.063,.012,paint)
    for q in [-1,1]:
     box(x+q*(w*.5-.035),y,.118,.069,h,.025,trim)
     box(x,y+q*(h*.5-.038),.118,w,.075,.025,trim)
    box(x,y+.569,.119,w,.082,.026,trim)
    box(x,y-.195,.121,.078,h-.39,.026,trim)
  box((prev+width+.063)*.5,(top+bottom)*.5,.098,width+.063-prev,top-bottom,.064,lime)
 for j in 54:
  var x=(j+.5)*width/54.
  var low=floor_y(x,.209)
  box(x,low-.177,.139,width/54.,.613,.025,oak)
 box(width*.5,14.051,.208,width+.19,.148,.364,ochre)
 box(width*.5,14.153,.361,width+.292,.074,.147,zinc)
 if short:
  plaster_repair([Vector3(1.48,8.301,.011),Vector3(1.61,8.554,.045),Vector3(1.577,8.87,.062),Vector3(1.923,9.087,.019)])
  plaster_repair([Vector3(2.931,9.093,.018),Vector3(3.017,8.807,.041),Vector3(3.254,8.618,.032),Vector3(3.192,8.259,.018)])
  plaster_repair([Vector3(3.52,9.052,.012),Vector3(3.789,9.109,.026),Vector3(4.291,9.065,.047),Vector3(4.778,9.126,.013)])
  west_lamp()
  box(1.476,8.071,.153,.459,.418,.061,wood)
  box(width-.362,5.646,.145,.257,.465,.038,oak)
  var pipe_x=width-.116
  var pipe=at(pipe_x,0.,.245)
  var foot=floor_y(pipe_x,.256)
  var radius=.098
  var clip=Vector3(.182,.047,.206)
  var reach=.198
  for part in [[foot-.24,foot+1.156,radius,"9a5134"],[foot+1.156,14.131,.077,"747674"]]:
   mesh.tube(pipe+Vector3.UP*part[0],pipe+Vector3.UP*part[1],part[2],Color(part[3]),1,12)
  for q in 6:box(pipe_x,foot+1.14+q*1.52,reach,clip.x,clip.y,clip.z,bars)
  if d.measuring:
   # The mesh trim has no physics body. Measure its silhouette
   # against the nearest walking track, including the clip corner.
   var route=preload("res://v660/kreta_edge.gd").KRETA
   var normal=route[0].direction_to(route[1]).cross(Vector3.UP)
   var corner=at(pipe_x+clip.x*.5,0.,reach+clip.z*.5)
   var line=route[0]-normal*.42
   print("TW_K10_PIPE ",JSON.stringify([normal.dot(line-pipe)-radius-.348,normal.dot(line-corner)-.348]))
 else:
  plaster_repair([Vector3(.158,9.064,.049),Vector3(.551,9.11,.036),Vector3(.768,9.022,.025),Vector3(1.412,9.099,.044)])
  plaster_repair([Vector3(2.38,9.083,.015),Vector3(2.914,9.026,.061),Vector3(3.284,9.11,.047),Vector3(3.593,9.058,.012)])
  plaster_repair([Vector3(4.389,9.106,.013),Vector3(4.699,8.7,.048),Vector3(4.797,8.372,.019),Vector3(4.95,8.271,.056),Vector3(5.019,7.865,.021)])
  box(.731,5.716,.146,.523,.537,.038,oak)
  box(9.519,6.496,.153,.382,.406,.051,ochre)
  for j in 4:box(9.519,6.389+j*.065,.179,.309,.023,.022,wood)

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
 var records=[]
 for edge in [7,8]:west_wall(edge,records)
 if d.measuring:print("TW_K10_WEST ",JSON.stringify(records))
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
