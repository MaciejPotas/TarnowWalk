extends RefCounted

# Small free-standing kiosks and service pavilions from the Bema survey.
# Opening times and trading name of the eastern kiosk come from OSM 1009182539.
const SHOPS=["osm-1009182516","osm-1009182539"]
const ANNEXES=["osm-1009182514","osm-1009182532","osm-1009182533"]
const CANOPY="osm-1225949162"
static func configure(row):
 if row[0] in SHOPS or row[0] in ANNEXES:
  row[3]=3.138 if row[0] in SHOPS else 3.405
  row[4]=row[3]
  row[5]=1
static func small(key):
 return key in SHOPS or key in ANNEXES or key==CANOPY
static func label(d,text,p,yaw,size):
 var n=Label3D.new()
 n.text=text
 n.font_size=54
 n.pixel_size=size
 n.modulate=Color("f7eccd")
 n.position=p
 n.rotation.y=yaw
 n.visibility_range_end=43.
 d.add_child(n)
static func panel(d,key,i,center,axis,front,length,yaw,base):
 var brass=d.metal
 var p=center+Vector3.UP*base
 var named=key=="osm-1009182539"
 var tone=Color("355d58" if named else "574f48")
 var side=atan2(front.x,front.z)
 var h=3.138 if key in SHOPS else 3.405
 if key==CANOPY:
  var post=p-axis*length*.5+Vector3.UP*1.41
  d.box(post,Vector3(.144,3.396,.144),brass,yaw)
  var support=d.barrier(post,Vector3(.144,3.396,.144))
  support.rotation.y=yaw
  support.name="GatePost"+str(i)
  d.box(p+Vector3.UP*3.1,Vector3(length+.22,.264,.307),brass,yaw)
  d.box(p+Vector3.UP*3.236,Vector3(length+.24,.044,.319),d.trim,yaw)
  d.box(post-Vector3.UP*1.333,Vector3(.216,.24,.216),brass,yaw)
  if i==1:
   # Recessed timber soffit between the two five-metre side beams.
   for k in 16:
    var board=p+axis*(k-7.5)*.303-front*1.286+Vector3.UP*3.092
    d.box(board,Vector3(.296,.083,2.426),d.plaster,yaw,Color("947056" if k%3 else "85634e"))
   for k in [-1,1]:
    d.box(p+axis*1.31*k-front*1.282+Vector3.UP*3.003,Vector3(.091,.105,2.49),brass,yaw)
  return
 d.box(p+Vector3.UP*1.49+front*.056,Vector3(length,3.26,.15),d.plaster,yaw,tone)
 d.box(p+Vector3.UP*.262+front*.133,Vector3(length,.723,.047),d.plaster,yaw,tone.darkened(.41))
 d.box(p+Vector3.UP*(h-.096)+front*.092,Vector3(length+.395,.233,.444),brass,yaw)
 d.box(p+Vector3.UP*(h+.034)+front*.073,Vector3(length+.373,.056,.417),d.trim,yaw)
 for sign in [-1,1]:
  d.box(p+axis*sign*(length*.5-.056)+front*.135+Vector3.UP*1.48,Vector3(.142,2.973,.141),brass,yaw)
 if length<1.6:return
 if (i==2 and key!="osm-1009182532") or (i==0 and key=="osm-1009182532") or (key in ANNEXES and i==1):
  var entry=p+Vector3.UP*1.197+front*.165
  if key in SHOPS:
   if not d.entrance_points.has(key):d.entrance_points[key]=[]
   d.entrance_points[key].append([p+Vector3.UP*1.197,front,axis,2.521])
  d.box(entry,Vector3(1.169,2.521,.072),brass,yaw)
  d.box(entry+front*.064,Vector3(1.061,2.442,.059),d.plaster,yaw,tone.lightened(.112))
  d.box(entry+front*.12+Vector3.UP*.373,Vector3(.86,1.235,.06),d.panes[0],yaw)
  d.box(entry+front*.163-axis*.363-Vector3.UP*.193,Vector3(.193,.028,.086),d.trim,yaw)
  return
 var width=length-.49
 var pane=p+Vector3.UP*1.616+front*.181
 d.box(pane,Vector3(width+.199,1.658,.139),brass,yaw)
 d.box(pane+front*.081,Vector3(width,1.454,.088),d.panes[1 if key in SHOPS else 0],yaw)
 d.box(pane+front*.149+Vector3.UP*.324,Vector3(width,.068,.071),brass,yaw)
 for sign in [-1,1]:
  d.box(pane+front*.16+axis*sign*width*.248,Vector3(.061,1.449,.061),brass,yaw)
 d.box(pane+front*.196-Vector3.UP*.787,Vector3(width+.29,.084,.356),d.trim,yaw)
 if key in ANNEXES:return
 d.box(p+front*.22+Vector3.UP*2.666,Vector3(width+.226,.37,.198),d.plaster,yaw,tone.darkened(.346))
 if named:label(d,"K A Z I B U T",p+front*.342+Vector3.UP*2.662,side,.00417)
 if i in [0,1]:
  d.box(p+front*.216+Vector3.UP*2.4,Vector3(width+.198,.034,.26),d.lit,yaw)
  for j in 7:
   var col=["794032","476d64","c8a265","a28269","b97c51","76392d","5a676c"][j]
   d.box(pane+axis*(j-3)*width*.123+front*.141-Vector3.UP*.493,Vector3(width*.109,.382,.053),d.plaster,yaw,Color(col))
   d.box(pane+axis*(j-3)*width*.123+front*.179-Vector3.UP*.361,Vector3(width*.086,.042,.026),d.trim,yaw)
