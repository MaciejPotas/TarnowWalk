extends "res://v660/switezianka.gd"

# Inward winding of the plan is reversed at the street. Preserve the
# party walls and foundations. Each street edge has a separate layout.
const FACE={"twL02":6,"twL04":3,"twL06":3,"twL08":3,"twL10":4,"twL12":3,"twL14":3,"twL01":1,"twL03":1,"twL05":1}
const APRON=Color("957461")
const SAGE=Color("a7a58d")
const SANDY=Color("d9b786")
const CLAY_RED=Color("a05c44")
const MARBLE=Color("dacdbc")
const DUST=Color("a69785")
const ORANGE=Color("dfae90")
const SLAB=Color("725c53")
enum Shelf { BOTTLES, SHOES, BREAD, BANK, TEXTILES, BOOKS, CERAMICS, HANDSETS }
var displays={}
var ground=0.
var eave_y=0.

func streets(district):
 d=district
 rng.seed=1878
 var fronts={}
 for row in JSON.parse_string(FileAccess.get_file_as_string("res://v660/eastern.json")):
  var key=row[0]
  if not FACE.has(key):continue
  var i=FACE[key]
  var a=row[1][i]
  var b=row[1][i-1]
  var base=[]
  for p in row[1]:base.append(d.height(p[0],p[1]))
  base.sort()
  ground=base[base.size()/2]
  eave_y=ground+row[3]
  address=int(key.substr(3))
  m.group="Lwowska_"+key
  grades[m.group]=ground
  plane(Vector2(a[0],a[1]),Vector2(b[0],b[1]))
  match key:
   "twL02":corner_house()
   "twL04":cartouches()
   "twL06":bank()
   "twL08":low_shops()
   "twL10":bakery()
   "twL12":salmon()
   "twL14":ochre_house()
   "twL01":gates()
   "twL03":balconies()
   "twL05":shops()
  fronts[key]=[row[5],snappedf(L,.001)]
 install_fronts()
 print("TW660 Lwowska ",JSON.stringify(fronts))

func finish(division,tone,base_tone,step=0.):
 wall(eave_y,ground+division,tone,base_tone)
 box(.5*L,ground-.047,.223,L,1.076,.164,SLAB)
 step_band(.5*L,eave_y-.304,.331,L+.046,MARBLE)
 if step>.05:
  for j in range(1,int((division-.36)/step)):
   box(.5*L,ground+.364+j*step,.249,L,.028,.022,base_tone.darkened(.26))

func lwowska_display(kind):
 if not displays.has(kind):
  var glass=ShaderMaterial.new()
  glass.shader=preload("res://v660/shop_display.gdshader")
  glass.set_shader_parameter("display_type",kind)
  displays[kind]=glass
 return displays[kind]

func shop(x,w,h,panes,frame,kind,label="",tint=SLAB):
 var y=level(x)+.293
 var b=ground+h-y
 box(x,y+b*.5,.299,w+.248,b+.216,.179,DUST)
 box(x,y+b*.5,.385,w,b,.174,frame)
 var step=(w-.087)/panes
 for j in panes:
  var u=x+(j-(panes-1)*.5)*step
  d.box(pt(u,y+b*.5,.494),Vector3(step-.069,b-.163,.047),lwowska_display(kind),f.basis.get_euler().y)
 box(x,y+.767*b,.543,w,.122,.115,frame)
 box(x,y,.498,w+.199,.156,.224,TRIM)
 if label!="":
  box(x,ground+h+.381,.49,w+.283,.497,.151,tint)
  plaque(x,ground+h+.385,.581,label,minf(.306,w*1.14/label.length()),MILK)

func gate(x,w,h,wood,curved=false):
 portal(x,w,ground+h,.128,1,wood,curved,.401)
 if curved:arc(x,ground+h-.119,.594,w*.542,w*.516,.122,MARBLE)
 for s in S:box(x+s*(w*.5+.108),ground+h*.5,.425,.205,h+.126,.375,MARBLE)

