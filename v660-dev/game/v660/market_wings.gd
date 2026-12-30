extends "res://v660/east.gd"

# CityGML roof planes and exterior walls cut along the old returns.
# Window spacing, joinery and plaster finishes remain visual estimates.
const WING_DATA="res://v660/market_wings.json"
const BAYS={"E154":{1:[4,3],2:[1,3],10:[3,1]},"DDB4":{2:[4,2],3:[4,2],6:[2,2],7:[3,2]},"D7CC":{0:[2,4]}}

func build_wings(district):
 d=district
 rng.seed=1415660
 var data=JSON.parse_string(FileAccess.get_file_as_string(WING_DATA))
 var totals={}
 for key in ["E154","DDB4","D7CC"]:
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
 var pipe=Vector3(.182,.138,.169)
 var end=Vector3(.182,pitch*storeys-.015,.169)
 beam(pipe,end,.049,IRON,2)
 for j in storeys:box(.182,pitch*j+1.55,.144,.146,.069,.226,IRON,2)
 return storeys*count
