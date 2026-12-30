extends RefCounted

# Reference views of the northern facade and the attic
# https://commons.wikimedia.org/wiki/File:Ratusz_w_Tarnowie_-_01.jpg
# https://www.rmfclassic.pl/scratch/classic2013/static-images/c0/dd2fb77e08987f95.jpg
# Stylised sandstone carvings. Keep small parts in the district batches.
var h
var limestone
var shade
var dark
var copper
var carving=[]
var palette=[]
var heads=0
var pinnacles=0

func place(t):
 h.base=t.origin
 h.frame=t.basis
 h.yaw=atan2(-t.basis.x.z,t.basis.x.x)

func line(a,b,z,thickness,depth,mat):
 var p=(a+b)*.5
 h.piece(p.x,p.y,z,a.distance_to(b)+.009,thickness,depth,mat,(b-a).angle())

func scroll(x,side,r,cy):
 var last=Vector2(x+side*(.31+r),cy-r)
 for i in 19:
  var t=-PI*.5+i*.385
  var radius=r*(1.-.037*i)
  var v=Vector2(x+side*(.31+r+radius*cos(t)),cy+radius*sin(t))
  if i>0:
   line(last,v,.286,.103,.153,h.brick)
   line(last,v,.378,.037,.033,shade)
  last=v
 carve(last.x,last.y,.37,.071,.071,.047,Color("d9b791"))

func finial(x):
 pinnacles+=1
 # A narrow throat and two pierced side lobes leave the sky visible
 # between the central stem and the curved stone brackets.
 var warm=Color("dfd0b1")
 var weathered=Color("b8a88a")
 for row in [[14.253,.302,.073],[14.342,.183,.107],[14.44,.282,.064],
             [14.566,.082,.189],[14.81,.107,.166],[14.913,.167,.076],
             [15.053,.086,.128],[15.186,.057,.067]]:
  carve(x,row[0],.114,row[1],row[2],row[1],warm if row[1]<.2 else weathered)
 for side in [-1,1]:
  var a=Vector2(x+side*.145,14.427)
  for segment in 9:
   var u=(segment+1)/9.
   var b=Vector2(x+side*(.142-.062*u+.139*sin(u*PI)),14.427+.466*u)
   line(a,b,.12,.064,.148,limestone)
   a=b
  carve(x+side*.239,14.633,.13,.066,.094,.093,weathered)
 h.piece(x,15.292,.114,.042,.131,.042,copper)

func crest(xs,shared_corner=false):
 for j in xs.size():
  var x=xs[j]
  h.piece(x,13.745,.08,.54,.66,.55,h.brick)
  h.piece(x,14.049,.101,.654,.122,.623,shade)
  h.piece(x,14.151,.103,.75,.084,.701,limestone)
  for side in [-1,1]:
   if (side<0 and j==0) or (side>0 and j==xs.size()-1):continue
   scroll(x,side,.24 if j%2 else .309,13.733)
  if shared_corner and j==xs.size()-1:
   pass # The northern run already owns the corner finial.
  elif j%2:
   mask(x,heads)
   heads+=1
  else:
   finial(x)
  if j==0:continue
  var left=xs[j-1]+.265
  var right=x-.265
  var last=Vector2(left,13.69)
  for k in 13:
   var u=k/12.
   var top=13.764+.273*cos(PI*u)*(1. if j%2 else -1.)
   var v=Vector2(lerpf(left,right,u),top)
   if k>0:
    line(last,v,.14,.086,.396,h.brick)
    line(last+Vector2.DOWN*.067,v+Vector2.DOWN*.067,.14,.059,.479,copper)
    line(last+Vector2.DOWN*.037,v+Vector2.DOWN*.037,.377,.039,.037,copper)
    var low=minf(last.y,v.y)
    h.piece((last.x+v.x)*.5,(13.33+low)*.5,.047,(right-left)/12.+.01,low-13.33,.219,h.brick)
   last=v

func carve(x,y,z,rx,ry,rz,tone,tilt=0.):
 var rotation=h.frame*Basis(Vector3.BACK,tilt)
 carving.append(Transform3D(rotation.scaled_local(Vector3(rx,ry,rz)),h.base+h.frame*Vector3(x,y,z)))
 palette.append(tone)

