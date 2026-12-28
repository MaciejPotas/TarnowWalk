extends RefCounted
var models=preload("res://k63/model_detail.gd").new()
var cooldown=0.
var shapes={}
var materials={}
var serial=0
func joint(sk,bone):
 var a=BoneAttachment3D.new()
 a.name="TW_"+bone
 sk.add_child(a)
 a.bone_name=bone
 return a

func piece(parent,pos,size,tone,round_shape=true,metal=false):
 var key=[tone,metal]
 if not materials.has(key):
  var m=StandardMaterial3D.new()
  m.albedo_color=Color(tone)
  m.roughness=.28 if metal else .86
  m.metallic=.63 if metal else 0.
  materials[key]=m
 if not shapes.has(round_shape):
  if round_shape:
   var sphere=SphereMesh.new()
   sphere.radial_segments=14
   sphere.rings=7
   sphere.radius=.5
   sphere.height=1.
   shapes[round_shape]=sphere
  else:shapes[round_shape]=BoxMesh.new()
 var obj=MeshInstance3D.new()
 obj.mesh=shapes[round_shape]
 obj.material_override=materials[key]
 obj.position=pos
 obj.scale=size
 obj.visibility_range_end=32.
 obj.visibility_range_end_margin=3.
 obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(obj)
 return obj

func dress(sk):
 models.refine(sk,false)
 var h=joint(sk,"head")
 var chest=joint(sk,"chest")
 var cloth=["#943e36","#29445d","#dec6a2","#467167","#683953","#ad773d"][serial%6]
 var band=["#edddbf","#182838","#7c4437"][serial%3]
 var lift=sk.get_child(0).mesh.get_aabb().end.y-sk.get_bone_global_rest(sk.find_bone("head")).origin.y
 var hat=piece(h,Vector3(0,lift-.038,-.012),Vector3(.257,.197,.282),cloth)
 hat.rotation.z=.095*(serial%3-1)
 piece(h,Vector3(0,lift-.068,-.006),Vector3(.267,.096,.289),band)
 if serial%3==0:piece(h,Vector3(.012,lift+.062,-.035),Vector3.ONE*.083,band)
 var collar=sk.get_bone_global_rest(sk.find_bone("head")).origin.y-sk.get_bone_global_rest(sk.find_bone("chest")).origin.y
 piece(chest,Vector3(0,collar-.092,0),Vector3(.357,.139,.312),cloth)
 var end=piece(chest,Vector3(.063,collar-.206,.131),Vector3(.11,.29,.062),cloth)
 end.rotation.z=.14
 for s in ["foreL","foreR"]:
  var hand=joint(sk,s)
  piece(hand,Vector3(0,-.258,0),Vector3(.111,.177,.131),band)
  piece(hand,Vector3(0,-.213,0),Vector3(.114,.077,.124),cloth)
 sk.set_meta("coat_nodes",[h,chest,sk.get_node("TW_foreL"),sk.get_node("TW_foreR")])

func trim_car(sk):
 models.refine(sk,true)
 var bounds=sk.get_child(0).mesh.get_aabb()
 var w=bounds.size.x*.5-.115
 var z=bounds.size.z*.5
 var body=joint(sk,"chassis")
 var well=BoneAttachment3D.new()
 sk.add_child(well)
 well.bone_name="chassis"
 well.name="TW_Wells"
 var axle_z=sk.get_bone_global_rest(sk.find_bone("axle_front")).origin.z
 for sign_z in [-1,1]:
  piece(well,Vector3(0,.436,axle_z*sign_z),Vector3(w*1.52,.448,.827),"#181a20",false)
  for side_x in [-1,1]:
   piece(well,Vector3(side_x*(w-.134),.442,axle_z*sign_z),Vector3(.095,.45,.81),"#181a20",false)
 piece(well,Vector3(0,.537,z-.023),Vector3(.451,.112,.021),"#1c2026",false)
 piece(well,Vector3(0,.322,z-.002),Vector3(w*1.12,.042,.022),"#14181c",false)
 for side in [-1,1]:
  var x=side*(w-.056)
  piece(body,Vector3(x,.945,z*.318),Vector3(.23,.05,.083),"#272932",false)
  piece(body,Vector3(x+side*.107,.978,z*.32),Vector3(.212,.122,.151),"#323944",true,true)
  piece(body,Vector3(x+side*.11,.979,z*.32-.054),Vector3(.162,.079,.03),"#afc4ce",true,true)
  for axle in ["axle_front","axle_rear"]:
   var wheel=sk.get_node_or_null("TW_"+axle)
   if not wheel:wheel=joint(sk,axle)
   var hub=side*(w+.026)
   piece(wheel,Vector3(hub,0,0),Vector3(.037,.341,.341),"#34373d",true,true)
   for i in 3:
    var spoke=piece(wheel,Vector3(hub+side*.019,0,0),Vector3(.016,.313,.031),"#a7a9a7",false,true)
    spoke.rotation.x=i*PI/3.
   piece(wheel,Vector3(hub+side*.031,0,0),Vector3(.035,.087,.087),"#d1d1cb",true,true)
 piece(body,Vector3(0,.248,z+.002),Vector3(w*1.35,.025,.02),"#848988",false,true)

