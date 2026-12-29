extends SceneTree
var failures=0

func check(ok,msg):
 print("PASS " if ok else "FAIL ",msg)
 if not ok:failures+=1

func _initialize():call_deferred("run")

func anchored_frost():
 # Probe a level branch and a nearly vertical one. The least inner radius
 # of the five-sided wood is 0.809 of the circumscribed radius.
 var sample=preload("res://k63/street.gd").PlazaLinden.new()
 for axis in [Vector3.RIGHT,Vector3(.06,.98,.12).normalized()]:
  var line=[]
  for i in 7:line.append(axis*i*.12)
  sample.begin()
  sample.snow_on_limb(line,.025,.008)
  var points=sample.st.commit_to_arrays()[Mesh.ARRAY_VERTEX]
  if points.size()!=21:return false
  var exposed=false
  for i in 7:
   var radius=lerpf(.008,.025,pow(1.-i/6.,.87))
   for j in 3:
    var ratio=points[i*3+j].distance_to(line[i])/radius
    if (j!=1 or i==0 or i==6) and ratio>.80:return false
    if ratio>1.:exposed=true
  if exposed!=(axis==Vector3.RIGHT):return false
 return true

func run():
 change_scene_to_file("res://world/walk.tscn")
 for i in 12:await process_frame
 var a=current_scene.get_node("CityLife").environment
 var tree=current_scene.get_node("City/Linden 9228493124")
 var linden=a.street.linden
 check(linden!=null,"Surveyed plaza linden active")
 if not linden:quit(1);return
 var crown=tree.get_node("TW_Twigs")
 var frost=tree.get_node("TW_LindenFrost")
 check(tree.mesh.get_surface_count()==6,"Original five foliage surfaces retained alongside the main stem")
 check(linden.leaves==400 and linden.ring_heights.size()==48,"Leaf blades and forty-eight clay blocks built")
 check(frost.mesh.get_surface_count()==1 and frost.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"One winter draw without an extra shadow pass")
 var frost_atlas=frost.mesh.surface_get_material(0).albedo_texture
 check(frost_atlas!=null and frost_atlas.get_image().has_mipmaps(),"Filtered grain without unbounded detail")
 var small=crown.mesh.get_faces().size()/3
 var drifts=frost.mesh.get_faces().size()/3
 print("LINDEN triangles ",small," + ",drifts)
 check(small+drifts<41000,"Twig, foliage and snow triangle budget")
 var vertices=frost.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
 var continuous=true
 for j in 14:
  if vertices[j].distance_to(vertices[144*14+j])>.0001:continuous=false
 var grounded=true
 var covered=true
 var unwrapped=true
 var uvs=frost.mesh.surface_get_arrays(0)[Mesh.ARRAY_TEX_UV]
 for i in 145:
  var end=tree.global_transform*vertices[i*14+13]
  for k in [4,5,6,7]:
   var p=tree.global_transform*vertices[i*14+k]
   var relative=p.y-.014596*p.x+.026497*p.z-.085
   var block=i/3
   var height=linden.ring_heights[block%48]
   if i%3==0:height=maxf(height,linden.ring_heights[posmod(block-1,48)])
   if relative<1.19*height+.001:covered=false
  for k in range(7,12):
   var j=i*14+k
   if uvs[j].distance_to(uvs[j+1])<.76*vertices[j].distance_to(vertices[j+1]):unwrapped=false
  if end.y>.014596*end.x-.026497*end.z+.084:grounded=false
 check(covered,"Inner and outer snow lips above all 48 bricks, including their joints")
 check(unwrapped,"Steep drift texture follows profile length")
 check(continuous and grounded,"Closed planting bed with drift margins below surveyed grade")
 var finite=true
 for mesh in [crown.mesh,frost.mesh]:
  var data=mesh.surface_get_arrays(0)
  for v in data[Mesh.ARRAY_VERTEX]:
   if not v.is_finite():finite=false
  for n in data[Mesh.ARRAY_NORMAL]:
   if not n.is_finite() or n.length_squared()<.9:finite=false
 check(finite,"Finite vertices and normals")
 check(anchored_frost(),"Snow crests taper inside the wood and collect on exposed horizontal limbs")
 var state=linden.winter
 var base_mesh=tree.mesh
 var tree_transform=tree.global_transform
 for cold in [false,true,false,true]:
  linden.season(cold)
  check(frost.visible==cold and linden.mat.albedo_texture==linden.layers[int(cold)],"Seasonal ground and leaves "+str(cold))
  check(tree.mesh==base_mesh and tree.global_transform==tree_transform,"Unchanged trunk and tree transform")
 linden.season(state)
 quit(1 if failures else 0)
