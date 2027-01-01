extends Node3D
var mat=ShaderMaterial.new()
var a
var data:PackedFloat32Array
var west
const MOS_TERRAIN=preload("res://v660/moscickiego/terrain.gd")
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
var canopies=[]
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
var street_correction={}
func setup(env,loader=null):
 set_process(false)
 a=env
 name="OldTownEast"
 var world=env.city.get_parent()
 if loader:await loader.stage(37,"Ukształtowanie terenu")
 var f=FileAccess.open("res://v660/terrain.bin",FileAccess.READ)
 var dims=f.get_buffer(16).to_int32_array()
 X=dims[0]
 Z=dims[1]
 W=dims[2]
 H=dims[3]
 data=f.get_buffer(f.get_length()-16).to_float32_array()
 MOS_TERRAIN.connect_grid(self)
 street_correction=preload("res://v660/strusinska_grade.gd").correct(self)
 MOS_TERRAIN.sowinskiego(self)
 MOS_TERRAIN.convent_court(self)
 MOS_TERRAIN.corner24(self)
 MOS_TERRAIN.passage26(self)
 MOS_TERRAIN.courtyard28(self)
 MOS_TERRAIN.corner30(self)
 # DD3F. The grass crest obscured even the roof of the low hotel
 # connector. Match the retained wall650_1793, leaving both streets alone.
 var wing_changes=0
 var wing=[Vector2(-759.21,355.44),Vector2(-764.76,342.62),Vector2(-727.87,316.58),Vector2(-733.33,308.73),Vector2(-733.54,307.86),Vector2(-719.35,305.05),Vector2(-719.57,303.91),Vector2(-678.94,296.22)]
 for z in range(272,371):
  for x in range(-784,-663):
   var k=3*((z-Z)*W+x-X)
   if data[k+2]<0.:continue
   var point=Vector2(x,z)
   var dist=INF
   for i in range(1,wing.size()):
    dist=minf(dist,point.distance_to(Geometry2D.get_closest_point_to_segment(point,wing[i-1],wing[i])))
   if dist>=22.:continue
   var original=data[k]
   # The first riser at z=302.01 has base -13.241. The full front
   # including both ends must stay open below the glazed shop sill.
   var grade=-12.894-.358*(1.-smoothstep(8.,23.,point.distance_to(Vector2(-723.66,304.176))))
   if original<=grade:continue
   data[k]=lerpf(grade,original,smoothstep(5.15,22.,dist))
   street_correction[Vector2i(x,z)]=original-data[k]
   wing_changes+=1
 print("TW660 Tarnovia yard ",wing_changes)
 # The loading apron ends under its fence. Blend the northern pavement
 # into it to keep a single walkable surface in front of E190.
 for z in range(160,170):
  for x in range(-575,-513):
   var k=3*((z-Z)*W+x-X)
   if data[k+2]<0. or data[k]>=-12.272:continue
   var w=smoothstep(-574.,-570.,x)*smoothstep(514.,517.,-x)*smoothstep(160.9,165.6,z)
   if w<=0.:continue
   var before=data[k]
   data[k]=lerpf(before,-12.272,w)
   street_correction[Vector2i(x,z)]=before-data[k]
 # Kościuszki 9, DA65 and DD40. The old DEM rises above the annex.
 # Blend between the GUGiK ground rings and the preserved southern
 # sidewalk before building the collision mesh and infill foundations.
 var annex_changes=0
 var peak_annex=0.
 for z in range(214,273):
  for x in range(-682,-576):
   var k=3*((z-Z)*W+x-X)
   if data[k+2]<0.:continue
   var weight=smoothstep(-682.,-659.,x)*smoothstep(576.,600.,-x)*smoothstep(214.,227.,z)*smoothstep(-273.,-254.,-z)
   var grade=lerpf(-12.901,-12.678,smoothstep(-645.,-598.,x))
   if weight<=0. or data[k]<=grade:continue
   var old=data[k]
   data[k]=lerpf(old,grade,weight)
   var diff=old-data[k]
   if diff<=0.:continue
   street_correction[Vector2i(x,z)]=diff
   annex_changes+=1
   peak_annex=maxf(peak_annex,diff)
 print("TW660 Kosciuszki correction ",annex_changes," ",peak_annex)
 # E810, Krótka 3. Outlier samples up to 2.9 m above the adjoining
 # lanes formed spikes through the masonry. Use the two unchanged strips
 # at z=-37 and -28. Terrain triangles and collision use the same vertices.
 var fixed=0
 var max_rise=0.
 for x in range(158,173):
  var near_k=3*((-37-Z)*W+x-X)
  var far_k=near_k+27*W
  for j in range(1,9):
   var k=near_k+3*W*j
   var grade=lerpf(data[near_k],data[far_k],j/9.)
   if data[k]>grade+.115:
    data[k]=grade
    fixed+=1
   max_rise=maxf(max_rise,data[k]-grade)
 print("TW660 E810 DEM ",fixed," ",max_rise)
 # Krakowska church steps. Remove positive DEM spikes only within the surveyed
 # stair and landing strip, following the pavement's gradient at the same X.
 for x in range(-619,-600):
  var base_y=height(x,356)
  for z in range(358,373):
   var depth=.589*(x+609.52205)+.808*(z-365.8926)
   if depth< -3.60 or depth>1.40:continue
   var k=3*((z-Z)*W+x-X)
   if data[k]>base_y+.001:data[k]=base_y
 mat.shader=preload("res://v660/paving.gdshader")
 mat.set_shader_parameter("stone",preload("res://world/district_setts.jpg"))
 mat.set_shader_parameter("slabs",preload("res://world/district_walk41.jpg"))
 mat.set_shader_parameter("powder",env.detail.fields.powder)
 var clip=Shader.new()
 clip.code="""shader_type spatial;
 varying vec2 world_xz;
 void vertex(){world_xz=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
 void fragment(){
 if(world_xz.x>=-1936. && world_xz.x<=-879.8 && world_xz.y>=-402. && world_xz.y<=174.)discard;
 if(world_xz.x>-879.8 && world_xz.x<702.9 && world_xz.y>-449.8 && world_xz.y<688.9)discard;
 ALBEDO=vec3(.31,.35,.37);
 }"""
 var distant=ShaderMaterial.new()
 distant.shader=clip
 for n in world.get_node("Krakowska").find_children("terrain650_*","MeshInstance3D",true,false):
  var bounds=n.global_transform*n.get_aabb()
  if bounds.end.x<=X and (bounds.end.x<=west.X or bounds.end.z<west.Z or bounds.position.z>west.Z+west.H-1):continue
  n.material_override=distant
  # The legacy meshes also carry seasonal surface overrides. Release the
  # shared clip while their surface materials are still owned by the mesh.
  n.tree_exiting.connect(func():n.material_override=null,CONNECT_ONE_SHOT)
 preload("res://v660/grade.gd").align(self,world)
 preload("res://v660/moscickiego/bay.gd").build(self,world.get_node("Krakowska"))
 # DECF uses both entrance panes and the illuminated canopy during construction.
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
 preload("res://v660/decf.gd").build(self,world)
 preload("res://v660/church_steps.gd").rebuild(world)
 preload("res://v660/motion_bollards.gd").relocate(world)
 preload("res://v660/tertil.gd").trim_arcade(self)
 preload("res://v660/square.gd").court_grade(self)
 var stones=world.get_node("Rynek/Market stones")
 for i in stones.mesh.get_surface_count():
  var code=stones.mesh.surface_get_material(i).resource_name
  if code=="context earth60":stones.set_surface_override_material(i,distant)
  if code=="paving band60":
   var joint=material("909198",.89)
   stones.set_surface_override_material(i,joint)
 # Finish the public mesh and its collision surface at the same grade.
 # Keep the original survey as the datum for roofs, walls and door sills.
 var surveyed=prepare_landings()
 MOS_TERRAIN.courtyard(self,surveyed)
 preload("res://v660/bima.gd").landing(self,surveyed)
 for z in range(0,H-1,48):
  for x in range(0,W-1,48):
   if loader and loader.budget_spent():await loader.stage(40.+11.*z/H,"Nawierzchnie ulic i chodników")
   terrain(x,z)
 await MOS_TERRAIN.build(self,loader)
 for sample_index in surveyed:data[sample_index]=surveyed[sample_index]
 tarnovia_entrance()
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
 for e in [[X,Z,W,.4],[X,Z+H-2,W,.4],[X+W-2,Z,.4,H]]:
  barrier(Vector3(e[0]+e[2]/2.,0,e[1]+e[3]/2.),Vector3(e[2],55,e[3]))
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
 var blocks=JSON.parse_string(FileAccess.get_file_as_string("res://v660/blocks.json"))
 var square={}
 for row in blocks:
  if row[0] in ["DDDE","osm-913610792"]:
   var outline=PackedVector2Array()
   for point in row[1]:outline.append(Vector2(point[0],point[1]))
   square[row[0]]=outline
 for row in blocks:
  if loader and loader.budget_spent():await loader.stage(51.+5.*count/blocks.size(),"Pierzeje Starego Miasta")
  if aliases.has(row[0]):continue
  row[1]=preload("res://v660/burek.gd").wall_ring(row[0],row[1])
  if row[0]=="D647":
   preload("res://v660/bastion.gd").open_square(world,row[1])
   continue
  if row[0]=="osm-913610792":continue
  if row[0]=="osm-910126414":
   preload("res://v660/bastion.gd").build(self,square)
  elif row[0]=="E7C8":preload("res://v660/bima.gd").new().build(self)
  else:block(row)
  count+=1
 if not "--baseline-geometry" in OS.get_cmdline_user_args():await preload("res://v660/infill.gd").build(self,loader)
 if loader:await loader.stage(65,"Dachy wschodnich kwartałów")
 await preload("res://v660/eastern.gd").build(self,loader)
 await preload("res://v660/moscickiego/survey.gd").build(self,[],loader)
 await finish_joinery(loader)
 preload("res://v660/ogrod22.gd").new().build(self)
 preload("res://v660/kreta10.gd").new().build(self)
 preload("res://v660/zydowska19.gd").new().build(self)
 preload("res://v660/zydowska17.gd").new().build(self)
 preload("res://v660/zakatna19.gd").new().install(self)
 preload("res://v660/pilznenska5.gd").new().install(self)
 preload("res://v660/pilznenska3.gd").new().install(self)
 preload("res://v660/wekslarska6.gd").new().install(self)
 preload("res://v660/wekslarska4.gd").new().install(self)
 preload("res://v660/wekslarska9.gd").new().install(self)
 preload("res://v660/wekslarska11.gd").new().install(self)
 preload("res://v660/wekslarska13.gd").new().install(self)
 preload("res://v660/wekslarska15.gd").new().install(self)
 preload("res://v660/florence.gd").new().build(self)
 preload("res://v660/zydowska16.gd").new().build(self)
 preload("res://v660/zydowska12.gd").new().build(self)
 preload("res://v660/zydowska8.gd").new().build(self)
 preload("res://v660/wekslarska19.gd").new().build(self)
 preload("res://v660/wekslarska17.gd").new().build(self)
 preload("res://v660/waska.gd").new().build(self,preload("res://v660/waska.gd").LOTS.keys())
 if not "--baseline-geometry" in OS.get_cmdline_user_args():preload("res://v660/pilznenska4.gd").new().build(self)
 if loader:await loader.stage(74,"Aleje i przejścia")
 preload("res://v660/watok.gd").build(self)
 preload("res://v660/promenade.gd").build(self)
 preload("res://v660/moscickiego/street.gd").furniture(self)
 preload("res://v660/carport.gd").build(self)
 preload("res://v660/bernard.gd").new().build(self)
 if loader:await loader.stage(76,"Mała architektura")
 preload("res://v660/fixtures.gd").new().build(self)
 preload("res://v660/extensions.gd").build(self)
 if loader:await loader.stage(78,"Oficyny i podwórza")
 preload("res://v660/shells.gd").attach(self)
 preload("res://v660/courtyards.gd").build(self)
 preload("res://v660/planty_ticket.gd").new().build(self)
 if loader:await loader.stage(79,"Pasaże i podcienia")
 preload("res://v660/tertil.gd").new().build(self)
 preload("res://v660/rynek5_bay.gd").build(self,world)
 preload("res://v660/rynek5_ground.gd").build(self,world)
 preload("res://v660/rynek2_wing.gd").build(self,world)
 preload("res://v660/szeroka.gd").new().build(self)
 if loader:await loader.stage(81,"Kamienice przy Wałowej")
 preload("res://v660/walowa.gd").new().build(self)
 preload("res://v660/walowa_east.gd").new().build(self)
 preload("res://v660/walowa_39.gd").new().build(self)
 preload("res://v660/hungarian_square.gd").new().build(self)
 if loader:await loader.stage(82,"Targowisko Burek")
 await preload("res://v660/burek.gd").build(self,loader)
 if loader:await loader.stage(83,"Zabytki")
 preload("res://v660/landmarks.gd").new().build(self,world)
 if loader:await loader.stage(83,"Północna pierzeja Rynku")
 await preload("res://v660/north.gd").build(self,world,loader)
 if loader:await loader.stage(84,"Rynek i okolice")
 load("res://v660/square.gd").new().streets(self)
 load("res://v660/kopernika.gd").new().streets(self)
 load("res://v660/schody.gd").new().streets(self)
 if loader:await loader.stage(85,"Dawna dzielnica żydowska")
 load("res://v660/zydowska.gd").new().streets(self)
 load("res://v660/kreta.gd").new().streets(self)
 load("res://v660/zydowska9.gd").new().street9(self)
 load("res://v660/stara.gd").new().seven(self)
 load("res://v660/walowa21.gd").new().streets(self)
 load("res://v660/targowa.gd").new().streets(self)
 load("res://v660/sowinskiego.gd").new().streets(self)
 load("res://v660/rybna.gd").new().streets(self)
 preload("res://v660/kapitulna_posts.gd").new().street(self)
 load("res://v660/setbacks.gd").new().attach(self,"D656",.645)
 if loader:await loader.stage(86,"Szyldy i bramy")
 load("res://v660/marzenie.gd").new().streets(self)
 load("res://v660/glowackiego.gd").new().streets(self)
 if loader and loader.budget_spent():await loader.stage(86,"Szyldy i bramy")
 load("res://v660/savings.gd").new().streets(self)
 load("res://v660/shop_letters.gd").new().streets(self)
 if loader and loader.budget_spent():await loader.stage(86,"Szyldy i bramy")
 load("res://v660/narutowicza.gd").new().streets(self)
 load("res://v660/kazimierza.gd").new().streets(self)
 if loader:await loader.stage(87,"Zaplecza sklepów")
 load("res://v660/service_yards.gd").new().streets(self)
 load("res://v660/krasinskiego.gd").new().streets(self)
 load("res://v660/oskar.gd").new().streets(self)
 if loader:await loader.stage(88,"Drzewa i skwery")
 if ResourceLoader.exists("res://v660/trees.gd"):await load("res://v660/trees.gd").build(world,self,loader)
 flush()
 if loader:await loader.stage(91,"Zabudowa Krakowskiej")
 if ResourceLoader.exists("res://v660/swit.gd") and load("res://v660/swit.gd").can_instantiate():
  for i in 3:world.get_node("K63/TW_Facade_%02d"%i).hide()
  load("res://v660/swit.gd").build(self)
  preload("res://v660/e191.gd").build(self)
 for lamp in find_children("*","OmniLight3D",true,false):
  night_lights.append([lamp,lamp.light_energy])
 set_process(true)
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
  for canopy in canopies:canopy.visible=not winter
  mat.set_shader_parameter("winter",winter)
  for roof in roof_materials:roof.set_shader_parameter("winter",winter)
