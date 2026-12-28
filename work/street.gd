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
 if tree.name=="Linden 9228493124":
  var source=tree.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
  if source.size()==696:
   PlazaLinden.new().build(tree,source)
   return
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

# Only the surveyed linden by the tram needs close-range growth.
# Retain the five original foliage surfaces, the skeleton's endpoints
# and the collision body. All fine growth and the well share one draw.
class PlazaLinden:
 var rng=RandomNumberGenerator.new()
 var st:SurfaceTool
 var count=0
 var noise=FastNoiseLite.new()

 func build(tree,verts):
  rng.seed=9228493124
  noise.seed=922849
  noise.frequency=1.
  noise.fractal_octaves=3
  # The source contains a 12-sided trunk and 13 capped, octagonal limbs.
  var origin=centre(verts,0,12)
  var top=centre(verts,1,12)
  var branches=[]
  begin()
  var trunk=[]
  for k in 10:trunk.append(origin.lerp(top,k/9.))
  stem(trunk,.133,.079,12,Color.WHITE)
  for limb in 13:
   var idx=72+limb*48
   var start=centre(verts,idx,8)
   var end=centre(verts,idx+1,8)
   var path=curve(start,end,10,.153)
   branches.append(path)
   stem(path,rng.randf_range(.048,.068),.012,8,Color.WHITE)
  # A separate mesh resource keeps neighbouring trees and the collider
  # unchanged. The large limbs remain visible beyond the twig cull range.
  var source=tree.mesh
  var main=st.commit()
  main.surface_set_material(0,source.surface_get_material(0))
  for i in range(1,source.get_surface_count()):
   main.add_surface_from_arrays(source.surface_get_primitive_type(i),source.surface_get_arrays(i))
   main.surface_set_material(i,source.surface_get_material(i))
  tree.mesh=main
  begin()
  bark(origin,top)
  well(origin,tree.global_transform)
  for path in branches:offshoots(path,origin)
  var mat=StandardMaterial3D.new()
  mat.vertex_color_use_as_albedo=true
  mat.vertex_color_is_srgb=true
  mat.albedo_texture=fissures()
  mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
  mat.roughness=.87
  mat.cull_mode=BaseMaterial3D.CULL_DISABLED
  st.set_material(mat)
  var detail=MeshInstance3D.new()
  detail.name="TW_Twigs"
  detail.mesh=st.commit()
  detail.visibility_range_end=57.
  detail.visibility_range_end_margin=4.
  tree.add_child(detail)

 func begin():
  count=0
  st=SurfaceTool.new()
  st.begin(Mesh.PRIMITIVE_TRIANGLES)

 func centre(v,start,sides):
  var p=Vector3.ZERO
  for i in sides:p+=v[start+i*4]
  return p/sides

 func vertex(p,n,c,uv=Vector2(.5,.976)):
  st.set_normal(n)
  st.set_color(c)
  st.set_uv(uv)
  st.add_vertex(p)
  count+=1

 func quad(a,b,c,d):
  for j in [a,b,c,a,c,d]:st.add_index(j)

 func curve(a:Vector3,b:Vector3,n,spread):
  var chord=b-a
  var wind=Vector3(rng.randf_range(-1.,1.),rng.randf_range(-.7,.35),rng.randf_range(-1.,1.))*spread
  var sweep=chord.normalized().cross(wind)
  var points=[a]
  for i in range(1,n):
   var u=float(i)/n
   var kink=Vector3(rng.randfn(),rng.randfn(),rng.randfn())*spread*.102
   points.append(a+chord*u+wind*sin(PI*u)+sweep*sin(TAU*u)*.43+kink)
  points.append(b)
  return points

 func stem(path,r0,r1,sides,tone):
  var up=Vector3.RIGHT
  if absf((path[-1]-path[0]).normalized().x)>.89:up=Vector3.FORWARD
  for i in path.size():
   var axis=(path[mini(i+1,path.size()-1)]-path[maxi(0,i-1)]).normalized()
   var v=axis.cross(up).normalized()
   up=v.cross(axis).normalized()
   var t=float(i)/(path.size()-1)
   var r=lerpf(r1,r0,pow(1.-t,.87))
   var ring=count
   for k in sides:
    var angle=TAU*k/sides
    var radial=up*cos(angle)+v*sin(angle)
    vertex(path[i]+radial*r,radial,tone)
   if i>0:
    for k in sides:
     var a=ring+k
     var b=ring+(k+1)%sides
     quad(a-sides,a,b,b-sides)

 func offshoots(path,base):
  var outward=path[-1]-base
  outward.y=0.
  outward=outward.normalized()
  var side=outward.cross(Vector3.UP)
  var sign_side=1. if rng.randf()>.5 else -1.
  # Stagger the fork heights and alternate the leading side. Lower shoots
  # grow outward while the ends of the leaders curve up towards the light.
  for j in [3,5,6,8,9,10]:
   var start=path[j]
   var along=(start-path[j-1]).normalized()
   var reach=rng.randf_range(.57,1.08)
   var aim=along*.5+outward*rng.randf_range(.13,.74)+side*sign_side*rng.randf_range(.38,.93)
   aim.y+=rng.randf_range(-.27,.45)
   if j==10:aim=along*.77+Vector3.UP*.43+side*sign_side*.29
   sign_side*=-1.
   var end=start+aim.normalized()*reach
   end.y=minf(end.y,base.y+5.25+rng.randf_range(-.08,.27))
   var branch=curve(start,end,6,.121)
   var wood=Color("#604736").lerp(Color("#372c26"),rng.randf())
   stem(branch,rng.randf_range(.015,.024),.005,5,wood)
   for k in [3,5,6]:
    var root=branch[k]
    var line=(root-branch[k-1]).normalized()
    var offset=Vector3(rng.randf_range(-.84,.84),rng.randf_range(.04,.89),rng.randf_range(-.76,.76))
    var tip=root+(line*.63+offset).normalized()*rng.randf_range(.28,.61)
    var shoot=curve(root,tip,4,.063)
    stem(shoot,.008,.0029,4,wood)
    for t in [2,4]:
     var turn=Vector3(rng.randf_range(-.82,.82),rng.randf_range(-.25,.84),rng.randf_range(-.83,.83))
     var bud=shoot[t]+(line*.38+turn).normalized()*rng.randf_range(.12,.34)
     stem(curve(shoot[t],bud,2,.029),.0044,.0016,3,wood)

 func bark(origin,top):
  # Long, irregular buttresses blend from the roots into the shaft.
  var sides=44
  for j in 28:
   var t=j/27.
   var centreline=origin.lerp(top,t)
   var ring=count
   for k in range(sides+1):
    var a=TAU*k/sides
    var radial=Vector3(cos(a),0,sin(a))
    var ridge=.5+.5*cos(a*8.+.67*sin(a*3.)+t*5.)
    var flute=noise.get_noise_2d(cos(a)*9.+t,sin(a)*9.+t*.67)
    var flare=(.061+.117*ridge)*exp(-14.*t)
    var r=lerpf(.16,.104,t)+flare+.012*flute+.009*ridge
    var p=centreline+radial*r
    var normal=(radial+Vector3.UP*flare*4.+Vector3(-radial.z,0,radial.x)*flute*.37).normalized()
    var tint=Color("#49382c").lerp(Color("#9c8060"),clampf(.36+.46*flute+.18*ridge,0.,1.))
    vertex(p,normal,tint,Vector2(k/float(sides),.86*t))
   if j>0:
    for k in sides:
     var x=ring+k
     quad(x-sides-1,x-sides,x+1,x)
  for k in 8:
   var a=k*TAU/8.+rng.randf_range(-.16,.16)
   var ray=Vector3(cos(a),0,sin(a))
   var root=origin+ray*rng.randf_range(.32,.54)+Vector3.UP*.038
   stem([origin+ray*.113+Vector3.UP*.39,origin+ray*.18+Vector3.UP*.18,root],.081,.017,7,Color("#4b392e"))

 func well(origin,parent):
  # Set a low brick border into the sloped paving. The existing surface
  # provides winter cover in the open centre and remains walkable.
  var blocks=43
  for i in blocks:
   var theta=TAU*i/blocks
   var radius=.63+.033*cos(theta*3.)+.014*sin(theta*5.)
   var pos=origin+Vector3(cos(theta),0,sin(theta))*radius
   var world=parent*pos
   var slope=(.014596*world.x-.026497*world.z+.085-world.y)/1.19
   var h=.156+rng.randf_range(-.009,.008)
   var brick=BoxMesh.new()
   brick.size=Vector3(.093,h,TAU*radius/blocks-.004)
   var rot=Basis(Vector3.UP,-theta)
   var arrays=brick.get_mesh_arrays()
   var first=count
   var tint=Color("#875445").lerp(Color("#ad7962"),rng.randf())
   for j in arrays[Mesh.ARRAY_VERTEX].size():
    var point=rot*arrays[Mesh.ARRAY_VERTEX][j]
    var n=rot*arrays[Mesh.ARRAY_NORMAL][j]
    var col=tint.darkened(.13 if n.y<.2 else .0)
    vertex(pos+point+Vector3.UP*(slope+.033),n,col,Vector2(.05+.9*arrays[Mesh.ARRAY_TEX_UV][j].x,.7*arrays[Mesh.ARRAY_TEX_UV][j].y))
   for j in arrays[Mesh.ARRAY_INDEX]:st.add_index(first+j)

 func fissures():
  var image=Image.create(256,256,false,Image.FORMAT_RGB8)
  image.fill(Color.WHITE)
  for y in 224:
   for x in 256:
    var warp=noise.get_noise_2d(x*.059,y*.043)*1.6
    var channel=noise.get_noise_2d(x*.18+warp,y*.051)
    var g=clampf(.847+.26*channel-.22*exp(-absf(channel)*17.)+.1*noise.get_noise_2d(x,y),.51,.99)
    image.set_pixel(x,y,Color(g,g,g))
  image.generate_mipmaps()
  return ImageTexture.create_from_image(image)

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
