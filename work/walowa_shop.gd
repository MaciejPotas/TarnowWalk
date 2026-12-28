extends "res://k63/stonework.gd"
# Local coordinates of the seven surviving windows, measured in the base
# pack. The old photographic surface stepped up to 1.30 m into these bays.
const HOTEL=Transform3D(Basis(Vector3(-.923077,0,.384615),Vector3.UP,Vector3(.384615,0,.923077)),Vector3(25.142,0,-30.016))
const BAYS=[
 [1.353,3.086,2.509,5.524,.176],[4.428,5.534,2.362,5.996,.0],
 [7.176,9.245,2.430,5.538,.199],[10.895,12.676,2.302,5.965,.0],
 [15.308,17.016,2.513,5.874,.832],[18.566,20.612,2.502,5.810,.985],
 [22.039,23.771,2.505,5.603,.496]]
const PLASTER=Color(.49,.62,.635)
const TRIM=Color(.673,.712,.704)
const BRICK=Color(.239,.222,.202)
const TEAL=Color(.088,.168,.17)
var steps:StaticBody3D
var removed_apron=0
var hotel:MeshInstance3D
var saved:Material
var side_saved:Material
var attic_saved:Material
var ashlar_saved:Material
var old_shell:ArrayMesh
var open_shell:ArrayMesh
var masked:StandardMaterial3D

func front(x):
 return .042+.019*x

func rect(a,b,low,high,z,tint):
 if b-a>.001 and high-low>.001:
  tile(-.5*(a+b),.5*(low+high),b-a,high-low,z-.055,z,minf(.009,(b-a)*.15),tint)

func pier(a,b):
 if b-a<.002:return
 var z=front(b)
 var tint=TRIM if b<=15.31 else PLASTER
 rect(a,b,.80,7.084,z,tint)
 var plinth=2.27 if b<14. else 2.118
 for i in 4:
  var y=plinth-.354*(i+1)
  rect(a,b,y,y+.354,z+.041,BRICK*(.9+.105*cos(a*3.+i)))
 rect(a,b,plinth,plinth+.086,z+.073,TRIM*.62)
 for x in [a+.069,b-.069]:
  if b-a>.28:
   rect(x-.057,x+.057,plinth+.086,6.83,z+.044,tint*1.065)