func grade_delta(x,z):
 return street_correction.get(Vector2i(roundi(x),roundi(z)),0.)

func height(x,z):
 if west and x<X and z>=west.Z and z<=west.Z+west.H-1:return west.height(x,z)
 return data[3*(clampi(roundi(x)-X,0,W-1)+W*clampi(roundi(z)-Z,0,H-1))]
func prepare_landings():
 var saved={}
 var revised={}
 var groups=JSON.parse_string(FileAccess.get_file_as_string("res://v660/threshold_grades.json"))
 for slot in groups:
  for row in groups[slot]:
   var idx=3*((int(row[1])-Z)*W+int(row[0])-X)
   if idx<0 or idx+2>=data.size() or saved.has(idx) or absf(data[idx]-row[2])>.0001 or absf(row[3]-row[2])>.341 or data[idx+1]>=-6. or data[idx+2]<0.:
    push_error("Changed survey near "+slot)
    return {}
   saved[idx]=data[idx]
   revised[idx]=row[3]
 # DD3D lies at the edge of the hotel cut, on an existing 80% slope.
 # Check against the post-cut surface before fitting its wider approach.
 var bank=JSON.parse_string(FileAccess.get_file_as_string("res://v660/tarnovia_bank.json"))
 for vertex in bank:
  var at=3*((int(vertex[1])-Z)*W+int(vertex[0])-X)
  var distance=Vector2(vertex[0],vertex[1]).distance_to(Vector2(-753.09,302.768))
  if distance>4.26 or at<0 or at+2>=data.size() or saved.has(at) or absf(data[at]-vertex[2])>.0001 or absf(vertex[3]-vertex[2])>.501 or data[at+1]>=-6. or data[at+2]<0.:
   push_error("Changed survey on Tarnovia bank")
   return {}
  saved[at]=data[at]
  revised[at]=vertex[3]
 for idx in revised:data[idx]=revised[idx]
 if measuring:print("TW660 bank landing ",JSON.stringify([bank.size()]))
 if measuring:print("TW660 graded landings ",JSON.stringify([groups.size(),saved.size()-bank.size()]))
 return saved

