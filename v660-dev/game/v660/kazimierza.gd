extends "res://v660/switezianka.gd"

# Street order as seen from the monument. The return at number 5 is
# a separate elevation. Heights refer to the imported approach meshes.
const OAK_C=Color("453834")
const STONE_C=Color("b79680")
const ROSE_C=Color("b48898")
const PANEL_C=Color("78483e")

func streets(district):
 d=district
 rng.seed=1640
 var removed={}
 for number in [3,4,5]:
  address=number
  m.group="Kazimierza_"+str(number)
  match number:
   3:
    plane(Vector2(139.785,-26.108),Vector2(125.165,-28.368))
    grades[m.group]=3.757
    removed["D88E"]=retire("A528 Plac Kazimierza Wielkiego 3",8.09,9.42)
    kantor()
   4:
    plane(Vector2(125.165,-28.368),Vector2(103.765,-31.778))
    grades[m.group]=2.61
    removed["D88C"]=retire("A493 Plac Kazimierza Wielkiego 4",7.39,13.61)
    bella()
   5:
    grades[m.group]=2.691
    plane(Vector2(103.765,-31.778),Vector2(99.925,-34.788))
    palace(true)
    plane(Vector2(99.925,-34.788),Vector2(93.275,-46.738))
    palace(false)
 address=3
 m.group="Kazimierza_3a_D88F"
 grades[m.group]=4.716
 plane(Vector2(158.255,-23.018),Vector2(139.785,-26.108))
 three_a()
 cathedral_three()
 cathedral_two()
 cathedral_four()
 install_fronts()
 print("TW660 square balconies ",JSON.stringify(removed))

# Katedralna 3 facing the monument. The lower joinery is partially
# obscured by vehicles in the municipal photograph of the square.
func cathedral_three():
 address=3
 m.group="Katedralna_3_D772"
 grades[m.group]=3.79
 plane(Vector2(107.475,-74.168),Vector2(123.105,-82.458))
 var corn=18.316
 var stucco=Color("f1d370")
 var brass=Color("bf943e")
 var plaster=Color("fff1d2")
 var wood=Color("423331")
 wall(corn,8.468,stucco,Color("d9b752"),.372,true)
 box(L*.5,3.713,.461,L,1.598,.168,Color("918272"))
 d.barrier(pt(L*.5,3.713,.461),Vector3(L,1.598,.168)).basis=f.basis
 for u in [.006,.17,.337,.501,.665,.831,.992]:
  var x=clampf(L*u,.162,L-.162)
  box(x,13.153,.468,.321,9.33,.115,plaster)
  box(x,17.832,.514,.454,.164,.254,plaster)
 for j in 43:
  box((j+.5)*L/43.,17.957,.59,.208,.185,.218,plaster)
 step_band(L*.5,18.188,.571,L,plaster)
 for j in 6:
  var x=L*(.086+j*.166)
  plain_sash(x,10.532,1.396,2.565,wood,.587)
  plain_sash(x,15.567,1.392,2.399,wood,.587)
  for s in S:box(x+s*.791,15.565,.565,.182,2.794,.145,plaster)
  for s in S:box(x,15.565+s*1.299,.565,1.713,.195,.145,plaster)
  box(x,13.031,.488,.978,.978,.107,brass,1,PI*.25)
  box(x,13.084,.536,.914,.914,.071,Color("fbe29a"),1,PI*.25)
  if j==0:
   bay(x,7.208,2.325)
   for k in 2:box(x+(k-.5)*.775,5.795,.752,.059,2.777,.077,wood)
   var blue=Color("365781")
   # Shallow, elliptical fascia across the left shop.
   for i in 32:
    var t=(i-15.5)/16.
    var rise=.644*sqrt(1.-t*t)
    box(x+t*1.181,7.183+.5*rise,.644,.079,rise+.016,.081,plaster)
   arc(x,7.183,.699,1.181,.647,.044,blue)
   box(x,7.238,.722,2.384,.126,.091,blue)
   box(x,7.471,.707,1.086,.092,.057,blue)
   display_light(x,6.574,1.115,3.289,.517)
  elif j==4:
   portal(x,1.327,7.491,.146,1,wood,false,.579,true)
  else:
   var y=level(x)+.651
   plain_sash(x,(7.426+y)*.5,1.247,7.426-y,wood,.609)
   grill(x,y,.778,1.216,7.393-y)
 for x in [.167,L-.357]:downpipe(x,corn)
 print("TW660 Katedralna 3 ",JSON.stringify([L,corn,level(.6),level(L-.6)]))
 # The eave follows the surveyed rear edge, but the imported plaster
 # stops up to 1.244 m short at its south end. Tie the wall and its
 # collision to the eave and close the short triangular return.
 plane(Vector2(114.135,-98.288),Vector2(111.845,-108.058))
 var rear=Color("dfce9f")
 var rear_y=(3.711+18.305)*.5
 var rise=18.305-3.711
 box(.5*L,rear_y,-.079,L,rise,.174,rear)
 d.barrier(pt(.5*L,rear_y,-.079),Vector3(L,rise,.174)).basis=f.basis
 box(.5*L,4.007,.019,L,1.84,.098,STONE_C)
 box(.5*L,18.212,.032,L,.177,.122,TRIM)
 box(.068,rear_y,-.646,.136,rise,1.292,rear)
 d.barrier(pt(.068,rear_y,-.646),Vector3(.136,rise,1.292)).basis=f.basis


