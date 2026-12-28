extends RefCounted

# Preserve skin weights, vertex colours, indices and materials from the game.
var cache={}
func refine(sk,vehicle):
 var node=sk.get_child(0)
 var source=node.mesh
 if not source is ArrayMesh or source.get_surface_count()!=1 or source.get_blend_shape_count()!=0:return
 var key=source.get_instance_id()
 if cache.has(key):
  node.mesh=cache[key][1]
  return
 var a=source.surface_get_arrays(0)
 var v=a[Mesh.ARRAY_VERTEX]
 var normal=a[Mesh.ARRAY_NORMAL]
 var colors=a[Mesh.ARRAY_COLOR]
 if normal==null or colors==null or a[Mesh.ARRAY_BONES]==null:return
 if vehicle:
  var length_z=source.get_aabb().size.z*.5-.044
  var width=source.get_aabb().size.x*.5-.115
  var axle=sk.get_bone_global_rest(sk.find_bone("axle_front")).origin.z
  a[Mesh.ARRAY_INDEX]=close_ends(v,a[Mesh.ARRAY_INDEX],length_z)
  for i in v.size():
   var p=v[i]
   var x=absf(p.x)
   var z=absf(p.z)
   # Restrict the reshaping to the outer body above the belt line and the bumper corners.
   var corner=smoothstep(width*.50,width*.97,x)*smoothstep(length_z-.38,length_z,z)
   p.z-=signf(p.z)*corner*.054
   p.x-=signf(p.x)*corner*.021
   p.y+=smoothstep(.76,.83,p.y)*(1.-smoothstep(.87,1.14,p.y))*.031*(1.-smoothstep(.0,width,x))
   if p.y>1.17:
    p.y-=smoothstep(1.17,1.43,p.y)*smoothstep(width*.24,width*.88,x)*.037
   if x>width-.25 and p.y<.605 and Vector2(z-axle,p.y-.30).length()<.307:
    p.x+=signf(p.x)*.012
   v[i]=p
 else:
  var shoulder=sk.get_bone_global_rest(sk.find_bone("armR")).origin
  var hip=sk.get_bone_global_rest(sk.find_bone("hip")).origin
  var head=sk.get_bone_global_rest(sk.find_bone("head")).origin
  for i in v.size():
   var p=v[i]
   var x=absf(p.x)
   var cap=smoothstep(shoulder.y-.12,shoulder.y+.02,p.y)*(1.-smoothstep(shoulder.y+.03,head.y,p.y))
   var outer=smoothstep(.086,shoulder.x+.061,x)
   p.y-=cap*outer*.056
   p.x-=signf(p.x)*outer*cap*.019
   # Narrow the waist, then shape the calf and ankle below the knee.
   var waist=1.-smoothstep(.0,.195,absf(p.y-hip.y-.12))
   if x<shoulder.x-.027 and p.y>hip.y-.025:
    p.x*=1.-.065*waist
    p.z*=1.-.045*waist
   if p.y>.12 and p.y<.455:
    var shin=sk.get_bone_global_rest(sk.find_bone("shinR")).origin.x
    var shape=.92+.17*smoothstep(.14,.34,p.y)-.09*smoothstep(.34,.455,p.y)
    p.x=signf(p.x)*(shin+(x-shin)*shape)
    p.z=p.z*shape-.012*sin((p.y-.12)*PI/.335)
   v[i]=p
 # Blend adjacent face normals only on shallow angles. Keep sharp panel edges.
 var ids=a[Mesh.ARRAY_INDEX]
 var accumulated=PackedVector3Array()
 accumulated.resize(v.size())
 for k in range(0,ids.size(),3):
  var i=ids[k]
  var j=ids[k+1]
  var l=ids[k+2]
  var face=(v[l]-v[i]).cross(v[j]-v[i]).normalized()
  for idx in [i,j,l]:
   if face.dot(normal[idx])>.51:accumulated[idx]+=face
 for i in v.size():
  if accumulated[i].length_squared()>.01:
   normal[i]=normal[i].lerp(accumulated[i].normalized(),.48).normalized()
 a[Mesh.ARRAY_NORMAL]=normal
 a[Mesh.ARRAY_VERTEX]=v
 var result=ArrayMesh.new()
 result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
 result.surface_set_material(0,source.surface_get_material(0))
 result.surface_set_name(0,source.surface_get_name(0))
 result.set_meta("tw_refined",true)
 cache[key]=[source,result]
 node.mesh=result

# Close the open strip between the end panel and bonnet/boot, using existing
# skinned boundary vertices. Reject unfamiliar cross sections.
func close_ends(v,ids,half_length):
 for end in [-1,1]:
  var rim=[]
  for i in v.size():
   var p=v[i]
   if absf(p.z*end-half_length)>.004 or p.y<.71:continue
   var duplicate=false
   for j in rim:
    if p.distance_to(v[j])<.001:duplicate=true
   if not duplicate:rim.append(i)
  if rim.size()!=7:continue
  rim.sort_custom(func(i,j):return v[i].x<v[j].x)
  if v[rim[3]].y<v[rim[0]].y+.03:continue
  for k in range(1,6):
   var tri=[rim[0],rim[k],rim[k+1]]
   if end<0:tri.reverse()
   ids.append_array(PackedInt32Array(tri))
 return ids
