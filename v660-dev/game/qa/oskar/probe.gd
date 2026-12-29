extends Node

# Fixed world survey. X follows the shop, Z points into the parking area.
const ORIGIN = Vector3(-172.45234,0.,178.41422)
const YAW = -2.8967108615272394
const BASE = -4.936
const LANES = [-.442,0.,.442]
const START = 7.44
const PUSH = 300
var frame = Transform3D(Basis(Vector3.UP,YAW),ORIGIN)
var inv = frame.affine_inverse()
var world
var player
var query
var space
var rise
var data = {"schema":"oskar.v1","steps":[],"doors":[],"leaves":[],"roof":[],"posts":[],"walks":[]}
var faces = []

func scan_model():
    var node = world.get_node("OldTownEast/Oskar_5_E86E")
    if not node.is_visible_in_tree(): push_error("Hidden Oskar front")
    var points = (inv*node.global_transform)*node.mesh.get_faces()
    var area = AABB(Vector3(-4.65,-7.,.70),Vector3(9.3,6.12,4.7))
    for j in range(0,points.size(),3):
        var a = points[j]
        var b = points[j+1]
        var c = points[j+2]
        var bounds = AABB(a,Vector3.ZERO).expand(b).expand(c)
        if not bounds.intersects(area): continue
        faces.append([a,b,c,bounds.grow(.0002)])
        if absf(bounds.size.x-.877)<.002 and absf(bounds.size.y-2.842)<.002 and bounds.size.z<.002 and absf(bounds.position.z-.9665)<.002:
            data.leaves.append([bounds.get_center().x,bounds.position.y,bounds.end.y])

func surface(a,b):
    var result = null
    var best = INF
    var corridor = AABB(a,Vector3.ZERO).expand(b).grow(.0002)
    for t in faces:
        if not t[3].intersects(corridor): continue
        var hit = Geometry3D.segment_intersects_triangle(a,b,t[0],t[1],t[2])
        if hit==null: continue
        var dist = a.distance_squared_to(hit)
        if dist<best:
            best = dist
            result = [hit.x,hit.y,hit.z]
    return result

func hits(a,b,limit=1):
    var out = []
    var skip = [player.get_rid()]
    query.from = frame*a
    query.to = frame*b
    for i in limit:
        query.exclude = skip
        var hit = space.intersect_ray(query)
        if hit.is_empty(): break
        var p = inv*hit.position
        var n = inv.basis*hit.normal
        out.append({"body":str(world.get_path_to(hit.collider)),"x":p.x,"y":p.y,"z":p.z,"ny":n.y,"nx":n.x,"nz":n.z})
        skip.append(hit.rid)
    return out

func first(a,b):
    var result = hits(a,b)
    return {} if result.is_empty() else result[0]

func pair(a,b):
    return {"mesh":surface(a,b),"physics":first(a,b)}

func inspect_steps():
    for k in 9:
        var top = BASE-k*rise
        var front = 2.182+.337*k
        for x in [-3.23,-.442,0.,.442,3.23]:
            var line = {"level":k,"x":x,"samples":[]}
            for offset in [-.288,-.169,-.044]:
                var z = front+offset
                var a = Vector3(x,-4.18,z)
                var b = Vector3(x,-7.12,z)
                line.samples.append({"z":z,"mesh":surface(a,b),"layers":hits(a,b,16)})
            # Measure the actual vertical face of the cap separately.
            var start = Vector3(x,top-.026,front+.118)
            line.nose = pair(start,start-Vector3.BACK*.20)
            line.beyond = first(Vector3(x,-4.18,front+.014),Vector3(x,-7.12,front+.014))
            data.steps.append(line)
    for x in LANES:
        for y in [-3.75,-2.64]:
            var door = pair(Vector3(x,y,2.),Vector3(x,y,.76))
            door.x = x
            door.y = y
            data.doors.append(door)

