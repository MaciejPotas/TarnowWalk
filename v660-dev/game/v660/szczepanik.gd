extends "res://v660/north.gd"

# Factual datums: GUGiK 1263 E09D / E09E / DC91. North-wing roof
# endpoints are estimates from the controls in qa/vehicles/gold_lots.py.
# Architectural references are Otrebski's Goldhammera 6 photographs,
# Jan Szczepanik memorial Tarnow Poland and the TCI Galician route.
const BROWNSTONE=Color("c39e73")
const CHALK=Color("e4d7bf")
const MORTAR=Color("a99581")
const PLINTH=Color("72695c")
const BRONZE=Color("364340")
const LIGHT=Color("dad5c7")
const UMBER=Color("57382a")

func install_campus(district):
 d=district
 rng.seed=18721926
 m.group="Szczepanik_E09D"
 face(289.43,-303.61,293.41,-326.23,3.8)
 terraces(7,15.34,6)
 m.group="Szczepanik_E09E"
 face(284.32,-273.98,289.43,-303.61,3.76)
 terraces(9,15.32,4)
 m.group="Szczepanik_GH01"
 face(293.125,-326.272,296.362,-346.952,4.0)
 terraces(7,12.95,8)
 face(296.362,-346.952,282.194,-349.16,4.22)
 classrooms(2,12.73)
 m.group="Szczepanik_GH02"
 face(282.194,-349.16,273.84,-349.9,4.392)
 classrooms(1,12.794)
 m.group="Szczepanik_DC91"
 face(273.84,-349.9,256.26,-352.2,4.927)
 classrooms(3,14.861)
 m.group="Skwer_Szczepanika"
 square()
 fountain()
 school_roof()
 for key in m.bins.keys():
  if m.bins[key].is_empty():push_error("Empty elevation "+key)
 var all=m.bake()
 for group in all:
  var holder=MeshInstance3D.new()
  holder.name=group
  holder.mesh=all[group]
  d.add_child(holder)
 print("TW_SCHOOL ",all.keys())

func face(x1,z1,x2,z2,y):
 var vec=Vector2(x2-x1,z2-z1)
 L=vec.length()
 f=Transform3D(Basis(Vector3.UP,atan2(-vec.y,vec.x)),Vector3(x1,y,z1))

func stucco(x,y,z,w,h,depth,c):
 d.box(pt(x,y,z),Vector3(w,h,depth),d.plaster,f.basis.get_euler().y,c)

