extends RefCounted

var cathedral_corner=preload("res://k63/katedralna.gd").new()
var frames=preload("res://k63/targowa.gd").new()
var corner=preload("res://k63/batorego.gd").new()
var shop=preload("res://k63/walowa_shop.gd").new()
var seats=preload("res://k63/benches.gd").new()
var coach=preload("res://k63/coach.gd").new()
var stonework=preload("res://k63/stonework.gd").new()
var banks=preload("res://k63/banks.gd").new()
var surfaces=[]
var fields={}
var snow_layers=[]
var enabled=false
var soft_sun=false
var msaa_backup=-1
var prior_angle=0.
var previous_debanding=false
var contrast_backup=1.
var contrast_active=false
var last_dusk=-1.

func setup(world,env,loader=null):
 if loader and loader.budget_spent():await loader.stage(33,"Detale placu Sobieskiego")
 cathedral_corner.setup(world,env.window_nodes[0])
 if loader and loader.budget_spent():await loader.stage(33,"Detale placu Sobieskiego")
 frames.setup(world)
 if loader and loader.budget_spent():await loader.stage(33,"Detale placu Sobieskiego")
 corner.setup(world)
 if loader and loader.budget_spent():await loader.stage(33,"Detale placu Sobieskiego")
 shop.setup(world,env.window_nodes[0])
 if loader and loader.budget_spent():await loader.stage(33,"Detale placu Sobieskiego")
 seats.setup(world)
 if loader and loader.budget_spent():await loader.stage(33,"Detale placu Sobieskiego")
 coach.setup(world,env.window_mat.get_shader_parameter("square_view"))
 if loader and loader.budget_spent():await loader.stage(33,"Detale placu Sobieskiego")
 stonework.setup(world)
 stonework.sash.set_shader_parameter("square_view",env.window_mat.get_shader_parameter("square_view"))
 if loader and loader.budget_spent():await loader.stage(33,"Detale placu Sobieskiego")
 banks.setup(world,env.snowfield.flags)
 for row in env.plaza.masonry:
  surfaces.append([row[3],"palace" if row[3].get_shader_parameter("palace") else "targowa"])
 snow_layers=[env.coating,env.snowfield.flags,env.snowfield.rail,env.snowfield.walkway,env.snowfield.kerb]
 for m in snow_layers+[env.square.wet,coach.border]:
  surfaces.append([m,"ground"])

func texture(key,w,h,format):
 var bytes=FileAccess.get_file_as_bytes("res://k63/"+key)
 var image=Image.create_from_data(w,h,false,format,bytes)
 image.generate_mipmaps()
 return ImageTexture.create_from_image(image)

func load_fields():
 fields["ground"]=texture("ground.rgba",1280,1024,Image.FORMAT_RGBA8)
 fields["palace"]=texture("palace.rg",1600,768,Image.FORMAT_RG8)
 fields["targowa"]=texture("targowa.rg",800,768,Image.FORMAT_RG8)
 fields["micro"]=texture("micro.rgba",512,512,Image.FORMAT_RGBA8)
 fields["powder"]=texture("powder.rgba",512,512,Image.FORMAT_RGBA8)
 for material in snow_layers:material.set_shader_parameter("powder_map",fields.powder)
 for rec in surfaces:
  rec[0].set_shader_parameter("visibility_map",fields[rec[1]])
  rec[0].set_shader_parameter("micro_map",fields.micro)

func enable(active,winter):
 enabled=active
 last_dusk=-1.
 cathedral_corner.enable(active)
 frames.enable(active)
 corner.enable(active,winter)
 shop.enable(active)
 seats.enable(active,winter)
 coach.enable(active)
 stonework.enable(active)
 banks.enable(active and winter)
 if active and winter and fields.is_empty():load_fields()
 for rec in surfaces:rec[0].set_shader_parameter("relief_pass",active and winter)

func light(a,blue,dark,quality):
 # Preserve the player's settings, including the fallback renderer.
 var high=enabled and quality==2 and RenderingServer.get_current_rendering_method()=="forward_plus"
 # Compatibility lacks temporal anti-aliasing. Keep the existing sample
 # count if higher and restore it exactly on a preset change.
 var vp=a.get_viewport()
 if enabled and quality==2 and RenderingServer.get_current_rendering_method()=="gl_compatibility":
  if msaa_backup<0:
   msaa_backup=vp.msaa_3d
   vp.msaa_3d=maxi(msaa_backup,Viewport.MSAA_2X)
 elif msaa_backup>=0:
  vp.msaa_3d=msaa_backup
  msaa_backup=-1
 if high!=soft_sun:
  var viewport=a.get_viewport()
  if high:
   prior_angle=a.sun.light_angular_distance
   previous_debanding=viewport.use_debanding
   a.sun.light_angular_distance=.55
   viewport.use_debanding=true
  else:
   a.sun.light_angular_distance=prior_angle
   viewport.use_debanding=previous_debanding
  soft_sun=high
 if enabled and blue>.001:
  if not contrast_active:contrast_backup=a.env.adjustment_contrast
  contrast_active=true
  a.env.adjustment_contrast=lerpf(contrast_backup,.984,blue)
 elif contrast_active:
  a.env.adjustment_contrast=contrast_backup
  contrast_active=false
 if not enabled:return
 cathedral_corner.light(blue,dark)
 corner.light(blue,dark)
 seats.light(blue,dark)
 coach.light(blue,dark)
 stonework.light(blue,dark)
 banks.light(blue,dark)
 if blue!=last_dusk:
  last_dusk=blue
  # The display switches can also change when the time stays the same.
  # enable() invalidates last_dusk on each such menu change.
  var west=a.square.wet.get_shader_parameter("west_lights")
  for m in snow_layers:
   m.set_shader_parameter("display_mask",Vector4(west.x,west.y,west.z,a.plaza.arch_on))
  for rec in surfaces:
   if rec[1]=="ground":rec[0].set_shader_parameter("dusk_shadow",blue)