func bay(row,index):
 var a=row[0]
 var b=row[1]
 var entry=index in [1,3,5]
 # The bottom of the glass is above the door kick plate. Bring the
 # threshold down to the sloping pavement, about 0.6 m lower.
 var low=1.54+(.0165*row[0]) if entry else row[2]
 if index==1:low=1.997
 var top=row[3]
 var rise=row[4]
 var face=front(b)
 var inner=-.211 if index not in [1,3] else -.286
 var crown=top-.057
 var spring=crown-rise
 var tint=TRIM if index<=3 else PLASTER
 var x=.5*(a+b)
 if index==5:
  # Flush, paired painted kick panels in front of the former stone sill.
  # The top rail wraps around its leading edge, not the glass above it.
  var d=.202
  tile(-x,low-.054,b-a,.122,-.251,face+.149,.011,STONE)
  tile(-x,(low+2.572)*.5,b-a-.041,2.572-low,inner,d,.015,TEAL)
  tile(-x,2.558,b-a-.015,.067,inner-.02,d+.042,.011,OAK)
  for sign_x in [-1.,1.]:
   var centre=x+sign_x*.493
   rect(centre-.408,centre+.408,low+.087,2.46,d+.023,OAK)
   rect(centre-.358,centre+.358,low+.137,2.41,d+.041,TEAL)
   rect(centre-.352,centre+.352,low+.119,low+.149,d+.052,BRASS)
   var latch=x+sign_x*.089
   for y in [2.713,3.124]:tile(-latch,y,.039,.037,inner,inner+.205,.004,BRASS)
   rect(latch-.016,latch+.016,2.695,3.143,inner+.222,BRASS)
  rect(x-.037,x+.037,low+.014,2.566,d+.054,OAK)
  rect(x-.036,x+.036,2.566,spring,inner+.099,OAK)
 elif entry:
  var leaf=.5*(a+b)
  rect(a,b,low-.03,row[2]+.074,inner+.039,TEAL)
  for side in [-1.,1.]:
   var mid=leaf+side*(b-a)*.236
   var w=(b-a)*.19
   rect(mid-w,mid+w,low+.09,row[2]-.069,inner+.064,OAK)
   rect(mid-w+.04,mid+w-.04,low+.13,row[2]-.109,inner+.087,TEAL)
  tile(-x,low-.065,b-a-.01,.133,inner-.02,face+.063,.014,STONE)
  rect(x-.037,x+.037,low+.01,spring,inner+.105,OAK)
  for side in [-1.,1.]:
   rect(x+side*.079-.02,x+side*.079+.02,low+.935,low+1.395,inner+.163,BRASS)
 rect(a,b,.8,low-.083,face,BRICK)
 rect(a-.027,b+.027,low-.083,low+.014,face+.081,TRIM*.77)
 # The four sides of each reveal return to the original glass and frame.
 for side in [a,b]:
  var sign_x=-1. if side==a else 1.
  var edge=-side
  quad(Vector3(edge,low,inner),Vector3(edge,low,face),Vector3(edge,spring,face),Vector3(edge,spring,inner),tint*.76)
  tile(-side, .5*(low+spring),.085,spring-low,inner,face+.016,.014,tint*.88)
  tile(-side-sign_x*.047,.5*(low+spring),.062,spring-low,face,face+.052,.012,TRIM)
 quad(Vector3(-b,low,face),Vector3(-b,low,inner),Vector3(-a,low,inner),Vector3(-a,low,face),TRIM)
 var count=24 if rise>.01 else 1
 for j in count:
  var u=PI*j/count
  var v=PI*(j+1)/count
  var p=Vector3(-x-.5*(b-a)*cos(u),spring+rise*sin(u),face)
  var q=Vector3(-x-.5*(b-a)*cos(v),spring+rise*sin(v),face)
  quad(p,q,Vector3(q.x,7.086,face),Vector3(p.x,7.086,face),tint)
  var back=Vector3(0,0,inner-face)
  quad(p,p+back,q+back,q,tint*.61)
  var bead=Vector3(0,0,.036)
  quad(p+bead,q+bead,q+bead+Vector3.UP*.083,p+bead+Vector3.UP*.083,TRIM*.89)
 # Bronze weather strips give the window a dark soffit and a catchlight.
 for side in [a+.045,b-.045]:
  rect(side-.034,side+.034,low,spring,inner+.06,OAK)
 if index>=4:
  rect(a,b,spring-.057,spring+.034,inner+.053,TEAL)
  rect(x-.033,x+.033,low,spring,inner+.046,OAK)
  rect(a,b,low+.322,low+.341,inner+.057,BRASS)
  if index==5:
   rect(a,b,spring-.182,spring-.131,inner+.097,BRASS)
 # Narrow pier returns close steps between non-coplanar bays.
 for side in [a,b]:
  tile(-side,(7.08+spring)*.5,.034,7.08-spring,-.01,face+.016,.006,tint)

func signboard(x,y,w,h,src):
 var d=front(x)+.194
 var positions=[Vector3(-x-w*.5,y-h*.5,d),Vector3(-x+w*.5,y-h*.5,d),Vector3(-x+w*.5,y+h*.5,d),Vector3(-x-w*.5,y+h*.5,d)]
 var coords=[Vector2(src.z,src.w),Vector2(src.x,src.w),Vector2(src.x,src.y),Vector2(src.z,src.y)]
 for i in [0,1,2,0,2,3]:
  batch.set_normal(HOTEL.basis.z)
  batch.set_uv(coords[i]/Vector2(2048,460))
  batch.add_vertex(HOTEL*positions[i])

# The first four shop windows also sit behind two solid wall triangles.
# Recess the base of that quad to just inside the cornice. All six indices
# belong exclusively to these two faces. Preserve the upper UV scale,
# mesh coordinate frame, other 40 surfaces and separately authored collision.
func open_bays():
 old_shell=hotel.mesh
 var arrays=old_shell.surface_get_arrays(0)
 var v=arrays[Mesh.ARRAY_VERTEX]
 var uv=arrays[Mesh.ARRAY_TEX_UV]
 var ids=arrays[Mesh.ARRAY_INDEX]
 var local=HOTEL.affine_inverse()*hotel.global_transform
 for k in [428,429,432]:
  if k>=v.size() or ids.count(k)!=1:return false
  var q=local*v[k]
  var right=k!=429
  var start=Vector3(-15.32,1.220,.238) if right else Vector3(0.,.863,-.046)
  if q.distance_to(start)>.03:return false
  uv[k].y-=(6.989-q.y)*.5
  q.y=6.989
  v[k]=local.affine_inverse()*q
 # The middle arch still contains a separate strip of plaster across
 # the opening at shin height. It is split into three adjacent quads.
 var keep=PackedInt32Array()
 for j in range(0,ids.size(),3):
  var cut=true
  for k in range(j,j+3):
   var q=local*v[ids[k]]
   if -q.x<18.53 or -q.x>20.65 or q.y>2.47 or q.y<1.28 or q.z<.29 or q.z>.35:
    cut=false
    break
  if cut:removed_apron+=1
  else:keep.append_array(ids.slice(j,j+3))
 if removed_apron!=6:return false
 arrays[Mesh.ARRAY_INDEX]=keep
 arrays[Mesh.ARRAY_VERTEX]=v
 arrays[Mesh.ARRAY_TEX_UV]=uv
 open_shell=ArrayMesh.new()
 for i in old_shell.get_surface_count():
  open_shell.add_surface_from_arrays(old_shell.surface_get_primitive_type(i),arrays if i==0 else old_shell.surface_get_arrays(i))
  open_shell.surface_set_material(i,old_shell.surface_get_material(i))
  open_shell.surface_set_name(i,old_shell.surface_get_name(i))
 return true

