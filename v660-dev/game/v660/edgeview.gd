extends "res://v660/north.gd"

# Fronts follow original survey elevations rather than a single minimum
# eave for a complex building. Fenestration between measured returns is an
# estimate, in particular on E157 where the foundation is exposed by grade.
func unfold(district,loader=null):
 d=district
 rng.seed=245875
 m.group="E157_Pilsudskiego"
 service()
 m.group="D827_Bernardynska"
 house()
 m.group="0755_Bernardynska"
 nave()
 if loader and loader.budget_spent():await loader.stage(90,"Zabudowa przy Piłsudskiego")
 utility()
 if loader:await loader.stage(90,"Skwer Szczepanika")
 load("res://v660/szczepanik.gd").new().install_campus(d)
 if loader:await loader.stage(90,"Dachy i gzymsy")
 await roof_details(loader)
 if loader and loader.budget_spent():await loader.stage(90,"Ukształtowanie obrzeży")
 skirt(true)
 skirt(false)
 cover_void()
 await skyline(loader)
 if loader and loader.budget_spent():await loader.stage(90,"Panorama miasta")
 var meshes=m.bake()
 for group in meshes:
  var item=MeshInstance3D.new()
  item.name=group
  item.mesh=meshes[group]
  d.add_child(item)
 print("TW_FORMS ",meshes.keys())

func line(x1,z1,x2,z2):
 var a=Vector3(x1,0.,z1)
 var b=Vector3(x2,0.,z2)
 L=a.distance_to(b)
 f=Transform3D(Basis(Vector3.UP,atan2(z1-z2,x2-x1)),a)

func service():
 for edge in [[74.3,-384.5,73.51,-366.24,6],[73.51,-366.24,79.39,-366.09,2],[98.16,-381.49,74.3,-384.5,8]]:
  line(edge[0],edge[1],edge[2],edge[3])
  var centre=L*.5
  var y=-1.756 if edge[4]!=8 else -1.584
  box(centre,y-.08,.078,L+.235,.181,.35,SLATE,3)
  box(centre,y-.318,.036,L+.09,.21,.214,ROCK)
  box(centre,-4.88,.036,L+.1,.194,.157,LIME)
  for j in edge[4]:
   var x=L*(j+.5)/edge[4]
   var p=pt(x,0.,0.)
   var lo=minf(d.height(p.x,p.z),-5.217)
   var shade=Color("c7baa5") if j%3!=2 else Color("968877")
   box(x,(lo+y)*.5-.171,.05,L/edge[4]-.006,y-lo+.31,.135,shade)
   box(x,(lo-4.81)*.5-.2,.09,L/edge[4],-4.81-lo+.4,.087,ASH)
   box(x,-4.83,.106,L/edge[4],.179,.191,ROCK)
   window(x,y-1.583,.156,1.732,1.177,ROCK,false)
   for s in S:box(x+s*.531,y-1.57,.304,.043,1.06,.051,IRON,3)
   if lo< -6.659:
    window(x,-5.859,.155,1.224,.757,ROCK,false)
    for k in 6:box(x+(k-2.5)*.198,-5.851,.337,.027,.75,.03,IRON,3)
   for s in S:box(x+s*(L/edge[4]*.5-.042),(y-4.84)*.5,.161,.081,-y+1.195,.089,ROCK)
  for x in [.235,L-.235]:
   beam(Vector3(x,y-.182,.267),Vector3(x,d.height(pt(x,0.,0.).x,pt(x,0.,0.).z)-.182,.267),.067,IRON,3)
   for k in 3:box(x,y-.412-1.427*k,.265,.181,.067,.165,SLATE,3)

func house():
 line(324.48,8.23,332.77,5.3)
 var ochre=Color("d2b793")
 var wide=L*.5
 box(wide,5.759,.016,L,4.104,.112,ochre)
 for x in [wide-L/3.,wide,wide+L/3.]:
  window(x,5.438,.101,1.179,1.937,LIME)
  box(x,4.023,.116,1.19,.347,.148,ROCK)
  box(x,4.028,.208,1.044,.24,.064,ochre)
  relief(x,4.031,.252,.078,ROCK)
 for s in S:
  var x=wide+s*(wide-.237)
  for j in 9:box(x,3.985+j*.395,.136,.396,.384,.168,ROCK)
  beam(Vector3(x,3.55,.272),Vector3(x,7.743,.272),.068,SLATE,3)
 for y in [3.69,7.261,7.46,7.687]:
  box(wide,y,.118,L+.13,.141,.232+(y-3.69)*.068,LIME)
 box(wide,7.862,.159,L+.309,.193,.515,SLATE,3)
 for k in 9:
  box((k+.5)*L/9.,7.14,.161,.216,.224,.251,LIME)

