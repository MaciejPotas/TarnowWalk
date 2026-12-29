extends RefCounted

# Local axes of City/Pałac Sanguszków D658 and City/Targowa 1 DC6D.
# Positive depth goes out towards the square. The two closed bays under
# the central balcony already have solid photo panels at depth -.235.
const PALACE=Transform3D(Basis(Vector3(.908136,0,-.418674),Vector3.UP,Vector3(-.418674,0,-.908136)),Vector3(-.5,0,6.17))
const TARGOWA=Transform3D(Basis(Vector3(.903669,0,-.428232),Vector3.UP,Vector3(-.428232,0,-.903669)),Vector3(34,0,-9.760))
const PALE=Color(.81,.84,.93)
const STONE=Color(.57,.60,.69)
const SHADOW=Color(.24,.25,.29)
const OAK=Color(.057,.041,.035)
const BRASS=Color(.49,.29,.12)
const IRON=Color(.027,.031,.039)
const SHOP_BAYS=[[6.239,.539,1.042,3.267],[9.302,.510,1.101,3.306],[12.421,.539,1.022,3.267],[24.842,.539,1.042,3.227],[28.189,.539,.962,3.147],[31.308,.624,.923,3.127]]
const PILLARS=[[3.658,5.700],[6.778,8.792],[9.812,11.882],[12.96,14.293],[16.221,17.384],[19.596,20.702],[22.857,24.303],[25.381,27.65],[28.728,30.684],[31.932,34.286]]
var detail:MeshInstance3D
var palace_brackets:MeshInstance3D
var d658_wall:MeshInstance3D
var d658_before:Mesh
var d658_aligned:ArrayMesh
var targowa_trim:MeshInstance3D
var batch:SurfaceTool
var basis=PALACE
var glow:StandardMaterial3D
var sash:ShaderMaterial
var storefront:MeshInstance3D
var phone:MeshInstance3D
var phone_sign:StandardMaterial3D
var original_sign:Material
var palace_plate:StandardMaterial3D
var saved_plate:Material

# The E2C1 archive used the same street photograph for the shopfront
# and sign. It included an unrelated pole and hard midday shadows.
# The pier positions follow surface 6, reveals terminate at frames 29.
const E2C1=Transform3D(Basis(Vector3(-.99830,0,.05827),Vector3.UP,Vector3(.05827,0,.99830)),Vector3(14.329319,0,-33.833324))
const PIERS=[[-1.083,-.017],[1.437,3.568],[6.348,6.70]]
const WINDOWS=[[-2.565,-1.083,1.59],[-.017,1.437,1.251],[3.568,6.348,1.54]]

func phone_front():
 basis=E2C1
 var render=Color(.864,.815,.751)
 var stone=Color(.492,.424,.347)
 for edge in PIERS:
  var cx=-(edge[1]+edge[0])*.5
  var width=edge[1]-edge[0]
  tile(cx,2.833,width,2.61,.189,.236,.014,render)
  tile(cx,1.381,width,.31,.181,.254,.008,stone)
  tile(cx,1.537,width,.026,.209,.266,.005,STONE)
 tile(-2.0675,4.608,9.265,.955,.184,.236,.008,render*.93)
 for span in WINDOWS:
  var bottom=span[2]
  var cx=-(span[0]+span[1])*.5
  var width=span[1]-span[0]
  # Stone upstands stop at the entrance. Leave the slot for the door.
  if bottom>1.3:
   tile(cx,(bottom+1.222)*.5,width,bottom-1.222,.179,.256,.004,stone)
   tile(cx,bottom-.012,width+.036,.055,.018,.305,.011,Color(.597,.51,.432))
   tile(cx,bottom-.049,width,.023,.228,.273,.005,SHADOW)
   # Frosted zinc on horizontal ledges scatters the sky reflection.
   # Share the rough, granular surface, leaving the vertical handle polished.
   var zinc=Color(.523,.568,.598)
   tile(cx,bottom+.028,width-.106,.019,.05,.255,.003,zinc)
   tile(cx,bottom+.013,width-.078,.024,.239,.303,.003,zinc*.69)
   for side in [-1.,1.]:
    tile(cx+side*(width*.5-.045),bottom+.041,.016,.044,.059,.289,.003,IRON)
  # Recessed soffit and the side returns, clear of the active glass.
  tile(cx,4.139,width,.046,.023,.229,.004,render*.62)
  for side in [-1.,1.]:
   tile(cx+side*(width*.5-.007),(4.13+bottom)*.5,.018,4.13-bottom,.024,.219,.004,render*.77)

func phone_fittings():
 basis=E2C1
 # Casing, display window rebates and threshold. The existing sign stays
 # live and uses its original lettering through the centre of the face.
 for span in WINDOWS:
  var w=span[1]-span[0]
  var cx=-(span[0]+span[1])*.5
  var bottom=span[2]
  tile(cx,4.086,w-.038,.063,.035,.086,.005,IRON)
  for side in [-1.,1.]:
   tile(cx+side*(w*.5-.039),(4.10+bottom)*.5,.045,4.10-bottom,.038,.086,.004,IRON)
 tile(-.71,1.275,1.469,.044,.035,.291,.006,IRON)
 # E2C1 surfaces 26, 28 and 29. The original metal block on the
 # right of the door is retained as the central pull bracket.
 var silver=Color(.462,.493,.515)
 var rubber=Color(.012,.017,.024)
 for x in [-1.337,-.083]:
  tile(x,2.526,.054,2.47,.038,.073,.005,IRON)
  tile(x+.021,2.526,.011,2.47,.072,.077,.001,silver*.62)
 for y in [1.357,3.745]:
  tile(-.71,y,1.285,.083,.045,.079,.005,IRON)
  tile(-.71,y+.036,1.283,.009,.076,.084,.002,silver*.76)
 tile(-.71,1.412,1.191,.094,.021,.063,.002,silver*.55)
 tile(-1.146,2.337,.068,.871,.014,.032,.006,IRON)
 for y in [1.993,2.679]:
  tile(-1.146,y,.055,.057,.032,.114,.006,silver)
 tile(-1.146,2.336,.04,.81,.079,.131,.009,silver)
 tile(-1.157,2.337,.008,.794,.13,.133,.001,Color(.765,.79,.829))
 for y in [1.53,2.495,3.519]:
  tile(-.065,y,.039,.137,.072,.098,.006,silver)
 for span in WINDOWS:
  var cx=-(span[0]+span[1])*.5
  var w=span[1]-span[0]
  var y=span[2]
  for side in [-1.,1.]:
   tile(cx+side*(w*.5-.072),(y+4.066)*.5,.015,4.066-y,.016,.046,.002,rubber)
  tile(cx,4.039,w-.11,.034,.023,.055,.004,rubber)
 # Thin flashing above the sign with a dark return underneath.
 tile(-1.789,4.961,8.81,.033,.223,.412,.005,silver*.54)
 tile(-1.789,4.938,8.76,.018,.247,.397,.003,rubber)
 for y in [4.298,4.905]:
  tile(-1.789,y,8.729,.028,.231,.356,.004,IRON)
 for x in [-2.552,6.13]:
  tile(-x,4.602,.047,.617,.232,.36,.006,IRON)

# Surface 12 only. Reuse the two lines and enamel border of the
# original plate. The shallower arch leaves a smaller pier for the sign.
# Spend the unused interior margins on lettering, keeping the surveyed
# width of the plate, border, surface UVs and original resource intact.
func plate_lettering():
 if not d658_aligned or d658_aligned.get_surface_count()<=12:return
 var material=d658_wall.get_active_material(12)
 if not material is StandardMaterial3D or not material.albedo_texture:return
 var image=material.albedo_texture.get_image()
 if not image or image.get_size()!=Vector2i(900,220):return
 if image.is_compressed() and image.decompress()!=OK:return
 image.clear_mipmaps()
 var name_line=image.get_region(Rect2i(146,45,608,84))
 var town=image.get_region(Rect2i(338,146,224,40))
 name_line.resize(766,106,Image.INTERPOLATE_LANCZOS)
 town.resize(315,56,Image.INTERPOLATE_LANCZOS)
 image.blit_rect(name_line,Rect2i(0,0,766,106),Vector2i(67,25))
 image.blit_rect(town,Rect2i(0,0,315,56),Vector2i(293,138))
 image.generate_mipmaps()
 palace_plate=material.duplicate()
 palace_plate.albedo_texture=ImageTexture.create_from_image(image)
 palace_plate.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC

func setup(world):
 if is_instance_valid(detail):return
 d658_fit_window(world)
 plate_lettering()
 phone=world.get_node("City/Plac Sobieskiego 2 E2C1")
 # Restore the uninterrupted dark part of the fascia at native resolution.
 # Preserve the logo and keep the original material available for F9.
 var src=phone.get_active_material(8)
 var image=src.albedo_texture.get_image()
 if image.is_compressed():image.decompress()
 if image.get_size()==Vector2i(820,90):
  image.clear_mipmaps()
  var clean=image.get_region(Rect2i(671,0,28,90))
  image.blit_rect(clean,Rect2i(0,0,28,90),Vector2i(706,0))
  image.generate_mipmaps()
  phone_sign=src.duplicate()
  phone_sign.albedo_texture=ImageTexture.create_from_image(image)
  phone_sign.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
 var mesh=ArrayMesh.new()
 var masonry=finish(.83,.0)
 # One tile of fine mineral mottling, shared by both facades.
 var noise=FastNoiseLite.new()
 noise.seed=658
 noise.frequency=.041
 noise.fractal_octaves=5
 noise.fractal_gain=.61
 var stone=noise.get_seamless_image(192,192)
 var grain=stone.get_data()
 for i in grain.size():grain[i]=135+int(grain[i]*.148)
 stone.set_data(192,192,false,Image.FORMAT_L8,grain)
 stone.convert(Image.FORMAT_RGB8)
 stone.generate_mipmaps()
 masonry.albedo_texture=ImageTexture.create_from_image(stone)
 masonry.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
 begin(masonry)
 facade()
 krakowska_return()
 palace_stacks()
 batch.commit(mesh)
 # Spandrels share the grain map but need their own contact shading.
 var lime=ShaderMaterial.new()
 lime.shader=Shader.new()
 lime.shader.code=D658_CORBEL
 lime.set_shader_parameter("grain",masonry.albedo_texture)
 begin(lime)
 d658_spandrels()
 palace_brackets=MeshInstance3D.new()
 palace_brackets.name="TW_Palace_Corbels"
 palace_brackets.mesh=batch.commit()
 # Keep limestone separate from the dark stone shared by the palace
 # and the phone shop. Its own AABB gets the correct nearby lights.
 basis=TARGOWA
 var relief=ShaderMaterial.new()
 relief.shader=Shader.new()
 relief.shader.code=DC6D_LIME
 relief.set_shader_parameter("grain",masonry.albedo_texture)
 begin(relief)
 targowa()
 targowa_trim=MeshInstance3D.new()
 targowa_trim.name="TW_Targowa_Limestone"
 targowa_trim.mesh=batch.commit()
 basis=PALACE
 var fittings=finish(.47,.21)
 begin(fittings)
 joinery()
 for centre in [WEST_GATE,EAST_GATE]:d658_oak(centre)
 palace_coping()
 # Both 12-sided street bins taper from 23 to 16 cm. Rims, stand-offs
 # and vertical iron ribs share the metal draw call with the door fittings.
 for foot in [Vector3(15.194,.565,-9.937),preload("res://v660/motion_bollards.gd").BIN_TO]:
  for i in 12:
   var angle=i*TAU/12.
   var out=Vector3(cos(angle),0,sin(angle))
   basis=Transform3D(Basis(out.cross(Vector3.UP),Vector3.UP,out),foot)
   var bottom=Vector3(.013,.032,.178)
   var top=Vector3(.013,.725,.248)
   var left=Vector3.LEFT*.026
   quad(bottom+left,bottom,top,top+left,Color(.148,.151,.158))
   quad(bottom,bottom-Vector3.BACK*.032,top-Vector3.BACK*.032,top,IRON)
   quad(bottom+left-Vector3.BACK*.032,bottom+left,top+left,top+left-Vector3.BACK*.032,IRON)
   var mid=angle+TAU/24.
   out=Vector3(cos(mid),0,sin(mid))
   basis=Transform3D(Basis(out.cross(Vector3.UP),Vector3.UP,out),foot)
   tile(.0,.051,.097,.067,.135,.173,.005,IRON)
   tile(.0,.702,.129,.054,.209,.239,.006,Color(.117,.128,.145))
 basis=PALACE
 batch.commit(mesh)
 glow=finish(.32,.08)
 glow.emission_enabled=true
 glow.emission=Color("#ffb05f")
 glow.emission_energy_multiplier=0.
 begin(glow)
 machine_lights()
 batch.commit(mesh)
 sash=ShaderMaterial.new()
 sash.shader=preload("res://citylife/sash.gdshader")
 begin(sash)
 window_light(18.49-.262,1.793,.442,1.384,-.092)
 window_light(18.49+.262,1.793,.442,1.384,-.092)
 window_light(18.49,2.938,1.013,.598,-.093)
 window_light(15.255,2.837,.585,.623,-.136)
 batch.commit(mesh)
 # Each instance has its own local light list. Merging this distant
 # shop into the palace AABB changes which nearby lights reach the stone.
 var shop_mesh=ArrayMesh.new()
 begin(masonry)
 phone_front()
 batch.commit(shop_mesh)
 begin(fittings)
 phone_fittings()
 batch.commit(shop_mesh)
 batch=null
 storefront=MeshInstance3D.new()
 storefront.name="TW_Phone_Front"
 storefront.mesh=shop_mesh
 storefront.hide()
 world.get_node("K63").add_child(storefront)
 basis=PALACE
 detail=MeshInstance3D.new()
 detail.name="TW_Sobieski_Stonework"
 detail.mesh=mesh
 detail.hide()
 detail.add_child(targowa_trim)
 detail.add_child(palace_brackets)
 world.get_node("K63").add_child(detail)

