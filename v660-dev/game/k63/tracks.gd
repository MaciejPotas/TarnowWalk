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
 # Anchor variations to the stride position, not the current image
 # origin. An old tread must not change shape as the walker advances.
 var pace=sin(center.dot(Vector2(4.87,2.52)))
 var roll=sin(center.dot(Vector2(1.63,-3.22)))
 steps.append([center+side*(.087+.021*roll)*lateral,direction,side,pace,roll])
 side=-side
 last=p
 if steps.size()>18:steps.pop_front()
 image.fill(Color.BLACK)
 for step in steps:
  var uv=((step[0]-center)/SPAN+Vector2(.5,.5))*SIZE
  if uv.x<12 or uv.y<12 or uv.x>=SIZE-12 or uv.y>=SIZE-12:continue
  var forward=step[1].rotated(.09*step[2]+.052*step[3])
  imprint(image,uv,forward,step[2],SIZE/SPAN,.91+.08*step[4],.85-.15*step[4],.82+.14*step[3],.11*step[4],.029+.021*step[3],false)
 texture.update(image)
 mat.set_shader_parameter("print_center",p)

# The heel lands first. The foot rolls onto the outside edge, then the
# ball and toes push off and throw loose snow forward. Do not ring the
# whole sole with a raised border. The same load model is used for the
# weathered two-channel map and for the moving R8 impression mask.
static func imprint(mask,origin,forward,side,ppm,scale,heel,toe,twist,slip,worn):
 var across=Vector2(-forward.y,forward.x)
 var radius=ceili(ppm*scale*(.202+slip))
 var inv=1./(ppm*scale)
 var sign_side=float(side)
 var soft=.044 if worn else .016
 for y in range(maxi(0,int(origin.y)-radius),mini(mask.get_height(),int(origin.y)+radius+1)):
  for x in range(maxi(0,int(origin.x)-radius),mini(mask.get_width(),int(origin.x)+radius+1)):
   var delta=(Vector2(x+.5,y+.5)-origin)*inv
   var v=delta.dot(forward)
   var u=delta.dot(across)*sign_side+twist*maxf(0.,v)
   if absf(u)>.128 or v<-.184 or v>.20+slip:continue
   var chip=sin(77.*u+89.*v+twist*41.)*sin(169.*v-68.*u)
   var shifted=u+chip*(.008 if worn else .002)
   var rear=Vector2(maxf(.0,absf(shifted)-.019),maxf(.0,absf(v+.088)-.022)).length()-.031
   var ball=Vector2(shifted+.006,(v-.061)*.71).length()-.058
   var tip=Vector2(shifted+.016,(v-.116-.36*slip)*.91).length()-.032
   var arch=Vector2(shifted-.031,(v+.014)*.37).length()-.019
   var sole=minf(rear,minf(minf(ball,tip),arch))
   var fill=1.-smoothstep(-.018-soft*.39,soft,sole)
   var load=lerpf(heel,toe,smoothstep(-.071,.058,v))
   var flex=.64+.36*smoothstep(.0,.049,absf(v+.028))
   var block=cos((v+.31*absf(shifted))*152.+.51*sign_side)
   var tread=(.89+.107*block+.134*chip) if worn else (.71+.29*smoothstep(-.51,.18,block))
   var pressure=clampf(fill*load*tread*flex,.0,1.)
   # Slip at the toe and a broken lateral scrape. The interior pixels
   # stay dark where the next foot falls across an older ridge.
   var drift=.0
   if worn:
    var kick=Vector2(u+.011,v-.161-slip*.63).length()
    var scrape=Vector2(u-.073-.011*chip,(v-.019)*.53).length()
    var swept=maxf(1.-smoothstep(.007,.063,kick),.69*(1.-smoothstep(.006,.039,scrape)))
    drift=clampf(swept*toe*(.78+.48*chip)*(1.-pressure),.0,.95)
   if pressure<.004 and drift<.004:continue
   var prev=mask.get_pixel(x,y)
   mask.set_pixel(x,y,Color(maxf(prev.r,pressure),maxf(prev.g*(1.-pressure),drift),0.))
