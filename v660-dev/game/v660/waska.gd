extends RefCounted

# Courtyards at the north side of Wąska. Only the returns opposite the Bima.
const LOTS={
 "DB72":[309.31,-212.,325.12,-207.43,11.77,"eae0cb","e0d9ce",5.65,16.04,[7.119],[8.712,13.338]],
 "D7A6":[325.12,-207.43,336.73,-202.81,16.73,"e3af90","d7b8ad",.495,12.024,[7.019,10.965],[4.255]],
 "DB73":[336.73,-202.81,348.88,-197.07,16.22,"e9dbb9","e3c6c1",.328,11.505,[6.654,10.526],[9.389,12.388]],
 "DB74":[348.88,-197.07,364.06,-189.27,15.81,"cf8d51","bd8653",1.887,15.872,[6.465,10.364],[5.471]]}
const DEPTH=1.293
const GRAY=Color("403b39")
var d
var base
var axis
var face
var yaw
var width
var eave
var color
var ground
var white
var brown
var iron
var stone
var zinc
var red
var roof
var clear
var sheet
var key
var floors
var frame
var decks
var openings
var doors
var supports
var corbels=[]
var stair_left
var stair_right
var smoked
var wear=RandomNumberGenerator.new()

static func owns(id,edge):
 return id in LOTS and (edge==3 or (id=="DB72" and edge==4))

func at(x,y,z):
 return base+axis*x+Vector3.UP*y+face*z

func box(x,y,z,w,h,t,mat,rx=0.,rz=0.):
 d.box(at(x,y,z),Vector3(w,h,t),mat,yaw,Color.WHITE,rx,rz)

func grade(x,z=.541):
 return preload("res://v660/promenade.gd").floor_sample(d,at(x,0.,z))

func rail(x1,x2,y,z,hoops):
 var n=ceili((x2-x1)/.179)
 var pitch=(x2-x1)/n
 var mid=(x1+x2)*.5
 for h in [.094,.893,1.02]:
  box(mid,y+h,z,x2-x1+.055,.032 if h<1. else .049,.039 if h<1. else .068,iron)
 for i in n+1:
  var x=x1+i*pitch
  var w=.036 if i%7==0 or i==n else .021
  box(x,y+.51,z,w,1.028,w,iron)
  if hoops and i<n:
   var p=at(x+pitch*.5,y+.763,z)
   var last=p+Vector3.UP*pitch*.5
   for j in range(1,11):
    var theta=TAU*j/10.
    var next=p+(axis*sin(theta)+Vector3.UP*cos(theta))*pitch*.5
    frame.tube(last,next,.009,GRAY,1,4,false)
    last=next
 for x in [x1,x2]:
  for h in [.094,.893,1.02]:box(x,y+h,(z+.13)*.5,.044,.04,z-.12,iron)
  for j in range(1,7):box(x,y+.507,z-.154*j,.023,1.026,.025,iron)

func gallery(x1,x2,y):
 var mid=(x1+x2)*.5
 var length=x2-x1
 var slab=stone if key in ["DB72","DB73"] else zinc
 box(mid,y-.084,.692,length,.168,1.264,slab)
 box(mid,y-.014,.691,length+.048,.044,1.294,zinc)
 var body=StaticBody3D.new()
 body.name="Waska_"+key+"_"+str(decks.size())
 var cs=CollisionShape3D.new()
 cs.shape=BoxShape3D.new()
 cs.shape.size=Vector3(length,.168,1.264)
 cs.position=at(mid,y-.084,.692)
 cs.rotation.y=yaw
 body.add_child(cs)
 d.add_child(body)
 var n=ceili(length/1.26)
 for j in n+1:
  var x=x1+.089+(length-.178)*j/n
  if key=="D7A6":
   if j==6:x=6.899
   if j==7:x=8.581
   corbels.append(x)
  box(x,y-.234,.699,.104,.138,1.228,slab)
  box(x,y-.34,.275,.109,.271,.293,slab)
  box(x,y-.341,.437,.086,.084,.631,slab,-.491)
  supports+=1
 rail(x1+.031,x2-.031,y,DEPTH,key=="DB73")
 decks.append([x1,x2,y,n+1])

