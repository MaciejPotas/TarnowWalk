extends RefCounted

# Municipal ticket office and adjacent hall between BP5 and Wekslarska 19.
const A=Vector3(395.77,0.,-116.18)
const B=Vector3(389.32,0.,-114.85)
const C=Vector3(392.56,0.,-100.07)
const D=Vector3(398.34,0.,-100.81)
const AXES=[1.193,3.221,5.386]
const SHADE=Color("dfd1af")
const RAIL=Color("373232")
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
var blue
var yellow
var trim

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
 if d.measuring:d.survey_bays.append(["DC94",side,k,i,entry,p.x,p.z,y,w,h])
 if entry:
  doors.append([side,i,p.x,p.z,y,h])
  d.entrance_points["DC94"].append([p,n,axis,h])
  if d.measuring:d.survey_doors.append(["DC94",p,n,axis,h,w,side,i])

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
 var frame_mat=white if k==2 or i%3==0 else oak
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


# Quarter ellipse canopy with a scalloped free edge and separate supporting ribs.
func canopy(x,y,r):
 var edge=shell.layer(0)
 for j in 84:
  var u=j*PI/84.
  var v=(j+1)*PI/84.
  for k in 6:
   var a=k*PI/12.
   var b=(k+1)*PI/12.
   var p=shade_point(x,y,r,u,a)
   var q=shade_point(x,y,r,v,a)
   var t=shade_point(x,y,r,v,b)
   var f=shade_point(x,y,r,u,b)
   var normal=(p-at(x,y,.213)).normalized()
   edge.quad(p,q,t,f,normal,SHADE.darkened(.008*(k%2)))
   edge.quad(f,t,q,p,-normal,SHADE.darkened(.16))
   if k%3==0:
    shell.tube(p+normal*.013,q+(q-at(x,y,.213)).normalized()*.013,.014,RAIL,1,6,false)
   if k==5:
    var h1=.142+.048*sin(u*14.)
    var h2=.142+.048*sin(v*14.)
    edge.quad(f,t,t-Vector3.UP*h2,f-Vector3.UP*h1,(f-at(x,y,.213)).normalized(),SHADE)
    edge.quad(t,f,f-Vector3.UP*h1,t-Vector3.UP*h2,-(f-at(x,y,.213)).normalized(),SHADE.darkened(.16))
    shell.tube(f,t,.017,RAIL,1,6,false)
 for sign_x in [-1,1]:
  box(x+sign_x*r,y-.022,.226,.079,.153,.23,metal)

func shade_point(x,y,r,u,a):
 return at(x+r*cos(u),y+sin(u)*cos(a)*r*.71,.12+sin(u)*sin(a)*1.157)

func emblem(x,y):
 var pt=at(x,y,.561)
 shell.tube(at(x,y,.136),pt,.152,RAIL,1,18)
 shell.tube(pt,pt+n*.072,.446,Color("d4c6a9"),1,34)
 shell.tube(pt+n*.073,pt+n*.107,.417,Color("234984"),1,34)
 lettering("ZDiK",x,y+.081,.691,.21,white,.028)
 for j in 17:
  var a=PI*(1.025+.94*j/17.)
  var b=PI*(1.025+.94*(j+1)/17.)
  var m=at(x,y,.693)
  shell.tube(m+(axis*cos(a)+Vector3.UP*sin(a))*.369,m+(axis*cos(b)+Vector3.UP*sin(b))*.369,.017,Color("eed69b"),1,6,false)
 for k in 6:
  var a=k*TAU/6.
  var b=(k+1)*TAU/6.
  var c=at(x,y-.154,.691)
  var u=c+(axis*sin(a)+Vector3.UP*cos(a))*.145
  var v=c+(axis*sin(b)+Vector3.UP*cos(b))*.145
  var t=c+(axis*sin((a+b)*.5)+Vector3.UP*cos((a+b)*.5))*.073
  shell.layer(0).quad(c,u,t,v,n,Color("e1ac32"))

