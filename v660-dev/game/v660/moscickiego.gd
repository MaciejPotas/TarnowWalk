extends RefCounted

# GUGiK survey ring indices (edge i ends at vertex i). The returns on
# either side of the main bays are only 0.3 to 0.45 m deep. They do
# not represent separate tenements, each with a separate street door.
# Entrance axes and finishes are provisional until photo verification.
const ENTRIES={"DF7D":20,"DF7E":14,"DD66":5}
const STREET={"DF7D":[0,18,20],"DF7E":[12,14,16],"DD66":[5]}
const PARTY={"DF7D":[1,2],"DF7E":[0,10,11]}
const WALK=preload("res://v660/promenade.gd")

static func foundation(d,mid,axis,front,length,y,yaw):
 # Ground at these points is sampled on the two terrain triangles.
 # Continue the backing below grade, and step the coping at stone joints.
 var covered=0
 var min_y=INF
 var max_y=-INF
 for i in 24:
  var pitch=length/24.
  var p=mid+axis*((i+.5)*pitch-length*.5)
  var lo=INF
  var hi=-INF
  for side in [-.5,0.,.5]:
   for dz in [.1,.235]:
    var g=WALK.floor_sample(d,p+axis*pitch*side+front*dz)
    lo=minf(lo,g)
    hi=maxf(hi,g)
  var cap=maxf(y+.435,hi+.313)
  var bottom=lo-.196
  min_y=minf(lo,min_y)
  max_y=maxf(hi,max_y)
  d.box(p+front*.09+Vector3.UP*(bottom+cap)*.5,Vector3(pitch,cap-bottom,.135),d.plaster,yaw,Color("605a57"))
  var n=ceili((cap-bottom)/.302)
  for course in n:
   var height=minf(.302,cap-.302*course-bottom)
   if height<.016:continue
   var center=cap-.302*course-height*.5
   var tone=Color("91887b").darkened(.065+.058*cos(3.77*i+course))
   d.box(p+front*.155+Vector3.UP*center,Vector3(pitch-.009,height-.009,.067),d.plaster,yaw,tone)
  d.box(p+front*.167+Vector3.UP*cap,Vector3(pitch-.005,.061,.215),d.trim,yaw)
  if cap>hi and bottom<lo:covered+=1
 print("TW660 DF7E footing ",JSON.stringify([covered,min_y,max_y]))

static func portal(d,key,pos,front,axis,w,h,yaw):
 var wood=Color({"DF7D":"584032","DF7E":"305654","DD66":"55423d"}[key])
 var border=Color("cbbfa9") if key!="DD66" else Color("b0a599")
 var brass=Color("c19a62")
 var dark=Color("31383a")
 var threshold=pos-Vector3.UP*h*.5
 var rise=h*.697
 var lite=h*.349
 var y=rise-lite*.5-.086
 d.box(pos+front*.262,Vector3(w+.048,h+.015,.064),d.plaster,yaw,wood)
 for s in [-1,1]:
  var jamb=threshold+axis*s*(w*.5+.116)
  d.box(jamb+Vector3.UP*h*.5+front*.176,Vector3(.188,h,.259),d.plaster,yaw,border)
  for dy in [.169,h-.1]:
   d.box(jamb+Vector3.UP*dy+front*.217,Vector3(.233,.197,.279),d.plaster,yaw,border.lightened(.11))
  var leaf=threshold+axis*s*w*.24
  d.box(leaf+Vector3.UP*y+front*.302,Vector3(w*.407,lite,.043),d.plaster,yaw,wood.darkened(.41))
  d.box(leaf+Vector3.UP*y+front*.333,Vector3(w*.367,lite-.06,.026),d.glass,yaw)
  for t in [-1.,1.]:
   d.box(leaf+Vector3.UP*(y+t*lite*.447)+front*.359,Vector3(w*.394,.03,.021),d.plaster,yaw,wood.lightened(.16))
  if key!="DD66":
   d.box(leaf+Vector3.UP*y+front*.36,Vector3(.034,lite,.026),d.plaster,yaw,wood)
  var rail=rise-lite-.155
  d.box(leaf+Vector3.UP*rail*.5+front*.32,Vector3(w*.407,rail-.095,.062),d.plaster,yaw,wood.lightened(.13))
  d.box(leaf+Vector3.UP*rail*.5+front*.354,Vector3(w*.357,rail-.178,.021),d.plaster,yaw,wood)
  var latch=threshold+axis*s*.109+Vector3.UP*1.03
  for dy in [-.163,.163]:
   d.box(latch+Vector3.UP*dy+front*.361,Vector3(.039,.039,.159),d.plaster,yaw,brass)
  d.box(latch+front*.439,Vector3(.036,.361,.034),d.plaster,yaw,brass)
  d.box(leaf+Vector3.UP*.135+front*.37,Vector3(w*.415,.099,.022),d.plaster,yaw,brass.darkened(.24))
 d.box(pos+front*.345,Vector3(.034,h,.043),d.plaster,yaw,wood.darkened(.32))
 var transom=h-rise-.144
 d.box(threshold+Vector3.UP*(rise+transom*.5+.062)+front*.312,Vector3(w-.11,transom,.061),d.glass,yaw)
 for i in [-1,0,1]:
  d.box(threshold+axis*i*w*.226+Vector3.UP*(rise+transom*.5+.062)+front*.366,Vector3(.034,transom,.056),d.plaster,yaw,wood)
 d.box(threshold+front*.349+Vector3.UP*rise,Vector3(w+.036,.102,.116),d.plaster,yaw,wood)
 for row in [[.084,.156,.484,.27],[.201,.074,.654,.336],[.253,.038,.727,.365]]:
  d.box(threshold+Vector3.UP*(h+row[0])+front*row[3],Vector3(w+row[2],row[1],row[3]*1.64),d.plaster,yaw,border)
 d.box(threshold+Vector3.UP*.038+front*.281,Vector3(w+.223,.114,.537),d.plaster,yaw,Color("8d8782"))
 var board=threshold+axis*(w*.5+.435)+Vector3.UP*1.423
 d.box(board+front*.131,Vector3(.18,.315,.134),d.plaster,yaw,dark)
 for j in 5:
  d.box(board+Vector3.UP*(.108-.026*j)+front*.204,Vector3(.107,.01,.017),d.plaster,yaw,brass)
 for i in [-1,1]:
  for j in 2:
   d.box(board+axis*.033*i-Vector3.UP*(.043+.048*j)+front*.213,Vector3(.03,.022,.028),d.trim,yaw)
 print("TW660 portal ",key," ",JSON.stringify([threshold.x,threshold.z,h,w,threshold.y]))

