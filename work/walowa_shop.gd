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
var hotel:MeshInstance3D
var saved:Material
var side_saved:Material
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
 var tint=TRIM if a>=9.24 and b<=15.31 else PLASTER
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
 var top=row[3]
 var rise=row[4]
 var face=front(b)
 var inner=-.211 if index not in [1,3] else -.286
 var crown=top-.057
 var spring=crown-rise
 var tint=TRIM if index==3 else PLASTER
 var x=.5*(a+b)
 if entry:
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
   rect(a,b,low+.658,low+.755,inner+.103,OAK)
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
 noise.frequency=.056
 noise.fractal_octaves=5
 var stone=noise.get_seamless_image(256,256)
 var grain=stone.get_data()
 for i in grain.size():grain[i]=190+int(grain[i]*.213)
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
 batch=null
 detail=MeshInstance3D.new()
 detail.name="TW_Walowa_Shops"
 detail.mesh=mesh
 detail.hide()
 world.get_node("K63").add_child(detail)

func enable(active:bool):
 if not detail:return
 var original=hotel.get_surface_override_material(20)
 if active and original!=masked:
  saved=original
  side_saved=hotel.get_surface_override_material(21)
  hotel.mesh=open_shell
  hotel.set_surface_override_material(20,masked)
  hotel.set_surface_override_material(21,masked)
 elif not active and original==masked:
  hotel.mesh=old_shell
  hotel.set_surface_override_material(20,saved)
  hotel.set_surface_override_material(21,side_saved)
 if rooms_fit:room_node.mesh=rooms_fit if active else rooms_old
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
 var wall=hotel.mesh.surface_get_arrays(19)[Mesh.ARRAY_VERTEX]
 var wall_space=HOTEL.affine_inverse()*hotel.global_transform
 var stations=[]
 for raw in wall:
  var q=wall_space*raw
  if q.z>-.10 and q.y>7.05:stations.append(Vector2(-q.x,q.z))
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
  # Only the six openings beyond the first break are cut on surface 19.
  if -centre.x<15.32:continue
  var left=-limits.end.x-.018
  var right=-limits.position.x+.018
  var z=-1.
  for station in stations:
   if absf(station.x-left)<.046 or absf(station.x-right)<.046:
    z=maxf(z,station.y)
  if z<.025 or z>.6 or absf(centre.z+.398)>.033:
   push_error("Unexpected W1 frontage at "+str(id)+" "+str(z)+" "+str(centre))
   return
  var glass=z-.159
  for i in by_id[id]:
   var q=local*v[i]
   q.z=glass
   v[i]=inv*q
  upper.append([left,right,limits.position.y-.021,limits.end.y+.021,z])
 a[Mesh.ARRAY_VERTEX]=v
 rooms_fit=ArrayMesh.new()
 rooms_fit.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
 rooms_fit.surface_set_material(0,rooms_old.surface_get_material(0))
 fitted_bays=upper.size()

func upper_windows():
 for row in upper:
  var a=row[0]
  var b=row[1]
  var y=row[2]
  var top=row[3]
  var face=row[4]
  var glass=face-.159
  var centre=.5*(a+b)
  var tint=Color(.47,.412,.397)
  for side in [a,b]:
   tile(-side,(y+top)*.5,.088,top-y+.09,glass-.024,face+.067,.014,tint)
   rect(side-.047,side+.047,y,top,glass+.038,OAK)
  rect(a-.139,b+.139,y-.11,y+.005,face+.17,tint*1.22)
  rect(a-.117,b+.117,top-.011,top+.077,face+.092,tint)
  rect(a+.031,b-.031,top-.076,top,glass+.046,OAK)
  rect(a+.027,b-.027,y,y+.047,glass+.044,OAK)
  rect(centre-.019,centre+.019,y+.032,top-.44,glass+.052,OAK)
  rect(a,b,top-.465,top-.413,glass+.06,OAK)
  rect(a+.052,b-.052,top-.409,top-.396,glass+.05,BRASS)
