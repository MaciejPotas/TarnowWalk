extends Node3D
var mat=ShaderMaterial.new()
var a
var data:PackedFloat32Array
var X:int
var Z:int
var W:int
var H:int
var winter=true
var surface_water=-1.
var roof_materials=[]
var night_lights=[]
var street_glass=[]
var summer_fountains=[]
var last_power=-1.
func roof_material(hex_color):
 var result=ShaderMaterial.new()
 result.shader=preload("res://v660/slopes.gdshader")
 result.set_shader_parameter("powder",a.detail.fields.powder)
 result.set_shader_parameter("clay",Color(hex_color))
 roof_materials.append(result)
 return result
var panes=[]
var street_probes=[]
var probe_weather=-1
func update_probes(profile):
 if probe_weather==profile:return
 probe_weather=profile
 # Keep captures local. Refresh cubemaps only when the lighting preset changes.
 if street_probes.is_empty():
  for area in [[318.,-227.19,-.385,47.,23.],[174.17,-234.51,.157,43.,24.],[425.,-78.3,-1.49,45.,22.]]:
   var capture=ReflectionProbe.new()
   capture.position=Vector3(area[0],height(area[0],area[1])+6.1,area[1])
   capture.rotation.y=area[2]
   capture.size=Vector3(area[3],17.,area[4])
   capture.box_projection=true
   capture.origin_offset=Vector3.DOWN*3.4
   capture.blend_distance=1.94
   capture.intensity=1.21
   capture.max_distance=50.
   capture.update_mode=ReflectionProbe.UPDATE_ONCE
   add_child(capture)
   street_probes.append(capture)
 else:
  for probe in street_probes:
   probe.origin_offset.y=-3.401 if probe.origin_offset.y> -3.4005 else -3.40

