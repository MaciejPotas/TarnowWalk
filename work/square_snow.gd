extends RefCounted

# A 24 x 12 m patch in the tram's axes. One texel is 1.56 cm. This map
# contains older, softened prints only. Fresh prints follow the walker.
const WIDTH=1536
const HEIGHT=768
const SCALE=64.
const CORNER=Vector2(-16,-10)
var rail:ShaderMaterial
var ground:ShaderMaterial
var texture:ImageTexture
var enabled=false
var walkway:ShaderMaterial
var flags:ShaderMaterial
var surfaces=[]
const LOCAL=preload("res://citylife/snow_local.gdshader")

func setup(coating:ShaderMaterial):
 ground=coating
 flags=ShaderMaterial.new()
 flags.shader=LOCAL
 flags.set_shader_parameter("shelter",coating.get_shader_parameter("shelter"))
 flags.set_shader_parameter("prints",coating.get_shader_parameter("prints"))
 walkway=flags.duplicate()
 walkway.set_shader_parameter("walkway",true)
 rail=flags.duplicate()
 rail.set_shader_parameter("rail_only",true)
 # Share the player's live footprint mask even if the material was duplicated.
 for layer in [rail,walkway]:
  layer.set_shader_parameter("prints",ground.get_shader_parameter("prints"))

func bind_square(world,paving):
 for entry in [[paving,0,flags],[world.get_node("City/Street stonework"),1,walkway]]:
  var layer=entry[0].get_active_material(entry[1]).duplicate()
  layer.next_pass=entry[2]
  surfaces.append([entry[0],entry[1],null,layer])

func enable(active:bool):
 if active and not texture:
  var image=make_tracks()
  image.generate_mipmaps()
  texture=ImageTexture.create_from_image(image)
  for m in [flags,rail,walkway]:m.set_shader_parameter("old_tracks",texture)
 enabled=active
 ground.set_shader_parameter("square_contacts",active)
 walkway.set_shader_parameter("square_contacts",active)
 for m in [flags,rail,walkway]:m.set_shader_parameter("square_detail",active)
 # Seasonal changes may have replaced our override with the standard dry
 # material already. Never undo that change or wrap a layer twice.
 for row in surfaces:
  var current=row[0].get_surface_override_material(row[1])
  if active and current!=row[3]:
   row[2]=current
   row[0].set_surface_override_material(row[1],row[3])
  elif not active and current==row[3]:
   row[0].set_surface_override_material(row[1],row[2])

func sync():
 if enabled and rail:
  var pos=ground.get_shader_parameter("print_center")
  var cover=ground.get_shader_parameter("cover")
  if flags.get_shader_parameter("print_center")==pos and flags.get_shader_parameter("cover")==cover:return
  for m in [flags,rail,walkway]:
   m.set_shader_parameter("print_center",pos)
   m.set_shader_parameter("cover",cover)

static func stamp(mask,position,heading,side,scale,amount,rng):
 var center=(position-CORNER)*SCALE
 var forward=heading.rotated(side*.10)
 var lateral=Vector2(-forward.y,forward.x)
 var heel_load=rng.randf_range(.41,1.14)
 var toe_load=rng.randf_range(.52,1.14)
 var tread_pitch=rng.randf_range(70.,132.)
 var twist=rng.randf_range(-.39,.39)
 var slip=rng.randf_range(0.,.042)
 for y in range(maxi(0,int(center.y)-15),mini(HEIGHT,int(center.y)+16)):
  for x in range(maxi(0,int(center.x)-15),mini(WIDTH,int(center.x)+16)):
   var delta=(Vector2(x+.5,y+.5)-center)/(SCALE*scale)
   var v=delta.dot(forward)
   var u=delta.dot(lateral)
   # Heel, instep and toecap carry different loads. The toe scuffs
   # forward while the boot turns. Crumbly lips lie outside the tread.
   u+=twist*maxf(0.,v)+rng.randf_range(-.007,.007)
   var toe=Vector2((u+.007*side)/.061,(v-.056-slip*.36)/(.095+slip)).length()
   var heel=Vector2(u/.05,(v+.085)/.052).length()
   var arch=Vector2((u-.021*side)/.029,v/.077).length()
   var dist=minf(minf(heel,toe),arch)+rng.randf_range(-.13,.13)
   if dist>1.92:continue
   var tread=.84+.16*cos((v-absf(u)*.44)*tread_pitch)
   var load=lerpf(heel_load,toe_load,smoothstep(-.064,.056,v))
   var depth=(1.-smoothstep(.42,1.29,dist))*amount*tread*load
   var rim=(1.-smoothstep(.0,.56,absf(dist-1.31)))*amount*rng.randf_range(.28,1.25)
   var prev=mask.get_pixel(x,y)
   mask.set_pixel(x,y,Color(maxf(prev.r,depth),maxf(prev.g,rim),0.))

static func trail(mask,rng,a,b,c,scale,strength):
 var count=roundi((a.distance_to(b)+b.distance_to(c))/(.66*scale))
 for i in count:
  var t=(i+.5+rng.randf_range(-.16,.16))/count
  var left=a.lerp(b,t)
  var right=b.lerp(c,t)
  var forward=(right-left).normalized()
  var side=1 if i%2 else -1
  var pos=left.lerp(right,t)+Vector2(-forward.y,forward.x)*side*rng.randf_range(.07,.111)
  var depth=strength*rng.randf_range(.54,1.)
  stamp(mask,pos,forward.rotated(rng.randf_range(-.14,.14)),side,scale,depth,rng)

static func make_tracks():
 var mask=Image.create(WIDTH,HEIGHT,false,Image.FORMAT_RG8)
 var rng=RandomNumberGenerator.new()
 rng.seed=650563
 trail(mask,rng,Vector2(-16,-6.8),Vector2(-5,-2.8),Vector2(8,-5.7),1.,.98)
 trail(mask,rng,Vector2(-2,-10),Vector2(-3.9,-4.4),Vector2(-9,-2.5),.89,.9)
 trail(mask,rng,Vector2(-14,-10),Vector2(-8,-5.6),Vector2(-1,-2.6),1.05,.81)
 trail(mask,rng,Vector2(8,-7.3),Vector2(-1,-3.3),Vector2(-16,-5.1),.84,.58)
 return mask