func terraces(bays,h,n):
 var span=L/bays
 var sand=Color("d4b992") if n==6 else Color("e6d6ba") if n==4 else Color("cead87")
 var bottom=h*.396
 var middle=h*.683
 var plinth=h*.091
 var cap=Color("7c6250")
 stucco(L*.5,h*.5-.53,-.075,L,h+1.031,.331,sand)
 stucco(L*.5,plinth*.5-.413,.084,L,plinth+.822,.101,PLINTH if n!=4 else Color("82766a"))
 # Recessed mortar joints are kept in a single batch with the brick
 # header courses. The flatter centre of #6 sits back from the end bays.
 var brick=Color("b16851") if n==6 else Color("c48c6a")
 if n==4:brick=Color("d8d0b9")
 box(L*.5,(h+bottom)*.5,.111,L,h-bottom,.044,brick)
 if n!=4:
  var pitch=(h-bottom)/62.
  for j in 62:
   var y=bottom+j*pitch
   box(L*.5,y,.137,L,.014,.017,MORTAR)
   var stagger=.23*(j%2)
   for i in floori(L/.46):
    var x=.091+.46*i+stagger
    box(x,y+pitch*.5,.135,.017,pitch-.009,.014,MORTAR)
    if rng.randf()<.31:box(x+.23,y+pitch*.5,.138,.429,pitch-.021,.011,brick.darkened(rng.randf_range(.017,.124)))
 else:
  for j in 20:box(L*.5,bottom+j*(h-bottom)*.05,.132,L,.018,.022,MORTAR)
 for j in 7:box(L*.5,plinth+j*(bottom-plinth)/7.,.125,L,.034,.022,PLINTH)
 for band in [plinth,bottom,middle,h-.47]:
  var runs=[[L*.5,L]]
  if band==plinth:
   var wt=L*.5-1.189
   runs=[[wt*.5,wt],[L-wt*.5,wt]]
  for rec in runs:
   box(rec[0],band-.109,.163,rec[1],.143,.264,cap)
   box(rec[0],band,.194,rec[1],.121,.323,CHALK)
   box(rec[0],band+.087,.243,rec[1],.062,.395,SLATE,2)
 box(L*.5,h-.092,.176,L,.166,.531,PLINTH)
 for i in bays*3:
  var x=(i+.5)*span/3.
  box(x,h-.621,.205,.226,.312,.212,CHALK)
  box(x,h-.52,.272,.303,.125,.182,LIME)
 for i in bays+1:
  var x=i*span
  if i==0:x=.241
  if i==bays:x=L-.241
  if i in [0,1,bays-1,bays] or n==4 and i%3==0:
   for j in 14:
    var height=(h-bottom-.881)/14.
    box(x,bottom+.122+height*(j+.5),.187,.472,height-.037,.187,CHALK)
   relief(x,h-1.071,.316,.145,ROCK)
  if i>0 and i<bays and (i<bays-2 or n!=6):
   for j in 6:
    box(x,plinth+.416+j*(bottom-plinth)/6.,.185,.641,(bottom-plinth)/6.-.057,.128,sand)
  if n==6 and i in [2,3,4,5]:
   for k in 8:
    var b=(middle-bottom-.374)/8.
    box(x,bottom+.154+b*(k+.5),.214,.563,b-.059,.263,CHALK)
  if i==bays:continue
  x=(i+.5)*span
  if i==bays/2:
   entry(x,bottom,n)
  else:
   var wy=plinth+.596
   var wh=bottom-wy-.718
   window(x,wy+.5*wh,.188,1.37,wh,CHALK,false)
   if n in [6,8]:
    joinery(x,wy+.5*wh,.378,1.37,wh,LIME if n==8 or i in [1,4,5,6] else UMBER)
   box(x,wy-.111,.266,1.775,.195,.376,UMBER)
   arch_stone(x,bottom-.676,1.01,.185,CHALK)
   var p=pt(x,.0,.0)
   var level=d.height(p.x,p.z)-p.y
   if level<plinth-.671:
    box(x,level+.408,.152,.964,.472,.083,DARK)
    for k in 6:box(x+(k-2.5)*.136,level+.413,.213,.019,.517,.028,SLATE,2)
  for level in 2:
   var y0=bottom if level==0 else middle
   var y1=middle if level==0 else h-.537
   var height=(y1-y0)*.587
   var yc=(y0+y1)*.5-.027
   var w=1.48 if n!=4 else 1.637
   window(x,yc,.211,w,height,LIME,false)
   if n in [6,8]:
    joinery(x,yc,.403,w,height,LIME if n==8 or (level==1 and i in [0,1,2]) or (level==0 and i in [3,4]) else UMBER)
   if n==8:
    arch_stone(x,yc+height*.51,w*.616,.313,Color("a0563d"))
   if n==6 and level==1:
    box(x,yc-height*.5-.167,.171,span,.067,.048,LIME)
   box(x,yc-height*.5-.133,.292,w+.413,.145,.372,UMBER)
   if level==1:
    arc(x,yc+height*.5,.297,w*.571,.153,.083,CHALK)
    box(x,yc+height*.5+.106,.336,.191,.184,.131,LIME)
   elif i in [0,bays-1] or n==4:
    var y=yc+height*.5+.199
    for s in S:beam(Vector3(x+s*1.114,y,.349),Vector3(x,y+.31,.349),.092,CHALK)
    box(x,y,.328,2.257,.118,.296,ROCK)
 for x in [.081,L-.083]:
  beam(Vector3(x,.122,.384),Vector3(x,h-.061,.384),.066,IRON,2)
  for j in 5:box(x,.532+j*2.661,.397,.183,.054,.152,SLATE,2)
 if n==6:
  var x=L-span
  plaque(x,2.964,.237,"HERBATA",.16,DARK)
  plaque(x,2.766,.237,"MLEKO",.189,DARK)
  plaque(x,2.173,.237,"i RÓŻNE",.143,DARK)
  plaque(x,1.98,.237,"PRZEKĄSKI",.134,DARK)

