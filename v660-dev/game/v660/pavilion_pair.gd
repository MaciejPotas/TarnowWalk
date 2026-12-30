extends RefCounted

# Separate structures from the local EGiB/OSM outlines. The older export
# used a second map origin and modelled the roof as disconnected edge strips.
const WEST="osm-229322837"
const EAST="osm-942539756"
const YARD="osm-1034601500"
const KEYS=[WEST,EAST,YARD]
const CAP=-9.92
const YARD_CAP=-4.71
var d
var steel
var bronze
var stone
var casing
var glazing
var oak
var flash
var joinery

static func legacy(p):
 return p.x> -653.07 and p.x< -644.56 and p.z>388.94 and p.z<395.96 and p.y> -13.18 and p.y< -9.72

static func rear_outline():
 # Two edges meet CD2C and 0EF9. The fourth corner carries the same
 # local registration offset as the three shared endpoints.
 return PackedVector2Array([Vector2(-328.68,219.12),Vector2(-326.835,218.966),
  Vector2(-326.55,220.81),Vector2(-328.42,220.98)])

func build(district,rows):
 d=district
 var parts=["render650_1591","wall650_1591","roof650_8"]
 var retired=preload("res://v660/planty_ticket.gd").retire_parts(d.get_parent(),parts,legacy)
 print("TW660 kiosk retirement ",JSON.stringify(retired))
 steel=d.material("394244",.59,.43)
 bronze=d.material("ad9361",.49,.47)
 stone=d.material("706354",.84)
 casing=d.material("aa966e",.74)
 glazing=d.material("394957",.21,.19)
 oak=d.material("49382d",.61)
 flash=d.material("474849",.53,.39)
 joinery=d.material("d7d2c4",.59)
 for row in rows:
  if row[0] not in KEYS:continue
  var ring=PackedVector2Array()
  for pt in row[1]:ring.append(Vector2(pt[0],pt[1]))
  if row[0]==YARD:ring=rear_outline()
  build_volume(row[0],ring)

func build_volume(key,ring):
 var yard=key==YARD
 var top=YARD_CAP if yard else CAP
 var base=-9.04 if yard else -12.885
 var body=StaticBody3D.new()
 body.name="Lot_"+key
 d.add_child(body)
 var skin=SurfaceTool.new()
 skin.begin(Mesh.PRIMITIVE_TRIANGLES)
 var lid=SurfaceTool.new()
 lid.begin(Mesh.PRIMITIVE_TRIANGLES)
 var cap=Geometry2D.triangulate_polygon(ring)
 for k in range(0,cap.size(),3):
  var tri=[]
  for j in 3:
   var xy=ring[cap[k+j]]
   tri.append(Vector3(xy.x,top,xy.y))
  if (tri[1]-tri[0]).cross(tri[2]-tri[0]).y>0.:tri.reverse()
  for pt in tri:lid.add_vertex(pt)
 for i in ring.size():
  var a=Vector3(ring[i-1].x,base-.45,ring[i-1].y)
  var b=Vector3(ring[i].x,base-.45,ring[i].y)
  var axis=(b-a).normalized()
  var front=axis.cross(Vector3.UP)
  if yard:front=-front
  var shared=(key==WEST and i==3) or (key==EAST and i==0) or (yard and i in [0,3])
  # The two volumes have distinct inward faces along the shared wall.
  var inset=front*.004 if shared else Vector3.ZERO
  var u=a-inset
  var v=b-inset
  var vertices=[u,Vector3(u.x,top,u.z),Vector3(v.x,top,v.z),u,Vector3(v.x,top,v.z),v]
  if yard:vertices.reverse()
  for pt in vertices:skin.add_vertex(pt)
  if shared:continue
  var center=(a+b)*.5
  center.y=0.
  var yaw=atan2(-axis.z,axis.x)
  var length=a.distance_to(b)
  if yard:rear_face(center,axis,front,length,yaw,base,i==1)
  else:shop_face(center,axis,front,length,yaw,base,key==WEST and i==1)
 var envelope=MeshInstance3D.new()
 envelope.name="Envelope"
 skin.generate_normals()
 lid.generate_normals()
 envelope.mesh=skin.commit()
 lid.commit(envelope.mesh)
 envelope.mesh.surface_set_material(0,d.material("d2cabe",.84) if yard else casing)
 envelope.mesh.surface_set_material(1,d.roof_material("5d5a55" if yard else "474849"))
 body.add_child(envelope)
 var shape=CollisionShape3D.new()
 shape.shape=envelope.mesh.create_trimesh_shape()
 shape.shape.backface_collision=true
 body.add_child(shape)
 print("TW660 small site ",JSON.stringify([key,ring.size(),base,top,cap.size()/3]))