func nave():
 # Original survey 0755 lies on the north side of the current monastery
 # (0756). The low sacristy and the nave have independent roof ridges.
 line(346.96,10.57,340.84,13.3)
 chapel(2,7.89,3.62)
 line(361.09,2.63,346.87,8.65)
 chapel(4,8.71,2.68)
 line(368.099,-.34,361.09,2.63)
 box(L*.5,2.919,.108,L,.264,.307,LIME)
 for k in 4:
  var x=L*(k+.5)/4.
  box(x,2.75,.081,.152,.173,.207,ROCK)
 line(340.84,13.3,344.65,22.36)
 var half=L*.5
 var bone=Color("dfd5ba")
 for i in 48:
  var ratio=(i+.5)/48.
  var x=L*ratio
  var height=7.95+minf(x/5.42,(L-x)/4.39)*7.21
  box(x,(height+7.86)*.5,.025,L/48.+.001,maxf(.16,height-7.86),.114,bone)
 for s in S:
  var x=5.413
  var eave_x=.0 if s<0. else L
  beam(Vector3(eave_x,7.917,.147),Vector3(x,15.123,.147),.143,ROCK,1,6)
  beam(Vector3(eave_x,7.906,.153),Vector3(x,14.823,.153),.064,LIME,1,6)
 step_band(half,8.112,.125,L+.13,ROCK)
 # West elevation of the Church of the Exaltation of the Holy Cross.
 # A narrow recessed cross, framed quadrilateral below the apex and
 # small lantern behind it are visible from the west on Bernardynska.
 var niche=Color("b8ad96")
 box(5.41,10.034,.112,3.709,3.812,.179,niche)
 box(5.41,10.037,.214,3.31,3.47,.128,bone)
 for level in [8.263,11.767]:
  step_band(5.41,level,.31,3.81,ROCK)
 for s in S:
  var post=5.41+s*1.643
  box(post,10.047,.286,.228,3.48,.271,ROCK)
  box(post,10.047,.411,.149,3.48,.047,LIME)
  for y in [8.557,11.424]:
   box(post,y,.362,.377,.173,.331,LIME)
 box(5.41,9.744,.297,1.34,1.841,.082,niche)
 arc(5.41,10.643,.323,.69,.52,.094,LIME)
 arc(5.41,10.643,.284,.786,.605,.083,ROCK)
 for s in S:box(5.41+s*.703,9.72,.314,.161,1.87,.151,LIME)
 box(5.41,8.778,.349,1.96,.144,.339,ROCK)
 box(5.41,8.885,.404,1.788,.087,.313,LIME)
 box(5.41,9.856,.404,.119,1.796,.143,DARK)
 box(5.41,10.254,.408,.89,.113,.132,DARK)
 dot(5.41,10.253,.491,.064,GILD,.061,2)
 # The higher ridge behind the west pediment belongs to the main nave.
 # Surveyed change in ridge height coincides with the sacristy return.
 line(346.239,8.94,351.079,18.88)
 var crest=Vector3(349.52,17.314,14.88)
 var toe=Vector3(346.87,8.604,8.65)
 var slope=Vector3(347.73,10.884,10.63)
 var end=Vector3(351.079,10.884,18.88)
 var plane=m.layer(1)
 var face=f.basis*Vector3.BACK
 var n=face*.153
 var u=Vector3(347.73,8.094,10.63)
 var copper=Color("534b46")
 var ridge=Vector3(363.45,17.164,8.51)
 var lower=Vector3(361.09,8.764,2.63)
 var west=Vector3(342.94,15.123,18.3)
 var left=Vector3(340.84,7.954,13.3)
 var right=Vector3(344.65,9.724,22.36)
 var inward=Vector3(-.413,.42,-.879)
 plane.quad(toe+n,slope+n,crest+n,west+n,face,copper)
 plane.quad(toe+n,u+n,slope+n,slope+n,face,copper)
 plane.quad(toe+n,lower-n,lower+Vector3.UP*1.21,slope+n,Vector3.UP,copper)
 plane.quad(slope+n,lower+Vector3.UP*1.21,ridge,crest+n,Vector3.UP,copper)
 # Rejoin both ridges at their measured endpoints. Rolled seams run down
 # each slope with a small stand-off, so a moving camera cannot clip them.
 var rake=inward*.18
 # Street-facing lip of the west roof where the two different heights
 # of the eaves meet. Continue the standing seams all the way to it.
 var lip=Vector3(346.96,7.798,10.57)
 var far_edge=left+rake+Vector3.UP*.112
 var near_edge=lip+rake
 plane.quad(far_edge,near_edge,slope+rake,left+rake,inward,copper)
 plane.quad(near_edge,Vector3(346.23,5.274,8.92)+rake,toe+rake,slope+rake,inward,copper)
 m.tube(far_edge,near_edge,.097,SLATE,2,7,true)
 for i in range(1,17):
  var t=i*.0625
  m.tube(far_edge.lerp(near_edge,t),left.lerp(slope,t)+rake*1.1,.033,SLATE,2,6,true)
 plane.quad(west+rake,left+rake,slope+rake,crest+rake,inward,copper)
 plane.quad(west-rake,right-rake,end-rake,crest-rake,-inward,copper)
 for j in 17:
  var t=j*.0625
  m.tube(west.lerp(crest,t)+rake*1.1,left.lerp(slope,t)+rake*1.1,.035,SLATE,2,6,true)
 for j in 29:
  var t=j/28.
  m.tube(crest.lerp(ridge,t)+rake*1.5,slope.lerp(lower+Vector3.UP*1.21,t)+rake*1.5,.034,SLATE,2,6,true)
 m.tube(crest+n,ridge,.098,SLATE,2,8,true)
 m.tube(west+rake,crest+rake,.113,SLATE,2,8,true)
 m.tube(slope+n,crest+n,.112,copper,1,7,true)
 belfry(crest.lerp(ridge,.117))
 line(346.87,8.65,346.96,10.57)
 box(L*.5,5.86,.091,L,4.478,.209,bone)
 for y in [4.1,5.615,7.595,7.81]:box(L*.5,y,.215,L+.073,.163,.238,ROCK)
 window(L*.5,6.712,.263,.774,1.368,LIME,false)
 lower_nave()
 sacristy()

