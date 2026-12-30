extends RefCounted

# Pasaż Tertila. Axis shared with the measured through route.
const ROOT=Vector3(150.636,0.,-52.845)
const DATUM=[5.88230,5.96281,6.04309,6.11908,6.19347,6.26499,6.33350,6.40054,6.46318,6.52575,6.58251,6.63927,6.65817,6.66582,6.66241,6.64944,6.63647,6.62350,6.61053]
const PIERS=[11.668,15.536,19.252,23.527,27.395,31.823,35.895]
var d
var yaw=atan2(7.246,35.077)
var frame=Basis(Vector3.UP,yaw)

static func trim_arcade(city):
 # Match only terrain cells touching the covered side walk. Its peak
 # at (177,-61) came from the roof and reached above a person's head.
 var inverse=Basis(Vector3.UP,atan2(7.246,35.077)).transposed()
 var lowered=0
 for x in range(159,190):
  for z in range(-68,-54):
   var p=inverse*(Vector3(x,0,z)-ROOT)
   if p.x<10.55 or p.x>37.4 or p.z< -5.59 or p.z> -1.02:continue
   var index=3*(x-city.X+(z-city.Z)*city.W)
   var limit=level(p.x,p.z)-.038
   if city.data[index]>limit:
    city.data[index]=limit
    lowered+=1
 print("TW660 Tertila lowered ",JSON.stringify([lowered,city.height(177,-61)]))

static func level(u,v):
 var i=clampi(floori(u*.5),0,17)
 var y=lerpf(DATUM[i],DATUM[i+1],u*.5-i)
 var slope=lerpf(.0159+.00009*u,.02478,clampf((u-22.)/4.,0.,1.))
 return y-v*slope

func floor_strip():
 var mesh=SurfaceTool.new()
 mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in 145:
  var u=i*.25
  for j in 17:
   var v=lerpf(-4.18,2.727,j/16.)
   mesh.set_normal(Vector3.UP)
   mesh.set_uv(Vector2(u,v))
   mesh.add_vertex(Vector3(u,level(u,v)+.014,v))
   if i==0 or j==0 or (i<47 and j<4):continue
   var k=i*17+j
   for n in [k-18,k-1,k,k-18,k,k-17]:mesh.add_index(n)
 var m=ShaderMaterial.new()
 m.shader=preload("res://v660/tertil_floor.gdshader")
 m.set_shader_parameter("powder",d.a.detail.fields.powder)
 d.roof_materials.append(m)
 var floor0=MeshInstance3D.new()
 floor0.name="TertilaSlabs"
 floor0.mesh=mesh.commit()
 floor0.material_override=m
 floor0.transform=Transform3D(frame,ROOT)
 floor0.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 d.add_child(floor0)
 var collision=PackedVector3Array()
 for i in range(46,144):
  for corner in [[0,-4.18],[1,-4.18],[1,-2.36],[0,-4.18],[1,-2.36],[0,-2.36]]:
   var u=(i+corner[0])*.25
   var v=corner[1]
   collision.append(Vector3(u,level(u,v),v))
 var body=StaticBody3D.new()
 body.name="TertilaArcade"
 body.transform=floor0.transform
 var shape=CollisionShape3D.new()
 shape.shape=ConcavePolygonShape3D.new()
 shape.shape.set_faces(collision)
 shape.shape.backface_collision=true
 body.add_child(shape)
 d.add_child(body)

func detail(u,y,v,w,h,b,m):
 d.box(ROOT+frame*Vector3(u,y,v),Vector3(w,h,b),m,yaw)

func lantern(u,ceiling,iron,glass):
 var h=ceiling-.584
 detail(u,ceiling-.041,0.,.209,.09,.209,iron)
 detail(u,ceiling-.174,0.,.029,.334,.029,iron)
 detail(u,h+.256,0.,.164,.071,.164,iron)
 detail(u,h+.213,0.,.277,.049,.277,iron)
 detail(u,h+.177,0.,.37,.032,.37,iron)
 detail(u,h,0.,.255,.345,.255,glass)
 for x in [-.135,.135]:
  for z in [-.135,.135]:detail(u+x,h,z,.024,.372,.024,iron)
 detail(u,h-.189,0.,.312,.041,.312,iron)
 detail(u,h-.234,0.,.117,.067,.117,iron)
 var lamp=OmniLight3D.new()
 lamp.position=ROOT+frame*Vector3(u,h-.317,0.)
 lamp.light_color=Color("ffdaa3")
 lamp.light_energy=1.36
 lamp.omni_range=4.47
 lamp.distance_fade_enabled=true
 lamp.distance_fade_begin=28.
 lamp.distance_fade_length=8.
 d.add_child(lamp)

func regrade_paving():
 # The old courtyard surface is 78 mm above collision. Recess just the
 # two layers inside this court. Blend at the common end vertices so
 # the two vaulted entries keep their existing graded pavement.
 var source=d.get_parent().get_node("approaches/Approach paving")
 var output=ArrayMesh.new()
 var local=Transform3D(frame,ROOT).affine_inverse()*source.global_transform
 var inverse=local.affine_inverse()
 var totals={}
 for i in source.mesh.get_surface_count():
  var arr=source.mesh.surface_get_arrays(i)
  var mat=source.mesh.surface_get_material(i)
  if mat.resource_name in ["court stone","cobbles"]:
   var verts=arr[Mesh.ARRAY_VERTEX]
   var count=0
   for j in verts.size():
    var p=local*verts[j]
    if p.x<.04 or p.x>35.94 or absf(p.z)>2.71:continue
    var y=level(p.x,p.z)
    if absf(p.y-y)>.14:continue
    p.y=y+(.002 if p.x<.1 or p.x>35.85 else -.018)
    verts[j]=inverse*p
    count+=1
   totals[mat.resource_name]=count
   arr[Mesh.ARRAY_VERTEX]=verts
  output.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
  output.surface_set_material(i,mat)
 if totals.get("court stone")==1186 and totals.get("cobbles")==168:source.mesh=output
 else:push_error("Unexpected Tertila pavement "+str(totals))
 print("TW660 Tertila paving ",JSON.stringify(totals))

