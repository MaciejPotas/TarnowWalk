extends RefCounted

# DD51. CityGML ID-1263-289CB8DD-DD51-049C-E053-CC2BA8C00B14.
# Register the roof to its retained step at x=176.053. Keep A944's
# existing facade layout, including the recessed windows and doors.
const A=Vector2(155.062,-76.768)
const B=Vector2(175.949,-83.44)
const C=Vector2(156.254,-72.662)
const D=Vector2(194.623,-84.381)
const START=Vector2(157.955,-78.408)
const Y0=5.854
const STEP=Vector3(174.552,20.98,-82.994)
const JOIN=Vector3(176.053,21.11,-78.992)
const EAVE=[
 Vector3(157.955,17.687,-78.408),Vector3(158.105,17.827,-77.978),
 Vector3(159.575,19.257,-73.558),Vector3(169.045,18.997,-77.008),
 Vector3(171.845,18.997,-77.758),Vector3(172.435,18.987,-77.938),
 Vector3(176.053,18.967,-78.992)]
# Contiguous batches in the original A944 mesh, bounds in triangles.
const BATCH={"ivory":[348,876],"stone60":[948,2364],"reflection":[4,10],
 "oak60":[72,156],"Render A944":[78,192],"glass60":[22,56],
 "frame60":[528,1380],"wood60":[26,52],"brass60":[20,40]}

static func refit(node):
 var src=node.mesh
 var result=ArrayMesh.new()
 var old=(B-A).normalized()
 var axis=(B-START).normalized()
 var dx=B.distance_to(START)/B.distance_to(A)
 var dy=(17.687-5.912)/(18.819-5.912)
 var rotation=Basis(Vector3.UP,-old.angle_to(axis))
 var count=0
 for i in src.get_surface_count():
  var mat=src.surface_get_material(i)
  var span=BATCH[mat.resource_name]
  var arr=src.surface_get_arrays(i)
  var ids=arr[Mesh.ARRAY_INDEX]
  var p=arr[Mesh.ARRAY_VERTEX]
  var normals=arr[Mesh.ARRAY_NORMAL]
  var tangents=arr[Mesh.ARRAY_TANGENT]
  if ids==null or ids.is_empty():ids=PackedInt32Array(range(p.size()))
  var moved={}
  for k in range(3*span[0],3*span[1]):
   var j=ids[k]
   if moved.has(j):continue
   moved[j]=true
   var w=node.to_global(p[j])
   var diff=Vector2(w.x,w.z)-A
   var u=diff.dot(old)
   var depth=old.cross(diff)
   if absf(depth)>.61 or u<-.21 or u>22.16:return null
   var xy=START+axis*(dx*u)+Vector2(-axis.y,axis.x)*depth
   var y=5.912+(w.y-5.912)*dy
   # The original projecting cornice extended above the surveyed roof.
   # Trim only its upper lip, leaving the window heads and wall intact.
   if mat.resource_name=="ivory" and w.y>18.84:y-=.08
   p[j]=node.to_local(Vector3(xy.x,y,xy.y))
   normals[j]=rotation*normals[j]
   if tangents!=null:
    var t=rotation*Vector3(tangents[4*j],tangents[4*j+1],tangents[4*j+2])
    for h in 3:tangents[4*j+h]=t[h]
  count+=span[1]-span[0]
  arr[Mesh.ARRAY_VERTEX]=p
  arr[Mesh.ARRAY_NORMAL]=normals
  arr[Mesh.ARRAY_TANGENT]=tangents
  if mat.resource_name=="Render A944":
   # Replace the two blank chords with the individual measured returns.
   for k in range(192*3,204*3,3):
    if maxf(node.to_global(p[ids[k]]).z,maxf(node.to_global(p[ids[k+1]]).z,node.to_global(p[ids[k+2]]).z))< -73.:return null
   arr[Mesh.ARRAY_INDEX]=ids.slice(0,192*3)+ids.slice(204*3)
  result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
  result.surface_set_material(i,mat)
 if count!=3080:return null
 return result

static func junction():
 var ax=(B-START).normalized()
 var foot=START+ax*ax.dot(Vector2(STEP.x,STEP.z)-START)
 return Vector3(foot.x,STEP.y,foot.y)