# GML west hip. Rebuild over the old low-poly terracotta skin with
# graphite standing seams, independently for each measured plane.
func sacristy():
 var a=Vector3(331.30,3.684,17.55)
 var b=Vector3(335.18,3.274,26.58)
 var c=Vector3(338.02,7.654,20.24)
 var g=Vector3(342.94,7.814,18.3)
 var t=Vector3(340.84,3.654,13.3)
 var e=Vector3(337.55,3.104,25.95)
 var h=Vector3(339.89,6.544,20.93)
 var j=Vector3(341.75,5.224,21.88)
 var k=Vector3(344.16,5.084,21.2)
 var q=Vector3(343.04,7.584,18.55)
 var mat=m.layer(1)
 var metal=Color("534d48")
 var lift=Vector3.UP*.152
 var w=Vector3(331.33,3.754,17.63)
 var z=Vector3(335.03,3.614,26.23)
 for r in [[a,w,c,c],[w,z,c,c],[w,c,g,t],[z,b,e,h],[z,h,c,c],[c,h,j,g],[g,j,k,q]]:
  mat.quad(r[0]+lift,r[1]+lift,r[2]+lift,r[3]+lift,Vector3.UP,metal)
 for edge in [[w,c],[c,z],[c,g],[w,t],[z,b],[h,e],[w,z],[z,e]]:
  m.tube(edge[0]+lift,edge[1]+lift,.083,SLATE,2,7,true)
 for r in [[w,z,c,c],[w,t,c,g]]:
  var width=r[0].distance_to(r[1])
  var bays=roundi(width/.47)
  for n in range(1,bays):
   var u=float(n)/bays
   var foot=r[0].lerp(r[1],u)
   var shoulder=r[2].lerp(r[3],u)
   if r[2]==r[3]:
    shoulder=foot.lerp(shoulder,1.-absf(u-.5)*1.58)
    var projection=(shoulder-foot).dot(z-w)/(z-w).length_squared()
    foot+=projection*(z-w)
   m.tube(foot+lift,shoulder+lift,.029,IRON,2,5,true)


func chapel(count,high,low):
 var centre=L*.5
 var gap=L/count
 var ivory=Color("e2d9be")
 box(centre,(high+low)*.5,.046,L,high-low,.142,ivory)
 for i in count:
  var x=(i+.5)*gap
  var y=high-2.32
  window(x,y,.151,.93,1.73,LIME,false)
  arc(x,y+.848,.174,.525,.431,.091,ROCK)
  box(x,y+1.055,.186,.47,.302,.172,ivory)
  for s in S:
   var edge=x+s*(gap*.5-.073)
   box(edge,(high+low)*.5,.169,.153,high-low,.234,ROCK)
   box(edge,high-.61,.215,.229,.173,.282,LIME)
   box(edge,low+.09,.17,.236,.361,.268,LIME)
 for y in [high-.523,high-.314,high-.17,low+.168]:
  box(centre,y,.164,L+.118,.142,.294,LIME)
 box(centre,high,.166,L+.07,.122,.416,SLATE,3)


# Distant massing, beyond the terrain barriers. Centres and widths estimated
# from the district plan, F68. Elevations and individual openings illustrative.
func skyline(loader=null):
 m.group="Beyond_Pilsudskiego"
 for row in [[-96.,-509.,21.,17.,3],[-62.,-499.,33.,29.,3],[-30.,-508.,27.,21.,3],[29.,-484.,15.,12.,2],[43.,-538.,13.,13.,3],[76.,-554.,24.,16.,3],[116.,-513.,25.,19.,3],[142.,-509.,21.,13.,4],[156.,-493.,18.,11.,3],[184.,-482.,28.,14.,3],[193.,-507.,28.,13.,2],[217.,-519.,14.,25.,3]]:
  if loader and loader.budget_spent():await loader.stage(90,"Dalsza zabudowa miasta")
  skyline_house(row,.057)
 # The second set of GH10 orthophoto controls overlaps the northern
 # border at u=211..965 and v=425. These silhouettes are outside the
 # physical district. Their levels and materials remain estimates.
 m.group="Beyond_Goldhammera"
 for row in [[197.,-472.,11.,17.,3],[222.,-463.,51.,17.,3],
             [225.,-491.,23.,13.,2],[275.,-478.,15.,20.,3],
             [278.,-511.,17.,24.,3],[281.,-538.,17.,15.,3],
             [305.,-479.,14.,21.,4],[308.,-507.,15.,24.,4],
             [312.,-533.,15.,22.,4],[349.,-494.,14.,20.,5],
             [366.,-463.,41.,17.,5],[400.,-476.,17.,33.,5],
             [449.,-471.,24.,31.,4],[471.,-485.,14.,21.,4],
             [476.,-523.,31.,15.,4],[378.,-556.,42.,19.,4],
             [379.,-585.,32.,18.,4],[491.,-489.,15.,16.,3],
             [514.,-472.,16.,14.,3],[536.,-493.,18.,16.,3]]:
  if loader and loader.budget_spent():await loader.stage(90,"Dalsza zabudowa miasta")
  skyline_house(row,-.082)
 # Further west, the treeline ends at the rear courtyards. Retain the
 # two through-street sightlines up to the edge of the survey.
 m.group="Beyond_Courts"
 for row in [[132.,-471.,24.,16.,3],[152.,-466.,15.,12.,3],[167.,-492.,17.,13.,3],
             [238.,-541.,21.,17.,3],[230.,-579.,44.,18.,4],
             [288.,-584.,26.,15.,3],[319.,-584.,38.,13.,4],
             [399.,-607.,65.,15.,3],[413.,-581.,37.,19.,2],
             [392.,-520.,26.,21.,4],[420.,-510.,16.,21.,4]]:
  if loader and loader.budget_spent():await loader.stage(90,"Dalsza zabudowa miasta")
  skyline_house(row,.044)
 m.group="Beyond_Lwowska"
 for row in [[711.,-177.8,11.,12.,3],[716.,-207.5,17.,14.,3],[733.,-214.,13.,13.,4],
             [755.,-218.,24.,16.,3],[793.,-233.,24.,19.,3],[814.,-211.,24.,14.,3],
             [837.,-222.,19.,16.,4],[848.,-201.,17.,16.,3],[852.,-238.,14.,12.,4],
             [743.,-72.,23.,17.,4],[721.,-122.,21.,12.,3],[736.,-144.,21.,17.,3],[731.,-165.,12.,12.,2],[779.,-168.,31.,15.,3],[733.,-239.,29.,15.,4],[765.,-247.,14.,12.,4],[774.,-277.,28.,13.,4],[732.,-292.,15.,11.,3],[743.,-316.,25.,13.,4]]:
  if loader and loader.budget_spent():await loader.stage(90,"Dalsza zabudowa miasta")
  skyline_house(row,-1.785)
 extension_trim()

