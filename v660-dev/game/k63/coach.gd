extends RefCounted

# Carriage datum measured against the imported embedded rails and roof.
const FRAME=Transform3D(Basis(Vector3(.89801,0,-.43996),Vector3.UP,Vector3(.43996,0,.89801)),Vector3(27.983,0,-18.802))
const DARK=Color(.037,.013,.008,.28)
const WOOD=Color(.181,.045,.011,.28)
const GOLD=Color(.74,.401,.126,.78)
const BRONZE=Color(.367,.151,.049,.76)
const IRON=Color(.034,.039,.043,.68)
const STEEL=Color(.132,.129,.124,.68)
const LIGHT=Color(1.,.425,.078,1.)
# Alpha identifies turned brass and opal on the shared moulding batch.
const SPUN=Color(.57,.254,.067,.83)
const MILK=Color(.94,.666,.366,.95)
const CREAM=Color(.85,.68,.43,.25)
const PAINT=Color(.6,.015,.025,.21)
const MARK=Color(.97,.805,.441,.31)
# Hotel Gal entrance view: the black corner feet project past the two
# rails. Set back the track from the cab face (4.65) by an estimated .75 m.
const RAIL_END=3.90
# Viewed from the square, the public entrance is on the right, at -X.
# The other leaf and both street-side leaves have no public staircase.
const DOOR=-3.302
const BOX_SHIFT=1.80
const POST_Z=2.24
const TRIM=13
var furniture:MeshInstance3D
var furniture_before:Mesh
var furniture_after:ArrayMesh
var barriers:CollisionShape3D
var collision_before:ConcavePolygonShape3D
var collision_after:ConcavePolygonShape3D
var solids=PackedVector3Array()
const SIDES=[-1.,1.]
var paving:MeshInstance3D
var border_before:Material
var border:ShaderMaterial
var tram:MeshInstance3D
var detail:MeshInstance3D
var surfaces=[]
var trims:ShaderMaterial
var shades:ShaderMaterial
var cafe_before:Mesh
var cafe_after:ArrayMesh
var porcelain:ShaderMaterial
var cafe:MeshInstance3D
var enabled=false
var last=-1.
var imported:Mesh
var rebuilt:ArrayMesh
var builders={}
var counts={}
var frame=Transform3D.IDENTITY
var menu:MeshInstance3D
var snow:MeshInstance3D
var drift=SurfaceTool.new()
var points=0

func finish(layer:float):
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://citylife/coach.gdshader")
 mat.set_shader_parameter("layer",layer)
 return mat

func setup(world,square_view=null,loader=null):
 if is_instance_valid(detail):return
 tram=world.get_node("City/Cafe Tramwaj")
 imported=tram.mesh
 paving=world.get_node("City/Tram apron and square paving")
 var limestone=paving.get_active_material(2)
 border=ShaderMaterial.new()
 border.shader=preload("res://citylife/limestone.gdshader")
 border.set_shader_parameter("tint",limestone.albedo_color)
 border.set_shader_parameter("limestone",limestone.albedo_texture)
 border.set_shader_parameter("base_roughness",limestone.roughness)
 cafe=world.get_node_or_null("K63/TW_Cafe_Tables")
 porcelain=finish(12)
 shades=finish(6)
 trims=finish(5)
 var glazing=ShaderMaterial.new()
 glazing.shader=preload("res://citylife/glazing.gdshader")
 if square_view:glazing.set_shader_parameter("square_view",square_view)
 drift.begin(Mesh.PRIMITIVE_TRIANGLES)
 for entry in [[2,0],[3,1],[4,-1],[5,7],[7,2],[8,5],[9,3],[10,3],[11,8],[12,9],[TRIM,5]]:
  var i=entry[0]
  var builder=SurfaceTool.new()
  builder.begin(Mesh.PRIMITIVE_TRIANGLES)
  builders[i]=builder
  counts[i]=0
  if i!=TRIM:surfaces.append([i,null,glazing if i==4 else finish(entry[1])])
 # The imported rail head is the original steel profile. Keep the
 # rolled surface separate from the cast frame and the timber blocks.
 surfaces.append([0,null,finish(11)])
 for side in SIDES:
  if loader and loader.budget_spent():await loader.stage(33,"Tramwaj na placu Sobieskiego")
  frame=Transform3D(Basis(Vector3.UP,0. if side>0. else PI),Vector3(0,0,1.04*side))
  flank()
  frame=Transform3D(Basis(Vector3.UP,side*PI*.5),Vector3(4.65*side,0,0))
  cab(1.09,true)
  for across in SIDES:
   var out=Vector3(.495*side,0,.59*across).normalized()
   frame=Transform3D(Basis(Vector3.UP.cross(out),Vector3.UP,out),Vector3(4.355*side,0,.7925*across))
   cab(Vector2(.495,.59).length(),false)
 frame=Transform3D.IDENTITY
 if loader and loader.budget_spent():await loader.stage(33,"Podwozie tramwaju")
 running_gear()
 entrance()
 if loader and loader.budget_spent():await loader.stage(33,"Otoczenie tramwaju")
 arrange_square(world)
 if loader and loader.budget_spent():await loader.stage(33,"Wnętrze kawiarni")
 lantern()
 ceiling()
 blind()
 service()
 # Preserve the index contract of the seasonal roof, glazing and paint
 # passes. Keep the original rail profile, roof meshes and trolley bow.
 rebuilt=ArrayMesh.new()
 var to_model=tram.global_transform.affine_inverse()*FRAME.orthonormalized()
 for i in imported.get_surface_count():
  if loader and loader.budget_spent():await loader.stage(33,"Wnętrze kawiarni")
  var a:Array
  if i in [0,1,6]:
   a=imported.surface_get_arrays(i)
   if i==0:
    # Shorten the actual rail heads as well as the separate webs. Work
    # in the car's frame and keep the comparison mesh unmodified.
    var rail:PackedVector3Array=to_model.affine_inverse()*a[Mesh.ARRAY_VERTEX]
    for k in rail.size():rail[k].x=clampf(rail[k].x,-RAIL_END,RAIL_END)
    a[Mesh.ARRAY_VERTEX]=to_model*rail
   if i==1:
    var indices=PackedInt32Array()
    var v:PackedVector3Array=tram.global_transform*a[Mesh.ARRAY_VERTEX]
    var ids:PackedInt32Array=a[Mesh.ARRAY_INDEX]
    for j in range(0,ids.size(),3):
     if v[ids[j]].y>4.0:
      indices.append(ids[j])
      indices.append(ids[j+1])
      indices.append(ids[j+2])
    a[Mesh.ARRAY_INDEX]=indices
  else:
   a=builders[i].commit_to_arrays()
   a[Mesh.ARRAY_VERTEX]=to_model*a[Mesh.ARRAY_VERTEX]
   var normals:PackedVector3Array=a[Mesh.ARRAY_NORMAL]
   var normal_matrix=to_model.basis.inverse().transposed()
   for k in normals.size():normals[k]=(normal_matrix*normals[k]).normalized()
   a[Mesh.ARRAY_NORMAL]=normals
  rebuilt.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
  rebuilt.surface_set_material(i,imported.surface_get_material(i))
 detail=MeshInstance3D.new()
 detail.name="TW_Coach_Mouldings"
 builders[TRIM].set_material(trims)
 detail.mesh=builders[TRIM].commit()
 builders.clear()
 counts.clear()
 detail.transform=FRAME.orthonormalized()
 detail.hide()
 world.get_node("K63").add_child(detail)
 var powder=finish(10.)
 drift.set_material(powder)
 snow=MeshInstance3D.new()
 snow.name="TW_Coach_Snow"
 snow.mesh=drift.commit()
 detail.add_child(snow)
 menu=preload("res://k63/chalk.gd").build()
 if menu:
  menu.position=Vector3.RIGHT*(DOOR+.454)
  detail.add_child(menu)
 drift=null

