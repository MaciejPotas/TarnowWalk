extends RefCounted

# Rynek 5, DD20, courtyard. The measured roof retains five vertices
# where A608's two vertical chords used only the endpoints and apex.
# Meet the existing tile60 roof, including its horizontal underside.
const EDGE=[
 Vector3(177.047,16.65,-39.694),Vector3(175.718,16.139,-39.302),
 Vector3(175.039,16.135,-39.774),Vector3(174.977,16.135,-40.206),
 Vector3(176.637,16.614,-40.839)]
const BASE=5.396
const NAME="Rynek05Courtyard"

static func anchor(v):
 for j in [0,2,4]:
  if Vector2(v.x,v.z).distance_squared_to(Vector2(EDGE[j].x,EDGE[j].z))<.000064:return j
 return -1

static func build(d,world):
 var node=world.get_node("approaches/A608 Rynek 5")
 var source=node.mesh
 var out=ArrayMesh.new()
 var removed=0
 var plaster=null
 for i in source.get_surface_count():
  var arr=source.surface_get_arrays(i)
  var material=source.surface_get_material(i)
  if material.resource_name=="Render A608":
   plaster=node.get_active_material(i)
   var verts=arr[Mesh.ARRAY_VERTEX]
   var indices=arr[Mesh.ARRAY_INDEX]
   if indices==null or indices.is_empty():indices=PackedInt32Array(range(verts.size()))
   var keep=PackedInt32Array()
   for k in range(0,indices.size(),3):
    var u=anchor(node.to_global(verts[indices[k]]))
    var v=anchor(node.to_global(verts[indices[k+1]]))
    var w=anchor(node.to_global(verts[indices[k+2]]))
    if mini(u,mini(v,w))>=0 and maxi(u,maxi(v,w))-mini(u,mini(v,w))==2:
     removed+=1
    else:
     for j in 3:keep.append(indices[k+j])
   arr[Mesh.ARRAY_INDEX]=keep
  out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
  out.surface_set_material(i,material)
 if removed!=8 or plaster==null:
  push_error("Rynek 5 wall selection "+str(removed))
  return
 node.mesh=out
 var surface=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var span=0.
 for i in 4:
  var a=EDGE[i]
  var b=EDGE[i+1]
  var bottom=Vector3(a.x,BASE,a.z)
  var end=Vector3(b.x,BASE,b.z)
  var axis=(end-bottom).normalized()
  var normal=Vector3.UP.cross(axis)
  if normal.dot((a+b)*.5-Vector3(176.66,16.,-40.22))<0.:normal=-normal
  var vertices=[bottom,a,b,bottom,b,end]
  if normal.dot((b-bottom).cross(a-bottom))<0.:vertices.reverse()
  for v in vertices:
   surface.set_uv(Vector2(span+(v-bottom).dot(axis),BASE-v.y)*.302)
   surface.set_normal(normal)
   surface.add_vertex(v)
  span+=bottom.distance_to(end)
 surface.generate_tangents()
 var mesh=MeshInstance3D.new()
 mesh.name=NAME
 mesh.mesh=surface.commit()
 mesh.material_override=plaster
 d.add_child(mesh)
 var collision=StaticBody3D.new()
 collision.name="MarketWing_DD20"
 var shape=CollisionShape3D.new()
 shape.shape=mesh.mesh.create_trimesh_shape()
 shape.shape.backface_collision=true
 collision.add_child(shape)
 d.add_child(collision)
 print("TW660 Rynek5 faces ",JSON.stringify([removed,mesh.mesh.get_faces().size()/3]))

static func inspect(space,d,ring):
 preload("res://v660/rynek5_ground.gd").inspect(space,d)
 var q=PhysicsRayQueryParameters3D.new()
 q.collision_mask=1
 q.hit_back_faces=true
 var mesh=d.get_node(NAME)
 var triangles=mesh.mesh.get_faces()
 for index in range(13,17):
  var a=ring[index-1]
  var b=ring[index]
  var n=(b-a).normalized().orthogonal()
  var delta=Vector3(n.x,0.,n.y)*.077
  var result=[]
  for j in range(1,20):
   var mid=a.lerp(b,j*.05)
   for h in [7.28,8.61,11.55,15.77]:
    var p=Vector3(mid.x,h,mid.y)
    q.from=p+delta
    q.to=p-delta
    var hit=space.intersect_ray(q)
    var error=INF
    for k in range(0,triangles.size(),3):
     var pt=Geometry3D.segment_intersects_triangle(q.from,q.to,triangles[k],triangles[k+1],triangles[k+2])
     if pt!=null:error=minf(error,p.distance_to(pt))
    result.append([str(hit.collider.name),p.distance_to(hit.position),error] if hit else null)
  print("TW660 Rynek5 edge ",JSON.stringify([index,result]))