func enable(active:bool):
 if d658_aligned:
  var target=d658_aligned if active else d658_before
  if d658_wall.mesh!=target and d658_wall.mesh in [d658_before,d658_aligned]:
   var saved=[]
   for i in d658_wall.mesh.get_surface_count():
    saved.append(d658_wall.get_surface_override_material(i))
   d658_wall.mesh=target
   for i in saved.size():d658_wall.set_surface_override_material(i,saved[i])
 if palace_plate:
  var face=d658_wall.get_surface_override_material(12)
  if active and face!=palace_plate:
   # A seasonal rebuild installs a new snow layer before enable().
   # Carry that pass forward and restore it only while we still own the slot.
   saved_plate=face
   palace_plate.next_pass=d658_wall.get_active_material(12).next_pass
   d658_wall.set_surface_override_material(12,palace_plate)
  elif not active and face==palace_plate:
   d658_wall.set_surface_override_material(12,saved_plate)
 if detail:detail.visible=active
 if storefront:storefront.visible=active
 if phone_sign:
  var current=phone.get_surface_override_material(8)
  if active and current!=phone_sign:
   original_sign=current
   phone.set_surface_override_material(8,phone_sign)
  elif not active and current==phone_sign:
   phone.set_surface_override_material(8,original_sign)

func window_light(x:float,y:float,width:float,height:float,z:float):
 for uv in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]:
  batch.set_normal(PALACE.basis.z)
  batch.set_uv(uv)
  batch.add_vertex(PALACE*Vector3(x+width*(uv.x-.5),y+height*(uv.y-.5),z))

func light(blue,dark):
 if sash:sash.set_shader_parameter("light_state",Vector2(blue,dark))
 if glow:glow.emission_energy_multiplier=.86*blue+.27*dark

func finish(rough,metal):
 var m=StandardMaterial3D.new()
 m.vertex_color_use_as_albedo=true
 m.roughness=rough
 m.metallic=metal
 return m

func begin(m):
 batch=SurfaceTool.new()
 batch.begin(Mesh.PRIMITIVE_TRIANGLES)
 batch.set_material(m)

# Winding is reversed by the mirrored local-to-world basis.
func quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,tint:Color):
 var normal=(b-a).cross(c-a).normalized()
 batch.set_normal(basis.basis*normal)
 batch.set_color(tint)
 for p in [a,b,c,a,c,d]:
  batch.set_uv(Vector2(p.x+p.z,p.y+p.z)*.59)
  batch.add_vertex(basis*p)

# Each tongue keys into the underlying stone. Its four bevels are actual
# surfaces, so the profile remains visible at grazing angles from the road.
func tile(x,y,w,h,back,z,bevel,tint):
 var a=Vector3(x-w*.5,y-h*.5,back)
 var b=Vector3(x+w*.5,y-h*.5,back)
 var c=Vector3(x+w*.5,y+h*.5,back)
 var d=Vector3(x-w*.5,y+h*.5,back)
 var l=Vector3(a.x+bevel,a.y+bevel,z)
 var r=Vector3(b.x-bevel,b.y+bevel,z)
 var t=Vector3(c.x-bevel,c.y-bevel,z)
 var u=Vector3(d.x+bevel,d.y-bevel,z)
 quad(l,r,t,u,tint)
 quad(a,b,r,l,tint*.47)
 quad(b,c,t,r,tint*.85)
 quad(c,d,u,t,tint*1.13)
 quad(d,a,l,u,tint*.85)

# Paired balusters below the balcony. The waist and shoulder are
# separate lathed courses with daylight between adjacent shafts.
func baluster(x:float):
 var profile=[[4.39,.068],[4.438,.067],[4.46,.045],[4.543,.06],[4.625,.032],[4.675,.057],[4.70,.060]]
 for j in 8:
  var a=Vector3(cos(j*PI/4.),0.,sin(j*PI/4.))
  var b=Vector3(cos((j+1)*PI/4.),0.,sin((j+1)*PI/4.))
  for k in range(1,profile.size()):
   var last=profile[k-1]
   var next=profile[k]
   var p=Vector3(x,last[0],.491)
   var q=Vector3(x,next[0],.491)
   quad(p+a*last[1],q+a*next[1],q+b*next[1],p+b*last[1],STONE*(.78+.06*k))

# Front view: Wikimedia Commons, "Pałac Sanguszków w Tarnowie - 1.jpg".
# Check from the tram: Małopolska To Go, kopia-2_placsobieskiego-612x515-1.
# Station, depth, width, thickness, top and colour are estimates from those
# views. The ridge endpoints and front plane below come from D658 surface 7.
const STACKS=[
 [3.04,-8.56,.55,1.08,19.11,.87],
 [10.97,-7.12,1.23,.57,18.99,1.00],
 [16.97,-7.81,.94,.58,19.03,.86],
 [21.79,-7.38,1.56,.69,18.93,.78],
 [30.44,-9.13,1.41,.63,18.54,.81]
]

# Solid returns on the sides facing the approach along the square.
func palace_course(x,z,w,d,lo,hi,tint):
 var a=Vector3(x-w*.5,lo,z+d*.5)
 var b=a+Vector3.RIGHT*w
 var c=b+Vector3.UP*(hi-lo)
 var e=a+Vector3.UP*(hi-lo)
 var r=Vector3.FORWARD*d
 quad(a,b,c,e,tint)
 quad(b,b+r,c+r,c,tint*.89)
 quad(b+r,a+r,e+r,c+r,tint*.76)
 quad(a+r,a,e,e+r,tint*.94)
 quad(e,c,c+r,e+r,tint)
 quad(a+r,b+r,b,a,tint*.55)

# The eastern end stack crosses the ridge, the last stack stands on
# the rear wing. These are local planes from the D658/7 tile survey,
# checked against the actual triangle mesh in plac_ornament.gd.
static func stack_bed(x:float,z:float)->float:
 if z>=-8.929+.02115*(x-.04):return 12.205+.01473*x-.641*z
 if x<7.35:return 23.549-.012*x+.6295*z
 return 25.308-.01692*x+.82591*z

# Tuck a single continuous zinc apron into the roof. The lower edge
# used to end 28 mm away from each corner, with no side returns.
# Pairs of (outset, height above tiles) follow the kick-out, upstand,
# counterflashing and narrow top fold back into the rendered chimney.
const FOLD=[[.172,-.016,.45],[.164,.036,.75],[.043,.051,.98],
 [.026,.072,.85],[.026,.218,.76],[.044,.225,.48],[.043,.252,.92],[-.008,.26,1.08]]

func stack_flashing(spec:Array):
 var corners=[Vector2(-1,1),Vector2(1,1),Vector2(1,-1),Vector2(-1,-1)]
 var zinc=Color(.329,.347,.382)
 for j in 4:
  var left=corners[j]
  var right=corners[(j+1)%4]
  var cuts=ceili((spec[2] if j%2==0 else spec[3])/.107)
  var prev=[]
  for i in range(cuts+1):
   var u=left.lerp(right,float(i)/cuts)
   var row=[]
   for fold in FOLD:
    var x:float=spec[0]+u.x*(spec[2]*.5+fold[0])
    var z:float=spec[1]+u.y*(spec[3]*.5+fold[0])
    row.append(Vector3(x,stack_bed(x,z)+fold[1],z))
   if i>0:
    for k in range(1,row.size()):
     var grain=.956+.044*cos(spec[0]*2.1+j+i*1.3)
     quad(prev[k-1],row[k-1],row[k],prev[k],zinc*FOLD[k][2]*grain)
   prev=row

# Lime render catches soot under the cap, and water stains on the
# short part above the zinc. Use the same stone texture and draw call.
func stack_shaft(spec:Array,base:float,top:float,lime:Color,field:FastNoiseLite):
 var x:float=spec[0]
 var z:float=spec[1]
 var w:float=spec[2]*.5
 var d:float=spec[3]*.5
 var corners=[Vector3(x-w,0.,z+d),Vector3(x+w,0.,z+d),Vector3(x+w,0.,z-d),Vector3(x-w,0.,z-d)]
 for j in 4:
  var left:Vector3=corners[j]
  var right:Vector3=corners[(j+1)%4]
  var normal=(right-left).cross(Vector3.UP).normalized()
  var cuts=ceili(left.distance_to(right)/.126)
  var previous=[]
  for i in range(cuts+1):
   var p=left.lerp(right,float(i)/cuts)
   var low=stack_bed(p.x,p.z)+.247
   var row=[]
   for t in [-1.,.0,.07,.29,.71,.89,.97,1.]:
    p.y=base if t<0. else lerpf(low,top,t)
    var stain=field.get_noise_2d((p.x+p.z)*3.47,p.y*.73)
    var mineral=field.get_noise_2d((p.x-p.z)*4.84,p.y*5.19)
    var wear=.963+.126*stain+.077*mineral
    var soot=1.-.33*smoothstep(top-.19,top,p.y+.061*stain)
    var damp=.66+.34*smoothstep(.0,.11,p.y-low+.041*stain)
    row.append([p,lime*wear*soot*damp])
   if i>0:
    for k in range(1,row.size()):
     batch.set_normal(basis.basis*normal)
     for v in [previous[k-1],row[k-1],row[k],previous[k-1],row[k],previous[k]]:
      batch.set_color(v[1])
      batch.set_uv(Vector2(v[0].x+v[0].z,v[0].y)*.73)
      batch.add_vertex(basis*v[0])
   previous=row
 quad(corners[3]+Vector3.UP*base,corners[2]+Vector3.UP*base,corners[1]+Vector3.UP*base,corners[0]+Vector3.UP*base,lime*.55)

