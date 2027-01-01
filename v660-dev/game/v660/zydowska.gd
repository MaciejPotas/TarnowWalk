extends "res://v660/schody.gd"

# MZB: Żydowska 2 (S, W), 3 (N), 4 (N, S), 5-7 (N).
# The upper joinery is set independently for each historic elevation.
const BISQUE=Color("dfbeae")
const ALMOND=Color("eddccd")
const APRICOT=Color("d9916a")
const ROSE=Color("e7c9c4")
const CARVED=Color("bc9e90")
const EBONY=Color("302927")
const LATTE=Color("d3b59b")

func streets(district):
 d=district
 rng.seed=204055
 address=2
 address=8
 m.group="Plac_Rybny_8_E08E"
 grades[m.group]=6.83
 school_front()
 address=2
 m.group="Zydowska_2_E08B"
 grades[m.group]=7.19
 number_two()
 address=3
 m.group="Zydowska_3_DDB2"
 grades[m.group]=6.576
 number_three()
 address=4
 m.group="Zydowska_4_D76E"
 grades[m.group]=6.916
 number_four()
 address=5
 m.group="Zydowska_5_DDE6"
 grades[m.group]=6.339
 number_five()
 address=6
 m.group="Krotka_6_D773"
 grades[m.group]=5.674
 short_six()
 number_six()
 install_fronts()

func level(x,z=.689):
 var site=pt(x,0.,z)
 return d.height(site.x,site.z)

func wall(top,split,tone,base,z=.164,flush_barrier=false):
 var bottom=level(L*.5)-1.68
 box(L*.5,(top+split)*.5,z,L+.004,top-split,.151,tone)
 box(L*.5,(split+bottom)*.5,z,L+.004,split-bottom,.151,base)
 step_band(L*.5,top-.084,z+.105,L,ALMOND)
 box(L*.5,top+.033,z+.214,L+.058,.066,.328,EBONY)
 if address!=4 or tone!=base:
  box(L*.5,split,z+.122,L,.125,.213,CARVED)
  box(L*.5,split+.081,z+.188,L,.049,.21,ALMOND)
 d.barrier(pt(.5*L,(bottom+split)*.5,z),Vector3(L,split-bottom,.151 if flush_barrier else z*2.+.181)).basis=f.basis

func downpipe(x,y):
 var low=level(x)+.048
 beam(Vector3(x,low,.57),Vector3(x,low+1.952,.57),.086,EBONY,2)
 beam(Vector3(x,low+1.952,.57),Vector3(x+.184,low+2.146,.567),.061,ASHLAR_BASE,2)
 beam(Vector3(x+.184,low+2.146,.567),Vector3(x+.184,y,.567),.061,ASHLAR_BASE,2)
 var clip=low+2.571
 while clip+.05<y:
  box(x+.184,clip,.476,.164,.043,.262,EBONY,2)
  clip+=2.262

# Curved head clipped to the spring line. Never draw the lower half
# of a disc through the glazing of the rectangular sash below.
func fan_head(x,y,z,r,c,kind=1):
 var layer=m.layer(kind)
 for i in 24:
  var a=PI*i/24.
  var b=PI*(i+1)/24.
  var u=x+r*cos(a)
  var v=x+r*cos(b)
  layer.quad(pt(u,y,z),pt(u,y+r*sin(a),z),pt(v,y+r*sin(b),z),pt(v,y,z),f.basis.z,c)

func plain_sash(x,y,w,b,wood,z=.323):
 box(x,y,z-.063,w+.205,b+.211,.123,CARVED)
 box(x,y,z,w+.039,b+.047,.133,wood)
 d.box(pt(x,y,z+.077),Vector3(w-.11,b-.123,.036),d.panes[1 if rng.randf()<.096 else 0],f.basis.get_euler().y)
 box(x,y,z+.12,.057,b,.067,wood)
 box(x,y+b*.238,z+.123,w,.076,.071,wood)
 box(x,y-b*.5-.027,z+.106,w+.206,.072,.191,ASHLAR_BASE)

func hatch(x,foot,head,w=1.18,bars=false):
 var b=head-foot
 var y=(head+foot)*.5
 box(x,y,.278,w+.105,b+.092,.092,ASHLAR_BASE)
 box(x,y,.342,w,b,.075,EBONY)
 box(x,y,.394,w-.101,b-.097,.038,Color("28292e"),2)
 if bars:grill(x,foot,.472,w,b)
 else:
  for j in 7:box(x,foot+(j+.5)*b/7.,.434,w-.057,b/7.-.022,.056,Color("37363a"),2)
  box(x,y,.472,.049,b,.041,IRON,2)
 box(x,foot-.048,.349,w+.162,.096,.292,ROCK)

func portal(x,w,head,rise,steps,tone,arch=false,z=.361,glazed=false):
 var floor_y=maxf(level(x-w*.44),maxf(level(x),level(x+w*.44)))
 var foot=floor_y+rise
 var b=head-foot
 if m.group in ["Plac_Rybny_8_E08E","Zydowska_6_E08C"]:
  var portal_key="E08C" if m.group=="Zydowska_6_E08C" else "E08E"
  d.storefronts[portal_key]=[pt(x,foot+b*.5,z+.091),f.basis.x,f.basis.z,w,b]
 if address==4:
  four_leaf(x,w,foot,head,glazed)
 elif glazed:
  # Glass and handles share one frame, with no solid leaf behind them.
  var mid=foot+b*.5
  box(x,mid,z,w+.237,b+.14,.148,ROCK)
  box(x,mid,z+.098,w,b,.133,tone)
  for s in S:
   var leaf=x+s*w*.25
   box(leaf,mid+.078,z+.181,w*.427,b-.316,.05,Color("3a4243"),2)
   for j in 3:box(leaf,foot+b*(.315+j*.21),z+.21,w*.434,.043,.041,tone)
   box(x+s*.092,foot+b*.442,z+.263,.043,.363,.067,GILD,2)
 else:
  door(x,foot,z,w,b,tone,arch)
 # Leave room for the player's centre on both shallow stone treads.
 var back=d.barrier(pt(x,(head+foot)*.5,.293 if address==4 else z+.091),Vector3(w+.162,b,.111 if address==4 else .234))
 back.basis=f.basis
 for j in steps:
  var lip=foot-j*rise/steps
  var depth=.324*(j+1)+.165
  var pos=z+depth*.5
  box(x,lip-.227,pos,w+.209,.454,depth,ROCK)
  box(x,lip-.037,pos+.012,w+.233,.074,depth+.024,LIME)
  d.barrier(pt(x,lip-.227,pos+.012),Vector3(w+.233,.454,depth+.024)).basis=f.basis

# Plac Rybny 10, photographs 2020/2021. The party line at the left
# carries the shared downpipe on D76E. Only one lamp belongs to No. 10.
func shutter2(x,low,high,w,hinge=-1.):
 var h=high-low
 var y=(high+low)*.5
 box(x,y,.477,w,h,.066,EBONY,2)
 for band in S:
  var hx=x+hinge*(w*.5-.026)
  var hy=y+band*h*.315
  box(hx,hy,.407,.072,.054,.214,IRON,2)
  box(hx-hinge*.108,hy,.553,.286,.043,.018,IRON,2)
  beam(Vector3(hx,hy-.081,.547),Vector3(hx,hy+.081,.547),.023,IRON,2,7)
 for s in S:
  box(x+s*(w*.5-.045),y,.522,.061,h,.039,IRON,2)
  for t in S:box(x,y+s*h*.245+t*h*.202,.522,w-.063,.047,.03,IRON,2)
  for t in S:
   beam(Vector3(x-w*.41,y+s*h*.245-t*h*.191,.54),Vector3(x+w*.41,y+s*h*.245+t*h*.191,.54),.009,IRON,2,6)

func pane2(x,w,low,high,tint):
 var y=(low+high)*.5
 var h=high-low
 box(x,y,.278,w,h,.068,EBONY,2)
 box(x,y,.319,w-.15,h-.164,.024,tint,3)
 d.box(pt(x,y,.34),Vector3(w-.154,h-.166,.013),d.panes[0],f.basis.get_euler().y)
 for s in S:
  box(x+s*(w*.5-.054),y,.349,.067,h,.057,EBONY,2)
  box(x,y+s*(h*.5-.054),.347,w,.066,.049,EBONY,2)
 box(x,low-.021,.377,w+.046,.054,.276,ASHLAR_BASE,2)

func threshold2(x,w,low,extension=0.):
 box(x,low-.147,.535+extension*.5,w+.072,.294,.563+extension,ROCK,2)
 box(x,low-.032,.547+extension*.5,w+.098,.064,.583+extension,LIME,2)
 d.barrier(pt(x,low-.147,.547+extension*.5),Vector3(w+.098,.294,.583+extension)).basis=f.basis
 box(x+w*.369,low+1.123,.387,.032,.308,.085,GILD,2)
 if d.measuring:print("TW_E08B_STEP ",JSON.stringify([pt(x,low,.547).x,pt(x,low,.547).z,x,low,w]))

