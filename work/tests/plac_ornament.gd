extends SceneTree

var failures=0

func check(ok,msg):
 print("PASS " if ok else "FAIL ",msg)
 if not ok:failures+=1

func _initialize():call_deferred("run")

func run():
 change_scene_to_file("res://world/walk.tscn")
 for i in 12:await process_frame
 var a=current_scene.get_node("CityLife").environment
 a.study.prepare(a)
 a.study.apply_stage(a,true)
 var stone=a.detail.stonework
 var relief=stone.palace_brackets
 check(relief.is_visible_in_tree() and relief.mesh.get_surface_count()==1,"D658 carved spandrels in one draw")
 check(relief.mesh.surface_get_material(0).shader.get_shader_uniform_list().size()==1,"D658 grain shader compiled")
 var vertices=stone.PALACE.affine_inverse()*relief.global_transform*relief.mesh.get_faces()
 var facade=stone.PALACE.affine_inverse()*stone.detail.global_transform*stone.detail.mesh.get_faces()
 for height in [.015,.273,.748,2.38,4.196]:
  var sealed=true
  for offset in [-.162,-.134,-.103,-.057,-.014]:
   sealed=sealed and depth(facade,offset,height)>(.466 if offset<-.123 else .043)
  check(sealed,"Krakowska 2 backing and party joint at "+str(height))
 for x in [13.628,16.804,20.149,23.58]:
  var filled=true
  for j in range(1,5):
   if depth(facade,x,.934+.332*j)<.136:filled=false
  check(filled,"Mortar behind the courses on pier "+str(x))
 var solid=true
 for x in [13.628,16.804,20.149,23.58]:
  var cap=depth(vertices,x,4.157)
  var stem=depth(vertices,x,3.376)
  var foot=depth(vertices,x,2.77)
  if cap<.5 or stem<.30 or foot<.234:solid=false
  for side in [-1.,1.]:
   if depth(vertices,x+.111*side,3.464)<.286:solid=false
   if depth(vertices,x+.366*side,3.359)>.15:solid=false
 check(solid,"Four returned caps, pairs of leaves, hanging pendants and bare stone either side")
 var underside=true
 for x in [17.45,17.963,18.271,18.493,18.769,19.274]:
  for z in [.188,.273]:
   var start=Vector3(x,4.039,z)
   var end=Vector3(x,4.071,z)
   var hit=false
   for i in range(0,vertices.size(),3):
    if absf(vertices[i].y-4.0625)>.002:continue
    if Geometry3D.segment_intersects_triangle(start,end,vertices[i],vertices[i+1],vertices[i+2])!=null:
     hit=true
     break
   if not hit:underside=false
 check(underside,"Lower lip of curved balcony connected to the facade from underneath")
 for row in stone.ARCADE:
  var centre=row[0]
  var opening=gate_region(facade,centre)
  var web=gate_region(vertices,centre)
  var clear=true
  var supported=true
  var covered=true
  var ratio=row[3]/(2.*row[1])
  check(absf(row[2]+row[3]-3.626)<.002 and absf(ratio-17./65.)<.012,"Crown and shallow rise at "+str(centre))
  for j in 45:
   var theta=PI*(j+.5)/45.
   var low=stone.arcade_point(row,theta,-.012,.0)
   if depth(web,low.x,low.y)>.0 or depth(opening,low.x,low.y)>.0:clear=false
   var face=stone.arcade_point(row,theta,.149,.0)
   if depth(opening,face.x,face.y)<.157:supported=false
   var edge=stone.arcade_point(row,theta,.361,.0)
   if depth(web,edge.x,edge.y)<.10:covered=false
   # At the back of each opening the courses run to the curved soffit.
   # The live window and the machine remain in the central rectangle.
   var inner=stone.arcade_point(row,theta,-.047,.0)
   if absf(inner.x-centre)>.665 or inner.y>3.342:
    var reveal=depth(opening,inner.x,inner.y)
    if reveal<-.118 or reveal>.0:covered=false
  for side in [-1.,1.]:
   for level in [2.614,2.729,2.91,2.936,3.028]:
    if depth(opening,centre+side*(row[1]+.125),level)<.155:supported=false
  check(clear,"Full opening clear of spandrel and stone at "+str(centre))
  check(supported,"Courses meet curved stone at both spring points "+str(centre))
  check(covered,"Web behind arch and continuous recessed bed at "+str(centre))
 var plinth=true
 for offset in [-1.115,-1.093,1.093,1.115]:
  for y in [.29,.531,.768,.892]:
   if depth(facade,18.49+offset,y)<.129:plinth=false
 check(plinth,"Centre sill recessed joints over a solid stone plinth")
 var preserved=true
 for layer in [0,1,3,6,13,14]:
  var original=stone.d658_before.surface_get_arrays(layer)
  var fitted=stone.d658_aligned.surface_get_arrays(layer)
  if original[Mesh.ARRAY_TEX_UV]!=fitted[Mesh.ARRAY_TEX_UV]:preserved=false
  if stone.d658_before.surface_get_material(layer)!=stone.d658_aligned.surface_get_material(layer):preserved=false
 check(preserved,"Palace envelope, reveals and original shop materials retain their UVs")
 check(depth(facade,16.284,2.669)>.15 and depth(facade,14.18,2.684)>.15,"Stone closes both bright jamb ends at ATM")
 var rooted=true
 for end in [14.14,16.375]:
  for level in [2.59,2.66,2.71,2.74]:
   if depth(facade,end,level)<.156:rooted=false
 check(rooted,"ATM spring stones reach the impost with the same face")
 for centre in [2.4385,35.5055]:
  var gate=gate_region(facade,centre)
  var left=stone.gate_point(centre,-1.,.0)
  var right=stone.gate_point(centre,1.,.0)
  var rise=stone.gate_point(centre,.0,.0).y-left.y
  var span=right.x-left.x
  check(absf(span-2.382)<.003 and absf(rise/span-.125)<.002,"Surveyed width and shallow rise at "+str(centre))
  var closed=true
  var recessed=true
  for i in 33:
   # Three probes per voussoir, including the underside of the key.
   var pt=stone.gate_point(centre,(i+.5)*2./33.-1.,.0)
   if depth(gate,pt.x,pt.y+.059)<.142:closed=false
   var oak=depth(gate,pt.x,pt.y-.025)
   if oak<-.15 or oak>-.06:recessed=false
  for i in range(1,11):
   var joint=stone.gate_head(centre,2.*i/11.-1.,.0,3.650)
   if depth(gate,joint.x,joint.y)<.142:closed=false
  for side in [-1.,1.]:
   for level in [1.035,1.862,2.231,2.938,3.017,3.221,3.599,3.956]:
    if depth(gate,centre+1.316*side,level)<.135:closed=false
   for level in [1.043,1.75,2.462,2.866]:
    var oak=depth(gate,centre+.529*side,level)
    if oak<-.15 or oak>-.06:recessed=false
  check(closed,"Masonry returns and uninterrupted joints above gate "+str(centre))
  check(recessed,"Recessed oak to underside of segmental arch "+str(centre))
  if centre==2.4385:
   var step=true
   for level in [.017,.171,.221,.313,.406,.479]:
    if depth(gate,centre+.171,level)<.127:step=false
   check(step,"Eastern steps run continuously from the sill to grade")
 # The previous white semicircle consisted of several independent layers.
 # Check both portals without counting their new wood or inner mouldings.
 for layer in [0,1,3,6,13]:
  var source=stone.d658_before.surface_get_arrays(layer)[Mesh.ARRAY_VERTEX]
  var fitted=stone.d658_wall.mesh.surface_get_arrays(layer)[Mesh.ARRAY_VERTEX]
  var covered=true
  var count=[0,0]
  var arcade_count=0
  var transform=stone.PALACE.affine_inverse()*stone.d658_wall.global_transform
  for i in source.size():
   if source[i]==fitted[i]:continue
   var p=transform*fitted[i]
   var previous=transform*source[i]
   if previous.x>14.1 and previous.x<23.1:
    var matched=false
    if layer in [1,13]:
     for row in stone.ARCADE:
      var dx=absf(p.x-row[0])
      if dx>row[1]+.185:continue
      if previous.y<row[6]-.003 or previous.y>row[6]+row[1]+.19:continue
      if absf(p.x-previous.x)>.001 or absf(p.z-previous.z)>.001:continue
      if dx<row[1] and p.y<row[2]+row[3]*sqrt(1.-pow(dx/row[1],2.))+.012:continue
      matched=true
      arcade_count+=1
    if not matched:covered=false
    continue
   var bay=0 if p.x<10. else 1
   var centre=[2.4385,35.5055][bay]
   var dx=absf(p.x-centre)
   if absf(p.x-previous.x)>.001 or absf(p.z-previous.z)>.001 or dx>1.37:covered=false
   if dx<1.191 and p.y<.779+sqrt(2.529*2.529-dx*dx)+.023:covered=false
   count[bay]+=1
  var expected=498 if layer==1 else (168 if layer==13 else 0)
  check(covered and count.min()>0 and arcade_count==expected,"Original layer %d hidden behind returning masonry"%layer)
 var plate=stone.d658_wall.mesh.surface_get_arrays(12)
 var enamel=true
 for v in plate[Mesh.ARRAY_VERTEX]:
  var p=stone.PALACE.affine_inverse()*stone.d658_wall.global_transform*v
  if p.x>1.196 or p.x<.065 or absf(p.z-.225)>.002:enamel=false
 check(enamel and plate[Mesh.ARRAY_TEX_UV]==stone.d658_before.surface_get_arrays(12)[Mesh.ARRAY_TEX_UV],"Original square plate supported on pier and clear of eastern arch")
 var lettering=stone.palace_plate
 check(lettering!=null and stone.d658_wall.get_active_material(12)==lettering,"Dedicated D658 plate retains enamel frame")
 if lettering:
  var imprint=lettering.albedo_texture.get_image()
  check(imprint.has_mipmaps() and imprint.get_size()==Vector2i(900,220) and lettering.texture_filter==BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC,"D658 plaque mip chain and oblique filtering")
 var reveals=true
 for y in [5.519,6.269,6.99,9.491,10.655]:
  if depth(facade,27.816,y)<.041 or depth(facade,28.021,y)>.0:reveals=false
  if depth(facade,28.733,y)<.041 or depth(facade,28.568,y)>.0:reveals=false
 check(reveals,"Limestone return reaches both lantern windows without blocking glazing")
 check(stone.d658_aligned!=null and stone.d658_wall.mesh==stone.d658_aligned,"Lantern bay trim active")
 for layer in [8,9]:
  var before=stone.d658_before.surface_get_arrays(layer)[Mesh.ARRAY_VERTEX]
  var after=stone.d658_wall.mesh.surface_get_arrays(layer)[Mesh.ARRAY_VERTEX]
  var aligned=true
  var moved=0
  var to_bay=stone.PALACE.affine_inverse()*stone.d658_wall.global_transform
  for i in before.size():
   if before[i]==after[i]:continue
   var prior=to_bay*before[i]
   var shift=to_bay*after[i]-prior
   if prior.x<27.315 or prior.x>28.8 or absf(shift.x-.216)>.002:aligned=false
   moved+=1
  check(aligned and moved>0,"Front and return aligned on surface %d"%layer)
 var caps=a.plaza.ledges.caps
 var snow_mesh=caps.mesh
 check(caps.is_visible_in_tree() and snow_mesh.get_surface_count()==1,"Winter roof shares the ledge draw call")
 check_roof(stone,caps)
 var corner=depth(facade,24.171,13.483)
 check(corner>.184 and corner<.30,"Apron corner turns into the projecting pediment")
 var metal=depth(facade,24.334,13.081)
 check(metal>.01 and metal<.07,"Western valley flashing stays behind the pediment and covers the backing wall")
 var ledge_faces=stone.PALACE.affine_inverse()*caps.global_transform*caps.mesh.get_faces()
 check_snow_seats(stone,ledge_faces)
 var folded=surface_height(ledge_faces,24.327,-.36,13.92)
 check(folded>13.53 and folded<13.68,"Snow cap over the folded western valley return")
 var balanced=true
 for y in [5.148,7.602,9.237,11.236]:
  for side in [-1.,1.]:
   if depth(facade,28.273+side*.684,y-.068)<.185:balanced=false
   if depth(facade,28.273+side*.812,y-.068)>.096:balanced=false
   if surface_height(ledge_faces,28.273+side*.501,.147,y+.14)<y+.002:balanced=false
 check(balanced,"Lantern sill, head and snow share the opening axis on both floors")
 var untouched=true
 for layer in [5,7,14,19]:
  var original=stone.d658_before.surface_get_arrays(layer)
  var fitted=stone.d658_aligned.surface_get_arrays(layer)
  for attribute in [Mesh.ARRAY_VERTEX,Mesh.ARRAY_TEX_UV]:
   if original[attribute]!=fitted[attribute]:untouched=false
 check(untouched,"No destructive changes to photographic masonry, roof, oak or animated glass")
 var joints=true
 for row in stone.ARCADE:
  for k in range(1,15):
   var bed=stone.arcade_point(row,PI*(k+.004)/15.,.152,.0)
   if depth(vertices,bed.x,bed.y)<.14:joints=false
 check(joints,"Dark mortar beyond all bright archived joints")
 check(depth(vertices,15.257,3.97)>.25 and depth(vertices,21.779,3.97)>.25,"Flutes on exposed keys")
 a.study.apply_stage(a,false)
 check(caps.mesh==a.plaza.ledges.base_mesh and caps.mesh!=snow_mesh,"F9 restores the reference ledges without the pitched snow layer")
 check(stone.d658_wall.mesh==stone.d658_before,"F9 restores D658 facade")
 # apply_stage rebuilds the seasonal material. Compare the source
 # texture and winter layer even when Godot allocated a new wrapper.
 var old=stone.d658_wall.get_active_material(12)
 check(old!=lettering and old.albedo_texture==stone.saved_plate.albedo_texture and old.next_pass==a.coating,"F9 restores the original street plate with winter layer")
 check(not relief.is_visible_in_tree(),"F9 hides all D658 spandrel additions")
 a.study.apply_stage(a,true)
 check(stone.d658_wall.get_active_material(12)==lettering,"F9 reinstates the same enamel texture")
 check(relief==stone.palace_brackets and relief.is_visible_in_tree(),"F9 restores the same geometry")
 check(lettering.next_pass==a.coating,"Winter coat survives the new lettering")
 var saved=stone.saved_plate
 stone.enable(false)
 check(stone.d658_wall.get_active_material(12)==saved,"Direct toggle gives the exact material back to the seasonal system")
 stone.enable(true)
 var dry=a.study.settings.duplicate()
 dry.season=0
 a.seasonal(dry)
 check(not caps.is_visible_in_tree(),"No pitched snow in summer")
 check(stone.d658_wall.get_active_material(12)==lettering and lettering.next_pass!=a.coating,"Clear winter layer on summer plate")
 a.seasonal(a.study.settings)
 check(caps.is_visible_in_tree() and caps.mesh==snow_mesh,"Season change restores the same pitched snow mesh")
 check(lettering.next_pass==a.coating,"Return to winter restores snow without replacing lettering")
 quit(1 if failures else 0)