func enable(active:bool):
 enabled=active
 last=-1.
 var old_border=paving.get_surface_override_material(2)
 if active and old_border!=border:
  border_before=old_border
  paving.set_surface_override_material(2,border)
 elif not active and old_border==border:
  paving.set_surface_override_material(2,border_before)
 # Switching profiles must restore the original planter, collider and all
 # seasonal material overrides on the shared street mesh.
 var seating=furniture_after if active else furniture_before
 if furniture.mesh!=seating:
  var saved=[]
  for i in furniture.mesh.get_surface_count():saved.append(furniture.get_surface_override_material(i))
  furniture.mesh=seating
  for i in saved.size():furniture.set_surface_override_material(i,saved[i])
 var shape=collision_after if active else collision_before
 if barriers.shape!=shape:barriers.shape=shape
 detail.visible=active
 snow.visible=active and tram.get_active_material(6).next_pass!=null
 if is_instance_valid(cafe):
  var service_target=cafe_after if active else cafe_before
  if cafe.mesh!=service_target:cafe.mesh=service_target
 var target=rebuilt if active else imported
 if tram.mesh!=target:
  var overrides=[]
  for i in tram.mesh.get_surface_count():overrides.append(tram.get_surface_override_material(i))
  tram.mesh=target
  for i in overrides.size():tram.set_surface_override_material(i,overrides[i])
 for e in surfaces:
  var former=tram.get_surface_override_material(e[0])
  if active and former!=e[2]:
   e[1]=former
   tram.set_surface_override_material(e[0],e[2])
  elif not active and former==e[2]:
   tram.set_surface_override_material(e[0],e[1])

func light(blue,dark):
 if not enabled:return
 var energy=maxf(blue,smoothstep(.03,.70,dark))
 if energy==last:return
 last=energy
 if menu:menu.get_active_material(0).set_shader_parameter("lamps",energy)
 trims.set_shader_parameter("evening",energy)
 shades.set_shader_parameter("evening",energy)
 porcelain.set_shader_parameter("evening",energy)
 for e in surfaces:e[2].set_shader_parameter("evening",energy)

# Every wall uses local X along its sill, +Z out to the street.
func skin(width):
 bar(0,2.164,-.028,width+.018,.984,.067,PAINT,2)
 bar(0,3.825,-.023,width+.022,.218,.078,CREAM,5)
 bar(0,3.926,.026,width+.036,.055,.069,DARK)
 bar(0,3.965,.017,width+.047,.054,.084,IRON)
 bar(0,3.999,.009,width+.042,.035,.09,STEEL)
 bar(0,3.723,.022,width+.017,.032,.048,WOOD,7)
 bar(0,2.658,.014,width+.023,.058,.068,DARK)
 bar(0,2.647,.05,width+.029,.013,.012,GOLD,3)
 bar(0,1.59,-.008,width+.037,.168,.135,IRON)
 bar(0,1.664,.052,width+.04,.018,.024,STEEL)
 bar(0,1.52,.058,width+.041,.019,.016,IRON)

func pane(x,width,door=false):
 # One glass sheet per opening, with separate inner and outer beads.
 var d=.006 if door else -.024
 var h=.903 if door else .982
 var y=2.69+h*.5
 var post=.065 if door else .043
 var glass=QuadMesh.new()
 glass.size=Vector2(width-.026,h+.013)
 append(glass,Vector3(x,y,d-.009),Color.WHITE,Basis.IDENTITY,4)
 for s in SIDES:
  var u=x+s*(width-post)*.5
  bar(u,y,d,post,h+.067,.102,DARK)
  bar(u,y,d+.046,post*.81,h+.053,.04,WOOD,7)
  bar(u-s*post*.38,y,d+.066,.009,h+.031,.009,BRONZE)
  bar(u,y,d-.059,post*.8,h+.07,.018,WOOD,7)
  var v=y+s*h*.5
  bar(x,v,d,width,.06,.10,DARK)
  bar(x,v,d+.044,width-.023,.039,.045,WOOD,7)
  bar(x,v-s*.021,d+.062,width-.036,.008,.013,BRONZE)
  bar(x,v,d-.058,width,.033,.019,WOOD,7)
 bar(x,2.691,d+.05,width,.023,.08,WOOD,7)
 bar(x,2.704,d+.081,width,.01,.024,GOLD,3)
 # A narrow broken drift lies between the warm pane and the brass drip.
 if width>.55 and not door:sill_snow(x,width-.114,d+.038)

func lining(x,y,w,h,z):
 # Narrow ochre coach lines with clipped corners.
 var r=.048
 for s in SIDES:
  bar(x,y+s*h*.5,z,w-r*2.,.009,.005,BRONZE,3)
  bar(x+s*w*.5,y,z,.009,h-r*2.,.005,BRONZE,3)
  for t in SIDES:
   beam(Vector3(x+s*w*.5,y+t*(h*.5-r),z),Vector3(x+s*(w*.5-r),y+t*h*.5,z),.0045,BRONZE,3)

func flank():
 skin(8.12)
 for s in SIDES:
  pane(s*1.365,2.26)
  pane(s*2.675,.328)
  pane(s*3.302,.82,true)
  pane(s*3.896,.319)
  for x in [.178,2.51,2.864,3.733,4.049]:
   var w=.117 if x==.178 else .066
   bar(x*s,3.196,.01,w,1.043,.118,WOOD,7)
   bar(x*s,3.197,.072,w-.023,1.03,.012,CREAM,5)
  # Entrance leaves sit forward of the waist. Hinges wrap the stiles.
  bar(3.30*s,3.662,.017,.842,.105,.112,WOOD,7)
  bar(3.30*s,3.662,.076,.766,.063,.017,CREAM,5)
  bar(3.30*s,2.167,.033,.811,.873,.057,PAINT,2)
  lining(3.30*s,2.17,.738,.79,.064)
  bar(3.30*s,1.716,.045,.86,.059,.11,BRONZE)
  bar(3.30*s,1.759,.084,.815,.013,.038,GOLD)
  for x in [2.866,3.737]:
   bar(s*x,2.183,.041,.045,1.028,.084,DARK)
   bar(s*x,2.185,.084,.021,1.026,.018,BRONZE)
  for y in [1.894,2.425,3.41]:
   disc(Vector3(s*3.752,y,.092),.017,.088,BRONZE)
   for t in SIDES:disc(Vector3(s*3.752,y+t*.032,.092),.019,.008,GOLD)
  for y in [2.353,2.578]:
   disc(Vector3(2.954*s,y,.102),.023,.085,BRONZE,PI*.5)
  disc(Vector3(2.954*s,2.465,.143),.015,.247,GOLD)
  for x in [2.824,3.789]:
   for y in [2.837,3.514]:disc(Vector3(x*s,y,.115),.018,.083,STEEL,PI*.5)
   disc(Vector3(x*s,3.175,.154),.014,.697,IRON)
  bar(.49*s,2.163,.015,.041,.94,.037,Color(.25,.01,.012,.21),2)
  lining(1.672*s,2.357,2.258,.475,.009)
  lining(1.672*s,1.895,2.258,.297,.009)
  lining(3.905*s,2.17,.245,.856,.009)
  bar(4.056*s,2.184,.006,.04,.993,.051,WOOD,7)
 bar(0,3.198,-.016,.303,1.064,.108,WOOD,7)
 bar(0,3.198,.041,.219,1.027,.023,CREAM,5)
 bar(0,2.074,.023,5.697,.057,.044,Color(.26,.008,.01,.21),2)
 bar(0,2.082,.05,5.693,.011,.018,BRONZE,3)
 bar(0,1.718,.012,5.706,.019,.025,BRONZE,3)
 lining(0,2.357,.869,.475,.009)
 lining(0,1.895,.869,.297,.009)
 crest()
 numeral(1.893,.211)

