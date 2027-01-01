extends "res://v660/north.gd"

# Kapitulna 12, street edge 0 of E0B3. Surveyed eaves at 17.18.
const MINT=Color("bdd0ba")
const TRIM=Color("95b48d")
const SILL=Color("74746a")
const WHITE=Color("faf6ef")
const PANEL=Color("5d351f")
const OAK=Color("75452a")
const TIN12=Color("72695c")
const INK=Color("272222")
const AXES=[1.611,3.966,7.175,10.367,12.761]

func install(district,corner,axis,front,length,low,high):
 d=district
 m.group="Kapitulna_12"
 grades[m.group]=8.02
 L=length
 f=Transform3D(Basis(axis,Vector3.UP,front),corner)
 box(L*.5,(high+low)*.5,.047,L,high-low,.107,MINT)
 box(L*.5,(8.871+low)*.5,.073,L,8.871-low,.092,MINT.darkened(.146))
 box(L*.5,8.864,.116,L,.039,.037,MINT)
 for y in [12.035,high-.12]:
  box(L*.5,y-.163,.126,L,.157,.129,TRIM.darkened(.093))
  box(L*.5,y-.067,.161,L,.081,.199,TRIM)
  box(L*.5,y,.195,L,.068,.254,TRIM.lightened(.081))
 box(L*.5,12.986,.179,L,.068,.32,SILL)
 beam(Vector3(0.,high,.332),Vector3(L,high,.332),.086,PANEL)
 for i in AXES.size():
  var x=AXES[i]
  pane(x,14.226,2.369,i,1)
  if i!=2:pane(x,10.061,2.094,i,0)
  for col in [-1,0,1]:
   var u=x+col*.376
   box(u,16.365,.126,.284,.45,.069,MINT.darkened(.242))
   box(u,16.365,.163,.163,.347,.024,INK)
   for j in 5:box(u,16.234+.063*j,.183,.16,.017,.023,SILL)
 door12(AXES[2])
 lamp12(5.975,11.169)
 drain(8.834,low,high)
 install_fronts()

func pane(x,y,h,index,level):
 var w=1.169
 box(x,y,.129,w+.367,h+.244,.083,TRIM)
 box(x,y,.164,w+.165,h+.109,.082,INK)
 d.box(pt(x,y,.217),Vector3(w,h,.031),d.panes[0],f.basis.get_euler().y)
 for s in S:
  box(x+s*.565,y,.251,.084,h,.093,WHITE)
  box(x+s*.697,y,.201,.066,h+.203,.118,TRIM.lightened(.12))
  box(x,y+s*(h*.5-.035),.246,w,.068,.083,WHITE)
 box(x,y,.263,.083,h,.081,WHITE)
 box(x,y+h*.179,.278,w,.112,.088,WHITE)
 box(x,y+h*.5+.107,.219,w+.372,.062,.141,TRIM.lightened(.13))
 box(x,y-h*.5-.028,.236,w+.276,.066,.328,SILL)
 if level:
  for row in 4:
   box(x,y+h*.5+.258+.064*row,.187+.013*row,1.569+.076*row,.067,.201+.057*row,TRIM.darkened(.025*row))
  box(x,y+h*.5+.491,.252,1.941,.047,.449,SILL)
 if d.measuring:
  var p=pt(x,y,.213)
  d.survey_bays.append(["E0B3",0,level,index,false,p.x,p.z,y,w,h])