# Restrict the dense doorway probes to the local door and masonry.
func gate_region(facade:PackedVector3Array,centre:float)->PackedVector3Array:
 var region=PackedVector3Array()
 for i in range(0,facade.size(),3):
  # A single long plinth runs under both eastern jambs. Clip by the
  # projected triangle bounds, not the location of the first vertex.
  var lo=facade[i].min(facade[i+1]).min(facade[i+2])
  var hi=facade[i].max(facade[i+1]).max(facade[i+2])
  if lo.y>4.22 or lo.x>centre+1.81 or hi.x<centre-1.81 or lo.z>.44 or hi.z<-.44:continue
  for j in 3:region.append(facade[i+j])
 return region

func depth(vertices:PackedVector3Array,x:float,y:float)->float:
 var start=Vector3(x,y,.59)
 var end=Vector3(x,y,-.28)
 for i in range(0,vertices.size(),3):
  var a=vertices[i]
  var b=vertices[i+1]
  var c=vertices[i+2]
  if x<minf(a.x,minf(b.x,c.x)) or x>maxf(a.x,maxf(b.x,c.x)):continue
  var hit=Geometry3D.segment_intersects_triangle(start,end,a,b,c)
  if hit!=null:end.z=hit.z
 return end.z

# The visible band over the main cornice is the full D658 front roof
# pitch, seen edge-on. Measure clearance against its source triangles.
func surface_height(mesh:PackedVector3Array,x:float,z:float,start_y:float)->float:
 var start=Vector3(x,start_y,z)
 var stop=start+Vector3.DOWN*1.1
 for i in range(0,mesh.size(),3):
  var a=mesh[i]
  var b=mesh[i+1]
  var c=mesh[i+2]
  if x<minf(a.x,minf(b.x,c.x)) or x>maxf(a.x,maxf(b.x,c.x)):continue
  if z<minf(a.z,minf(b.z,c.z)) or z>maxf(a.z,maxf(b.z,c.z)):continue
  var p=Geometry3D.segment_intersects_triangle(start,stop,a,b,c)
  if p!=null:stop.y=p.y
 return stop.y

