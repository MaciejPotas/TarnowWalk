extends "res://v660/zydowska.gd"

# Targowa 12 and Taras 5/5a. The shop terrace is a distinct OSM footprint.
# References: Commons, Tarnow kamienica Targowa 12 1.jpg and 12 2.jpg.
const RUBBLE=Color("98836c")
const HONEY=Color("c4ab87")
const CLAY=Color("a05c44")
const WEATHERED=Color("b19c84")
const CAP_LEVEL=3.553
const STREET_A=Vector2(156.044,34.553)
const STREET_B=Vector2(180.49,43.809)

func streets(district):
 d=district
 rng.seed=121205
 address=12
 m.group="Targowa_12_osm_213811713"
 grades[m.group]=-.46
 plane(STREET_A,STREET_B)
 arcade_row()
 for k in 2:
  if k==0:plane(Vector2(157.44,27.502),STREET_A)
  else:plane(STREET_B,Vector2(183.562,33.222))
  box(.5*L,.644,.149,L,5.758,.218,RUBBLE)
  for j in 17:
   var y=3.245-j*.347
   box(.5*L,y,.274,L,.319,.117,WEATHERED if j%3==0 else HONEY)
  balusters(3)
 address=5
 m.group="Taras_5a_D63C"
 grades[m.group]=.863
 plane(Vector2(155.81,24.51),Vector2(172.73,27.14))
 upper(false)
 m.group="Taras_5_D63B"
 grades[m.group]=.936
 plane(Vector2(172.73,27.14),Vector2(187.73,29.49))
 upper(true)
 install_fronts()

func balusters(count):
 var span=L/count
 box(.5*L,CAP_LEVEL+.086,.238,L+.045,.198,.561,WEATHERED)
 box(.5*L,CAP_LEVEL+.934,.213,L+.059,.148,.513,ROCK)
 for i in count+1:
  var x=i*span
  box(x,CAP_LEVEL+.487,.227,.411,1.063,.514,WEATHERED)
  box(x,CAP_LEVEL+1.052,.224,.487,.133,.583,HONEY)
  if i==count:continue
  var n=maxi(4,roundi((span-.497)/.367))
  for j in n:
   var u=x+.248+(j+.5)*(span-.496)/n
   profile(u,CAP_LEVEL+.184,.209,[[0.,.113],[.083,.113],[.11,.062],[.193,.083],[.278,.124],[.358,.116],[.481,.059],[.566,.05],[.614,.108],[.687,.112]],HONEY)

func arcade_row():
 var span=L/8.
 box(.5*L,.644,.119,L,5.758,.198,RUBBLE)
 step_band(.5*L,3.456,.341,L,WEATHERED)
 for j in 8:
  var centre=(j+.5)*span
  var foot=-10.
  for check in 17:
   var site=pt(centre+(check-8)*.127,0.,.892)
   foot=maxf(foot,preload("res://v660/promenade.gd").floor_sample(d,site)+.068)
  var spring=2.291-j*.15
  var high=spring-foot
  var stone_width=span-1.785
  for s in S:
   var edge=centre+s*(.893+.25*stone_width)
   var stack=ceili((spring+2.286)/.331)
   for k in stack:
    var tone=HONEY.darkened(rng.randf_range(.012,.138))
    box(edge,spring-.166-k*.331,.307,.5*stone_width-.013,.307,.24+rng.randf_range(.019,.079),tone)
   box(edge,spring-.037,.371,.5*stone_width+.073,.142,.318,ROCK)
  # Individual voussoirs follow the curved heads over the shop doors.
  for k in 15:
   var theta=PI*(k+.5)/15.
   var key=k==7
   box(centre+1.058*cos(theta),spring+.973*sin(theta),.353,.202,.537 if key else .417,.386 if key else .286,HONEY if key else WEATHERED,1,theta-PI*.5)
  dot(centre,spring,.273,.898,EBONY,.12)
  dot(centre,spring,.346,.788,IVORY if j in [3,4,5,6,7] else Color("423735"),.067)
  box(centre,foot+.5*high,.331,1.788,high,.209,CHERRY)
  box(centre,spring-.071,.412,1.821,.143,.152,EBONY)
  for s in S:
   var leaf=centre+s*.413
   d.box(pt(leaf,foot+high*.564,.447),Vector3(.699,high*.769,.043),d.panes[1 if j in [3,6] else 0],f.basis.get_euler().y)
   box(leaf,foot+high*.097,.474,.687,high*.145,.047,STOUT)
   box(centre+.102*s,foot+1.158,.512,.042,.483,.088,GILD,2)
  if j in [4,6,7]:
   plaque(centre,spring+.241,.409,{4:"OPTYK",6:"BADANIE",7:"APARATY"}[j],.136,STOUT)
   if j==6:plaque(centre,spring+.094,.409,"SŁUCHU",.125,STOUT)
   if j==7:plaque(centre,spring+.094,.409,"SŁUCHOWE",.125,STOUT)
  # A level sill. Short stone courses successively meet the pavement
  # on the downhill side, leaving no unsupported corners.
  box(centre,foot-.438,.538,2.027,.876,.709,WEATHERED)
  box(centre,foot-.039,.538,2.031,.078,.709,ROCK)
  d.barrier(pt(centre,foot-.438,.538),Vector3(2.031,.876,.709)).basis=f.basis
  for k in 5:
   var nose=1.179+k*.286
   var low=100.
   for check in 17:
    var site=pt(centre+(check-8)*.127,0.,nose)
    low=minf(low,preload("res://v660/promenade.gd").floor_sample(d,site))
   var tread_y=foot-.108*(k+1)
   if tread_y<low+.011:break
   box(centre,tread_y-.322,nose-.144,2.031,.644,.288,WEATHERED if k%2 else HONEY)
   d.barrier(pt(centre,tread_y-.322,nose-.144),Vector3(2.031,.644,.288)).basis=f.basis
  if j in [1,3,6]:display_light(centre,spring-.213,.817,2.337,.397)
 d.barrier(pt(.5*L,.541,.273),Vector3(L,5.918,.38)).basis=f.basis
 signboard(span*5.,2.835,.569,5.648,"OPTYK",.279,LIME,STOUT)
 signboard(span*7.,2.569,.571,5.663,"SŁUCHMED",.283,IVORY,Color("214363"))
 balusters(7)
 # Narrow wrought-iron gate across the recessed passage by number 14.
 var mid=L+.712
 var ground=level(mid,-.391)
 var spring=2.996
 for k in 13:
  var x=mid+.106*(k-6)
  var end=spring+sqrt(maxf(.0,.484-(x-mid)*(x-mid)))
  box(x,(ground+end)*.5,-.583,.029,end-ground,.036,IRON,2)
  dot(x,end,-.583,.041,IRON,.041,2)
 for y in [ground+.147,ground+1.031,spring-.051]:
  box(mid,y,-.583,1.391,.053,.065,IRON,2)
 arc(mid,spring,-.583,.69,.69,.037,IRON)
 d.barrier(pt(mid,(ground+spring)*.5,-.583),Vector3(1.388,spring-ground,.075)).basis=f.basis