func tick(city,dt,winter):
 cooldown-=dt
 if cooldown>0.:return
 cooldown=.38
 for group in city.get_children():
  var script=group.get_script()
  if not script or script.resource_path.get_file().get_basename() not in ["pedestrians","traffic"]:continue
  for actor in group.get_children():
   var sk=actor.find_child("Skeleton3D",true,false)
   if not sk or not sk.get_child_count() or not sk.get_child(0) is MeshInstance3D:continue
   if not sk.has_meta("detailed"):
    sk.set_meta("detailed",true)
    contact(actor,sk,sk.find_bone("axle_front")>=0)
    serial+=1
    if sk.find_bone("head")>=0 and sk.find_bone("foreL")>=0:dress(sk)
    elif sk.find_bone("axle_front")>=0:trim_car(sk)
   if sk.has_meta("coat_nodes"):
    for n in sk.get_meta("coat_nodes"):n.visible=winter

# Generate a small crown in local coordinates so it stays attached to the existing tree.
func twig(st,a,b,r):
 var axis=(b-a).normalized()
 var u=axis.cross(Vector3.RIGHT).normalized()
 var v=axis.cross(u)
 for i in 4:
  var n=u*cos(i*PI*.5)+v*sin(i*PI*.5)
  var m=u*cos((i+1)*PI*.5)+v*sin((i+1)*PI*.5)
  for p in [a+n*r,b+n*r*.43,b+m*r*.43,a+n*r,b+m*r*.43,a+m*r]:
   st.set_normal((n+m).normalized())
   st.add_vertex(p)

func crown(tree):
 var bbox=tree.get_aabb()
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var rng=RandomNumberGenerator.new()
 rng.seed=hash(tree.name)
 var tips=[]
 var verts=tree.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
 for p in verts:
  if p.y<bbox.position.y+bbox.size.y*.71:continue
  var skip=false
  for old in tips:
   if old.distance_squared_to(p)<.29:
    skip=true
    break
  if skip:continue
  tips.append(p)
  for i in 3:
   var ang=rng.randf_range(0,TAU)
   var ray=Vector3(cos(ang),rng.randf_range(.4,1.8),sin(ang))
   var b=p+ray*rng.randf_range(.28,.65)
   twig(st,p,b,.019)
   for side in [-1,1]:
    var end=b+ray.rotated(Vector3.UP,side*rng.randf_range(.48,1.4))*rng.randf_range(.21,.45)
    twig(st,b,end,.010)
    twig(st,end,end+Vector3(rng.randf_range(-.21,.21),.28,rng.randf_range(-.19,.19)),.006)
  if tips.size()>=17:break
 if tips.is_empty():return
 var detail=MeshInstance3D.new()
 detail.name="TW_Twigs"
 detail.mesh=st.commit()
 var mat=StandardMaterial3D.new()
 mat.albedo_color=Color("#554639")
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 detail.material_override=mat
 detail.visibility_range_end=57.
 detail.visibility_range_end_margin=4.
 tree.add_child(detail)

# Shared soft contact under actors. Follows the root, never the rotating wheel.
var shade_mesh
func contact(actor,sk,vehicle):
 if not shade_mesh:
  var img=Image.create(64,64,false,Image.FORMAT_RGBA8)
  for y in 64:
   for x in 64:
    var r=Vector2(x-31.5,y-31.5).length()/31.5
    img.set_pixel(x,y,Color(.045,.054,.072,.44*(1.-smoothstep(.12,1.,r))))
  var m=StandardMaterial3D.new()
  m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  m.albedo_texture=ImageTexture.create_from_image(img)
  m.render_priority=2
  shade_mesh=PlaneMesh.new()
  shade_mesh.size=Vector2.ONE
  shade_mesh.material=m
 var decal=MeshInstance3D.new()
 decal.name="TW_Contact"
 decal.mesh=shade_mesh
 decal.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 decal.visibility_range_end=36.
 decal.visibility_range_end_margin=3.
 var size=sk.get_child(0).mesh.get_aabb().size
 decal.scale=Vector3(size.x*1.41,1.,size.z*1.28) if vehicle else Vector3(.73,1.,.94)
 decal.position.y=.044 if vehicle else .027
 actor.add_child(decal)
