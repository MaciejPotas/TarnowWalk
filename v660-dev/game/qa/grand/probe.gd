extends Node

# Facade centres and axes from the survey rings, independent of flight geometry.
const BAYS = [
    ["D945_1",208.31,-19.578,3.956],["D945_2",207.92,-21.158,4.184],
    ["D945_3",207.53,-22.738,4.557],["D892",206.182993,-27.175397,5.028]]
const AREA = AABB(Vector3(204.8,2.4,-28.6),Vector3(6.6,6.6,10.6))
var world
var player
var space
var frame
var inv
var query
var faces = []
var output

# Headless rendering may not retain MultiMesh readback. Observe exactly
# the box transforms still queued when district.flush() emits each batch.
# This is read-only. No script replacement or engine object changes.
var submitted = {}

func watch_city(node):
    if node.get_script()==preload("res://v660/district.gd"):
        node.child_entered_tree.connect(capture_batch.bind(node))

func capture_batch(node,city):
    if not node is MultiMeshInstance3D or not node.multimesh: return
    var m = node.multimesh.mesh
    if not m is BoxMesh or not m.size.is_equal_approx(Vector3.ONE): return
    for key in city.batches:
        # All four portals and the northern flight fall in this 48 m tile.
        if key.x!=4 or key.y!=-1 or submitted.has(key): continue
        var batch = city.batches[key]
        if batch[0]!=m.material: continue
        submitted[key] = true
        for i in batch[1].size():
            var tf = node.global_transform*batch[1][i]
            if (tf*m.get_aabb()).intersects(AREA):
                box_faces(m,tf,"queue"+str(key.z)+"#"+str(i))

func box_faces(mesh,tf,label):
    var tangent = Vector3(17.24,0.,-5.10).normalized()
    var kind = "flight" if absf(tf.basis.x.normalized().dot(tangent))>.99999 else "box"
    geometry(mesh,tf,kind+":"+label)

func geometry(mesh,tf,label):
    if not (tf*mesh.get_aabb()).intersects(AREA): return
    var pts = tf*mesh.get_faces()
    for i in range(0,pts.size(),3):
        var box = AABB(pts[i],Vector3.ZERO).expand(pts[i+1]).expand(pts[i+2])
        if box.intersects(AREA):
            faces.append([pts[i],pts[i+1],pts[i+2],label])

func collect(city):
    for n in city.find_children("*","MeshInstance3D",true,false):
        if n.mesh and n.is_visible_in_tree(): geometry(n.mesh,n.global_transform,str(n.name))
    for n in city.find_children("*","MultiMeshInstance3D",true,false):
        var mm = n.multimesh
        if not mm or not mm.mesh or not n.is_visible_in_tree(): continue
        if mm.mesh is BoxMesh and mm.mesh.material and submitted.has(Vector3i(4,-1,mm.mesh.material.get_instance_id() & 0x7fffffff)): continue
        if not (n.global_transform*n.get_aabb()).intersects(AREA): continue
        var count = mm.instance_count if mm.visible_instance_count==-1 else mm.visible_instance_count
        for i in count:
            var tf = n.global_transform*mm.get_instance_transform(i)
            if (tf*mm.mesh.get_aabb()).intersects(AREA):
                box_faces(mm.mesh,tf,str(n.name)+"#"+str(i))

# The tall rectangular leaf gives the actual Y datum even if the threshold
# is buried. The rear infill, raised mouldings and window lights are separate.
func doorway(chapel):
    var leaf = []
    var width = 1.327 if chapel else 1.212
    var depth = .5185 if chapel else .232
    for t in faces:
        var bounds = AABB(inv*t[0],Vector3.ZERO).expand(inv*t[1]).expand(inv*t[2])
        if bounds.size.y<1.6 or bounds.size.z>.004: continue
        if absf(bounds.get_center().x)>.004 or absf(bounds.size.x-width)>.004: continue
        if absf(bounds.position.z-depth)>.004: continue
        leaf.append(bounds.position.y)
    return leaf

