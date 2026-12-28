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
 settings.season=0
 a.seasonal(settings)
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