func skyline_house(row,angle):
 var x=row[0]
 var z=row[1]
 var w=row[2]
 var dep=row[3]
 var y=d.height(x,z)+1.62
 f=Transform3D(Basis(Vector3.UP,angle+rng.randf_range(-.119,.124)),Vector3(x,y,z))
 var eave=row[4]*3.26+.26
 var pitch=minf(dep*.32,w*.22)
 var hue=Color(["bda98f","cead9a","bda690","beaa8a","c3bfab","afab98"][rng.randi()%6])
 var shade=Color(["755349","725c59","72594b","887266","514f4a"][rng.randi()%5])
 box(0.,eave*.5-5.,0.,w,eave+10.,dep,hue)
 box(0.,eave-.148,0.,w+.318,.301,dep+.331,LIME)
 box(0.,.047,0.,w+.1,.82,dep+.105,ROCK)
 for sign0 in S:
  var h=Vector2(pitch,dep*.5).length()
  roof_slope(Vector3(0.,eave+pitch*.5,sign0*dep*.25),Vector3(w+.6,.217,h+.291),atan2(pitch,dep*.5)*sign0,shade)
  if sign0<0.:continue
  for i in 12:
   var ht=(i+.5)*pitch/12.
   box(0.,eave+ht,-.002,w-.081,pitch/12.+.031,maxf(.056,(1.-ht/pitch)*dep-.907),hue)
 box(-w*.26,eave+pitch*.676,dep*.123,1.14,pitch*.78,.951,BRICK)
 box(-w*.26,eave+pitch*1.07,dep*.123,1.27,.214,1.034,ROCK)
 var origin=f
 for j in [0,-1,1]:
  f=origin*Transform3D(Basis(Vector3.UP,PI*.5*j),Vector3.ZERO)
  var size=w if j==0 else dep
  var face=(dep if j==0 else w)*.5
  var n=floori(size/3.)
  for a in n:
   for b in row[4]:
    var tint=Color("ad845e") if rng.randf()<.17 else Color("423e3d")
    var u=((a+.5)/n-.5)*size
    var v=b*3.26+1.83
    box(u,v,face+.041,1.48,1.839,.162,LIME)
    box(u,v,face+.139,1.31,1.733,.1,tint)
    box(u,v,face+.194,.093,1.697,.057,ROCK)
    box(u,v+.319,face+.199,1.284,.095,.073,ROCK)
    box(u,v-.902,face+.18,1.617,.137,.31,ROCK)

func roof_slope(at,size,pitch,c):
 var previous=f
 f=f*Transform3D(Basis(Vector3.RIGHT,pitch),at)
 box(0.,0.,0.,size.x,size.y,size.z,c)
 f=previous

# GML ID-1263-289CB8DD-D9C6-049C-E053-CC2BA8C00B14. Relocate a
# vertically misregistered 3.98 m building from the floor elevation 207.59
# to the local public grade. Joints and all four roof planes are surveyed.
# The doors, vents, barred windows, services and paint are estimates.
func utility():
 m.group="D9C6_Utility"
 var ring=[[52.02,-430.99],[58.13,-430.56],[58.62,-435.90],[52.72,-436.37]]
 var verts=[[52.02,-430.99,3.91],[58.13,-430.56,3.98],
  [58.28,-432.17,3.93],[52.23,-432.64,3.86],
  [58.36,-433.08,3.98],[52.37,-433.68,3.91],
  [58.37,-433.19,3.94],[52.38,-433.77,3.88],
  [58.62,-435.9,3.98],[52.72,-436.37,3.91]]
 preload("res://v660/rebase.gd").trim(d,[[["D9C6"],[["Roof",verts]]]])
 var base=d.height(55,-433)
 var y=base+3.98
 var low=base-.496
 var roof=m.layer(1)
 for face in [[1,2,3,0],[2,4,5,3],[7,5,4,6],[9,7,6,8]]:
  var q=[]
  for t in face:
   var p=verts[t]
   q.append(Vector3(p[0],base+p[2],p[1]))
  roof.quad(q[0],q[1],q[2],q[3],Vector3.UP,SLATE)
 for i in 4:
  var a=ring[i]
  var b=ring[(i+1)%4]
  line(a[0],a[1],b[0],b[1])
  box(L*.5,(y+low)*.5-.103,-.057,L+.094,y-low-.204,.172,Color("cbb793"))
  for j in 3:
   box(L*.5,y-.304+j*.116,.018,L+.084+.062*j,.117,.253+j*.096,ROCK if j<2 else SLATE)
  for j in 4:
   box(L*.5,low+j*.242,.065,L,.234,.119,Color("998778") if j%2 else Color("968475"))
  for sign0 in S:
   var x=L*.5+sign0*L*.277
   if i==0 and sign0<0.:continue
   if i<2 or i==3:
    window(x,base+2.251,.128,1.129,1.039,LIME,false)
    for k in 6:box(x+(k-2.5)*.167,base+2.229,.321,.032,1.048,.033,IRON,2)
   else:
    box(x,base+2.078,.12,1.251,1.96,.171,SLATE)
    for k in 13:box(x,base+1.251+.133*k,.239,1.145,.097,.08,ROCK)
   beam(Vector3(x,base+.5,.123),Vector3(x,base+1.111,.123),.038,IRON,2)
  if i==0:
   var dx=L*.339
   box(dx,base+1.28,.092,2.116,2.602,.171,ROCK)
   box(dx,base+1.205,.196,1.908,2.429,.114,SLATE)
   for k in 8:box(dx+(k-3.5)*.224,base+1.288,.265,.213,2.144,.043,IRON)
   box(dx,base+2.683,.338,2.357,.101,.676,SLATE,2)
   box(dx,base+1.447,.323,.217,.063,.149,ROCK)
   box(dx,base+.048,.19,2.213,.103,.771,ROCK)
   box(4.414,base+1.031,.118,.709,.862,.166,ASH)
   box(4.414,base+1.031,.211,.61,.785,.072,ROCK)
   for j in 5:box(4.414,base+1.111+j*.046,.266,.432,.023,.028,SLATE)
   var pos=pt(L*.5,(low+y)*.5,-2.62)
   var body=d.barrier(pos,Vector3(L,y-low,5.33))
   body.name="Lot_D9C6"
   body.rotation.y=f.basis.get_euler().y
  beam(Vector3(.223,low,.154),Vector3(.223,y-.128,.154),.062,SLATE,2)
  for n in 3:box(.223,base+.71+n*1.257,.16,.156,.064,.148,IRON,2)
 print("TW_UTILITY D9C6 y=",base," eaves=",y)

