extends "res://v660/south.gd"
# Surveyed vertical rear faces and upper floor breaks from Rynek 20,21,22.
# The courtyard of Muzeum Ziemi Tarnowskiej is reached from Kapitulna.
# The fittings and fenestration are reconstructed from the measured spans.
const REAR=[
 [20,243.893,-144.560,235.815,-141.653,17.318,12.118,3],
 [21,235.815,-141.653,222.566,-136.964,17.362,12.162,5],
 [22,222.566,-136.964,222.005,-136.76,18.667,11.44,0],
 [22,222.005,-136.76,222.499,-135.171,18.667,11.44,0],
 [22,222.499,-135.171,216.395,-133.185,18.667,11.44,2],
 [22,216.395,-133.185,214.057,-133.801,18.667,11.44,1],
 [22,214.057,-133.801,213.073,-140.893,18.667,11.44,2],
 [22,213.073,-140.893,208.213,-139.296,18.667,11.44,2]]
func courtyard(district):
 d=district
 rng.seed=202122
 for index in REAR.size():
  if HAS_ANNEX and index==0:continue
  var row=REAR[index]
  var a=Vector3(row[1],0.,row[2])
  var b=Vector3(row[3],0.,row[4])
  var u=b-a
  var mid=a.lerp(b,.5)
  var g=d.height(mid.x,mid.z)
  address=row[0]
  h=row[5]-g
  f=Transform3D(Basis(Vector3.UP,atan2(-u.z,u.x)),a+Vector3.UP*g)
  L=u.length()
  m.group="Kapitulna_%d"%address
  var front=pt(L*.5,0.,.31)
  print("COURT ",index," ",front," h=",h)
  var color0=[Color("d9b786"),Color("e1dac6"),Color("c68e79")][address-20]
  box(L*.5,h*.5-.372,.041,L+.015,h+.741,.159,color0)
  box(L*.5,-.11,.102,L,1.123,.133,Color("897970"))
  box(L*.5,.442,.15,L,.092,.183,ROCK)
  step_band(L*.5,h-.242,.141,L,IVORY)
  box(L*.5,h-.013,.084,L+.087,.109,.474,SLATE,2)
  box(L*.5,h+.054,.073,L+.071,.046,.452,IVORY)
  if index==0:
   # D7CD, GML eave vertices at 11.0849 and 11.0038 m over Rynek 20.
   box(L*.5,h+.49,-.114,L+.052,1.158,.407,color0)
   step_band(L*.5,h+.987,.147,L,LIME)
   for j in 3:
    var axis_x=L*(j+.5)/3.
    box(axis_x,h+.495,.129,.538,.356,.139,SLATE)
    for k in 4:box(axis_x,h+.377+k*.078,.212,.48,.017,.041,ROCK)
   for s in S:
    var x=L*.5+s*(L*.5-.083)
    box(x,h+.973,-2.671,.218,2.172,5.344,color0)
  if not row[7]:continue
  var ground=row[6]-g
  var count=row[7]
  var pace=L/count
  var entry=1 if index==0 else (2 if index==1 else (0 if index==4 else -1))
  if index<2 or index==4:rainwater(.177)
  if address==22:
   for j in [ground,ground+(h-ground)*.501]:step_band(L*.5,j,.132,L,LIME)
  else:step_band(L*.5,ground,.153,L,ROCK)
  for k in count:
   var x=pace*(k+.5)
   var trim=LIME if address==21 else IVORY
   var w=minf(pace*.441,1.274)
   var frame=Color("633b27") if address==20 else (STOUT if address==21 else LIME)
   var door_floor=d.height(pt(x,.0,.621).x,pt(x,.0,.621).z)-g
   if address==22:
    for j in 2:
     var y=ground+(h-ground)*(.23+.477*j)
     sash(x,y,w,1.856-j*.293,frame,2,false,.242)
     box(x,y+1.013-.147*j,.304,w+.463,.073,.288,ROCK)
   else:
    var y=ground+(h-ground)*.446
    sash(x,y,w,2.13,frame,3,false,.242)
    box(x,y+1.253,.308,w+.397,.109,.214,trim)
    box(x,y-1.189,.331,w+.439,.107,.327,ROCK)
    if address==20:arc(x,y+1.314,.28,w*.678,.226,.083,ROCK)
    for s in S:box(x+s*(w*.5+.099),y,.368,.095,2.249,.097,trim)
   if k==entry:
    if address==21:visitor_portal(x,door_floor)
    else:
     door(x,door_floor+.017,.268,1.406,minf(ground-.647,2.483),DARK_OAK)
     iron_lamp(x+.997,2.538,.677)
     signboard(x-.978,1.967,.299,.391,str(address),.149,STOUT,LIME)
   else:
    var y=ground*.494
    var b0=minf(1.817,ground*.446)
    sash(x,y,w,b0,frame,2,false,.237)
    box(x,y-b0*.5-.098,.33,w+.441,.119,.327,ROCK)
    if address!=22:
     for j in 7:
      var p=x+(j-3)*w*.15
      beam(Vector3(p,y-b0*.53,.444),Vector3(p,y+b0*.53,.444),.019,IRON,2)
     for s in S:box(x,y+s*b0*.291,.447,w+.132,.054,.047,IRON,2)
    if index<2:
     box(x,.411,.208,.904,.379,.114,DARK)
     for j in 7:box(x+(j-3)*.131,.41,.276,.023,.386,.033,IRON)
   if address==21 and k in [0,4]:
    plaque_info(x,ground*.808)
  if index<2:
   for s in S:
    var x=L*.5+s*L*.277
    box(x,h+.361,-1.633,.772,2.763,.671,BRICK)
    box(x,h+1.742,-1.633,.929,.114,.801,SLATE)
    for j in 5:box(x,h+1.016+.124*j,-1.633,.778,.019,.677,ROCK)
    for t in S:box(x+t*.174,h+1.578,-1.286,.229,.144,.034,IRON)
 square()
 garden_strip()
 kapitulna_eaves()
 if HAS_ANNEX:
  annex_9()
  clay_k11()
  cap_katedralny()
 var parts=m.bake()
 if d.measuring:check_street10(parts["Kapitulna"])
 for group in parts:
  var item=MeshInstance3D.new()
  item.name=group
  item.mesh=parts[group]
  d.add_child(item)

func plaque_info(x,y):
 box(x,y,.256,.517,.432,.123,DARK_OAK)
 box(x,y,.324,.491,.397,.036,GILD)
 dot(x,y+.051,.361,.081,STOUT)
 plaque(x,y-.092,.365,"TARNÓW",.058,STOUT)

func visitor_portal(x,g):
 door(x,g+.04,.296,1.892,2.201,Color("633624"),true)
 var cy=g+2.238
 for j in 15:
  var theta=PI*(j+.5)/15.
  var p=pt(x+1.142*cos(theta),cy+1.142*sin(theta),.377)
  var cap=j==7
  m.box(p,Vector3(.326 if cap else .242,.459 if cap else .287,.329),ROCK.lightened(.067*(j%3)),1,.018,f.basis*Basis(Vector3.BACK,theta-PI*.5))
 for s in S:
  var u=x+s*1.127
  for k in 6:
   box(u,g+.194+k*.364,.372,.263,.352,.317,ROCK.lightened(.053*((k+1)%3)))
  box(u,g+.183,.39,.353,.349,.396,ASH)
  step_band(u,cy-.024,.419,.391,LIME)
  dot(x+s*.129,g+1.035,.583,.073,GILD,.108,2)
  box(x+s*.129,g+1.035,.612,.059,.243,.059,GILD,2)
  iron_lamp(x+s*1.668,g+2.783,.892)
  box(x+s*1.804,g+1.567,.278,.724,.938,.093,Color("702921"))
  box(x+s*1.804,g+1.552,.339,.646,.74,.042,LIME)
  plaque(x+s*1.804,g+1.799,.373,"MUZEUM",.079,STOUT)
  plaque(x+s*1.804,g+1.616,.373,"ZIEMI",.061,STOUT)
  plaque(x+s*1.804,g+1.507,.373,"TARNOWSKIEJ",.053,STOUT)
  plaque(x+s*1.804,g+1.342,.373,"20   21",.071,STOUT)
 box(x,g+.027,.467,2.477,.116,.823,ROCK)
 box(x,g+.094,.353,2.345,.087,.58,LIME)
 signboard(x,g+3.841,.248,3.719,"MUZEUM ZIEMI TARNOWSKIEJ",.183,STOUT,GILD)


