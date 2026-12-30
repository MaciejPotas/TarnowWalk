extends "res://v660/moscickiego/tile.gd"

# Sowińskiego 2, three elevations from the junction and ALS 2025.
# The shared datum belongs to the cornice, not to the sloping pavement.
const SANDSTONE=Color("98836c")
const PUTTY=Color("b8a995")
const WARM=Color("dbc7aa")
const SHADE=Color("735f51")
const FRAME=Color("eae4da")

# All 42 triangles of the original LoD2 lot share these 27 vertices.
const PARTS={"roof650_3":17,"wall650_599":3,"wall650_600":22}
const SURVEY=[
 Vector3(-231.89,-9.606,28.17),Vector3(-231.89,3.444,28.17),Vector3(-231.54,-9.606,28.1),
 Vector3(-231.54,3.334,28.1),Vector3(-230.88,5.504,32.77),Vector3(-230.11,-9.606,36.28),
 Vector3(-230.11,3.794,36.28),Vector3(-229.45,-9.606,27.69),Vector3(-229.45,2.704,27.69),
 Vector3(-228.8,-9.606,30.57),Vector3(-228.8,3.994,30.57),Vector3(-224.12,-9.606,26.66),
 Vector3(-224.12,3.794,26.66),Vector3(-222.98,3.714,32.4),Vector3(-222.87,-9.606,32.94),
 Vector3(-222.87,3.954,32.94),Vector3(-219.19,5.404,25.7),Vector3(-216.82,5.434,38.42),
 Vector3(-216.34,5.334,38.38),Vector3(-214.47,-9.606,24.78),Vector3(-214.47,3.844,24.78),
 Vector3(-214.19,-9.606,42.62),Vector3(-214.19,3.734,42.62),Vector3(-214.05,3.824,42.51),
 Vector3(-211.13,3.824,40.14),Vector3(-211.0,-9.606,40.04),Vector3(-211.0,3.774,40.04)]

static func belongs(p):
 if p.x< -231.9 or p.x> -210.99 or p.z<24.77 or p.z>42.63:return false
 for v in SURVEY:
  if p.distance_squared_to(v)<.000009:return true
 return false

# ALS levels share a common offset on all three sides. Keep the street
# threshold on the continuous northbound fall of the corrected sidewalk.
const WINE2=Color("942532")
const BASE=Color("ccc5bc")
const STONE=Color("ae9982")
const WASH2=Color("d4c2aa")
const CHARCOAL=Color("493e38")
const ZINC=Color("565153")
const CORNER=[Vector2(-230.11,36.28),Vector2(-214.19,42.62),Vector2(-211.,40.04),Vector2(-214.47,24.78)]
const CENTRES=[[1.15,3.25,5.30,8.45,10.05,14.55],[2.13],[2.50,7.30,10.20,13.10]]
const WIDTHS=[[1.08,1.08,1.08,1.,1.,1.31],[1.34],[1.22,1.13,1.13,1.13]]
const LIFT=1.285
const SILL_M=-6.294
const SILL_S=-6.13
const STREET_VERTICES=[5,6,19,20,21,22,23,24,25,26]

func face_point(v):
 var p=f*v
 if p.x< -230.12 or p.x> -210.99 or p.z<24.77 or p.z>42.63:return false
 for j in STREET_VERTICES:
  if p.distance_squared_to(SURVEY[j])<.000009:return true
 return false

func streets(district):
 d=district
 rng.seed=221854
 address=2
 m.group="Sowinskiego_2_D7D4"
 grades[m.group]=-6.22
 plane(CORNER[0],CORNER[1])
 var roof_points=[]
 for p in SURVEY:
  if p.y>0.:
   var local=f.affine_inverse()*p
   roof_points.append([local.x,local.y,local.z])
 if not replace_tile("sow",["wall650_599","wall650_600"],[3,5]) or not move_roof("D7D4",roof_points,17,"58585b",Vector2(.58,.87)):
  push_error("Sowinskiego original survey mismatch")
  return
 d.get_node("MOS_D7D4_Slopes").position.y=LIFT
 if not d.entrance_points.has("D7D4"):d.entrance_points["D7D4"]=[]
 roof_details()
 for n in 3:
  plane(CORNER[n],CORNER[n+1])
  elevation(n)
 install_fronts()
 var summer=d.get_node("Sowinskiego_2_summer")
 summer.visible=not d.winter
 d.canopies.append(summer)

