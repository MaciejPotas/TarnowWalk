extends "res://v660/moscickiego/fronts.gd"

# DF77. Mościckiego's older house and the gallery facing Sikorskiego.
# Coordinates s,t in dom34.md. Elevations relative to H201.40.
const BASE=-13.446
const CREAM=Color("f1e4cd")
const SAND=Color("dfd0bb")
const BROWN=Color("704c40")
const TIN=Color("6b746c")
const BRICK=Color("bd7152")
const FRAME=Color("fbf6ee")
const OAK=Color("824428")
const GREEN=Color("839e8d")
const GABLES=[4.10,10.15,14.45,18.9,24.9,30.9,36.9]
var count=0

static func v(s,t,h):
 return [-558.40-.989746*s+.142839*t,90.04+.142839*s+.989746*t,h]

static func flat_collision(faces,a,b,high):
 var c=Vector3(b.x,high,b.z)
 var e=Vector3(a.x,high,a.z)
 faces.append_array(PackedVector3Array([a,b,c,a,c,e]))

static func collision(faces,i,a,b,high):
 # The street elevation has a continuous 30.66 m setback. The cadastral
 # polyline drifts 9 cm behind the facade at the south return of the porch.
 if i in [9,10]:
  var pin=v(30.66,19.316,0.)
  var joint=Vector3(pin[0],a.y,pin[1])
  if i==9:
   pin=v(30.66,40.2,0.)
   a=Vector3(pin[0],a.y,pin[1])
   b=joint
  else:a=joint
 if i==13 or i==14:
  var mid=v(33.22,9.72,0.)
  var end=v(33.38,19.61,0.)
  if i==14:return
  a=Vector3(end[0],a.y,end[1])
  b=Vector3(mid[0],b.y,mid[1])
 if i in [10,11,12,13,15,16,17]:high=BASE+3.515
 flat_collision(faces,a,b,high)

static func prepare(p):
 # The survey closes two gables across the gallery void above the side entry.
 # Retain the measured garden slopes and the folded copper roof.
 for i in p.size():
  if i in [8,17,26,29,33,35,36,37,39,40,43,44,45,46,52,54,55,56]:
   p[i]=["Skip",[]]
   continue
  for a in p[i][1]:
   if a[2]>0.:a[2]-=.338
   elif i in [2,5,6,7,18]:a[2]=12.64
   elif i in [12,13]:a[2]=3.24
   elif i in [20,21]:a[2]=12.654
   else:a[2]=-1.1
   if i in [9,16]:a[2]=minf(3.43,a[2])
   # Snap shared garden valleys and peaks on all adjoining faces at once.
   # The measured pitch is 3:4. Keep each collector 0.19 m above the sheet.
   if i in [6,30,31,32,34,41,42,51,57,58] and a[2]>12.99:
    var s=-(a[0]+558.4)*.989746+(a[1]-90.04)*.142839
    var t=(a[0]+558.4)*.142839+(a[1]-90.04)*.989746
    if t>15.9 and t<40.18:
     var k=roundi((t-15.95)/3.)
     var snap=v(s,15.95+3.*k,15.4 if k%2 else 13.15)
     for n in 3:a[n]=snap[n]
 for j in 4:
  var t=18.95+j*6.
  var x=17.51-(t-14.84)*.00705
  for sign0 in BOTH:
   p.append(["Roof",[v(16.32,t,15.4),v(x,t,15.4),v(x-sign0*.02115,t+sign0*3.,13.15),v(16.32,t+sign0*3.,13.15)]])
 # Extend the sheet at the side eaves. Cross gables meet it along paired valleys.
 var ridge=[v(23.34,.91,17.192),v(23.36,2.95,17.182),v(23.49,5.9,17.122),v(23.50,8.52,17.122),v(23.66,40.27,17.032)]
 var edge=[v(30.76,40.25,14.075)]
 for j in range(6,-1,-1):
  var t=GABLES[j]
  var small=j==2
  var x=28.14 if small else 24.62
  var h=15.3 if small else 17.1
  var half=(h-14.075)/(1.42 if small else 1.27)
  var tip=v(x,t,h)
  var front=v(32.361,t,h)
  var a=v(30.76,t+half,14.075)
  var b=v(30.76,t-half,14.075)
  var l=v(32.361,t+half,14.075)
  var r=v(32.361,t-half,14.075)
  edge.append_array([a,tip,b])
  p.append(["Roof",[tip,front,l,a]])
  p.append(["Roof",[b,r,front,tip]])
  p.append(["Wall",[l,front,r]])
 edge.append(v(30.76,.75,14.075))
 p.append(["Roof",ridge+edge])
 p.append(["Roof",[v(30.57,19.37,3.52),v(33.49,19.68,3.48),v(33.29,9.58,3.48),v(30.66,9.86,3.52)]])

