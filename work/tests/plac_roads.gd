extends SceneTree

var fails=0

func check(ok,msg):
 print("PASS " if ok else "FAIL ",msg)
 if not ok:fails+=1

func _initialize():call_deferred("run")

func run():
 change_scene_to_file("res://world/walk.tscn")
 for i in 12:await process_frame
 var a=current_scene.get_node("CityLife").environment
 a.study.prepare(a)
 a.study.apply_stage(a,true)
 var street=current_scene.get_node("City/Street stonework")
 var apron=a.square.paving
 var field=a.snowfield
 var crystal=a.detail.fields.powder
 check(crystal!=null and crystal.get_width()==512 and crystal.get_height()==512,"Powder slope and cavity map")
 var same=true
 for receiver in a.detail.snow_layers:
  same=same and receiver.get_shader_parameter("powder_map")==crystal
 check(same,"Shared grain slopes across the kerb, stone, flags and asphalt")
 var layer=street.get_active_material(4)
 var mesh=street.mesh.surface_get_arrays(4)
 check(street.mesh.surface_get_material(4).resource_name=="Targowa asphalt","Targowa surface index")
 var valid=true
 for p in mesh[Mesh.ARRAY_VERTEX]:
  var pos=street.global_transform*p
  var datum=pos.y-.014596*pos.x+.026497*pos.z
  if absf(datum-.024)>.0015:valid=false
 check(valid,"Asphalt covers the original setts by 24 mm")
 check(layer.next_pass==street.get_active_material(0).next_pass and layer.next_pass==a.coating,"No bare transition at the Katedralna junction")
 var rail=apron.get_active_material(1)
 for repeat in 2:
  field.enable(false)
  check(street.get_active_material(4).next_pass==null,"The baseline has its uncoated asphalt")
  field.enable(true)
  check(street.get_active_material(4)==layer and layer.next_pass==a.coating,"One shared coating after repeated seasonal switches")
  check(street.get_active_material(1).next_pass==field.walkway,"Original sidewalk coating")
  check(apron.get_active_material(1)==rail,"Tram and stone strip unchanged")
 quit(1 if fails else 0)
