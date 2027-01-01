extends RefCounted

# Wekslarska 9. Distances from the joint with Zakątna 12 towards no. 7.
const EAST=Vector3(350.45,0.,-80.29)
const WEST=Vector3(339.03,0.,-76.91)
const LOWER=[3.107,6.016,8.615]
const UPPER=[1.66,4.11,6.76,9.21,11.02]
const ENTRY=6.016
const IRON=Color("302c2c")
var d
var origin=EAST
var axis=EAST.direction_to(WEST)
var normal=axis.cross(Vector3.UP)
var yaw=atan2(-axis.z,axis.x)
var span=EAST.distance_to(WEST)
var peach
var seam
var stone
var sand
var ivory
var wine
var black
var brass
var zinc
var wood
var mesh=preload("res://v660/models.gd").new()
var apertures=[]
var signs=[]

func at(x,y,z):
 return origin+axis*x+Vector3.UP*y+normal*z

func box(x,y,z,w,h,t,mat,roll=0.):
 d.box(at(x,y,z),Vector3(w,h,t),mat,yaw,Color.WHITE,0.,roll)
 return AABB(Vector3(x-w*.5,y-h*.5,z-t*.5),Vector3(w,h,t))

func ground(x):
 return preload("res://v660/promenade.gd").floor_sample(d,at(x,0.,.326))

func letters(text,x,y,z,size,mat,depth=.027):
 var label=TextMesh.new()
 label.font=ThemeDB.fallback_font
 label.text=text
 label.font_size=96
 label.pixel_size=size/96.
 label.depth=depth
 var node=MeshInstance3D.new()
 node.mesh=label
 node.material_override=mat
 node.position=at(x,y,z)
 node.rotation.y=yaw
 node.visibility_range_end=53.
 d.add_child(node)
 if d.measuring:
  var bounds=label.get_aabb()
  signs.append([text,x,y,z,bounds.size.x,bounds.size.y])

func logo(x,y,z,r):
 # Small triangular enamel plate and the circular oven motif.
 var a=at(x-r,y-r*.73,z)
 var b=at(x+r,y-r*.73,z)
 var c=at(x,y+r*1.14,z)
 mesh.layer(1).quad(a,b,c,c,normal,Color("c5513a"))
 for edge in [[a,b],[b,c],[c,a]]:mesh.tube(edge[0],edge[1],r*.067,IRON,1,7)
 mesh.tube(at(x,y,z+.004),at(x,y,z+.019),r*.495,Color("e9be64"),1,18)
 mesh.ring(at(x,y,z+.022),normal,r*.511,.019*r,IRON,1,20)
 for j in 3:
  var p=at(x+cos(j*TAU/3.)*r*.267,y+sin(j*TAU/3.)*r*.267,z+.022)
  mesh.tube(p,p+normal*.009,r*.083,Color("a43c31"),1,6)

func signboard():
 var green=d.material("378a50",.637)
 var red=d.material("b03836",.651)
 for item in [["FORNAX",5.038,green],["PIZZA",6.976,red]]:
  letters(item[0],item[1],8.862,.291,.357,black,.081)
  letters(item[0],item[1],8.862,.346,.357,ivory)
  letters(item[0],item[1],8.862,.367,.357,item[2])
 letters("ITALIAN",4.736,8.619,.274,.087,black)
 letters("CUISINE",5.412,8.619,.274,.087,black)
 for j in 3:box(5.078+.048*(j-1),8.626,.281,.048,.077,.049,[green,ivory,red][j])
 box(6.036,8.748,.292,.239,.226,.103,black)
 logo(6.036,8.748,.352,.287)
 box(4.197,8.834,.326,.191,.297,.153,ivory)
 box(4.197,8.673,.362,.112,.063,.116,black)
 for slot in [[3.977,8.343,.222],[4.575,7.636,.164],[7.831,8.619,.324]]:
  var x=slot[0]
  var y=slot[1]
  var w=slot[2]
  box(x,y,.256,w,w,.026,wine if x<4. else seam)
  if x>7.:
   for j in 4:
    box(x+(j-1.5)*.069,y,.287,.021,w,.048,stone)
    box(x,y+(j-1.5)*.069,.287,w,.021,.048,stone)

