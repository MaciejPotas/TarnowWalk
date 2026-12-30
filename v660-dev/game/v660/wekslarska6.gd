extends RefCounted

# Wekslarska 6. The west end carries the documented restaurant and the no. 6 entrance.
const A=Vector3(348.4,0.,-88.96)
const B=Vector3(368.65,0.,-95.26)
const C=Vector3(368.84,0.,-95.78)
const D=Vector3(365.34,0.,-108.49)
const E=Vector3(357.88,0.,-106.13)
const L=Vector3(348.78,0.,-104.84)
const M=Vector3(345.28,0.,-116.77)
const AXES=[1.701,4.384,6.263,8.817,11.538,14.194,16.848,19.472]
const CREAM=Color("eae4cf")
const WOOD=Color("614134")
const BLACK=Color("3b3835")
var d
var base
var axis
var n
var yaw
var span
var side
var shell=preload("res://v660/models.gd").new()
var bays=[]
var doors=[]
var buff
var oak
var white
var metal
var dark
var zinc
var brown
var stone
var ivory
var almond
var recess
var gilt
var green
var pink
var treads=[]
func frame(edge,a,b):
 side=edge
 base=a
 axis=a.direction_to(b)
 n=axis.cross(Vector3.UP)
 yaw=atan2(-axis.z,axis.x)
 span=a.distance_to(b)

func at(x,y,z):
 return base+axis*x+Vector3.UP*y+n*z

func level(x,z):
 return preload("res://v660/promenade.gd").floor_sample(d,at(x,0.,z))

func box(x,y,z,w,h,t,mat,roll=0.):
 d.box(at(x,y,z),Vector3(w,h,t),mat,yaw,Color.WHITE,0.,roll)

func bay(k,i,x,y,w,h,entry=false):
 var p=at(x,y,0.)
 bays.append([side,k,i,x,y,w,h,entry])
 if d.measuring:d.survey_bays.append(["DCF4",side,k,i,entry,p.x,p.z,y,w,h])
 if entry:
  doors.append([side,i,p.x,p.z,y,h])
  d.entrance_points["DCF4"].append([p,n,axis,h])
  if d.measuring:d.survey_doors.append(["DCF4",p,n,axis,h,w,side,i])

func lettering(text,x,y,z,size,mat,depth=.038):
 var letters=TextMesh.new()
 letters.font=ThemeDB.fallback_font
 letters.text=text
 letters.depth=depth
 letters.font_size=96
 letters.pixel_size=size/96.
 var node=MeshInstance3D.new()
 node.mesh=letters
 node.material_override=mat
 node.position=at(x,y,z)
 node.rotation.y=yaw
 node.visibility_range_end=56.
 d.add_child(node)

func window(k,i,x,y,w,h,rear=false):
 bay(k,i,x,y,w,h)
 var frame_mat=oak if i%3==0 and side!=1 else white
 var z=.147
 box(x,y,z,w+.138,h+.114,.088,recess)
 box(x,y,z+.055,w-.039,h-.061,.036,d.panes[(k+i)%3])
 for dir in [-1,1]:
  box(x+dir*(w*.5-.043),y,z+.111,.084,h,.093,frame_mat)
  box(x,y+dir*(h*.5-.047),z+.11,w,.093,.092,frame_mat)
  box(x+dir*(w*.5+.039),y,z+.104,.078,h+.075,.211,stone)
  if not rear:
   for j in 3:
    box(x+dir*(w*.5+.093+j*.032),y,z+.168-j*.026,.035,h+.315,.132,ivory if j==1 else stone)
 box(x,y-.15*h,z+.113,.067,h*.684,.086,frame_mat)
 box(x,y+h*.196,z+.112,w,.116,.085,frame_mat)
 box(x,y+h*.5+.058,z+.102,w+.243,.131,.253,stone)
 box(x,y-h*.5-.073,z+.131,w+.399,.158,.281,stone)
 box(x,y-h*.5-.016,z+.213,w+.412,.041,.199,metal)
 if not rear and k==1:
  box(x,y+h*.5+.146,z+.148,w+.379,.046,.169,ivory)
  box(x,y+h*.5+.196,z+.128,w+.357,.044,.182,stone)



func band(y,z,h,t,mat):
 box(span*.5,y,z,span+.043,h,t,mat)