func terrain(x0,z0):
 var w=mini(W-x0,49)
 var h=mini(H-z0,49)
 # Simplify distant cells, retaining every edge vertex to join detailed sectors.
 # The western bank beside 1161 falls by .46 m per metre. Six-metre
 # sparsification cuts across its toe and buries the two lower sills.
 # Use the same one-metre cells as promenade.floor_sample for this tile.
 # Keep the approaches to 43 and 45 and the parking surface on the surveyed grid.
 var detailed=Rect2i(X+x0,Z+z0,w,h).intersects(Rect2i(-936,-25,59,103))
 var sparse=not detailed and not (x0==768 and z0==768)
 for dy in range(0,h,4):
  if not sparse:break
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
func tarnovia_entrance():
 # Eight risers of the imported mesh are visible only. Ramp through
 # the tread centres, extending half a tread beyond the bottom nose.
 var a0=Vector3(-726.7158,-13.252,303.22)
 var b0=Vector3(-720.6143,-13.252,302.0117)
 var axis=(b0-a0).normalized()
 var forward=axis.cross(Vector3.UP)
 var frame=Basis(axis,Vector3.UP,forward)
 var unit=Vector2(.06177,.31194).length()
 var start=(a0+b0)*.5-forward*unit*.56
 var finish=(a0+b0)*.5+forward*unit*7.+Vector3.UP*1.2451
 var pitch=atan2(1.2451,unit*7.56)
 var tilted=frame*Basis(Vector3.RIGHT,-pitch)
 var ramp=barrier((start+finish)*.5-tilted.y*.139,Vector3(a0.distance_to(b0),.278,start.distance_to(finish)))
 ramp.name="Tarnovia_Ramp"
 ramp.basis=tilted
 var landing=barrier(finish+forward*.485-Vector3.UP*.628,Vector3(a0.distance_to(b0),1.256,.972))
 landing.name="Tarnovia_Landing"
 landing.basis=frame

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

