extends "res://v660/east.gd"

# CityGML roof planes and exterior walls cut along the old returns.
# Window spacing, joinery and plaster finishes remain visual estimates.
const WING_DATA="res://v660/market_wings.json"
const BAYS={"E154":{1:[4,3],2:[1,3],10:[3,1]},"DDB4":{2:[4,2],3:[4,2],6:[2,2],7:[3,2]},"D7CC":{0:[2,4]}}

func build_wings(district,only_lot=""):
 d=district
 rng.seed=1415660
 var data=JSON.parse_string(FileAccess.get_file_as_string(WING_DATA))
 var totals={}
 for key in ["E154","DDB4","D7CC"]:
  if only_lot!="" and only_lot!=key:continue
  var wing=data.wings[key]
  address={"E154":14,"DDB4":15,"D7CC":19}[key]
  m.group="Courtyard_"+key
  grades[m.group]=wing.level
  var rendered=SurfaceTool.new()
  rendered.begin(Mesh.PRIMITIVE_TRIANGLES)
  var roof=SurfaceTool.new()
  roof.begin(Mesh.PRIMITIVE_TRIANGLES)
  var contacts=PackedVector3Array()
  var coverage=0.
  var panels=0
  var wall_edges=[]
  var openings=0
  for polygon in wing.roofs:
   var flat=PackedVector2Array()
   var vertices=PackedVector3Array()
   for v in polygon:
    flat.append(Vector2(v[0],v[1]))
    vertices.append(Vector3(v[0],v[2],v[1]))
   var indices=Geometry2D.triangulate_polygon(flat)
   if indices.is_empty():
    push_error("Invalid market roof "+key)
    return
   for k in range(0,indices.size(),3):
    var a=vertices[indices[k]]
    var b=vertices[indices[k+1]]
    var c=vertices[indices[k+2]]
    var n=(b-a).cross(c-a)
    coverage+=absf(n.y)*.5
    for v in ([a,b,c] if n.y<0. else [a,c,b]):roof.add_vertex(v)
  for panel in wing.walls:
   var edge=-1 if panel[0]==null else int(panel[0])
   var ring=panel[1]
   var a=Vector3(ring[0][0],0.,ring[0][1])
   var b=Vector3(ring[1][0],0.,ring[1][1])
   var axis=(b-a).normalized()
   var out=Vector3(-axis.z,0.,axis.x)
   var side=PackedVector2Array()
   var points=PackedVector3Array()
   var shared=(key=="E154" and edge in [0,3,11]) or (key=="DDB4" and edge==0) or (key=="D7CC" and edge in [1,2,4,20,21])
   var pigment=Color("dfd5ba") if key=="E154" else Color("d4b8a0")
   if key=="DDB4" and edge==3:pigment=Color("b1503e")
   if key=="DDB4" and edge==2:pigment=Color("a15a44")
   if key=="D7CC":pigment=Color("dcc5b2")
   if edge==-1:pigment=pigment.darkened(.074)
   for v in ring:
    var p=Vector3(v[0],v[2],v[1])
    if edge>=0 and absf(p.y-wing.level)<.001:
     p.y=minf(wing.level-1.6,d.height(p.x,p.z)-.76)
    side.append(Vector2((p-a).dot(axis),p.y))
    points.append(p)
   var indices=Geometry2D.triangulate_polygon(side)
   if indices.is_empty():
    push_error("Invalid market return "+key+" "+str(edge))
    return
   for k in range(0,indices.size(),3):
    var p=points[indices[k]]
    var q=points[indices[k+1]]
    var r=points[indices[k+2]]
    var n=(q-p).cross(r-p)
    for v in ([p,q,r] if n.dot(out)<0. else [p,r,q]):
     rendered.set_color(pigment)
     rendered.add_vertex(v-out*.028 if shared else v)
     if not shared and edge>=0:contacts.append(v)
   panels+=1
   if not shared and edge>=0:wall_edges.append(edge)
   if not BAYS[key].has(edge):continue
   L=a.distance_to(b)
   f=Transform3D(Basis(Vector3.UP,atan2(-axis.z,axis.x)),a+Vector3.UP*wing.level)
   var bays=BAYS[key][edge]
   if key=="D7CC":openings+=kapitulna()
   elif key=="DDB4" and edge==3:openings+=stara_wall()
   else:openings+=fit_return(key,edge,bays[0],bays[1])
  var body=StaticBody3D.new()
  body.name="MarketWing_"+key
  d.add_child(body)
  var shape=ConcavePolygonShape3D.new()
  shape.backface_collision=true
  shape.set_faces(contacts)
  var collision=CollisionShape3D.new()
  collision.shape=shape
  body.add_child(collision)
  var shell=MeshInstance3D.new()
  shell.name="Survey"
  rendered.generate_normals()
  roof.generate_normals()
  shell.mesh=rendered.commit()
  roof.commit(shell.mesh)
  shell.mesh.surface_set_material(0,mineral(wing.level))
  shell.mesh.surface_set_material(1,d.roof_material("825a4b" if key=="E154" else "974e3c"))
  body.add_child(shell)
  totals[key]={"coverage":coverage,"roof_planes":wing.roofs.size(),"wall_panels":panels,"openings":openings,"edges":wall_edges}
 if only_lot in ["","DDB4"]:stara_lane()
 install_fronts()
 print("TW660 market wings ",JSON.stringify(totals))