func cab(width,front):
 skin(width)
 pane(0,width)
 for s in SIDES:
  bar((width*.5-.012)*s,3.203,-.001,.062,1.099,.116,WOOD,7)
  bar((width*.5-.012)*s,2.168,.003,.026,1.002,.044,Color(.298,.01,.013,.21),2)
  # Seat the rear 3 mm of each brass rivet in its own substrate.
  # The lower stile ends at 25 mm, the tall post at 57 mm and
  # the painted roof fascia at 16 mm. All six cab faces share it.
  for y in [1.825,2.514,2.842,3.575,3.82]:
   var seat=.025 if y<2.6 else (.057 if y<3.75 else .016)
   disc(Vector3((width*.5-.012)*s,y,seat+.0015),.01,.009,BRONZE,PI*.5,8)
 lining(0,2.157,width-.111,.863,.011)
 if not front:return
 numeral(2.407,.227)
 # Stepped lamp bucket, painted collar, retaining bezel and ribbed lens.
 for ring in [[.184,.038,.057,IRON],[.169,.106,.106,PAINT],[.167,.168,.029,IRON],[.146,.186,.018,STEEL],[.137,.196,.012,IRON]]:
  disc(Vector3(0,2.079,ring[1]),ring[0],ring[2],ring[3],PI*.5,32,2 if ring[3]==PAINT else TRIM)
 disc(Vector3(0,2.079,.202),.127,.012,Color.WHITE,PI*.5,32,11)
 sill_snow(0.,.216,.1,2.24,.058)
 for i in 8:
  var a=TAU*i/8.
  disc(Vector3(.155*cos(a),2.079+.155*sin(a),.187),.007,.012,STEEL,PI*.5,8)

# Raised enamel crest with Tarnów's crescent and six-pointed star.
func crest():
 var outline=[Vector2(0,.945),Vector2(.734,1),Vector2(.819,.751),Vector2(.724,.625),Vector2(.874,-.142),Vector2(.862,-.386),Vector2(.73,-.598),Vector2(.543,-.744),Vector2(.181,-.893),Vector2(0,-1)]
 for i in range(8,0,-1):outline.append(outline[i]*Vector2(-1,1))
 for row in [[.20,.016,Color(.008,.015,.038)],[.194,.019,GOLD],[.184,.022,Color(.014,.136,.488)]]:
  badge(outline,2.361,row[0],row[1],row[2],9)
 var star=[]
 var moon=[]
 for i in 12:
  var a=TAU*i/12.
  star.append(Vector2(sin(a),cos(a))*(1. if i%2==0 else .474))
 for i in 21:
  var a=lerpf(-1.72,1.72,i*.05)
  moon.append(Vector2(sin(a),.18-cos(a)))
 for i in 21:
  var a=lerpf(1.38,-1.38,i*.05)
  moon.append(Vector2(sin(a),.51-cos(a)))
 badge(star,2.412,.088,.026,GOLD,9)
 badge(moon,2.309,.108,.026,GOLD,9)

func numeral(y,h):
 var seven=[]
 for v in [Vector2(-.329,.485),Vector2(-.26,.485),Vector2(-.24,.41),Vector2(.24,.41),Vector2(.254,.485),Vector2(.334,.485),Vector2(.334,.266),Vector2(.189,.047),Vector2(.104,-.172),Vector2(.092,-.46),Vector2(.042,-.497),Vector2(-.087,-.497),Vector2(-.136,-.452),Vector2(-.132,-.29),Vector2(-.067,-.134),Vector2(.127,.127),Vector2(.172,.232),Vector2(-.177,.232),Vector2(-.237,.093),Vector2(-.329,.093)]:
  seven.append(v)
 badge(seven,y-.008,h,.018,Color(.135,.037,.011),10)
 badge(seven,y,h,.021,MARK,10)

func badge(shape,y,scale,z,color,id):
 var b:SurfaceTool=builders[id]
 var ids=Geometry2D.triangulate_polygon(PackedVector2Array(shape))
 for v in shape:
  b.set_normal(frame.basis.z)
  b.set_color(color)
  b.add_vertex(frame*Vector3(v.x*scale,y+v.y*scale,z))
 for k in ids:b.add_index(counts[id]+k)
 counts[id]+=shape.size()

func running_gear():
 # Both driving axles bear on the original tram rails. Leave air visible
 # between the side frames, springs and the wheel webs.
 # A narrow return beneath the existing black bumper. Leave clear air
 # below the cantilever at each end, as in both street photographs.
 for end in SIDES:
  bar(end*4.538,1.54,0,.172,.078,1.073,IRON)
  bar(end*4.077,1.55,0,.193,.094,1.787,IRON)
  disc(Vector3(end*4.524,1.484,0),.046,.048,IRON)
  for side in SIDES:
   beam(Vector3(end*4.58,1.549,.503*side),Vector3(end*4.034,1.549,.97*side),.045,IRON)
   bar(end*4.284,1.559,side*.37,.559,.096,.086,IRON)
 bar(0,1.644,0,8.29,.095,2.025,IRON)
 bar(0,1.645,0,9.245,.087,1.087,IRON)
 bar(0,1.418,0,3.321,.246,.812,IRON)
 for x in [-1.352,-.502,.502,1.352]:
  bar(x,1.307,0,.068,.071,1.68,IRON)
 for s in SIDES:
  # Level tread on recessed sleeper beds that extend below grade.
  bar(0,.79,s*.502,2.*RAIL_END,.329,.189,Color(.043,.027,.014,.28))
  bar(0,.947,s*.502,2.*RAIL_END,.08,.061,IRON)
  bar(0,.983,s*.502,2.*RAIL_END,.029,.108,STEEL)
  bar(0,1.507,s*.674,5.193,.083,.167,IRON)
  for k in 6:
   var pos=-1.356+k*.542
   bar(pos,1.406,s*.724,.437,.116,.048,IRON)
   for t in SIDES:disc(Vector3(pos+.174*t,1.41,s*.752),.015,.014,STEEL,PI*.5,6)
  bar(0,1.579,s*.898,5.51,.086,.084,IRON)
  bar(0,1.389,s*.556,5.602,.106,.064,IRON)
  bar(0,1.389,s*.589,5.604,.057,.024,STEEL)
  beam(Vector3(-2.2,1.497,s*.716),Vector3(-1.3,1.202,s*.716),.022,STEEL)
  beam(Vector3(-1.3,1.202,s*.716),Vector3(1.3,1.202,s*.716),.022,STEEL)
  beam(Vector3(1.3,1.202,s*.716),Vector3(2.2,1.497,s*.716),.022,STEEL)
  for end in SIDES:
   var x=2.3*end
   disc(Vector3(x,1.397,s*.53),.355,.188,IRON,PI*.5,36)
   disc(Vector3(x,1.397,s*.611),.347,.034,STEEL,PI*.5,36)
   disc(Vector3(x,1.397,s*.633),.314,.024,IRON,PI*.5,36)
   for i in 12:
    var a=i*PI/6.
    beam(Vector3(x,1.397,s*.659),Vector3(x+.309*cos(a),1.397+.309*sin(a),s*.659),.02,STEEL)
   for row in [[.118,.735,.183,IRON],[.095,.84,.056,STEEL],[.068,.875,.044,IRON],[.043,.905,.025,STEEL]]:
    disc(Vector3(x,1.397,s*row[1]),row[0],row[2],row[3],PI*.5)
   for i in 6:
    var a=PI*i/3.
    disc(Vector3(x+.081*cos(a),1.397+.081*sin(a),s*.882),.013,.028,STEEL,PI*.5,6)
   for i in 4:
    bar(x,1.594-.028*i,s*.85,.814-i*.135,.021,.104,STEEL)
   for t in SIDES:
    bar(x+.174*t,1.412,.785*s,.054,.369,.109,IRON)
    bar(x+.174*t,1.412,.84*s,.022,.286,.012,STEEL)
    bar(x+.37*t,1.529,.843*s,.058,.176,.117,IRON)
   bar(x,1.231,.785*s,.428,.059,.103,IRON)
   # The replica rests on black steel pedestals near its four corners.
   var foot=4.088*end
   var grade=.998+.02477*foot-.01737*s*.782
   bar(foot,(1.46+grade)*.5,s*.782,.238,1.646-grade,.204,IRON)
   bar(foot,grade-.012,s*.782,.264,.099,.224,STEEL)
   # Recessed plate with anchors, webs and a drip edge on the base.
   # Keep both the flange and bolt heads inside the original overhang.
   bar(foot,grade+.039,s*.782,.286,.018,.247,STEEL)
   bar(foot,grade+.062,s*.782,.254,.026,.22,IRON)
   for t in SIDES:
    bar(foot+.083*t,(1.402+grade)*.5,s*.891,.024,1.261-grade,.018,STEEL)
    bar(foot+.121*end,(1.414+grade)*.5,s*.782+.078*t,.016,1.27-grade,.018,STEEL)
    for level in [grade+.104,1.369]:
     disc(Vector3(foot+.126*end,level,s*.782+.051*t),.017,.02,STEEL,0.,6)
   bar(foot,1.455,s*.782,.264,.111,.224,IRON)
   bar(foot,1.284,s*.89,.158,.293,.018,IRON)
   for t in SIDES:disc(Vector3(foot+.052*t,1.421,s*.902),.012,.025,STEEL,PI*.5,6)
   # Recessed thresholds sit inside the waist except at the cafe entry.
   if s>0. or end>0.:
    bar(end*3.302,1.562,s*1.094,.836,.047,.108,IRON)
    bar(end*3.302,1.574,s*1.146,.84,.019,.016,BRONZE)
 for x in [-2.3,2.3]:
  disc(Vector3(x,1.397,0),.071,1.35,STEEL,PI*.5)
  bar(x,1.527,0,.209,.195,1.619,IRON)
 # Keep the existing spacing in the middle; the two terminal sleepers
 # are inset from the sawn ends of the rails.
 for i in 15:
  var x=clampf(.57*(i-7),-3.758,3.758)
  var sleeper_tint=Color(.075,.043,.021,.28)*(.92+.15*cos(i*27.3))
  bar(x,.797,0.,.19,.347,1.488,sleeper_tint)
  for s in SIDES:
   bar(x,.98,s*.527,.178,.018,.254,IRON)
   disc(Vector3(x,.99,s*.612),.023,.022,STEEL,0.,8)