func finish_carving():
 var stone=SphereMesh.new()
 stone.radius=1.
 stone.height=2.
 stone.radial_segments=12
 stone.rings=7
 stone.material=h.d.plaster
 var group=MultiMesh.new()
 group.transform_format=MultiMesh.TRANSFORM_3D
 group.use_colors=true
 group.mesh=stone
 group.instance_count=carving.size()
 for i in carving.size():
  group.set_instance_transform(i,carving[i])
  group.set_instance_color(i,palette[i])
 var batch=MultiMeshInstance3D.new()
 batch.name="CarvedAttic"
 batch.multimesh=group
 batch.visibility_range_end=156.
 batch.visibility_range_end_margin=15.
 h.d.add_child(batch)
 if "--tw-probe" in OS.get_cmdline_user_args() or "--inspect-city" in OS.get_cmdline_user_args():
  print("TW660 hall carvings ",JSON.stringify([heads,pinnacles,group.instance_count]))

func mask(x,j):
 var tilt=[-.138,.073,-.049,.108,-.113,.153][j]
 var pale=Color("eadbc0")
 var earth=Color("b6a58c")
 var crease=Color("645344")
 var width=[.322,.365,.303,.346,.324,.352][j]
 var brow=[.36,-.19,.25,.13,-.31,.29][j]
 var chin=[.186,.234,.153,.211,.179,.159][j]
 carve(x,14.623,.148,width,.459,.299,earth,tilt)
 carve(x,14.578,.291,width*.92,.368,.227,pale,tilt)
 carve(x,14.316,.371,chin,.139,.148,earth,tilt)
 carve(x,14.407,.505,.141,.054,.041,crease,tilt)
 carve(x,14.364,.504,.126,.033,.048,pale,tilt)
 for side in [-1,1]:
  var s=side*width*.406
  var eye=14.661+s*tilt
  carve(x+s,eye,.487,.117,.069,.051,crease,tilt-side*.16)
  carve(x+s,eye-.008,.536,.065,.044,.032,pale)
  carve(x+s+tilt*.088,eye-.008,.567,.019,.023,.013,crease)
  carve(x+s,eye+.084,.48,.166,.064,.086,earth,tilt+side*brow)
  carve(x+s*1.29,eye-.135,.437,.116,.099,.091,pale,side*.34)
  carve(x+side*width,14.603,.203,.093,.174,.103,earth,-side*.35)
  carve(x+side*.061,14.535,.56,.056,.046,.069,earth)
  if j%2==0:
   carve(x+side*.107,14.454,.537,.137,.049,.048,earth,-side*.324)
   carve(x+side*.211,14.421,.492,.055,.061,.077,earth)
  for k in 3:
   var angle=.36+k*.451+j*.074
   carve(x+side*width*sin(angle),14.638+.392*cos(angle),.219,.113,.14,.134,earth if k==1 else pale,-side*angle)
 carve(x,14.603,.544,.074,.149,.106,pale,tilt)
 carve(x,14.931,.307,.223,.126,.156,earth,tilt)

func build(host,rear,lime):
 h=host
 limestone=h.d.material("dfcda8",.86)
 shade=h.d.material("ac9270",.82)
 copper=h.d.material("62978a",.49,.33)
 dark=h.d.metal
 place(rear)
 # The tower breaks the long northern run into two separate stretches.
 crest([.12,3.54,6.98,10.43,13.9])
 crest([20.62,23.922,27.23])
 for x in [3.51,10.43,13.76,23.91]:
  h.hoop(x,10.899,.143,.208,.088,h.brick)
  h.piece(x,10.899,.091,.282,.282,.076,dark)
 for cw in [[.09,15.66],[20.41,27.39]]:
  var mid=(cw[0]+cw[1])*.5
  h.piece(mid,13.293,.165,cw[1]-cw[0],.105,.384,copper)
  h.piece(mid,13.154,.128,cw[1]-cw[0],.114,.309,h.brick)
 for x in [2.74,8.225,13.71]:
  h.piece(x,5.096,.154,1.959,.085,.425,limestone)
  h.piece(x,5.166,.239,1.847,.069,.339,shade)
  for s in [-1,1]:
   h.piece(x+s*.809,6.47,.229,.071,2.658,.132,limestone)
   h.piece(x+s*.704,6.471,.214,.057,2.453,.09,shade)
   h.piece(x+s*.735,6.471,.267,.047,2.466,.087,limestone)
   h.piece(x+s*.762,7.653,.232,.237,.139,.225,limestone)
   h.piece(x+s*.659,5.006,.113,.211,.152,.314,shade)
  h.piece(x,7.757,.217,1.731,.058,.164,limestone)
  h.piece(x,7.706,.253,1.492,.041,.093,shade)
 # End wall at the eastern corner. Seven uprights frame six niches above the door.
 var angle=atan2(14.86,-6.08)
 place(Transform3D(Basis(Vector3.UP,angle),Vector3(254.765,6.47157,-77.508)))
 crest([.116,3.075,5.595,8.115,10.635,13.155,15.942],true)
 finish_carving()
 east_face()
 preload("res://v660/hall_east.gd").new().build(h,lime)