func plaster(high):
 band((high+3.01)*.5,.102,high-3.01,.058,ivory)
 band(9.255,.151,.115,.214,stone)
 band(9.342,.201,.068,.297,buff)
 band(high-.21,.194,.206,.246,stone)
 band(high-.093,.237,.081,.367,buff)
 shell.tube(at(.016,high-.017,.337),at(span-.016,high-.017,.337),.083,BLACK,1,8)
 if side==3 or side==5:
  var count=ceili(span/.286)
  for j in count:
   var x=(j+.5)*span/count
   var y=level(x,.277)+.331
   box(x,y-.483,.149,span/count+.001,.966,.051,pink)

func spout(x,high):
 var low=level(x,.25)
 shell.tube(at(x,high,.324),at(x,low+.227,.251),.076,BLACK,1,8)
 shell.tube(at(x,low+.227,.251),at(x,low+.132,.426),.078,BLACK,1,8)
 for k in 4:box(x,low+.756+1.733*k,.226+k*.012,.182,.056,.283,metal)

func shutter(x,y,sign_x,w,h):
 box(x,y,.194,w,h,.188,oak)
 for j in 6:
  box(x-w*.5+w*(j+.5)/6.,y,.297,w/6.-.011,h-.021,.042,brown if j%2 else oak)
 for dy in [-1,1]:
  box(x,y+dy*(h*.5-.087),.337,w+.024,.133,.066,brown)
  box(x-sign_x*(w*.5-.079),y+dy*(h*.5-.091),.376,.134,.072,.037,metal)
 var height=h-.216
 box(x,y,.33,sqrt(height*height+w*w),.085,.054,brown,sign_x*atan2(height,w))

func display(i):
 var x=AXES[i]
 var low=level(x,.341)+.583
 var top=8.047
 var y=(low+top)*.5
 var h=top-low
 var w=1.214
 bay(0,i,x,y,w,h)
 box(x,y,.162,w+.171,h+.146,.128,recess)
 box(x,y,.247,w+.09,h+.077,.156,oak)
 box(x,y,.313,w-.107,h-.085,.076,d.panes[0 if i==0 else 2])
 for dir in [-1,1]:
  box(x+dir*(w*.5-.033),y,.367,.077,h+.029,.076,brown)
  box(x,y+dir*h*.5,.373,w+.021,.091,.088,brown)
  var narrow=i==1 and dir==1
  if narrow:shutter(x+.86,y,dir,.35,h-.063)
  else:shutter(x+dir*.967,y,dir,.549,h-.063)
  for dy in [-1,1]:
   box(x+dir*.686,y+dy*(h*.5-.124),.291,.195,.068,.144,metal)
 box(x,low-.054,.307,w+.23,.088,.351,oak)
 box(x,top+.094,.297,w+.183,.097,.238,oak)
 box(x,top+.146,.351,w+.256,.043,.341,brown)
 box(x,low-.319,.194,.212,.118,.123,zinc)
 for j in 3:
  var u=x-.323+.323*j
  var p=at(u,low+.084,.367)
  var stem=p+Vector3.UP*(.197+(i+j%2)*.049)
  for side_x in [-1,1]:
   var tip=stem+axis*.083*side_x+Vector3.UP*.044
   shell.tube(stem-Vector3.UP*.044,tip,.017,Color("3b623c"),1,6)
   shell.tube(tip,tip+Vector3.UP*.033,.044,Color("bd6b60"),1,6)
  shell.tube(p,stem,.014,Color("3b623c"),1,6)
  for v in [-1,1]:shell.tube(stem-Vector3.UP*.097,stem+axis*.096*v,.034,Color("526b40"),1,6)
  shell.tube(stem,stem+Vector3.UP*.063,.066,Color("c27766") if j%2 else CREAM,1,7)
 box(x,low+.085,.377,.974,.125,.116,oak)
 for j in 7:box(x-.42+.14*j,low+.085,.441,.049,.107,.026,brown)
 box(x,top-.271,.367,.989,.254,.046,buff)
 lettering("Kuchnia polska" if not i else "Domowe obiady",x,top-.261,.399,.114,brown,.018)
 for j in 3:
  var u=x-.323+.323*j
  var top_y=low+.24+.06*j
  shell.tube(at(u,low+.127,.407),at(u,top_y,.407),.046,Color("586943"),1,6)
  for k in 6:
   var a=k*TAU/6.
   var p=at(u+.068*cos(a),top_y+.054*sin(a),.426)
   shell.tube(p,p+n*.032,.038,Color("f0c4ae") if i else CREAM,1,7)
 # Pendant shade in the upper part of the window.
 shell.tube(at(x,top-.38,.378),at(x,y+.266,.378),.009,BLACK,1,5)
 for j in 6:
  shell.tube(at(x,y+.316-.038*j,.363),at(x,y+.283-.038*j,.363),.112+.015*j,Color("efd092"),1,12)

