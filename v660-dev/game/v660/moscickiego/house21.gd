extends "res://v660/moscickiego/fronts.gd"

# DF37 straddles the boundary in the LoD2 data. The end over the road
# is part of the grey roof, even though its triangles are filed under DA10.
const BASE=-13.046 # H201.8
const CEIL=3.727
const WALL=Color("dfd6bf")
const LINING=Color("bfb4a6")
const PLINTH=Color("9c919e")
const LIP=Color("948e85")
const RAIL=Color("4b4241")
const ZINC=Color("787a79")
const SASH=Color("f1eee6")
const LEVEL=[2.26,5.12,8.08,11.]
const DECK=[4.236,7.145,10.089]
var panes21=0

static func split_gateway(row,polygons):
 # Clip the flanking tenement at the two measured roof steps.
 row[1][6]=[-491.08,51.39]
 row[1][7]=[-489.04,62.65]
 row[8][7]=10.39
 var back=polygons[5][1]
 back[0]=[-491.08,51.39,0.]
 back.resize(6)
 var south=polygons[7][1]
 south[1]=[-489.04,62.65,0.]
 south.remove_at(2)
 south.remove_at(2)
 for i in [17,24]:
  for v in polygons[i][1]:
   if v[0]==-485.19:v[2]=14.48
   if v[0]==-486.41:
    v[0]=-486.39
    v[1]=56.23
    v[2]=15.74
   if v[0]==-487.56:v[2]=14.57

static func local21(s,t,h):
 var x=Vector3(34.43,0.,-8.33).normalized()
 return Vector3(-485.19,h,61.86)+s*x-t*x.cross(Vector3.UP)

static func passage(out,low,high):
 # Slightly converging walls, with the courtyard exit east of the entrance.
 var l=local21(-3.32,.119,low)
 var r=local21(-.09,0.,low)
 var a=local21(-2.75,11.535,low)
 var b=local21(.20,11.336,low)
 var top=CEIL+BASE
 for edge in [[l,a],[b,r],[local21(-3.928,.138,low),l],[r,local21(0.,0.,low)],
              [a,local21(-3.263,11.561,low)],[local21(.304,11.336,low),b]]:
  var u=edge[0]
  var v=edge[1]
  var up=Vector3.UP*(high-low)
  out.append_array(PackedVector3Array([u,v,v+up,u,v+up,u+up]))
 var lift=Vector3.UP*(top-low)
 out.append_array(PackedVector3Array([l+lift,a+lift,r+lift,r+lift,a+lift,b+lift]))

static func passage_profile(space):
 for j in 20:
  var t=.38+j*.56
  var s=-1.705+.037*t
  var p=local21(s,t,BASE+1.4)
  for side in [-1.,1.]:
   var edge=-3.32+.57*(t-.119)/11.416 if side<0. else -.09+.29*t/11.336
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p,local21(s+side*2.,t,p.y)))
   if not hit or str(hit.collider.name)!="Lot_DF37" or hit.position.distance_to(local21(edge,t,p.y))>.012:
    print("TW_MOS wall21 ",j," ",side," ",hit)
    return false
  var floor_hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p,p-Vector3.UP*2.))
  var roof_hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p,p+Vector3.UP*3.))
  if not floor_hit or not roof_hit or floor_hit.normal.y<.98 or str(roof_hit.collider.name)!="Lot_DF37" or absf(roof_hit.position.y-BASE-CEIL)>.01 or roof_hit.position.y-floor_hit.position.y<3.45:
   print("TW_MOS vertical21 ",j," ",floor_hit," ",roof_hit)
   return false
 print("TW_MOS passage21 40 20 20")
 return true

func build(scene,row):
 d=scene
 key="DF37"
 d.entrance_points[key]=[]
 m.group="MOS_DF37"
 plane(-485.19,61.86,-450.76,53.53)
 tunnel()
 front()
 rooftop()
 plane(-450.76,53.53,-454.54,37.80)
 east()
 plane(-462.72,44.14,-487.56,50.77)
 rear()
 var parts=m.bake()
 var node=GEO._add(d,m.group,parts[m.group],0.)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 for i in node.mesh.get_surface_count():
  if node.mesh.surface_get_material(i)==GEO._material(GEO.PAINT):
   var finish=preload("res://v660/moscickiego/house17.gd").plaster17(scene,Color.WHITE)
   finish.set_shader_parameter("grade",BASE)
   node.set_surface_override_material(i,finish)
 print("TW_MOS DF37 ",panes21," ",d.entrance_points[key].size())

