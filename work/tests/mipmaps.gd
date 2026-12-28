extends SceneTree

var fails=0
func check(ok,label):
 print("PASS " if ok else "FAIL ",label)
 if not ok:fails+=1
func _initialize():call_deferred("run")
func run():
 change_scene_to_file("res://world/walk.tscn")
 for i in 6:await process_frame
 current_scene.get_node("Interface").choose_start(false)
 for i in 20:await physics_frame
 var city=current_scene.get_node("CityLife")
 var a=city.environment
 var fix=a.minification
 var initial=fix.cache.duplicate()
 print("Unique ",initial.size()," material slots ",fix.mapped)
 check(initial.size()==41,"all 27 photo and 14 district textures covered")
 for path in initial:
  var img=initial[path].get_image()
  var count=img.get_mipmap_count()
  check(count>0 and count==floori(log(maxi(img.get_width(),img.get_height()))/log(2.0)),path)
 var key=InputEventKey.new()
 key.keycode=KEY_F8
 key.pressed=true
 for season in [2,0]:
  city.settings.change("season",season)
  city.settings.change("weather",2 if season==2 else 0)
  city.apply(true)
  a._unhandled_key_input(key)
  a.set_photographic_profile(false)
  a.set_photographic_profile(true)
  var used=0
  var missing=0
  var filters=0
  for mesh in current_scene.find_children("*","MeshInstance3D",true,false):
   if not mesh.mesh:continue
   for i in mesh.mesh.get_surface_count():
    var mat=mesh.get_active_material(i)
    if not mat is StandardMaterial3D:continue
    for slot in fix.SLOTS:
     var tex=mat.get_texture(slot)
     if not tex:continue
     if tex.resource_path.begins_with("res://citylife/photo/") or tex.resource_path in fix.EXTRA:missing+=1
     if tex.resource_name.ends_with(".png") or tex.resource_name.ends_with(".jpg"):
      if tex in initial.values():
       used+=1
       if mat.texture_filter!=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC:filters+=1
  print("Season ",season," used ",used," missing ",missing," wrong filter ",filters)
  check(used>1000 and not missing and not filters,"filtered materials survive F6/F8 and weather")
  check(initial==fix.cache,"no texture reallocation on switch")
 quit(1 if fails else 0)