const M18=preload("res://v660/moscickiego.gd")
var entrance_points={}
var storefronts={}
var survey_cells=[]
var survey_bays=[]
var survey_doors=[]
var measuring=OS.get_cmdline_user_args().has("--inspect")
var pending_bays=[]
var adjacent_faces={}
var enclosed_count=0

# A single roof can face several stepped rear walls. Match only a
# complete framed opening against one unambiguous facing wall.
const CELL_WIDTH=12.
func register_face(key,i,a,b,low,high,front,source):
 var face=[key,i,a,b,low,high,front,(b-a).normalized(),a.distance_to(b)]
 for x in range(floori((minf(a.x,b.x)-.25)/CELL_WIDTH),floori((maxf(a.x,b.x)+.25)/CELL_WIDTH)+1):
  for z in range(floori((minf(a.y,b.y)-.25)/CELL_WIDTH),floori((maxf(a.y,b.y)+.25)/CELL_WIDTH)+1):
   var slot=Vector2i(x,z)
   if not adjacent_faces.has(slot):adjacent_faces[slot]=[]
   adjacent_faces[slot].append(face)
 if measuring:survey_cells.append([key,i,a.x,a.y,b.x,b.y,low,high,front.x,front.z,source])
 return face

func enclosed_by(face,p,w,h):
 var point=Vector2(p.x,p.z)
 if absf((point-face[2]).dot(Vector2(face[6].x,face[6].z)))>.003:return null
 var slot=Vector2i(floori(p.x/CELL_WIDTH),floori(p.z/CELL_WIDTH))
 var jamb=face[7]*(w*.5+.15)
 var match_face=null
 for other in adjacent_faces.get(slot,[]):
  if face[0]==other[0] or face[6].dot(other[6])>-.9999:continue
  if p.y-h*.5-.11<other[4] or p.y+h*.5+.24>other[5]:continue
  var delta=point-other[2]
  var axis=other[7]
  var station=delta.dot(axis)
  var margin=absf(jamb.dot(axis))
  if station<margin or station+margin>other[8]:continue
  # Maximum absolute separation across a straight opening occurs at a jamb.
  if absf(axis.cross(delta))+absf(axis.cross(jamb))>.025:continue
  if match_face!=null:return null
  match_face=other
 return match_face

# The stair returns have their own openings in motion_grand.gd.
# Suppress only standard joinery entirely inside the actual solid box.
# Use the deepest threshold, widest trim and tallest lintel, even on
# bays without mouldings. Keep partial overlaps and survey all doors.
func stair_return(bay):
 var face=bay[0]
 if not ((face[0]=="DB7B" and face[1]==3) or (face[0]=="D63D" and face[1]==5)):return ""
 if bay[10] or bay[7][6]=="PLAN":return ""
 var wall=get_node_or_null("GrandWall_035" if face[0]=="DB7B" else "GrandWall_032")
 if not wall or wall.get_child_count()!=1:return ""
 var box_shape=wall.get_child(0)
 if not (box_shape is CollisionShape3D) or box_shape.disabled or not (box_shape.shape is BoxShape3D):return ""
 var inverse=(wall.transform*box_shape.transform).affine_inverse()
 var half=box_shape.shape.size*.5-Vector3.ONE*.01
 for dx in [-1,1]:
  for dy in [-bay[3]*.5-.165,bay[3]*.5+.27]:
   for dz in [0.,.58 if bay[6] else .395]:
    var point=bay[1]+bay[8]*dx*(bay[2]*.5+.235)+Vector3.UP*dy+face[6]*dz
    var local_point=(inverse*point).abs()
    if local_point.x>half.x or local_point.y>half.y or local_point.z>half.z:return ""
 return str(wall.name)

func finish_joinery(loader=null):
 var completed_bays=0
 for bay in pending_bays:
  if loader and completed_bays%32==0 and loader.budget_spent():await loader.stage(67.+7.*completed_bays/pending_bays.size(),"Okna, witryny i drzwi")
  completed_bays+=1
  var face=bay[0]
  var other=enclosed_by(face,bay[1],bay[2],bay[3])
  if other!=null:
   enclosed_count+=1
   if measuring:print("TW660 enclosed ",JSON.stringify([face[0],face[1],bay[4],bay[5],other[0],other[1]]))
   continue
  if bay[6]:
   var pos=bay[1]
   var front=face[6]
   if measuring:survey_doors.append([face[0],pos,front,bay[8],bay[3],bay[2],face[1],bay[5]])
   var slot="%s/%d/%d"%[face[0],face[1],bay[5]]
   var panel=preload("res://v660/closed_doors.gd").PANELS.get(slot)
   if panel and Vector3(panel[1],panel[3],panel[2]).distance_to(pos)<.001 and absf(panel[4]-bay[2])<.001 and absf(panel[5]-bay[3])<.001 and Vector3(panel[6],0.,panel[7]).distance_to(front)<.001:
    enclosed_count+=1
    if measuring:print("TW660 enclosed ",JSON.stringify([face[0],face[1],bay[4],bay[5],panel[0],-1]))
    continue
  if face[0]=="DB7B" or face[0]=="D63D":
   var stair=stair_return(bay)
   if stair!="":
    enclosed_count+=1
    if measuring:print("TW660 enclosed ",JSON.stringify([face[0],face[1],bay[4],bay[5],stair,-2]))
    continue
  draw_bay.callv(bay)
 if measuring:print("TW660 joinery ",JSON.stringify([pending_bays.size(),enclosed_count]))
 pending_bays.clear()
 adjacent_faces.clear()

