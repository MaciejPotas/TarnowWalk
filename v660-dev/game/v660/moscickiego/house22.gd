extends "res://v660/moscickiego/fronts.gd"

# DF7C. Heights relative to H202.00. Local x increases from left to right
# on each of the surveyed wall planes (references/dom22.md).
const BASE=-12.846
const IRON=Color("343134")
const WALNUT=Color("502d23")
const TILE=Color("c4b5a2")
const ZINC=Color("685455")
const LIME=Color("a99f92")
const SEA=Color("087765")
const MILK=Color("f7f6ed")
# Opening centre from left jamb of wall, clear width, sill, head, name.
# The opening at the east end is inferred from low returns and a step.
const DOORS={5:[3.075,2.44,.431,3.37,"East"],3:[1.578,1.851,.494,3.174,"Gate"],
 1:[3.719,1.066,.591,3.343,"Shop"],0:[6.12,2.139,.387,3.38,"Rent"]}
var openings=0

static func clay(scene):
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://v660/masonry.gdshader")
 mat.set_shader_parameter("powder",scene.a.detail.fields.powder)
 mat.set_shader_parameter("weathered_front",true)
 return mat

static func collision(out,i,l,r,low,high):
 var list=[[l,r,low]]
 if DOORS.has(i):
  var entry=DOORS[i]
  var along=l.direction_to(r)
  var inset=along.cross(Vector3.UP)*.143
  var a=l+along*(entry[0]-entry[1]*.5)
  var b=a+along*entry[1]
  list=[[l,a,low],[a,a-inset,low],[b-inset,b,low],[b,r,low],[a,b,BASE+entry[3]]]
 for section in list:
  var a=section[0]
  var b=section[1]
  a.y=section[2]
  b.y=a.y
  var up=Vector3.UP*(high-a.y)
  out.append_array(PackedVector3Array([a,b,b+up,a,b+up,a+up]))

func piece(x,y,z,w,h,b,c):
 box(x,y+BASE,z,w,h,b,c)

func rod(x,y,z,u,v,t,r,c):
 tube(Vector3(x,y+BASE,z),Vector3(u,v+BASE,t),r,c)

func solid(x,y,z,w,h,b):
 var body=d.barrier(pt(x,y+BASE,z),Vector3(w,h,b))
 body.rotation.y=yaw
 return body

func build(scene,row):
 d=scene
 key="DF7C"
 m.group="MOS_DF7C"
 d.entrance_points[key]=[]
 for i in [5,3,1,0,10,7,6]:
  var a=row[1][i]
  var b=row[1][i-1]
  plane(a[0],a[1],b[0],b[1])
  if i==6:
   garden()
   continue
  var bays={5:[3.16,6.68],3:[1.529],1:[2.09],0:[2.55,6.8,10.85],10:[2.08,4.52],7:[2.99]}[i]
  var holes=[]
  for x in bays:
   for j in 2:
    var french=i==1
    var y=(5.137 if french else 6.04)+j*3.165
    var h=2.634 if french else 1.731
    var w=1.332 if french else 1.264
    holes.append([x,w,y,y+h])
    sash(x,y,w,h,french)
  if DOORS.has(i):
   var door=DOORS[i]
   holes.append(door)
   entry22(i,door)
  if i==5:
   holes.append([6.7,1.356,1.728,3.37])
   sash(6.7,1.728,1.356,1.642,false)
  if i==1:
   holes.append([2.788,.796,.591,3.343])
   holes.append([4.65,.796,.591,3.343])
  if i==0:
   holes.append([1.972,2.601,1.354,3.434])
   holes.append([10.88,1.327,2.451,4.131])
   holes.append([10.88,1.279,.325,1.244])
   sash(10.88,2.451,1.327,1.68,false)
   cellar()
  facade(i,holes)
  if i in [1,0]:shop(i==0)
  if i in [0,5,3,1]:
   eave(i)
  if i==0:
   drain(4.55,ZINC)
   drain(13.091,ZINC)
  if i==3:drain(3.045,IVORY)
 plane(-416.86,59.16,-434.79,64.59)
 stacks()
 var parts=m.bake()
 var node=GEO._add(d,m.group,parts[m.group],0.)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 var mat=clay(d)
 var lime=preload("res://v660/moscickiego/house17.gd").plaster17(d,LIME)
 lime.set_shader_parameter("grade",BASE)
 for id in ["Clay22","Lime22"]:
  var wall=GEO._add(d,id,parts[id],0.)
  wall.material_override=mat if id=="Clay22" else lime
  wall.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 print("TW_MOS DF7C ",openings," ",d.entrance_points[key].size())

