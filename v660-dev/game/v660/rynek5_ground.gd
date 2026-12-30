extends RefCounted

# Expose only the local triangles of the original walkable infill.
# The two lattice tiles leave a masked area between Krótka and DD20.
const FINISH="Rynek05Floor"
const REGION=Rect2(168.,-43.,11.,10.)
const JOINT=[Vector3(170.2959,5.7602,-34.2691),Vector3(172.5627,5.91,-34.6861),Vector3(177.953,6.063,-36.188)]

static func join_points(verts,tr,lift):
 var inverse=tr.affine_inverse()
 var counts=[0,0,0]
 for i in verts.size():
  var p=tr*verts[i]
  if p.x<170. or p.x>178.1 or p.z< -36.3 or p.z> -34.2 or p.y<5.7 or p.y>6.25:continue
  for j in JOINT.size():
   var target=JOINT[j]
   if Vector2(p.x-target.x,p.z-target.z).length()>.002:continue
   verts[i]=inverse*(target+Vector3.UP*lift)
   counts[j]+=1
   break
 return counts

static func join_shape(source):
 var faces=source.shape.get_faces()
 var counts=join_points(faces,source.global_transform,0.)
 if counts==[0,0,0]:return
 if 0 in counts:
  push_error("Rynek5 missing joint "+str(counts))
  return
 var shape=source.shape.duplicate()
 shape.set_faces(faces)
 source.shape=shape
 print("TW660 Rynek5 joint ",JSON.stringify([str(source.get_parent().name),counts]))

static func align_paving(world):
 var ground=world.get_node("approaches/Approach ground")
 for shape in ground.get_children():
  if shape is CollisionShape3D and shape.shape is ConcavePolygonShape3D:join_shape(shape)
 var paving=world.get_node("approaches/Approach paving")
 var out=ArrayMesh.new()
 for i in paving.mesh.get_surface_count():
  var mat=paving.mesh.surface_get_material(i)
  var arr=paving.mesh.surface_get_arrays(i)
  if mat.resource_name=="cobbles":
   var verts=arr[Mesh.ARRAY_VERTEX]
   var counts=join_points(verts,paving.global_transform,.003)
   if 0 in counts:push_error("Rynek5 missing cobbles "+str(counts))
   arr[Mesh.ARRAY_VERTEX]=verts
   print("TW660 Rynek5 joint ",JSON.stringify(["cobbles",counts]))
  out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
  out.surface_set_material(i,mat)
 paving.mesh=out

static func build(d,world):
 var source=world.get_node("PavementRepairs/Surface")
 join_shape(source)
 align_paving(world)
 var tr=source.global_transform
 var faces=source.shape.get_faces()
 var surface=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var count=0
 for i in range(0,faces.size(),3):
  var a=tr*faces[i]
  var b=tr*faces[i+1]
  var c=tr*faces[i+2]
  var rect=Rect2(Vector2(a.x,a.z),Vector2.ZERO).expand(Vector2(b.x,b.z)).expand(Vector2(c.x,c.z))
  if not REGION.intersects(rect) or not Rect2(167.99,-45.7,11.,15.2).encloses(rect):continue
  var n=(c-a).cross(b-a).normalized()
  if absf(n.y)<.92 or minf(a.y,minf(b.y,c.y))<5.4 or maxf(a.y,maxf(b.y,c.y))>6.36:continue
  var pts=[a,b,c]
  if n.y<0.:
   pts.reverse()
   n=-n
  for p in pts:
   surface.set_normal(n)
   surface.set_uv(Vector2(-1.,1.))
   surface.add_vertex(p+Vector3.UP*.003)
  count+=1
 print("TW660 Rynek5 infill ",count)
 if count==0:return
 var mesh=MeshInstance3D.new()
 mesh.name=FINISH
 mesh.mesh=surface.commit()
 mesh.material_override=d.mat
 d.add_child(mesh)

static func inspect(space,d):
 var q=PhysicsRayQueryParameters3D.new()
 q.collision_mask=1
 q.hit_back_faces=true
 var world=d.get_parent()
 var grid=[]
 for i in 20:
  for j in 17:
   var x=169.17+.5*i
   var z=-42.19+.5*j
   q.from=Vector3(x,6.81,z)
   q.to=Vector3(x,4.91,z)
   var hit=space.intersect_ray(q)
   grid.append([x,z,str(world.get_path_to(hit.collider)),hit.position.y,hit.normal.y] if hit else [x,z])
 print("TW660 Rynek5 grid ",JSON.stringify(grid))
 # Cache nearby collision triangles for offline seam and ownership checks.
 var seen={}
 for row in grid:
  if row.size()<3 or seen.has(row[2]):continue
  var triangles=[]
  var body=world.get_node(row[2])
  for shape in body.get_children():
   if not shape is CollisionShape3D or not shape.shape is ConcavePolygonShape3D:continue
   var tr=shape.global_transform
   var verts=shape.shape.get_faces()
   for k in range(0,verts.size(),3):
    var a=tr*verts[k]
    var b=tr*verts[k+1]
    var c=tr*verts[k+2]
    if not REGION.intersects(Rect2(Vector2(a.x,a.z),Vector2.ZERO).expand(Vector2(b.x,b.z)).expand(Vector2(c.x,c.z))):continue
    triangles.append([[a.x,a.y,a.z],[b.x,b.y,b.z],[c.x,c.y,c.z]])
  seen[row[2]]=triangles
 print("TW660 Rynek5 walk ",JSON.stringify(seen))
