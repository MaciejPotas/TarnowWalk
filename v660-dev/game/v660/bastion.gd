extends RefCounted

# Old LoD2 tile D647 still contains the house demolished for the public square.
# Only remove triangles from the legacy mesh which lie within that footprint.
static func open_square(world,ring):
 var old=world.get_node("City/Survey backdrop 2 2")
 var rebuilt=ArrayMesh.new()
 var polygon=PackedVector2Array()
 for pt in ring:polygon.append(Vector2(pt[0],pt[1]))
 var area=Geometry2D.offset_polygon(polygon,.075)[0]
 var removed=0
 for i in old.mesh.get_surface_count():
  var arrays=old.mesh.surface_get_arrays(i)
  var points=arrays[Mesh.ARRAY_VERTEX]
  var indices=arrays[Mesh.ARRAY_INDEX]
  if indices==null or indices.is_empty():indices=PackedInt32Array(range(points.size()))
  var keep=PackedInt32Array()
  for k in range(0,indices.size(),3):
   var centroid=old.global_transform*((points[indices[k]]+points[indices[k+1]]+points[indices[k+2]])/3.)
   if Geometry2D.is_point_in_polygon(Vector2(centroid.x,centroid.z),area):
    removed+=1
    continue
   keep.append(indices[k])
   keep.append(indices[k+1])
   keep.append(indices[k+2])
  if keep.is_empty():keep=PackedInt32Array([0,0,0])
  arrays[Mesh.ARRAY_INDEX]=keep
  rebuilt.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
  rebuilt.surface_set_material(rebuilt.get_surface_count()-1,old.get_active_material(i))
 old.mesh=rebuilt
 print("TW660 Leliwita clearance ",removed)