func canopy(a,b,y,glass):
 var mid=(a+b)*.5
 var n=ceili((b-a)/1.44)
 var step=(b-a)/n
 box(mid,y+.087,.812,b-a+.134,.051,1.441,clear if glass else zinc,.143)
 box(mid,y-.019,1.533,b-a+.186,.083,.086,brown)
 for i in n+1:
  var x=a+i*step
  box(x,y+.049,.818,.041,.073,1.462,iron,.143)
  box(x,y-.284,.703,.039,.037,1.255,iron,-.461)
  box(x,y-.242,.16,.056,.893,.068,iron)
  if glass:
   for j in 3:
    var r=.152-j*.034
    var center=at(x,y-.179+.057*j,.414+.247*j)
    frame.ring(center,axis,r,.012,GRAY,1,16)

func aperture(x,foot,w,h,coat,floor_,style="window"):
 var entry=style=="entry"
 var tall=style=="door" or entry
 var y=foot+h*.5
 var pos=at(x,y,0.)
 var index=openings[floor_]
 openings[floor_]+=1
 var edge=4 if key=="DB72" and x>8.776 else 3
 if d.measuring:d.survey_bays.append([key,edge,floor_,index,entry,pos.x,pos.z,y,w,h])
 if entry:
  doors.append([x,foot])
  d.entrance_points[key].append([pos,face,axis,h])
  if d.measuring:d.survey_doors.append([key,pos,face,axis,h,w,edge,index])
 if entry and key=="DB73":
  # Recess behind the two-tone render. Keep the survey plane as the door stop.
  box(x,y,.028,w+.068,h+.052,.042,iron)
  box(x,y,.068,w-.061,h-.085,.054,brown)
  for sign_ in [-1,1]:
   box(x+sign_*(.5*w+.033),y,.149,.066,h,.225,ground)
   box(x+sign_*.218,y,.099,.311,h-.389,.029,iron)
   box(x+sign_*.218,y,.114,.277,h-.428,.018,brown)
  box(x,foot+h+.038,.147,w+.135,.076,.218,ground)
  box(x+.347,foot+1.052,.137,.041,.262,.064,stone)
  box(x,foot+.029,.144,w,.058,.251,stone)
  return
 box(x,y,.147,w+.133,h+.105,.086,stone)
 box(x,y,.197,w+.057,h+.054,.065,iron)
 var pane=coat if entry else d.panes[index%2]
 if key=="D7A6" and is_equal_approx(x,7.737) and floor_<3:
  stair_left=x-w*.5-.0665
  stair_right=x+w*.5+.0665
  pane=smoked
 box(x,y,.236,w-.073,h-.076,.029,pane)
 for sign_ in [-1,1]:
  box(x+sign_*(w*.5-.028),y,.264,.063,h,.059,coat)
  box(x,y+sign_*(h*.5-.031),.268,w,.067,.06,coat)
 if entry:
  for sign_ in [-1,1]:
   box(x+sign_*w*.212,y-.104,.271,w*.386,h-.418,.042,iron)
   box(x+sign_*w*.212,y-.098,.296,w*.302,h-.513,.038,coat)
  box(x+w*.292,foot+1.092,.341,.051,.23,.076,stone)
  box(x,foot+.031,.205,w+.086,.065,.336,stone)
 else:
  if h>1.17:box(x,y+h*.223,.277,w,.067,.054,coat)
  if w>1.001:box(x,y,.277,.061,h,.065,coat)
  if not tall:box(x,foot-.047,.228,w+.194,.088,.264,zinc)
  if style=="bars":
   var n=ceili(w/.126)
   for i in n:box(x-w*.5+w*(i+.5)/n,y,.337,.025,h+.096,.029,iron)
   for k in 5:box(x,y+(k-2)*h*.242,.332,w+.168,.028,.107,iron)
 if style=="pair":
  box(x-w*.252,foot+.439,.271,w*.435,.799,.036,coat)
  box(x-w*.252,foot+.439,.299,w*.348,.629,.039,stone)