# Two visible elevations of the same parcel, on different grades.
# The seven street axes follow A736. The reference from the square shows
# five upper axes with a paired balcony on the middle three.
func cathedral_two():
 address=2
 m.group="Katedralna_2_D88A"
 grades[m.group]=5.54
 plane(Vector2(154.425,-89.738),Vector2(131.945,-75.448))
 var tone=Color("f2d794")
 var buff=Color("e8bc69")
 var base=Color("aa6047")
 var height=21.687
 # Back the new stone plinth up to the older wall, recessed by 14-29 cm.
 box(.5*L,7.631,-.119,L,5.767,.361,base)
 d.barrier(pt(.5*L,7.631,-.119),Vector3(L,5.767,.361)).basis=f.basis
 wall(height,10.538,tone,buff,.127,true)
 step_band(.5*L,15.731,.272,L,TRIM)
 for j in 9:box(.5*L,10.056-.412*j,.224,L,.026,.031,Color("be864b"))
 for i in 48:
  var x=L*(i+.5)/48.
  var floor_y=level(x)
  box(x,floor_y-.036,.233,L/48.+.001,1.496,.153,base)
 var axes=[1.612,5.355,9.089,12.962,16.843,20.72,24.87]
 for i in 7:
  var x=axes[i]
  var doorway=i==2 or i==5
  arched_bay(x,8.809,1.714 if doorway else 1.959,.383,doorway)
  for j in 2:
   var y=13.247+j*5.438
   plain_sash(x,y,1.748,2.833,OAK_C,.355)
   step_band(x,y+1.764,.369,2.313,TRIM)
   box(x,y-1.812,.291,2.184,.588,.138,BUFF)
   for s in S:box(x+s*.943,y-1.812,.396,.188,.603,.126,TRIM)
   arc(x,y-1.832,.388,.196,.204,.039,TRIM,0.,TAU)
   if (i==2 or i==3) and j==0:
    for s in S:box(x+s*1.231,y,.29,.232,4.837,.259,TRIM)
 rail(9.092,10.996,2.561)
 for x in [.067,L-.35]:downpipe(x,height)
 plane(Vector2(131.725,-74.958),Vector2(134.635,-61.558))
 var cleaned=load("res://v660/shop_letters.gd").new()
 cleaned.d=d
 cleaned.f=f
 var count=cleaned.strip("A803 Plac Kazimierza Wielkiego 1",Vector3(.003,5.679,-.837),Vector3(L-.008,18.,1.129),"approaches/",.327)
 wall(21.508,10.497,tone,buff,.356,true)
 box(L*.5,5.372,.465,L,1.473,.181,base)
 for y in [10.647,15.927,21.103]:step_band(.5*L,y,.547,L,TRIM)
 for i in 32:box((i+.5)*L/32.,21.203,.719,.177,.193,.212,TRIM)
 var spots=[1.626,4.964,6.886,8.808,12.032]
 for i in 5:
  var x=spots[i]
  var outer=i in [0,4]
  if outer:arched_bay(x,8.532,1.944,.574,false)
  elif i==2:portal(x,1.582,9.302,.162,1,OAK_C,false,.596,true)
  else:bay(x,9.247,1.568)
  for j in 2:
   var y=13.117+j*5.263
   var w=1.844 if outer else 1.425
   plain_sash(x,y if outer else y-.414,w,2.892 if outer else 3.72,OAK_C,.622)
   step_band(x,y+1.762,.628,w+.422,TRIM)
   if outer:
    box(x,y-1.86,.533,2.235,.529,.144,BUFF)
    arc(x,y-1.828,.658,.218,.221,.039,TRIM,0.,TAU)
    for s in S:box(x+s*.987,y-1.843,.629,.192,.579,.184,TRIM)
 for x in [3.508,10.251]:
  box(x,15.976,.59,.317,10.112,.257,TRIM)
  for y in [10.964,15.736,16.192,20.826]:step_band(x,y,.693,.432,TRIM)
 for y in [10.871,16.096]:rail(6.886,y,5.879)
 downpipe(L-.265,21.382)
 print("TW660 Katedralna 2 ",JSON.stringify([count,L,axes.size(),spots.size()]))