func attic_vents(count,y):
 for j in count:
  var x=L*(j+.5)/count
  box(x,y,.317,.621,.391,.142,MILK)
  box(x,y,.405,.459,.245,.068,BROWN)
  for s in S:box(x+s*.092,y,.449,.039,.249,.051,TRIM)

func corner_house():
 finish(4.385,Color("eed49e"),APRON,.663)
 var c=L*.5
 box(c,ground+4.723,.259,L,.793,.108,SAGE)
 step_band(c,ground+5.109,.348,L,MILK)
 for j in 5:
  var x=(j+.741)*L/5.482
  trimmed(x,ground+6.502,.391,1.119,2.351,false,BROWN)
  box(x,ground+4.731,.331,1.384,.551,.117,MILK)
  box(x,ground+4.735,.409,1.073,.28,.044,DUST)
  dot(x,ground+4.729,.449,.094,MILK)
 gate(L*.367,2.261,2.914,BROWN,true)
 shop(L*.129,3.368,3.378,3,BROWN,Shelf.CERAMICS)
 portal(.651*L,1.42,ground+3.455,.091,1,BROWN,false,.381,true)
 shop(.864*L,3.224,3.357,3,WOOD,Shelf.TEXTILES)
 box(.759*L,ground+3.865,.464,6.37,.437,.279,Color("7d4046"))
 for x in [.246*L,.572*L]:
  box(x,ground+2.493,.629,.247,.54,.243,IRON,2)
  display_light(x,ground+2.523,.893,2.745,.741)
 downpipe(L*.741,eave_y)
 downpipe(.282,eave_y)
 var front=f
 var length_m=L
 box(L*.5,eave_y-.136,.37,L+1.04,.164,.659,BROWN)
 box(L*.5,eave_y+.009,.284,L+1.06,.127,.735,Color("8b4836"))
 beam(Vector3(-.57,eave_y-.126,.693),Vector3(L+.57,eave_y-.126,.693),.083,IRON,2)
 plane(Vector2(410.12,-181.22),Vector2(424.87,-137.32))
 walowa_return()
 f=front
 L=length_m

# Long return seen from Wałowa and the square. Stations start at the
# northern hip. The last two bays and the fit-outs are approximate.
const RETURN_WINDOWS=[2.876,6.253,9.547,13.827,17.989,22.304,26.328,30.187,36.211,42.514]
const RETURN_ENTRIES=[2.876,9.547,17.989,30.187,36.211]

func return_base(tone,side):
 wall(eave_y,ground+3.965,Color("f3dfb9"),tone)
 box(.5*L,ground-.164,.279,L,1.297,.143,Color("554944"))
 for j in 8:box(.5*L,ground+.59+.417*j,.244,L,.024,.021,tone.darkened(.28))
 step_band(.5*L,ground+4.083,.293,L,IVORY)
 step_band(.5*L,eave_y-.267,.344,L,IVORY)

 # Bridge the offset skins at the 66 degree turn toward the square.
 var end=0. if side<0 else L
 box(end+side*.079,ground+2.151,.185,.177,3.682,.121,Color("b8bca7"))
 box(end+side*.073,ground+6.068,.183,.16,3.965,.124,Color("edd19d"))
 box(end+side*.111,ground-.164,.279,.229,1.297,.143,Color("554944"))
 for y in [ground+4.083,eave_y-.267]:
  step_band(end+side*.161,y,.292,.354,IVORY)

func walowa_pipe(x):
 var low=level(x)+.048
 var neck=eave_y-.126
 beam(Vector3(x,low,.456),Vector3(x,low+1.972,.456),.081,EBONY,2)
 beam(Vector3(x,low+1.972,.456),Vector3(x,low+2.247,.705),.061,EBONY,2)
 beam(Vector3(x,low+2.247,.705),Vector3(x,neck,.705),.061,EBONY,2)
 for y in [low+.644,low+2.571,ground+4.625,ground+7.128]:
  var reach=.456 if y<low+1.9 else .705
  box(x,y,.5*(.193+reach),.164,.041,reach-.076,EBONY,2)

