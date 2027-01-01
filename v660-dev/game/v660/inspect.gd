extends RefCounted

static func museum_fittings(d):
 # Read actual instances after batching rather than the builder's plan.
 var fittings=[]
 for m in d.get_children():
  if m is OmniLight3D and str(m.name).begins_with("AcademyLantern"):
   var pos=m.global_position
   fittings.append(["light",pos.x,pos.y,pos.z,m.omni_range,m.distance_fade_begin,m.distance_fade_length])
  if not (m is MultiMeshInstance3D) or not m.multimesh:continue
  if not (m.global_transform*m.get_aabb()).intersects(AABB(Vector3(108.,5.,-164.),Vector3(19.,11.,42.))):continue
  var multi=m.multimesh
  for j in multi.instance_count:
   var tr=m.global_transform*multi.get_instance_transform(j)
   var p=tr.origin
   if p.x<108. or p.x>127. or p.z< -164. or p.z> -122. or p.y<5. or p.y>16.:continue
   var s=tr.basis.get_scale().abs()
   # Collect the complete family, including the wider upper floor. The
   # offline check determines the required width from each window type.
   if absf(s.y-.073)<.001 and absf(s.z-.291)<.001:
    fittings.append(["sill",p.x,p.y,p.z,s.x,s.y,s.z])
   for test in [["arm",.068,.053],["glass",.213,.084],["cap",.493,.062],["lintel",1.952,.245],["key",.261,.332]]:
    if absf(s.x-test[1])<.001 and absf(s.y-test[2])<.001:
     fittings.append([test[0],p.x,p.y,p.z,s.x,s.y,s.z])
 print("TW660 museum hardware ",JSON.stringify(fittings))

static func garage_fittings(district):
 var fixtures=[]
 var areas=[Vector2(-174.,157.),Vector2(-437.,321.),Vector2(-214.,208.)]
 for mesh in district.get_children():
  if not (mesh is MultiMeshInstance3D) or not mesh.multimesh:continue
  var multi=mesh.multimesh
  var box=mesh.global_transform*mesh.get_aabb()
  var near=false
  for region in areas:
   if box.intersects(AABB(Vector3(region.x-19.,-45.,region.y-19.),Vector3(38.,80.,38.))):near=true
  if not near:continue
  for slot in multi.instance_count:
   var pose=mesh.global_transform*multi.get_instance_transform(slot)
   var size=pose.basis.get_scale().abs()
   for test in [["lock",.139,.177,.034],["handle",.168,.033,.062],["hinge",.231,.075,.061],["vent",.347,.023,.052]]:
    if size.distance_to(Vector3(test[1],test[2],test[3]))<.0005:
     fixtures.append([test[0],pose.origin.x,pose.origin.y,pose.origin.z])
   if size.x>.56 and size.x<.69 and size.y>.16 and size.y<.24 and absf(size.z-.023)<.0005:
    fixtures.append(["pane",pose.origin.x,pose.origin.y,pose.origin.z])
 print("TW660 garage fittings ",JSON.stringify(fixtures))

static func garden_planting(district,space):
 var ring=district.get_node("Riparian")
 var roots=ring.get_node("WSD_Orchard")
 var samples=[]
 for i in roots.get_child_count():
  var trunk=ring.get_node("WSD_Tree_%02d_Trunk"%i)
  var crown=ring.get_node("Green/WSD_Tree_%02d_Canopy"%i)
  var stem=roots.get_child(i)
  var p=trunk.global_position
  var cross_at=p+Vector3.UP*.54
  var ray=PhysicsRayQueryParameters3D.create(cross_at+Vector3.RIGHT*.48,cross_at-Vector3.RIGHT*.48,1)
  var hit=space.intersect_ray(ray)
  samples.append([p.x,p.y,p.z,stem.shape.radius,stem.global_position.distance_to(p+Vector3.UP*(stem.shape.height*.5-.119)),p.distance_to(crown.global_position),hit and hit.collider==roots and hit.shape==i])
 var beds=[]
 for path in ["WSD_Stems","Green/WSD_Blooms"]:
  var mesh=ring.get_node(path).mesh
  beds.append(mesh.surface_get_array_len(0))
 print("TW660 WSD planting ",JSON.stringify([samples,beds]))

static func garden_checks(space):
 var origin=Vector3(-68.34,0.,-380.96)
 var axis=(Vector3(-71.62,0.,-373.71)-origin).normalized()
 var out=axis.cross(Vector3.UP)
 var rays=[]
 var good=true
 # Surveyed doorway chord, distinct rays through all three openings.
 for x in [1.26,3.98,6.74]:
  var at=origin+axis*x
  for y in [-10.06,-9.41]:
   var a=at+Vector3.UP*y
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(a+out*3.,a-out*.24,1))
   var depth=(hit.position-a).dot(out) if hit else -10.
   var owner=str(hit.collider.name) if hit else ""
   var door=x==3.98
   if owner!=("WSD_Door" if door else "WSD_Return") or absf(depth-(.148 if door else 0.))>.004:good=false
   rays.append([x,y,owner,depth])
  var c=at+out*1.135
  var ceiling=space.intersect_ray(PhysicsRayQueryParameters3D.create(c+Vector3.DOWN*9.,c+Vector3.DOWN*7.,1))
  if not ceiling or ceiling.collider.name!="WSD_Soffit" or absf(ceiling.position.y+7.89)>.004:good=false
  rays.append([x,"ceiling",str(ceiling.collider.name) if ceiling else "",ceiling.position.y if ceiling else null])
 for row in [[47,-68.035,-380.97],[52,-71.27,-379.475],[57,-72.465,-376.36],[62,-71.4,-373.45]]:
  var p=Vector3(row[1],-9.418,row[2])
  var h=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+out*.622,p-out*.48,1))
  if not h or str(h.collider.name)!="WSD_Pier"+str(row[0]):good=false
  rays.append([row[0],"pier",str(h.collider.name) if h else ""])
 var stair=[]
 for z in [.49,.884]:
  var c=origin+axis*4.31+out*z
  var h=space.intersect_ray(PhysicsRayQueryParameters3D.create(c+Vector3.DOWN*9.5,c+Vector3.DOWN*12.7,1))
  if not h or str(h.collider.name)!="WSD_Tread"+str(stair.size()):good=false
  stair.append(h.position.y if h else 0.)
 if absf(stair[0]-stair[1]-.136)>.004:good=false
 var treads=[]
 for j in 13:
  var x=4.26+(j-6)*.298
  for z in [.52,.83,.98]:
   var c=origin+axis*x+out*z
   var h=space.intersect_ray(PhysicsRayQueryParameters3D.create(c+Vector3.DOWN*9.5,c+Vector3.DOWN*12.7,1))
   var index=0 if z<.72 else 1
   if not h or str(h.collider.name)!="WSD_Tread"+str(index) or absf(h.position.y-stair[index])>.003:good=false
   treads.append([x,z,str(h.collider.name) if h else "",h.position.y if h else null])
 print("TW660 garden treads ",JSON.stringify(treads))
 print("TW660 garden checks ",JSON.stringify([good,rays,stair]))
 return good