func skirt(north):
 # Surface beyond the public perimeter with the same edge samples, grade
 # and seasonal material. These unreachable slopes carry no collision.
 var width=776 if north else 376
 var pts=PackedVector3Array()
 var uv=PackedVector2Array()
 var norms=PackedVector3Array()
 var indices=PackedInt32Array()
 for j in 12:
  for i in width:
   var x=-211+i if north else 703+j*16
   var z=-450-j*16 if north else -362+i
   var h=d.height(x,z)
   var rise=sin(minf(j*.274,1.571))*(1.87+.381*sin(i*.038)+.183*cos(i*.197))
   pts.append(Vector3(x,h+rise,z))
   var lane=3.5-absf(x-75.-j*1.71) if north else 4.65-absf(z+189.+j*3.94)
   uv.append(Vector2(lane,1.))
   norms.append(Vector3.UP)
   if i*j==0:continue
   var k=j*width+i
   indices.append_array(PackedInt32Array([k-width-1,k,k-width,k-width-1,k-1,k]))
 var arrays=[]
 arrays.resize(Mesh.ARRAY_MAX)
 arrays[Mesh.ARRAY_VERTEX]=pts
 arrays[Mesh.ARRAY_NORMAL]=norms
 arrays[Mesh.ARRAY_TEX_UV]=uv
 arrays[Mesh.ARRAY_INDEX]=indices
 var mesh=ArrayMesh.new()
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 mesh.surface_set_material(0,d.mat)
 var strip=MeshInstance3D.new()
 strip.name="NorthTerrain" if north else "EastTerrain"
 strip.mesh=mesh
 strip.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 d.add_child(strip)

# Reuse the same boundary material and keep it outside our two surveyed
# seam lines. The old horizon backdrop otherwise floats above the new grade.
func cover_void():
 var world=d.get_parent()
 for node in world.get_node("Krakowska").find_children("terrain650_*","MeshInstance3D",true,false):
  var distant=node.material_override
  if not distant is ShaderMaterial:continue
  var shader=distant.shader
  if not shader or not shader.code.contains("world_xz.y>-449.8"):continue
  shader.code=shader.code.replace("ALBEDO=vec3(.31,.35,.37);","""
 if(world_xz.x>-210.9 && world_xz.x<563.9 && world_xz.y>-625.9 && world_xz.y< -449.79)discard;
 if(world_xz.x>702.89 && world_xz.x<878.9 && world_xz.y> -361.9 && world_xz.y<12.9)discard;
 ALBEDO=vec3(.31,.35,.37);""")
  print("TW_SKIRT_MATCH ",node.name)
  break

# Octagonal zinc lantern. The aerial projection constrains the axis, while
# the shape and proportions follow the street photograph from the west.
func belfry(p):
 var metal=Color("444342")
 var cap=Color("5f564e")
 var top=Vector3.UP
 var shell=m.layer(2)
 var shape=[[-3.,.744],[-1.88,.96],[-.208,.96],[-.066,1.114],[.032,1.184],[.129,1.07]]
 var hat=[[1.35,1.048],[1.441,1.114],[1.581,1.258],[1.767,.986],[2.012,.735],[2.362,.551],[2.985,.322],[3.64,.177],[3.818,.096]]
 for k in 8:
  var a=k*TAU/8.+.16
  var b=a+TAU/8.
  var u=Vector3(cos(a),0.,sin(a))
  var v=Vector3(cos(b),0.,sin(b))
  for profile0 in [shape,hat]:
   for i in range(1,profile0.size()):
    var q=profile0[i-1]
    var r=profile0[i]
    var y=p+top*q[0]
    var z=p+top*r[0]
    shell.quad(y+u*q[1],y+v*q[1],z+v*r[1],z+u*r[1],u+v,metal if k%2 else cap)
    m.tube(y+u*q[1],z+u*r[1],.028,SLATE,2,6,true)
  m.tube(p+u*.927,p+u*.927+top*1.503,.127,metal,2,6,true)
  m.tube(p+u*.928+top*.876,p+v*.93+top*1.424,.041,SLATE,2,5,true)
  m.tube(p+v*.928+top*.876,p+u*.93+top*1.424,.041,SLATE,2,5,true)
  shell.quad(p+u*.25,p+v*.25,p+v*.178+top*.87,p+u*.178+top*.87,v+u,Color("584027"))
 m.tube(p+top*3.556,p+top*4.85,.039,IRON,2,7,true)
 m.tube(p+top*3.81,p+top*4.021,.151,GILD,2,11,true)
 m.tube(p+top*4.456+Vector3(-.13,0.,-.319),p+top*4.456+Vector3(.13,0.,.319),.04,IRON,2,7,true)