func block(x,y,z,w,h,b,c):
 m.box(pt(x,y+BASE,z),Vector3(w,h,b),c,GEO.PAINT if c in [WALL,PLINTH,LINING,LIP] else GEO.MATTE,0.,rot)

func pipe(x,y,z,u,v,t,r,c):
 tube(Vector3(x,y+BASE,z),Vector3(u,v+BASE,t),r,c)

func tunnel():
 for ends in [[-3.32,.119,-2.75,11.535,-1.],[-.09,0.,.20,11.336,1.]]:
  var a=local21(ends[0],ends[1],0.)
  var b=local21(ends[2],ends[3],0.)
  var right=a.direction_to(b).cross(Vector3.UP)
  var basis=Basis(right,Vector3.UP,-a.direction_to(b))
  var center=(a+b)*.5+right*.196*ends[4]
  for part in [[.138,1.708,PLINTH],[2.358,2.733,LINING]]:
   m.box(center+Vector3.UP*(BASE+part[0]),Vector3(.392,part[1],a.distance_to(b)),part[2],GEO.PAINT,0.,basis)
 block(-1.551,3.873,-5.832,4.018,.292,11.382,LINING)
 block(-3.626,1.55,-.29,.612,4.35,.392,WALL)
 block(-3.005,1.56,-11.322,.513,4.34,.414,WALL)
 block(-1.78,4.002,-.19,4.043,.55,.391,LIP)
 for j in 3:
  var y=DECK[j]
  loggia(-1.821,3.62,y,.339,false,j)
 block(-3.735,8.957,-.678,.243,10.518,1.257,WALL)
 block(-1.727,13.55,-.221,3.791,1.197,.48,WALL)
 wall(-3.586,-2.45,3.694,14.24,-11.161)
 wall(-.35,.405,3.694,14.24,-11.161)
 var bottom=3.694
 for j in 3:
  var sill=LEVEL[j+1]
  wall(-2.45,-.35,bottom,sill,-11.161)
  sash(-1.4,sill,2.1,1.427,-11.463,3,true)
  bottom=sill+1.427
 wall(-2.45,-.35,bottom,14.24,-11.161)

func wall(a,b,low,top,z=0.,tone=WALL):
 if b-a>.001 and top-low>.001:block((a+b)*.5,(low+top)*.5,z-.151,b-a,top-low,.302,tone)

func sash(x,y,w,h,z,n,back=false):
 panes21+=1
 var side=-1. if back else 1.
 var mid=y+h*.5
 var u=z-.184*side
 block(x,mid,u-.076*side,w+.04,h+.029,.093,RAIL)
 glazing(x,mid+BASE,u,w-.05,h-.065,panes21%13==2)
 for s in BOTH:
  block(x+s*(w*.5-.036),mid,u+side*.061,.081,h,.102,SASH)
  block(x,mid+s*(h*.5-.042),u+side*.059,w,.086,.102,SASH)
 for j in range(1,n):block(x+(float(j)/n-.5)*w,mid,u+.063*side,.087,h,.115,SASH)
 block(x,y-.033,z-.021*side,w+.137,.057,.414,ZINC)
 if n>=2 and panes21%4==0:
  for j in 5:block(x-w*.361+j*.041,mid,u+.026*side,.022,h-.149,.014,Color("968a7e"))

func band(a,b,lo,hi,openings,z=0.):
 var edge=a
 for item in openings:
  var x=item[0]
  var w=item[1]
  var bottom=item[2]
  var h=item[3]
  var left=x-w*.5
  wall(edge,left,lo,hi,z)
  wall(left,left+w,lo,bottom,z)
  wall(left,left+w,bottom+h,hi,z)
  if item[4]>0:sash(x,bottom,w,h,z,item[4])
  edge=left+w
 wall(edge,b,lo,hi,z)