func basket(x,y,w):
 for side in [-1,1]:
  box(x+side*(w*.5+.039),y,.366,.029,.251,.416,black)
  box(x+side*(w*.5+.039),y,.261,.057,.342,.075,black)
 for j in 2:box(x,y-.092+j*.177,.566,w+.148,.021,.025,black)
 box(x,y-.136,.379,w+.128,.025,.397,black)
 for j in 9:box(x+(j-4)*w*.121,y,.565,.016,.196,.016,black)
 for j in 2:
  var u=x+(j-.5)*w*.461
  box(u,y-.016,.382,w*.438,.211,.242,wood)
  box(u,y+.08,.382,w*.456,.036,.261,wine)
  # Dormant planting and snow on the rail in the winter edition.
  for k in 6:
   var p=at(u+.086*(k-2.5),y+.116,.386+.048*cos(k*8.))
   for q in [-1,1]:
    mesh.tube(p,p+axis*q*.089+Vector3.UP*(.085+.059*sin(k*2.+q))+normal*.035,.026,Color("405439"),1,5)
  box(u,y+.116,.391,w*.425,.039,.209,ivory)
 box(x,y+.109,.565,w+.131,.023,.039,ivory)

func bay(k,i,x,y,w,h,door=false):
 var p=at(x,y,0.)
 apertures.append([k,i,x,y,w,h,door])
 if d.measuring:d.survey_bays.append(["D9A4",2,k,i,door,p.x,p.z,y,w,h])
 if door:
  if not d.entrance_points.has("D9A4"):d.entrance_points["D9A4"]=[]
  d.entrance_points["D9A4"].append([p,normal,axis,h])
  if d.measuring:d.survey_doors.append(["D9A4",p,normal,axis,h,w,2,i])

func panel(a,b,low,top):
 if b<=a or top<=low:return
 var u=(a+b)*.5
 var w=b-a
 for stripe in [[4.43,6.049],[6.049,6.414],[6.414,6.809],[6.809,7.331],[7.331,7.914],[7.914,8.527],[8.527,9.386]]:
  var l=maxf(low,stripe[0])
  var h=minf(top,stripe[1])
  if h-l<.014:continue
  var plinth=l<6.809
  var gap=.004 if plinth else .008
  var n=ceili(w/.746) if plinth else 1
  for j in n:
   var mat=peach
   if plinth:mat=sand if (j+int(l*10))%4 else stone
   box(a+(j+.5)*w/n,(h+l)*.5,.165,w/n-.003 if plinth else w,h-l-gap*2,.17,mat)
  if l==6.049:box(u,l,.258,w,.038,.057,stone)

func flat_entry(x,i):
 var low=ground(x)
 var top=8.163
 var w=1.177
 var left=x-w*.5
 var h=top-low
 var dark_oak=d.material("582c29",.788)
 var edge=d.material("74433a",.761)
 bay(0,i,x,(low+top)*.5,w,h,true)
 panel(left,x+w*.5,4.43,low)
 panel(left,x+w*.5,top+.080,9.386)
 box(x,(top+low)*.5,.105,w,h,.066,black)
 box(x,low+.014,.163,w,.057,.237,stone)
 for q in [-1,1]:
  var u=x+q*.272
  box(u,(low+7.82)*.5,.151,.539,7.82-low,.057,dark_oak)
  box(x+q*.561,(low+top)*.5,.172,.051,h,.121,wine)
  for j in 4:
   var y=low+.322+j*.487
   box(u,y,.183,.466,.391,.034,edge)
   box(u,y,.201,.418,.332,.031,dark_oak)
 box(x,7.831,.166,w,.081,.099,wine)
 box(x,8.014,.146,1.078,.284,.037,d.glass)
 if i==4:
  for j in 8:box(x,7.891+j*.034,.179,1.076,.016,.034,black)
 for j in 40:
  var s=(j+.5)/20.-1.
  var rise=.082*(1.-s*s)
  box(x+s*w*.5,top+.0185+rise*.5,.165,w/40.,.139-rise,.17,peach)
  box(x+s*w*.5,top-.041+rise,.168,w/40.+.004,.065,.063,wine,-s*.268)
 box(x-.381,low+1.062,.236,.062,.293,.051,brass)
 box(x-.337,low+1.108,.272,.135,.034,.064,brass)
 if i==3:
  for j in 2:
   var u=x-.302+j*.323
   box(u,8.693,.277,.243,.253,.061,black)
   box(u,8.693,.316,.213,.223,.029,ivory)
   letters(["11","9"][j],u,8.681,.346,.151,black)
 else:
  box(x,8.729,.319,.164,.219,.147,ivory)
  box(x,8.614,.311,.122,.037,.113,black)
 box(x+(.918 if i==3 else -.898),5.849,.256,.227,.287,.042,black)

