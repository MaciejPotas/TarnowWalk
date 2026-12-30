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
 var cornice=d.material("b9a789",.82)
 var stone=d.material("796c60",.84)
 var inner=d.material("c4bcb0",.91)
 for side in [-1,1]:
  var loc=mid+across*1.119*side+Vector3.UP*10.343
  var size=Vector3(.191,4.84,length-.014)
  d.box(loc,size,inner,yaw)
  d.barrier(loc,size).rotation.y=yaw
  d.box(loc-Vector3.UP*.989,Vector3(.214,1.598,length),stone,yaw)
  d.box(loc+Vector3.UP*1.79,Vector3(.292,.108,length),cornice,yaw)
  for i in 5:
   d.box(loc+axis*(i-2)*3.864,Vector3(.271,4.811,.214),d.trim,yaw)
 var roof=mid+Vector3.UP*(CEILING+.15)
 var cap=Vector3(2.184,.312,length)
 d.box(roof,cap,d.trim,yaw)
 d.barrier(roof,cap).rotation.y=yaw
 for i in 3:
  var lamp=mid+axis*(i-1)*5.226+Vector3.UP*12.486
  d.box(lamp,Vector3(.429,.418,.429),d.metal,yaw)
  d.box(lamp-Vector3.UP*.182,Vector3(.332,.095,.33),d.lit,yaw)
  var light=OmniLight3D.new()
  d.add_child(light)
  light.position=lamp-Vector3.UP*.32
  light.light_color=Color("ffcd92")
  light.light_energy=.94
  light.omni_range=5.81
  light.distance_fade_enabled=true
  light.distance_fade_begin=28.
  light.distance_fade_length=12.
 for side in [-1,1]:
  var p=NORTH if side==-1 else SOUTH
  var front=axis*side
  var y=d.height(p.x,p.z)
  var size=Vector3(2.283,CEILING-y+.176,.297)
  for sign_x in [-1,1]:
   var jamb=p+across*sign_x*1.123+front*.067
   d.box(jamb+Vector3.UP*(CEILING+y-.156)*.5,Vector3(.231,size.y,.261),cornice,yaw)
   for j in 8:
    d.box(jamb+Vector3.UP*(y+.156+.355*j)+front*.086,Vector3(.226,.337,.163),d.trim,yaw)
   d.box(jamb+Vector3.UP*(CEILING-.178),Vector3(.354,.19,.484),d.trim,yaw)
  d.box(p+Vector3.UP*(CEILING+.216)+front*.116,Vector3(2.612,.414,.216),stone,yaw)
  d.box(p+Vector3.UP*(CEILING+.447)+front*.112,Vector3(2.895,.11,.44),d.trim,yaw)
  var l=Label3D.new()
  l.text="BASZTOWA"
  l.font_size=62
  l.modulate=Color("eee3cf")
  l.pixel_size=.0047
  l.position=p+Vector3.UP*(CEILING+.204)+front*.236
  l.rotation.y=yaw+(PI if side==-1 else 0.)
  l.visibility_range_end=48.
  d.add_child(l)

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
