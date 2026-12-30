extends RefCounted

# Split each roof triangle by a common ridge. All intersections share the
# same elevation function, including concave wings and courtyard cutouts.
const STREET=preload("res://v660/lwowska.gd")

static func lift(t,low,ridge,high,rise):
 if t<ridge:return rise*clampf((t-low)/(ridge-low),0.,1.)
 return rise*clampf((high-t)/(high-ridge),0.,1.)

static func build(d,loader=null):
 var rows=JSON.parse_string(FileAccess.get_file_as_string("res://v660/eastern.json"))
 rows.append_array(JSON.parse_string(FileAccess.get_file_as_string("res://v660/annexes.json")))
 var covers=[d.material("94584c",.8),d.material("79534b",.73),d.material("605e5c",.68),d.material("98493d",.86)]
 var red=d.roof_material("a04832")
 var dark=d.roof_material("743e37")
 var ci=0
 for row in rows:
  if loader and loader.budget_spent():await loader.stage(65.+2.*ci/rows.size(),"Dachy wschodnich kwartałów")
  var ring=PackedVector2Array()
  var grades=[]
  var longest=0.
  var n=Vector2.ZERO
  for i in row[1].size():
   var p=Vector2(row[1][i][0],row[1][i][1])
   var q=Vector2(row[1][i-1][0],row[1][i-1][1])
   ring.append(p)
   grades.append(d.height(p.x,p.y))
   if p.distance_to(q)>longest:
    n=(p-q).normalized().orthogonal()
    longest=p.distance_to(q)
  grades.sort()
  row[2]=grades[grades.size()/2]
  d.block(row)
  if row[0] in ["twB24","twB24a"]:
   preload("res://v660/former_church.gd").new().former_church_build(d,row,ring)
   ci+=1
   continue
  if row[0]=="twL02":
   preload("res://v660/lwowska_corner_roof.gd").new().build(d,ring,row[2]+row[3],row[4]-row[3],red)
   ci+=1
   continue
  if row[0]=="twWR9":
   roof_nine(d,ring,row[2]+row[3],row[4]-row[3])
   ci+=1
   continue
  var roof=SurfaceTool.new()
  roof.begin(Mesh.PRIMITIVE_TRIANGLES)
  var gable=SurfaceTool.new()
  gable.begin(Mesh.PRIMITIVE_TRIANGLES)
  var street=STREET.FACE.get(row[0],-1)
  if street>=0:
   # The ridge runs parallel to the street, including on deep plots
   # where the longest edge actually runs down the side passage.
   n=(ring[street]-ring[street-1]).normalized().orthogonal()
   if n.dot(ring[street]-ring[street-2])>0.:n=-n
  var bounds=[]
  for p in ring:bounds.append(n.dot(p))
  var half=(bounds.max()-bounds.min())*.5
  var ridge=(bounds.min()+bounds.max())*.5
  var floor_t=bounds.min()
  var rear_t=bounds.max()
  if street>=0:ridge=floor_t+minf(half,6.21)
  if row[0]=="twL08":ridge=floor_t+3.062
  var eave=row[2]+row[3]
  var rise=row[4]-row[3]
  var indices=Geometry2D.triangulate_polygon(ring)
  if indices.is_empty():
   push_error("Invalid eastern roof "+row[0])
   continue
  var rear_wing=row[10]=="yard" and row[6]=="PLAN"
  var spine=[]
  for i in ring.size():
   var a=ring[i-1]
   var b=ring[i]
   var poly=[a]
   if (n.dot(a)-ridge)*(n.dot(b)-ridge)<0.:
    poly.append(a.lerp(b,(ridge-n.dot(a))/n.dot(b-a)))
    spine.append(poly[1])
   elif rear_wing and row[5]==1 and absf(n.dot(b-a))<.055*b.distance_to(a):
    preload("res://v660/yards.gd").gutter(d,a,b,eave,ring)
   poly.append(b)
   for j in range(1,poly.size()):
    var u=poly[j-1]
    var v=poly[j]
    var low=Vector3(u.x,eave-.07,u.y)
    var end=Vector3(v.x,eave-.07,v.y)
    var high=Vector3(u.x,eave+lift(n.dot(u),floor_t,ridge,rear_t,rise),u.y)
    var tip=Vector3(v.x,eave+lift(n.dot(v),floor_t,ridge,rear_t,rise),v.y)
    for vertex in [low,end,tip,low,tip,high]:
     gable.set_color(Color(row[9]))
     gable.add_vertex(vertex)
  for t in range(0,indices.size(),3):
   for s in [-1,1]:
    var side=[]
    for j in 3:
     var a=ring[indices[t+(j+2)%3]]
     var b=ring[indices[t+j]]
     if (n.dot(a)-ridge)*(n.dot(b)-ridge)<0.:side.append(a.lerp(b,(ridge-n.dot(a))/n.dot(b-a)))
     if (n.dot(b)-ridge)*s>=0.:side.append(b)
    for j in range(2,side.size()):
     for p in [side[0],side[j-1],side[j]]:
      roof.add_vertex(Vector3(p.x,eave+lift(n.dot(p),floor_t,ridge,rear_t,rise),p.y))
  roof.generate_normals()
  gable.generate_normals()
  var roofnode=MeshInstance3D.new()
  roofnode.name="Ridge"
  roofnode.mesh=roof.commit()
  gable.commit(roofnode.mesh)
  var finish=covers[ci%4]
  if rear_wing:
   finish=dark if ci%3==0 else red
   if row[5]==1 and spine.size()==2:
    preload("res://v660/yards.gd").cap(d,spine[0],spine[1],eave+rise,row[0])
  if row[0].begins_with("twKU") or row[0].begins_with("twWR") or row[0].begins_with("twGH"):
   finish=dark if row[0] in ["twWR9","twKU3"] else red
  if street>=0:finish=red if row[0] in ["twL08","twL12"] else dark
  roofnode.mesh.surface_set_material(0,finish)
  roofnode.mesh.surface_set_material(1,d.plaster)
  d.get_node("Lot_"+row[0]).add_child(roofnode)
  ci+=1
 if loader and loader.budget_spent():await loader.stage(66,"Pierzeje Lwowskiej")
 STREET.new().streets(d)
 if loader and loader.budget_spent():await loader.stage(66,"Pierzeje Kupieckiej")
 preload("res://v660/kupiecka.gd").new().streets(d)
 print("TW660 eastern plan roofs ",ci)

# A hipped roof follows the U, with valleys above both courtyard corners.
# Each eaves edge shares its ridge endpoints with its neighbours.
static func roof_nine(d,ring,eave,rise):
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var corners=[]
 for p in ring:corners.append(Vector3(p.x,eave,p.y))
 var ridges=[]
 for ij in [[0,1],[2,7],[3,6],[4,5]]:
  var center=(ring[ij[0]]+ring[ij[1]])*.5
  if ij[0] in [0,4]:center.y+=6.082
  ridges.append(Vector3(center.x,eave+rise,center.y))
 var head=[0,0,1,2,3,3,2,1]
 for i in ring.size():
  var a=corners[i-1]
  var b=corners[i]
  var r=ridges[head[i-1]]
  var t=ridges[head[i]]
  for v in [a,b,t]:st.add_vertex(v)
  if r!=t:
   for v in [a,t,r]:st.add_vertex(v)
 st.generate_normals()
 var roofnode=MeshInstance3D.new()
 roofnode.name="Ridge"
 roofnode.mesh=st.commit()
 roofnode.mesh.surface_set_material(0,d.roof_material("655d58"))
 d.get_node("Lot_twWR9").add_child(roofnode)