func palace_stacks():
 var field=FastNoiseLite.new()
 field.seed=658
 field.frequency=1.
 field.fractal_octaves=3
 for spec in STACKS:
  var x=spec[0]
  var z=spec[1]
  var w=spec[2]
  var d=spec[3]
  var y=spec[4]
  var lime=Color(.91,.869,.79)*spec[5]
  var slope=12.205+.01473*x-.641*z
  # Carry the shaft below the lowest tile even on the courtyard side.
  stack_shaft(spec,minf(slope-.69,16.56),y-.164,lime,field)
  palace_course(x,z,w+.012,d+.012,y-.168,y-.061,lime*.71)
  palace_course(x,z,w+.087,d+.087,y-.065,y-.024,STONE*.57)
 # Back the three thin photographic finials at the actual mesh peaks.
 for tip in [[2.609,15.018,.57],[18.409,16.987,.71],[35.18,15.264,.62]]:
  var x=tip[0]
  var y=tip[1]
  var w=tip[2]
  palace_course(x,-.104,w,.315,y-1.10,y-.213,STONE)
  palace_course(x,-.104,w+.126,.437,y-.244,y-.14,PALE*.84)
  palace_course(x,-.104,w+.195,.499,y-.156,y-.11,STONE)

# The western return of D658/3 sits 52 cm beyond the decorative
# pediment and 10 cm behind its front face. Follow the actual wedge
# at the valley with a folded apron tucked under the carved edge.
func valley_apron():
 var zinc=Color(.352,.373,.404)
 var a=Vector3(24.133,12.445,.019)
 var b=Vector3(24.723,12.445,.019)
 var c=Vector3(24.723,13.403,.019)
 var d=Vector3(24.133,13.586,.019)
 var back=Vector3.FORWARD*1.387
 quad(a,b,c,d,zinc*.85)
 quad(b,b+back,c+back+Vector3.DOWN*.077,c+Vector3.DOWN*.077,zinc*.73)
 # The folded corner bridges the offset of the projecting cornice.
 var mitre=Vector3(24.111,13.54,.377)
 var toe=Vector3(24.27,13.528,.061)
 var drop=Vector3.DOWN*.106
 quad(mitre+drop,toe+drop,toe,mitre,zinc*.85)
 quad(mitre,toe,toe-Vector3.BACK*.105,mitre-Vector3.BACK*.356,zinc)
 # The small standing seam and drip turn down over the corner.
 palace_course(24.677,.023,.024,.044,12.449,13.412,zinc*.91)
 for x in [24.211,24.45]:
  var h=13.586-(x-24.133)*.31
  palace_course(x,.022,.021,.028,12.449,h,zinc*.81)
 var hem=Vector3(0.,-.077,.0)
 var fold=Vector3.BACK*.045
 quad(d+fold+hem,c+fold+hem,c+fold,d+fold,zinc*.77)
 quad(d+fold,c+fold,c+back,d+back,zinc*1.21)
 quad(c+hem+fold,c+hem+back,c+back,c+fold,zinc*.68)
 quad(d+hem,d+fold+hem,d+fold,d,zinc*.68)
 quad(d+hem,c+hem,c+fold+hem,d+fold+hem,zinc*.51)

func palace_coping():
 valley_apron()
 var zinc=Color(.154,.161,.173)
 for spec in STACKS:
  var x=spec[0]
  var z=spec[1]
  var w=spec[2]
  var d=spec[3]
  var y=spec[4]
  palace_course(x,z,w+.124,d+.124,y-.032,y,zinc*.69)
  stack_flashing(spec)
 # Ridge roll and eaves. Both ends of the gutter stop at the pediment.
 for ends in [[Vector3(.04,17.928,-8.929),Vector3(37.904,17.978,-8.128),.101,Color(.247,.159,.129)],
              [Vector3(.08,12.432,.233),Vector3(13.13,12.432,.233),.083,zinc],
              [Vector3(23.95,12.432,.233),Vector3(37.96,12.432,.233),.083,zinc]]:
  for j in 10:
   var a=j*TAU/10.
   var b=(j+1)*TAU/10.
   var r=Vector3(0.,cos(a),sin(a))*ends[2]
   var s=Vector3(0.,cos(b),sin(b))*ends[2]
   quad(ends[0]+r,ends[0]+s,ends[1]+s,ends[1]+r,ends[3])
 for span in [[.08,13.13],[23.95,37.96]]:
  var count=roundi(span[1]-span[0])
  for j in count:
   var x=lerpf(span[0],span[1],(j+.5)/count)
   palace_course(x,.184,.044,.252,12.326,12.364,IRON)
   palace_course(x,.31,.043,.039,12.342,12.518,zinc*.55)

func facade():
 detailed_stone()
 recessed_bays()
 for centre in [WEST_GATE,EAST_GATE]:d658_gate(centre)
 d658_lantern_reveals()
 # Granite skirt and rustic courses. Stop precisely at the imported cuts.
 # This also hides baked pedestrians in the old photographic plinth.
 for limits in PILLARS:
  var left=limits[0]
  var right=limits[1]
  var x=(left+right)*.5
  var w=right-left
  var central=abs(x-18.49)<5.4
  var front=.153 if central else .092
  tile(x,.542,w,.75,.029,front+.014,.021,STONE*.53)
  tile(x,.914,w,.070,.050,front+.036,.013,PALE*.75)
  # Close the pale joints in the original jamb, behind the bevels.
  if central:
   tile(x,1.7395,w-.004,1.589,.126,.138,.001,STONE*.42)
  for j in 5:
   var variation=.89+.15*abs(sin(x*5.36+j*3.79))
   var tone=STONE*.60 if not central else PALE*.88
   tile(x,1.100+j*.332,w,.332,.043,front,.019,tone*variation)
  if not central:
   for j in 4:
    tile(x,2.76+j*.332,w,.332,.039,front,.018,STONE*.56)
  else:
   tile(x,2.538,w+.055,.087,.085,front+.029,.013,PALE*.98)
 for b in SHOP_BAYS:
  var x=b[0]
  var w=b[1]*2.
  tile(x,(b[2]+.16)*.5,w,b[2]-.16,.026,.098,.018,STONE*.48)
  tile(x,b[2]-.052,w+.015,.091,.022,.148,.014,PALE*.82)
  tile(x,b[3]+.025,w+.15,.085,.011,.142,.017,STONE)
  var split=3.590
  tile(x,(b[3]+split)*.5,w,split-b[3]-.006,.034,.092,.012,STONE*.50)
  tile(x,3.756,w,.332,.034,.092,.012,STONE*.57)
 for row in ARCADE:
  surround(row)
  soffit(row)
 # Rolled bands below existing snow caps. The middle moulding stops
 # short of the capitals rather than running across the pilasters.
 tile(19.,4.196,37.98,.088,.084,.173,.013,STONE)
 for limits in [[.08,13.19],[23.87,37.9]]:
  var x=(limits[0]+limits[1])*.5
  var w=limits[1]-limits[0]
  tile(x,8.535,w,.113,.025,.166,.021,PALE*.77)
  tile(x,8.39,w,.065,.019,.106,.011,STONE)
  tile(x,12.33,w,.133,.067,.201,.015,PALE*.92)
  for j in 34:
   tile(limits[0]+(j+.5)*w/34.,12.20,.156,.132,.032,.126,.012,STONE)
 for x in [15.28,21.65]:
  tile(x,4.384,2.035,.112,.14,.587,.021,STONE)
  tile(x,4.731,2.012,.108,.13,.61,.022,PALE*.82)
  for i in 10:baluster(x+(i-4.5)*.198)
 tile(18.533,12.823,10.64,.125,.339,.447,.016,STONE)
 for j in 33:
  tile(13.292+j*.327,12.906,.154,.080,.365,.442,.010,PALE*.9)
 for bay in [2.412,6.202,9.303,12.256,15.259,18.409,21.757,24.858,28.057,31.306,35.490]:
  var x=bay
  # Both horizontal returns and their snow now share the opening axis.
  if d658_aligned and bay==28.057:x=28.273
  var half_width=.787 if x in [2.412,18.409,35.490] else .738
  for levels in [[5.148,7.602],[9.237,11.236]]:
   var sill=levels[0]
   var crown=levels[1]
   var height=crown-sill-.248
   tile(x,sill-.067,half_width*2.,.087,.13,.212,.013,PALE*.93)
   tile(x,crown-.068,half_width*2.,.09,.12,.193,.013,PALE*.85)
   var pediment=abs(x-18.41)<3.5 and sill<7.
   if not pediment:tile(x,crown+.04,.205,.226,.138,.212,.036,PALE*.86)
   for side in [-1,1]:
    tile(x+side*(half_width-.073),sill+height*.5,.076,height,.09,.151,.018,STONE*.85)

# The three arcade heads below the balcony. In the frontal Commons
# photograph the left opening rises 17 px in 67; the middle one about
# 17 in 65. At x=404 on the left bay the edge is already at y=464,
# reaching y=454 at the crown. A half ellipse fits that tangent.
# Station, clear half span, spring, rise, spandrel limits, old spring.
const ARCADE=[
 [15.257,.926,3.126,.500,12.969,16.804,2.719],
 [18.490,1.068,3.066,.560,16.804,20.149,2.558],
 [21.779,1.040,3.076,.550,20.149,24.294,2.586]]
const BEDS=15
const PARTS=3

func arcade_point(row:Array,angle:float,outset:float,z:float)->Vector3:
 return Vector3(row[0]+(row[1]+outset)*cos(angle),row[2]+(row[3]+outset)*sin(angle),z)

func soffit(row:Array):
 var x=row[0]
 var radius=row[1]
 var spring=row[2]
 var back=-.204 if x<20. else -.17
 var n=BEDS*PARTS
 for i in n:
  var a=PI*i/n
  var b=PI*(i+1)/n
  var p=arcade_point(row,a,.0,.111)
  var q=arcade_point(row,b,.0,.111)
  var tint=STONE*(.605-.19*sin((a+b)*.5))
  var low=Vector3(p.x,p.y,back)
  var high=Vector3(q.x,q.y,back)
  quad(p,q,high,low,tint)
  quad(p,arcade_point(row,a,.049,.156),arcade_point(row,b,.049,.156),q,PALE*.73)
  if x<20.:
   # The back is behind the retained square sashes, but in front of
   # the old photo panel. Never fill the live display glass on the left.
   var foot=Vector3(p.x,spring-.001,back)
   var end=Vector3(q.x,spring-.001,back)
   quad(foot,low,high,end,STONE*.45)
 for d in [-1.,1.]:
  var height=spring-.874
  tile(x+d*(radius+.023),spring-height*.5,.047,height,back,.148,.006,STONE*.75)
  # From the existing impost to the spring, retain the two courses and
  # close the depth behind the stonework beside the carved pendant.
  var station=x+d*(radius+.186)
  tile(station,(2.568+spring)*.5,.312,spring-2.565,.067,.145,.002,SHADOW)
  for level in [[2.568,2.921],[2.921,spring+.002]]:
   tile(station,(level[0]+level[1])*.5,.308,level[1]-level[0]+.001,.135,.17,.007,PALE*(.77+.033*d))

func surround(row:Array):
 # Each radial joint crosses a matching continuous mortar bed.
 for j in BEDS:
  var depth=.211 if j==7 else .168+.008*cos(j*2.7)
  var outer=.455 if j==7 else .342
  var tone=PALE*(.78+.1*cos(j*2.7))
  for k in PARTS:
   var a=PI*(j+(.022 if k==0 else float(k)/PARTS))/BEDS
   var b=PI*(j+(.978 if k==PARTS-1 else float(k+1)/PARTS))/BEDS
   if j==0 and k==0:a=.0
   if j==BEDS-1 and k==PARTS-1:b=PI
   var A=arcade_point(row,a,.038,depth)
   var B=arcade_point(row,a,outer,depth)
   var C=arcade_point(row,b,outer,depth)
   var D=arcade_point(row,b,.038,depth)
   var rear=Vector3.FORWARD*(depth-.060)
   quad(A,B,C,D,tone)
   quad(A,D,D+rear,A+rear,SHADOW)
   quad(C,B,B+rear,C+rear,STONE)
   if k==0:quad(B,A,A+rear,B+rear,STONE)
   if k==PARTS-1:quad(D,C,C+rear,D+rear,STONE)