func upper(right):
 # The existing GML roof slopes down to a cornice about 13.25 m high.
 var midpoint=.5*L
 box(midpoint,3.849,.158,L,12.008,.162,WEATHERED)
 box(midpoint,11.38,.162,L,3.682,.173,CLAY)
 for y in [5.021,9.542,12.818,13.114]:
  step_band(midpoint,y,.318,L,ALMOND if y>11. else LATTE)
 # Broken remnants of plaster over the exposed brick courses.
 for j in 82:
  var x=rng.randf_range(.306,L-.418)
  var y=rng.randf_range(5.15,9.337)
  var width=rng.randf_range(.16,.684)
  for k in 3:
   box(x+.051*k,y+.086*k,.248,width*rng.randf_range(.62,1.1),.084,.019,CLAY)
 var windows=[5.62,9.192,13.139] if right else [1.451,4.461,7.447,10.6,13.85,16.186]
 for x in windows:
  for y in [7.865,11.161]:
   plain_sash(x,y,1.367,2.112,IVORY,.395)
   box(x,y+1.211,.334,1.575,.126,.261,LATTE)
   box(x,y+1.253,.433,.182,.219,.119,ROCK)
 if right:projecting_bay()
 if right:
  # The rear fire wall actually belongs to A585. Match its measured
  # sloping parapet, rather than adding a second silhouette to the roof.
  plane(Vector2(157.008,19.329),Vector2(183.282,21.199))
  var pitch=atan2(-.54,L)
  box(.5*L,19.734,.084,L,6.028,.116,CLAY,1,pitch)
  box(.5*L,22.764,.098,L+.052,.112,.233,STOUT,1,pitch)
  for u in [8.387,17.922]:
   var top=23.391-.54*u/L
   box(u,top-3.142,.298,.566,6.284,.614,CLAY)
   box(u,top,.298,.687,.126,.742,WEATHERED)

func projecting_bay():
 var x=1.665
 box(x,8.739,1.107,3.997,10.393,2.039,CLAY)
 box(x,7.282,2.137,3.939,4.565,.063,Color("895946"))
 for y in [9.629,13.621]:
  step_band(x,y,2.214,4.169,ALMOND)
  for i in 9:box(x+(i-4)*.448,y-.327,2.221,.193,.294,.352,ROCK)
 plain_sash(x,11.581,1.307,2.459,CHERRY,2.237)
 door(x,6.546,2.249,1.268,2.428,CHERRY)
 # Bow-front balcony. Rails curve in plan along the slab edge.
 for j in 24:
  var a=PI*j/24.
  var b=PI*(j+1)/24.
  var u=x+.986*cos(a)
  var v=2.292+.773*sin(a)
  var t=x+.986*cos(b)
  var w=2.292+.773*sin(b)
  var back_a=2.238+.023*sin(a)
  var back_b=2.238+.023*sin(b)
  for yy in [6.361,6.541]:
   m.layer(1).quad(pt(u,yy,v),pt(u,yy,back_a),pt(t,yy,back_b),pt(t,yy,w),(Vector3.UP if yy>6.49 else Vector3.DOWN),ROCK)
  m.layer(1).quad(pt(u,6.541,v),pt(u,6.361,v),pt(t,6.361,w),pt(t,6.541,w),f.basis*Vector3(cos(a),0.,sin(a)),WEATHERED)
  beam(Vector3(u,6.537,v),Vector3(u,7.51,v),.018,IRON,2)
  for yy in [6.687,7.442,7.511]:
   beam(Vector3(u,yy,v),Vector3(t,yy,w),.024,IRON,2)
 for j in 15:
  box(x,13.863+j*.064,1.096,4.237-j*.109,.073,2.572-j*.067,SLATE)
 box(x,14.859,1.074,2.894,.158,1.822,STOUT)
 dot(x,14.217,2.292,.228,ROCK,.137)
 dot(x,14.217,2.392,.166,EBONY,.137)

