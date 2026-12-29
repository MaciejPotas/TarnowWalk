extends SceneTree
var fails=0
var a=Vector3(-116.228,0,115.712)
var u=Vector3(31.302,0,-17.58).normalized()
var n=u.cross(Vector3.UP)
var player
func _initialize():call_deferred("run")
func check(ok:bool,what:String):
 print("PASS " if ok else "FAIL ",what)
 if not ok:fails+=1
func pt(x,z):return a+x*u+n*z
func walk(points,label):
 player.position=points[0]
 player.position.y=player.position.x*.0282857+.122
 player.velocity=Vector3.ZERO
 for i in 48:await physics_frame
 var air=0
 var maxheight=-9.
 var length=0.
 var prev=player.position
 for side in [" out"," return"]:
  var stopped=false
  Input.action_press("forward")
  for goal in points.slice(1):
   for j in 590:
    var d=goal-player.position
    d.y=0
    if d.length()<.10:break
    player.rig.rotation.y=atan2(-d.x,-d.z)
    await physics_frame
    maxheight=maxf(maxheight,player.position.y)
    length+=player.position.distance_to(prev)
    if not player.is_on_floor():air+=1
    if j>12 and prev.distance_to(player.position)<.001:
     for k in player.get_slide_collision_count():
      var hit=player.get_slide_collision(k)
      print(hit.get_collider().get_path(), " ",hit.get_position())
     break
    prev=player.position
   if ((goal-player.position)*Vector3(1,0,1)).length()>.15:
    print("Blocked ",label," at ",player.position," target ",goal)
    stopped=true
    break
  Input.action_release("forward")
  for i in 10:await physics_frame
  check(not stopped,label+side)
  if stopped:return
  points.reverse()
 print("Route ",label," total ",length," max elevation ",maxheight," airborne ",air)
 check(air==0,label+" ground contact")
 if label in ["ramp","stairs"]:check(abs(maxheight+2.948)<.066,label+" reaches door level")
func run():
 change_scene_to_file("res://world/walk.tscn")
 for i in 5: await process_frame
 current_scene.get_node("Interface").choose_start(false)
 for i in 10:await physics_frame
 player=current_scene.get_node("Walker")
 var city=current_scene.get_node("CityLife")
 city.settings.change("people",0)
 city.settings.change("traffic",0)
 city.apply(true)
 var sp=current_scene.get_world_3d().direct_space_state
 var ok=true
 for x in range(-2,6):
  for z in range(-31,-13):
   var p=pt(x,z)
   var hit=sp.intersect_ray(PhysicsRayQueryParameters3D.create(p,p-Vector3.UP*9))
   if hit.is_empty() or absf(hit.position.y-.0282857*p.x+.12057)>.012:
    ok=false
    print("ground discrepancy ",x," ",z," ",hit.get("position"))
 check(ok,"144 points across old path")
 await walk([pt(0,7.),pt(0,2.),pt(0,.41)],"stairs")
 await walk([pt(-10.,.68),pt(-8.2,.68),pt(-1.54,.68),pt(-.63,.43)],"ramp")
 var ring=[pt(.12,-33.5)]
 for i in range(33):
  var t=PI+i*TAU/32
  ring.append(pt(2.3+sin(t)*7.65,-24.47+cos(t)*7.4))
 await walk(ring,"oval")
 await walk([pt(2.3,-17.07),pt(.05,-12.63)],"front")
 await walk([pt(-17.2,2.4),pt(-5.,2.4),pt(4.,2.4),pt(12.,2.4)],"cobbles")
 quit(0 if fails==0 else 1)