func lower_nave():
 var lime=Color("d4c8ae")
 var stone=Color("998875")
 var paint=Color("bfb59c")
 for row in [[346.96,10.57,340.84,13.3,3.72],[340.84,13.3,331.30,17.55,3.687],
             [331.3,17.55,335.18,26.58,3.647],[361.09,2.63,346.87,8.65,3.131],
             [368.099,-.34,361.09,2.63,2.994],[346.23,8.92,346.96,10.57,3.36]]:
  line(row[0],row[1],row[2],row[3])
  var top=row[4]
  var w=L*.5
  var bay=mini(24,ceili(L/.63))
  box(w,(top-4.817)*.5,.074,L,top+4.817,.125,lime)
  step_band(w,top-.172,.127,L+.169,ROCK)
  box(w,top-.063,.212,L+.331,.106,.375,SLATE,2)
  for i in bay:
   var x=L*(i+.5)/bay
   var pos=pt(x,0.,.254)
   var grade=d.height(pos.x,pos.z)
   box(x,grade-.246,.148,L/bay,1.373,.131,stone)
   box(x,grade+.428,.159,L/bay,.148,.176,ROCK)
   if i%2:box(x,grade+.174,.224,L/bay-.016,.274,.023,stone.darkened(.115))
  for sign0 in S:
   var x=w+sign0*(w-.182)
   box(x,(top-4.03)*.5,.168,.303,top+3.683,.186,paint)
   beam(Vector3(x,top-.221,.326),Vector3(x,-3.124,.326),.066,SLATE,2)
   for i in 3:box(x,top-1.621*i-.846,.323,.186,.073,.165,IRON,2)
  if row[0]==331.3:
   for x in [2.148,7.712]:
    window(x,1.092,.236,1.291,1.919,ROCK)
    for k in 7:box(x+.158*(k-3),1.102,.467,.029,1.892,.027,DARK,2)
    for k in 3:box(x,1.102+.625*(k-1),.473,1.139,.034,.033,DARK,2)
  elif row[0]==340.84:
   window(3.355,1.311,.242,.991,1.428,ROCK,false)
   box(w+.971,.62,.208,1.175,1.127,.211,stone)
   box(w+.971,.62,.333,1.047,1.011,.092,ROCK)
   for k in 5:box(w+.971,.912-.116*k,.39,.741,.061,.041,ASH)
  elif row[0]==361.09:
   for i in 4:
    var x=L*(i+.5)/4.
    box(x,1.432,.158,.908,2.839,.184,paint)
    box(x,1.432,.259,.612,2.891,.139,ROCK)
    box(x,2.714,.318,.872,.181,.304,LIME)
    box(x,.087,.318,.793,.186,.281,stone)
    if i%2:
     var offset=1.764 if i==1 else -1.636
     window(x+offset,1.136,.219,.774,1.089,ROCK,false)
  elif row[0]==368.099:
   for i in 2:window((i+.5)*w,1.315,.166,.927,1.128,ROCK,false)
  elif row[0]==346.96:
   var pos=pt(w,0.,.193)
   var y=d.height(pos.x,pos.z)
   box(w,y+1.5,.234,1.966,3.213,.338,ROCK)
   box(w,y+1.36,.404,1.623,2.833,.097,WOOD)
   for k in 12:box(w+(k-5.5)*.136,y+1.395,.491,.112,2.734,.052,DARK)
   for i in S:box(w+i*.088,y+1.257,.536,.053,.364,.067,GILD,2)
   step_band(w,y+3.033,.442,2.29,LIME)

# Extra details sampled on the original gable and roof plane. This shares
# the longest-edge convention of eastern.gd, even for an L-shaped parcel.
static func party(id,i):
 return i in {"twGH01":[0,1,2],"twGH02":[0,1,2],"twGH03":[0,2,3,4],"twGH04":[0,2],"twGH05":[2],
              "twLE01":[2,3],"twLE02":[0,2],"twLE03":[0,3],"twLE04":[1,3],
              "twLE05":[0,3],"twLE09":[2],"twLE10":[0],"twLE11":[2],"twLE12":[0]}.get(id,[])