# The southern projection and the hall share the 16.06 m end wall.
# https://commons.wikimedia.org/wiki/File:Ratusz_w_Tarnowie_-_3.jpg
const NICHE=[1.815,4.335,6.855,9.375,11.895,14.415]
const OCULUS=[3.075,8.115,13.155]
const PIER=[[.0,1.165],[2.465,3.685],[4.985,6.205],[7.505,8.725],[10.025,11.245],[12.545,13.765],[15.065,16.06]]

func east_face():
 var fired=h.d.material("8a4835",.87)
 var pale=h.d.material("a95c3f",.88)
 var shadow=h.d.material("583127",.92)
 var face=h.brick
 # Continuous back wall, then vertical piers and a recessed archivolt.
 h.piece(8.03,10.971,.139,16.063,4.704,.108,face)
 for span in PIER:
  var length=span[1]-span[0]
  var centre=(span[0]+span[1])*.5
  h.piece(centre,10.964,.274,length,4.671,.185,face)
  h.piece(centre,11.928,.391,length,.065,.09,fired)
 for x in NICHE:
  var r=.65
  for j in 36:
   var dx=r/18.
   var off=(j-17.5)*dx
   var y=11.928+sqrt(maxf(0.,r*r-off*off))
   h.piece(x+off,(13.306+y)*.5,.272,dx+.0006,13.306-y,.186,face)
  h.hoop(x,11.928,.268,.64,.058,shadow,0.,PI)
  h.hoop(x,11.928,.337,.682,.084,face,0.,PI)
  for j in 31:
   var a=PI*(j+.5)/31.
   h.piece(x+.731*cos(a),11.928+.731*sin(a),.391,.119,.092,.063,pale if j%5==1 else fired,a)
  for side in [-1,1]:
   h.piece(x+side*.616,10.253,.277,.068,3.321,.14,face)
   h.piece(x+side*.573,10.248,.221,.038,3.327,.053,shadow)
 # Round vents, deep inside rings of individually laid radial bricks.
 for x in OCULUS:
  for i in range(-10,11):
   var dy=i*.021
   h.piece(x,10.649+dy,.395,2.*sqrt(.222*.222-dy*dy),.022,.025,dark)
  for i in range(-2,3):
   var dx=i*.071
   h.piece(x+dx,10.649,.419,.015,2.*sqrt(.219*.219-dx*dx),.021,shadow)
  h.hoop(x,10.649,.411,.22,.038,shadow)
  for j in 22:
   var t=(j+.5)*TAU/22.
   h.piece(x+.294*cos(t),10.649+.294*sin(t),.447,.146,.078,.147,pale if j%3 else fired,t)
 for band in [[8.541,.103,.08],[8.614,.082,.135],[13.124,.061,.092],[13.216,.128,.113],[13.306,.068,.179]]:
  h.piece(8.03,band[0],.251,16.126,band[1],.272+band[2],fired)
 h.piece(8.028,13.369,.249,16.186,.071,.556,copper)
 h.piece(8.028,8.468,.182,16.184,.086,.532,shade)
 if "--historic" in OS.get_cmdline_user_args():print("TW_HALL_EAST ",JSON.stringify([NICHE,OCULUS,PIER,heads,pinnacles]))
