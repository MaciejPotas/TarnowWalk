extends RefCounted

static func xyz(v):
 return [v.x,v.y,v.z]

# Keep special portals distinct from automatic wall openings. Their
# frames and door colliders are proud of the facade, not in the wall.
static func compose(district,space,c,key):
 var leaf=district.storefronts.get(key)
 if not leaf:
  push_error("Missing shop leaf "+key)
  return
 var center=leaf[0]
 var side=leaf[1]
 var outward=leaf[2]
 var width=leaf[3]
 var height=leaf[4]
 for depth in [3.62,3.21,3.981,3.04]:
  var eye=center+outward*depth
  var ground=space.intersect_ray(PhysicsRayQueryParameters3D.create(eye+Vector3.UP*.43,eye-Vector3.UP*2.7,1))
  if not ground or ground.normal.y<.85:continue
  eye.y=ground.position.y+1.53
  var hits=[]
  for u in [-.35,0.,.35]:
   for v in [-.36,0.,.36]:
    var target=center+side*(u*width)+Vector3.UP*(v*height)
    var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(eye,target-outward*.16,1))
    if not hit or hit.position.distance_to(target)>.196:continue
    hits.append([xyz(hit.position),str(hit.collider.get_path())])
  if hits.size()!=9:continue
  c.global_position=eye
  c.look_at(center)
  c.fov=clampf(rad_to_deg(2.*atan2(height*.5+.815,depth)),52.,72.)
  print("TW660 shop leaf ",JSON.stringify([key,xyz(center),xyz(side),xyz(outward),width,height,xyz(eye),ground.position.y,hits]))
  return
 push_error("Occluded shop leaf "+key)