var glass
var lit
var trim
var plaster
var tile
var metal
var batches={}
var sparse_indices={}
func setup(env):
 a=env
 name="OldTownEast"
 var world=env.city.get_parent()
 var f=FileAccess.open("res://v660/terrain.bin",FileAccess.READ)
 var dims=f.get_buffer(16).to_int32_array()
 X=dims[0]
 Z=dims[1]
 W=dims[2]
 H=dims[3]
 data=f.get_buffer(f.get_length()-16).to_float32_array()
 mat.shader=preload("res://v660/paving.gdshader")
 mat.set_shader_parameter("stone",preload("res://world/district_setts.jpg"))
 mat.set_shader_parameter("slabs",preload("res://world/district_walk41.jpg"))
 mat.set_shader_parameter("powder",env.detail.fields.powder)
 var clip=Shader.new()
 clip.code="""shader_type spatial;
 varying vec2 world_xz;
 void vertex(){world_xz=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
 void fragment(){
 if(world_xz.x>-879.8 && world_xz.x<702.9 && world_xz.y>-449.8 && world_xz.y<688.9)discard;
 ALBEDO=vec3(.31,.35,.37);
 }"""
 var distant=ShaderMaterial.new()
 distant.shader=clip
 for n in world.get_node("Krakowska").find_children("terrain650_*","MeshInstance3D",true,false):
  if (n.global_transform*n.get_aabb()).end.x>X:n.material_override=distant
 preload("res://v660/grade.gd").align(self,world)
 preload("res://v660/motion_bollards.gd").relocate(world)
 var stones=world.get_node("Rynek/Market stones")
 for i in stones.mesh.get_surface_count():
  var code=stones.mesh.surface_get_material(i).resource_name
  if code=="context earth60":stones.set_surface_override_material(i,distant)
  if code=="paving band60":
   var joint=material("909198",.89)
   stones.set_surface_override_material(i,joint)
 for z in range(0,H-1,48):
  for x in range(0,W-1,48):terrain(x,z)
 # Continuous ground now joins both sides of the former walking corridor.
 for n in world.get_node("WalkBoundary").get_children():
  if n is CollisionShape3D and n.position.x>X+1:n.disabled=true
 # The old Krakowska corridor had a second, unnamed perimeter. Identify
 # the polygon by both surveyed endpoints, not Godot's transient node ID.
 for body in world.get_node("Krakowska").get_children():
  if not body is StaticBody3D or body.get_child_count()!=21:continue
  var corners=body.get_children()
  if not corners[0].position.is_equal_approx(Vector3(-78.,-8.,92.5)):continue
  if not corners[-1].position.is_equal_approx(Vector3(-113.5,-8.,21.)):continue
  if corners.all(func(c):return c is CollisionShape3D and is_equal_approx(c.position.y,-8.)):
   for c in corners:c.disabled=true
   print("TW660 Krakowska handover ",corners.size())
 for e in [[X,Z,W,.4],[X,Z,.4,H],[X,Z+H-2,W,.4],[X+W-2,Z,.4,H]]:
  barrier(Vector3(e[0]+e[2]/2.,0,e[1]+e[3]/2.),Vector3(e[2],55,e[3]))
 for enabled in [false,true]:
  var pane=ShaderMaterial.new()
  pane.shader=preload("res://v660/panes.gdshader")
  pane.set_shader_parameter("warm",enabled)
  pane.set_shader_parameter("powder",env.detail.fields.powder)
  panes.append(pane)
 glass=material("344858",.23,.29)
 lit=material("c19867",.29,.17)
 lit.emission_enabled=true
 lit.emission=Color("f7bd78")
 lit.emission_energy_multiplier=.77
 trim=material("d6c9b2",.84)
 plaster=material("ffffff",.83)
 plaster.normal_enabled=true
 plaster.normal_texture=preload("res://world/market_market60_mineral_normal.png")
 plaster.normal_scale=.25
 plaster.uv1_triplanar=true
 plaster.uv1_scale=Vector3.ONE*.55
 tile=material("714739",.78)
 metal=material("303c43",.49,.47)
 var count=0
 var aliases=JSON.parse_string(FileAccess.get_file_as_string("res://v660/aliases.json"))
 for row in JSON.parse_string(FileAccess.get_file_as_string("res://v660/blocks.json")):
  if aliases.has(row[0]):continue
  row[1]=preload("res://v660/burek.gd").wall_ring(row[0],row[1])
  if row[0]=="D647":
   preload("res://v660/bastion.gd").open_square(world,row[1])
   continue
  if row[0]=="osm-913610792":continue
  if row[0]=="osm-910126414":
   preload("res://v660/bastion.gd").build(self)
  else:block(row)
  count+=1
 if not "--baseline-geometry" in OS.get_cmdline_user_args():preload("res://v660/infill.gd").build(self)
 preload("res://v660/eastern.gd").build(self)
 preload("res://v660/watok.gd").build(self)
 preload("res://v660/promenade.gd").build(self)
 preload("res://v660/carport.gd").build(self)
 preload("res://v660/bernard.gd").new().build(self)
 preload("res://v660/fixtures.gd").new().build(self)
 preload("res://v660/extensions.gd").build(self)
 preload("res://v660/shells.gd").attach(self)
 preload("res://v660/courtyards.gd").build(self)
 preload("res://v660/szeroka.gd").new().build(self)
 preload("res://v660/walowa.gd").new().build(self)
 preload("res://v660/walowa_east.gd").new().build(self)
 preload("res://v660/burek.gd").build(self)
 preload("res://v660/landmarks.gd").new().build(self,world)
 preload("res://v660/north.gd").build(self,world)
 if ResourceLoader.exists("res://v660/trees.gd"):load("res://v660/trees.gd").build(world,self)
 flush()
 if ResourceLoader.exists("res://v660/swit.gd") and load("res://v660/swit.gd").can_instantiate():
  for i in 3:world.get_node("K63/TW_Facade_%02d"%i).hide()
  load("res://v660/swit.gd").build(self)
 for lamp in find_children("*","OmniLight3D",true,false):
  night_lights.append([lamp,lamp.light_energy])
 print("TW660 sectors loaded ",count," footprints")
