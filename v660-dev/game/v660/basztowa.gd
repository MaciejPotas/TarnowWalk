extends RefCounted

# Kapitulna 8. OSM 913956783 (building_passage) between 913967054
# and stairs 913956784. Keep existing graded walking surface and roof.
const NORTH=Vector3(220.313,0.,-194.018)
const SOUTH=Vector3(221.764,0.,-177.682)
const WIDTH=2.06
const CEILING=12.712
static func build(d):
 # The old horizon tile has a second non-colliding skin at both mouths.
 # Trim only the original vertical panels replaced in edge(), keeping roofs.
 var tile=preload("res://v660/bastion.gd")
 tile.open_square(d.get_parent(),[[218.18,-193.77],[221.49,-194.12],[221.49,-194.34],[218.18,-194.01]])
 tile.open_square(d.get_parent(),[[220.61,-177.48],[227.35,-178.41],[227.35,-178.65],[220.61,-177.72]])
 var axis=(SOUTH-NORTH).normalized()
 var across=Vector3(axis.z,0.,-axis.x)
 var yaw=atan2(axis.x,axis.z)
 var mid=(SOUTH+NORTH)*.5
 var length=NORTH.distance_to(SOUTH)
 var frame=Transform3D(Basis(Vector3.UP,yaw),NORTH)
 var brick=ShaderMaterial.new()
 brick.shader=preload("res://v660/masonry.gdshader")
 brick.set_shader_parameter("powder",d.a.detail.fields.powder)
 var lime=d.material("dbcdb5",.92)
 for side in [-1,1]:
  var loc=mid+across*1.119*side+Vector3.UP*10.343
  var size=Vector3(.191,4.84,length-.014)
  d.box(loc,size,brick,yaw)
  # Continue the reveal to the north face beyond the survey endpoint.
  d.box(loc-axis*(length*.5+.092),Vector3(.191,4.84,.216),brick,yaw)
  for end in [-1,1]:
   var jamb=frame*Vector3(1.116*side,10.474,-.14 if end<0 else length+.048)
   d.box(jamb,Vector3(.223,5.24,.375),lime,yaw)
   d.box(jamb+Vector3.UP*2.235,Vector3(.245,.78,.399),lime,yaw)
  d.box(frame*Vector3(side*1.043,10.562,1.622),Vector3(.074,4.458,3.239),lime,yaw)
  d.barrier(loc,size).rotation.y=yaw
 var roof=mid+Vector3.UP*(CEILING+.15)
 var cap=Vector3(2.184,.312,length)
 d.box(roof,cap,lime,yaw)
 d.barrier(roof,cap).rotation.y=yaw
 # Circular segments with a shallow rise. The measured cap and all four
 # split collision planes remain continuous above the passage.
 var arch=SurfaceTool.new()
 arch.begin(Mesh.PRIMITIVE_TRIANGLES)
 var depths=[-.15,4.11,8.2,12.29,length+.07]
 for z in depths:
  for i in 24:
   var a=Vector3((i-12)*.086,0.,z-.157)
   var b=a+Vector3.RIGHT*.086
   a.y=10.14+sqrt(2.47*2.47-a.x*a.x)
   b.y=10.14+sqrt(2.47*2.47-b.x*b.x)
   var top=13.096 if z<1. or z>16. else 12.797
   var c=Vector3(a.x,top,a.z)
   var e=Vector3(b.x,top,b.z)
   var dz=Vector3.BACK*.314
   for v in [a,b,c,b,e,c,a+dz,c+dz,b+dz,b+dz,c+dz,e+dz,a,a+dz,b,b,a+dz,b+dz]:
    if z<1.:v.z-=.014*v.x
    if z>16.:v.z-=.049*v.x
    arch.add_vertex(frame*v)
 arch.generate_normals()
 var ribs=MeshInstance3D.new()
 ribs.name="Basztowa_Arches"
 ribs.mesh=arch.commit()
 ribs.material_override=d.material("c2ae91",.89)
 d.add_child(ribs)
 var iron=d.material("2e2c29",.59,.48)
 var steel=d.material("b2aea2",.57,.31)
 var oak=d.material("4c382d",.81)
 # Recesses seen from Kapitulna. Distances along the walls are estimates.
 for item in [[-1.,10.56,.60,1.14,.91],[-1.,7.43,.68,1.26,1.07],[-1.,3.8,.82,2.38,0.],[1.,8.42,.97,2.53,0.]]:
  var s=item[0]
  var w=item[2]
  var h=item[3]
  var p=frame*Vector3(1.02*s,0.,item[1])
  p.y=d.height(p.x,p.z)+item[4]+h*.5
  var n=-s*across
  d.box(p,Vector3(.028,h+.097,w+.096),iron,yaw)
  if item[1]==10.56:
   d.box(p+n*.02,Vector3(.024,h,w),steel,yaw)
   d.box(p+n*.043-axis*.23,Vector3(.035,.044,.116),iron,yaw)
   for y in [-.42,.42]:
    d.box(p+n*.025+axis*.293+Vector3.UP*y,Vector3(.03,.073,.023),iron,yaw)
  elif item[1]==7.43:
   d.box(p+n*.017,Vector3(.014,h-.08,w-.061),d.panes[0],yaw)
   d.box(p+n*.032,Vector3(.032,h,.034),iron,yaw)
   d.box(p+n*.032+Vector3.UP*.326,Vector3(.032,.035,w),iron,yaw)
   d.box(p+n*.026-Vector3.UP*(h*.5+.047),Vector3(.073,.065,w+.164),lime,yaw)
  else:
   d.box(p+n*.016,Vector3(.018,h-.12,w-.111),oak,yaw)
   for y in [-.64,.18,.91]:
    d.box(p+n*.028+Vector3.UP*y,Vector3(.017,.609 if y<.6 else .39,w-.24),iron,yaw)
   d.box(p+n*.048+axis*(w*.5-.12)-Vector3.UP*.16,Vector3(.048,.038,.147),steel,yaw)
 var glass=d.material("fff4db",.32)
 glass.emission_enabled=true
 glass.emission=Color("ffde9e")
 glass.emission_energy_multiplier=1.44
 var lamp=mid+Vector3.UP*12.018
 d.box(lamp+Vector3.UP*.448,Vector3(.026,.334,.026),iron,yaw)
 d.box(lamp+Vector3.UP*.584,Vector3(.114,.049,.114),iron,yaw)
 d.box(lamp+Vector3.UP*.27,Vector3(.361,.057,.361),iron,yaw)
 d.box(lamp-Vector3.UP*.166,Vector3(.224,.049,.224),iron,yaw)
 d.box(lamp-Vector3.UP*.221,Vector3(.044,.094,.044),iron,yaw)
 for i in 16:
  var w=.175+.008*i
  d.box(lamp+Vector3.UP*(i*.024-.125),Vector3(w,.025,w),glass,yaw)
 for i in 4:
  var rot=yaw+i*PI*.5+PI*.25
  d.box(lamp+Basis(Vector3.UP,rot)*Vector3(.173,.054,0.),Vector3(.029,.416,.029),iron,rot,Color.WHITE,0.,-.214)
 for i in [0,1]:
  d.box(lamp+Vector3.UP*.248,Vector3(.364,.036,.03),iron,yaw+i*PI*.5)
 var light=OmniLight3D.new()
 d.add_child(light)
 light.position=lamp-Vector3.UP*.31
 light.light_color=Color("ffdfa9")
 light.light_energy=1.12
 light.omni_range=6.4
 light.distance_fade_enabled=true
 light.distance_fade_begin=28.
 light.distance_fade_length=12.
 print("TW_K8_RIBS ",JSON.stringify([depths,ribs.mesh.get_faces().size(),lamp.y]))