func wing(row,ground,bays,gable):
 var a=Vector3(row[0],0.,row[1])
 var b=Vector3(row[2],0.,row[3])
 var u=b-a
 L=u.length()
 f=Transform3D(Basis(Vector3.UP,atan2(-u.z,u.x)),a)
 var top=row[4]
 var center=(ground+top)*.5
 var rise=top-ground
 for x in range(bays):
  var u0=L*(x+.5)/bays
  var w=minf(1.175,L/bays*.39)
  sash(u0,center,w,minf(1.721,rise*.535),IVORY if gable else WOOD,2,false,.238)
  box(u0,center+minf(.86,rise*.267)+.188,.31,w+.531,.107,.301,ROCK)
  box(u0,center-minf(.86,rise*.267)-.139,.34,w+.476,.094,.343,LIME)
  arc(u0,center+minf(.86,rise*.267)+.221,.341,w*.646,.169,.049,LIME)
 step_band(L*.5,top-.179,.183,L,IVORY)
 box(L*.5,top+.011,.134,L,.144,.461,SLATE)
 if gable:
  for k in 6:box(.14,ground+.364+k*.602,.168,.256,.588,.174,ROCK)
  if row[0]>215.:
   for s in S:
    var u2=L*.5+s*1.694
    box(u2,top+.527,.123,.619,.383,.172,ROCK)
    box(u2,top+.527,.222,.523,.296,.071,SLATE)
    for k in 3:box(u2,top+.413+.098*k,.283,.508,.037,.086,IRON)
  beam(Vector3(.089,ground-6.731,.263),Vector3(.089,top,.263),.069,SLATE,2)
 else:
  box(L*.5,top+.049,.078,L,.107,.538,IVORY)
  for k in 20:box(L*(k+.5)/20.,top-.37,.22,.141,.217,.227,ROCK)
  beam(Vector3(L*.714,ground-4.744,.209),Vector3(L*.714,top,.209),.074,SLATE,2)

func partition(a,b,height0,side=0):
 var u=b-a
 L=u.length()
 var g0=d.height(a.x,a.z)
 var g1=d.height(b.x,b.z)
 var g=(g0+g1)*.5
 f=Transform3D(Basis(Vector3.UP,atan2(-u.z,u.x)),a+Vector3.UP*g)
 var hh=height0+.755
 var yellow=Color("dfd0b4")
 if side==-1:
  gate9(g)
  for sample in ceili(L*12.)*3:rng.randf()
 else:
  box(L*.5,height0-hh*.5,0.,L,hh,.293,yellow)
  d.barrier(pt(L*.5,height0-hh*.5,0.),Vector3(L,hh,.287)).rotation.y=f.basis.get_euler().y
  box(L*.5,-.172,0.,L,1.016,.356,Color("897461"))
  box(L*.5,.356,0.,L,.088,.398,ROCK)
  box(L*.5,height0,0.,L,.106,.461,SLATE,2)
  box(L*.5,height0+.088,0.,L,.082,.438,IVORY)
  for i in ceili(L/3.):
   var x=i*L/ceili(L/3.)
   if not side or x>.3:
    box(x,height0*.5-.202,0.,.464,height0+.433,.463,ROCK)
    box(x,height0+.032,0.,.524,.134,.526,SLATE)
  for j in ceili(L*12.):
   var u2=rng.randf_range(.075,L-.075)
   var depth=rng.randf_range(.073,.283)
   var hue=Color("dfd0b4").darkened(rng.randf_range(.027,.107))
   for s in S:
    box(u2,.4+depth*.5,s*.149,.067,depth,.016,hue)
    box(u2,height0-.051-depth*.5,s*.149,.026,depth,.016,hue)
  for i in ceili(L/.39):
   var x=(i+.5)*L/ceili(L/.39)
   box(x,.137,.188,.328,.016,.028,ROCK)
   box(x,height0-.158,0.,.346,.077,.329,LIME)
 if not side:return
 if side==-1:height0=preload("res://v660/promenade.gd").floor_sample(d,pt(L-1.106,0.,-.18))-g+2.403
 var post=L-.241 if side==1 else .241
 box(post,height0*.5,0.,.49,height0+.604,.532,ROCK)
 step_band(post,height0+.101,.244,.513,LIME)
 box(post,height0+.239,0.,.584,.108,.586,SLATE)
 box(post,height0+.331,0.,.538,.101,.551,IVORY)
 iron_lamp(post,height0-.534,.439)
 for i in 7:box(post,.57+.189*i,0.,.501,.018,.551,LIME)
 # Open wrought-iron leaves fold into the courtyard, leaving the full
 # pedestrian gate line and its approach clear.
 var u0=L-.091 if side==1 else .091
 for i in 6:
  var offset=Vector3(u0,1.562,.267+i*.217)
  m.ring(f*offset,f.basis.x,.096,.014,IRON,2,12)
 for y in [.397,1.303]:
  var t=Vector3(u0,y,.371)
  beam(t,Vector3(post,y,.121),.039,IRON,2,8)
  for s in S:beam(t+Vector3.UP*.021*s,Vector3(post,y+.121*s,.124),.017,IRON,2,6)

 for i in 11:
  var z=.231+.129*i
  box(u0,.967,z,.033,1.897,.033,IRON,2)
  beam(Vector3(u0,1.883,z),Vector3(u0,1.998,z),.029,IRON,2,6)
 for y in [.223,1.424,1.716]:box(u0,y,.854,.057,.044,1.515,IRON,2)
 d.barrier(pt(u0,1.009,.854),Vector3(.067,2.025,1.515)).rotation.y=f.basis.get_euler().y

static func kap9_walk(space):
 var a=Vector3(236.685,4.,-170.918)
 var b=Vector3(231.675,4.,-170.108)
 var wall=Vector3(231.59,4.,-170.02)
 var end=Vector3(224.5,4.,-168.73)
 var axis=wall.direction_to(end)
 var out=axis.cross(Vector3.UP)
 var paths=[]
 for depth in [.897,1.173,1.443]:
  paths.append([a+out*depth,b+out*depth,56])
  paths.append([b+out*depth,end+out*depth,79])
 var museum=end.lerp(Vector3(221.34,4.,-168.14),.5)
 for dx in [-.76,0.,.76]:
  var pos=museum+axis*dx
  paths.append([pos+out*1.86,pos-out*2.091,46])
 var hits=[]
 for dx in [.166,.649,1.106,1.561,2.104]:
  var p=wall+axis*dx+Vector3.UP*6.186
  var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+out,p-out*.66,1))
  if not hit:return false
  hits.append((hit.position-p).dot(out))
 print("TW_K9_GATE ",JSON.stringify(hits))
 return preload("res://v660/wekslarska13.gd").check_tracks(space,paths,"TW_K9_FOOT ")

func museum_gates():
 partition(Vector3(213.042,0.,-166.63),Vector3(221.34,0.,-168.14),1.898,1)
 partition(Vector3(224.5,0.,-168.73),Vector3(231.59,0.,-170.02),1.898,-1)