func setup(world,room=null):
 if detail:return
 hotel=world.get_node("Walowa/Retained hotel wings")
 if hotel.mesh.surface_get_material(20).resource_name!="hotel_ground" or hotel.mesh.surface_get_material(21).resource_name!="hotel_side":
  push_error("Unexpected W1 frontage, preserving original")
  return
 if not open_bays():
  push_error("Unsupported W1 wall topology")
  return
 if room:fit_rooms(room)
 masked=StandardMaterial3D.new()
 masked.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 masked.albedo_color=Color.TRANSPARENT
 basis=HOTEL
 var mesh=ArrayMesh.new()
 var masonry=finish(.83,.0)
 masonry.cull_mode=BaseMaterial3D.CULL_DISABLED
 var noise=FastNoiseLite.new()
 noise.seed=715
 noise.frequency=.119
 noise.fractal_octaves=5
 var stone=noise.get_seamless_image(256,256)
 var grain=stone.get_data()
 for i in grain.size():grain[i]=202+int(grain[i]*.135)
 stone.set_data(256,256,false,Image.FORMAT_L8,grain)
 stone.convert(Image.FORMAT_RGB8)
 stone.generate_mipmaps()
 masonry.albedo_texture=ImageTexture.create_from_image(stone)
 begin(masonry)
 var left=0.
 for i in BAYS.size():
  var row=BAYS[i]
  pier(left,row[0])
  bay(row,i)
  left=row[1]
 pier(left,23.934)
 for i in 12:
  var a=i*1.995
  var z=front(a)+.11
  rect(a,a+1.995,6.842,6.94,z,TRIM)
  rect(a,a+1.995,6.957,7.103,z+.064,TRIM*1.13)
 for x in [9.785,13.432]:
  rect(x-.057,x+.057,1.56,6.835,front(x)+.089,IRON)
  for y in [2.41,4.633,6.627]:
   rect(x-.078,x+.078,y,y+.073,front(x)+.112,TEAL)
 # Additional transoms at the two rectangular entrances.
 for row in [BAYS[1],BAYS[3]]:
  var x=(row[0]+row[1])*.5
  rect(x-.034,x+.034,2.30,5.148,-.178,OAK)
  rect(row[0],row[1],5.113,5.211,-.157,OAK)
  rect(row[0],row[1],2.239,2.504,-.152,TEAL)

 hotel_threshold()
 return_wall()
 upper_windows()
 var signs=[[19.62,6.31,2.249,.664,Vector4(1632,54,1861,135)],
            [17.783,5.787,1.189,.859,Vector4(1413,118,1516,194)],
            [11.788,6.443,1.525,.683,Vector4(915,26,1041,92)],
            [4.966,6.432,1.67,.708,Vector4(4,54,179,121)]]
 for row in signs:
  tile(-row[0],row[1],row[2]+.075,row[3]+.075,front(row[0]),front(row[0])+.19,.023,TEAL)
 batch.commit(mesh)
 var lettering=finish(.52,.08)
 lettering.vertex_color_use_as_albedo=false
 lettering.albedo_texture=hotel.mesh.surface_get_material(20).albedo_texture
 lettering.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
 begin(lettering)
 for row in signs:signboard(row[0],row[1],row[2],row[3],row[4])
 batch.commit(mesh)
 var relief=finish(.84,.01)
 relief.vertex_color_use_as_albedo=false
 relief.albedo_texture=hotel.mesh.surface_get_material(19).albedo_texture
 relief.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
 relief.cull_mode=BaseMaterial3D.CULL_DISABLED
 begin(relief)
 carved_panels()
 batch.commit(mesh)
 batch=null
 detail=MeshInstance3D.new()
 detail.name="TW_Walowa_Shops"
 detail.mesh=mesh
 detail.hide()
 world.get_node("K63").add_child(detail)
 build_steps(detail)