func return_window(x):
 trimmed(x,ground+6.034,.368,1.258,2.486,false,Color("784328"))
 box(x,ground+7.343,.388,1.531,.142,.133,IVORY)

func walowa_return():
 var state=rng.state
 var split=L-preload("res://v660/lwowska_corner_roof.gd").DIVIDER
 return_base(Color("abb39d"),-1)
 # Warm plaster up to the firebreak. Do not divide the frontage with a
 # projecting ledge at the sill line of the whole first floor.
 box(split*.5,ground+5.967,.255,split,3.682,.047,Color("edd19d"))
 box(split*.5,ground+2.146,.266,split,3.294,.049,Color("b8bca7"))
 for j in 8:box(split*.5,ground+.59+.417*j,.297,split,.021,.023,Color("858572"))
 for x in RETURN_WINDOWS:return_window(x)
 if not d.entrance_points.has("twL02"):d.entrance_points["twL02"]=[]
 for x in RETURN_ENTRIES:
  var leaf_width=1.417
  var head=ground+3.208
  var setback=.363
  var foot=maxf(level(x-leaf_width*.44),maxf(level(x),level(x+leaf_width*.44)))+.067
  portal(x,leaf_width,head,.067,1,Color("783b27"),false,setback,true)
  # Survey the front of the solid door, using the same datum as portal().
  var center=pt(x,(foot+head)*.5,setback+.091+.117)
  d.entrance_points["twL02"].append([center,f.basis.z,f.basis.x,head-foot])
  box(x,ground+3.438,.388,1.733,.314,.144,IVORY)
 for x in [6.253,13.827,22.304,26.328,42.514]:
  shop(x,1.596,3.22,2,BROWN,Shelf.BOOKS if x<10. else Shelf.TEXTILES)
 box(2.876,ground+3.434,.477,1.593,.267,.068,Color("59433c"))
 plaque(2.876,ground+3.434,.532,"KSIĄŻKI",.151,IVORY)
 box(17.989,ground+3.51,.467,3.121,.481,.229,Color("37574c"))
 plaque(17.989,ground+3.514,.593,"PASMANTERIA",.205,IVORY)
 box(30.187,ground+3.455,.484,2.185,.345,.098,Color("454640"))
 plaque(30.187,ground+3.461,.551,"SALON FRYZJERSKI",.139,IVORY)
 for x in [7.942]:
  box(x,ground+6.063,.347,.091,.529,.103,EBONY,2)
  box(x,ground+6.063,.347,.342,.074,.119,EBONY,2)
 var pipe=27.926
 box((L+pipe)*.5,ground+6.017,.252,L-pipe,3.682,.041,Color("f2deb6"))
 for x in [.253,split,pipe,L-.534]:walowa_pipe(x)
 box(pipe,ground+3.431,.783,.621,.33,.083,Color("356136"))
 # Support the lantern below the iron tie, between the first two shops.
 var arm=7.942
 box(arm,ground+3.547,.362,.151,.702,.264,IRON,2)
 d.wall_lamp(pt(arm,ground+3.685,.293),f.basis.x,f.basis.z,f.basis.get_euler().y)
 beam(Vector3(arm,ground+3.318,.411),Vector3(arm,ground+3.809,.898),.027,IRON,2)
 for j in 12:
  var a=PI*j/12.
  var b=PI*(j+1)/12.
  var u=Vector3(arm,ground+3.757-.138*sin(a),.679+.138*cos(a))
  var v=Vector3(arm,ground+3.757-.138*sin(b),.679+.138*cos(b))
  beam(u,v,.017,IRON,2)
 box(L*.5,eave_y-.136,.37,L+.43,.164,.659,BROWN)
 box(L*.5,eave_y+.009,.284,L+.49,.127,.735,Color("8b4836"))
 beam(Vector3(-.22,eave_y-.126,.693),Vector3(L+.57,eave_y-.126,.693),.083,IRON,2)
 var along=L
 plane(Vector2(417.59,-188.06),Vector2(410.12,-181.22))
 return_base(Color("b8bca7"),1)
 return_window(L*.417)
 # Plain information board on the short wall. No copied artwork.
 var x=L*.814
 box(x,ground+6.028,.324,1.646,1.992,.133,DUST)
 box(x,ground+6.028,.414,1.574,1.904,.065,MILK)
 box(x,ground+6.324,.457,1.272,.766,.039,Color("894e40"))
 for j in 3:box(x,ground+5.715-.135*j,.459,1.116-j*.164,.041,.039,SAGE)
 beam(Vector3(-.082,eave_y-.126,.63),Vector3(L+.314,eave_y-.126,.63),.081,IRON,2)
 if OS.get_cmdline_user_args().has("--inspect") or OS.get_cmdline_user_args().has("--spot660"):
  print("TW_LWOWSKA_RETURN ",JSON.stringify([along,L,split,RETURN_WINDOWS,RETURN_ENTRIES,pt(L*.417,ground+6.034,.368)]))
 rng.state=state