func arch_stone(x,y,w,r,c):
 for k in 7:
  var a=PI*k/7.
  var b=PI*(k+1)/7.
  var va=Vector3(x+w*cos(a),y+r*sin(a),.391)
  var vb=Vector3(x+w*cos(b),y+r*sin(b),.391)
  var off=Vector3.UP*.174
  m.layer(1).quad(f*va,f*vb,f*(vb+off),f*(va+off),f.basis.z,c)
 box(x,y+r+.132,.374,.219,.481,.21,LIME)

func entry(x,y,n):
 var p=pt(x,0.,.0)
 var low=d.height(p.x,p.z)-p.y
 var top=y-.871
 var wood=Color("562b20") if n==6 else Color("643f23")
 box(x,.5*(top+low),.183,2.16,top-low,.124,DARK)
 box(x,top-.58,.252,1.828,.865,.068,SLATE)
 arch_stone(x,top,1.166,.218,CHALK)
 for k in 5:box(x+(k-2)*.325,top-.571,.297,.046,.986,.051,WOOD)
 for s in S:
  var h=top-1.13-low
  var centre=x+s*.48
  box(centre,low+h*.5,.262,.924,h,.123,wood)
  for i in (1 if n==6 else 3):
   var y0=low+h*(.182+i*.333)
   box(centre,y0,.332,.723,h*.281,.085,wood.lightened(.061))
   box(centre,y0,.389,.576,h*.246,.039,wood)
   dot(centre,y0,.427,.094,WOOD)
  if s>0.:
   box(x+.093,low+1.126,.454,.076,.248,.041,GILD,2)
   beam(Vector3(x+.093,low+1.19,.512),Vector3(x+.271,low+1.18,.529),.021,GILD,2)
   dot(x+.093,low+1.06,.478,.019,IRON)
  if n==6:
   box(centre,low+h*.927,.366,.799,.277,.112,WOOD)
   box(centre,low+h*.927,.427,.682,.164,.024,wood)
  box(x+s*1.116,low+(top-low)*.5,.276,.163,top-low+.214,.224,CHALK)
 if n==6:old_gate(x,low,top)
 box(x,low+.046,.361,2.176,.134,.674,ROCK)
 box(x+1.411,low+2.663,.265,.359,.295,.073,DARK)
 plaque(x+1.411,low+2.663,.31,str(n),.206,LIME)

func classrooms(count,h):
 var width=L/count
 var clay=Color("c19364")
 stucco(L*.5,h*.5-.52,.052,L,h+1.023,.133,clay)
 var sep=h*.331
 box(L*.5,sep*.5-.375,.137,L,sep+.75,.126,PLINTH)
 for i in 10:box(L*.5,sep*i*.1,.205,L,.033,.036,DARK)
 for j in 3:
  var y=(j+1)*sep
  box(L*.5,y-.316,.219,L,.161,.395,PLINTH)
  box(L*.5,y-.19,.271,L,.166,.476,ROCK)
  box(L*.5,y-.084,.28,L,.061,.55,IRON,2)
 for i in count:
  var x=width*(i+.5)
  if count==2 and i==0:x-=.681
  for j in 3:
   var y=sep*(j+.512)
   var w=minf((width-1.294)*.25,1.308)
   if count==2 and i==0:w=1.021
   for k in 4:
    var X=x+(k-1.5)*w
    var wh=sep*.516
    window(X,y,.299,w-.195,wh,LIME,false)
    box(X,y,.479,.054,wh-.087,.047,CHALK)
    for off in [-.149,.148]:box(X,y+off*wh,.482,w-.217,.052,.045,CHALK)
   step_band(x,y+sep*.292,.313,w*4.+.39,LIME)
   box(x,y-sep*.275,.318,w*4.+.43,.156,.396,PLINTH)
  if i+1<count:
   var col=(i+1)*width
   box(col,h*.5,.235,.417,h-.327,.164,ROCK)
   for j in 3:
    box(col,(1+j)*sep-.472,.273,.653,.23,.234,ROCK)
    box(col,(1+j)*sep-.362,.322,.743,.114,.293,LIME)
 if count==2:classroom_lancet(width-.977,sep)
 for x in [.183,L-.188]:
  box(x,h*.5,.183,.316,h-.217,.153,ROCK)
  beam(Vector3(x,.0,.363),Vector3(x,h-.079,.363),.061,IRON,2)