func part(x,y,z,w,h,b,c):
 m.box(pt(x,BASE+y,z),Vector3(w,h,b),c,GEO.PAINT if c in [CREAM,SAND,BROWN] else GEO.MATTE,0.,rot)

func rod(x,y,z,u,h,t,r,c):
 tube(Vector3(x,BASE+y,z),Vector3(u,BASE+h,t),r,c)

func solid(x,y,z,w,h,b,id):
 var body=d.barrier(pt(x,BASE+y,z),Vector3(w,h,b))
 body.rotation.y=yaw
 body.name="DF77_"+id

func fill(a,b,low,high,tone):
 if b<=a or high<=low:return
 part((a+b)*.5,(low+high)*.5,-.194,b-a,high-low,.388,tone)

func course(low,high,openings,tone):
 var prev=0.
 for a in openings:
  var x=a[0]
  var y=a[1]
  var w=a[2]
  var h=a[3]
  var style=a[4] if a.size()>4 else ""
  var door=style in ["Main","Side"]
  var z=-.012 if door else -.202
  var color=OAK if door else FRAME
  var mid=y+h*.5
  var left=x-w*.5
  var right=x+w*.5
  fill(prev,left,low,high,tone)
  if style=="Grille":
   fill(left,left+.036,low,y,tone)
   fill(right-.036,right,low,y,tone)
   fill(left+.036,right-.036,1.333,y,tone)
   hatch(x,.665,1.294,.668)
   part(x,.999,-.223,1.064,.482,.025,Color("c4d2cc"))
   part(x,.789,-.18,1.071,.058,.131,FRAME)
   part(x-.453,.989,-.097,.033,.183,.076,TIN)
   part(x,.999,-.297,1.292,.661,.074,SLATE)
  else:fill(left,right,low,y,tone)
  fill(left,right,y+h,high,tone)
  part(x,mid,z-.116,w+.012,h+.009,.069,SLATE)
  glazing(x,mid+BASE,z-.048,w-.101,h-.104,count%13==2)
  count+=1
  for sign0 in BOTH:
   part(x+sign0*(w*.5-.041),mid,z,.082,h,.111,color)
   part(x,mid+sign0*(h*.5-.041),z,w,.082,.114,color)
  part(x,mid,z,.087,h,.119,color)
  part(x,y+h*.705,z,w,.087,.118,color)
  if door:
   for s in BOTH:
    part(x+s*w*.25,y+.526,z,w*.5-.063,.976,.127,WOOD)
    part(x+s*w*.25,y+.517,z+.068,w*.5-.191,.82,.057,OAK)
    part(x+s*.11,y+1.195,z+.122,.034,.347,.062,BRASS)
   part(x,y-.141,-.026,w,.282,.294,STONE)
   solid(x,mid,z,w,h,.125,style)
   d.entrance_points[key].append([pt(x,mid+BASE,z+.0625),normal,axis,h])
  elif style!="Long":
   part(x,y-.048,-.066,w+.182,.097,.424,BROWN if style=="Grille" else TIN)
   part(x,y-.155,.022,w+.19,.138,.074,tone)
   if style=="Grille":grille(x,y,h)
  else:part(x,y+.288,z,w,.514,.108,FRAME)
  prev=right
 fill(prev,span,low,high,tone)