func shop():
 for spec in [[.934,3],[10.969,4]]:flat_entry(spec[0],spec[1])
 panel(0.,.3455,4.43,9.386)
 var prev=1.5225
 for i in 3:
  var x=LOWER[i]
  var entry=i==1
  var floor_=ground(x)
  var low=floor_ if entry else 6.449
  var high=8.374
  var y=(high+low)*.5
  var h=high-low
  var w=1.168 if entry else 1.415
  bay(0,i,x,y,w,h,entry)
  panel(prev,x-w*.5,4.43,9.386)
  panel(x-w*.5,x+w*.5,high,9.386)
  panel(x-w*.5,x+w*.5,4.43,low)
  prev=x+w*.5
  box(x,y,.085,w,h,.029,black)
  box(x,y,.113,w-.086,h-.091,.024,d.panes[0] if not entry else d.glass)
  for q in [-1,1]:
   box(x+q*(w*.5-.041),y,.141,.078,h,.068,wine)
   box(x,y+q*(h*.5-.043),.141,w,.078,.068,wine)
  box(x,7.991,.139,w,.095,.075,wine)
  if entry:
   box(x,low+.137,.142,w-.092,.205,.048,wine)
   box(x,y-.182,.129,w-.218,h-.599,.021,d.panes[0])
   for q in [-1,1]:box(x+.508*q,y,.176,.041,h-.092,.126,ivory)
   for q in [-1,1]:box(x+.427,low+1.079+q*.196,.159,.039,.037,.126,brass)
   box(x+.427,low+1.079,.209,.029,.443,.071,brass)
   box(x,low-.012,.166,w,.048,.204,stone)
   box(x+.978,low+1.411,.269,.079,.123,.051,ivory)
   box(x+.978,low+1.411,.304,.039,.041,.023,black)
  else:
   box(x,6.873,.14,w,.083,.061,wine)
   box(x,low-.021,.233,w+.073,.055,.324,sand)
   logo(x,7.46,.163,.111)
   basket(x,low+.166,w)
   box(x,5.824,.26,.663,.346,.036,black)
   for j in 6:box(x,5.695+j*.052,.292,.627,.027,.059,ivory)
 panel(prev,10.3805,4.43,9.386)
 panel(11.5575,span,4.43,9.386)
 signboard()

func upper():
 var lilac=d.material("d6c9d0",.952)
 box(span*.5,11.096,.089,span,3.519,.067,lilac)
 for i in UPPER.size():
  var x=UPPER[i]
  var w=1.069
  var y=11.102
  var h=1.951
  bay(1,i,x,y,w,h)
  box(x,y,.133,w+.138,h+.116,.045,zinc)
  box(x,y+1.055,.186,.166,.183,.093,zinc)
  for j in 6:
   mesh.ring(at(x+(j-2.5)*.177,y-.863,.344),normal,.069,.009,Color("9b8760"),1,9)
  for dy in [-.937,-.791]:box(x,y+dy,.342,1.136,.019,.02,brass)
  for q in [-1,1]:box(x+q*.551,y-.865,.254,.023,.172,.207,brass)
  box(x,y,.167,w,h,.051,d.panes[(i+2)%d.panes.size()])
  for q in [-1,1]:
   box(x+q*(w*.5-.036),y,.212,.075,h,.067,ivory)
   box(x,y+q*(h*.5-.033),.209,w,.074,.061,ivory)
  box(x,y+.496,.211,w,.082,.062,ivory)
  box(x,y-.228,.211,.073,h-.455,.067,ivory)
  box(x,y-h*.5-.044,.234,w+.163,.071,.302,zinc)
 for band in [[9.317,.076,.336],[9.387,.081,.423],[12.656,.161,.386],[12.776,.073,.526]]:
  box(span*.5,band[0],band[2]*.5,span+.089,band[1],band[2],stone)
 var u=7.864
 for q in [-1,1]:
  box(u+q*.312,9.657,.347,.053,.048,.486,zinc)
  box(u+q*.312,9.789,.151,.053,.318,.104,zinc)
 box(u,9.961,.39,.877,.569,.357,ivory)
 for j in 11:box(u,9.736+.046*j,.575,.78,.021,.027,zinc)
 mesh.ring(at(u-.092,9.963,.602),normal,.228,.017,IRON,1,26)