# DC6D carved limestone, independent of the palace wall and the windows.
# The returns and undercuts of the moulding receive less diffuse sky.
const DC6D_CALCITE=Color(.931,.894,.817)
const DC6D_LIMESTONE=Color(.761,.715,.64)
const DC6D_RECESS=Color(.48,.434,.385)
const DC6D_REED=Color(.608,.561,.489)
const DC6D_LIME="""
shader_type spatial;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 wp;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
float drip(float y,float edge,float scale){
    float d=edge-y;
    return exp(-max(.0,d)/scale)*smoothstep(-.012,.025,d);
}
void fragment(){
    vec2 p=wp.xz-vec2(34.,-9.76);
    float s=dot(p,vec2(.903669,-.428232));
    float z=dot(p,vec2(-.428232,-.903669));
    float y=wp.y;
    vec2 uv=vec2(s+.57*z,y-.74*z);
    float cell=texture(grain,uv*.77).r-.595;
    float grit=texture(grain,uv*2.82).r-.595;
    float wash=texture(grain,uv*vec2(.84,.192)).r-.595;
    float weather=.982+cell*1.56+grit*.84+wash*1.8;
    float edge=1.-smoothstep(.10,.305,z);
    float shelf=.35*drip(y,10.72,.126)+.28*drip(y,11.727,.162)+
                .31*drip(y,15.48,.117)+.32*drip(y,16.297,.213);
    float shade=min(.52,edge*(.161+shelf)+.19*drip(y,10.342,.105));
    // Reduce subpixel contrast on the tiny fillets at a distance.
    // Use projected metres per pixel, so closeups and higher resolution
    // retain the sharper folded profile. Never switch geometry or alpha.
    float pixel=2.*length(wp-CAMERA_POSITION_WORLD)/max(.001,abs(PROJECTION_MATRIX[1][1])*VIEWPORT_SIZE.y);
    float small=smoothstep(.019,.065,pixel);
    float frieze=smoothstep(9.92,10.36,y)*(1.-smoothstep(11.25,11.58,y));
    float soften=small*mix(.18,.56,frieze);
    vec3 limestone=mix(COLOR.rgb,vec3(.55,.53,.502),soften);
    vec3 lime=OUTPUT_IS_SRGB?limestone:limestone*limestone;
    vec3 wall=mat3(VIEW_MATRIX)*vec3(-.428232,0.,-.903669);
    NORMAL=normalize(mix(NORMAL,wall,soften*.49));
    // The highest direct-light return is on the dressed jambs axially
    // above the wall lamp. Extinction is confined to this stone batch.
    vec2 beam=(vec2(s,y)-vec2(10.49,6.37))*vec2(.237,.257);
    float lit=exp(-dot(beam,beam));
    float high=smoothstep(10.69,12.37,y);
    float ledge=1.-smoothstep(.14,.269,z);
    float patina=.925-.143*ledge-.256*lit+.023*high;
    ALBEDO=lime*weather*(1.-shade)*patina;
    ROUGHNESS=clamp(.801+grit*1.1,.68,.94);
    SPECULAR=.24;
    AO=1.-shade;
    AO_LIGHT_AFFECT=.52;
}
"""

# In Your Pocket 5650-800x1024.jpg resolves the two bays next to the
# palace. The right end has a straight cornice and a framed relief.
# The Hotel Gal view confirms three triangular and two segmental caps.
# Coordinates in this reversed basis run from the palace outwards.
func targowa_crown(x:float,arched:bool):
 var span=1.154
 var rise=.316 if arched else .337
 var radius=(span*span+rise*rise)/(2.*rise)
 var steps=24 if arched else 2
 # Sweep a folded section along the two rakes or around the segment.
 # The tympanum is recessed 19 cm behind the projecting lip.
 var profile=[
  [.0,.175,DC6D_REED],[-.125,.175,DC6D_LIMESTONE*.86],
  [-.109,.222,DC6D_RECESS],[-.084,.228,DC6D_CALCITE],
  [-.072,.257,DC6D_LIMESTONE],[-.054,.258,DC6D_RECESS],
  [-.035,.307,DC6D_REED],[-.004,.325,DC6D_CALCITE],
  [.002,.374,DC6D_RECESS],[.052,.374,DC6D_CALCITE],
  [.072,.356,DC6D_LIMESTONE],[.072,-.015,DC6D_LIMESTONE]]
 var prev=[]
 for i in range(steps+1):
  var dx=span*(2.*i/steps-1.)
  var h=rise*(1.-absf(dx)/span)
  if arched:h=sqrt(radius*radius-dx*dx)-radius+rise
  var section=[]
  for j in profile.size():
   var y=10.724 if j==0 else 10.891+h+profile[j][0]
   # Miter the two ends of the hood. A rake continues around the
   # corner as successive returns, not a featureless rectangular block.
   var inset=.0
   if i==0 or i==steps:
    inset=(.374-profile[mini(j,10)][1])*.307*signf(dx)
   section.append(Vector3(x+dx-inset,y,profile[j][1]))
  if i==0 or i==steps:
   for j in range(1,profile.size()-1):
    var a=section[j-1]
    var b=section[j]
    var back_a=Vector3(a.x,a.y,-.015)
    var back_b=Vector3(b.x,b.y,-.015)
    var tint=profile[j][2]*.94
    if i==0:quad(back_a,a,b,back_b,tint)
    else:quad(a,back_a,back_b,b,tint)
  if i>0:
   for j in range(1,profile.size()):
    quad(prev[j-1],section[j-1],section[j],prev[j],profile[j][2])
  prev=section
 tile(x,10.786,2.242,.042,.162,.263,.007,DC6D_CALCITE)

func targowa_panel(x,y,width,height):
 # Recessed centre, backed by an actual canted frame.
 tile(x,y,width,height,.16,.218,.019,DC6D_CALCITE)
 tile(x,y,width-.055,height-.054,.207,.232,.009,DC6D_RECESS)
 tile(x,y,width-.097,height-.095,.224,.24,.009,DC6D_LIMESTONE)

func targowa_bracket(x:float):
 # A console with a narrower tail and a three-step capital.
 tile(x,10.237,.153,.786,.069,.219,.019,DC6D_LIMESTONE)
 tile(x,10.196,.109,.601,.214,.253,.016,DC6D_CALCITE)
 tile(x,10.221,.049,.52,.248,.268,.009,DC6D_REED)
 tile(x,9.94,.131,.091,.164,.278,.018,DC6D_LIMESTONE)
 tile(x,10.548,.175,.16,.168,.298,.019,DC6D_LIMESTONE)
 tile(x,10.633,.237,.073,.14,.335,.009,DC6D_CALCITE)
 for i in 5:
  tile(x,10.024+.085*i,.092,.032,.246,.288,.007,DC6D_LIMESTONE)

func targowa_frieze(x:float,straight:bool):
 # Enclose the old shallow triangular strips on surface 2. Clear the
 # original opening up to y=10.294. The leading face is at z=.179.
 tile(x,10.542,2.246,.44,.009,.179,.008,DC6D_REED)
 tile(x,10.349,1.975,.107,.041,.271,.013,DC6D_CALCITE)
 tile(x,10.421,1.791,.048,.161,.236,.009,DC6D_LIMESTONE)
 targowa_panel(x,10.558,1.153,.219)
 for side in [-1.,1.]:
  var station=x+side*.716
  targowa_panel(station,10.558,.223,.219)
  tile(station,10.558,.078,.078,.229,.264,.021,DC6D_CALCITE)
  targowa_bracket(x+side*.942)
 tile(x,10.682,2.219,.053,.138,.276,.009,DC6D_LIMESTONE)
 for j in 17:
  tile(x+(j-8)*.119,10.737,.077,.075,.178,.259,.006,DC6D_CALCITE*.89)
 tile(x,10.768,2.291,.054,.107,.298,.008,DC6D_CALCITE)
 if straight:
  tile(x,10.826,2.309,.076,.067,.346,.016,DC6D_LIMESTONE)
  tile(x,10.898,2.346,.091,.058,.399,.012,DC6D_CALCITE)
  tile(x,10.956,2.351,.036,.101,.411,.006,DC6D_REED)
  # A shallow swag hangs between the two bosses in the flat panel.
  for j in 13:
   var u=(j-6)/6.
   tile(x+.418*u,10.526+.064*u*u,.083,.045,.233,.267,.011,DC6D_CALCITE)
 else:
  targowa_crown(x,x in [7.350,13.153])

# The Hotel Gal view shows paired consoles straddling each pediment
# below the upper sills. Lower ends now clear even the tallest point of
# a hood. The older DC6D surface 2 only projects as far up as 10.785.
func dc6d_console(x:float):
 # Tapered block with a rounded heel and a short fluted pendant.
 var rows=[
  [11.543,.029,.035,DC6D_RECESS],[11.555,.041,.067,DC6D_LIMESTONE],
  [11.575,.046,.078,DC6D_CALCITE],[11.583,.038,.061,DC6D_REED],
  [11.614,.047,.076,DC6D_LIMESTONE],[11.651,.061,.123,DC6D_LIMESTONE],
  [11.679,.076,.142,DC6D_CALCITE],[11.695,.076,.133,DC6D_REED],
  [11.717,.096,.167,DC6D_LIMESTONE],[11.735,.096,.167,DC6D_CALCITE]]
 var previous=[]
 for line in rows:
  var y=line[0]
  var w=line[1]
  var z=line[2]
  var edge=[Vector3(x-w,y,-.007),Vector3(x-w,y,z-.012),Vector3(x-w+.011,y,z),
   Vector3(x+w-.011,y,z),Vector3(x+w,y,z-.012),Vector3(x+w,y,-.007)]
  for j in 5:
   if previous:quad(previous[j],previous[j+1],edge[j+1],edge[j],line[3])
  if not previous:quad(edge[0],edge[5],edge[3],edge[2],DC6D_REED)
  previous=edge
 for offset in [-.026,.0,.026]:
  tile(x+offset,11.653,.023,.068,.061,.141,.005,DC6D_CALCITE*.89)
 tile(x,11.734,.21,.036,-.006,.194,.006,DC6D_CALCITE)

func dc6d_stringcourse():
 # Split the stone into a lower bead, recessed drip, fascia and drip cap.
 # The undercut returns behind the render (z=.004), including at the ends.
 tile(8.792,11.736,17.576,.046,-.016,.136,.009,DC6D_LIMESTONE)
 tile(8.792,11.764,17.57,.026,-.013,.157,.005,DC6D_REED)
 tile(8.792,11.799,17.582,.065,-.012,.194,.009,DC6D_CALCITE*.94)
 tile(8.792,11.837,17.584,.033,-.015,.219,.006,DC6D_CALCITE)
 tile(8.792,11.861,17.581,.023,-.013,.223,.004,DC6D_REED)