var treads=[]
func stairs(i,x,low,w,count):
 for j in count:
  var y=low-.142*j
  var z=.369+.364*j
  box(x,y-.162,z,w,.324,.364,stone)
  box(x,y-.026,z,w+.041,.054,.393,trim)
  box(x,y-.051,z+.187,w-.041,.095,.027,yellow if i==0 else metal)
  treads.append([i,j,z,y])
 # Keep the landing flat at the threshold. Follow the stair nosings
 # with a continuous collision surface for the walking capsule.
 var start=at(x,low,.423)
 var run=.364*count
 var end=at(x,level(x,.423+run)-.004,.423+run)
 var along=start.direction_to(end)
 var basis=Basis(axis,along.cross(axis).normalized(),along)
 var slab=d.barrier(at(x,low-.161,.211),Vector3(w,.322,.424))
 slab.name="BP3Landing"+str(i)
 slab.rotation.y=yaw
 var ramp=d.barrier((start+end)*.5-basis.y*.142,Vector3(w,.284,start.distance_to(end)))
 ramp.name="BP3Stair"+str(i)
 ramp.basis=basis
 if i!=0:return
 for dir in [-1,1]:
  var xx=x+dir*(w*.5-.062)
  var guard=d.barrier(at(xx,low+.327,.716),Vector3(.079,.843,1.013))
  guard.name="BP3Railing"+str(dir)
  guard.rotation.y=yaw
  var p=at(xx,low+.977,.24)
  var q=at(xx,low+.622,1.211)
  shell.tube(p,q,.041,RAIL,1,9)
  shell.tube(q,at(xx,low-.419,1.211),.036,RAIL,1,8)
  shell.tube(at(xx,low+.611,.246),at(xx,low+.251,1.211),.023,RAIL,1,8)
  shell.tube(at(xx,low+.804,.671),at(xx,low-.142,.671),.031,RAIL,1,8)
  for sign_z in [-1,1]:
   var last=at(xx,low+.626,.686)
   for k in 23:
    var angle=TAU*.86*k/22.
    var radius=.146-.0046*k
    var u=sign_z*(.151-radius*cos(angle))
    var pt=at(xx,low+.623+radius*sin(angle)-u*.361,.686+u)
    shell.tube(last,pt,.015,RAIL,1,6,false)
    last=pt

func entry(i,x,w,count):
 var low=level(x,.192+.364*count)+.142*count
 var top=6.531 if i==0 else 6.603
 var h=top-low
 var y=low+h*.5
 bay(0,i,x,y,w,h,true)
 box(x,y,.155,w+.188,h+.123,.091,recess)
 box(x,y,.203,w,h,.121,oak)
 for dir in [-1,1]:
  var u=x+dir*w*.223
  box(u,top-.291,.266,w*.396,.424,.032,d.panes[0])
  box(u,low+.478,.268,w*.382,.671,.047,brown)
  box(u,(top+low+.353)*.5,.268,w*.379,h-1.771,.051,d.panes[1])
  box(x+dir*(w*.5+.072),y,.248,.18,h+.199,.404,buff)
 box(x,y,.291,.083,h,.084,oak)
 box(x,top-.592,.257,w,.132,.148,oak)
 for dy in [1.052,1.254]:box(x-.104,low+dy,.308,.036,.034,.113,metal)
 box(x-.104,low+1.153,.372,.042,.244,.079,metal)
 if i==0:
  box(x+.309,top-.928,.302,.213,.294,.022,white)
  lettering("3",x+.309,top-.928,.32,.174,dark,.012)
  box(x+.317,low+1.266,.302,.413,.556,.022,white)
  for k in 7:box(x+.317,low+1.463-.061*k,.316,.303-.031*(k%3),.015,.009,zinc)
 else:
  box(x,top+.138,.493,w+.24,.129,.923,metal)
  for dir in [-1,1]:
   var xx=x+dir*w*.482
   shell.tube(at(xx,top-.287,.22),at(xx,top+.08,.884),.026,RAIL,1,7)
 stairs(i,x,low,w+(.363 if i==0 else .137),count)