func check_roof(stone,cap):
 var source=stone.d658_before.surface_get_arrays(7)
 var plane=stone.PALACE.affine_inverse()*stone.d658_wall.global_transform
 var verts=plane*source[Mesh.ARRAY_VERTEX]
 var roof=PackedVector3Array()
 if source[Mesh.ARRAY_INDEX]!=null and source[Mesh.ARRAY_INDEX].size()>0:
  for i in source[Mesh.ARRAY_INDEX]:roof.append(verts[i])
 else:roof=verts
 var all_faces=stone.PALACE.affine_inverse()*cap.global_transform*cap.mesh.get_faces()
 var snow=PackedVector3Array()
 for i in range(0,all_faces.size(),3):
  if all_faces[i].y<11.95:continue
  for k in 3:snow.append(all_faces[i+k])
 var continuous=true
 for x in [1.01,4.91,8.314,11.86,25.19,27.327,30.265,33.08,36.191]:
  for z in [-.186,-1.23,-3.06,-4.76,-6.49,-7.75]:
   var start=12.72+.01473*x-.641*z
   var bed=surface_height(roof,x,z,start)
   var top=surface_height(snow,x,z,start)
   if top-bed<.019 or top-bed>.218 or bed<start-.65:
    print("Pitch ",x,", ",z," tile ",bed,", snow ",top)
    continuous=false
 check(continuous,"Snow rests on the imported D658 roof from eaves to upper rows")
 check_stacks(stone,snow)
 var rake=true
 for side in [[12.995,13.541,18.459,15.904],[18.459,15.904,24.12,13.541]]:
  for t in [.015,.33,.717,.986]:
   var x=lerpf(side[0],side[2],t)
   var y=lerpf(side[1],side[3],t)
   var crown=surface_height(snow,x,.286,y+.35)
   if crown<y+.044 or crown>y+.16:rake=false
 check(rake,"Both sloped pediment caps land on the carved 375 mm crown")