func rybny10():
 plane(Vector2(283.425,-163.238),Vector2(268.935,-159.018))
 var split=4.101
 var top=21.159
 var light=Color("f2e7de")
 var pink=Color("eddaca")
 var rose=Color("d4a897")
 var low=level(L*.5)-1.559
 var lip=level(3.149,.88)+.128
 # No belt across the left pair. The storey break also drops here.
 box(split*.5,16.199,.142,split,9.92,.17,light)
 box((L+split)*.5,16.199,.142,L-split,9.92,.17,pink)
 box(L*.5,(low+11.25)*.5,.143,L,11.25-low,.17,rose)
 d.barrier(pt(L*.5,(low+11.25)*.5,.208),Vector3(L,11.25-low,.299)).basis=f.basis
 var holes=[[1.551,1.173,8.29,10.479],[3.149,1.209,lip,10.479]]
 four_course(low,11.293,Color("d9b8a7"),holes,0.,split)
 four_course(low,12.035,rose,[[5.402,1.183,8.347,10.489],[7.194,1.183,8.347,10.489],[13.965,.516,level(13.965)+.31,level(13.965)+.903]],split,L)
 step_band(L*.5,21.128,.33,L,ALMOND)
 box(.5*L,20.321,.283,L-.53,.091,.149,LATTE)
 box(.5*L,20.406,.273,L-.53,.056,.152,ALMOND)
 box(split*.5,11.298,.408,split,.074,.133,ALMOND)
 for y in [12.035,16.081]:
  box((split+L)*.5,y,.366,L-split,.112,.279,LATTE)
  box((split+L)*.5,y+.071,.414,L-split,.041,.219,ALMOND)
 var axes=[1.551,3.149,5.402,7.194,10.295,12.891]
 for i in 6:
  var x=axes[i]
  var w=1.189 if i<4 else 1.316
  for y in [14.012,18.066]:
   plain_sash(x,y,w,2.127,IVORY)
   for s in S:box(x+s*(w*.5+.053),y,.333,.077,2.289,.13,ALMOND)
   box(x,y+1.129,.347,w+.193,.079,.157,ALMOND)
  if i in [0,5]:
   box(x,20.694,.253,.57,.289,.069,ASHLAR_BASE)
   box(x,20.689,.294,.469,.211,.034,DARK)
   for j in 3:box(x,20.621+.069*j,.324,.45,.013,.028,IRON,2)
 pane2(1.551,1.173,8.29,10.479,Color("62716c"))
 pane2(3.149,1.209,lip,10.479,Color("485250"))
 threshold2(3.149,1.209,lip)
 box(3.149,lip+.195,.352,1.086,.375,.044,EBONY,2)
 shutter2(.593,8.29,10.479,.687,1.)
 for x in [5.402,7.194]:
  pane2(x,1.183,8.347,10.489,Color("566364"))
  box(x,9.37,.362,.973,.817,.021,Color("d5d3c4"),2)
  for j in 3:box(x,9.547-j*.176,.379,.708 if j==1 else .466,.036,.009,Color("785750"),2)
 for x in [4.487,6.298,8.109]:shutter2(x,8.347,10.489,.591)
 for s in S:shutter2(12.891+s*.299,8.327,10.494,.589,s)
 hatch(13.965,level(13.965)+.31,level(13.965)+.903,.516)
 iron_lamp(.671,10.973,1.029)
 display_light(.671,11.182,1.231,3.32,.497)
 var x=L-.091
 var y=level(x)
 beam(Vector3(x-.429,y+.036,.533),Vector3(x-.429,y+1.17,.533),.083,EBONY,2)
 beam(Vector3(x-.429,y+1.17,.533),Vector3(x,y+1.39,.533),.062,ASHLAR_BASE,2)
 beam(Vector3(x,y+1.39,.533),Vector3(x,21.14,.533),.062,ASHLAR_BASE,2)
 for j in 6:
  var clip=y+2.005+j*2.347
  if clip<20.93:box(x,clip,.369,.149,.038,.423,IRON,2)
 box(x-.429,y+.88,.45,.196,.056,.29,IRON,2)
 for sign_x in [9.643,14.363]:
  var ground=level(sign_x,.951)
  beam(Vector3(sign_x,ground-.1,.951),Vector3(sign_x,ground+3.038,.951),.03,IRON,2)
  box(sign_x,ground+2.735,.974,.499,.616,.059,ASHLAR_BASE,2)
  box(sign_x,ground+2.735,1.012,.454,.569,.019,Color("28518a"),2)
  plaque(sign_x,ground+2.735,1.028,"P",.397,IVORY)
  d.barrier(pt(sign_x,ground+1.49,.951),Vector3(.06,3.126,.06)).basis=f.basis
 # Visible roof silhouettes. Their setback is estimated from street photos.
 box(5.604,22.966,-3.908,2.214,2.382,1.055,Color("95877a"),2)
 box(5.604,24.133,-3.91,2.379,.102,1.143,EBONY,2)
 for s in S:
  for t in S:box(5.604+s*.973,24.339,-3.91+t*.419,.056,.392,.052,IRON,2)
 box(5.604,24.53,-3.91,2.617,.102,1.404,IRON,2)
 box(5.512,22.354,-2.015,1.063,1.421,1.387,ASHLAR_BASE,2)
 box(5.512,22.574,-1.301,.817,.689,.077,IVORY,2)
 box(5.512,22.574,-1.25,.698,.575,.039,Color("475454"),2)
 box(5.512,23.091,-2.013,1.236,.091,1.54,EBONY,2)
 box(8.852,22.78,-3.297,.525,1.618,.546,LATTE)
 box(8.852,23.574,-3.297,.639,.109,.631,IRON,2)


func south_two():
 plane(Vector2(274.845,-136.238),Vector2(289.435,-140.178))
 wall(20.475,12.113,ALMOND,BISQUE)
 step_band(L*.5,16.186,.341,L,LATTE)
 var low=level(L*.5)-1.4
 var home=level(7.38,.889)+.123
 var shop=level(11.04,.889)+.116
 four_course(low,12.097,BISQUE,[[4.12,.627,level(4.12)+.261,level(4.12)+.763],
  [7.38,1.102,home,10.44],[8.981,.627,level(8.981)+.261,level(8.981)+.763],
  [11.04,1.346,shop,10.427],[13.594,1.275,7.739,10.464]])
 for x in [1.32,4.501,7.728,9.685,11.776,13.859]:
  plain_sash(x,14.01,1.203,2.213,IVORY)
  plain_sash(x,18.022,1.224,2.159,IVORY)
  step_band(x,15.479,.359,1.464,ALMOND)
 for x in [4.12,8.981]:hatch(x,level(x)+.261,level(x)+.763,.627)
 four_leaf(7.38,1.102,home,10.44,false)
 threshold2(7.38,1.102,home)
 box(8.216,10.321,.453,.245,.312,.04,IVORY,2)
 plaque(8.216,10.321,.48,"2",.182,EBONY)
 box(5.148,level(5.148)+.469,.446,.754,.878,.044,ASHLAR_BASE,2)
 box(6.11,level(6.11)+1.373,.455,.442,.42,.061,LIME,2)
 dot(6.11,level(6.11)+1.373,.495,.123,Color("713534"),.038,2)
 for x in [1.51,3.98,5.51,7.993,9.503,12.868,14.601]:
  dot(x,9.667,.438,.064,IRON,.029,2)
  for j in 3:box(x,9.63+j*.036,.457,.089,.009,.012,LATTE,2)
 memory_two()
 pane2(11.04,1.346,shop,10.427,CHERRY)
 threshold2(11.04,1.346,shop)
 for y in [shop+.239,shop+.93,shop+1.619,9.782]:box(11.04,y,.356,1.244,.079,.063,CHERRY,2)
 for s in S:box(11.04+s*.543,(shop+10.427)*.5,.356,.072,10.427-shop,.062,CHERRY,2)
 pane2(13.594,1.275,7.739,10.464,EBONY)
 for j in 6:box(13.594+(j-2.5)*.177,9.1,.381,.012,2.596,.014,IRON,2)
 for y in [8.194,9.116,10.038]:box(13.594,y,.388,1.178,.016,.018,IRON,2)
 for j in 3:
  var cx=13.594+(j-1)*.34
  for s in S:arc(cx+s*.076,8.193,.408,.069,.046,.008,GILD,0.,TAU)
  box(cx,8.209,.405,.035,.012,.014,GILD,2)
 plaque(13.594,10.781,.456,"OPTYK",.247,EBONY)
 four_spout(L-.164,20.435,false)
 var original=f
 var sx=12.231
 box(sx,11.245,.456,.136,.627,.088,IRON,2)
 beam(Vector3(sx,11.502,.444),Vector3(sx,11.502,1.689),.021,IRON,2)
 box(sx,10.926,1.323,.096,1.008,.492,EBONY,2)
 box(sx,10.926,1.323,.115,.925,.421,IVORY,2)
 for z in [1.159,1.484]:box(sx,11.454,z,.016,.091,.022,IRON,2)
 f=original*Transform3D(Basis(Vector3.UP,-PI*.5),Vector3(sx,0.,0.))
 arc(.718,11.269,0.,.208,.197,.016,IRON,-.27*PI,PI*1.41)
 arc(.991,11.398,0.,.093,.096,.014,IRON,0.,TAU)
 arc(1.335,11.379,0.,.198,.099,.013,IRON)
 for s in S:
  f=original*Transform3D(Basis(Vector3.UP,s*PI*.5),Vector3(sx+s*.065,10.926,1.323))
  for j in 5:plaque(0.,.364-.162*j,.002,"OPTYK"[j],.143,Color("921520"))
  for side in S:arc(side*.072,-.389,.009,.067,.041,.009,EBONY,0.,TAU)
 f=original
 display_light(sx,10.746,1.638,2.993,.478)
 display_light(7.389,10.673,1.012,3.319,.423)

func memory_two():
 var x=2.721
 var low=level(x)
 var top=low+2.86
 var bronze=Color("4b4438")
 box(x,top-.299,.448,.603,.609,.043,bronze,2)
 fan_head(x,top,.472,.301,bronze,2)
 arc(x,top,.487,.283,.28,.014,IRON)
 for s in S:
  box(x+s*.128,top-.313,.476,.227,.486,.023,EBONY,2)
  fan_head(x+s*.128,top-.07,.486,.113,EBONY,2)
  for j in 6:box(x+s*.128,top-.151-j*.058,.492,.166,.008,.009,bronze,2)
  beam(Vector3(x+s*.676,top-.161,.44),Vector3(x+s*.622,top-.298,.518),.021,IRON,2)
  box(x+s*.143,top-.736,.452,.22,.031,.028,bronze,2)
  var pole=x-.297+s*.824
  beam(Vector3(pole,low-.081,.686),Vector3(pole,low+1.858,.686),.031,IRON,2)
  d.barrier(pt(pole,low+.861,.686),Vector3(.069,1.898,.069)).basis=f.basis
 for j in 5:
  var y=low+1.692-j*.248
  box(x-.297,y,.686,1.619,.223,.061,Color("462d28"),2)
  plaque(x-.291,y,.723,["Cmentarz żydowski","Bima","Muzeum","Mauzoleum gen. J. Bema","P    i"][j],.077,IVORY)
  if j==3:
   box(x-.963,y,.728,.012,.129,.014,IVORY,2)
   for s in S:box(x-.963+s*.021,y+.04,.728,.011,.063,.014,IVORY,2,s*.697)
   continue
  var sign_dir=1. if j<3 else -1.
  box(x-.963,y,.728,.129,.012,.014,IVORY,2)
  for s in S:box(x-.963+sign_dir*.04,y+s*.021,.728,.063,.011,.014,IVORY,2,-s*sign_dir*.697)
 d.barrier(pt(x-.297,low+1.195,.686),Vector3(1.619,1.214,.062)).basis=f.basis

