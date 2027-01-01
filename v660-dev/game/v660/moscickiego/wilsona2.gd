extends "res://v660/moscickiego/fronts.gd"

# E0FE. South facade along Moscickiego. Local datum H 200.75.
const KEY="E0FE"
const BASE=-14.096
const PLASTER=Color("c8c0b4")
const SAND=Color("a08b7c")
const PLINTH=Color("995a50")
const TRIM=Color("efe3c9")
const FRAME=Color("f4f1eb")
const TIN=Color("493d38")
const IRON=Color("393539")
const RED=Color("80332b")
var faces=[]
var count=0

static func v(s,t,h):
 return [-968.46+.98519*s+.17148*t,60.31+.17148*s-.98519*t,BASE+h]

func side(s,t,u,r):
 var a=v(s,t,0.)
 var b=v(u,r,0.)
 plane(a[0],a[1],b[0],b[1])

func part(x,y,z,w,h,b,c):
 m.box(pt(x,BASE+y,z),Vector3(w,h,b),c,GEO.PAINT if c in [PLASTER,SAND,PLINTH,TRIM] else GEO.MATTE,0.,rot)

func rod(x,y,z,u,h,t,r,c):
 tube(Vector3(x,BASE+y,z),Vector3(u,BASE+h,t),r,c)

func solid(x,y,z,w,h,b,id):
 var body=d.barrier(pt(x,BASE+y,z),Vector3(w,h,b))
 body.rotation.y=yaw
 body.name=KEY+"_"+id

func fill(a,b,low,high,c,z=0.):
 if b<=a or high<=low:return
 part((a+b)*.5,(low+high)*.5,z-.081,b-a,high-low,.162,c)

const METAL=Color("bebeb0")
const LIGHT=Color("d4d2bf")
const DARK=Color("34333a")

func locker():
 # Twelve locker columns with a smaller control panel in the western bay.
 part(9.045,1.173,.595,5.917,2.079,.882,DARK)
 for e in BOTH:part(9.045+e*2.961,1.173,.575,.047,2.014,.846,METAL)
 part(9.045,2.218,.591,6.011,.092,.936,IRON)
 part(9.045,.158,.594,5.923,.088,.852,IRON)
 for i in 13:
  var x=6.112+i*.489
  for z in [.891,.231]:
   var ground=WALK.floor_sample(d,pt(x,0.,z))-BASE
   if i in [4,8]:
    for e in BOTH:part(x+e*.052,(.153+ground)*.5,z,.052,.209-ground,.067,IRON)
   elif i in [0,12]:part(x,(.153+ground)*.5,z,.041,.209-ground,.049,IRON)
  if i==12:continue
  x+=.2445
  var cuts=[.201,.43,.65,.87,1.09,1.31,1.53,1.75,2.174]
  if i==0:cuts=[.201,.43,.65,.76,.88,1.,1.53,1.65,1.75,2.174]
  if i in [1,4,5,8,9]:cuts=[.201,.43,.65,.76,.87,.98,1.09,1.2,1.31,1.42,1.53,1.64,1.75,2.174]
  for j in cuts.size()-1:
   var y=(cuts[j]+cuts[j+1])*.5
   var h=cuts[j+1]-cuts[j]-.018
   var panel=i==0 and j==5
   part(x,y,1.013,.469,h,.057,IRON if panel else LIGHT)
   if panel:
    part(x,y+.059,1.049,.337,.263,.024,Color("14171c"))
    part(x,y+.062,1.065,.271,.204,.014,Color("375566"))
    part(x-.044,y-.152,1.063,.174,.039,.042,METAL)
    part(x+.119,y-.149,1.066,.072,.076,.033,TIN)
   else:part(x+.196,y,1.046,.028,.012,.014,SAND)
 part(6.831,2.364,1.187,1.477,.116,1.124,DARK)
 for s in [6.283,7.383]:
  part(s,2.278,1.468,.108,.103,.188,FRAME)
  rod(s,2.163,.949,s,2.321,1.571,.022,IRON)
 part(6.84,1.958,1.053,1.414,.406,.017,Color("532349"))
 part(6.84,1.804,1.067,1.414,.088,.015,Color("db6324"))
 kana_label("Oszczędzaj na każdej paczce",6.84,BASE+1.805,1.08,.000978,FRAME)
 kana_label("allegro SMART!",6.84,BASE+2.041,1.066,.00213,FRAME)
 kana_label("InPost",11.512,BASE+1.954,1.064,.00348,DARK)
 kana_label("Paczkomat",11.076,BASE+.445,1.067,.00285,DARK)
 kana_label("24h",11.708,BASE+.445,1.068,.00274,Color("d69315"))
 for k in 13:
  var a=1.44+k*.254
  rod(11.016+.112*cos(a),1.954+.112*sin(a),1.062,11.016+.187*cos(a),1.954+.187*sin(a),1.062,.009,Color("d69f16"))
 solid(9.045,1.114,.596,5.92,2.287,.895,"Locker")
 solid(6.831,2.344,1.187,1.477,.154,1.124,"Hood")