static func cut_roof(node):
 var src=node.mesh
 var result=ArrayMesh.new()
 var removed=[0,0]
 for i in src.get_surface_count():
  var mat=src.surface_get_material(i)
  var arr=src.surface_get_arrays(i)
  if mat.resource_name=="tile60":
   var p=node.global_transform*arr[Mesh.ARRAY_VERTEX]
   var ids=arr[Mesh.ARRAY_INDEX]
   if ids==null or ids.is_empty():ids=PackedInt32Array(range(p.size()))
   var keep=PackedInt32Array()
   for k in range(0,ids.size(),3):
    var lo=INF
    var hi=-INF
    var west=INF
    for j in 3:
     var v=p[ids[k+j]]
     lo=minf(lo,v.y)
     hi=maxf(hi,v.y)
     west=minf(west,v.x)
    if hi<19.3:removed[0]+=1
    elif west<172.5 and lo>21.686 and hi<21.696:removed[1]+=1
    else:keep.append_array(ids.slice(k,k+3))
   arr[Mesh.ARRAY_INDEX]=keep
   var local=arr[Mesh.ARRAY_VERTEX]
   for i0 in p.size():
    if p[i0].distance_to(STEP)<.004:local[i0]=node.to_local(junction())
   arr[Mesh.ARRAY_VERTEX]=local
  result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
  result.surface_set_material(i,mat)
 return result if removed==[7,3] else null

static func trim_collision(hit):
 var pts=hit.shape.get_faces()
 var kept=PackedVector3Array()
 var counts=[0,0,0]
 for k in range(0,pts.size(),3):
  var w=hit.global_transform*pts[k]
  var omit=false
  if w.x>=155. and w.x<194.64 and w.z>=-84.4 and w.z< -72.6:
   var borders=[[A,B],[A,C],[C,D]]
   for i in 3:
    var match_bits=0
    for j in 3:
     var v=hit.global_transform*pts[k+j]
     var xy=Vector2(v.x,v.z)
     if xy.distance_to(borders[i][0])<.009:match_bits|=1
     elif xy.distance_to(borders[i][1])<.009:match_bits|=2
     else:
      match_bits=0
      break
    if match_bits==3:
     counts[i]+=1
     omit=true
     break
  if not omit:
   for j in 3:kept.append(pts[k+j])
 if counts!=[2,2,2]:
  push_error("Rynek2 old collision "+str(counts))
  return false
 var shape=hit.shape.duplicate()
 shape.set_faces(kept)
 hit.shape=shape
 return true

static func panel(tool,a,b,ya=Y0,yb=Y0):
 var bottom=Vector3(a.x,ya,a.z)
 var end=Vector3(b.x,yb,b.z)
 var axis=Vector3(b.x-a.x,0.,b.z-a.z).normalized()
 var normal=axis.cross(Vector3.UP)
 for p in [bottom,a,b,bottom,b,end]:
  tool.set_normal(normal)
  tool.set_uv(Vector2((p-bottom).dot(axis),Y0-p.y)*.302)
  tool.add_vertex(p)

