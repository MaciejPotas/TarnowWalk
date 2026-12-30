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

# Small detached service buildings. Keep fittings on level eaves only.
static func gutter(d,a,b,y,ring):
 var span=a.distance_to(b)
 if span<3.:return
 var axis=Vector3(b.x-a.x,0.,b.y-a.y).normalized()
 var yaw=atan2(-axis.z,axis.x)
 var out=Vector3(axis.z,0.,-axis.x)
 var mid=Vector3((a.x+b.x)*.5,y,(a.y+b.y)*.5)
 if Geometry2D.is_point_in_polygon((a+b)*.5+Vector2(out.x,out.z)*.2,ring):out=-out
 var trough=mid+out*.197-Vector3.UP*.061
 d.box(mid+out*.064-Vector3.UP*.07,Vector3(span,.18,.16),d.plaster,yaw,Color("665347"))
 d.box(trough,Vector3(span,.101,.139),d.metal,yaw)
 d.box(trough+out*.061+Vector3.UP*.056,Vector3(span,.029,.045),d.trim,yaw)
 for i in (2 if span>14. else 1):
  var end=trough+axis*(span*.5-.34)*(1. if i==0 else -1.)
  var h=end.y-d.height(end.x,end.z)-.145
  if h<1.6:continue
  d.box(end-Vector3.UP*h*.5,Vector3(.099,h,.099),d.metal,yaw)
  for drop in [.104,h*.48,h-.145]:
   d.box(end-Vector3.UP*drop-out*.054,Vector3(.132,.066,.247),d.metal,yaw)
  d.box(end-Vector3.UP*h+out*.049,Vector3(.108,.116,.218),d.metal,yaw)

static func cap(d,a,b,y,key):
 var span=a.distance_to(b)
 if span<2.:return
 var axis=Vector3(b.x-a.x,0.,b.y-a.y).normalized()
 var yaw=atan2(-axis.z,axis.x)
 var mid=Vector3((a.x+b.x)*.5,y,(a.y+b.y)*.5)
 d.box(mid,Vector3(span,.115,.22),d.plaster,yaw,Color("814a39"))
 # Approximate masonry flues are embedded below the two roof planes.
 if key in ["twSZ45","twPR4"]:return
 var flue=mid+axis*span*(.238 if key in ["twPR2","twSZ46"] else -.21)
 d.box(flue+Vector3.UP*.16,Vector3(.53,1.22,.444),d.plaster,yaw,Color("965c47"))
 d.box(flue+Vector3.UP*.792,Vector3(.658,.108,.564),d.trim,yaw)
 for s in [-1,1]:
  d.box(flue+Vector3.UP*.921+axis*.119*s,Vector3(.161,.157,.161),d.metal,yaw)

# Estimated joinery of the rear wings. Follow the generated bay and ground
# heights. Use the existing material batches and keep all collision planes.
static func joinery(d,key,p,axis,front,w,h,yaw,entry,level,bay):
 var up=Vector3.UP
 var variant=absi(hash(key))%4
 var wood=[Color("38514c"),Color("654233"),Color("4b5864"),Color("673c36")][variant]
 if not entry:
  if w<.77:return
  # Painted drip cap and a stone lintel with two end blocks.
  d.box(p+up*(h*.5+.108)+front*.173,Vector3(w+.377,.112,.233),d.trim,yaw)
  d.box(p-up*(h*.5+.048)+front*.264,Vector3(w+.241,.04,.341),d.metal,yaw)
  for s in [-1,1]:
   d.box(p+axis*s*(w*.5-.026)+front*.25,Vector3(.069,h+.045,.051),d.plaster,yaw,wood)
   if variant in [1,3]:
    d.box(p+up*(h*.5+.128)+axis*s*(w*.5+.045)+front*.208,Vector3(.142,.194,.182),d.trim,yaw)
  if level==0 and (variant+bay)%3==0:
   for bar in 5:
    d.box(p+axis*(bar-2)*w*.172+front*.309,Vector3(.025,h,.028),d.metal,yaw)
   for s in [-1,1]:
    d.box(p+up*s*h*.272+front*.309,Vector3(w,.036,.043),d.metal,yaw)
  return
 var bottom=p-up*h*.5
 var head=bottom+up*h
 var leaf=h*.713
 d.box(bottom+up*leaf*.5+front*.274,Vector3(w,leaf,.063),d.plaster,yaw,wood)
 for s in [-1,1]:
  var side=bottom+axis*s*w*.248
  for panel in 2:
   var mid=side+up*leaf*(.252+.487*panel)
   d.box(mid+front*.323,Vector3(w*.398,leaf*.407,.047),d.plaster,yaw,wood.lightened(.18))
   d.box(mid+front*.351,Vector3(w*.329,leaf*.35,.028),d.plaster,yaw,wood.darkened(.115))
  d.box(side-axis*s*w*.189+up*.991+front*.405,Vector3(.036,.265,.074),d.metal,yaw)
  d.box(head-up*.29+axis*s*(w*.5+.08-w*.248)+front*.211,Vector3(.123,.689,.215),d.trim,yaw)
 d.box(bottom+up*leaf+front*.306,Vector3(w+.087,.083,.101),d.plaster,yaw,wood)
 for i in [-1,0,1]:
  d.box(head-up*(h-leaf)*.5+axis*w*.239*i+front*.284,Vector3(.042,h-leaf,.049),d.plaster,yaw,wood)
 d.box(head+up*.121+front*.232,Vector3(w+.497,.162,.371),d.trim,yaw)
 d.box(head+up*.233+front*.276,Vector3(w+.553,.061,.478),d.metal,yaw)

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