func _process(_dt):
 var level=smoothstep(.002,.56,maxf(a.dark,.64 if a.quick_dusk or a.city.settings.values.time==2 else .0))
 if absf(level-last_power)>.007 or (level==0. and last_power!=0.):
  last_power=level
  for pane in panes:pane.set_shader_parameter("evening",level)
  lit.emission_energy_multiplier=level*.77
  for bulb in street_glass:
   bulb[0].emission_energy_multiplier=level*bulb[1]
   bulb[0].albedo_color=Color("858984").lerp(bulb[2],level)
  for light in night_lights:
   if not is_instance_valid(light[0]):continue
   light[0].visible=level>.001
   light[0].light_energy=light[1]*level
 var snow=a.quick_dusk or a.city.settings.values.season==2
 var precipitation=2 if a.quick_dusk else int(a.city.settings.values.weather)
 if DisplayServer.get_name()!="headless":update_probes(int(a.city.settings.values.time)*16+int(snow)*8+precipitation)
 var moisture=[.04,.18,.74,1.][precipitation]
 if moisture!=surface_water:
  surface_water=moisture
  mat.set_shader_parameter("water",moisture)
 if snow!=winter:
  winter=snow
  for jets in summer_fountains:jets.visible=not winter
  mat.set_shader_parameter("winter",winter)
  for roof in roof_materials:roof.set_shader_parameter("winter",winter)
func height(x,z):
 return data[3*(clampi(roundi(x)-X,0,W-1)+W*clampi(roundi(z)-Z,0,H-1))]
func terrain(x0,z0):
 var w=mini(W-x0,49)
 var h=mini(H-z0,49)
 # Simplify distant cells, retaining every edge vertex to join detailed sectors.
 var sparse=true
 for dy in range(0,h,4):
  for dx in range(0,w,4):
   var offset=3*((z0+dy)*W+x0+dx)
   if data[offset+1]>-6. or data[offset+2]<0.:
    sparse=false
    break
  if not sparse:break
 var verts=PackedVector3Array()
 var uv=PackedVector2Array()
 var norms=PackedVector3Array()
 var indices=PackedInt32Array()
 for j in h:
  for i in w:
   if sparse and i>0 and i<w-1 and j>0 and j<h-1 and (i%6!=0 or j%6!=0):continue
   var k=3*((j+z0)*W+i+x0)
   var x=X+x0+i
   var z=Z+z0+j
   verts.append(Vector3(x,data[k],z))
   uv.append(Vector2(data[k+1],data[k+2] if data[k+2]>=0 else -1.-data[k+2]))
   norms.append(Vector3(height(x-1,z)-height(x+1,z),2,height(x,z-1)-height(x,z+1)).normalized())
   if sparse or i==0 or j==0:continue
   if data[k+2]<0 and data[k-1]<0 and data[k+2-3*W]<0 and data[k-1-3*W]<0:continue
   var m=j*w+i
   indices.append_array(PackedInt32Array([m-w-1,m-w,m,m-w-1,m,m-1]))
 if sparse:
  var size=Vector2i(w,h)
  if not sparse_indices.has(size):
   var polygon=PackedVector2Array()
   for v in verts:polygon.append(Vector2(v.x-verts[0].x,v.z-verts[0].z))
   var tri=Geometry2D.triangulate_delaunay(polygon)
   for k in range(0,tri.size(),3):
    var a=polygon[tri[k]]
    if (polygon[tri[k+1]]-a).cross(polygon[tri[k+2]]-a)<0.:
     var tmp=tri[k+1]
     tri[k+1]=tri[k+2]
     tri[k+2]=tmp
   sparse_indices[size]=tri
  indices=sparse_indices[size]
 if indices.is_empty():return
 var arrays=[]
 arrays.resize(Mesh.ARRAY_MAX)
 arrays[Mesh.ARRAY_VERTEX]=verts
 arrays[Mesh.ARRAY_NORMAL]=norms
 arrays[Mesh.ARRAY_TEX_UV]=uv
 arrays[Mesh.ARRAY_INDEX]=indices
 var mesh=ArrayMesh.new()
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 var n=MeshInstance3D.new()
 n.name="Public_%d_%d"%[x0,z0]
 n.mesh=mesh
 n.material_override=mat
 n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(n)
 n.create_trimesh_collision()
 n.get_child(0).get_child(0).shape.backface_collision=true
func barrier(p,size):
 var body=StaticBody3D.new()
 var shape=CollisionShape3D.new()
 shape.shape=BoxShape3D.new()
 shape.shape.size=size
 add_child(body)
 body.add_child(shape)
 body.position=p
 return body
func material(c,r,m=0.):
 var q=StandardMaterial3D.new()
 q.albedo_color=Color(c)
 q.roughness=r
 q.metallic=m
 q.cull_mode=BaseMaterial3D.CULL_DISABLED
 q.vertex_color_use_as_albedo=true
 q.vertex_color_is_srgb=true
 return q