func shop_face(mid,axis,front,L,yaw,base,door):
 # Carry over the old steel, bronze, glass and sill profiles. All eight
 # exterior runs now meet the registered end posts. No commercial names.
 var w=L*.86
 var bays=maxi(1,roundi(w/1.05))
 var foot=base+.082 if door else base+.84
 var top=base+2.39
 var h=top-foot
 var center=mid+front*.016+Vector3.UP*((top+foot)*.5)
 d.box(center,Vector3(w+.065,h+.055,.044),steel,yaw)
 for k in bays:
  var pitch=w/bays
  var at=center+axis*(pitch*(k+.5)-w*.5)+front*.031
  d.box(at,Vector3(pitch-.067,h-.098,.021),glazing,yaw)
  d.box(at+front*.014,Vector3(pitch-.089,h-.134,.009),d.panes[k%2],yaw)
  d.box(at+front*.024+Vector3.UP*(h*.248),Vector3(pitch-.03,.048,.045),steel,yaw)
  if door:
   d.box(at-Vector3.UP*(h*.332)+front*.025,Vector3(pitch-.05,h*.292,.053),steel,yaw)
   d.box(at+axis*(.39 if k==0 else -.39)+front*.056,Vector3(.034,.457,.049),bronze,yaw)
  else:
   d.box(at+front*.028-Vector3.UP*(h*.133),Vector3(.035,h*.65,.042),steel,yaw)
 for s in [-1,1]:
  d.box(center+axis*s*(w*.5+.039),Vector3(.074,h+.161,.139),steel,yaw)
  d.box(mid+axis*s*(L*.5-.023)+Vector3.UP*(base+1.325),Vector3(.064,2.77,.079),stone,yaw)
 d.box(mid+front*.042+Vector3.UP*foot,Vector3(w+.191,.081,.176),stone,yaw)
 d.box(mid+front*.039+Vector3.UP*(top+.103),Vector3(w+.198,.103,.188),steel,yaw)
 d.box(mid+Vector3.UP*(CAP-.128),Vector3(L+.227,.254,.317),flash,yaw)
 d.box(mid+Vector3.UP*(CAP-.026),Vector3(L+.236,.041,.333),steel,yaw)
 if not door:d.box(mid+Vector3.UP*(base+.082),Vector3(L,.268,.097),stone,yaw)

func rear_face(mid,axis,front,L,yaw,base,door):
 # Provisional service entrance at the rear of Bema 29 / Krakowska 28.
 # The head stays under the two measured bands of the neighbouring wings.
 var w=1.029 if door else .926
 var bottom=base+.046 if door else base+.928
 var head=base+3.478
 var at=mid+front*.023+Vector3.UP*((bottom+head)*.5)
 var h=head-bottom
 d.box(at,Vector3(w+.241,h+.161,.077),joinery,yaw)
 d.box(at+front*.043,Vector3(w+.075,h+.035,.043),oak,yaw)
 d.box(at+front*.068,Vector3(w-.064,h-.107,.018),glazing,yaw)
 d.box(at+front*.081,Vector3(w-.079,h-.117,.008),d.panes[0],yaw)
 d.box(mid+front*.101+Vector3.UP*(base+2.347),Vector3(w,.079,.06),oak,yaw)
 d.box(at+front*.082,Vector3(.042,h,.044),oak,yaw)
 if door:
  for i in 2:
   d.box(mid+front*.101+axis*(i-.5)*.49+Vector3.UP*(base+.406),Vector3(.46,.689,.052),oak,yaw)
  d.box(mid+front*.147+axis*.317+Vector3.UP*(base+1.174),Vector3(.037,.288,.061),bronze,yaw)
 else:
  d.box(mid+front*.081+Vector3.UP*bottom,Vector3(w+.282,.083,.237),stone,yaw)
  d.box(mid+Vector3.UP*(base+.122),Vector3(L,.478,.104),stone,yaw)
 d.box(mid+front*.035+Vector3.UP*(YARD_CAP-.172),Vector3(L+.137,.213,.197),joinery,yaw)
 d.box(mid+front*.043+Vector3.UP*(YARD_CAP-.042),Vector3(L+.174,.087,.254),flash,yaw)

static func inspect(space,d,rings):
 var q=PhysicsRayQueryParameters3D.new()
 q.collision_mask=1
 q.hit_back_faces=true
 for key in KEYS:
  var ring=rear_outline() if key==YARD else rings[key]
  var body=d.get_node("Lot_"+key)
  var base=-9.04 if key==YARD else -12.885
  var hits=[]
  for i in ring.size():
   var a=ring[i-1]
   var b=ring[i]
   var n=(b-a).normalized().orthogonal()
   var delta=Vector3(n.x,0.,n.y)*.108
   for j in range(1,20):
    var at=a.lerp(b,j*.05)
    for h in [.33,1.43,2.38]:
     var pt=Vector3(at.x,base+h,at.y)
     q.from=pt+delta
     q.to=pt-delta
     q.exclude=[]
     var hit=space.intersect_ray(q)
     var skip=[]
     while hit and hit.collider!=body and skip.size()<5:
      skip.append(hit.rid)
      q.exclude=skip
      hit=space.intersect_ray(q)
     hits.append([str(hit.collider.name),pt.distance_to(hit.position),absf(hit.normal.dot(delta.normalized()))] if hit else null)
  q.exclude=[]
  var roof=[]
  var center=Vector2.ZERO
  for v in ring:center+=v/ring.size()
  for i in ring.size():
   for j in range(1,10):
    for k in [.2,.55,.91]:
     var p=center.lerp(ring[i-1].lerp(ring[i],j*.1),k)
     q.from=Vector3(p.x,base+6.,p.y)
     q.to=q.from-Vector3.UP*6.
     var hit=space.intersect_ray(q)
     roof.append([p.x,p.y,str(hit.collider.name),hit.position.y] if hit else null)
  print("TW660 small site check ",JSON.stringify([key,hits,roof]))
