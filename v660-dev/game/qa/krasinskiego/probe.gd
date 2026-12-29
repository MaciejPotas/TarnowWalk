extends Node

const AREA = AABB(Vector3(-453.,-17.,163.),Vector3(26.,26.,51.))
var world
var player
var space
var query
var frame
var inv
var land = {}
var facade
var output = {"schema":"E193.v2","sides":{},"tiles":[]}

func index_terrain():
    # Use emitted vertices, not d.height(), the nearest grid sample or a shadow map.
    var meshes = world.get_node("OldTownEast").find_children("Public_*","MeshInstance3D",true,false)
    for pattern in ["ground650650_*","sidewalk650_*"]:
        meshes.append_array(world.get_node("Krakowska").find_children(pattern,"MeshInstance3D",true,false))
    for n in meshes:
        if not n.mesh or not n.is_visible_in_tree() or not (n.global_transform*n.get_aabb()).intersects(AREA): continue
        var label = str(world.get_path_to(n))
        var vertices = n.global_transform*n.mesh.get_faces()
        output.tiles.append(label)
        for i in range(0,vertices.size(),3):
            var a = vertices[i]
            var b = vertices[i+1]
            var c = vertices[i+2]
            var bounds = AABB(a,Vector3.ZERO).expand(b).expand(c).grow(.0001)
            if not bounds.intersects(AREA): continue
            for x in range(floori(bounds.position.x),floori(bounds.end.x)+1):
                for z in range(floori(bounds.position.z),floori(bounds.end.z)+1):
                    var key = Vector2i(x,z)
                    if not land.has(key): land[key]=[]
                    land[key].append([a,b,c,label])

func cast(a,b,limit):
    query.from = frame*a
    query.to = frame*b
    var skip = [player.get_rid()]
    var out = []
    for i in limit:
        query.exclude = skip
        var hit = space.intersect_ray(query)
        if hit.is_empty(): break
        var p = inv*hit.position
        var normal = inv.basis*hit.normal
        out.append({"body":str(world.get_path_to(hit.collider)),"x":p.x,"y":p.y,"z":p.z,"ny":normal.y,"nz":normal.z})
        skip.append(hit.rid)
    return out

func grade(u,d):
    var a = Vector3(u,7.,d)
    var b = Vector3(u,-16.,d)
    var start = frame*a
    var end_point = frame*b
    var values = {}
    var original = {}
    for tri in land.get(Vector2i(floori(start.x),floori(start.z)),[]):
        var hit = Geometry3D.segment_intersects_triangle(start,end_point,tri[0],tri[1],tri[2])
        if hit==null: continue
        if tri[3].begins_with("Krakowska/"):
            original[tri[3]]=maxf(original.get(tri[3],-INF),hit.y)
        else:
            values[tri[3]]=maxf(values.get(tri[3],-INF),hit.y)
    return {"u":u,"d":d,"xz":[start.x,start.z],"mesh":values,"legacy":original,"layers":cast(a,b,16)}

func wall_probe(u,y):
    # The first contact must be the intended facade, not displaced earth.
    return cast(Vector3(u,y,1.602),Vector3(u,y,-.15),1)

func set_frame(plan):
    var ax = Vector2(plan.b[0]-plan.a[0],plan.b[1]-plan.a[1])
    frame = Transform3D(Basis(Vector3.UP,-ax.angle()),Vector3(plan.a[0],0.,plan.a[1]))
    inv = frame.affine_inverse()

func inspect_facade(plan):
    set_frame(plan)
    var row = {"rectangles":[],"ground":[],"walls":[],"windows":[],"doors":[]}
    # Each of these front rectangles has two triangles. Keep both records.
    var pts = (inv*facade.global_transform)*facade.mesh.get_faces()
    for j in range(0,pts.size(),3):
        var bounds = AABB(pts[j],Vector3.ZERO).expand(pts[j+1]).expand(pts[j+2])
        if bounds.size.z>.002 or bounds.size.x<.7 or bounds.size.y<1.: continue
        var midpoint = bounds.get_center()
        if midpoint.z<.1 or midpoint.z>.65 or midpoint.x<0 or midpoint.x>plan.length: continue
        row.rectangles.append([midpoint.x,midpoint.y,midpoint.z,bounds.size.x,bounds.size.y])
    for u in plan.stations:
        for d in output.depths: row.ground.append(grade(u,d))
        row.walls.append({"u":u,"low":wall_probe(u,-10.07),"high":wall_probe(u,1.67)})
    for op in plan.openings:
        var w = {"u":op[0],"y":op[1],"hit":wall_probe(op[0],op[1]),"jambs":[]}
        if op[4]==0:
            for s in [-1,0,1]:
                w.jambs.append(grade(op[0]+s*(op[2]*.5-.02),.582))
        row.windows.append(w)
    for u in plan.doors:
        row.doors.append({"u":u,"hit":wall_probe(u,-10.07),"landing":grade(u,.742),
                          "step":grade(u,1.042),"approach":grade(u,1.378)})
    return row

func run(env):
    process_mode = PROCESS_MODE_ALWAYS
    var path = OS.get_environment("E193_OUT")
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
    space = player.get_world_3d().direct_space_state
    query = PhysicsRayQueryParameters3D.create(Vector3.ZERO,Vector3.DOWN,player.collision_mask,[player.get_rid()])
    var plan = JSON.parse_string(FileAccess.get_file_as_string(path+"/source.json"))
    output.depths = plan.depths
    output.mask = player.collision_mask
    output.source = plan.ref_sha256
    facade = world.get_node("OldTownEast/Krasinskiego_4_E193")
    if not facade.is_visible_in_tree(): push_error("Hidden E193 facade")
    index_terrain()
    for tag in ["E","S","W"]:
        output.sides[tag]=inspect_facade(plan.faces[tag])
    set_frame(plan.extension)
    output.northeast = {"ground":[]}
    for u in plan.extension.stations:
        for d in plan.extension.depths: output.northeast.ground.append(grade(u,d))
    var file = FileAccess.open(path+"/scene.json",FileAccess.WRITE)
    file.store_line(JSON.stringify(output))
    file.close()
    print("QA_E193_COMPLETE ",output.sides.size()," ",output.tiles.size())
    get_tree().quit()
