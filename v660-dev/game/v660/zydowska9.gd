extends "res://v660/north.gd"

const A=Vector3(323.065,0.,-139.928)
const B=Vector3(316.755,0.,-138.528)
const C=Vector3(319.585,0.,-128.308)
const E=Vector3(325.755,0.,-129.748)
const BLUSH=Color("efd2c4")
const CHERRY=Color("60382d")
const PORCELAIN=Color("f2e8d9")

static func probes(space):
 var routes=[]
 for edge in [[A,B,69],[B,C,110],[C,E,67]]:
  var along=edge[0].direction_to(edge[1])
  var street=along.cross(Vector3.UP)
  # The rear court ends against the perpendicular wall of Kreta 2.
  var stop=edge[1]-along*.542 if edge[1]==E else edge[1]
  for offset in [.883,1.204,1.584]:
   routes.append([edge[0]+street*offset,stop+street*offset,edge[2]])
 for u in [4.67,4.97,5.27]:
  var v=C.direction_to(E)
  var door=C+v*u
  var out=v.cross(Vector3.UP)
  routes.append([door+out*1.95,door+out*.53,16])
 var checks=[]
 var along=A.direction_to(B)
 var street=along.cross(Vector3.UP)
 for u in [3.39,3.69,3.99]:
  var door=A+along*u
  routes.append([door+street*1.95,door+street*.53,16])
 for x in [.87,1.28,1.69,2.77,3.33,3.89,4.78,5.25,5.72]:
  var p=A+along*x+street*.325
  var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*7.,p+Vector3.UP*4.,1))
  if not hit:return false
  checks.append(hit.position.y)
 print("TW_D828_GRADE ",JSON.stringify(checks))
 return preload("res://v660/wekslarska13.gd").check_tracks(space,routes,"TW_D828_FOOT ")

func align9(a,b):
 var v=b-a
 L=v.length()
 f=Transform3D(Basis(Vector3.UP,atan2(-v.z,v.x)),a)

func street9(district):
 d=district
 address=9
 m.group="Zydowska_9_D828"
 align9(A,B)
 plaster9(BLUSH)
 for k in 2:
  for i in 3:
   sash9([1.13,3.23,5.33][i],10.89+3.03*k,1.08,1.81,k+1,i,0 if i<2 else 5)
 sash9(1.28,7.53,1.687,1.78,0,0,0)
 sash9(3.69,7.095,1.387,2.45,0,0,5,true)
 for u in [.181,5.876]:
  box(u,6.69,.122,.312,.61,.09,ASH)
  box(u,6.69,.172,.274,.56,.018,ROCK)
  for i in 4:box(u,6.855-.033*i,.184,.236,.012,.014,IRON)
  dot(u+.089,6.62,.189,.022,IRON)
 for i in 14:
  var a=i/14.
  var b=(i+1)/14.
  beam(Vector3(1.28+a*2.41,8.94-1.6*a*(1.-a),.17),Vector3(1.28+b*2.41,8.94-1.6*b*(1.-b),.17),.009,DARK)
 for u in [1.28,3.69]:box(u,8.94,.125,.061,.121,.112,IRON)
 pipe9(6.306)
 lantern9(5.994,9.52)
 # Chimney projects through the imported pitch near the lane.
 box(4.74,17.26,-4.075,.726,2.78,.811,Color("c7aea0"))
 box(4.74,18.652,-4.075,.829,.127,.912,SLATE)
 box(4.74,18.747,-4.075,.841,.071,.925,PORCELAIN)
 align9(B,C)
 plaster9(Color("dfc6b8"))
 # Two narrow reveals visible obliquely in the municipal yard photo.
 for y in [10.33,13.54]:
  box(6.91,y,.093,.341,.745,.041,ROCK)
  box(6.91,y,.12,.246,.625,.031,Color("483e3b"))
  box(6.91,y,.142,.028,.625,.034,ASH)
  box(6.91,y-.358,.143,.409,.047,.142,SLATE)
 for y in [6.23,7.52]:
  box(10.22,y,.113,.09,.126,.133,IRON)
  beam(Vector3(10.22,y-.082,.16),Vector3(10.22,y+.082,.16),.054,ASH)
 # Open leaf along the wall keeps the through lane clear.
 for x in [8.44,10.22]:box(x,6.81,.16,.054,1.96,.059,IRON)
 for y in [5.972,6.82,7.704]:box(9.33,y,.16,1.78,.045,.04,IRON)
 for i in 16:box(8.54+.104*i,6.84,.16,.009,1.71,.011,IRON)
 for i in 12:box(9.33,6.053+.138*i,.16,1.77,.009,.012,IRON)
 align9(C,E)
 plaster9(Color("e6c6bf"),false)
 sash9(2.11,6.894,.432,.627,0,0,2)
 for j in 4:box(1.95+j*.104,6.894,.186,.018,.668,.021,IRON)
 sash9(4.97,6.784,1.01,2.14,0,1,2,true)
 var end=L
 m.layer(1).quad(pt(0.,15.71,.084),pt(.42,15.71,.084),pt(.42,16.023,.084),pt(0.,15.784,.084),f.basis.z,Color("e6c6bf"))
 beam(Vector3(0.,15.784,.097),Vector3(.42,16.023,.097),.057,IRON)
 m.layer(1).quad(pt(.42,15.71,.084),pt(end,15.71,.084),pt(end,19.305,.084),pt(.42,16.023,.084),f.basis.z,Color("e6c6bf"))
 beam(Vector3(.42,16.023,.067),Vector3(end,19.305,.067),.057,IRON)
 for k in 2:
  sash9(2.11,10.42+k*3.13,1.047,1.605,k+1,0,2)
  sash9(4.97,10.588+k*3.13,.369,.539,k+1,1,2)
 for sign9 in S:box(3.21,16.58,.093,.038,.713,.036,IRON,1,sign9*.511)
 align9(E,A)
 m.layer(1).quad(pt(0.,15.74,0.),pt(6.175,15.74,0.),pt(6.175,19.344,0.),pt(0.,19.304,0.),f.basis.z,BLUSH)
 m.layer(1).quad(pt(6.175,15.74,0.),pt(L,15.74,0.),pt(L,15.844,0.),pt(6.175,19.344,0.),f.basis.z,BLUSH)
 install_fronts()