func enable(active:bool):
 if not detail:return
 var original=hotel.get_surface_override_material(20)
 if active and original!=masked:
  saved=original
  attic_saved=hotel.get_surface_override_material(19)
  ashlar_saved=hotel.get_surface_override_material(24)
  side_saved=hotel.get_surface_override_material(21)
  hotel.mesh=open_shell
  hotel.set_surface_override_material(20,masked)
  hotel.set_surface_override_material(21,masked)
  hotel.set_surface_override_material(19,masked)
  hotel.set_surface_override_material(24,masked)
 elif not active and original==masked:
  hotel.mesh=old_shell
  hotel.set_surface_override_material(20,saved)
  hotel.set_surface_override_material(21,side_saved)
  hotel.set_surface_override_material(19,attic_saved)
  hotel.set_surface_override_material(24,ashlar_saved)
 if rooms_fit:room_node.mesh=rooms_fit if active else rooms_old
 steps.collision_layer=1 if active else 0
 detail.visible=active

# Side return on Plac Sobieskiego. Use the narrow arched lights in the
# source photograph as survey marks. Its two foreground lamps and cast
# shadow do not belong on the plaster. Local -X runs towards the square.
func arcade(x:float,sill:float,spring:float,r:float,lower:bool):
 var edge=Color(.70,.74,.72)
 var plaster=Color(.56,.64,.65)
 var pane=Color(.105,.156,.198) if lower else Color(.18,.245,.31)
 var h=spring-sill
 tile(-x,sill+h*.5,2.*r,h,.002,.013,.003,pane)
 for k in 16:
  var a=k*PI/16.
  var b=(k+1)*PI/16.
  var p=Vector3(-x+r*cos(a),spring+r*sin(a),.013)
  var q=Vector3(-x+r*cos(b),spring+r*sin(b),.013)
  var u=Vector3(-x+r*cos(a),spring,.013)
  var v=Vector3(-x+r*cos(b),spring,.013)
  quad(p,q,v,u,pane)
  var offset=Vector3(0,0,.149)
  var s=p+Vector3(cos(a),sin(a),0)*.077
  var t=q+Vector3(cos(b),sin(b),0)*.077
  quad(q,p,p+offset,q+offset,plaster*.5)
  quad(p+offset,s+offset,t+offset,q+offset,edge)
  quad(s+offset,s,t,t+offset,plaster)
  if lower:
   var hood=Vector3(0,.35,.193)
   quad(p+hood,s+hood,t+hood,q+hood,edge*.94)
   quad(p,p+hood,q+hood,q,plaster*.79)
 for d in [-1,1]:
  tile(-x+d*(r+.048),sill+h*.5,.096,h,.001,.162,.01,edge)
  tile(-x+d*(r-.019),sill+h*.5,.039,h,.008,.044,.006,OAK)
  if lower:tile(-x+d*(r+.066),spring,.205,.117,.077,.222,.019,edge)
 tile(-x,sill+h*.52,2*r,.057,.007,.046,.006,OAK)
 tile(-x,spring-.012,2*r,.054,.007,.046,.004,OAK)
 tile(-x,sill-.067,2*r+.39,.119,.001,.266,.017,edge)
 tile(-x,sill-.169,2*r+.30,.088,.001,.159,.011,plaster)
 if lower:
  for i in 3:tile(-x,spring+r+.093*i,.146+.045*i,.107,.081,.235,.011,edge)

