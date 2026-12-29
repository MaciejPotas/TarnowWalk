extends Node

var world
var space
var walker
var query
var result
var route_log

func run(env):
    process_mode = PROCESS_MODE_ALWAYS
    var folder = ""
    for arg in OS.get_cmdline_user_args():
        if arg.begins_with("--attempt="):
            folder = arg.trim_prefix("--attempt=")
    if not folder.is_valid_int() or DisplayServer.get_name() != "headless":
        get_tree().quit(2)
        return
    var path = OS.get_executable_path().get_base_dir().get_base_dir().path_join(folder)
    result = FileAccess.open(path.path_join("scan.jsonl"), FileAccess.WRITE)
    route_log = FileAccess.open(path.path_join("routes.jsonl"), FileAccess.WRITE)
    var hub = preload("res://v660/start.gd").new()
    hub.name = "Explore"
    env.add_child(hub)
    await hub.run(env)
    world = env.city.get_parent()
    for i in 12: await get_tree().process_frame
    world.get_node("Interface").choose_start(false)
    for i in 12: await get_tree().physics_frame
    walker = env.walker
    space = walker.get_world_3d().direct_space_state
    query = PhysicsRayQueryParameters3D.create(Vector3.ZERO, Vector3.DOWN, 1, [walker.get_rid()])
    print("WALKER ", walker, " ", walker.collision_mask, " eye ",get_viewport().get_camera_3d().global_position - walker.global_position)
    for shape in walker.find_children("*","CollisionShape3D",true,false):
        print("SHAPE ", shape.shape, " ",shape.position)
        if shape.shape is CapsuleShape3D: print("CAPSULE ",shape.shape.height, " ", shape.shape.radius)
    var frames = JSON.parse_string(FileAccess.get_file_as_string("res://v660/rynek.json")).front_xz
    var negative = []
    for key in frames:
        var pair = frames[key]
        var start = Vector3(pair[0][0], 0, pair[0][1])
        var axis = Vector3(pair[1][0], 0, pair[1][1]) - start
        var outward = axis.normalized().cross(Vector3.UP)
        var middle = start + axis * .5 + outward * 1.12
        var hit = ray(middle + Vector3.UP*9.5, middle + Vector3.UP*3.5)
        if hit.is_empty():
            push_error("No ground "+key)
            continue
        start.y = hit.position.y
        var frame = Transform3D(Basis(axis.normalized(), Vector3.UP, outward), start)
        scan(int(key), frame, axis.length())
        if int(key) in [3, 13, 14, 19, 20, 21, 23]:
            var x = axis.length() * (.5 if key=="3" else .25 if key!="23" else .649)
            negative.append([int(key), frame, x, sweep(frame,x)])
        if key == "18":
            # Returns surveyed separately from the frontage in market.json.
            scan(181,frame.translated_local(Vector3(-4.83,0.,0.)),4.83)
            scan(182,frame.translated_local(Vector3(7.98,0.,0.)),1.41)
            scan(183,frame*Transform3D(Basis(Vector3.UP,1.47),Vector3(9.398,0.,.795)),2.416)
            var side = frame*Transform3D(Basis(Vector3.UP,1.496),Vector3(8.834,0.,-1.618))
            scan(184,side,16.897)
            scan(1841,side.translated_local(Vector3(16.897,0.,.419)),12.707)
            scan(185,side.translated_local(Vector3(29.604,0.,.457)),8.08)
        result.flush()
    result.close()
    route_log.close()
    # Repeat seven selected sweeps without the repair. This is a private
    # instrumented scene, discarded immediately after the negative control.
    for body in world.get_node("OldTownEast").find_children("MarketContact_*","StaticBody3D",false,false):
        body.collision_layer = 0
        body.collision_mask = 0
    for i in 2: await get_tree().physics_frame
    var checks = FileAccess.open(path.path_join("control.jsonl"),FileAccess.WRITE)
    for row in negative:
        var old = sweep(row[1],row[2])
        checks.store_line(JSON.stringify({"number":row[0],"x":row[2],"enabled":row[3],"disabled":old}))
    checks.close()
    print("FRONTAGE_COMPLETE ",frames.size())
    get_tree().quit()

func ray(p,q):
    query.from = p
    query.to = q
    return space.intersect_ray(query)

func sweep(frame, x, lift=.16):
    # Horizontal motion test uses the real character collider and collision mask.
    # Lift the feet slightly above the paving to isolate lateral collisions.
    var collision = KinematicCollision3D.new()
    for start in [1.4, 3.6, 5.2, 9.5]:
        var p = frame * Vector3(x,0.,start)
        var floor_hit = ray(p + Vector3.UP*1.1, p - Vector3.UP*1.1)
        if floor_hit.is_empty() or floor_hit.normal.y<.7: continue
        p.y = floor_hit.position.y+lift
        var transform_at = Transform3D(walker.global_basis,p)
        if walker.test_move(transform_at, Vector3.ZERO, collision, .001, true): continue
        # Small steps prevent missed thin objects at grazing incidence.
        var motion = frame.basis.z * -.1
        for step in roundi((start+6.)*10):
            if walker.test_move(transform_at, motion, collision, .001, true):
                var depth = (frame.affine_inverse() * (transform_at.origin + collision.get_travel())).z
                var normal = collision.get_normal()
                return {"status":"ground" if normal.y>.7 else "blocked","stop":depth,"start":start,
                        "body":str(world.get_path_to(collision.get_collider())), "normal":normal.dot(frame.basis.z)}
            transform_at.origin += motion
        return {"status":"open", "stop":-6., "start":start}
    return {"status":"unavailable"}

