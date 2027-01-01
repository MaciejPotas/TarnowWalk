extends "res://v660/moscickiego/fronts.gd"

# 126301_1.0250.120_BUD, see wejscia28.md and wejscia30.md.
const KEY="osm-1036991611"
const PLAN=[Vector2(-498.663,99.07),Vector2(-498.286,102.773),Vector2(-492.566,102.588),Vector2(-492.722,98.879)]
const FLOOR=-12.946
const TIN=Color("656767")
const DARK=Color("45474a")
const PALE=Color("d4d0c3")

func record(scene):
 d=scene
 m.group="MOS_120"
 plane(PLAN[2].x,PLAN[2].y,PLAN[3].x,PLAN[3].y)
 var cap=[]
 var faces=[]
 for corner in PLAN:
  var offset=Vector3(corner.x,0.,corner.y)-start
  cap.append([corner.x,corner.y,-10.783+.05468*axis.dot(offset)-.00446*normal.dot(offset)])
 for i in 4:
  var a=PLAN[i-1]
  var b=PLAN[i]
  faces.append(["Wall",[[a.x,a.y,FLOOR],[b.x,b.y,FLOOR],cap[i],cap[i-1]]])
  var u=Vector3(a.x,cap[i-1][2],a.y)
  var v=Vector3(b.x,cap[i][2],b.y)
  var along=u.direction_to(v)
  var out=along.cross(Vector3.UP).normalized()
  var basis=Basis(along,out.cross(along),out)
  m.box((u+v)*.5,Vector3(u.distance_to(v)+.037,.123,.114),TIN,GEO.MATTE,0.,basis)
  m.box(Vector3((a.x+b.x)*.5,FLOOR-.184,(a.y+b.y)*.5),Vector3(a.distance_to(b),.874,.04),Color("89857e"),GEO.MATTE,0.,Basis(Vector3.UP,atan2(a.y-b.y,b.x-a.x)))
 faces.append(["Roof",cap])
 var mid=span*.5
 box(mid,-10.458,0.,span,.728,.22,PALE)
 var crown=d.barrier(pt(mid,-10.458,0.),Vector3(span,.728,.22))
 crown.rotation.y=yaw
 box(mid,-10.076,0.,span+.094,.067,.265,TIN)
 for side in BOTH:box(mid+side*1.382,FLOOR+1.013,.051,.121,2.284,.132,DARK)
 box(mid,FLOOR+2.123,.059,2.82,.129,.15,DARK)
 # Door leaf layout inferred. Keep the surveyed footprint closed.
 for side in BOTH:
  var x=mid+side*.662
  box(x,FLOOR+.948,.028,1.309,2.209,.052,TIN)
  for j in 15:box(x+(j-7)*.087,FLOOR+.951,.061,.018,2.18,.019,Color("747779"))
  for j in [0.,1.]:box(mid+side*1.298,FLOOR+.448+j*1.21,.087,.134,.067,.057,DARK)
  box(mid+side*.03,FLOOR+1.023,.072,.032,2.041,.033,DARK)
 box(mid+.094,FLOOR+.978,.088,.083,.237,.047,DARK)
 box(mid+.094,FLOOR+.939,.113,.024,.044,.017,PALE)
 box(mid+.158,FLOOR+1.041,.127,.186,.035,.07,PALE)
 var gate=d.barrier(pt(mid,FLOOR+.946,.03),Vector3(2.64,2.212,.068))
 gate.name="Garage120"
 gate.rotation.y=yaw
 for row in [[0.,.39,1.453],[.39,2.26,1.137],[2.26,span,.824]]:
  var x=(row[0]+row[1])*.5
  var w=row[1]-row[0]
  var slope=rot*Basis(Vector3.RIGHT,.063)
  var p=pt(x,-10.506-row[2]*.0315,row[2]*.5)
  m.box(p,Vector3(w,.079,row[2]*1.002),TIN,GEO.MATTE,0.,slope)
  var awning=d.barrier(p,Vector3(w,.079,row[2]*1.002))
  awning.basis=slope
  box(x,-10.516-row[2]*.063,row[2],w,.116,.039,DARK)
  for j in ceili(w/.22):
   m.box(p+axis*(j*.219-w*.5+.047)+Vector3.UP*.044,Vector3(.028,.017,row[2]),DARK,GEO.MATTE,0.,slope)
 for x in [.253,1.852,3.456]:
  var center=x==1.852
  var h=-10.817 if center else -10.967
  var depth=.127 if center else .021
  box(x,h,depth,.11,.123 if center else .196,.066,DARK)
  tube(Vector3(x,h,depth),Vector3(x,-10.566,.741),.025,DARK)
 plane(PLAN[1].x,PLAN[1].y,PLAN[2].x,PLAN[2].y)
 tube(Vector3(-.09,-10.838,.092),Vector3(span,-10.838,.092),.073,TIN)
 tube(Vector3(.206,-10.838,.092),Vector3(.206,-12.929,.092),.058,TIN)
 for h in [-11.21,-12.63]:box(.206,h,.072,.149,.042,.183,DARK)
 tube(Vector3(.206,-12.929,.092),Vector3(.206,-13.004,.235),.058,TIN)
 GEO._add(d,m.group,m.bake()[m.group],134.)
 print("TW_MOS 120 ",JSON.stringify(cap))
 return [FLOOR,faces]