# Bust in dark patinated bronze on a porous buff stone slab, backed
# by the perforated photographic film exhibit in the memorial photograph.
func square():
 var x=275.0
 var z=-376.
 face(x,z,x-1.,z-.085,d.height(x,z))
 var stone=Color("c5ab88")
 var trim=Color("807b72")
 var blue=Color("406178")
 var metal=Color("494743")
 box(0.,-.026,0.,1.725,.227,1.311,PLINTH)
 box(0.,.937,0.,.816,1.893,.641,stone)
 for i in 68:
  var y=rng.randf_range(.15,1.865)
  box(rng.randf_range(-.227,.227),y,.322,rng.randf_range(.031,.333),rng.randf_range(.001,.009),.004,stone.darkened(.18*rng.randf()))
 plaque(0.,1.63,.336,"JAN SZCZEPANIK",.056,DARK)
 plaque(0.,1.492,.336,"1872  -  1926",.051,DARK)
 # Horizontal sections of the bust follow the lapels, shoulders,
 # cheekbones, temples and wavy forelock separately.
 var last=[]
 for band in [[1.87,.272,.146],[1.921,.386,.159],[1.983,.351,.159],[2.124,.186,.134],[2.18,.118,.121],[2.219,.141,.15],[2.315,.17,.168],[2.476,.155,.156],[2.559,.136,.128],[2.607,.034,.027]]:
  var loop=[]
  for i in 19:
   var a=TAU*i/18.
   var pt0=Vector3(cos(a)*band[1],band[0],sin(a)*band[2])
   loop.append(pt0)
   if not last.is_empty() and i>0:m.layer(2).quad(f*last[i-1],f*last[i],f*pt0,f*loop[i-1],f.basis*Vector3(cos(a),0.,sin(a)),BRONZE)
  last=loop
 for s in S:
  dot(s*.161,2.369,.014,.036,BRONZE,.062,2)
  dot(s*.062,2.393,.152,.014,IRON,.024,2)
  beam(Vector3(s*.121,2.063,.151),Vector3(s*.043,1.906,.173),.018,BRONZE,2)
  beam(Vector3(s*.016,2.424,.164),Vector3(s*.093,2.418,.149),.013,BRONZE,2)
  beam(Vector3(s*.011,2.29,.17),Vector3(s*.091,2.271,.158),.019,DARK,2)
  for n in 5:dot(s*(.012+n*.039),2.579-.007*n*n,.098,.05,IRON,.136,2)
 beam(Vector3(0.,2.406,.156),Vector3(0.,2.318,.211),.026,BRONZE,2)
 var save=f
 for i in 7:
  var t0=(i-3.)*.192
  var offset=Vector3(sin(t0)*5.675,.0,4.091-cos(t0)*5.675)
  f=save*Transform3D(Basis(Vector3.UP,-t0),offset)
  var p=pt(.0,.0,.0)
  exhibit(i,d.height(p.x,p.z)-p.y)
 f=save
 d.barrier(pt(.0,1.113,.0),Vector3(.833,2.74,.669)).rotation.y=f.basis.get_euler().y
 for p in [[266.,-366.],[285.,-383.],[273.,-392.]]:
  var a=Vector3(p[0],d.height(p[0],p[1]),p[1])
  for i in 5:m.box(a+Vector3(0.,.447,i*.088),Vector3(1.986,.055,.074),WOOD)
  for i in 4:m.box(a+Vector3(0.,.584+i*.094,.387),Vector3(1.986,.069,.056),WOOD)
  for s in S:
   var b=a+Vector3(s*.765,0.,.0)
   m.tube(b+Vector3.DOWN*.078,b+Vector3.UP*.446,.047,IRON,2)
   m.tube(b+Vector3(0.,-.09,.392),b+Vector3(0.,.917,.392),.047,IRON,2)
  d.barrier(a+Vector3(0.,.374,.198),Vector3(1.96,1.017,.459))