func targowa():
 tile(8.792,16.267,17.572,.105,.056,.179,.014,DC6D_CALCITE)
 tile(8.792,16.045,17.572,.076,.085,.162,.015,DC6D_LIMESTONE)
 tile(8.792,16.302,17.579,.121,.133,.281,.018,DC6D_CALCITE*.95)
 tile(8.792,16.191,17.576,.048,.095,.224,.011,DC6D_LIMESTONE)
 tile(8.792,15.797,17.564,.048,.004,.119,.009,DC6D_LIMESTONE)
 dc6d_stringcourse()
 for i in 64:
  tile((i+.5)*17.584/64.,16.12,.148,.154,.068,.207,.013,DC6D_CALCITE*.86)
 for x in [1.811,4.537,7.350,10.322,13.153,15.808]:
  targowa_frieze(x,x==1.811)
  for side in [-1.,1.]:dc6d_console(x+side*.755)
  for y in [7.082,12.197]:
   tile(x,y-.054,2.022,.075,.132,.238,.012,DC6D_CALCITE)
   tile(x,y-.136,1.91,.083,.013,.158,.014,DC6D_REED)
   tile(x,y-.188,1.843,.037,.021,.131,.007,DC6D_LIMESTONE)
   for side in [-1.,1.]:
    # The return runs down to the oak frame outside the clear glass.
    tile(x+.934*side,y+1.609,.148,3.213,.066,.15,.014,DC6D_LIMESTONE)
    tile(x+.864*side,y+1.607,.054,3.194,-.127,.187,.007,DC6D_CALCITE)
    tile(x+.95*side,y+1.615,.035,3.187,.137,.174,.008,DC6D_REED)
    tile(x+.993*side,y+1.608,.045,3.214,.023,.163,.007,DC6D_CALCITE*.92)
    tile(x+.932*side,y+.147,.176,.177,.072,.191,.011,DC6D_LIMESTONE)
   if y>11.:
    tile(x,y+3.263,2.051,.109,.048,.215,.013,DC6D_CALCITE)
    tile(x,y+3.344,2.119,.052,.044,.244,.009,DC6D_LIMESTONE)

# Course ends follow the inner face of the stepped soffit. The original
# handle tips sit at -.119 and the transom of the shop is at -.148. This
# wall is in front of both, with a clear rectangle around the live room.
func bay_width(radius:float,spring:float,y:float,span:float):
 var rise=maxf(0.,y-spring)
 return span*sqrt(maxf(.0001,1.-rise*rise/(radius*radius)))

func ashlar_band(x,r,spring,lo,hi,gap,z,tone,span):
 var samples=[lo,lo+.012]
 if hi>spring:
  var a=asin(clampf((lo+.012-spring)/r,0.,1.))
  var b=asin(clampf((hi-.012-spring)/r,0.,1.))
  var n=maxi(1,ceili(18.*(b-a)))
  for j in range(1,n):samples.append(spring+r*sin(lerpf(a,b,float(j)/n)))
 samples.append(hi-.012)
 samples.append(hi)
 for d in [-1.,1.]:
  var previous:Vector3
  var edge:Vector3
  for j in samples.size():
   var y=samples[j]
   var margin=j==0 or j==samples.size()-1
   var face=z-.022 if margin else z
   var a=Vector3(x+gap*d,y,face)
   var b=Vector3(x+bay_width(r,spring,y,span)*d,y,face)
   if j>0:
    var tint=tone*(.56 if j==1 else (1.09 if margin else 1.))
    if d>0.:quad(previous,edge,b,a,tint)
    else:quad(edge,previous,a,b,tint)
    if gap>0.:
     var behind=Vector3(x+gap*d,previous.y,-.201)
     var upper=Vector3(x+gap*d,y,-.201)
     if d>0.:quad(previous,a,upper,behind,tone*.62)
     else:quad(a,previous,behind,upper,tone*.62)
   previous=a
   edge=b

func recessed_bays():
 for spec in ARCADE:
  var x=spec[0]
  var atm=x<16.
  # Lower courses match the surrounding piers. The last course crosses
  # the whole opening above the rectangular lintel, below the keystone.
  for j in range(-2 if atm else 0,8):
   var base=.934+.332*j
   var top=base+.332 if j<7 else spec[2]+spec[3]+.015
   var opening=(.344 if atm else .564) if j<7 else 0.
   var variation=cos(x*3.1+j*2.7)
   var tone=Color(.581,.564,.539)*(.92+.079*variation)
   ashlar_band(x,spec[3]+.016,spec[2],base,top,opening,-.087+.005*variation,tone,spec[1]+.016)
  if atm:
   tile(x,.336,1.932,.352,-.197,.115,.016,STONE*.55)
   tile(x,.505,.854,.094,-.198,.138,.011,STONE*.77)
  else:
   # Close the seat all the way from the front drip to the back wall.
   var width=2.18 if x<20. else 2.15
   # Leave a recessed joint either side of the centre sill. The real
   # bed overlaps the adjacent pier behind its bevel by 15 mm, so the
   # light archive plaster does not show through at oblique angles.
   var bed=2.242 if x<20. else 2.183
   tile(x,.562,bed,.803,.028,.132,.003,STONE*.38)
   tile(x,.538,width,.759,-.201,.161,.017,STONE*.52)
   tile(x,.908,width+.015,.101,-.199,.186,.011,PALE*.84)
   tile(x,.957,width-.039,.049,-.197,.121,.005,STONE*.82)
   tile(x,.994,1.299,.097,-.203,.049,.012,PALE*.86)
  tile(x,3.283,.823 if atm else 1.262,.065,-.145,-.038,.009,STONE*1.03)

func joinery():
 # Keep the existing in-room parallax. Only the thin wooden stiles,
 # transom and brass bead stand forward of these panes at depth -.213.
 for b in SHOP_BAYS:
  var height=b[3]-b[2]
  var x=b[0]
  tile(x,b[2]+height*.687,b[1]*2.,.041,-.21,-.135,.006,OAK)
  tile(x,b[2]+height*.5,.033,height,-.209,-.146,.006,OAK)
  tile(x,b[2]+height*.687+.028,b[1]*2.,.012,-.19,-.138,.004,BRASS)
 # Preserve the left shop's live room and align with arch.gd's existing
 # 2.323 m oak transom and the two stiles below it. The outer arch and
 # the high side rails now sit behind the masonry.
 var shop=21.779
 for d in [-1.,1.]:
  tile(shop+.554*d,2.143,.085,2.268,-.188,-.055,.009,Color(.52,.46,.39))
  tile(shop+.508*d,2.143,.018,2.253,-.168,-.082,.004,OAK)
  tile(shop+.34*d,1.684,.048,1.282,-.159,-.074,.007,Color(.48,.412,.348))
 for y in [1.029,2.323,3.256]:
  tile(shop,y,1.158,.081,-.184,-.052,.008,Color(.52,.46,.39))
  tile(shop,y-.028,1.143,.012,-.066,-.046,.003,BRASS*.59)
 var x=18.49
 tile(x,1.832,1.168,1.613,-.218,-.117,.009,Color(.068,.102,.164))
 tile(x,2.938,1.166,.659,-.21,-.117,.009,Color(.091,.123,.16))
 for sign_x in [-1.,1.]:
  tile(x+sign_x*.55,2.159,.078,2.284,-.115,-.063,.01,STONE)
  tile(x+sign_x*.262,1.793,.442,1.384,-.116,-.099,.003,Color(.046,.070,.105))
 tile(x,2.593,1.155,.079,-.112,-.055,.009,PALE*.81)
 tile(x,1.821,.052,1.52,-.109,-.061,.007,STONE)
 tile(x,3.291,1.201,.055,-.112,-.049,.011,STONE)
 # Beads, hinges and two discrete brass latches at hand height.
 for side in [-1.,1.]:
  tile(x+side*.494,1.793,.021,1.419,-.091,-.073,.003,PALE*.79)
  tile(x+side*.056,1.632,.023,.129,-.09,-.03,.004,BRASS)
  for y in [1.209,2.396]:
   tile(x+side*.521,y,.036,.088,-.078,-.048,.005,IRON)
 for y in [1.078,2.512,2.646,3.251]:
  tile(x,y,1.026,.03,-.106,-.074,.005,STONE)
 # The adjacent machine remains in its existing recessed opening.
 tile(15.255,1.393,.706,1.705,-.217,-.187,.023,IRON)
 tile(15.255,1.524,.598,1.151,-.189,-.144,.023,Color(.12,.040,.032))
 tile(15.255,1.576,.395,.306,-.146,-.125,.017,Color(.051,.082,.110))
 # The display sits behind its dark raised surround. The card slot, soft
 # keys and instruction card share the metal pass with the keypad.
 tile(15.255,1.576,.349,.209,-.128,-.113,.009,Color(.039,.162,.241))
 tile(15.255,1.965,.609,.162,-.153,-.086,.014,Color(.071,.018,.016))
 tile(15.255,1.809,.586,.086,-.152,-.112,.009,IRON)
 tile(15.394,1.813,.204,.043,-.119,-.082,.008,Color(.24,.265,.285))
 tile(15.394,1.813,.177,.019,-.084,-.070,.003,IRON)
 tile(15.12,1.809,.161,.048,-.116,-.081,.006,Color(.318,.35,.317))
 tile(15.12,1.812,.133,.019,-.082,-.071,.003,IRON)
 for d in [-1.,1.]:
  for j in 4:
   tile(15.255+d*.231,1.484+j*.059,.063,.029,-.148,-.098,.004,Color(.298,.327,.343))
 tile(15.255,.842,.554,.298,-.195,-.139,.017,Color(.111,.117,.127))
 tile(15.255,.857,.349,.103,-.147,-.093,.011,IRON)
 tile(15.255,.875,.289,.016,-.097,-.082,.004,Color(.207,.211,.218))
 tile(15.255,1.274,.432,.183,-.143,-.088,.022,IRON)
 tile(15.255,1.077,.324,.055,-.142,-.111,.010,IRON)
 tile(15.255,2.362,.708,.111,-.202,-.154,.019,OAK)
 tile(15.255,2.837,.708,.819,-.216,-.181,.026,IRON)
 tile(15.255,2.837,.593,.632,-.18,-.147,.021,Color(.085,.108,.13))
 # A steel edge and a recessed keypad under the screen.
 for d in [-1.,1.]:
  tile(15.255+d*.333,1.435,.033,1.615,-.168,-.112,.006,Color(.31,.36,.38))
 tile(15.255,1.274,.375,.145,-.101,-.071,.009,Color(.25,.28,.31))
 for col in 4:
  for row in 3:
   var key=Color(.43,.48,.52) if col<3 else Color(.43,.24+.12*row,.13)
   tile(15.133+.078*col,1.237+.038*row,.057,.024,-.072,-.054,.003,key)
 tile(15.255,1.043,.356,.049,-.129,-.072,.009,Color(.27,.29,.31))
 tile(15.255,1.055,.292,.012,-.072,-.062,.003,IRON)

# Small backlit lettering on the machine, in the existing emissive pass.
# The city basis runs from right to left when viewed from the square.
func machine_lights():
 var glyphs={
  "B":[[0,0,0,6,3,6,4,5,4,4,3,3,0,3],[3,3,4,2,4,1,3,0,0,0]],
  "A":[[0,0,2,6,4,0],[1,2,3,2]],
  "N":[[0,0,0,6,4,0,4,6]],
  "K":[[0,0,0,6],[0,2,4,6],[1,3,4,0]],
  "O":[[0,1,0,5,1,6,3,6,4,5,4,1,3,0,1,0,0,1]],
  "M":[[0,0,0,6,2,3,4,6,4,0]],
  "T":[[0,6,4,6],[2,6,2,0]]
 }
 var index=0
 for letter in "BANKOMAT":
  for line in glyphs[letter]:
   for i in range(2,line.size(),2):
    var p=Vector3(15.524-.070*index-.012*line[i-2],1.921+.014*line[i-1],-.078)
    var q=Vector3(15.524-.070*index-.012*line[i],1.921+.014*line[i+1],-.078)
    var along=(q-p).normalized()
    var n=Vector3.BACK.cross(along)*.006
    p-=along*.003
    q+=along*.003
    quad(p-n,q-n,q+n,p+n,PALE)
  index+=1
 # Card diagram, short menu bars and a narrow light above the reader.
 tile(15.12,1.839,.157,.009,-.109,-.079,.002,PALE)
 tile(15.255,1.655,.296,.009,-.118,-.103,.002,PALE)
 for j in 3:
  tile(15.197-.007*j,1.602-.035*j,.119-.014*j,.008,-.118,-.104,.001,PALE)
 for d in [-1.,1.]:
  tile(15.346,1.574+.033*d,.092,.008,-.118,-.103,.001,PALE)
  tile(15.346+.044*d,1.574,.008,.069,-.118,-.104,.001,PALE)
 tile(15.346,1.586,.089,.009,-.118,-.101,.001,PALE)

