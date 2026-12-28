extends RefCounted

# Old window shader slots were generated separately from the wall. Retire only
# complete panes that overlap the new recessed passages, preserving all other IDs.
static func prepare(room:Node):
 for info in [["Krakowska 2 12D7",Vector3(-.485,0,6.202),Vector3(-40.83,0,23.57),22.94,1.05,2],["Krakowska 4 12D5",Vector3(-41.315,0,29.772),Vector3(-18.10,0,10.19),10.385,.99,4],["Krakowska 6 CEA3",Vector3(-59.415,0,39.962),Vector3(-27.88,0,15.45),15.969,1.15,2],["Krakowska 8 1291",Vector3(-99.05163,0,62.12864),Vector3(-23.42,0,13.38),0.,1.13,2]]:
  var node=room.find_child(info[0],true,false)
  var u:Vector3=info[2].normalized()
  var basis=Basis(u,Vector3.UP,u.cross(Vector3.UP))
  var tf=Transform3D(basis,info[1]+u*info[3]).affine_inverse()*node.global_transform
  var arr=node.mesh.surface_get_arrays(0)
  var v:PackedVector3Array=tf*arr[Mesh.ARRAY_VERTEX]
  var idx:PackedInt32Array=arr[Mesh.ARRAY_INDEX]
  var keep=PackedInt32Array()
  for j in range(0,idx.size(),3):
   var a=v[idx[j]]
   var b=v[idx[j+1]]
   var c=v[idx[j+2]]
   var center=(a+b+c)/3.
   if absf(center.z)<1.02 and center.y<2.1 and minf(a.x,minf(b.x,c.x))<info[4] and maxf(a.x,maxf(b.x,c.x))>-info[4]:continue
   keep.append(idx[j]);keep.append(idx[j+1]);keep.append(idx[j+2])
  print("Glass over portal ",info[0]," removed ",(idx.size()-keep.size())/3)
  if idx.size()-keep.size()!=info[5]*3:
   push_error("Check room layout "+info[0])
   continue
  arr[Mesh.ARRAY_INDEX]=keep
  var mesh=ArrayMesh.new()
  mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
  mesh.surface_set_material(0,node.mesh.surface_get_material(0))
  node.mesh=mesh
