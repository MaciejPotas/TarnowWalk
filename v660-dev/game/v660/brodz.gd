extends "res://v660/north.gd"

# Brodzińskiego 6. Survey horizon (GUGiK 1263, 289CB8DD).
# Local coordinates retain the 4 and 5 eave points of the two shed roofs.
# The historical survey base for D72A is 213.55, DDC1 is 213.61.
# Grade in this scene is 4 to 6 m higher. No archived photo was found
# for openings on the service court, so they remain approximations.
const PORT=[
 [177.44,-372.35,4.74],[176.41,-351.38,4.76],
 [181.35,-351.14,5.65],[182.38,-372.11,5.62]]
const HUT=[
 [191.55,-385.25,6.31],[188.43,-385.48,7.80],
 [187.73,-376.88,7.83],[193.47,-376.92,5.11],[194.03,-385.08,5.13]]
const DOOR=Color("635e50")
const MOSS=Color("4e6059")
const FACIA=Color("b8b2a1")
const ZINC=Color("687675")
const STONE=Color("716756")
const BOND=Color("bd9872")
const FRAME=Color("dcd5c6")
const SPALL=Color("867263")

func install(district,rows):
 d=district
 rng.seed=1263191
 var ids=[]
 for row in rows:
  if row[0] not in ["D72A","DDC1"] or d.has_node("Lot_"+row[0]):continue
  var ring=PORT if row[0]=="DDC1" else HUT
  if ring.size()!=row[1].size():continue
  var seated=true
  for i in ring.size():
   var pt0=row[1][i]
   var xy=ring[i]
   if Vector2(pt0[0]-xy[0],pt0[1]-xy[1]).length()>.008:seated=false
  if not seated:continue
  ids.append([[row[0]],[["Roof",ring]]])
 if ids.is_empty():return
 preload("res://v660/rebase.gd").trim(d,ids)
 for pack in ids:
  var key=pack[0][0]
  var ring=pack[1][0][1]
  build_wing(key,ring)
 var nodes=m.bake()
 for group in nodes:
  var mesh=MeshInstance3D.new()
  mesh.mesh=nodes[group]
  mesh.name=group
  d.add_child(mesh)