func return_wall():
 var blue=Color(.41,.545,.56)
 basis=Transform3D(Basis(Vector3(-.05378,0,-.99855),Vector3.UP,Vector3(-.99855,0,.05378)),Vector3(24.85,0,-34.326))
 # Thick plinth, coursed render, pilasters, cast-iron downpipe.
 for i in 15:
  var y=1.043+.398*i
  tile(-2.141,y+.199,4.282,.398,-.018,.086,.009,BRICK*.86 if i<3 else blue*(.971+.024*cos(i*4.)))
 for x in [.161,4.108]:
  tile(-x,4.64,.314,4.745,.012,.159,.017,TRIM)
  for off in [-.084,.084]:
   tile(-x+off,4.63,.036,4.32,.132,.18,.008,PLASTER)
  tile(-x,2.238,.377,.254,.006,.219,.023,TRIM)
  tile(-x,6.805,.398,.232,.021,.229,.016,TRIM)
 for row in [[2.28,.116,.147],[6.88,.124,.189],[7.065,.219,.235],[11.643,.12,.143],[15.918,.15,.166],[16.117,.235,.211],[17.013,.167,.219],[17.237,.215,.263],[17.441,.183,.327]]:
  tile(-2.14,row[0],4.288,row[1],-.029,row[2],.017,TRIM)
 for i in 19:tile(-.122-i*.222,16.889,.125,.211,.024,.18,.012,PLASTER)
 tile(-3.963,9.066,.093,15.775,.12,.276,.021,IRON)
 for i in 9:tile(-3.963,1.64+i*1.83,.133,.066,.094,.291,.009,TEAL)
 for x in [.807,2.025,3.319]:arcade(x,12.531,14.938,.168,false)
 arcade(3.319,7.69,10.17,.179,true)
 # The small link house between the shop and hotel has a pitched
 # return. Close the exposed roof seam with a proper end wall.
 basis=Transform3D(Basis(Vector3(.0641,0,.99794),Vector3.UP,Vector3(-.99794,0,.0641)),Vector3(22.075,0,-34.168))
 var cream=Color(.748,.712,.654)
 tile(-1.26,10.944,2.535,10.98,-.024,.035,.012,cream)
 for row in [[5.493,.158,.155],[5.714,.162,.096],[11.923,.126,.091],[16.228,.243,.137],[16.426,.179,.209]]:
  tile(-1.259,row[0],2.543,row[1],-.028,row[2],.016,cream*1.11)
 for x in [.155,2.385]:
  tile(-x,10.952,.231,10.283,.017,.089,.009,cream*1.042)
 basis=Transform3D(Basis(Vector3(-.99839,0,.05661),Vector3.UP,Vector3(.05661,0,.99839)),Vector3(22.075,0,-34.168))
 tile(-.977,10.944,1.966,10.98,-.055,.042,.012,cream)
 # Return the two jambs to the measured inset bronze door.
 for i in 12:
  var y=1.174+.354*i
  for edge in [[-.362,.719],[-1.737,.41]]:
   tile(edge[0],y+.177,edge[1],.354,-.046,.043,.007,cream*.67 if i<3 else cream)
 tile(-1.126,4.913,.834,1.13,-.055,.049,.008,cream)
 for x in [.68,1.576]:
  tile(-x,2.883,.102,2.982,.007,.097,.012,cream*1.08)
 tile(-1.13,4.422,1.135,.121,.001,.169,.017,TRIM)
 tile(-1.13,4.563,1.228,.112,.014,.219,.013,cream)
 tile(-1.13,4.746,.258,.28,.033,.125,.023,cream*.77)
 for row in [[5.493,.158,.155],[5.714,.162,.096],[11.923,.126,.091],[16.228,.243,.137],[16.426,.179,.209]]:
  tile(-.976,row[0],1.979,row[1],-.043,row[2],.016,cream*1.11)
 for x in [.155,1.813]:
  tile(-x,10.952,.231,10.283,.017,.089,.009,cream*1.042)
 basis=HOTEL

# The street mesh uses stepped facade planes, but the independent room
# asset placed all 14 upper windows at z=-.398. At the grocery this
# produced a tunnel 0.8 m deep. Refit the room, jambs and mouldings to
# the plane at each individual opening. Keep IDs and exterior normals.
var room_node:MeshInstance3D
var rooms_old:Mesh
var rooms_fit:ArrayMesh
var fitted_bays=0
var upper=[]
func fit_rooms(room):
 room_node=room.find_child("Retained hotel wings",true,false)
 if not room_node:
  push_error("W1 glazing node unavailable")
  return
 rooms_old=room_node.mesh
 var a=rooms_old.surface_get_arrays(0)
 var v=a[Mesh.ARRAY_VERTEX]
 var local=HOTEL.affine_inverse()*room_node.global_transform
 var inv=local.affine_inverse()
 var by_id={}
 for i in v.size():
  var key=Vector2i(a[Mesh.ARRAY_TEX_UV2][i]*256)
  if key.y!=6 or key.x<127 or key.x>140:continue
  if not by_id.has(key.x):by_id[key.x]=[]
  by_id[key.x].append(i)
 if by_id.size()!=14:
  push_error("Unexpected W1 room addresses")
  return
 for id in by_id:
  var limits=AABB(local*v[by_id[id][0]],Vector3.ZERO)
  for i in by_id[id]:limits=limits.expand(local*v[i])
  var centre=limits.get_center()
  # Match the seven axes on the surveyed front, keeping the real
  # room address and appearance behind each new aperture.
  var column=0
  for k in AXES.size():
   if absf(AXES[k]+centre.x)<absf(AXES[column]+centre.x):column=k
  var x=AXES[column]
  var first=centre.y<11.9
  var balcony=first and column==3
  var sill=(7.309 if balcony else 7.968) if first else 12.59
  var top=10.315 if first else 14.932
  var radius=.67 if balcony else .564
  var z=wall_z(x)
  var glass=z-.144
  for i in by_id[id]:
   var q=local*v[i]
   q.z=glass
   q.x=-x+signf(q.x-centre.x)*radius
   q.y=top if q.y>centre.y else sill
   v[i]=inv*q
  upper.append([x,radius,sill,top,z,first,balcony])
 a[Mesh.ARRAY_VERTEX]=v
 rooms_fit=ArrayMesh.new()
 rooms_fit.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
 rooms_fit.surface_set_material(0,rooms_old.surface_get_material(0))
 fitted_bays=upper.size()