# Probe actual visible geometry and physics by independently sampling street elevations.
# Results are technical evidence only. They are never visual or architectural PASS.
static func access_and_carvings(world,space):
 var d=world.get_node("OldTownEast")
 var apron=d.get_node("DH_Swit_DE03")
 var q=PhysicsRayQueryParameters3D.new()
 q.collision_mask=1
 var contacts=[]
 var profile=[]
 for x in [22.,24.5,26.,28.65,29.72]:
  for j in 17:
   var pos=apron.global_transform*Vector3(x,0.,-50.51+.25*j)
   q.from=pos+Vector3.UP*.94
   q.to=pos-Vector3.UP*.13
   var excluded:Array[RID]=[]
   q.exclude=excluded
   var hit=space.intersect_ray(q)
   if hit.is_empty():contacts.append(null)
   else:contacts.append([x,j,str(hit.collider.name),apron.to_local(hit.position).y,hit.normal.y])
   # Keep the actual first hit, then independently measure the concrete
   # beneath the camber without modifying any collision layer in the scene.
   for layer in 4:
    if hit.is_empty() or hit.collider.name=="SwitEastApron":break
    excluded.append(hit.rid)
    q.exclude=excluded
    hit=space.intersect_ray(q)
   if hit.is_empty():profile.append(null)
   else:profile.append([x,j,str(hit.collider.name),apron.to_local(hit.position).y,hit.normal.y])
 q.exclude=[]
 print("TW660 apron surface ",JSON.stringify(contacts))
 print("TW660 apron profile ",JSON.stringify(profile))
 var axis=Vector3(12.92,0.,-6.839).normalized()
 var front=axis.cross(Vector3.UP)
 var center=Vector3(163.974,8.356,-176.1225)
 var gate=[]
 for x in [-1.289,-.12,.644,1.36,3.]:
  for y in [.34,1.27]:
   var pivot=center+axis*x+Vector3.UP*y
   q.from=pivot+front*.78
   q.to=pivot-front*1.6
   var hit=space.intersect_ray(q)
   gate.append([x,y,null if hit.is_empty() else str(hit.collider.name)])
 print("TW660 courtyard gate ",JSON.stringify(gate))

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

# Probe the jambs and lintels at both ends, then check the entire passage.
# The two sites differ in height, width, approach clearance and wall ownership.
static func archway_profile(space,query,church):
 var start=Vector3(-617.665,0.,324.645) if church else Vector3(-99.05163,0.,62.12864)
 var end=Vector3(-625.625,0.,313.67) if church else start+Vector3(13.38,0.,23.42).normalized()*12.66
 var axis=(end-start).normalized()
 var side=axis.cross(Vector3.UP)
 var record={"masonry":[],"through":[],"floor":[]}
 var old=query.hit_back_faces
 query.hit_back_faces=true
 var jamb=2.204 if church else 1.52
 var bands=[-11.2,-9.6,-5.7] if church else [-2.4,-1.34,.66]
 var wall_body="brick650_1493_col" if church else "District walls"
 var offset=.276 if church else .31
 for n in 2:
  var center=end if n else start
  for x in [-jamb,0.,jamb]:
   for y in bands:
    var point=center+side*x+Vector3.UP*y
    query.from=point-axis*offset
    query.to=point+axis*offset
    var ray=space.intersect_ray(query)
    var expects_wall=x!=0. or y==bands[2]
    var valid=ray and ray.collider.name==wall_body and absf(ray.normal.dot(axis))>.94
    record.masonry.append([n,x,y,str(ray.collider.name) if ray else "",valid if expects_wall else not ray])
 var lanes=[-1.52,-.934,0.,.934,1.52] if church else [-.84,-.42,0.,.42,.84]
 var heights=[-12.32,-11.2,-10.07] if church else [-2.5,-1.68,-.58]
 var extra=1.451 if church else .58
 for x in lanes:
  for y in heights:
   query.from=start+side*x+Vector3.UP*y-axis*extra
   query.to=end+side*x+Vector3.UP*y+axis*extra
   var ray=space.intersect_ray(query)
   record.through.append([x,y,str(ray.collider.name) if ray else ""])
  for j in 17:
   query.from=start.lerp(end,j/16.)+side*x-Vector3.UP*(10.48 if church else .74)
   query.to=query.from-Vector3.UP*(3. if church else 4.)
   var ray=space.intersect_ray(query)
   record.floor.append([j,x,ray.position.y if ray else -100.,ray.normal.y if ray else -1.])
 if not church:
  record["sides"]=[]
  for j in range(1,16):
   for sign_x in [-1,1]:
    query.from=start.lerp(end,j/16.)-Vector3.UP*1.41
    query.to=query.from+side*sign_x*1.42
    var ray=space.intersect_ray(query)
    record.sides.append([j,sign_x,query.from.distance_to(ray.position) if ray else -1.,str(ray.collider.name) if ray else ""])
 query.hit_back_faces=old
 return record

static func recess(space,query,num):
 var u=Vector3(-40.83,0.,23.57).normalized() if num==2 else Vector3(-18.10,0.,10.19).normalized()
 var front=u.cross(Vector3.UP)
 var center=Vector3(-.485,0.,6.202)+u*22.94 if num==2 else Vector3(-41.315,0.,29.772)+u*10.385
 var face=-.284 if num==2 else 0.
 var depth=3.29 if num==2 else 4.08
 var foot=-.69 if num==2 else -1.6
 var head=1.54 if num==2 else 1.73
 var values={"masonry":[],"back":[],"sides":[],"grade":[]}
 var old=query.hit_back_faces
 query.hit_back_faces=true
 for x in [-1.23,0.,1.23]:
  for y in [foot+.42,foot+1.6,head+.48]:
   var p=center+u*x+Vector3.UP*y+front*face
   query.from=p+front*.28
   query.to=p-front*.28
   var h=space.intersect_ray(query)
   values.masonry.append([x,y,str(h.collider.name) if h else ""])
 for x in [-.67,0.,.67]:
  for y in [foot+.38,foot+1.34,foot+1.92]:
   var p=center+u*x+Vector3.UP*y
   query.from=p+front*.88
   query.to=p-front*(depth+.25)
   var h=space.intersect_ray(query)
   values.back.append([x,y,str(h.collider.name) if h else "",(p-h.position).dot(front) if h else -1.])
 for j in range(1,10):
  var p=center-front*(depth*j/10.)
  for sign_x in [-1,1]:
   query.from=p+Vector3.UP*(foot+1.34)
   query.to=query.from+u*sign_x*1.35
   var h=space.intersect_ray(query)
   values.sides.append([j,sign_x,str(h.collider.name) if h else "",(h.position-query.from).length() if h else -1.])
  query.from=p+Vector3.UP*(foot+1.34)
  query.to=p+Vector3.UP*(foot-1.42)
  var h=space.intersect_ray(query)
  values.grade.append([j,str(h.collider.name) if h else "",h.position.y if h else -100.,h.normal.y if h else 0.])
 query.hit_back_faces=old
 return values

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

const JOIN=preload("res://v660/shared.gd")

