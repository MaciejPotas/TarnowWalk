extends SceneTree
class GroundedStride:
 var global_position=Vector3.ZERO
 func is_on_floor():return true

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
 check(field.walkway.get_shader_parameter("prints")==tracks.texture,"Street and pavement share the walking mask")
 # Follow the same coordinates as the ray from survey camera 11, first
 # along the setts and then onto slab surface 1 across the lowered kerb.
 var walker=GroundedStride.new()
 var shared=true
 for end in [0,1]:
  tracks.reset()
  for i in 16:
   var step=i if end==0 else 15-i
   var x=2.2-.74*step
   var z=-4.85+.38*step
   walker.global_position=Vector3(x,.014596*x-.026497*z+(.075 if x< -4.4 else .0),z)
   tracks.tick(walker,true,ground)
   field.sync()
   if i>0:
    shared=shared and field.walkway.get_shader_parameter("print_center").distance_to(walker.global_position)<.001
    shared=shared and not tracks.steps.is_empty()
  check(shared and tracks.steps.size()==15,"Continuous tracks crossing Krakowska, pass "+str(end+1))
 var first=field.texture
 field.enable(false)
 check(not field.flags.get_shader_parameter("square_detail") and not ground.get_shader_parameter("square_contacts"),"Baseline restored")
 field.enable(true)
 check(field.texture==first,"Reuse tracks after changing season")
 quit(1 if fails else 0)
