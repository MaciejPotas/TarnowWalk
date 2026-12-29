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
 var parts=m.bake()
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

func square():
 m.group="Kapitulna"
 wing([206.385,-155.308,215.725,-157.208,19.145],15.296,3,true)
 wing([215.725,-157.208,213.115,-166.718,19.132],15.262,3,true)
 wing([227.34,-178.53,247.22,-181.23,18.188],14.155,5,false)
 iron_lamp(12.32,12.823,.669)
 # Walls from market-source.osm 913610794, 913610796, 913610797.
 # A 3.21 m opening breaks the first wall along gate 913610795.
 partition(Vector3(213.042,0.,-166.63),Vector3(221.34,0.,-168.14),1.898,1)
 partition(Vector3(224.5,0.,-168.73),Vector3(231.59,0.,-170.02),1.898,-1)
 partition(Vector3(215.725,0.,-157.208),Vector3(220.443,0.,-143.264),1.729)
 partition(Vector3(220.443,0.,-143.264),Vector3(222.566,0.,-136.964),1.717)
 partition(Vector3(213.073,0.,-140.893),Vector3(220.443,0.,-143.264),1.672)
 var bin_pos=Vector3(227.28,d.height(227.28,-176.77),-176.77)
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