func box(pos:Vector3,size:Vector3,m,yaw=0.,color=Color.WHITE,rx=0.,rz=0.):
 var key=Vector3i(floori(pos.x/48.),floori(pos.z/48.),m.get_instance_id() & 0x7fffffff)
 if not batches.has(key):batches[key]=[m,[],[]]
 var b=batches[key]
 b[1].append(Transform3D(Basis.from_euler(Vector3(rx,yaw,rz)).scaled_local(size),pos))
 b[2].append(color)
func flush():
 for key in batches:
  var b=batches[key]
  var mm=MultiMesh.new()
  mm.transform_format=MultiMesh.TRANSFORM_3D
  mm.use_colors=true
  mm.mesh=BoxMesh.new()
  mm.mesh.size=Vector3.ONE
  mm.mesh.material=b[0]
  mm.instance_count=b[1].size()
  for i in b[1].size():
   mm.set_instance_transform(i,b[1][i])
   mm.set_instance_color(i,b[2][i])
  var mesh=MultiMeshInstance3D.new()
  mesh.multimesh=mm
  mesh.visibility_range_end=148.
  mesh.visibility_range_end_margin=12.
  add_child(mesh)
 batches.clear()

func block(row):
 var kiosks=preload("res://v660/kiosks.gd")
 kiosks.configure(row)
 var pts=PackedVector2Array()
 var signed_area=0.
 var seed_id=absi(hash(row[0]))
 var rng=RandomNumberGenerator.new()
 rng.seed=seed_id
 for pt in row[1]:
  var q=Vector2(pt[0],pt[1])
  if pts.is_empty() or pts[-1].distance_to(q)>.015:pts.append(q)
 if pts.size()<3:return
 for i in pts.size():signed_area+=pts[i-1].cross(pts[i])
 var base=row[2] if row[6]!="OSM" else height(pts[0].x,pts[0].y)
 var top=base+maxf(2.5,row[3])
 var regular_levels=int(row[5]) if row[5]>0 else clampi(roundi(row[3]/3.55),1,6)
 var wall_color=Color(["cdafa0","dbc89d","c4c5b7","caaf87","cab99c","cbb7ad","b5b4ac","c5b596"][seed_id%8])
 var styles={"D650":["e5d6b3",2],"D651":["e7be68",3],"D706":["e6d9af",2],"D709":["e2dcc8",2],"DDE6":["e4cc86",3],"DD17":["dbbcb0",3],"D828":["e3d6af",3],"DCF9":["cdb5a8",3],"DCFA":["eedda4",3],"DDB2":["d8ccae",3],"D76E":["dedacd",2],"E08C":["e6dfc9",2],"DB79":["d6a195",3],"DB78":["dec8b6",3],"DB77":["efd9aa",2]}
 if row[6]=="PLAN":
  wall_color=Color(row[9])
  if row[10] in ["stone","cornice"]:styles[row[0]]=[row[9],regular_levels]
 if row[0] in styles:
  wall_color=Color(styles[row[0]][0])
  regular_levels=styles[row[0]][1]
 var body=StaticBody3D.new()
 body.name="Lot_"+row[0]
 add_child(body)
 var faces=PackedVector3Array()
 if row[0]=="E0B4":preload("res://v660/basztowa.gd").build(self)
 for i in pts.size():
  var u=pts[i-1]
  var v=pts[i]
  var l=u.distance_to(v)
  if l<.02:continue
  var axis=Vector3(v.x-u.x,0,v.y-u.y).normalized()
  var front=Vector3(axis.z,0,-axis.x)*signf(signed_area)
  var yaw=atan2(-axis.z,axis.x)
  var mid=Vector3((u.x+v.x)*.5,0,(u.y+v.y)*.5)
  var y=height(mid.x,mid.z)
  var low=minf(minf(height(u.x,u.y),height(v.x,v.y)),minf(base,y))-.55
  for step in range(1,ceili(l)):
   var sample=u.lerp(v,step/l)
   low=minf(low,height(sample.x,sample.y)-.55)
  var eave=top
  var levels=regular_levels
  if row.size()>8 and row[8].size()==pts.size() and i<row[8].size() and float(row[8][i])>1.85:
   eave=base+float(row[8][i])
   if row[5]==0 and not styles.has(row[0]):levels=clampi(roundi((eave-y)/3.48),1,6)
  if row[0] in ["D64A","DAC2"]:levels=3
  if row[0]=="DD15" and i in [2,3,4,5]:levels=2
  var high=maxf(y+2.35,eave)
  var a0=Vector3(u.x,low,u.y)
  var b0=Vector3(v.x,low,v.y)
  var c0=Vector3(v.x,high,v.y)
  var d0=Vector3(u.x,high,u.y)
  if row[0]=="E0B4" and i in [4,5,11,12]:
   preload("res://v660/basztowa.gd").edge(self,Vector3(u.x,0.,u.y),Vector3(v.x,0.,v.y),low,high,front,yaw,i,wall_color)
   continue
  if kiosks.small(row[0]):
   kiosks.panel(self,row[0],i,mid,axis,front,l,yaw,base)
   if row[0]==kiosks.CANOPY:continue
   faces.append_array(PackedVector3Array([a0,b0,c0,a0,c0,d0]))
   continue
  faces.append_array(PackedVector3Array([a0,b0,c0,a0,c0,d0]))
  box(mid+Vector3.UP*(low+high)*.5+front*.016,Vector3(l,high-low,.11),plaster,yaw,wall_color)
  if row.size()==10 and row[9]=="yard660":
   var service=preload("res://v660/yards.gd")
   if i not in service.FACES[row[0]]:continue
   if levels==1:
    service.panel(self,row[0],i,mid,axis,front,l,yaw,high,levels)
    continue
  if row[0]=="0755" and i in [0,1,2,18]:continue
  if row[0]=="osm-221182870" and i in [0,4,5]:continue
  if row[0]=="E3A8" and i in [0,1,7]:continue
  # Preserve the survey segments for collision and roof geometry. On
  # courtyard returns only expose bays on the unshared part of a wall.
  if row[0].begins_with("twLE") or row[0].begins_with("twGH"):
   if load("res://v660/edgeview.gd").party(row[0],i):continue
   if i==1 and row[0] in ["twLE06","twLE07"]:
    var skip=16.09 if row[0]=="twLE06" else 13.03
    mid+=axis*skip*(.5 if row[0]=="twLE06" else -.5)
    l-=skip
    y=height(mid.x,mid.z)
  if row[0] in ["DB75","E14A","E148","E149"] and i==1:continue
  if row[0]=="DB75" and i in [0,18]:continue
  if row[0]=="DB76" and i in [0,8,9,10] and front.z>.57:continue
  if row[0] in ["E3B3","E3B4","E424","DDC3","E2B5"]:continue
  if row[0] in ["DCF0","DCF1","DCEF"] and front.z<-.83:continue
  if row[0]=="DD15" and i in [4,5]:continue
  if row[0]=="D64B" and i in [3,4,5,6]:continue
  if row[0]=="D64D" and i==2:continue
  # The rear wing of Kapitulna 9 shares both party walls. No blind windows.
  if row[0]=="D72C" and i in [9,10] and preload("res://v660/museum.gd").HAS_ANNEX:continue
  if row[0]=="D64A" and i in [2,3,4,5]:continue
  if row[0]=="DAC2" and i in range(2,13):continue
  if row[0]=="DABB" and i in [4,5,6,7,8,9,10]:continue
  if row[0]=="DABA" and i in [3,4,5,6,7,8,9]:continue
  if row[0]=="D709" and i==2:continue
  if row[0]=="D706" and front.z>.84 and mid.z> -246.:continue
  if row[0]=="D651" and front.z>.87 and mid.z> -249.:continue
  if row[0]=="D650" and front.z>.89 and mid.z> -251.:continue
  # Leave party walls solid where the cadastral lines meet adjoining wings.
  if row[0]=="osm-213811542" and i==0:continue
  if row[0]=="osm-213811823" and i in [0,1,2,3,6]:continue
  if row[0]=="osm-999704095" and i in [0,3,4]:continue
  if row[0]=="osm-999704096" and i in [3,4,5,6]:continue
  if l<2.1:continue
  box(mid+Vector3.UP*(high-.17)+front*.105,Vector3(l+.08,.26,.23),trim,yaw)
  box(mid+Vector3.UP*(y+.17)+front*.095,Vector3(l,.61,.16),plaster,yaw,wall_color.darkened(.41))
  var close_street=mid.x>250. or mid.z>23. or mid.z< -168.
  if close_street and l>4.2 and high-y>3.97:
   var edge_pos=mid-axis*(l*.5-.24)
   box(edge_pos+Vector3.UP*(high+y)*.5+front*.19,Vector3(.107,high-y,.117),metal,yaw)
   for band in range(1,int(high-y),2):
    box(edge_pos+Vector3.UP*(y+band)+front*.185,Vector3(.151,.073,.162),metal,yaw)
   if l>6. or row[0] in styles:
    wall_lamp(edge_pos+Vector3.UP*(y+3.41)+axis*.44,axis,front,yaw)
   if row[0] in styles:
    for band in 8:
     box(mid+Vector3.UP*(y+.49+.328*band)+front*.078,Vector3(l,.027,.039),plaster,yaw,wall_color.darkened(.38))
    box(mid+Vector3.UP*(high-.46)+front*.171,Vector3(l,.09,.263),trim,yaw)
  var pitch=(high-y)/levels
  if pitch<2.12:
   levels=maxi(1,floori((high-y)/2.12))
   pitch=(high-y)/levels
  var bays=maxi(1,roundi(l/rng.randf_range(2.65,3.8)))
  var door=clampi(seed_id%bays,0,bays-1)
  if row[0]=="DDDE" and i==1:
   bays=5
   door=1
  if row[0]=="osm-213811542" and i==1:
   bays=3
   door=1
  if row[0]=="osm-999704095" and i==1:door=0
  for floor_num in levels:
   var edge=y+pitch*floor_num
   if floor_num==1:box(mid+Vector3.UP*edge+front*.16,Vector3(l,.17,.26),trim,yaw)
   for j in bays:
    if row[0]=="DDDE" and i==1 and floor_num==0 and j==1:continue
    var entry=floor_num==0 and door==j and (l>4.5 or (row[0]=="osm-999704095" and i==1))
    var w=minf((l/bays)*.62,1.51 if entry else 1.24)
    var h=minf(pitch*.79,2.52) if entry else minf(pitch*.54,1.93)
    var pos=mid+axis*((j+.5)*l/bays-l*.5)+Vector3.UP*(edge+(h*.5 if entry else pitch*.51))
    # A long wall on a hill has a single cornice but the bottom openings
    # must clear the *local* pavement. Align thresholds without lifting the eave.
    if floor_num==0:
     var pavement=pos+front*.52
     var threshold=preload("res://v660/promenade.gd").floor_sample(self,pavement)
     var side_grade=maxf(preload("res://v660/promenade.gd").floor_sample(self,pavement-axis*w*.58),preload("res://v660/promenade.gd").floor_sample(self,pavement+axis*w*.58))
     var sill=maxf(pos.y-h*.5,side_grade+.532)
     if entry:sill=threshold-.036
     if not entry and side_grade-y>.21:sill=side_grade+.538
     var limit=y+pitch-.297
     h=minf(h,limit-sill)
     if h<(.86 if not entry else 1.852):continue
     pos.y=sill+h*.5
    box(pos+front*.104,Vector3(w+.24,h+.22,.15),trim,yaw)
    box(pos+front*.19,Vector3(w+.025,h+.035,.05),metal,yaw)
    box(pos+front*.222,Vector3(w-.11,h-.13,.023),panes[1 if rng.randf()<.32 else 0],yaw)
    box(pos+front*.246,Vector3(.058,h,.046),metal,yaw)
    box(pos+front*.244+Vector3.UP*h*.19,Vector3(w,.055,.047),metal,yaw)
    var gateway=row[0].begins_with("twLE") or row[0].begins_with("twSZ") and int(row[0].substr(4))>=56
    if gateway and floor_num==0:
     load("res://v660/edgeview.gd").detail(self,row[0],pos,front,axis,w,h,yaw,entry,floor_num,j)
    elif entry:decorated_door(pos,front,axis,w,h,yaw,wall_color)
    if row[0] in styles and not entry:
     box(pos+Vector3.UP*(h*.5+.196)+front*.17,Vector3(w+.43,.127,.275),trim,yaw)
     if floor_num==1 and j==bays/2 and row[0] in ["DB79","DB78","D828"] and l>6.:balcony(pos-Vector3.UP*h*.58,axis,front,yaw,w+.46)
    if row[6]=="PLAN" and not entry:
     if row[10]=="modern" and j%2==0 and floor_num>=1:
      balcony(pos-Vector3.UP*h*.58,axis,front,yaw,w+.23)
     if row[10]=="stone" and floor_num==1:
      for side in [-1,1]:
       box(pos+axis*side*.389+Vector3.UP*(h*.5+.352)+front*.212,Vector3(.874,.114,.241),trim,yaw,Color.WHITE,0.,-.342*side)
     if row[10]=="house":
      for side in [-1,1]:
       box(pos+axis*side*(w*.5+.24)+front*.15,Vector3(.294,h+.06,.125),plaster,yaw,wall_color.darkened(.47))
    if not entry:box(pos+front*.235-Vector3.UP*(h*.5+.105),Vector3(w+.29,.119,.32),trim,yaw)
 if faces.size():
  var cs=CollisionShape3D.new()
  cs.shape=ConcavePolygonShape3D.new()
  cs.shape.set_faces(faces)
  cs.shape.backface_collision=true
  body.add_child(cs)
 if row[6]=="OSM":
  var indices=Geometry2D.triangulate_polygon(pts)
  if indices.is_empty():return
  var st=SurfaceTool.new()
  st.begin(Mesh.PRIMITIVE_TRIANGLES)
  for i in indices:
   st.set_normal(Vector3.UP)
   st.add_vertex(Vector3(pts[i].x,top,pts[i].y))
  var roof=MeshInstance3D.new()
  roof.mesh=st.commit()
  roof.material_override=tile
  body.add_child(roof)