func roof_details(loader=null):
 var rows=JSON.parse_string(FileAccess.get_file_as_string("res://v660/eastern.json"))
 for row in rows:
  var id=row[0]
  if id in ["twGH01","twGH02"]:continue
  if loader and loader.budget_spent():await loader.stage(90,"Dachy i gzymsy")
  if not (id.begins_with("twLE") or id.begins_with("twGH") or id.begins_with("twSZ") and int(id.substr(4))>=56):continue
  m.group="Fascia_"+id
  var ring=PackedVector2Array()
  var grades=[]
  var longest=0.
  var n=Vector2.ZERO
  var area=0.
  for i in row[1].size():
   var p=Vector2(row[1][i][0],row[1][i][1])
   var q=Vector2(row[1][i-1][0],row[1][i-1][1])
   ring.append(p)
   grades.append(d.height(p.x,p.y))
   area+=q.cross(p)
   if p.distance_to(q)>longest:
    n=(p-q).normalized().orthogonal()
    longest=p.distance_to(q)
  grades.sort()
  var bounds=[]
  for p in ring:bounds.append(n.dot(p))
  var half=(bounds.max()-bounds.min())*.5
  var ridge=(bounds.min()+bounds.max())*.5
  var eave=grades[grades.size()/2]+row[3]
  var pitch=(row[4]-row[3])/maxf(half,.5)
  var style=int(id.substr(4))
  var material=Color("726456") if style%3==0 else Color("4c5352")
  var siding=Color(row[9]).darkened(.112)
  var tower=false
  for i in ring.size():
   if party(id,i):continue
   var a=ring[i-1]
   var b=ring[i]
   var axis=(b-a).normalized()
   var front=axis.orthogonal()*signf(area)
   var poly=[a]
   if (n.dot(a)-ridge)*(n.dot(b)-ridge)<0.:
    poly.append(a.lerp(b,(ridge-n.dot(a))/n.dot(b-a)))
   poly.append(b)
   if poly.size()==3 and a.distance_to(b)>5.21:
    var centre=poly[1]
    var off=Vector3(front.x,0.,front.y)
    var c=Vector3(centre.x,eave+(row[4]-row[3])*.433,centre.y)
    var u=Vector3(front.y,0.,-front.x)
    f=Transform3D(Basis(Vector3.UP,atan2(front.x,front.y)),c)
    if style%3==0:
     dot(0.,0.,.04,.569,ROCK,.156)
     dot(0.,0.,.139,.429,DARK,.08)
     arc(0.,0.,.217,.491,.491,.062,LIME,0.,TAU)
     box(0.,0.,.231,.059,.864,.054,ROCK)
     box(0.,0.,.231,.864,.059,.054,ROCK)
    else:
     var count=1 if style%2 else 2
     for k in count:
      var x=(k-(count-1)*.5)*1.13
      window(x,.0,.117,.586,.831,LIME,false)
      if style%4==1:
       for j in 8:box(x,(j-3.5)*.084,.303,.547,.049,.044,material)
    if not tower:
     var smoke=c-off*minf(4.17,longest*.277)+u*1.263
     if Geometry2D.is_point_in_polygon(Vector2(smoke.x,smoke.z),ring):
      smoke.y=eave+row[4]-row[3]
      f.origin=smoke
      box(0.,-.64,0.,.851,2.964,.751,BRICK)
      for j in 8:box(.0,j*.113-.046,.0,.863,.016,.765,siding)
      box(.0,.892,.0,1.016,.138,.872,material)
      for s in S:beam(Vector3(s*.207,.956,.0),Vector3(s*.207,1.255,.0),.139,SLATE,2)
      tower=true
   for j in range(1,poly.size()):
    var u=poly[j-1]
    var v=poly[j]
    var y1=eave+pitch*maxf(0.,half-absf(n.dot(u)-ridge))
    var y2=eave+pitch*maxf(0.,half-absf(n.dot(v)-ridge))
    var p=Vector3(u.x,y1,u.y)
    var q=Vector3(v.x,y2,v.y)
    if p.distance_to(q)<.16:continue
    var lip=Vector3(front.x,0.,front.y)*.112
    m.tube(p+lip,q+lip,.132,material,2,7,true)
    m.tube(p+lip-Vector3.UP*.163,q+lip-Vector3.UP*.163,.057,ROCK,1,7,true)
    if minf(y1,y2)>eave+1.6:
     for k in floori(u.distance_to(v)/1.1):
      var where=p.lerp(q,(k+.5)/floori(u.distance_to(v)/1.1))
      m.tube(where+lip-Vector3.UP*.168,where+lip-Vector3.UP*.495,.091,siding,1,5,true)