# DB survey: jambs and projection of the pilasters from surfaces 8 and 9.
# The profiles and scrollwork are estimated from the frontal view.
func moulded_band(cx:float,cy:float,radius:float,width:float,depth:float,start:float,end:float):
 var segments=ceili(24.*(end-start)/PI)
 var centre=Vector3(cx,cy,depth)
 for j in segments:
  var u=lerpf(start,end,j/float(segments))
  var v=lerpf(start,end,(j+1)/float(segments))
  var s=Vector3(cos(u),sin(u),0.)
  var t=Vector3(cos(v),sin(v),0.)
  var back=Vector3.FORWARD*.059
  var a=centre+s*(radius-width*.5)
  var b=centre+s*(radius+width*.5)
  var c=centre+t*(radius+width*.5)
  var d=centre+t*(radius-width*.5)
  quad(a,b,c,d,PALE*.87)
  quad(a+back,a,d,d+back,STONE*.64)
  quad(b,b+back,c+back,c,STONE*(.93+.18*sin(u)))

# Curved leaves have twisted faces. Each of the two triangular cuts
# needs its own normal, unlike a flat ashlar face.
func carved_face(a:Vector3,b:Vector3,c:Vector3,d:Vector3,tint:Color):
 batch.set_color(tint)
 for tri in [[a,b,c],[a,c,d]]:
  var normal=(tri[1]-tri[0]).cross(tri[2]-tri[0]).normalized()
  batch.set_normal(basis.basis*normal)
  for p in tri:
   batch.set_uv(Vector2(p.x+p.z,p.y+p.z)*.59)
   batch.add_vertex(basis*p)

func petal(x,y,angle,h,w,z):
 var axis=Vector3(cos(angle),sin(angle),0.)
 var across=Vector3(-axis.y,axis.x,0.)
 var p=Vector3(x,y,z)
 var mid=p+axis*h*.6
 var tip=p+axis*h
 var left=mid+across*w
 var right=mid-across*w
 var crest=mid+Vector3.BACK*(w*.78)
 # A narrow base and rounded tip. Each leaf catches light on one edge.
 carved_face(p+across*w*.12,p,crest,left,STONE*.9)
 carved_face(left,crest,tip,tip+across*w*.24,PALE*.9)
 carved_face(p,p-across*w*.12,right,crest,PALE*.74)
 carved_face(crest,right,tip-across*w*.24,tip,STONE*1.12)

# Paired scrolls and a small central cartouche within the recessed lunette.
# Keep clear space above the ornament, as on the Sanguszko Palace facade.
func palace_scroll(x:float,sign_x:float):
 var p=Vector3(x+sign_x*.277,7.88,.124)
 var inner:Vector3
 var outer:Vector3
 for k in 21:
  var a=k*TAU/18.-PI*.5
  var r=.145-.0055*k
  var axis=Vector3(cos(a)*sign_x,sin(a),0.)
  var tip=p+axis*(r+.018)
  var foot=p+axis*(r-.018)
  if k:
   if sign_x>0.:
    quad(inner,outer,tip,foot,PALE*.87)
    quad(outer,outer-Vector3.BACK*.037,tip-Vector3.BACK*.037,tip,STONE)
   else:
    quad(outer,inner,foot,tip,PALE*.87)
    quad(tip,tip-Vector3.BACK*.037,outer-Vector3.BACK*.037,outer,STONE)
  inner=foot
  outer=tip
 tile(x+sign_x*.194,7.728,.196,.041,.086,.128,.008,STONE*1.12)
 tile(x+sign_x*.425,7.753,.226,.041,.086,.118,.008,PALE*.82)
 petal(x+sign_x*.384,7.763,PI*.5-sign_x*.765,.164,.035,.117)
 petal(x+sign_x*.111,7.779,PI*.5-sign_x*.234,.203,.026,.128)

func palace_lunette(x:float):
 # The back is a dark, shallow segment above the existing stone lintel.
 for i in 28:
  var u=.662*(i/14.-1.)
  var v=.662*((i+1)/14.-1.)
  var a=Vector3(x+u,7.622,.089)
  var b=Vector3(x+v,7.622,.089)
  var c=Vector3(x+v,7.496+sqrt(.685*.685-v*v),.089)
  var d=Vector3(x+u,7.496+sqrt(.685*.685-u*u),.089)
  quad(a,b,c,d,SHADOW*.79)
 moulded_band(x,7.496,.855,.103,.201,.102,PI-.102)
 moulded_band(x,7.496,.772,.056,.171,.112,PI-.112)
 moulded_band(x,7.496,.702,.046,.183,.141,PI-.141)
 for side in [-1.,1.]:palace_scroll(x,side)
 tile(x,7.862,.188,.207,.086,.137,.031,STONE)
 tile(x,7.888,.124,.129,.125,.154,.021,PALE*.73)
 tile(x,7.985,.223,.060,.094,.153,.009,PALE*.86)
 tile(x,8.048,.084,.085,.089,.133,.022,STONE*1.12)
 tile(x,7.690,.136,.047,.099,.149,.007,PALE*.74)
 tile(x,8.332,.138,.294,.141,.233,.021,PALE*.87)

func detailed_stone():
 # The narrow rusticated strips at both end bays change width by course.
 for x in [4.802,33.228]:
  for j in 10:
   var y=1.107+j*.323
   tile(x,y,.766 if j%2==0 else .663,.32,.067,.175,.017,PALE*(.77+.07*cos(j*2.7)))
  for j in 12:
   tile(x,4.52+j*.329,.475 if j%2 else .521,.327,.005,.089,.012,PALE*.77)
 # Raked mouldings and central medallion over the two outside windows.
 for x in [2.412,35.49]:
  for sign_x in [-1,1]:
   var a=Vector3(x,8.205,.213)
   var b=a+Vector3(sign_x*1.13,-.473,0)
   var rise=Vector3.UP*.096
   var back=Vector3.FORWARD*.139
   if sign_x<0:
    var temp=a
    a=b
    b=temp
   quad(a,b,b+rise,a+rise,PALE*.89)
   quad(a+rise,b+rise,b+rise+back,a+rise+back,PALE)
   quad(a+back,b+back,b,a,STONE*.61)
   tile(x+sign_x*.642,7.26,.158,.487,.117,.198,.018,PALE*.76)
  moulded_band(x,7.967,.246,.061,.266,0.,TAU)
  for i in 10:petal(x,7.967,i*TAU/10.,.192,.042,.142)
 # Three lunettes directly above the balcony and balustrades.
 for x in [15.259,18.409,21.757]:
  palace_lunette(x)
 # The four full-height capitals have projecting abaci and carved leaves.
 for x in [13.685,16.740,20.080,23.53]:
  for row in [[6.524,.083,.792,.319],[6.701,.169,.863,.356],[6.828,.086,.937,.413],[11.643,.077,.736,.315],[11.956,.118,.872,.369],[12.046,.058,.976,.414]]:
   tile(x,row[0],row[2],row[1],.148,row[3],.019,PALE*.79)
  for level in [6.377,11.672]:
   for k in 5:petal(x+.105*(k-2),level,PI*.5-.24*(k-2),.255+.021*cos(k*2.),.061,.288)
 # Shallow, chipped even courses read in silhouette from the sidewalk.
 for x in [7.749,10.784,26.451,29.683]:
  tile(x,10.194,.953,1.628,.009,.061,.034,STONE*.98)
  tile(x,11.024,.466,.175,.007,.072,.022,STONE*1.14)
  for d in [-1,1]:
   tile(x+.577*d,10.293,.061,2.025,.004,.046,.008,PALE*.73)

# D658. Four carved brackets below the balcony. The palace photo fixes
# silhouette, tiers, pairs of folded leaves and the hanging lower pendant.
# Return depths are estimates, not measurements from a side elevation.
const D658_CORBEL="""
shader_type spatial;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 wp;
void vertex(){ wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment(){
    vec2 p=wp.xz-vec2(-.5,6.17);
    float s=dot(p,vec2(.908136,-.418674));
    float z=dot(p,vec2(-.418674,-.908136));
    float y=wp.y;
    float x=min(min(abs(s-13.628),abs(s-16.804)),min(abs(s-20.149),abs(s-23.58)));
    vec2 uv=vec2(s+.62*z,y-.69*z);
    float pore=texture(grain,uv*3.1).r-.595;
    float stain=texture(grain,uv*vec2(1.48,.54)).r-.595;
    float graininess=texture(grain,uv*.91).r-.595;
    float width=.109+.133*smoothstep(2.81,3.06,y)+.13*smoothstep(3.54,4.03,y);
    float wall=1.-smoothstep(.119,.203,z);
    float pocket=(1.-smoothstep(width-.03,width+.105,x))*smoothstep(2.58,2.77,y);
    float rim=exp(-abs(4.151-y)*6.7);
    float side=exp(-abs(3.607-y)*11.)*(1.-smoothstep(.207,.385,x));
    float gap=abs(fract((y-2.921)/.332+.5)-.5)*.332;
    float aa=max(.002,fwidth(y)*.65);
    float joint=(1.-smoothstep(.0,.009+aa,gap))*.009/(.009+aa);
    // Shadow follows the three outer arrises. Continue down the straight
    // jamb at each spring rather than painting the old semicircle.
    float arch=min(length(vec2(s-15.257,max(y-3.126,0.))/vec2(1.268,.842)),
                   min(length(vec2(s-18.49,max(y-3.066,0.))/vec2(1.410,.902)),
                       length(vec2(s-21.779,max(y-3.076,0.))/vec2(1.382,.892))))-1.;
    arch*=.97;
    float border=1.-smoothstep(-.012,.094,arch);
    float shade=clamp(wall*(.34*pocket+.29*rim+.47*joint+.22*border)+.13*side+.06*rim,.0,.58);
    float patina=.984+pore*1.04+stain*1.48+graininess*1.56;
    float pixel=2.*length(wp-CAMERA_POSITION_WORLD)/max(.001,abs(PROJECTION_MATRIX[1][1])*VIEWPORT_SIZE.y);
    float faraway=smoothstep(.016,.047,pixel);
    vec3 surface=mix(COLOR.rgb,vec3(.439,.441,.462),faraway*.38);
    vec3 face=mat3(VIEW_MATRIX)*vec3(-.418674,0.,-.908136);
    NORMAL=normalize(mix(NORMAL,face,faraway*.26));
    ALBEDO=(OUTPUT_IS_SRGB?surface:surface*surface)*patina*(1.-shade);
    ROUGHNESS=clamp(.827+1.1*pore,.7,.95);
    SPECULAR=.21;
    AO=1.-shade;
    AO_LIGHT_AFFECT=.49;
}
"""
const D658_LIME=Color(.478,.489,.523)

# Front plus two returns on the sloping stone block. The back is buried
# in the spandrel. Each row gives height, half-width and front projection.
func d658_profile(x:float,rows:Array):
 var edge=[]
 for r in rows:
  var y=r[0]
  var w=r[1]
  var z=r[2]
  var next=[Vector3(x-w,y,.079),Vector3(x-w,y,z-.016),Vector3(x-w+.017,y,z),Vector3(x+w-.017,y,z),Vector3(x+w,y,z-.016),Vector3(x+w,y,.079)]
  if edge:
   for j in 5:
    quad(edge[j],edge[j+1],next[j+1],next[j],D658_LIME*r[3]*(.81 if j==0 or j==4 else 1.))
  edge=next