func roof_details():
 # Extend the old back walls exactly along the original rake and eave.
 var ring=[6,4,1,3,8,10,15,13,12,16,20]
 for k in ring.size()-1:
  var a=SURVEY[ring[k]]
  var b=SURVEY[ring[k+1]]
  m.layer(1).quad(a,b,b+Vector3.UP*LIFT,a+Vector3.UP*LIFT,Vector3.UP.cross(b-a),PUTTY)
 for t in [[5.74,-5.35,7.31,.86,.54],[8.51,-5.52,7.26,.79,.53],
  [11.69,-5.03,7.77,.68,.5],[8.05,-10.67,7.70,.57,.99],[5.47,-12.91,7.76,.58,1.03],[2.92,-11.41,7.22,.47,.74]]:
  var x=t[0]
  var z=t[1]
  var y=t[2]
  var a=t[3]
  var b=t[4]
  var old=f
  # The two rear stacks follow the roof ridge on the Sowińskiego wing.
  if z< -11.:
   f=Transform3D(f.basis*Basis(Vector3.UP,-1.0003),pt(x,0.,z))
   x=0.
   z=0.
  box(x,y-1.153,z,a,2.184,b,STONE)
  box(x,y-.07,z,a+.153,.14,b+.153,ZINC,2)
  for i in 2:box(x+(i-.5)*a*.4,y-.23,z+b*.5,a*.22,.133,.026,CHARCOAL,2)
  f=old
 beam(Vector3(12.08,6.11,-4.13),Vector3(12.08,8.61,-4.13),.082,SLATE,2)
 beam(Vector3(5.47,7.54,-12.91),Vector3(5.47,8.22,-12.91),.071,FRAME,2)
 beam(Vector3(10.24,6.12,-4.),Vector3(10.24,8.38,-4.),.023,ZINC,2)
 for j in 4:box(10.24,7.83+.133*j,-4.,.81-j*.105,.019,.018,ZINC,2)
 # Extend the measured profile around the western chimney.
 plane(CORNER[0],Vector2(-231.89,28.17))
 box(4.557,6.651,.439,1.593,1.74,.543,STONE)
 box(4.557,7.493,.439,1.724,.133,.666,ZINC,2)
 for j in 3:box(4.107+.45*j,7.274,.166,.235,.169,.035,CHARCOAL,2)
 for j in [[0.,5.33,3.59,7.052],[3.59,7.052,8.3,4.879]]:
  var a=Vector3(j[0],j[1],0.)
  var b=Vector3(j[2],j[3],0.)
  var face=Vector3.BACK*.036
  var inside=Vector3.FORWARD*.206
  beam(a,b,.073,ZINC,2)
  m.layer(1).quad(f*(a+face),f*(b+face),f*(b+face-Vector3.UP*.512),f*(a+face-Vector3.UP*.512),f.basis.z,STONE)
  m.layer(1).quad(f*(a+inside),f*(b+inside),f*(b+inside-Vector3.UP*.59),f*(a+inside-Vector3.UP*.59),-f.basis.z,STONE)
  m.layer(2).quad(f*(a+face),f*(b+face),f*(b+inside),f*(a+inside),Vector3.UP,ZINC)