func piekarska(side):
 var low=level(L*.5)-1.4
 if side==0:
  var lip=level(1.997,.9)+.127
  var left=level(9.314,.9)+.119
  var right=level(13.149,.9)+.114
  four_course(low,12.065,Color("d59878"),[
   [1.997,1.329,lip,10.527],[5.734,1.521,8.209,10.465],
   [9.314,1.416,left,10.917],[13.149,1.418,right,10.917]])
  four_leaf(1.997,1.329,lip,10.527,false)
  threshold2(1.997,1.329,lip,.09)
  for s in S:shutter2(1.997+s*.341,lip+.02,10.541,.679,s)
  d.barrier(pt(1.997,(lip+10.54)*.5,.477),Vector3(1.361,10.54-lip,.066)).basis=f.basis
  pane2(5.734,1.521,8.209,10.465,IRON)
  for s in S:shutter2(5.734+s*1.126,8.209,10.465,.724,-s)
  for pair in [[9.314,left],[13.149,right]]:
   var x=pair[0]
   pane2(x,1.416,pair[1],10.207,EBONY)
   threshold2(x,1.416,pair[1])
   fan_head(x,10.205,.318,.709,Color("744432"),2)
   for j in 20:
    var a=PI*j/20.
    var b=PI*(j+1)/20.
    var u=x+.71*cos(a)
    var v=x+.71*cos(b)
    var y=10.205+.71*sin(a)
    var z=10.205+.71*sin(b)
    m.layer(1).quad(pt(v,z,.427),pt(u,y,.427),pt(u,10.941,.427),pt(v,10.941,.427),f.basis.z,Color("d59878"))
    var n=f.basis*Vector3(-cos((a+b)*.5),-sin((a+b)*.5),0.)
    m.layer(1).quad(pt(u,y,.304),pt(v,z,.304),pt(v,z,.427),pt(u,y,.427),n,Color("ba7759"))
   box(x,10.196,.396,1.428,.077,.112,EBONY,2)
   box(x,pair[1]+.186,.368,1.337,.309,.056,EBONY,2)
   box(x,9.693,.36,1.354,.056,.054,EBONY,2)
   for s in S:shutter2(x+s*1.102,pair[1],10.209,.713,-s)
  four_spout(L-.146,21.14,false)
 else:
  # Common transom across the large display and the door nearest Zydowska.
  var lip=level(5.66,.88)+.117
  four_course(low,12.065,Color("edc7b0"),[[2.846,4.117,7.994,10.431],[5.66,1.409,lip,10.431]])
  pane2(2.846,4.117,7.994,10.431,EBONY)
  pane2(5.66,1.409,lip,10.431,EBONY)
  threshold2(5.66,1.409,lip)
  box(4.932,9.209,.445,.087,2.452,.057,EBONY,2)
  box(3.579,9.859,.453,5.592,.071,.061,EBONY,2)
  for x in [2.148,3.535]:box(x,9.203,.359,.067,2.339,.042,EBONY,2)
  for j in 3:
   var x=1.472+j*1.377
   box(x,8.328,.363,.954,.417,.027,ALMOND,2)
   for k in 3:box(x+(k-1)*.201,8.385,.389,.121,.137,.025,[LATTE,CARVED,ROSE][k],2)
  box(5.66,lip+.127,.36,1.314,.211,.047,EBONY,2)
  box(5.66,8.211,.361,1.314,.057,.032,EBONY,2)
  four_spout(L-.176,20.48,false)

static func shops_two():
 return [[Vector3(274.845,0.,-136.238),Vector3(289.435,0.,-140.178),[7.38,11.04]],
  [Vector3(283.425,0.,-163.238),Vector3(268.935,0.,-159.018),[3.149]],
  [Vector3(268.935,0.,-159.018),Vector3(272.285,0.,-144.298),[1.997,9.314,13.149]],
  [Vector3(272.285,0.,-144.298),Vector3(274.265,0.,-136.558),[5.66]]]

static func walks_two(space):
 var routes=[]
 var probes=[]
 for face in shops_two():
  var a=face[0]
  var b=face[1]
  var axis=a.direction_to(b)
  var out=axis.cross(Vector3.UP)
  for offset in [1.419,1.641,1.841]:
   routes.append([a+out*offset,b+out*offset,ceili(a.distance_to(b)*12.)])
  for x in face[2]:
   for dx in [-.251,0.,.251]:
    var base=a+axis*(x+dx)
    routes.append([base+out*2.016,base+out*1.272,17])
    var row=[]
    for z in [.681,.976]:
     var start=base+out*z
     var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(start+Vector3.UP*8.15,start+Vector3.UP*5.61,1))
     if not hit:return false
     row.append(hit.position.y)
    for y in [7.839,8.514,9.613]:
     var point=base+Vector3.UP*y
     var ray=space.intersect_ray(PhysicsRayQueryParameters3D.create(point+out*1.78,point-out*.051,1))
     if not ray:return false
     row.append((ray.position-point).dot(out))
    probes.append(row)
 print("TW_E08B_PORTALS ",JSON.stringify(probes))
 # Piekarska exceeds the default ray origin of 7.451 m.
 for route in routes:
  route[0]+=Vector3.UP
  route[1]+=Vector3.UP
 return preload("res://v660/wekslarska13.gd").check_tracks(space,routes,"TW_E08B_FOOT ")

func number_two():
 south_two()
 rybny10()
 for side in 2:
  var mid=Vector2(272.285,-144.298)
  if side==0:plane(Vector2(268.935,-159.018),mid)
  else:plane(mid,Vector2(274.265,-136.558))
  var top=21.143 if side==0 else 20.48
  wall(top,12.102,ALMOND,Color("c68e73"))
  step_band(.5*L,16.13,.321,L,LATTE)
  var count=4 if side==0 else 2
  for i in count:
   var x=L*(i+.53)/count
   plain_sash(x,14.206,1.213,2.175,IVORY)
   plain_sash(x,18.035,1.224,2.087,IVORY)
   step_band(x,15.632,.321,1.557,ALMOND)
  piekarska(side)
 plane(Vector2(274.265,-136.558),Vector2(274.845,-136.238))
 wall(20.495,12.102,ALMOND,BISQUE)

# https://mzb.tarnow.pl/strona/39-zydowska, north elevations after restoration.
# Keep the registered shell at z=0. Cut out real jambs and soffits in the
# street finish, without running a plaster strip through the door leaves.
func pier(left,right,low,top,tone):
 if right-left<.002 or top-low<.002:return
 var center=(left+right)*.5
 var mid=(low+top)*.5
 box(center,mid,.255,right-left,top-low,.31,tone)
 var collider=d.barrier(pt(center,mid,.255),Vector3(right-left,top-low,.31))
 collider.basis=f.basis
 for i in 9:
  var seam=7.174+i*.576 if address==3 else 6.557+i*.529
  if seam<low+.017 or seam>top-.017:continue
  box(center,seam,.411,right-left,.018,.009,tone.darkened(.21))
  box(center,seam-.014,.411,right-left,.009,.011,tone.lightened(.087))

func recessed_wall(top,split,tone,base,openings):
 var low=level(L*.5)-1.68
 box(.5*L,(top+split)*.5,.164,L+.004,top-split,.151,tone)
 step_band(.5*L,top-.084,.269,L,ALMOND)
 box(.5*L,top+.033,.378,L+.058,.066,.328,EBONY)
 box(.5*L,split,.298,L,.116,.335,CARVED)
 box(.5*L,split+.081,.362,L,.051,.297,ALMOND)
 var last=0.
 for opening in openings:
  var x=opening[0]
  var w=opening[1]
  var sill=opening[2]
  var head=opening[3]
  var left=x-w*.5
  var right=x+w*.5
  pier(last,left,low,split,base)
  pier(left,right,low,sill,base)
  pier(left,right,head,split,base)
  var mid=(head+sill)*.5
  for side in S:
   box(x+side*(w*.5-.011),mid,.246,.024,head-sill,.317,base.darkened(.069))
  box(x,head-.008,.257,w,.024,.299,base.darkened(.145))
  var slab=d.barrier(pt(x,mid,.128),Vector3(w,head-sill,.104))
  slab.basis=f.basis
  last=right
 pier(last,L,low,split,base)

func entry_leaf(x,w,foot,head,tone,steps,rise,has_glass):
 var height=head-foot
 var transom=.608 if has_glass else 0.
 var h=height-transom
 box(x,foot+height*.5,.123,w-.039,height,.069,tone.darkened(.39))
 if has_glass:
  box(x,head-transom*.5,.17,w-.163,transom-.107,.026,Color("58696a"),3)
  box(x,head-transom,.174,w-.053,.083,.061,tone)
 for side in S:
  var u=x+side*(w-.132)*.25
  box(u,foot+h*.5,.161,(w-.161)*.5,h-.071,.036,tone)
  for j in 3:
   var y=foot+h*(j+.5)/3.
   box(u,y,.184,(w-.364)*.5,h/3.-.124,.024,tone.darkened(.24))
   box(u,y,.202,(w-.423)*.5,h/3.-.184,.031,tone.lightened(.045))
  box(x+side*(w*.5-.061),foot+h*.5,.185,.069,h,.064,tone)
 box(x,foot+h*.5,.191,.043,h,.042,tone.darkened(.26))
 box(x-.104,foot+1.068,.235,.034,.247,.043,GILD,2)
 box(x-.148,foot+1.119,.265,.133,.029,.045,GILD,2)
 for j in steps:
  var lip=foot-j*rise/steps
  var length=.342+.297*(j+1)
  var pos=.119+length*.5
  box(x,lip-.211,pos,w+.028,.407,length,ROCK)
  box(x,lip-.034,pos+.012,w+.06,.068,length+.024,LIME)
  d.barrier(pt(x,lip-.207,pos+.012),Vector3(w+.06,.414,length+.024)).basis=f.basis