# A tapering, curled acanthus lobe. Cross-sections cut a narrow vein
# between two broad ridges. Both outer edges return into the block.
func d658_leaf(x:float,side:float,rows:Array,tone:float):
 var shape=[]
 var cuts=[-1.,-.74,-.32,0.,.32,.74,1.]
 var rise=[0.,.66,1.,.79,1.,.66,0.]
 for r in rows:
  var next=[]
  for j in cuts.size():
   var offset=side*r[0]+r[2]*cuts[j]
   var depth=r[3]+rise[j]*r[4]
   # Outer lobes extend beyond the sloping bracket. Return the free
   # margin to the spandrel itself, including the curled tips.
   if absf(offset)>.188 and (j==0 or j==6 or r[2]<.016):
    depth=.093
   next.append(Vector3(x+offset,r[1],depth))
  shape.append(next)
 # The lobe is rounded along its length but has an incised vein. Average
 # the tangents within each longitudinal facet, never across that cut.
 for j in 6:
  var shade=[.71,.982,.845,.845,.982,.71][j]
  batch.set_color(D658_LIME*tone*shade)
  var normals=[]
  for k in shape.size():
   var first=shape[maxi(k-1,0)]
   var last=shape[mini(k+1,shape.size()-1)]
   var across=shape[k][j+1]-shape[k][j]
   normals.append([basis.basis*(last[j]-first[j]).cross(across).normalized(),basis.basis*(last[j+1]-first[j+1]).cross(across).normalized()])
   if k==0:continue
   for v in [0,2,3,0,3,1]:
    var n=k-1+(v>>1)
    var p=shape[n][j+(v&1)]
    batch.set_normal(normals[n][v&1])
    batch.set_uv(Vector2(p.x+p.z,p.y+p.z)*.59)
    batch.add_vertex(basis*p)

func d658_bracket(x:float):
 # From the drop below the collar to the shadowed courses under the balcony.
 d658_profile(x,[
  [2.615,.053,.106,1.],[2.708,.118,.165,.67],[2.965,.135,.191,.84],
  [2.986,.209,.231,.56],[3.069,.233,.236,.84],[3.096,.196,.20,.99],
  [3.305,.216,.224,.68],[3.539,.255,.292,.76],[3.582,.269,.318,.75],
  [3.602,.281,.365,.60],[3.644,.288,.372,1.07],[3.659,.283,.347,.97],
  [3.786,.304,.366,.93],[3.90,.338,.406,1.04],[3.947,.368,.431,.74],
  [3.979,.381,.461,.64],[4.023,.387,.469,.98],[4.034,.374,.442,1.08],
  [4.081,.392,.464,.88],[4.115,.422,.504,.68],[4.16,.428,.511,1.06]])
 tile(x,4.163,.873,.063,.071,.524,.014,D658_LIME*1.08)
 tile(x,3.027,.503,.046,.128,.267,.008,D658_LIME)
 for side in [-1.,1.]:
  for j in 3:
   var y=3.114+j*.124
   var z=.187+j*.025
   d658_leaf(x,side,[
    [.046,y+.192,.044,z-.041,.049],
    [.077,y+.155,.085,z-.051,.129],
    [.14,y+.102,.094,z-.069,.151],
    [.185,y+.057,.069,z-.075,.147],
    [.213,y+.022,.044,z-.091,.11],
    [.222,y,.013,z-.11,.016]],.986+j*.054)
  # Smaller leaves drop below the bottom moulding.
  d658_leaf(x,side,[
   [.061,3.018,.051,.157,.047],[.074,2.944,.06,.134,.116],
   [.107,2.823,.063,.111,.139],[.141,2.785,.046,.097,.119],
   [.154,2.742,.011,.078,.031]],1.07)
 # The centre curls out in front of the side lobes.
 d658_leaf(x,0.,[
  [0.,3.621,.082,.241,.086],[0.,3.544,.073,.245,.144],
  [0.,3.397,.062,.214,.14],[0.,3.22,.061,.163,.161],
  [0.,3.147,.085,.19,.172],[0.,3.103,.069,.189,.142],
  [0.,3.074,.039,.181,.045]],1.09)
 d658_leaf(x,0.,[
  [0.,3.015,.057,.154,.104],[0.,2.846,.056,.136,.146],
  [0.,2.731,.09,.13,.159],[0.,2.674,.071,.12,.128],
  [0.,2.622,.014,.101,.01]],1.11)

# The underside of the curved balcony was open to the cornice behind it.
# Follow all 22 facets of the existing lower lip instead of fitting a
# separate arc, so even a grazing view stays closed at both spring ends.
func balcony_underside():
 var to_bay=PALACE.affine_inverse()*d658_wall.global_transform
 var lip=[]
 for point in d658_before.surface_get_arrays(9)[Mesh.ARRAY_VERTEX]:
  var p=to_bay*point
  if p.x<17.12 or p.x>19.60 or absf(p.y-4.0625)>.001 or p.z<.11:continue
  lip.append(p)
 lip.sort_custom(func(a,b):return a.x<b.x)
 for i in range(1,lip.size()):
  var left=lip[i-1]
  var right=lip[i]
  if right.x-left.x<.0005:continue
  var a=Vector3(left.x,left.y,.085)
  var b=Vector3(right.x,right.y,.085)
  quad(a,b,right,left,D658_LIME*.53)

func d658_spandrels():
 balcony_underside()
 for row in ARCADE:
  var x=row[0]
  var spring=row[2]
  var radius=row[1]+.219
  var n=BEDS*PARTS
  for i in n:
   var a=PI*i/n
   var b=PI*(i+1)/n
   quad(arcade_point(row,a,.043,.144),arcade_point(row,a,.336,.144),
    arcade_point(row,b,.336,.144),arcade_point(row,b,.043,.144),D658_LIME*.53)
  for bounds in [[row[4],x-radius],[x+radius,row[5]]]:
   var left=Vector3(bounds[0],2.568,.111)
   var right=Vector3(bounds[1],2.568,.111)
   var up=Vector3.UP*(spring-2.568)
   quad(left,right,right+up,left+up,D658_LIME*.88)
  var previous=Vector3(row[4],spring,.111)
  var top=Vector3(previous.x,4.166,.111)
  for i in range(n+2):
   var low=arcade_point(row,PI*(1.-float(i)/n),.219,.111) if i<=n else Vector3(row[5],spring,.111)
   var high=Vector3(low.x,top.y,.111)
   quad(previous,low,high,top,D658_LIME*.88)
   previous=low
   top=high
  if x==18.49:continue
  # The two exposed outer keystones have paired fluted registers.
  for level in [3.795,3.966]:
   tile(x,level,.211,.148,.182,.234,.011,D658_LIME*.77)
   for j in [-1,0,1]:
    tile(x+j*.062,level,.041,.131,.219,.258,.009,D658_LIME*1.06)
   tile(x,level-.079,.239,.038,.203,.278,.007,D658_LIME)
 for x in [13.628,16.804,20.149,23.58]:
  d658_bracket(x)


# The western gate (left in the frontal Commons view, "Pałac Sanguszków
# w Tarnowie - 1.jpg") has a segmental head. The measured rise is about
# 8 pixels across a 64-pixel clear span. Keep the surveyed jamb stations,
# depth and threshold. The walk conceals the door below about y=.75.
const WEST_GATE=35.5055
const EAST_GATE=2.4385
const GATE_HALF=1.191
const GATE_RISE=.298
const GATE_SPRING=3.010
const GATE_RADIUS=(GATE_HALF*GATE_HALF+GATE_RISE*GATE_RISE)/(2.*GATE_RISE)
const GATE_TOP=GATE_SPRING+GATE_RISE
const GATE_COURSES=11

# u runs from -1 to 1; stone joints radiate from a centre well below the
# spring line. Extension follows the radius, not the vertical direction.
func gate_point(centre:float,u:float,z:float,extension:float=.0)->Vector3:
 var a=u*2.*atan(GATE_RISE/GATE_HALF)
 var r=GATE_RADIUS+extension
 return Vector3(centre+r*sin(a),GATE_TOP-GATE_RADIUS+r*cos(a),z)

func gate_head(centre:float,u:float,z:float,y:float)->Vector3:
 var a=u*2.*atan(GATE_RISE/GATE_HALF)
 return Vector3(centre+(y-GATE_TOP+GATE_RADIUS)*tan(a),y,z)

func d658_gate(centre:float):
 var grey=Color(.465,.468,.482)
 # Continue the alternating corner blocks to the parcel boundary.
 var east=centre==EAST_GATE
 var corner=.015 if east else 37.985
 var turn=1. if east else -1.
 tile(corner+turn*.471,2.131,.949,4.075,.044,.107,.008,grey*.58)
 for j in 10:
  var width=.768 if j%2==0 else .646
  tile(corner+turn*width*.5,1.107+j*.323,width,.32,.076,.172,.016,PALE*(.736+.06*cos(2.7*j)))
 tile(centre+turn*1.845,4.032,.663,.241,.043,.115,.011,grey*.85)
 if east:
  # Lower grade by Krakowska. Tie the dressed sill at .268 into a
  # return under both jambs so there is no daylight under the threshold.
  tile(2.07,.037,4.133,.347,-.126,.138,.008,STONE*.45)
  tile(centre,.229,2.442,.086,-.113,.318,.007,STONE*.69)
  tile(centre,.367,2.453,.209,-.119,.173,.006,STONE*.56)
  tile(centre,.486,2.445,.061,-.119,.183,.006,STONE*.73)
  tile(.45,.568,.902,.723,.049,.153,.009,grey*.84)
  tile(.45,.914,.902,.069,.065,.187,.008,PALE*.67)
 tile(centre,4.093,3.493,.151,.044,.154,.009,grey*.91)
 # A continuous joint bed behind the radial blocks, including the two
 # shoulders up to the adjacent courses. Its front clears the old .135 m
 # plaster and returns all the way to the oak leaf at -.143 m.
 var n=4*GATE_COURSES
 for i in n:
  var a=2.*i/n-1.
  var b=2.*(i+1)/n-1.
  var l=gate_point(centre,a,.144)
  var r=gate_point(centre,b,.144)
  quad(l,r,Vector3(r.x,4.043,.144),Vector3(l.x,4.043,.144),grey*.45)
  var rear=Vector3.FORWARD*.323
  quad(r,l,l+rear,r+rear,grey*.58)
  quad(l,r,gate_point(centre,b,.165,.029),gate_point(centre,a,.165,.029),grey*.93)
 for side in [-1.,1.]:
  var width=.438 if east and side<0. else .525
  var station=centre+(1.194+width*.5)*side
  tile(centre+1.467*side,3.522,.552,1.043,.043,.143,.002,grey*.56)
  tile(station,1.637,width+.001,2.78,.015,.142,.004,grey*.49)
  for j in range(-2 if east else 0,7):
   var h=.320
   tile(station,.772+(j+.5)*h,width,h+.002,.124,.179,.008,grey*(1.+.065*cos(j*2.3)))
  tile(station,2.993,width+.014,.053,.054,.184,.007,grey*1.14)
  tile(centre+1.207*side,1.64,.036,2.766,-.183,.154,.003,grey*.81)
 # Bevelled voussoirs. Each has four segments across its underside,
 # a vertical return at each joint and a narrow shadow against the bed.
 for j in GATE_COURSES:
  var start=2.*j/GATE_COURSES-1.+.004
  var end=2.*(j+1)/GATE_COURSES-1.-.004
  var key=j==5
  var depth=.221 if key else .183+.005*cos(j*3.)
  var top=4.064 if key else 4.008
  var tone=grey*(1.17 if key else .99+.093*cos(j*2.813))
  for k in 4:
   var a=lerpf(start,end,k*.25)
   var b=lerpf(start,end,(k+1)*.25)
   var A=gate_point(centre,a,depth,.021)
   var B=gate_point(centre,b,depth,.021)
   var C=gate_head(centre,b,depth,top)
   var D=gate_head(centre,a,depth,top)
   var rear=Vector3.FORWARD*(depth-.121)
   quad(A,B,C,D,tone)
   quad(B,A,A+rear,B+rear,tone*.67)
   quad(D,C,C+rear,D+rear,tone*.97)
   if k==0:quad(A,D,D+rear,A+rear,tone*.62)
   if k==3:quad(C,B,B+rear,C+rear,tone*.62)
 # Seat the fan into the upper jamb courses without a void between
 # the outer wedge and the edge of the adjoining masonry.
 for side in [-1.,1.]:
  for k in 3:
   var y0=3.016+k*.333
   var y1=y0+.325
   var l=gate_head(centre,side,.174,y0)
   var u=gate_head(centre,side,.174,y1)
   var jamb=centre+side*1.745
   var p=Vector3(jamb,y0,l.z)
   var q=Vector3(jamb,y1,l.z)
   if side>0:quad(l,p,q,u,grey*.87)
   else:quad(p,l,u,q,grey*.87)

