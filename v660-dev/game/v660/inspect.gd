extends RefCounted

# Probe actual visible geometry and physics by independently sampling street elevations.
# Results are technical evidence only. They are never visual or architectural PASS.
static func run(env,path):
 var world=env.city.get_parent()
 var space=env.get_world_3d().direct_space_state
 var query=PhysicsRayQueryParameters3D.create(Vector3.ZERO,Vector3.DOWN,1,[env.walker.get_rid()])
 var plan=JSON.parse_string(FileAccess.get_file_as_string("res://v660/parcels.json"))
 var output=FileAccess.open(path+"/parcels.jsonl",FileAccess.WRITE)
 var aliases=JSON.parse_string(FileAccess.get_file_as_string("res://v660/aliases.json"))
 var asset_log=FileAccess.open(path+"/utility.csv",FileAccess.WRITE)
 asset_log.store_line("x,z,y,path")
 for xi in range(157,219,2):
  for zi in range(-353,-318,2):
   query.from=Vector3(xi,57.,zi)
   query.to=Vector3(xi,-16.,zi)
   var roof_hit=space.intersect_ray(query)
   if not roof_hit.is_empty():
    asset_log.store_csv_line(PackedStringArray([str(xi),str(zi),str(roof_hit.position.y),str(roof_hit.collider.get_path())]))
 asset_log.close()
 var assets=[]
 for n in world.find_children("*","MeshInstance3D",true,false):
  if not n.mesh or not n.is_visible_in_tree():continue
  var b=n.global_transform*n.get_aabb()
  if b.size.y<1.6 or b.size.x>155 or b.size.z>155:continue
  assets.append([n,b])
 for item in plan:
  var key=item[0]
  var outline=PackedVector2Array()
  for point in item[1]:outline.append(Vector2(point[0],point[1]))
  var limits=Rect2(outline[0],Vector2.ZERO)
  for point in outline:limits=limits.expand(point)
  var matches=[]
  var selected=world.get_node_or_null(NodePath(item[2])) if item[2]!="" else null
  # Kiosk panels and the courtyard manor are split by material in the source.
  if key=="1290":selected=world.get_node_or_null("Krakowska/render650_298")
  if key=="osm-1032365483":
   var surfaces=0
   for num in 4:
    var s=world.get_node_or_null("K63/Kiosk_"+str(num))
    if s and s.mesh and s.is_visible_in_tree():
     var rect=s.global_transform*s.get_aabb()
     if limits.has_point(Vector2(rect.get_center().x,rect.get_center().z)):surfaces+=1
   if surfaces==4:selected=world.get_node_or_null("K63/Kiosk_1")
  if not selected:selected=world.get_node_or_null("OldTownEast/Lot_"+key)
  if not selected and aliases.has(key):
   var shared=world.get_node_or_null("OldTownEast/Lot_"+aliases[key])
   if shared:
    # Bind the alternate OSM id only when its collider actually occupies the
    # mapped lot. Never use a contact with a neighbouring party wall.
    for shape in shared.get_children():
     if not shape is CollisionShape3D or not shape.shape is ConcavePolygonShape3D:continue
     var hit_count=0
     for corner in outline:
      var on_surface=false
      for v in shape.shape.get_faces():
       var q=shape.global_transform*v
       if corner.distance_to(Vector2(q.x,q.z))<.55:
        on_surface=true
        break
      if on_surface:hit_count+=1
     if hit_count>=maxi(3,ceili(outline.size()*.6)):selected=shared
  if selected and selected.has_node("Envelope"):selected=selected.get_node("Envelope")
  if selected:item[2]=str(world.get_path_to(selected))
  var material_issues=[]
  var walls=0
  var exact=0
  var gaps=[]
  var ownership={}
  var local_body=world.get_node_or_null("OldTownEast/Shell_"+key)
  if not local_body:local_body=world.get_node_or_null("OldTownEast/Lot_"+key)
  var district=world.get_node("OldTownEast")
  var ground=preload("res://v660/promenade.gd")
  var floors=0
  var discrepancy=[]
  var visited=0
  var bounds=[]
  var collision_names={}
  var references=[]
  for i in outline.size():
   var first=outline[i-1]
   var last=outline[i]
   if first.distance_to(last)<1.:continue
   var normal=(last-first).normalized().orthogonal()
   var center=(first+last)*.5
   if Geometry2D.is_point_in_polygon(center+normal*.33,outline):normal=-normal
   # A long cast can touch an adjacent structure and miss this wall.
   # Test the surveyed position from both sides at actual ground + 1.41 m.
   var seam=Vector3(center.x,0.,center.y)
   seam.y=ground.floor_sample(district,seam)+1.41
   if key=="osm-1036649354":
    # The archived OSM rectangle follows the overhanging canopy.
    # Check the measured recessed wall in the kiosk coordinate system.
    var shop=world.get_node("OldTownEast/DH_Swit_DE03")
    var direction=shop.global_basis.inverse()*Vector3(normal.x,0.,normal.y)
    var inset=Vector3(1.908*signf(direction.x),0.,0.) if absf(direction.x)>.7 else Vector3(0.,0.,1.681*signf(direction.z))
    seam=shop.to_global(Vector3(3.794,1.635,8.305)+inset)
   var delta=Vector3(normal.x,0.,normal.y)*.176
   var direct=false
   for side in [1.,-1.]:
    query.from=seam+side*delta
    query.to=seam-side*delta
    var omit=query.exclude
    var skipped=omit.duplicate()
    while true:
     var hd=space.intersect_ray(query)
     if not hd or skipped.has(hd.rid):break
     var name_hit=str(world.get_path_to(hd.collider))
     var external=name_hit.begins_with("OldTownEast/Lot_") or name_hit.begins_with("OldTownEast/Shell_")
     var other=hd.collider!=local_body if local_body else external and not name_hit.ends_with("_"+str(aliases.get(key,key)))
     if key=="osm-1036649354":other=not name_hit.begins_with("OldTownEast/DH_Swit_DE03/")
     if absf(hd.normal.y)>.48 or other:
      skipped.append(hd.rid)
      query.exclude=skipped
      continue
     ownership[name_hit]=ownership.get(name_hit,0)+1
     direct=true
     break
    query.exclude=omit
    if direct:break
   if direct:exact+=1
   else:gaps.append(i)
   var exterior=center+normal*.88
   query.from=Vector3(exterior.x,16.,exterior.y)
   query.to=Vector3(exterior.x,-19.,exterior.y)
   var hit=space.intersect_ray(query)
   visited+=1
   if not hit or hit.normal.y<.56:continue
   floors+=1
   query.from=hit.position+Vector3.UP*1.41
   query.to=query.from-Vector3(normal.x,0,normal.y)*1.8
   var wall=space.intersect_ray(query)
   if not wall:
    var origin=query.from
    query.from=query.to
    query.to=origin
    wall=space.intersect_ray(query)
   if wall:
    var wp=wall.position
    var distance=Vector2(wp.x,wp.z).distance_to(center)
    discrepancy.append(distance)
    if distance<.66:walls+=1
    var id=str(world.get_path_to(wall.collider))
    collision_names[id]=collision_names.get(id,0)+1
  for tuple in assets:
   var b=tuple[1]
   var rect=Rect2(Vector2(b.position.x,b.position.z),Vector2(b.size.x,b.size.z))
   if not rect.intersects(limits):continue
   var n=tuple[0]
   var score=rect.intersection(limits).get_area()/maxf(.01,rect.merge(limits).get_area())
   if n!=selected and score<.32:continue
   var name=str(world.get_path_to(n))
   if n!=selected and not ("render650_" in name or "wall650_" in name or "Rynek/" in name or "Survey" in name or "City/" in name or "approaches/" in name or "Walowa/" in name or "K63/" in name or "DH_Swit_DE03/Kiosk_" in name):continue
   matches.append([name,score])
   for i in n.mesh.get_surface_count():
    var material=n.get_active_material(i)
    if material==null:material_issues.append(name+" null surface "+str(i))
    elif material is BaseMaterial3D:
     if material.normal_enabled and material.normal_texture==null:material_issues.append(name+" missing normal "+str(i))
   if n==selected or score>.6:
    bounds.append([name,b.size.x,b.size.z,b.size.y,b.position.y])
  # Small wings share a surface batch with the parent building. Test actual
  # projected vertices on the perimeter, plus vertical extent and contact.
  if not selected and matches.is_empty() and walls>=2:
   for tuple in assets:
    var b=tuple[1]
    var rect=Rect2(Vector2(b.position.x,b.position.z),Vector2(b.size.x,b.size.z))
    if not rect.grow(.35).encloses(limits):continue
    var shell=tuple[0]
    var node_path=str(world.get_path_to(shell))
    if not node_path.get_slice("/",0) in ["approaches","Rynek","OldTownEast","Walowa","City"]:continue
    var hits={}
    var high=-INF
    var low=INF
    var missing=false
    var local_limits=limits.grow(.36)
    for surface in shell.mesh.get_surface_count():
     var cloud=shell.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]
     var transform=shell.global_transform
     for corner in cloud:
      var v=transform*corner
      var pt=Vector2(v.x,v.z)
      if not local_limits.has_point(pt):continue
      for j in outline.size():
       if pt.distance_squared_to(outline[j])>.36*.36:continue
       hits[j]=true
       low=minf(low,v.y)
       high=maxf(high,v.y)
       break
     if not shell.get_active_material(surface):missing=true
    var ratio=float(hits.size())/outline.size()
    if hits.size()>=3 and ratio>=.6 and high-low>=1.8:
     if missing:material_issues.append(node_path+" missing surface")
     matches.append([node_path,ratio])
     references.append({"batch":node_path,"perimeter_corners":hits.keys(),"low":low,"high":high})
     bounds.append([node_path,limits.size.x,limits.size.y,high-low,low])
  var issues=[]
  if not selected and matches.is_empty():
   # The western survey is batched by tile. Verify the actual rendered
   # wall associated with each contacted trimesh, including its material.
   for shape_path in collision_names:
    if not (shape_path.begins_with("Krakowska/wall650_") or shape_path.begins_with("Krakowska/brick650_")):continue
    var shell=world.get_node_or_null(NodePath(shape_path)).get_parent()
    if not shell is MeshInstance3D or not shell.is_visible_in_tree() or not shell.mesh:continue
    matches.append([str(world.get_path_to(shell)),collision_names[shape_path]/float(visited)])
    for i in shell.mesh.get_surface_count():
     if not shell.get_active_material(i):material_issues.append(shell.name+" missing surface")
   if matches.is_empty():issues.append("NO_MATCH")
  if selected is MeshInstance3D and not selected.is_visible_in_tree():issues.append("HIDDEN_NODE")
  if visited==0 or floors<visited:issues.append("CHECK_GROUND")
  var post_count=0
  var clear_span_count=0
  if key=="osm-1225949162":
   # Open Bema gate, building=roof. Four posts, four unobstructed bays.
   for i in outline.size():
    var point=outline[i]
    var anchor=Vector3(point.x,0.,point.y)
    anchor.y=ground.floor_sample(district,anchor)+1.16
    query.from=anchor+Vector3.RIGHT*.153
    query.to=anchor-Vector3.RIGHT*.153
    var pillar=space.intersect_ray(query)
    if pillar and str(pillar.collider.name).begins_with("GatePost"):post_count+=1
    var end=outline[i-1]
    var gap=point.lerp(end,.5)
    var ray=Vector3(gap.x,0.,gap.y)
    ray.y=ground.floor_sample(district,ray)+1.26
    var across=(point-end).normalized().orthogonal()
    query.from=ray+Vector3(across.x,0.,across.y)*.36
    query.to=2.*ray-query.from
    if not space.intersect_ray(query):clear_span_count+=1
   if post_count!=4 or clear_span_count!=4:issues.append("CHECK_GATE")
  elif key!="D647":
   if walls==0 or exact==0:issues.append("CHECK_COLLIDER")
   if exact*2<visited:issues.append("CHECK_WALL_COVERAGE")
  if material_issues.size():issues.append("CHECK_MATERIAL")
  if key=="D647":
   # D647 is an obsolete footprint rather than the height of today's square.
   # Count surviving old triangles and test the open public strip between
   # the new gallery and the plinth. Keep the 12.05 m survey value as history.
   var remains=0
   var clear=0
   var samples=0
   if selected is MeshInstance3D and selected.mesh:
    var footprint=Geometry2D.offset_polygon(outline,.075)[0]
    for surface in selected.mesh.get_surface_count():
     var arrays=selected.mesh.surface_get_arrays(surface)
     var verts=arrays[Mesh.ARRAY_VERTEX]
     var ix=arrays[Mesh.ARRAY_INDEX]
     if ix==null or ix.is_empty():ix=PackedInt32Array(range(verts.size()))
     for j in range(0,ix.size(),3):
      if ix[j]==ix[j+1]:continue
      var p=selected.global_transform*((verts[ix[j]]+verts[ix[j+1]]+verts[ix[j+2]])/3.)
      if Geometry2D.is_point_in_polygon(Vector2(p.x,p.z),footprint):remains+=1
   else:issues.append("NO_LEGACY_SURVEY")
   for ix in 8:
    for iz in 22:
     var x=205.15+.46*ix
     var z=-231.21+.453*iz
     var level=district.height(x,z)
     var spot=Vector3(x,level,z)
     query.from=spot+Vector3.UP*15.
     query.to=spot-Vector3.UP
     var hit=space.intersect_ray(query)
     samples+=1
     if hit and absf(hit.position.y-level)<.28 and hit.normal.y>.84:clear+=1
   references.append({"state":"DEMOLISHED","old_height":item[3],"remaining_triangles":remains,"clear":clear,"samples":samples})
   if remains:issues.append("LEGACY_WALL")
   if clear!=samples:issues.append("SQUARE_OBSTRUCTION")
   if not world.has_node("OldTownEast/Lot_osm-913610792") or not world.has_node("OldTownEast/Lot_osm-910126414"):issues.append("MISSING_CONTEXT")
  elif item[3]>0. and not bounds.is_empty():
   var height_error=INF
   for dims in bounds:height_error=minf(height_error,absf(dims[3]-item[3]))
   if height_error>maxf(item[3]*.28,1.8):issues.append("CHECK_HEIGHT")
  output.store_line(JSON.stringify({"id":key,"node":item[2],"exists":selected!=null,"samples":visited,"ground":floors,"gate_posts":post_count,"open_bays":clear_span_count,"contacts":walls,"direct_contacts":exact,"verified_bodies":ownership,"unverified_edges":gaps,"colliders":collision_names,"extra_layers":references,"wall_offset_m":discrepancy,"bbox_candidates":matches,"model_sizes":bounds,"survey_size":[limits.size.x,limits.size.y,item[3]],"materials":material_issues,"issues":issues}))
 output.close()
 print("TW660 measured ",plan.size()," parcels")