func recessed_window(x,w,sill,head,grille):
 var h=head-sill
 var mid=(head+sill)*.5
 box(x,mid,.131,w-.034,h,.069,EBONY)
 box(x,mid,.17,w-.146,h-.128,.036,Color("617078"),3)
 box(x,mid+h*.22,.207,w-.084,.067,.041,EBONY)
 box(x,mid-h*.13,.209,.047,h*.668,.041,EBONY)
 box(x,sill-.022,.295,w+.074,.076,.461,ROCK)
 if grille:
  for k in 6:box(x+(k-2.5)*.155,mid,.267,.018,h,.024,IRON,2)
  for y in [.16,.5,.844]:box(x,sill+y*h,.258,w,.027,.039,IRON,2)

func number_three():
 plane(Vector2(299.815,-135.498),Vector2(292.035,-134.108))
 var stair=level(3.578)+.397
 var gate=level(6.426)+.157
 recessed_wall(17.141,11.842,Color("f3e5cb"),Color("e8d5bc"),[
  [1.257,1.013,7.554,10.278],[3.578,1.114,stair,10.317],[6.426,1.439,gate,10.522]])
 for x in [1.257,3.578,6.426]:
  plain_sash(x,14.476,1.287,2.336,EBONY)
  step_band(x,13.164,.314,1.387,LATTE)
 recessed_window(1.257,1.013,7.554,10.278,false)
 entry_leaf(3.578,1.114,stair,10.317,CHERRY,4,.397,false)
 entry_leaf(6.426,1.439,gate,10.522,Color("582e23"),1,.157,true)
 for x in [4.689,5.327]:
  box(x,7.309,.424,.556,.712,.046,Color("d4c8b7"))
  box(x,7.309,.456,.492,.645,.029,Color("9d9b94"))
  for i in 7:box(x,7.536-i*.046,.476,.384,.015,.013,Color("a7a5a3"),2)
 box(6.426,10.209,.162,1.254,.512,.033,Color("4a5656"),3)
 signboard(7.481,10.798,.449,.362,"3",.16,LIME,STOUT)
 iron_lamp(7.292,11.223,1.027)
 downpipe(.099,17.196)
 details_three(stair,gate)

func details_three(stair,gate):
 # The post box belongs on the left reveal, under the green plaque in street views.
 var frame=f
 for s in S:
  box(3.578+s*.621,(stair+10.317)*.5,.519,.128,10.317-stair,.245,Color("ead8bc"))
  box(3.578+s*.555,(stair+10.317)*.5,.418,.037,10.317-stair,.446,Color("c4a682"))
  for j in 9:
   var y=7.174+j*.576
   if y>stair and y<10.317:box(3.578+s*.621,y,.642,.126,.019,.012,Color("b19c84"))
 box(3.578,10.373,.519,1.37,.112,.245,Color("ead8bc"))
 box(3.578,10.291,.409,1.114,.049,.464,Color("b59a79"))
 f=Transform3D(frame.basis*Basis(Vector3.UP,PI*.5),frame*Vector3(3.047,0.,.426))
 box(0.,8.596,.043,.296,.402,.086,Color("923428"))
 box(0.,8.718,.096,.247,.037,.021,EBONY)
 box(0.,8.783,.046,.314,.03,.127,Color("ae4434"))
 plaque(0.,8.596,.097,"POCZTA",.052,IVORY)
 f=frame
 box(2.404,9.086,.437,.514,.426,.051,LIME)
 box(2.404,9.086,.473,.468,.378,.029,Color("374c43"))
 for i in 3:box(2.404,9.15-i*.065,.492,.302 if i<2 else .2,.013,.012,LIME)
 box(2.403,7.625,.436,.307,.318,.041,EBONY)
 for j in 6:box(2.403,7.515+.044*j,.461,.269,.013,.013,ASH)
 box(2.421,7.149,.457,.294,.342,.109,Color("d4a557"))
 box(2.421,7.149,.52,.248,.292,.034,Color("e2be69"))
 dot(2.49,7.113,.55,.019,IRON)
 # Glazed upper panels and a divided transom above the timber doors.
 for s in S:
  var x=6.426+s*.327
  box(x,9.402,.214,.524,.776,.042,Color("442922"))
  box(x,9.402,.239,.458,.705,.016,Color("4a585c"),3)
  box(x,9.622,.248,.459,.028,.017,WOOD)
 box(6.426,10.213,.201,.043,.536,.033,WOOD)
 box(7.429,7.541,.446,.223,.521,.063,EBONY)
 for j in 7:box(7.429,7.34+j*.065,.482,.191,.018,.021,ASH)
 box(7.292,11.132,.431,.129,.505,.108,IRON)
 for i in 3:
  var y=11.141+i*.007
  for j in 14:
   var a=j*TAU/14.
   var b=(j+1)*TAU/14.
   var z=.554+i*.144
   beam(Vector3(7.292,y+.07*sin(a),z+.069*cos(a)),Vector3(7.292,y+.07*sin(b),z+.069*cos(b)),.012,IRON,2)
 if d.measuring:print("TW_DDB2_ENTRY ",JSON.stringify([stair,gate,L]))
 roof_three()

func roof_three():
 for span in [
  [Vector2(299.815,-135.498),Vector2(301.2,-129.78),17.174,20.624],
  [Vector2(301.2,-129.78),Vector2(302.375,-124.898),20.624,19.324],
  [Vector2(302.375,-124.898),Vector2(300.365,-124.318),19.324,19.274],
  [Vector2(300.365,-124.318),Vector2(300.415,-124.158),19.274,19.234],
  [Vector2(300.415,-124.158),Vector2(294.975,-122.698),19.234,19.124],
  [Vector2(294.975,-122.698),Vector2(293.5,-128.45),19.124,20.664],
  [Vector2(293.5,-128.45),Vector2(292.035,-134.108),20.664,17.234]]:
  plane(span[0],span[1])
  # Match all return endpoints on the cadastral line including the 168 mm jog.
  m.layer(1).quad(pt(0.,17.123,0.),pt(L,17.123,0.),pt(L,span[3],0.),pt(0.,span[2],0.),-f.basis.z,Color("ebdeca"))
  if span[0].y>-125. and span[1].y>-125.:
   beam(Vector3(0.,span[2],-.033),Vector3(L,span[3],-.033),.044,SLATE)
  if span[0]==Vector2(300.415,-124.158):
   box(.24,18.181,-.19,.107,2.067,.117,IRON)
   box(.24,19.198,-.116,.116,.094,.237,IRON)
   box(.68,9.878,-.11,.149,.565,.108,IRON)

static func walk3(space):
 var a=Vector3(299.815,0.,-135.498)
 var b=Vector3(292.035,0.,-134.108)
 var v=a.direction_to(b)
 var out=v.cross(Vector3.UP)
 var routes=[]
 for offset in [2.148,2.354,2.591]:
  routes.append([a+out*offset,b+out*offset,146])
 var heights=[]
 for x in [3.578,6.426]:
  for dx in [-.201,0.,.201]:
   var start=a+v*(x+dx)
   var end=2.078 if x<5. else 1.196
   routes.append([start+out*(end+.837),start+out*end,23])
   var sample=[]
   for z in ([.633,.93,1.227,1.524,1.831] if x<5. else [.633,.867]):
    var point=start+out*z
    var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(point+Vector3.UP*7.7,point+Vector3.UP*5.,1))
    if not hit:return false
    sample.append(hit.position.y)
   var eye=start+Vector3.UP*8.116
   var door=space.intersect_ray(PhysicsRayQueryParameters3D.create(eye+out*1.31,eye-out*.1,1))
   if not door:return false
   sample.append((door.position-eye).dot(out))
   heights.append(sample)
 print("TW_DDB2_STEPS ",JSON.stringify(heights))
 return preload("res://v660/wekslarska13.gd").check_tracks(space,routes,"TW_DDB2_FOOT ")

func four_leaf(x,w,foot,head,glazed):
 var h=head-foot
 var y=foot+h*.5
 box(x,y,.284,w,h,.076,EBONY,2)
 box(x,head-.275,.33,w-.18,.391,.024,Color("3a4246"),3)
 box(x,head-.529,.34,w,.076,.059,EBONY,2)
 if glazed:
  square_iron(x,foot,head)
 else:
  for j in 4:
   var v=foot+.121+(h-.773)*(j+.5)/4.
   box(x,v,.331,w-.186,(h-.773)*.25-.045,.029,Color("392f2a"),2)
   box(x,v,.35,w-.262,(h-.773)*.25-.127,.023,Color("281f1e"),2)
 box(x+w*.39,foot+1.02,.405,.043,.29,.108,IRON,2)

# Build the outer coat in courses, leaving the jambs open to the
# separate timber frames. The original structural wall remains behind.
func four_course(low,high,tone,holes,left=0.,right=-1.):
 if right<0.:right=L
 for opening in holes:
  var x=opening[0]
  var w=opening[1]
  var sill=opening[2]
  var head=opening[3]
  var edge=x-w*.5
  box((left+edge)*.5,(low+high)*.5,.331,edge-left,high-low,.19,tone)
  box(x,(low+sill)*.5,.331,w,sill-low,.19,tone)
  box(x,(head+high)*.5,.331,w,high-head,.19,tone)
  box(x,head-.008,.334,w,.022,.183,tone.darkened(.29))
  for side in S:
   box(x+side*(w*.5-.006),(sill+head)*.5,.332,.018,head-sill,.184,tone.darkened(.103))
  left=x+w*.5
 box((left+right)*.5,(low+high)*.5,.331,right-left,high-low,.19,tone)

