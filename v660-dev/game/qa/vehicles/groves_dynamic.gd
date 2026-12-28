# Supplemental cameras independent of the street-facing view manifest.
func run(controller):
 process_mode=PROCESS_MODE_ALWAYS
 hub=controller
 t=get_tree()
 dir=OS.get_executable_path().get_base_dir()+"/captures"
 DirAccess.make_dir_recursive_absolute(dir)
 log=FileAccess.open(dir+"/telemetry.jsonl",FileAccess.WRITE)
 for i in 12:await t.process_frame
 await hub.begin(4,0)
 await tick(8)
 hub.ui.hide()
 hub.ride.active=false
 hub.a.walker.hide()
 var rig=Camera3D.new()
 rig.near=.04
 rig.far=1600.
 add_child(rig)
 rig.make_current()

 var rip=t.root.find_child("Riparian",true,false)
 if not rip:
  push_error("Could not locate riparian trees")
  t.quit(1)
  return
 var d=rip.get_parent()
 var lamp_clip=AABB(Vector3(-251,-9.,136.),Vector3(12.,17.,15.))
 for obj in d.get_parent().find_children("*","MeshInstance3D",true,false):
  if not obj.mesh or not obj.is_visible_in_tree():continue
  var bounds=obj.global_transform*obj.get_aabb()
  if not bounds.intersects(lamp_clip):continue
  if bounds.size.length()<20.:
   print("TREE_LAMP_MEMBER ",obj.get_path()," ",bounds)
   continue
  if not str(obj.get_path()).contains("Krakowska"):continue
  for i in obj.mesh.get_surface_count():
   var arr=obj.mesh.surface_get_arrays(i)
   var points=arr[Mesh.ARRAY_VERTEX]
   var ids=[]
   var colors=arr[Mesh.ARRAY_COLOR]
   var mat=obj.mesh.surface_get_material(i)
   if not mat:continue
   for k in points.size():
    var vertex=obj.global_transform*points[k]
    if not lamp_clip.has_point(vertex):continue
    ids.append([vertex,colors[k] if colors else null])
   if not ids.is_empty():
    print("TREE_LAMP_RAW ",obj.name," ",i," ",mat.resource_name," ",ids.size()," ",ids.slice(0,4))
 for light in d.a.lamps:
  if lamp_clip.has_point(light.global_position):print("TREE_LAMP_SOURCE ",light.get_path()," ",light.global_position)
 var block=rip.get_node("Roots")
 var grounded=0
 var space=rip.get_world_3d().direct_space_state
 for shape in block.get_children():
  var root=shape.global_position-Vector3.UP*(shape.shape.height*.5-.127)
  var offset=Vector3(.007,.0,.013)
  var ray=PhysicsRayQueryParameters3D.create(root+offset+Vector3.UP*1.656,root+offset-Vector3.UP*1.5)
  ray.exclude=[block.get_rid()]
  var hit=space.intersect_ray(ray)
  if not hit.is_empty() and absf(root.y-hit.position.y)<.13:
   grounded+=1
  else:print("ROOT_MISS ",root," hit=",hit)
 print("TREE_BASES ",grounded,"/",block.get_child_count())
 check("ROOTS_ON_GROUND",grounded==block.get_child_count())
 # Independent collision rays test each face of the grounded annex.
 var lot=d.get_node_or_null("Lot_D9C6")
 var y0=d.height(55,-433)
 var taps=0
 if lot:
  var centre=Vector3(55.37,y0+1.54,-433.45)
  for n in [Vector3.LEFT,Vector3.RIGHT,Vector3.FORWARD,Vector3.BACK,Vector3.UP]:
   var ray=PhysicsRayQueryParameters3D.create(centre+n*4.4,centre)
   var hit=space.intersect_ray(ray)
   if not hit.is_empty() and hit.collider==lot:
    var span=(hit.position-centre).length()
    if span>2.17 and span<3.41:taps+=1
    print("TW_LOT_RAY ",n," ",hit.position," ",span)
 check("UTILITY_5_FACES",taps==5)
 var posts=[[-23.,1.3,12.,-23.,-.27,17.,66.],[-30.,.75,20.44,-19.,-.18,14.,64.],[-13.,.823,12.25,-28.,-.4,19.,61.],[-20.,7.,16.,-20.,-.3,15.,69.],[3.,1.61,-2.,12.,.76,-1.62,65.],[18.5,2.1,-9.6,17.87,.86,-4.28,64.],[9.1,7.,1.,8.,.14,.65,68.],[22.,2.09,-7.3,1.3,.53,2.3,62.],[16.95,1.53,-6.34,17.87,.56,-4.28,62.],[19.68,1.5,-4.81,17.83,.56,-4.34,68.]]
 for i in posts.size():
  var r=posts[i]
  rig.global_position=Vector3(r[0],r[1],r[2])
  rig.look_at(Vector3(r[3],r[4],r[5]))
  rig.reset_physics_interpolation()
  rig.fov=r[6]
  await shot("posts_%02d"%i)
 var views=[
  [432,-25,441,-34,1.63,4.27],
  [428,-55,439,-34,1.64,4.13],
  [447,-19,439,-35,1.64,4.73],
  [395,16,398,33,1.63,4.75],
  [419,45,399,39,1.68,4.58],
  [445,50,466,49,1.63,3.98],
  [442,86,450,98,1.64,3.52],
  [441,130,450,131,1.67,4.73],
  [445,153,447,175,1.63,2.1],
  [446,171,438,157,1.65,4.14],
  [446,171,454,183,1.65,4.12],
  [446,171,417,171,1.65,2.8],
  [446,171,468,167,1.65,2.8],
  [446,184,446,161,1.64,2.1],
  [438,217,433,206,1.63,3.76],
  [419,253,428,244,1.63,3.58],
  [409,165,431,162,1.68,4.1],
  [343,184,331,184,1.71,3.79],
  [463,160,482,152,1.64,3.46],
  [505,139,494,141,1.68,3.72],
  [478,-165,479,-179,1.69,5.32],
  [558,-122,567,-112,1.68,3.28],
  [451,199,446,161,34.,1.7],
  [405,181,409,174,36.,2.],
  [426,-19,442,-35,29.,1.],
  [468,-170,478,-172,26.,3.],
  [416,46,403,48,42.,2.],
  [446,160,439,158,1.65,5.1],
  [438,-29,439,-33,1.66,4.32],
  [424,171,439,163,3.8,1.26],
  [431,171,410,166,3.5,1.45],
  [465,168,446,162,4.1,1.18],
  [397,173,413,165,3.9,1.09],
  [417,171,432,176,3.8,1.21],
  [443,170,421,176,3.1,1.18],
  [467,163,451,177,3.6,.68],
  [423,174,429,177,1.63,.43]]
 for season in [2,0,1]:
  hub.a.quick_dusk=false
  var s=hub.a.city.settings.values
  s.season=season
  s.time=1
  s.weather=0
  hub.a.seasonal(s)
  hub.a.update_light(.1,s,rig,true)
  # Mobility owns the parked snow layer. Advance it through the same
  # season transition as gameplay before freezing the detached camera.
  hub.ride.active=true
  await tick(8)
  hub.ride.active=false
  rig.make_current()
  for n in 10:await t.process_frame
  var powder=0
  for car in hub.ride.cars:
   if car.get_child(0).get_node("shell/snow").visible:powder+=1
  print("AVENUE_POWDER ",season," ",powder,"/",hub.ride.cars.size())
  check("PARKED_POWDER_"+str(season),powder==(hub.ride.cars.size() if season==2 else 0))
  check("SEASON_"+str(season),hub.a.last_season==season and rip.get_node("Green").is_visible_in_tree()==(season!=2))
  check("WILLOW_"+str(season),rip.has_node("Green/RetainingLeaves") and rip.get_node("Green/RetainingLeaves").is_visible_in_tree()==(season!=2))
  # View through the actual parked car, both pavements, a close-up and
  # a second section of the avenue. Repeat identically for each season.
  var avenue_shots=[
   [-414.74,-8.6,257.24,-420.,-10.3,259.6,64.],
   [-421.,-8.72,253.,-434.,-6.32,265.4,64.],
   [-418.2,-9.41,255.05,-432.81,-7.91,254.2,60.],
   [-411.38,-8.58,257.01,-426.54,-6.83,253.29,53.],
   [-329.1,-7.31,186.,-331.82,-5.35,182.32,68.],
   [-234.,-4.9,136.,-243.92,-3.37,144.09,67.],
   [-239.6,-5.16,185.54,-249.34,-1.89,187.422,67.]]
  var total=0
  var visible_now=0
  for cluster in rip.get_node("Green").get_children():
   if not cluster is MultiMeshInstance3D or not cluster.name.begins_with("Avenue_"):continue
   total+=cluster.multimesh.instance_count
   if cluster.is_visible_in_tree():visible_now+=cluster.multimesh.instance_count
  print("AVENUE_SEEN ",season," ",visible_now,"/",total)
  check("AVENUE_"+str(season),total>=1043 and visible_now==(0 if season==2 else total))
  for i in avenue_shots.size():
   var r=avenue_shots[i]
   rig.global_position=Vector3(r[0],r[1],r[2])
   rig.look_at(Vector3(r[3],r[4],r[5]))
   rig.reset_physics_interpolation()
   rig.fov=r[6]
   await shot("avenue_%d_%02d"%[season,i])
  var paved=[
   [-417.8,-9.285,256.11,-420.69,-10.785,254.86,65.],
   [-421.1,-9.284,250.9,-433.24,-10.761,256.3,59.],
   [-540.,-10.373,255.,-537.848,-11.873,252.7,65.],
   [-544.4,-10.427,250.,-544.53,-11.46,245.12,59.],
   [-538.,-9.927,251.2,-548.21,-11.63,245.91,61.],
   [103.,5.33,-185.7,101.984,4.478,-186.544,64.],
   [79.,4.05,-198.,76.1,1.31,-200.,72.],
   [-541.72,2.4,253.,-543.12,-11.73,245.1,61.]]
  for n in paved.size():
   var r=paved[n]
   rig.global_position=Vector3(r[0],r[1],r[2])
   rig.look_at(Vector3(r[3],r[4],r[5]))
   rig.reset_physics_interpolation()
   rig.fov=r[6]
   await shot("paving_%d_%02d"%[season,n])
   if n==0 and season==0:surface_probes(rig,"Summer_Krakowska")
   if n==4 and season==2:surface_probes(rig,"Winter_Swit")
  var forecourt=d.get_node("DH_Swit_DE03/Apron").get_active_material(0)
  check("APRON_SEASON_"+str(season),forecourt is ShaderMaterial and forecourt.get_shader_parameter("winter")==bool(season==2) and absf(forecourt.get_shader_parameter("water")-.04)<.01)
  if season==0:
   s.weather=3
   hub.a.seasonal(s)
   hub.a.update_light(.1,s,rig,true)
   for step in 13:await t.process_frame
   check("APRON_WET",absf(forecourt.get_shader_parameter("water")-1.)<.01)
   for i in [0,1,2,3,4,7]:
    var r=paved[i]
    rig.global_position=Vector3(r[0],r[1],r[2])
    rig.look_at(Vector3(r[3],r[4],r[5]))
    rig.reset_physics_interpolation()
    rig.fov=r[6]
    await shot("paving_wet_%02d"%i)
   s.weather=0
   hub.a.seasonal(s)
   hub.a.update_light(.1,s,rig,true)
   for step in 12:await t.process_frame
   check("APRON_DRIED",absf(forecourt.get_shader_parameter("water")-.04)<.01)
  var lit_positions=[[-249.53,-5.24,144.26,-242.,-4.81,140.,68.],[-251.11,-5.06,140.24,-249.44,-4.118,146.9,63.],[-239.,-5.22,141.,-248.27,-4.,146.,65.],[-252.33,-2.61,143.267,-253.44,-2.4,148.66,61.],[-247.,3.613,141.,-249.72,-6.128,146.24,56.],[-240.237,-5.096,138.871,-250.34,-3.9,151.6,72.],[-252.73,-5.966,147.2,-253.44,-6.945,148.66,58.]]
  for i in lit_positions.size():
   var r=lit_positions[i]
   rig.global_position=Vector3(r[0],r[1],r[2])
   rig.look_at(Vector3(r[3],r[4],r[5]))
   rig.reset_physics_interpolation()
   rig.fov=r[6]
   await shot("lamps_%d_%02d"%[season,i])
  if season==0:
   for wing_id in ["DDC1","D72A"]:
    var wing_body=d.get_node_or_null("Lot_"+wing_id)
    check("WING_"+wing_id,wing_body and wing_body.has_node("Pitch") and wing_body.get_child(0) is CollisionShape3D and wing_body.get_child(0).shape.get_faces().size()==(24 if wing_id=="DDC1" else 30))
   var west_area=[
    [173.,4.494,-379.,179.,5.42,-372.,68.],[167.,3.8,-361.7,177.,5.27,-362.,67.],
    [174.81,3.789,-345.46,177.64,4.76,-352.09,71.],[176.,18.,-384.,179.,4.45,-361.,59.],
    [195.,6.94,-394.,191.,7.14,-383.,58.],[200.75,7.153,-383.17,191.,7.411,-382.,64.],
    [182.57,5.981,-374.820,191.84,8.269,-381.438,63.],[212.,27.,-387.,194.,5.47,-376.21,66.],
    [177.24,5.242,-384.693,195.,8.37,-371.8,66.],[205.,6.586,-379.,190.,8.12,-369.,62.]]
   for k in west_area.size():
    var r=west_area[k]
    rig.global_position=Vector3(r[0],r[1],r[2])
    rig.look_at(Vector3(r[3],r[4],r[5]))
    rig.reset_physics_interpolation()
    rig.fov=r[6]
    await shot("wing_%02d"%k)
  if season==0:
   var mast20=d.get_node_or_null("Krakowska_10_Mast")
   var sample20=Vector3(-253.44,-7.18547,148.66)
   if mast20:
    var support20=space.intersect_ray(PhysicsRayQueryParameters3D.create(sample20+Vector3(.279,1.24,.0),sample20+Vector3(.279,-1.24,.0),1,[hub.a.walker.get_rid()]))
    print("TW_MAST_GRADE ",support20.position if support20 else "none")
    check("MAST_POSITION",mast20.global_position.distance_to(sample20+Vector3.UP*2.293)<.008)
   var target0=Vector3(-540.,0.,255.)
   var aim0=Vector3(1.,0.,-43.).normalized()
   var h0=space.intersect_ray(PhysicsRayQueryParameters3D.create(target0+Vector3.UP*13.,target0-Vector3.UP*24.,1,[hub.a.walker.get_rid()]))
   if h0:
    rig.global_position=h0.position+Vector3.UP*1.65
    rig.look_at(rig.global_position+aim0*2.35+aim0.cross(Vector3.UP)*2.1-Vector3.UP*1.5)
    rig.fov=65.
    await shot("street_dry_swit")
    surface_probes(rig,"SwitSky")
    s.weather=2
    hub.a.seasonal(s)
    hub.a.update_light(.1,s,rig,true)
    for t_sw in 16:await t.process_frame
    await shot("street_wet_swit")
    s.weather=0
    hub.a.seasonal(s)
    hub.a.update_light(.1,s,rig,true)
    for t_sw in 15:await t.process_frame
  var display=[
   [-246.2,-5.921,143.29,-244.957,-6.838,144.098,54.],
   [-244.26,-5.37,142.58,-244.957,-6.872,144.098,54.],
   [-331.82,-8.13,180.7,-331.82,-9.03,182.32,58.],
   [273.988,6.81,-374.139,273.58,5.741,-372.,72.],
   [276.18,6.11,-372.66,273.58,5.238,-372.,65.],
   [272.8,5.94,-379.69,276.,5.46,-375.64,55.],
   [274.81,5.82,-379.56,275.11,5.683,-374.1,62.],
   [272.16,5.271,-375.83,272.18,4.934,-374.872,58.],
   [278.46,5.794,-377.775,276.587,4.975,-374.608,57.],
   [288.58,6.157,-354.833,289.99,6.38,-347.836,59.],
   [296.554,5.678,-314.198,291.42,6.19,-314.92,61.],
   [293.88,5.603,-313.86,291.281,6.383,-314.78,57.],
   [299.546,5.361,-311.485,291.42,11.31,-314.92,58.],
   [299.074,5.664,-316.919,291.42,10.48,-314.92,82.],
   [303.31,5.494,-335.641,295.07,10.91,-334.39,74.],
   [304.5,5.778,-342.21,281.765,9.58,-371.675,68.],
   [297.06,5.987,-339.92,307.324,7.36,-367.36,74.],
   [255.31,6.239,-397.412,240.88,10.263,-393.72,59.],
   [248.11,6.312,-395.85,249.733,7.962,-419.12,66.],
   [275.96,6.235,-401.73,267.33,7.414,-415.21,61.],
   [251.11,26.345,-382.71,231.13,5.16,-410.34,68.]]
  for n in (display.size() if season==0 else 12):
   var k=n if season==0 else [0,2,3,4,6,9,15,16,17,18,19,20][n]
   var r=display[k]
   rig.global_position=Vector3(r[0],r[1],r[2])
   rig.look_at(Vector3(r[3],r[4],r[5]))
   rig.reset_physics_interpolation()
   rig.fov=r[6]
   await shot("detail_%d_%02d"%[season,k])
   if k==1 and season==0:surface_probes(rig,"K20")
  var fountain=d.get_node_or_null("Szczepanik_Fountain")
  check("FOUNTAIN_SEASON_"+str(season),fountain!=null and fountain.visible==(season!=2) and fountain.emitting==(season!=2))
  var park_entries=[
   [293.918,5.366,-290.46,295.,8.436,-316.,63.],
   [296.68,5.244,-315.87,291.5,10.48,-315.1,83.],
   [301.74,5.176,-341.44,294.86,8.48,-333.84,73.],
   [278.,6.15,-370.334,277.9,10.751,-349.5,45.],
   [275.5,6.176,-379.91,275.,5.946,-376.,53.],
   [291.,5.634,-366.241,277.,5.341,-377.,65.],
   [285.,38.751,-399.,278.,6.,-361.,72.],
   [318.33,4.981,-411.,286.,7.528,-323.,53.],
   [305.98,5.261,-360.,319.,9.352,-362.,72.],
   [301.33,5.266,-330.,316.,9.392,-336.,72.],
   [248.78,6.841,-376.,235.,8.91,-391.,62.],
   [263.,5.981,-364.,274.,11.1,-350.,62.],
   [294.015,5.237,-305.24,285.917,8.635,-290.,71.],
   [297.794,5.373,-326.,292.251,5.992,-319.,53.],
   [306.17,5.21,-363.,286.,6.725,-286.,56.]]
  for n in (park_entries.size() if season==0 else 3):
   var k=n if season==0 else [3,4,6][n]
   var r=park_entries[k]
   rig.global_position=Vector3(r[0],r[1],r[2])
   rig.look_at(Vector3(r[3],r[4],r[5]))
   rig.reset_physics_interpolation()
   rig.fov=r[6]
   await shot("park_%d_%02d"%[season,k])
  for i in views.size():
   if season!=2 and i not in [0,4,7,9,10,11,12,16,20,22,23,26,27,28,29,30,31,32,33,34,35,36]:continue
   var r=views[i]
   var h=d.height(r[0],r[1]) if i not in [9,10,11,12] else -9.578
   rig.global_position=Vector3(r[0],h+r[4],r[1])
   rig.look_at(Vector3(r[2],d.height(r[2],r[3])+r[5],r[3]))
   rig.reset_physics_interpolation()
   rig.fov=65.
   await shot("grove_%d_%02d"%[season,i])
 var facade12=t.root.find_child("*W12 D99D",true,false)
 if facade12:
  var raw=FileAccess.open(dir+"/W12.jsonl",FileAccess.WRITE)
  for n in facade12.mesh.get_surface_count():
   var src=facade12.mesh.surface_get_arrays(n)
   var material=facade12.mesh.surface_get_material(n)
   var verts=src[Mesh.ARRAY_VERTEX]
   var indices=src[Mesh.ARRAY_INDEX]
   if indices==null or indices.is_empty():indices=PackedInt32Array(range(verts.size()))
   var coords=[]
   for p in verts:
    var v=facade12.global_transform*p
    coords.append([snappedf(v.x,.0001),snappedf(v.z,.0001),snappedf(v.y,.0001)])
   raw.store_line(JSON.stringify([n,material.resource_name,coords,Array(indices)]))
  raw.close()
  print("TW_W12 ",facade12.get_path()," ",facade12.mesh.get_surface_count())
 var krus=[
  [93.,5.46,-174.,92.,13.4,-199.,51.],
  [90.,5.35,-180.,92.,13.,-201.,63.],
  [82.,4.7,-189.,85.,11.18,-202.,73.],
  [114.,5.14,-199.7,99.,11.13,-204.,66.],
  [96.8,5.1,-191.,94.,8.12,-198.,70.],
  [92.,15.6,-190.,92.,15.3,-198.,67.],
  [99.,29.,-182.,91.82,19.5,-202.,48.]]
 for i in krus.size():
  var r=krus[i]
  rig.global_position=Vector3(r[0],r[1],r[2])
  rig.look_at(Vector3(r[3],r[4],r[5]))
  rig.reset_physics_interpolation()
  rig.fov=r[6]
  await shot("krus_%02d"%i)
 var pair=[
  [260.,6.357,-236.,272.,11.621,-249.,61.],
  [270.,6.36,-235.,271.3,11.67,-248.,65.],
  [283.,6.14,-239.,275.45,11.61,-248.,67.],
  [286.71,6.12,-243.,279.1,10.51,-250.,69.],
  [288.,5.986,-253.,281.12,11.16,-256.,79.],
  [273.2,6.201,-240.,272.13,7.23,-247.,57.],
  [276.,25.,-227.,272.07,15.37,-253.,51.],
  [280.6,6.247,-235.,296.4,10.773,-249.,53.],
  [284.94,5.84,-253.8,292.269,10.528,-255.6,75.],
  [288.,5.857,-241.,294.,10.48,-245.4,78.],
  [300.217,5.51,-232.48,300.554,10.378,-245.,61.],
  [308.,5.28,-237.5,303.,8.17,-243.,63.],
  [325.,4.865,-228.,290.1,8.52,-245.,51.],
  [296.,28.72,-227.,299.94,13.114,-248.,52.],
  [103.,5.33,-185.7,91.675,3.98,-194.5,66.],
  [88.,4.87,-191.,81.,2.46,-202.,66.],
  [77.32,2.035,-201.643,82.46,3.26,-203.036,76.],
  [84.51,18.47,-188.9,81.652,2.45,-202.857,72.]]
 for i in pair.size():
  var r=pair[i]
  rig.global_position=Vector3(r[0],r[1],r[2])
  rig.look_at(Vector3(r[3],r[4],r[5]))
  rig.reset_physics_interpolation()
  rig.fov=r[6]
  await shot("corner_%02d"%i)
 var doors=[[58.34,-6.5571,-358.26,.04867,-.080483],[319.724,-.5113,14.5784,.097396,-1.20854],[495.194,4.1255,-138.061,.081423,-1.34154],[419.355,-8.1465,255.684,.0907,3.00188]]
 for i in doors.size():
  var r=doors[i]
  rig.global_position=Vector3(r[0],r[1],r[2])
  rig.rotation=Vector3(r[3],r[4],0.)
  rig.reset_physics_interpolation()
  rig.fov=67.
  await shot("approach_%d"%i)
 var angles=[
  [335.,3.71,10.,348.,10.4,14.,66.],
  [345.,3.93,6.,345.,8.,12.,76.],
  [362.,1.62,-.13,348.,8.34,8.,69.],
  [331.,.14,10.,329.,4.,5.,69.],
  [60.,-7.11,-377.,74.,-4.696,-378.,58.],
  [66.,-9.14,-420.,55.,-9.32,-432.,65.],
  [55.,-9.725,-423.,55.,-9.345,-431.,59.],
  [59.664,-8.523,-427.283,55.,-9.23,-433.,68.],
  [66.,-9.317,-444.,55.,-9.124,-433.,65.],
  [49.,-9.712,-438.,55.,-9.605,-433.,72.],
  [55.,2.61,-432.81,55.,-9.081,-433.,57.],
  [52.,-9.3,-414.,79.,-7.11,-397.,67.],
  [561.,4.134,-155.,624.,2.33,-171.,59.],
  [414.,-8.514,309.,407.,-7.862,342.,58.],
  [-421.,-8.7,253.,-420.,-10.3,259.6,64.],
  [-414.74,-8.6,257.24,-420.,-10.3,259.6,64.],
  [-420.,-2.9,258.,-420.,-10.3,259.6,57.],
  [-424.,-9.65,263.,-420.,-10.26,259.6,68.],
  [-416.,-9.7,256.,-420.,-10.14,259.6,71.],
  [310.,-.33,18.16,348.,6.103,15.,53.],
  [327.,.561,10.22,346.,7.422,16.,74.],
  [335.,16.,-8.,352.,11.714,14.,64.],
  [330.,27.,21.,353.,9.574,13.,54.],
  [358.,1.24,-3.,346.,4.667,11.,74.],
  [347.,1.36,5.,346.,1.843,11.,65.],
  [655.,3.704,-180.,624.,10.4,-181.,65.],
  [627.,3.74,-169.,647.,9.,-181.,59.],
  [586.,4.11,-164.,608.,9.,-155.,64.],
  [584.,23.76,-132.,618.,4.,-176.,59.],
  [573.,6.25,-195.,629.,7.,-176.,77.],
  [440.,-8.441,320.46,412.,-5.31,345.,59.],
  [403.,-8.35,333.,416.,-6.54,341.,72.],
  [59.,-9.52,-424.,54.,-9.22,-431.,74.]]
 for i in angles.size():
  var r=angles[i]
  rig.global_position=Vector3(r[0],r[1],r[2])
  rig.look_at(Vector3(r[3],r[4],r[5]))
  rig.reset_physics_interpolation()
  rig.fov=r[6]
  await shot("forms_%d"%i)
 var facade04=t.root.find_child("Rynek 04",true,false)
 var f04=Transform3D(Basis(Vector3.UP,1.8309114),Vector3(202.657,6.547923,-55.)).affine_inverse()*facade04.global_transform
 for i in facade04.mesh.get_surface_count():
  var rows=facade04.mesh.surface_get_arrays(i)
  var material=facade04.mesh.surface_get_material(i)
  var points={}
  for v in rows[Mesh.ARRAY_VERTEX]:
   var p=f04*v
   if p.y>13.88 and p.z>-.96:points[Vector3(snappedf(p.x,.01),snappedf(p.y,.01),snappedf(p.z,.01))]=true
  if points.size()>0:print("D887_LAYOUT ",i," ",material.resource_name if material else "none"," ",points.size()," ",points.keys().slice(0,8))
 var hall_views=[[224.,7.95,-46.,241.,16.22,-75.,53.],[229.35,8.23,-52.,240.,13.875,-73.,53.],[222.,28.,-52.,199.,20.,-66.,44.],[219.,8.17,-68.,199.,13.7,-65.,53.],[257.,8.13,-71.,242.,13.,-73.,74.],[238.,8.11,-65.,244.,10.29,-73.,51.]]
 for i in hall_views.size():
  var r=hall_views[i]
  rig.global_position=Vector3(r[0],r[1],r[2])
  rig.look_at(Vector3(r[3],r[4],r[5]))
  rig.reset_physics_interpolation()
  rig.fov=r[6]
  await shot("hall_%02d"%i)
 var lens=d.get_parent().get_node("Krakowska/lantern650_3").get_active_material(0)
 if lens is StandardMaterial3D:
  print("FIXTURE_ACTIVE day ",lens.emission_energy_multiplier)
  check("LAMP_DAY",lens.emission_energy_multiplier<.08)
 var s0=hub.a.city.settings.values
 s0.season=2
 s0.weather=2
 s0.time=2
 hub.a.seasonal(s0)
 hub.a.update_light(.1,s0,rig,true)
 for n in 14:await t.process_frame
 for i in 2:
  var r=[[-251.11,-5.06,140.24,-249.44,-4.118,146.9,63.],[-252.33,-2.61,143.267,-253.44,-2.4,148.66,61.]][i]
  rig.global_position=Vector3(r[0],r[1],r[2])
  rig.look_at(Vector3(r[3],r[4],r[5]))
  rig.reset_physics_interpolation()
  rig.fov=r[6]
  await shot("lamps_dusk_%02d"%i)
 if lens is StandardMaterial3D:
  print("FIXTURE_ACTIVE dusk ",lens.emission_energy_multiplier)
  check("LAMP_DUSK",lens.emission_energy_multiplier>.1)
 log.close()
 t.quit(1 if bad else 0)