func wall():
 var threshold=floors[0]-.178
 if key=="DB73":
  box(width*.5,(eave+threshold)*.5,.098,width,eave-threshold,.048,color)
  var start=0.
  var pale=d.material("ece3dc",.944)
  for x in LOTS[key][10]+[width+.531]:
   var end=x-.531
   var h=grade(minf(x,width)) + 2.411
   box((start+end)*.5,(threshold+1.193)*.5,.124,end-start,threshold-1.193,.038,ground)
   if end>5.233:
    var left=maxf(start,5.233)
    box((left+end)*.5,4.428,.181,end-left,1.671,.151,pale)
   if x<width:
    box(x,(threshold+h)*.5,.124,1.064,threshold-h,.038,ground)
   start=x+.531
 else:
  box(width*.5,(eave+1.23)*.5,.098,width,eave-1.23,.048,color)
  box(width*.5,(threshold+1.193)*.5,.124,width,threshold-1.193,.038,ground)
 for x in [.167,width-.155]:
  var y=grade(x)
  box(x,(y+eave)*.5,.253,.116,eave-y+.226,.121,zinc)
  for j in range(1,int(eave-y),2):box(x,y+j,.208,.152,.073,.226,iron)
 var count=ceili(width/.35)
 for j in count:
  var x=(j+.5)*width/count
  box(x,grade(x,.131)-.124,.145,width/count+.001,.61,.119,stone)
 for i in 45:
  var x=wear.randf_range(.32,width-.32)
  var y=wear.randf_range(grade(x)+.223,threshold-.223)
  if key=="DB73" and (absf(x-9.389)<.738 or absf(x-12.388)<.738):continue
  var tint=Color.WHITE.darkened(wear.randf_range(.041,.139))
  d.box(at(x,y,.147+.00013*i),Vector3(wear.randf_range(.061,.32),wear.randf_range(.031,.153),.016),ground,yaw,tint,0.,wear.randf_range(-.246,.246))
 if key=="DB74":
  fill_head(0.,16.094,3.711,16.114)
  fill_head(12.455,16.154,16.391,16.184)
  fill_head(16.391,16.184,width,15.894)
  cornice(0.,3.711,16.094)
  cornice(12.455,width,16.134)
 elif key=="DB73":
  # The original roof starts at 17.194 on the west and 17.114 m
  # at the short step down to the stairs (16.314 m).
  var split=10.949
  fill_head(0.,17.194,split,17.114)
  fill_head(split,16.314,width,16.284)
  box(split-.035,16.684,-.276,.091,1.034,.757,color)
  cornice(0.,split,17.126)
  cornice(split,width,eave+.059)
 else:
  var rise=.46 if key=="DB72" else .25
  fill_head(0.,eave,width,eave+rise)
  var angle=atan2(rise,width)
  var y=eave+rise*.5
  box(width*.5,y-.142,.222,width,.183,.348,brown,0.,angle)
  box(width*.5,y-.026,.288,width+.077,.069,.566,roof,0.,angle)
  box(width*.5,y-.093,.519,width+.065,.107,.116,zinc,0.,angle)

func fill_head(start,h1,end,h2):
 var a=at(start,eave-.238,.127)
 var b=at(end,eave-.238,.127)
 var c=at(end,h2,.127)
 var top=at(start,h1,.127)
 var layer=frame.layer(1)
 layer.quad(a,b,c,top,face,Color(LOTS[key][5]))
 layer.quad(c,top,top-face*.154,c-face*.154,Vector3.UP,Color("584c46"))

func cornice(start,end,y):
 var mid=(start+end)*.5
 var length=end-start
 box(mid,y-.142,.222,length,.183,.348,brown)
 box(mid,y-.026,.288,length+.072,.069,.566,roof)
 box(mid,y-.093,.519,length+.065,.107,.116,zinc)

func chimney(x,y,h):
 box(x,y+h*.5,-.854,.647,h,.715,red)
 box(x,y+h-.039,-.854,.789,.133,.82,zinc)
 box(x,y+h+.143,-.854,.205,.289,.205,iron)
 for i in range(1,floori(h/.135)):
  box(x,y+.135*i,-.494,.647,.012,.023,stone)

func eight():
 for x in [1.459,3.349,5.451,7.144,10.451,11.948,15.371]:
  box(x,grade(x)+.264,.216,.138,.119,.052,iron)
 aperture(12.629,5.978,.819,.463,brown,0)
 for x in [1.439,3.349]:
  aperture(x,7.743,1.324,2.104,white,1)
 aperture(7.633,7.184,1.211,2.459,white,1,"door")
 aperture(11.708,8.558,.71,.814,brown,1)
 aperture(14.44,7.172,1.033,2.497,brown,1,"door")
 canopy(5.489,16.123,10.679,true)
 chimney(5.966,11.52,2.967)
 var x0=14.623
 box(x0,12.781,-.707,1.61,1.857,1.686,roof)
 box(x0,12.783,.139,1.544,1.849,.068,stone)
 box(x0,13.767,-.684,1.864,.137,2.083,roof)
 for j in 5:box(x0+(j-2)*.379,13.847,-.69,.023,.039,2.068,roof)
 aperture(x0,12.439,.899,1.091,white,2)