func service():
 part(6.757,2.815,.244,.747,.531,.448,TRIM)
 rod(6.631,2.817,.467,6.631,2.817,.478,.217,IRON)
 for i in 7:
  var y=(i-3)*.056
  part(6.631,2.817+y,.494,.407-absf(y)*.99,.016,.018,METAL)
 for i in 11:
  var x=(i-5)*.032
  part(6.631+x,2.817,.507,.009,.394-absf(x)*.92,.011,METAL)
 part(7.021,2.904,.478,.149,.063,.029,SAND)
 for path in [[6.419,2.758,.253,6.105,2.659,.148],[6.105,2.659,.148,6.074,2.396,.101],[6.074,2.396,.101,5.794,2.397,.081]]:
  rod(path[0],path[1],path[2],path[3],path[4],path[5],.038,TRIM)
 rod(5.794,2.397,.081,5.794,2.397,-.049,.039,TRIM)
 for x in [6.515,7.]:
  part(x,2.537,.231,.042,.049,.491,IRON)
  rod(x,2.322,.008,x,2.526,.347,.018,TIN)
 for item in [[4.66,1.18,.381,.38],[5.01,1.074,.302,1.091],[5.348,1.074,.334,1.091],[5.155,1.786,.409,.28]]:
  var x=item[0]
  var y=item[1]
  var w=item[2]
  var h=item[3]
  part(x,y,.031,w,h,.064,PLINTH)
  part(x,y,.075,w-.027,h-.027,.047,METAL)
  part(x+.082,y,.112,.031,.048,.024,TIN)
  for n in 3:part(x-.027,y+h*.331-n*.031,.102,w*.461,.011,.014,PLINTH)
 for s in [7.6,9.163,10.762,12.121]:part(s,2.646,.023,.049,.794,.068,TRIM)
 part(9.82,2.576,.034,4.729,.041,.067,TRIM)

func front():
 side(0.,0.,12.36,0.)
 fill(0.,span,-1.34,.384,PLINTH)
 fill(0.,span,.384,.453,PLASTER)
 fill(0.,span,.453,.537,PLINTH)
 fill(0.,span,.537,1.991,PLASTER)
 fill(0.,3.012,1.991,2.946,PLASTER)
 fill(5.799,span,1.991,2.946,PLASTER)
 fill(0.,span,2.946,3.664,PLASTER)
 part(4.405,2.469,-.139,2.784,.944,.058,IRON)
 for e in BOTH:
  part(4.405+e*.685,2.461,-.091,1.317,.881,.066,Color("758d83").lightened(.025*e+.037))
  part(4.405+e*1.374,2.465,-.045,.051,.953,.194,METAL)
  part(4.405,2.465+e*.452,-.054,2.785,.051,.203,METAL)
 part(4.405,2.463,-.029,.049,.923,.087,METAL)
 part(4.405,1.984,.048,2.927,.056,.241,RED)
 solid(6.18,1.436,-.109,12.36,4.712,.22,"South")
 fascia(3.811,.756)
 locker()
 service()

func fascia(top,h):
 part(span*.5,top-h*.5,.087,span+.066,h,.417,RED)
 var n=ceili(span/.079)
 for i in n:
  var x=(i+.5)*span/n
  part(x,top-h*.5,.304,.033,h,.035,Color("8d3c31"))
 part(span*.5,top-.026,.11,span+.135,.074,.493,TIN)

func service_door(x,h,id):
 var mid=h+1.045
 part(x,mid,-.214,1.34,2.09,.089,IRON)
 for e in BOTH:
  part(x+e*.666,mid,-.103,.073,2.1,.251,RED)
  part(x+e*.302,mid,-.126,.559,1.996,.083,METAL)
  part(x+e*.297,mid+.269,-.075,.461,1.193,.036,SLATE)
  part(x+e*.065,mid,-.031,.031,.342,.066,TIN)
 part(x,mid+1.044,-.08,1.48,.117,.218,RED)
 part(x,h-.069,.124,1.452,.137,.712,PLINTH)
 solid(x,h-.069,.124,1.452,.137,.712,id+"Sill")
 solid(x,mid,-.161,1.348,2.09,.178,id)
 d.entrance_points[key].append([pt(x,BASE+mid,-.072),normal,axis,2.09])