func solid_box(at:Vector3,size:Vector3):
 var m=BoxMesh.new()
 m.size=size
 var a=m.get_mesh_arrays()
 var vertices:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
 for id in a[Mesh.ARRAY_INDEX]:solids.append(at+vertices[id])

# The Gal photograph shows a closed leaf with a black side board and
# three open treads. A shallow walking ramp follows the nosings for the
# 31 cm player capsule. No body is added across the clear approach.
func entrance():
 for i in 3:
  var y=1.471-.18*i
  var z=-1.215-.284*i
  bar(DOOR,y,z,.884,.051,.277,IRON)
  bar(DOOR,y-.007,z-.139,.884,.033,.014,STEEL)
  for j in 9:bar(DOOR,y+.027,z+(j-4)*.03,.857,.008,.009,STEEL)
  for s in SIDES:
   var x=DOOR+.365*s
   var grade=.998+.02477*x-.01737*z
   bar(x,(grade+y)*.5,z,.042,y-grade+.025,.053,IRON)
   bar(x,grade,z,.099,.039,.096,STEEL)
   disc(Vector3(x,y-.004,z-.154),.008,.012,BRONZE,PI*.5,8)
 for s in SIDES:
  var x=DOOR+.361*s
  beam(Vector3(x,1.525,-1.058),Vector3(x,1.041,-1.829),.024,IRON)
 var a=Vector3(DOOR-.441,.916,-2.085)
 var b=Vector3(DOOR+.441,.916,-2.085)
 var c=Vector3(DOOR+.441,1.555,-1.072)
 var d=Vector3(DOOR-.441,1.555,-1.072)
 solids.append_array(PackedVector3Array([a,b,d,d,b,c,a,d,Vector3(d.x,.91,d.z),b,c,Vector3(c.x,.91,c.z)]))
 solid_box(Vector3(DOOR,2.56,-1.061),Vector3(.874,2.29,.109))
 # Narrow chalkboard follows the left hand stringer. The top rail is
 # pitched down towards the square. The separate ink layer follows the two faces.
 var side=DOOR+.454
 var end=-1.92
 var start=-1.116
 for i in 24:
  var u=(i+.5)/24.
  var top=2.527-.464*u
  var pos=lerpf(start,end,u)
  bar(side,(top+1.062)*.5,pos,.043,top-1.062,.034,Color(.037,.045,.053,.29))
 for pos in [start,end]:
  var y=2.532 if pos==start else 2.071
  bar(side,(y+1.044)*.5,pos,.056,y-1.044,.037,IRON)
 beam(Vector3(side,2.538,start),Vector3(side,2.071,end),.027,IRON)
 solid_box(Vector3(side,1.608,-1.52),Vector3(.053,1.12,.804))
 # The ink is a separate, filtered layer inside these brass edges.
 for sign_x in SIDES:
  bar(side+.024*sign_x,1.098,-1.518,.006,.014,.742,BRONZE)
  bar(side+.024*sign_x,2.041,-1.518,.006,.012,.742,BRONZE)
 # Short cast-iron bollards separate the carriage from the roadway.
 for i in range(-3,4):
  var x=i*1.93
  var ground=.982+.02477*x-.01737*POST_Z
  var p=Vector3(x,ground,POST_Z)
  disc(p+Vector3.UP*.416,.038,.853,IRON)
  disc(p+Vector3.UP*.018,.067,.046,IRON)
  disc(p+Vector3.UP*.813,.045,.023,STEEL)
  disc(p+Vector3.UP*.849,.042,.044,IRON)
  disc(p+Vector3.UP*.874,.030,.011,STEEL)
  solid_box(p+Vector3.UP*.43,Vector3(.081,.866,.081))

# The survey groups the two flower boxes, benches and lamps in one
# mesh and one triangle soup. Move precisely the west box on both.
func shift_box(vertices:PackedVector3Array,to_car:Transform3D):
 var moved=0
 var delta=to_car.affine_inverse().basis.x*BOX_SHIFT
 for i in vertices.size():
  var p=to_car*vertices[i]
  if absf(p.x+3.50)<.956 and absf(p.z+1.723)<.511 and p.y>.89 and p.y<2.1:
   vertices[i]+=delta
   moved+=1
 return moved

func arrange_square(world):
 # Both tram profiles share the corrected pavement and collision geometry.
 # Capture the base only after relocating all posts and the litter bin.
 preload("res://v660/motion_bollards.gd").relocate(world)
 var to_car=FRAME.orthonormalized().affine_inverse()
 furniture=world.get_node("City/Benches planters and lanterns")
 furniture_before=furniture.mesh
 furniture_after=ArrayMesh.new()
 for id in furniture_before.get_surface_count():
  var a=furniture_before.surface_get_arrays(id)
  if id in [0,1,3,4,5]:
   var vertices:PackedVector3Array=a[Mesh.ARRAY_VERTEX]
   shift_box(vertices,to_car*furniture.global_transform)
   a[Mesh.ARRAY_VERTEX]=vertices
  furniture_after.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
  furniture_after.surface_set_material(id,furniture_before.surface_get_material(id))
 barriers=world.get_node("City/Street furniture/CollisionShape3D")
 collision_before=barriers.shape
 var faces=collision_before.get_faces()
 var transform=to_car*barriers.global_transform
 var count=shift_box(faces,transform)
 if count!=36:push_error("Unexpected planter collider point count: "+str(count))
 faces.append_array(transform.affine_inverse()*solids)
 collision_after=ConcavePolygonShape3D.new()
 collision_after.backface_collision=collision_before.backface_collision
 collision_after.set_faces(faces)
 solids.clear()

