extends Node3D
# Positions occupy the sides of tables. Cross aisles remain clear even
# when the person turns toward another shopper. Poses are illustrative.
# [table, side, offset along counter, resident, wardrobe, height, activity]
const PEOPLE=[
 [14,1,.47,2,1,1.71,"offer"],
 [1,-1,-.38,4,0,1.74,"choose"],
 [16,-1,.27,12,2,1.66,"choose"],
 [16,1,.14,13,1,1.59,"talk"],
 [4,1,-.56,5,0,1.72,"offer"],
 [19,-1,-.52,0,1,1.8,"bag"],
 [8,1,.28,14,0,1.77,"talk"],
 [9,1,-.51,1,2,1.64,"choose"],
 [22,-1,.32,15,2,1.68,"offer"],
 [25,1,-.74,3,1,1.83,"bag"],
 [26,-1,-.34,6,0,1.69,"choose"],
 [12,1,.48,7,2,1.61,"talk"]]
var poses=[]
var elapsed=0.
var city
var street
var interval=0.
var grounded=false
var frame
var showing=false
var sample_rotations=[]
var sampled=false

func setup(district,layout):
 city=district.a.city
 street=district.a.street
 frame=Transform3D(layout.b,layout.O)
 name="BurekCustomers"
 district.add_child(self)
 var serial=street.serial
 var winter=city.settings.values.season==2
 # The pedestrian spawner usually supplies this material. The imported GLBs
 # store their faces, shoes and clothing colours in the vertex stream.
 var fabric=StandardMaterial3D.new()
 fabric.vertex_color_use_as_albedo=true
 fabric.roughness=.88
 var dressed=0
 for i in PEOPLE.size():
  var row=PEOPLE[i]
  var x=(row[0]%14)*2.85-18.5+row[1]*.941
  var z=(2.833 if row[0]<14 else -2.833)+row[2]
  var actor=StaticBody3D.new()
  actor.name="MarketVisitor_%02d"%i
  actor.collision_layer=0
  actor.collision_mask=0
  add_child(actor)
  actor.global_position=layout.pos(x,layout.level(x,z),z)
  actor.rotation.y=layout.A-row[1]*PI*.5
  var model=load("res://citylife/assets/person_%02d_%d_2.glb"%[row[3],row[4]]).instantiate()
  actor.add_child(model)
  var skeleton=model.find_child("Skeleton3D",true,false)
  if not skeleton:
   push_error("No market skeleton for "+actor.name)
   actor.queue_free()
   continue
  var bounds=skeleton.get_child(0).mesh.get_aabb()
  var scale_factor=row[5]/bounds.size.y
  model.scale=Vector3.ONE*scale_factor
  model.position.y=-bounds.position.y*scale_factor
  street.serial=i+2
  street.dress(skeleton)
  var figure=skeleton.get_child(0)
  figure.material_override=fabric
  var palette=figure.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
  if palette and figure.get_active_material(0).vertex_color_use_as_albedo:
   for c in palette:
    if c.r<.52 and c.g<.52 and c.b<.52:
     dressed+=1
     break
  street.contact(actor,skeleton,false)
  var capsule=CollisionShape3D.new()
  var shape=CapsuleShape3D.new()
  shape.radius=.235
  shape.height=row[5]
  capsule.shape=shape
  capsule.position.y=shape.height*.5
  actor.add_child(capsule)
  var bones={}
  for key in ["head","chest","armL","armR","foreL","foreR"]:
   var id=skeleton.find_bone(key)
   if id>=0:bones[key]=[id,skeleton.get_bone_pose_rotation(id)]
  poses.append([actor,skeleton,bones,row[6],i*2.399,.71+.12*(i%5)])
  if i==0:print("TW_MARKET model ",bounds," bones=",bones.keys())
 street.serial=serial
 set_crowd(winter and city.settings.values.people>0)
 print("TW_MARKET actors ",poses.size())
 print("TW_MARKET colored ",dressed)

func set_crowd(enabled):
 showing=enabled
 visible=enabled
 for pose in poses:pose[0].collision_layer=2 if enabled else 0

func rotate_part(pose,key,x,y,z):
 var joint=pose[2].get(key)
 if joint:pose[1].set_bone_pose_rotation(joint[0],joint[1]*Quaternion.from_euler(Vector3(x,y,z)))

func _physics_process(dt):
 if not city:return
 if not grounded:
  var failure=0
  for pose in poses:
   var p=pose[0].global_position
   var y=city.floor_at(p,p.y,1.16)
   if is_finite(y):pose[0].global_position.y=y
   else:failure+=1
  grounded=true
  print("TW_MARKET grounding failures ",failure)
  var observed=[]
  for pose in poses:
   var p=frame.affine_inverse()*pose[0].global_position
   var contact=pose[0].get_child(-1)
   observed.append([p.x,p.z,contact.shape.radius,contact.shape.height,pose[3],pose[2].size()])
  print("TW660 Burek customers ",JSON.stringify(observed))
 var enabled=city.settings.values.season==2 and city.settings.values.people>0
 if enabled!=showing:set_crowd(enabled)
 if not showing:return
 elapsed+=dt
 interval-=dt
 if interval>0.:return
 var camera=get_viewport().get_camera_3d()
 if not camera:return
 var distance=frame.origin.distance_to(camera.global_position)
 interval=.25 if distance>78. else .055 if distance>38. else .025
 if distance>78.:return
 var rotations=[]
 for pose in poses:
  var phase=elapsed*pose[5]+pose[4]
  var action=pose[3]
  var reach=smoothstep(.15,.92,sin(phase))
  var lean=.032+.13*reach if action!="talk" else .019*sin(phase*2.)
  var look=.27*sin(phase*.56)+.092*sin(phase*1.35)
  var nod=.108*sin(phase*3.4) if action=="talk" else (.16+.135*reach)
  var arm=.14+reach*(.62 if action=="offer" else .33)
  var elbow=.23+.38*reach
  rotate_part(pose,"chest",lean,look*.49,.021*cos(phase*1.9))
  rotate_part(pose,"head",nod,look,look*.15)
  rotate_part(pose,"armR",-arm,0.,-.084)
  rotate_part(pose,"foreR",-elbow,0.,0.)
  rotate_part(pose,"armL",-.16-.19*reach,0.,.067)
  rotate_part(pose,"foreL",-.62 if action=="bag" else -.18-.14*reach,0.,0.)
  if not sampled:rotations.append(pose[1].get_bone_pose_rotation(pose[2].head[0]))
 if not sampled:
  if sample_rotations.is_empty():sample_rotations=rotations
  else:
   var changed=0
   for i in rotations.size():
    if sample_rotations[i].angle_to(rotations[i])>.001:changed+=1
   if changed==poses.size():
    sampled=true
    print("TW660 Burek animated ",changed)