func tiled_pitch():
 # Follow the three original front triangles above the eaves. Do not
 # extend the tiles onto the courtyard pitch or adjacent parcels.
 var skin=mesh.layer(1)
 var top=Vector3.UP*.063
 var p=[Vector3(352.69,17.734,-72.6206),Vector3(339.0296,12.8741,-76.91),
        Vector3(350.45,12.864,-80.29),Vector3(340.7898,17.1841,-70.0405),
        Vector3(340.9995,17.7141,-69.21)]
 var tile=Color("894735")
 for tri in [[0,1,2],[0,3,1],[0,4,3]]:
  var v=[p[tri[0]]+top,p[tri[1]]+top,p[tri[2]]+top]
  skin.quad(v[0],v[1],v[2],v[2],Vector3.UP,tile)
  for j in 28:
   var y=13.008+j*.173
   var cuts=[]
   for k in 3:
    var a=v[k-1]
    var b=v[k]
    if (a.y<y)!=(b.y<y):cuts.append(a.lerp(b,(y-a.y)/(b.y-a.y)))
   if cuts.size()==2 and cuts[0].distance_to(cuts[1])>.024:
    mesh.tube(cuts[0],cuts[1],.031,Color("9d5940"),1,6,false)
 mesh.tube(p[0]+top,p[4]+top,.104,tile,1,10)
 for x in [1.862,5.932,9.96]:
  # The photo from the west shows the raised roofs above the gutter.
  box(x,14.028,-2.331,1.379,1.615,2.445,wood)
  box(x,14.178,-1.103,.958,1.071,.133,ivory)
  box(x,14.178,-1.028,.813,.892,.053,d.glass)
  box(x,14.178,-.988,.048,.901,.046,ivory)
  for j in 12:
   var dx=(j-5.5)*.068
   var y=14.487+.139*sqrt(maxf(0.,1.-pow(dx/.409,2)))
   box(x+dx,(14.753+y)*.5,-.962,.069,14.753-y,.141,wood)
   box(x+dx,y,-.934,.072,.044,.036,ivory)
  box(x,14.304,-.988,.831,.051,.041,ivory)
  box(x,13.633,-1.018,1.117,.068,.297,zinc)
  var ridge=at(x,15.446,-1.112)
  var a=at(x-.686,14.825,-1.112)
  var b=at(x+.686,14.825,-1.112)
  skin.quad(a,b,ridge,ridge,normal,Color("6b4236"))
  for q in [-1,1]:
   var side=a if q<0 else b
   skin.quad(side,ridge,ridge-normal*3.337,side-normal*3.337,axis*q+Vector3.UP,Color("824338"))
   box(x+q*.409,15.104,-2.691,1.082,.112,3.713,wood,-q*.702)
   for j in 15:
    var z=-.882-j*.253
    mesh.tube(at(x,15.498,z),at(x+q*.836,14.797,z),.059,Color("9b5140"),1,7)
   mesh.tube(at(x+q*.835,14.751,-.849),at(x+q*.835,14.751,-4.513),.059,IRON)
  mesh.tube(at(x,15.522,-.857),at(x,15.522,-4.529),.074,tile,1,9)

const SW=Vector3(343.56,0.,-58.02)
const SE=Vector3(352.6,0.,-60.73)
const BACK=[1.863,5.619,7.931]
var rear_bays=[]
var leaves=[]