func arched_bay(x,head,w,z,entry,sill=null):
 var radius=w*.5
 var bottom=level(x)+(.114 if entry else .719) if sill==null else sill
 var h=head-bottom
 var center=head-h*.5
 var frame=Color("f8edd6")
 box(x,center,z,w+.244,h,.183,frame)
 box(x,center,z+.106,w,h,.107,OAK_C)
 d.box(pt(x,center,z+.178),Vector3(w-.144,h-.113,.051),d.panes[0],f.basis.get_euler().y)
 fan_head(x,head,z+.147,radius,Color("3a4249"),2)
 arc(x,head,z+.166,radius+.052,radius+.052,.108,frame)
 box(x,head,z+.19,w,.114,.133,OAK_C)
 box(x,head+radius+.076,z+.247,.193,.269,.094,TRIM)
 if entry:
  box(x,center,z+.212,.088,h,.082,OAK_C)
  for s in S:box(x+s*.11,bottom+1.024,z+.274,.038,.452,.06,GILD,2)
  box(x,bottom-.13,z+.211,w+.133,.26,.56,ROCK)
  d.barrier(pt(x,bottom-.13,z+.211),Vector3(w+.133,.26,.56)).basis=f.basis
 else:box(x,bottom,z+.109,w+.284,.162,.286,TRIM)
 d.barrier(pt(x,center,z+.065),Vector3(w+.24,h,.285)).basis=f.basis

# The entrance faces Wałowa, on the 6.28 m return. Preserve the stairs
# and arched glazing in the imported mesh. Leave the west elevation intact.
func cathedral_four():
 m.group="Katedralna_4_D88B"
 address=4
 grades[m.group]=1.803
 plane(Vector2(65.165,-34.868),Vector2(59.455,-32.258))
 var cream=Color("f9ebd8")
 var wine=Color("76252b")
 # A thin coat of plaster covers the old rectangular signboard.
 box(3.128,6.179,.191,4.958,.695,.062,Color("dfb5a7"))
 plaque(3.128,6.218,.245,"EFES KEBAB",.56,wine)
 for x in [1.328,3.126,4.948]:
  box(x,5.742,.194,.169,.261,.137,cream)
  box(x,5.844,.231,.193,.054,.124,cream)
 for x in [.716,5.562]:
  box(x,6.182,.272,.148,.258,.137,Color("94713e"))
  box(x,6.203,.35,.129,.19,.051,cream)
 for x in [2.478,3.764]:
  for j in 8:
   box(x,1.976+j*.116,.089,.286,.099,.107,Color("915948") if j%2 else Color("865141"))
   box(x+(.067 if j%2 else -.067),1.976+j*.116,.148,.016,.099,.014,Color("c7ab92"))
 print("TW660 Katedralna 4 ",JSON.stringify([L,level(.6),level(L-.6)]))

func retire(chunk,y1,y2):
 var cleanup=load("res://v660/shop_letters.gd").new()
 cleanup.d=d
 cleanup.f=f
 return cleanup.strip(chunk,Vector3(.961,y1,-.114),Vector3(L-.887,y2,1.103),"approaches/",.421)

func face(top,split,tone,base_tone):
 wall(top,split,tone,base_tone,.354,true)
 var low=level(.5*L)-1.133
 box(L*.5,split-.172,.42,L,.205,.152,TRIM)
 for j in 10:
  box(L*.5,split-.424-j*.474,.438,L,.022,.021,base_tone.darkened(.29))
 box(L*.5,low+1.002,.429,L,1.71,.144,base_tone.darkened(.483))
 d.barrier(pt(.5*L,low+1.002,.429),Vector3(L,1.71,.144)).basis=f.basis
 step_band(L*.5,top-.389,.481,L,BUFF)
 downpipe(.063,top)

