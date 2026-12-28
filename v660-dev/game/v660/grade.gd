extends RefCounted

# A separate non-physical paving course in front of the school was
# 1.4-1.7 m higher than both the surveyed road and its walking surface.
static func align(d,world):
 var original=world.get_node("Walowa/Lower square and school street")
 var output=ArrayMesh.new()
 var inverse=original.global_transform.affine_inverse()
 var changed=0
 for i in original.mesh.get_surface_count():
  var arrays=original.mesh.surface_get_arrays(i)
  var vertices=arrays[Mesh.ARRAY_VERTEX]
  for j in vertices.size():
   var p=original.global_transform*vertices[j]
   if p.x<31. or p.z< -215.:continue
   var x=floorf(p.x)
   var z=floorf(p.z)
   var h=lerpf(lerpf(d.height(x,z),d.height(x+1.,z),p.x-x),lerpf(d.height(x,z+1.),d.height(x+1.,z+1.),p.x-x),p.z-z)
   if p.y<h+.11:continue
   p.y=h-.103
   vertices[j]=inverse*p
   changed+=1
  arrays[Mesh.ARRAY_VERTEX]=vertices
  output.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
  output.surface_set_material(i,original.mesh.surface_get_material(i))
 original.mesh=output
 print("TW660 Walowa adjusted paving ",changed)