func facade(i,holes):
 # Cut real reveals in the shell. Offset rear walls follow the valley.
 var top={0:12.48,1:12.51,3:12.358,5:12.518,7:12.592,10:12.432}[i]
 var levels=[-1.6,5.09,top]
 for hole in holes:
  for y in [hole[2],hole[3]]:
   if not levels.has(y):levels.append(y)
 levels.sort()
 holes.sort_custom(func(a,b):return a[0]<b[0])
 for j in range(1,levels.size()):
  var y=levels[j-1]
  var h=levels[j]-y
  var x=0.
  var spans=[]
  for hole in holes:
   if y>=hole[2] and y<hole[3]:
    spans.append([x,hole[0]-hole[1]*.5])
    x=hole[0]+hole[1]*.5
  spans.append([x,span])
  for run in spans:
   if run[1]-run[0]<.001:continue
   m.group="Lime22" if i in [0,1] and y<5.09 else "Clay22"
   piece((run[0]+run[1])*.5,y+h*.5,-.172,run[1]-run[0],h,.344,WHITE)
 m.group="MOS_DF7C"
 if i in [7,10]:return
 piece(span*.5,5.096,.076,span,.097,.192,IVORY)
 piece(span*.5,5.192,.042,span,.088,.131,Color("93563c"))
 for j in int(span/.155):
  piece(.076+j*.155,5.014,.055,.103,.08,.113,Color("ae7855"))

func sash(x,y,w,h,french):
 openings+=1
 var mid=y+h*.5
 piece(x,mid,-.273,w+.013,h+.011,.074,IRON)
 glazing(x,mid+BASE,-.212,w-.065,h-.069,openings%8==4)
 for s in BOTH:
  piece(x+s*(w*.5-.043),mid,-.126,.087,h,.135,MILK)
  piece(x,y+h*.5*(1.+s),-.138,w,.117,.148,MILK)
 piece(x,mid,-.116,.086,h,.136,WHITE)
 piece(x,y+h-.435,-.107,w,.077,.136,WHITE)
 piece(x,y-.054,.018,w+.271,.086,.438,ZINC)
 for j in 9:
  var u=x+(j-4)*.157
  piece(u,y+h+.129,.04,.151,.166,.14,Color("b5744f").darkened((j%3)*.081))
  piece(u,y+h+.249,.079,.151,.066,.181,Color("ad6749"))
 for side in BOTH:
  for j in 4:
   piece(x+side*(w*.5+.086),y+h-.119-j*.187,.039,.159,.087,.102,Color("ae7855"))
  piece(x+side*(w*.5+.116),y+h+.195,.052,.194,.239,.131,Color("a96d4c"))
 if french:
  for j in 12:
   var u=x+(j-5.5)*.117
   rod(u,y,.176,u,y+1.,.176,.014,IRON)
  for t in [.047,.81,1.023]:piece(x,y+t,.177,1.438,.039,.043,IRON)
  for s in BOTH:
   for t in [.055,1.02]:piece(x+s*.677,y+t,.088,.043,.049,.223,IRON)
   for j in 16:
    var a=TAU*j/16.
    var b=TAU*(j+1)/16.
    rod(x+s*.319+.18*cos(a),y+.428+.366*sin(a),.204,x+s*.319+.18*cos(b),y+.428+.366*sin(b),.204,.014,IRON)

func tread(x,w,level,reach,back):
 var mid=(reach+back)*.5
 var depth=reach-back
 solid(x,level-.32,mid,w,.64,depth)
 piece(x,level-.348,mid,w,.61,depth,TILE)
 piece(x,level-.027,mid,w+.026,.054,depth+.029,IVORY)
 var n=ceili(w/.315)
 for j in range(1,n):piece(x-w*.5+j*w/n,level-.093,reach+.004,.009,.101,.012,STONE)