const COMMON_WALLS={
 "CEBA":[1,2],"E931":[0,4],"10F0":[0,1,2,6],"E4CB":[0,4,5],
 "E4CA":[0,94],"10F1":[3,4],"10F2":[11]
}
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
 # Single arcaded terrace in front of Taras 5/5a. The OSM footprint has
 # no measured height. A three-storey default hid both historic facades.
 if row[0]=="osm-213811713":top=3.553
 # Low flat enclosure visible below the first floor of Kreta 2.
 if row[0]=="osm-213811661":
  top=base+2.42
  if measuring:print("TW_DCFA_LOW ",JSON.stringify([base,top]))
 var regular_levels=int(row[5]) if row[5]>0 else clampi(roundi(row[3]/3.55),1,6)
 var wall_color=Color(["cdafa0","dbc89d","c4c5b7","caaf87","cab99c","cbb7ad","b5b4ac","c5b596"][seed_id%8])
 var styles={"D650":["e5d6b3",2],"D651":["e7be68",3],"D706":["e6d9af",2],"D709":["e2dcc8",2],"DDE6":["e3cbcc",3],"DD17":["dbbcb0",3],"D828":["efd2c4",3],"DCF9":["cdb5a8",3],"DCFA":["dfae9a",3],"DDB2":["edddbf",2],"D76E":["dedacd",2],"E08C":["e6dfc9",2],"DB79":["d6a195",3],"DB78":["dec8b6",3],"DB77":["efd9aa",2]}
 if row[6]=="PLAN":
  wall_color=Color(row[9])
  if row[10] in ["stone","cornice"]:styles[row[0]]=[row[9],regular_levels]
 if row[0]=="E0CF":styles[row[0]]=["dda956",2]
 if row[0]=="DF80":wall_color=Color("dfd6cc")
 if row[0]=="DB29":wall_color=Color("dfd8ca")
 if row[0]=="E013":wall_color=Color("dfd3b9")
 if row[0]=="E012":wall_color=Color("b9a998")
 if row[0]=="D7F4":wall_color=Color("c68e53")
 if row[0]=="E0B4":wall_color=Color("645f52")
 if row[0]=="E0D3":wall_color=Color("c4bdbe")
 if row[0]=="osm-213811661":wall_color=Color("c47c64")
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
  if row[0] in ["D64A","DAC2","DBAB","D648","D7D7","E0D3"]:levels=3
  if row[0]=="DD15" and i in [2,3,4,5]:levels=2
  var high=maxf(y+2.35,eave)
  if row[0]=="E00F" and i in [3,4,5,6,7]:
   high=base+1.358
   if i==3:preload("res://v660/moscickiego/house17.gd").deck_faces(faces,base)
  var a0=Vector3(u.x,low,u.y)
  var b0=Vector3(v.x,low,v.y)
  var c0=Vector3(v.x,high,v.y)
  var d0=Vector3(u.x,high,u.y)
  var face=register_face(row[0],i,u,v,low,high,front,row[6])
  if row[0]=="E0B4" and i in [4,5,11,12]:
   preload("res://v660/basztowa.gd").edge(self,Vector3(u.x,0.,u.y),Vector3(v.x,0.,v.y),low,high,front,yaw,i,wall_color)
   continue
  # The recessed carriage door has separate front piers and a solid back in corner_house().
  if row[0]=="twL02" and i==6:continue
  if row[0]=="E10E" and i==0:
   faces.append_array(PackedVector3Array([a0,b0,c0,a0,c0,d0]))
   continue
  if row[0]=="DF79":
   preload("res://v660/moscickiego/house26.gd").collision(faces,i,b0,a0,low,high)
   continue
  if row[0]=="E056" and i>=3 and i<=19:
   # The four returns at the balcony supports are above the courtyard.
   if i==3:
    var left28=Vector3(-479.83,base-1.,91.39)
    var right28=Vector3(-499.23,base-1.,95.59)
    var up28=Vector3.UP*18.6
    faces.append_array(PackedVector3Array([left28,right28,right28+up28,left28,right28+up28,left28+up28]))
   continue
  if row[0]=="D74B" and i==1:
   preload("res://v660/moscickiego/house30.gd").collision(faces,b0,a0,low,high)
   continue
  if row[0]=="DF41":
   preload("res://v660/moscickiego/house33.gd").collision(faces,i,a0,b0)
   continue
  if row[0]=="DF77":
   preload("res://v660/moscickiego/house34.gd").collision(faces,i,a0,b0,high)
   continue
  if row[0] in ["E86B","DEBC","DEBD","DEBE","DA70","D6A9","DF78","E8F1","E7E6","D74B","DF43","E056","DF44","DF7A","D967"]:
   faces.append_array(PackedVector3Array([a0,b0,c0,a0,c0,d0]))
   continue
  if row[0]=="DF7B":
   preload("res://v660/moscickiego/house24.gd").collision(faces,i,b0,a0,low,high)
   continue
  if row[0]=="DA10":
   preload("res://v660/moscickiego/house23.gd").collision(faces,i,b0,a0,low,high)
   continue
  if row[0]=="DF37":
   if i==5:preload("res://v660/moscickiego/house21.gd").passage(faces,low,high)
   else:faces.append_array(PackedVector3Array([a0,b0,c0,a0,c0,d0]))
   continue
  if row[0]=="DF7C":
   preload("res://v660/moscickiego/house22.gd").collision(faces,i,b0,a0,low,high)
   continue
  if row[0]=="DF7D" and i==20:
   preload("res://v660/moscickiego/house20.gd").portal_faces(faces,a0,b0,low,high)
   continue
  if row[0]=="DF7E" and i in [12,18]:
   preload("res://v660/moscickiego/house18.gd").recess(faces,a0,b0,low,high,i==12)
   continue
  if row[0]=="E00F" and i==14:
   preload("res://v660/moscickiego/house17.gd").portal_faces(faces,a0,b0,low,high,base)
   continue
  if row[0]=="DAC2" and i==8:
   preload("res://v660/gold_portal.gd").collision(self,faces,mid,axis,front,l,low,high)
   continue
  if kiosks.small(row[0]):
   kiosks.panel(self,row[0],i,mid,axis,front,l,yaw,base)
   if row[0]==kiosks.CANOPY:continue
   faces.append_array(PackedVector3Array([a0,b0,c0,a0,c0,d0]))
   continue
  if row[0]=="DCEF" and i in [7,8,9]:
   # Keep the measured foot, then incline the three exposed faces.
   var a1=Vector3(a0.x,6.17,a0.z)
   var b1=Vector3(b0.x,6.17,b0.z)
   var a2=Vector3(336.94,11.86,-56.07)
   var b2=Vector3(337.72,11.86,-56.30)
   faces.append_array(PackedVector3Array([a0,b0,b1,a0,b1,a1]))
   if i==7:faces.append_array(PackedVector3Array([a1,b1,a2]))
   if i==8:faces.append_array(PackedVector3Array([a1,b1,b2,a1,b2,a2]))
   if i==9:faces.append_array(PackedVector3Array([a1,b1,b2]))
   continue
  faces.append_array(PackedVector3Array([a0,b0,c0,a0,c0,d0]))
  if row[0]=="DF7D":
   if i not in [0,18]:box(mid+Vector3.UP*(low+base)*.5,Vector3(l,base-low+.02,.11),plaster,yaw,Color("a2917d"))
   continue
  if row[0]=="DF7E":
   if i not in [14,16]:box(mid+Vector3.UP*(low+base)*.5,Vector3(l,base-low+.02,.11),plaster,yaw,Color("968479"))
   continue
  if row[0]=="E00F":
   if i!=0:box(mid+Vector3.UP*(low+base)*.5,Vector3(l,base-low+.02,.11),plaster,yaw,Color("968479"))
   continue
  # Loggias on the upper floors. Keep solid ground-floor collision.
  if row[0]=="DF80" and i==5:continue
  if row[0]=="D678" and i in [5,6,7,8,9,10]:continue
  if preload("res://v660/walowa_27.gd").panel(self,row[0],i,u,v,low,high,front):continue
  var backing=-.023 if row[0] in ["DD17","D828"] else .016
  if row[0]=="DD17" and i==1:backing=-.129
  box(mid+Vector3.UP*(low+high)*.5+front*backing,Vector3(l,high-low,.11),plaster,yaw,wall_color)
  # Kapitulna 8. The two doors belong on the south frontage. Edges
  # 0 and 10 coincide with DC66 and E16B. Gallery joinery on edge 2.
  if row[0]=="E0B4" and i in [0,2,10]:continue
  if row[0]=="DF80" and i in [0,1,2,3,4,6,7,8]:continue
  if row[0]=="DB29" and i in [0,8,9,10]:continue
  if row[0]=="E013" and i!=9:continue
  if row[0]=="E012" and i in [3,4,5,6,7,8,9,10]:continue
  if row[0]=="D7F4" and i in [0,11,12,13,14]:continue
  if row[0]=="E0CF" and i!=3:continue
  if (row[0]=="D7D7" and i in [3,4,5,6]) or (row[0]=="E0D3" and i==1) or (row[0]=="D7D6" and i==0):continue
  if row[0]=="DBC1":
   preload("res://v660/office7.gd").panel(self,i,mid,axis,front,l,yaw,base,high)
   continue
  # Exactly reversed cadastral edge pairs. Retain the structural wall
  # and collision mesh on both lots. Keep the exposed upper storey.
  var joined=i in COMMON_WALLS.get(row[0],[])
  # 31 to 37 cm joint. Not a shared boundary. There is no space
  # for glazing, a landing or a door between the two solid returns.
  if (row[0]=="E931" and i==3) or (row[0]=="E4CB" and i==2):continue
  if joined:
   if OS.get_cmdline_user_args().has("--inspect"):
    print("TW660 joined base ",JSON.stringify([row[0],i,[u.x,u.y],[v.x,v.y],low,high]))
   if levels==1 or (row[0]=="10F1" and i==4 and levels<=2) or (row[0]=="10F2" and i==11):continue
  if row[0] in ["twB24","twB24a"]:continue
  # Matching reverse survey segments. A modelled entrance here opened
  # straight into the adjoining volume, invisible from the pavement.
  if row[0]=="E86C" and i in [0,1,2,3,4,5]:continue
  if row[0]=="E86D" and i in [0,1,13,14,15,16,17,18,19]:continue
  if row[0]=="E86A" and i in [1,2,3,4,8]:continue
  if row.size()==10 and row[9]=="yard660":
   var service=preload("res://v660/yards.gd")
   if i not in service.FACES[row[0]]:continue
   if levels==1:
    service.panel(self,row[0],i,mid,axis,front,l,yaw,high,levels)
    continue
  # Survey edges and their solid walls remain. The street elevations
  # and two returns shared between neighbours have individual joinery.
  if preload("res://v660/lwowska.gd").FACE.get(row[0],-1)==i:continue
  if i in preload("res://v660/kupiecka.gd").EDGES.get(row[0],[]):continue
  if i in preload("res://v660/kreta.gd").FACES_K.get(row[0],[]):continue
  if row[0]=="11AD" and i in [2,3]:continue
  if row[0]=="D825" and i==2:continue
  if row[0]=="112A" and i==0:continue
  if row[0]=="osm-213811713":continue
  if row[0]=="osm-213811661":
   box(mid+Vector3.UP*(top-.046)+front*.061,Vector3(l+.093,.107,.166),trim,yaw,Color("483934"))
   box(mid+Vector3.UP*(top-.192)+front*.073,Vector3(l+.078,.198,.091),plaster,yaw,Color("bd715b"))
   continue
  if row[0]=="E0D1" and i in [0,1,4]:continue
  if row[0]=="E08E" and i in [0,4]:continue
  if row[0]=="E0B1" and i==12:continue
  if row[0]=="E0B2" and i in [0,1,6]:continue
  # E08C backs directly onto E08E. E08D and D76E touch the two sides.
  # Keep the solid walls above and only the custom pharmacy entrance.
  if row[0]=="E08C":continue
  if row[0]=="D63B" and i==3:continue
  if row[0]=="D63C" and i in [3,4]:continue
  if row[0] in ["DDB2","DDE6"] and i==0:continue
  if row[0]=="D76E" and i in [0,4]:continue
  if row[0]=="D892" and i in [1,2,3]:continue
  if row[0]=="E15E" and i in [0,1,2]:continue
  if row[0]=="E166" and i in [0,1,2,7]:continue
  if row[0]=="E165" and i in [0,1,2,16,17,18,19]:continue
  if row[0]=="E161" and i in [0,6,7,8,9,10,11]:continue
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
  if row[0]=="DD15" and i in [2,3,4,5]:continue
  if row[0]=="DDDE" and i==1:continue
  if row[0]=="D64B" and i in [3,4,5,6]:continue
  if row[0]=="D64D" and i==2:continue
  # The rear wing of Kapitulna 9 shares both party walls. No blind windows.
  if row[0]=="D72C" and i in [9,10] and preload("res://v660/museum.gd").HAS_ANNEX:continue
  if row[0]=="DC6E" and i in [0,1,2]:continue
  if row[0]=="D64A" and i in [2,3,4,5]:continue
  if row[0]=="DAC2" and i in range(2,13):continue
  if row[0]=="DB74" and i==0:continue # square return in walowa_south.gd
  if i in preload("res://v660/walowa_south.gd").STREET.get(row[0],[]):continue
  if row[0]=="DABB" and i in [4,5,6,7,8,9,10]:continue
  if row[0]=="DABA" and i in [3,4,5,6,7,8,9]:continue
  if row[0]=="0F77" and i in [7,8]:continue
  if row[0]=="0F7F" and i in range(9,20):continue
  if row[0]=="D709" and i==2:continue
  if row[0]=="D706" and front.z>.84 and mid.z> -246.:continue
  if row[0]=="D651" and front.z>.87 and mid.z> -249.:continue
  if row[0]=="D650" and front.z>.89 and mid.z> -251.:continue
  # Leave party walls solid where the cadastral lines meet adjoining wings.
  if row[0]=="osm-213811542" and i==0:continue
  if row[0]=="osm-213811823" and i in [0,1,2,3,6]:continue
  if row[0]=="osm-999704095" and i in [0,3,4]:continue
  if row[0]=="osm-999704096" and i in [3,4,5,6]:continue
  if row[0]=="D6B6":
   if i in range(1,16):continue
   levels=3
  if i in M18.PARTY.get(row[0],[]):continue
  var stepped_base=row[0]=="DC33" and i in [2,3,4]
  if stepped_base:preload("res://v660/zakatna.gd").finish(self,face,mid,front,yaw,high,wall_color)
  if l<2.1:continue
  var main_street=i in M18.STREET.get(row[0],[])
  var primary=M18.ENTRIES.get(row[0],-1)==i
  # The square has a blind gable. Keep the registered face,
  # collision surface and random stream for the remaining elevations.
  var blind_gable=row[0]=="E093" and i==1
  # DC36 has two shared walls and two custom elevations. At DC35
  # preserve only the exposed rear segment (0) and the original collision.
  # No. 9 abuts no. 7 and Zakatna 12 along both flanks.
  var custom_return=(row[0]=="E0B4" and i==8) or (row[0]=="DDB2" and i in [1,5]) or (row[0]=="DDE6" and i in [1,6]) or row[0] in ["DD17","D828","DCFA","DCF8"] or (row[0]=="DCF9" and i in [1,5]) or (row[0]=="DCF1" and i in [1,2,3,4,5]) or (row[0]=="DCF0" and i in [1,3,4,5,6]) or (row[0]=="DCEF" and i in [0,1,3,5,6,10,11]) or row[0] in ["D9A4","DC39"] or row[0]=="DC38" or row[0]=="DC37" or (row[0]=="twL02" and i in [0,1]) or (row[0]=="E092" and i in [3,4,5,7]) or (row[0]=="DCF3" and i in [0,1,7,8]) or (row[0]=="DD16" and i in [1,2,3,4,5,6,7]) or row[0] in ["E08F","E08D","E6DF","E094","DC94","DCF4","DCF5"] or (row[0]=="E090" and (i==7 or i in preload("res://v660/skwer.gd").EDGES)) or (row[0]=="E091" and i in [0,2,3]) or row[0]=="DCF7" or row[0]=="DCF6" or row[0]=="DC36" or (row[0]=="DC35" and i in [1,2,3,4,5]) or preload("res://v660/waska.gd").owns(row[0],i)
  var kap12=row[0]=="E0B3" and i==0
  var kap10=row[0]=="DC66" and i==12
  var kap11=row[0]=="D72C" and i==0
  var shop47=row[0]=="E093" and i==0
  if blind_gable:
   preload("res://v660/hungarian_square.gd").gable(self,mid,axis,front,l,yaw,low,high)
  elif row[0]=="E093" and i==5:
   preload("res://v660/square_gable.gd").south(self,mid,axis,front,l,yaw,low)
   box(mid+Vector3.UP*(y+.17)+front*.116,Vector3(l,.61,.16),plaster,yaw,wall_color.darkened(.41))
  elif kap12:
   preload("res://v660/kapitulna12.gd").new().install(self,Vector3(u.x,0.,u.y),axis,front,l,low,high)
  elif kap10:
   preload("res://v660/kapitulna10.gd").new().install(self,Vector3(u.x,0.,u.y),axis,front,l,low,high)
  elif kap11:
   preload("res://v660/museum.gd").new().kap11_front(self)
  elif not custom_return and not shop47:
   if main_street:
    for ledge in [[.39,.136,.283],[.534,.043,.245]]:
     box(mid+Vector3.UP*(high-ledge[0])+front*.17,Vector3(l,ledge[1],ledge[2]),trim,yaw)
   if not stepped_base:
    box(mid+Vector3.UP*(high-.17)+front*.105,Vector3(l+.08,.26,.23),trim,yaw)
    if row[0]=="DF7E" and i==1:
     M18.foundation(self,mid,axis,front,l,y,yaw)
    else:box(mid+Vector3.UP*(y+.17)+front*.095,Vector3(l,.61,.16),plaster,yaw,wall_color.darkened(.41))
   var close_street=mid.x>250. or mid.z>23. or mid.z< -168.
   var shared_drain=(row[0]=="D67A" and i==2)
   if close_street and l>4.2 and high-y>3.97 and not shared_drain and row[0]!="D76E":
    var edge_pos=mid-axis*(l*.5-.24)
    box(edge_pos+Vector3.UP*(high+y)*.5+front*.19,Vector3(.107,high-y,.117),metal,yaw)
    for band in range(1,int(high-y),2):
     box(edge_pos+Vector3.UP*(y+band)+front*.185,Vector3(.151,.073,.162),metal,yaw)
    if (l>6. or row[0] in styles) and not (row[0]=="DC66" and i==12):
     wall_lamp(edge_pos+Vector3.UP*(y+3.41)+axis*(.17 if row[0]=="E0CF" else .44),axis,front,yaw)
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
  if main_street:
   bays=3 if primary and row[0]=="DF7E" else (4 if primary else 2)
   door=1 if primary else -1
  if blind_gable or custom_return or kap10 or kap12:
   for unused in levels*bays:rng.randf()
   continue
  if row[0]=="DB7A" and i==5:
   # Bernardyńska 4. Only the portion touching No. 2 is documented.
   # Keep the existing axes and the uninterrupted surveyed street wall.
   var lime4=material("f4f0e5",.91)
   var base4=material("86594c",.861)
   var dark4=material("453934",.653)
   var bottom4=minf(low,y-.484)
   box(mid+Vector3.UP*(bottom4+y+pitch)*.5+front*.083,Vector3(l,pitch+y-bottom4,.045),lime4,yaw)
   box(mid+Vector3.UP*(bottom4+y+.522)*.5+front*.113,Vector3(l,y+.522-bottom4,.139),base4,yaw)
   box(mid+Vector3.UP*(y+.554)+front*.164,Vector3(l,.058,.094),lime4,yaw)
   # The photograph shows a single deep transom, dark wood and a white
   # lintel under the eaves. Use a threshold tied to the sloping street.
   door=0
   var center4=mid-axis*(l*.5-l/(2.*bays))
   var y4=preload("res://v660/promenade.gd").floor_sample(self,center4+front*.52)
   var lid4=y+pitch-.212
   var head4=y4+2.151
   var frame4=center4+Vector3.UP*lerpf(head4,lid4,.5)
   box(frame4+front*.229,Vector3(1.622,lid4-head4+.082,.156),dark4,yaw)
   box(frame4+front*.325,Vector3(1.452,lid4-head4-.089,.046),panes[0],yaw)
   box(center4+Vector3.UP*head4+front*.312,Vector3(1.655,.114,.145),lime4,yaw)
   box(center4+Vector3.UP*(lid4+.062)+front*.266,Vector3(1.786,.113,.197),lime4,yaw)
   for side4 in [-1,1]:
    box(center4+axis*side4*.797+Vector3.UP*(head4+y4)*.5+front*.209,Vector3(.107,head4-y4,.189),dark4,yaw)
   box(center4+axis*.138+Vector3.UP*(y4+.945)+front*.33,Vector3(.062,.371,.097),metal,yaw)
   print("TW660 Bernardynska 4 ",JSON.stringify([bays,y4,head4,lid4]))
  if row[0]=="DF7E" and i==1:door=-1
  if row[0]=="DDDE" and i==1:
   bays=5
   door=1
  if row[0]=="osm-213811542" and i==1:
   bays=3
   door=1
  # Preserve the courtyard opening E0CF/3/3 after replacing the
  # first two elevations, independently of the seeded window sequence.
  if row[0]=="E0CF" and i==3:
   bays=6
   door=3
  if row[0]=="osm-999704095" and i==1:door=0
  if shop47:
   preload("res://v660/square_gable.gd").street(self,mid,axis,front,l,yaw,y+pitch,pitch)
   preload("res://v660/walowa_47.gd").new().build(self,mid-axis*l*.5,axis,front,l,y+pitch)
   box(mid+Vector3.UP*(high-.17)+front*.105,Vector3(l+.08,.26,.23),trim,yaw)
   box(mid-axis*(l*.5-.192)+Vector3.UP*(high+y+pitch)*.5+front*.259,Vector3(.113,high-y-pitch,.129),metal,yaw)
  for floor_num in levels:
   # The south wall of Wałowa 47 has no upper openings in the views
   # across the fenced yard. Ground floor behind the gate is unconfirmed.
   if row[0]=="E093" and i==5 and floor_num>0:
    for unused in bays:rng.randf()
    continue
   if row[0]=="D7F4" and i==2 and floor_num==0:
    for unused in bays:rng.randf()
    continue
   if shop47 and floor_num==0:
    for unused in bays:rng.randf()
    continue
   if joined and floor_num==0:continue
   var edge=y+pitch*floor_num
   if floor_num==1 and not shop47:box(mid+Vector3.UP*edge+front*.16,Vector3(l,.17,.26),trim,yaw)
   for j in bays:
    if row[0]=="DDDE" and i==1 and floor_num==0 and j==1:continue
    # The first 8.5 m of D67A face a gap only 20–63 cm wide.
    # No evidence for bays there in any of the three ALS captures.
    if row[0]=="D67A" and i==2 and (j+.5)*l/bays<9.5:
     rng.randf()
     continue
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
     if entry:sill=threshold if row[0] in ["DDB2","DDE6"] and i==4 else threshold-.036
     if not entry and side_grade-y>.21:sill=side_grade+.538
     var limit=y+pitch-.297
     h=minf(h,limit-sill)
     if h<(.86 if not entry else 1.852):continue
     pos.y=sill+h*.5
    # Draw once per original bay, including the omitted attic opening.
    var glass=panes[1 if rng.randf()<.32 else 0]
    if row[0]=="E0B1" and i==10 and floor_num==3:
     # One narrow light above the adjoining roof, towards Rybna.
     if j==0:continue
     pos+=Vector3(.51,0.,-.01256)
     pos.y=18.991
     w=.817
     h=1.053
    if measuring:survey_bays.append([row[0],i,floor_num,j,entry,pos.x,pos.z,pos.y,w,h])
    pending_bays.append([face,pos,w,h,floor_num,j,entry,row,axis,yaw,primary,main_street,wall_color,row[0] in styles,bays,l,glass])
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