# OSM 213811951 labels the north end of D7CC as Kapitulna 13.
# No. 19 has its own existing entrance and an inner court in museum.gd.
func kapitulna():
 var oak=Color("55423a")
 var street=preload("res://v660/promenade.gd")
 var sill=street.floor_sample(d,pt(L*.25,0.,.62))-f.origin.y
 box(L*.5,sill+.056,.041,L,1.142,.104,ROCK)
 box(L*.5,sill+.624,.092,L,.096,.167,LIME)
 for i in 4:
  var y=sill+1.929+3.377*i
  for j in 2:
   var x=L*(.25+.5*j)
   if i==0 and j==0:
    door(x,sill-.022,.106,1.484,2.638,oak,false)
    step_band(x,sill+2.903,.198,1.987,LIME)
    signboard(x+1.212,sill+1.988,.156,.391,"13",.13,STOUT,IVORY)
    display_light(x,sill+2.598,.693,3.717,.96)
   else:
    sash(x,y,1.242,1.837,oak,3,true,.112)
    if i==0:grill(x,y-.898,.311,1.237,1.817)
    if i>0:
     box(x,y-1.337,.057,1.489,.364,.103,ROCK)
     box(x,y-1.337,.119,1.307,.223,.041,LIME)
  if i==0:step_band(L*.5,sill+3.39,.109,L,LIME)
 step_band(L*.5,14.894,.119,L,LIME)
 beam(Vector3(0.,15.046,.212),Vector3(L,15.046,.212),.083,SLATE,2)
 beam(Vector3(L-.169,sill,.206),Vector3(L-.169,15.046,.206),.072,SLATE,2)
 for j in 6:box(L-.169,sill+.443+2.377*j,.17,.186,.057,.219,IRON,2)
 return 8