func profile(p,ceiling):
    var a = Vector3(p.x,ceiling,p.z)
    var b = Vector3(p.x,2.55,p.z)
    var peaks = {}
    for t in faces:
        if p.x<minf(t[0].x,minf(t[1].x,t[2].x)) or p.x>maxf(t[0].x,maxf(t[1].x,t[2].x)): continue
        if p.z<minf(t[0].z,minf(t[1].z,t[2].z)) or p.z>maxf(t[0].z,maxf(t[1].z,t[2].z)): continue
        var normal = (t[2]-t[0]).cross(t[1]-t[0]).normalized()
        if normal.y<.70: continue
        var hit = Geometry3D.segment_intersects_triangle(a,b,t[0],t[1],t[2])
        if hit!=null: peaks[t[3]] = maxf(peaks.get(t[3],-INF),hit.y)
    # First surface per body, by exclusion only. No layer or shape is modified.
    var layers = []
    var skip = [player.get_rid()]
    query.from = a
    query.to = b
    for i in 16:
        query.exclude = skip
        var hit = space.intersect_ray(query)
        if hit.is_empty(): break
        layers.append([str(world.get_path_to(hit.collider)),hit.position.y,hit.normal.y])
        skip.append(hit.rid)
    return {"world_xz":[p.x,p.z],"mesh":peaks,"collisions":layers}

func first(a,b):
    query.exclude = [player.get_rid()]
    query.from = frame*a
    query.to = frame*b
    var hit = space.intersect_ray(query)
    if hit.is_empty(): return {}
    var p = inv*hit.position
    return {"body":str(world.get_path_to(hit.collider)),"x":p.x,"y":p.y,"z":p.z,"ny":hit.normal.y}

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

func approach(x,ceiling,yaw):
    var start = first(Vector3(x,ceiling,2.62),Vector3(x,2.55,2.62))
    var row = {"lane":x,"pavement":start,"frames":[]}
    if start.is_empty(): return row
    row.wall = first(Vector3(x,start.y+1.1,2.62),Vector3(x,start.y+1.1,-.28))
    player.restart_at(frame*Vector3(x,start.y+.06,2.62),yaw,0.)
    player.reset_physics_interpolation()
    for i in 30: await get_tree().physics_frame
    row.capsule_start = capsule_state()
    for tick in range(145):
        if tick==1: Input.action_press("forward")
        if tick==121: Input.action_release("forward")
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

func survey(bay):
    var chapel = bay[0]=="D892"
    var axis = Vector2(-3.07,-9.72) if chapel else Vector2(-1.17,-4.74)
    var yaw = -axis.angle()
    frame = Transform3D(Basis(Vector3.UP,yaw),Vector3(bay[1],0.,bay[2]))
    inv = frame.affine_inverse()
    var ceiling = 6.36 if chapel else 5.29
    var entry = {"schema":"grand.v2","stride":1,"id":bay[0],"foot_W":bay[3],"leaf_y":doorway(chapel),"points":[],"walks":[]}
    var depths = [.583,.60,.675,.75,.835,.94,1.04,1.15,1.25,1.44] if chapel else [.39,.48,.56,.60,.69,.75,.845,.92,1.07,1.25]
    var edge = .518 if chapel else .58
    for x in [-edge,-.50,0.,.50,edge]:
        for depth in depths:
            var result = profile(frame*Vector3(x,0.,depth),ceiling)
            result.x = x
            result.depth = depth
            entry.points.append(result)
    for lane in [0.,-.16,.16]:
        var walk = await approach(lane,ceiling,yaw)
        entry.walks.append(walk)
    output.store_line(JSON.stringify(entry))
    output.flush()

func run(env):
    process_mode = PROCESS_MODE_ALWAYS
    var path = OS.get_environment("GRAND_OUT")
    if DisplayServer.get_name()!="headless" or path.is_empty():
        get_tree().quit(2)
        return
    var hub = preload("res://v660/start.gd").new()
    hub.name = "Explore"
    env.add_child(hub)
    world = env.city.get_parent()
    world.child_entered_tree.connect(watch_city)
    await hub.run(env)
    world.child_entered_tree.disconnect(watch_city)
    print("GRAND_CAPTURED_BATCHES ",submitted.size())
    for i in 12: await get_tree().process_frame
    await hub.begin(4,0)
    for i in 12: await get_tree().physics_frame
    player = env.walker
    space = player.get_world_3d().direct_space_state
    query = PhysicsRayQueryParameters3D.create(Vector3.ZERO,Vector3.DOWN,player.collision_mask,[player.get_rid()])
    collect(world.get_node("OldTownEast"))
    output = FileAccess.open(path+"/contacts.jsonl",FileAccess.WRITE)
    for bay in BAYS: await survey(bay)
    output.close()
    print("QA_GRAND_COMPLETE ",BAYS.size()," ",faces.size())
    get_tree().quit()