static func sample_landing(world,space,fit,p,n,h,item,depth):
 var supports=[]
 var pavement=[]
 var floor_ray=PhysicsRayQueryParameters3D.create(p,p+Vector3.DOWN,1)
 for column in [-1.,-.5,0.,.5,1.]:
  var base=p-Vector3.UP*h*.5+item[3]*(item[5]*.5-.31)*column+n*depth
  floor_ray.from=base+Vector3.UP*.50
  floor_ray.to=base-Vector3.UP*.61
  var surface=space.intersect_ray(floor_ray)
  if not surface:
   pavement.append(null)
   continue
  var ground_name=str(world.get_path_to(surface.collider))
  if not ground_name in supports:supports.append(ground_name)
  fit.transform=Transform3D(Basis.IDENTITY,surface.position+Vector3.UP*.96)
  var blocks=[]
  for obstacle in space.intersect_shape(fit,16):
   var body_path=str(world.get_path_to(obstacle.collider))
   if not body_path in supports:supports.append(body_path)
   var index=supports.find(body_path)
   if not index in blocks:blocks.append(index)
  pavement.append([surface.position.y-base.y,surface.normal.y,supports.find(ground_name),blocks])
 return [supports,pavement]

static func stair_geometry(town):
 # Inspect the batches used for rendering and the solid bodies separately.
 # Include the sill and frame positions of both neighbouring elevations.
 var area=AABB(Vector3(215.,-6.,22.),Vector3(18.,18.,24.))
 for child in town.get_children():
  if child is StaticBody3D and str(child.name).begins_with("GrandWall_"):
   var hit=child.get_child(0)
   var shape_pose=hit.global_transform
   var centre=shape_pose.origin
   var dims=hit.shape.size
   print("TW660 stair wall ",JSON.stringify([str(child.name),centre.x,centre.y,centre.z,dims.x,dims.y,dims.z,shape_pose.basis.x.x,shape_pose.basis.x.z,shape_pose.basis.z.x,shape_pose.basis.z.z,hit.disabled,child.collision_layer]))
  if not (child is MultiMeshInstance3D) or not child.multimesh or not child.is_visible_in_tree():continue
  if not (child.global_transform*child.get_aabb()).intersects(area):continue
  var multi=child.multimesh
  if not (multi.mesh is BoxMesh) or not multi.mesh.size.is_equal_approx(Vector3.ONE):continue
  for j in multi.instance_count:
   var pose=child.global_transform*multi.get_instance_transform(j)
   var p=pose.origin
   if not area.has_point(p):continue
   var size=pose.basis.get_scale().abs()
   if size.x<.4 or size.y<.3:continue
   print("TW660 stair fitting ",JSON.stringify([p.x,p.y,p.z,size.x,size.y,size.z,pose.basis.x.x/size.x,pose.basis.x.z/size.x,pose.basis.z.x/size.z,pose.basis.z.z/size.z]))

static func check_accesses(world,space):
 var town=world.get_node("OldTownEast")
 stair_geometry(town)
 check_thresholds(world,space,town)

static func check_thresholds(world,space,town):
 var entries=0
 var pedestrian=CapsuleShape3D.new()
 pedestrian.radius=.31
 pedestrian.height=1.79
 var fit=PhysicsShapeQueryParameters3D.new()
 fit.collision_mask=1
 fit.shape=pedestrian
 for cell in town.survey_cells:print("TW660 cell ",JSON.stringify(cell))
 for bay in town.survey_bays:print("TW660 bay ",JSON.stringify(bay))
 for item in town.survey_doors:
  var key=item[0]
  var p=item[1]
  var n=item[2].normalized()
  var h=item[4]
  # Look across the whole door face and exclude its own solid wall.
  # A cadastral overlap alone cannot distinguish a passage from a wall.
  var own=town.get_node_or_null("Lot_"+key)
  # The Kapitulna doors sit on the exterior surface of separate
  # portal colliders, whose exact depth is also checked by portal_edge.
  var shared_wall=(key=="E0B4" and item[6] in [11,12]) or (key=="E0B2" and item[6] in [1,6])
  if key=="DCF2":
   # Only the isolated lot owns a separate trimesh. Full Windows uses
   # one body for many walls. Never exclude the entire block from rays.
   own=world.get_node_or_null("Rynek/Market walls")
   shared_wall=own!=null
   var shell=town.get_node_or_null("Survey DCF2")
   if shell and not shared_wall:
    for child in shell.get_children():
     if child is StaticBody3D:
      own=child
      break
  if not own:
   push_error("No threshold collider "+key)
   return
  var ray=PhysicsRayQueryParameters3D.create(p,p+n,1)
  if not shared_wall:ray.exclude=[own.get_rid()]
  var start_depth=.005 if shared_wall else -.24
  ray.hit_back_faces=true
  var grid=[]
  var names=[]
  for lateral in [-1.,0.,1.]:
   for vertical in [-1.,0.,1.]:
    var pivot=p+item[3]*(item[5]*.5+.13)*lateral+Vector3.UP*(h*.5+.11)*vertical
    ray.from=pivot+n*start_depth
    ray.to=pivot+n*.58
    var touch=space.intersect_ray(ray)
    if not touch:
     grid.append(null)
     continue
    var owner=str(world.get_path_to(touch.collider))
    if not owner in names:names.append(owner)
    grid.append([names.find(owner),(touch.position-pivot).dot(n),touch.normal.dot(n)])
  print("TW660 door grid ",JSON.stringify([key,item[6],item[7],names,grid]))
  # Independent clearance profile across the usable width. Do not mix
  # ground hits or the lintel into the three pedestrian heights.
  var profile=[]
  var bodies=[]
  for side in [-1.,-.5,0.,.5,1.]:
   var sill=p+item[3]*(item[5]*.5+.13)*side-Vector3.UP*h*.5
   for level in [.54,1.05,1.53]:
    var origin=sill+Vector3.UP*level
    ray.from=origin+n*start_depth
    ray.to=origin+n*1.76
    var barrier=space.intersect_ray(ray)
    if not barrier:
     profile.append(null)
     continue
    var path=str(world.get_path_to(barrier.collider))
    if not path in bodies:bodies.append(path)
    profile.append([bodies.find(path),(barrier.position-origin).dot(n),barrier.normal.dot(n)])
  print("TW660 door clearance ",JSON.stringify([key,item[6],item[7],bodies,profile]))
  # Include the host wall and neighbouring corners in this second test.
  # The five centres cover the usable width, just outside the threshold.
  var stand=[]
  var owners=[]
  for delta in [-1.,-.5,0.,.5,1.]:
   var step=p-Vector3.UP*h*.5+item[3]*(item[5]*.5-.31)*delta+n*.325
   fit.transform=Transform3D(Basis.IDENTITY,step+Vector3.UP*.975)
   var obstacles=[]
   for contact in space.intersect_shape(fit,16):
    var label=str(world.get_path_to(contact.collider))
    if not label in owners:owners.append(label)
    if not owners.find(label) in obstacles:obstacles.append(owners.find(label))
   stand.append(obstacles)
  print("TW660 door stance ",JSON.stringify([key,item[6],item[7],owners,stand]))
  # A sill can be below the local paving. Repeat at measured ground
  # height before treating a collision at the sill as an obstruction.
  var near_plane=sample_landing(world,space,fit,p,n,h,item,.325)
  var supports=near_plane[0]
  var pavement=near_plane[1]
  # Retain the original plane test. Measure the path outside raised
  # treads and projecting plinths separately, even after grading DD3D.
  if key=="DD3D" or not pavement.any(func(hit):return hit!=null and hit[3].is_empty()):
   var approach=[]
   for depth in [.52,.70,.92,1.22,1.55,1.85]:
    approach.append([depth]+sample_landing(world,space,fit,p,n,h,item,depth))
   print("TW660 door approach ",JSON.stringify([key,item[6],item[7],approach]))
  print("TW660 door paving ",JSON.stringify([key,item[6],item[7],supports,pavement]))
 for key in town.entrance_points:
  for item in town.entrance_points[key]:
   var p=item[0]
   var n=item[1].normalized()
   var h=item[3]
   var foot=p-Vector3.UP*h*.5
   var scans=[]
   for stride in [.46,.85,1.22]:
    var u=foot+n*stride
    var ground=space.intersect_ray(PhysicsRayQueryParameters3D.create(u+Vector3.UP*.61,u-Vector3.UP*2.,1))
    var back=space.intersect_ray(PhysicsRayQueryParameters3D.create(u+Vector3.UP*1.1,foot-n*.24+Vector3.UP*1.1,1))
    scans.append([ground.position.y if ground else null,str(world.get_path_to(ground.collider)) if ground else "",
     back.position.distance_to(foot+Vector3.UP*1.1) if back else null,str(world.get_path_to(back.collider)) if back else ""])
   entries+=1
   print("TW660 access path ",JSON.stringify([key,p.x,p.z,p.y,h,n.x,n.z,scans]))
 print("TW660 access totals ",JSON.stringify([town.survey_cells.size(),town.survey_bays.size(),entries]))

