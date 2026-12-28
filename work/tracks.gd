extends RefCounted
# Compact local impression map. Generated only on a grounded stride.
const SIZE=512
const SPAN=10.0
const STEP=.62
var image=Image.create(SIZE,SIZE,false,Image.FORMAT_R8)
var texture=ImageTexture.create_from_image(image)
var steps=[]
var last=Vector3.INF
var side=1
var enabled=false

func bind(mat):
 mat.set_shader_parameter("prints",texture)
 mat.set_shader_parameter("print_span",SPAN)

func reset():
 last=Vector3.INF
 side=1
 steps.clear()
 image.fill(Color.BLACK)
 texture.update(image)

func tick(walker,snow,mat):
 if not snow:
  if enabled:reset()
  enabled=false
  return
 enabled=true
 if not walker or not walker.is_on_floor():return
 var p=walker.global_position
 if not last.is_finite() or last.distance_to(p)>2.0:
  if not steps.is_empty():reset()
  last=p
  return
 var delta=Vector2(p.x-last.x,p.z-last.z)
 if delta.length()<STEP:return
 var direction=delta.normalized()
 var lateral=Vector2(-direction.y,direction.x)
 var center=Vector2(p.x,p.z)
 steps.append([center+side*.096*lateral,direction,side])
 side=-side
 last=p
 if steps.size()>18:steps.pop_front()
 image.fill(Color.BLACK)
 for step in steps:
  var uv=((step[0]-center)/SPAN+Vector2(.5,.5))*SIZE
  if uv.x<10 or uv.y<10 or uv.x>=SIZE-10 or uv.y>=SIZE-10:continue
  var forward=step[1].rotated(.09*step[2])
  var across=Vector2(-forward.y,forward.x)
  for y in range(int(uv.y)-9,int(uv.y)+10):
   for x in range(int(uv.x)-9,int(uv.x)+10):
    var pixel=(Vector2(x+.5,y+.5)-uv)*SPAN/SIZE
    var u=pixel.dot(across)
    var v=pixel.dot(forward)
    var toe=Vector2(u/.061,(v-.051)/.096).length()
    var heel=Vector2(u/.048,(v+.089)/.05).length()
    var depth=1.-smoothstep(.77,1.14,minf(toe,heel))
    if depth>0.:
     var tread=.74 if cos(136.*(v+.32*absf(u)))>.36 else 1.
     image.set_pixel(x,y,Color(depth*tread,0,0))
 texture.update(image)
 mat.set_shader_parameter("print_center",p)