func plaster9(tint,ledge=true):
 box(L*.5,10.548,.041,L,10.606,.08,tint)
 box(L*.5,5.681,.081,L,.782,.042,Color("ac9287"))
 if ledge:
  box(L*.5,15.677,.118,L,.246,.158,tint.lightened(.14))
  box(L*.5,15.803,.165,L,.102,.214,IRON)
  box(L*.5,15.866,.163,L,.037,.225,PORCELAIN)

func sash9(x,y,w,h,k,i,side,entry=false):
 var p=pt(x,y,0.)
 if entry:
  var start=Vector3(319.705,0.,-139.178) if side==5 else Vector3(319.995,0.,-128.388)
  var tangent=start.direction_to(B if side==5 else E)
  p=start+tangent*(p-start).dot(tangent)+Vector3.UP*y
 if d.measuring:d.survey_bays.append(["D828",side,k,i,entry,p.x,p.z,y,w,h])
 if entry:
  if not d.entrance_points.has("D828"):d.entrance_points["D828"]=[]
  d.entrance_points["D828"].append([p,f.basis.z,f.basis.x,h])
  if d.measuring:d.survey_doors.append(["D828",p,f.basis.z,f.basis.x,h,w,side,i])
 var trim=PORCELAIN if side==2 else CHERRY
 var base=y-h*.5
 box(x,y,.084,w+.142,h+.121,.023,Color("ae897d"))
 box(x,y,.103,w,h,.025,DARK)
 box(x,y,.121,w-.086,h-.084,.019,[Color("43505b"),Color("53606c"),Color("35424f")][(i+k)%3])
 for s in S:
  box(x+s*(w*.5-.027),y,.149,.054,h,.054,trim)
  box(x,y+s*(h*.5-.027),.149,w,.054,.054,trim)
 if w>.52:
  if not entry:
   box(x,y,.14,.059,h,.043,trim)
   if k==0 or side==2:
    for j in 9:
     box(x+w*(.16+.032*j),y,.133,.032*w,h-.116,.005,PORCELAIN.darkened(.051*(j%3)))
  if side!=2:box(x,y+h*.214,.148,w,.067,.041,trim)
 if entry and side==2:
  for j in 10:box(x+w*(j-4.5)*.1,y,.171,w*.096,h-.056,.045,CHERRY)
  box(x-.337,y,.209,.153,.031,.071,IRON)
  box(x,base-.023,.155,w+.116,.083,.301,ROCK)
 elif entry:
  box(x,base+.495,.147,w,.99,.048,CHERRY)
  for s in S:
   box(x+s*.233,base+.502,.175,.391,.795,.024,DARK)
   box(x+s*.233,base+.502,.189,.339,.747,.023,WOOD)
  box(x-.399,base+1.031,.197,.064,.209,.029,GILD)
  box(x-.328,base+1.061,.234,.178,.028,.052,GILD)
  box(x,base-.023,.155,w+.116,.083,.301,ROCK)
 else:
  box(x,base-.029,.129,w+.155,.055,.23,SLATE)
  box(x,base+.015,.198,w+.13,.045,.119,PORCELAIN)

func pipe9(x):
 beam(Vector3(x,5.871,.177),Vector3(x,15.728,.177),.071,IRON)
 for y in [6.377,9.322,12.41,15.377]:
  box(x,y+.028,.098,.077,.055,.098,IRON)
  beam(Vector3(x,y,.177),Vector3(x,y+.059,.177),.083,ASH)

func lantern9(x,y):
 box(x,y,.096,.112,.537,.109,IRON)
 box(x,y,.629,.053,.058,1.089,IRON)
 beam(Vector3(x,y-.209,.138),Vector3(x,y,.869),.022,IRON)
 for i in 12:
  var a=TAU*i/12.
  var b=TAU*(i+1)/12.
  beam(Vector3(x,y-.116+.086*cos(a),.386+.086*sin(a)),Vector3(x,y-.116+.086*cos(b),.386+.086*sin(b)),.013,IRON)
 box(x,y+.137,1.051,.077,.291,.077,IRON)
 box(x,y+.239,1.051,.291,.046,.291,IRON)
 box(x,y+.473,1.051,.284,.434,.284,Color("ffe3ad"))
 for s in S:
  for t in S:beam(Vector3(x+s*.141,y+.242,1.051+t*.141),Vector3(x+s*.209,y+.704,1.051+t*.209),.018,IRON)
 for i in 5:box(x,y+.712+.04*i,1.051,.49-.087*i,.051,.49-.087*i,IRON if i==0 else PORCELAIN)
 display_light(x,y+.41,1.19,3.8,.51)