# Cast against visible triangles instead of collision volumes, so multiple
# old pavement meshes in the same place can be identified independently.
func surface_probes(rig,key):
 var viewport=rig.get_viewport().get_visible_rect().size
 var p=rig.global_position
 for screen in [Vector2(.767,.474),Vector2(.578,.191),Vector2(.817,.18),Vector2(.471,.559)]:
  var v=rig.project_ray_normal(screen*viewport)
  for obj in hub.ext.get_parent().find_children("*","MeshInstance3D",true,false):
   if not obj.mesh or not obj.is_visible_in_tree():continue
   var bounds=obj.global_transform*obj.get_aabb()
   if bounds.intersects_ray(p,v)==null:continue
   var t0=obj.global_transform.affine_inverse()
   var local=t0*p
   var dir_local=t0.basis*v
   for i in obj.mesh.get_surface_count():
    var arr=obj.mesh.surface_get_arrays(i)
    var points=arr[Mesh.ARRAY_VERTEX]
    var indices=arr[Mesh.ARRAY_INDEX]
    if indices==null or indices.is_empty():indices=PackedInt32Array(range(points.size()))
    for j in range(0,indices.size(),3):
     var a=points[indices[j]]
     var b=points[indices[j+1]]
     var c=points[indices[j+2]]
     var hit=Geometry3D.ray_intersects_triangle(local,dir_local,a,b,c)
     if hit==null:continue
     if (obj.global_transform*hit).distance_to(p)>28.:continue
     if key=="SwitSky" or key=="K20":
      var debug_mat=obj.get_active_material(i)
      if debug_mat is ShaderMaterial:
       print("STREET_MAT ",key," ",screen," ",obj.name," ",i," ",debug_mat.shader.resource_path," ",(debug_mat.get_shader_parameter("winter") if debug_mat.shader.code.contains("uniform bool winter") else "X")," ",(debug_mat.get_shader_parameter("footway") if debug_mat.shader.code.contains("uniform bool footway") else "X")," ",(debug_mat.get_shader_parameter("road_mesh") if debug_mat.shader.code.contains("uniform bool road_mesh") else "X")," ",debug_mat.shader.code.left(40))
     print("TRI_HIT ",key," ",screen," ",obj.name," ",i," ",obj.global_transform*hit," ",a," ",b," ",c," ",obj.get_active_material(i)," ",arr[Mesh.ARRAY_COLOR][indices[j]] if arr[Mesh.ARRAY_COLOR]!=null else "none")
