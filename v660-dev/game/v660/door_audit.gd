extends RefCounted

# Outstanding door, sill and low-detail views from the AT review. Keep
# individually calibrated cameras outside this set.
const IDS=["E15C","DC3B","DC3F","DCFB","DCFD","DD07","DD1D","E197","DDF5","DD41","E08D","1246","124A","0751","0758","0D79","0D7A","0E33","0EFA","0EFF","CEA8","CEBA","E84A","E86C","E0D9","E0E2","D68F","DC7E","DEBB","DEBC","DF76","DF7A","DE01","DF80","D6A9","DBDF","E749","E74A","E82A","E8F1","1169","116A","1031","1032","1128","06A5","128F","0F3B","0FBD","CBA7","D1B1","D65C","D716","DC42","DA17","DC44","E431","113F","12D8","osm-221182514","osm-1000027256","osm-1034298916","osm-213811670","osm-924935615","osm-998250815","osm-998250842","osm-1009182516","osm-1095487153","E929","D71E","DDD2","DF68","E4B8","DBC1","DC74","DA5F","D9A9","DF17","E095","E15A","1161","11AE","11B1","12DD","twS02","twSZ45","twF09","twF05","twPR4","twSZ57","twLE10","twLE12","twGH03","twGH04","twWR4","twWR8"]

# The original detail camera faces the opposite wall. These surveyed
# openings have a separate, straight approach outside all parcel rings.
# [wall X, wall Z, distance], measured in C57. Never move an opening.
const COURT={
 "0EFF":[-209.307,171.693,2.983],
 "CBA7":[-84.923,80.282,3.0],
 "D1B1":[-5.202,34.472,2.99],
 "osm-1009182516":[106.724,53.1265,3.83],
 "1161":[-75.079,350.870,3.83],
 "DD1D":[220.979,159.816,3.83],
 "E197":[-378.279,164.873,3.83],
 "0D79":[278.087,162.3,3.83],
 "0E33":[310.073,140.42,3.83],
 "E86C":[-615.412,163.085,3.83],
 "DF7A":[-462.71,93.79,3.83],
 "D6A9":[-782.23,41.745,3.83],
 "E749":[-161.612,329.827,3.83],
 "E74A":[-167.807,329.407,3.83],
 "DC42":[129.245,105.457,3.83],
 "DC44":[115.32,81.594,3.83],
 "E431":[21.455,-118.647,3.83],
 "113F":[4.736,57.168,3.83],
 "12D8":[6.943,69.372,3.83],
 "osm-1034298916":[-188.202,140.361,3.83],
 "osm-924935615":[234.488,-254.039,3.83],
 "osm-998250815":[24.145,-181.45,3.83],
 "E929":[282.985,182.69,3.83],
 "D71E":[-246.853,-106.055,3.83],
 "DDD2":[-241.733,-46.668,3.83],
 "DF68":[-824.455,327.743,3.83],
 "DA5F":[-381.481,-11.411,3.83],
 "DF17":[-225.66,-362.273,3.83],
 "E095":[-214.055,-376.73,3.83],
 "E15A":[85.419,-308.549,3.83],
 "11B1":[-93.235,297.98,3.83],
}

static func xyz(v):
 return [v.x,v.y,v.z]

