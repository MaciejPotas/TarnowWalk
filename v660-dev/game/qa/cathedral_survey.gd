extends RefCounted

# Headless-only observer attached after the startup test's initial physics frames.
static func collect(scene):
 if DisplayServer.get_name()!="headless":return
 var space=scene.get_viewport().world_3d.direct_space_state
 var rows=[]
 var mid=Vector3(146.565,8.049,-128.938)
 var outward=Vector3(1.78,0.,-.20).normalized()
 var across=Vector3(-outward.z,0.,outward.x)
 for offset in [-.48,0.,.48]:
  for step2 in range(2,26):
   var at=mid+outward*(step2*.5)+across*offset
   var g=space.intersect_ray(PhysicsRayQueryParameters3D.create(at+Vector3.UP*2.,at-Vector3.UP*4.,1))
   var rec=[step2*.5,offset]
   if not g.is_empty():
    var eye=g.position+Vector3.UP*1.63
    rec.append([eye.x,eye.y,eye.z])
    var reach=space.intersect_ray(PhysicsRayQueryParameters3D.create(eye-Vector3.UP*1.24,eye+Vector3.UP*.32,1))
    rec.append(str(reach.collider.name) if not reach.is_empty() else "")
    for h in [1.32,2.64,5.43]:
     var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(eye,mid+Vector3.UP*h-outward*.6,1))
     rec.append([str(hit.collider.name),(hit.position-mid).dot(outward)] if not hit.is_empty() else [])
   rows.append(rec)
 print("TW_D719_RAYS ",JSON.stringify(rows))