static func check_savings(space):
 var ring=[Vector3(42.325,0.,-190.608),Vector3(51.655,0.,-186.968),Vector3(51.755,0.,-187.328),Vector3(61.035,0.,-183.798),Vector3(61.135,0.,-184.168),Vector3(67.765,0.,-181.688),Vector3(67.655,0.,-181.298),Vector3(76.795,0.,-177.788)]
 for edge in [0,2,4,6]:
  var a=ring[edge]
  var b=ring[edge+1]
  var n=Vector3(b.z-a.z,0.,a.x-b.x).normalized()
  for stride in [.6,1.14,1.87,2.52,4.0,6.0]:
   var rows=[]
   for i in 25:
    var u=a.lerp(b,float(i)/24.)+n*stride
    var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(u+Vector3.UP*10.,u-Vector3.UP*8.,1))
    rows.append([hit.position.y,str(hit.collider.get_path()),hit.normal.y] if hit else null)
   print("TW660 savings grade ",JSON.stringify([edge,stride,rows]))

static func run(env,path):
 var world=env.city.get_parent()
 var space=env.get_world_3d().direct_space_state
 garage_fittings(world.get_node("OldTownEast"))
 if "--mos-access" in OS.get_cmdline_user_args():
  var town=world.get_node("OldTownEast")
  if not preload("res://v660/moscickiego/parking.gd").new().check(town):push_error("Sowińskiego parking")
  if not preload("res://v660/moscickiego/tower.gd").new().check13(town):push_error("K13 integrated profile")
  if not preload("res://v660/moscickiego/lasuch.gd").new().check4(town):push_error("D7D3 integrated profile")
  if not preload("res://v660/sowinskiego.gd").new().check_corner(town):push_error("D7D4 integrated profile")
  if not preload("res://v660/moscickiego/four.gd").new().check4(town):push_error("E4BF integrated profile")
  if not preload("res://v660/moscickiego/six.gd").new().check6(town):push_error("E0D4 integrated profile")
  if not preload("res://v660/moscickiego/eight.gd").new().check(town):push_error("D760 integrated profile")
 var query=PhysicsRayQueryParameters3D.create(Vector3.ZERO,Vector3.DOWN,1,[env.walker.get_rid()])
 passage_test(world,space,query)
 preload("res://v660/edge_trace.gd").arcades(world,space,query)
 trace_landings(world,space,query)
 var plan=JSON.parse_string(FileAccess.get_file_as_string("res://v660/parcels.json"))
 var output=FileAccess.open(path+"/parcels.jsonl",FileAccess.WRITE)
 var aliases=JSON.parse_string(FileAccess.get_file_as_string("res://v660/aliases.json"))
 var survey_rings={}
 for row in plan:
  # Also keep the survey rings needed by the party-wall profile.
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
 # Independent bidirectional check across the E190/E191 party wall.
 # Interior to exterior and back. The lower strip still belongs to E190.
 var shared_hits=0
 var footing_hits=0
 var along=Vector3(-9.95,0.,.16)
 var transverse=Vector3.UP.cross(along).normalized()*.22
 var old_backfaces=query.hit_back_faces
 query.hit_back_faces=true
 for n in 9:
  var target=Vector3(-527.83,-12.9,153.41)+along*((n+.5)/9.)
  for dy in [-.63,.37,4.063,8.514,10.334,16.01]:
   var pivot=target+Vector3.UP*dy
   for sign_x in [-1,1]:
    query.from=pivot-transverse*sign_x
    query.to=pivot+transverse*sign_x
    var impact=space.intersect_ray(query)
    if not impact or impact.position.distance_to(pivot)>.004:continue
    var touched=str(world.get_path_to(impact.collider))
    if dy<0. and touched.begins_with("Krakowska/wall650_1297/"):footing_hits+=1
    if dy>0. and touched=="OldTownEast/E191_Solid":shared_hits+=1
 query.hit_back_faces=old_backfaces
 print("TW660 PARTY check wall=",shared_hits," base=",footing_hits)
 if shared_hits!=90 or footing_hits!=18:push_error("Shared E190/E191 collision mismatch")
 print("TW660 parish corner ",JSON.stringify(JOIN.parish(world,space,query)))
 var market_lane=JOIN.aisle(world,space,world.get_node("OldTownEast"),query)
 print("TW660 Burek footway ",JSON.stringify(market_lane))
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
 preload("res://v660/edge_trace.gd").west(world,space,query,world.get_node("OldTownEast"),survey_rings)
 preload("res://v660/edge_trace.gd").hall_profile(world,space,survey_rings["D7D1"])
 access_and_carvings(world,space)
 preload("res://v660/market_checks.gd").measure(world.get_node("OldTownEast"),space)
 preload("res://v660/court_survey.gd").run(world,space,world.get_node("OldTownEast"),survey_rings)
 preload("res://v660/planty_ticket.gd").inspect(world,space,world.get_node("OldTownEast"))
 preload("res://v660/planty_stop.gd").inspect(space,world.get_node("OldTownEast"))
 preload("res://v660/pavilion_pair.gd").inspect(space,world.get_node("OldTownEast"),survey_rings)
 preload("res://v660/gallery.gd").inspect(space,world.get_node("OldTownEast"),survey_rings)
 preload("res://v660/tertil.gd").inspect(space,world.get_node("OldTownEast"))
 preload("res://v660/rynek5_bay.gd").inspect(space,world.get_node("OldTownEast"),survey_rings["DD20"])
 preload("res://v660/rynek2_wing.gd").inspect(space,survey_rings["DD51"],world.get_node("OldTownEast/MarketContact_02"))
 preload("res://v660/geometry_cache.gd").write(world,path)
 check_savings(space)
 for shape in env.walker.find_children("*","CollisionShape3D",true,false):
  if shape.shape is CapsuleShape3D:
   print("TW660 walker capsule ",JSON.stringify([shape.shape.radius,shape.shape.height,shape.global_transform.basis.get_scale().x,shape.global_transform.basis.get_scale().z]))
 check_accesses(world,space)
 for key in ["DBC1","CEBA","E931","10F0","E4CB","E4CA","10F1","10F2"]:
  var openings=[]
  for item in world.get_node("OldTownEast").entrance_points.get(key,[]):
   openings.append([item[0].x,item[0].z,item[0].y,item[3],item[1].x,item[1].z])
  print("TW660 lot accesses ",JSON.stringify([key,openings]))
 var spans=preload("res://v660/passage_survey.gd").run(world,space,survey_rings)
 for item in plan:
  var key=item[0]
  var outline=PackedVector2Array()
  for point in item[1]:outline.append(Vector2(point[0],point[1]))
  var mapped=""
  var roof_reading={}
  var common=0.
  var raw_outline=outline.duplicate()
  if key=="E8F1":
   mapped="E8F1+229323022+ALS2025"
   outline.clear()
   for v in preload("res://v660/moscickiego/house31.gd").outline():outline.append(Vector2(v[0],v[1]))
  if key=="D967":
   # Keep raw survey for comparison. Probe the actual returns and
   # rear wall confirmed on OSM 221182511 and the 2025 ALS pass.
   mapped="D967+221182511"
   outline[2]=Vector2(-543.479,44.712)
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
  if key in ["D888","D889"] and spans.has(key):
   var stats=spans[key]
   # One A602 mesh serves two parcels. Require every mapped corner
   # and every interior sample for this parcel before binding its name.
   if stats[1] and stats[2].size()==outline.size() and stats[5]>=90 and stats[6]==stats[5] and stats[4]-stats[3]>18.:
    selected=world.get_node_or_null(stats[0])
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
  # Match the dedicated long front only if it follows both surveyed
  # edges. An incidental ray on a neighbouring wall cannot prove E191.
  if key=="E191":
   var wing=world.get_node_or_null("OldTownEast/DH_Swit_DE03/Survey_E191")
   if wing is MeshInstance3D and wing.mesh and wing.is_visible_in_tree():
    var verified=0
    var shell_points={}
    for idx in wing.mesh.get_surface_count():
     var points=wing.mesh.surface_get_arrays(idx)[Mesh.ARRAY_VERTEX]
     for v in points:
      var p3=wing.global_transform*v
      for corner in [3,4,5,6]:
       if shell_points.has(corner):continue
       if Vector2(p3.x,p3.z).distance_to(outline[corner])<.37:
        shell_points[corner]=true
        verified+=1
    if verified==4:
     var envelope=world.get_node_or_null("OldTownEast/E191_Envelope")
     if envelope is MeshInstance3D and envelope.mesh and envelope.is_visible_in_tree():
      var faces=envelope.mesh.get_faces()
      var cover=0.
      for idx in range(0,faces.size(),3):
       var origin=faces[idx]
       var cross=(faces[idx+1]-origin).cross(faces[idx+2]-origin)
       cover+=absf(cross.y)*.5
      if absf(cover-area(outline))<.2:selected=envelope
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
  if key=="E191":local_body=world.get_node_or_null("OldTownEast/E191_Solid")
  if not local_body:local_body=world.get_node_or_null("OldTownEast/Lot_"+key)
  var district=world.get_node("OldTownEast")
  var ground=preload("res://v660/promenade.gd")
  var floors=0
  var archway={}
  if key=="DB16":
   archway=archway_profile(space,query,true)
   print("TW660 DB16 checks ",JSON.stringify(archway))
  if key=="1291":
   archway=archway_profile(space,query,false)
   print("TW660 1291 checks ",JSON.stringify(archway))
  if key in ["12D5","12D7"]:
   archway=recess(space,query,2 if key=="12D7" else 4)
   print("TW660 ",key," entry ",JSON.stringify(archway))
  var discrepancy=[]
  var visited=0
  var bounds=[]
  var collision_names={}
  var references=[]
  var trace=preload("res://v660/edge_trace.gd")
  var passage_open=key=="E0B4" and trace.basztowa(space,query)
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
   if key=="D74B" and i==1:
    # The midpoint is on the recessed door, 24.3 cm behind the outline.
    # Retain the short contact ray plus the separate 42 jamb and leaf hits.
    seam+=Vector3(normal.x,0.,normal.y)*preload("res://v660/moscickiego/house30.gd").PORTALS[0][2]
   var delta=Vector3(normal.x,0.,normal.y)*.176
   var lane21=(key=="DF37" and i==5) or (key=="DA10" and i==7)
   var door23=key=="DA10" and i in [0,2,3,10]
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
     var external=name_hit.begins_with("OldTownEast/Lot_") or name_hit.begins_with("OldTownEast/Shell_") or name_hit.begins_with("OldTownEast/MarketWing_")
     var other=hd.collider!=local_body if local_body else external and not name_hit.ends_with("_"+str(aliases.get(key,key)))
     if key=="osm-1036649354":other=not name_hit.begins_with("OldTownEast/DH_Swit_DE03/")
     if absf(hd.normal.y)>.48 or other:
      skipped.append(hd.rid)
      query.exclude=skipped
      continue
     # Count a recessed entrance only once, after its full profile below.
     if not lane21 and not door23 and not (key=="D74B" and i==1) and not (key=="DF43" and i==3) and not (key=="DF79" and i==0) and not (key=="D967" and i==8) and not (key=="DF7B" and i==1) and not ((key=="12D7" and i==90) or (key=="12D5" and i==0) or (key=="DF7C" and i in [0,1,3,5])):
      ownership[name_hit]=ownership.get(name_hit,0)+1
     direct=true
     break
    query.exclude=omit
    if direct:break
   if key=="D74B" and i==1:
    # The leaf belongs to a separate body, not the structural Lot.
    # Require both leaves and all four jambs, like the DF7B portal.
    direct=preload("res://v660/moscickiego/house30.gd").profile(space)
    if direct:ownership["OldTownEast/D74B_Main:profile"]=1
   if key=="DF43" and i==3:
    direct=direct and preload("res://v660/moscickiego/house29.gd").profile(space)
    if direct:ownership["OldTownEast/DF43_Main:profile"]=1
   if key=="DF79" and i==0:
    direct=direct and preload("res://v660/moscickiego/house26.gd").profile(space)
    if direct:ownership["OldTownEast/DF79_Main:profile"]=1
   if key=="D967" and i==8:
    direct=direct and preload("res://v660/moscickiego/house25.gd").profile(space)
    if direct:ownership["OldTownEast/D967_Entry:profile"]=1
   if key=="DF7B" and i==1:
    direct=preload("res://v660/moscickiego/house24.gd").profile(space)
    if direct:ownership["OldTownEast/DF7B_Main:profile"]=1
   if door23:
    var model23=preload("res://v660/moscickiego/house23.gd")
    var direction23=Vector3(first.x-last.x,0.,first.y-last.y).normalized()
    direct=model23.profile(space,i,Vector3(last.x,0.,last.y),direction23)
    if direct:ownership["OldTownEast/DA10_"+model23.ENTRIES[i][4]+":profile"]=1
   if lane21:
    direct=preload("res://v660/moscickiego/house21.gd").passage_profile(space)
    if direct:ownership["OldTownEast/Lot_DF37:passage"]=1
   if key=="DF7C" and i in [0,1,3,5]:
    # The midpoint ray on the short projection and the west elevation
    # falls inside a doorway. Require both jambs and the inset leaf.
    var model=preload("res://v660/moscickiego/house22.gd")
    var entry22=model.DOORS[i]
    var along22=Vector3(first.x-last.x,0.,first.y-last.y).normalized()
    var face22=along22.cross(Vector3.UP)
    var ok22=0
    for level22 in [1.01,1.823,2.896]:
     for scale22 in [-.61,-.459,0.,.459,.61]:
      var target22=Vector3(last.x,level22+model.BASE,last.y)+along22*(entry22[0]+scale22*entry22[1])
      var leaf22=absf(scale22)<.5
      var hit22=space.intersect_ray(PhysicsRayQueryParameters3D.create(target22+face22*.428,target22-face22*.377))
      if not hit22 or str(hit22.collider.name)!=("DF7C_"+entry22[4] if leaf22 else "Lot_DF7C"):continue
      if hit22.position.distance_to(target22-face22*(.143 if leaf22 else 0.))<.008:ok22+=1
    direct=ok22==15
    if direct:ownership["OldTownEast/DF7C_"+entry22[4]+":profile"]=1
    print("TW660 DF7C profile ",i," ",ok22)
   if key=="DF7D" and i==20:
    direct=preload("res://v660/moscickiego/house20.gd").portal_profile(space)
    if direct:ownership["OldTownEast/MOS_Entry_DF7D:profile"]=1
   if key=="DF7E" and i==12:
    direct=preload("res://v660/moscickiego/house18.gd").porch_profile(space)
    if direct:ownership["OldTownEast/MOS_Entry_DF7E:profile"]=1
   if key=="E4BE" and i==5:
    direct=preload("res://v660/moscickiego/tower.gd").hall_profile(space)
    if direct:ownership["OldTownEast/MOS_Entry_E4BE_hall:profile"]=1
   if key=="D7D4" and i==3:
    # The midpoint falls 195 mm inside the outline, behind the
    # standard 176 mm ray. Require both grilles and their jambs.
    direct=preload("res://v660/sowinskiego.gd").recess_profile(space)
    if direct:ownership["OldTownEast/MOS_D7D4_grille_845:profile"]=1
   if key=="E0D4" and i==1:
    # Front midpoint is inside the measured gate recess, 415 mm
    # behind the cadastral line. Test the rebuilt jambs and lintel.
    direct=preload("res://v660/moscickiego/six.gd").gate_profile(space)
    if direct:ownership["OldTownEast/MOS_Gate_E0D4:profile"]=1
   if key=="E0B4" and i in [4,5,11,12]:
    direct=passage_open and trace.portal_edge(space,query,first,last,i)
    if direct:ownership["OldTownEast/Basztowa:portal:"+str(i)]=1
   if key=="D88B" and i==1:
    direct=cathedral_return(world,space,query)
    if direct:ownership["City/District walls:K4 recess"]=1
   if key=="DB16" and i in [14,16]:
    var valid=archway.masonry.all(func(q):return q[4]) and archway.through.all(func(q):return q[2]=="") and archway.floor.all(func(q):return q[2]> -12.8 and q[2]< -12.4 and q[3]>.95)
    direct=valid
    if valid:ownership["Krakowska/brick650_1493/brick650_1493_col:piers"]=ownership.get("Krakowska/brick650_1493/brick650_1493_col:piers",0)+1
   if key=="1291" and i in [0,7]:
    direct=archway.masonry.all(func(q):return q[4]) and archway.through.all(func(q):return q[2]=="") and archway.floor.all(func(q):return q[2]> -3. and q[2]< -2.65 and q[3]>.95) and archway.sides.all(func(q):return absf(q[2]-1.16)<.005 and q[3]=="PassageWalls")
    if direct:ownership["City/District walls:piers"]=ownership.get("City/District walls:piers",0)+1
   if (key=="12D7" and i==90) or (key=="12D5" and i==0):
    var depth=3.29 if key=="12D7" else 4.08
    var radius=1.04 if key=="12D7" else .957
    var intact=archway.masonry.all(func(q):return q[2]==("District walls" if q[0]!=0. or q[1]>2. else ""))
    var enclosed=archway.back.all(func(q):return q[2]=="PassageWalls" and absf(q[3]-depth)<.005) and archway.sides.all(func(q):return q[2]=="PassageWalls" and absf(q[3]-radius)<.005)
    direct=intact and enclosed and archway.grade.all(func(q):return q[1]=="Walk surface" and q[3]>.95)
    if direct:ownership["K63/PassageWalls:recess"]=1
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
   if not direct and ((key=="E3B4" and i==5) or (key=="E424" and i==6)) and market_lane.valid:
    ownership["OldTownEast/Lot_"+key+":footway"]=1
    direct=true
   if key=="D718" and i in [4,5]:
    var north=JOIN.books(world,space,query,first,last)
    print("TW660 Biblos ",i," ",JSON.stringify(north))
    if not direct and north.valid:
     ownership["OldTownEast/BiblosNorth:"+str(i)]=1
     direct=true
   if i in JOIN.PAIRS.get(key,{}):
    var joint=JOIN.probe(world,space,district,query,survey_rings,key,i)
    print("TW660 joint ",key," ",i," ",JSON.stringify(joint))
    if not direct and joint.valid:
     var shared_name=joint.owner+":shared:"+str(joint.edge)
     ownership[shared_name]=ownership.get(shared_name,0)+1
     direct=true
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
  if not gaps.is_empty() or key in ["D7D1","E0B4","D888","D889","D887"]:
   trace.edges(world,space,query,district,key,outline,gaps)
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
  if key=="DDB9":
   garden_planting(district,space)
   if not garden_checks(space):issues.append("WSD_PORTICO")
  if key=="E0B4" and not passage_open:issues.append("BASZTOWA_CLEARANCE")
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
  if key=="E191" and not selected:issues.append("MISSING_ENVELOPE_OR_FRONTS")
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
  if key=="osm-1032365459":
   var checks=trace_carport(space,query,district,raw_outline)
   print("TW660 carport ",JSON.stringify(checks))
   if checks.posts!=14 or checks.spans!=12 or checks.roofs!=6:issues.append("CHECK_CARPORT")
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
    for edge_index in [6,7,9]:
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
   if key in ["E7E6","E8F1"]:
    # The envelope contains the gable and roof. The lower storey
    # belongs to the separate pierced facade, not the roof mesh.
    var house=world.get_node_or_null("OldTownEast/MOS_"+key)
    if house and house.mesh and house.is_visible_in_tree() and selected and selected.is_visible_in_tree():
     var actual=house.global_transform*house.get_aabb()
     var cap=selected.global_transform*selected.get_aabb()
     var datum=-14.006 if key=="E7E6" else -13.896
     var crest=-4.876 if key=="E7E6" else -4.936
     roof_reading={"height":cap.end.y-datum,"grade":datum,"top":cap.end.y,"facade":actual.size.y}
     height_error=absf(roof_reading.height-item[3])
     if height_error>.026 or absf(cap.end.y-crest)>.006 or actual.position.y>datum or actual.end.y<cap.position.y or actual.size.x<9.:
      issues.append(key+"_ENVELOPE")
    else:issues.append("MISSING_"+key)
   elif key=="DF43":
    # Separate gable and facade meshes. The survey height starts at
    # H200.65, 30 cm below the path at the new entrance.
    var shop29=world.get_node_or_null("OldTownEast/MOS_DF43")
    if shop29 and shop29.is_visible_in_tree() and shop29.mesh and selected and selected.is_visible_in_tree():
     var actual=shop29.global_transform*shop29.get_aabb()
     var ridge=selected.global_transform*selected.get_aabb()
     roof_reading={"height":ridge.end.y+14.196,"grade":-14.196,"top":ridge.end.y,"facade":actual.size.y}
     height_error=absf(roof_reading.height-item[3])
     if height_error>.026 or actual.position.y> -13.896 or actual.end.y<ridge.position.y or actual.size.x<20.38:
      issues.append("DF43_ENVELOPE")
    else:issues.append("MISSING_DF43")
   elif key=="D967":
    # The replacement facade is a separate mesh. Envelope contains
    # only the roof and the narrow wall strip above the cornice.
    var bank=world.get_node_or_null("OldTownEast/MOS_D967")
    if bank and bank.is_visible_in_tree() and bank.mesh and selected and selected.is_visible_in_tree():
     var facade=bank.global_transform*bank.get_aabb()
     var cap=selected.global_transform*selected.get_aabb()
     roof_reading={"height":cap.end.y+14.776,"grade":-14.776,"top":cap.end.y,"facade":facade.size.y}
     height_error=absf(roof_reading.height-item[3])
     if height_error>.01 or facade.size.y<8. or facade.end.y<cap.position.y:issues.append("BANK_ENVELOPE")
    else:issues.append("MISSING_BANK")
   elif key=="D7C9":
    # The low porch and upper return at Katedralny 1 are distinct.
    # Measure both roof planes in world coordinates relative to the
    # surveyed datum. The wall in A483 meets the high return at the NW.
    var upper=world.get_node_or_null("OldTownEast/Katedralny_1_Return")
    if upper and upper.is_visible_in_tree() and upper.mesh:
     var ext=upper.global_transform*upper.get_aabb()
     roof_reading={"mesh":str(upper.get_path()),"top":ext.end.y,"grade":8.91,"height":ext.end.y-8.91,"low_return":ext.position.y}
     # Verify the actual A483 ridge, not just the height of the annex.
     var gable=world.find_child("A483 Plac Katedralny 1",true,false)
     var ridge=-INF
     if gable and gable is MeshInstance3D and gable.mesh and gable.is_visible_in_tree():
      for slot in gable.mesh.get_surface_count():
       for vertex in gable.mesh.surface_get_arrays(slot)[Mesh.ARRAY_VERTEX]:
        var xyz=gable.global_transform*vertex
        if absf(xyz.x-188.855)<.008 and absf(xyz.z+131.838)<.008:ridge=maxf(ridge,xyz.y)
     if absf(ridge-23.1169)>.005:issues.append("MISSING_WEST_RIDGE")
     else:
      roof_reading["gable"]=ridge
      roof_reading["height"]=maxf(ridge,ext.end.y)-8.91
     # Sample the 0.82 square metre wedge across the sloping roof.
     var wedge=PackedVector2Array([Vector2(191.2778,-132.2613),Vector2(191.885,-132.358),Vector2(191.6607,-129.6562)])
     var roof_faces=upper.mesh.get_faces()
     var covered=0
     for i in range(1,51):
      for j in range(1,51-i):
       var spot=wedge[0]+(wedge[1]-wedge[0])*i/51.+(wedge[2]-wedge[0])*j/51.
       var start=Vector3(spot.x,23.5,spot.y)
       for idx in range(0,roof_faces.size(),3):
        var point=Geometry3D.segment_intersects_triangle(start,start-Vector3.UP*1.6,upper.global_transform*roof_faces[idx],upper.global_transform*roof_faces[idx+1],upper.global_transform*roof_faces[idx+2])
        if point and point.y>22.024:
         covered+=1
         break
     roof_reading["seam"]=covered
     if covered!=1225:issues.append("RETURN_GAP")
     if absf(ext.position.y-12.47)>.11:issues.append("MISSING_PORCH_ROOF")
     height_error=absf(roof_reading.height-item[3])
    else:issues.append("MISSING_GABLE")
   elif not references.is_empty() and height_error>maxf(item[3]*.28,1.8):
    roof_reading=roof_sample(roof_assets,outline,limits,district)
    if roof_reading.get("coverage",0.)>=.55:height_error=absf(roof_reading.height-item[3])
   if height_error>maxf(item[3]*.28,1.8):issues.append("CHECK_HEIGHT")
  output.store_line(JSON.stringify({"id":key,"node":item[2],"exists":selected!=null,"samples":visited,"ground":floors,"roof_measurement":roof_reading,"passage_sections":widths,("entry" if key in ["12D7","12D5"] else ("gate_8" if key=="1291" else "gate_41")):archway,"registered_wall":mapped,"common_fraction":common,"source_edges":raw_outline.size(),"gate_posts":post_count,"parking_back_wall":back_wall,"open_bays":clear_span_count,"contacts":walls,"direct_contacts":exact,"verified_bodies":ownership,"unverified_edges":gaps,"colliders":collision_names,"extra_layers":references,"wall_offset_m":discrepancy,"bbox_candidates":matches,"model_sizes":bounds,"survey_size":[limits.size.x,limits.size.y,item[3]],"materials":material_issues,"issues":issues}))
 output.close()
 print("TW660 measured ",plan.size()," parcels")

