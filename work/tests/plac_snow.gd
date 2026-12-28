extends SceneTree
var fails=0
func check(ok,msg):
 print("PASS " if ok else "FAIL ",msg)
 if not ok:fails+=1
func _initialize():
 var start=Time.get_ticks_msec()
 var field=preload("res://k63/square_snow.gd").new()
 var tracks=preload("res://k63/tracks.gd").new()
 var ground=ShaderMaterial.new()
 ground.shader=preload("res://citylife/snow.gdshader")
 tracks.bind(ground)
 field.setup(ground)
 check(not field.texture,"Dry ground skips footprint allocation")
 check(ground.shader.get_shader_uniform_list().size()>=9,"Square snow shader uniforms")
 field.enable(true)
 var image=field.texture.get_image()
 var creation=Time.get_ticks_msec()-start
 check(image.get_format()==Image.FORMAT_RG8,"Independent pressure and displaced snow channels")
 var data=image.get_data()
 var marked=0
 var rim=0
 # Count each channel over the base level only. A kicked-up rim extends
 # beyond the outline of its print, even where pressure is zero.
 for i in range(0,image.get_width()*image.get_height()*2,2):
  if data[i]>0:marked+=1
  elif data[i+1]>0:rim+=1
 print("Footprint coverage (texels) ",marked," outside rim ",rim," creation time (ms) ",creation)
 check(marked>4000 and marked<60000,"Distinct older prints")
 check(rim>1000 and rim<marked*3,"Snow displaced around the impressions")
 check(image.has_mipmaps(),"Filter footprints at grazing angles")
 check(field.rail.get_shader_parameter("rail_only") and not ground.get_shader_parameter("rail_only"),"Isolated cobbled strip")
 check(field.rail.get_shader_parameter("prints")==tracks.texture,"Live prints shared")
 ground.set_shader_parameter("print_center",Vector3(24.,1.,-20.))
 ground.set_shader_parameter("cover",.68)
 field.sync()
 check(field.rail.get_shader_parameter("print_center")==Vector3(24.,1.,-20.),"Track alignment across rail strip")
 check(absf(field.rail.get_shader_parameter("cover")-.68)<.001,"Weather synchronization")
 var first=field.texture
 field.enable(false)
 check(not field.flags.get_shader_parameter("square_detail") and not ground.get_shader_parameter("square_contacts"),"Baseline restored")
 field.enable(true)
 check(field.texture==first,"Reuse tracks after changing season")
 quit(1 if fails else 0)