func build(district):
 d=district
 regrade_paving()
 floor_strip()
 var plinth=d.material("736961",.86)
 var zinc=d.material("51493f",.37,.53)
 var trim=d.material("b9ac96",.78)
 var light=d.material("f4e3bf",.32)
 light.emission_enabled=true
 light.emission=Color("ffddb0")
 light.emission_energy_multiplier=3.1
 d.street_glass.append([light,3.1,light.albedo_color])
 for u in [-11.44,-6.9,-2.35]:lantern(u,9.432+u*.0462,d.metal,light)
 # Dark skirting on the back of the arcade. Keep door openings free.
 for i in range(1,PIERS.size()):
  var a=PIERS[i-1]
  var b=PIERS[i]
  for sign_x in [-1,1]:
   var x=(a+b)*.5+sign_x*((b-a)*.25+.364)
   var span=(b-a)*.5-.752
   detail(x,level(x,-4.13)+.085,-4.139,span,.234,.082,plinth)
   detail(x,level(x,-4.13)+.206,-4.128,span,.023,.106,trim)
 # The back wall is 0.734 m beyond A609's last corner. Join the ends
 # inside the covered arcade, without intruding on the central passage.
 var size=Vector3(.158,3.874,.792)
 var wall=d.barrier(ROOT+frame*Vector3(35.661,8.391,-3.808),size)
 wall.name="TertilaReturn"
 wall.rotation.y=yaw
 var face=MeshInstance3D.new()
 face.name="Masonry"
 face.mesh=BoxMesh.new()
 face.mesh.size=size
 face.mesh.material=d.material("d6c6a9",.91)
 wall.add_child(face)
 detail(35.568,6.807,-3.795,.071,.241,.782,plinth)
 detail(35.557,6.932,-3.795,.09,.028,.782,trim)
 detail(35.577,10.156,-3.795,.131,.117,.803,trim)
 # Downpipe beneath the glazed link, kept inside the right-hand return.
 for row in [[9.81,6.66,.057],[6.953,.786,.077],[10.187,.109,.098]]:
  var pipe=MeshInstance3D.new()
  pipe.mesh=CylinderMesh.new()
  pipe.mesh.top_radius=row[2]
  pipe.mesh.bottom_radius=row[2]
  pipe.mesh.radial_segments=14
  pipe.mesh.rings=1
  pipe.mesh.height=row[1]
  pipe.mesh.material=zinc
  pipe.position=ROOT+frame*Vector3(34.166,row[0],2.171)
  d.add_child(pipe)
 for h in [7.31,9.02,10.36,12.85]:
  detail(34.186,h,2.171,.177,.043,.15,zinc)

static func inspect(space,d):
 var node=d.get_node("TertilaSlabs")
 var q=PhysicsRayQueryParameters3D.new()
 q.collision_mask=1
 q.hit_back_faces=true
 var vertices=node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
 var face=d.get_node("TertilaReturn/Masonry")
 var triangles=face.mesh.get_faces()
 var joins=[]
 for i in 13:
  for y in [6.97,7.6,8.55,9.8,10.21]:
   var v=-4.15+.056*i
   q.from=node.to_global(Vector3(35.28,y,v))
   q.to=node.to_global(Vector3(35.95,y,v))
   var hit=space.intersect_ray(q)
   var nearest=INF
   for k in range(0,triangles.size(),3):
    var point=Geometry3D.segment_intersects_triangle(q.from,q.to,face.to_global(triangles[k]),face.to_global(triangles[k+1]),face.to_global(triangles[k+2]))
    if point!=null:nearest=minf(nearest,q.from.distance_to(point))
   joins.append([str(hit.collider.name),q.from.distance_to(hit.position),nearest] if hit else null)
 print("TW660 Tertila return ",JSON.stringify([face.is_visible_in_tree(),joins]))
 for j in range(1,16,2):
  var row=[]
  for i in range(1,144,2):
   if j<4 and i<49:continue
   var p=node.to_global(vertices[i*17+j])
   q.from=p+Vector3.UP*.56
   q.to=p-Vector3.UP*.78
   var hit=space.intersect_ray(q)
   row.append([i,p.y,hit.position.y,hit.normal.y,str(hit.collider.name)] if hit else [i,p.y])
  print("TW660 Tertila floor ",JSON.stringify([j,row]))
 for v in [-3.62,-3.33,-3.04]:
  var path=[]
  var last=null
  for i in 93:
   var u=12.+.25*i
   var base=node.to_global(Vector3(u,level(u,v),v))
   q.from=base+Vector3.UP*.43
   q.to=base-Vector3.UP*.24
   var floor_hit=space.intersect_ray(q)
   var obstacles=[]
   if last!=null:
    for y in [.24,1.15,1.9]:
     q.from=last+Vector3.UP*y
     q.to=base+Vector3.UP*y
     var hit=space.intersect_ray(q)
     if hit:obstacles.append([y,str(hit.collider.name)])
   path.append([u,str(floor_hit.collider.name),floor_hit.position.y-base.y,obstacles] if floor_hit else null)
   last=base
  print("TW660 Tertila arcade ",JSON.stringify([v,path]))
