extends RefCounted

# Exposed faces by survey edge (last corner to first is 0). The short
# returns and party walls of a service court have no false shop windows.
# First edge is the entry. 1036392811 and 1034298929 are tagged garages.
const FACES={
 "D74F":[4,0,2],"11FC":[4,2],"11FD":[2,1,3,5],"0EFF":[2,1,4],
 "E0D7":[2,1,9,10,11,12],"DC6F":[0,1,2,7],"DA5D":[4,2,5],
 "1129":[1,3,6,10,4],"CEA6":[0,2],"E198":[5,2,4],"DEC9":[2,0,3],"E747":[3,4,0,1],"E9B5":[2,1,3,0],
 "osm-221182804":[4,3],"osm-221182839":[1,0,4,6],"osm-1034601496":[4,1,3],
 "osm-1034601498":[3],"osm-1034601499":[2],"osm-1034601521":[1],
 "osm-1036392811":[2,3],"osm-1036649359":[4,3],"osm-1037212970":[1],
 "osm-1445886827":[0],"osm-221182696":[1,0],"osm-221182899":[2],
 "osm-221182951":[2,3],"osm-221182959":[1,5],"osm-221183016":[2,1],
 "osm-1034298916":[3,2],"osm-1034298918":[5,4],"osm-1034298929":[4],"osm-1034601497":[2,1,3]
}

static func retire_sunken_shop(d):
 # E9B5 is isolated. Retire only old triangles inside its rotated parcel.
 # Preserve the rest of the Krakowska batch, including surface materials.
 var center=Vector2(-477.925,386.845)
 var along=Vector2(.96578,-.259408)
 var across=Vector2(-along.y,along.x)
 var removed=0
 for node in d.get_parent().get_node("Krakowska").get_children():
  if not node is MeshInstance3D or not node.mesh:continue
  var bounds=node.global_transform*node.get_aabb()
  if not Rect2(bounds.position.x,bounds.position.z,bounds.size.x,bounds.size.z).intersects(Rect2(center-Vector2(9.,9.),Vector2(18.,18.))):continue
  if not ("650_" in node.name) or "terrain" in node.name or "sidewalk" in node.name:continue
  var revised=ArrayMesh.new()
  var changed=false
  for i in node.mesh.get_surface_count():
   var arrays=node.mesh.surface_get_arrays(i)
   var p=arrays[Mesh.ARRAY_VERTEX]
   var index=arrays[Mesh.ARRAY_INDEX]
   if index==null or index.is_empty():index=PackedInt32Array(range(p.size()))
   var inside=PackedByteArray()
   inside.resize(p.size())
   var transform=node.global_transform
   for k in p.size():
    var u=transform*p[k]
    var q=Vector2(u.x,u.z)-center
    inside[k]=int(absf(q.dot(along))<6.45 and absf(q.dot(across))<6.206 and u.y< -4.5)
   var keep=PackedInt32Array()
   for k in range(0,index.size()-2,3):
    if inside[index[k]] and inside[index[k+1]] and inside[index[k+2]]:
     changed=true
     removed+=1
     continue
    for j in 3:keep.append(index[k+j])
   arrays[Mesh.ARRAY_INDEX]=keep if not keep.is_empty() else PackedInt32Array([0,0,0])
   revised.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
   revised.surface_set_material(i,node.get_active_material(i))
  if changed:node.mesh=revised
 print("TW660 E9B5 old triangles retired ",removed)