func entry(i,x,w,top,count):
 var low=level(x,.227+.364*count)+.139*count
 var h=top-low
 var y=low+h*.5
 bay(0,i,x,y,w,h,true)
 box(x,y,.166,w+.213,h+.152,.128,stone)
 box(x,y,.223,w+.039,h+.063,.116,oak)
 for sign_x in [-1,1]:
  box(x+sign_x*(w*.5-.047),y,.293,.096,h,.131,brown)
  box(x+sign_x*(w*.5+.116),y,.218,.153,h+.174,.291,ivory)
 if side==3 and i==3:
  for dir in [-1,1]:
   for k in 3:
    box(x+dir*w*.223,low+h*(k+.5)/3.,.29,w*.388,h/3.-.105,.084,brown)
    box(x+dir*w*.223,low+h*(k+.5)/3.,.337,w*.321,h/3.-.19,.039,oak)
  box(x,y,.346,.069,h,.051,brown)
 else:
  box(x,y+.178,.271,w-.152,h-.549,.067,d.panes[1])
  box(x,low+.84,.318,w-.128,.089,.073,oak)
  box(x,top-.169,.312,w-.145,.073,.064,brown)
  if side!=3 or i!=2:box(x,y+.177,.318,.074,h-.44,.071,brown)
 box(x+w*.328,low+1.089,.32,.077,.279,.144,metal)
 box(x+w*.254,low+1.151,.418,.191,.043,.074,gilt)
 if count:
  for j in count:
   var z=.369+.364*j
   var tread=low-.139*j
   box(x,tread-.148,z,w+.219,.296,.364,stone)
   box(x,tread-.023,z,w+.26,.046,.387,buff)
   treads.append([side,i,j,z,tread])
  var landing=d.barrier(at(x,low-.165,.213),Vector3(w+.221,.33,.426))
  landing.name="W6Landing"+str(side)
  landing.rotation.y=yaw
  var start=at(x,low,.425)
  var end=at(x,level(x,.425+.364*count)-.004,.425+.364*count)
  var direction=start.direction_to(end)
  var basis=Basis(axis,direction.cross(axis).normalized(),direction)
  var ramp=d.barrier((start+end)*.5-basis.y*.118,Vector3(w+.221,.236,start.distance_to(end)))
  ramp.name="W6Stairs"+str(side)
  ramp.basis=basis
 else:
  var top_edge=low
  for dx in [-w*.54,w*.54]:
   for dz in [.018,.455]:top_edge=maxf(top_edge,level(x+dx,dz))
  box(x,top_edge-.089,.231,w+.134,.212,.459,stone)

func restaurant():
 var x=AXES[2]
 box(x,8.684,.209,1.411,.591,.189,oak)
 for i in 12:
  box(x-.646+i*.117,8.684,.303,.107,.606+.013*(i%3),.038,brown)
 lettering("PYZA",x+.102,8.689,.347,.346,gilt,.044)
 lettering("Restauracja",x+.088,8.896,.341,.074,gilt,.014)
 lettering("Kuchnia polska",x+.089,8.48,.341,.079,gilt,.014)
 shell.tube(at(x-.506,8.688,.321),at(x-.506,8.688,.37),.091,Color("d4ae68"),1,12)
 for j in 23:
  var u=x-.817+.074*j
  d.box(at(u,8.122,.731),Vector3(.073,.086,1.157),brown if j%3 else oak,yaw,Color.WHITE,.288,0.)
 for dir in [-1,1]:
  var u=x+dir*.718
  box(u,7.866,.236,.11,.953,.241,oak)
  shell.tube(at(u,7.563,.283),at(u,8.018,1.047),.063,WOOD,1,6)
 box(x+1.081,6.993,.229,.546,.962,.214,oak)
 box(x+1.081,6.993,.355,.462,.893,.047,dark)
 lettering("MENU",x+1.081,7.254,.39,.11,ivory,.015)
 for j in 5:box(x+1.081,7.094-.083*j,.393,.323-.043*(j%3),.018,.025,stone)

func street():
 frame(3,A,B)
 plaster(13.661)
 for i in 8:
  var x=AXES[i]
  window(1,i,x,11.169,1.151,2.079)
  if i<2:display(i)
  elif i==2:entry(i,x,1.034,7.886,1)
  elif i==3:entry(i,x,1.473,8.314,0)
  elif i==4:entry(i,x,1.183,7.907,0)
  else:window(0,i,x,6.943,1.408,2.187)
 restaurant()
 spout(.137,13.661)
 spout(span-.141,13.661)
 box(9.989,7.793,.168,.441,.438,.116,metal)
 lettering("6",9.989,7.796,.259,.297,white)
 box(10.361,6.399,.224,.459,.711,.203,zinc)
 for j in 3:box(10.361,6.619-.239*j,.33,.287,.041,.046,metal)