func cartouches():
 finish(4.297,Color("d9c7aa"),SANDY,.414)
 step_band(.5*L,ground+7.999,.287,L,APRON)
 for x in [L*.196,L*.392,L*.609,L*.804]:
  box(x,ground+8.176,.321,.624,7.777,.238,MARBLE)
  for k in 16:box(x,ground+4.693+.447*k,.469,.724,.405,.167,BUFF if k%2 else MARBLE)
  for y in [4.76,8.166,11.771]:step_band(x,ground+y,.497,.921,SLAB)
 for j in 9:
  var x=[.049,.139,.243,.337,.5,.663,.757,.861,.951][j]*L
  for k in 2:
   var y=ground+6.267+3.544*k
   trimmed(x,y,.373,1.331,2.269,false,BROWN)
   box(x,y-1.566,.301,1.553,.574,.143,DUST)
   box(x,y-1.551,.398,1.361,.421,.11,BUFF)
   for n in 5:dot(x+.241*(n-2),y-1.545,.471,.046,MARBLE)
   step_band(x,y+1.384,.376,1.735,MARBLE)
   if k==0 or j in [2,3,4,5,6]:
    box(x,y+1.267,.509,.224,.371,.181,CHALK)
    for s in S:box(x+s*.577,y+1.226,.491,.181,.305,.204,DUST)
 for s in S:
  var x=L*(.5+s*.406)
  box(x,ground+11.214,.379,1.141,.942,.122,MARBLE,1,PI*.25)
  dot(x,ground+11.151,.492,.442,MILK)
  dot(x,ground+11.151,.54,.267,DUST)
  for t in S:arc(x+t*.38,ground+11.326,.571,.214,.261,.052,IVORY,0.,TAU)
  for i in 10:box(x+(i-4.5)*.229,ground+8.205,.45,.089,.147,.162,IVORY)
 for x in [L*.303,L*.5,L*.697]:
  box(x,ground+11.791,.396,.887,.487,.137,SLAB)
  for s in S:
   for j in 2:
    var u=x+s*(.923+.436*j)
    box(u,ground+11.871,.464,.281,.524,.426,MILK)
    dot(u,ground+11.925,.701,.137,DUST)
 gate(L*.5,2.417,3.673,BROWN)
 for j in 4:
  var x=L*[.103,.302,.698,.897][j]
  shop(x,3.661,3.348,3,BROWN,[Shelf.BOTTLES,Shelf.SHOES,Shelf.TEXTILES,Shelf.CERAMICS][j],["ALKOHOLE","OBUWIE","OLIMP","PORCELANA"][j],Color("953b35") if j==2 else SLAB)
 plaque(L*.5-1.894,ground+2.657,.519,"4",.23,BROWN)