func front():
 frame(2,A,B)
 box(span*.5,8.094,.104,span,11.796,.056,buff)
 for b in [[6.995,.098,.291],[7.123,.173,.331],[7.243,.056,.442],[10.577,.091,.279],[13.521,.167,.318],[13.696,.133,.411],[13.861,.16,.489]]:
  box(span*.5,b[0],.123+b[2]*.5,span+.052,b[1],b[2],stone if b[0]<7.24 else ivory)
 for i in 3:
  var x=AXES[i]
  window(1,i,x,8.897,1.203,2.079)
  window(2,i,x,12.048,1.171,1.884)
 for j in 23:
  var x=(j+.5)*span/23.
  if absf(x-AXES[0])<.9 or absf(x-AXES[2])<.868:continue
  for k in 5:box(x,3.126+.21*k,.174,span/23.-.009,.202,.083,brown)
 entry(0,AXES[0],1.372,3)
 entry(2,AXES[2],1.456,1)
 var center=AXES[1]
 window(0,1,center,5.336,1.423,2.346,true)
 for dir in [-1,1]:
  box(center+dir*.585,5.558,.329,.046,.169,.138,metal)
 box(center,5.558,.394,1.372,.434,.084,blue)
 lettering("Sprzedaż biletów",center,5.638,.449,.122,white,.019)
 lettering("Komunikacji Miejskiej",center,5.467,.449,.116,white,.019)
 box(center+.326,4.637,.228,.442,.545,.022,ivory)
 for i in 7:box(center+.326,4.839-.061*i,.242,.326-.027*(i%3),.015,.009,zinc)
 canopy(AXES[0],6.572,.914)
 canopy(AXES[1],6.572,.946)
 emblem(2.216,7.263)
const P=[
 Vector3(395.7694,14.0741,-116.1805),
 Vector3(390.7391,17.404,-108.3506),
 Vector3(389.32,14.004,-114.8502),
 Vector3(396.8699,17.4741,-109.6309),
 Vector3(392.559,14.704,-100.0707),
 Vector3(398.34,14.6141,-100.8108),
 Vector3(391.7997,15.8341,-103.5405)]
const PLAN=[[0,1,2],[3,1,0],[4,3,5],[6,3,4],[1,3,6]]

func roof():
 var skin=shell.layer(1)
 var color=Color("805646")
 var up=Vector3.UP*.065
 for tri in PLAN:
  var corners=[P[tri[0]]+up,P[tri[1]]+up,P[tri[2]]+up]
  skin.quad(corners[0],corners[1],corners[2],corners[2],Vector3.UP,color)
  for j in 17:
   var y=14.14+.205*j
   var cuts=[]
   for k in 3:
    var a=corners[k-1]
    var b=corners[k]
    if (a.y<=y)==(b.y<=y):continue
    cuts.append(a.lerp(b,(y-a.y)/(b.y-a.y)))
   if cuts.size()==2 and cuts[0].distance_to(cuts[1])>.014:
    shell.tube(cuts[0],cuts[1],.031,Color("946954"),1,6,false)
 for edge in [[1,3],[2,1],[1,6],[6,4],[4,5],[5,3],[3,0],[0,2]]:
  var a=P[edge[0]]+up
  var b=P[edge[1]]+up
  shell.tube(a,b,.087,color,1,7)
  if edge!=[1,3]:
   skin.quad(a,b,Vector3(b.x,13.964,b.z),Vector3(a.x,13.964,a.z),(b-a).cross(Vector3.UP),Color("c3b598"))
 var p=Vector3(395.593,17.941,-110.23)
 d.box(p-Vector3.UP*.817,Vector3(.961,1.634,.67),stone,.203)
 d.box(p,Vector3(1.088,.118,.794),metal,.203)