# Rear courts only. The survey constrains the street line and the bay
# width, but the individual door leaves are estimates. All fittings are
# behind the sill lip and retain the original solid wall.
static func garage_leaf(d,p,axis,front,yaw,width,h,paint,style):
 var up=Vector3.UP
 var low=p-up*(h*.5)
 var metal=d.metal
 d.box(p+front*.251,Vector3(width,h,.061),d.plaster,yaw,paint)
 d.box(low+up*.061+front*.299,Vector3(width-.025,.106,.049),metal,yaw)
 if style==1:
  # Framed steel leaves with narrow vertical ribs and an overlap strip.
  d.box(p+front*.308,Vector3(.058,h,.071),metal,yaw)
  for s in [-1,1]:
   for rib in range(1,8):
    d.box(p+axis*s*width*rib/16.+front*.289,Vector3(.032,h-.241,.032),d.plaster,yaw,paint.lightened(.064))
   for height in [-.344,.344]:
    d.box(p+axis*s*(width*.5-.124)+up*h*height+front*.331,Vector3(.231,.075,.061),metal,yaw)
   d.box(p+axis*s*(width*.5-.061)+front*.289,Vector3(.104,h,.078),d.plaster,yaw,paint.darkened(.16))
 else:
  # Keep the glazed strip between the two panel joints.
  var panels=6 if style==0 else 8
  for k in range(1,panels):
   var seam=low+up*(h*k/float(panels))
   d.box(seam+front*.29,Vector3(width,.015,.029),metal,yaw)
   d.box(seam+front*.287+up*.019,Vector3(width,.016,.026),d.plaster,yaw,paint.lightened(.13))
  if style==0:
   var center=low+up*h*.75
   for s in [-1,1]:
    var window=center+axis*width*.222*s
    d.box(window+front*.307,Vector3(width*.267,h*.129,.058),d.trim,yaw)
    d.box(window+front*.34,Vector3(width*.241,h*.102,.023),d.panes[0],yaw)
  else:
   for s in [-1,1]:
    for k in 4:
     d.box(low+up*(.178+k*.043)+axis*s*width*.32+front*.321,Vector3(.347,.023,.052),metal,yaw)
 var latch=p+axis*(.103 if style==1 else 0.)-up*.084
 d.box(latch+front*.362,Vector3(.139,.177,.034),metal,yaw)
 d.box(latch+front*.403,Vector3(.168,.033,.062),d.trim,yaw)
 d.box(latch+front*.391-up*.046,Vector3(.026,.034,.03),d.trim,yaw)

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
   if garage:
    var index=absi(hash(key+"_"+str(i)))%7
    var style=[0,2,0,1,1,2,1][(j+index)%7]
    var paint=tone.lerp(Color("989488"),[.04,.26,.12,.08,.19][(j*3+index)%5])
    if (j+index)%6==3:paint=tone.darkened(.28)
    garage_leaf(d,p,axis,front,yaw,width,open_height,paint,style)
   else:
    d.box(p+front*.251,Vector3(width,open_height,.061),d.plaster,yaw,tone)
    for k in 6:
     d.box(p+axis*width*(k-2.5)/6.+front*.289,Vector3(.019,open_height,.028),d.plaster,yaw,tone.darkened(.21))
   if not garage:
    d.box(p+up*.461+front*.316,Vector3(width*.701,.59,.071),d.metal,yaw)
    d.box(p+up*.461+front*.364,Vector3(width*.59,.468,.047),d.panes[absi(hash(key))%2],yaw)
    d.box(p+up*.461+front*.403,Vector3(.043,.484,.038),d.metal,yaw)
    d.box(p-up*.864+front*.338,Vector3(width*.869,.133,.067),d.metal,yaw)
    for h in [-.713,.728]:
     d.box(p-axis*(width*.443)+up*h+front*.354,Vector3(.097,.112,.09),d.metal,yaw)
   if not garage:d.box(p+axis*.34+front*.351-up*.084,Vector3(.179,.042,.118),d.metal,yaw)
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