# DDB4, Stara, northern corner seen from Zakatek Bibi Sary (2026).
func stara_entry(x,foot):
 var wood=Color("92462f")
 var nut=Color("ac6144")
 var height=2.276
 var top=foot+height
 var mid=foot+height*.5
 var wall=f
 f=f.translated_local(Vector3(0.,0.,-.157))
 box(x,mid+.194,.064,1.294,height+.469,.152,Color("552d24"),2)
 box(x,mid,.161,1.278,height,.086,wood,2)
 for s in [-1.,1.]:
  var cx=x+s*.305
  for j in 3:
   var y=foot+.409+j*.727
   box(cx,y,.212,.492,.589,.044,nut,2)
   box(cx,y,.239,.417,.505,.026,wood,2)
   box(cx,y,.251,.351,.447,.031,Color("8b4832"),2)
 box(x-.508,foot+1.098,.213,.043,.245,.153,IRON,2)
 box(x-.452,foot+1.126,.31,.152,.026,.067,ROCK,2)
 dot(x-.511,foot+1.626,.246,.032,GILD,.089,2)
 box(x,top+.229,.165,1.287,.379,.087,wood,2)
 box(x,top+.232,.209,1.155,.269,.029,Color("201e1c"),2)
 d.box(pt(x,top+.232,.232),Vector3(1.151,.266,.016),d.panes[0],f.basis.get_euler().y)
 f=wall
 box(x,foot-.137,.329,1.614,.274,.689,ROCK,2)
 box(x,foot-.027,.343,1.654,.054,.706,LIME,2)
 d.barrier(pt(x,foot-.137,.343),Vector3(1.654,.274,.706)).basis=f.basis
 d.barrier(pt(x,mid+.182,.013),Vector3(1.282,height+.389,.068)).basis=f.basis
 if d.measuring:print("TW_DDB4_STEP ",JSON.stringify([x,foot+f.origin.y]))
 var iron=Color("282521")
 var lamp_x=x+1.267
 var y=3.478
 box(lamp_x,y-.237,.244,.092,.524,.102,iron,2)
 beam(Vector3(lamp_x,y-.321,.229),Vector3(lamp_x,y,.616),.031,iron,2)
 box(lamp_x,y,.433,.056,.042,.547,iron,2)
 box(lamp_x,y,.627,.182,.036,.045,iron,2)
 for i in 12:
  var r=.106+.0096*i
  box(lamp_x,y+.16+i*.044,.627,2.*r,.045,2.*r,Color("c49f83"),3)
 for s in [-1.,1.]:
  box(lamp_x,y+.406+s*.28,.627,.403+s*.117,.058,.403+s*.117,iron,2)
  box(lamp_x+s*.071,y+.063,.627,.019,.152,.022,iron,2)
  for t in [-1.,1.]:
   beam(Vector3(lamp_x+s*.113,y+.13,.627+t*.113),Vector3(lamp_x+s*.221,y+.686,.627+t*.221),.018,iron,2)
   beam(Vector3(lamp_x+s*.22,y+.691,.627+t*.22),Vector3(lamp_x,y+.796,.627),.018,iron,2)
 dot(lamp_x,y+.805,.627,.047,iron,.073,2)
 box(lamp_x-.055,foot+.804,.236,.253,.511,.068,Color("983e38"),2)
 dot(lamp_x-.155,foot+.804,.278,.021,iron,.044,2)

func stara_wall():
 var threshold=preload("res://v660/promenade.gd")
 var gate=L*.825
 var low=threshold.floor_sample(d,pt(gate,0.,.717))-f.origin.y
 for dx in [-.58,.58]:low=maxf(low,threshold.floor_sample(d,pt(gate+dx,0.,.717))-f.origin.y)
 var stone=Color("c4b197")
 var edge=low+.381
 var paint=Color("c9624b")
 for pair in [[0.,gate-.642],[gate+.642,L]]:
  var width=pair[1]-pair[0]
  var x=(pair[0]+pair[1])*.5
  box(x,edge-.506,.118,width,1.012,.258,stone)
  box(x,edge,.153,width,.067,.267,ROCK)
  box(x,(edge+9.454)*.5,.098,width,9.454-edge,.223,paint)
  d.barrier(pt(x,2.127,.074),Vector3(width,6.99,.27)).basis=f.basis
 var head=low+2.807
 box(gate,(9.454+head)*.5,.098,1.284,9.454-head,.223,paint)
 stara_entry(gate,low+.111)
 var old=f
 f=f.translated_local(Vector3(0.,0.,.207))
 for band in [[4.034,.254,.123,ROCK],[4.171,.119,.262,LIME],[4.245,.074,.291,Color("85807b")],[3.869,.071,.168,IVORY],[9.354,.143,.213,ROCK],[9.461,.084,.311,LIME]]:
  box(.5*L,band[0],.065,L,band[1],band[2],band[3])
 for j in 4:
  var x=L*(j+.5)/4.
  if j==3:
   # Preserve the seeded panes on the remaining wings.
   rng.randf()
   continue
  else:
   sash(x,1.97,1.107,1.78,Color("503932"),3,true,.112)
   grill(x,1.089,.321,1.105,1.744)
 for j in 4:
  var x=L*(j+.5)/4.
  sash(x,6.331,1.193,1.977,Color("553a32"),2,true,.112)
  box(x,5.222,.123,1.621,.109,.264,LIME)
 var drain=L-.186
 var oxide=Color("8f4637")
 var bottom=threshold.floor_sample(d,pt(drain,0.,.316))-f.origin.y
 beam(Vector3(drain,bottom-.09,.161),Vector3(drain,9.562,.161),.076,oxide,2,12)
 for y in [.571,2.911,4.633,6.831,9.198]:
  box(drain,y,.069,.075,.051,.205,IRON,2)
  beam(Vector3(drain,y-.027,.161),Vector3(drain,y+.027,.161),.09,IRON,2,12)
 f=old
 return 8