func foundation(a,b,vents):
 wall(a,b,-.92,.938,-.055,PLINTH)
 block((a+b)*.5,.986,.022,b-a,.096,.212,LIP)
 for x in vents:
  block(x,.629,-.029,.643,.397,.106,LIP)
  block(x,.636,.039,.517,.306,.045,RAIL)
  for j in 4:block(x+(j-1.5)*.117,.636,.077,.022,.318,.043,ZINC)

func front():
 foundation(-.09,span,[1.6,4.31,9.79,12.88,16.91,20.05,24.51,27.62,32.36])
 var openings=[]
 for x in [2.6,5.2,9.6,12.9,17.55,20.1,24.4,27.7]:
  var thin=x in [5.2,20.1]
  openings.append([x,1.214 if thin else 2.084,LEVEL[0],1.499,2 if thin else 3])
 band(-.09,span,1.034,4.121,openings)
 for j in 3:
  var y=DECK[j]
  var low=4.121 if j==0 else DECK[j]-.115
  var high=DECK[j+1]-.115 if j<2 else 12.937
  for k in 2:
   var offset=0. if k==0 else 14.916
   var a=-.09 if k==0 else 14.386
   var b=8. if k==0 else 22.74
   var x=offset+2.983
   var flip=j==1
   var bay=[[x-1.264,.821,y+.03,2.319,1],[x+.182,1.918,LEVEL[j+1],1.486,3]] if flip else [[x-.864,1.673,LEVEL[j+1],1.486,2],[x+.654,.836,y+.03,2.319,1]]
   bay.append([offset+5.191,1.216,LEVEL[j+1],1.486,2])
   band(a,b,low,high,bay)
   var bx=offset+(2.109 if flip else 3.724)
   block(bx,y-.068,.288,1.753,.136,.813,LIP)
   rails(bx,y,1.701,.663,.674,j+k)
  loggia(11.193,6.386,y,.354,true,j)
  loggia(26.015,6.55,y,.246,true,j)
 wall(29.29,span,4.121,12.937)
 wall(-.09,span,12.937,14.116)
 block(span*.5,14.107,.023,span,.132,.346,ZINC)
 drain(35.101)
 for j in 3:block(32.362,1.291+j*.174,.041,.262,.064,.092,RAIL)

func rails(x,y,w,z,depth,variant):
 for h in [.091,.947,1.009]:block(x,y+h,z,w,.036,.049,RAIL)
 var n=ceili(w/.126)
 for j in range(n+1):block(x+w*(float(j)/n-.5),y+.51,z,.018,.981,.023,RAIL)
 for s in BOTH:
  block(x+s*w*.5,y+.51,z,.047,1.032,.053,RAIL)
  for h in [.094,1.002]:block(x+s*w*.5,y+h,z-depth*.5,.04,.034,depth,RAIL)
  for j in int(depth/.128):block(x+s*w*.5,y+.509,z-(j+1)*.119,.022,.909,.019,RAIL)
 if variant%3!=1:
  block(x,y+.446,z-.041,w-.094,.692,.031,Color("b99f8d") if variant%2==0 else Color("cf8446"))

func loggia(x,w,y,z,pair,j):
 var high=DECK[j+1]-.115 if j<2 else 12.937
 var count=2 if pair else 1
 var width=w/count
 var a=x-w*.5
 block(x,y-.071,(z-1.172)*.5,w,.142,z+1.172,LIP)
 if j==2:block(x,13.004,(z-1.172)*.5,w,.136,z+1.172,IVORY)
 for k in count:
  var u=a+width*(k+.5)
  var left=u-width*.5
  var right=u+width*.5
  var list=[[u-.897,.803,y+.029,2.327,1],[u+.546,1.63,y+.903,1.453,2]]
  if k==1:list=[[u-.546,1.63,y+.903,1.453,2],[u+.897,.803,y+.029,2.327,1]]
  band(left,right,y,high,list,-.946)
  rails(u,y,width-.126,z-.032,.171,(3 if j==1 else 1) if k==1 else j)
  block(u,y+.022,-.441,width-.137,.044,.976,Color("a8a39c"))
 for k in range(count+1):
  var u=clampf(a+k*width,a+.061,a+w-.061)
  block(u,(y+high)*.5,-.417,.123,high-y,1.301,LINING)
  block(u,(y+high)*.5,.199,.149,high-y,.185,WALL)