static func detail(d,space,c,key):
 var original=c.global_position
 var options=d.entrance_points.get(key,[])
 # D65C already has a recessed shop door in the original City mesh.
 # Measured from door field, handle brass, and the cut reveal. Use the
 # outer face of the recess as the optical target, preserving the jambs.
 if key=="D65C" and options.is_empty():
  var side=Vector3(4.47,0.,18.65).normalized()
  var normal=Vector3(side.z,0.,-side.x)
  options=[[Vector3(45.525,1.005,18.382)+side*7.9905,normal,side,2.21]]
 var best=null
 var cost=INF
 var ball=SphereShape3D.new()
 ball.radius=.255
 var clear=PhysicsShapeQueryParameters3D.new()
 clear.shape=ball
 clear.collision_mask=1
 for entry in options:
  var center=entry[0]
  var normal=entry[1].normalized()
  var side=entry[2].normalized()
  var height=entry[3]
  var delta=original-center
  delta.y=0.
  var approach=COURT.get(key,null)
  if height<1.6:continue
  if approach:
   if Vector2(center.x-approach[0],center.z-approach[1]).length()>.003:continue
  elif delta.length()>21. or delta.normalized().dot(normal)<.09:continue
  # Reserve 38 cm for the projecting fascia. The clear depth in
  # front of it must remain above 2.6 m, also in narrow passages.
  var ranges=[approach[2]] if approach else [3.83,3.04,4.69]
  for distance in ranges:
   if distance-.38<=2.6:continue
   for lateral in [0.,-.81,.81]:
    # Keep both the near fascia and threshold in the tower close-up.
    if key=="DDF5" and (distance!=4.69 or lateral!=0.):continue
    if approach and (distance!=approach[2] or lateral!=0.):continue
    var camera=center+normal*distance+side*lateral
    var walk=space.intersect_ray(PhysicsRayQueryParameters3D.create(camera+Vector3.UP*.38,camera-Vector3.UP*3.1,1))
    if not walk or walk.normal.y<.85 or absf(walk.position.y-center.y+height*.5)>.84:continue
    camera.y=walk.position.y+1.53
    var rank=camera.distance_to(original)+absf(lateral)*.62+absf(distance-3.83)*1.76
    if rank>=cost:continue
    # Do not place the camera on the far side of a wall or party line.
    var paving=[]
    if approach:
     # Check the ground along the independent approach from the camera
     # to the doorstep, including headroom at the player's eye height.
     var previous=camera
     for i in range(1,10):
      var step=camera.lerp(center+normal*.63,i/9.)
      var ground=space.intersect_ray(PhysicsRayQueryParameters3D.create(step+Vector3.UP*.38,step-Vector3.UP*3.1,1))
      if not ground or ground.normal.y<.85:break
      var eye=ground.position+Vector3.UP*1.53
      if absf(eye.y-previous.y)>.23:break
      if space.intersect_ray(PhysicsRayQueryParameters3D.create(previous,eye,1)):break
      previous=eye
      paving.append(xyz(ground.position))
     if paving.size()!=9:continue
    elif space.intersect_ray(PhysicsRayQueryParameters3D.create(original,camera,1)):continue
    clear.transform=Transform3D(Basis.IDENTITY,camera)
    if not space.intersect_shape(clear,1).is_empty():continue
    var target=center+normal*.38
    var visible=true
    for offset in [-.37,0.,.37]:
     for vertical in [-.4,0.,.43]:
      var ray=PhysicsRayQueryParameters3D.create(camera,target+side*offset+Vector3.UP*(vertical*height),1)
      if space.intersect_ray(ray):
       visible=false
       break
     if not visible:break
    if not visible:continue
    var span=height+.896
    if key=="DDF5":span=5.38
    var fov=rad_to_deg(2.*atan2(.5*span,distance-.38))
    if fov>76.:continue
    cost=rank
    best=[camera,target,clampf(fov,42.,76.),height,normal,side,walk.position.y,paving]
 var result={"id":key,"openings":options.size(),"original":xyz(original)}
 if not best and not options.is_empty():
  var candidates=[]
  for opening in options:
   candidates.append([xyz(opening[0]),xyz(opening[1]),xyz(opening[2]),opening[3]])
  result["candidates"]=candidates
 if best:
  if not best[7].is_empty():result["paving"]=best[7]
  c.global_position=best[0]
  c.look_at(best[1])
  c.fov=best[2]
  result.merge({"camera":xyz(best[0]),"center":xyz(best[1]),"height":best[3],
                "normal":xyz(best[4]),"side":xyz(best[5]),"ground":best[6],"rays":9})
 print("TW660 threshold view ",JSON.stringify(result))
