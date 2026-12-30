extends SceneTree

# Exercise real facade builders against the survey, without loading the Windows
# world. The recorder substitutes for district batching, lighting and physics.
class Recorder extends Node3D:
 var a={"detail":{"fields":{"powder":null}}}
 var glass=StandardMaterial3D.new()
 var lit=StandardMaterial3D.new()
 var panes=[StandardMaterial3D.new(),StandardMaterial3D.new()]
 var entrance_points={}
 var boxes=[]
 var dims
 var data
 var lamps=[]
 func _init():
  var file=FileAccess.open("res://v660/terrain.bin",FileAccess.READ)
  dims=file.get_buffer(16).to_int32_array()
  data=file.get_buffer(file.get_length()-16).to_float32_array()
 func height(x,z):
  return data[3*(roundi(x)-dims[0]+dims[2]*(roundi(z)-dims[1]))]
 func material(c,r,m=0.):
  var mat=StandardMaterial3D.new()
  mat.albedo_color=Color(c)
  mat.roughness=r
  mat.metallic=m
  return mat
 func roof_material(c):return material(c,.5)
 func box(pos,size,mat,yaw,_color=Color.WHITE,rx=0.,rz=0.):
  boxes.append([pos,size,mat,Basis.from_euler(Vector3(rx,yaw,rz))])
 func wall_lamp(pos,_axis,_front,_yaw):lamps.append(pos)
 func balcony(_p,_x,_z,_yaw,_w):pass
 func barrier(_p,_size):pass

func check_west(d,f):
 f.datum=2.37
 f.front(Vector2(369.74,-198.58),Vector2(354.8,-206.37))
 var inverse=f.basis.inverse()
 var axis=f.width*5.5/6.
 var bars=0
 var panels=0
 var leaves=0
 var glass=[]
 var mounts=[]
 var handle=null
 var single_pane=null
 for box in d.boxes:
  var p=inverse*(box[0]-f.origin)-Vector3.RIGHT*axis
  if absf(p.x)>1.:continue
  var size=box[1]
  var bounds=AABB(p-size*.5,size)
  if box[2]==d.panes[0]:
   if p.y>4.:glass.append(bounds)
   elif p.y<2.:single_pane=bounds
  if size.is_equal_approx(Vector3(.021,.372,.026)):
   bars+=1
   check(bounds.position.z>.54 and p.y<5.2,"DB74 guard placement")
  if size.is_equal_approx(Vector3(.457,.411,.043)):panels+=1
  if size.is_equal_approx(Vector3(.084,.144,.094)):leaves+=1
  if is_equal_approx(size.x,.037) and size.z>.2:mounts.append(bounds)
  if box[2]==f.metal and is_equal_approx(size.x,.054):handle=bounds
 check(glass.size()==2 and bars==9 and panels==6 and leaves==6,"DB74 west window details")
 check(mounts.size()==2,"DB74 railing returns")
 for mount in mounts:
  check(mount.position.z<.4245 and mount.end.z>.64,"DB74 guard attachment")
 check(handle!=null and single_pane!=null and handle.intersects(single_pane),"DB74 door handle")

var errors=[]
func check(ok,msg):
 if not ok:errors.append(msg)

func _initialize():
 # Fail closed if construction stops before the last check.
 quit(1)
 var d=Recorder.new()
 var f=preload("res://v660/walowa_east.gd").new()
 f.build(d)
 var expected={"DAC3":2,"DAC4":2,"DC5F":1,"DB72":2,"DABA":2,"DABB":2,"DB74":3}
 var doors=0
 for key in expected:
  var rows=d.entrance_points.get(key,[])
  check(rows.size()==expected[key],key+" door count")
  for row in rows:
   doors+=1
   check(row[3]>2.25 and absf(row[0].y-row[3]*.5-d.height(row[0].x,row[0].z))<.002,key+" threshold")
 check_west(d,f)
 var labels=[]
 var globe=false
 var disk=false
 for child in d.get_children():
  if child is Label3D and child.text=="TABAK":labels.append(child)
  if child is MeshInstance3D:
   if child.mesh is SphereMesh:globe=true
   if child.mesh is CylinderMesh:disk=true
 check(globe and disk,"DC5F finial and oculus")
 var cap=d.get_node_or_null("DAC4Parapet")
 check(cap!=null and cap.visibility_range_end>=148. and absf(cap.mesh.get_aabb().end.y-20.42)<.06,"DAC4 parapet")
 f.datum=3.833
 f.front(Vector2(307.11,-226.59),Vector2(297.77,-228.71))
 var inverse=f.basis.inverse()
 var centers=[]
 var blade=null
 var panels=0
 var niche=0
 var ornaments=0
 var tiles=0
 var pediment=0
 for box in d.boxes:
  var p=inverse*(box[0]-f.origin)
  var size=box[1]
  check(p.is_finite() and size.is_finite() and size[size.min_axis_index()]>0.,"invalid box "+str(box[0]))
  if box[2]==d.panes[0] and absf(p.y-13.305)<.01 and absf(p.z-.262)<.01:centers.append(p.x)
  if size.is_equal_approx(Vector3(2.344,.238,.042)):panels+=1
  if size.is_equal_approx(Vector3(1.977,.124,.458)):niche+=1
  if size.is_equal_approx(Vector3(.108,.108,.107)):ornaments+=1
  if size.is_equal_approx(Vector3(.692,.263,.074)):tiles+=1
  if size.is_equal_approx(Vector3(1.234,.137,.331)) and absf(box[0].y-11.536)<.01:pediment+=1
  if size.is_equal_approx(Vector3(.161,.32,.837)):blade=AABB(p-size*.5,size)
 check(panels==4 and niche==1,"DB72 frieze and hood")
 check(ornaments==4,"DABB relief count")
 check(tiles==11,"DABA window panels")
 check(pediment==2,"DAC3 first floor pediment")
 check(centers.size()==4,"DAC4 attic")
 for i in centers.size():check(absf(centers[i]-f.width*(i+.5)/4.)<.003,"DAC4 alignment")
 check(labels.size()==3 and blade!=null,"DAC4 signs")
 if labels.size()==3 and blade!=null:
  var center=inverse*(labels[0].position-f.origin)
  check(labels[1].basis.z.dot(labels[2].basis.z)<-.999,"blade normals")
  # Conservative 2 m wide rectangle around the five front letters.
  var detail=Vector3(302.44,5.58,-227.65)+Vector3(.2,0.,-1.).normalized()*4.412
  for eye in [detail,Vector3(303.967,5.58,-234.379),Vector3(304.808,6.16,-238.085)]:
   var start=inverse*(eye-f.origin)
   for z in [blade.position.z,blade.end.z]:
    var left=start.lerp(Vector3(blade.position.x,blade.position.y,z),(start.z-center.z)/(start.z-z))
    check(left.x>center.x+1.,"blade overlaps TABAK")
 check(d.lamps.any(func(p):return p.distance_to(Vector3(285.25,7.434,-231.26))<.15),"DAC3 lamp")
 print("Walowa geometry: ",d.boxes.size()," boxes, ",doors," doors, attic ",centers,", errors ",errors)
 d.free()
 quit(0 if errors.is_empty() else 1)
