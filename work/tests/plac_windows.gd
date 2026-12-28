extends SceneTree

# The shader selects complete UV2 addresses, including shop tops on DC6D.
# Recheck these against the actual window meshes whenever the pack changes.
var failures=0

func check(ok,label):
 if ok:print("PASS ",label)
 else:
  failures+=1
  push_error(label)

func _initialize():call_deferred("run")

func run():
 change_scene_to_file("res://world/walk.tscn")
 for i in 12:await process_frame
 current_scene.get_node("Interface").choose_start(false)
 for i in 8:await physics_frame
 var a=current_scene.get_node("CityLife").environment
 var mat=a.window_mat
 check(mat.shader.get_shader_uniform_list().any(func(u):return u.name=="plaza_detail" and u.type==TYPE_BOOL),"Missing window comparison switch")
 var saved=mat.get_shader_parameter("plaza_detail")
 for enabled in [false,true]:
  mat.set_shader_parameter("plaza_detail",enabled)
  check(mat.get_shader_parameter("plaza_detail")==enabled,"A/B setting ignored")
 mat.set_shader_parameter("plaza_detail",saved)
 var rooms=mat.get_shader_parameter("rooms").get_image()
 if rooms.is_compressed():rooms.decompress()
 var panes={}
 var ground={}
 var salon={}
 for node in a.window_nodes[0].find_children("*","MeshInstance3D",true,false):
  var data=node.mesh.surface_get_arrays(0)
  var vertices=node.global_transform*data[Mesh.ARRAY_VERTEX]
  for j in vertices.size():
   var key=Vector2i(data[Mesh.ARRAY_TEX_UV2][j]*256)
   if key.y==4 and key.x>=51 and key.x<=53:
    if not salon.has(key):salon[key]=[]
    salon[key].append(vertices[j])
    check("E2C1" in node.name,"Unexpected showroom aperture "+str(key))
   if (key.y==4 and key.x>=241 and key.x<=250) or (key.y==5 and key.x>=96 and key.x<=101):
    if not ground.has(key):ground[key]=[]
    ground[key].append(vertices[j].y)
    check("DB25" in node.name,"Ground window belongs to Batorego "+str(key))
   var palace=key.y==1 and key.x>=33 and key.x<=61
   var targowa=key.y==3 and ((key.x>=89 and key.x<=100) or (key.x>=187 and key.x<=191))
   if not (palace or targowa):continue
   check(("D658" if palace else "DC6D") in node.name,"Unexpected window "+str(key)+" on "+node.name)
   if not panes.has(key):panes[key]={}
   panes[key][Vector2i(data[Mesh.ARRAY_TEX_UV][j])]=vertices[j]
 check(salon.size()==3,"Shared showroom includes two panes and one door")
 for key in salon:
  for point in salon[key]:
   check(point.y<4.8 and absf(point.z+33.824+.0583*(point.x-14.33))<.2,"Showroom front line "+str(key))
 check(ground.size()==16,"Sixteen Batorego storefront apertures")
 for key in ground:check(ground[key].min()<.6 and ground[key].max()<5.2,"Batorego ground floor "+str(key))
 check(panes.size()==46,"Expected 46 panes in the two elevations")
 var shops=0
 var upstairs=0
 for key in panes:
  var corners=panes[key]
  if not corners.has_all([Vector2i.ZERO,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.ONE]):
   check(false,"Invalid aperture UVs "+str(key))
   continue
  var base=corners[Vector2i.ZERO]
  var top=corners[Vector2i.DOWN]
  var shop=key.x<=39 or key.x>=187
  check(top.y>base.y and absf(top.x-base.x)<.01 and absf(top.z-base.z)<.01,"Unexpected UV axis "+str(key))
  check(shop==(base.y<2.),"Floor assignment "+str(key))
  if shop and key.y==3:check(top.y>4.35,"High transom on DC6D "+str(key))
  var meta=rooms.get_pixelv(key)
  var accent=rooms.get_pixelv(key+Vector2i(256,0))
  var rank=(meta.g8+.5)/256.
  var seed=(meta.r8+.5)/256.
  var variation=(accent.a8+.5)/256.
  # At the study camera's 65% occupancy we expect lit shops and unlit flats.
  if shop:
   if .70*rank<.65 and accent.r8!=7:shops+=1
  elif fposmod(rank+4.02*variation-2.*seed,1.)<.65*.84 and accent.r8!=7:upstairs+=1
 check(shops==11 and upstairs==17,"11 illuminated shops and 17 upper windows at 65 percent")
 print("Sobieski window data: ",panes.size()," apertures, lit at 65%: ",shops," ground floor, ",upstairs," upstairs. Failures: ",failures)
 quit(1 if failures else 0)