func shutters(x,i):
 var yellow=d.material("c39137",.924)
 var honey=d.material("ac7629",.894)
 var y=7.379
 var w=1.134
 var h=1.969
 box(x,y,.155,w+.151,h+.133,.096,stone)
 box(x,y,.206,w,h,.063,black)
 for q in [-1,1]:
  var u=x+q*(.287 if i==0 else .862)
  for j in 6:
   var plank=box(u+(j-2.5)*.095,y,.272,.093,h,.077,yellow if j!=4 else honey)
   if i>0 and (i==1 and q==1 and j==5 or i==2 and q==-1 and j==0):leaves.append(plank)
  for k in [-1,1]:
   box(u,y+k*.576,.33,.562,.129,.054,yellow)
   box(x+q*.572,y+k*.576,.242,.128,.045,.217,black)
 if i:
  box(x,y,.242,1.052,1.883,.032,d.glass)
  box(x,y,.271,.077,h,.039,ivory)
  for j in 8:box(x+(j-3.5)*.134,y,.322,.016,h,.026,black)
  for k in [-1,1]:box(x,y+k*.514,.331,w+.11,.026,.057,black)
 box(x,6.369,.223,1.228,.069,.327,zinc)

func gallery():
 var begin=1.01
 var end=8.665
 var width=end-begin
 var x=(begin+end)*.5
 var z=1.312
 box(x,8.981,.716,width,.183,1.329,black)
 var slab=box(x,9.079,.716,width+.047,.037,1.336,stone)
 var headroom=INF
 var planter_gap=0.
 for i in 6:
  var u=begin+.281+i*(width-.562)/5.
  var mount=box(u,8.693,.204,.061,.464,.135,black)
  headroom=minf(headroom,mount.position.y-leaves[0].end.y)
  mesh.tube(at(u,8.504,.227),at(u,8.909,1.212),.029,IRON,1,7)
  for j in 3:
   var r=.173-.043*j
   mesh.ring(at(u,8.878-r,.447+j*.284),axis,r,.018,IRON,1,19)
 for y in [9.141,9.382,9.865,10.104]:
  box(x,y,z,width,.045,.046,black)
  for u in [begin,end]:box(u,y,.732,.047,.045,1.209,black)
 for j in 41:
  var u=begin+j*width/40.
  box(u,9.58,z,.024,1.055,.026,black)
  if j%2==1:
   for q in [-1,1]:
    mesh.ring(at(u,9.626+q*.115,z),normal,.109,.012,IRON,1,14)
 for u in [begin,end]:
  for j in 6:box(u,9.597,.241+j*.187,.026,1.021,.026,black)
  # Crossed lattice above the balcony. The winter view has bare vines.
  for j in 4:
   var a=at(u,10.097+j*.296,.194)
   for k in 4:
    var p=a+normal*.279*k
    var e=Vector3.UP*.296
    var b=normal*.279
    mesh.tube(p,p+b+e,.014,IRON,1,5)
    mesh.tube(p+b,p+e,.014,IRON,1,5)
  for t in [.194,z]:box(u,10.693,t,.035,1.251,.036,black)
  box(u,11.296,.752,.041,.046,1.184,black)
 for i in 4:
  var u=begin+.703+i*1.939
  var planter=box(u,9.234,1.081,.72,.273,.286,wood)
  planter_gap=maxf(planter_gap,absf(planter.position.y-slab.end.y))
  for j in 7:
   var o=at(u+(j-3)*.094,9.336,1.096)
   mesh.tube(o,o+Vector3.UP*(.284+.117*cos(i+j))+axis*(.096*sin(j)),.025,Color("586041"),1,6)
  box(u,9.379,1.081,.708,.024,.263,ivory)
 box(x,10.137,z,width,.027,.059,ivory)
 # Keep the timber joints out of the shutter leaves and support the planters.
 if d.measuring:
  print("TW_W9_CLEAR ",JSON.stringify([headroom,leaves[1].position.x-leaves[0].end.x,planter_gap]))