# The back of the old gym and the narrow service wing share the same
# line at x181..182. The service wing owns the lower party wall.
func build_wing(key,ring):
 var workshop=key=="DDC1"
 var datum=d.height(179.39,-361.74) if workshop else d.height(191.04,-381.92)
 var faces=PackedVector3Array()
 var shell=SurfaceTool.new()
 shell.begin(Mesh.PRIMITIVE_TRIANGLES)
 var centre=Vector3.ZERO
 var upper=[]
 var bottom=INF
 for q in ring:
  var h=d.height(q[0],q[1])
  bottom=minf(bottom,h-.63)
  var p=Vector3(q[0],datum+q[2],q[1])
  upper.append(p)
  centre+=p/float(ring.size())
 m.group="Shed_"+key
 for i in ring.size():
  var a=upper[i]
  var b=upper[(i+1)%ring.size()]
  # Roof tessellated radially to retain the extra point on the small
  # northern gable. No image impostors or duplicate overhead surfaces.
  var flip=(b-centre).cross(a-centre).y<0.
  for p in [centre,(b if flip else a),(a if flip else b)]:
   shell.set_uv(Vector2(p.x,p.z)*.274)
   shell.add_vertex(p)
  var p0=Vector3(a.x,bottom,a.z)
  var p1=Vector3(b.x,bottom,b.z)
  faces.append_array(PackedVector3Array([p0,p1,b,p0,b,a]))
  var dir=p0.direction_to(p1)
  var normal=Vector3(-dir.z,0.,dir.x)
  L=p0.distance_to(p1)
  var yaw=atan2(-dir.z,dir.x)
  f=Transform3D(Basis(Vector3.UP,yaw),Vector3(a.x,0.,a.z))
  var plaster=Color("e5c27b") if workshop else Color("b8866d")
  m.layer(1).quad(p0,p1,b,a,normal,plaster)
  var foot=maxf(d.height(a.x,a.z),d.height(b.x,b.z))
  # Follow the same measured sloped row on all sides. Keep the lintel clear.
  var frame_top=minf(a.y,b.y)
  var stone_base=foot+.304
  var shoulder=.018
  if workshop and i==2:
   gable(frame_top)
   shoulder=-.146
  var over=normal*shoulder
  var up=Vector3.UP
  m.layer(1).quad(a+over,b+over,b+over-up*.195,a+over-up*.195,normal,ZINC)
  m.tube(a+up*.012+over,b+up*.012+over,.062,ZINC,2,8)
  m.tube(a-up*.199+over,b-up*.199+over,.054,FRAME,1,7)
  if workshop and i==2:continue
  # All coordinates for hatches, downpipes and reveals are now in
  # the individual wall plane. Thresholds sample terrain at each bay.
  var courses=ceili((stone_base-bottom)/.316)
  var course=(stone_base-bottom)/courses
  var n=ceili(L/.81)
  for j in courses:
   for k in n+1:
    var x0=clampf((k-.45*(j%2))*L/n,.0,L)
    var x1=clampf((k+1.-.45*(j%2))*L/n,.0,L)
    if x1-x0<.04:continue
    box((x0+x1)*.5,bottom+course*(j+.5),.012,x1-x0-.014,course-.017,.059,STONE.lightened(rng.randf_range(.04,.152)))
  box(L*.5,stone_base+.042,.048,L+.026,.081,.149,FACIA)
  # Mineral streaks beneath the eave and beside the downpipe.
  for k in ceili(7.*L):
   var x=rng.randf_range(.086,L-.086)
   var h=rng.randf_range(.044,.54)
   box(x,lerpf(a.y,b.y,x/L)-.221-h*.5,.007,rng.randf_range(.009,.036),h,.009,plaster.darkened(rng.randf_range(.033,.187)))
  if workshop:
   if i==0:
    # Western elevation beside the pitch in photo F138.
    shutter(L*.435,1.642,2.731,DOOR,false)
    box(L*.435,frame_top-.871,.108,.381,.237,.106,FACIA)
    for k in 3:box(L*.435,frame_top-.932+.065*k,.164,.241,.021,.027,STONE)
    gutter(a,b)
   elif i==1:
    shutter(L*.5,2.894,3.376,MOSS,true)
   elif i==3:
    louvers(L*.5,frame_top-1.439,2.795,1.158)
    utility_box(1.34,1.)
  else:
   if i==0 or i==4:
    box(L*.5,frame_top-.854,.061,L-.175,.091,.133,BOND)
    louvers(L*.5,frame_top-1.721,L-.759,1.018)
    if i==0:utility_box(L*.56,.639)
   elif i==1:
    for j in 3:
     var x=(j+.5)*L/3.
     lights(x,frame_top-1.591,1.454,1.196,false)
     if j==0:shutter(x,1.477,2.61,Color("664737"),false)
     else:lights(x,stone_base+2.037,1.422,1.616,true)
    box(L*.5,frame_top-3.056,.058,L,.173,.188,BOND)
   elif i==2:
    shutter(L*.5,2.639,3.283,SLATE,true)
    louvers(L*.25,frame_top-.936,1.402,.711)
   elif i==3:
    gutter(a,b)
    lights(L*.258,frame_top-1.86,1.962,1.398,true)
    lights(L*.72,frame_top-1.86,2.033,1.398,true)
    utility_box(L*.494,.934)
 shell.generate_normals()
 var roof=MeshInstance3D.new()
 roof.name="Pitch"
 roof.mesh=shell.commit()
 roof.mesh.surface_set_material(0,d.roof_material("817970" if workshop else "865a4f"))
 var body=StaticBody3D.new()
 body.name="Lot_"+key
 var shape=CollisionShape3D.new()
 shape.shape=ConcavePolygonShape3D.new()
 shape.shape.set_faces(faces)
 shape.shape.backface_collision=true
 d.add_child(body)
 body.add_child(shape)
 body.add_child(roof)
 # Standing seam ribs on the sheet roofs follow their measured pitch.
 var high0=upper[3] if workshop else upper[1]
 var high1=upper[2]
 var low0=upper[0] if workshop else upper[4]
 var low1=upper[1] if workshop else upper[3]
 var count=ceili(high0.distance_to(high1)/.611)
 for i in range(1,count):
  var t=i/float(count)
  m.tube(high0.lerp(high1,t)+Vector3.UP*.021,low0.lerp(low1,t)+Vector3.UP*.021,.022,ZINC,2,6,false)
 if workshop:
  var vent=upper[3].lerp(upper[2],.371)-Vector3(.746,.106,.0)
  m.box(vent,Vector3(.781,1.691,.591),STONE)
  m.box(vent+Vector3.UP*.814,Vector3(.912,.163,.712),FACIA)
  for sign0 in S:
   var p=vent+Vector3(sign0*.222,.92,.0)
   m.tube(p,p+Vector3.UP*.274,.141,ZINC,2,12)
 print("TW_BRODZ ",key," grade=",datum," eaves=",upper," collider=",faces.size()/6)

func grade(x):
 var p=pt(x,.0,.346)
 return preload("res://v660/promenade.gd").floor_sample(d,p)

