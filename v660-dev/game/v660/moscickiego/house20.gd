extends "res://v660/moscickiego/fronts.gd"

# DF7D. Origin at the eastern corner shared with the convent.
# Door leaf design and paint colours are estimates (references/dom20.md).
const BASE=-11.766 # H 203.08
const X=11.10
const FACE=-.431
const PORCH=-.684
const SILL=.14
const WIDTH=1.742
const HEAD=3.463
const PAPER=Color("dfd0b4")
const BLOCK=Color("b49f83")
const TRIM=Color("f1e7d2")
const SHADE=Color("8f7e71")
const SASH=Color("524136")
const OAK=Color("744834")
const ZINC=Color("724340")
const RAIL=Color("323637")
const COURSE=Color("cebca3")
const SOFFIT=Color("ebe0ca")
const RISER=Color("a2917d")
const FINISH=preload("res://v660/moscickiego/house17.gd")
var windows=0
var plants=RandomNumberGenerator.new()

static func portal_faces(out,a,b,low,high):
 var along=Vector3(-22.02,0.,8.13).normalized()
 var front=along.cross(Vector3.UP)
 var center=Vector3(-391.81,low,61.11)+along*X
 var l=center-along*WIDTH*.5+front*FACE
 var r=center+along*WIDTH*.5+front*FACE
 var inset=front*(PORCH-FACE)
 for edge in [[b,l],[l,l+inset],[r+inset,r],[r,a],[l,r]]:
  var u=edge[0]
  var v=edge[1]
  var lo=BASE+HEAD if u==l and v==r else low
  u.y=lo
  v.y=lo
  var up=Vector3.UP*(high-lo)
  out.append_array(PackedVector3Array([u,v,v+up,u,v+up,u+up]))

static func portal_profile(space):
 var along=Vector3(-22.02,0.,8.13).normalized()
 var front=along.cross(Vector3.UP)
 var center=Vector3(-391.81,BASE,61.11)+along*X
 for h in [.352,1.548,2.914]:
  for dx in [-1.22,-.788,-.041,.753,1.167]:
   var p=center+along*dx+Vector3.UP*h
   var door=absf(dx)<WIDTH*.5
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+front*.32,p-front*.925,1))
   var target=p+front*(PORCH if door else FACE)
   var owner="MOS_Entry_DF7D" if door else "Lot_DF7D"
   if not hit or hit.position.distance_to(target)>.009 or str(hit.collider.name)!=owner or absf(hit.normal.dot(front))<.999:
    push_error("DF7D porch "+str([h,dx,hit,target]))
    return false
 return true

func build(scene):
 d=scene
 key="DF7D"
 m.group="MOS_DF7D"
 d.entrance_points[key]=[]
 plane(-391.81,61.11,-413.83,69.24)
 front20()
 roof20()
 garden20()
 rear20()
 var parts=m.bake()
 var mesh=GEO._add(d,m.group,parts[m.group],0.)
 for i in mesh.mesh.get_surface_count():
  if mesh.mesh.surface_get_material(i)==GEO._material(GEO.PAINT):
   var finish=FINISH.plaster17(scene,Color.WHITE)
   finish.set_shader_parameter("grade",BASE)
   mesh.set_surface_override_material(i,finish)
 mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 GEO._add(d,"MOS_Evergreen20",parts["Needles"],137.).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 print("TW_MOS DF7D ",windows," ",d.entrance_points[key].size())

func brick(x,y,z,w,h,b,c):
 m.box(pt(x,y+BASE,z),Vector3(w,h,b),c,GEO.PAINT if c in [PAPER,BLOCK,TRIM,COURSE,RISER] else GEO.MATTE,0.,rot)

func pipe(a,b,r,c):
 tube(a+Vector3.UP*BASE,b+Vector3.UP*BASE,r,c)

func wall(a,b,lo,hi,z):
 if b-a>.001 and hi-lo>.001:brick(.5*(a+b),.5*(lo+hi),z-.156,b-a,hi-lo,.312,PAPER)