# Katedralna 4, side door on the short return. Check masonry, inset
# threshold, back of the recess, and lintel independently on the same body.
static func trace_bank(space,query):
 var a=Vector2(-154.025,69.852)
 var b=Vector2(-151.365,70.932)
 var local=Transform3D(Basis(Vector3.UP,-(b-a).angle()),Vector3(a.x,0.,a.y))
 var rows=[]
 for shift in [-.67,0.,.67]:
  var samples=[]
  for dist in [1.971,1.744,1.594,1.48,1.351,1.191,1.078,.933,.832]:
   query.from=local*Vector3(a.distance_to(b)*.5+shift,-2.841,dist)
   query.to=local*Vector3(a.distance_to(b)*.5+shift,-7.625,dist)
   var h=space.intersect_ray(query)
   samples.append([dist,h.position.y,h.normal.y] if h else [dist,-99.,0.])
  rows.append([shift,samples])
 print("TW660 DDD5 treads ",JSON.stringify(rows))

static func trace_carport(space,query,district,outline):
 # Use the survey endpoints and physical colliders. A roof with open
 # sides must not gain invented wall contacts in the general audit.
 var state={"posts":0,"spans":0,"roofs":0,"clearance":[]}
 var a=Vector3(outline[0].x,0.,outline[0].y)
 var b=Vector3(outline[1].x,0.,outline[1].y)
 var along=(b-a).normalized()
 var cross_axis=along.cross(Vector3.UP)
 var ground=preload("res://v660/promenade.gd")
 for station in 7:
  var origin=a.lerp(b,station/6.)
  for inset in [.167,4.787]:
   var post=origin+cross_axis*inset
   post.y=ground.floor_sample(district,post)
   var both=true
   for level in [.12,1.42]:
    var needle=PhysicsPointQueryParameters3D.new()
    needle.position=post+Vector3.UP*level
    needle.collision_mask=1
    var at_post=false
    for hit in space.intersect_point(needle):
     if hit.collider.name=="Lot_osm-1032365459":
      at_post=true
      break
    if not at_post:
     both=false
     print("TW660 missing column ",station," ",inset," ",needle.position)
   if both:state.posts+=1
  if station==6:continue
  var center=a.lerp(b,(station+.5)/6.)+cross_axis*2.477
  center.y=ground.floor_sample(district,center)
  for level in [.38,1.86]:
   query.from=center+Vector3.UP*level-cross_axis*2.56
   query.to=query.from+cross_axis*5.12
   if space.intersect_ray(query).is_empty():state.spans+=1
  query.from=center+Vector3.UP*.15
  query.to=center+Vector3.UP*5.
  var roof=space.intersect_ray(query)
  if roof and roof.collider.name=="CarportRoof_1032365459":
   var clearance=roof.position.y-center.y
   state.clearance.append(clearance)
   if clearance>2.:state.roofs+=1
 return state