func chamfer():
 frame(4,B,C)
 var front=A.direction_to(B).cross(Vector3.UP)
 var end=C.direction_to(D).cross(Vector3.UP)
 var start=B+front*.337+Vector3.UP*13.644
 var finish=C+end*.337+Vector3.UP*13.593
 shell.tube(start,finish,.089,BLACK,1,8)
 band(8.367,.077,10.614,.108,ivory)
 box(span*.5,4.321,.152,span+.247,1.276,.057,pink)
 band(9.255,.151,.115,.214,stone)
 band(9.342,.201,.068,.297,buff)
 band(13.414,.194,.206,.246,stone)
 band(13.554,.227,.098,.367,buff)
 for v in [[9.255,.151,.115,.214],[9.342,.201,.068,.297],[13.446,.194,.206,.246],[13.557,.227,.098,.367]]:
  box(span*.5,v[0],v[1],span+.364,v[2]-.004,v[3]-.006,buff)
 var layer=shell.layer(1)
 layer.quad(B+n*.097+Vector3.UP*13.37,C+n*.097+Vector3.UP*13.37,P[19]+n*.097,P[20]+n*.097,n,CREAM)

func gable():
 frame(5,C,D)
 plaster(13.61)
 entry(0,2.431,1.32,7.655,3)
 window(1,1,7.691,11.119,1.107,1.915,true)
 window(0,1,7.691,6.92,1.113,1.751,true)
 for j in 8:box(7.172+.148*j,6.92,.449,.037,1.871,.043,metal)
 for y in [6.369,7.432]:
  box(7.691,y,.452,1.324,.038,.049,metal)
  for dir in [-1,1]:box(7.691+dir*.648,y,.293,.051,.056,.354,metal)
 box(10.698,7.097,.188,2.297,.837,.138,green)
 lettering("LOMBARD",10.698,7.277,.279,.307,white,.032)
 lettering("KANTOR",10.936,6.913,.279,.281,white,.032)
 box(9.971,6.933,.276,.482,.065,.037,white)
 for dir in [-1,1]:box(9.831,6.933+dir*.069,.276,.233,.057,.037,white,dir*.681)
 for edge in [[19,22],[22,2],[2,1],[1,32],[32,24],[24,25]]:
  var p=P[edge[0]]+n*.12
  var q=P[edge[1]]+n*.12
  shell.layer(1).quad(p,q,Vector3(q.x,13.48,q.z),Vector3(p.x,13.48,p.z),n,CREAM)
  shell.tube(p,q,.064,BLACK,1,7)
  shell.layer(1).quad(p,q,P[edge[1]]+Vector3.UP*.068,P[edge[0]]+Vector3.UP*.068,Vector3.UP,BLACK)
 spout(span-.183,13.63)

# Northern courtyard from the Kreta bend. The stairwell projects in front
# of the gallery. The upper door opens onto the balcony, not onto the street.
const NORTH_E=Vector3(356.97,0.,-108.55)
const NORTH_W=Vector3(352.09,0.,-107.06)
const COURT_E=Vector3(352.93,0.,-104.21)
const COURT_W=Vector3(348.88,0.,-103.02)
const COURT_END=Vector3(348.38,0.,-104.73)
const DECK=8.834
var vault_points=[]
var yard_bins=[]

func small_opening(k,i,x,y,w,h,toplight=false):
 bay(k,i,x,y,w,h)
 var timber=oak if k and side==9 else white
 box(x,y,.155,w+.151,h+.155,.129,stone)
 box(x,y,.197,w+.072,h+.068,.118,recess)
 box(x,y,.252,w-.068,h-.074,.073,d.panes[(k+i)%3])
 for dir in [-1,1]:
  box(x+dir*(w*.5-.036),y,.292,.068,h,.086,timber)
  box(x,y+dir*(h*.5-.039),.293,w,.076,.087,timber)
 if toplight:
  box(x,y,.296,.057,h,.091,timber)
  box(x,y+h*.161,.298,w,.088,.097,timber)
 box(x,y-h*.5-.052,.23,w+.17,.112,.227,stone)
 box(x,y-h*.5-.012,.321,w+.18,.042,.171,metal)

func grille(x,y):
 for i in 8:box(x-.517+.148*i,y,.369,.031,1.864,.047,metal)
 for dy in [-.577,.557]:
  box(x,y+dy,.371,1.275,.034,.054,metal)
  for dir in [-1,1]:box(x+dir*.61,y+dy,.248,.043,.05,.277,metal)