static func build(d,square):
 var brick=ShaderMaterial.new()
 brick.shader=preload("res://v660/masonry.gdshader")
 brick.set_shader_parameter("powder",d.a.detail.fields.powder)
 brick.set_shader_parameter("curved",true)
 var body=StaticBody3D.new()
 body.name="Lot_osm-910126414"
 d.add_child(body)
 var center=Vector3(207.932,d.height(207.93,-216.86)-.54,-213.65)
 var bronze=d.material("7caaa3",.64,.32)
 var stone=d.material("988d79",.85)
 var dark=d.material("291f1a",.9)
 for tier in [[4.13,4.27,2.52,.62,stone],[4.05,4.13,7.61,5.67,brick],[4.29,4.29,.19,9.43,dark],[.14,4.51,2.47,10.736,bronze],[.025,.082,1.33,12.58,bronze]]:
  var cylinder=CylinderMesh.new()
  cylinder.radial_segments=40
  cylinder.top_radius=tier[0]
  cylinder.bottom_radius=tier[1]
  cylinder.height=tier[2]
  var n=MeshInstance3D.new()
  n.mesh=cylinder
  if tier[3]==.62:n.name="StoneDrum"
  if tier[3]==5.67:n.name="BrickDrum"
  n.material_override=tier[4]
  n.position=center+Vector3.UP*tier[3]
  body.add_child(n)
  if tier[3] in [.62,5.67]:
   # Separate solid frusta preserve the change of slope at the masonry joint.
   var shape=CollisionShape3D.new()
   var hull=ConvexPolygonShape3D.new()
   hull.margin=0.
   hull.points=cylinder.get_mesh_arrays()[Mesh.ARRAY_VERTEX]
   shape.shape=hull
   shape.position=n.position
   body.add_child(shape)
 for side in [-1,1]:
  var light=OmniLight3D.new()
  d.add_child(light)
  light.position=center+Vector3(side*3.59,1.81,-4.55)
  light.omni_range=7.6
  light.light_color=Color("ffcc96")
  light.light_energy=2.1
  light.distance_fade_enabled=true
  light.distance_fade_begin=45.
  light.distance_fade_length=25.
 var rng=RandomNumberGenerator.new()
 rng.seed=910126414
 # Half-buried fieldstone with interrupted courses and individually chipped rims.
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var sandstone=ShaderMaterial.new()
 sandstone.shader=preload("res://v660/fieldstone.gdshader")
 sandstone.set_shader_parameter("powder",d.a.detail.fields.powder)
 st.set_smooth_group(-1)
 var palette=["978677","b7aa93","6b6259","917867","a49689","877e73"]
 for j in 12:
  var count=rng.randi_range(57,78)
  var start=rng.randf_range(-PI,PI)
  for i in count:
   var a=start+TAU*(i+rng.randf_range(-.119,.119))/count
   var f=Basis(Vector3.UP,a)
   var position=center+f*Vector3(0,j*.177-.079+rng.randf_range(-.041,.039),4.212-.0103*j)
   var material=Color(palette[rng.randi()%palette.size()])
   var span=14.78/count*rng.randf_range(.783,1.235)
   var rise=rng.randf_range(.093,.125)
   var tilt=rng.randf_range(-.327,.327)
   var corners=rng.randi_range(6,9)
   var perimeter=[]
   var inner=[]
   for n in corners:
    var angle=TAU*(n+rng.randf_range(-.26,.26))/corners
    var u=span*signf(cos(angle))*pow(absf(cos(angle)),.64)*rng.randf_range(.925,1.121)
    var v=rise*signf(sin(angle))*pow(absf(sin(angle)),.608)+tilt*u*.463
    perimeter.append(position+f*Vector3(u,v,-.073))
    inner.append(position+f*Vector3(.861*u,.796*v,rng.randf_range(.061,.086)))
   var middle=position+f*Vector3(.024,.012,rng.randf_range(.086,.099))
   for n in corners:
    var tint=material.darkened(rng.randf_range(.01,.105))
    for point in [perimeter[n-1],inner[n-1],inner[n],inner[n],perimeter[n],perimeter[n-1],inner[n-1],middle,inner[n]]:
     st.set_color(tint.srgb_to_linear())
     st.add_vertex(point)
 st.generate_normals()
 var rockery=MeshInstance3D.new()
 rockery.name="Fieldstone"
 rockery.mesh=st.commit()
 rockery.material_override=sandstone
 body.add_child(rockery)
 rockery.visibility_range_end=91.
 for i in 24:
  var a=TAU*i/24.
  var f=Basis(Vector3.UP,a)
  d.box(center+f*Vector3(0,10.759,2.32),Vector3(.039,.042,4.95),bronze,a,Color.WHITE,.513)
  if i%2:continue
  for level in [[8.34,.71],[6.02,.66],[3.25,.48]]:
   var p=center+f*Vector3(0,level[0],4.153-.0104*level[0])
   d.box(p,Vector3(.168,level[1],.067),dark,a)
   d.box(p+Vector3.UP*(level[1]*.5+.063),Vector3(.391,.123,.14),brick,a)
 # Sandstone retaining wall, bronze relief panels and lamp at the gallery entrance.
 var p=Vector3(211.94,d.height(211.94,-230.3),-230.3)
 var f=Basis(Vector3.UP,.15)
 var slab=d.material("d6bb90",.84)
 var brass=d.material("674b32",.59,.53)
 var relief=d.material("a58a56",.57,.61)
 var paving=d.material("9f9791",.81)
 d.barrier(p+Vector3.UP*.544,Vector3(4.44,1.31,2.71)).rotation.y=.15
 d.box(p+Vector3.UP*.415,Vector3(4.46,1.44,2.72),paving,.15)
 for i in 5:
  for j in 2:
   d.box(p+f*Vector3((i-2)*.889,.215+.603*j,-1.381),Vector3(.881,.594,.057),slab,.15,Color.WHITE.darkened(rng.randf()*.065))
  d.box(p+f*Vector3((i-2)*.903,1.17,-1.247),Vector3(.899,.084,.359),slab,.15)
 for side in [-1,1]:
  for j in 3:
   d.box(p+f*Vector3(side*2.25,.515,(j-1)*.904),Vector3(.052,1.197,.897),slab,.15)
  d.box(p+f*Vector3(side*2.105,1.17,.142),Vector3(.34,.084,2.43),slab,.15)
 for i in 4:
  var panel=p+f*Vector3(1.59-i*1.026,.766,-1.439)
  d.box(panel,Vector3(.832,.54,.055),brass,.15)
  # Stepped profiles and raised bronze tracery.
  for j in 10:
   var x=(j-4.5)*.074
   var h=.156+rng.randf()*.236
   var q=panel+f*Vector3(x,-.203+h*.5,-.043)
   d.box(q,Vector3(.072,h,.042),relief,.15,Color.WHITE.darkened(rng.randf()*.306))
   d.box(q+f*Vector3(0,h*.5,-.018),Vector3(.048,.086,.055),relief,.15,Color.WHITE,0.,.61)
   for k in 3:d.box(q+f*Vector3(.006,.05*(k-1),-.024),Vector3(.026,.034,.012),brass,.15)
 var inscription=Label3D.new()
 inscription.text="ZAKĄTEK\nSPYCIMIRA LELIWITY"
 inscription.font_size=42
 inscription.pixel_size=.00192
 inscription.modulate=Color("dfbd80")
 inscription.rotation.y=.15-PI*.5
 inscription.position=p+f*Vector3(-2.324,.748,-.528)
 inscription.visibility_range_end=29.
 d.add_child(inscription)
 d.box(p+f*Vector3(-2.294,.732,-.528),Vector3(.049,.508,.864),brass,.15)
 var post=p+f*Vector3(1.78,1.753,.72)
 d.box(post,Vector3(.225,1.238,.22),d.material("868689",.45,.38),.15)
 for side in [-1,1]:
  d.box(post+f*Vector3(0,.162,.111*side),Vector3(.131,.81,.015),d.lit,.15)
 d.barrier(post,Vector3(.24,1.24,.24)).rotation.y=.15
 var lamp=OmniLight3D.new()
 lamp.position=post+Vector3.UP*.152
 lamp.light_color=Color("ffecca")
 lamp.omni_range=5.1
 lamp.light_energy=1.53
 lamp.distance_fade_enabled=true
 lamp.distance_fade_begin=36.
 d.add_child(lamp)
 var green=d.material("415040",.93)
 for i in 103:
  var a=1.54+rng.randf()*1.709
  var q=center+Basis(Vector3.UP,a)*Vector3(0,0,rng.randf_range(4.264,4.52))
  q.y=d.height(q.x,q.z)+.09
  for j in 4:
   d.box(q,Vector3(.068,rng.randf_range(.153,.413),.024),green,a+j,Color.WHITE.darkened(rng.randf()*.25),rng.randf_range(.24,1.35))
  if i%2:d.box(q+Vector3.UP*.087,Vector3(.128,.067,.126),d.trim,a,Color.WHITE,.23)
 var wall=brick.duplicate()
 wall.set_shader_parameter("curved",false)
 d.box(center+Vector3(5.58,1.56,.31),Vector3(6.26,5.25,.693),wall,.084)
 d.barrier(center+Vector3(5.58,1.56,.31),Vector3(6.26,5.25,.693)).rotation.y=.084
 d.box(center+Vector3(5.58,4.23,.31),Vector3(6.4,.187,.861),d.trim,.084)
 d.box(center+Vector3(-4.02,6.042,-2.61),Vector3(.58,14.23,7.44),wall,.118)
 d.barrier(center+Vector3(-4.02,6.042,-2.61),Vector3(.58,14.23,7.44)).rotation.y=.118
 # Barred slit on the brick return behind the gallery, above the flower bed.
 var brick_face=Basis(Vector3.UP,.118)
 var opening=center+Vector3(-4.02,6.042,-2.61)+brick_face*Vector3(.32,-3.22,-2.29)
 d.box(opening,Vector3(.086,1.173,.931),dark,.118)
 for side in [-1,1]:
  d.box(opening+brick_face*Vector3(.053,side*.638,0),Vector3(.198,.128,1.136),wall,.118)
  d.box(opening+brick_face*Vector3(.046,0,side*.478),Vector3(.173,1.158,.101),wall,.118)
 for i in 6:d.box(opening+brick_face*Vector3(.094,0,(i-2.5)*.136),Vector3(.042,1.193,.032),paving,.118)
 for i in [-1,1]:d.box(opening+brick_face*Vector3(.123,i*.312,0),Vector3(.032,.039,.911),paving,.118)
 d.box(opening+brick_face*Vector3(.133,-.601,0),Vector3(.237,.076,1.06),stone,.118)
 var return_wall=center+Vector3(-4.92,8.558,-4.42)
 d.box(return_wall,Vector3(1.09,8.129,3.54),d.material("dddcd5",.91),.118)
 for h in [6.377,10.374]:
  var pane_pos=return_wall+brick_face*Vector3(.612,h-8.558,-.763)
  d.box(pane_pos,Vector3(.174,2.079,1.164),dark,.118)
  d.box(pane_pos+brick_face*Vector3(.098,0,0),Vector3(.073,1.942,1.034),d.panes[0],.118)
  d.box(pane_pos+brick_face*Vector3(.159,0,0),Vector3(.069,2.,.058),paving,.118)
  d.box(pane_pos+brick_face*Vector3(.161,.373,0),Vector3(.076,.064,1.07),paving,.118)
  d.box(pane_pos+brick_face*Vector3(.077,-1.093,0),Vector3(.362,.103,1.381),stone,.118)
 var gallery=preload("res://v660/gallery.gd")
 var outline=gallery.outline(square)
 var street=outline[8]-outline[7]
 var yaw=atan2(-street.y,street.x)
 f=Basis(Vector3.UP,yaw)
 var midpoint=(outline[8]+outline[7])*.5
 var o=Vector3(midpoint.x,d.height(202.5,-226.5),midpoint.y)
 var stepstone=d.material("a4a19a",.89)
 for j in 3:
  var tread=o+f*Vector3(.456,.157-.15*j,.439+.427*j)
  var size=Vector3(10.27+j*.237,.72,.47)
  d.box(tread,size,stepstone,yaw)
  d.barrier(tread,size).rotation.y=yaw
  d.box(tread+f*Vector3(0,.353,.229),Vector3(size.x,.051,.056),d.trim,yaw)
  for i in 7:d.box(tread+f*Vector3((i-3)*1.44,.362,0),Vector3(.016,.01,.46),dark,yaw)
 var glazing=d.material("53717b",.2,.26)
 var steel=d.material("b2bebf",.38,.47)
 var shell=d.material("bcb29d",.86)
 var anodised=d.material("53636a",.51,.49)
 gallery.build(d,outline,o.y,shell,steel)
 # Horizontal louvres below the fascia, carried by the piers and
 # interrupted at the full height wall with the institution's name.
 for k in 7:
  d.box(o+f*Vector3(.774,3.534+.099*k,.19),Vector3(11.786,.041,.201),steel,yaw,Color.WHITE,.165)
 for i in 13:
  var u=-5.081+.977*i
  d.box(o+f*Vector3(u,3.859,.082),Vector3(.043,.776,.098),anodised,yaw)
 for j in 4:
  for k in 2:
   var panel=Color("d9cdb5").darkened((j*2+k)%3*.029)
   d.box(o+f*Vector3(-6.486+.923*k,.967+.932*j,.037),Vector3(.914,.921,.056),d.plaster,yaw,panel)
 for bay in 8:
  d.box(o+f*Vector3(-.684+bay*.977,.266,.068),Vector3(.961,.657,.105),shell,yaw)
 d.box(o+f*Vector3(2.735,.613,.107),Vector3(7.83,.061,.17),anodised,yaw)
 for i in 12:
  var x=-4.592+.977*i
  var door=i==2 or i==3
  var height=3.017 if door else 2.84
  var pos=o+f*Vector3(x,3.456-height*.5,.064)
  d.box(pos,Vector3(.933,height,.088),glazing if i<4 else d.panes[0],yaw)
  for side in [-1,1]:
   d.box(pos+f*Vector3(.469*side,0,.079),Vector3(.063,height,.089),steel,yaw)
  d.box(o+f*Vector3(x,2.59,.131),Vector3(.98,.073,.089),steel,yaw)
  if door:
   d.box(o+f*Vector3(x,2.51,.192),Vector3(.94,.052,.054),anodised,yaw)
   for s in [-1,1]:
    d.box(o+f*Vector3(x+s*.424,1.463,.187),Vector3(.026,1.987,.051),anodised,yaw)
   d.box(pos+f*Vector3(0,-height*.5+.074,.087),Vector3(.92,.139,.064),steel,yaw)
   d.box(o+f*Vector3(x+(.362 if i==2 else -.362),1.614,.243),Vector3(.043,1.07,.062),steel,yaw)
  elif i>4:
   for j in 2:
    var color=Color(["c28451","4a8f92","916759","6a745a","bbb581"][(i+j)%5])
    d.box(o+f*Vector3(x,1.32+j*.719,.136),Vector3(.477,.657,.043),d.plaster,yaw,color)
    for line in 4:
     d.box(o+f*Vector3(x-.032,1.103+j*.719+.051*line,.166),Vector3(.31-.03*line,.016,.029),d.trim,yaw)
 for i in 6:d.box(o+f*Vector3(-5.6+i*2.35,4.219,.719),Vector3(1.43,.038,.137),d.lit,yaw)
 for side in [-1,1]:d.box(o+f*Vector3(6.95*side,1.85,.681),Vector3(.136,4.924,.136),steel,yaw)
 var label=Label3D.new()
 label.text="MULTIMEDIALNE\nCENTRUM\nARTYSTYCZNE"
 label.modulate=Color("202b2e")
 label.outline_size=0
 label.font_size=42
 label.pixel_size=.0039
 label.position=o+f*Vector3(-6.024,2.36,.098)
 label.rotation.y=yaw
 label.visibility_range_end=48.
 d.add_child(label)
 var light=OmniLight3D.new()
 light.position=o+f*Vector3(-1.88,3.36,1.18)
 light.light_color=Color("ffe7bb")
 light.omni_range=7.6
 light.light_energy=2.
 light.distance_fade_begin=45.
 light.distance_fade_enabled=true
 d.add_child(light)