func bank():
 finish(3.724,Color("e1c592"),BUFF)
 for j in 5:
  var x=L*(j+.561)/5.122
  trimmed(x,ground+5.495,.379,1.352,2.172,false,WOOD)
  step_band(x,ground+6.947,.351,1.882,IVORY)
 attic_vents(5,ground+7.469)
 portal(.078*L,1.052,ground+3.095,.138,1,WOOD,false,.38,true)
 shop(L*.239,2.38,3.105,2,WOOD,Shelf.BANK)
 portal(L*.5,2.816,ground+3.141,.134,1,BROWN,false,.372,true)
 shop(L*.831,3.87,3.129,3,WOOD,Shelf.BANK)
 box(.5*L,ground+3.486,.451,L-.463,.441,.124,MILK)
 plaque(.5*L,ground+3.489,.533,"BANK",.281,Color("207572"))

func low_shops():
 finish(3.776,Color("dbb58c"),BUFF)
 for j in 3:
  var x=(j+.5)*L/3.
  plain_sash(x,ground+5.159,1.18,1.668,BROWN)
 shop(.224*L,3.692,2.978,3,BROWN,Shelf.HANDSETS)
 portal(.48*L,1.276,ground+3.035,.119,1,BROWN,false,.401,true)
 shop(.682*L,2.135,3.001,2,BROWN,Shelf.HANDSETS)
 portal(.892*L,1.181,ground+3.018,.102,1,WOOD,false,.389,true)
 box(.5*L,ground+3.384,.415,L-.216,.575,.164,Color("663078"))
 plaque(.47*L,ground+3.404,.537,"PLAY",.387,MILK)
 plaque(.891*L,ground+3.404,.537,"PLAY",.232,MILK)
 box(.5*L,eave_y-.067,.428,L+.019,.171,.592,Color("9c4635"))
 beam(Vector3(0.,eave_y-.184,.649),Vector3(L,eave_y-.184,.649),.085,IRON,2)
 for j in 17:box((j+.5)*L/17.,eave_y-.183,.647,.022,.205,.188,SLAB,2)
 display_light(.473*L,ground+3.011,.776,2.831,.541)
 downpipe(L-.371,eave_y)

func bakery():
 finish(4.106,CLAY_RED,Color("edb58e"),.429)
 for y in [4.241,7.956,11.73]:step_band(.5*L,ground+y,.316,L,SLAB)
 for j in 4:
  var x=(j+.637)*L/4.274
  for k in 2:
   var y=ground+6.093+k*3.757
   plain_sash(x,y,1.276,2.252,IVORY)
   step_band(x,y-1.144,.447,1.464,SLAB)
   step_band(x,y+1.451,.473,1.85,TRIM)
   for s in S:box(x+s*.697,y+1.26,.492,.114,.241,.179,SLAB)
   if k==1:
    box(x,y-.977,.559,1.293,.042,.054,IRON,2)
    for n in 11:box(x+(n-5)*.117,y-1.071,.55,.019,.213,.019,IRON,2)
   box(x,y+1.254,.39,1.458,.149,.181,BUFF)
  if j==0:gate(x,1.249,3.139,WOOD)
  elif j==2:portal(x,1.277,ground+3.125,.089,1,BROWN,false,.393,true)
  else:shop(x,1.294,3.176,1,BROWN,Shelf.BREAD)
 box(.648*L,ground+3.625,.466,5.291,.517,.225,IVORY)
 plaque(.648*L,ground+3.641,.612,"Piekarnia    Cukiernia",.246,BROWN)
 downpipe(.127,eave_y)