func hatch(x,y,w,h):
 for s in BOTH:
  for i in 6:part(x+s*(w*.5-.039),y+h*(i+.5)/6.,-.089,.083,h/6.-.006,.251,BRICK)
  for i in 12:part(x+w*((i+.5)/12.-.5),y+h*.5+s*(h*.5-.026),-.085,w/12.-.007,.054,.251,BRICK)
  part(x+w*.5-.144,y+h*.5+s*.17,-.135,.035,.092,.032,TIN)
 for s in BOTH:
  part(x+s*(w*.5-.113),y+h*.5,-.172,.076,h-.096,.083,FRAME)
  part(x,y+h*.5+s*(h*.5-.102),-.172,w-.154,.095,.086,FRAME)
 part(x-1.11,y+.346,.047,.623,.688,.122,BROWN)
 part(x-1.11,y+.346,.113,.558,.623,.021,WOOD)
 part(x-.901,y+.292,.149,.04,.055,.063,TIN)
 part(x,y+h+.083,.048,w+.28,.166,.167,CREAM)

func grille(x,y,h):
 for i in range(-4,5):part(x+i*.141,y+h*.5,.074,.025,h,.032,WOOD)
 for a in [.087,h-.095,h*.5]:
  part(x,y+a,.074,1.406,.041,.052,WOOD)
 for s in BOTH:
  for step in 19:
   var a=step*.37
   var b=a+.37
   var r=.144-step*.006
   rod(x+s*(.271+r*cos(a)),y+.635+r*sin(a),.101,x+s*(.271+(r-.006)*cos(b)),y+.635+(r-.006)*sin(b),.101,.012,WOOD)
 part(x,y+.243,.139,1.181,.344,.043,FRAME)
 part(x-.479,y+.243,.166,.039,.159,.017,OXBLOOD)
 part(x-.479,y+.243,.167,.153,.045,.016,OXBLOOD)
 kana_label("OKNO ŻYCIA",x+.058,BASE+y+.245,.177,.00231,OXBLOOD)

func front():
 plane(-558.4,90.04,-577.93759,92.85964)
 var axes=[2.45,5.2,7.65,10.1,12.75,15.25,17.95]
 fill(0.,9.24,-1.16,.663,BROWN)
 fill(10.96,span,-1.16,.663,BROWN)
 for j in 3:
  var line=[]
  var y=[1.457,5.269,9.489][j]
  for x in axes:
   if x==10.1:line.append([x,[.104,4.511,8.55][j],1.72 if j==0 else 1.43,3.021 if j==0 else 2.814,"Main" if j==0 else "Long"])
   else:line.append([x,y,1.366,2.14,"Grille" if j==0 and x==15.25 else ""])
  course([.663,4.16,8.244][j],[4.16,8.244,12.654][j],line,CREAM)
 for a in [[4.13,.14,.118],[8.225,.083,.086],[12.417,.261,.232],[12.661,.19,.341]]:
  part(span*.5,a[0],.021,span,a[1],a[2],CREAM)
 for x in [2.45,5.2,7.65,12.75,15.25,17.95]:
  part(x,3.774,.041,1.693,.092,.155,SAND)
  part(x,7.609,.042,1.717,.132,.178,SAND)
 part(11.401,2.25,.06,.508,.334,.084,SLATE)
 kana_label("34",11.401,BASE+2.25,.118,.0048,FRAME)
 for y in [4.47,8.5]:balcony(10.1,y,3.824,1.201)
 for x in [.514,19.29]:rod(x,-.1,.194,x,12.821,.194,.074,TIN)
 rod(0.,12.794,.217,span,12.794,.217,.092,GREEN)