func elevation(n):
 var axes=CENTRES[n]
 var widths=WIDTHS[n]
 var limits=[0.,6.94,11.75,L] if n==0 else [0.,L]
 for k in limits.size()-1:
  var a=limits[k]
  var b=limits[k+1]
  var w=b-a
  var x=(a+b)*.5
  var z=.142 if n==1 else (-.208 if k==1 else -.018)
  var cursor=a
  for i in axes.size():
   var u=axes[i]
   if u<a or u>=b:continue
   var door=(n==2 and i==2)
   var entry=(n==0 and i==1)
   var basement=n!=2
   var center=3.05 if entry else (10.25 if door else u)
   var span=1.19 if door else (1.03 if entry else widths[i]-.136)
   if basement or door:
    var h=SILL_M if entry else (SILL_S if door else level(u,.52)+.141)
    var top=-2.62 if door else (-4.375 if entry else -4.77)
    var left=center-span*.5
    panel(cursor,left,-8.,-4.19,z,BASE,true)
    panel(left,left+span,-8.,h,z,BASE,true)
    if not door:panel(left,left+span,top,-4.19,z,BASE,true)
    reveal(center,h,top,z,span,entry or door,door)
    cursor=left+span
  panel(cursor,b,-8.,-4.19,z,BASE,true)
  cursor=a
  for i in axes.size():
   var u=axes[i]
   if u<a or u>=b:continue
   var width=widths[i]
   var door=n==2 and i==2
   var left=10.25-.595 if door else u-width*.5
   var right=10.25+.595 if door else u+width*.5
   panel(cursor,left,-4.19,-.33,z,STONE,false)
   if not door:panel(left,right,-4.19,-3.3,z,STONE,false)
   panel(left,right,-1.14,-.33,z,STONE,false)
   if door:
    panel(left,right,-2.62,-2.22,z,STONE,false)
    box(10.25,-1.68,z-.17,1.19,1.08,.079,CHERRY)
    d.box(pt(10.25,-1.68,z-.105),Vector3(.992,.938,.026),d.panes[1],f.basis.get_euler().y)
    for side in S:
     box(10.25+side*.519,-1.68,z-.071,.062,1.014,.099,WOOD)
     box(10.25,-1.68+side*.478,z-.071,1.03,.071,.091,WOOD)
    box(10.25,-1.68,z-.075,.045,.984,.067,CHERRY)
    box(10.25,-2.38,z+.045,1.54,.18,.24,CHARCOAL)
    box(11.41,-2.19,z+.06,.243,.319,.07,Color("345577"),2)
    plaque(11.41,-2.19,z+.104,"2",.18,IVORY)
   else:sash(u,-3.3,-1.14,width,z,false)
   cursor=right
  panel(cursor,b,-4.19,-.33,z,STONE,false)
  cursor=a
  for i in axes.size():
   var u=axes[i]
   if u<a or u>=b:continue
   var width=widths[i]
   var low=-.33 if n==1 else .46
   panel(cursor,u-width*.5,-.33,5.12,z,WASH2,false)
   if n!=1:panel(u-width*.5,u+width*.5,-.33,low,z,WASH2,false)
   panel(u-width*.5,u+width*.5,2.52,5.12,z,WASH2,false)
   sash(u,low,2.52,width,z,true)
   surround(u,width,z,n==1 or (i==5 and n==0) or (n==2 and i==0),n==0 and k==1)
   cursor=u+width*.5
  panel(cursor,b,-.33,5.12,z,WASH2,false)
  bands(x,w,z,n)
  rustication(a,b,z,n)
 if n==0:
  for x in [.17,6.925,11.932,L-.226]:pilaster(x,-.018)
  box(9.25,2.992,-.094,3.57,.156,.329,SHADE)
  box(9.25,3.083,-.048,3.71,.077,.372,PUTTY)
  pipe2(6.72,.094)
  street_details()
 elif n==1:
  for x in [.196,L-.196]:pilaster(x,.14)
  balcony()
 else:
  for x in [.21,5.19,L-.218]:pilaster(x,-.018)
  pipe2(4.948,.098)
  box(14.55,-.037,.4,.072,.077,.921,IRON,2)
 if n!=1:
  var end=L if n==0 else 0.
  beam(Vector3(end,-7.3,-.03),Vector3(end,5.085,-.03),.191,PUTTY,1,8)
  for y in [-4.18,-.422,.311,3.42,4.416,4.876]:
   beam(Vector3(end,y-.068,-.028),Vector3(end,y+.068,-.028),.379,SHADE,1,10)

func panel(a,b,h,t,z,tone,base):
 if b<=a or t<=h:return
 var u=(a+b)*.5
 box(u,(t+h)*.5,z-.216,b-a,t-h,.432,tone)
 if h< -2. and t> -7.:frontage_solid(u,h,t,z+.026,b-a,.36)
 if base and h< -6.:
  var hi=minf(t,level(u,.52)+.394)
  if hi>h:box(u,(hi+h)*.5,z+.004,b-a,hi-h,.019,Color("817b79"))