func entry22(i,e):
 var x=e[0]
 var w=e[1]
 var lo=e[2]
 var hi=e[3]
 var h=hi-lo
 var mid=(hi+lo)*.5
 var body=solid(x,mid,-.208,w,h,.13)
 body.name="DF7C_"+e[4]
 d.entrance_points[key].append([pt(x,mid+BASE,-.143),normal,axis,h])
 if i==1:
  tread(x,3.057,.278,.741,.429)
  tread(x,2.996,.441,.429,.117)
  tread(x,2.951,lo,.117,-.31)
  return
 if i==3:
  tread(x,2.053,.331,.521,.221)
  tread(x,1.869,lo,.221,-.32)
 else:
  tread(x,w+.134,lo-.047,.471,.208)
  tread(x,w,lo,.208,-.311)
 var frame=WALNUT if i!=5 else STONE
 piece(x,mid,-.241,w,h,.155,frame)
 for s in BOTH:
  var u=x+w*.243*s
  glazing(u,BASE+mid,-.135,w*.457,h-.115)
  for v in BOTH:piece(u+v*w*.23,mid,-.075,.068,h,.109,frame)
  for y in [lo+.068,hi-.643,hi-.061]:piece(u,y,-.066,w*.475,.103,.111,frame)
  piece(u,lo+.298,-.084,w*.421,.429,.056,frame)
  rod(x+s*.116,lo+.91,.027,x+s*.116,lo+1.251,.027,.022,BRASS)
 if i==3:
  for j in 16:piece(x+(j-7.5)*.118,mid,-.097,.026,h,.032,IRON)
  for y in [lo+.1,1.53,hi-.571,hi-.042]:piece(x,y,-.079,w,.048,.045,IRON)
  piece(x,3.306,.195,2.227,.097,.541,ZINC)
  for s in BOTH:rod(x+s*.935,2.914,.043,x+s*.935,3.254,.39,.027,IRON)
  piece(x,3.705,.034,.423,.361,.081,Color("243c56"))
  kana_label("22",x,BASE+3.705,.087,.0037,MILK)
  piece(.343,2.028,.051,.267,.646,.077,IVORY)
 if i==0:
  piece(x,3.89,.044,2.265,.933,.142,Color("d47921"))
  kana_label("CAŁODOBOWA",x,BASE+4.066,.132,.00344,MILK)
  kana_label("WYPOŻYCZALNIA",x,BASE+3.783,.135,.00328,MILK)
  for y in [2.581,4.511]:
   rod(x-1.33,y,.027,x-1.33,y,.541,.026,IRON)
   rod(x-1.33,y-.221,.027,x-1.33,y,.32,.021,IRON)
  for s in BOTH:
   piece(x+s*1.22,2.011,.036,.235,.355,.079,IVORY)
   piece(x+s*.51,2.154,-.079,.778,1.083,.022,MILK)
   piece(x+s*.51,1.747,-.062,.762,.198,.018,Color("5990ac"))
   for j in 3:piece(x+s*.51,2.529-j*.061,-.053,.524-.067*j,.024,.021,STONE)
   rod(x+s*.51,2.139,-.061,x+s*.51,2.139,-.046,.164,Color("d9a14c"))
   piece(x+s*.51,2.139,-.035,.199,.051,.021,MILK)
   piece(x+s*.51,2.139,-.031,.051,.193,.022,MILK)