# Test the actual triangles, including the return beneath the visible
# rolled edge. The former return ended 100 mm in front of the stone.
func check_snow_seats(stone,faces):
 var arrays=stone.d658_aligned.surface_get_arrays(8)
 var basis=stone.PALACE.affine_inverse()*stone.d658_wall.global_transform
 var blocks=basis*arrays[Mesh.ARRAY_VERTEX]
 var snow=PackedVector3Array()
 for i in range(0,faces.size(),3):
  var p=faces[i]
  if p.z<.0 or p.z>.4 or p.y<4.96 or p.y>11.5:continue
  for k in 3:snow.append(faces[i+k])
 for y in [5.148,7.602,9.237,11.236]:
  var passed=0
  for center in [2.412,6.202,9.303,12.256,15.259,18.409,21.757,24.858,28.273,31.306,35.490]:
   var edge=0.
   for v in blocks:
    if absf(v.x-center)<.82 and absf(v.y-y)<.003 and v.z<.202:edge=maxf(edge,v.z)
   var seated=edge>.15
   for dx in [-.559,-.283,.017,.278,.583]:
    var x=center+dx
    var upper=surface_height(snow,x,edge-.031,y+.22)
    var face=depth(snow,x,y-.009)
    var bottom=depth(snow,x,y-.0286)
    if upper<y+.004 or face<edge+.005 or face>edge+.024:seated=false
    if bottom<edge-.020 or bottom>edge-.007:seated=false
   if seated:passed+=1
   else:print("Unseated snow at ",center," height ",y," stone ",edge)
  check(passed==11,"All eleven snow returns touch the stone at "+str(y))

