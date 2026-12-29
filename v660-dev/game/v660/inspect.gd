extends RefCounted

# Probe actual visible geometry and physics by independently sampling street elevations.
# Results are technical evidence only. They are never visual or architectural PASS.
static func section(space,query):
 var origin=Vector3(150.636,7.6,-52.845)
 var axis=Vector3(35.077,0.,-7.246).normalized()
 var cross_axis=Vector3(-axis.z,0.,axis.x)
 var profile=[]
 for x in [-13.5,-8.,-4.,-1.,1.3,5.,7.7,11.5]:
  for side in [-1.,1.]:
   query.from=origin+axis*x
   query.to=query.from+cross_axis*side*4.5
   var result=space.intersect_ray(query)
   profile.append([x,side,query.from.distance_to(result.position) if result else -1.,str(result.collider.get_path()) if result else ""])
 return profile

static func area(poly):
 var value=0.
 for i in poly.size():value+=poly[i-1].cross(poly[i])
 return absf(value)*.5

# Adjacent buildings in the western survey are merged into one draw call.
# Split by triangle interior, not by high vertices shared with a taller wall.
static func roof_sample(assets,outline,limits,d):
 var highest=-INF
 var levels=[]
 var coverage=0.
 var source=""
 for tuple in assets:
  var b=tuple[1]
  var rect=Rect2(Vector2(b.position.x,b.position.z),Vector2(b.size.x,b.size.z))
  if not rect.intersects(limits):continue
  var n=tuple[0]
  var path=str(d.get_parent().get_path_to(n))
  # Window ledges from a taller neighbour can project above this lot.
  # Match roof batches, never the trim and fascia draw calls.
  if path.begins_with("Krakowska/"):
   if not path.begins_with("Krakowska/roof650_"):continue
  elif not path.begins_with("OldTownEast/"):continue
  var transform=n.global_transform
  for surface in n.mesh.get_surface_count():
   var arrays=n.mesh.surface_get_arrays(surface)
   var cloud=arrays[Mesh.ARRAY_VERTEX]
   var ix=arrays[Mesh.ARRAY_INDEX]
   if ix==null or ix.is_empty():ix=PackedInt32Array(range(cloud.size()))
   for j in range(0,ix.size()-2,3):
    var u=transform*cloud[ix[j]]
    var v=transform*cloud[ix[j+1]]
    var w=transform*cloud[ix[j+2]]
    var m=(u+v+w)/3.
    var p=Vector2(m.x,m.z)
    if not limits.has_point(p):continue
    var normal=(v-u).cross(w-u)
    if absf(normal.y)<.27 or absf(normal.y)<.24*normal.length():continue
    if not Geometry2D.is_point_in_polygon(p,outline):continue
    var floor_y=d.height(m.x,m.z)
    if m.y-floor_y<.1:continue
    levels.append(floor_y)
    coverage+=absf(normal.y)*.5
    var h=maxf(u.y,maxf(v.y,w.y))
    if h>highest:
     highest=h
     source=path
 if levels.is_empty():return {}
 levels.sort()
 var grade=levels[levels.size()/2]
 return {"mesh":source,"top":highest,"grade":grade,"height":highest-grade,"coverage":coverage/area(outline)}