# Split the actual wall plane on the edge, including the second segment of
# the stepped northern return. No collision or plinth across the opening.
static func edge(d,u,v,lo,hi,normal,yaw,index,color):
 var side=1 if index>9 else -1
 var target=SOUTH if side>0 else NORTH
 var diff=v-u
 var axis=diff.normalized()
 var center=(target-u).dot(axis)
 var length=diff.length()
 var left=clampf(center-WIDTH*.5,0.,length)
 var right=clampf(center+WIDTH*.5,0.,length)
 for slice in [[0.,left,lo],[right,length,lo],[left,right,CEILING]]:
  var width=slice[1]-slice[0]
  if width<.016:continue
  var size=Vector3(width,hi-slice[2],.109)
  var pos=u+axis*(slice[0]+width*.5)+Vector3.UP*(hi+slice[2])*.5
  d.box(pos+normal*.016,size,d.plaster,yaw,color)
  var wall=d.barrier(pos,size)
  wall.rotation.y=yaw
  wall.set_meta("portal_edge",index)
  wall.set_meta("address","OldTownEast/Lot_E0B4")
  wall.name="Basztowa_"+str(index)+("_lintel" if slice[2]==CEILING else "_jamb")
  if slice[2]==lo:
   var base=d.height(pos.x,pos.z)
   d.box(Vector3(pos.x,base+.14,pos.z)+normal*.067,Vector3(width,.638,.16),d.plaster,yaw,color.darkened(.38))
   if width>3.1:
    var win=Vector3(pos.x,base+1.691,pos.z)
    d.box(win+normal*.124,Vector3(1.48,2.104,.181),d.trim,yaw)
    d.box(win+normal*.22,Vector3(1.27,1.896,.091),d.panes[int(side>0)],yaw)
    d.box(win+normal*.27,Vector3(.067,1.89,.063),d.metal,yaw)
    d.box(win+normal*.27+Vector3.UP*.425,Vector3(1.27,.065,.063),d.metal,yaw)
 var mid=(u+v)*.5
 d.box(mid+Vector3.UP*(hi-.186)+normal*.128,Vector3(length,.246,.276),d.trim,yaw)
 var bays=maxi(1,roundi(length/2.95))
 for floor_idx in 2:
  var y=lerpf(CEILING+.61,hi-.38,(floor_idx+.5)*.5)
  for j in bays:
   var pos=u+axis*(j+.5)*length/bays+Vector3.UP*y
   var w=minf(1.261,length/bays*.67)
   d.box(pos+normal*.125,Vector3(w+.24,2.19,.176),d.trim,yaw)
   d.box(pos+normal*.215,Vector3(w,1.957,.079),d.panes[int((index+j+floor_idx)%4==0)],yaw)
   d.box(pos+normal*.25,Vector3(.068,1.958,.06),d.metal,yaw)
   d.box(pos+normal*.25+Vector3.UP*.466,Vector3(w,.07,.07),d.metal,yaw)
   d.box(pos+normal*.243-Vector3.UP*1.127,Vector3(w+.336,.143,.286),d.trim,yaw)
