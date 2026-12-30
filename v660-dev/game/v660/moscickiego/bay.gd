extends RefCounted

# The Krakowska import has two raised sidewalk layers along nos. 6–8.
# Remove the narrow lower course and continue the asphalt to the kerb.
# Keep the four endpoints at the neighbouring junctions fixed.
const N=Vector3(-.35059851,0.,.93652586)
const O=Vector3(-203.594,0.,51.483)
const A=Vector3(-207.1474,-5.9523,46.7885)
const B=Vector3(-257.2248,-7.2178,34.8711)
const C=Vector3(-204.8659,-5.9155,54.4767)
const D=Vector3(-204.0745,-5.7998,55.9707)
const E=Vector3(-221.2206,-6.10984,49.12831)
const F=Vector3(-229.6072,-6.356505,45.77769)
const G=Vector3(-257.5345,-7.1217,35.5777)
const H=Vector3(-256.1027,-7.1929,31.8743)
const I=Vector3(-254.9565,-7.1674,28.8865)
const CUT={
 "asphalt650_3":[[A,B,H],[A,H,I]],
 "sidewalk650_3":[[C,E,F],[C,D,E],[C,F,B]],
 "sidewalk650_4":[[B,F,G]],
 "kerb650_3":[],
 "asphalt650_4":[[B,A,C]]
}

static func shifted(p,kerb=false):
 for q in [E,F]:
  if p.distance_to(q)<(.11 if kerb else .002):
   # Preserve the threshold edge of the walk while lowering the
   # kerb to a 14 cm reveal above the continuous asphalt surface.
   var target=p+N*(4.19-(q-O).dot(N))
   var level=Plane(A,B,C).intersects_ray(target+Vector3.UP,Vector3.DOWN)
   target.y=level.y+.138+(p.y-q.y)
   return target
 return p

static func matches(p,q):
 return absf(p.x-q.x)<.002 and absf(p.z-q.z)<.002

static func refit(node):
 var old=node.mesh
 var col=node.get_node(str(node.name)+"_col/CollisionShape3D")
 var tf=node.global_transform
 var inv=tf.affine_inverse()
 var mesh=ArrayMesh.new()
 var removed=0
 var moves=0
 for i in old.get_surface_count():
  var arrays=old.surface_get_arrays(i)
  var pts=arrays[Mesh.ARRAY_VERTEX]
  var ix=arrays[Mesh.ARRAY_INDEX]
  if ix==null or ix.is_empty():ix=PackedInt32Array(range(pts.size()))
  var result=PackedInt32Array()
  for j in range(0,ix.size(),3):
   var a=tf*pts[ix[j]]
   var omit=false
   if a.x> -259. and a.x< -203. and a.z>33. and a.z<57.:
    for tri in CUT[str(node.name)]:
     if matches(a,tri[0]) and matches(tf*pts[ix[j+1]],tri[1]) and matches(tf*pts[ix[j+2]],tri[2]):
      omit=true
      removed+=1
      break
   if not omit:
    for k in 3:result.append(ix[j+k])
  for j in pts.size():
   var p=tf*pts[j]
   if p.x< -230. or p.x> -221. or p.z<45. or p.z>50.:continue
   var moved=shifted(p,node.name=="kerb650_3")
   if p!=moved:
    pts[j]=inv*moved
    moves+=1
  arrays[Mesh.ARRAY_INDEX]=result
  arrays[Mesh.ARRAY_VERTEX]=pts
  mesh.add_surface_from_arrays(old.surface_get_primitive_type(i),arrays)
  mesh.surface_set_material(i,old.surface_get_material(i))
  mesh.surface_set_name(i,old.surface_get_name(i))
 if removed!=CUT[str(node.name)].size() or (node.name=="kerb650_3" and moves!=12):
  push_error("Sowinskiego topology "+str([node.name,removed,moves]))
  return false
 var shape=mesh.create_trimesh_shape()
 shape.backface_collision=col.shape.backface_collision
 col.shape=shape
 node.mesh=mesh
 return true

static func triangle(st,a,b,c):
 var n=(c-a).cross(b-a).normalized()
 for p in [a,b,c]:
  st.set_normal(n)
  st.set_uv(Vector2(.8 if n.y>.8 else -1.,1.))
  st.add_vertex(p)

static func build(d,legacy):
 for id in CUT:
  if not refit(legacy.get_node(id)):return false
 var plane=Plane(A,B,C)
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 triangle(st,A,H,I)
 triangle(st,A,B,H)
 triangle(st,B,A,C)
 var top=[D,shifted(E),shifted(F),G]
 var floor0=[]
 for p in top:
  var q=plane.intersects_ray(p+Vector3.UP,Vector3.DOWN)
  floor0.append(q)
 # Complete the lower course, the gutter and its vertical fascia.
 var u=floor0
 triangle(st,C,u[1],u[2])
 triangle(st,C,u[0],u[1])
 triangle(st,C,u[2],B)
 triangle(st,B,u[2],u[3])
 for i in 3:
  triangle(st,top[i],u[i+1],u[i])
  triangle(st,top[i],top[i+1],u[i+1])
 # The lower sidewalk layer of the original tile is 50 mm above
 # the asphalt on the three sides retained around the parking bay.
 # Close the ends against its exact vertices. Leave the two
 # level connections A–C and H–I to the next roads open.
 # Continue both vertical faces below no. 4. The imported kerb
 # is only a top strip, so its lower course needs a side wall too.
 var j=Vector3(-190.11859,-5.628463,60.75153)
 var k0=Vector3(-184.3763,-5.513875,63.08395)
 var l=Vector3(-187.30855,-5.520501,63.91195)
 var lower_d=Vector3(-204.0745,-5.852791,55.97071)
 # At the northern lip of Mościckiego the two approaches to Sowińskiego
 # share the asphalt's XZ coordinates but leave a 50 mm vertical gap.
 var nw=Vector3(-207.3247,-5.9552,43.6269)
 var ne=Vector3(-200.7679,-5.8505,46.2435)
 var lip=Vector3(-200.5943,-5.8478,49.339)
 var east=Vector3(-187.6613,-5.5776,54.8418)
 var end=Vector3(-182.6083,-5.4816,56.8943)
 for edge in [[C,u[0],.05,.04652],[u[3],B,.05324,.05],[B,H,.05,.05],[I,A,.05,.05],
    [j,C,.05,.05],[k0,j,.05,.05],[l,lower_d,.053,.053],
    [A,nw,.05,.05],[ne,lip,.05,.05],[lip,east,.05,.05],[east,end,.05,.05]]:
  var p=edge[0]
  var q=edge[1]
  var h=p+Vector3.UP*edge[2]
  var k=q+Vector3.UP*edge[3]
  triangle(st,p,h,q)
  triangle(st,h,k,q)
 var surface=MeshInstance3D.new()
 surface.name="MOS_Bay25"
 surface.mesh=st.commit()
 surface.material_override=d.mat
 d.add_child(surface)
 surface.create_trimesh_collision()
 var body=surface.get_child(0)
 body.name="MOS_Asphalt25"
 body.get_child(0).shape.backface_collision=true
 print("TW_MOS bay ",surface.mesh.get_faces().size()," ",floor0)
 return true