func four_sash(x,y,w,h,upper):
 var timber=CHERRY if upper else EBONY
 box(x,y,.261,w,h,.041,timber,2)
 # Keep the same random draws as plain_sash on both elevations.
 d.box(pt(x,y,.293),Vector3(w-.149,h-.15,.025),d.panes[1 if rng.randf()<.096 else 0],f.basis.get_euler().y)
 for side in S:
  box(x+side*(w*.5-.053),y,.313,.067,h,.058,timber,2)
  box(x,y+side*(h*.5-.061),.317,w,.078,.054,timber,2)
 if upper:
  box(x,y,.318,.074,h,.065,timber,2)
  box(x,y+h*.236,.332,w,.101,.064,timber,2)
  box(x,y+h*.236-.064,.356,w,.019,.036,timber.lightened(.18),2)
  for side in S:box(x+side*.056,y-h*.09,.36,.016,h*.64,.024,timber.darkened(.25),2)
 box(x,y-h*.5-.017,.384,w+.047,.037,.296,IRON,2)

func four_upper(low,top,x1,x2,centres,w,h,tone):
 var start=low
 for j in centres.size():
  var y=centres[j]
  var finish=top if j==centres.size()-1 else (y+centres[j+1])*.5
  four_course(start,finish,tone,[[x1,w,y-h*.5,y+h*.5],[x2,w,y-h*.5,y+h*.5]])
  start=finish
 for x in [x1,x2]:
  for y in centres:four_sash(x,y,w,h,true)
 if centres.size()==2:
  box(L*.5,low,.453,L,.117,.185,Color("ab9080"))
  box(L*.5,low+.077,.481,L,.043,.199,ALMOND)
 box(L*.5,top-.109,.465,L,.135,.158,ALMOND)

static func four_walk(space):
 var routes=[]
 var entries=[]
 for face in [[Vector3(289.435,0.,-140.178),Vector3(293.845,0.,-141.258),1.091],[Vector3(287.085,0.,-163.938),Vector3(283.425,0.,-163.238),1.372]]:
  var a=face[0]
  var b=face[1]
  var axis=a.direction_to(b)
  var out=axis.cross(Vector3.UP)
  for offset in [1.32,1.58,1.85]:
   routes.append([a+out*offset,b+out*offset,64])
  for dx in [-.29,0.,.29]:
   var start=a+axis*(face[2]+dx)
   routes.append([start+out*2.35,start+out*1.24,21])
   var sample=[]
   for z in [.669,.976]:
    var point=start+out*z
    var top=space.intersect_ray(PhysicsRayQueryParameters3D.create(point+Vector3.UP*7.61,point+Vector3.UP*5.,1))
    if not top:return false
    sample.append(top.position.y)
   for y in [7.54,8.314,9.112]:
    var eye=start+Vector3.UP*y
    var door=space.intersect_ray(PhysicsRayQueryParameters3D.create(eye+out*1.92,eye,1))
    if not door:return false
    sample.append((door.position-eye).dot(out))
   entries.append(sample)
 print("TW_D76E_PORTALS ",JSON.stringify(entries))
 return preload("res://v660/wekslarska13.gd").check_tracks(space,routes,"TW_D76E_FOOT ")

func four_spout(x,top,branch):
 var base=level(x)+.041
 var metal=Color("929590")
 beam(Vector3(x,base,.519),Vector3(x,base+1.231,.519),.081,EBONY,2)
 beam(Vector3(x,base+1.231,.519),Vector3(x,top,.519),.063,metal,2)
 for band in [.202,1.121,1.23,2.38,4.213,6.21,8.48,10.36,12.77]:
  if base+band>top-.09:continue
  if address==2:box(x,base+band,.4,.154,.038,.382,IRON,2)
  else:box(x,base+band,.484,.154,.038,.214,IRON,2)
 if branch:
  beam(Vector3(x,top-.691,.519),Vector3(x+.223,top-.683,.519),.056,metal,2)
  beam(Vector3(x+.223,top-.683,.519),Vector3(x+.302,top-.418,.451),.056,metal,2)
  beam(Vector3(x+.302,top-.418,.451),Vector3(x+.302,top-.383,.189),.056,metal,2)

func square_iron(x,foot,head):
 var mid=(foot+head)*.5
 var glass=Color("596261")
 var steel=Color("272525")
 box(x,mid-.095,.328,.819,head-foot-1.09,.031,glass,3)
 box(x,foot+.225,.339,.881,.379,.043,Color("3a312d"),2)
 for s in S:
  for i in [1.,3.]:
   box(x+s*i*.102,mid-.095,.356,.013,head-foot-1.094,.019,steel,2)
  for y in [mid-.574,mid+.172]:
   for j in 2:
    var cy=y+j*.348
    var u=Vector3(x,cy,.369)
    var v=u+Vector3(s*.236,.174,0.)
    beam(u,v,.009,steel,2,6)
    beam(v,u+Vector3(0.,.348,0.),.009,steel,2,6)
  arc(x+s*.115,head-.301,.356,.129,.124,.009,steel,0.,1.62*PI)
  arc(x+s*.319,head-.322,.352,.071,.085,.008,steel,-PI*.55,PI*.96)
  arc(x+s*.221,mid+.062,.372,.128,.116,.009,steel,-PI*.73,PI*.89)
 for y in [mid-.574,mid+.136,mid+.524]:
  box(x,y,.364,.845,.017,.024,steel,2)
 box(x,head-.283,.36,.014,.383,.017,steel,2)

func number_four():
 plane(Vector2(289.435,-140.178),Vector2(293.845,-141.258))
 var peach=Color("dfaa82")
 var rust=Color("bd6b40")
 wall(17.409,10.867,peach,rust)
 four_upper(10.867,17.409,1.107,3.358,[12.417,15.419],1.177,1.907,peach)
 four_course(level(L*.5)-1.68,10.867,rust,[[1.091,1.182,6.716,9.808],[3.323,1.212,7.611,9.655]])
 portal(1.091,1.182,9.808,.078,1,EBONY)
 four_sash(3.323,8.633,1.212,2.044,false)
 box(3.323,7.123,.454,1.154,.664,.076,EBONY,2)
 box(3.323,7.123,.501,.017,.624,.026,IRON,2)
 box(3.014,7.329,.501,.357,.084,.026,Color("b89848"),2)
 box(2.139,7.976,.449,.409,.51,.069,ROCK)
 box(2.139,7.976,.495,.28,.333,.032,IRON,2)
 dot(2.139,7.976,.527,.072,Color("983e30"))
 box(3.323,8.633,.311,1.059,1.866,.008,Color("815346"),2)
 box(3.063,7.959,.319,.399,.305,.006,IVORY,2)
 box(3.473,7.294,.501,.061,.116,.026,ASHLAR_BASE,2)
 box(1.091,10.142,.447,.196,.219,.035,IVORY,2)
 plaque(1.091,10.142,.47,"4",.131,EBONY)
 four_spout(L-.263,17.408,false)
 plane(Vector2(287.085,-163.938),Vector2(283.425,-163.238))
 # Survey eave rises from 20.084 to 20.154 on this side of the ridge.
 var tint=Color("dc9268")
 wall(20.116,10.181,tint,tint)
 four_upper(10.181,20.116,1.372,2.923,[12.111,15.147,18.251],.954,1.659,tint)
 four_course(level(L*.5)-1.68,10.181,tint,[[1.372,1.061,level(1.372)-.15,9.837],[2.923,.934,8.013,9.613]])
 portal(1.372,1.061,9.837,.121,1,EBONY,false,.361,true)
 four_sash(2.923,8.813,.934,1.6,false)
 box(2.923,8.351,.313,.39,.243,.009,Color("c9c4b8"),2)
 four_spout(L-.074,20.14,true)

func number_five():
 plane(Vector2(309.255,-137.348),Vector2(299.815,-135.498))
 var left=level(1.193)+.137
 var right=level(8.522)+.137
 recessed_wall(17.854,10.017,Color("efd2cc"),Color("e7c4b8"),[
  [1.193,1.366,left,9.189],[4.086,1.063,7.124,9.233],
  [6.359,1.063,7.124,9.233],[8.522,1.073,right,9.189]])
 step_band(.5*L,13.615,.331,L,CARVED)
 step_band(.5*L,9.848,.459,L,Color("bb9385"))
 box(.5*L,10.43,.345,L,.061,.291,ALMOND)
 box(.5*L,10.366,.344,L,.041,.226,CARVED)
 for ledge in [[10.094,1.342,.269],[10.158,1.433,.346],[10.241,1.524,.413],[10.314,1.581,.444]]:
  box(5.194,ledge[0],.327,ledge[1],.093,ledge[2],Color("d3aa9f"))
 for x in [4.086,6.359]:
  if x>5.:
   box(x,6.809,.434,.311,.325,.068,EBONY)
   continue
  box(x,6.779,.434,.775,.571,.069,Color("98766b"))
  box(x,6.779,.471,.689,.488,.029,EBONY)
  for n in 9:box(x+(n-4)*.071,6.779,.499,.021,.469,.024,IRON,2)
 for j in 4:
  var x=[1.193,4.086,6.359,8.522][j]
  plain_sash(x,11.648,1.114,1.711,IVORY)
  plain_sash(x,15.094,1.02,1.626,IVORY)
  step_band(x,12.983,.33,1.526,CARVED)
  for s in S:
   beam(Vector3(x,12.813,.512),Vector3(x+.614*s,12.586,.512),.038,ALMOND)
  if j==0 or j==3:entry_leaf(x,1.366 if j==0 else 1.073,left if j==0 else right,9.189,DARK_OAK,1,.137,true)
  else:recessed_window(x,1.063,7.124,9.233,false)
  if j%2==1:box(x,17.022,.269,.588,.184,.076,ASHLAR_BASE)
 finish_five()
 roof_five()