func window(x,lo,w,h,z,upper=false,balcony=false,inset=true):
 windows+=1
 var y=lo+h*.5
 var u=z+(-.239 if inset else .079)
 if inset:
  for s in BOTH:brick(x+s*(w*.5-.026),y,z-.11,.058,h,.284,SHADE)
  brick(x,lo+h-.029,z-.116,w,.061,.284,SHADE)
 brick(x,y,u-.055,w+.045,h+.054,.093,SASH)
 glazing(x,y+BASE,u,w-.076,h-.092,windows%9==4)
 for s in BOTH:
  brick(x+s*(w*.5-.041),y,u+.069,.086,h,.123,SASH)
  brick(x+s*(w*.5+.062),y,z+.048,.124,h+.223,.134,TRIM)
  brick(x+s*(w*.5+.146),y,z+.075,.048,h+.201,.099,COURSE)
  brick(x,lo+h*.5*(1.+s),u+.064,w,.106,.157,SASH)
 var count=3 if balcony else 2
 for j in range(1,count):brick(x+w*(float(j)/count-.5),y,u+.059,.071,h,.105,SASH)
 brick(x,lo+h*.697,u+.081,w,.086,.127,SASH)
 if not balcony:
  brick(x,lo-.082,z-.008,w+.381,.143,.593,TRIM)
  brick(x,lo-.019,z+.077,w+.427,.041,.488,SHADE)
 if not inset:return
 brick(x,lo+h+.133,z+.053,w+.347,.201,.163,TRIM)
 brick(x,lo+h+.253,z+.11,w+.535,.082,.268,TRIM)
 if upper:
  brick(x,lo+h+.349,z+.147,w+.639,.114,.34,COURSE)
  for s in BOTH:brick(x+s*(w*.5+.062),lo+h+.101,z+.172,.143,.189,.083,BLOCK)
 else:
  brick(x,lo+h+.155,z+.133,.291,.363,.152,COURSE)
  brick(x,lo+h+.24,z+.219,.178,.081,.043,TRIM)

func front20():
 # A shallow setback separates the outer axes from the central three.
 for run in [[0.,5.32,.014,[[2.802,1.93,1.36,5.92]]],
             [5.32,16.77,FACE,[[7.394,1.945,1.376,5.91],[X,SILL,WIDTH,5.034],[15.021,2.074,1.364,5.937]]],
             [16.77,span,-.004,[[19.577,1.946,1.348,5.924]]]]:
  var a=run[0]
  var b=run[1]
  var z=run[2]
  var cursor=a
  for light in run[3]:
   var x=light[0]
   var w=light[2]
   var l=x-w*.5
   var r=x+w*.5
   var entrance=x==X
   var head=HEAD if entrance else 4.375
   wall(cursor,l,-1.49,10.36,z)
   wall(l,r,-1.49,light[1],z)
   wall(l,r,head,light[3],z)
   wall(l,r,8.489,10.36,z)
   if entrance:entrance20()
   else:window(x,light[1],w,head-light[1],z)
   window(x,light[3],w,8.489-light[3],z,true,entrance)
   cursor=r
  wall(cursor,b,-1.49,10.36,z)
  var center=(a+b)*.5
  for course in [[4.827,.123,.13],[4.964,.142,.222],[5.074,.089,.147],[9.652,.131,.146],[9.842,.215,.185],[10.,.128,.311]]:
   brick(center,course[0],z+course[2]*.42,b-a,course[1],course[2],TRIM)
  var front_gap=X>a and X<b
  for part in ([[a,X-1.071],[X+1.071,b]] if front_gap else [[a,b]]):
   var c=(part[0]+part[1])*.5
   var length0=part[1]-part[0]
   brick(c,.072,z+.04,length0,2.081,.101,BLOCK)
   brick(c,1.124,z+.119,length0,.139,.264,TRIM)
   brick(c,1.201,z+.191,length0,.046,.169,SHADE)
   for j in 3:brick(c,.176+j*.291,z+.091,length0,.021,.022,SHADE)
  for edge in [a+.276,b-.276]:
   brick(edge,5.437,z+.041,.481,8.47,.112,COURSE)
   for j in 8:brick(edge,1.442+j*.435,z+.118,.492,.395,.149,TRIM)
   brick(edge,9.485,z+.119,.653,.179,.213,TRIM)
 for x in [5.32,16.77]:
  for y in [1.124,4.954,9.936]:brick(x,y,-.132,.236,.206,.593,TRIM)
 # Projecting cornice, rafter ends and zinc gutter follow the eave.
 for j in 46:
  var x=(j+.5)*span/46.
  var edge=.604+.232*x/span
  var z=FACE if x>5.32 and x<16.77 else 0.
  brick(x,10.059,(z+edge)*.5,.117,.157,edge-z,COURSE)
  brick(x,10.176,(z+edge)*.5,span/46.,.116,edge-z,SOFFIT)
 pipe(Vector3(0.,10.112,.629),Vector3(span,10.08,.863),.091,ZINC)
 for x in [.253,23.192]:
  pipe(Vector3(x,.217,.227),Vector3(x,9.656,.227),.074,ZINC)
  pipe(Vector3(x,9.656,.227),Vector3(x,10.104,.629+.01*x),.074,ZINC)
  pipe(Vector3(x,.217,.227),Vector3(x,.071,.413),.073,ZINC)
  for j in 5:pipe(Vector3(x,.412+j*2.169,.227),Vector3(x,.461+j*2.169,.227),.083,RAIL)
 round_balcony()