func reveal(x,h,t,z,w,entry,main):
 var y=(h+t)*.5
 var back=-.17 if entry else z-.194
 var depth=z-back+.087
 for s in S:box(x+s*(w*.5-.026),y,z-depth*.5,.052,t-h,depth,SHADE)
 box(x,t-.023,z-depth*.5,w,.046,depth,SHADE)
 var front=.168 if entry else z+.06
 box(x,h-.065,(front+back)*.5,w+.05,.13,front-back,ROCK,6)
 frontage_solid(x,h-.13,h,front,w+.05,front-back)
 var grille="MOS_D7D4_grille_"+str(roundi(x*100.)) if z<-.2 else ""
 frontage_solid(x,h,t,back if entry else z+.013,w,.128,"MOS_Entry_D7D4" if main else ("MOS_Entry_D7D4_shop" if entry else grille))
 if entry:
  d.entrance_points["D7D4"].append([pt(x,y,back),f.basis.z,f.basis.x,t-h])
  box(x,y,back-.045,w,t-h,.089,Color("73472e") if main else CHARCOAL)
  if not main:
   d.box(pt(x,y,back+.006),Vector3(w-.119,t-h-.113,.022),d.panes[0],f.basis.get_euler().y)
   box(x,h+.628,back+.039,w,.071,.074,CHARCOAL,2)
   plaque(x,t-.362,back+.061,"Violinex",.133,FRAME)
   box(x+.337,h+.96,back+.107,.023,.34,.044,GILD,2)
   return
  for s in S:
   var u=x+s*w*.216
   for k in 2:
    var v=h+(t-h)*(.255+.48*k)
    box(u,v,back+.013,w*.37,(t-h)*.435,.047,CHERRY)
    box(u,v,back+.038,w*.273,(t-h)*.368,.017,Color("946044"))
  box(x,y,back+.06,.061,t-h,.071,CHARCOAL,2)
  box(x-.104,h+1.062,back+.114,.032,.254,.055,GILD,2)
 else:
  box(x,y,back-.024,w,t-h,.047,Color("8c8378"))
  for i in 6:
   var u=x+(i-2.5)*w/6.
   box(u,y,z-.016,.018,t-h,.019,CHARCOAL,2)
   if i==5:continue
   for j in 3:
    var a=lerpf(h,t,j/3.)
    var b=lerpf(h,t,(j+1)/3.)
    beam(Vector3(u,a,z-.012),Vector3(u+w/6.,(a+b)*.5,z-.012),.009,IRON,2,5)
    beam(Vector3(u+w/6.,(a+b)*.5,z-.012),Vector3(u,b,z-.012),.009,IRON,2,5)
    beam(Vector3(u+w/6.,a,z-.012),Vector3(u,(a+b)*.5,z-.012),.009,IRON,2,5)
    beam(Vector3(u,(a+b)*.5,z-.012),Vector3(u+w/6.,b,z-.012),.009,IRON,2,5)
  box(x,t+.237,z+.016,.102,.456,.041,PUTTY)

func sash(x,b,t,w,z,upper):
 var depth=.164 if upper else .193
 var y=(b+t)*.5
 var h=t-b
 box(x,y,z-depth-.06,w,h,.107,SHADE)
 d.box(pt(x,y,z-depth),Vector3(w-.091,h-.098,.028),d.panes[1 if rng.randf()<.185 else 0],f.basis.get_euler().y)
 for s in S:
  box(x+s*(w*.5-.036),y,z-depth+.028,.075,h,.084,FRAME)
  box(x,y+s*(h*.5-.033),z-depth+.029,w,.067,.088,FRAME)
 box(x,y,z-depth+.043,.067,h,.084,FRAME)
 box(x,t-h*.294,z-depth+.046,w,.082,.093,FRAME)
 box(x,b-.042,z-.02,w+.255,.084,.413,PUTTY)
 if not upper:
  box(x,b-.111,z+.079,w+.29,.077,.232,SHADE)
  box(x,t+.065,z+.065,.257,.244,.21,SHADE)
  for k in 3:box(x+(k-1)*.063,t+.035,z+.181,.032,.225,.043,PUTTY)
  if b< -2.5:frontage_solid(x,b,t,z-depth+.078,w,.16)

