extends RefCounted

# Join low points of the visual Survey backdrop shells to the existing
# impenetrable Lot_ envelopes. The measured lower rim may differ by metres
# from the per-parcel GML reference. Do not patch unmeasured openings.
static func build(d,stone):
	var doc=JSON.parse_string(FileAccess.get_file_as_string("res://v660/motion_backing.json"))
	var vertices:=PackedVector3Array()
	var normals:=PackedVector3Array()
	var patched:={}
	var missing:=0
	var barriers:={}
	for e in doc.plinths:
		var k:String=e[0]
		if not barriers.has(k):
			var node=d.get_node_or_null(NodePath("Lot_"+k))
			if not node is StaticBody3D or not node.get_child(0) is CollisionShape3D or not node.get_child(0).shape is ConcavePolygonShape3D:
				push_error("No measured obstruction "+k)
				return
			barriers[k]=node.get_child(0).shape.get_faces()
		var a:=Vector3(e[2],e[6],e[3])
		var b:=Vector3(e[4],e[6],e[5])
		var c:=Vector3(e[4],e[8],e[5])
		var h:=Vector3(e[2],e[7],e[3])
		var faces:PackedVector3Array=barriers[k]
		var backed:=false
		for i in range(0,faces.size(),6):
			var p:=Vector2(faces[i].x,faces[i].z)
			var q:=Vector2(faces[i+1].x,faces[i+1].z)
			var left:=Vector2(a.x,a.z)
			var right:=Vector2(b.x,b.z)
			if minf(faces[i+2].y,faces[i+5].y)<maxf(h.y,c.y)-.077:continue
			if left.distance_to(Geometry2D.get_closest_point_to_segment(left,p,q))>.003:continue
			if right.distance_to(Geometry2D.get_closest_point_to_segment(right,p,q))>.003:continue
			backed=true
			break
		if not backed:
			missing+=1
			push_error("Unsupported plinth "+k+" "+str(e[1]))
			continue
		patched[k]=true
		var axis:=(b-a).normalized()
		var normal:=Vector3(-axis.z,0.,axis.x)
		# A narrow return inside the existing wall avoids cracks at mitres.
		var lip:=axis*.0013
		var foot:=normal*.009
		for v in [a-lip,b+lip,c+lip,a-lip,c+lip,h-lip]:
			vertices.append(v+foot)
			normals.append(normal)
		for v in [a-lip,c+lip,b+lip,a-lip,h-lip,c+lip]:
			vertices.append(v-foot)
			normals.append(-normal)
		for sign_x in [-1,1]:
			var u:Vector3=a-lip if sign_x<0 else b+lip
			var w:Vector3=h-lip if sign_x<0 else c+lip
			for v in [u-foot,u+foot,w+foot,u-foot,w+foot,w-foot]:
				vertices.append(v)
				normals.append(axis*float(sign_x))
	if vertices.size()>0:
		var data:=[]
		data.resize(Mesh.ARRAY_MAX)
		data[Mesh.ARRAY_VERTEX]=vertices
		data[Mesh.ARRAY_NORMAL]=normals
		var shape:=ArrayMesh.new()
		shape.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
		var skin:ShaderMaterial=stone.duplicate()
		skin.resource_name="Masonry backing"
		shape.surface_set_material(0,skin)
		var shell:=MeshInstance3D.new()
		shell.name="MeasuredBase"
		shell.mesh=shape
		d.add_child(shell)
	var jamb=d.material("a49787",.891)
	var oak=d.material("655447",.675)
	var dark=d.material("282f30",.69,.2)
	var vents:=0
	var doors:=0
	for r in doc.vents:
		var a:=Vector3(r[1],0.,r[2])
		var b:=Vector3(r[3],0.,r[4])
		var axis:=(b-a).normalized()
		var front:=Vector3(r[5],0.,r[6]).normalized()
		var yaw:=atan2(-axis.z,axis.x)
		var span:=a.distance_to(b)
		var bays:=maxi(1,roundi(span/3.15))
		var top:float=r[8]
		for i in bays:
			var p:=a.lerp(b,(float(i)+.5)/bays)
			var ground:float=d.height(p.x,p.z)
			var room:=top-ground
			if room<.72:continue
			var gate:bool=r[10] and i==0 and room>=1.87
			var frame_width:=minf(span/bays*.72,1.43 if gate else 1.09)
			var height:=room-.16 if gate else clampf(room*.446,.28,.96)
			p.y=ground+height*.5-.031 if gate else top-height*.5-.288
			d.box(p+front*.048,Vector3(frame_width+.123,height+.168,.196),jamb,yaw)
			d.box(p+front*.132,Vector3(frame_width,height,.072),oak if gate else dark,yaw)
			d.box(p+front*.156+Vector3.UP*(height*.5+.068),Vector3(frame_width+.214,.092,.238),jamb,yaw)
			if gate:
				doors+=1
				for j in 8:
					d.box(p+front*.172+axis*(j-3.5)*frame_width/8.,Vector3(.013,height,.016),dark,yaw)
				d.box(p+front*.236+axis*frame_width*.30,Vector3(.034,.254,.05),d.metal,yaw)
			else:
				vents+=1
				for j in 6:
					d.box(p+front*.189+axis*(j-2.5)*frame_width/6.,Vector3(.022,height,.023),d.metal,yaw)
				d.box(p+front*.171-Vector3.UP*(height*.5+.031),Vector3(frame_width+.184,.083,.234),jamb,yaw)
	print("MEASURED_BASE ",patched.size()," ",vertices.size()/24," ",missing," ",vents," ",doors)