func ten():
 aperture(7.737,5.536,1.258,1.197,brown,0)
 box(4.255,grade(4.255)+2.609,.228,1.411,.147,.31,stone)
 for i in 2:
  var f=floors[i]
  for x in [1.711,10.753]:
   aperture(x,f+.024,1.573,2.686,white,i+1,"pair")
  for x in [4.402,5.661]:aperture(x,f+.913,.697,1.791,white,i+1)
  aperture(7.737,f+.024,1.258,.926,brown,i+1)
  if i==0:aperture(7.737,floors[1]-1.584,1.258,1.309,brown,1)
 for x in [1.745,5.883,10.787]:aperture(x,15.31,.831 if x!=5.883 else .391,.721,brown,3)
 aperture(7.737,14.184,1.316,1.787,white,3)
 # Paired stacks on the exposed western gable.
 for i in 2:
  var cx=-.395-i*.835
  var h=18.394-i*.383
  box(cx,(h+11.648)*.5,-1.993,.769,h-11.648,.862,red)
  box(cx,h,-1.993,.899,.106,1.015,zinc)
  for k in range(1,ceili((h-11.648)/.116)):
   var y=11.648+.116*k
   box(cx,y,-1.558,.764,.013,.024,stone)
   for j in 3:box(cx-.334+(k%2)*.123+j*.251,y-.053,-1.558,.012,.101,.024,stone)
 chimney(3.887,16.472,1.377)
 chimney(6.149,16.576,1.507)

func twelve():
 for x in [1.447,4.418,6.771]:
  var small=x>6.
  aperture(x,grade(x)+(.798 if not small else 1.94),1.175 if not small else .837,2.188 if not small else 1.066,brown,0,"bars")
 aperture(1.122,7.483,1.276,1.908,brown,1)
 aperture(4.262,6.706,1.118,2.675,brown,1,"door")
 for x in [8.207,10.217]:aperture(x,8.477,.778,.932,brown,1)
 for x in [1.122,8.207,10.217]:
  aperture(x,10.589,1.161 if x<2. else .71,2.675,brown,2,"door")
 for x in [4.262,5.886]:aperture(x,12.322,.78,.942,brown,2)
 for x in [1.143,4.339,7.359,10.432]:aperture(x,14.627,.789,1.013,brown,3)
 for i in 3:aperture(12.413,5.646+i*3.437,.858,1.158,brown,i+1)
 canopy(.293,11.693,13.913,false)
 box(1.256,13.491,.321,.897,.49,.547,stone)
 for j in 6:box(1.259,13.354+.053*j,.602,.736,.024,.026,zinc)
 box(7.038,12.763,.208,.167,.228,.218,brown)
 box(7.038,12.644,.291,.156,.039,.127,white)
 for x in [1.306,4.094,7.174,10.064]:chimney(x,16.851,1.51)

func gable(a,peak,b):
 # Follow the two independent ridges and their common valley in the imported roof.
 fill_head(a.x,a.y,peak.x,peak.y)
 fill_head(peak.x,peak.y,b.x,b.y)
 for pair in [[a,peak],[peak,b]]:
  var delta=pair[1]-pair[0]
  var mid=(pair[0]+pair[1])*.5
  var angle=atan2(delta.y,delta.x)
  box(mid.x,mid.y-.021,.233,delta.length()+.123,.133,.508,roof,0.,angle)
  box(mid.x,mid.y-.109,.404,delta.length()+.078,.084,.144,brown,0.,angle)
 var x=peak.x
 var y=peak.y-1.194
 box(x,y,.155,1.122,1.738,.094,white)
 box(x,y,.217,.974,1.563,.093,d.panes[0])
 box(x,y,.277,.064,1.581,.059,white)
 box(x,y+.371,.267,.986,.07,.06,white)
 box(x,y-.836,.257,1.262,.103,.293,zinc)