static func trace_kolbe(space,query):
 var a=Vector2(-102.46,205.01)
 var b=Vector2(-101.54,220.43)
 var local=Transform3D(Basis(Vector3.UP,-(b-a).angle()),Vector3(a.x,0.,a.y))
 var rows=[]
 for x in [5.89,8.927,10.25,11.548,14.61]:
  var track=[]
  for j in range(14,-4,-1):
   var z=.859+j*.319
   query.from=local*Vector3(x,-2.61,z)
   query.to=local*Vector3(x,-8.,z)
   var hit=space.intersect_ray(query)
   track.append([j,hit.position.y,hit.normal.y] if hit else [j,-99.,0.])
  rows.append([x,track])
 print("TW660 11F6 treads ",JSON.stringify(rows))

static func trace_landings(world,space,query):
 trace_kolbe(space,query)
 trace_bank(space,query)
 var a=Vector2(-801.78,435.61)
 var b=Vector2(-820.62,408.83)
 var local=Transform3D(Basis(Vector3.UP,-(b-a).angle()),Vector3(a.x,0.,a.y))
 var rows=[]
 for col in [.279,.774]:
  var x=a.distance_to(b)*col
  for shift in [-.56,0.,.56]:
   var samples=[]
   for dist in [1.71,1.48,1.327,1.18,.99,.87,.701,.588]:
    query.from=local*Vector3(x+shift,-5.24,dist)
    query.to=local*Vector3(x+shift,-11.23,dist)
    var h=space.intersect_ray(query)
    samples.append([dist,h.position.y,h.normal.y] if h else [dist,-99.,0.])
   rows.append([col,shift,samples])
 print("TW660 E01B treads ",JSON.stringify(rows))
 a=Vector2(154.425,-89.738)
 b=Vector2(131.945,-75.448)
 local=Transform3D(Basis(Vector3.UP,-(b-a).angle()),Vector3(a.x,0.,a.y))
 rows=[]
 for x in [9.089,20.72]:
  for shift in [-.67,0.,.67]:
   for z in [.633,.782,.852]:
    query.from=local*Vector3(x+shift,7.526,z)
    query.to=local*Vector3(x+shift,4.421,z)
    var h=space.intersect_ray(query)
    rows.append([x,shift,z,h.position.y,h.normal.y,str(world.get_path_to(h.collider))] if h else [x,shift,z,-99.,0.,""])
 print("TW660 K2 treads ",JSON.stringify(rows))
 a=Vector2(114.135,-98.288)
 b=Vector2(111.845,-108.058)
 local=Transform3D(Basis(Vector3.UP,-(b-a).angle()),Vector3(a.x,0.,a.y))
 rows=[]
 for x in [.081,1.311,5.017,8.936,9.97]:
  for y in [4.739,5.62,8.11,14.01,18.19]:
   query.from=local*Vector3(x,y,.19)
   query.to=local*Vector3(x,y,-.29)
   var h=space.intersect_ray(query)
   rows.append([x,y,str(world.get_path_to(h.collider)),(local.affine_inverse()*h.position).z] if h else [x,y,"",-99.])
 print("TW660 K3 rear ",JSON.stringify(rows))