func rear():
 frame(0,C,D)
 box(span*.5,8.376,.093,span,11.114,.033,almond)
 for i in 2:
  var x=1.542+i*2.661
  for k in 3:
   if not k and i==1:
    var low=level(x,.353)
    var h=5.842-low
    bay(0,i,x,low+h*.5,1.223,h,true)
    box(x,low+h*.5,.135,1.417,h+.126,.091,stone)
    box(x,low+h*.5,.213,1.244,h,.087,oak)
    box(x,low+h*.5+.383,.268,1.053,h-.992,.053,d.panes[2])
    box(x-.351,low+1.184,.286,.054,.096,.091,metal)
    box(x-.311,low+1.184,.338,.132,.029,.081,zinc)
    var top=low
    for dx in [-.655,.655]:
     for dz in [.035,.466]:top=maxf(top,level(x+dx,dz))
    box(x,top-.083,.229,1.311,.197,.462,stone)
   else:window(k,i,x,4.582+3.702*k,1.181,1.889,true)

func install(scene):
 d=scene
 d.entrance_points["DC94"]=[]
 buff=d.material("e5dac0",.926)
 oak=d.material("70402b",.819)
 white=d.material("fcf6eb",.952)
 metal=d.material("3c3836",.671,.318)
 dark=d.material("272424",.799)
 zinc=d.material("939291",.653,.257)
 brown=d.material("865548",.894)
 stone=d.material("b9ad9c",.947)
 ivory=d.material("ece6d8",.924)
 almond=d.material("cec1a8",.944)
 recess=d.material("292724",.955)
 blue=d.material("253e74",.742)
 yellow=d.material("e4b020",.795)
 trim=d.material("cabbab",.856)
 front()
 rear()
 roof()
 var model=MeshInstance3D.new()
 model.mesh=shell.bake()["shell"]
 model.name="TicketOffice"
 model.visibility_range_end=124.
 d.add_child(model)
 if d.measuring:print("TW_BP3 ",JSON.stringify([bays,doors,treads]))

static func probes(space):
 var hits=[]
 var along_wall=A.direction_to(B)
 var outward=along_wall.cross(Vector3.UP)
 var center=A+along_wall*AXES[0]+outward*.716+Vector3.UP*4.178
 for dir in [-1,1]:
  var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(center,center+along_wall*dir*.943,1))
  if not hit or not str(hit.collider.name).begins_with("BP3Railing"):return false
  hits.append(center.distance_to(hit.position))
 print("TW_BP3_RAIL ",JSON.stringify(hits))
 var tracks=[]
 var capsule=CapsuleShape3D.new()
 capsule.radius=.348
 capsule.height=1.77
 var q=PhysicsShapeQueryParameters3D.new()
 q.shape=capsule
 q.collision_mask=1
 var street=A.direction_to(B).cross(Vector3.UP)
 var routes=[[A+street*1.827,B+street*1.827,56]]
 for v in [[A,B,AXES[0]],[A,B,AXES[2]],[C,D,4.203]]:
  var along=v[0].direction_to(v[1])
  var front=along.cross(Vector3.UP)
  for offset in [-.376,0.,.376]:
   var p=v[0]+along*(v[2]+offset)
   routes.append([p+front*.421,p+front*1.836,18])
 for route in routes:
  var track=[]
  for j in route[2]:
   var pos=route[0].lerp(route[1],float(j)/(route[2]-1))
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(pos+Vector3.UP*5.602,pos+Vector3.UP*1.19,1))
   if not hit:return false
   q.transform=Transform3D(Basis.IDENTITY,hit.position+Vector3.UP*.931)
   var blockers=space.intersect_shape(q,1)
   if not blockers.is_empty():
    print("BP3 obstruction ",pos," ",blockers[0].collider.name)
    return false
   track.append(hit.position.y)
  tracks.append(track)
 print("TW_BP3_FOOT ",JSON.stringify(tracks))
 return true