func door12(x):
 var foot=pt(x,0.,0.)
 var grade=preload("res://v660/promenade.gd").floor_sample(d,foot+f.basis.z*.52)
 var sill=grade+.1275
 var h=11.261-sill
 var center=foot+Vector3.UP*(sill+h*.5)
 if not d.entrance_points.has("E0B3"):d.entrance_points["E0B3"]=[]
 d.entrance_points["E0B3"].append([center,f.basis.z,f.basis.x,h])
 if d.measuring:
  d.survey_bays.append(["E0B3",0,0,2,true,center.x,center.z,center.y,1.531,h])
  d.survey_doors.append(["E0B3",center,f.basis.z,f.basis.x,h,1.531,0,2])
 box(x,center.y,.124,1.711,h+.058,.104,WHITE)
 box(x,center.y,.182,1.54,h,.078,PANEL)
 box(x,10.977,.229,1.347,.438,.032,INK)
 box(x,10.679,.239,1.538,.112,.081,OAK)
 for leaf in [[-.474,.368],[.211,.842]]:
  var u=x+leaf[0]
  for side in S:box(u+side*leaf[1]*.5,(grade+10.647)*.5,.226,.077,10.647-grade,.078,OAK)
  for j in 3:
   var a=lerpf(grade+.086,10.611,j/3.)
   var b=lerpf(grade+.086,10.611,(j+1)/3.)
   box(u,(a+b)*.5,.237,leaf[1]-.103,b-a-.103,.052,INK)
   box(u,(a+b)*.5,.254,leaf[1]-.157,b-a-.156,.074,OAK)
 box(x-.276,grade+1.174,.273,.093,.259,.108,IRON)
 beam(Vector3(x-.276,grade+1.212,.302),Vector3(x-.276,grade+1.212,.394),.021,IRON)
 beam(Vector3(x-.276,grade+1.212,.394),Vector3(x-.09,grade+1.212,.394),.022,IRON)
 box(x,grade+.0375,.239,1.698,.18,.478,ROCK)
 var tread=d.barrier(pt(x,grade+.0375,.239),Vector3(1.698,.18,.478))
 tread.name="E0B3_Tread"
 tread.basis=f.basis
 box(x-1.771,9.259,.139,1.018,.756,.097,INK)
 box(x-1.976,9.487,.203,.238,.076,.044,Color("d4a84e"))
 box(x-1.143,9.901,.145,.096,.258,.139,IRON)
 box(x+1.132,8.727,.168,.428,.581,.174,SILL)
 beam(Vector3(x+1.106,grade-.374,.202),Vector3(x+1.106,8.489,.202),.042,TIN12)
 for j in 4:
  for k in 6:dot(x+1.014+j*.079,8.548+.071*k,.261,.017,INK)

func lamp12(x,y):
 box(x-.324,y-.121,.163,.324,.399,.126,Color("172f58"))
 plaque(x-.324,y-.071,.233,"12",.144,WHITE)
 plaque(x-.324,y-.246,.233,"Kapitulna",.039,WHITE)
 box(x,y-.221,.175,.149,.346,.183,IRON)
 beam(Vector3(x,y-.322,.219),Vector3(x,y-.131,.513),.037,IRON)
 box(x,y+.051,.513,.208,.361,.216,Color("ded9c8"))
 for side in S:
  for depth in S:
   beam(Vector3(x+side*.094,y-.134,.513+depth*.096),Vector3(x+side*.145,y+.223,.513+depth*.146),.019,IRON)
 profile(x,y+.215,.513,[[0.,.224],[.048,.226],[.171,.056],[.246,.017]],IRON)
 display_light(x,y,.628,3.,.193)

func drain(x,low,high):
 var clay=Color("b26b4a")
 beam(Vector3(x,high,.317),Vector3(x,high-.314,.392),.102,clay)
 beam(Vector3(x,high-.314,.392),Vector3(x,11.523,.392),.101,clay)
 beam(Vector3(x,11.523,.392),Vector3(x-.184,10.13,.37),.101,PANEL)
 beam(Vector3(x-.184,10.13,.37),Vector3(x-.184,low,.37),.117,IRON)
 for y in [8.994,9.417,9.481,9.736,10.082,10.163]:
  beam(Vector3(x-.184,y,.37),Vector3(x-.184,y+.041,.37),.147,IRON)
 dot(x-.184,9.614,.485,.104,PANEL,.051)
 dot(x-.184,9.614,.516,.071,TIN12,.022)
 for y in [10.086,11.547,13.153,15.835]:
  beam(Vector3(x-(.184 if y<11. else 0.),y,.088),Vector3(x-(.184 if y<11. else 0.),y,.371),.039,IRON)