func bay(x,top,w):
 var bottom=level(x)+.619
 var h=top-bottom
 box(x,bottom+h*.5,.495,w+.263,h+.212,.141,TRIM)
 box(x,bottom+h*.5,.604,w,h,.143,OAK_C)
 d.box(pt(x,bottom+h*.5,.709),Vector3(w-.147,h-.135,.041),d.panes[int(rng.randf()<.23)],f.basis.get_euler().y)
 box(x,top-.684,.752,w,.093,.092,OAK_C)
 box(x,bottom,.671,w+.247,.115,.267,TRIM)
 d.barrier(pt(x,bottom+h*.5,.604),Vector3(w+.162,h+.159,.276)).basis=f.basis
 for s in S:box(x+s*w*.452,top-.371,.72,.034,.588,.038,WOOD)
 var style=roundi(x*3.713)%3
 if style==0:
  box(x,bottom+.683,.747,w*.481,.746,.028,BUFF)
  for k in 5:box(x,bottom+.828-k*.084,.773,w*(.299-.024*k),.023,.017,WOOD)
 elif style==1:
  box(x,bottom+.451,.733,w*.677,.113,.11,TRIM)
  for k in 4:
   var u=x+(k-1.5)*w*.151
   box(u,bottom+.642,.745,.181,.261,.115,PANEL_C if k%2 else BUFF)
   dot(u,bottom+.648,.807,.049,TRIM)
 else:
  for k in 6:box(x,bottom+.726+k*.073,.754,w-.113,.048,.036,STONE_C)

func vents(xs,top):
 for t in xs:
  var x=t*L
  box(x,top-1.071,.512,.728,.566,.185,GRAIN)
  box(x,top-1.071,.625,.571,.447,.116,EBONY)
  box(x,top-1.071,.692,.051,.451,.034,TRIM)
  step_band(x,top-1.404,.527,.928,TRIM)

func rail(x,y,w):
 parapet(x,y,w,1.329,false)
 var n=roundi(w/.401)
 for j in n:
  var u=x+(j+.5-n*.5)*w/n
  for s in S:arc(u,y+.508+.171*s,1.348,.128,.155,.016,IRON,0.,TAU)
 for j in 4:
  var u=x+w*(j-1.5)*.291
  box(u,y-.391,.819,.207,.481,.611,GRAIN)
  dot(u,y-.396,1.118,.13,MILK)

func kantor():
 var xs=[.128,.357,.513,.681,.851]
 face(19.398,8.314,Color("e0d3bd"),Color("c4a688"))
 vents(xs,19.398)
 for j in 5:
  var x=L*xs[j]
  var w=1.838 if j==0 else 1.382
  for k in 2:
   var y=10.061+4.523*k
   plain_sash(x,y,w,2.833,OAK_C,.568)
   step_band(x,y-1.512,.684,w+.291,TRIM)
   box(x,y+1.506,.528,w+.304,.087,.164,BUFF)
  if j==2:portal(x+.113,1.634,6.998,.128,1,WOOD,false,.598,true)
  else:bay(x,7.049,w+.195)
 rail(.525*L,8.583,.472*L)
 box(.136*L,7.381,.574,2.41,.481,.186,Color("ac3026"))
 plaque(.136*L,7.395,.687,"KANTOR",.268,IVORY)
 box(.727*L,7.379,.571,2.136,.518,.181,Color("334938"))
 arc(.727*L,7.384,.699,.219,.189,.024,BUFF,0.,TAU)
 for s in S:
  box((.727*L)+s*.59,7.39,.679,.498,.029,.035,BUFF)
  dot(.727*L+s*.351,7.389,.682,.042,BUFF)
 for n in 3:box(.727*L+(n-1)*.067,7.392,.713,.049,.112,.058,BUFF,1,(n-1)*-.591)
 for x in [.268*L,.592*L,.791*L]:
  box(x,6.452,.564,.298,.631,.117,GRAIN)
  display_light(x,6.021,1.202,3.124,.71)
 downpipe(L-.117,19.389)