func entrance20():
 var mid=(SILL+HEAD)*.5
 var pos=pt(X,BASE+mid,PORCH)
 var stop=d.barrier(pos-normal*.066,Vector3(WIDTH,HEAD-SILL,.132))
 stop.rotation.y=yaw
 stop.name="MOS_Entry_DF7D"
 d.entrance_points[key].append([pos,normal,axis,HEAD-SILL])
 print("TW660 portal DF7D ",JSON.stringify([pos.x,pos.z,HEAD-SILL,WIDTH,BASE+SILL]))
 brick(X,mid,PORCH-.054,WIDTH,HEAD-SILL,.108,SASH)
 for s in BOTH:
  var leaf=X+s*.421
  brick(X+s*.936,mid,-.415,.14,HEAD,.663,TRIM)
  brick(leaf,1.352,-.657,.806,2.38,.074,OAK)
  for y in [.512,1.63]:
   var h=.446 if y<1. else 1.367
   brick(leaf,y,-.619,.641,h,.065,SASH)
   if y<1.:brick(leaf,y,-.58,.556,h-.086,.058,BLOCK)
   else:
    glazing(leaf,BASE+y,-.558,.573,h-.077)
    for j in 5:brick(leaf+(j-2)*.108,y,-.504,.024,1.294,.037,RAIL)
    for v in BOTH:brick(leaf,y+v*.419,-.501,.59,.041,.046,RAIL)
  brick(leaf,.223,-.594,.793,.131,.069,BRASS)
  pipe(Vector3(X+s*.102,1.073,-.503),Vector3(X+s*.102,1.306,-.503),.025,BRASS)
  var x=X+s*1.253
  brick(x,2.448,-.253,.437,4.963,.603,COURSE)
  brick(x,.363,-.195,.584,1.57,.733,BLOCK)
  for j in 8:brick(x,1.349+.413*j,.031,.467,.389,.136,TRIM)
  brick(x,4.668,-.168,.637,.213,.751,TRIM)
  brick(x,4.83,-.162,.727,.118,.89,BLOCK)
  brick(x,4.063,.178,.239,1.06,.412,TRIM)
  pipe(Vector3(x,3.54,.087),Vector3(x,4.857,.473),.116,COURSE)
 brick(X,3.611,-.246,2.429,.297,.449,TRIM)
 glazing(X,BASE+2.996,-.611,1.644,.778)
 for j in 5:brick(X+(j-2)*.294,2.999,-.555,.049,.808,.133,SASH)
 brick(X,2.546,-.554,1.766,.124,.174,OAK)
 brick(X,3.389,-.531,1.761,.111,.166,OAK)
 brick(X,-.041,-.209,2.097,.19,1.02,RISER)
 brick(X,.095,-.162,2.151,.09,.989,TRIM)
 d.barrier(pt(X,BASE+.006,-.19),Vector3(2.097,.268,1.04)).rotation.y=yaw
 brick(X-1.257,2.157,.134,.303,.269,.092,Color("263857"))
 kana_label("20",X-1.257,BASE+2.16,.204,.003,WHITE)
 brick(X+1.246,1.489,.149,.174,.329,.092,RAIL)
 for j in 5:brick(X+1.246,1.421+j*.032,.21,.122,.016,.027,BRASS)