func lantern():
 # Recessed clerestory. Its light strip is above the snow on the eaves.
 bar(0,4.118,0,6.759,.183,1.431,DARK)
 # Both courses follow the actual imported roof, not the inset windows.
 roof_snow(4.723,1.116,.444,.344,4.027,.112)
 roof_snow(3.464,.938,.075,.075,4.293,.073)
 for s in SIDES:
  bar(0,4.048,s*.791,6.805,.054,.222,IRON)
  bar(0,4.26,s*.795,6.834,.066,.245,IRON)
  bar(0,4.275,s*.92,6.822,.012,.033,STEEL)
  for i in 10:
   var x=(i-4.5)*.615
   bar(x,4.15,s*.843,.494,.151,.044,Color.WHITE,12)
   for t in SIDES:
    bar(x+.256*t,4.15,s*.863,.027,.156,.044,BRONZE)
    bar(x,4.15+t*.073,s*.864,.516,.014,.042,STEEL)
  for t in SIDES:bar(3.233*t,4.14,s*.781,.327,.191,.19,IRON)
  bar(3.42*s,4.154,0,.044,.25,1.775,IRON)
 bar(0,4.296,0,1.188,.044,.676,IRON)
 for s in SIDES:
  for t in SIDES:
   disc(Vector3(.381*s,4.347,.217*t),.046,.076,CREAM)
   disc(Vector3(.381*s,4.387,.217*t),.061,.012,STEEL)

# The imported roof starts at 4.027 m and the window rail tops at 3.70.
# Sweep a cream cove from a recessed, timber-lined light well out to the
# window rail. Mitre the ends to match the four diagonal cab windows.
func cove(t:float):
 var a=3.074+.973*t
 var b=3.144+1.476*t
 var c=.518+.495*t
 var d=.448+.079*t
 var y=3.872-.156*t*t
 return [Vector3(b,y,d),Vector3(a,y,c),Vector3(-a,y,c),Vector3(-b,y,d),
         Vector3(-b,y,-d),Vector3(-a,y,-c),Vector3(a,y,-c),Vector3(b,y,-d)]

# Vertex normals follow the changing tangent, with separate normals
# either side of a mitre. Clockwise when seen from the seating below.
func lining_strip(a,b,c,d,na,nb,nc,nd,tint):
 var liner:SurfaceTool=builders[8]
 # Layer five also holds the surrounds. Reserve this alpha band for
 # the lining so the beading cannot bleed onto the outer roof.
 liner.set_color(Color(tint,.37))
 for pair in [[a,na],[b,nb],[c,nc],[d,nd]]:
  liner.set_normal(pair[1])
  liner.add_vertex(pair[0])
 for j in [0,2,1,0,3,2]:liner.add_index(counts[8]+j)
 counts[8]+=4

func ceiling():
 var well=cove(0.)
 var rim=cove(1.)
 var bend=Vector3.DOWN*.312
 var drop=Vector3.DOWN*.006
 for i in 8:
  var j=(i+1)%8
  var di=rim[i]-well[i]
  var dj=rim[j]-well[j]
  di.y=0.
  dj.y=0.
  var previous=well
  var ni=di.cross(well[j]-well[i]).normalized()
  var nj=ni
  for k in range(1,11):
   var t=k*.1
   var arc=cove(t)
   var edge=arc[j]-arc[i]
   var ei=(di+bend*t).cross(edge).normalized()
   var ej=(dj+bend*t).cross(edge).normalized()
   lining_strip(previous[i],arc[i],arc[j],previous[j],ni,ei,ej,nj,CREAM)
   if i%2==0:
    beam(previous[i]+drop,arc[i]+drop,.013,WOOD,7)
    beam(previous[j]+drop,arc[j]+drop,.013,WOOD,7)
   previous=arc
   ni=ei
   nj=ej
  beam(rim[i]+drop,rim[j]+drop,.036,WOOD,7)
  beam(well[i]+drop,well[j]+drop,.036,WOOD,7)
  beam(well[i]+drop*6.,well[j]+drop*6.,.009,BRONZE)
 # Slim beaded lining in the crown. The longitudinal beads live in the
 # material so their shadows fade smoothly at a subpixel pitch.
 for j in 12:
  var z0=(j-6)*.09
  var z1=(j-5)*.09
  var a=Vector3(-3.16,4.004-.093*z0*z0,z0)
  var b=Vector3(-3.16,4.004-.093*z1*z1,z1)
  var span=Vector3.RIGHT*6.32
  var na=Vector3(0.,-1.,-.186*z0).normalized()
  var nb=Vector3(0.,-1.,-.186*z1).normalized()
  lining_strip(a,a+span,b+span,b,na,na,nb,nb,CREAM)
 for s in SIDES:
  bar(3.128*s,3.933,0,.137,.16,1.083,WOOD,7)
  bar(0,3.932,s*.528,6.253,.156,.068,WOOD,7)
  bar(0,3.975,s*.492,6.239,.022,.031,DARK)
  # Ten interior lights align with the external clerestory bays.
  for i in 10:
   var x=(i-4.5)*.615
   bar(x,3.933,s*.489,.461,.068,.015,Color.WHITE,12)
   for d in SIDES:
    bar(x+.237*d,3.933,s*.48,.017,.081,.021,DARK)
  for x in [-2.49,-.83,.83,2.49]:
   var p=Vector3(x,3.865,.518*s)
   for k in range(1,9):
    var t=k*.125
    var q=Vector3(x,3.865-.156*t*t,(.518+.495*t)*s)
    beam(p,q,.009,BRONZE)
    p=q
 for x in [-2.49,-.83,.83,2.49]:
  bar(x,3.978,0,.038,.057,1.021,WOOD,7)
  # A rolled edge outside the original tapered shade. The ring overlaps
  # the opal at 3.414 and the brass cone (radius .182 at 3.435).
  turned(Vector3(x,3.405,0.),[Vector2(.164,.006),Vector2(.194,.006),
   Vector2(.211,.012),Vector2(.213,.022),Vector2(.203,.032),
   Vector2(.183,.035),Vector2(.161,.048),Vector2(.152,.054)],SPUN,TRIM,24)
  disc(Vector3(x,3.561,0),.064,.024,BRONZE)
  # Join each existing pendant stem (top at 3.894) to its ceiling rose.
  disc(Vector3(x,3.917,0),.023,.107,BRONZE)
  disc(Vector3(x,3.948,0),.079,.029,BRONZE)
  disc(Vector3(x,3.926,0),.057,.017,GOLD)
  diffuser(x)
 for side in SIDES:reading_light(side)
 for p in [Vector2(-2.127,-.702),Vector2(.812,-.702),Vector2(4.157,-.644)]:
  disc(Vector3(p.x,2.835,p.y),.119,.014,LIGHT)
  disc(Vector3(p.x,2.974,p.y),.073,.012,GOLD)
  disc(Vector3(p.x,2.731,p.y),.092,.024,GOLD)

# Pair of reading lights on the fluted piers. The arm is fixed into
# a round backplate, with the lamp entirely within the bench depth.
# Fittings are an interpretation, using the existing timber centres.
func reading_light(side):
 var base=Vector3(0.,3.069,side*.811)
 disc(Vector3(0.,3.111,side*.944),.067,.023,SPUN,.5*PI)
 beam(Vector3(0.,3.111,side*.94),base+Vector3.UP*.001,.011,SPUN)
 turned(base,[Vector2(.009,-.015),Vector2(.041,-.005),Vector2(.047,.012),
  Vector2(.038,.023),Vector2(.046,.036)],SPUN,TRIM,12)
 turned(base,[Vector2(.041,.032),Vector2(.052,.043),Vector2(.061,.108),
  Vector2(.06,.144),Vector2(.049,.164),Vector2(.02,.179)],MILK,TRIM,16)
 disc(base+Vector3.UP*.18,.026,.014,SPUN,0.,12)
 disc(base+Vector3.UP*.147,.061,.006,SPUN,0.,16)