func square():
 m.group="Kapitulna"
 wing([206.385,-155.308,215.725,-157.208,19.145],15.296,3,true)
 wing([215.725,-157.208,213.115,-166.718,19.132],15.262,3,true)
 kapitulna10_street()
 # Walls from market-source.osm 913610794, 913610796, 913610797.
 # A 3.21 m opening breaks the first wall along gate 913610795.
 museum_gates()
 partition(Vector3(215.725,0.,-157.208),Vector3(220.443,0.,-143.264),1.729)
 partition(Vector3(220.443,0.,-143.264),Vector3(222.566,0.,-136.964),1.717)
 partition(Vector3(213.073,0.,-140.893),Vector3(220.443,0.,-143.264),1.672)

static func check_street10(mesh):
 var origin=Vector3(227.34,0.,-178.53)
 var axis=origin.direction_to(Vector3(247.22,0.,-181.23))
 var normal=axis.cross(Vector3.UP)
 var conflict=0
 var bin_vertices=0
 for i in mesh.get_surface_count():
  for point in mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]:
   var delta=point-origin
   if point.y>11. and delta.dot(axis)>.01 and delta.dot(axis)<20.04 and absf(delta.dot(normal))<1.5:
    conflict+=1
   if Vector2(point.x-227.28,point.z+176.15).length()<.27 and point.y<10.5:
    bin_vertices+=1
 print("TW_DC66_STREET ",JSON.stringify([conflict,bin_vertices]))
 if conflict or bin_vertices!=960:push_error("DC66 museum overlap or missing bin")

func kapitulna10_street():
 # DC66 owns its windows, lamp and pipes. Only the bin belongs to the street.
 var bin_pos=Vector3(227.28,d.height(227.28,-176.15),-176.15)
 f=Transform3D(Basis.IDENTITY,bin_pos)
 profile(.0,.0,.0,[[0.,.173],[.09,.207],[.133,.203],[.664,.237],[.741,.249],[.778,.207]],IRON)
 for j in 17:
  var a=TAU*j/17.
  box(cos(a)*.218,.396,sin(a)*.218,.051,.572,.051,WOOD)
 beam(Vector3(0.,.804,0.),Vector3(0.,.814,0.),.205,DARK,1,16)
 d.barrier(bin_pos+Vector3.UP*.38,Vector3(.452,.782,.452))


# Close the clerestory where the cadastral cut intersects the roof of
# Rynek 19. Group identical survey edge pairs and retain only unmatched
# outer edges. No replacement of surviving roof or street-facing geometry.
func enclose_attic():
 var item=d.get_parent().get_node("Rynek/Rynek 19")
 var edges={}
 var mesh=item.mesh
 for i in mesh.get_surface_count():
  if mesh.surface_get_material(i).resource_name!="tile60":continue
  var arrays=mesh.surface_get_arrays(i)
  var pos=arrays[Mesh.ARRAY_VERTEX]
  var tri=arrays[Mesh.ARRAY_INDEX]
  if tri==null or tri.is_empty():tri=PackedInt32Array(range(pos.size()))
  for j in range(0,tri.size(),3):
   for k in 3:
    var a=item.global_transform*pos[tri[j+k]]
    var b=item.global_transform*pos[tri[j+(k+1)%3]]
    if minf(a.y,b.y)<17.31:continue
    var u=Vector3i((a*100.).round())
    var v=Vector3i((b*100.).round())
    var key=[u,v] if u<v else [v,u]
    if edges.has(key):edges[key][2]+=1
    else:edges[key]=[a,b,1]
 var faces=0
 var high=0.
 var color0=Color("dfbeae")
 for edge in edges.values():
  if edge[2]>1:continue
  var a=edge[0]
  var b=edge[1]
  if maxf(a.z,b.z)>-132.6 or a.distance_to(b)<.04:continue
  var p=Vector3(a.x,17.245,a.z)
  var q=Vector3(b.x,17.245,b.z)
  var n=(q-p).cross(Vector3.UP).normalized()
  if n.length_squared()<.2:continue
  m.layer(1).quad(a,b,q,p,n,color0)
  m.layer(1).quad(a,b,q,p,-n,color0)
  m.tube(a,b,.059,SLATE,1,6)
  high=maxf(high,maxf(a.y,b.y))
  faces+=1
 print("COURT_ATTIC ",faces," high=",high)

# Flash the common D7CB roof seam against D7C8. The lengthwise slope
# and crossfall follow the eave coordinates of the original horizon batch.
func zinc(p,q,width,fall):
 var axis=(q-p).normalized()
 var front=Vector3.UP.cross(axis)
 var ledge=front*width-Vector3.UP*fall
 var ice=Vector3.UP*.027
 var metal=Color("77777a")
 var seam=Vector3.UP*.093
 m.layer(2).quad(p,q,q+ledge,p+ledge,Vector3.UP,metal)
 m.layer(2).quad(p,p+seam,q+seam,q,front,metal)
 m.layer(1).quad(p+ice,q+ice,q+ledge+ice,p+ledge+ice,Vector3.UP,Color("d4dadd"))
 m.tube(p+ledge,q+ledge,.038,SLATE,2,7)
 for j in ceili(p.distance_to(q)/1.182):
  var a=p.lerp(q,(j+.359)/ceili(p.distance_to(q)/1.182))
  m.tube(a+ice,a+ledge+ice,.016,ROCK,1,5)

func cornice_points(row):
 for i in range(1,row.size()):
  var p=row[i-1]
  var q=row[i]
  var v=q-p
  var u=v.cross(Vector3.UP).normalized()
  var b=Vector3.UP*.094
  m.layer(1).quad(p+u*.199,q+u*.199,q-u*.127,p-u*.127,Vector3.UP,IVORY)
  m.layer(1).quad(p+u*.199,q+u*.199,q+u*.199-b,p+u*.199-b,u,SLATE)
  m.tube(p+u*.163-b,q+u*.163-b,.066,ROCK,1,8)

func kapitulna_eaves():
 # Baseline from district.json is 214.68 m; this end elevation really
 # steps up 1.83 m over the roof of the extension facing the courtyard.
 cornice_points([Vector3(206.385,21.67,-155.308),Vector3(211.365,21.09,-156.318),Vector3(213.075,21.1,-156.668)])
 cornice_points([Vector3(213.075,19.27,-156.668),Vector3(215.725,19.21,-157.208),Vector3(215.145,20.37,-159.328),Vector3(213.555,20.45,-165.128),Vector3(213.115,19.67,-166.718)])
 var a=Vector3(206.385,0.,-155.308)
 var b=Vector3(215.725,0.,-157.208)
 f=Transform3D(Basis(Vector3.UP,atan2(a.z-b.z,b.x-a.x)),a)
 L=a.distance_to(b)
 for i in 3:
  var x=L*(i+.323)/4.3
  box(x,20.018,.126,1.091,.752,.211,ROCK)
  box(x,20.018,.231,.907,.598,.103,Color("303637"))
  box(x,19.657,.26,1.217,.107,.323,LIME)
  for k in 5:box(x,19.778+.107*k,.317,.921,.044,.048,SLATE)
 box(6.751,20.087,.097,.192,1.937,.194,LIME)
 box(4.543,21.936,-1.62,.769,2.214,.785,Color("bd7152"))
 box(4.543,23.041,-1.62,.898,.126,.936,SLATE)
 box(4.543,23.105,-1.62,.921,.051,.953,IVORY)
 for k in 9:
  box(4.543,22.017+k*.111,-1.219,.773,.016,.018,LIME)
 for s in S:box(4.543+s*.177,22.803,-1.201,.273,.191,.043,IRON)
 zinc(Vector3(203.905,20.649,-154.668),Vector3(208.215,20.519,-139.298),1.014,.463)
 zinc(Vector3(236.695,19.914,-170.878),Vector3(240.718,20.218,-156.199),.388,-.297)
 enclose_attic()