func finish_five():
 # Fit the stepped cornice to the eave rather than scaling the window axes.
 for j in 4:
  var x=[1.193,4.086,6.359,8.522][j]
  for s in S:
   box(x+s*.651,11.704,.292,.121,1.957,.164,LATTE)
   box(x+s*.704,11.704,.36,.027,1.965,.059,ALMOND)
   box(x+s*.576,15.137,.275,.082,1.807,.126,LATTE)
  box(x,15.989,.312,1.328,.115,.218,ALMOND)
  box(x,16.065,.335,1.366,.042,.292,CARVED)
  if j==0 or j==3:
   box(x,9.575,.419,.233,.124,.03,ALMOND)
  var w=[1.366,1.063,1.063,1.073][j]
  var sill=level(x)+.137 if j==0 or j==3 else 7.124
  var head=9.189 if j==0 or j==3 else 9.233
  for s in S:
   box(x+s*(w*.5-.026),.5*(sill+head),.304,.027,head-sill,.196,Color("eedad0"))
  box(x,head-.03,.298,w-.043,.029,.193,ALMOND)
  if d.measuring:print("TW_DDE6_RECESS ",JSON.stringify([x,w,sill,head]))
 for j in 6:
  var y=6.557+j*.529
  for span in [[0.,.51],[1.876,3.5545],[4.6175,5.8275],[6.8905,7.9855],[9.0585,L]]:
   box(.5*(span[0]+span[1]),y,.416,span[1]-span[0],.024,.012,Color("a88983"))
   box(.5*(span[0]+span[1]),y-.021,.417,span[1]-span[0],.014,.016,ALMOND)
 box(2.567,7.073,.416,.263,.298,.023,Color("c49f91"))
 box(2.567,7.073,.434,.18,.221,.019,Color("73655e"))
 box(2.567,6.977,.45,.144,.069,.023,LIME)
 box(3.128,7.483,.431,.167,.259,.062,EBONY)
 dot(3.128,7.489,.476,.054,Color("ac472d"))
 box(3.128,7.397,.474,.083,.031,.023,ALMOND)
 box(5.194,10.439,.413,1.631,.114,.523,ALMOND)
 box(5.194,10.508,.407,1.701,.034,.556,CARVED)
 box(5.194,10.237,.564,1.374,.202,.095,Color("e9c6b8"))
 box(5.194,10.114,.513,1.236,.059,.139,ALMOND)
 for x in [1.193,8.522]:
  display_light(x,8.497,.534,1.572,.171)

func roof_five():
 # Clip each return to the measured planes. The west and east faces meet 3 and 7.
 for span in [
  [Vector2(309.255,-137.348),Vector2(310.79,-131.83),17.854,20.504],
  [Vector2(310.79,-131.83),Vector2(312.815,-124.498),20.504,16.984],
  [Vector2(312.815,-124.498),Vector2(311.725,-124.208),16.984,16.954],
  [Vector2(311.725,-124.208),Vector2(310.905,-126.978),16.954,18.284],
  [Vector2(310.905,-126.978),Vector2(302.405,-124.738),18.284,18.054],
  [Vector2(302.405,-124.738),Vector2(302.375,-124.898),18.054,18.134],
  [Vector2(302.375,-124.898),Vector2(301.16,-129.93),18.134,20.534],
  [Vector2(301.16,-129.93),Vector2(299.815,-135.498),20.534,17.884]]:
  plane(span[0],span[1])
  # The rear ring is traversed clockwise in plan, with the yard at negative local z.
  m.layer(1).quad(pt(0.,16.919,0.),pt(L,16.919,0.),pt(L,span[3],0.),pt(0.,span[2],0.),-f.basis.z,ROSE)
  if span[0]==Vector2(310.905,-126.978):
   box(.192,17.598,-.259,.113,1.323,.129,IRON)
   box(.192,18.232,-.156,.116,.094,.291,IRON)
  if span[0].y>-128. and span[1].y>-128.:
   beam(Vector3(0.,span[2],-.038),Vector3(L,span[3],-.038),.047,SLATE)

static func walk5(space):
 var a=Vector3(309.255,0.,-137.348)
 var b=Vector3(299.815,0.,-135.498)
 var v=a.direction_to(b)
 var out=v.cross(Vector3.UP)
 var routes=[]
 for offset in [1.209,1.496,1.742]:
  routes.append([a+out*offset,b+out*offset,146])
 var heights=[]
 for x in [1.193,8.522]:
  for dx in [-.223,0.,.223]:
   var start=a+v*(x+dx)
   routes.append([start+out*2.174,start+out*1.152,23])
   var sample=[]
   for z in [.594,.867]:
    var point=start+out*z
    var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(point+Vector3.UP*7.411,point+Vector3.UP*5.,1))
    if not hit:return false
    sample.append(hit.position.y)
   var eye=start+Vector3.UP*7.688
   var door=space.intersect_ray(PhysicsRayQueryParameters3D.create(eye+out*1.31,eye-out*.1,1))
   if not door:return false
   sample.append((door.position-eye).dot(out))
   heights.append(sample)
 print("TW_DDE6_STEPS ",JSON.stringify(heights))
 return preload("res://v660/wekslarska13.gd").check_tracks(space,routes,"TW_DDE6_FOOT ")

func short_six():
 # South side of Krótka. The main wall and roof of A585 stay in place.
 plane(Vector2(174.565,-24.608),Vector2(158.255,-23.018))
 wall(16.714,10.083,Color("edd6cc"),Color("dfc1b6"),.329)
 box(.5*L,5.598,.414,L,1.659,.137,ASHLAR_BASE)
 step_band(.5*L,16.117,.433,L,IVORY)
 for k in 43:box((k+.5)*L/43.,16.341,.619,.13,.245,.178,ALMOND)
 for i in 5:
  var x=L*(i+.5)/5.
  sash(x,12.972,1.434,2.422,IVORY,2,true,.562)
  box(x,11.147,.443,1.726,.554,.123,Color("dfbcb3"))
  if i!=2:
   sash(x,8.087,1.435,2.396,IVORY,2,false,.564)
   grill(x,6.912,.812,1.466,1.768)
 var centre=.5*L
 portal(centre,2.398,8.316,.17,2,CHERRY,true,.57)
 arc(centre,8.316,.711,1.356,1.356,.181,ALMOND)
 box(centre,9.673,.741,.317,.367,.226,LIME)
 for s in S:
  box(centre+s*1.35,7.044,.627,.218,2.689,.202,ALMOND)
  box(centre+s*1.35,8.257,.684,.371,.181,.254,LIME)
 signboard(centre+1.916,8.949,.551,.447,"6",.173,LIME,EBONY)
 iron_lamp(centre-1.833,8.953,1.025)
 downpipe(.095,16.759)
 downpipe(L-.38,16.759)
 foundations_short_six()

func foundations_short_six():
 # Survey A585 is level per wall, while the rear yard falls more than
 # 3 m. Do not duplicate the three party walls backed by Taras 5/5a.
 var caps={2:4.377,3:4.377,4:4.377,5:4.298,6:4.21,7:4.172,8:4.172,9:4.172,10:4.1672,11:4.0728,15:3.6955}
 var lots=JSON.parse_string(FileAccess.get_file_as_string("res://v660/parcels.json"))
 var ring=lots.filter(func(row):return row[0]=="D773")[0][1]
 var bodies=0
 for i in caps:
  var a=ring[i-1]
  var b=ring[i]
  var u=Vector2(a[0],a[1])
  var v=Vector2(b[0],b[1])
  var along=(v-u).normalized()
  var normal=Vector2(along.y,-along.x)
  var low=INF
  var count=ceili(u.distance_to(v)*5.)
  for j in count+1:
   var p=u.lerp(v,float(j)/count)
   for side in [-.24,0.,.24]:
    var test=p+normal*side
    low=minf(low,d.height(test.x,test.y)-.359)
  var top=caps[i]+.043
  if low>=top:continue
  var mid=(u+v)*.5-normal*.051
  var t=Transform3D(Basis(Vector3.UP,-along.angle()),Vector3(mid.x,(top+low)*.5,mid.y))
  var size=Vector3(u.distance_to(v)+.02,top-low,.156)
  m.box(t.origin,size,Color("947767") if i<10 else Color("8b7364"),1,0.,t.basis)
  var body=d.barrier(t.origin,size)
  body.name="Krotka6_Base_"+str(i)
  body.basis=t.basis
  bodies+=1
  if i in [10,11]:
   for k in range(1,floori(size.y/.321)):
    var joint=t*Vector3(0.,size.y*.5-k*.321,.084)
    m.box(joint,Vector3(size.x,.014,.025),Color("675548"),1,0.,t.basis)
 print("TW660 Krotka foundations ",bodies)