static func build(d,world):
 var wing=world.get_node("approaches/A944 Rynek 2")
 var main=world.get_node("Rynek/Rynek 02")
 var facade=refit(wing)
 var roof=cut_roof(main)
 if not facade or not roof:
  push_error("Rynek2 source did not match")
  return
 if not trim_collision(world.get_node("approaches/Approach walls/CollisionShape3D")):return
 var plaster
 for i in wing.mesh.get_surface_count():
  if wing.mesh.surface_get_material(i).resource_name=="Render A944":plaster=wing.get_active_material(i)
 wing.mesh=facade
 main.mesh=roof
 var wall=SurfaceTool.new()
 wall.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in EAVE.size()-1:panel(wall,EAVE[i],EAVE[i+1])
 var crest=Vector3(185.915,25.34,-81.848)
 panel(wall,JOIN,crest)
 panel(wall,crest,Vector3(D.x,21.42,D.y))
 # The corner of the original front block anchors the short stepped wall.
 var seam=junction()
 var valley=Vector3(seam.x,17.687,seam.z)
 panel(wall,JOIN,seam,EAVE[-1].y,valley.y)
 panel(wall,Vector3(B.x,21.58,B.y),seam,17.687,17.687)
 var mesh=MeshInstance3D.new()
 mesh.name="Survey"
 wall.generate_tangents()
 mesh.mesh=wall.commit()
 mesh.mesh.surface_set_material(0,plaster)
 var contacts=mesh.mesh.get_faces()
 var start3=Vector3(START.x,5.912,START.y)
 var b3=Vector3(B.x,5.912,B.y)
 var top3=Vector3(B.x,17.687,B.y)
 contacts.append_array(PackedVector3Array([start3,b3,top3,start3,top3,EAVE[0]]))
 var tile=SurfaceTool.new()
 tile.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in EAVE.size()-1:
  var a=EAVE[i]
  var b=EAVE[i+1]
  for v in ([valley,a,b] if (a-valley).cross(b-valley).y<0. else [valley,b,a]):tile.add_vertex(v)
 tile.generate_normals()
 tile.commit(mesh.mesh)
 mesh.mesh.surface_set_material(1,d.roof_material("854b3e"))
 var body=StaticBody3D.new()
 body.name="MarketWing_DD51"
 var collider=CollisionShape3D.new()
 var shape=ConcavePolygonShape3D.new()
 shape.backface_collision=true
 shape.set_faces(contacts)
 collider.shape=shape
 body.add_child(collider)
 body.add_child(mesh)
 d.add_child(body)
 print("TW660 Rynek2 fitted ",JSON.stringify([3080,12,7,3,6,contacts.size()/3]))

static func inspect(space,ring,front):
 var q=PhysicsRayQueryParameters3D.new()
 q.collision_mask=1
 q.hit_back_faces=true
 for edge in [7,8,9,10,11,12,13]:
  var a=ring[edge-1]
  var b=ring[edge]
  var n=(b-a).normalized().orthogonal()
  var offset=Vector3(n.x,0.,n.y)*.15
  var hits=[]
  for i in range(1,20):
   var xy=a.lerp(b,i*.05)
   for y in [7.78,10.64,14.4,17.31]:
    var p=Vector3(xy.x,y,xy.y)
    q.from=p+offset
    q.to=p-offset
    var hit=space.intersect_ray(q)
    hits.append([str(hit.collider.name),p.distance_to(hit.position)] if hit else null)
  print("TW660 Rynek2 side ",JSON.stringify([edge,hits]))
 var freed=[]
 for i in range(1,20):
  var xy=A.lerp(C,i*.05)
  q.from=Vector3(xy.x-.38,8.35,xy.y)
  q.to=Vector3(xy.x+.38,8.35,xy.y)
  var hit=space.intersect_ray(q)
  freed.append(str(hit.collider.name) if hit else "")
 print("TW660 Rynek2 previous ",JSON.stringify(freed))
 # Record the outermost contact against the modelled shop independently
 # of the angle difference between the GML and OSM front lines.
 var profile=[]
 for i in range(1,71):
  var u=i*.2
  for y in [1.32,2.18]:
   q.from=front.to_global(Vector3(u,y,1.22))
   q.to=front.to_global(Vector3(u,y,-.8))
   var hit=space.intersect_ray(q)
   profile.append([u,y,str(hit.collider.name),front.to_local(hit.position).z] if hit else null)
 print("TW660 Rynek2 frontage ",JSON.stringify(profile))
 var extra=[]
 for i in range(1,71):
  var u=i*.2-.1
  for y in [.52,.97,1.58,1.91,2.52,2.97]:
   q.from=front.to_global(Vector3(u,y,1.22))
   q.to=front.to_global(Vector3(u,y,-.8))
   var hit=space.intersect_ray(q)
   extra.append([u,y,str(hit.collider.name),front.to_local(hit.position).z] if hit else null)
 print("TW660 Rynek2 staggered ",JSON.stringify(extra))
 var canopy=[]
 for i in 3:
  var x=14.168232*(.122+.141*i)
  for depth in [.84,1.173,1.78,2.401]:
   q.from=front.to_global(Vector3(x,1.41,depth))
   q.to=front.to_global(Vector3(x,4.1,depth))
   var hit=space.intersect_ray(q)
   canopy.append([x,depth,str(hit.collider.name),front.to_local(hit.position).y] if hit else null)
 print("TW660 Rynek2 canopy ",JSON.stringify(canopy))
