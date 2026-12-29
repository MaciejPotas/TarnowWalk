extends Node

# Fixed survey frame, independent of the actual placement of the colliders.
const YAW = .3179609
const X0 = 13.351232*.108
const LEVELS = [.849,.692,.535,.378,.221,.064]
const CENTRES = [.655,.961,1.244,1.527,1.810,2.093]
var world
var player
var frame
var inv
var space
var query
var triangles = PackedVector3Array()
var rows
var trace

func info(body):
    return str(world.get_path_to(body)) if body is Node else ""

func ray(a,b):
    query.from = frame*a
    query.to = frame*b
    var hit = space.intersect_ray(query)
    if hit.is_empty(): return {}
    var p = inv*hit.position
    var n = inv.basis*hit.normal
    return {"body":info(hit.collider),"x":p.x,"y":p.y,"z":p.z,"ny":n.y,"nx":n.x,"nz":n.z}

func mesh_hit(a,b):
    var closest = null
    var best = INF
    for i in range(0,triangles.size(),3):
        var p = Geometry3D.segment_intersects_triangle(a,b,triangles[i],triangles[i+1],triangles[i+2])
        if p == null: continue
        var distance = a.distance_squared_to(p)
        if distance < best:
            closest = p
            best = distance
    return closest

func scan():
    var node = world.get_node("OldTownEast/Rynek_22")
    if not node.is_visible_in_tree(): push_error("Rynek_22 hidden")
    var points = (inv*node.global_transform)*node.mesh.get_faces()
    var box = AABB(Vector3(-.96,-.3,.32),Vector3(1.92,2.2,2.02))
    for j in range(0,points.size(),3):
        var bounds = AABB(points[j],Vector3.ZERO).expand(points[j+1]).expand(points[j+2])
        if bounds.intersects(box):
            for i in 3: triangles.append(points[j+i])
    for k in 6:
        var y = LEVELS[k]
        for x in [-.32,0.,.32]:
            for delta in [-.068,0.,.068]:
                var z = CENTRES[k]+delta
                var a = Vector3(x,1.97,z)
                var b = Vector3(x,-.45,z)
                var visible = mesh_hit(a,b)
                rows.treads.append({"level":k,"x":x,"z":z,"surface":visible.y if visible!=null else null,"physics":ray(a,b)})
        for side in [-1,1]:
            # The six outer posts from the landing to the bottom tread.
            var z = .766+.283*k
            var a = Vector3(0.,y+.80,z)
            var b = a+Vector3.RIGHT*side*.94
            var post = mesh_hit(a,b)
            var rec = {"level":k,"side":side,"surface":post.x if post!=null else null,"physics":ray(a,b)}
            # Sweep the unmodified Walker laterally. Raise the feet only for
            # this diagnostic so that adjoining treads cannot mask a guard.
            var start = Transform3D(player.global_basis,frame*Vector3(0.,y+.19,z))
            var collision = KinematicCollision3D.new()
            if player.test_move(start,frame.basis.x*side*.92,collision,.001,true):
                var stop = inv*(start.origin+collision.get_travel())
                rec["sweep"] = {"x":stop.x,"body":info(collision.get_collider()),"nx":collision.get_normal().dot(frame.basis.x)}
            rows.posts.append(rec)
            # Sample the cast top bar at the middle of every span. The
            # inclined proxy may end short of the horizontal return.
            var mid_z = .571 if k==0 else z-.1415
            var mid_y = y+.881 if k==0 else y+.881+.0785
            a = Vector3(0.,mid_y,mid_z)
            b = a+Vector3.RIGHT*side*.94
            var bar = mesh_hit(a,b)
            rows.bars.append({"level":k,"side":side,"surface":bar.x if bar!=null else null,"physics":ray(a,b)})
    for x in [-.25,0.,.25]:
        rows.door.append(ray(Vector3(x,1.52,1.34),Vector3(x,1.52,-.72)))

func sample(lane,tick):
    var p = inv*player.global_position
    var floor_hit = ray(p+Vector3.UP*.045,p-Vector3.UP*.44)
    var contacts = []
    for i in player.get_slide_collision_count():
        var hit = player.get_slide_collision(i)
        var body = info(hit.get_collider())
        if not contacts.has(body): contacts.append(body)
    trace.store_line(JSON.stringify({"lane":lane,"tick":tick,"x":p.x,"y":p.y,"z":p.z,
        "grounded":player.is_on_floor(),"under":floor_hit,"contacts":contacts,
        "forward":Input.is_action_pressed("forward"),"jump":Input.is_action_pressed("jump")}))