func garden_strip():
 # Survey grass parcel 1000027246. Sparse stalks project through the
 # snow on the strip surrounded by walls 913610796 and 913610797.
 var edge=PackedVector2Array([Vector2(215.725,-157.208),Vector2(220.443,-143.264),Vector2(221.097,-141.325),Vector2(213.366,-138.774),Vector2(213.073,-140.893),Vector2(209.395,-153.638),Vector2(206.925,-152.978),Vector2(206.385,-155.308)])
 rng.seed=1000027246
 for j in 707:
  var p=Vector2(rng.randf_range(206.385,221.097),rng.randf_range(-157.208,-139.184))
  if not Geometry2D.is_point_in_polygon(p,edge):continue
  var x=floorf(p.x)
  var z=floorf(p.y)
  var near_x=lerpf(d.height(x,z),d.height(x+1.,z),p.x-x)
  var far_x=lerpf(d.height(x,z+1.),d.height(x+1.,z+1.),p.x-x)
  var base=Vector3(p.x,lerpf(near_x,far_x,p.y-z)-.073,p.y)
  var stalk=Color("8b7b51").lightened(rng.randf_range(.0,.307))
  for i in 4:
   var shift=Vector3(rng.randf_range(-.096,.096),0.,rng.randf_range(-.115,.115))
   var a=base+shift*.481
   var b=a+shift+Vector3.UP*rng.randf_range(.119,.251)
   var blade=shift.cross(Vector3.UP).normalized()*.013
   m.layer(1).quad(a-blade,b-blade*.141,b+blade*.141,a+blade,Vector3.UP,stalk)
   m.layer(1).quad(a-blade,b-blade*.141,b+blade*.141,a+blade,Vector3.DOWN,stalk)
   if i==0:
    m.tube(b,b+Vector3.UP*.061,.01,stalk.lightened(.214),1,4)


# D7CD survey, ID-1263-289CB8DD-D7CD-049C-E053-CC2BA8C00B14.
# Height offset ties the six remaining roof planes to the roof of Rynek 20.
# OSM 213811898 confirms the courtyard wing at Kapitulna 9.
const HAS_ANNEX=true
const COURT_D7CD=[[236.685, -170.918, 17.9278], [237.645, -167.408, 18.0078], [243.895, -144.558, 18.4078], [247.865, -130.028, 19.5078], [240.245, -127.538, 19.4678], [235.815, -141.648, 18.3278], [232.915, -150.858, 17.9478], [237.685, -152.478, 18.2678], [232.445, -166.638, 18.0378], [232.315, -167.258, 18.0978], [231.675, -170.108, 17.6778]]
const PITCH_D7CD=[[[237.215, -152.318, 17.9178], [233.145, -150.938, 18.1178], [238.205, -148.208, 21.0278], [240.055, -150.918, 19.4678]], [[236.685, -170.918, 17.9278], [231.675, -170.108, 17.6778], [231.875, -169.208, 18.2478], [234.735, -167.438, 19.6978], [236.695, -170.868, 17.9578]], [[232.445, -166.638, 18.0378], [237.685, -152.478, 18.2678], [237.215, -152.318, 17.9178], [240.055, -150.918, 19.4678], [234.735, -167.438, 19.6978], [231.875, -169.208, 18.2478], [232.315, -167.258, 18.0978]], [[233.145, -150.938, 18.1178], [232.915, -150.858, 17.9478], [235.655, -142.148, 18.1978], [238.565, -146.918, 21.0378], [238.205, -148.208, 21.0278]], [[243.845, -144.728, 18.3778], [237.645, -167.408, 18.0078], [236.695, -170.868, 17.9578], [234.735, -167.438, 19.6978], [240.055, -150.918, 19.4678], [238.205, -148.208, 21.0278], [238.565, -146.918, 21.0378]], [[243.875, -144.638, 18.3378], [243.845, -144.728, 18.3778], [238.565, -146.918, 21.0378], [235.655, -142.148, 18.1978], [235.695, -142.038, 18.0978]]]

# Kapitulna 9, single street axis and narrow west return.
func annex_front9(top,side,gutter):
 var lime=Color("eae1c9")
 var iron=Color("383532")
 var brass=Color("d4a14c")
 var x=L*.497
 var low=preload("res://v660/promenade.gd").floor_sample(d,pt(x,0.,.274))-f.origin.y
 var span=top-low
 box(L*.5,low-.159,.027,L,.761,.096,Color("777369"))
 box(L*.5,top-.176,.05,L,.18,.154,LIME)
 box(L*.5,top-.073,.101,L,.089,.215,lime)
 if side:return
 for level in 3:
  var y=low+span*[.189,.468,.772][level]
  var w=1.112 if level==0 else 1.197
  var h=[.981,.954,1.914][level]
  box(x,y,.036,w+.155,h+.15,.125,Color("817b6e"))
  box(x,y,.102,w+.047,h+.047,.058,iron,2)
  box(x,y,.132,w-.108,h-.102,.044,Color("52616a") if level==2 else Color("495057"),2)
  box(x,y,.163,.061,h,.037,iron,2)
  if level==2:box(x,y+.448,.166,w,.065,.037,iron,2)
  box(x,y-h*.5-.066,.096,w+.189,.059,.209,SLATE,2)
  if level==0:
   for s in S:
    for t in [-.816,-.544,-.272,0.,.272,.544,.816]:
     var left=maxf(-w*.5,t-h*.5)
     var right=minf(w*.5,t+h*.5)
     beam(Vector3(x+left,y+s*(left-t),.191),Vector3(x+right,y+s*(right-t),.191),.014,iron,2,7)
   for s in S:
    box(x+s*w*.5,y,.192,.042,h+.038,.044,iron,2)
    box(x,y+s*h*.5,.192,w+.037,.042,.044,iron,2)
 var drain=L-.138
 var bottom=preload("res://v660/promenade.gd").floor_sample(d,pt(drain,0.,.223))-f.origin.y
 beam(Vector3(drain,bottom+.175,.154),Vector3(drain,top-.091,.154),.071,gutter,2,12)
 beam(Vector3(drain,top-.091,.154),Vector3(drain,top,.013),.07,gutter,2,12)
 beam(Vector3(drain,bottom+.191,.154),Vector3(drain,bottom+.092,.338),.068,gutter,2,12)
 for j in 5:box(drain,bottom+.562+j*1.806,.116,.169,.054,.248,iron,2)
 var gas=drain-.471
 box(gas,bottom+.154,.078,.47,.424,.165,Color("858583"),2)
 box(gas,bottom+.159,.163,.423,.361,.034,Color("a7a7a2"),2)
 box(gas,bottom+.619,.077,.486,.528,.163,iron,2)
 box(gas,bottom+.619,.164,.452,.493,.033,brass)
 plaque(gas,bottom+.621,.183,"GAZ",.071,iron)
 for k in 5:box(gas,bottom+.427+.016*k,.181,.254,.006,.008,iron,2)