# Centres measured from the hotel's own front elevation, with the
# central room shifted onto the axis of the surviving iron balcony.
const AXES=[2.92,5.878,8.805,12.074,16.989,20.081,22.871]
const STUCCO=Color(.598,.692,.682)
const LIME=Color(.804,.763,.702)
const WALNUT=Color(.276,.142,.094)
func wall_z(x):
 return .244+.0189*x

func upper_windows():
 if upper.size()!=14:return
 for index in 8:
  var left=0. if index==0 else AXES[index-1]+.91
  var right=23.96 if index==7 else AXES[index]-.91
  var z=wall_z(right)+.062
  # Projecting, coursed piers, with a reveal on both edges.
  for i in 23:
   var y=7.059+i*.395
   tile(-(left+right)*.5,y+.197,right-left,.394,z-.231,z,.009,STUCCO*(1.+.026*cos(index*14.+i*3.1)))
  for side in [left,right]:
   tile(-side,11.603,.035,9.087,z-.265,z+.008,.006,STUCCO)
 for row in upper:
  var x=row[0]
  var r=row[1]
  var y=row[2]
  var top=row[3]
  var z=row[4]
  var glass=z-.144
  var first=row[5]
  var balcony=row[6]
  var low=7.06 if first else 12.315
  var hi=12.315 if first else 16.15
  var spring=top-.272
  var base=Color(.715,.687,.648)
  rect(x-.915,x+.915,low,y,z,base)
  rect(x-.915,x+.915,top,hi,z,base)
  for sign_x in [-1.,1.]:
   var side=x+sign_x*r
   tile(-x-sign_x*(r+.915)*.5,(top+y)*.5,.915-r,top-y,z-.234,z,.008,base)
   tile(-side,(spring+y)*.5,.08,spring-y,glass-.021,z+.031,.009,LIME)
   tile(-side-sign_x*.083,(spring+y)*.5,.085,spring-y,z-.024,z+.057,.012,LIME)
   tile(-side+sign_x*.044,(spring+y)*.5,.055,spring-y,glass-.012,glass+.051,.007,WALNUT)
   tile(-side-sign_x*.091,y+.127,.192,.254,z-.012,z+.103,.019,LIME)
   if not balcony:tile(-side-sign_x*.078,y-.212,.118,.218,z-.025,z+.147,.015,LIME*.82)
  for k in 18:
   var a=PI*k/18.
   var b=PI*(k+1)/18.
   var t=Vector3(-x+r*cos(a),spring+.272*sin(a),z)
   var u=Vector3(-x+r*cos(b),spring+.272*sin(b),z)
   var back=Vector3.FORWARD*.16
   var h=Vector3.UP*.097+Vector3.BACK*.077
   quad(t,u,Vector3(u.x,top+.012,z),Vector3(t.x,top+.012,z),base)
   quad(t,t+back,u+back,u,LIME*.66)
   quad(t,t+h,u+h,u,LIME)
   var bead=Vector3.UP*.046
   var inset=Vector3.FORWARD*.107
   quad(t+inset,u+inset,u+inset-bead,t+inset-bead,WALNUT)
  # Arched head above the first-floor medallion and a small upper key.
  if first:
   for i in 22:
    var a=PI*i/22.
    var b=PI*(i+1)/22.
    var centre=Vector3(-x,top+.388,z+.014)
    var t=centre+Vector3(.746*cos(a),.487*sin(a),0)
    var u=centre+Vector3(.746*cos(b),.487*sin(b),0)
    var bead=Vector3.UP*.125+Vector3.BACK*.139
    quad(t,u,u+bead,t+bead,LIME*.88)
    quad(t,u,u+Vector3.FORWARD*.07,t+Vector3.FORWARD*.07,LIME*.57)
   for side in [-1.,1.]:
    tile(-x+side*.785,top+.435,.259,.123,z,z+.185,.021,LIME)
  else:
   tile(-x,top+.189,.297,.357,z-.011,z+.128,.026,LIME)
   # Low iron guards across the upper lights.
   for i in 9:tile(-x+(i-4.)*.135,y+.171,.017,.336,z+.033,z+.071,.004,IRON)
   for h in [.036,.333]:tile(-x,y+h,1.228,.022,z+.027,z+.08,.004,IRON)
  tile(-x,y-.059,1.803,.118,glass-.02,z+.194,.012,LIME)
  rect(x-r,x+r,y,y+.074,glass+.062,WALNUT)
  rect(x-r,x+r,top-.923,top-.839,glass+.076,WALNUT)
  rect(x-.038,x+.038,y+.03,top-.876,glass+.065,WALNUT)
  if balcony:
   for sign_x in [-1.,1.]:
    tile(-x+sign_x*.319,y+.341,.603,.676,glass,glass+.081,.019,WALNUT)
    tile(-x+sign_x*.319,y+.341,.48,.523,glass+.054,glass+.102,.017,WALNUT*.8)
 for j in 12:
  var x=.998+1.995*j
  var z=wall_z(x)
  for level in [[7.107,.12,.19],[16.171,.129,.143],[16.299,.12,.206],[16.7,.704,.097],[17.114,.144,.183],[17.278,.207,.242],[17.433,.118,.327]]:
   tile(-x,level[0],1.998,level[1],z-.301,z+level[2],.013,LIME if level[0]!=16.7 else STUCCO)
  for k in 5:tile(-x+(k-2.)*.399,17.146,.179,.236,z+.119,z+.298,.017,LIME)
 # The two sculpted panels sit on raised courses between the lights.
 for x in [10.426,14.611]:
  var w=1.331 if x<12. else 1.762
  tile(-x,14.243,w,3.027,wall_z(x)+.019,wall_z(x)+.089,.016,STUCCO)
 for x in [.514,23.827]:
  var z=wall_z(x)+.175
  tile(-x,12.21,.1,10.359,z-.167,z,.016,TEAL)
  for i in 5:tile(-x,7.465+i*2.166,.149,.061,z-.171,z+.028,.011,IRON)

