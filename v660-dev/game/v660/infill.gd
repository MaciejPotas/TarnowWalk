extends RefCounted

static func build(d,loader=null):
 var rows=JSON.parse_string(FileAccess.get_file_as_string("res://v660/infill.json"))
 var shifted=JSON.parse_string(FileAccess.get_file_as_string("res://v660/rebase.json"))
 shifted.append_array(JSON.parse_string(FileAccess.get_file_as_string("res://v660/repairs.json")))
 var yards=JSON.parse_string(FileAccess.get_file_as_string("res://v660/west_fill.json"))
 preload("res://v660/yards.gd").retire_sunken_shop(d)
 for pair in yards:pair[0].append("yard660")
 shifted.append_array(yards)
 preload("res://v660/rebase.gd").trim(d,shifted)
 rows.append_array(shifted)
 await build_rows(d,rows,loader)

# QA can use the same roof, grade and collision pipeline for one survey.
static func build_rows(d,rows,loader=null):
 var count=0
 var snow=d.material("c2cbd2",.89)
 var regular=d.material("79675b",.73)
 var ochre=d.roof_material("d58148")
 var red=d.roof_material("c43834")
 var pitched=[d.roof_material("903c2e"),d.roof_material("804837"),d.roof_material("635955"),d.roof_material("745144")]
 var materials=[d.material("bfae9b",.92),d.material("c1b6a4",.9),d.material("c9b398",.88)]
 for pair in rows:
  if loader and count%20==0:await loader.stage(56.+9.*count/rows.size(),"Kamienice i zabudowa ulic")
  var row=pair[0]
  var polygons=pair[1]
  var grade=[]
  for p in row[1]:grade.append(d.height(p[0],p[1]))
  grade.sort()
  var datum=grade[grade.size()/2]
  # The rear is three metres higher than the road at E9B5. Use the
  # upper landing for the eave and actual pavement heights on each bay.
  if row[0]=="E9B5":datum=grade[-1]
  # Same ALS pass, same local reference. D7F4 roof fit 203.28 m
  # versus 203.54 m at the arch along Malczewskiego (8757 roof hits).
  if row[0]=="E0CF":
   # 203.809 m relative to 204.171 m pavement at the east corner.
   datum=preload("res://v660/promenade.gd").floor_sample(d,Vector3(-304.4,0.,21.88))-.362
  if row[0]=="D7F4":
   datum=preload("res://v660/promenade.gd").floor_sample(d,Vector3(-343.635,0.,53.215))-.26
  if row[0] in ["E012","E013"]:
   datum=preload("res://v660/promenade.gd").floor_sample(d,Vector3(-361.02,0.,23.49))-.59
  if row[0]=="DB29":
   datum=preload("res://v660/promenade.gd").floor_sample(d,Vector3(-382.967,0.,32.086))-.40
  if row[0]=="DF80":
   # 202.393 m ALS/LoD alignment. Match the threshold to the street.
   datum=preload("res://v660/promenade.gd").floor_sample(d,Vector3(-363.42,0.,39.82))-.55
   for v in polygons[4][1]:v[2]=maxf(v[2],10.77)
  if row[0]=="E00F":datum=-12.816 # 202.03 m LoD2 base
  if row[0]=="DF7D":
   datum=-12.246 # H 202.60, adjusted to the measured ridge
   preload("res://v660/moscickiego/house20.gd").roof_polygons(polygons)
  if row[0]=="DF7E":datum=-12.236 # LoD2 at 202.61 m
  if row[0]=="DF7C":datum=-13.616 # ALS-adjusted base H201.23
  if row[0]=="DA10":
   datum=-13.306
   preload("res://v660/moscickiego/house21.gd").split_gateway(row,polygons)
  if row[0]=="D967":
   datum=-14.776
   preload("res://v660/moscickiego/house25.gd").complete_corner(row,polygons)
  if row[0]=="DF44":
   datum=-14.346
   preload("res://v660/moscickiego/house27.gd").rear_planes(polygons)
  if row[0]=="DF43":
   datum=-13.896
   preload("res://v660/moscickiego/house29.gd").roof29(polygons)
  if row[0] in ["E8F1","E7E6"]:
   datum=-13.896
   preload("res://v660/moscickiego/house31.gd").prepare(row,polygons)
  var shops=row[0] in ["DEBC","DEBD","DEBE","DA70"]
  if row[0]=="E86B":
   datum=-13.606
   preload("res://v660/moscickiego/e86b.gd").prepare(polygons)
  if shops:
   datum=-13.606
   preload("res://v660/moscickiego/house36.gd").prepare(row[0],polygons)
  if row[0]=="DF77":
   datum=-13.446
   preload("res://v660/moscickiego/house34.gd").prepare(polygons)
  if row[0]=="DF78":
   datum=-13.396
   preload("res://v660/moscickiego/house32.gd").prepare(polygons)
  if row[0] in ["D6A9","DF41"]:
   datum=-14.046
   preload("res://v660/moscickiego/house33.gd").prepare(row,polygons)
  if row[0]=="D74B":datum=-13.476
  if row[0]=="E056":datum=-13.356
  if row[0]=="DF79":datum=-13.046
  if row[0]=="DF7A":datum=-12.786
  if row[0]=="DF7B":datum=-12.916
  if row[0]=="DF37":datum=-13.066
  row[2]=datum
  if row[0]=="E013":preload("res://v660/moscickiego/starowolskiego2a.gd").new().build(d,row,polygons)
  if row[0]=="E012":preload("res://v660/moscickiego/starowolskiego.gd").new().build(d,row,polygons)
  d.block(row)
  if row[0]=="E86B":preload("res://v660/moscickiego/e86b.gd").new().build(d,row)
  if shops:preload("res://v660/moscickiego/house36.gd").new().build(d,row)
  if row[0]=="DF77":preload("res://v660/moscickiego/house34.gd").new().build(d,row)
  if row[0] in ["D6A9","DF41"]:preload("res://v660/moscickiego/house33.gd").new().build(d,row)
  if row[0]=="DF78":preload("res://v660/moscickiego/house32.gd").new().build(d,row)
  if row[0] in ["E8F1","E7E6"]:preload("res://v660/moscickiego/house31.gd").new().build(d,row,polygons)
  if row[0]=="D967":preload("res://v660/moscickiego/house25.gd").new().build(d,row)
  if row[0]=="DF43":preload("res://v660/moscickiego/house29.gd").new().build(d,row)
  if row[0]=="D74B":preload("res://v660/moscickiego/house30.gd").new().build(d,row)
  if row[0]=="E056":preload("res://v660/moscickiego/house28.gd").new().build(d,row)
  if row[0]=="DF44":preload("res://v660/moscickiego/house27.gd").new().build(d,row)
  if row[0] in ["DF79","DF7A"]:preload("res://v660/moscickiego/house26.gd").new().build(d,row)
  if row[0]=="DF7B":preload("res://v660/moscickiego/house24.gd").new().build(d,row)
  if row[0]=="DA10":preload("res://v660/moscickiego/house23.gd").new().build(d,row)
  if row[0]=="DF37":preload("res://v660/moscickiego/house21.gd").new().build(d,row)
  if row[0]=="DF7C":preload("res://v660/moscickiego/house22.gd").new().build(d,row)
  if row[0]=="DF7D":preload("res://v660/moscickiego/house20.gd").new().build(d)
  if row[0]=="DF7E":preload("res://v660/moscickiego/house18.gd").new().build(d)
  if row[0]=="E00F":preload("res://v660/moscickiego/house17.gd").new().build(d,datum)
  if row[0] in ["D7D7","E0D3","E0CF"]:preload("res://v660/moscickiego/fronts.gd").new().install(d,row[0],datum)
  if row[0]=="DF80":preload("res://v660/moscickiego/house16.gd").new().build(d,datum,polygons)
  if row[0]=="DB29":preload("res://v660/moscickiego/house15.gd").new().build(d,datum)
  if row[0]=="D7F4":preload("res://v660/moscickiego/mpl.gd").new().build(d,datum)
  if row[0]=="E86D":preload("res://v660/sikorskiego_return.gd").new().finish_return(d,row,polygons)
  if row[0]=="11AD":preload("res://v660/urszulanska.gd").new().renew(d,datum)
  if row[0]=="D6B6":preload("res://v660/municipal_school.gd").new().rebuild(d,row,datum)
  if row[0] in ["D4D4","DC7E","E9F4","E0D1","CEA8","DBDE"]:preload("res://v660/setbacks.gd").new().attach(d,row[0],datum)
  if row[0] in ["D706","D709"]:preload("res://v660/walowa.gd").roofline(d,row[0],datum)
  if row[0]=="DAD2":
   # Main elevation is set back at first floor level behind the annex.
   for wall in [[-224.35,-148.15,-222.57,-129.58,6],[-223.63,-129.49,-223.02,-123.85,2]]:
    var u=Vector3(wall[0],datum,wall[1])
    var v=Vector3(wall[2],datum,wall[3])
    var axis=(v-u).normalized()
    var plane=Vector3(-axis.z,0.,axis.x)
    var yaw=atan2(-axis.z,axis.x)
    for floor_no in 3:
     for j in wall[4]:
      var center=u.lerp(v,(j+.5)/wall[4])+Vector3.UP*(6.539+3.99*floor_no)
      d.box(center+plane*.072,Vector3(1.589,2.184,.174),d.trim,yaw)
      d.box(center+plane*.183,Vector3(1.291,1.966,.081),d.panes[int((j*2+floor_no)%5==0)],yaw)
      d.box(center+plane*.254,Vector3(.059,1.969,.057),d.metal,yaw)
      d.box(center+plane*.253+Vector3.UP*.38,Vector3(1.283,.048,.048),d.metal,yaw)
      d.box(center+plane*.217-Vector3.UP*1.065,Vector3(1.727,.141,.49),d.trim,yaw)
  if row[0]=="osm-1036649351":
   # Small corner pavilion. Keep the angled shopfront facing the sidewalk.
   var a=Vector3(-465.414,datum,260.154)
   var b=Vector3(-462.564,datum,258.222)
   var axis=(b-a).normalized()
   var front=Vector3(-axis.z,0.,axis.x)
   var angle=atan2(-axis.z,axis.x)
   var c=(a+b)*.5
   d.box(c+Vector3.UP*2.881-front*.398,Vector3(3.62,.172,1.08),d.metal,angle)
   d.box(c+Vector3.UP*2.976-front*.398,Vector3(3.64,.06,1.09),snow,angle)
   d.box(c+Vector3.UP*1.611-front*.304,Vector3(2.94,1.54,.065),d.panes[1],angle)
   for i in 4:
    d.box(c+Vector3.UP*1.611-front*.371+axis*(i*.978-1.467),Vector3(.058,1.62,.115),regular,angle)
   for y in [.826,2.411]:
    d.box(c+Vector3.UP*y-front*.355,Vector3(3.18,.081,.187),regular,angle)
   d.box(c+Vector3.UP*2.611-front*.38,Vector3(2.837,.052,.045),d.lit,angle)
  if polygons.is_empty():continue
  var body=d.get_node_or_null("Lot_"+row[0])
  if not body:continue
  var mesh=ArrayMesh.new()
  var layers=["Wall","Roof"]
  if row[0] in ["DF7E","DF77"]:layers.append("Copper")
  if row[0]=="DA10":layers.append("Grey")
  if row[0]=="D74B":layers.append_array(["CrossRoof","Flashing"])
  if row[0]=="E056":layers.append("Dormers")
  if row[0]=="E00F":layers.append_array(["RedSheet","RearSheet"])
  for layer in layers:
   var category="Wall" if layer in ["Wall","Flashing"] else "Roof"
   var st=SurfaceTool.new()
   st.begin(Mesh.PRIMITIVE_TRIANGLES)
   var added=0
   for face in polygons:
    if face[0]!=category:continue
    if row[0]=="DF77" and category=="Roof":
     if (layer=="Copper")!=(polygons.find(face) in [38,47,48,49,50]):continue
    if row[0]=="DA10":
     if face==polygons[6]:continue
     if polygons.find(face) in [0,1,2,3,4,5,7,9,11,12]:
      for v in face[1]:
       if v[2]==0.:v[2]=10.158
     if category=="Roof" and (layer=="Grey")!=(face in [polygons[17],polygons[24]]):continue
    if row[0]=="D74B" and category=="Wall":
     if (layer=="Flashing")!=(polygons.find(face) in [18,19]):continue
    if row[0]=="D74B" and category=="Roof":
     if (layer=="CrossRoof")!=(polygons.find(face) in [20,21]):continue
    if row[0]=="D74B" and category=="Wall" and polygons.find(face) in [0,4,9,11,12,14,15]:
     for v in face[1]:
      if v[2]==0.:v[2]=18.586 if face in [polygons[0],polygons[14],polygons[15]] else 18.37
    if row[0]=="E056" and category=="Roof":
     if (layer=="Roof")!=(polygons.find(face) in [33,36]):continue
    if row[0]=="E056" and category=="Wall" and polygons.find(face)<19:
     for v in face[1]:
      if v[2]==0.:v[2]=17.549 if face==polygons[1] else 17.573
    if row[0]=="DF44" and category=="Wall":
     if polygons.find(face) in [2,5,7]:continue
     if polygons.find(face) in [0,4,6]:
      for v in face[1]:
       if v[2]==0.:v[2]=5.51
    if row[0]=="DF79" and category=="Wall" and face!=polygons[0]:
     for v in face[1]:
      if v[2]==0.:v[2]=11.683
    if row[0]=="D967" and category=="Wall":
     for v in face[1]:
      if v[2]==0.:v[2]=9.538
    if row[0]=="DF7B" and polygons.find(face) in [0,1,2,5,6,7,9,12,14]:
     for v in face[1]:
      if v[2]==0.:v[2]=10.036 if polygons.find(face)<3 else 8.627
    if row[0]=="DF37" and polygons.find(face) in [0,1,2,3,4,5,6]:continue
    if row[0]=="DF7C" and polygons.find(face) in [0,2,4,6,9,11]:continue
    if row[0]=="DF7D" and face in [polygons[17],polygons[19],polygons[21]]:continue
    if row[0]=="DF7E":
     if category=="Roof" and (layer=="Copper")!=(face==polygons[34]):continue
     if face==polygons[7]:continue
    if row[0]=="E00F":
     if face in [polygons[13],polygons[14]]:continue
     if category=="Roof":
      var index=polygons.find(face)
      var surface="RedSheet" if index==24 else ("RearSheet" if index>=28 else "Roof")
      if surface!=layer:continue
    var world=PackedVector3Array()
    var gate=preload("res://v660/gold_portal.gd")
    var raised=row[0]=="DAC2" and gate.cut_face(row,face)
    for v in face[1]:
     var y=v[2]+datum
     if row[0]=="DF7D" and category=="Wall" and v[2]>8.:
      # Slip the surveyed wall below the extended metal eave. Short
      # returns and the rear walls share vertices at the offsets.
      var offset=Vector2(v[0]+391.81,v[1]-61.11)
      var along=Vector2(-22.02,8.13).normalized()
      var depth=-along.cross(offset)
      if depth>12.41 and along.dot(offset)>3.77:y-=.067
     if row[0]=="DF7E":
      # Keep the attic on top of each individually pierced wall.
      if face in [polygons[11],polygons[13],polygons[15]]:y=maxf(y,datum+10.879)
      if face==polygons[17]:y=maxf(y,datum+11.054)
     if raised:y=maxf(y,gate.LEVEL+gate.HEAD)
     world.append(Vector3(v[0],y,v[1]))
    var normal=Vector3.ZERO
    for i in world.size():normal+=(world[i-1]-world[0]).cross(world[i]-world[0])
    if normal.length_squared()<.000001:continue
    normal=normal.normalized()
    if category=="Roof" and normal.y<0.:normal=-normal
    var axis=normal.abs().max_axis_index()
    var plane=PackedVector2Array()
    for v in world:plane.append(Vector2(v[(axis+1)%3],v[(axis+2)%3]))
    var triangles=Geometry2D.triangulate_polygon(plane)
    if category=="Roof":
     # SurfaceTool expects clockwise front faces. The projected polygon
     # triangulator does not preserve the survey's exterior winding.
     for tri in range(0,triangles.size(),3):
      var u=world[triangles[tri]]
      var v1=world[triangles[tri+1]]
      var v2=world[triangles[tri+2]]
      if (v1-u).cross(v2-u).dot(normal)>0.:
       var tmp=triangles[tri+1]
       triangles[tri+1]=triangles[tri+2]
       triangles[tri+2]=tmp
    if row[0]=="E00F" and face==polygons[27]:
     # A slightly sloped courtyard deck, not red pitched roofing.
     var deck=SurfaceTool.new()
     deck.begin(Mesh.PRIMITIVE_TRIANGLES)
     for idx in triangles:
      deck.set_normal(normal)
      deck.add_vertex(world[idx])
     var floor_node=MeshInstance3D.new()
     floor_node.mesh=deck.commit()
     floor_node.material_override=d.material("968479",.9)
     floor_node.name="GalleryDeck"
     body.add_child(floor_node)
     floor_node.create_trimesh_collision()
     continue
    for idx in triangles:
     var v=world[idx]
     st.set_normal(normal)
     st.set_uv(plane[idx]*.23)
     st.add_vertex(v)
     added+=1
   if added:
    st.commit(mesh)
    var style=absi(hash(row[0]))
    var finish=materials[style%3]
    if row[0] in ["E8F1","E7E6"]:finish=d.material("e7d6b7",.83)
    if row[0]=="E86B":
     finish=preload("res://v660/moscickiego/house17.gd").plaster17(d,Color("c7c1af"))
     finish.set_shader_parameter("grade",datum+.27)
    if shops:
     finish=preload("res://v660/moscickiego/house17.gd").plaster17(d,Color("eadbc1" if row[0] in ["DEBD","DEBE"] else "d3d1c9"))
     finish.set_shader_parameter("grade",datum)
    if row[0]=="DF77":finish=d.material("dfd0bb",.87)
    if row[0]=="DF78":finish=d.material("e4ddcc",.87)
    if row[0] in ["D6A9","DF41"]:
     finish=preload("res://v660/moscickiego/house17.gd").plaster17(d,Color("e7d7b6" if row[0]=="D6A9" else "d4c7b1"))
     finish.set_shader_parameter("grade",-14.046)
    if row[0]=="DF43":finish=d.material("dfd0af",.82)
    if row[0]=="D74B":finish=d.material("625850" if layer=="Flashing" else "e4d7bf",.84)
    if row[0]=="E056":finish=d.material("eae7df",.82)
    if row[0]=="DF44":finish=d.material("dfb2a1",.81)
    if row[0]=="DF7D":
     finish=preload("res://v660/moscickiego/house17.gd").plaster17(d,Color("dfd0b4"))
     finish.set_shader_parameter("grade",-11.766)
    if row[0]=="DF7E":
     finish=preload("res://v660/moscickiego/house17.gd").plaster17(d,Color("dfac52"))
     finish.set_shader_parameter("grade",-11.756)
    if row[0]=="E00F":finish=preload("res://v660/moscickiego/house17.gd").plaster17(d,Color("c4b5a2"))
    if row[0]=="DF7C":finish=preload("res://v660/moscickiego/house22.gd").clay(d)
    if row[0]=="DF80" and category=="Wall":finish=d.material("dfd6cc",.87)
    if row[0]=="E0CF" and category=="Wall":finish=d.material("dda956",.91)
    if row[0]=="E0D3" and category=="Wall":finish=d.material("c4bdbe",.85)
    if category=="Wall" and row[0]=="D678":
     finish=preload("res://v660/smolik.gd").new().street(d,row[1],datum)
    if category=="Roof":
     finish=snow
     if row[4]-row[3]>2.64:finish=pitched[style%pitched.size()]
     if row[0]=="DAC2":finish=d.material("a4aaad",.66,.19)
     if row[0]=="D706":finish=ochre
     if row[0] in ["D7D7","D7D6"]:finish=pitched[2]
     if row[0]=="E0D3":finish=pitched[0]
     if row[0]=="D967":
      finish=d.roof_material("ad4946")
      finish.set_shader_parameter("standing_seam",true)
     if row[0]=="D74B":
      finish=d.roof_material("756660" if layer=="Roof" else "514f51")
      finish.set_shader_parameter("standing_seam",true)
     if row[0]=="E056":
      finish=d.roof_material("505560" if layer=="Roof" else "aaaead")
      finish.set_shader_parameter("standing_seam",true)
     if row[0] in ["E8F1","E7E6"]:finish=d.roof_material("aa5037")
     if row[0]=="E86B":finish=d.roof_material("524e4b")
     if shops:
      finish=d.roof_material({"DEBC":"a34a3c","DEBD":"b37364","DEBE":"9a4337","DA70":"51504e"}[row[0]])
      finish.set_shader_parameter("standing_seam",true)
     if row[0]=="DF77":
      finish=d.roof_material("90ad99" if layer=="Copper" else "717479")
      finish.set_shader_parameter("standing_seam",true)
     if row[0]=="DF78":
      finish=d.roof_material("76736e")
      finish.set_shader_parameter("standing_seam",true)
     if row[0] in ["D6A9","DF41"]:
      finish=d.roof_material("a84b37" if row[0]=="D6A9" else "756665")
      finish.set_shader_parameter("standing_seam",row[0]=="DF41")
     if row[0]=="DF43":finish=d.roof_material("af4b33")
     if row[0]=="DF44":finish=d.roof_material("ad523c")
     if row[0]=="DF79":
      finish=d.roof_material("b15e56")
      finish.set_shader_parameter("standing_seam",true)
     if row[0]=="DF7A":finish=d.material("858889",.78,.24)
     if row[0]=="DF7B":
      finish=d.roof_material("8c797a")
      finish.set_shader_parameter("standing_seam",true)
     if row[0]=="DF37":finish=d.roof_material("81898c")
     if row[0]=="DA10":finish=d.roof_material("83898c" if layer=="Grey" else "985047")
     if row[0]=="DF7C":
      finish=d.roof_material("a4837f")
      finish.set_shader_parameter("standing_seam",true)
      finish.set_shader_parameter("sheet_size",Vector2(.567,0.))
     if row[0]=="DF7E":
      finish=d.roof_material("a57f70" if layer=="Copper" else "798e81")
      finish.set_shader_parameter("standing_seam",true)
      finish.set_shader_parameter("sheet_size",Vector2(.6,0.))
     if row[0]=="DF7D":
      finish=d.roof_material("a85e59")
      finish.set_shader_parameter("standing_seam",true)
      finish.set_shader_parameter("sheet_size",Vector2(.189,0.))
     if row[0]=="DF80":
      finish=d.roof_material("413d3d")
      finish.set_shader_parameter("standing_seam",true)
     if row[0]=="DB29":finish=d.roof_material("a15a38")
     if row[0]=="E00F":
      finish=d.roof_material({"RedSheet":"923e42","RearSheet":"90695a","Roof":"8e705d"}[layer])
      finish.set_shader_parameter("standing_seam",layer!="Roof")
      if layer=="RedSheet":finish.set_shader_parameter("sheet_size",Vector2(.244,0.))
     if row[0] in ["E012","E013"]:
      finish=d.roof_material("714037")
      finish.set_shader_parameter("standing_seam",true)
     if row[0]=="E0CF":finish=d.roof_material("494448")
     if row[0]=="D709":finish=red
    mesh.surface_set_material(mesh.get_surface_count()-1,finish)
  if not mesh.get_surface_count():continue
  var node=MeshInstance3D.new()
  node.mesh=mesh
  node.name="Envelope"
  body.add_child(node)
  count+=1
 print("TW660 additional lots ",rows.size()," surveyed shells ",count)
 var timer=Timer.new()
 timer.wait_time=.58
 timer.timeout.connect(func():snow.albedo_color=Color("c2cbd2") if d.winter else regular.albedo_color)
 d.add_child(timer)
 timer.start()