# A continuous raised oak field, cut into slightly curved vertical
# strips. The perimeter slopes to the panel, the recessed moulding
# reduces the sky along the edges. No overlay or extra material pass.
func gate_field(cx:float,y:float,h:float,wood:Color):
 var seed=cx*4.29+y*.86
 var knots=[-.5,-.478,-.407,-.339,-.273,-.199,-.163,-.142,-.068,.011,.078,.099,.149,.206,.257,.337,.419,.478,.5]
 var levels=[-.5,-.473,-.393,-.22,.025,.201,.364,.473,.5]
 var previous=[]
 for j in levels.size():
  var row=[]
  for k in knots.size():
   var dx=knots[k]
   var dy=levels[j]
   var free_edge=minf(.5-absf(dx),.5-absf(dy))
   var crown=smoothstep(.0,.021,free_edge)
   var wave=.004*sin(dy*9.+seed+dx*3.)+.005*cos(dy*4.+dx*5.+seed)
   var z=-.115+.014*crown
   var p=Vector3(cx+.769*dx+crown*wave,y+h*dy,z)
   var light=(.93+.126*sin(k*2.7+seed)+.053*cos(k+dy*5.))*(.69+.38*smoothstep(.0,.13,free_edge))
   row.append([p,wood*light])
  if j>0:
   for k in range(1,row.size()):
    var a=previous[k-1]
    var b=previous[k]
    var c=row[k]
    var d=row[k-1]
    batch.set_normal(basis.basis*(b[0]-a[0]).cross(c[0]-a[0]).normalized())
    for item in [a,b,c,a,c,d]:
     batch.set_color(item[1])
     batch.set_uv(Vector2(item[0].x,item[0].y))
     batch.add_vertex(basis*item[0])
  previous=row

func d658_oak(centre:float):
 # Double oak leaf in the existing recess. Square rails, inset panels
 # and a shallow fan beneath the curved head are based on the visible
 # proportions of the two end doors; the fine mouldings are estimates.
 var wood=Color(.213,.147,.111)
 tile(centre,1.792,2.412,3.06,-.198,-.143,.007,wood)
 for j in 44:
  var a=j/22.-1.
  var b=(j+1)/22.-1.
  quad(gate_point(centre,a,-.117,-.085),gate_point(centre,b,-.117,-.085),
   gate_point(centre,b,-.117,-.006),gate_point(centre,a,-.117,-.006),wood*1.35)
  quad(gate_point(centre,a,-.106,-.092),gate_point(centre,b,-.106,-.092),
   gate_point(centre,b,-.106,-.076),gate_point(centre,a,-.106,-.076),wood*1.59)
 for k in range(-5,6):
  var top=gate_point(centre,k/6.,-.13,-.09)
  var height=top.y-2.902
  tile(top.x,2.902+height*.5,.014,height,-.147,-.129,.003,wood*.58)
 tile(centre,1.742,.074,2.956,-.166,-.089,.007,wood*1.42)
 tile(centre,1.743,.017,2.946,-.094,-.078,.003,wood*1.82)
 for side in [-1.,1.]:
  var x=centre+side*.595
  tile(x+side*.53,1.84,.084,2.11,-.157,-.102,.008,wood*1.22)
  if centre==EAST_GATE:
   tile(x,.666,.969,.253,-.154,-.128,.014,wood*1.41)
   tile(x,.666,.882,.165,-.136,-.114,.016,wood*.93)
  for row in [[1.124,.421],[1.943,1.069],[2.671,.243]]:
   tile(x,row[0],.963,row[1],-.153,-.130,.017,wood*1.7)
   tile(x,row[0],.903,row[1]-.061,-.14,-.125,.009,wood*.64)
   tile(x,row[0],.849,row[1]-.113,-.13,-.112,.022,wood*1.28)
   if row[1]>.40:gate_field(x,row[0],row[1]-.185,wood*1.22)
   else:tile(x,row[0],.769,row[1]-.185,-.119,-.107,.008,wood*1.06)
  for y in [.852,1.372,2.512,2.875]:
   tile(x,y,1.121,.072,-.157,-.099,.008,wood*1.46)
   tile(x,y+.024,1.11,.013,-.106,-.089,.003,wood*1.72)
 # Keep the existing handle station and brass escutcheon.
 var handle_y=1.384 if centre==EAST_GATE else 1.27
 tile(centre-.7315,handle_y,.064,.235,-.138,-.098,.006,BRASS*.48)
 tile(centre-.7315,handle_y+.04,.037,.091,-.106,-.065,.009,BRASS)
 tile(centre-.69,handle_y+.04,.116,.027,-.077,-.048,.006,BRASS*1.55)
 if centre==EAST_GATE:
  # D658 surface 12 is the original enamel sign. Fit its steel back
  # and two stand-offs to the stone without touching the lettering.
  tile(.626,3.218,1.11,.29,.198,.221,.004,IRON)
  for station in [.198,1.035]:tile(station,3.218,.06,.181,.106,.206,.003,IRON)

# The archived semicircle included a bright return in both portal_stone41
# and cut reveal. Fit these layers to a slightly higher, shallow intrados
# behind the new bed. Keep every UV, index, lower threshold and collider.
func d658_fit_gate(fitted:Dictionary,to_bay:Transform3D):
 if d658_before.get_surface_count()<14:return
 var from_bay=to_bay.affine_inverse()
 var sign=d658_before.surface_get_arrays(12)
 var plate=sign[Mesh.ARRAY_VERTEX]
 for i in plate.size():
  var p=to_bay*plate[i]
  if p.x<.07 or p.x>1.53 or absf(p.z-.465)>.003:continue
  # Keep the square plate on the pier, clear of the arch itself.
  p.x=.626+.76*(p.x-.8)
  p.y=3.218+.76*(p.y-3.218)
  p.z=.225
  plate[i]=from_bay*p
 sign[Mesh.ARRAY_VERTEX]=plate
 fitted[12]=sign
 for surface in [0,1,3,6,13]:
  var data=d658_before.surface_get_arrays(surface)
  var vertices=data[Mesh.ARRAY_VERTEX]
  for i in vertices.size():
   var p=to_bay*vertices[i]
   if (surface==1 or surface==13) and p.x>14.1 and p.x<23.1 and p.z>=-.211 and p.z<.136:
    # Fit only the imported semicircle and its cut return. Keep both
    # closed wall panels and the shop's live room UVs and heights.
    for row in ARCADE:
     if absf(p.x-row[0])>row[1]+.185:continue
     if p.y<row[6]-.003 or p.y>row[6]+row[1]+.19:continue
     p.y=row[2]+(p.y-row[6])*row[3]/row[1]
     vertices[i]=from_bay*p
     break
    continue
   var east=absf(p.x-EAST_GATE)<1.37
   if not east and absf(p.x-WEST_GATE)>1.37:continue
   if p.z<-.241 or p.z>.14:continue
   # Two arch centres differ in height by 318 mm in the source.
   var old=p.y-(.318 if east else .0)
   if surface==1 or surface==13:
    if old<1.866 or old>3.218:continue
   elif absf(old-3.088)>.002:continue
   p.y=GATE_TOP+.062+(old-3.088)*.25
   vertices[i]=from_bay*p
  data[Mesh.ARRAY_VERTEX]=vertices
  fitted[surface]=data

# Surfaces 8 and 9 include the front faces and the matching side returns.
# On this one axis the right jamb had been set 216 mm
# off centre, and the opposite one sat over the glass. Keep all other
# vertices, UV addresses and active surface overrides untouched.
func d658_fit_window(world):
 d658_wall=world.get_node("City/Pałac Sanguszków D658")
 d658_before=d658_wall.mesh
 if d658_before.get_surface_count()<10:return
 var to_bay=PALACE.affine_inverse()*d658_wall.global_transform
 var from_bay=to_bay.affine_inverse()
 var fitted_surfaces={}
 for surface_index in [8,9]:
  var data=d658_before.surface_get_arrays(surface_index)
  var vertices=data[Mesh.ARRAY_VERTEX]
  var count=0
  for i in vertices.size():
   var p=to_bay*vertices[i]
   if p.x<27.3 or p.x>28.81 or p.y<4.96 or p.y>11.25:continue
   # Move the 27.319 m end as well. Leaving it at the old position
   # gave a 265 mm projection on one side and 49 mm on the other.
   var belongs=false
   for edge in [27.319,27.368,27.566,28.55,28.747,28.796]:
    if absf(p.x-edge)<.003:
     belongs=true
     break
   if not belongs:continue
   p.x+=.216
   vertices[i]=from_bay*p
   count+=1
  if count==0:return
  data[Mesh.ARRAY_VERTEX]=vertices
  fitted_surfaces[surface_index]=data
 d658_fit_gate(fitted_surfaces,to_bay)
 var replacement=ArrayMesh.new()
 for i in d658_before.get_surface_count():
  var arrays=fitted_surfaces[i] if i in fitted_surfaces else d658_before.surface_get_arrays(i)
  replacement.add_surface_from_arrays(d658_before.surface_get_primitive_type(i),arrays)
  replacement.surface_set_material(i,d658_before.surface_get_material(i))
  replacement.surface_set_name(i,d658_before.surface_get_name(i))
 d658_aligned=replacement

func d658_lantern_reveals():
 if not d658_aligned:return
 var cream=Color(.719,.693,.681)
 for row in [[5.146,5.273,7.034,7.377,.418],[9.235,9.333,10.747,11.012,.38]]:
  var sill=row[0]
  var lower=row[1]
  var upper=row[2]
  var lintel=row[3]
  var inner=row[4]
  var mid=(sill+lintel)*.5
  for side in [-1.,1.]:
   tile(28.273+side*.525,mid,.103,lintel-sill,.014,.134,.012,cream)
   var a=Vector3(28.273+side*.491,sill,.117)
   var b=Vector3(28.273+side*inner,sill,.016)
   var up=Vector3.UP*(lintel-sill)
   if side>0.:quad(b,a,a+up,b+up,cream*.79)
   else:quad(a,b,b+up,a+up,cream*.79)
  tile(28.273,(lower+sill)*.5,.98,lower-sill,.015,.089,.009,cream*.91)
  tile(28.273,(upper+lintel)*.5,.98,lintel-upper,.015,.086,.011,cream*.82)
  tile(28.273,upper+.039,.976,.078,.073,.133,.008,cream*.94)

# Krakowska 2 shares the party wall at x=0 with D658. Its imported
# plaster ends at (-.142,.485). Return it behind the downpipe to
# the masonry at z=.033, without extending into the pavement.
func krakowska_return():
 var render=Color(.864,.592,.478)
 var granite=Color(.445,.382,.364)
 var recess=Color(.223,.195,.184)
 tile(-.073,2.13,.14,4.76,-.04,.061,.003,recess)
 # Solid backing to the sheet of render. The front stops inside
 # the existing plaster so it cannot make a second coplanar face.
 tile(-.209,2.126,.164,4.764,-.036,.479,.004,render*.93)
 tile(-.142,2.097,.03,4.498,.435,.486,.003,render)
 tile(-.222,.063,.20,.469,-.034,.519,.006,granite)
 tile(-.221,.31,.20,.033,.046,.528,.004,granite*1.14)
 # Return the pale string course past the plaster at x=-.127.
 tile(-.215,4.218,.228,.088,.034,.552,.004,Color(.935,.798,.638))