func fourteen():
 # High exhaust and square grille below the first dish, as seen from the courtyard.
 var vent=at(2.777,5.557,.234)
 frame.tube(vent,vent+face*.146,.342,Color("897567"),1,24)
 frame.tube(vent+face*.143,vent+face*.157,.274,Color("221f1d"),1,24)
 box(2.793,5.021,.192,.517,.427,.117,iron)
 for i in 5:box(2.793,4.87+i*.075,.261,.483,.021,.047,zinc)
 for x in [4.354,6.544]:
  box(x,5.292,.171,.123,.192,.077,iron)
  for j in 3:box(x,5.24+.051*j,.219,.119,.012,.027,zinc)
 for i in 2:
  var y=floors[i]
  for x in [2.763,7.006,10.231,11.517,13.282]:
   var w=1.252 if x<9. or x>13. else .769
   if i==0 and x==7.006:
    aperture(x,y+.897,w,1.701,white,i+1)
   else:aperture(x,y+.045,w,2.553,white if x<11. else brown,i+1,"door")
  var pots=[3.576,5.889,8.337,9.152,13.748] if i==0 else [2.669,4.036,4.782,7.627,8.473,10.845,13.268,14.683]
  for x in pots:
   box(x,y+.191,1.016,.674,.386,.333,red)
   box(x,y+.387,1.014,.701,.083,.365,brown)
   for j in 4:
    var start=at(x+(j-1.5)*.136,y+.437,1.022)
    frame.tube(start,start+Vector3(wear.randf_range(-.129,.129),wear.randf_range(.189,.444),.068),.012,Color("574736"),1,5,false)
  var dish=at(2.44 if i==0 else 3.631,y+1.482,1.354)
  var aim=(face+axis*.474+Vector3.UP*.43).normalized()
  frame.tube(dish-Vector3.UP*.771,dish,.028,GRAY,1,7)
  frame.tube(dish-Vector3.UP*.462,dish-Vector3.UP*.462-face*.131,.037,GRAY,1,6)
  frame.tube(dish,dish+aim*.069,.304,Color("c9c8c0"),1,23)
  frame.tube(dish+aim*.029-Vector3.UP*.221,dish+aim*.314,.021,GRAY,1,7)
  frame.tube(dish+aim*.281,dish+aim*.349,.055,Color("8b847d"),1,6)
 for x in [3.472,14.712]:
  aperture(x,14.398,1.128,.557,brown,3)
 gable(Vector2(3.711,16.994),Vector2(6.239,18.154),Vector2(8.05,17.274))
 gable(Vector2(8.05,17.274),Vector2(9.995,18.114),Vector2(12.455,17.104))
 var drain=Color("3a3532")
 frame.tube(at(8.05,17.306,.349),at(8.05,5.992,.349),.061,drain,1,10)
 frame.tube(at(8.05,5.992,.349),at(7.547,5.457,.349),.067,drain,1,10)
 frame.tube(at(7.547,5.457,.349),at(7.547,2.638,.349),.069,drain,1,10)
 for j in 6:box(8.05,6.382+2.063*j,.257,.16,.053,.298,iron)
 for x in [3.711,12.455]:box(x,16.528,.214,.088,1.112,.209,brown)
 for j in 7:
  var n=wear.randi_range(1,4)
  for k in n:
   box(10.731+k*.267+.123*(j%2),14.103+j*.093,.129,.251,.078,.026,red if k%2 else stone)
 chimney(3.233,15.551,1.495)
 chimney(10.49,15.591,2.051)

