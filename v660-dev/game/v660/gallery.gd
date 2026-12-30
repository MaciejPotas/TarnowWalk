extends RefCounted

const KEY="osm-913610792"
const TOWER="osm-910126414"

static func outline(rings):
 # Wałowa 23 provides the shared vertices, including two short returns
 # missing from the OSM polygon. Keep the two surveyed plaza corners.
 var house=rings["DDDE"]
 var gallery=rings[KEY]
 var ring=PackedVector2Array()
 for i in [0,20,19,18,17,16,15]:ring.append(house[i])
 ring.append(gallery[5])
 ring.append(gallery[6])
 return ring

static func build(d,ring,base,stone,steel):
 var body=StaticBody3D.new()
 body.name="Lot_"+KEY
 d.add_child(body)
 var wall=SurfaceTool.new()
 wall.begin(Mesh.PRIMITIVE_TRIANGLES)
 wall.set_smooth_group(-1)
 var lid=SurfaceTool.new()
 lid.begin(Mesh.PRIMITIVE_TRIANGLES)
 var top=base+4.549
 for i in ring.size():
  var a=Vector3(ring[i-1].x,base-1.05,ring[i-1].y)
  var b=Vector3(ring[i].x,base-1.05,ring[i].y)
  var u=Vector3(a.x,top,a.z)
  var v=Vector3(b.x,top,b.z)
  for pt in [a,u,v,a,v,b]:wall.add_vertex(pt)
  if i not in [0,8]:continue
  var length=a.distance_to(b)
  var axis=(b-a).normalized()
  var front=axis.cross(Vector3.UP)
  var yaw=atan2(-axis.z,axis.x)
  var mid=(u+v)*.5
  # Carry the fascia round the two exposed sides only. The old slab
  # spanned the notch, cutting across the neighbour's windows.
  var width=1.11 if i==8 else .93
  var overhang=axis*.465 if i==8 else Vector3.ZERO
  d.box(mid+overhang+front*(width*.5-.012)-Vector3.UP*.145,
   Vector3(length+(.93 if i==8 else 0.),.29,width+.04),steel,yaw)
  if i!=0:continue
  var span=(length-.22)/8.
  for j in 8:
   var pos=a+axis*(.11+span*(j+.5))+front*.062+Vector3.UP*3.32
   d.box(pos,Vector3(span-.036,2.38,.086),d.panes[1],yaw)
   d.box(pos+front*.073-axis*(span*.5),Vector3(.082,2.49,.118),steel,yaw)
  d.box(b-axis*.11+front*.135+Vector3.UP*3.32,Vector3(.082,2.49,.118),steel,yaw)
 var cap=Geometry2D.triangulate_polygon(ring)
 for i in range(0,cap.size(),3):
  var tri=[]
  for j in 3:
   var xy=ring[cap[i+j]]
   tri.append(Vector3(xy.x,top,xy.y))
  if (tri[1]-tri[0]).cross(tri[2]-tri[0]).y>0.:tri.reverse()
  for pt in tri:lid.add_vertex(pt)
 var skin=MeshInstance3D.new()
 skin.name="Envelope"
 wall.generate_normals()
 lid.generate_normals()
 skin.mesh=wall.commit()
 lid.commit(skin.mesh)
 skin.mesh.surface_set_material(0,stone)
 skin.mesh.surface_set_material(1,steel)
 body.add_child(skin)
 var shape=CollisionShape3D.new()
 shape.shape=skin.mesh.create_trimesh_shape()
 shape.shape.backface_collision=true
 body.add_child(shape)

static func own_hit(space,q,body,start,finish):
 q.from=start
 q.to=finish
 var skip=[]
 for i in 12:
  q.exclude=skip
  var hit=space.intersect_ray(q)
  if not hit:return null
  if hit.collider==body:return hit
  skip.append(hit.rid)
 return null

static func inspect(space,d,rings):
 var q=PhysicsRayQueryParameters3D.new()
 q.collision_mask=1
 q.hit_back_faces=true
 var ring=outline(rings)
 var base=d.height(202.5,-226.5)
 var body=d.get_node("Lot_"+KEY)
 var hits=[]
 for i in ring.size():
  var a=ring[i-1]
  var b=ring[i]
  var n=(b-a).normalized().orthogonal()
  var delta=Vector3(n.x,0.,n.y)*.013
  for j in range(1,20):
   var at=a.lerp(b,j*.05)
   for h in [.33,1.43,2.38,4.12]:
    var pt=Vector3(at.x,base+h,at.y)
    var hit=own_hit(space,q,body,pt+delta,pt-delta)
    hits.append([str(hit.collider.name),pt.distance_to(hit.position),absf(hit.normal.dot(delta.normalized()))] if hit else null)
 var roof=[]
 for x in range(193,204):
  for z in range(-234,-218):
   var sample=Vector2(x+.37,z+.43)
   if not Geometry2D.is_point_in_polygon(sample,ring):continue
   var p=Vector3(sample.x,base,sample.y)
   var hit=own_hit(space,q,body,p+Vector3.UP*6.,p)
   roof.append([sample.x,sample.y,str(hit.collider.name),hit.position.y] if hit else null)
 print("TW660 gallery check ",JSON.stringify([base,hits,roof]))
 var tower=d.get_node("Lot_"+TOWER)
 print("TW660 tower hulls ",tower.get_children().filter(func(node):return node is CollisionShape3D and node.shape is ConvexPolygonShape3D).size())
 var y0=d.height(207.93,-216.86)-.54
 var radial=[]
 for i in 80:
  var axis=Vector3(cos(TAU*i/80.),0.,sin(TAU*i/80.))
  for h in [1.13,2.44,4.63,8.52]:
   var c=Vector3(207.932,y0+h,-213.65)
   var hit=own_hit(space,q,tower,c+axis*4.65,c+axis*3.55)
   radial.append([str(hit.collider.name),c.distance_to(hit.position),hit.normal.dot(axis)] if hit else null)
 print("TW660 tower check ",JSON.stringify([y0,radial]))