# Continuous hipped roof in the Targeo view of the school. The hips
# are estimates. All seven eave points lie on the two existing footprints.
func school_roof():
 var east=d.get_node_or_null("Lot_twGH01/Ridge")
 var west=d.get_node_or_null("Lot_twGH02/Ridge")
 if not east or not west:return
 var a=Vector3(293.125,16.98,-326.272)
 var b=Vector3(296.362,16.98,-346.952)
 var c=Vector3(282.194,17.207,-349.16)
 var e=Vector3(273.84,17.207,-349.9)
 var f0=Vector3(272.49,17.207,-340.09)
 var g=Vector3(281.147,17.207,-341.093)
 var h=Vector3(279.75,16.98,-328.22)
 var p=Vector3(288.2,20.619,-342.853)
 var q=Vector3(286.99,20.619,-333.981)
 var r=Vector3(273.43,20.619,-345.197)
 var roof=SurfaceTool.new()
 roof.begin(Mesh.PRIMITIVE_TRIANGLES)
 var metal=Color("73453b")
 var ridge=Color("894942")
 for panel in [[a,b,p],[a,p,q],[b,c,p],[c,r,p],[c,e,r],[e,f0,r],[f0,g,r],[g,p,r],[g,h,q],[g,q,p],[h,a,q]]:
  var x=panel[0]
  var y=panel[1]
  var z=panel[2]
  var n=(z-x).cross(y-x).normalized()
  roof.add_vertex(x)
  roof.add_vertex(y if n.y>0. else z)
  roof.add_vertex(z if n.y>0. else y)
 roof.generate_normals()
 var item=MeshInstance3D.new()
 item.name="SchoolRoof"
 item.mesh=roof.commit()
 item.mesh.surface_set_material(0,d.roof_material("a84d42"))
 d.add_child(item)
 east.visible=false
 west.visible=false
 var rim=[a,b,c,e,f0,g,h]
 for i in rim.size():
  var first=rim[i-1]
  var last=rim[i]
  var normal=Vector3(-(last.z-first.z),0.,last.x-first.x).normalized()
  var lip=normal*.113
  m.tube(first+lip,last+lip,.132,SLATE,2,9)
  m.tube(first+lip*.81-Vector3.UP*.163,last+lip*.81-Vector3.UP*.163,.114,ROCK,1,7)
  m.layer(1).quad(first+lip,last+lip,last-Vector3.UP*.414,first-Vector3.UP*.414,normal,ROCK)
 for pair in [[q,p],[r,p],[a,q],[b,p],[h,q],[g,p]]:
  m.tube(pair[0],pair[1],.078,metal,2,8)
 for pair in [[a,b,q,p],[b,c,p,r.lerp(p,.564)],[c,e,r.lerp(p,.564),r],[h,g,q,p]]:
  var amount=ceili(pair[0].distance_to(pair[1])/.64)
  for j in range(1,amount):
   var k=j/float(amount)
   var start=pair[0].lerp(pair[1],k)
   var stop=pair[2].lerp(pair[3],k)
   m.tube(start,stop,.018,ridge,2,5,false)
 for tip in [p.lerp(q,.34),r.lerp(p,.34)]:
  m.box(tip,Vector3(.774,1.836,.63),BRICK)
  m.box(tip+Vector3.UP*.916,Vector3(.906,.173,.763),SLATE)
  for side in S:
   var vent=tip+Vector3.UP+Vector3.RIGHT*side*.208
   m.tube(vent,vent+Vector3.UP*.237,.125,IRON,2,9,true)
 print("TW_HIP_SCHOOL 11")