func bella():
 var xs=[.088,.219,.311,.453,.593,.699,.9]
 face(17.576,7.542,Color("ebe0c6"),ROSE_C)
 vents(xs,17.576)
 step_band(L*.5,11.916,.525,L,STONE_C)
 for j in 7:
  var x=L*xs[j]
  var wide=j in [0,6]
  var w=1.953 if wide else 1.367
  for k in 2:
   var y=9.468+4.148*k
   plain_sash(x,y,w,2.514,OAK_C,.575)
   if wide:box(x,y,.703,.104,2.487,.073,OAK_C)
   step_band(x,y-1.325,.723,w+.229,TRIM)
   if k==0:
    step_band(x,y+1.426,.586,w+.514,BUFF)
    for s in S:
     box(x+s*(w*.5+.169),y,.544,.126,2.682,.146,BUFF)
     box(x+s*(w*.5+.162),y+1.202,.639,.241,.287,.208,STONE_C)
  if wide:rail(x,12.432,2.947)
  if j in [0,3,4,6]:
   portal(x,1.993 if j==3 else 1.559,5.992,.107,1,OAK_C,false,.564,j!=3)
  else:bay(x,5.981,1.391)
 var c=L*xs[3]
 rail(c,7.997,8.182)
 for k in 2:arc(c,11.052,.748,1.542+.12*k,.683+.127*k,.103,TRIM if k==0 else BUFF)
 for s in S:
  box(c+s*1.193,4.608,.571,.291,3.505,.37,BUFF)
  step_band(c+s*1.193,6.133,.694,.585,GRAIN)
 step_band(c,6.421,.694,3.177,IVORY)
 plaque(.647*L,6.516,.627,"Bella",.452,Color("e9be68"))
 box(.901*L,6.226,.644,1.961,.447,.179,Color("233629"))
 plaque(.901*L,6.228,.757,"KANTOR",.219,Color("86cc78"))
 for x in [.148*L,.784*L]:
  box(x,5.573,.671,.235,.343,.193,IRON,2)
  display_light(x,5.487,.98,2.802,.677)

func palace(corner):
 face(17.188,6.363,Color("cd896e"),Color("a99f91"))
 var xs=[.257,.753] if corner else [.095,.293,.471,.706,.856]
 var count=roundi(L/.457)
 for k in count:
  var u=L*(k+.5)/count
  box(u,16.854,.541,.142,.286,.404,TRIM)
  dot(u,16.771,.729,.102,BUFF)
 for h in [6.562,11.223,11.392,16.493]:step_band(.5*L,h,.541,L,MILK)
 for j in xs.size():
  var x=L*xs[j]
  for k in 2:
   var y=8.891+k*4.429
   box(x,y-1.676,.503,1.736,.697,.166,Color("935647"))
   box(x,y-1.671,.617,1.477,.426,.081,PANEL_C)
   plain_sash(x,y,1.413,2.377,MILK,.614)
   step_band(x,y-1.234,.714,1.683,MILK)
   for s in S:box(x+s*.804,y,.589,.079,2.416,.111,BUFF)
   if k==0:
    step_band(x,y+1.412,.698,1.875,BUFF)
    dot(x,y+1.332,.794,.094,IVORY)
  if not corner and j==0:
   portal(x,1.697,5.687,.111,1,WOOD,true,.552)
   display_light(x+1.081,5.651,.948,3.301,.817)
  else:
   bay(x,5.724,1.582 if corner else 1.793)
   arc(x,5.351,.763,.794,.383,.082,MILK)
 if not corner:
  downpipe(.566*L,17.193)
  box(.192*L,5.563,.605,.298,.369,.115,Color("244369"))
  plaque(.192*L,5.558,.695,"5",.191,IVORY)
 else:
  box(L,9.557,.395,.403,14.61,.268,STONE_C)
  step_band(L,6.516,.57,.621,BUFF)