func shop(side):
 var x=1.972 if side else 3.719
 var bottom=1.354 if side else .591
 var top=3.434 if side else 3.343
 var mid=(bottom+top)*.5
 var w=2.601 if side else 2.658
 piece(x,mid,-.273,w,top-bottom,.178,WALNUT)
 for j in 3:
  var u=x+(j-1)*.931
  var width=.998 if j==1 else .741
  glazing(u,BASE+mid,-.154,width,top-bottom-.1)
  for s in BOTH:piece(u+s*width*.5,mid,-.079,.066,top-bottom,.11,WALNUT)
  for y in [bottom+.054,top-.712,top-.047]:piece(u,y,-.074,width,.078,.115,WALNUT)
  var ink=Color("296e9e") if side or j==0 else Color("913d30")
  piece(u,top-.372,-.113,width-.069,.518,.026,MILK)
  piece(u,mid-.187,-.118,width-.084,top-bottom-1.201,.018,Color("dcdcd3"))
  piece(u,bottom+.32,-.112,width-.078,.234,.023,ink)
  if not side:
   for k in 4:piece(u,mid+.081-k*.074,-.092,width*(.49 if k%2 else .716),.029,.017,ink)
   if j!=1:
    piece(u,mid-.377,-.088,width-.144,.282,.013,ink.lightened(.278))
    kana_label("NFZ",u,BASE+mid-.376,-.059,.00276,MILK)
  kana_label("ORTOMEDYKA",u,BASE+bottom+.322,-.072,.00126,MILK)
  if not side and j==1:rod(u-.371,bottom+.821,.027,u-.371,bottom+1.106,.027,.024,BRASS)
  if j==2:
   rod(u,top-.36,-.093,u,top-.36,-.064,.214,Color("4695bb"))
   kana_label("Scholl",u,BASE+top-.36,-.04,.00153,MILK)
  if j==1:
   if not side:kana_label("PROFILAKTYCZNO",u,BASE+top-.298,-.083,.00137,IRON)
   if not side:kana_label("ZDROWOTNE",u,BASE+top-.425,-.083,.00137,IRON)
   # Geometric outline of the folding frame on the shop poster.
   for s in BOTH:
    rod(u+s*.186,mid-.292,-.083,u+s*.238,mid-.614,-.083,.017,SEA)
    rod(u+s*.186,mid-.292,-.081,u-s*.219,mid-.516,-.081,.014,SEA)
   piece(u,mid-.292,-.079,.382,.029,.032,SEA)
  if side and j!=1:
   # Small stylised illustrations, not copies of the original posters.
   var y=mid-.22
   rod(u-.211,y,.0,u+.164,y+.061,0.,.044,ink)
   rod(u+.164,y+.061,0.,u+.187,y+.227,.0,.042,ink)
   rod(u-.21,y,.0,u-.096,y+.098,.0,.043,ink)
  if side and j==1:kana_label("ORTOPEDIA",u,BASE+top-.363,-.074,.00186,IRON)
  if j==0:kana_label("OBUWIE",u,BASE+top-.363,-.074,.00198,IRON)
 piece(x,top+.496,.055,w+.168,.962,.164,MILK)
 piece(x,top+.222,.146,w+.114,.369,.033,SEA)
 piece(x,top+.459,.149,w+.112,.071,.032,Color("9fbd31"))
 kana_label("ORTOMEDYKA",x,BASE+top+.613,.183,.00466,SEA)
 kana_label("NFZ",x-.949,BASE+top+.233,.185,.00214,MILK)
 kana_label("ORTOMEDYKA",x+.664,BASE+top+.253,.185,.00151,MILK)
 kana_label("TARNÓW",x+.664,BASE+top+.137,.185,.00145,MILK)
 kana_label("sklepy ortopedyczno-medyczne",x,BASE+top+.848,.176,.00191,STONE)
 if not side:
  rod(1.297,2.964,.026,1.297,2.964,.177,.339,MILK)
  rod(1.297,2.964,.171,1.297,2.964,.204,.297,Color("3877ab"))
  kana_label("OMRON",1.297,BASE+2.964,.226,.00171,MILK)
  piece(1.718,4.475,.113,.171,.257,.19,Color("d5923e"))

func cellar():
 piece(10.88,.78,-.139,1.304,.99,.085,IRON)
 for j in 11:
  var x=10.88+(j-5)*.136
  rod(x,.245,.37,x,1.041,.37,.017,IRON)
  rod(x,1.041,.37,x,1.292,.027,.017,IRON)
 for y in [.29,.689,1.023]:piece(10.88,y,.381,1.404,.034,.041,IRON)
 solid(10.88,.732,.18,1.391,.995,.394)