func drain(x):
 pipe(x,.273,.151,x,14.116,.151,.073,ZINC)
 pipe(x,.273,.151,x,.098,.317,.082,ZINC)
 for k in 6:block(x,.589+k*2.557,.116,.141,.054,.233,RAIL)

func entry21(x,w,top,id):
 var y=WALK.floor_sample(d,pt(x,0.,.397))-BASE+.018
 var mid=(y+top)*.5
 var pos=pt(x,mid+BASE,.084)
 d.entrance_points[key].append([pos,normal,axis,top-y])
 var leaf=d.barrier(pos-normal*.066,Vector3(w,top-y,.132))
 leaf.rotation.y=yaw
 leaf.name="DF37_"+id
 block(x,mid,.013,w,top-y,.136,RAIL)
 for s in BOTH:
  block(x+s*(w*.5+.042),mid,.046,.128,top-y+.141,.219,LIP)
  var u=x+s*w*.237
  glazing(u,mid+BASE,.105,w*.424,top-y-.16)
  for v in BOTH:block(u+v*w*.214,mid,.141,.058,top-y,.081,ZINC)
  block(u,y+.339,.159,w*.425,.64,.078,ZINC)
  pipe(x+s*.11,y+.95,.219,x+s*.11,y+1.23,.219,.021,SASH)
 for h in [y+.031,top-.458,top]:block(x,h,.132,w,.083,.133,ZINC)
 block(x,top+.128,-.032,w+.18,.178,.479,LINING)
 block(x+w*.5+.151,y+1.428,.122,.123,.281,.125,RAIL)

func east():
 var positions=[2.6,4.65,7.57,10.6,14.12]
 foundation(0.,8.905,[1.671,5.08,7.062])
 foundation(10.39,11.548,[])
 foundation(13.152,span,[14.52])
 band(0.,span,1.034,4.128,[[2.6,1.104,2.214,1.511,2],[4.65,1.108,2.214,1.511,2],[7.57,1.116,2.214,1.511,2],
  [9.65,1.49,1.034,3.666-1.034,0],[12.35,1.604,1.034,2.873-1.034,0]])
 entry21(9.65,1.49,2.542,"East")
 entry21(12.35,1.604,2.873,"North")
 wall(8.905,10.395,2.542,3.126)
 band(8.905,10.395,3.126,3.666,[[9.65,1.231,3.126,.54,2]])
 block(10.981,3.986,.35,10.371,.148,.941,LIP)
 block(10.981,4.061,.361,10.442,.052,.989,ZINC)
 for u in [6.399,8.531,10.939,13.787,15.863]:
  pipe(u,3.487,.046,u,3.941,.712,.037,RAIL)
 for j in 3:
  var openings=[]
  for u in positions:
   openings.append([u,1.168 if u<9. else 2.062,LEVEL[j+1],1.491,2 if u<9. else 3])
  band(0.,span,4.128 if not j else DECK[j],DECK[j+1] if j<2 else 14.173,openings)
 for j in 13:block(.676+j*1.229,13.412,.021,.241,.124,.058,RAIL)
 block(span*.5,14.17,.071,span,.139,.341,ZINC)
 drain(5.798)
 block(6.242,4.583,.179,.749,.553,.373,IVORY)
 for loc in [[3.622,8.48],[8.92,7.631],[15.317,7.788]]:
  var x=loc[0]
  var y=loc[1]-.309
  block(x,y,.385,.865,.618,.482,IVORY)
  pipe(x-.101,y,.604,x-.101,y,.664,.249,ZINC)
  for k in 6:block(x-.098,y+(k-2.5)*.064,.676,.362,.024,.021,SASH)
  for s in BOTH:
   block(x+s*.311,y-.328,.297,.049,.047,.641,RAIL)
   block(x+s*.311,y,.08,.046,.719,.177,RAIL)