static func cathedral_return(world,space,query):
 var a=Vector2(59.455,-32.258)
 var b=Vector2(65.165,-34.868)
 var basis=Transform3D(Basis(Vector3.UP,-(b-a).angle()),Vector3(a.x,0.,a.y))
 var inv=basis.affine_inverse()
 var old=query.hit_back_faces
 query.hit_back_faces=true
 var good=true
 var rows=[]
 for x in [.75,2.41,2.79,3.14,3.566,4.104,5.51]:
  for y in [2.31,3.23,4.35,5.12,5.76,6.11]:
   var jamb=x<2.6 or x>3.82
   var expected=0. if jamb or y>5.56 else (.259 if y<2.5 else 1.008)
   query.from=basis*Vector3(x,y,-1.62)
   query.to=basis*Vector3(x,y,1.56)
   var h=space.intersect_ray(query)
   var owner=str(world.get_path_to(h.collider)) if h else ""
   var depth=(inv*h.position).z if h else -99.
   rows.append([x,y,owner,depth])
   if owner!="City/District walls" or absf(depth-expected)>.003:good=false
 query.hit_back_faces=old
 print("TW660 K4 return ",JSON.stringify(rows))
 return good

static func passage_test(world,space,query):
 var gate=Transform3D(Basis(Vector3.UP,-Vector2(4.39,-11.84).angle()),Vector3(45.995,0,-99.998))
 var hits=[]
 for x in [1.32,1.96,2.77,3.21,4.22,4.96]:
  for y in [4.05,5.21,6.12,7.15]:
   query.from=gate*Vector3(x,y,1.8)
   query.to=gate*Vector3(x,y,-1.96)
   var hit=space.intersect_ray(query)
   hits.append([x,y,str(hit.collider.name),(gate.affine_inverse()*hit.position).z] if hit else [x,y,"none"])
 print("W4 test ",JSON.stringify(hits))
 var pier=world.get_node("OldTownEast/MarketContact_03")
 var rows=[]
 for x in [4.304,4.538,4.726,5.44786]:
  for y in [.31,1.12,1.65,2.073]:
   query.from=pier.to_global(Vector3(x,y,.88))
   query.to=pier.to_global(Vector3(x,y,-1.28))
   var hit=space.intersect_ray(query)
   if hit:rows.append([x,y,str(hit.collider.name),pier.to_local(hit.position).z])
 print("TW660 gallery profile ",JSON.stringify(rows))