# A shallow opal bowl seats inside the existing brass pendant. Share the
# lower pole and omit the concealed upper hemisphere.
func diffuser(x):
 var shell:SurfaceTool=builders[TRIM]
 var start=counts[TRIM]
 var origin=Vector3(x,3.416,0.)
 shell.set_color(LIGHT)
 shell.set_normal(Vector3.DOWN)
 shell.add_vertex(origin+Vector3.DOWN*.048)
 for row in range(1,6):
  var a=row*PI*.1
  for k in 18:
   var r=Vector3(cos(k*TAU/18.),0.,sin(k*TAU/18.))
   shell.set_normal((r*sin(a)*.048+Vector3.DOWN*cos(a)*.178).normalized())
   shell.add_vertex(origin+r*sin(a)*.178+Vector3.DOWN*cos(a)*.048)
  var base=start+1+(row-1)*18
  for k in 18:
   var p=base+k
   var q=base+(k+1)%18
   if row==1:
    for j in [start,q,p]:shell.add_index(j)
   else:
    for j in [p-18,q,p,p-18,q-18,q]:shell.add_index(j)
 counts[TRIM]+=91

# The original tables are owned by the winter profile. Add the serving
# pieces to a copy of that batch, so they disappear with their supports
# and the comparison profile keeps the complete original mesh.
const TABLES=14
const CHINA=Color(.99,.88,.68,.81)
const SILVER=Color(.80,.76,.69,.66)
const HONEY=Color(.87,.51,.22,.46)
const CHOCOLATE=Color(.39,.14,.08,.46)
const TOP=2.716

# A spun profile in the current carriage batch. Distances are radii
# and heights above the foot. The radial slope also rounds the normal.
func turned(p,section,tint,layer=TABLES,steps=16):
 var batch:SurfaceTool=builders[layer]
 var count=counts[layer]
 for j in section.size():
  var row=section[j]
  var slope=section[mini(section.size()-1,j+1)]-section[maxi(0,j-1)]
  for i in steps:
   var radial=Vector3(cos(i*TAU/steps),0.,sin(i*TAU/steps))
   batch.set_color(tint)
   batch.set_normal((radial*slope.y-Vector3.UP*slope.x).normalized())
   batch.add_vertex(p+radial*row.x+Vector3.UP*row.y)
   if j>0:
    var a=count+i
    var b=count+(i+1)%steps
    for v in [a-steps,b-steps,b,a-steps,b,a]:batch.add_index(v)
  count+=steps
 counts[layer]=count

func demitasse(p,layer=TABLES):
 var ivory=Color(.81,.698,.527,.81 if layer==TABLES else .89)
 turned(p,[Vector2(.024,0),Vector2(.027,.009),Vector2(.036,.024),
  Vector2(.041,.045),Vector2(.041,.062),Vector2(.037,.062),Vector2(.034,.04)],ivory,layer,12)
 disc(p+Vector3.UP*.009,.026,.008,ivory,0.,12,layer)
 disc(p+Vector3.UP*.041,.035,.003,Color(.36,.245,.144,.51),0.,12,layer)
 var handle=TorusMesh.new()
 handle.inner_radius=.009
 handle.outer_radius=.015
 handle.rings=10
 handle.ring_segments=5
 append(handle,p+Vector3(0,.039,.043),ivory,Basis(Vector3.BACK,PI*.5),layer)

func syrup(p,h,r,tint):
 var dark=Color(.181,.089,.056,.55)
 turned(p,[Vector2(.79*r,0),Vector2(.96*r,.005),Vector2(r,.017),
  Vector2(r,.58*h),Vector2(.96*r,.65*h),Vector2(.82*r,.70*h),
  Vector2(.49*r,.75*h),Vector2(.38*r,.786*h),Vector2(.366*r,.944*h)],tint)
 disc(p+Vector3.UP*(.944*h),.445*r,.011,tint,0.,14,TABLES)
 disc(p+Vector3.UP*(.967*h),.426*r,.066*h,dark,0.,14,TABLES)
 disc(p+Vector3.UP*(.922*h),.445*r,.003,GOLD,0.,14,TABLES)
 # A small wax seal on the glass leaves the rim and shoulder exposed.
 disc(p+Vector3(0.,.37*h,-r),.52*r,.003,Color(.61,.328,.109,.58),PI*.5,12,TABLES)
 disc(p+Vector3(0.,.37*h,-r-.002),.37*r,.002,Color(.39,.091,.042,.56),PI*.5,12,TABLES)

# A period lever machine is an interpretation, not a measured model.
# The pressure gauge faces the cab and the handle reaches into the aisle.
func espresso():
 var chrome=Color(.672,.648,.588,.69)
 var enamel=Color(.464,.081,.047,.55)
 var ebony=Color(.135,.076,.056,.45)
 var p=Vector3(-4.14,TOP,.012)
 # Plinth, drain and chrome rails.
 bar(p.x,TOP+.022,-.067,.36,.044,.507,ebony,TABLES)
 bar(p.x,TOP+.05,-.067,.368,.017,.512,chrome,TABLES)
 for i in 7:bar(p.x,TOP+.059,-.30+i*.022,.295,.003,.009,ebony,TABLES)
 # Copper boiler, rolled edge and a continuous convex lid.
 disc(p+Vector3.UP*.252,.139,.385,enamel,0.,26,TABLES)
 for y in [.081,.41]:
  disc(p+Vector3.UP*y,.15,.043,chrome,0.,26,TABLES)
  disc(p+Vector3.UP*(y+.027),.147,.013,GOLD,0.,26,TABLES)
 turned(p,[Vector2(.151,.438),Vector2(.152,.45),Vector2(.141,.469),
  Vector2(.113,.486),Vector2(.061,.50),Vector2(.007,.504)],chrome,TABLES,26)
 disc(p+Vector3.UP*.511,.024,.021,ebony,0.,16,TABLES)
 disc(p+Vector3.UP*.524,.029,.012,GOLD,0.,16,TABLES)
 # Gauge, needle, and the sight glass with compression nuts.
 var gauge=p+Vector3(-.14,.287,-.01)
 beam(gauge+Vector3.RIGHT*.026,gauge-Vector3.RIGHT*.021,.075,GOLD,TABLES)
 beam(gauge-Vector3.RIGHT*.021,gauge-Vector3.RIGHT*.028,.063,ebony,TABLES)
 beam(gauge-Vector3.RIGHT*.028,gauge-Vector3.RIGHT*.029,.055,CHINA,TABLES)
 beam(gauge+Vector3(-.032,0.,.011),gauge+Vector3(-.032,.034,-.029),.005,ebony,TABLES)
 for y in [.141,.345]:
  beam(p+Vector3(-.078,y,.079),p+Vector3(-.149,y,.086),.019,GOLD,TABLES)
 disc(p+Vector3(-.135,.24,.086),.012,.21,chrome,0.,10,TABLES)
 # Brew group, lever, portafilter, spout and cup.
 var group=p+Vector3(0.,.30,-.229)
 beam(p+Vector3(0.,.31,-.091),group,.045,chrome,TABLES)
 disc(group,.064,.108,chrome,0.,18,TABLES)
 disc(group+Vector3.UP*.069,.053,.034,GOLD,0.,18,TABLES)
 disc(group-Vector3.UP*.065,.069,.023,ebony,0.,18,TABLES)
 disc(group-Vector3.UP*.09,.05,.031,chrome,0.,18,TABLES)
 disc(group-Vector3.UP*.119,.012,.028,chrome,0.,10,TABLES)
 beam(group+Vector3(.028,-.071,0),group+Vector3(.115,-.071,0),.012,chrome,TABLES)
 beam(group+Vector3(.112,-.071,0),group+Vector3(.226,-.083,0),.019,ebony,TABLES)
 beam(group+Vector3(0,.069,0),group+Vector3(.124,.201,0),.012,chrome,TABLES)
 beam(group+Vector3(.124,.201,0),group+Vector3(.22,.259,0),.021,ebony,TABLES)
 demitasse(group-Vector3.UP*.239)
 # Steam valve and curved wand.
 var valve=p+Vector3(-.164,.331,-.141)
 beam(p+Vector3(-.045,.331,-.038),valve,.022,GOLD,TABLES)
 disc(valve,.029,.054,ebony,0.,12,TABLES)
 beam(valve,valve+Vector3(-.046,-.104,-.041),.008,chrome,TABLES)
 beam(valve+Vector3(-.046,-.104,-.041),valve+Vector3(-.04,-.195,-.072),.008,chrome,TABLES)
 # Grinder and syrups leave the machine visible through both panes.
 var mill=Vector3(-4.079,TOP,.366)
 disc(mill+Vector3.UP*.102,.079,.204,ebony,0.,16,TABLES)
 disc(mill+Vector3.UP*.211,.085,.023,chrome,0.,16,TABLES)
 turned(mill,[Vector2(.04,.222),Vector2(.077,.29),Vector2(.085,.325),
  Vector2(.086,.355)],Color(.37,.179,.048,.161))
 disc(mill+Vector3.UP*.358,.091,.017,ebony,0.,18,TABLES)
 disc(mill+Vector3.UP*.376,.025,.02,chrome,0.,10,TABLES)
 syrup(Vector3(-4.331,TOP,.469),.251,.039,Color(.17,.335,.207,.16))
 syrup(Vector3(-4.199,TOP,.551),.288,.042,Color(.39,.096,.101,.16))
 syrup(Vector3(-4.078,TOP,-.535),.175,.031,Color(.53,.227,.072,.16))
 syrup(Vector3(-3.978,TOP,-.478),.224,.035,Color(.102,.31,.248,.16))

