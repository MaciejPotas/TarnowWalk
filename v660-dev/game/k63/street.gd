extends RefCounted
var models=preload("res://k63/model_detail.gd").new()
var cooldown=0.
var shapes={}
var materials={}
var serial=0
var linden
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

const Wardrobe=preload("res://v660/wardrobe.gd")
func dress(sk):
 models.refine(sk,false)
 var h=joint(sk,"head")
 var chest=joint(sk,"chest")
 var cloth=["#943e36","#29445d","#dec6a2","#467167","#683953","#ad773d"][serial%6]
 var band=["#edddbf","#182838","#7c4437"][serial%3]
 var lift=sk.get_child(0).mesh.get_aabb().end.y-sk.get_bone_global_rest(sk.find_bone("head")).origin.y
 var collar=sk.get_bone_global_rest(sk.find_bone("head")).origin.y-sk.get_bone_global_rest(sk.find_bone("chest")).origin.y
 var crown_y=Wardrobe.dress(h,chest,serial,collar,lift,cloth,band)
 if serial%3==0:piece(h,Vector3(.012,crown_y+.113,-.021),Vector3.ONE*.083,band)
 var winter_nodes=[h,chest]
 for suffix in ["L","R"]:
  var arm=joint(sk,"arm"+suffix)
  var hand=joint(sk,"fore"+suffix)
  winter_nodes.append(arm)
  winter_nodes.append(hand)
  var coat=Wardrobe.CLOTH[serial%8]
  piece(arm,Vector3(0,-.082,0),Vector3(.169,.267,.177),coat)
  piece(arm,Vector3(0,-.191,0),Vector3(.141,.206,.16),coat)
  piece(hand,Vector3(0,-.084,0),Vector3(.136,.295,.154),coat)
  piece(hand,Vector3(0,-.265,.008),Vector3(.138,.201,.154),band)
  piece(hand,Vector3(0,-.203,0),Vector3(.127,.079,.139),cloth)
 sk.set_meta("coat_nodes",winter_nodes)