func draw_bay(face,pos,w,h,floor_num,j,entry,row,axis,yaw,primary,main_street,wall_color,styled,bays,l,glass):
 var front=face[6]
 if row[0]=="E093" and face[1]==0 and floor_num>0:
  preload("res://v660/square_gable.gd").sash(self,pos,axis,front,w,h,yaw,glass)
  return
 # Face 3 is the narrow southern front at Żydowska 4. Keep its
 # surveyed entrance for the physical probe, but draw the joinery
 # just once in zydowska.gd, matching the opposite elevation.
 if (face[0]=="D76E" and face[1]==3) or (face[0]=="D72C" and face[1]==0):
  if entry:
   if not entrance_points.has(row[0]):entrance_points[row[0]]=[]
   entrance_points[row[0]].append([pos,front,axis,h])
  return
 box(pos+front*.104,Vector3(w+.24,h+.22,.15),trim,yaw)
 box(pos+front*.19,Vector3(w+.025,h+.035,.05),metal,yaw)
 box(pos+front*.222,Vector3(w-.11,h-.13,.023),glass,yaw)
 if row[0]=="E0B1" and face[1]==10 and floor_num==3:return
 box(pos+front*.246,Vector3(.058,h,.046),metal,yaw)
 box(pos+front*.244+Vector3.UP*h*.19,Vector3(w,.055,.047),metal,yaw)
 var gateway=row[0].begins_with("twLE") or row[0].begins_with("twSZ") and int(row[0].substr(4))>=56
 if entry:
  if not entrance_points.has(row[0]):entrance_points[row[0]]=[]
  entrance_points[row[0]].append([pos,front,axis,h])
 if gateway and floor_num==0:
  load("res://v660/edgeview.gd").detail(self,row[0],pos,front,axis,w,h,yaw,entry,floor_num,j)
 elif row[6]=="PLAN" and row[10]=="yard":
  preload("res://v660/yards.gd").joinery(self,row[0],pos,axis,front,w,h,yaw,entry,floor_num,j)
 elif primary and entry:M18.portal(self,row[0],pos,front,axis,w,h,yaw)
 elif main_street and floor_num==1:
  box(pos+Vector3.UP*(h*.5+.173)+front*.16,Vector3(w+.46,.116,.281),trim,yaw)
  for side in [-1,1]:
   box(pos+axis*side*(w*.5-.027)+Vector3.UP*(h*.5+.063)+front*.18,Vector3(.095,.167,.148),trim,yaw)
 elif entry:decorated_door(pos,front,axis,w,h,yaw,wall_color)
 if styled and not entry:
  box(pos+Vector3.UP*(h*.5+.196)+front*.17,Vector3(w+.43,.127,.275),trim,yaw)
  if floor_num==1 and j==bays/2 and row[0] in ["DB79","DB78"] and l>6.:balcony(pos-Vector3.UP*h*.58,axis,front,yaw,w+.46)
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
