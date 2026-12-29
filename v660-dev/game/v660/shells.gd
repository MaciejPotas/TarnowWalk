extends RefCounted

# Walls of surveyed shells whose historic renderer combined multiple
# properties into a single MeshInstance. Preserve the visual mesh. The
# passage through D888 and the demolished D647 must remain open.
static func attach(d):
 _paired_pavilion(d)
 var rows=JSON.parse_string(FileAccess.get_file_as_string("res://v660/parcels.json"))
 for row in rows:
  # The open cut across D888 remains untouched. D7C9 shares five party
  # walls with D7CA and retains its detailed northern elevation.
  if row[0] not in ["DDB5","E16F","D889","D7C9","E0D8","osm-213811649","osm-229322837"]:continue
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

# Existing render650_1591 joins the two small OSM shells. Anchor the frames
# to its real glass surfaces, including the offset from cadastral lines.
# These profiles and the service leaf are provisional pending a street photo.
static func _paired_pavilion(d):
 var steel=d.material("394244",.59,.43)
 var bronze=d.material("ad9361",.49,.47)
 var skirting=d.material("706354",.84)
 for span in [[-651.309,389.522,-648.619,390.981,3],[-648.174,391.217,-645.361,392.673,3],[-652.543,391.181,-651.933,393.269,2],[-651.75,389.549,-652.518,390.812,1]]:
  var a=Vector3(span[0],0.,span[1])
  var b=Vector3(span[2],0.,span[3])
  var mid=(a+b)*.5
  var axis=(b-a).normalized()
  var front=Vector3.UP.cross(axis)
  if front.dot(mid-Vector3(-649.74,0.,392.372))<0.:front=-front
  var yaw=atan2(-axis.z,axis.x)
  var w=a.distance_to(b)
  var grade=d.height(mid.x,mid.z)
  var door=span[4]==2
  var foot=grade+.082 if door else -12.117
  var top=-10.539
  var h=top-foot
  var center=mid+front*.04+Vector3.UP*((top+foot)*.5)
  d.box(center,Vector3(w+.052,h+.055,.087),steel,yaw)
  for k in span[4]:
   var pitch=w/span[4]
   var at=center+axis*(pitch*(k+.5)-w*.5)+front*.069
   d.box(at,Vector3(pitch-.087,h-.119,.049),d.panes[int((k+span[4])%4==0)],yaw)
   d.box(at+front*.052+Vector3.UP*(h*.248),Vector3(pitch-.036,.056,.073),steel,yaw)
   if door:
    d.box(at-Vector3.UP*(h*.332)+front*.061,Vector3(pitch-.06,h*.292,.087),steel,yaw)
    d.box(at+axis*(.394 if k==0 else -.394)+front*.122,Vector3(.048,.471,.061),bronze,yaw)
   else:
    d.box(at+front*.054-Vector3.UP*.133,Vector3(.041,h*.623,.064),steel,yaw)
  for side in [-1,1]:
   d.box(center+axis*side*(w*.5+.061),Vector3(.102,h+.187,.213),steel,yaw)
  var sill=mid+front*.091+Vector3.UP*foot
  d.box(sill,Vector3(w+.267,.091,.31 if not door else .563),skirting,yaw)
  d.box(mid+front*.069+Vector3.UP*(top+.126),Vector3(w+.303,.136,.368),steel,yaw)
  if door:
   d.barrier(center,Vector3(w+.076,h,.234)).rotation.y=yaw
   d.box(sill-Vector3.UP*.147,Vector3(w+.264,.252,.541),skirting,yaw)