func yard_door(k,i,x,b,h):
 var y=b+h*.5
 var w=1.024
 bay(k,i,x,y,w,h,k==0)
 box(x,y,.167,w+.164,h+.114,.142,recess)
 box(x,y,.238,w,h,.128,oak)
 for dir in [-1,1]:
  box(x+dir*(w*.5-.033),y,.295,.088,h,.097,brown)
  box(x,b+h*(.5+.214*dir),.303,w-.226,h*.351,.047,brown)
  box(x,b+h*(.5+.214*dir),.339,w-.314,h*.293,.041,oak)
 box(x+.347,b+1.068,.377,.079,.263,.093,metal)
 box(x+.291,b+1.108,.43,.166,.032,.066,gilt)
 if k==0:
  var high=b
  for dx in [-.563,.563]:
   for dz in [.018,.455]:high=maxf(high,level(x+dx,dz))
  box(x,high-.087,.237,w+.148,.212,.451,stone)

func vault():
 var mesh=shell.layer(1)
 for j in 33:
  var x=span*j/32.
  var h=7.682+.763*(1.-pow(2.*x/span-1.,2.))
  if j>0:
   var last=vault_points[-1]
   var a=at(last[0],last[1],1.137)
   var b=at(x,h,1.137)
   var ta=at(last[0],DECK-.074,1.137)
   var tb=at(x,DECK-.074,1.137)
   mesh.quad(a,b,tb,ta,n,CREAM)
   mesh.quad(a,b,b-n*1.057,a-n*1.057,Vector3.DOWN,Color("c5beaa"))
   shell.tube(a,b,.04,Color("bbb19e"),1,7)
  vault_points.append([x,h])
 box(span*.5,DECK-.079,.621,span+.039,.158,1.204,stone)
 box(span*.5,DECK-.062,1.2,span+.062,.096,.117,metal)
 for j in 28:
  var x=.061+(span-.122)*j/27.
  shell.tube(at(x,DECK-.012,1.112),at(x,DECK+1.091,1.112),.031 if j%9==0 else .015,BLACK,1,7)
 for h in [.111,.913,1.091]:
  shell.tube(at(-.011,DECK+h,1.112),at(span+.011,DECK+h,1.112),.039 if h>1. else .017,BLACK,1,7)
 for x in [.061,span-.061]:
  shell.tube(at(x,DECK+1.091,.082),at(x,DECK+1.091,1.112),.036,BLACK,1,7)

func bin_unit(i,x,z):
 var y=level(x,z)
 var tone=green if i==0 else dark
 var p=at(x,y+.517,z)
 box(x,y+.524,z,.549,.894,.611,tone)
 box(x,y+.975,z,.589,.079,.676,tone)
 box(x,y+.964,z+.354,.343,.066,.094,metal)
 box(x,y+.827,z+.31,.117,.053,.025,buff)
 for dir in [-1,1]:
  var ground=level(x+dir*.199,z+.227)-.019
  box(x+dir*.199,(ground+y+.127)*.5,z+.227,.079,y+.127-ground,.107,dark)
  var a=at(x+dir*.242,y+.094,z-.217)
  shell.tube(a-axis*.033,a+axis*.033,.096,BLACK,1,9)
 var body=d.barrier(p,Vector3(.584,1.034,.661))
 body.name="W6Bin"+str(i)
 body.rotation.y=yaw
 yard_bins.append([p.x,y,p.z])

func condenser():
 var x=1.727
 var y=7.771
 box(x,y,.398,.951,.604,.544,stone)
 for j in [-1,1]:
  box(x+j*.344,y-.329,.451,.069,.074,.643,metal)
  box(x+j*.344,y-.217,.161,.084,.331,.077,metal)
 var center=at(x-.139,y,.669)
 shell.tube(center,center+n*.058,.25,BLACK,1,22)
 shell.tube(center+n*.058,center+n*.103,.056,CREAM,1,9)
 for j in 8:
  var dir=axis*cos(PI*j/8.)+Vector3.UP*sin(PI*j/8.)
  shell.tube(center-dir*.24+n*.069,center+dir*.24+n*.069,.009,CREAM,1,5)
 for j in 6:box(x+.302,y+.188-.074*j,.68,.197,.028,.034,zinc)
 shell.tube(at(x-.411,y,.354),at(.391,y,.354),.038,CREAM,1,6)
 shell.tube(at(.391,y,.354),at(.391,7.143,.136),.038,CREAM,1,6)

