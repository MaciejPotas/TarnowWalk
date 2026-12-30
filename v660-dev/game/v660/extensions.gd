extends RefCounted

# Collision and exposed substructure under the original CityGML tile, following
# each measured wall. Skip the roof so that overhead geometry is not ground.
static func build(d):
 var rows=JSON.parse_string(FileAccess.get_file_as_string("res://v660/extended.json"))
 preload("res://v660/brodz.gd").new().install(d,rows)
 var heights={}
 for parcel in JSON.parse_string(FileAccess.get_file_as_string("res://v660/parcels.json")):
  heights[parcel[0]]=float(parcel[3])
 var foundation=d.material("8f867d",.86)
 for row in rows:
  if row[0]=="D9C6" or d.has_node("Lot_"+row[0]):continue
  if row[0]=="DBAC":preload("res://v660/exchange.gd").new().build(d)
  var ring=row[1]
  var faces=PackedVector3Array()
  for i in ring.size():
   var first=ring[i-1]
   var next=ring[i]
   var u=Vector3(first[0],0.,first[1])
   var v=Vector3(next[0],0.,next[1])
   var length=u.distance_to(v)
   if length<.022:continue
   var low=row[2]
   var high=-INF
   for j in range(ceili(length)+1):
    var cur=u.lerp(v,float(j)/ceili(length))
    low=minf(low,d.height(cur.x,cur.z)-.223)
    high=maxf(high,d.height(cur.x,cur.z)+2.57)
   var up=37.91 if row[0]=="DBAC" else maxf(row[3],minf(high,row[2]+heights.get(row[0],2.25)))
   # The 14 short chords of the garden rotunda only start above the portico.
   # Its recessed wall, soffit and piers are built by seminary.gd.
   var arcade=row[0]=="DDB9" and i>=49 and i<=62
   if arcade:low=-7.89
   var a=u+Vector3.UP*low
   var b=v+Vector3.UP*low
   var c=v+Vector3.UP*up
   var e=u+Vector3.UP*up
   faces.append_array(PackedVector3Array([a,b,c,a,c,e]))
   if not arcade and row[2]>low+.21:
    var mid=(u+v)*.5
    mid.y=(low+row[2])*.5
    d.box(mid,Vector3(length+.015,row[2]-low+.035,.097),foundation,atan2(u.z-v.z,v.x-u.x))
  if faces.is_empty():continue
  var collider=StaticBody3D.new()
  collider.name="Lot_"+row[0]
  var walls=CollisionShape3D.new()
  walls.shape=ConcavePolygonShape3D.new()
  walls.shape.set_faces(faces)
  walls.shape.backface_collision=true
  collider.add_child(walls)
  d.add_child(collider)
 print("TW660 additional ground contacts ",rows.size())