func service():
 if not is_instance_valid(cafe):return
 cafe_before=cafe.mesh
 cafe_after=ArrayMesh.new()
 var batch=SurfaceTool.new()
 batch.begin(Mesh.PRIMITIVE_TRIANGLES)
 builders[TABLES]=batch
 counts[TABLES]=0
 # Turned dessert stands at opposite ends, clear of the cups and vases.
 for centre in [Vector3(1.69,TOP,-.698),Vector3(-1.35,TOP,.435)]:
  disc(centre+Vector3.UP*.009,.068,.018,SILVER,0.,12,TABLES)
  disc(centre+Vector3.UP*.143,.007,.268,GOLD,0.,8,TABLES)
  disc(centre+Vector3.UP*.279,.017,.024,GOLD,0.,8,TABLES)
  for j in 2:
   var y=.075+j*.117
   var r=.106-j*.024
   disc(centre+Vector3.UP*y,r,.012,CHINA,0.,18,TABLES)
   disc(centre+Vector3.UP*(y+.007),r+.002,.004,GOLD,0.,18,TABLES)
   for i in 4-j:
    var angle=j*1.35+i*TAU/(4-j)
    var p=centre+Vector3(cos(angle)*r*.58,y+.009,sin(angle)*r*.58)
    var h=.037+.014*sin(angle*1.7)
    disc(p+Vector3.UP*h*.5,.033,h,HONEY if i%2 else CHOCOLATE,0.,9,TABLES)
    disc(p+Vector3.UP*(h+.004),.032,.009,CHINA,0.,9,TABLES)
    disc(p+Vector3.UP*(h+.013),.011,.011,Color(.89,.124,.08,.46),0.,7,TABLES)
 # Porcelain pot, turned foot, lid and two-piece handle.
 for p in [Vector3(-.109,TOP,-.616),Vector3(1.819,TOP,.455)]:
  disc(p+Vector3.UP*.008,.061,.016,GOLD,0.,12,TABLES)
  var body=SphereMesh.new()
  body.radius=.083
  body.height=.158
  body.radial_segments=14
  body.rings=6
  append(body,p+Vector3.UP*.087,CHINA,Basis.IDENTITY,TABLES)
  disc(p+Vector3.UP*.149,.063,.012,GOLD,0.,14,TABLES)
  disc(p+Vector3.UP*.159,.055,.011,CHINA,0.,14,TABLES)
  disc(p+Vector3.UP*.175,.016,.026,GOLD,0.,10,TABLES)
  beam(p+Vector3(.048,.061,0.),p+Vector3(.114,.145,0.),.021,CHINA,TABLES)
  beam(p+Vector3(.112,.144,0.),p+Vector3(.136,.161,0.),.016,CHINA,TABLES)
  var handle=TorusMesh.new()
  handle.inner_radius=.028
  handle.outer_radius=.042
  handle.rings=12
  handle.ring_segments=6
  append(handle,p+Vector3(-.09,.098,0.),CHINA,Basis(Vector3.RIGHT,PI*.5),TABLES)
 espresso()
 var old=cafe_before.surface_get_arrays(0)
 # Retain the original table, bench and counter mesh for comparison.
 # Only unbind triangles above the counter in the enhanced copy.
 var seats:PackedVector3Array=old[Mesh.ARRAY_VERTEX]
 var original:PackedInt32Array=old[Mesh.ARRAY_INDEX]
 var keep=PackedInt32Array()
 for i in range(0,original.size(),3):
  var a=seats[original[i]]
  var b=seats[original[i+1]]
  var c=seats[original[i+2]]
  if a.x< -3.76 and maxf(a.y,maxf(b.y,c.y))>TOP+.0001:continue
  keep.append(original[i])
  keep.append(original[i+1])
  keep.append(original[i+2])
 old[Mesh.ARRAY_INDEX]=keep
 var fresh=batch.commit_to_arrays()
 var added:PackedInt32Array=fresh[Mesh.ARRAY_INDEX]
 var base=old[Mesh.ARRAY_VERTEX].size()
 for i in added.size():added[i]+=base
 for index in [Mesh.ARRAY_VERTEX,Mesh.ARRAY_NORMAL,Mesh.ARRAY_COLOR]:
  old[index].append_array(fresh[index])
 old[Mesh.ARRAY_INDEX].append_array(added)
 # Tangents are auto-expanded by the renderer for the original mesh.
 # Regenerate them for the new vertex count when uploading the batch.
 old[Mesh.ARRAY_TANGENT]=null
 cafe_after.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,old)
 cafe_after.surface_set_material(0,porcelain)
 cafe_after.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,shade_mesh())
 cafe_after.surface_set_material(1,shades)

# Curved fabric on the original turned bases. Ring normals follow the
# radius as it rolls under the piping. The fine fold is averaged by the
# fragment material once its angular pitch falls below a screen pixel.
func shade_mesh():
 var cloth=SurfaceTool.new()
 cloth.begin(Mesh.PRIMITIVE_TRIANGLES)
 var section=[Vector2(.125,.122),Vector2(.135,.126),Vector2(.133,.137),
  Vector2(.124,.155),Vector2(.109,.191),Vector2(.096,.226),
  Vector2(.087,.257),Vector2(.084,.267)]
 var count=0
 for lamp in [Vector2(-2.127,-.702),Vector2(.812,-.702),Vector2(4.157,-.644)]:
  var centre=Vector3(lamp.x,TOP,lamp.y)
  for j in section.size():
   var ring=section[j]
   var dr=section[mini(j+1,section.size()-1)]-section[maxi(j-1,0)]
   for k in 40:
    var radial=Vector3(cos(k*TAU/40.),0.,sin(k*TAU/40.))
    var rib=k%2==0
    var radius=ring.x+(.002 if rib else -.002)
    cloth.set_normal((radial*dr.y-Vector3.UP*dr.x).normalized())
    cloth.set_color(Color(1. if rib else 0.,float(j)/7.,0.))
    cloth.add_vertex(centre+radial*radius+Vector3.UP*ring.y)
    if j>0:
     var a=count+k
     var b=count+(k+1)%40
     for index in [a-40,b-40,b,a-40,b,a]:cloth.add_index(index)
   count+=40
 return cloth.commit_to_arrays()