func rear_court():
 frame(7,E,NORTH_E)
 box(span*.5,8.637,.081,span+.18,9.43,.134,ivory)
 frame(9,NORTH_E,NORTH_W)
 box(span*.5,8.519,.094,span+.141,9.248,.151,ivory)
 for i in 2:
  var x=1.145+i*2.634
  small_opening(0,i,x,6.807,.582,1.191)
  small_opening(1,i,x,10.643,.578,1.263)
 box(2.121,11.816,.209,.174,.167,.144,dark)
 # The small bay has an overhanging hipped roof, with no storey band.
 for v in [[16,10],[10,7],[7,9]]:
  var a=P[v[0]]+Vector3.UP*.064
  var b=P[v[1]]+Vector3.UP*.064
  var offset=n*.416
  var low=Vector3.DOWN*.241
  shell.layer(1).quad(a,b,b+offset+low,a+offset+low,Vector3.UP,Color("995040"))
  shell.layer(1).quad(a,b,b+offset+low,a+offset+low,Vector3.DOWN,WOOD)
  shell.tube(a+offset+low,b+offset+low,.079,BLACK,1,7)
  for j in 3:
   var edge=(offset+low)*(.13+.31*j)
   shell.tube(a+edge,b+edge,.031,Color("a95047"),1,7)
  var lower_a=Vector3(a.x,13.07,a.z)+n*.164
  var lower_b=Vector3(b.x,13.07,b.z)+n*.164
  shell.layer(1).quad(a+(offset+low)*.394,b+(offset+low)*.394,lower_b,lower_a,n,CREAM)
  if v[0]==16 or v[1]==9:
   var p=a if v[0]==16 else b
   var out=-axis if v[0]==16 else axis
   shell.layer(1).quad(p,p+offset+low,p+low,p,out,WOOD)
 box(2.227,7.549,.194,.118,.098,.14,metal)
 for i in 5:bin_unit(i,[1.016,1.798,3.271,3.959,4.619][i],.623)
 spout(span-.081,13.247)
 frame(10,NORTH_W,COURT_E)
 box(span*.5,8.591,.089,span+.181,9.666,.125,ivory)
 frame(11,COURT_E,COURT_W)
 box(span*.5,8.97,.087,span+.147,10.101,.124,buff)
 yard_door(0,0,3.074,level(3.074,.227),2.271)
 yard_door(1,0,.779,DECK,2.382)
 small_opening(1,1,2.651,10.389,1.155,1.873,true)
 vault()
 condenser()
 box(1.692,10.212,.219,.463,.512,.265,gilt)
 box(1.692,10.208,.351,.149,.112,.034,metal)
 for x in [1.507,1.874]:shell.tube(at(x,10.417,.181),at(x,11.739,.151),.021,BLACK,1,6)
 # Shallow red lean-to over the gallery.
 var skin=shell.layer(1)
 var top=at(-.079,14.124,-.031)
 var low=at(-.079,12.682,1.581)
 var reach=axis*(span+.225)
 skin.quad(top,top+reach,low+reach,low,Vector3.UP,Color("995040"))
 skin.quad(top,top+reach,low+reach,low,Vector3.DOWN,WOOD)
 for j in 11:
  var p=top.lerp(low,j/10.)
  shell.tube(p,p+reach,.037,Color("a95c4a"),1,7)
 shell.tube(low,low+reach,.092,BLACK,1,8)
 for x in [.158,span-.184]:
  shell.tube(at(x,12.053,.114),at(x,12.794,1.415),.079,WOOD,1,6)
  shell.tube(at(x,13.907,.126),at(x,12.716,1.481),.078,WOOD,1,7)
 frame(12,COURT_W,COURT_END)
 box(span*.5,8.977,.087,span+.177,10.24,.124,ivory)
 box(span*.5,14.034,.148,span+.215,.348,.41,stone)
 frame(13,COURT_END,L)
 box(span*.5,8.977,.087,span+.19,10.24,.146,ivory)

func back():
 frame(6,D,E)
 plaster(13.597)
 for i in 3:
  var x=1.267+2.55*i
  window(1,i,x,10.971,1.163,1.913,true)
  if not i:entry(0,x,1.281,7.389,0)
  else:
   window(0,i,x,6.918,1.126,1.796,true)
   grille(x,6.918)
 rear_court()
 preload("res://v660/kreta_edge.gd").build(d,shell)
 frame(0,L,M)
 plaster(13.859)
 for i in 4:
  for k in 2:
   window(k,i,1.636+3.011*i,7.006+3.985*k,1.163,1.879,true)
 frame(1,M,Vector3(340.5,0.,-115.55))
 band(8.617,.089,10.713,.123,ivory)
 band(13.783,.28,.138,.681,oak)
 for j in 9:box(.246+j*.551,13.677,.341,.126,.118,.584,brown)
 shell.tube(at(-.036,13.823,.62),at(span+.036,13.823,.62),.082,BLACK,1,8)
 for k in 2:window(k,0,2.447,7.134+3.943*k,1.158,1.832,true)