func round_balcony():
 brick(11.195,4.906,.062,3.71,.222,1.042,TRIM)
 brick(11.195,4.806,.08,3.655,.083,1.003,BLOCK)
 var edge=[Vector2(9.411,FACE),Vector2(9.411,.49),Vector2(10.084,.49)]
 var top=BASE+5.03
 var c=pt(11.11,top,.19)
 var down=Vector3.DOWN*.227
 var shell=m.layer(GEO.PAINT)
 for j in 33:
  var a=PI*j/32.
  var u=-cos(a)
  var v=sin(a)
  if j>0:
   var b=a-PI/32.
   var left=pt(11.11-1.13*cos(b),top,.19+1.13*sin(b))
   var right=pt(11.11+1.13*u,top,.19+1.13*v)
   var outside=(left.lerp(right,.5)-c).normalized()
   shell.quad(c,left,right,c,Vector3.UP,RISER)
   shell.quad(c+down,left+down,right+down,c+down,Vector3.DOWN,SOFFIT)
   shell.quad(left,right,right+down,left+down,outside,TRIM)
  if j>=3 and j<=29:edge.append(Vector2(11.11+1.07*u,.19+1.07*v))
 edge.append_array([Vector2(12.136,.49),Vector2(12.976,.49),Vector2(12.976,FACE)])
 railing(edge,5.032,.842)
 for x in [9.58,12.814]:
  brick(x,4.239,.046,.183,1.103,.324,BLOCK)
  pipe(Vector3(x,3.81,.131),Vector3(x,4.791,.476),.071,SHADE)

func railing(path,y,h):
 for j in range(1,path.size()):
  var a=path[j-1]
  var b=path[j]
  var count=ceili(a.distance_to(b)/.127)
  if count<1:continue
  for level in [.081,h-.156,h]:
   pipe(Vector3(a.x,y+level,a.y),Vector3(b.x,y+level,b.y),.027 if level==h else .018,RAIL)
  for k in count:
   var v=a.lerp(b,float(k)/count)
   brick(v.x,y+h*.5-.019,v.y,.025,h+.038,.025,RAIL)
   if j%3==0 or k%2==1:brick(v.x,y+h-.081,v.y,.052,.054,.052,RAIL)
 var last=path[-1]
 brick(last.x,y+h*.5-.019,last.y,.033,h+.038,.033,RAIL)

# The ridge of the clay-red sheet stops about 0.5 m below no. 18.
# Keep the surveyed hips and extend the eaves to the ALS intersections.
static func roof_polygons(polygons):
 var axis20=Vector3(-22.02,0.,8.13).normalized()
 var n=axis20.cross(Vector3.UP)
 var origin=Vector3(-391.81,0.,61.11)
 for layer in [22,23,24]:
  var points=[]
  for edge in [[[.45,9.99],[5.86,15.85],[6.03,22.64],[6.4,22.64],[6.655,30.68],[1.33,30.79],[.97,21.77]],
    [[23.54,6.64],[23.61,14.2],[18.7,14.2],[18.7,15.1],[13.8,15.1],[13.8,15.85],[5.86,15.85],[.45,9.99],[.3,6.83]],
    [[.3,6.83],[-.016,-.60],[23.477,-.84],[23.54,6.64]]][layer-22]:
   var s=edge[0]
   var t=edge[1]
   var u=origin+axis20*s-n*t
   var h=213.547+.00316*s+.55562*t
   if layer==22:h=215.697-.63568*s+.01491*t
   if layer==23:h=221.316-.00745*s-.57338*t
   if t==9.99:h=215.554
   if s==5.86:h=212.203
   if t==6.64:h=217.338
   if t==6.83:h=217.349
   points.append([u.x,u.z,h-202.60])
  polygons[layer][1]=points