func salmon():
 finish(4.21,Color("e2ac93"),Color("ba7463"),.398)
 box(L*.5,ground+.266,.241,L,1.161,.156,Color("87483e"))
 step_band(.5*L,ground+4.313,.329,L,MILK)
 for j in 6:
  var x=L*[.066,.213,.359,.506,.651,.873][j]
  var w=1.33 if j!=5 else 1.53
  var y=ground+6.283
  trimmed(x,y,.364,w,2.24,false,IVORY)
  step_band(x,y+1.396,.401,w+.443,TRIM)
  if j in [0,2,4,5]:
   for s in S:box(x+s*.424,y+1.584,.469,1.017,.137,.29,MARBLE,1,-s*.434)
   dot(x,y+1.419,.612,.163,CHALK)
  for s in S:
   arc(x+.187*s,y-1.534,.483,.212,.149,.049,CHALK,0.,TAU)
   box(x+s*.717,y+1.011,.499,.165,.392,.237,TRIM)
  trimmed(x,ground+9.938,.347,w,2.164,true,IVORY)
  if j<5:
   var foot=level(x)+.74 if j!=1 else level(x)+.146
   var h=ground+2.873-foot
   box(x,foot+h*.5,.356,w,h,.26,BROWN)
   dot(x,ground+2.873,.406,w*.5,BROWN,.106)
   d.box(pt(x,foot+h*.5,.506),Vector3(w-.12,h-.099,.067),d.panes[1 if j in [0,3] else 0],f.basis.get_euler().y)
   dot(x,ground+2.873,.461,w*.445,Color("58616a"),.051,2)
   box(x,ground+2.864,.544,w,.09,.061,WOOD)
   for k in range(1,6):
    var theta=k*PI/6.
    beam(Vector3(x,ground+2.873,.553),Vector3(x+.624*cos(theta),ground+2.873+.624*sin(theta),.553),.021,WOOD)
   if j!=1:
    box(x,foot,.5,w+.141,.128,.281,TRIM)
    box(x,foot+h*.5,.54,.064,h,.054,WOOD)
   for k in 3:box(x,ground+2.532+k*.146,.54,w,.035,.057,EBONY)
   if j==1:
    for s in S:box(x+s*.351,ground+1.366,.552,.029,2.247,.037,MILK)
  else:
   gate(x,2.439,2.879,EBONY,true)
   box(x,ground+2.881,.648,2.38,.544,.092,IVORY)
   plaque(x,ground+2.884,.714,"STOMATOLOGIA",.192,BROWN)
   parapet(x,ground+4.456,3.126,1.136,false)
   for k in 7:arc(x+(k-3)*.417,ground+4.972,1.172,.152,.236,.024,IRON,0.,TAU)
   plaque(x-1.693,ground+2.496,.273,"12",.212,IVORY)
 for k in 30:
  var x=L*(k+.5)/30.
  if k%5==2:box(x,eave_y-.769,.312,.438,.194,.154,BROWN)
  else:
   box(x,eave_y-.587,.354,.191,.396,.44,IVORY)
   dot(x,eave_y-.698,.592,.097,DUST)

func ochre_house():
 finish(4.017,Color("dfaf80"),Color("c89d86"),.427)
 for j in 4:
  var x=L*(j+.5)/4.
  for k in 3:plain_sash(x,ground+5.643+k*3.436,1.394,1.793,BROWN)
  if j==3:gate(x,1.892,3.132,BROWN)
  else:
   plain_sash(x,ground+2.002,1.504,2.517,BROWN)
   grill(x,ground+.767,.513,1.484,2.478)
   box(x,ground+.696,.505,1.736,.144,.412,BROWN)
   for n in 7:
    beam(Vector3(x,ground+2.604,.567),Vector3(x+.693*cos(n*PI/6.),ground+2.604+.592*sin(n*PI/6.),.567),.019,IRON,2)
  if j>=2:
   for k in 3:parapet(x,ground+4.531+k*3.436,2.237,1.043,false)

func gates():
 finish(3.721,Color("e3e1cf"),MARBLE)
 for j in 7:
  var x=L*(j+.67)/7.34
  var frame=BROWN if j in [0,1,6] else IVORY
  for k in 2:
   var y=ground+5.642+3.777*k
   trimmed(x,y,.375,1.274,2.278,false,frame)
   if k==1:box(x,y+1.236,.497,.26,.409,.248,MILK)
  box(x,ground+4.069,.34,1.459,.506,.149,CHALK)
  box(x,ground+4.075,.421,1.135,.292,.067,DUST)
  dot(x,ground+4.064,.476,.116,MILK)
 step_band(.5*L,ground+7.128,.357,L,TRIM)
 attic_vents(7,eave_y-.77)
 gate(.5*L,2.626,3.201,BROWN)
 for s in S:
  var x=L*(.5+s*.293)
  shop(x,6.268,2.878,4,BROWN,Shelf.SHOES if s>0 else Shelf.BOOKS,"OBUWIE" if s>0 else "KSIĄŻKI",Color("844733") if s>0 else SLAB)
  downpipe(L*(.488+s*.454),eave_y)