# Project only the original clean, local ornament samples onto shallow
# reliefs. No lamp, cable, railing, window or balcony is in these UVs.
func carving(x,y,w,h,z,src):
 for i in 12:
  for j in 10:
   for t in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]:
    var uv=(Vector2(i,j)+t)/Vector2(12.,10.)
    var q=uv*2.-Vector2.ONE
    # Fit the outline of each insignia into the plaster, with the
    # outer ring sunk into the wall instead of a floating rectangle.
    if h>.5 and w<1.:
     q=Vector2(q.x*sqrt(1.-.5*q.y*q.y),q.y*sqrt(1.-.5*q.x*q.x))
     uv=q*.5+Vector2(.5,.5)
    elif h>2.:
     var extent=.37+.63*sqrt(maxf(0.,1.-q.y*q.y))
     q.x*=extent*(1.-.33*smoothstep(.25,1.,q.y))
     uv=q*.5+Vector2(.5,.5)
    var d=maxf(0.,1.-q.length_squared())
    batch.set_normal(HOTEL.basis*Vector3(-q.x*.109,-q.y*.109,1.).normalized())
    batch.set_uv((Vector2(src.x,src.y)+Vector2(src.z-src.x,src.w-src.y)*uv)/Vector2(2048.,930.))
    batch.add_vertex(HOTEL*Vector3(-x-q.x*w*.5,y-q.y*h*.5,z+.072*d))