func gate9(g):
 # Keep the museum entrance clear. The small arched gate is closed.
 var x=L-1.106
 var r=.663
 var iron=Color("35302d")
 var wall=Color("ded1b6")
 var low=preload("res://v660/promenade.gd").floor_sample(d,pt(x,0.,-.18))-g
 var spring=low+1.452
 var top=low+2.389
 for pair in [[0.,x-r],[x+r,L+.107]]:
  var width=pair[1]-pair[0]
  var mid=(pair[0]+pair[1])*.5
  box(mid,(top-.647)*.5,0.,width,top+.647,.294,wall)
  box(mid,low-.112,0.,width,.633,.336,Color("887967"))
  d.barrier(pt(mid,(top-.647)*.5,0.),Vector3(width,top+.647,.294)).basis=f.basis
 for j in 32:
  var a=PI*j/32.
  var b=PI*(j+1)/32.
  var u=x+r*cos(a)
  var v=x+r*cos(b)
  var y=spring+r*sin(a)
  var h=spring+r*sin(b)
  for s in S:
   m.layer(1).quad(pt(u,y,s*.147),pt(v,h,s*.147),pt(v,top,s*.147),pt(u,top,s*.147),f.basis.z*s,wall)
  m.layer(1).quad(pt(u,y,.147),pt(v,h,.147),pt(v,h,-.147),pt(u,y,-.147),f.basis*Vector3(-cos(a),-sin(a),0.),ROCK)
 arc(x,spring,0.,r,.663,.033,iron)
 for i in range(-5,6):
  var u=i*.119
  var h=spring+sqrt(r*r-u*u)
  box(x+u,(low+h)*.5,0.,.022,h-low,.028,iron,2)
  if i%2==0:
   for dy in [.275,1.317]:dot(x+u,low+dy,0.,.047,iron,.054,2)
 for y in [.148,1.099,1.426]:box(x,low+y,0.,r*2.,.042,.044,iron,2)
 for s in S:
  box(x+s*(r-.013),(spring+low)*.5,0.,.048,spring-low,.049,iron,2)
  for k in 3:
   var u=x+s*(.112+.207*k)
   m.ring(pt(u,low+1.256,0.),f.basis.z,.098,.012,iron,2,16)
 box(x-.537,low+.989,-.033,.147,.041,.074,Color("8e7754"),2)
 d.barrier(pt(x,(low+top)*.5,0.),Vector3(2.*r,top-low,.046)).basis=f.basis
 box(L*.5,top-.046,0.,L+.196,.115,.387,ROCK)
 for i in 43:
  var u=(i+.5)*L/43.
  var color=Color("954b34").darkened((i%5)*.021)
  m.box(pt(u,top+.033,0.),Vector3(L/43.+.002,.097,.482),color,1,0.,f.basis*Basis(Vector3.RIGHT,-.21))
  beam(Vector3(u,top+.025,-.235),Vector3(u,top+.126,.233),.029,color,1,8)
 box(L-1.947,low+1.488,-.176,.126,.184,.078,iron,2)
 dot(L-1.947,low+1.49,-.221,.023,ROCK,.024,2)

func annex_9():
 var pier=StaticBody3D.new()
 pier.name="Kapitulna_9_D7CD"
 d.add_child(pier)
 var faces=PackedVector3Array()
 var limestone=Color("dfd0b4")
 var gutter=Color("62645e")
 var openings={6:3,7:2,8:5}
 m.group="Kapitulna_9"
 # The two main-market walls and arcade are still on Rynek/Market walls.
 # The registered setback of wall 4 is inside the main block, well behind
 # the arcade. Close the inner partition without crossing the passage.
 for i in [0,1,2,4,6,7,8,9,10]:
  var left=COURT_D7CD[i]
  var right=COURT_D7CD[i-1]
  var a=Vector3(left[0],left[2],left[1])
  var b=Vector3(right[0],right[2],right[1])
  var axis=Vector3(b.x-a.x,0.,b.z-a.z)
  var g=minf(d.height(a.x,a.z),d.height(b.x,b.z))
  var low=g-1.42
  var p=Vector3(a.x,low,a.z)
  var q=Vector3(b.x,low,b.z)
  L=axis.length()
  f=Transform3D(Basis(Vector3.UP,atan2(-axis.z,axis.x)),Vector3(a.x,g,a.z))
  var inward=-f.basis.z*.072 if i in [1,2] else Vector3.ZERO
  faces.append_array(PackedVector3Array([p+inward,q+inward,b+inward,p+inward,b+inward,a+inward]))
  if i in [1,2]:
   # D72C covers the adjacent face on the common line.
   m.layer(1).quad(p+inward,q+inward,b+inward,a+inward,-f.basis.z,limestone)
   continue
  m.layer(1).quad(p,q,b,a,f.basis.z,Color("eae1c9") if i in [0,8,9,10] else limestone)
  if i==4:continue
  var top=minf(a.y,b.y)-g
  # The hip falls steeply into the small north-east valley.
  # Wall caps overlap the metal drip under the measured vertices.
  m.tube(a,b,.082,gutter,2,12)
  m.tube(a-Vector3.UP*.09,b-Vector3.UP*.09,.102,ROCK,1,10)
  if i in [0,9,10]:
   annex_front9(top,i!=0,gutter)
   for unused in (5 if i==0 else (2 if i==10 else 0)):rng.randf()
   continue
  box(L*.5,top-.662,-.073,L,1.219,.142,limestone)
  step_band(L*.5,top-.425,.078,L+.026,LIME)
  box(L*.5,-.295,.062,L,1.619,.141,Color("998878"))
  box(L*.5,.549,.081,L,.093,.198,ROCK)
  if i!=8:
   for level in [1,2]:step_band(L*.5,(top-.56)*level/3.,.067,L,LIME)
  if not openings.has(i):continue
  var pace=L/openings[i]
  for j in openings[i]:
   var x=pace*(j+.5)
   var point=pt(x,0.,.48)
   var grade0=preload("res://v660/promenade.gd").floor_sample(d,point)-g
   var w=minf(pace*.438,1.19)
   for level in 3:
    if i==8 and j<2 and level<2:
     rng.randf()
     continue
    var hh=(top-.569)/3.
    var y=hh*(level+.532)
    if level==0 and i==8 and j==2:
     door(x,grade0+.015,.194,1.383,minf(2.38,hh-.236),DARK_OAK,true)
     box(x,grade0+.031,.199,1.621,.101,.485,ROCK)
     iron_lamp(x+.969,grade0+2.464,.669)
     continue
    var sh=1.637 if level==1 else 1.423
    sash(x,y,w,sh,WOOD,2,false,.153)
    box(x,y-sh*.5-.087,.177,w+.316,.102,.318,ROCK)
    box(x,y+sh*.5+.116,.156,w+.317,.103,.247,LIME)
    if level==1:
     arc(x,y+sh*.5+.151,.197,w*.639,.19,.075,LIME)
    elif level==0:
     for t in 5:box(x+(t-2)*w*.197,y,.33,.02,sh+.071,.032,IRON,2)
     box(x,y-.371,.329,w+.173,.023,.052,IRON,2)
  var u0=.177 if i!=6 else L-.177
  beam(Vector3(u0,.311,.183),Vector3(u0,top-.13,.183),.067,gutter,2,12)
  beam(Vector3(u0,.317,.183),Vector3(u0,.209,.312),.07,IRON,2,10)
  for j in 4:box(u0,.694+j*2.235,.186,.166,.057,.165,IRON,2)
 var hit=CollisionShape3D.new()
 hit.shape=ConcavePolygonShape3D.new()
 hit.shape.set_faces(faces)
 hit.shape.backface_collision=true
 pier.add_child(hit)
 var pitch=SurfaceTool.new()
 pitch.begin(Mesh.PRIMITIVE_TRIANGLES)
 var count=0
 for outline in PITCH_D7CD:
  var polygon=PackedVector2Array()
  for v in outline:polygon.append(Vector2(v[0],v[1]))
  var indices=Geometry2D.triangulate_polygon(polygon)
  if indices.is_empty():continue
  count+=1
  for k in indices:
   var p=outline[k]
   pitch.add_vertex(Vector3(p[0],p[2],p[1]))
 var roof=MeshInstance3D.new()
 roof.name="Pitch"
 pitch.generate_normals()
 roof.mesh=pitch.commit()
 roof.mesh.surface_set_material(0,d.roof_material("825844"))
 pier.add_child(roof)
 m.tube(Vector3(234.735,19.698,-167.438),Vector3(240.055,19.468,-150.918),.102,gutter,2,9)
 m.tube(Vector3(238.205,21.028,-148.208),Vector3(238.565,21.038,-146.918),.101,gutter,2,9)
 print("TW_ANNEX_D7CD planes=",count," walls=",int(faces.size()/6))

