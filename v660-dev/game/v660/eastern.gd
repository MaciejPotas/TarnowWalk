extends RefCounted

# Split each roof triangle by a common ridge. All intersections share the
# same elevation function, including concave wings and courtyard cutouts.
static func build(d):
 var rows=JSON.parse_string(FileAccess.get_file_as_string("res://v660/eastern.json"))
 rows.append_array(JSON.parse_string(FileAccess.get_file_as_string("res://v660/annexes.json")))
 var covers=[d.material("94584c",.8),d.material("79534b",.73),d.material("605e5c",.68),d.material("98493d",.86)]
 var red=d.roof_material("a04832")
 var dark=d.roof_material("743e37")
 var ci=0
 for row in rows:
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
  var roof=SurfaceTool.new()
  roof.begin(Mesh.PRIMITIVE_TRIANGLES)
  var gable=SurfaceTool.new()
  gable.begin(Mesh.PRIMITIVE_TRIANGLES)
  var bounds=[]
  for p in ring:bounds.append(n.dot(p))
  var half=(bounds.max()-bounds.min())*.5
  var ridge=(bounds.min()+bounds.max())*.5
  var eave=row[2]+row[3]
  var pitch=(row[4]-row[3])/maxf(half,.5)
  var indices=Geometry2D.triangulate_polygon(ring)
  if indices.is_empty():
   push_error("Invalid eastern roof "+row[0])
   continue
  for i in ring.size():
   var a=ring[i-1]
   var b=ring[i]
   var poly=[a]
   if (n.dot(a)-ridge)*(n.dot(b)-ridge)<0.:
    poly.append(a.lerp(b,(ridge-n.dot(a))/n.dot(b-a)))
   poly.append(b)
   for j in range(1,poly.size()):
    var u=poly[j-1]
    var v=poly[j]
    var low=Vector3(u.x,eave-.07,u.y)
    var end=Vector3(v.x,eave-.07,v.y)
    var high=Vector3(u.x,eave+pitch*maxf(0.,half-absf(n.dot(u)-ridge)),u.y)
    var tip=Vector3(v.x,eave+pitch*maxf(0.,half-absf(n.dot(v)-ridge)),v.y)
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
      roof.add_vertex(Vector3(p.x,eave+pitch*maxf(0.,half-absf(n.dot(p)-ridge)),p.y))
  roof.generate_normals()
  gable.generate_normals()
  var roofnode=MeshInstance3D.new()
  roofnode.name="Ridge"
  roofnode.mesh=roof.commit()
  gable.commit(roofnode.mesh)
  var finish=covers[ci%4]
  if row[0].begins_with("twKU") or row[0].begins_with("twWR") or row[0].begins_with("twGH"):
   finish=dark if row[0] in ["twWR9","twKU3"] else red
  roofnode.mesh.surface_set_material(0,finish)
  roofnode.mesh.surface_set_material(1,d.plaster)
  d.get_node("Lot_"+row[0]).add_child(roofnode)
  ci+=1
 print("TW660 eastern plan roofs ",ci)