func gable(y):
 # High-side lights of the neighboring gym sit wholly above the lean-to.
 for i in 7:
  var x=L*(i+.5)/7.
  lights(x,y+1.395,1.927,1.453,false)
 box(L*.5,y+.323,-.023,L,.181,.279,FRAME)
 box(L*.5,y+.128,.016,L,.144,.223,ZINC,2)

func lights(x,y,w,h,guard):
 window(x,y,.067,w,h,FACIA,false)
 box(x,y,.24,w-.059,.057,.044,FRAME)
 for side in S:box(x+side*w*.251,y,.247,.048,h,.046,FRAME)
 box(x,y-h*.51,.234,w+.228,.107,.323,ZINC,2)
 if guard:
  for i in 9:
   box(x+w*(i-4.)/9.,y,.293,.023,h+.066,.029,IRON,2)
  for s in S:box(x,y+h*.337*s,.284,w+.102,.032,.044,IRON,2)
 else:
  box(x,y,.232,.057,h,.059,FRAME)

func shutter(x,w,h,col,large):
 var floor0=grade(x)
 var y=floor0+h*.5
 box(x,y,.098,w+.229,h+.27,.207,FACIA)
 box(x,y,.211,w+.056,h+.05,.053,IRON)
 for s in S:
  var x0=x+s*(w*.25+.012)
  var leaf=w*.5-.043
  box(x0,y,.251,leaf,h-.05,.054,col,2)
  var strips=ceili(leaf/.12)
  for j in strips:
   var u=x0+leaf*((j+.5)/strips-.5)
   box(u,y,.314,.031,h-.14,.044,col.lightened(.053),2)
  for k in 3:
   var y0=floor0+h*(.12+k*.38)
   box(x0,y0,.332,leaf,.063,.065,col.darkened(.21),2)
   box(x0+s*leaf*.356,y0,.378,.21,.049,.043,IRON,2)
   dot(x0+s*leaf*.279,y0,.407,.013,FACIA)
  if large:
   box(x0,y+h*.209,.37,leaf*.728,.472,.062,IRON)
   box(x0,y+h*.209,.403,leaf*.63,.385,.033,SLATE)
   for j in 3:box(x0+leaf*.224*(j-1),y+h*.209,.429,.026,.419,.038,ZINC,2)
  box(x+s*.103,floor0+1.091,.403,.043,.308,.067,GILD,2)
 box(x,floor0+.009,.311,w+.192,.142,.543,STONE)
 box(x,floor0+h+.147,.278,w+.305,.127,.533,ZINC)
 if large:
  box(x,y+h*.5+.414,.183,.81,.213,.25,IRON)
  d.box(pt(x,y+h*.5+.417,.324),Vector3(.704,.109,.081),d.lit,f.basis.get_euler().y)

func louvers(x,y,w,h):
 box(x,y,.097,w,h,.143,FACIA)
 box(x,y,.184,w-.113,h-.113,.133,IRON)
 for i in 11:
  var u=y+(i-5)*(h-.136)/11.
  box(x,u,.249,w-.145,(h-.207)/15.,.11,ZINC,2)
 for sign0 in S:
  box(x+w*sign0*.364,y,.291,.033,h-.133,.065,SLATE,2)

func gutter(a,b):
 var gutter0=a+f.basis.z*.142-Vector3.UP*.122
 var gutter1=b+f.basis.z*.142-Vector3.UP*.122
 m.tube(gutter0,gutter1,.116,ZINC,2,12)
 for x in [.255,L-.255]:
  var y=grade(x)
  var top=lerpf(a.y,b.y,x/L)-.119
  beam(Vector3(x,y+.159,.149),Vector3(x,top,.149),.081,ZINC,2,12)
  beam(Vector3(x,y+.184,.149),Vector3(x,y+.064,.312),.083,IRON,2,12)
  for k in 4:
   box(x,lerpf(y+.262,top-.291,k/3.),.167,.215,.062,.197,IRON,2)

func utility_box(x,w):
 var y=grade(x)+1.227
 box(x,y,.203,w,1.084,.326,ZINC)
 box(x,y,.39,w-.059,.981,.054,FRAME)
 for j in 5:box(x,y+.223+.034*j,.428,w*.653,.022,.034,SLATE)
 for i in 2:
  var u=x+(i-.5)*w*.411
  beam(Vector3(u,y-.545,.113),Vector3(u,y-1.345,.113),.041,IRON,2,9)
 box(x,y-.182,.438,.215,.17,.028,OCHRE)
 beam(Vector3(x+.034,y-.126,.465),Vector3(x-.019,y-.188,.465),.014,IRON,2,6)
 beam(Vector3(x-.019,y-.188,.465),Vector3(x+.039,y-.179,.465),.012,IRON,2,6)
 beam(Vector3(x+.039,y-.179,.465),Vector3(x-.021,y-.236,.465),.014,IRON,2,6)