# D72C tiles are a subset of a batched survey mesh. Preserve its exact
# normals and vertices and split just the matching roof triangles by index.
const K11_SURVEY=[Vector3(236.685,19.77,-170.918),Vector3(236.695,19.81,-170.878),Vector3(237.645,19.89,-167.408),Vector3(240.715,19.38,-156.198),Vector3(240.715,20.15,-156.198),Vector3(240.985,19.26,-156.248),Vector3(240.985,20.42,-156.248),Vector3(241.855,19.2,-153.498),Vector3(242.965,19.23,-149.038),Vector3(243.165,24.49,-165.138),Vector3(243.165,26.25,-165.138),Vector3(243.375,19.38,-146.458),Vector3(243.895,20.23,-144.558),Vector3(243.975,17.94,-156.838),Vector3(243.975,20.27,-156.838),Vector3(244.285,24.73,-161.728),Vector3(244.505,24.11,-161.088),Vector3(244.505,24.43,-161.088),Vector3(244.735,18.17,-151.868),Vector3(244.915,26.18,-165.388),Vector3(245.205,19.74,-172.388),Vector3(245.415,17.98,-157.128),Vector3(245.415,20.2,-157.128),Vector3(245.655,24.43,-161.368),Vector3(245.895,24.0,-160.388),Vector3(246.015,19.19,-154.548),Vector3(246.235,18.06,-147.208),Vector3(246.235,19.44,-147.208),Vector3(246.535,18.16,-152.308),Vector3(246.605,24.34,-167.658),Vector3(247.045,19.18,-150.088),Vector3(247.165,26.14,-165.798),Vector3(247.625,18.04,-147.578),Vector3(247.625,19.45,-147.578),Vector3(248.105,20.32,-145.508),Vector3(248.295,24.45,-162.008),Vector3(248.525,24.01,-161.018)]
func is_k11_vertex(v:Vector3):
 if v.x<236.65 or v.x>248.55 or v.z< -172.41 or v.z> -144.52 or v.y<17.91:return false
 for p in K11_SURVEY:
  if v.distance_squared_to(p)<.000245:return true
 return false

# Front of Kapitulna 11. Keep the 36 surveyed triangles of the existing
# roof. The stepped plaster gable stands just ahead of the sloping tiles.
func kap11_front(district):
 d=district
 m.group="Kapitulna_11_Street"
 grades[m.group]=8.63
 var a=Vector3(245.205,0.,-172.388)
 var b=Vector3(236.685,0.,-170.918)
 L=a.distance_to(b)
 f=Transform3D(Basis(Vector3.UP,atan2(a.z-b.z,b.x-a.x)),a)
 var chalk=Color("f1e2bd")
 var stone=Color("969790")
 var peach=Color("e69961")
 var lemon=Color("f3d37e")
 var oak=Color("51302a")
 var brass=Color("be8d45")
 var glass=Color("425164")
 var dark=Color("403e3d")
 var mid=L*.5
 box(mid,14.379,.085,L,4.126,.083,peach)
 step_band(mid,12.514,.134,L,chalk)
 step_band(mid,16.399,.143,L,chalk)
 box(mid,16.498,.231,L,.037,.459,SLATE,2)
 for j in 3:
  var x=L*(j+.5)/3.
  var low=preload("res://v660/promenade.gd").floor_sample(d,pt(x,0.,.223))
  var radius=.931
  var w=L/6.-radius
  var spring=11.369
  box(x,10.03,.099,radius*2.,4.619,.043,stone.darkened(.29))
  var rise=low+(.114 if j==2 else .186)
  var tread=.674 if j==2 else .3085
  box(x,rise-.327,tread*.5,radius*2.,.654,tread,stone.darkened(.123))
  d.barrier(pt(x,rise-.327,tread*.5),Vector3(radius*2.,.654,tread)).basis=f.basis
  if j==2:print("TW_K11_STEP ",JSON.stringify([x,rise]))
  for side in S:
   var post=x+side*(radius+w*.5)
   box(post,10.064,.19,w,4.744,.261,stone)
   d.barrier(pt(post,10.064,.19),Vector3(w,4.744,.261)).basis=f.basis
  for i in 20:
   var t=i*.1-1.
   var u=x+t*radius
   var v=u+radius*.1
   var y=spring+.182*(1.-t*t)
   var h=spring+.182*(1.-(t+.1)*(t+.1))
   var p=pt(u,y,.32)
   var q=pt(v,h,.32)
   m.layer(1).quad(p,q,pt(v,12.466,.32),pt(u,12.466,.32),f.basis.z,stone)
   m.layer(1).quad(p,q,pt(v,h,.115),pt(u,y,.115),Vector3.DOWN,stone.darkened(.16))
  # Dark recesses in the photographs. Keep the registered west entrance.
  if j==2:
   box(x,low+1.156,.128,1.51,2.422,.038,dark,2)
   for side in S:box(x+side*.373,low+1.254,.147,.731,2.159,.024,Color("524942"),2)
   box(x+.13,low+1.18,.181,.166,.033,.067,Color("c29664"),2)
   d.barrier(pt(x,low+1.178,.12),Vector3(1.51,2.411,.078)).basis=f.basis
  else:
   box(x,low+1.147,.117,1.51,1.93,.032,Color("60605b"))
   d.barrier(pt(x,low+1.147,.09),Vector3(1.51,1.93,.086)).basis=f.basis
  var y=14.446
  box(x,y,.151,1.461,2.511,.117,chalk)
  box(x,y,.207,1.261,2.343,.081,oak)
  box(x,y,.259,1.048,2.121,.031,glass,2)
  for s in S:
   box(x+s*.687,y,.218,.048,2.441,.067,LIME)
   box(x+s*.438,y,.28,.009,2.112,.011,brass,2)
   box(x+s*.381,y,.279,.009,2.112,.012,brass,2)
  for offset in [-.941,-.868,-.129,-.058,.329,.401,.791,.869]:
   box(x,y+offset,.28,1.049,.011,.014,brass,2)
  box(x,y+.526,.269,1.157,.112,.069,oak)
  box(x,y-1.271,.226,1.528,.063,.323,SLATE,2)
  box(x,y-1.356,.185,1.385,.127,.237,chalk)
  if j==1:
   dot(x,y+.807,.295,.168,brass,.045,2)
   for angle in 8:dot(x+.111*cos(angle*PI/4.),y+.807+.111*sin(angle*PI/4.),.329,.039,chalk,.026,2)
 var shield=L-.327
 for k in 14:
  var h=k/14.
  var x=shield+.428*(h-.5)
  var hem=14.414+.196*pow(absf(2.*h-1.),1.8)
  box(x,(hem+14.988)*.5,.165,.031,14.988-hem,.096,brass,2)
 for s in S:
  beam(Vector3(shield,14.51,.227),Vector3(shield+.134*s,14.71,.227),.028,ROCK,2)
  beam(Vector3(shield+.134*s,14.71,.227),Vector3(shield+.114*s,14.859,.227),.028,ROCK,2)
 dot(shield,14.789,.223,.071,ROCK,.056)
 box(.267,9.713,.345,.406,.618,.081,dark,2)
 box(.267,9.713,.397,.343,.538,.035,SLATE,2)
 box(L-.247,9.061,.331,.337,.135,.04,dark,2)
 for k in 6:box(L-.371+k*.049,9.061,.354,.016,.129,.024,SLATE,2)
 # Raised screen over the eave. Short returns tie its sloped cap to the roof.
 var outline=[[0.,19.737],[1.07,19.737],[2.701,21.252],[5.947,21.252],[L-1.07,19.737],[L,19.737]]
 for i in outline.size()-1:
  var left=outline[i]
  var right=outline[i+1]
  var p=pt(left[0],left[1],.159)
  var q=pt(right[0],right[1],.159)
  var a0=pt(left[0],left[1],-.135)
  var b0=pt(right[0],right[1],-.135)
  m.layer(1).quad(pt(left[0],16.411,.159),pt(right[0],16.411,.159),q,p,f.basis.z,lemon)
  m.layer(1).quad(p,q,b0,a0,Vector3.UP,lemon)
  m.layer(1).quad(a0,b0,pt(right[0],16.411,-.135),pt(left[0],16.411,-.135),-f.basis.z,lemon)
  var angle=atan2(right[1]-left[1],right[0]-left[0])
  var span=p.distance_to(q)
  var avg=(left[0]+right[0])*.5
  var h=(left[1]+right[1])*.5
  box(avg,h-.136,.154,span+.097,.241,.248,chalk,1,angle)
  box(avg,h-.277,.185,span+.083,.067,.199,LIME,1,angle)
  box(avg,h+.012,.075,span+.055,.052,.457,SLATE,2,angle)
 for s in S:box(mid+s*(mid-.045),17.961,.031,.09,3.54,.271,lemon)
 for side in S:
  var cx=.489 if side<0. else L-.595
  for k in 3:
   var edge=cx+.29*(k-1)
   arc(edge,19.74,.073,.148,.223,.011,IRON)
   box(edge-.145,19.879,.073,.024,.391,.024,IRON,2)
   dot(edge-.145,20.075,.073,.026,IRON,.034,2)
  box(cx+.435,19.877,.073,.024,.388,.024,IRON,2)
 var heel=16.507
 var r=1.927
 for j in 42:
  var u=j*PI/42.
  var v=(j+1)*PI/42.
  var x1=mid+r*cos(u)
  var x2=mid+r*cos(v)
  var y1=heel+2.28*sin(u)
  var y2=heel+2.28*sin(v)
  m.layer(2).quad(pt(x1,heel,.179),pt(x2,heel,.179),pt(x2,y2,.179),pt(x1,y1,.179),f.basis.z,glass)
  m.layer(1).quad(pt(x1,y1,.161),pt(x2,y2,.161),pt(x2,y2,.361),pt(x1,y1,.361),f.basis*Vector3(-cos(u),-sin(u),0.),stone)
 arc(mid,heel,.224,r,2.28,.074,oak)
 arc(mid,heel,.347,r+.052,2.333,.064,chalk)
 arc(mid,heel,.228,1.235,1.537,.084,oak)
 arc(mid,heel,.228,1.14,1.445,.029,oak)
 box(mid,heel+1.12,.238,.091,2.238,.141,oak)
 for s in S:
  beam(Vector3(mid+s*.868,heel+1.089,.215),Vector3(mid+s*1.364,heel+1.609,.215),.041,oak)
  lion11(mid+s*2.52,17.509,-s)
 dot(mid,19.511,.185,.239,chalk,.121)
 for k in 8:dot(mid+.135*cos(k*PI/4.),19.511+.135*sin(k*PI/4.),.247,.065,brass,.037)
 dot(mid,19.511,.261,.078,ROCK,.046)
 install_fronts()