func balcony(x,y,width,depth):
 part(x,y-.11,depth*.5,width,.22,depth+.029,SAND)
 part(x,y-.015,depth*.5,width+.056,.043,depth+.068,TIN)
 for a in [.126,.995]:
  part(x,y+a,depth-.061,width,.062,.047,WOOD)
  for s in BOTH:part(x+s*(width*.5-.031),y+a,depth*.5,.047,.061,depth,WOOD)
 var n=ceili(width/.161)
 for i in n+1:
  part(x+width*(float(i)/n-.5),y+.51,depth-.061,.052 if i%7==0 else .024,1.014,.042,WOOD)
 for s in BOTH:
  for i in 8:part(x+s*(width*.5-.031),y+.51,depth*(i+.3)/8.,.031,1.014,.034,WOOD)

func wing():
 var a=v(30.66,0.,0.)
 var b=v(30.66,41.,0.)
 plane(a[0],a[1],b[0],b[1])
 for j in 4:
  var y=[3.52,6.61,9.42,12.21][j]
  var line=[]
  for i in 13:
   var x=1.94+2.982*i
   var door=i%3==1 and j!=3 and (j!=0 or x<9. or x>19.7)
   line.append([x,y+.068 if door else y+(.492 if j==3 else .821),1.27 if door else 1.54,2.281 if door else (1.004 if j==3 else 1.541),"Long" if door else ""])
  span=40.2
  course(y-.077,[6.533,9.343,12.133,14.049][j],line,SAND)
  for seg in [[.88,9.875],[9.875,19.614],[19.614,40.174]]:
   if j==0 and seg[0]>9. and seg[0]<10.:continue
   balcony((seg[0]+seg[1])*.5,y,seg[1]-seg[0],1.687 if seg[0]<10. else 1.814)
 for seg in [[.75,10.03],[19.316,40.202]]:
  var x=seg[0]
  var line=[]
  var n=3 if x<1. else 7
  var w=seg[1]-x
  for i in n:line.append([w*(i+.5)/n,1.23,1.57,1.787])
  start=Vector3(a[0],0.,a[1])+axis*x
  span=w
  course(-1.14,3.443,line,SAND)
  part(w*.5,.221,.026,w,1.157,.068,BROWN)
 start=Vector3(a[0],0.,a[1])
 for i in GABLES.size():
  var t=GABLES[i]
  var h=15.3 if i==2 else 17.1
  var half=(h-14.075)/(1.42 if i==2 else 1.27)
  part(t,14.024,.811,half*2.,.166,1.843,SAND)
  for s in BOTH:
   rod(t,h,1.72,t+s*half,14.075,1.72,.079,TIN)
   rod(t+.25*s,14.33,1.728,t+.25*s,14.711,1.728,.044,TIN)
  if i!=2:glass_frame(t,BASE+15.141,1.764,1.131,1.357,FRAME)
 for x in [.993,9.32,20.98,27.18,39.97]:
  rod(x,-.11,.131,x,14.017,.131,.068,TIN)
 for seg in [[.88,9.875,1.687],[19.614,40.174,1.814]]:
  solid((seg[0]+seg[1])*.5,3.41,seg[2]*.5,seg[1]-seg[0],.22,seg[2],"Slab"+str(int(seg[0])))
 for x in [1.12,6.41,9.624,19.82,24.78,30.77,36.73,39.84]:
  part(x,1.647,1.397,.208,3.602,.224,SAND)
  solid(x,1.647,1.397,.208,3.602,.224,"Pier"+str(int(x)))
 var p=v(33.38,19.61,0.)
 var q=v(33.22,9.72,0.)
 plane(q[0],q[1],p[0],p[1])
 course(-1.1,3.24,[[1.478,1.24,1.52,1.65],[4.776,.423,1.996,2.637,"Side"],[7.94,1.24,1.597,1.65]],CREAM)
 for k in [-1,1]:part(4.776+k*2.965,.09,.019,3.896,1.301,.064,BROWN)
 part(4.776,3.368,.643,4.395,.238,1.592,SAND)
 solid(4.776,3.371,.643,4.395,.246,1.592,"Awning")
 part(4.776,3.492,.643,4.428,.045,1.647,TIN)
 for sign0 in BOTH:
  rod(4.776+sign0*1.844,2.402,-.113,4.776+sign0*1.844,3.293,1.267,.046,WOOD)
 for k in 2:
  var z=[1.221,2.719][k]
  var depth=[2.534,.462][k]
  var height=[.39,.222][k]
  part(4.776,height-.178,z,3.66,.356,depth,STONE)
  solid(4.776,height-.178,z,3.66,.356,depth,"Tread"+str(k))
  part(4.776,height-.029,z+depth*.5,3.702,.061,.055,TIN)
 for s in BOTH:
  var x=4.776+s*1.775
  rod(x,1.33,.012,x,1.33,2.39,.039,WOOD)
  rod(x,1.33,2.39,x,1.062,2.921,.039,WOOD)
  solid(x,.682,1.465,.088,1.272,2.915,"Rail"+str(int(x)))
  for i in 5:rod(x,.131,.19+i*.673,x,1.33 if i<4 else 1.115,.19+i*.673,.034,WOOD)