func roof20():
 for row in [[-390.60,67.93,1.56,.74,218.77],[-394.47,69.26,1.38,.64,218.73],
             [-398.26,70.64,1.36,.75,218.72],[-405.49,73.33,1.67,.82,218.72],
             [-410.55,75.11,1.83,1.05,218.68],[-404.98,75.56,1.89,1.,217.56],
             [-396.15,77.09,.92,1.72,215.13],[-391.60,75.49,.86,1.13,215.13],[-383.83,87.2,.83,1.46,216.66]]:
  var offset=Vector3(row[0],0.,row[1])-start
  var x=axis.dot(offset)
  var z=normal.dot(offset)
  var h=row[4]-203.08
  var w=row[2]
  var b=row[3]
  brick(x,h-1.762,z,w-.114,3.221,b-.093,COURSE)
  brick(x,h-.087,z,w,.171,b,SHADE)
  brick(x,h-.222,z,w-.061,.091,b-.04,BLOCK)
  for i in ceili(maxf(w,b)/.443):
   var u=(i+.5)/ceilf(maxf(w,b)/.443)-.5
   brick(x+(u*w if w>b else 0.),h,z+(u*b if b>w else 0.),.211,.035,.224,RAIL)
 pipe(Vector3(.295,14.239,-6.83),Vector3(23.54,14.236,-6.64),.106,ZINC)
 for x in [1.73,5.94,9.74,17.42,22.647]:
  brick(x,10.228,.295,.073,.064,.576,ZINC)

 # Gutters return at the two offsets in the rear roof edge. The branch
 # above the narrow wing drains independently towards the courtyard.
 for run in [[[23.62,9.824,-14.242],[18.663,9.856,-14.242],[18.663,9.341,-15.155],
              [13.768,9.38,-15.155],[13.768,8.951,-15.891],[5.90,9.018,-15.891],[6.077,9.032,-22.692]],
             [[6.443,8.821,-22.64],[6.7,8.777,-30.68]]]:
  for j in range(1,run.size()):
   var a=run[j-1]
   var b=run[j]
   pipe(Vector3(a[0],a[1],a[2]),Vector3(b[0],b[1],b[2]),.081,ZINC)

func garden20():
 # Pier faces delimit the documented 4.14 m break. The open gate is
 # an interpretation, not a claim about the current access policy.
 for run in [[.17,9.94],[14.09,23.681]]:
  var x=(run[0]+run[1])*.5
  var w=run[1]-run[0]
  brick(x,-.503,10.223,w,1.816,.39,SHADE)
  brick(x,.402,10.223,w+.017,.119,.473,COURSE)
  d.barrier(pt(x,BASE-.246,10.223),Vector3(w,2.284,.398)).rotation.y=yaw
  for i in ceili(w/2.5)+1:
   var u=lerpf(run[0]+.13,run[1]-.13,i/ceilf(w/2.5))
   brick(u,.49,10.224,.261,1.934,.415,BLOCK)
   brick(u,1.463,10.224,.315,.094,.468,TRIM)
  for y in [.576,1.302]:brick(x,y,10.223,w,.043,.049,RAIL)
  for j in ceili(w/.142):
   brick(run[0]+(j+.5)*w/ceilf(w/.142),.928,10.223,.022,.956,.023,RAIL)
  for j in ceili(w/.692):
   var u=run[0]+(j+.5)*w/ceilf(w/.692)
   for k in 3:brick(u,.226-.271*k,10.427,w/ceilf(w/.692)-.014,.261,.048,Color("947c6a").lightened(.089*cos(j*2.7+k)))
 # Place the stepped junction over the return at no. 18.
 brick(.006,-.328,10.101,.433,2.003,.596,BLOCK)
 brick(.006,.711,10.101,.504,.116,.681,TRIM)
 brick(-.139,1.139,10.104,.087,.885,.098,RAIL)
 for y in [.863,1.337]:
  pipe(Vector3(-.442,y,10.073),Vector3(-.139,y,10.104),.023,RAIL)
  pipe(Vector3(-.139,y,10.104),Vector3(.302,y,10.223),.023,RAIL)
 d.barrier(pt(.006,BASE-.31,10.101),Vector3(.456,2.109,.595)).rotation.y=yaw
 plants.seed=1037212963
 for tree in [[1.58,2.49,.79,208.74,"36543a"],[2.65,4.4,.85,211.64,"7c8e36"],
              [4.34,5.52,1.52,213.22,"455a3f"],[7.93,2.8,1.239,211.44,"576f68"],
              [7.68,5.41,1.114,210.83,"4b6446"],[13.46,2.29,1.088,210.47,"778735"],
              [18.8,3.58,1.74,215.57,"495a42"],[15.92,7.47,2.583,215.45,"435533"],
              [5.42,8.14,2.677,212.68,"354930"],[20.69,6.51,1.443,209.63,"324736"]]:
  evergreen(tree)
 var left=Vector3(-391.65,0.,61.101)
 var right=Vector3(-394.878,0.,51.504)
 var edge=left.direction_to(right)
 var basis=Basis(Vector3.UP,atan2(-edge.z,edge.x))
 var mid=(left+right)*.5
 var length0=left.distance_to(right)
 var volume=Vector3(length0,2.023,.425)
 m.box(mid+Vector3.UP*(BASE-.343),volume,BLOCK,GEO.PAINT,0.,basis)
 m.box(mid+Vector3.UP*(BASE+.698),Vector3(length0,.133,.508),TRIM,GEO.PAINT,0.,basis)
 d.barrier(mid+Vector3.UP*(BASE-.224),Vector3(length0,2.471,.425)).basis=basis
 for y in [.889,1.535]:
  m.box(mid+Vector3.UP*(BASE+y),Vector3(length0,.043,.038),RAIL,1,0.,basis)
 for k in 73:
  m.box(left.lerp(right,(k+.5)/73.)+Vector3.UP*(BASE+1.161),Vector3(.027,.823,.024),RAIL,1,0.,basis)