func walk(lane):
    var pavement = ray(Vector3(lane,1.7,3.55),Vector3(lane,-1.,3.55))
    rows.approach.append({"lane":lane,"pavement":pavement})
    if pavement.is_empty(): return
    # This is the only repositioning for the trial. Everything after
    # restart_at is normal fixed-step gameplay driven by mapped input.
    player.restart_at(frame*Vector3(lane,pavement.y+.06,3.55),YAW,0.)
    player.reset_physics_interpolation()
    for i in 32: await get_tree().physics_frame
    sample(lane,0)
    Input.action_press("forward")
    for tick in range(1,181):
        await get_tree().physics_frame
        sample(lane,tick)
    Input.action_release("forward")
    for tick in range(181,205):
        await get_tree().physics_frame
        sample(lane,tick)
    trace.flush()

func right_entry(path):
    # Independent survey frame for the low doorway at 90% of D7CF.
    frame = Transform3D(Basis(Vector3.UP,YAW),Vector3(213.852,7.617201,-118.859)).translated_local(Vector3(13.351232*.9,0.,0.))
    inv = frame.affine_inverse()
    rows = {"approach":[],"door":[],"treads":[],"risers":[]}
    triangles.clear()
    var node = world.get_node("OldTownEast/Rynek_22")
    var points = (inv*node.global_transform)*node.mesh.get_faces()
    var box = AABB(Vector3(-.96,-.3,.32),Vector3(1.92,2.2,1.05))
    for j in range(0,points.size(),3):
        var bounds = AABB(points[j],Vector3.ZERO).expand(points[j+1]).expand(points[j+2])
        if bounds.intersects(box):
            for i in 3: triangles.append(points[j+i])
    for lane in [0.,-.25,.25]:
        rows.door.append(ray(Vector3(lane,1.52,1.34),Vector3(lane,1.52,-.72)))
        for k in 2:
            var y = .16 if k==0 else .03
            var front = ray(Vector3(lane,y,1.38),Vector3(lane,y,.32))
            rows.risers.append({"lane":lane,"level":k,"physics":front})
            for dz in [-.068,0.,.068]:
                var z = (.614 if k==0 else .928)+dz
                var a = Vector3(lane,1.15,z)
                var b = Vector3(lane,-.45,z)
                var visible = mesh_hit(a,b)
                rows.treads.append({"lane":lane,"level":k,"z":z,"surface":visible.y if visible!=null else null,"physics":ray(a,b)})
    # Same normal player input as the first entrance, fresh starts and trace.
    trace = FileAccess.open(path+"/right_walk.jsonl",FileAccess.WRITE)
    for lane in [0.,-.25,.25]: await walk(lane)
    trace.close()
    var log = FileAccess.open(path+"/right_scene.json",FileAccess.WRITE)
    log.store_line(JSON.stringify(rows))
    log.close()

func run(env):
    process_mode = PROCESS_MODE_ALWAYS
    var path = OS.get_environment("STAIRS22_OUT")
    if DisplayServer.get_name()!="headless" or path.is_empty():
        get_tree().quit(2)
        return
    var hub = preload("res://v660/start.gd").new()
    hub.name = "Explore"
    env.add_child(hub)
    await hub.run(env)
    world = env.city.get_parent()
    for i in 12: await get_tree().process_frame
    await hub.begin(4,0)
    for i in 12: await get_tree().physics_frame
    player = env.walker
    frame = Transform3D(Basis(Vector3.UP,YAW),Vector3(213.852,7.617201,-118.859)).translated_local(Vector3(X0,0.,0.))
    inv = frame.affine_inverse()
    space = player.get_world_3d().direct_space_state
    query = PhysicsRayQueryParameters3D.create(Vector3.ZERO,Vector3.DOWN,player.collision_mask,[player.get_rid()])
    rows = {"treads":[],"bars":[],"posts":[],"door":[],"approach":[],"mode":hub.ride.mode,
        "mask":player.collision_mask,"hz":Engine.physics_ticks_per_second,"shapes":[]}
    for node in player.find_children("*","CollisionShape3D",true,false):
        if node.shape is CapsuleShape3D and not node.disabled:
            rows.shapes.append({"radius":node.shape.radius,"height":node.shape.height,"foot":node.position.y-node.shape.height*.5})
    scan()
    trace = FileAccess.open(path+"/walk.jsonl",FileAccess.WRITE)
    for lane in [0.,-.25,.25]: await walk(lane)
    trace.close()
    var log = FileAccess.open(path+"/scene.json",FileAccess.WRITE)
    log.store_line(JSON.stringify(rows))
    log.close()
    var left_count = rows.treads.size()
    await right_entry(path)
    print("QA_STAIRS22_COMPLETE ",left_count," ",rows.treads.size())
    get_tree().quit()
