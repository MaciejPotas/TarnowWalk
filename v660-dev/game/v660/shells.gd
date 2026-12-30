extends RefCounted

# Walls of surveyed shells whose historic renderer combined multiple
# properties into a single MeshInstance. Preserve the visual mesh. The
# passage through D888 and the demolished D647 must remain open.
static func attach(d):
 var rows=JSON.parse_string(FileAccess.get_file_as_string("res://v660/parcels.json"))
 preload("res://v660/pavilion_pair.gd").new().build(d,rows)
 for row in rows:
  # The open cut across D888 remains untouched. D7C9 shares five party
  # walls with D7CA and retains its detailed northern elevation.
  if row[0] not in ["DDB5","E16F","D889","D7C9","E0D8","osm-213811649"]:continue
  var faces=PackedVector3Array()
  var ring=row[1]
  for i in ring.size():
   # D889 faces 1->2, 2->3 and 3->4 describe the upper floor.
   # The recessed shopfront and arcade occupy the space below them.
   # The return 4->5 inside the D888 party wall is solid.
   if row[0]=="D889" and i in [2,3,4]:continue
   var first=ring[i-1]
   var next=ring[i]
   var u=Vector3(first[0],0.,first[1])
   var v=Vector3(next[0],0.,next[1])
   var length=u.distance_to(v)
   if length<.01:continue
   var low=INF
   var top=-INF
   for j in range(ceili(length)+1):
    var cur=u.lerp(v,float(j)/ceili(length))
    var ground=d.height(cur.x,cur.z)
    low=minf(low,ground-.51)
    top=maxf(top,ground+minf(4.48,row[3] if row[3]>0. else 2.64))
   var a=u+Vector3.UP*low
   var b=v+Vector3.UP*low
   var c=v+Vector3.UP*top
   var e=u+Vector3.UP*top
   faces.append_array(PackedVector3Array([a,b,c,a,c,e]))
  var body=StaticBody3D.new()
  body.name="Shell_"+row[0]
  var shape=CollisionShape3D.new()
  shape.shape=ConcavePolygonShape3D.new()
  shape.shape.set_faces(faces)
  shape.shape.backface_collision=true
  body.add_child(shape)
  d.add_child(body)