# The narrow entrance is on the half-bay between the end classrooms.
func classroom_lancet(x,sep):
 var top=sep*.545
 var trim=Color("957e63")
 for side in S:
  var end=x+side*.643
  box(end,top*.5-.064,.364,.152,top+.128,.244,trim)
  for j in 9:box(end,top*(j+.5)/9.,.514,.212,top/9.-.032,.197,ROCK)
 arc(x,top,.457,.619,.737,.119,ROCK)
 arc(x,top,.512,.513,.662,.057,LIME)
 for k in 23:
  var angle=(k-11.)/11.
  var height=top+.684*sqrt(maxf(0.,1.-angle*angle))
  box(x+angle*.513,height*.5,.403,.049,height,.095,IRON)
 box(x,top*.493,.501,.061,top,.068,LIME)
 box(x,top,.501,1.043,.089,.068,LIME)
 box(x,.222,.521,1.061,.451,.067,BRONZE)
 for s in S:
  var u=x+s*.281
  box(u,.603,.522,.474,.38,.063,Color("605b55"))
  box(u,.604,.573,.352,.27,.059,BRONZE)
  var light_top=top-.057
  var h=light_top-.821
  d.box(pt(u,.817+h*.5,.487),Vector3(.442,h,.069),d.panes[0],f.basis.get_euler().y)
  box(u,.818+h*.5,.552,.039,h,.039,LIGHT)
  box(u,.993+h*.54,.556,.45,.048,.048,LIGHT)
  box(u,.771,.551,.477,.076,.097,ROCK)
 arc(x,top,.547,.268,.519,.019,LIME)
 box(x,top+.276,.561,.034,.571,.043,LIME)
 box(x+.102,.862,.599,.046,.241,.051,GILD)
 box(x,.025,.541,1.308,.165,.574,ROCK)

# Access and address match Goldhammera 6. The grille and glazing
# are made from two different layers to leave visible reveals.
func old_gate(x,base,top):
 var wood=Color("6d3d2c")
 for side in S:
  var u=x+side*.47
  var centre=base+(.595*(top-base-1.09))
  var h=(top-base-1.1)*.483
  box(u,centre,.451,.605,h,.062,Color("26343d"))
  for edge in S:
   box(u+.317*edge,centre,.477,.058,h+.083,.066,wood)
   box(u,centre+(.504*h)*edge,.476,.659,.073,.064,wood)
  for k in 3:
   var a=centre+(k-1)*h*.317
   for sign0 in S:
    var peak=a+sign0*h*.143
    for side0 in S:
     beam(Vector3(u,peak,.519),Vector3(u+.219*side0,a,.519),.014,IRON,2,6)
    arc(u,a,.523,.122,h*.092,.014,IRON,0. if sign0>0. else PI,PI if sign0>0. else TAU)
   dot(u,a,.534,.029,GILD)
  for edge in S:
   box(u+edge*.246,centre,.516,.024,h,.019,IRON,2)
  box(u,base+.186,.461,.831,.133,.049,wood)
  for i in 4:dot(x+side*.083,base+.461+i*.738,.351,.023,GILD)
 # Projecting bracket left of the passage.
 var u=x-1.865
 var y=top-.336
 box(u,y-.351,.37,.134,.814,.136,IRON,2)
 beam(Vector3(u,y,.381),Vector3(u,y+.106,1.184),.037,IRON,2)
 beam(Vector3(u,y-.619,.349),Vector3(u,y+.106,1.184),.028,IRON,2)
 beam(Vector3(u,y+.046,1.174),Vector3(u,y+.277,1.174),.058,IRON,2)
 profile(u,y+.256,1.174,[[0.,.069],[.087,.152]],IRON,2)
 profile(u,y+.256,1.174,[[.472,.223],[.527,.255],[.686,.057],[.827,.013]],IRON,2)
 d.box(pt(u,y+.541,1.174),Vector3(.269,.315,.269),d.lit,f.basis.get_euler().y)
 for s in S:
  for t in S:
   beam(Vector3(u+.124*s,y+.33,1.174+.124*t),Vector3(u+.165*s,y+.737,1.174+.165*t),.023,IRON,2,6)

func joinery(x,y,z,w,h,milk):
 for s in S:
  box(x+s*w*.482,y,z,.077,h-.039,.036,milk)
  box(x,y+s*h*.485,z,w-.058,.069,.042,milk)
 box(x,y,z,.079,h-.044,.038,milk)
 box(x,y+h*.148,z,w-.044,.082,.046,milk)
 box(x,y+h*.148+.049,z-.014,w+.125,.048,.061,milk.darkened(.24))