func inspect_canopy():
    for side in [-1,1]:
        for z in [1.209,3.996]:
            var post = pair(Vector3(side*3.605,-3.,z),Vector3(side*4.15,-3.,z))
            post.cap = []
            for t in faces:
                var b = t[3]
                if absf(b.size.x-.143)<.002 and absf(b.size.z-.141)<.002 and b.size.y<.002 and absf(b.get_center().z-z)<.002 and absf(b.get_center().x-side*3.839)<.002 and b.get_center().y> -3.:
                    post.cap.append(b.get_center().y)
            post.side = side
            post.z = z
            post.ground = first(Vector3(side*4.,-3.,z),Vector3(side*4.,-7.5,z))
            post.shape = hits(Vector3(side*3.839,-.56,z),Vector3(side*3.839,-7.5,z),8)
            data.posts.append(post)
    # Panel midpoints plus the seventeen joints. A roof collider is recorded
    # separately from clear headroom and the four solid support columns.
    for i in range(1,36):
        var x = -4.479+i*.249
        for z in [1.263,3.019,5.121]:
            var row = pair(Vector3(x,-.62,z),Vector3(x,-2.86,z))
            row.i = i
            row.z = z
            data.roof.append(row)
    data.clearance = []
    for x in LANES:
        for k in 10:
            var z = 1.482 if k==0 else 1.676+.337*k
            if k==9: z=5.092
            var ground = first(Vector3(x,-4.18,z),Vector3(x,-7.12,z))
            var row = pair(Vector3(x,-4.18,z),Vector3(x,-.63,z))
            row.ground = ground
            row.x = x
            row.z = z
            data.clearance.append(row)

func capsule_state():
    # Inspect the real active Walker shapes, including transformed dimensions.
    # This is read-only. No synthetic sweep is counted as a slide contact.
    var shapes = []
    for node in player.find_children("*","CollisionShape3D",true,false):
        if node.disabled or not node.shape or node.get_parent()!=player: continue
        var item = {"type":node.shape.get_class(),"node":str(player.get_path_to(node))}
        if node.shape is CapsuleShape3D:
            var basis = node.global_transform.basis
            var centre = node.global_position-player.global_position
            item["radius"] = node.shape.radius
            item["height"] = node.shape.height
            item["scale"] = [basis.x.length(),basis.y.length(),basis.z.length()]
            item["upright"] = basis.y.normalized().dot(Vector3.UP)
            item["offset"] = [centre.x,centre.y,centre.z]
            item["foot"] = centre.y-node.shape.height*basis.y.length()*.5
        shapes.append(item)
    return {"shapes":shapes,"mask":player.collision_mask,"hz":Engine.physics_ticks_per_second}

func approach(x):
    var start = first(Vector3(x,-3.15,START),Vector3(x,-7.12,START))
    var row = {"lane":x,"pavement":start,"frames":[]}
    if start.is_empty(): return row
    row.wall = first(Vector3(x,-3.75,START),Vector3(x,-3.75,-.28))
    player.restart_at(frame*Vector3(x,start.y+.06,START),YAW,0.)
    player.reset_physics_interpolation()
    for i in 30: await get_tree().physics_frame
    row.capsule_start = capsule_state()
    for tick in range(PUSH+25):
        if tick==1: Input.action_press("forward")
        if tick==PUSH+1: Input.action_release("forward")
        if tick>0: await get_tree().physics_frame
        var p = inv*player.global_position
        var ground = first(p+Vector3.UP*.055,p-Vector3.UP*.48)
        var contacts = []
        for j in player.get_slide_collision_count():
            var slide = player.get_slide_collision(j)
            for k in slide.get_collision_count():
                var body = slide.get_collider(k)
                if body is Node: contacts.append(str(world.get_path_to(body)))
        row.frames.append({"tick":tick,"x":p.x,"y":p.y,"z":p.z,"floor":player.is_on_floor(),
            "physics_tick":Engine.get_physics_frames(),"jump":Input.is_action_pressed("jump"),
            "forward":Input.is_action_pressed("forward"),"under":ground,"contacts":contacts})
    row.capsule_end = capsule_state()
    return row


func run(env):
    process_mode = PROCESS_MODE_ALWAYS
    var path = OS.get_environment("OSKAR_OUT")
    rise = float(OS.get_environment("OSKAR_RISE"))
    if DisplayServer.get_name()!="headless" or path.is_empty() or rise<=0.:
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
    space = player.get_world_3d().direct_space_state
    query = PhysicsRayQueryParameters3D.create(Vector3.ZERO,Vector3.DOWN,player.collision_mask,[player.get_rid()])
    data.mode = hub.ride.mode
    data.rise = rise
    scan_model()
    inspect_steps()
    inspect_canopy()
    for x in LANES:
        var attempt = await approach(x)
        data.walks.append(attempt)
    var log = FileAccess.open(path+"/scene.json",FileAccess.WRITE)
    log.store_line(JSON.stringify(data))
    log.close()
    print("QA_OSKAR_COMPLETE ",data.steps.size()," ",data.walks.size())
    get_tree().quit()