func balconies():
 finish(3.819,Color("dabba5"),BUFF,.397)
 for j in 3:
  var x=L*(j+.634)/3.268
  trimmed(x,ground+5.536,.392,1.427,2.453,true,BROWN)
  arc(x,ground+6.881,.54,.981,.664,.083,SLAB)
  trimmed(x,ground+9.458,.391,1.369,2.202,false,BROWN)
  step_band(x,ground+10.819,.374,1.767,MARBLE)
  box(x,ground+11.386,.295,2.066,.493,.148,MARBLE)
  box(x,ground+11.392,.388,1.793,.284,.063,APRON)
  if j==1:
   parapet(x,ground+4.255,2.429,1.042,false)
   portal(x,1.542,ground+3.089,.116,1,BROWN,false,.389,true)
  else:shop(x,2.683,3.07,2,BROWN,Shelf.SHOES)
 step_band(.5*L,ground+7.711,.349,L,MARBLE)
 box(.5*L,ground+3.493,.481,L-.701,.448,.179,Color("923736"))
 plaque(.5*L,ground+3.512,.601,"OBUWIE",.304,IVORY)

func shops():
 # The wide row opposite the shelter has paired groups of four axes.
 # Names record the Centropa street photograph, not current leases.
 finish(3.964,Color("d8c6a9"),Color("ddc7a6"))
 var axes=[.066,.174,.283,.389,.535,.647,.803,.899]
 var cornice=Color("90806e")
 for j in 8:
  var x=L*axes[j]
  for k in 2:
   var y=ground+5.721+k*3.794
   trimmed(x,y,.365,1.253,2.218,false,MILK)
   box(x,y+.617,.525,1.211,.064,.045,MILK)
   if k==0:
    step_band(x,y+1.388,.492,1.864,CHALK)
    box(x,y+1.567,.579,1.903,.089,.353,cornice)
    box(x,ground+4.189,.407,1.577,.487,.175,CHALK)
    box(x,ground+4.196,.503,1.292,.287,.067,DUST)
   else:
    box(x,y+1.245,.424,1.438,.116,.203,MARBLE)
    box(x,y+1.256,.52,.196,.248,.117,MILK)
  box(x,eave_y-.869,.327,.797,.448,.194,MILK)
  box(x,eave_y-.861,.46,.554,.277,.076,BROWN)
  box(x,eave_y-.623,.453,.848,.071,.215,MARBLE)
  if j in [1,5]:
   portal(x,1.284,ground+3.038,.088,1,WOOD,false,.397,true)
  else:
   var kind=Shelf.CERAMICS if j==0 else (Shelf.BREAD if j<=4 else Shelf.TEXTILES)
   shop(x,1.327 if j<6 else 1.615,3.019,1,BROWN,kind)
 step_band(.5*L,ground+7.61,.326,L,MARBLE)
 step_band(.5*L,ground+10.946,.349,L,MARBLE)
 for spec in [[.12,.166,"ZŁOTNIK   JUBILER","393d36"],[.337,.202,"STRUSINIANKA","3f3936"],[.531,.093,"PIEKARNIA","733e36"],[.857,.2,"4 PORY ROKU","aaa896"]]:
  var x=spec[0]*L
  box(x,ground+3.433,.444,spec[1]*L,.557,.179,Color(spec[3]))
  plaque(x,ground+3.427,.556,spec[2],minf(.277,spec[1]*L/spec[2].length()*.952),MILK if spec[0]<.8 else BROWN)
 for x in [L*.467,L-.068]:
  box(x,ground+6.075,.621,.119,12.493,.126,SLAB,2)
  for j in 7:box(x,ground+.482+j*1.829,.622,.155,.083,.162,BROWN,2)
 print("TW660 Shops5 ",JSON.stringify([axes.size(),L,ground,eave_y]))