func exhibit(i,y):
 # Seven continuous plates of enameled steel and punched edges. The
 # original illustrations are reinterpreted as small relief graphics.
 var trim=Color("777774")
 var paper=Color("e1e3dc")
 var plate=Color("f7f5ea")
 var ink=Color("81473e")
 var bullet=Color("655659")
 var blue=Color("709dba")
 var accent=Color("c47257")
 box(0.,y+.652,0.,1.083,1.12,.054,paper,2)
 for s in S:
  beam(Vector3(s*.54,y-.19,.0),Vector3(s*.54,y+1.249,.0),.029,trim,2)
  box(.0,y+.647+s*.557,.0,1.102,.044,.086,trim,2)
  dot(.482*s,y+.168,.053,.019,IRON,.032,2)
  for k in 6:
   var u=(k-2.5)*.167
   m.box(pt(u,y+.647+s*.431,.029),Vector3(.087,.114,.021),trim,2,.017,f.basis)
 if i in [0,3,6]:
  var t=["Jan Szczepanik","Telektroskop","Obraz barwny"][i/3]
  var lines=[
   ["Urodził się w 1872 roku","w Rudnikach. Pracował","jako nauczyciel, a swoje","doświadczenia prowadził","między innymi w Tarnowie."],
   ["Dzięki przekazowi obrazu","na odległość telektroskop","stał się jednym z urządzeń","poprzedzających telewizję.","Wynalazek opatentowano","w XIX wieku."],
   ["Pionier fotografii barwnej","opracował własne sposoby","rejestrowania kolorów","na materiale filmowym.","Zajmował się również","techniką tkacką."]][i/3]
  plaque(0.,y+.901,.047,t,.056,ink)
  for j in lines.size():plaque(0.,y+.801-.073*j,.044,lines[j],.033,bullet)
 elif i in [1,5]:
  box(0.,y+.654,.034,.913,.53,.013,plate)
  if i==1:
   box(0.,y+.654,.045,.878,.487,.014,blue)
   box(0.,y+.479,.055,.878,.14,.012,Color("798458"))
   for j in 5:
    var h=[.177,.075,.212,.154,.094][j]
    var u=(j-2.)*.143
    box(u,y+.533+h*.5,.063,.133,h,.012,Color("c5ab88"))
    box(u,y+.537+h,.068,.142,.037,.011,ink)
    for k in 2:box(u+.066*k-.034,y+.557,.071,.021,.047,.009,bullet)
   for s in S:
    box(s*.317,y+.633,.079,.023,.163,.012,UMBER)
    dot(s*.317,y+.727,.08,.102,Color("526842"),.013)
  else:
   box(.115,y+.619,.056,.572,.28,.018,Color("d4b992"))
   for j in 5:
    var u=(j-2)*.113+.115
    for side in S:
     box(u,y+.633+.06*side,.074,.061,.084,.013,ink)
   box(.115,y+.771,.062,.61,.039,.019,ink)
   dot(-.203,y+.77,.069,.101,accent,.022)
   for k in 7:box(-.333,y+.661-k*.031,.061,.146,.01,.021,bullet)
 else:
  plaque(-.274,y+.756,.045,"FILM" if i==2 else "TKACTWO",.047,ink)
  plaque(-.274,y+.65,.045,"Barwa" if i==2 else "Wzornik",.037,bullet)
  box(.202,y+.652,.039,.458,.521,.02,plate)
  if i==2:
   dot(.18,y+.715,.071,.131,ink,.028)
   dot(.18,y+.715,.093,.092,accent,.027)
   dot(.18,y+.715,.117,.05,IRON,.019)
   box(.288,y+.557,.067,.181,.118,.016,accent)
   box(.109,y+.55,.066,.071,.183,.017,ink)
   box(.185,y+.463,.073,.328,.031,.023,IRON)
  else:
   for j in 4:
    for k in 5:
     var c=[blue,accent,ink,OCHRE][(j+3*k)%4]
     box(.066+.09*j,y+.467+k*.09,.059,.089,.092,.017,c)
     dot(.066+.09*j,y+.467+k*.09,.071,.024,plate,.013)
 d.barrier(pt(.0,y+.597,.0),Vector3(1.056,1.361,.115)).rotation.y=f.basis.get_euler().y

