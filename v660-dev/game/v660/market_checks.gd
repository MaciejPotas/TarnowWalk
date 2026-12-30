extends RefCounted

# Test coordinates follow the survey axis, with sight lines between the posts.
const CENTRE=Vector3(182.39,-7.12,116.1)
const DETAILS={
 "E424":[-12.068,1.786,-5.434,-12.891,1.776,-6.694,69.],
 "E3B4":[5.6,1.739,-2.121,5.318,1.65,-6.72,53.],
 "E3B3":[17.146,1.599,-4.593,19.086,1.592,-6.651,48.],
 "DDC3":[11.2,1.422,3.719,11.94,1.484,8.802,49.],
 "E2B5":[-8.742,1.438,4.542,-10.217,1.381,8.703,42.]
}
const AISLE={
 "E424":[-19.51,1.754,-.24,-6.47,1.843,-4.73,55.],
 "E3B4":[-.048,1.694,.376,6.767,1.656,-5.11,56.],
 "E3B3":[23.17,1.625,-.53,16.506,1.674,-4.853,63.],
 "DDC3":[19.832,1.452,.275,9.74,1.662,4.35,57.],
 "E2B5":[-18.7,1.609,.92,-5.37,1.583,3.73,56.]
}

static func compose(camera,id,angle):
 if angle not in [3,4]:return
 var pose=DETAILS[id] if angle==3 else AISLE[id]
 var basis=Basis(Vector3.UP,.44)
 camera.global_position=CENTRE+basis*Vector3(pose[0],pose[1],pose[2])
 camera.look_at(CENTRE+basis*Vector3(pose[3],pose[4],pose[5]))
 camera.fov=pose[6]

static func measure(district,space):
 var frame=Transform3D(Basis(Vector3.UP,.44),CENTRE)
 var q=PhysicsRayQueryParameters3D.new()
 q.collision_mask=1
 var posts=[]
 for i in 32:
  var x=-21.+(i%16)*2.8
  var center=Vector3(x,1.42,-5.15 if i<16 else 5.15)
  for j in 4:
   var a=j*PI*.5
   q.from=frame*(center+Vector3(cos(a),0.,sin(a))*.49)
   q.to=frame*center
   var hit=space.intersect_ray(q)
   posts.append([str(hit.collider.name),q.to.distance_to(hit.position)] if hit else null)
 print("TW660 Burek pillars ",JSON.stringify(posts))
 var tops=[]
 for i in 28:
  var x=(i%14)*2.85-18.5+(.273 if i%14==7 else 0.)
  var z=2.833 if i<14 else -2.833
  for offset in [Vector2.ZERO,Vector2(.381,1.206),Vector2(-.381,1.206),Vector2(.381,-1.206),Vector2(-.381,-1.206)]:
   q.from=frame*Vector3(x+offset.x,1.611,z+offset.y)
   q.to=q.from-Vector3.UP*1.35
   var hit=space.intersect_ray(q)
   tops.append([str(hit.collider.name),hit.position.y,hit.normal.y] if hit else null)
 print("TW660 Burek tables ",JSON.stringify(tops))
 var aisles=[]
 for y in [.536,1.44]:
  for side in [-1.,0.,1.]:
   for z in [side*1.312,-5.91+side*.306]:
    q.from=frame*Vector3(-21.418,y,z)
    q.to=frame*Vector3(21.418,y,z)
    var hit=space.intersect_ray(q)
    aisles.append(str(hit.collider.name) if hit else null)
   q.from=frame*Vector3(.32+side*.684,y,-6.188)
   q.to=frame*Vector3(.32+side*.684,y,6.188)
   var cross_hit=space.intersect_ray(q)
   aisles.append(str(cross_hit.collider.name) if cross_hit else null)
 print("TW660 Burek corridors ",JSON.stringify(aisles))
 var signs=[]
 for plate in district.find_children("BurekPair_*","Label3D",false,false):
  var local=frame.affine_inverse()*plate.global_transform
  signs.append([str(plate.name),plate.text,local.origin.x,local.origin.y,local.origin.z,local.basis.z.z])
 print("TW660 Burek pairs ",JSON.stringify(signs))
 var shops=[]
 for plate in district.find_children("BurekShop*","Label3D",false,false):
  var local=frame.affine_inverse()*plate.global_transform
  shops.append([plate.text,local.origin.x,local.origin.y,local.origin.z,local.basis.z.z])
 print("TW660 Burek shops ",JSON.stringify(shops))
 var fronts=[]
 for building in [[299.815,-135.498,292.035,-134.108,[1.257,3.578,6.426]],[309.255,-137.348,299.815,-135.498,[1.193,4.086,6.359,8.522]]]:
  var origin=Vector3(building[0],0.,building[1])
  var axis=(Vector3(building[2],0.,building[3])-origin).normalized()
  var normal=axis.cross(Vector3.UP)
  for x in building[4]:
   for y in [8.072,8.815]:
    for delta in [-.829,.112,.836]:
     q.to=origin+axis*(x+delta)+Vector3.UP*y
     q.from=q.to+normal*.72
     var hit=space.intersect_ray(q)
     fronts.append([x,y,delta,q.to.distance_to(hit.position)] if hit else null)
 print("TW660 Zydowska depth ",JSON.stringify(fronts))

static func weather(district):
 var surface=district.get_node("DH_Swit_DE03/EastDrive").get_active_material(0)
 var square=district.get_node("DH_Swit_DE03/Apron").get_active_material(0)
 var snow=surface.get_shader_parameter("powder")
 print("TW660 Swit drive material ",JSON.stringify([surface.get_shader_parameter("east_drive"),
  surface.get_shader_parameter("road_mesh"),surface.get_shader_parameter("winter")==district.winter,
  snow!=null and snow==square.get_shader_parameter("powder"),surface.get_shader_parameter("distance_map")!=null,
  surface.get_shader_parameter("water")]))