func perimeter():
 # The side entrances are estimated from historic returns. No shop assignments.
 var outline=[[12.36,0.],[12.,25.],[6.06,24.94],[5.59,40.02],[-6.99,39.6],[-6.37,17.12],[-.29,17.39],[-.13,7.45],[-6.07,7.36],[-5.99,2.4],[-.05,2.49],[0.,0.]]
 for i in outline.size()-1:
  var a=outline[i]
  var b=outline[i+1]
  side(a[0],a[1],b[0],b[1])
  var top=3.202 if i in [7,8,9] else 3.84
  var x=11.981 if i==0 else 8.915 if i==3 else -1.
  var id="East" if i==0 else "North"
  var h=.002 if i==0 else -.014
  if x>0.:
   service_door(x,h,id)
   fill(x-.7,x+.7,h+2.09,top-.119,PLASTER)
  var intervals=[[0.,span]] if x<0. else [[0.,x-.7],[x+.7,span]]
  for interval in intervals:
   var l=interval[0]
   var r=interval[1]
   fill(l,r,-1.337,.384,PLINTH)
   fill(l,r,.384,.453,PLASTER)
   fill(l,r,.453,.537,PLINTH)
   fill(l,r,.537,top-.103,PLASTER)
   solid((l+r)*.5,1.318,-.099,r-l,5.201,.202,"Wall"+str(i)+"_"+str(int(l)))
  if i in [0,1,2,9,10]:fascia(top,.756 if i==0 else .498)
  else:part(span*.5,top-.138,.018,span+.167,.293,.502,RED if i in [7,8] else TIN)
  if i==2:part(2.544,3.682,.583,.119,.086,1.09,TRIM)
  if i==6:part(span*.5,3.607,.384,span,.154,1.114,TIN)
  for pos in [.174,span-.182] if span>9. else [span-.176]:
   if absf(pos-x)<.883:continue
   rod(pos,-.581,.087,pos,top-.292,.087,.063,TIN)
   for y in [.532,2.043]:part(pos,y,.078,.152,.055,.192,IRON)

func rooftop():
 side(0.,0.,12.36,0.)
 for a in [[5.67,6.56,2.51,4.52,5.09],[.33,2.54,5.89,6.78,5.06],[3.98,5.76,6.02,6.88,5.04],[2.55,3.4,9.24,10.77,5.05],[5.45,6.33,9.57,10.99,5.07],[5.99,7.49,15.03,15.88,5.11],[8.6,9.72,15.02,15.88,5.03],[.55,2.32,17.94,18.75,5.02],[3.05,4.43,17.98,18.87,5.03],[5.05,7.38,18.,18.91,5.2],[5.25,6.1,21.37,23.1,5.1],[-4.84,-3.7,26.83,27.7,5.09],[-3.19,-1.14,26.89,27.75,5.06],[1.96,3.79,27.,27.85,5.08],[-3.94,-2.47,29.86,30.65,5.01],[-1.01,-.1,29.92,31.94,5.07],[-6.04,-5.01,34.32,35.13,4.99],[-4.26,-2.77,36.63,38.68,5.06]]:
  var x=(a[0]+a[1])*.5
  var z=-(a[2]+a[3])*.5
  var w=a[1]-a[0]
  var b=a[3]-a[2]
  var top=a[4]
  part(x,top-.847,z,w-.165,1.445,b-.165,METAL)
  part(x,top-.089,z,w,.158,b,TRIM)
  for j in 3:
   var wide=w>b
   part(x+((j-1)*w*.268 if wide else 0.),top-.247,z+(0. if wide else (j-1)*b*.263),w*(.151 if wide else .931),.151,b*(.94 if wide else .152),DARK)
  count+=1
 for a in [[10.66,3.65],[-1.17,28.53],[-3.12,35.97]]:
  rod(a[0],3.54,-a[1],a[0],4.64,-a[1],.191,RED)
  rod(a[0],4.633,-a[1],a[0],4.779,-a[1],.283,PLINTH)
 for p in [[-954.97,64.4,201.2],[-951.75,64.88,201.41],[-948.53,65.52,201.33],[-945.37,66.01,201.26],[-944.18,63.45,201.31]]:
  var pt0=Vector3(p[0],0.,p[1])
  pt0.y=WALK.floor_sample(d,pt0)
  var height=p[2]-214.846-pt0.y
  m.tube(pt0-Vector3.UP*.1,pt0+Vector3.UP*(height-.047),.126,PLINTH,1,9)
  m.tube(pt0+Vector3.UP*(height-.067),pt0+Vector3.UP*height,.128,METAL,1,9)
  d.barrier(pt0+Vector3.UP*(height-.042)*.5,Vector3(.229,height+.042,.229)).name="E0FE_Post"+str(p[0])

func record(scene,raw):
 d=scene
 key=KEY
 m.group="MOS_E0FE"
 d.entrance_points[key]=[]
 front()
 perimeter()
 rooftop()
 # Preserve the measured vertical return between the two roof levels.
 for face in raw[1]:
  if face[0]=="Roof" or face==raw[1][13]:faces.append(face)
 faces.append(["Wall",[v(.44,0.,0.),v(.44,7.71,0.),v(.44,7.71,3.413),v(.44,0.,3.418)]])
 var node=GEO._add(d,m.group,m.bake()[m.group],0.)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 for j in node.mesh.get_surface_count():
  if node.mesh.surface_get_material(j)==GEO._material(GEO.PAINT):
   var finish=preload("res://v660/moscickiego/house17.gd").plaster17(scene,Color.WHITE)
   finish.set_shader_parameter("grade",BASE)
   node.set_surface_override_material(j,finish)
 print("TW_MOS E0FE ",count," ",d.entrance_points[key].size())
 return [BASE,faces]