# Small vertical jet on the north side of the school. Seasonal off
# state leaves the spout and basin in place. The exact surveyed basin
# radius was unavailable and is estimated from the memorial reference.
func fountain():
 var p=Vector3(273.58,d.height(273.58,-372.),-372.)
 var save=f
 f=Transform3D(Basis.IDENTITY,p)
 var iron=Color("676966")
 var stone=Color("928d83")
 profile(0.,0.,0.,[[-.19,1.318],[.083,1.318],[.134,1.218],[.32,1.218],[.375,1.247],[.456,1.248],[.478,1.026]],stone)
 profile(0.,0.,0.,[[.479,1.027],[.354,.988],[.115,.984]],iron)
 for i in 18:
  var n=Vector3(cos(TAU*i/18.),0.,sin(TAU*i/18.))
  var start=n*1.026+Vector3.UP*.479
  beam(start,n*1.254+Vector3.UP*.458,.009,PLINTH,1,6)
 beam(Vector3.UP*.052,Vector3.UP*.152,1.02,PLINTH,1,28)
 beam(Vector3.UP*.115,Vector3.UP*.485,.092,IRON,2,18)
 beam(Vector3.UP*.444,Vector3.UP*.497,.117,GILD,2,18)
 var wall=StaticBody3D.new()
 var collider=CollisionShape3D.new()
 collider.shape=CylinderShape3D.new()
 collider.shape.radius=1.28
 collider.shape.height=.694
 d.add_child(wall)
 wall.add_child(collider)
 wall.position=p+Vector3.UP*.124
 wall.name="Szczepanik_Basin"
 var jet=GPUParticles3D.new()
 jet.name="Szczepanik_Fountain"
 jet.amount=577
 jet.lifetime=1.44
 jet.visibility_aabb=AABB(Vector3(-2.,-.32,-2.),Vector3(4.,3.312,4.))
 var drop=SphereMesh.new()
 drop.radius=.017
 drop.height=.067
 drop.radial_segments=6
 drop.rings=2
 var foam=d.material("c2dfe4",.106,.054)
 foam.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 foam.albedo_color=Color(.87,.968,1.,.493)
 drop.material=foam
 jet.draw_pass_1=drop
 var flow=ParticleProcessMaterial.new()
 flow.direction=Vector3.UP
 flow.initial_velocity_min=4.83
 flow.initial_velocity_max=6.24
 flow.gravity=Vector3.DOWN*9.81
 flow.spread=5.8
 flow.scale_min=.211
 flow.scale_max=1.609
 jet.process_material=flow
 d.add_child(jet)
 jet.position=p+Vector3.UP*.483
 var water=MeshInstance3D.new()
 water.mesh=CylinderMesh.new()
 water.mesh.bottom_radius=1.035
 water.mesh.top_radius=1.035
 water.mesh.height=.023
 var pool=ShaderMaterial.new()
 var liquid=Shader.new()
 liquid.code="""shader_type spatial;
 varying vec3 local;
 void vertex(){local=VERTEX;}
 void fragment(){
  vec2 p=local.xz;
  float r=length(p);
  float a=sin(69.*r-11.*TIME);
  float b=sin(42.*length(p+vec2(.13,.21))-6.13*TIME);
  float c=sin(47.*length(p-vec2(.22,-.13))-8.85*TIME);
  float pattern=a*.39+b*.31+c*.26;
  float fade=1.-smoothstep(.72,1.04,r);
  float froth=(1.-smoothstep(.12,.81,r))*(.4+.31*pattern);
  ALBEDO=mix(vec3(.061,.139,.166)*(.43+.4*fade+.165*pattern),vec3(.513,.642,.65),froth);
  NORMAL_MAP=vec3(.5+.13*pattern,.5+.093*(b-a),.94);
  ROUGHNESS=.148;
 }"""
 pool.shader=liquid
 water.mesh.material=pool
 d.add_child(water)
 water.position=p+Vector3.UP*.344
 var weather=d.a
 var timer=Timer.new()
 timer.wait_time=.357
 var sync=func():
  var active=weather.last_season!=2
  water.visible=active
  jet.emitting=active
  jet.visible=active
 sync.call()
 d.add_child(timer)
 timer.timeout.connect(sync)
 timer.start()
 f=save
 print("TW_FOUNTAIN ",p)