func bands(x,w,z,n):
 for row in [[-4.204,.185,.16],[-4.293,.061,.19],[-.475,.133,.107],[-.368,.07,.155],[.337,.077,.146],[.401,.048,.193],[3.469,.091,.149],[3.566,.05,.195],[4.32,.081,.178],[4.44,.102,.244],[4.76,.233,.318],[4.95,.126,.42],[5.119,.14,.47]]:
  if n==2 and row[0]< -4.:
   box(4.8275,row[0],z+row[2]*.49,9.655,row[1],row[2]+.01,PUTTY)
   box((10.845+L)*.5,row[0],z+row[2]*.49,L-10.845,row[1],row[2]+.01,PUTTY)
   continue
  box(x,row[0],z+row[2]*.49,w-.001,row[1],row[2]+.01,ZINC if row[0]>5. else (SHADE if row[2]<.16 else PUTTY))
 var count=int(w/.246)
 for i in count:
  var u=x-w*.5+(i+.5)*w/count
  box(u,4.562,z+.133,.111,.139,.217,SHADE)
  if i%2==0:
   box(u,3.913,z+.033,.426,.338,.076,STONE)
   for side in S:
    dot(u+side*.095,3.933,z+.084,.072,PUTTY,.032)
    dot(u+side*.095,3.942,z+.105,.038,SHADE,.021)
    box(u+side*.049,3.838,z+.094,.139,.032,.039,PUTTY,1,side*.73)
 for u in CENTRES[n]:
  if absf(u-x)>w*.5:continue
  if n==1:
   box(u,3.923,z+.111,.583,.354,.068,PUTTY)
   box(u,3.923,z+.153,.507,.29,.034,SHADE)
  else:
   dot(u,3.92,z+.082,.219,PUTTY,.101)
   dot(u,3.92,z+.146,.171,CHARCOAL,.043)
   for j in 6:box(u+.12*cos(j*PI/3.),3.92+.12*sin(j*PI/3.),z+.172,.122,.019,.016,STONE,1,j*PI/3.)
   box(u,-.023,z+.041,1.43,.48,.079,PUTTY)
   box(u,-.023,z+.093,1.36,.396,.046,STONE)
   flower(u,-.022,z+.144,.149)
   for s in S:box(u+s*.45,-.02,z+.143,.361,.042,.043,SHADE,1,s*.24)

func flower(x,y,z,r):
 dot(x,y,z,r*.48,SHADE,.06)
 for j in 6:
  var angle=j*PI/3.
  box(x+r*.75*cos(angle),y+r*.75*sin(angle),z,r*.791,r*.345,.073,PUTTY,1,angle)

func boss(x,y,z,w):
 var layer=m.layer(1)
 for i in 4:
  var a=pt(x+w*S[int(i==1 or i==2)]*.5,y+w*S[int(i>1)]*.5,z)
  var j=(i+1)%4
  var b=pt(x+w*S[int(j==1 or j==2)]*.5,y+w*S[int(j>1)]*.5,z)
  var top=pt(x,y,z+.065)
  layer.quad(a,b,top,top,f.basis.z,STONE)

func rustication(a,b,z,n):
 var steps=maxi(1,roundi((b-a)/.423))
 for row in 10:
  var y=-4.+row*.367
  var cursor=a
  for i in CENTRES[n].size():
   var x=CENTRES[n][i]
   if x<a or x>b:continue
   if y< -3.49 and not (i==2 and n==2):continue
   if y>-.94:continue
   var width=.676 if i==2 and n==2 else WIDTHS[n][i]*.5+.033
   if x-width>cursor:box((cursor+x-width)*.5,y,z+.009,x-width-cursor,.353,.028,SANDSTONE)
   cursor=x+width
  if cursor<b:box((cursor+b)*.5,y,z+.009,b-cursor,.353,.028,SANDSTONE)
  if row%2==1:continue
  for i in steps:
   var u=a+(i+.5)*(b-a)/steps
   var ok=true
   for j in CENTRES[n].size():
    if absf(CENTRES[n][j]-u)<WIDTHS[n][j]*.5+.186:ok=false
   if ok:boss(u,y,z+.022,.232)

func pilaster(x,z):
 for j in 10:
  var y=-4.+j*.367
  box(x,y,z+.059,.438,.352,.196,SHADE if j%2 else PUTTY)
  if j%2:
   for i in 3:box(x,y+(i-1)*.081,z+.161,.4,.037,.023,STONE)
  else:
   for s in S:boss(x+s*.104,y,z+.157,.184)
 box(x,1.67,z+.061,.444,3.422,.237,STONE)
 box(x,1.73,z+.186,.334,2.774,.032,SHADE)
 box(x,1.73,z+.201,.298,2.735,.044,WASH2)
 for y in [.298,3.28,3.45,4.266]:
  box(x,y,z+.136,.567,.109,.274,PUTTY)
 flower(x,3.316,z+.257,.156)
 for s in S:dot(x+s*.22,3.343,z+.265,.062,SHADE,.083)