# Western edge of Stara. Estimate the visible run only, leaving the
# northern courtyard accessible. The sign stands by the opposite wall.
func stara_lane():
 m.group="Stara_Lane"
 var start=Vector3(320.495,0.,-115.278)
 var dir=start.direction_to(Vector3(317.465,0.,-125.718))
 f=Transform3D(Basis(Vector3.UP,atan2(-dir.z,dir.x)),start)
 var iron=Color("302e30")
 var edge=Color("514748")
 var ground=preload("res://v660/promenade.gd").floor_sample(d,pt(2.8,0.,0.))
 for i in 3:
  var post=.045+i*2.744
  box(post,ground+1.123,0.,.096,2.426,.096,iron,2)
  box(post,ground+2.344,0.,.124,.043,.124,edge,2)
  if i==2:break
  for dy in [.169,1.187,2.068]:
   box(post+1.372,ground+dy,0.,2.706,.047,.049,edge,2)
   for side in S:dot(post+side*.029,ground+dy,.052,.014,iron,.019,2)
  for j in range(1,19):
   var x=post+j*2.744/19.
   box(x,ground+1.163,0.,.026,2.216,.026,iron,2)
   box(x,ground+2.253,0.,.034,.044,.034,edge,2)
 d.barrier(pt(2.789,ground+1.103,0.),Vector3(5.588,2.39,.096)).basis=f.basis
 dir=Vector3(5.397,0.,-1.533).normalized()
 f=Transform3D(Basis(Vector3.UP,atan2(-dir.z,dir.x)),Vector3(323.337,0.,-118.551))
 ground=preload("res://v660/promenade.gd").floor_sample(d,pt(0.,0.,0.))
 var enamel=Color("713325")
 var ink=Color("fff4df")
 beam(Vector3(0.,ground-.086,0.),Vector3(0.,ground+3.475,0.),.041,iron,2,12)
 for data in [[3.276,.755,"ul. Kręta"],[2.963,1.026,"Zakątek Bibi Sary"]]:
  var y=ground+data[0]
  var w=data[1]
  var x=.038+w*.5
  box(x,y,0.,w,.232,.038,iron,2)
  box(x,y,.021,w-.023,.209,.012,enamel,2)
  plaque(x+(.06 if w>1. else 0.),y,.031,data[2],.067 if w>1. else .082,ink)
  if w>1.:
   box(.133,y,.031,.102,.013,.008,ink,2,-PI*.25)
   box(.098,y+.008,.031,.012,.066,.008,ink,2)
   box(.125,y+.036,.031,.066,.012,.008,ink,2)
 d.barrier(pt(0.,ground+1.7,0.),Vector3(.082,3.54,.082)).basis=f.basis