# Plac Rybny 8, beside Żydowska 4 in the MZB north photograph.
# Join two surveyed wall planes at their common low point. The east bays
# are inferred. Leave the LiDAR valley and both roof pitches intact.
# Plac Rybny, Fotopolska 1717572 and 2251260 (2020-21).
func school_gate(x,foot):
 var h=9.36-foot
 var mid=foot+h*.5
 var nut=Color("563b2e")
 d.storefronts["E08E"]=[pt(x,mid,.452),f.basis.x,f.basis.z,1.24,h]
 box(x,mid,.347,1.24,h,.21,EBONY,2)
 for s in S:
  var cx=x+s*.297
  box(cx,mid,.454,.558,h-.117,.038,nut,2)
  for side in S:
   for j in range(-1,15):
    var y=foot+.304+j*.192
    var u=maxf(0.,y-h-foot+.056)
    var v=minf(.276,y-foot-.056)
    if v-u>.003:beam(Vector3(cx+side*u,y-u,.476),Vector3(cx+side*v,y-v,.476),.009,EBONY,2,6)
  box(cx,mid,.477,.019,h-.118,.017,EBONY,2)
  box(x+s*.074,foot+1.05,.51,.027,.207,.079,GILD,2)
 box(x,foot-.147,.586,1.419,.294,.666,ROCK,2)
 box(x,foot-.034,.59,1.447,.068,.684,LIME,2)
 d.barrier(pt(x,foot-.147,.59),Vector3(1.447,.294,.684)).basis=f.basis
 if d.measuring:print("TW_E08E_STEP ",JSON.stringify([x,foot]))
 var slate=Color("47566a")
 for j in 16:
  var a=PI*j/16.
  var b=PI*(j+1)/16.
  var p=pt(x+.754*cos(a),9.37,.412+.792*sin(a))
  var q=pt(x+.754*cos(b),9.37,.412+.792*sin(b))
  var peak=pt(x,10.002,.412)
  var normal=(q-p).cross(peak-p).normalized()
  for s in S:m.layer(2).quad(p,q,peak,peak,normal*s,slate)
  beam(f.affine_inverse()*p,Vector3(x,10.002,.412),.011,IRON,2,6)
  dot(x+.759*cos((a+b)*.5),9.367,.412+.79*sin((a+b)*.5),.084,slate,.056,2)
 box(x-1.304,9.116,.451,.927,.553,.063,Color("ba915e"),2)
 box(x-1.603,9.206,.489,.161,.216,.026,IVORY,2)
 for j in 4:box(x-1.203,9.242-j*.068,.487,.38-j*.029,.018,.009,LIME,2)
 var lamp_x=x-1.934
 box(lamp_x,9.983,.483,.072,.939,.121,IRON,2)
 beam(Vector3(lamp_x,9.581,.492),Vector3(lamp_x,10.422,.911),.032,IRON,2)
 box(lamp_x,10.41,.7,.062,.059,.526,IRON,2)
 box(lamp_x,10.644,.931,.258,.401,.249,Color("aa8351"),3)
 for s in S:
  box(lamp_x,10.644+s*.224,.931,.376+s*.069,.067,.38+s*.069,IRON,2)
  for t in S:beam(Vector3(lamp_x+s*.115,10.429,.931+t*.108),Vector3(lamp_x+s*.187,10.866,.931+t*.177),.021,IRON,2)
 dot(lamp_x,10.984,.931,.079,IRON,.123,2)
 for tie in [[x-1.14,12.915,.267],[x+.713,12.915,.267],[x-.854,8.517,.449]]:
  var cx=tie[0]
  var cy=tie[1]
  dot(cx,cy,tie[2],.055,IRON,.073,2)
  for s in S:
   for t in S:
    var root=Vector3(cx,cy,tie[2])
    var elbow=root+Vector3(s*.078,t*.238,0.)
    beam(root,elbow,.014,IRON,2)
    beam(elbow,root+Vector3(s*.191,t*.359,0.),.013,IRON,2)
 for s in S:beam(Vector3(x,13.497,.25),Vector3(x+.082*s,13.642,.25),.021,IRON,2)

func school_attic(x,y,w,h,transom):
 box(x,y,.247,w+.165,h+.174,.125,ROCK)
 box(x,y,.319,w+.042,h+.047,.098,IVORY)
 d.box(pt(x,y,.382),Vector3(w-.106,h-.112,.036),d.panes[1 if rng.randf()<.096 else 0],f.basis.get_euler().y)
 if transom:box(x,y+h*.223,.41,w,.091,.051,IVORY)
 box(x,y-h*.5-.027,.369,w+.139,.058,.203,EBONY,2)

func school_front():
 for part in 2:
  var west=part==1
  if west:plane(Vector2(293.505,-165.798),Vector2(287.085,-163.938))
  else:plane(Vector2(300.895,-167.658),Vector2(293.505,-165.798))
  var a=17.434 if west else 20.334
  var b=20.304 if west else 17.434
  var span=Vector2(L,b-a)
  var mid=(a+b)*.5
  var stucco=Color("dbd6c9")
  box(.5*L,7.47,.164,L,5.396,.159,Color("ad7759"))
  box(.5*L,13.775,.164,L,7.288,.159,stucco)
  d.barrier(pt(.5*L,8.007,.223),Vector3(L,5.413,.391)).basis=f.basis
  box(.5*L,10.157,.334,L,.134,.277,LIME)
  box(.5*L,10.066,.349,L,.064,.193,EBONY)
  for k in 96:
   var u=(k+.5)/96.
   var top=lerpf(a,b,u)
   box(u*L,(top+17.25)*.5,.164,L/96.+.005,top-17.25,.159,stucco)
  box(.5*L,mid-.086,.228,span.length()+.054,.182,.264,Color("554f49"),2,span.angle())
  var holes=[]
  for frac in ([.36,.77] if west else [.24,.54,.9]):
   var x=L*frac
   var gate=frac==.9
   var low=maxf(level(x-.58),maxf(level(x),level(x+.58)))
   for y in [11.758,14.686,17.625]:
    if y>17.:
     if frac==.24:school_attic(x,17.791,.79,.814,false)
     if frac==.77:
      school_attic(x,y,1.041,1.274,true)
      dot(x+.948,y-.729,.274,.189,ROCK,.146)
      dot(x+.948,y-.729,.361,.147,EBONY,.079)
     continue
    plain_sash(x,y,1.104,1.583,IVORY,.296)
    box(x,y+.544,.464,1.052,.426,.041,IVORY,2)
    box(x,y+.544,.488,.946,.333,.017,Color("c4c6bf"),2)
    box(x-.299,y+.588,.506,.207,.18,.022,Color("226552"),2)
    dot(x-.299,y+.514,.507,.104,Color("226552"),.022,2)
    plaque(x+.117,y+.628,.511,"Społeczne",.081,EBONY)
    plaque(x+.117,y+.491,.511,"LO",.139,EBONY)
    if gate and y<12.:continue
    for j in 6:box(x+(j-2.5)*.198,y-.498,.53,.017,.552,.024,IRON,2)
    for yy in [y-.783,y-.233]:
     box(x,yy,.53,1.193,.026,.034,IRON,2)
     for s in S:box(x+s*.586,yy,.376,.018,.022,.323,IRON,2)
   if gate:
    holes.append([x,1.24,low+.111,9.36])
    school_gate(x,low+.111)
   else:
    var sill=low+.476
    holes.append([x,1.084,sill,9.184])
    pane2(x,1.084,sill,9.184,Color("806f60"))
    box(x,(sill+9.184)*.5,.359,.048,9.184-sill,.039,EBONY,2)
    for s in S:
     for j in range(-2,7):
      var y=sill+j*.531
      var u=maxf(-.626,(sill-.082-y)/1.47)
      var v=minf(.626,(9.277-y)/1.47)
      if v-u>.008:beam(Vector3(x+s*u,y+1.47*u,.578+s*.009),Vector3(x+s*v,y+1.47*v,.578+s*.009),.012,IRON,2,6)
     box(x+s*.626,(sill+9.195)*.5,.578,.021,9.368-sill,.037,IRON,2)
     for yy in [sill-.079,9.271]:
      box(x,yy,.579,1.262,.022,.023,IRON,2)
      box(x+s*.614,yy,.49,.032,.031,.199,IRON,2)
  four_course(4.79,10.141,Color("b67e60"),holes)
  if west:
   box(L-.681,20.301,.245,1.39,.102,.286,EBONY,2)
   for j in 17:
    var x=L-1.389+j*.081
    var y=lerpf(a,b,x/L)
    box(x,.5*(20.278+y-.23),.24,.088,20.278-y+.23,.204,stucco)
   box(.202,8.589,.503,.302,.384,.176,EBONY,2)
   box(.202,8.649,.597,.222,.024,.021,ROCK,2)
   box(0.,17.212,.372,.604,.467,.317,EBONY,2)
   for pair in [[0.,17.197,0.,16.401],[0.,16.401,.721,15.657],[.721,15.657,.721,level(.721)-.19]]:
    beam(Vector3(pair[0],pair[1],.501),Vector3(pair[2],pair[3],.501),.085,EBONY,2,12)
   for y in [7.596,10.448,13.535,15.55]:
    box(.721,y,.397,.206,.061,.335,IRON,2)
   box(L-.497,11.252,.32,.184,.236,.163,IRON,2)
   dot(L-.497,11.412,.348,.084,Color("ce8736"),.095,2)
  else:
   for pipe in [[4.353,19.92,.133,CHERRY],[7.395,18.063,.078,ROCK]]:
    var top=Vector3(pipe[0],pipe[1],-.879)
    beam(top-Vector3.UP*2.35,top,pipe[2],pipe[3],2,12)
    beam(top,top+Vector3.UP*.085,pipe[2]+.055,EBONY,2,12)
   for cx in [.449,5.183,7.416]:
    box(cx,15.586,.249,.027,.884,.043,IRON,2)
   box(.152,10.528,.267,.266,.318,.074,Color("284265"),2)
   plaque(.152,10.528,.314,"8",.163,IVORY)
   box(.152,9.847,.442,.316,.436,.06,EBONY,2)
   # Return the front plaster to the original survey wall.
   box(.036,15.175,.113,.082,10.114,.254,stucco)
   box(.036,7.615,.106,.082,5.067,.268,Color("b67e60"))
   # East wall, side-mounted floodlights.
   plane(Vector2(302.935,-157.778),Vector2(300.895,-167.658))
   box(L-.681,17.554,.442,1.413,.059,.074,IRON,2)
   for dx in [.316,1.123]:
    box(L-dx,17.554,.216,.074,.071,.541,IRON,2)
    beam(Vector3(L-dx,17.17,-.048),Vector3(L-dx,17.554,.435),.029,IRON,2)
   for dx in [.152,.684,1.216]:
    box(L-dx,17.751,.473,.342,.348,.168,IRON,2)
    box(L-dx,17.751,.564,.27,.249,.041,ROCK,2)
   box(L-.486,16.755,.063,.272,.376,.277,ROCK,2)