# Probe the upright zinc, the folded hem, the rendered shaft and the
# cap at every chimney, including the ridge and courtyard pitches.
func stack_contact(faces:PackedVector3Array,p:Vector3,n:Vector3)->float:
 var start=p+n*.186
 var end=p-n*.105
 for i in range(0,faces.size(),3):
  var hit=Geometry3D.segment_intersects_triangle(start,end,faces[i],faces[i+1],faces[i+2])
  if hit!=null:end=hit
 return (end-p).dot(n)

func check_stacks(stone,snow:PackedVector3Array):
 var frame=stone.PALACE.affine_inverse()*stone.detail.global_transform
 var all_faces=frame*stone.detail.mesh.get_faces()
 var tops=PackedVector3Array()
 for i in range(0,all_faces.size(),3):
  if all_faces[i].y<15.88 or all_faces[i].z> -6.13:continue
  for k in 3:tops.append(all_faces[i+k])
 for spec in stone.STACKS:
  var centre=Vector3(spec[0],0.,spec[1])
  var shield=true
  var plaster=true
  for normal in [Vector3.BACK,Vector3.RIGHT,Vector3.FORWARD,Vector3.LEFT]:
   var radius=.5*(spec[2] if normal.x!=0. else spec[3])
   var width=.5*(spec[3] if normal.x!=0. else spec[2])
   for t in [-.883,.131,.816]:
    var wall=centre+normal*radius+normal.cross(Vector3.UP)*(t*width)
    var apron=wall+normal*.026
    var lip=wall+normal*.043
    var seat=stone.stack_bed(apron.x,apron.z)+.154
    var fold=stone.stack_bed(lip.x,lip.z)+.239
    var clearance=stack_contact(tops,wall+Vector3.UP*seat,normal)
    var crest=stack_contact(tops,wall+Vector3.UP*fold,normal)
    var lime=stack_contact(tops,wall+Vector3.UP*(seat+.223),normal)
    if absf(clearance-.026)>.005 or absf(crest-.043)>.005:
     print("Stack ",spec[0]," side ",normal," offset ",t," upstand/fold ",[clearance,crest])
     shield=false
    if absf(lime)>.003:plaster=false
  check(shield and plaster,"Folded flashing covers all four faces of chimney "+str(spec[0]))
  var x=spec[0]+spec[2]*.147
  var z=spec[1]+spec[3]*.5+.018
  var zinc=surface_height(tops,x,z,spec[4]+.216)
  var frost=surface_height(snow,x,z,spec[4]+.216)
  check(absf(zinc-spec[4])<.003 and frost-zinc>.007 and frost-zinc<.099,"Snow touches the coping of chimney "+str(spec[0]))