# Number 3a. The five dormer centres follow A521. Outer heads have paired
# lights and curved caps, the three narrower ones keep their pitched roofs.
func three_a():
 var plaster=Color("e1bd8e")
 var sand=Color("cfad89")
 var ivory=Color("f9e4c4")
 var tile=Color("a64d46")
 var axes=[2.374,6.042,9.418,12.668,16.478]
 face(17.69,10.425,plaster,sand)
 for y in [10.617,11.693,16.761,17.392]:
  step_band(L*.5,y,.498,L,ivory)
 for i in 5:
  var x=axes[i]
  var outer=i in [0,4]
  var w=2.172 if outer else 1.736
  var spring=8.302
  var radius=w*.5
  # The fanlight and the jambs share the same spring line.
  fan_head(x,spring,.536,radius+.13,ivory)
  fan_head(x,spring,.612,radius,OAK_C)
  fan_head(x,spring,.666,radius-.092,Color("4f5356"),2)
  for n in range(1,6):
   var a=n*PI/6.
   beam(Vector3(x,spring,.716),Vector3(x+cos(a)*radius,spring+sin(a)*radius,.716),.026,BUFF)
  arc(x,spring,.645,radius+.083,radius+.083,.093,ivory)
  if i==4:
   portal(x,w,spring,.19,2,OAK_C,false,.521,true)
  else:
   var sill=level(x)+.683
   var h=spring-sill
   plain_sash(x,spring-h*.5,w,h,WOOD,.594)
   for k in range(-3,4):box(x+w*k/8.,spring-h*.5,.763,.021,h,.037,IRON,2)
   step_band(x,sill,.585,w+.232,BUFF)
   d.barrier(pt(x,spring-h*.5,.563),Vector3(w+.21,h,.28)).basis=f.basis
  box(x,spring,.713,w+.064,.128,.097,OAK_C)
  for s in S:
   for n in 6:box(x+s*(radius+.136),spring-.274-.49*n,.523,.249,.463,.215,BUFF)
   for n in 3:
    var a=PI*.5+s*(.443+.396*n)
    box(x+cos(a)*(radius+.212),spring+sin(a)*(radius+.212),.541,.306,.258,.208,BUFF,1,a-PI*.5)
  box(x,spring+radius+.162,.614,.374,.531,.259,ivory)
  dot(x,spring+radius+.159,.769,.088,STONE_C)
  # Recessed apron, light pilasters, scroll consoles and rosettes.
  box(x,11.121,.465,2.53,.825,.16,BUFF)
  box(x,11.121,.568,2.249,.565,.074,ivory)
  box(x,11.121,.612,2.093,.439,.052,sand)
  plain_sash(x,13.411,1.52,3.126,ALMOND,.584)
  step_band(x,11.848,.636,1.884,ivory)
  for s in S:
   var post=x+s*.983
   box(post,13.615,.51,.28,3.796,.184,ivory)
   box(post,13.615,.615,.108,3.421,.051,BUFF)
   step_band(post,15.442,.651,.356,ivory)
   box(post,15.014,.711,.278,.537,.168,BUFF)
   dot(post,15.124,.805,.136,ivory)
   dot(post,15.124,.853,.065,STONE_C)
  step_band(x,15.614,.61,2.496,ivory)
  if not outer:
   arc(x,15.648,.603,1.288,.703,.117,BUFF)
   arc(x,15.648,.726,1.305,.776,.078,ivory)
   dot(x,15.943,.541,.249,ivory,.199)
   dot(x,15.943,.66,.129,sand)
  else:
   box(x,16.002,.498,2.413,.519,.177,BUFF)
   for s in S:dot(x+s*.818,16.001,.643,.154,ivory,.139)
  for s in S:
   box(x+s*1.336,17.041,.576,.227,.486,.375,ivory)
   dot(x+s*1.336,17.057,.771,.108,BUFF)
  if outer:
   box(x,18.783,.106,2.866,2.241,.427,plaster)
   dot(x,19.574,.147,1.15,ivory,.428)
   for s in S:
    var u=x+s*.439
    fan_head(u,19.463,.464,.403,OAK_C)
    fan_head(u,19.463,.534,.312,Color("545960"),2)
    plain_sash(u,18.715,.724,1.517,ALMOND,.504)
    box(x+s*1.147,18.692,.376,.377,2.024,.173,ivory)
    step_band(x+s*1.2,19.831,.46,.476,BUFF)
   arc(x,19.691,.394,1.374,1.148,.123,ivory)
   arc(x,19.689,.289,1.523,1.283,.11,tile)
  else:
   box(x,18.439,.075,2.082,1.565,.386,ivory)
   plain_sash(x,18.447,1.225,1.388,ALMOND,.353)
   for s in S:
    box(x+s*.607,19.748,.273,1.787,.201,.637,tile,1,-s*.77)
    box(x+s*.596,19.59,.407,1.685,.099,.311,BUFF,1,-s*.77)
 for x in [4.127,14.515]:
  box(x,13.711,.512,.396,6.128,.246,ivory)
  step_band(x,16.675,.673,.586,BUFF)
  for n in 10:box(x,5.451+n*.485,.505,.465,.454,.186,BUFF)
 downpipe(14.708,17.664)