func scan(number, frame, width):
    if number in [13,14,19,20,21]:
        var z = -1.27 if number < 18 else -2.05
        for direction in [-1,1]:
            var begin = .58 if direction==1 else width-.58
            var point = frame * Vector3(begin,.29,z)
            var hit = KinematicCollision3D.new()
            var blocked = walker.test_move(Transform3D(walker.global_basis,point),frame.basis.x*(width-1.16)*direction,hit,.001,true)
            var rec = {"number":number,"z":z,"direction":direction,"blocked":blocked,"length":width-1.16}
            if blocked: rec.collider = str(world.get_path_to(hit.get_collider()))
            route_log.store_line(JSON.stringify(rec))
    var address = 18 if number >= 181 else number
    var nodes = ["Rynek/Rynek %02d"%address, "OldTownEast/Rynek_%02d"%address]
    if number == 4:
        nodes.append_array(["approaches/A609 Rynek 4", "approaches/Passage vaults piers and glazed gallery"])
    var count = ceili(width / .1)
    var step = width / count
    var heights = [1.25, 1.65, 5.85]
    var layers = []
    for y in heights:
        var samples = []
        for i in count:
            var x = (i+.5)*step
            var point = frame * Vector3(x,y,0.)
            var record = {"x":x, "y":y, "number":number, "width":width,
                          "px":point.x, "py":point.y, "pz":point.z,
                          "mesh":null, "wall":null, "rear":null}
            if y == heights[0]:
                record.move = sweep(frame,x)
                # A shallow stair nosing can stop a purely horizontal capsule
                # on its underside. Keep that event and repeat just above
                # the step. Only a separate vertical wall can block the retry.
                if record.move.status=="ground":
                    record.first_contact=record.move
                    record.move=sweep(frame,x,.34)
            if y < 2:
                for zone in ["wall","rear"]:
                    var hit = ray(frame * Vector3(x,y,1.1 if zone=="wall" else -1.55), frame * Vector3(x,y,-6.))
                    if hit:
                        record[zone] = (frame.affine_inverse() * hit.position).z
                        record[zone+"_node"] = str(world.get_path_to(hit.collider))
                        record[zone+"_normal"] = hit.normal.dot(frame.basis.z)
            samples.append(record)
        layers.append(samples)
    for path in nodes:
        var node = world.get_node_or_null(path)
        if not (node is MeshInstance3D and node.mesh and node.is_visible_in_tree()):
            push_error("Missing mesh "+path)
            continue
        var tf = frame.affine_inverse() * node.global_transform
        for surface in node.mesh.get_surface_count():
            if node.get_active_material(surface)==null:
                push_error("Missing material "+path)
            var arrays = node.mesh.surface_get_arrays(surface)
            var pts = tf * arrays[Mesh.ARRAY_VERTEX]
            var ids = arrays[Mesh.ARRAY_INDEX]
            if ids == null or ids.is_empty(): ids = PackedInt32Array(range(pts.size()))
            for j in range(0, ids.size(), 3):
                var p = pts[ids[j]]
                var q = pts[ids[j+1]]
                var r = pts[ids[j+2]]
                if maxf(p.z,maxf(q.z,r.z)) < -6. or minf(p.z,minf(q.z,r.z)) > 1.1: continue
                var first = maxi(0, ceili(minf(p.x,minf(q.x,r.x))/step-.5))
                var last = mini(count-1, floori(maxf(p.x,maxf(q.x,r.x))/step-.5))
                if first > last: continue
                for level in heights.size():
                    var y = heights[level]
                    if minf(p.y,minf(q.y,r.y))>y or maxf(p.y,maxf(q.y,r.y))<y: continue
                    for i in range(first,last+1):
                        var rec = layers[level][i]
                        var hit = Geometry3D.segment_intersects_triangle(Vector3(rec.x,y,1.1),Vector3(rec.x,y,-6.),p,q,r)
                        if hit == null: continue
                        if rec.mesh==null or hit.z > rec.mesh:
                            rec.mesh = hit.z
                            rec.source = path
                        if hit.z < -1.55 and (rec.get("mesh_rear")==null or hit.z > rec.mesh_rear):
                            rec.mesh_rear = hit.z
    for layer in layers:
        for record in layer:
            result.store_line(JSON.stringify(record))
    print("SCANNED ", number," ", count)
