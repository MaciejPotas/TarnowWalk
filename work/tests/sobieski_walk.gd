extends SceneTree
var failures=0
func check(ok,msg):
 print("PASS " if ok else "FAIL ",msg)
 if not ok:failures+=1

func press(a,code):
 var key=InputEventKey.new()
 key.keycode=code
 key.pressed=true
 a._unhandled_key_input(key)

func _initialize():call_deferred("run")
func run():
 change_scene_to_file("res://world/walk.tscn")
 for i in 6:await process_frame
 var city=current_scene.get_node("CityLife")
 var walker=current_scene.get_node("Walker")
 var a=city.environment
 var initial=city.settings.values.duplicate()
 if "--sobieski-walk" not in OS.get_cmdline_user_args():a.study.launch_walk(a)
 for i in 75:await physics_frame
 var detail=a.detail
 check(a.study.launch_ready and not paused and city.initialized,"Playable showcase starts directly")
 check(walker.is_on_floor(),"Square spawn is on the ground")
 var cam=root.get_camera_3d()
 check(cam.global_position.distance_to(a.study.POSITION)<.035,"Walking camera matches the study position "+str(cam.global_position))
 check(cam.global_rotation.distance_to(a.study.VIEW)<.002,"Walking camera matches the study angle "+str(cam.global_rotation))
 check(a.refine and a.quick_dusk and a.dark>.7 and a.flakes.emitting,"New winter look starts with snowfall")
 check(a.sun.shadow_opacity<a.day_shadow_strength*.26,"Winter twilight softens the distant roof shadow")
 check(initial==city.settings.values,"Showcase preserves menu choices")
 check(detail.stonework.detail.visible and detail.stonework.detail.mesh.get_surface_count()==4,"Stonework and reflective lower sashes in four batches")
 check(detail.coach.detail.visible and detail.coach.detail.mesh.get_surface_count()==1,"Single batch for brass and surrounds")
 check(detail.banks.details.visible and detail.banks.details.mesh.get_surface_count()==2,"Two batches for snowbanks and planters")
 check(detail.coach.surfaces.all(func(s):return detail.coach.tram.get_active_material(s[0])==s[2]),"Coach overrides active")
 var cafe=detail.coach.cafe
 var service=detail.coach.cafe_after
 var original_tables=detail.coach.cafe_before
 check(cafe.is_visible_in_tree() and cafe.mesh==service and service.get_surface_count()==2,"Cafe service uses original batch count")
 check(cafe.get_active_material(0)==detail.coach.porcelain and cafe.get_active_material(1)==detail.coach.shades,"Service and shades bound to coach")
 var first=original_tables.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
 var next=service.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
 check(next.size()>first.size()+200 and next.slice(0,first.size())==first,"Preserved furniture and added table settings")
 var supported=true
 for v in next.slice(first.size()):
  supported=supported and v.y>=2.7159 and v.y<3.41 and absf(v.z)<.88
 check(supported,"Serving pieces remain above tabletops inside the car")
 var edging=detail.coach.paving
 var shadow=detail.coach.border
 check(edging.get_active_material(2)==shadow and shadow.shader.get_shader_uniform_list().size()==7,"Limestone tread shadow bound")
 var rail_shader=detail.coach.tram.get_active_material(0)
 check(rail_shader is ShaderMaterial and rail_shader.get_shader_parameter("layer")==11.,"Steel tread shares the coach lighting")
 var chalk=detail.coach.menu
 check(chalk!=null and chalk.is_visible_in_tree() and chalk.mesh.get_surface_count()==1,"Chalkboard active with one draw surface")
 var chalk_mat=chalk.get_active_material(0)
 var ink=chalk_mat.get_shader_parameter("ink").get_image()
 check(ink.get_size()==Vector2i(512,640) and ink.has_mipmaps(),"Menu texture is filtered and full-size")
 var strokes=0
 for y in range(188,414,3):
  for x in range(75,440,3):
   if ink.get_pixel(x,y).a>.5:strokes+=1
 check(strokes>350 and strokes<4100,"Visible chalk strokes separated by slate")
 var letters=chalk.mesh.surface_get_arrays(0)
 var normals=letters[Mesh.ARRAY_NORMAL]
 var uv=letters[Mesh.ARRAY_TEX_UV]
 var pos=letters[Mesh.ARRAY_VERTEX]
 var readable=pos.size()==12
 for i in [0,6]:
  var across=pos[i+1]-pos[i]
  var normal=(pos[i+2]-pos[i]).cross(across).normalized()
  readable=readable and normal.dot(normals[i])>.99 and uv[i+1].x>uv[i].x and across.z*normal.x<0.
 check(readable,"Both menu faces are upright and readable")
 var glazing=detail.coach.tram.get_active_material(4)
 check(glazing.shader.get_shader_uniform_list().size()==2,"Glazing shader compiled")
 check(glazing.get_shader_parameter("square_view")!=null and glazing.get_shader_parameter("square_view")==a.window_mat.get_shader_parameter("square_view"),"Tram shares the facade reflection map")
 check(detail.coach.trims.shader.get_shader_uniform_list().size()==3,"Coach shader compiled")
 check(detail.fields.size()==5 and detail.fields.has_all(["ground","targowa","palace","micro","powder"]) and detail.surfaces.size()==14 and detail.snow_layers.size()==5,"Shared maps for two facades and the street")
 for k in detail.fields:
  var tex=detail.fields[k].get_image()
  check(tex.has_mipmaps() and tex.get_mipmap_count()>=9,"Filtered map "+str(k))
 var field=detail.fields.ground.get_image()
 var coach=field.get_pixel(716,338)
 var clear=field.get_pixel(915,433)
 check(coach.r>clear.r+.20,"Sky occlusion below the tram "+str(coach)+" vs "+str(clear))
 check(detail.surfaces.all(func(s):return s[0].get_shader_parameter("relief_pass") and s[0].get_shader_parameter("visibility_map")==detail.fields[s[1]]),"All visibility fields bound")
 if RenderingServer.get_current_rendering_method()=="forward_plus":
  check(detail.soft_sun and root.use_debanding and a.sun.light_angular_distance>.5 and a.env.ssr_enabled and a.env.ssil_enabled,"High preset and filtered shadows")
 check(detail.snow_layers.all(func(m):return m.get_shader_parameter("display_mask")==Vector4.ONE),"Snow receives the four shop lights")
 var mm=detail.coach.detail.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
 var supports=[0,0]
 var rail_reach=[0.,0.]
 var sleeper_reach=[0.,0.]
 var open_ends=true
 for v in mm:
  var end_index=int(v.x>0.)
  if absf(v.x)>4.24 and absf(v.z)<.85 and v.y<1.43:open_ends=false
  # Corner piers sit outboard of the track. Check the steel web and the
  # sleeper ends separately, including their lower contact with the paving.
  if v.y<1.10 and absf(v.z)<.65:
   rail_reach[end_index]=maxf(rail_reach[end_index],absf(v.x))
   if absf(v.x)>3.70 and v.y<.8:supports[end_index]+=1
  if v.y<.8 and absf(absf(v.z)-.744)<.005:
   sleeper_reach[end_index]=maxf(sleeper_reach[end_index],absf(v.x))
 check(open_ends,"Clear overhang beneath both bumpers")
 for i in 2:
  check(supports[i]>=8 and absf(rail_reach[i]-3.90)<.01,"Both rail beds reach ground at end "+str(i))
  check(absf(sleeper_reach[i]-3.853)<.01,"Last sleeper ends inside the rails at end "+str(i))
 var tram=detail.coach.tram
 var car_space=detail.coach.detail.global_transform.affine_inverse()*tram.global_transform
 var rail=car_space*tram.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
 for side in [-1.,1.]:
  var lo=INF
  var hi=-INF
  for v in rail:
   if v.z*side<.4:continue
   lo=minf(lo,v.x)
   hi=maxf(hi,v.x)
  check(absf(lo+3.90)<.01 and absf(hi-3.90)<.01,"Rail head terminates 75 cm behind each cab face")
 var corner=detail.corner
 check(corner.details.is_visible_in_tree() and corner.caps.is_visible_in_tree(),"Batorego facade and ledge snow")
 check(not corner.faces.is_empty() and corner.faces.all(func(row):return corner.source.get_active_material(row[0])==row[2] and row[2].shader.get_shader_uniform_list().size()>0),"Batorego materials bound")
 var rims=a.plaza.ledges.rims
 var cc=detail.coach.detail.global_transform.affine_inverse()
 var moved=cc*rims.global_transform
 var lip=moved*rims.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
 var limits=AABB(lip[0],Vector3.ZERO)
 for point in lip:limits=limits.expand(point)
 check(rims.is_visible_in_tree() and absf(limits.get_center().x+1.70)<.02 and limits.position.x> -2.63,"West rim follows the moved planter and clears the stair")
 var fixed_snow=cc*a.plaza.ledges.caps.global_transform*a.plaza.ledges.caps.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
 var ghost=false
 for point in fixed_snow:
  if absf(point.x+3.5)<.95 and absf(point.z+1.723)<.55 and absf(point.y-1.6)<.15:ghost=true
 check(not ghost,"No stationary snow trapped over entrance")
 var front=detail.shop
 check(front.fitted_bays==14 and front.room_node.mesh==front.rooms_fit,"W1 fitted panes use the fourteen rebuilt openings")
 if front.rooms_fit:
  var fresh=front.rooms_fit.surface_get_arrays(0)
  var baseline=front.rooms_old.surface_get_arrays(0)
  check(fresh[Mesh.ARRAY_TEX_UV2]==baseline[Mesh.ARRAY_TEX_UV2],"W1 preserves every room address")
  check(fresh[Mesh.ARRAY_INDEX]==baseline[Mesh.ARRAY_INDEX],"W1 preserves original glass triangles")
 var reflected=a.window_mat.get_shader_parameter("square_view")
 var k4=detail.cathedral_corner
 check(is_instance_valid(k4.detail) and k4.detail.visible and k4.layers.size()==3,"Katedralna 4 details active")
 check(k4.layers.all(func(layer):return k4.source.get_active_material(layer[0])==layer[2]),"Katedralna 4 layers bound")
 var shop_sign=detail.stonework.phone_sign
 var shop_front=detail.stonework.phone
 check(shop_sign!=null and shop_front.get_active_material(8)==shop_sign and shop_sign.albedo_texture.get_image().has_mipmaps(),"E2C1 fascia and mip chain")
 check(detail.stonework.sash.shader.get_shader_uniform_list().size()==2,"Palace glass compiled")
 check(detail.stonework.sash.get_shader_parameter("square_view")==reflected,"Palace and shop glass share a reflection field")
 check(detail.stonework.detail.mesh.surface_get_arrays(3)[Mesh.ARRAY_VERTEX].size()==24,"Four glazed lights")
 check(reflected and reflected.get_size()==Vector2(2048,1024),"Baked skyline and tram texture bound")
 check(front.hotel.mesh==front.open_shell and front.open_shell.get_surface_count()==front.old_shell.get_surface_count(),"W1 preserves every surface")
 var skin=front.hotel.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
 for id in [428,429,432]:
  check((front.hotel.global_transform*skin[id]).y>6.97,"W1 wall clears occupied shop bay")
 var facade_batches=front.detail.mesh.get_surface_count()
 check(front.detail.visible and facade_batches==4,"W1 stone, shared signage, relief and independent bank plate")
 if facade_batches==4:
  var enamel=front.detail.mesh.surface_get_material(3)
  check(front.detail.mesh.surface_get_arrays(3)[Mesh.ARRAY_VERTEX].size()==6,"Bank plate is a single two-triangle sign")
  check(enamel.emission_enabled and enamel.emission_texture==enamel.albedo_texture and enamel.albedo_texture.get_image().has_mipmaps(),"Bank sign lighting and mip chain")
  check(front.detail.mesh.surface_get_arrays(1)[Mesh.ARRAY_VERTEX].size()==18,"Other three W1 signs retained")
 check(front.hotel.get_active_material(19)==front.masked and front.hotel.get_active_material(24)==front.masked,"W1 clears legacy billboard and orphan lintels")
 check(front.hotel.get_active_material(21)==front.masked,"W1 side has no photographed lamps")
 check(front.hotel.get_active_material(20)==front.masked,"W1 photo replaced with geometry")
 check(detail.seats.detail.is_visible_in_tree() and detail.seats.snow.is_visible_in_tree(),"Bench frames with snow")
 var front_detail=detail.stonework.storefront
 check(front_detail.visible and front_detail.mesh.get_surface_count()==2,"Phone detail uses its own light list")
 check(front_detail.get_aabb().size.z<2. and detail.stonework.detail.get_aabb().position.z> -33.,"Shop stays outside palace bounds")
 # The handle returns must connect to the E2C1 door and the
 # jambs must stay either side of the glass, including after F9.
 var fittings=front_detail.mesh.surface_get_arrays(1)[Mesh.ARRAY_VERTEX]
 var phone_frame=detail.stonework.E2C1.affine_inverse()
 var anchors=[false,false]
 var hinges=[false,false,false]
 var rails=[false,false]
 for vertex in fittings:
  var p=phone_frame*vertex
  if absf(p.x+1.146)<.036 and p.z>.11:
   if absf(p.y-1.993)<.031:anchors[0]=true
   if absf(p.y-2.679)<.031:anchors[1]=true
  if absf(p.x+.065)<.022 and p.z>.096:
   for j in 3:
    if absf(p.y-[1.53,2.495,3.519][j])<.071:hinges[j]=true
  if p.z>.07 and p.z<.077 and absf(p.y-2.526)<1.24:
   for j in 2:
    if absf(p.x-[-1.337,-.083][j])<.029:rails[j]=true
 check(not anchors.has(false) and not hinges.has(false),"Two handle brackets and three door hinges")
 check(not rails.has(false),"Metal jambs at both edges of the E2C1 door")
 var saved=detail.fields.duplicate()
 press(a,KEY_F9)
 check(is_equal_approx(a.sun.shadow_opacity,a.day_shadow_strength),"Restore directional shadow when leaving the detail profile")
 check(edging.get_surface_override_material(2)==detail.coach.border_before,"F9 restores paving border")
 check(cafe.mesh==original_tables and cafe.get_active_material(1)==a.plaza.cafe.shades,"F9 restores seats and table lamps")
 check(not chalk.is_visible_in_tree(),"Chalk follows coach visibility")
 check(not front_detail.visible,"F9 hides the detached phone mesh")
 check(tram.get_active_material(0)==detail.coach.imported.surface_get_material(0),"F9 restores the original rail")
 check(front.room_node.mesh==front.rooms_old,"F9 restores W1 room depths")
 check(rims.position==Vector3.ZERO,"Restore snow and planter together")
 check(front.hotel.get_surface_override_material(19)==front.attic_saved and front.hotel.get_surface_override_material(24)==front.ashlar_saved,"F9 restores W1 upper storeys")
 check(front.hotel.get_surface_override_material(21)==front.side_saved,"F9 restores W1 side")
 check(front.hotel.mesh==front.old_shell and front.hotel.get_surface_override_material(20)==front.saved and not front.detail.visible,"F9 restores W1")
 check(not k4.detail.visible and k4.layers.all(func(layer):return k4.source.get_surface_override_material(layer[0])==layer[1]),"F9 restores Katedralna 4")
 check(shop_front.get_surface_override_material(8)==detail.stonework.original_sign,"F9 restores E2C1 sign")
 check(not corner.details.is_visible_in_tree() and corner.faces.all(func(row):return corner.source.get_surface_override_material(row[0])==row[1]),"Restore Batorego surface overrides")
 check(not detail.seats.detail.is_visible_in_tree() and not detail.seats.snow.is_visible_in_tree(),"F9 hides extra bench details")
 check(not detail.enabled and not detail.soft_sun and not detail.stonework.detail.visible and not detail.banks.details.visible,"F9 restores previous geometry")
 check(detail.coach.surfaces.all(func(s):return detail.coach.tram.get_active_material(s[0])!=s[2]),"Restored coach materials")
 check(a.plaza.enabled and a.quick_dusk and not a.window_mat.get_shader_parameter("winter_glass"),"Previous profile retains twilight")
 press(a,KEY_F9)
 check(cafe.mesh==service and cafe.get_active_material(0)==detail.coach.porcelain,"F9 reuses previous service mesh")
 check(rims.position.length()>1.79,"Reopening the detailed profile restores snow alignment")
 check(front.detail.visible and front.hotel.get_active_material(20)==front.masked,"F9 reopens W1")
 check(shop_front.get_active_material(8)==shop_sign,"F9 reuses E2C1 sign")
 check(edging.get_active_material(2)==shadow,"F9 restores underfloor shadow")
 check(chalk.is_visible_in_tree() and chalk.get_active_material(0)==chalk_mat,"Menu reuses chalk without rebaking")
 check(tram.get_active_material(0)==rail_shader,"F9 reuses the steel rail material")
 check(detail.enabled and detail.fields==saved and detail.banks.details.visible,"F9 restores details without allocation")
 var before=walker.global_position
 Input.action_press("forward")
 for i in 50:await physics_frame
 Input.action_release("forward")
 check(walker.is_on_floor() and walker.global_position.distance_to(before)>1.,"Walk from the tram into the square")
 press(a,KEY_F5)
 check(not a.quick_dusk and initial==city.settings.values,"F5 returns to previous weather")
 if initial.season!=2:
  check(detail.stonework.detail.visible and detail.coach.detail.visible and not detail.banks.details.visible,"Architecture and coach remain outside winter")
 press(a,KEY_F6)
 check(not detail.enabled and not detail.soft_sun and not detail.banks.details.visible,"F6 removes new layers")
 press(a,KEY_F6)
 check(detail.enabled and detail.coach.detail.visible,"F6 reactivates details")
 quit(1 if failures else 0)