func lion11(x,y,s):
 var umber=Color("89401c")
 var gold=Color("aa6230")
 var light=Color("c48446")
 # Low relief, mirrored on the two sides. Paws, profile and curled tail.
 for path in [
  [[-.038,-.135],[.034,-.04],[.006,.108]],
  [[.024,.084],[.104,.104],[.141,.225],[.206,.231]],
  [[.035,.059],[.112,.01],[.153,.063],[.215,.065]],
  [[-.06,-.148],[.072,-.186],[.046,-.293],[.135,-.302]],
  [[-.084,-.132],[-.103,-.261],[-.186,-.346],[-.12,-.346]],
  [[-.07,-.156],[-.187,-.082],[-.184,.054],[-.116,.132],[-.161,.195],[-.216,.143],[-.209,.049],[-.165,.026]]]:
  for i in path.size()-1:
   var p=path[i]
   var q=path[i+1]
   var w=.018 if path.size()>5 else .036
   beam(Vector3(x+s*p[0],y+p[1],.17),Vector3(x+s*q[0],y+q[1],.17),w,umber)
   dot(x+s*q[0],y+q[1],.176,w*1.08,gold,.06)
 for sample in [[-.051,-.144,.079],[-.024,-.107,.076],[.01,-.015,.063],[.019,.063,.078],[.018,.132,.075],[.005,.183,.081],[.026,.255,.079]]:
  dot(x+s*sample[0],y+sample[1],.196,sample[2],gold,.11)
 for k in 5:
  dot(x-s*(.027+k*.012),y+.305-.047*k,.221,.038,umber,.064)
 dot(x+s*.052,y+.255,.238,.062,gold,.068)
 box(x+s*.121,y+.238,.234,.106,.048,.077,gold)
 box(x+s*.112,y+.192,.231,.087,.021,.068,umber)
 dot(x+s*.158,y+.259,.265,.022,umber,.048)
 dot(x+s*.072,y+.276,.276,.012,IRON,.024)
 for k in 3:
  var cx=x+s*(k-.5)*.043
  box(cx,y+.336,.221,.026,.057,.061,light)
  dot(cx,y+.361,.233,.021,light,.056)
 box(x+s*.021,y+.316,.221,.144,.021,.061,light)

static func kap11_walk(space):
 var a=Vector3(245.205,3.,-172.388)
 var b=Vector3(236.685,3.,-170.918)
 var axis=a.direction_to(b)
 var out=axis.cross(Vector3.UP)
 var paths=[]
 for depth in [1.052,1.228,1.409]:
  paths.append([a+out*depth,b+out*depth,93])
 var hits=[]
 for j in 3:
  var center=a.lerp(b,(j+.5)/3.)
  paths.append([center+out*1.52,center+out*(1.042 if j==2 else .728),23])
  for x in [-1.122,0.,1.122]:
   var p=center+axis*x+Vector3.UP*7.105
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+out,p-out*.19,1))
   if not hit:return false
   hits.append((hit.position-p).dot(out))
 print("TW_K11_ARCH ",JSON.stringify(hits))
 return preload("res://v660/wekslarska13.gd").check_tracks(space,paths,"TW_K11_FOOT ")