func gardens():
 # Three sets of collectors on the south pitches of the garden cross gables.
 plane(-558.4,90.04,-577.93759,92.85964)
 for t in [18.95,24.95,30.95,36.95]:
  for s in BOTH:
   rod(16.32,15.4,-t,16.32,13.15,-t-s*3.,.067,TIN)
   rod(16.32,13.15,-t-s*3.,17.54,13.15,-t-s*3.,.067,TIN)
  if t>36.:continue
  var turn=rot*Basis(Vector3.RIGHT,-.643501)
  for offset in [.45,1.71]:
   var y=15.4-.75*offset
   part(18.17,y+.092,-t-offset,3.479,.223,.126,TIN)
  for i in 3:
   var x=17.003+1.166*i
   m.box(pt(x,BASE+14.84,-t-1.08),Vector3(1.146,.102,2.147),STONE,1,0.,turn)
   m.box(pt(x,BASE+14.909,-t-1.08),Vector3(1.073,.054,2.061),Color("283244"),1,0.,turn)
 # Street joints stop at the reveals.
 for y in [.97,1.352,1.784,2.228,2.69,3.11,3.504,3.94]:
  var x0=0.
  for x in [2.45,5.2,7.65,10.1,12.75,15.25,17.95,20.421]:
   var w=.86 if x==10.1 else .683
   if x0<x-w:part((x-w+x0)*.5,y,.003,x-w-x0,.021,.012,Color("b19c84"))
   x0=x+w
 for seg in [[19.74,.244,36.911,.244],[36.91,.244,36.91,13.11],[36.91,15.87,36.91,42.84],[36.91,42.84,30.11,43.48]]:
  var a=v(seg[0],seg[1],0.)
  var b=v(seg[2],seg[3],0.)
  plane(a[0],a[1],b[0],b[1])
  part(span*.5,.087,0.,span,.598,.246,STONE)
  for h in [.455,1.546]:part(span*.5,h,0.,span,.058,.064,SLATE)
  var n=ceili(span/.16)
  for i in n+1:part(span*i/n,1.024,0.,.031 if i%12 else .101,1.319,.072,WOOD)
  solid(span*.5,.805,0.,span,1.769,.192,"Fence"+str(int(seg[0])))
 for seg in [[37.644,.94,37.644,13.11],[37.644,15.87,37.644,40.93],[37.64,.93,40.91,.93],[40.91,.93,42.51,2.84],[42.51,2.84,42.46,11.9],[42.46,11.9,37.64,11.9],[37.64,17.74,42.08,17.74],[42.08,17.74,40.71,39.86],[40.71,39.86,39.43,42.05],[39.43,42.05,37.64,42.05]]:
  var a=v(seg[0],seg[1],0.)
  var b=v(seg[2],seg[3],0.)
  hedge(a[0],a[1],b[0],b[1],1.921,BASE,"34")