func rear():
 var centers=[7.094,21.896]
 var bottom=[]
 for x in [1.961,4.891,9.248,12.673,16.363,19.698,24.113]:
  var wide=x in [12.673,16.363]
  bottom.append([x,1.861 if wide else 1.203,2.297,1.476,3 if wide else 2])
 for k in 2:
  var x=centers[k]
  bottom.append([x,1.558,1.034,2.532-1.034,0])
  entry21(x,1.558,2.532,"Court"+str(k+1))
  block(x,2.71,.41,3.126,.124,1.146,LIP)
  block(x,2.784,.418,3.21,.06,1.19,ZINC)
  for s in BOTH:pipe(x+s*1.033,2.28,.021,x+s*1.033,2.678,.81,.032,RAIL)
  block(x-1.046,1.954,.077,.326,.258,.139,Color("28445b"))
  kana_label("21",x-1.046,BASE+1.954,.161,.00271,WHITE)
 bottom.sort_custom(func(a,b):return a[0]<b[0])
 foundation(0.,6.315,[2.,4.763])
 foundation(7.873,21.117,[9.19,12.62,16.242,19.74])
 foundation(22.675,span,[24.452])
 band(0.,span,1.034,4.193,bottom)
 for j in 3:
  var list=[]
  for item in bottom:
   var y=[4.43,7.33,10.25][j] if item[4]==0 else LEVEL[j+1]+.045
   list.append([item[0],item[1],y,1.426,maxi(2,item[4])])
  band(0.,span,4.193+j*2.91,7.103+j*2.91 if j<2 else 14.216,list)
 for x in [.246,14.304,25.541]:drain(x)
 block(span*.5,14.202,.081,span,.112,.29,ZINC)

func rooftop():
 for pane in [[12.36,3.29],[13.37,3.4],[14.57,8.84],[19.7,6.6]]:
  var x=pane[0]
  var t=pane[1]
  var front_slope=t<5.7
  var y=14.227-.00229*x+.21798*t if front_slope else 16.678+.0015*x-.20893*t
  var frame=rot*Basis(Vector3.RIGHT,atan(.21798 if front_slope else -.20893))
  var center=pt(x,y+BASE+.066,-t)
  m.box(center,Vector3(.827,.153,1.336),ZINC,GEO.MATTE,0.,frame)
  m.box(center+frame.y*.087,Vector3(.704,.044,1.214),IVORY if front_slope else SLATE,GEO.MATTE,0.,frame)
 for row in [[7.409,3.619,1.48,4.7,16.61],[15.306,3.345,.9,1.35,16.45],
             [22.222,3.78,.84,3.93,15.94],[29.923,3.378,.74,1.29,16.],
             [2.719,8.9,.85,2.21,16.35],[5.551,9.336,.91,3.01,16.33],
             [17.572,8.969,.83,2.3,15.94],[20.323,8.942,.91,2.43,15.94],
             [29.9,9.958,.9,2.21,16.43],[32.625,8.208,3.17,.99,16.3],
             [11.45,6.765,1.331,4.23,16.73],[10.405,5.841,.757,1.035,16.716],
             [12.596,5.841,.941,1.035,16.716],[26.115,6.745,1.146,4.03,16.62],
             [25.915,10.688,.611,3.855,16.17],[-3.457,6.508,.815,4.151,16.03]]:
  var x=row[0]
  var z=-row[1]
  var y=row[4]
  var base=14.639 if x<0. else y-2.807
  block(x,(y+base-.108)*.5,z,row[2]-.107,y-base-.108,row[3]-.106,LINING)
  block(x,y-.054,z,row[2],.108,row[3],RAIL)
  for j in int(maxf(row[2],row[3])/.419):
   var u=x if row[2]<row[3] else x-row[2]*.5+.217+j*.419
   var v=z if row[2]>row[3] else z-row[3]*.5+.217+j*.419
   block(u,y+.027,v,.22,.059,.207,ZINC)
   block(u,y+.058,v,.141,.018,.137,SLATE)
 for spot in [[11.96,6.77,16.68,18.38],[26.103,7.617,16.55,17.73],[-2.431,6.387,15.121,17.29]]:
  pipe(spot[0],spot[2],-spot[1],spot[0],spot[3],-spot[1],.043,ZINC)