func wall_lamp(m,axis,front,yaw):
 var p=m+front*.73
 box(m+front*.19,Vector3(.155,.56,.091),metal,yaw)
 box(m+front*.49+Vector3.UP*.13,Vector3(.068,.056,.71),metal,yaw)
 box(p-Vector3.UP*.21,Vector3(.225,.399,.225),lit,yaw)
 for side in [-1,1]:
  for flank in [-1,1]:box(p-Vector3.UP*.21+front*.117*side+axis*.117*flank,Vector3(.023,.42,.023),metal,yaw)
 for i in 4:
  box(p+Vector3.UP*(.03+i*.041),Vector3(.418-i*.08,.05,.418-i*.08),metal,yaw)
 box(p-Vector3.UP*.44,Vector3(.307,.084,.307),metal,yaw)
 var light=OmniLight3D.new()
 light.light_color=Color("ffbf7e")
 light.omni_range=7.6
 light.light_energy=2.2
 light.omni_attenuation=1.44
 light.distance_fade_enabled=true
 light.distance_fade_begin=28.
 light.distance_fade_length=22.
 light.position=p-Vector3.UP*.61+front*.31
 add_child(light)
func decorated_door(p,front,axis,w,h,yaw,shade):
 box(p+front*.26,Vector3(w-.04,h,.056),plaster,yaw,shade.darkened(.68))
 for i in [-1,1]:
  for j in [-1,1]:
   var q=p+front*.308+axis*w*i*.22+Vector3.UP*h*j*.218
   box(q,Vector3(w*.39,h*.396,.04),plaster,yaw,shade.darkened(.50))
   box(q+front*.031,Vector3(w*.34,h*.344,.031),plaster,yaw,shade.darkened(.61))
  box(p+axis*.112*i+front*.364-Vector3.UP*.04,Vector3(.036,.257,.069),trim,yaw)
 box(p+Vector3.UP*(h*.5+.12)+front*.164,Vector3(w+.42,.18,.28),trim,yaw)
 box(p+front*.3-Vector3.UP*(h*.5-.035),Vector3(w+.32,.1,.56),plaster,yaw,Color("858179"))
func balcony(p,axis,front,yaw,w):
 box(p+front*.59,Vector3(w+.46,.163,1.08),trim,yaw)
 for i in [-1,1]:
  box(p+front*.42+axis*i*w*.34-Vector3.UP*.204,Vector3(.147,.301,.763),trim,yaw)
  box(p+front*.60+axis*i*(w*.5+.14)+Vector3.UP,Vector3(.055,.059,1.01),metal,yaw)
 for k in 17:
  box(p+axis*(k-8)*(w+.28)/16.+front*1.08+Vector3.UP*.53,Vector3(.027,.922,.027),metal,yaw)
 for h in [.15,.84,1.]:
  box(p+front*1.08+Vector3.UP*h,Vector3(w+.32,.046,.054),metal,yaw)