static func lane_walk(space):
 var a=Vector3(320.495,0.,-115.278)
 var axis=a.direction_to(Vector3(317.465,0.,-125.718))
 var out=axis.cross(Vector3.UP)
 var paths=[]
 for depth in [1.168,1.644,2.57]:
  var begin=a+out*depth
  paths.append([begin-axis*1.72,begin+axis*10.51,125])
  paths.append([begin+axis*.93,begin+axis*.93+out*4.68,49])
 var turn=a+axis*6.5
 paths.append([turn+out*1.5,turn-out*1.5,39])
 var depths=[]
 for along in [.18,1.84,2.8,4.9,5.51]:
  var p=a+axis*along+Vector3.UP*6.79
  var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+out,p-out,1))
  if not hit:return false
  depths.append((hit.position-p).dot(out))
 print("TW_STARA_RAIL ",JSON.stringify(depths))
 return preload("res://v660/wekslarska13.gd").check_tracks(space,paths,"TW_STARA_FOOT ")

static func stara_walk(space):
 if not lane_walk(space):return false
 var routes=[]
 var a=Vector3(323.645,0.,-104.218)
 var b=Vector3(320.495,0.,-115.278)
 var axis=a.direction_to(b)
 var out=axis.cross(Vector3.UP)
 var entries=[]
 for z in [1.341,1.614,1.883]:routes.append([a+out*z,b+out*z,116])
 for dx in [-.33,0.,.33]:
  var start=a.lerp(b,.825)+axis*dx
  routes.append([start+out*2.365,start+out*1.152,23])
  var sample=[]
  for z in [.49,.851]:
   var point=start+out*z
   var top=space.intersect_ray(PhysicsRayQueryParameters3D.create(point+Vector3.UP*7.755,point+Vector3.UP*5.,1))
   if not top:return false
   sample.append(top.position.y)
  for y in [6.254,7.064,7.884]:
   var eye=start+Vector3.UP*y
   var door=space.intersect_ray(PhysicsRayQueryParameters3D.create(eye+out*1.92,eye-out*.03,1))
   if not door:return false
   sample.append((door.position-eye).dot(out))
  entries.append(sample)
 print("TW_DDB4_PORTALS ",JSON.stringify(entries))
 return preload("res://v660/wekslarska13.gd").check_tracks(space,routes,"TW_DDB4_FOOT ")

func fit_return(key,edge,count,storeys):
 var timber=Color("58483c") if key=="DDB4" else Color("5b6052")
 var pitch=3.665 if key=="E154" else 4.029
 var base=Color("807268")
 box(L*.5,-.443,.038,L,1.779,.09,base)
 box(L*.5,.434,.098,L,.093,.149,LIME)
 for level in storeys:
  if level>0:
   box(L*.5,pitch*level+.04,.091,L,.123,.241,LIME)
   box(L*.5,pitch*level-.094,.053,L,.11,.157,ROCK)
  for j in count:
   var u=(j+.5)*L/count
   var threshold=preload("res://v660/promenade.gd").floor_sample(d,pt(u,0.,.36))-f.origin.y
   var entry=level==0 and ((key=="E154" and edge==10 and j==1) or (key=="DDB4" and edge==7 and j==1))
   if entry:
    door(u,threshold-.034,.143,1.362,2.426,timber,false)
    step_band(u,threshold+2.67,.175,1.824,LIME)
   else:
    var center=level*pitch+1.948
    if level==0:center=maxf(center,threshold+1.614)
    sash(u,center,1.081,1.752,timber,3,true,.112)
    if level==0:grill(u,center-.851,.352,1.098,1.708)
    if level>0 and j%2==0:
     box(u,center-1.306,.071,1.354,.293,.137,ROCK)
     box(u,center-1.306,.132,1.174,.218,.048,LIME)
 if key=="DDB4" and edge==2:return storeys*count
 var pipe=Vector3(.182,.138,.169)
 var end=Vector3(.182,pitch*storeys-.015,.169)
 beam(pipe,end,.049,IRON,2)
 for j in storeys:box(.182,pitch*j+1.55,.144,.146,.069,.226,IRON,2)
 return storeys*count