func clay_k11(local_only=false):
 var source=d.get_parent().get_node("City/Survey backdrop 3 2")
 var rebuilt=ArrayMesh.new()
 var count=0
 var plates=SurfaceTool.new()
 plates.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in source.mesh.get_surface_count():
  var row=source.mesh.surface_get_arrays(i)
  var xyz=row[Mesh.ARRAY_VERTEX]
  var order=row[Mesh.ARRAY_INDEX]
  if order==null or order.is_empty():order=PackedInt32Array(range(xyz.size()))
  var keep=PackedInt32Array()
  for k in range(0,order.size(),3):
   var a=source.global_transform*xyz[order[k]]
   var take=false
   if is_k11_vertex(a):
    var b=source.global_transform*xyz[order[k+1]]
    var c=source.global_transform*xyz[order[k+2]]
    var n=(b-a).cross(c-a)
    if absf(n.normalized().y)>.7 and is_k11_vertex(b) and is_k11_vertex(c):
     take=true
     count+=1
     plates.add_vertex(a)
     plates.add_vertex(b)
     plates.add_vertex(c)
   if not take:
    keep.append(order[k])
    keep.append(order[k+1])
    keep.append(order[k+2])
  if keep.is_empty():continue
  if keep.size()<order.size():row[Mesh.ARRAY_INDEX]=keep
  rebuilt.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,row)
  var j=rebuilt.get_surface_count()-1
  rebuilt.surface_set_material(j,source.mesh.surface_get_material(i))
  rebuilt.surface_set_name(j,source.mesh.surface_get_name(i))
 if count==36:
  plates.generate_normals()
  source.mesh=rebuilt
  var pitch=MeshInstance3D.new()
  pitch.name="Kapitulna_11_Clay"
  pitch.mesh=plates.commit()
  pitch.mesh.surface_set_material(0,d.roof_material("865143"))
  d.add_child(pitch)
 print("TW_K11 clay ",count,"/36")
 m.group="Kapitulna_11"
 # Ridges, folded metal valleys and vents follow the existing mesh.
 for edge in [[244.915,26.187,-165.388,247.165,26.157,-165.798],[244.915,26.187,-165.388,244.285,24.761,-161.728],[240.715,20.177,-156.198,240.985,20.461,-156.248],[241.855,19.233,-153.498,246.015,19.226,-154.548],[242.975,19.261,-149.038,247.045,19.211,-150.088]]:
  m.tube(Vector3(edge[0],edge[1],edge[2]),Vector3(edge[3],edge[4],edge[5]),.084,Color("824535"),1,9)
 if local_only:return
 for row in [[242.96,26.09,-165.54],[245.29,20.98,-149.77],[253.08,23.551,-153.41],[237.917,20.906,-155.23]]:
  var c=Vector3(row[0],row[1],row[2])
  d.box(c-Vector3.UP*1.736,Vector3(.581,3.519,.737),d.plaster,.193,BRICK)
  d.box(c,Vector3(.722,.106,.875),d.metal,.193)
  for s in S:
   d.box(c+Vector3(.276*s,-.211,-.054*s),Vector3(.064,.168,.346),d.metal,.193)
  for i in 8:
   d.box(c-Vector3.UP*(.418+i*.098),Vector3(.598,.016,.762),d.plaster,.193,Color("a78870"))
 # Narrow inner court of No.19. These faces are concave and have no
 # public passage. Keep the through access and daylight at both ends.
 court_bays(250.465,-159.618,253.415,-147.098,8.48,20.401,5,4,true,"D7CC")
 court_bays(251.023,-146.166,248.114,-145.506,8.48,20.362,1,4,false,"D7CC")
 court_bays(253.501,-145.345,251.356,-144.866,8.48,20.311,1,4,false,"D7CC")
 court_bays(248.295,-162.008,250.105,-162.438,8.48,22.214,1,4,false,"D7CC")

func court_bays(ax,az,bx,bz,bottom,top,n,levels,entry,code):
 m.group=code+"_Courtyard"
 var start=Vector3(ax,bottom,az)
 var dir=Vector3(bx-ax,.0,bz-az)
 f=Transform3D(Basis(Vector3.UP,atan2(-dir.z,dir.x)),start)
 L=dir.length()
 var pitch=L/n
 var rise=(top-bottom)/levels
 var window_w=minf(pitch*.456,1.173)
 var window_h=rise*.508
 step_band(L*.5,top-bottom-.184,.113,L,LIME)
 box(L*.5,.087,.089,L,.375,.235,ROCK)
 for j in levels:
  if j:box(L*.5,j*rise,.093,L,.085,.207,Color("c5b197"))
  for k in n:
   var y=(j+.555)*rise
   var x=(k+.5)*pitch
   if j==0 and k==0 and entry:
    door(x,.036,.101,1.284,2.371,DARK_OAK,true)
    box(x,.043,.178,1.512,.141,.49,ROCK)
    continue
   sash(x,y,window_w,window_h,DARK_OAK if code=="D7CC" else WOOD,2,false,.119)
   box(x,y-window_h*.5-.076,.177,window_w+.218,.104,.334,ROCK)
   box(x,y+window_h*.5+.077,.156,window_w+.337,.087,.217,LIME)
 if n>=3:
  beam(Vector3(.123,.042,.163),Vector3(.123,top-bottom,.163),.058,SLATE,2,9)
  for j in levels:box(.123,.373+j*rise,.17,.161,.044,.143,IRON,2)

func cap_katedralny():
 # D7C9 survey, tied at the existing A483 vertex (188.855,23.12,-131.838).
 # The high western gable is already in A483. Preserve that strip.
 var pitch=SurfaceTool.new()
 pitch.begin(Mesh.PRIMITIVE_TRIANGLES)
 for row in [[[200.265,12.72,-130.998],[199.835,12.61,-132.308],[201.455,12.6,-132.818],[201.105,12.51,-133.958],[200.675,12.51,-133.888],[200.335,12.51,-133.828],[193.935,12.48,-132.708],[191.885,12.47,-132.358],[191.515,12.81,-127.898]],[[190.245,22.51,-126.378],[200.775,22.63,-129.408],[200.265,21.96,-130.998],[191.515,22.08,-127.898]]]:
  var polygon=PackedVector2Array()
  for p in row:polygon.append(Vector2(p[0],p[2]))
  for k in Geometry2D.triangulate_polygon(polygon):
   pitch.add_vertex(Vector3(row[k][0],row[k][1],row[k][2]))
 # The west gable meets the sloping high return 2.606 m behind
 # the eave. Fill the wedge above the low porch, with 22 mm cover
 # onto A483 and a folded apron against the adjacent vertical face.
 var west=Vector3(191.256,22.228,-132.263)
 var east=Vector3(191.904,22.095,-132.359)
 var corner=Vector3(191.663,22.228,-129.514)
 var toe=Vector3(191.675,22.022,-129.519)
 var lip=Vector3(191.904,21.995,-132.359)
 var heel=Vector3(191.256,22.166,-132.263)
 for vertex in [west,east,corner,east,lip,corner,corner,lip,toe,west,heel,east,east,heel,lip,corner,toe,west,west,toe,heel]:
  pitch.add_vertex(vertex)
 var roof=MeshInstance3D.new()
 roof.name="Katedralny_1_Return"
 pitch.generate_normals()
 roof.mesh=pitch.commit()
 roof.mesh.surface_set_material(0,d.roof_material("84483b"))
 d.add_child(roof)
 m.group="Katedralny_1_Yard"
 for edge in [[200.265,21.96,-130.998,191.515,22.08,-127.898],[191.515,22.08,-127.898,191.885,22.03,-132.358],[201.105,12.51,-133.958,201.455,12.60,-132.818],[191.885,22.03,-132.358,191.275,22.25,-132.258]]:
  var p=Vector3(edge[0],edge[1],edge[2])
  var q=Vector3(edge[3],edge[4],edge[5])
  var down=-Vector3.UP*15.
  var normal=Vector3.UP.cross(q-p).normalized()
  m.layer(1).quad(p,q,q+down,p+down,normal,Color("d9c6a9"))
  m.layer(1).quad(p,q,q+down,p+down,-normal,Color("d9c6a9"))
  m.tube(p,q,.076,SLATE,2,10)
 court_bays(200.265,-130.998,191.515,-127.898,12.92,21.956,4,3,false,"D7C9")
 court_bays(191.515,-127.898,191.885,-132.358,12.92,22.03,2,3,false,"D7C9")
