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
 var curbs=street.get_active_material(2)
 var border=apron.get_active_material(2)
 check(border==a.detail.coach.border and border.shader.resource_path.ends_with("limestone.gdshader"),"limestone material remains installed")
 check(curbs.next_pass==field.kerb and field.kerb.shader==a.coating.shader,"kerb uses the dedicated coating")
 check(field.kerb.get_shader_parameter("prints")==a.coating.get_shader_parameter("prints"),"shared footprints")
 check(field.kerb.get_shader_parameter("granite_kerb") and not a.coating.get_shader_parameter("granite_kerb"),"dedicated to kerb granite")
 check(street.get_active_material(4).next_pass==a.coating,"Targowa asphalt unchanged")
 check(border.get_shader_parameter("micro_map")==a.coating.get_shader_parameter("micro_map") and border.get_shader_parameter("micro_map")!=null,"shared micro relief")
 check(border.get_shader_parameter("relief_pass") and field.kerb.get_shader_parameter("relief_pass"),"winter cover enabled")
 check(border.get_shader_parameter("dusk_shadow")==a.coating.get_shader_parameter("dusk_shadow"),"sky linked")
 for i in 2:
  a.study.apply_stage(a,false)
  check(not field.kerb.get_shader_parameter("relief_pass") and apron.get_active_material(2)!=border,"comparison removes the extra frost and limestone shader")
  field.enable(false)
  check(street.get_active_material(2)!=curbs,"disabling plaza detail restores granite")
  a.study.apply_stage(a,true)
  check(street.get_active_material(2)==curbs and apron.get_active_material(2)==border,"winter profile reinstated")
 var settings=a.study.settings.duplicate()
 settings.season=0
 a.seasonal(settings)
 check(not border.get_shader_parameter("relief_pass") and street.get_active_material(2).next_pass==null,"no summer frost")
 quit(1 if fails else 0)