static func school_walk(space):
 var routes=[]
 var a=Vector3(300.895,0.,-167.658)
 var b=Vector3(293.505,0.,-165.798)
 var c=Vector3(287.085,0.,-163.938)
 var axis=a.direction_to(b)
 var out=axis.cross(Vector3.UP)
 for z in [1.38,1.67,1.91]:
  routes.append([a+out*z,b+out*z,76])
  routes.append([b+out*z,c+b.direction_to(c).cross(Vector3.UP)*z,67])
 var entries=[]
 for dx in [-.32,0.,.32]:
  var start=a.lerp(b,.9)+axis*dx
  routes.append([start+out*2.35,start+out*1.32,21])
  var sample=[]
  for z in [.669,1.028]:
   var point=start+out*z
   var top=space.intersect_ray(PhysicsRayQueryParameters3D.create(point+Vector3.UP*8.21,point+Vector3.UP*5.,1))
   if not top:return false
   sample.append(top.position.y)
  for y in [7.642,8.314,9.112]:
   var eye=start+Vector3.UP*y
   var door=space.intersect_ray(PhysicsRayQueryParameters3D.create(eye+out*1.92,eye,1))
   if not door:return false
   sample.append((door.position-eye).dot(out))
  entries.append(sample)
 print("TW_E08E_PORTALS ",JSON.stringify(entries))
 return preload("res://v660/wekslarska13.gd").check_tracks(space,routes,"TW_E08E_FOOT ")

# MZB 2019 and views from both directions on Zydowska, 2020-21.
static func pharmacy_walk(space):
 var a=Vector3(293.845,0.,-141.258)
 var b=Vector3(305.745,0.,-144.078)
 var axis=a.direction_to(b)
 var out=axis.cross(Vector3.UP)
 var routes=[]
 for offset in [1.12,1.42,1.72]:
  routes.append([a+out*offset,b+out*offset,154])
 var entry=a+axis*5.568
 for dx in [-.301,0.,.301]:
  var line=entry+axis*dx
  routes.append([line+out*2.1,line+out*.748,24])
 var depths=[]
 var owner=null
 for dx in [-.406,0.,.406]:
  for y in [6.87,7.59,8.32]:
   var target=entry+Vector3.UP*y+axis*dx
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(target+out*2.9,target,1))
   if not hit:return false
   if owner!=null and owner!=hit.collider:return false
   owner=hit.collider
   var depth=(hit.position-target).dot(out)
   if absf(depth-.349)>.002:return false
   depths.append(depth)
 print("TW_E08C_DEPTH ",JSON.stringify(depths))
 return preload("res://v660/wekslarska13.gd").check_tracks(space,routes,"TW_E08C_FOOT ")

func pharmacy_entry(x,paint):
 var r=.581
 var foot=maxf(level(x),maxf(level(x-.51),level(x+.51)))+.039
 var spring=foot+2.056
 var low=foot-1.6
 var top=15.194
 var face_z=.349
 for side in [[0.,x-r],[x+r,L]]:
  var mid=(side[0]+side[1])*.5
  var span=side[1]-side[0]
  box(mid,(top+low)*.5,.205,span,top-low,.288,paint)
  d.barrier(pt(mid,8.,.205),Vector3(span,7.,.288)).basis=f.basis
 # Closed masonry above the arch and a barrel reveal to the dark timber.
 for j in 28:
  var a=PI*j/28.
  var b=PI*(j+1)/28.
  var u=x+r*cos(a)
  var v=x+r*cos(b)
  var y=spring+r*sin(a)
  var h=spring+r*sin(b)
  m.layer(1).quad(pt(v,h,face_z),pt(u,y,face_z),pt(u,top,face_z),pt(v,top,face_z),f.basis.z,paint)
  var n=f.basis*Vector3(-cos((a+b)*.5),-sin((a+b)*.5),0.)
  m.layer(1).quad(pt(u,y,.065),pt(v,h,.065),pt(v,h,face_z),pt(u,y,face_z),n,paint)
 box(x,top-.073,.198,r*2.,.146,.278,paint)
 var oak=Color("463529")
 box(x,foot+1.028,.078,2.*r,2.056,.04,oak,2)
 fan_head(x,spring,.098,r,oak,2)
 for s in S:
  box(x+s*.537,foot+1.028,.109,.075,2.056,.049,EBONY,2)
  box(x+s*.263,foot+1.007,.102,.434,1.841,.018,Color("665043"),2)
 arc(x,spring,.114,.546,.546,.031,EBONY)
 box(x,spring,.116,1.11,.062,.032,EBONY,2)
 box(x-.094,foot+1.054,.155,.031,.194,.044,GILD,2)
 box(x,foot-.088,.291,1.16,.176,.47,ASHLAR_BASE)
 # Shop QA aims at the mouth of the arch. Keep the existing survey axis.
 var center=pt(x,foot+1.028,.452)
 d.storefronts["E08C"]=[center,f.basis.x,f.basis.z,1.162,2.056]
 d.barrier(pt(x,foot+1.028,.294),Vector3(1.162,2.056,.11)).basis=f.basis
 box(x+.81,spring+.568,.378,.181,.223,.041,IVORY,2)
 plaque(x+.81,spring+.568,.402,"6",.127,EBONY)
 box(x-.944,foot+1.35,.372,.226,.312,.04,ASHLAR_BASE,2)
 box(x-.944,foot+1.38,.398,.157,.18,.021,EBONY,2)
 var sx=x-.904
 var sy=foot+2.961
 for s in S:
  box(sx,sy+s*.194,.383,.082,.135,.068,IRON,2)
  box(sx,sy+s*.194,.485,.042,.043,.245,IRON,2)
 var green=Color("188740")
 box(sx,sy,.885,.107,.639,.557,green,2)
 for s in S:
  var fx=sx+s*.059
  box(fx,sy,.885,.014,.595,.156,IVORY,2)
  box(fx,sy,.885,.013,.162,.522,IVORY,2)
  box(fx+s*.009,sy,.885,.008,.446,.048,green,2)
  box(fx+s*.009,sy,.885,.007,.048,.42,green,2)
  for corner in S:
   for end in S:
    box(fx,sy+corner*.181,.885+end*.167,.014,.026,.097,IVORY,2)
    box(fx,sy+corner*.149,.885+end*.209,.014,.064,.022,IVORY,2)
 if d.measuring:print("TW_E08C_ENTRY ",JSON.stringify([x,foot,spring,r,face_z,.098,sx,sy]))

func pharmacy_grille(x,low):
 plain_sash(x,low+.798,.886,1.596,EBONY,.406)
 # Shallow projecting diamond lattice, returned to the plaster on both sides.
 for s in S:
  for j in range(-2,7):
   var y=low+j*.534
   var u=maxf(-.652,(low-.14-y)/1.689)
   var v=minf(.652,(low+1.752-y)/1.689)
   if v<=u:continue
   var z=.677+s*.011
   beam(Vector3(x+s*u,y+u*1.689,z),Vector3(x+s*v,y+v*1.689,z),.008,IRON,2,6)
   for t in [u,v]:
    if absf(t)<.651:continue
    var joint=Vector3(x+s*t,y+t*1.689,z)
    var base=joint+Vector3(-s*signf(t)*.05,0.,.349-z)
    beam(joint,base,.012,IRON,2,6)
    dot(base.x,base.y,.356,.025,IRON,.024,2)
 if d.measuring:print("TW_E08C_IRON ",JSON.stringify([x,low,.666,.688]))

func number_six():
 m.group="Zydowska_6_E08C"
 grades[m.group]=6.178
 plane(Vector2(293.845,-141.258),Vector2(305.745,-144.078))
 pharmacy_entry(5.568,Color("eae2d7"))
 step_band(L*.5,15.148,.374,L,ALMOND)
 box(L*.5,15.193,.477,L+.058,.066,.328,EBONY)
 for x in [1.341,3.892,9.786]:
  var w=2.153 if x>8. else 1.601
  plain_sash(x,12.034,w,2.182,EBONY,.406)
  for y in [11.539,12.035]:
   box(x,y,.543,w-.052,.039,.037,EBONY,2)
  box(x,13.682,.405,w+.557,.129,.229,ASHLAR_BASE)
  for s in S:
   box(x+s*.486,14.515,.359,.682,.397,.043,EBONY)
   box(x+s*.486,14.308,.415,.742,.056,.158,ASHLAR_BASE)
 for x in [1.235,3.493,8.438,10.943]:
  pharmacy_grille(x,level(x)+.976)
 for vx in [2.468,9.638]:hatch(vx,level(vx)+.149,level(vx)+.478,.451)
 box(3.488,level(3.488)+.464,.382,.693,.655,.063,EBONY,2)
 for s in S:box(3.488+s*.164,level(3.488)+.464,.419,.303,.604,.019,Color("433f3c"),2)
 box(1.915,level(1.915)+.507,.372,.204,.381,.035,Color("cdab5e"),2)
 box(1.915,level(1.915)+.507,.396,.13,.224,.016,Color("ae5327"),2)
 var pipe=L-.145
 var base=level(pipe)+.05
 beam(Vector3(pipe,base,.486),Vector3(pipe,base+1.78,.486),.079,EBONY,2)
 beam(Vector3(pipe,base+1.78,.486),Vector3(pipe,15.13,.486),.057,Color("b8bdb9"),2)
 for band in [.16,1.59,1.78,4.14,6.51,8.48]:
  box(pipe,base+band,.45,.168,.049,.245,IRON,2)
 # A low sheet-metal dormer visible over the front slope in oblique photos.
 var dx=8.433
 box(dx,16.128,-2.015,2.184,1.122,1.826,Color("554c47"),2)
 box(dx,16.175,-1.084,1.916,.603,.048,EBONY,2)
 for s in S:box(dx+s*.449,16.18,-1.051,.844,.477,.026,Color("384449"),2)
 box(dx,16.703,-2.079,2.33,.092,2.195,Color("754a3e"),2)
 box(dx,16.764,-2.079,2.35,.037,2.214,Color("805145"),2)
 if d.measuring:print("TW_E08C_DORMER ",JSON.stringify([dx,16.764,-2.079]))