func build(scene,targets):
 d=scene
 smoked=d.material("262730",.305,.183)
 white=d.material("f4eee4",.862)
 brown=d.material("503b2d",.793)
 iron=d.material("39342f",.713,.318)
 stone=d.material("b2a291",.893)
 zinc=d.material("64605e",.735,.283)
 red=d.material("9d5037",.888)
 clear=d.material("aaa999",.249)
 clear.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 clear.albedo_color=Color(.691,.769,.817,.318)
 for id in LOTS:
  if id not in targets:continue
  key=id
  var data=LOTS[id]
  wear.seed=absi(hash(id))+127
  base=Vector3(data[0],0.,data[1])
  var b=Vector3(data[2],0.,data[3])
  axis=base.direction_to(b)
  face=axis.cross(Vector3.UP)
  yaw=atan2(-axis.z,axis.x)
  width=base.distance_to(b)
  eave=data[4]
  color=d.material(data[5],.954)
  ground=d.material(data[6],.921)
  roof=d.material("85463c" if key in ["DB72","DB73"] else "514b49",.785,.176)
  floors=data[9]
  frame=preload("res://v660/models.gd").new()
  openings=[0,0,0,0]
  decks=[]
  doors=[]
  supports=0
  corbels=[]
  if not d.entrance_points.has(id):d.entrance_points[id]=[]
  wall()
  for x in data[10]:
   aperture(x,grade(x),1.061 if key!="DB74" else 1.382,2.411,brown,0,"entry")
  for y in floors:gallery(data[7],data[8],y)
  match id:
   "DB72":eight()
   "D7A6":ten()
   "DB73":twelve()
   "DB74":fourteen()
  var details=frame.bake()
  if details.has("shell"):
   var detail=MeshInstance3D.new()
   detail.name="Waska_"+key+"_ironwork"
   detail.mesh=details["shell"]
   detail.visibility_range_end=105.
   d.add_child(detail)
  if "--spot660" in OS.get_cmdline_user_args() or d.measuring:
   if id=="D7A6":print("TW_WASKA_STAIR ",JSON.stringify([stair_left,stair_right,corbels]))
   print("TW_WASKA ",JSON.stringify([id,openings,decks,doors,supports]))

static func probes(space,targets):
 var capsule=CapsuleShape3D.new()
 capsule.radius=.348
 capsule.height=1.77
 var q=PhysicsShapeQueryParameters3D.new()
 q.shape=capsule
 q.collision_mask=1
 for id in LOTS:
  if id not in targets:continue
  var data=LOTS[id]
  var a=Vector3(data[0],0.,data[1])
  var b=Vector3(data[2],0.,data[3])
  var along=a.direction_to(b)
  var out=along.cross(Vector3.UP)
  var paths=[]
  var ceilings=[]
  var entries=[]
  if id=="DB72":
   # The first straight sample intersects the adjoining house. Prove the
   # corner is present even in a one-building probe, then follow its outline.
   q.transform=Transform3D(Basis.IDENTITY,a+out*.827+Vector3.UP*4.55)
   var hits=space.intersect_shape(q,8)
   if not hits.any(func(hit):return hit.collider.name=="Lot_DC5F"):
    push_error("Missing DC5F corner at Waska 8")
    return false
  for offset in [.827,1.581]:
   var heights=[]
   var n=ceili(a.distance_to(b)/.223)
   for i in n+1:
    var p=a.lerp(b,float(i)/n)+out*offset
    if id=="DB72":
     var reach=Vector3(308.79,0.,-210.91)-a
     p+=out*reach.dot(out)*(1.-smoothstep(0.,3.02,a.distance_to(b)*float(i)/n))
    var ray=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*5.841,p+Vector3.UP*.43,1))
    if not ray:return false
    q.transform=Transform3D(Basis.IDENTITY,ray.position+Vector3.UP*.988)
    var obstacles=space.intersect_shape(q,1)
    if not obstacles.is_empty():
     push_error("Waska blocked at "+str(p)+" by "+str(obstacles[0].collider.name))
     return false
    heights.append(ray.position.y)
   paths.append(heights)
  for level in data[9].size():
   var y=data[9][level]
   for f in [.05,.5,.95]:
    var p=a+along*lerpf(data[7],data[8],f)+out*.683+Vector3.UP*y
    var ray=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*.52,p-Vector3.UP*.28,1))
    if not ray or ray.collider.name!="Waska_"+id+"_"+str(level) or ray.position.distance_to(p)>.003:return false
    ceilings.append(ray.position.y)
  for x in data[10]:
   var p=a+along*x
   var h=Vector3.UP*4.877
   var ray=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+h+out*.97,p+h-out*.28,1))
   var samples=[]
   if not ray or ray.collider.name!="Lot_"+id or ray.position.distance_to(p+h)>.013:return false
   for dist in [.467,.817,1.237]:
    var start=p+out*dist
    var floor_hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(start+Vector3.UP*5.53,start+Vector3.UP*.73,1))
    if not floor_hit:return false
    q.transform=Transform3D(Basis.IDENTITY,floor_hit.position+Vector3.UP*.988)
    if not space.intersect_shape(q,1).is_empty():
     push_error("No space near door "+id+" "+str(x))
     return false
    samples.append(floor_hit.position.y)
   entries.append([x,ray.position.distance_to(p+h),samples])
  print("TW_WASKA_ACCESS ",JSON.stringify([id,paths,ceilings,entries]))
 return true