func eave(i):
 var reach=.312 if i==3 else .477
 var y=12.303 if i==3 else 12.396
 piece(span*.5,y-.133,.116,span,.227,.294,Color("97604a"))
 piece(span*.5,y-.012,reach*.5,span,.086,reach,ZINC)
 var overhang=rot*Basis(Vector3.RIGHT,.501)
 m.box(pt(span*.5,y+BASE+.081,reach*.447),Vector3(span,.059,reach*1.168),Color("997772"),GEO.MATTE,0.,overhang)
 rod(0.,y,reach,span,y,reach,.082,ZINC)
 if i==1:
  var end=pt(span,y+BASE,reach)
  var joint=end+axis*.412
  var side=Vector3(1.97,0.,13.15).normalized()
  m.tube(end,joint,.082,ZINC,1,12)
  m.tube(joint,pt(span,y+BASE,0.)+side.cross(Vector3.UP)*reach,.082,ZINC,1,12)
  piece(span+.117,y-.012,.216,.269,.086,.467,ZINC)
  piece(span+.059,5.096,.074,.137,.097,.171,IVORY)
 if i==3:
  for x in [0.,span]:rod(x,y,.129,x,y,reach,.082,ZINC)

func drain(x,c):
 rod(x,.283,.173,x,11.878,.173,.077,c)
 rod(x,11.878,.173,x,12.303 if c==IVORY else 12.363,.312 if c==IVORY else .464,.074,c)
 rod(x,.283,.173,x,.169,.437,.081,c)
 for j in 6:
  var y=.664+j*2.15
  piece(x,y,.102,.164,.051,.207,IRON)
  rod(x,y,.173,x,y+.059,.173,.084,c)

func garden():
 for run in [[.8,6.6],[9.3,10.]]:
  var x=(run[0]+run[1])*.5
  var w=run[1]-run[0]
  piece(x,1.071,.292,w,2.278,.609,STONE)
  piece(x,2.234,.306,w+.066,.081,.651,ZINC)
  solid(x,1.089,.289,w,2.345,.62)
 var roof_basis=rot*Basis(Vector3.RIGHT,.226)*Basis(Vector3.BACK,-.05)
 m.box(pt(8.08,BASE+3.173,.979),Vector3(1.991,.069,2.048),ZINC,GEO.MATTE,0.,roof_basis)
 var canopy=solid(8.08,3.173,.979,1.991,.069,2.048)
 canopy.basis=roof_basis
 for x in [7.174,8.984]:
  var bracket=solid(x,3.403-.0515*x,.511,.086,.086,1.165)
  bracket.basis=rot*Basis(Vector3.RIGHT,-.218)
  rod(x,3.789-.0515*x,-.031,x,3.346-.0515*x,1.931,.047,IRON)
  rod(x,3.281-.0515*x,-.046,x,3.525-.0515*x,1.069,.043,IRON)

func stacks():
 # Two stepped heads share their lower shafts. Heights include the caps.
 for row in [[5.78,4.14,.79,1.16,15.01],[9.74,1.15,.62,.714,14.21],
             [9.7,3.21,.763,1.53,15.08],[9.46,4.45,.877,1.155,16.03],
             [10.24,7.286,2.043,.529,15.41],[10.05,8.01,2.427,.827,16.28],
             [12.8,3.95,.843,1.697,16.26],[13.25,7.1,.667,.863,16.33],
             [15.58,8.87,1.947,.819,16.31],[14.2,13.43,2.61,.381,16.52],
             [11.343,6.198,1.246,.61,15.38],[.24,4.25,.39,2.871,14.73]]:
  var x=row[0]
  var t=-row[1]
  var h=row[4]
  m.group="Clay22"
  piece(x,h-2.125,t,row[2]-.083,4.085,row[3]-.087,WHITE)
  m.group="MOS_DF7C"
  piece(x,h-.051,t,row[2],.102,row[3],IRON)
  if row[3]>row[2]*1.6:
   for j in int(row[3]/.393):
    piece(x,h+.007,t-row[3]*.5+.213+j*.393,.161,.021,.168,SLATE)
   continue
  for j in int(row[2]/.396):
   piece(x-row[2]*.5+.241+j*.396,h+.007,t,.186,.021,.154,SLATE)
 rod(15.07,16.24,-8.96,15.07,16.96,-8.96,.14,ZINC)
 rod(3.09,14.35,-3.16,10.91,14.35,-3.13,.089,ZINC)
 rod(13.73,15.74,-5.59,14.87,15.757,-13.64,.098,ZINC)