func surround(x,w,z,arch,pair):
 for s in S:
  var u=x+s*(w*.5+.086)
  box(u,1.515,z+.049,.161,2.153,.125,PUTTY)
  box(u,1.52,z+.119,.076,1.995,.046,STONE)
  box(u,2.553,z+.114,.245,.097,.171,SHADE)
 box(x,2.633,z+.083,w+.302,.099,.211,STONE)
 if arch:
  for j in 3:
   arc(x,2.911+j*.078,z+.103+j*.04,.778,.363,.067,SHADE if j==0 else PUTTY)
   for s in S:box(x+s*.943,2.911+j*.078,z+.09,.372,.099,.248,PUTTY)
  for s in S:
   flower(x+s*.339,2.841,z+.12,.102)
   dot(x+s*.924,2.75,z+.179,.112,SHADE,.078)
  flower(x,2.905,z+.146,.18)
 else:
  flower(x,2.772,z+.139,.174 if not pair else .11)
  for s in S:box(x+s*.252,2.755,z+.107,.283,.048,.051,SHADE,1,-s*.304)

func pipe2(x,z):
 var bottom=level(x)+.036
 beam(Vector3(x,bottom,z),Vector3(x,4.36,z),.086,CHARCOAL,2)
 beam(Vector3(x,4.36,z),Vector3(x,4.92,z+.247),.077,ZINC,2)
 for j in 6:box(x,bottom+.511+j*1.76,z,.218,.048,.185,ZINC,2)

func street_details():
 box(3.88,-3.775,.114,1.845,.533,.085,Color("fff9e8"))
 for s in S:
  dot(3.88+s*.737,-3.718,.167,.096,WINE2,.038)
  dot(3.88+s*.689,-3.651,.183,.043,WINE2,.033)
 plaque(3.88,-3.772,.17,"Violinex",.217,CHARCOAL)
 box(12.89,-2.682,.104,.8,.236,.071,FRAME)
 plaque(12.89,-2.687,.152,"MOŚCICKIEGO",.077,ZINC)
 dish(13.45,-1.45,.489)
 beam(Vector3(13.386,-1.674,.347),Vector3(13.642,-3.228,-.028),.011,IRON,2)
 box(15.68,-3.264,.386,.046,.069,.839,IRON,2)
 beam(Vector3(15.68,-3.675,.023),Vector3(15.68,-3.271,.434),.027,IRON,2)
 for j in 4:
  var x=7.33+1.246*j
  box(x,-4.689,-.19,.11,.159,.033,CHARCOAL,2)

func dish(x,y,z):
 beam(Vector3(x,y-.216,-.076),Vector3(x,y,z),.037,ZINC,2)
 dot(x,y,z,.265,FRAME,.068,2)
 beam(Vector3(x,y-.185,z),Vector3(x,y,z+.248),.014,IRON,2)
 box(x,y,z+.23,.08,.063,.17,BASE,2)