func back_roof():
 # Close the cheeks under the recorded dormer planes. The local
 # sampler only retains triangles with a vertical normal component.
 var a=Vector3(347.6396,14.6041,-60.2607)
 var b=Vector3(349.8095,15.744,-60.8906)
 var c=Vector3(351.7999,14.754,-61.5004)
 var d1=Vector3(346.5798,14.6041,-63.8501)
 var e=Vector3(350.65,14.724,-65.2702)
 var faces=mesh.layer(1)
 for seg in [[a,b,normal],[b,c,normal],[d1,a,-axis],[c,e,axis]]:
  var delta=seg[2]*.039
  var l=seg[0]+delta
  var r=seg[1]+delta
  faces.quad(l,r,Vector3(r.x,12.814,r.z),Vector3(l.x,12.814,l.z),seg[2],Color("c7a69a"))
  mesh.tube(l,r,.081,Color("843e2f"),1,9)
 for row in [[a,b,d1],[d1,b,Vector3(348.0197,15.7039,-66.7306)],[b,c,e],[e,b,Vector3(348.0197,15.7039,-66.7306)]]:
  var up=Vector3.UP*.058
  faces.quad(row[0]+up,row[1]+up,row[2]+up,row[2]+up,Vector3.UP,Color("974a36"))
 var slopes=[
  [Vector3(341.2599,16.484,-66.53),Vector3(347.6396,12.8741,-60.2607),Vector3(343.5597,12.3939,-58.0205)],
  [Vector3(347.6396,12.8741,-60.2607),Vector3(352.5999,12.444,-60.7303),Vector3(343.5597,12.3939,-58.0205)],
  [Vector3(347.6396,12.8741,-60.2607),Vector3(349.8095,12.8841,-60.8906),Vector3(352.5999,12.444,-60.7303)],
  [Vector3(349.8095,12.8841,-60.8906),Vector3(351.7999,12.894,-61.5004),Vector3(352.5999,12.444,-60.7303)],
  [Vector3(351.7999,12.894,-61.5004),Vector3(350.23,16.2941,-68.6808),Vector3(352.5999,12.444,-60.7303)],
  [Vector3(341.2599,16.484,-66.53),Vector3(346.5798,14.6041,-63.8501),Vector3(347.6396,12.8741,-60.2607)],
  [Vector3(350.65,14.724,-65.2702),Vector3(350.23,16.2941,-68.6808),Vector3(351.7999,12.894,-61.5004)],
  [Vector3(341.2599,16.484,-66.53),Vector3(348.0197,15.7039,-66.7306),Vector3(346.5798,14.6041,-63.8501)],
  [Vector3(348.0197,15.7039,-66.7306),Vector3(350.23,16.2941,-68.6808),Vector3(350.65,14.724,-65.2702)],
  [Vector3(341.2599,16.484,-66.53),Vector3(350.23,16.2941,-68.6808),Vector3(348.0197,15.7039,-66.7306)]]
 for tri in slopes:
  var corners=[]
  for p in tri:corners.append(p+Vector3.UP*.054)
  faces.quad(corners[0],corners[1],corners[2],corners[2],Vector3.UP,Color("914231"))
  for j in 23:
   var y=12.578+j*.179
   var cuts=[]
   for k in 3:
    var p=corners[k-1]
    var q=corners[k]
    if (p.y<=y)!=(q.y<=y):cuts.append(p.lerp(q,(y-p.y)/(q.y-p.y)))
   if cuts.size()==2 and cuts[0].distance_to(cuts[1])>.023:
    mesh.tube(cuts[0],cuts[1],.026,Color("a7563b"),1,6,false)
 for x in [5.268,7.394]:
  box(x,13.874,-.911,1.088,1.446,.151,wine)
  box(x,13.874,-.814,.951,1.307,.057,d.glass)
  box(x,13.874,-.774,.059,1.322,.046,ivory)
  box(x,14.19,-.774,.992,.061,.046,ivory)

func return_wall():
 axis=SW.direction_to(SE)
 normal=axis.cross(Vector3.UP)
 yaw=atan2(-axis.z,axis.x)
 span=SW.distance_to(SE)
 origin=SW
 var lime=d.material("eedfe2",.926)
 var grey=d.material("918b8a",.955)
 box(span*.5,8.573,.092,span,7.653,.093,lime)
 box(span*.5,5.523,.122,span,1.184,.114,grey)
 box(span*.5,6.111,.182,span,.058,.081,ivory)
 for x in [5.519,7.346]:
  box(x,5.888,.184,.324,.362,.039,black)
  for j in 5:box(x-.117+j*.058,5.888,.217,.024,.361,.035,zinc)
 for i in BACK.size():
  var x=BACK[i]
  shutters(x,i)
  var y=10.351
  for k in 2:
   var h=2.495 if k else 1.969
   var w=1.112 if k else 1.134
   var p=at(x,y if k else 7.379,0.)
   rear_bays.append([k,i,x,p.y,w,h])
   if d.measuring:d.survey_bays.append(["D9A4",7,k,i,false,p.x,p.z,p.y,w,h])
  box(x,y,.152,1.214,2.573,.092,stone)
  box(x,y,.217,1.111,2.495,.069,d.panes[i%d.panes.size()])
  for q in [-1,1]:
   box(x+q*.524,y,.273,.074,2.489,.067,ivory)
   box(x,y+q*1.213,.273,1.126,.074,.067,ivory)
  box(x,y,.273,.061,2.473,.067,ivory)
  box(x,y+.701,.273,1.111,.068,.067,ivory)
 gallery()
 box(span*.5,12.284,.247,span+.089,.139,.448,wood)
 mesh.tube(at(0.,12.396,.438),at(span,12.396,.438),.093,Color("764038"),1,11)
 mesh.tube(at(.203,5.224,.261),at(.203,12.406,.261),.083,Color("83433a"),1,11)
 for j in 5:box(.203,6.083+j*1.446,.197,.193,.058,.298,black)
 back_roof()
 if d.measuring:print("TW_W9_REAR ",JSON.stringify(rear_bays))