static func run(env,path):
 var world=env.city.get_parent()
 var space=env.get_world_3d().direct_space_state
 var query=PhysicsRayQueryParameters3D.create(Vector3.ZERO,Vector3.DOWN,1,[env.walker.get_rid()])
 var plan=JSON.parse_string(FileAccess.get_file_as_string("res://v660/parcels.json"))
 var output=FileAccess.open(path+"/parcels.jsonl",FileAccess.WRITE)
 var aliases=JSON.parse_string(FileAccess.get_file_as_string("res://v660/aliases.json"))
 var survey_rings={}
 for row in plan:
  if row[0] not in aliases.values():continue
  var boundary=PackedVector2Array()
  for pt in row[1]:boundary.append(Vector2(pt[0],pt[1]))
  survey_rings[row[0]]=boundary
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
 var roof_assets=[]
 for n in world.find_children("*","MeshInstance3D",true,false):
  if not n.mesh or not n.is_visible_in_tree():continue
  var b=n.global_transform*n.get_aabb()
  # Flat roofs can be a single horizontal plane and are absent from
  # the tall-wall search. Retain them separately for height measurements.
  if b.size.x>=.5 and b.size.z>=.5:roof_assets.append([n,b])
  if b.size.y<1.6 or b.size.x>155 or b.size.z>155:continue
  assets.append([n,b])
 for item in plan:
  var key=item[0]
  var outline=PackedVector2Array()
  for point in item[1]:outline.append(Vector2(point[0],point[1]))
  var mapped=""
  var roof_reading={}
  var common=0.
  var raw_outline=outline.duplicate()
  if key in ["osm-221182498","osm-229322992","osm-221182514","osm-221183009"] and aliases.has(key) and survey_rings.has(aliases[key]):
   # These alternate OSM rings are offset from the same registered GML
   # building. Measure physical walls on the survey if both areas match.
   var measured=survey_rings[aliases[key]]
   for part in Geometry2D.intersect_polygons(outline,measured):common+=area(part)
   common/=maxf(area(measured),area(outline))
   if common>.89:
    mapped=aliases[key]
    outline=measured
  if key=="osm-221182870":
   # OSM combines the western E3A8 wing with its eastern extension. Probe
   # the six actual service-wing faces, including all three party returns.
   var fill=JSON.parse_string(FileAccess.get_file_as_string("res://v660/infill.json"))
   for entry in fill:
    if entry[0][0]!=key:continue
    mapped=key+"+E3A8"
    outline=PackedVector2Array()
    for pt in entry[0][1]:outline.append(Vector2(pt[0],pt[1]))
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
   # A 36 cm deep masonry foundation can contain both ray ends.
   # Require both its address and its orientation at the surveyed midpoint.
   if not direct and item[2].begins_with("Rynek/"):
    var needle=PhysicsPointQueryParameters3D.new()
    needle.position=seam
    needle.collision_mask=1
    for hit_part in space.intersect_point(needle):
     var footing=hit_part.collider
     if footing.get_meta("address","")!=item[2]:continue
     if absf(footing.global_basis.z.dot(delta.normalized()))<.985:continue
     var hit_name=str(world.get_path_to(footing))
     ownership[hit_name]=ownership.get(hit_name,0)+1
     direct=true
     break
   var exterior=center+normal*.88
   query.from=Vector3(exterior.x,16.,exterior.y)
   query.to=Vector3(exterior.x,-19.,exterior.y)
   var hit=space.intersect_ray(query)
   visited+=1
   if not hit or hit.normal.y<.56:
    if direct:exact+=1
    else:gaps.append(i)
    continue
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
    # The coarse terrain sample under this kiosk differs from the walkable
    # apron. Cast from the real approach at 1.41 m and require its own body.
    if key=="osm-1032365483" and not direct and id=="K63/KioskBody" and distance<.12 and absf(wall.normal.y)<.05:
     ownership[id]=ownership.get(id,0)+1
     direct=true
   if direct:exact+=1
   else:gaps.append(i)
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
    if not node_path.get_slice("/",0) in ["approaches","Rynek","OldTownEast","Walowa","City","Krakowska"]:continue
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
      var belongs=false
      for j in outline.size():
       if pt.distance_squared_to(outline[j])>.36*.36:continue
       hits[j]=true
       belongs=true
       break
      if not belongs and not Geometry2D.is_point_in_polygon(pt,outline):continue
      low=minf(low,v.y)
      high=maxf(high,v.y)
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
  var back_wall=false
  var widths=[]
  if key in ["D888","D889"]:
   widths=section(space,query)
   for station in widths:
    if station[2]<1.44:issues.append("PASSAGE_CLEARANCE")
    elif station[0]<0. and station[2]>1.78:issues.append("PASSAGE_WALL")
    elif station[0]>0. and station[2]>3.12:issues.append("ARCADE_WALL")
  if key=="osm-1225949162":
   # OSM parking roof 1225949162 shares 11368996912/13 with
   # Walowa 3. Require three open bays and the wall D714[2..3].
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
    var obstacle=space.intersect_ray(query)
    if i==2:
     if obstacle and str(world.get_path_to(obstacle.collider))=="City/District walls":
      var pp=Vector2(obstacle.position.x,obstacle.position.z)
      var projected=Geometry2D.get_closest_point_to_segment(pp,Vector2(57.085,-89.218),Vector2(69.585,-88.548))
      back_wall=projected.distance_to(pp)<.035 and absf(obstacle.normal.y)<.05
    elif not obstacle:clear_span_count+=1
    else:print("TW_GATE obstacle ",i," ",obstacle.position," ",obstacle.collider.get_path())
   if post_count!=4 or clear_span_count!=3 or not back_wall:issues.append("CHECK_GATE")
  elif key!="D647":
   if walls==0 or exact==0:issues.append("CHECK_COLLIDER")
   if key=="D888":
    # The upper footprint bridges the through-passage. Require all three
    # exterior returns and the actual recessed wall on both sides.
    for edge_index in [0,6,7]:
     if edge_index in gaps:issues.append("CHECK_PASSAGE_RETURN")
    if widths.size()!=16:issues.append("MISSING_PASSAGE_PROFILE")
   elif exact*2<visited:issues.append("CHECK_WALL_COVERAGE")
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
   if key=="D7C9":
    # The low porch and upper return at Katedralny 1 are distinct.
    # Measure both roof planes in world coordinates relative to the
    # surveyed datum. The wall in A483 meets the high return at the NW.
    var upper=world.get_node_or_null("OldTownEast/Katedralny_1_Return")
    if upper and upper.is_visible_in_tree() and upper.mesh:
     var ext=upper.global_transform*upper.get_aabb()
     roof_reading={"mesh":str(upper.get_path()),"top":ext.end.y,"grade":8.91,"height":ext.end.y-8.91,"low_return":ext.position.y}
     if absf(ext.position.y-12.47)>.11:issues.append("MISSING_PORCH_ROOF")
     height_error=absf(roof_reading.height-item[3])
    else:issues.append("MISSING_GABLE")
   elif not references.is_empty() and height_error>maxf(item[3]*.28,1.8):
    roof_reading=roof_sample(roof_assets,outline,limits,district)
    if roof_reading.get("coverage",0.)>=.55:height_error=absf(roof_reading.height-item[3])
   if height_error>maxf(item[3]*.28,1.8):issues.append("CHECK_HEIGHT")
  output.store_line(JSON.stringify({"id":key,"node":item[2],"exists":selected!=null,"samples":visited,"ground":floors,"roof_measurement":roof_reading,"passage_sections":widths,"registered_wall":mapped,"common_fraction":common,"source_edges":raw_outline.size(),"gate_posts":post_count,"parking_back_wall":back_wall,"open_bays":clear_span_count,"contacts":walls,"direct_contacts":exact,"verified_bodies":ownership,"unverified_edges":gaps,"colliders":collision_names,"extra_layers":references,"wall_offset_m":discrepancy,"bbox_candidates":matches,"model_sizes":bounds,"survey_size":[limits.size.x,limits.size.y,item[3]],"materials":material_issues,"issues":issues}))
 output.close()
 print("TW660 measured ",plan.size()," parcels")