func balcony():
 var x=2.13
 box(x,-.314,.736,2.423,.194,1.229,PUTTY)
 box(x,-.196,.735,2.481,.081,1.276,CHARCOAL,2)
 for y in [-.11,.07,.897]:
  box(x,y,1.345,2.426,.045,.045,IRON,2)
  for s in S:box(x+s*1.204,y,.732,.047,.046,1.245,IRON,2)
 for k in 11:
  var u=x+(k-5)*.24
  box(u,.393,1.328,.025,.995,.03,IRON,2)
  if k!=10:
   for s in S:
    beam(Vector3(u,.459,1.351),Vector3(u+.12,.456+s*.341,1.423),.013,IRON,2,6)
    beam(Vector3(u+.24,.459,1.351),Vector3(u+.12,.456+s*.341,1.423),.013,IRON,2,6)
   box(u+.12,.463,1.348,.245,.016,.018,IRON,2)
   dot(u+.12,.463,1.348,.042,IRON,.029,2)
 for s in S:
  for i in 6:box(x+s*1.204,.397,.317+i*.192,.03,1.,.026,IRON,2)
  box(x+s*.875,-.524,.704,.189,.247,1.137,SHADE)
  for j in 3:
   var u=x+s*(.501+.271*j)
   box(u,-.031,1.138,.243,.25,.327,Color("946044") if j==1 else FRAME,2)
   for k in 3:
    var h=.167+.123*((j+k)%3)
    box(u+(k-1)*.078,.119+h*.5,1.125,.079,h,.112,Color("445435"),2,(k-1)*.27)
    box(u+(k-1)*.112,.125+h,1.126,.083,.093,.083,Color("aa3a46"),2)
 dish(.843,1.789,.947)
 # The small turquoise umbrella is visible in both street views.
 m.group="Sowinskiego_2_summer"
 beam(Vector3(x,-.155,1.02),Vector3(x,1.93,1.02),.019,FRAME,2)
 for k in 12:
  var a=k*TAU/12.
  var b=(k+1)*TAU/12.
  var p=pt(x,1.94,1.02)
  var u=pt(x+.836*cos(a),1.683,1.02+.836*sin(a))
  var v=pt(x+.836*cos(b),1.683,1.02+.836*sin(b))
  var blue=Color("00839e") if k%2 else Color("009cb6")
  m.layer(2).quad(u,v,p,p,Vector3.UP,blue)
  m.layer(2).quad(u,v,p,p,Vector3.DOWN,blue.darkened(.19))
  m.layer(2).quad(u,v,v-Vector3.UP*.082,u-Vector3.UP*.082,f.basis*Vector3(cos(a),0.,sin(a)),blue)
 m.group="Sowinskiego_2_D7D4"
 crest(x)

func crest(x):
 for s in S:
  box(x+s*1.535,5.45,.122,.482,.843,.451,STONE)
  box(x+s*1.535,5.921,.103,.58,.135,.588,SHADE)
  dot(x+s*1.535,6.042,.118,.098,STONE,.202)
 for j in 11:
  var u=x+(j-5)*.227
  for row in [[5.181,.097,.169],[5.334,.069,.157],[5.502,.092,.183],[5.655,.053,.128],[5.767,.089,.092]]:
   beam(Vector3(u,row[0]-row[2]*.5,.161),Vector3(u,row[0]+row[2]*.5,.161),row[1],PUTTY,1,8)
 box(x,5.864,.16,2.738,.147,.497,STONE)
 box(x,5.955,.16,2.833,.066,.531,SHADE)
 for i in 48:
  var dx=(i-23.5)*.059
  var u=absf(dx)
  var h=.081+(.733+sqrt(maxf(.0,.267-u*u)) if u<.512 else .689*pow(maxf(0.,1.43-u),2.1))
  box(x+dx,5.964+h*.5,.118,.059,h,.413,STONE)
  box(x+dx,5.973+h,.122,.065,.067,.507,ZINC)
 arc(x,6.634,.351,.536,.53,.053,PUTTY)
 for s in S:
  arc(x+s*.46,6.739,.327,.868,.613,.049,PUTTY,PI if s>0 else PI*1.5,PI*1.5 if s>0 else TAU)
  flower(x+s*.524,6.215,.386,.134)
 flower(x,6.59,.396,.285)

func pavement(hit):
 var id=str(hit.collider.name)
 return id.begins_with("sidewalk650_") or id in ["Public_624_432_col","Public_624_480_col"]

# The frontage midpoint falls on a grille in the 208 mm setback.
# Check the two rails, three piers and both returns independently.
static func recess_profile(space):
 var start=Vector3(CORNER[0].x,0.,CORNER[0].y)
 var axis=Vector3(15.92,0.,6.34).normalized()
 var out=axis.cross(Vector3.UP)
 var count=0
 for u in [6.61,7.07,7.91,8.17,8.45,8.568,8.77,9.24,9.72,10.05,10.37,10.63,11.61,12.25]:
  for h in [-5.59,-5.27,-4.91,-4.51,-3.78]:
   var p=start+axis*u+Vector3.UP*h
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+out*.6,p-out*.6,1))
   var target=845 if absf(u-8.45)<.432 else (1005 if absf(u-10.05)<.432 else 0)
   var barred=target!=0 and h< -4.77
   var depth=-.195 if barred else (-.182 if u>6.94 and u<11.75 else .008)
   if not hit or hit.position.distance_to(p+out*depth)>.002 or hit.normal.dot(out)<.999:return false
   if barred and str(hit.collider.name)!="MOS_D7D4_grille_"+str(target):return false
   count+=1
 print("TW_MOS sow setback ",count)
 return count==70