func tiles():
 plane(-558.4,90.04,-577.93759,92.85964)
 for row in [[4.68,7.,16.90,.69],[13.63,7.01,17.08,.72],[20.96,7.08,16.95,.74],[5.19,9.64,16.39,.81],[9.49,11.44,16.41,1.63],[12.48,11.48,16.31,1.63],[23.74,5.15,17.95,4.1],[23.74,21.8,17.95,4.2],[23.74,33.94,17.95,3.7],[22.65,15.8,18.1,.98],[28.,13.2,16.35,1.12],[28.,21.9,16.35,1.12],[28.,33.9,16.35,1.12]]:
  var w=1.901 if row[0]==22.65 else .54
  var x=row[0]
  var z=-row[1]
  var h=row[2]
  var b=row[3]
  part(x,h-1.6,z,w,3.2,b,CREAM if x<21. else SAND)
  part(x,h-.064,z,w+.128,.128,b+.119,TIN)
  for i in ceili(b/.56):part(x,h,z-b*.5+b*(i+.5)/ceili(b/.56),w*.68,.033,.251,SLATE)
 for a in [[7.6,2.4],[11.2,2.4],[14.7,2.4],[3.7,11.4],[7.5,13.3],[14.7,13.5]]:
  var x=a[0]
  var t=a[1]
  var h=12.846+.506*t if t<5. else (19.8-.51*t if x<4. else 20.25-.496*t)
  var turn=rot*Basis(Vector3.RIGHT,.469 if t<5. else -.464)
  m.box(pt(x,BASE+h+.034,-t),Vector3(1.217,.167,1.462),TIN,1,0.,turn)
  m.box(pt(x,BASE+h+.125,-t),Vector3(1.041,.081,1.275),SLATE,1,0.,turn)
 for x in [4.67,16.92]:rod(x,12.83,-14.91,10.86,16.302,-7.92,.086,GREEN)
 rod(1.164,16.31,-6.83,20.94,16.302,-6.71,.082,GREEN)
 rod(23.34,17.188,-.91,23.66,17.052,-40.27,.094,TIN)

func build(scene,row):
 d=scene
 key="DF77"
 m.group="MOS_DF77"
 d.entrance_points[key]=[]
 var ring=row[1]
 for i in [3,6,7,8,19]:
  var a=ring[i]
  var b=ring[i-1]
  plane(a[0],a[1],b[0],b[1])
  var n={3:1,6:5,7:9,8:4,19:1}[i]
  for j in (3 if i in [3,6] else 4):
   var line=[]
   for k in n:
    var x=2.31 if i==19 else (k+.5)*span/n
    var y=[1.387,5.224,9.43][j] if i in [3,6] else [1.193,4.49,7.474,10.396][j]
    line.append([x,y,1.715 if i==19 else 1.351,2.103 if i in [3,6] else 1.793])
   var levels=[-1.18,4.209,8.205,12.64] if i in [3,6] else [-1.18,3.743,6.799,9.708,12.64]
   course(levels[j],levels[j+1],line,CREAM if i in [3,6] else SAND)
  part(span*.5,.091,.012,span,1.174,.061,BROWN)
  rod(.16,-.15,.095,.16,12.644,.095,.065,TIN)
 front()
 wing()
 tiles()
 gardens()
 var node=GEO._add(d,m.group,m.bake()[m.group],0.)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 for j in node.mesh.get_surface_count():
  if node.mesh.surface_get_material(j)==GEO._material(GEO.PAINT):
   var finish=preload("res://v660/moscickiego/house17.gd").plaster17(scene,Color.WHITE)
   finish.set_shader_parameter("grade",BASE)
   node.set_surface_override_material(j,finish)
 print("TW_MOS DF77 ",count," ",d.entrance_points[key].size())