static func panel(d,key,i,mid,axis,front,length,yaw,high,levels):
 var exposed=FACES[key]
 if not i in exposed:return
 if levels>1:return
 var floor_y=d.height(mid.x,mid.z)
 var up=Vector3.UP
 var eave=mid+up*high
 var plinth=mid+up*floor_y
 var garage=key in ["osm-1036392811","osm-1034298929"] or (key=="11FD" and i==2)
 var count=maxi(1,roundi(length/(3.18 if garage else 3.64)))
 var pitch=length/count
 # Derive a common lintel from the entire wall. Doors follow the pavement
 # locally. Windows keep the same sill, even where the pavement falls away.
 var curb=-INF
 for sample in range(ceili(length*2.)+1):
  var point=mid+axis*length*(sample/float(ceili(length*2.))-.5)+front*.418
  curb=maxf(curb,d.height(point.x,point.z))
 var sill_y=minf(high-1.304,maxf(curb+.611,high-2.313))
 var sash_h=clampf(high-.511-sill_y,.688,1.386)
 var colors=["58635d","84584a","58646b","566b72","766355","675952"]
 var tone=Color(colors[absi(hash(key))%colors.size()])
 if key=="E9B5":
  var n=ceili(length/1.125)
  var course=sill_y-.36
  for k in 14:
   var y=course-.165-k*.33
   for c in n+1:
    var left=maxf(0.,(c-.5*(k%2))*length/n)
    var right=minf(length,(c+1.-.5*(k%2))*length/n)
    if right-left<.02:continue
    var u=.5*(left+right-length)
    var tile=mid+axis*u+front*.097
    if y<d.height(tile.x,tile.z)-.762:continue
    # Ashlar is behind the door surround. Carry it right up to the
    # jambs so there are no unfinished white rectangles on the slope.
    d.box(tile+up*y,Vector3(right-left-.012,.314,.11),d.plaster,yaw,Color("948575").darkened(((k+7*c)%5)*.021))
  d.box(mid+up*course+front*.106,Vector3(length,.083,.167),d.trim,yaw)
 else:
  d.box(plinth+front*.072-up*.215,Vector3(length,.982,.097),d.plaster,yaw,Color("897c6c"))
 d.box(eave+front*.088-up*.091,Vector3(length+.091,.183,.222),d.metal,yaw)
 d.box(eave+front*.079+up*.028,Vector3(length+.133,.059,.276),d.trim,yaw)
 var down=mid+axis*(length*.5-.169)+front*.197
 var low=d.height(down.x,down.z)+.263
 d.box(down+up*(low+high)*.5,Vector3(.099,maxf(.1,high-low),.105),d.metal,yaw)
 for h in [.46,1.98]:
  if high>low+h:d.box(down+up*(low+h),Vector3(.131,.057,.142),d.trim,yaw)
 d.box(down+up*(low-.083)+front*.066,Vector3(.112,.238,.126),d.metal,yaw,Color.WHITE,-.59*signf(front.dot(Vector3(sin(yaw),0.,cos(yaw)))))
 for j in count:
  var at=mid+axis*((j+.5)*pitch-length*.5)
  if key=="osm-1034601496" and i==4 and j==count-1:at-=axis*.594
  var entry_point=at+front*.368
  var grade=d.height(entry_point.x,entry_point.z)
  for s in [-1,1]:
   var edge=entry_point+axis*s*minf(.558,pitch*.321)
   grade=maxf(grade,d.height(edge.x,edge.z))
  if key=="osm-1034601496":
   for sign_x in [-1,0,1]:
    var toe=entry_point+axis*sign_x*.69+front*.329
    grade=maxf(grade,d.height(toe.x,toe.z)+.074)
  var open_height=minf(2.27 if garage else 2.101,high-grade-.241)
  if open_height<1.6:continue
  if garage or (i==exposed[0] and j==0):
   var width=minf(pitch-.334,2.77 if garage else 1.152)
   var p=at+up*(grade+open_height*.5)
   if not d.entrance_points.has(key):d.entrance_points[key]=[]
   d.entrance_points[key].append([p,front,axis,open_height])
   var local_ground=d.height(at.x,at.z)
   var reveal=maxf(.133,grade-local_ground+.193)
   d.box(at+up*(grade-reveal*.5)+front*.291,Vector3(width+.256,reveal,.631),d.plaster,yaw,Color("82786c"))
   d.box(at+up*(grade+.038)+front*.439,Vector3(width+.277,.097,.408),d.trim,yaw)
   d.box(p+up*(open_height*.5+.147)+front*.173,Vector3(width+.36,.149,.438),d.metal,yaw)
   d.box(p+up*(open_height*.5+.233)+front*.173,Vector3(width+.409,.044,.46),d.trim,yaw)
   d.box(p+front*.161,Vector3(width+.165,open_height+.181,.162),d.metal,yaw)
   d.box(p+front*.251,Vector3(width,open_height,.061),d.plaster,yaw,tone)
   if garage:
    for k in range(1,7):
     d.box(p+front*.286+up*open_height*(k/7.-.5),Vector3(width,.015,.029),d.metal,yaw)
    for s in [-1,1]:
     d.box(p+axis*width*.222*s+front*.296+up*.632,Vector3(width*.267,.314,.055),d.trim,yaw)
     d.box(p+axis*width*.222*s+front*.329+up*.632,Vector3(width*.241,.243,.023),d.panes[0],yaw)
   else:
    for k in 6:
     d.box(p+axis*width*(k-2.5)/6.+front*.289,Vector3(.019,open_height,.028),d.plaster,yaw,tone.darkened(.21))
   if not garage:
    d.box(p+up*.461+front*.316,Vector3(width*.701,.59,.071),d.metal,yaw)
    d.box(p+up*.461+front*.364,Vector3(width*.59,.468,.047),d.panes[absi(hash(key))%2],yaw)
    d.box(p+up*.461+front*.403,Vector3(.043,.484,.038),d.metal,yaw)
    d.box(p-up*.864+front*.338,Vector3(width*.869,.133,.067),d.metal,yaw)
    for h in [-.713,.728]:
     d.box(p-axis*(width*.443)+up*h+front*.354,Vector3(.097,.112,.09),d.metal,yaw)
   d.box(p+axis*(0. if garage else .34)+front*.351-up*.084,Vector3(.179,.042,.118),d.metal,yaw)
   d.box(at+up*(grade+.024)+front*.196,Vector3(width+.214,.092,.441),d.trim,yaw)
  else:
   var center=at+up*(sill_y+sash_h*.5)
   var w=minf(pitch-.46,1.681)
   if w<.45:continue
   var variant=absi(hash(key))%3
   d.box(center+front*.159,Vector3(w+.13,sash_h+.142,.208),d.trim,yaw)
   d.box(center+front*.268,Vector3(w,sash_h,.099),d.plaster,yaw,tone)
   d.box(center+front*.341,Vector3(w-.149,sash_h-.149,.064),d.panes[int((j+i)%7==0)],yaw)
   var panels=2 if variant==0 else 3
   for k in range(1,panels):
    d.box(center+front*.396+axis*w*(k/float(panels)-.5),Vector3(.051,sash_h-.108,.064),d.metal,yaw)
   if variant==1:d.box(center+front*.392+up*sash_h*.157,Vector3(w-.073,.059,.068),d.metal,yaw)
   if variant==2:
    for s in [-1,1]:
     d.box(center+front*.268+axis*s*(w*.5+.176),Vector3(.239,sash_h+.038,.106),d.plaster,yaw,tone)
     for t in 8:d.box(center+front*.337+axis*s*(w*.5+.178)+up*(t-3.5)*sash_h*.117,Vector3(.203,.032,.054),d.metal,yaw)
   d.box(center+front*.291-up*(sash_h*.5+.072),Vector3(w+.264,.119,.473),d.metal,yaw)
   d.box(center+front*.311+up*(sash_h*.5+.127),Vector3(w+.215,.086,.374),d.trim,yaw)