# Each tier shares one layer and is culled with the other needles.
func evergreen(r):
 var base=pt(r[0],0.,r[1])
 base.y=WALK.floor_sample(d,base)-.146
 var h=r[3]-214.846-base.y
 var width=r[2]
 var tone=Color(r[4])
 var trunk=d.barrier(base+Vector3.UP*(h*.31),Vector3(.295,h*.68,.295))
 trunk.rotation.y=yaw
 m.tube(base,base+Vector3.UP*h*.91,.118,WOOD,1,8)
 var group=m.group
 m.group="Needles"
 var face=m.layer(1)
 for j in 22:
  var t=j/22.
  var core=base+Vector3.UP*(.83+t*(h-.89))
  var radius=width*pow(1.-t,.673)*plants.randf_range(.79,1.064)
  var tip=core+Vector3.UP*minf(h*.152,h-(core.y-base.y))
  for k in 13:
   var dir=Vector3.FORWARD.rotated(Vector3.UP,k*TAU/13.+j*2.391)
   var edge=dir.cross(Vector3.UP)
   var end=core+dir*radius*plants.randf_range(.823,1.133)-Vector3.UP*radius*plants.randf_range(.04,.391)
   if end.y<BASE+1.73 and r[1]>7.:
    end-=normal*maxf(0.,(end-start).dot(normal)-9.21)
   var half=edge*radius*.281
   var tint=tone.lightened(plants.randf_range(.018,.158))
   face.quad(tip,end-half,end+half,tip,dir,tint)
   face.quad(core,end+half,end-half,core,Vector3.DOWN,tint.darkened(.27))
   for i in 4:
    var pivot=tip.lerp(end,plants.randf_range(.291,.859))
    var branch=pivot+dir*radius*.256+edge*radius*plants.randf_range(-.204,.204)-Vector3.UP*radius*.199
    var u=half*.453
    var v=Vector3.UP*radius*.146
    face.quad(pivot+v,pivot-u,branch,pivot+u,dir,tint.lightened(.064))
    face.quad(pivot-v,pivot+u,branch,pivot-u,Vector3.DOWN,tint.darkened(.123))
   for side in BOTH:
    var a=tip.lerp(end,.398)+side*half*.52
    var b=end+side*half*.78+Vector3.DOWN*radius*.096
    face.quad(a-half*.38,a+half*.375,b+half*.092,b-half*.091,dir,tint.darkened(.094))
 m.group=group