const P=[
 Vector3(363.8695,18.9541,-100.9308),
 Vector3(366.2594,16.8441,-105.15),
 Vector3(368.0494,16.784,-98.6608),
 Vector3(345.3394,14.034,-116.5808),
 Vector3(340.4994,14.014,-115.5507),
 Vector3(345.28,13.954,-116.7709),
 Vector3(341.9598,16.5741,-110.6402),
 Vector3(356.2994,13.664,-108.3306),
 Vector3(352.2696,14.034,-106.4605),
 Vector3(352.0895,13.474,-107.0606),
 Vector3(356.5097,13.664,-108.4003),
 Vector3(354.83,15.6141,-105.5206),
 Vector3(347.4898,16.6341,-92.0202),
 Vector3(368.1297,16.604,-98.3702),
 Vector3(346.4694,18.8741,-95.4407),
 Vector3(355.7198,15.6441,-103.0202),
 Vector3(356.9699,13.294,-108.5507),
 Vector3(357.72,13.2341,-106.5404),
 Vector3(348.3998,13.664,-88.96),
 Vector3(368.84,13.914,-95.7803),
 Vector3(368.6493,13.554,-95.2601),
 Vector3(347.4898,16.3041,-92.0202),
 Vector3(368.1297,16.134,-98.3702),
 Vector3(357.8799,13.6141,-106.1303),
 Vector3(366.14,16.214,-105.5705),
 Vector3(365.3396,13.564,-108.4905),
 Vector3(352.9296,13.934,-104.2102),
 Vector3(345.4295,16.444,-98.9402),
 Vector3(349.2896,13.884,-103.1406),
 Vector3(348.8796,14.1041,-103.0202),
 Vector3(348.3795,14.1141,-104.7304),
 Vector3(348.7797,13.894,-104.8405),
 Vector3(366.14,16.544,-105.5705)]
const PLAN=[[0,1,2],[3,4,5],[3,6,4],[7,8,9],[10,8,7],[11,8,10],[12,2,13],[14,2,12],[14,0,2],[15,16,17],[15,10,16],[15,11,10],[18,19,20],[21,19,18],[21,22,19],[23,15,17],[24,23,25],[24,15,23],[26,27,28],[15,27,26],[24,27,15],[8,15,26],[11,15,8],[27,29,28],[30,3,31],[30,6,3],[27,30,29],[27,6,30],[32,14,27],[1,14,32],[0,14,1]]

func roof():
 var skin=shell.layer(1)
 var up=Vector3.UP*.068
 var tile=Color("995848")
 for tri in PLAN:
  var corners=[P[tri[0]]+up,P[tri[1]]+up,P[tri[2]]+up]
  skin.quad(corners[0],corners[1],corners[2],corners[2],Vector3.UP,tile)
  for j in 28:
   var y=13.226+.211*j
   var cuts=[]
   for k in 3:
    var a=corners[k-1]
    var b=corners[k]
    if (a.y<=y)==(b.y<=y):continue
    cuts.append(a.lerp(b,(y-a.y)/(b.y-a.y)))
   if cuts.size()==2 and cuts[0].distance_to(cuts[1])>.014:
    shell.tube(cuts[0],cuts[1],.031,Color("ac674d"),1,6,false)
 # Close the two discontinuities between measured facets.
 for seam in [[12,13,22,21],[27,32,24,27]]:
  var face=(P[seam[1]]-P[seam[0]]).cross(Vector3.UP).normalized()
  for dir in [-1,1]:
   skin.quad(P[seam[0]]+up,P[seam[1]]+up,P[seam[2]]+up,P[seam[3]]+up,face*dir,tile)
 for pair in [[0,14],[14,27],[27,6],[12,13],[1,32],[0,2],[0,1]]:
  shell.tube(P[pair[0]]+up,P[pair[1]]+up,.084,tile,1,7)
 for pair in [[18,20],[20,19],[19,22],[22,2],[2,1],[1,32],[32,24],[24,25],
              [25,23],[23,17],[17,16],[16,10],[10,7],[7,9],[9,8],[8,26],[26,28],[28,29],
              [29,30],[30,31],[31,3],[3,5],[5,4],[4,6],[6,27],[27,14],[14,12],[12,21],[21,18]]:
  var a=P[pair[0]]+up
  var b=P[pair[1]]+up
  if pair[0] in [19,22,2,1,32,24]:continue
  skin.quad(a,b,Vector3(b.x,13.185,b.z),Vector3(a.x,13.185,a.z),(b-a).cross(Vector3.UP),CREAM)
  if pair[0] not in [16,10,7]:shell.tube(a,b,.055,BLACK,1,7)
 for v in [[350.47,19.624,-96.33],[360.165,19.883,-99.165],[344.446,17.356,-104.832]]:
  var pt=Vector3(v[0],v[1],v[2])
  d.box(pt-Vector3.UP*.976,Vector3(.992,1.952,.693),pink,.301)
  d.box(pt,Vector3(1.102,.141,.796),dark,.301)
  for j in [-1,1]:
   var p=pt+Vector3(.231*j,.065,-.073*j)
   shell.tube(p,p+Vector3.UP*.308,.093,BLACK,1,8)