# Roller blinds sit behind the heads of the two wide windows. The
# millwork faces inwards, like the fluted piers of the saloon.
func blind():
 for s in SIDES:
  var z=.921*s
  for x in [-1.365,1.365]:
   var y=3.588 if x*s>0. else 3.613
   beam(Vector3(x-1.071,y,z),Vector3(x+1.071,y,z),.034,Color(.83,.667,.43,.89))
   for side in SIDES:
    var xx=x+1.061*side
    bar(xx,y+.042,z,.025,.129,.072,BRONZE)
    disc(Vector3(xx,y,z+s*.038),.014,.012,GOLD,PI*.5,8)
   var end=x+signf(x)*.998
   beam(Vector3(end,y,z),Vector3(end,3.407,z),.0042,GOLD)
   disc(Vector3(end,3.394,z),.011,.031,BRONZE,0.,8)
  for i in 9:
   bar((i-4)*.03,3.186,.963*s,.014,.924,.021,Color(.29,.084,.029,.88))
  for y in [2.767,3.196,3.616]:
   bar(0.,y,.951*s,.274,.012,.017,BRONZE)
  # Slim overhead cup rail with a brass lip and two ceiling hangers.
  beam(Vector3(-4.381,3.407,.374*s),Vector3(-4.381,3.737,.374*s),.007,GOLD)
  beam(Vector3(-4.335,3.407,.374*s),Vector3(-4.335,3.455,.374*s),.006,BRONZE)
 bar(-4.408,3.399,0.,.144,.019,.814,WOOD,7)
 bar(-4.334,3.4,0.,.008,.013,.815,GOLD)
 beam(Vector3(-4.335,3.451,-.374),Vector3(-4.335,3.451,.374),.006,GOLD)
 for k in [-.31,-.172,.123,.27]:
  demitasse(Vector3(-4.407,3.408,k),TRIM)

# Join each pair of successive snow profiles. A common inward offset
# along each rounded corner keeps the lip continuous across all eight
# transitions. Vertex normals also follow the longitudinal undulations.
func snow_band(rows,loop):
 var pitch=rows[0].size()
 for j in rows.size():
  var prev=(j+rows.size()-1)%rows.size() if loop else maxi(0,j-1)
  var after=(j+1)%rows.size() if loop else mini(rows.size()-1,j+1)
  var first=points
  for k in pitch:
   var p=rows[j][k]
   var tangent=rows[after][k]-rows[prev][k]
   var edge=rows[j][mini(k+1,pitch-1)]-rows[j][maxi(0,k-1)]
   var normal=tangent.cross(edge).normalized()
   drift.set_normal(normal)
   var shade=.66+.29*smoothstep(-.91,.54,normal.y)
   drift.set_color(Color(shade*.865,shade*.919,shade))
   drift.add_vertex(p)
   points+=1
  if loop or j>0:
   var previous=first+(rows.size()-1)*pitch if j==0 else first-pitch
   for k in range(pitch-1):
    for index in [previous+k,previous+k+1,first+k,first+k,previous+k+1,first+k+1]:
     drift.add_index(index)

func roof_snow(x,z,dx,dz,y,h):
 var corners=[Vector3(x,y,z-dz),Vector3(x-dx,y,z),Vector3(dx-x,y,z),Vector3(-x,y,z-dz),
              Vector3(-x,y,dz-z),Vector3(dx-x,y,-z),Vector3(x-dx,y,-z),Vector3(x,y,dz-z)]
 var path=[]
 var radius=.132 if dx>.1 else .043
 for i in 8:
  var a=corners[(i+7)%8]
  var b=corners[i]
  var c=corners[(i+1)%8]
  var start=b+b.direction_to(a)*radius
  var end=b+b.direction_to(c)*radius
  for k in 5:
   var t=k*.2
   path.append(start.lerp(b,t).lerp(b.lerp(end,t),t))
  var target=c+c.direction_to(b)*radius
  var steps=ceili(end.distance_to(target)/.046)
  for k in steps:path.append(end.lerp(target,float(k)/steps))
 # Deposition is continuous around the closed roof, but the wind has
 # a preferred direction. Breaks in the lip do not repeat down the car.
 var field=FastNoiseLite.new()
 field.seed=713 if dx>.1 else 707
 field.frequency=1.
 field.fractal_octaves=3
 field.fractal_gain=.43
 var rows=[]
 for p in path:
  var outward=Vector3(clampf(p.x/(x-dx),-1.,1.),0.,clampf(p.z/(z-dz),-1.,1.))
  var fetch=field.get_noise_2d(p.x*.57,p.z*.83)
  var bank=field.get_noise_2d(p.x*1.72,p.z*1.9)
  var grain=field.get_noise_2d(p.x*5.4,p.z*5.2)
  var lee=outward.dot(Vector3(.49,0.,-.87))
  var wind=.82+.079*lee+.168*fetch+.138*bank
  var crest=h*clampf(wind+.061*grain,.57,1.14)
  var lip=h*clampf(.201+.12*lee+.184*bank+.12*grain,.036,.52)
  var reach=.005*grain+.008*bank+.006*fetch+.004*lee
  rows.append([p-outward*.222-Vector3.UP*.009,
               p-outward*.157+Vector3.UP*(.74*crest),
               p-outward*.095+Vector3.UP*crest,
               p-outward*.041+Vector3.UP*(.999*crest),
               p+outward*(reach-.005)+Vector3.UP*(.813*crest),
               p+outward*(reach+.012)+Vector3.UP*(.357*crest),
               p+outward*(reach+.009)-Vector3.UP*lip,
               p-outward*.037-Vector3.UP*(lip+.007)])
 snow_band(rows,true)

# Narrow sill snow is partly melted at the centre, with sheltered clumps
# at the ends. The headlight carries the same deposit on a curved rim.
func sill_snow(x,w,z,y=2.708,h=.033):
 var rows=[]
 var steps=ceili(w/.033)
 for i in range(steps+1):
  var t=.5-float(i)/steps
  var u=t*w
  var p=frame*Vector3(x+u,y,z)
  var a=p.x+.687*p.z
  var depth=.017
  var fade=1.-smoothstep(.41,.5,absf(t))
  var patch=.26+.53*absf(t)+.297*sin(12.04*a)+.136*cos(35.41*a)+.097*sin(60.32*a)
  if y<2.5:
   depth=.067
   p.y=2.079+sqrt(.169*.169-u*u)
   patch=.64+.095*cos(38.56*a)
  var lift=h*patch*fade-.003
  var d=frame.basis.z*depth
  rows.append([p-d-Vector3.UP*.015,p-d*.51+Vector3.UP*(lift*.74),
               p+Vector3.UP*lift,p+d*.62+Vector3.UP*(lift*.82),p+d-Vector3.UP*.011])
 snow_band(rows,false)

func bar(x,y,z,w,h,d,c,id=TRIM):
 var m=BoxMesh.new()
 m.size=Vector3(w,h,d)
 append(m,Vector3(x,y,z),c,Basis.IDENTITY,id)

func beam(a:Vector3,b:Vector3,r,c,id=TRIM):
 var m=CylinderMesh.new()
 m.top_radius=r
 m.bottom_radius=r
 m.height=a.distance_to(b)
 m.radial_segments=8
 m.rings=0
 append(m,(a+b)*.5,c,Basis(Quaternion(Vector3.UP,(b-a).normalized())),id)

func disc(p,r,h,c,angle=0.,steps=16,id=TRIM):
 var m=CylinderMesh.new()
 m.top_radius=r
 m.bottom_radius=r
 m.height=h
 m.radial_segments=steps
 m.rings=0
 append(m,p,c,Basis(Vector3.RIGHT,angle),id)

func append(m:PrimitiveMesh,p:Vector3,c:Color,rot:Basis,id:int):
 var a=m.get_mesh_arrays()
 var batch:SurfaceTool=builders[id]
 var local=frame*Transform3D(rot,p)
 for i in a[Mesh.ARRAY_VERTEX].size():
  batch.set_normal(local.basis*a[Mesh.ARRAY_NORMAL][i])
  batch.set_color(c)
  batch.add_vertex(local*a[Mesh.ARRAY_VERTEX][i])
 for j in a[Mesh.ARRAY_INDEX]:batch.add_index(j+counts[id])
 counts[id]+=a[Mesh.ARRAY_VERTEX].size()