func rear20():
 plane(-408.59,81.46,-403.91,79.75)
 window(2.211,1.846,1.243,2.216,.024,false,false,false)
 window(2.446,5.914,1.284,2.162,.024,true,false,false)
 rear_trim(9.759,.948,9.663)
 plane(-403.59,80.62,-390.63,75.90)
 for x in [1.874,4.217,10.547,12.36]:
  window(x,1.871,1.244,2.278,.018,false,false,false)
 # A single ground return in the older survey suggests an opening.
 # Keep this service leaf closed. It is not a second player spawn.
 back_door()
 for x in [1.874,5.674,8.611,11.67]:
  var door=x in [5.674,11.67]
  window(x,5.037 if door else 5.94,1.378 if door else 1.233,3.02 if door else 2.117,.02,true,door,false)
 brick(8.375,4.937,.636,7.95,.206,1.294,RISER)
 brick(8.375,4.864,1.267,8.02,.148,.128,TRIM)
 railing([Vector2(4.466,.023),Vector2(4.466,1.189),Vector2(12.298,1.189),Vector2(12.298,.023)],5.04,.917)
 for x in [5.164,6.273,9.217,11.478]:
  pipe(Vector3(x,3.966,-.036),Vector3(x,4.853,1.022),.081,RAIL)
  brick(x,4.754,.593,.171,.139,1.16,BLOCK)
 rear_trim(9.763,.91,9.218)
 plane(-389.81,78.46,-387.81,84.30)
 for x in [1.476,4.273]:
  for y in [1.779,5.867]:window(span-x,y,1.193,2.177,.036,y>5.,false,false)
 rear_trim(10.043,1.782,8.925)
 plane(-389.43,84.85,-387.01,91.90)
 for x in [1.817,5.356]:
  for y in [1.527,5.44]:window(span-x,y,1.239,2.112,.032,y>5.,false,false)
 rear_trim(8.992,.468,8.661)

func back_door():
 var x=7.51
 var sill=.412
 var h=2.651
 var p=pt(x,BASE+sill+h*.5,.249)
 var stop=d.barrier(p-normal*.124,Vector3(1.412,h,.248))
 stop.rotation.y=yaw
 stop.name="DF7D_Court"
 d.entrance_points[key].append([p,normal,axis,h])
 brick(x,sill+h*.5,.057,1.653,h+.147,.186,TRIM)
 brick(x,sill+h*.5,.174,1.412,h,.144,SASH)
 for s in BOTH:
  var leaf=x+.337*s
  brick(leaf,sill+.54,.257,.577,.914,.063,OAK)
  glazing(leaf,BASE+sill+1.819,.263,.559,1.437)
  brick(leaf,sill+2.061,.303,.567,.058,.094,SASH)
  brick(leaf,sill+1.811,.324,.039,1.435,.053,SASH)
  brick(x+.086*s,sill+1.021,.303,.041,.203,.093,BRASS)
 var center=pt(x,BASE+sill-.139,.441)
 d.barrier(center,Vector3(1.674,.278,.882)).rotation.y=yaw
 brick(x,sill-.139,.441,1.674,.278,.882,RISER)
 brick(x,sill-.035,.86,1.698,.074,.114,COURSE)

func rear_trim(h,reach,lip):
 brick(span*.5,.204,.044,span,1.721,.125,BLOCK)
 for y in [1.119,4.962,h-.253]:brick(span*.5,y,.068,span,.129,.174,COURSE)
 var start_y=WALK.floor_sample(d,pt(.293,0.,.291))-BASE
 pipe(Vector3(.293,start_y+.044,.392),Vector3(.293,start_y+.18,.187),.066,ZINC)
 pipe(Vector3(.293,start_y+.18,.187),Vector3(.293,lip-.368,.187),.063,ZINC)
 pipe(Vector3(.293,lip-.368,.187),Vector3(.293,lip,reach),.064,ZINC)
 for i in 5:
  var y=lerpf(start_y+.479,lip-.634,i*.25)
  brick(.293,y,.093,.092,.057,.237,SHADE)
  pipe(Vector3(.293,y-.034,.187),Vector3(.293,y+.034,.187),.075,ZINC)
 brick(.293,lip+.047,reach,.148,.179,.164,ZINC)