func install(scene):
 d=scene
 peach=d.material("c87c68",.942)
 seam=d.material("854e43",.958)
 stone=d.material("b4a58c",.926)
 sand=d.material("c7baa4",.935)
 ivory=d.material("ede6de",.827)
 wine=d.material("452327",.763)
 black=d.material("2b2626",.674,.271)
 brass=d.material("ae8a56",.551,.334)
 zinc=d.material("827d79",.592,.322)
 wood=d.material("7e483a",.85)
 box(span*.5,6.86,.064,span,5.032,.04,seam)
 shop()
 upper()
 tiled_pitch()
 for x in [.158,span-.161]:
  mesh.tube(at(x,ground(x)-.187,.354),at(x,12.794,.354),.082,IRON,1,12)
  for j in 5:box(x,6.012+j*1.574,.298,.188,.041,.296,black)
 mesh.tube(at(-.031,12.825,.488),at(span+.031,12.825,.488),.088,IRON,1,12)
 box(1.984,8.929,.248,.195,.621,.129,black)
 d.wall_lamp(at(1.984,8.929,.142),axis,normal,yaw)
 mesh.tube(at(1.984,8.706,.344),at(1.984,9.034,.857),.021,IRON,1,7)
 for j in 3:
  var r=.106-.025*j
  mesh.ring(at(1.984,9.035-r,.456+j*.135),axis,r,.013,IRON,1,19)
 mesh.tube(at(1.984,8.571,.865),at(1.984,8.484,.865),.033,IRON,1,7)
 return_wall()
 var node=MeshInstance3D.new()
 node.name="Wekslarska9"
 node.mesh=mesh.bake()["shell"]
 node.visibility_range_end=91.
 d.add_child(node)
 if d.measuring:print("TW_W9 ",JSON.stringify([apertures,signs]))

static func probes(space):
 var tracks=[]
 var capsule=CapsuleShape3D.new()
 capsule.radius=.348
 capsule.height=1.77
 var q=PhysicsShapeQueryParameters3D.new()
 q.shape=capsule
 q.collision_mask=1
 var along=EAST.direction_to(WEST)
 var street=along.cross(Vector3.UP)
 var routes=[]
 for offset in [1.029,1.417,1.826]:
  routes.append([EAST+street*offset,WEST+street*offset,123])
 for entry in [ENTRY,.934,10.969]:
  for offset in [-.282,0.,.282]:
   var p=EAST+along*(entry+offset)
   routes.append([p+street*.613,p+street*1.826,17])
 var rear=SW.direction_to(SE).cross(Vector3.UP)
 for x in [.998,1.386,1.813]:
  routes.append([SW+rear*x,SE+rear*x,97])
 for route in routes:
  var track=[]
  for j in route[2]:
   var pos=route[0].lerp(route[1],float(j)/(route[2]-1))
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(pos+Vector3.UP*7.451,pos+Vector3.UP*2.7,1))
   if not hit:return false
   q.transform=Transform3D(Basis.IDENTITY,hit.position+Vector3.UP*.931)
   if not space.intersect_shape(q,1).is_empty():
    print("W9 obstruction ",pos)
    return false
   track.append(hit.position.y)
  tracks.append(track)
 print("TW_W9_FOOT ",JSON.stringify(tracks))
 return true