func carved_panels():
 for x in AXES:
  for k in 20:
   var a=TAU*k/20.
   var b=TAU*(k+1)/20.
   var base=Vector3(-x,10.666,wall_z(x))
   var v=Vector3(.32*cos(a),.292*sin(a),0)
   var t=Vector3(.32*cos(b),.292*sin(b),0)
   var lift=Vector3.BACK*.104
   quad(base+v,base+t,base+t+lift,base+v+lift,LIME*.84)
   quad(base+v+lift,base+t+lift,base+t*.81+lift,base+v*.81+lift,LIME)
  carving(x,10.666,.551,.507,wall_z(x)+.086,Vector4(708,580,754,626))
  carving(x,15.14,.383,.548,wall_z(x)+.142,Vector4(720,164,751,214))
  carving(x,12.378,1.756,.208,wall_z(x)+.069,Vector4(667,444,805,462))
 for x in [10.426,14.611]:
  var w=1.273 if x<12. else 1.65
  carving(x,14.234,w,2.965,wall_z(x)+.099,Vector4(833,171,981,416))
 for j in 2:
  for k in 6:
   var x=2.59+1.408*k+j*12.98
   carving(x,16.71,1.394,.593,wall_z(x)+.147,Vector4(446,72,566,135))

# Four stone treads at the former Hotel Krakowski. The left plinth
# follows the street grade rather than a constant world-space height.
const AXIS=4.981
const LANDING=1.997
const HANDRAIL=Color(.125,.122,.11)
func spindle(a:Vector3,b:Vector3,r:float):
 var across=Vector3.RIGHT*r
 var along=(b-a).normalized().cross(across)
 for i in 10:
  var t=TAU*i/10.
  var u=TAU*(i+1)/10.
  var e=across*cos(t)+along*sin(t)
  var f=across*cos(u)+along*sin(u)
  quad(a+e,a+f,b+f,b+e,HANDRAIL)

func hotel_threshold():
 for j in 4:
  var y=LANDING-.164*j
  var end=.813+.301*j
  var run=1. if j==0 else .312
  for half in [-1.,1.]:
   tile(-AXIS+half*.404,y-.122,.807,.204,end-run,end,.008,Color(.431,.405,.363))
   tile(-AXIS+half*.404,y-.029,.807,.058,end-run,end+.027,.007,Color(.713,.676,.624))
  if j==3:tile(-AXIS,y-.247,1.614,.19,end-run,end-.006,.007,BRICK)
 for side in [-1.,1.]:
  var x=-AXIS+side*.748
  for i in 4:
   var y=LANDING-.164*i
   var z=.701+.301*i
   spindle(Vector3(x,y-.04,z),Vector3(x,y+.882,z),.021)
   tile(x,y+.031,.093,.069,z-.044,z+.044,.01,HANDRAIL)
   tile(x,y+.768,.058,.081,z-.029,z+.029,.007,HANDRAIL)
  for h in [.303,.566,.877]:
   var start=Vector3(x,LANDING+h,.701)
   var finish=start+Vector3(0,-.492,.903)
   var r=.032 if h>.8 else .012
   spindle(start,finish,r)
   spindle(start,Vector3(x,start.y,.106),r)
   spindle(finish,finish+Vector3(0,0,.131),r)
 # Rough sandstone bond, cut off at each opening and the stairs.
 for span in [[.0,1.356],[1.356,3.085],[3.085,4.421],[5.542,7.176],[7.176,9.245],[9.245,10.891]]:
  var a=span[0]
  var b=span[1]
  var face=front(b)+.083
  var high=2.406 if a<7. else 2.358
  for row in 6:
   var left=a
   var y=high-row*.184
   while b-left>.012:
    var r=sin(left*37.+row*13.)
    var right=minf(left+.36+.139*r,b)
    if right>b-.14:right=b
    var c=Color(.639,.585,.502)*(.89+.133*r+.063*cos(row*52.+left))
    tile(-.5*(left+right),y-.092,right-left-.004,.179,face-.088,face+.018+.012*r,.012,c)
    left=right
  tile(-.5*(a+b),high+.031,b-a,.059,face-.082,face+.064,.008,Color(.752,.713,.63))

func build_steps(parent):
 steps=StaticBody3D.new()
 steps.name="Hotel entrance"
 steps.collision_layer=0
 parent.add_child(steps)
 steps.global_transform=HOTEL
 # The collision follows the nosings for smooth ascent with the walker.
 for section in [[-.24,.736,LANDING,LANDING,1.59,0.],[.736,1.898,LANDING,1.303,1.59,0.],[.111,1.660,2.929,2.363,.062,-.75],[.111,1.660,2.929,2.363,.062,.75]]:
  var shape=ConvexPolygonShape3D.new()
  var points=PackedVector3Array()
  for side in [-1.,1.]:
   var x=-AXIS+section[5]+side*section[4]*.5
   for end in 2:
    points.append(Vector3(x,1.17,section[end]))
    points.append(Vector3(x,section[end+2],section[end]))
  shape.points=points
  var piece=CollisionShape3D.new()
  piece.shape=shape
  steps.add_child(piece)
