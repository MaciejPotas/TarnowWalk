extends RefCounted

# Split only the surveyed wall faces that intersect an entrance. Preserve the
# sloping wall outline, all unaffected triangles, and the original walk surface.
static func part(poly:Array, axis:int, limit:float, less:bool)->Array:
 var result=[]
 for k in poly.size():
  var a:Vector3=poly[k]
  var b:Vector3=poly[(k+1)%poly.size()]
  var da=a[axis]-limit
  var db=b[axis]-limit
  if (da<=0 if less else da>=0):result.append(a)
  if da*db<0:result.append(a.lerp(b,da/(da-db)))
 return result

static func emit(dst:PackedVector3Array,poly:Array,tr:Transform3D):
 for k in range(2,poly.size()):
  var a:Vector3=poly[0]
  var b:Vector3=poly[k-1]
  var c:Vector3=poly[k]
  if (b-a).cross(c-a).length_squared()>0.0000001:
   dst.append(tr*a)
   dst.append(tr*b)
   dst.append(tr*c)

static func barrier(body:StaticBody3D,tr:Transform3D,pos:Vector3,size:Vector3):
 var node=CollisionShape3D.new()
 var shape=BoxShape3D.new()
 shape.size=size
 node.shape=shape
 node.transform=tr*Transform3D(Basis.IDENTITY,pos)
 body.add_child(node)

static func apply(world:Node,folder:Node):
 var node=world.get_node("City/District walls/CollisionShape3D")
 var orig:ConcavePolygonShape3D=node.shape
 var faces=node.global_transform*orig.get_faces()
 var body=StaticBody3D.new()
 body.name="PassageWalls"
 for item in [[Vector3(-.485,0,6.202),Vector3(-40.83,0,23.57),22.94,1.04,1.54,-3.29,-.284,-.69],[Vector3(-41.315,0,29.772),Vector3(-18.10,0,10.19),10.385,.957,1.73,-4.08,0.,-1.6],[Vector3(-59.415,0,39.962),Vector3(-27.88,0,15.45),15.969,1.061,.958,-3.96,0.,-2.27],[Vector3(-99.05163,0,62.12864),Vector3(-23.42,0,13.38),0.,1.16,.22,-12.71,0.,-2.94],[Vector3(-99.05163,0,62.12864),Vector3(-23.42,0,13.38),0.,1.16,.22,-12.71,-12.66,-2.94]]:
  var u:Vector3=item[1].normalized()
  var tr=Transform3D(Basis(u,Vector3.UP,u.cross(Vector3.UP)),item[0]+u*item[2])
  var inv=tr.affine_inverse()
  var next=PackedVector3Array()
  var count=0
  var w:float=item[3]
  var back:float=item[5]
  var floor_y:float=item[7]
  for i in range(0,faces.size(),3):
   var a=inv*faces[i]
   var b=inv*faces[i+1]
   var c=inv*faces[i+2]
   if maxf(absf(a.z-item[6]),maxf(absf(b.z-item[6]),absf(c.z-item[6])))<(.095 if item[6]<-12 else .022) and minf(a.x,minf(b.x,c.x))<w and maxf(a.x,maxf(b.x,c.x))>-w and minf(a.y,minf(b.y,c.y))<item[4]:
    count+=1
    var triangle=[a,b,c]
    emit(next,part(triangle,0,-w,true),tr)
    emit(next,part(triangle,0,w,false),tr)
    var center=part(part(triangle,0,-w,false),0,w,true)
    emit(next,part(center,1,item[4],false),tr)
   else:
    next.append(faces[i]);next.append(faces[i+1]);next.append(faces[i+2])
  if count!=2:
   push_error("Unexpected wall topology, retaining originals")
   body.free()
   return
  faces=next
  if item[6]<-12:continue
  for s in [-1,1]:
   barrier(body,tr,Vector3((w+.06)*s,floor_y+1.6,(back+.72)*.5),Vector3(.12,4.,.72-back))
  if back>-10:barrier(body,tr,Vector3(0,floor_y+1.65,back-.08),Vector3(2*w+.2,4.2,.16))
  barrier(body,tr,Vector3(0,item[4]+.08,(back+.49)*.5),Vector3(2*w+.15,.16,.49-back))
 var copy=orig.duplicate()
 copy.set_faces(node.global_transform.affine_inverse()*faces)
 node.shape=copy
 # The original south edge of the old district crossed the new K6 pavement.
 # Keep the eastern part, terminating inside the solid building before the arch.
 for edge in world.get_node("WalkBoundary").get_children():
  if not edge.shape is BoxShape3D:continue
  var half_length=edge.shape.size.x*.5
  var a=edge.transform*Vector3(half_length,0,0)
  var b=edge.transform*Vector3(-half_length,0,0)
  if absf(a.z-47.26915)<.02 and absf(a.x+78.1142)<.02 and absf(b.x-75.08483)<.02:
   var inside=a.lerp(b,(-68.7-a.x)/(b.x-a.x))
   edge.shape=edge.shape.duplicate()
   edge.shape.size=Vector3(inside.distance_to(b),edge.shape.size.y,edge.shape.size.z)
   edge.position=(inside+b)*.5
   print("K63 boundary ends at ",inside)
   break
 barrier(body,Transform3D(Basis(Vector3(-27.88,0,15.45).normalized(),Vector3.UP,Vector3(-15.45,0,-27.88).normalized()),Vector3(-59.415,0,39.962)),Vector3(15.406,-.77,.237),Vector3(1.16,3.33,.142))
 folder.add_child(body)
 print("K63 passage walls ",orig.get_faces().size()," -> ",faces.size())
