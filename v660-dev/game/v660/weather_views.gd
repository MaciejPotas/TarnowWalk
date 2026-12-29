extends RefCounted

# Repeat matched street-level pairs under the same game settings available in the menu.
const STATIONS=[
 ["Rynek",221.,-54.,187.,-55.],
 ["Walowa30",317.09,-226.02,349.,-218.72],
 ["Walowa18",172.5,-232.93,214.42,-241.71],
 ["Walowa23",184.48,-236.56,160.14,-229.32],
 ["Krakowska", -32.,19.,-75.,39.],
 ["KrakowskaWest",-417.8,256.11,-469.,273.1],
 ["Szeroka",426.5,-85.24,429.,-50.12],
 ["Swit",-540.,255.,-539.,212.],
 ["Watok",446.297,159.4,446.189,181.],
 ["Burek",160.,125.,185.,116.],
 ["Lwowska",686.84,-185.79,596.,-168.],
 ["Bernardynska",333.3,9.52,352.,2.8],
 ["BernardPark",352.2,-4.,348.97,-31.2],
 ["Trees",-249.53,144.26,-284.04,161.32]]
static func take(qa,c,key,p,target,fov):
 c.global_position=p
 c.look_at(target)
 c.fov=fov
 c.reset_physics_interpolation()
 await qa.shot(key)
static func run(qa,c,space):
 var a=qa.hub.a
 var district=qa.t.current_scene.find_child("OldTownEast",true,false)
 DirAccess.make_dir_recursive_absolute(qa.dir+"/weather")
 var v=a.city.settings.values
 for profile in [["dusk",2,2,2],["clear",1,2,0],["dry",1,0,0],["wet",1,0,2]]:
  var prefix="weather/"+profile[0]+"-"
  v.time=profile[1]
  v.season=profile[2]
  v.weather=profile[3]
  a.quick_dusk=false
  a.seasonal(v)
  a.update_light(0.,v,c,true)
  # Give parked meshes their normal weather tick before detaching the camera.
  qa.hub.ride.active=true
  await qa.tick(8)
  qa.hub.ride.active=false
  c.make_current()
  for i in 12:await qa.t.process_frame
  print("PROFILE ",profile," quality ",v.quality)
  for st in STATIONS:
   var p=Vector3(st[1],0.,st[2])
   var aim=(Vector3(st[3],0.,st[4])-p).normalized()
   var h=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*13.,p-Vector3.UP*24.,1,[a.walker.get_rid()]))
   if h.is_empty() or h.normal.y<.56:
    qa.record("NO FLOOR "+prefix+st[0])
    continue
   p=h.position+Vector3.UP*1.65
   await take(qa,c,prefix+st[0],p,p+aim*20.+Vector3.UP*1.13,63.)
   await take(qa,c,prefix+st[0]+"-paving",p,p+aim*2.35+aim.cross(Vector3.UP)*2.1-Vector3.UP*1.5,65.)
  for spot in [["glazingA",317.4,-231.08,319.2,-236.89,1.712,45.],["glazingB",323.61,-231.74,319.2,-236.89,1.712,45.],["crossing",337.14,8.48,340.51,6.7,.04,56.],["shop",184.8,-234.,186.,-230.7,1.8,54.]]:
   var p=Vector3(spot[1],district.height(spot[1],spot[2])+1.65,spot[2])
   await take(qa,c,prefix+spot[0],p,Vector3(spot[3],p.y-1.65+spot[5],spot[4]),spot[6])
  await take(qa,c,prefix+"roofs",Vector3(218.,26.,-78.),Vector3(187.,22.,-62.),61.)
  await take(qa,c,prefix+"terraces",Vector3(370.6,26.,3.1),Vector3(354.3,1.8,-19.),66.)
  await take(qa,c,prefix+"spillway",Vector3(358.29,5.25,-20.47),Vector3(352.7,4.81,-31.42),66.)
  for key in ["Sewer","Drain","Bench","Lantern"]:
   var fixture=district.find_child(key,true,false)
   if not fixture:
    qa.record("MISSING "+key)
    continue
   var p=fixture.global_position
   var front=fixture.global_basis.z
   var axis=fixture.global_basis.x
   if key=="Bench":
    await take(qa,c,prefix+key,p+front*2.55+axis*1.23+Vector3.UP*1.65,p+Vector3.UP*.38,55.)
   elif key=="Lantern":
    await take(qa,c,prefix+key,p+front*3.+axis*3.1+Vector3.UP*1.65,p+Vector3.UP*3.4,69.)
   else:
    await take(qa,c,prefix+key,p+Vector3.UP*1.65+axis*.82+front*.37,p,34.)
 qa.log.close()
 qa.t.quit()