# Secondary joinery and individual reveals on P6 and P7. The old frame
# geometry remains the backing to keep all entrances in their original bay.
static func detail(d0,id,base,front,axis,w,h,yaw,entry,floor_no,slot):
 var code=int(id.substr(4))
 var tone=Color(["83593c","5d6260","585b42","8b553d","756c5a","58565b"][code%6])
 var limestone=Color("e0d4c2")
 if entry:
  var panel=base+front*.389
  # Each doorway gets a shallow sill on the paved paths. Keep the
  # threshold flush with the walking surface, including sloping streets.
  var threshold=base-Vector3.UP*h*.5
  d0.box(threshold+front*.532+Vector3.UP*.044,Vector3(w+.387,.126,.583),d0.plaster,yaw,Color("968875"))
  var trim=d0.trim
  var glass=d0.panes[int((code+slot)%4==0)]
  var frame=d0.plaster
  var metal=d0.metal
  var top=Vector3.UP
  d0.box(panel,Vector3(w+.076,h+.099,.162),frame,yaw,tone.darkened(.24))
  for s in [-1,1]:
   var u=panel+axis*w*.233*s+front*.088
   var clear=(code%3)*.131+.292
   d0.box(u+top*h*(.41-clear*.5),Vector3(w*.389,h*clear,.049),glass,yaw)
   d0.box(u-top*h*(.065+clear*.5),Vector3(w*.384,h*(.78-clear),.036),frame,yaw,tone)
   if code%2==1:
    d0.box(u+top*h*(.41-clear*.5)+front*.033,Vector3(.034,h*clear,.043),frame,yaw,tone)
   d0.box(panel+axis*w*.071*s+front*.151-top*.093,Vector3(.053,.302,.058),trim,yaw)
   d0.box(panel+axis*s*(w*.5+.083)-front*.052,Vector3(.19,h+.068,.271),frame,yaw,limestone)
   for k in 6:
    d0.box(panel+axis*s*(w*.5+.094)+top*(k-2.5)*h/6.+front*.106,Vector3(.244,h/6.-.026,.061),frame,yaw,limestone.darkened(k*.012))
  d0.box(panel-top*h*.471+front*.084,Vector3(w*.926,.091,.088),metal,yaw)
  d0.box(panel+top*(h*.5+.105),Vector3(w+.424,.121,.378),frame,yaw,limestone)
  if code%3==0 or code%3==2:
   d0.box(panel+top*(h*.5+.286)+front*.252,Vector3(w+.652,.083,.814),metal,yaw,Color.WHITE,.148)
   for s in [-1,1]:
    d0.box(panel+top*(h*.5+.089)+axis*(w*.5+.132)*s+front*.236,Vector3(.044,.067,.562),metal,yaw,Color.WHITE,-.591)
  else:
   d0.box(panel+top*(h*.5+.186),Vector3(w+.598,.083,.449),metal,yaw)
  if code%2:
   d0.box(panel+top*(h*.5+.331),Vector3(.31,.344,.319),frame,yaw,limestone)
 elif floor_no==0:
  if code%3!=1:
   d0.box(base+front*.25+Vector3.UP*h*.538,Vector3(w+.32,.106,.266),d0.plaster,yaw,limestone)
  if code%4==2:
   for j in 7:d0.box(base+axis*(j-3)*w*.137+front*.321,Vector3(.027,h+.026,.029),d0.metal,yaw)
  if slot%2==(code%2):
   d0.box(base-Vector3.UP*(h*.5+.193)+front*.338,Vector3(w*.891,.176,.296),d0.plaster,yaw,tone)
   d0.box(base-Vector3.UP*(h*.5+.086)+front*.338,Vector3(w*.928,.065,.331),d0.plaster,yaw,tone.lightened(.168))

# Continue the northern sidewalks to the city limit. The road intersections
# use the same surveyed axes as paving.gdshader. Leave the actual openings clear.
func curb_level(x,z):
 var p=Vector3(x,0.,z)
 if z>=-450.:
  p.y=preload("res://v660/promenade.gd").floor_sample(d,p)
 else:
  var f0=floori(x)
  var j=(-z-450.)*.0625
  var j0=floori(j)
  for s in 2:
   var i=f0+s+211
   var h=d.height(f0+s,-450.)
   var rise=lerpf(sin(minf(j0*.274,1.571)),sin(minf((j0+1)*.274,1.571)),j-j0)*(1.87+.381*sin(i*.038)+.183*cos(i*.197))
   p.y+=(h+rise)*((x-f0) if s else (1.-x+f0))
 return p

func basalt(a,b):
 var v=b-a
 var segments=ceili(v.length()/1.063)
 for k in segments:
  var p=a.lerp(b,k/float(segments))
  var q=a.lerp(b,(k+1.)/segments)
  var u=curb_level(p.x,p.y)
  var w=curb_level(q.x,q.y)
  var diff=w-u
  var yaw=atan2(-diff.z,diff.x)
  var pitch=atan2(diff.y,Vector2(diff.x,diff.z).length())
  f=Transform3D(Basis(Vector3.UP,yaw)*Basis(Vector3.BACK,pitch),(w+u)*.5)
  var tone=Color("908779").darkened((k*7%11)*.016)
  box(0.,-.032,.0,diff.length()-.009,.202,.176,tone)
  box(0.,.016,.134,diff.length()-.005,.048,.118,Color("69635a"))
  box(0.,.03,-.104,diff.length()-.012,.067,.069,Color("776e64"))

func extension_trim():
 m.group="NorthCurbs"
 # Corner lines are broken around both avenues.
 for s in S:
  for edge in [[-400.12,-407.88],[-416.43,-495.]]:
   var p=edge[0]
   var q=edge[1]
   basalt(Vector2(252.868-.062*(p+412.019)+3.115*s,p),Vector2(252.868-.062*(q+412.019)+3.115*s,q))
  for edge in [[-400.12,-403.53],[-411.98,-495.]]:
   var p=edge[0]
   var q=edge[1]
   basalt(Vector2(315.622-.194*(p+407.628)+3.636*s,p),Vector2(315.622-.194*(q+407.628)+3.636*s,q))
  for edge in [[201.,248.93],[256.879,310.72],[320.36,372.]]:
   var p=edge[0]
   var q=edge[1]
   basalt(Vector2(p,-410.26+.056*(p-270.)+3.717*s),Vector2(q,-410.26+.056*(q-270.)+3.717*s))
 # Continue the view beyond the simulated terrain with subdued distant ridges.
 # This horizon remains outside the world barrier and has no collision.
 m.group="DistantSlope"
 for layer0 in 3:
  var last=Vector3.ZERO
  for i in 121:
   var x=-160.+i*7.5
   var z=-663.-layer0*51.-8.*cos(.37*i)
   var h=7.6+layer0*6.2+3.43*sin(x*.053+layer0)+1.2*sin(x*.113-layer0)+.73*sin(i*.914)
   var point=Vector3(x,h,z)
   if i:
    var shade=Color("717d70").lerp(Color("acb8b8"),layer0*.32)
    m.layer(1).quad(last,point,Vector3(x,-18.,z),Vector3(last.x,-18.,last.z),Vector3.BACK,shade)
   last=point