func check_corner(city):
 d=city
 var space=d.get_world_3d().direct_space_state
 var query=PhysicsShapeQueryParameters3D.new()
 var capsule=CapsuleShape3D.new()
 capsule.radius=.38
 capsule.height=1.76
 query.shape=capsule
 if not recess_profile(space):
  push_error("Sowinskiego recess")
  return false
 var turns=0
 var walls=0
 var walks=0
 var steps=[]
 for n in 3:
  plane(CORNER[n],CORNER[n+1])
  var samples=[85,20,78][n]
  for i in samples:
   var x=L*(i+.5)/samples
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(pt(x,-3.,.938),pt(x,-8.,.938)))
   if not hit or not pavement(hit):
    push_error("Sowinskiego sidewalk "+str([n,x,hit]))
    return false
   query.transform=Transform3D(Basis.IDENTITY,hit.position+Vector3.UP*.976)
   for sign_x in S:
    query.motion=f.basis.x*sign_x*.206
    if space.intersect_shape(query,1) or space.cast_motion(query)[0]<.999:
     push_error("Sowinskiego blocked "+str([n,x,sign_x]))
     return false
    walks+=1
   for y in [.482,1.119,1.711]:
    var point=pt(x,hit.position.y+y,.751)
    var wall=space.intersect_ray(PhysicsRayQueryParameters3D.create(point,point-f.basis.z*1.41))
    if not wall or wall.collider.get_parent()!=d or point.distance_to(wall.position)>.98:
     push_error("Sowinskiego wall "+str([n,x,y,wall]))
     return false
    walls+=1
  if n<2:
   var v=Vector3(CORNER[n+1].x,0.,CORNER[n+1].y)
   var edge=CORNER[n+2]-CORNER[n+1]
   var start=f.basis.z
   var finish=Vector3(-edge.y,0.,edge.x).normalized()
   for k in 16:
    var from=v+start.slerp(finish,k/16.)*.938
    var to=v+start.slerp(finish,(k+1)/16.)*.938
    var floor_test=space.intersect_ray(PhysicsRayQueryParameters3D.create(from,from-Vector3.UP*9.))
    if not floor_test or not pavement(floor_test):return false
    var target=space.intersect_ray(PhysicsRayQueryParameters3D.create(to,to-Vector3.UP*9.))
    if not target or not pavement(target):return false
    for sign_x in S:
     var start_point=floor_test.position if sign_x>0. else target.position
     query.transform=Transform3D(Basis.IDENTITY,start_point+Vector3.UP*.976)
     query.motion=(target.position-floor_test.position)*sign_x
     if space.intersect_shape(query,1) or space.cast_motion(query)[0]<.999:
      push_error("Sowinskiego corner "+str([n,k,sign_x]))
      return false
     turns+=1
  if n==1:continue
  var sill=SILL_M if n==0 else SILL_S
  for offset in [-.24,0.,.24]:
   var u=(3.05 if n==0 else 10.25)+offset
   var p=pt(u,sill+.514,.325)
   var ground=space.intersect_ray(PhysicsRayQueryParameters3D.create(p,p-Vector3.UP*1.))
   var v=pt(u,sill+.514,.111)
   var top=space.intersect_ray(PhysicsRayQueryParameters3D.create(v,v-Vector3.UP*1.))
   var back=space.intersect_ray(PhysicsRayQueryParameters3D.create(pt(u,sill+1.1,.71),pt(u,sill+1.1,-.425)))
   if not ground or not top or not back or not pavement(ground):return false
   var rise=sill-ground.position.y
   if rise<.032 or rise>.116 or absf(sill-top.position.y)>.002 or back.position.distance_to(pt(u,sill+1.1,-.17))>.002:
    push_error("Sowinskiego threshold "+str([u,rise,top,back]))
    return false
   steps.append(snappedf(rise,.001))
 print("TW_MOS sow turns ",turns)
 print("TW_MOS sow profile ",walls," ",walks," ",JSON.stringify(steps))
 return true
