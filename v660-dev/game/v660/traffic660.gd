extends Node3D
# New visuals follow CityLife's own moving root. Its original box,
# skeleton and route simulation remain untouched.
const Geo=preload("res://v660/models.gd")
const LENGTHS=[3.25,3.98,4.52,4.61,4.27,4.71,4.46,4.84]
const WIDTHS=[1.54,1.72,1.80,1.83,1.81,1.92,1.83,1.96]
var vehicle
var last
var total=0.
var previous_speed=0.
var yaw=0.
var radius
var brake
var wheels=[]
var angle=0.
static func mount(sk):
 var axle=sk.get_bone_global_rest(sk.find_bone("axle_front")).origin.z
 var index=-1
 for i in 8:
  if absf(LENGTHS[i]*.285-axle)<.003:index=i
 if index<0:return false
 var car=new()
 car.name="Traffic660"
 sk.add_child(car)
 car.install(index)
 sk.get_child(0).hide()
 return true
func install(index):
 var size0=Geo.dimensions(index)
 var ratios=Vector3(WIDTHS[index]/size0.x,1.,LENGTHS[index]/size0.z)
 vehicle=Geo.car(index)
 add_child(vehicle)
 vehicle.rotation.y=PI
 vehicle.scale=ratios
 Geo.parked(vehicle,false)
 var shell_node=vehicle.get_node("shell")
 shell_node.visibility_range_end=39.
 vehicle.get_node("low").visibility_range_begin=39.
 for key in ["beam","tail"]:
  shell_node.get_node(key).show()
 for key in ["Light0","Light1","snow"]:
  shell_node.get_node(key).free()
 for j in 4:
  var wheel=vehicle.get_node("Axle%d"%j)
  wheels.append(wheel)
  wheel.get_node("wheel").visibility_range_end=39.
 var eye=Geo.cockpit(index)
 var d=Geo.new()
 var coat=Color("34333a")
 var face=Color("aa785b")
 var hair=Color("493329")
 d.box(eye+Vector3(0.,-.321,.044),Vector3(.403,.451,.236),coat,1,.086)
 d.box(eye+Vector3(0.,-.034,.016),Vector3(.169,.229,.197),face,1,.061)
 d.box(eye+Vector3(0.,.062,.026),Vector3(.181,.113,.211),hair,1,.048)
 d.tube(eye+Vector3.DOWN*.206,eye,.07,face,1)
 for s in [-1.,1.]:
  var shoulder=eye+Vector3(.179*s,-.257,.01)
  var elbow=eye+Vector3(.211*s,-.464,-.119)
  var hand=eye+Vector3(.14*s,-.337,-.369)
  d.tube(shoulder,elbow,.067,coat)
  d.tube(elbow,hand,.055,coat)
  d.box(hand,Vector3(.079,.107,.116),face,1,.036)
  d.box(eye+Vector3(.038*s,-.003,-.083),Vector3(.027,.009,.009),hair,1)
 Geo._add(vehicle,"Driver",d.bake()["shell"],25.)
 brake=shell_node.get_node("brake")
 radius=vehicle.get_meta("radius")
 last=global_position
 yaw=global_rotation.y
 set_meta("type",index)
func _process(dt):
 var p=global_position
 var leap=p-last
 last=p
 var turn=wrapf(global_rotation.y-yaw,-PI,PI)
 yaw=global_rotation.y
 if not is_visible_in_tree() or leap.length()>1.75 or dt<=0.:return
 var distance=leap.dot(global_basis.z.normalized())
 total+=distance
 var speed=absf(distance)/dt
 if speed<.04 or previous_speed>speed+1.6:brake.show()
 elif speed>.4:brake.hide()
 previous_speed=speed
 var camera=get_viewport().get_camera_3d()
 if not camera or camera.global_position.distance_squared_to(p)>1936.:return
 var steer=atan(turn*2.761/maxf(.05,absf(distance)))
 angle=lerpf(angle,clampf(steer,-.517,.517),minf(.9,dt*6.))
 for j in 4:
  wheels[j].basis=Basis(Vector3.UP,angle if j<2 else 0.)*Basis(Vector3.RIGHT,-total/radius)

