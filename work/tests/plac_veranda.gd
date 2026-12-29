extends SceneTree
var errors=0
func check(ok,msg):
 print("PASS " if ok else "FAIL ",msg)
 if not ok:errors+=1
func _initialize():call_deferred("run")
func run():
 change_scene_to_file("res://world/walk.tscn")
 for i in 12:await process_frame
 var a=current_scene.get_node("CityLife").environment
 a.study.prepare(a)
 a.study.apply_stage(a,true)
 var c=a.detail.corner
 check(c.source.mesh==c.adjusted and c.original!=c.adjusted,"fitted")
 check(c.original.get_surface_count()==c.adjusted.get_surface_count(),"surface count")
 for i in [10,30,39,41]:
  check(c.original.surface_get_arrays(i)[0]==c.adjusted.surface_get_arrays(i)[0],"glass %d unchanged"%i)
 var label=c.adjusted.surface_get_arrays(21)[0]
 var pos=c.SQUARE.affine_inverse()*c.source.global_transform*label
 check(pos[0].x>.32 and pos[0].x<3. and pos[0].y>4.47 and pos[0].y<5.,"first bay")
 check(c.source.get_active_material(21) is ShaderMaterial,"new plate")
 check(c.caps.is_visible_in_tree(),"winter snow")
 for i in 2:
  a.study.apply_stage(a,false)
  check(c.source.mesh==c.original and not c.details.visible,"original restored")
  a.study.apply_stage(a,true)
  check(c.source.mesh==c.adjusted and c.details.visible,"fitted restored")
 var settings=a.study.settings.duplicate()
 var snow=a.snowfield.walkway
 for opt in [[23,1,0.],[24,1,1.],[100,0,0.],[65,1,1.]]:
  settings.window_pct=opt[0]
  settings.interiors=opt[1]
  a.seasonal(settings)
  check(snow.get_shader_parameter("restaurant_lit")==opt[2],"Restaurant lighting matches occupancy %s"%str(opt))
 settings.season=0
 a.seasonal(settings)
 check(snow.get_shader_parameter("restaurant_lit")==0.,"No restaurant spill on summer paving")
 check(not c.caps.is_visible_in_tree(),"summer")
 # Probe the generated triangles in metres in the same frame used by
 # the builder, in front of the glazing. One unobstructed ray through
 # each door leaf and the centre of each three-light window group.
 var to_bay=c.SQUARE.orthonormalized().affine_inverse()*c.details.global_transform
 var vertices=to_bay*c.details.mesh.get_faces()
 var rays=[Vector2(1.165,1.763),Vector2(2.166,1.763)]
 for i in range(1,c.POSTS.size()-1):
  rays.append(Vector2((c.POSTS[i]+c.POSTS[i+1])*.5,1.774))
 var clear=true
 for ray in rays:
  if depth(vertices,ray)>.0:
   clear=false
   print("Occluded glass at ",ray)
 check(clear,"two door leaves and nine window bays remain open")
 check(depth(vertices,Vector2(c.ENTRY-.145,1.332))>.63,"projecting door pull")
 check(depth(vertices,Vector2(c.ENTRY,3.478))>2.,"veranda gutter")
 check(depth(vertices,Vector2(14.257,4.082))>.73,"pitched roof")
 var to_side=c.STREET.orthonormalized().affine_inverse()*c.details.global_transform
 var side=to_side*c.details.mesh.get_faces()
 check(depth(side,Vector2(5.033,1.573),-.20)<-.20,"Batorego door glass")
 check(depth(side,Vector2(5.033,2.551),-.20)>.98,"awning valance")
 check(depth(side,Vector2(6.453,3.951),.10)>.20,"Downpipe at the step between courses")
 check(depth(side,Vector2(5.529,1.133),-.20)>-.027,"Brass door pull")
 check(depth(side,Vector2(5.033,-.126),-.20)>.06,"Riser reaches below the old sill")
 check(depth(side,Vector2(5.033,.048),-.20)>.081,"Threshold nose")
 check(depth(side,Vector2(6.166,1.357),-.20)>.106,"Menu case between frame and drain")
 check(depth(side,Vector2(7.406,.173),-.20)>.036,"Terracotta returns below the right windows")
 check(depth(side,Vector2(1.226,.183),-.20)<.0,"Lower wing kept clear of raised tiles")
 var street=c.STREET.orthonormalized().affine_inverse()*c.source.global_transform
 var rods=street*c.adjusted.surface_get_arrays(3)[Mesh.ARRAY_VERTEX]
 for x in c.STAYS:
  var lower=0
  var higher=0
  for p in rods:
   if absf(p.x-x)>.025:continue
   if p.y>2.401 and p.y<2.45 and p.z>-.119 and p.z<-.048:lower+=1
   if p.y>3.005 and p.y<3.069 and p.z>.319 and p.z<.469:higher+=1
  check(lower==24 and higher==24,"Iron stay engages both sockets at "+str(x))
 var old_base=street*c.original.surface_get_arrays(22)[Mesh.ARRAY_VERTEX]
 var fitted=street*c.adjusted.surface_get_arrays(22)[Mesh.ARRAY_VERTEX]
 var surveyed=0
 var sealed=true
 for i in old_base.size():
  var v=fitted[i]
  if absf(old_base[i].y+.164)<.003:
   surveyed+=1
   var paving=.025472*v.x-.016325*v.z-.279558
   if v.y>paving-.024:sealed=false
  elif old_base[i].distance_to(v)>.001:sealed=false
 check(surveyed==52 and sealed,"Plaster meets the sloping pavement without shifting the upper walls")
 check(c.return_finish.get_shader_parameter("grain")!=null,"Shared mineral grain on entry trim")
 check(c.cards!=null,"Printed menu survives profile switches")
 if c.cards:
  check(c.cards.albedo_texture.get_size()==Vector2(512,1152),"Two menu page regions")
  check(c.cards.albedo_texture.get_image().has_mipmaps(),"Menu minification chain")
  c.light(1.,.5)
  check(c.cards.emission_energy_multiplier>0.,"Warm dusk light on menu")
  c.light(0.,0.)
  check(c.cards.emission_energy_multiplier==0.,"No card glow in daytime")
 quit(1 if errors else 0)

func depth(vertices:PackedVector3Array,at:Vector2,limit=.39)->float:
 var start=Vector3(at.x,at.y,2.4)
 var end=Vector3(at.x,at.y,limit)
 for i in range(0,vertices.size(),3):
  var a=vertices[i]
  var b=vertices[i+1]
  var c=vertices[i+2]
  if maxf(a.x,maxf(b.x,c.x))<at.x or minf(a.x,minf(b.x,c.x))>at.x:continue
  var hit=Geometry3D.segment_intersects_triangle(start,end,a,b,c)
  if hit!=null:end.z=hit.z
 return end.z if end.z>limit+.0001 else -1.