func install(scene):
 d=scene
 d.entrance_points["DCF4"]=[]
 buff=d.material("e3dac6",.941)
 oak=d.material("664132",.867)
 white=d.material("f8f6e9",.968)
 metal=d.material("413d3b",.664,.286)
 dark=d.material("343638",.882)
 zinc=d.material("9f9792",.659,.222)
 brown=d.material("744a3d",.897)
 stone=d.material("c2baaa",.95)
 ivory=d.material("eae8db",.944)
 almond=d.material("cec1a8",.944)
 recess=d.material("292724",.955)
 gilt=d.material("deb974",.56,.228)
 green=d.material("34704b",.874)
 pink=d.material("b7877b",.938)
 street()
 chamfer()
 gable()
 back()
 roof()
 var model=MeshInstance3D.new()
 model.mesh=shell.bake()["shell"]
 model.name="Wekslarska6"
 model.visibility_range_end=146.
 d.add_child(model)
 if d.measuring:
  print("TW_W6 ",JSON.stringify([bays,doors,treads]))
  print("TW_W6_YARD ",JSON.stringify([vault_points,yard_bins]))

static func probes(space):
 var tracks=[]
 var capsule=CapsuleShape3D.new()
 capsule.radius=.348
 capsule.height=1.77
 var q=PhysicsShapeQueryParameters3D.new()
 q.shape=capsule
 q.collision_mask=1
 var street=A.direction_to(B).cross(Vector3.UP)
 var end=C.direction_to(D).cross(Vector3.UP)
 var routes=[[A+street*1.489,B+street*1.489,171],
             [B+street*1.489,C+end*1.899,27],
             [C+end*1.899,D+end*1.899,109]]
 for v in [[A,B,6.263],[A,B,8.817],[A,B,11.538],[C,D,2.431],[D,E,1.267],[COURT_E,COURT_W,3.074]]:
  var along=v[0].direction_to(v[1])
  var front=along.cross(Vector3.UP)
  for offset in [-.283,0.,.283]:
   var p=v[0]+along*(v[2]+offset)
   routes.append([p+front*.423,p+front*1.876,19])
 var front=NORTH_E.direction_to(NORTH_W).cross(Vector3.UP)
 var walk=COURT_E.direction_to(COURT_W).cross(Vector3.UP)
 routes.append([NORTH_E+front*1.651,NORTH_W+front*1.651,53])
 routes.append([COURT_E.lerp(COURT_W,.206)+walk*.726,COURT_E.lerp(COURT_W,.804)+walk*.726,37])
 var hits=[]
 for x in [1.016,1.798,3.271,3.959,4.619]:
  var pos=NORTH_E+NORTH_E.direction_to(NORTH_W)*x+front*.623
  var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(pos+Vector3.UP*7.452,pos+Vector3.UP*3.1,1))
  if not hit:return false
  hits.append(hit.collider.name)
 print("TW_W6_BIN ",JSON.stringify(hits))
 if not preload("res://v660/kreta_edge.gd").routes(space,routes):return false
 for route in routes:
  var track=[]
  for j in route[2]:
   var pos=route[0].lerp(route[1],float(j)/(route[2]-1))
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(pos+Vector3.UP*7.452,pos+Vector3.UP*2.7,1))
   if not hit:return false
   q.transform=Transform3D(Basis.IDENTITY,hit.position+Vector3.UP*.931)
   var blockers=space.intersect_shape(q,1)
   if not blockers.is_empty():
    print("W6 obstruction ",pos," ",blockers[0].collider.name)
    return false
   track.append(hit.position.y)
  tracks.append(track)
 print("TW_W6_FOOT ",JSON.stringify(tracks))
 return true