func trim_car(sk):
 if not sk.visible:return
 if preload("res://v660/traffic660.gd").mount(sk):return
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
 if linden and linden.winter!=winter:linden.season(winter)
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
   linden=PlazaLinden.new()
   linden.build(tree,source)
   return
 var bbox=tree.get_aabb()
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var rng=RandomNumberGenerator.new()
 rng.seed=hash(tree.name)
 var tips=[]
 var verts=tree.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
 for p in verts:
  if p.y<bbox.position.y+bbox.size.y*.54:continue
  var skip=false
  for old in tips:
   if old.distance_squared_to(p)<.29:
    skip=true
    break
  if skip:continue
  tips.append(p)
  for i in 5:
   var ang=rng.randf_range(0,TAU)
   var ray=Vector3(cos(ang),rng.randf_range(.4,1.8),sin(ang))
   var b=p+ray*rng.randf_range(.28,.65)
   twig(st,p,b,.019)
   for side in [-1,1]:
    var end=b+ray.rotated(Vector3.UP,side*rng.randf_range(.48,1.4))*rng.randf_range(.21,.45)
    twig(st,b,end,.010)
    for sub in [-1,1]:
     var tip=end+ray.rotated(Vector3.UP,sub*rng.randf_range(.52,1.3))*rng.randf_range(.17,.28)
     twig(st,end,tip,.008)
     for fork in [-1,1]:
      twig(st,tip,tip+Vector3(fork*.161,rng.randf_range(.12,.34),rng.randf_range(-.12,.12)),.004)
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
 var mat=StandardMaterial3D.new()
 var layers=[]
 var winter=false
 var frost:MeshInstance3D
 var crests=[]
 var leaves=0
 var ring_heights=[]
 var shrubs=[]

 func season(cold):
  winter=cold
  if frost:frost.visible=cold
  mat.albedo_texture=layers[1 if cold else 0]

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
  stem(trunk,.119,.078,12,Color("#705441"))
  for limb in 13:
   var idx=72+limb*48
   var start=centre(verts,idx,8)
   var end=centre(verts,idx+1,8)
   var path=curve(start,end,10,rng.randf_range(.15,.256))
   # The two lower forks of each trimmed leader fan outward before
   # turning upwards again. Retain the measured leaf attachment points.
   var out=Vector3(end.x-start.x,0,end.z-start.z).normalized()
   var bend=rng.randf_range(.07,.31)
   for k in range(1,10):
    path[k]+=(out-Vector3.UP*.43)*sin(PI*k/10.)*bend
   branches.append(path)
   stem(path,rng.randf_range(.045,.065),.011,9,Color("#765842"))
  # A separate mesh resource keeps neighbouring trees and the collider
  # unchanged. The large limbs remain visible beyond the twig cull range.
  var source=tree.mesh
  var main=st.commit()
  mat.resource_name="bark"
  main.surface_set_material(0,mat)
  for i in range(1,source.get_surface_count()):
   main.add_surface_from_arrays(source.surface_get_primitive_type(i),source.surface_get_arrays(i))
   main.surface_set_material(i,source.surface_get_material(i))
  tree.mesh=main
  begin()
  bark(origin,top)
  for path in branches:offshoots(path,origin)
  well(origin,tree.global_transform)
  mat.vertex_color_use_as_albedo=true
  mat.vertex_color_is_srgb=true
  fissures()
  season(false)
  mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
  mat.roughness=.87
  mat.cull_mode=BaseMaterial3D.CULL_DISABLED
  st.set_material(mat)
  var detail=MeshInstance3D.new()
  detail.name="TW_Twigs"
  detail.mesh=st.commit()
  detail.visibility_range_end=57.
  detail.visibility_range_end_margin=4.
  tree.add_child(detail)
  # One opaque draw for the drifts. No extra shadows or cutout textures.
  begin()
  powder(origin,tree.global_transform)
  for line in crests:snow_on_limb(line[0],line[1],line[2])
  crests.clear()
  var ice=StandardMaterial3D.new()
  ice.vertex_color_use_as_albedo=true
  ice.vertex_color_is_srgb=true
  ice.roughness=.92
  ice.albedo_texture=powder_grain()
  ice.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
  ice.cull_mode=BaseMaterial3D.CULL_DISABLED
  st.set_material(ice)
  frost=MeshInstance3D.new()
  frost.name="TW_LindenFrost"
  frost.mesh=st.commit()
  frost.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  frost.visibility_range_end=34.
  frost.visibility_range_end_margin=3.
  frost.hide()
  tree.add_child(frost)
  st=null

 func begin():
  count=0
  st=SurfaceTool.new()
  st.begin(Mesh.PRIMITIVE_TRIANGLES)

 func centre(v,start,sides):
  var p=Vector3.ZERO
  for i in sides:p+=v[start+i*4]
  return p/sides

 func vertex(p,n,c,uv):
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
   var kink=Vector3(rng.randfn(),rng.randfn(),rng.randfn())*spread*.043
   points.append(a+chord*u+wind*sin(PI*u)+sweep*sin(TAU*u)*.43+kink)
  points.append(b)
  # Keep measured joints fixed while fairing the sharp random bends.
  var smooth=points.duplicate()
  for i in range(1,n):smooth[i]=points[i]*.62+(points[i-1]+points[i+1])*.19
  return smooth

 func stem(path,r0,r1,sides,tone):
  if sides in [5,9]:
   crests.append([path,r0,r1])
  var up=Vector3.RIGHT
  if absf((path[-1]-path[0]).normalized().x)>.89:up=Vector3.FORWARD
  for i in path.size():
   var axis=(path[mini(i+1,path.size()-1)]-path[maxi(0,i-1)]).normalized()
   var v=axis.cross(up).normalized()
   up=v.cross(axis).normalized()
   var t=float(i)/(path.size()-1)
   var r=lerpf(r1,r0,pow(1.-t,.87))
   var ring=count
   for k in range(sides+1):
    var angle=TAU*k/sides
    var radial=up*cos(angle)+v*sin(angle)
    var shade=tone.lerp(Color("#947761"),.08+.07*radial.y)
    vertex(path[i]+radial*r,radial,shade,Vector2(.03+.89*k/sides,.029+t*.812))
   if i>0:
    for k in sides:
     var a=ring+k
     quad(a-sides-1,a,a+1,a-sides)

 func offshoots(path,base):
  var outward=path[-1]-base
  outward.y=0.
  outward=outward.normalized()
  var side=outward.cross(Vector3.UP)
  var sign_side=1. if rng.randf()>.5 else -1.
  # Stagger the fork heights and alternate the leading side. Lower shoots
  # grow outward while the ends of the leaders curve up towards the light.
  for j in [rng.randi_range(2,3),4,rng.randi_range(5,6),rng.randi_range(7,8),9,10]:
   var start=path[j]
   var along=(start-path[j-1]).normalized()
   var reach=rng.randf_range(.56,1.10)
   var aim=along*.38+outward*rng.randf_range(.21,.94)+side*sign_side*rng.randf_range(.29,1.08)
   aim.y+=rng.randf_range(-.41,.4)
   if j==10:aim=along*.77+Vector3.UP*.43+side*sign_side*.29
   sign_side*=-1.
   var end=start+aim.normalized()*reach
   end.y=minf(end.y,base.y+5.25+rng.randf_range(-.08,.27))
   var branch=curve(start,end,6,.121)
   var wood=Color("#77604a").lerp(Color("#4b3b32"),rng.randf())
   stem(branch,rng.randf_range(.017,.026),.008,5,wood)
   for k in [rng.randi_range(2,3),rng.randi_range(4,5),6]:
    var root=branch[k]
    var line=(root-branch[k-1]).normalized()
    var offset=Vector3(rng.randf_range(-.84,.84),rng.randf_range(.04,.89),rng.randf_range(-.76,.76))
    var tip=root+(line*.91+offset).normalized()*rng.randf_range(.28,.61)
    var shoot=curve(root,tip,4,.063)
    stem(shoot,.0105,.0056,4,wood)
    for t in ([2,4] if k==6 else [4]):
     var turn=Vector3(rng.randf_range(-.82,.82),rng.randf_range(-.25,.84),rng.randf_range(-.83,.83))
     var tangent=(shoot[t]-shoot[t-1]).normalized()
     var bud=shoot[t]+(tangent*.91+turn*.69).normalized()*rng.randf_range(.137,.327)
     stem(curve(shoot[t],bud,3,.047),.0062,.0038,4,wood)

 func bark(origin,top):
  # One continuous skin from the buried root tips to the crown. Each ridge
  # dies away along its own curve, without cylinders crossing the trunk.
  var sides=72
  var lobes=[Vector4(.08,.247,.245,.37),Vector4(.82,.142,.118,.24),
   Vector4(2.07,.229,.251,-.45),Vector4(3.12,.294,.188,.31),
   Vector4(3.65,.147,.155,.75),Vector4(4.62,.172,.182,-.46),
   Vector4(5.43,.272,.187,-.29)]
  var rings=[]
  var levels=[-.034,.0,.035,.063,.083,.101,.126,.159,.199,.241,.291,.357,.439,.534]
  for j in 25:levels.append(lerpf(.62,top.y-origin.y,j/24.))
  for h in levels:
   var row=PackedVector3Array()
   var t=h/(top.y-origin.y)
   var centreline=origin.lerp(top,t)
   for k in sides:
    var a=TAU*k/sides
    var radial=Vector3(cos(a),0,sin(a))
    var flute=noise.get_noise_2d(cos(a)*8.6+t,sin(a)*8.6+t*.67)
    var r=lerpf(.16,.103,t)+.015*flute+.061*exp(-7.*maxf(0.,h))
    for lobe in lobes:
     var offset=a-lobe.x-lobe.w*exp(-8.*maxf(0.,h))
     var width=lobe.z+maxf(0.,h)*.59
     var crest=exp(-(1.-cos(offset))/(width*width))
     r+=crest*lobe.y*exp(-maxf(0.,h)*(9.+lobe.w*2.9))
    row.append(centreline+radial*r)
   rings.append(row)
  for j in rings.size():
   var ring=count
   for k in range(sides+1):
    var i=k%sides
    var p=rings[j][i]
    var u=rings[j][(i+1)%sides]-rings[j][(i+sides-1)%sides]
    var v=rings[mini(j+1,rings.size()-1)][i]-rings[maxi(0,j-1)][i]
    var n=v.cross(u).normalized()
    var tone=clampf(.47+.38*noise.get_noise_3d(p.x*48.,p.y*.89,p.z*48.),0.,1.)
    var shade=Color("#573f2e").lerp(Color("#9c8060"),tone)
    shade=shade.darkened(.19*(1.-smoothstep(.0,.17,levels[j])))
    vertex(p,n,shade,Vector2(k/float(sides),.027+.809*levels[j]/levels[-1]))
   if j>0:
    for k in sides:
     var x=ring+k
     quad(x-sides-1,x-sides,x+1,x)

 func broadleaf(root,dir,span,w,tone,dusted):
  # Each petiole starts inside its stem. Four curved sections around a
  # raised midrib prevent the previous two-plane diamond silhouette.
  var across=dir.cross(Vector3.UP).normalized()
  var normal=across.cross(dir).normalized()
  var first=count
  var bend=rng.randf_range(.08,.27)
  var twist=rng.randf_range(-.37,.37)
  var rim=[.044,.787,1.,.693,.033]
  var strength=[.0,.38,.96,.78,.13]
  for j in 5:
   var u=j*.25
   var roll=twist*(u-.42)
   var width=across*cos(roll)+normal*sin(roll)
   var facing=normal*cos(roll)-across*sin(roll)
   var along=dir*span*(u-.041)
   var centre=root+along+normal*(sin(u*PI)*w*.36-bend*u*u*span)
   for k in [-1,0,1]:
    var offset=width*w*rim[j]*k
    var vein=facing*(w*rim[j]*.226 if k==0 else .0)
    var norm=(facing+width*k*.29+dir*(u-.45)*.57).normalized()
    var tint=tone.lightened(.039 if k==0 else .0).darkened(.23*(1.-u))
    var uv=Vector2(.23+u*.14,.38+k*.028)
    if dusted:
     # Keep the leaf green at the stem and flecked toward the edges.
     uv=Vector2(.27+u*.384+k*.11,.893+.083*strength[j]*(1.-.37*abs(k)))
     tint=Color.WHITE.darkened(.045*(1.-u))
    vertex(centre+offset+vein,norm,tint,uv)
   if j>0:
    for k in 2:
     var v=first+j*3+k
     quad(v-3,v-2,v+1,v)
  leaves+=1

 func shrub(centre,height):
  var leaf=Color("#405330").lerp(Color("#687947"),rng.randf())
  for i in 8:
   var a=TAU*(i+rng.randf_range(-.32,.32))/8.
   var ray=Vector3(cos(a),0,sin(a))
   var h=height*rng.randf_range(.51,.96)
   var tip=centre+Vector3.UP*h+ray*rng.randf_range(.037,.106)
   var mid=centre.lerp(tip,.5)+ray*.019
   stem([centre,mid,tip],.0068,.0043,4,Color("#795838"))
   for k in 5:
    var root=mid.lerp(tip,k*.25)
    var angle=a+2.39*k
    var d=Vector3(cos(angle),rng.randf_range(.02,.71),sin(angle)).normalized()
    var exposed=k>=3 and d.y<.51 and rng.randf()>.17
    broadleaf(root,d,rng.randf_range(.063,.093),rng.randf_range(.019,.028),leaf,exposed)

 func rim_point(origin,parent,a,r,h):
  var pos=origin+Vector3(cos(a),0,sin(a))*r
  var world=parent*pos
  var slope=(.014596*world.x-.026497*world.z+.085-world.y)/1.19
  return pos+Vector3.UP*(slope+h)

 func contour(a):
  return .615+.026*cos(a*3.+.24)+.012*sin(a*5.)+.007*cos(a*7.)

 func well(origin,parent):
  # A lobed border of narrow fired-clay blocks follows the grade. The
  # joints are recessed and the shoulders return into the planting bed.
  var blocks=48
  for i in blocks:
   var a=TAU*i/blocks
   var b=TAU*(i+1)/blocks
   var outward=Vector3(cos(a),0,sin(a))
   var h=.117+rng.randf_range(-.005,.004)
   ring_heights.append(h)
   var col=Color("#875540").lerp(Color("#b07458"),rng.randf())
   # Short masonry cap sloping inward and set on a darker keyed base.
   var first=count
   var shape=[Vector2(-.094,-.054),Vector2(-.094,h-.017),
    Vector2(-.083,h-.004),Vector2(-.017,h),Vector2(-.005,h-.011),Vector2(-.005,-.054)]
   for theta in [a+.002,b-.002]:
    for k in shape.size():
     var point=rim_point(origin,parent,theta,contour(theta)+shape[k].x,shape[k].y)
     var radial=Vector3(cos(theta),0,sin(theta))
     var normal=[-radial,-radial,Vector3.UP,Vector3.UP,radial,radial][k]
     var tint=col.darkened(.46 if k in [0,5] else (.13 if k in [1,4] else .0))
     vertex(point,normal,tint,Vector2(.13+float(k)*.133,.15 if theta<a+.01 else .69))
   for k in 5:quad(first+k,first+k+1,first+k+7,first+k+6)
   # Independent UVs on the end faces prevent zero-area texture gradients.
   for theta in [a+.002,b-.002]:
    var index=count
    var side=outward.cross(Vector3.UP)
    for k in 6:
     var q=shape[k]
     var pos=rim_point(origin,parent,theta,contour(theta)+q.x,q.y)
     vertex(pos,side,col.darkened(.32),Vector2(.52+q.x*3.,.31+q.y*2.1))
    for k in range(1,5):
     for j in [index,index+k,index+k+1]:st.add_index(j)
   var first_soil=count
   var tone=Color("#44342a").lerp(Color("#66523e"),rng.randf())
   for r in [.13,.27,.39,.54,.67,.82,1.]:
    for theta in [a,b]:
     var distance=(contour(theta)-.07)*r
     var soil_height=.075+.013*noise.get_noise_2d(cos(theta)*r*7.,sin(theta)*r*7.)
     var q=rim_point(origin,parent,theta,distance,soil_height)
     var uv=Vector2(.5+q.x*.65,.425+q.z*.56)
     vertex(q,Vector3.UP,tone,uv)
   for k in range(first_soil,first_soil+12,2):quad(k,k+1,k+3,k+2)
  # Loose clusters, rather than a continuous hedge, leave some roots visible.
  for row in [[.17,.303],[.6,.198],[1.77,.22],[2.12,.169],[2.52,.243],
     [3.52,.174],[4.05,.26],[4.47,.178],[5.49,.24],[5.91,.307]]:
   var theta=row[0]
   var start=rim_point(origin,parent,theta,contour(theta)-rng.randf_range(.156,.235),.045)
   shrubs.append(start)
   shrub(start,row[1])

 func snow_on_limb(path,r0,r1):
  # Local upward direction projected onto each section of a sloping
  # branch. Bury both margins and taper the ends into the wood.
  var first=count
  var n=path.size()-1
  for i in range(n+1):
   var axis=(path[mini(i+1,n)]-path[maxi(i-1,0)]).normalized()
   var side=axis.cross(Vector3.UP).normalized()
   if side.length_squared()<.1:side=Vector3.RIGHT
   var up=side.cross(axis).normalized()
   var t=float(i)/n
   var r=lerpf(r1,r0,pow(1.-t,.87))
   var catchment=smoothstep(.18,.79,up.y)*smoothstep(.0,.24,t)*(1.-smoothstep(.65,1.,t))
   catchment*=.83+.24*noise.get_noise_3dv(path[i]*6.23)
   var lift=.59+.99*catchment
   for k in [-1,0,1]:
    var radial=(up+side*k*.92).normalized()
    var h=lift if k==0 else .59
    var p=path[i]+up*r*h+side*r*k*.48
    vertex(p,radial,Color("#d2dfef").darkened(.13*abs(k)),Vector2(.23*t,.015*k))
   if i>0:
    for k in 2:
     var v=first+i*3+k
     quad(v-3,v-2,v+1,v)

 func powder_grain():
  # A small, mip-filtered surface tile expressed in local metres. Its
  # projected scale stays fixed on turns, even at grazing incidence.
  var tile=Image.create(192,192,false,Image.FORMAT_RGB8)
  for y in 192:
   for x in 192:
    var g=noise.get_noise_2d(x*.122,y*.122)
    var clod=noise.get_noise_2d(x*.258+g,y*.235-g)
    var grain=noise.get_noise_2d(x*.83,y*.83)
    var light=clampf(.912+.149*g+.131*clod+.103*grain,.62,1.)
    tile.set_pixel(x,y,Color(light,light,light))
  tile.generate_mipmaps()
  return ImageTexture.create_from_image(tile)

 func powder(origin,parent):
  # A single connected drift across the soil and over parts of the rim.
  # Each margin buries itself into the wood or paved square. Reduce the
  # incoming sky at the base of a shoot and match the paving's shadow.
  var rows=144
  var width=14
  var first=count
  for i in range(rows+1):
   var a=TAU*i/rows
   var radius=contour(a)
   var outward=Vector3(cos(a),0,sin(a))
   var grain=noise.get_noise_2d(cos(a)*6.8,sin(a)*6.8)
   var deep=smoothstep(-.58,.74,sin(3.*a+.9)+.49*cos(5.*a)+grain*.45)
   # Follow both brick corners. The thin inner and outer lips can
   # straddle a recessed joint, so use the higher adjacent shoulder
   # and keep the drift above the full width of each bevel.
   var block=i/3
   var h=ring_heights[block%48]
   if i%3==0:h=maxf(h,ring_heights[posmod(block-1,48)])
   var rim=.52*h+.48*.121
   var drift=smoothstep(.04,.82,deep)
   var crown=rim+.009+.025*drift+.005*grain
   var reach=.012+.025*drift+.007*grain
   var shoulder=.046+.049*drift+.005*grain
   var sections=[
    [.096,.042,-.8],[.194,.076+.014*deep,-.5],[.273,.094+.018*deep,-.21],
    [radius-.181,.108+.019*deep,-.12],[radius-.104,crown-.001,-.15],
    [radius-.072,crown+.003,-.07],[radius-.023,crown+.004,.12],
    [radius+.004,crown-.001,.41],
    [radius+reach,crown-.012,.89],
    [radius+reach+.006,shoulder+.017,1.56],
    [radius+reach+.013,shoulder-.011,1.26],
    [radius+reach+.029,.023+.019*deep,.64],
    [radius+.094+.032*deep,.008+.01*deep,.31],
    [radius+.149+.051*deep,-.032,.22]]
   # Radial arclength coordinates prevent a vertical wall of snow
   # from stretching one line of texture all the way down the rim.
   var run=.0
   var last=Vector2.ZERO
   for k in width:
    var row=sections[k]
    var section=Vector2(row[0],row[1])
    run+=section.distance_to(last)
    last=section
    var pos=rim_point(origin,parent,a,row[0],row[1])
    var planar=Vector2(outward.x,outward.z)*run
    var normal=(Vector3.UP+outward*row[2]).normalized()
    var value=.57+.43*smoothstep(.15,.43,row[0])+.058*grain
    if k<=4:
     var nearest=.16
     for plant in shrubs:
      nearest=minf(nearest,Vector2(plant.x-pos.x,plant.z-pos.z).length())
     var sky=smoothstep(.01,.16,nearest)
     value*=.54+.46*sky
     pos.y-=.008*(1.-sky) if k<4 else .001*(1.-sky)
    elif k>=8:
     # The low outer edge is as dark as the brick contact on the square.
     var canopy=smoothstep(.621,.805,row[0])
     var occlusion=.42+.41*canopy
     value=lerpf(value,occlusion,1.-smoothstep(.021,.085,row[1]))
    vertex(pos,normal,Color("#d8e6f4")*value,Vector2(.5,.5)+planar*.925)
   if i>0:
    for k in range(width-1):
     var v=first+i*width+k
     quad(v-width,v+1-width,v+1,v)

 func fissures():
  var image=Image.create(256,256,false,Image.FORMAT_RGB8)
  for y in 224:
   for x in 256:
    var warp=noise.get_noise_2d(x*.059,y*.043)*1.6
    var channel=noise.get_noise_2d(x*.18+warp,y*.051)
    var g=clampf(.876+.21*channel-.158*exp(-absf(channel)*17.)+.1*noise.get_noise_2d(x,y),.51,.99)
    image.set_pixel(x,y,Color(g,g,g))
  # Only the upward-facing leaves on the shrubs sample the bottom strip.
  # Both states use the same geometry, material and visibility distance.
  for cold in [false,true]:
   for y in range(224,256):
    for x in 256:
     var coverage=smoothstep(.15,.83,(y-224)/31.+.33*noise.get_noise_2d(x*.145,y*.27))
     var tint=Color("#586f42").lerp(Color("#e1edfc"),coverage if cold else .0)
     image.set_pixel(x,y,tint.darkened(.065+.059*noise.get_noise_2d(x*.25,y*.5)))
   image.generate_mipmaps()
   layers.append(ImageTexture.create_from_image(image))
   image.clear_mipmaps()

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
