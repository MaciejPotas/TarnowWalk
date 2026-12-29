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
var iron_saved:Material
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
 # A shallow segmental arch over the bank stair, level with both
 # flanking windows. Preserve the underlying rectangular room plane.
 if index==1:
  top=5.543
  rise=.149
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
  grocery_sill(a,b,low,face)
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
  if index!=1:tile(-x,low-.065,b-a-.01,.133,inner-.02,face+.063,.014,STONE)
  # Both door leaves meet the underside of the transom. Leave the fanlight clear.
  rect(x-.037,x+.037,low+.01,5.148,inner+.108,OAK)
  for side in [-1.,1.]:
   var pull=x+side*.079
   rect(pull-.02,pull+.02,low+.935,low+1.395,inner+.163,BRASS)
   if index==1:
    # Paired standoffs span the air gap behind the two new door pulls.
    for height in [low+.966,low+1.364]:
     tile(-pull,height,.032,.029,-.381,inner+.128,.005,BRASS*.77)
     tile(-pull,height,.046,.048,-.381,-.353,.005,BRASS)
    tile(-pull-.014,low+1.165,.006,.441,inner+.161,inner+.165,.001,Color(.743,.574,.322))
 rect(a,b,.8,low-.083,face,BRICK)
 if index not in [1,5]:rect(a-.027,b+.027,low-.083,low+.014,face+.081,TRIM*.77)
 # The four sides of each reveal return to the original glass and frame.
 for side in [a,b]:
  var sign_x=-1. if side==a else 1.
  var edge=-side
  quad(Vector3(edge,low,inner),Vector3(edge,low,face),Vector3(edge,spring,face),Vector3(edge,spring,inner),tint*.76)
  tile(-side, .5*(low+spring),.085,spring-low,inner,face+.016,.014,tint*.88)
  tile(-side-sign_x*.047,.5*(low+spring),.062,spring-low,face,face+.052,.012,TRIM)
 if index not in [1,5]:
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

# The old atlas crop included the street lamp in front of the wordmark.
# July 2024 elevation. The pharmacy is in the fourth bay below the
# balcony. The narrower door up the stone steps is a separate entrance.
const PHARMACY=11.7855
const DIRECTORY=14.265
func dispensary():
 var d=front(PHARMACY)
 tile(-PHARMACY,6.375,2.52,.715,d-.012,d+.184,.022,Color(.81,.758,.68))
 for s in [-1.,1.]:
  tile(-PHARMACY+s*1.262,6.375,.092,.744,d-.022,d+.24,.009,TRIM)
  tile(-PHARMACY+s*1.26,6.638,.138,.093,d-.02,d+.251,.013,TRIM)
 var panel=front(DIRECTORY)
 tile(-DIRECTORY,4.031,1.005,2.354,panel-.022,panel+.158,.012,IRON)
 tile(-DIRECTORY,4.031,.941,2.293,panel+.132,panel+.194,.009,Color(.78,.032,.093))
 for y in [4.23,3.55,3.149]:
  tile(-DIRECTORY,y,.714,.016,panel+.189,panel+.199,.002,TRIM)
 # Sign projecting out from the pier. Both sides can be read from the pavement.
 var x=-14.82
 var z=front(-x)
 tile(x,5.963,.155,.532,z-.033,z+.083,.012,IRON)
 for h in [5.81,6.068]:
  tile(x,h,.059,.044,z+.065,z+.618,.005,IRON)
 tile(x,5.934,.131,.706,z+.676,z+.919,.014,TEAL)
 tile(x,5.934,.133,.237,z+.444,z+1.151,.011,TEAL)
 for s in [-1.,1.]:
  var green=Color(.071,.82,.328)
  tile(x+s*.071,5.934,.017,.644,z+.702,z+.892,.006,green)
  tile(x+s*.072,5.934,.018,.193,z+.475,z+1.119,.005,green)
 # The two shallow display frames flank the rainwater pipe on the left.
 for row in [[9.55,.411],[10.326,.596]]:
  var face=front(row[0])
  tile(-row[0],4.024,row[1],2.322,face-.026,face+.159,.009,TEAL)
  tile(-row[0],4.024,row[1]-.045,2.264,face+.153,face+.174,.007,PALE)
  for y in [4.97,4.192,3.216]:
   tile(-row[0],y,row[1]-.05,.129,face+.165,face+.192,.005,Color(.146,.285,.476))

func pharmacy_words():
 var font=ThemeDB.fallback_font
 var positions=[]
 for row in [["ZIKO APTEKA",PHARMACY,6.368,2.213,.21,Color(.759,.016,.063)],
             ["ZIKO",DIRECTORY,4.873,.738,.211,Color.WHITE],
             ["APTEKA",DIRECTORY,4.554,.772,.21,Color.WHITE]]:
  var word=Label3D.new()
  word.text=row[0]
  word.font=font
  word.font_size=96
  word.outline_size=4
  word.outline_modulate=row[5]
  word.modulate=row[5]
  word.pixel_size=row[3]/font.get_string_size(row[0],HORIZONTAL_ALIGNMENT_LEFT,-1.,96).x
  word.double_sided=false
  word.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  word.transform=Transform3D(Basis(-HOTEL.basis.x,Vector3.UP,HOTEL.basis.z),
    HOTEL*Vector3(-row[1],row[2],front(row[1])+row[4]))
  detail.add_child(word)
  positions.append(snappedf(-(HOTEL.affine_inverse()*word.position).x,.001))
 print("TW660 Hotel D72B ",JSON.stringify(positions))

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
# mesh coordinate frame, other surfaces and separately authored collision.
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
  var layer=arrays if i==0 else old_shell.surface_get_arrays(i)
  if i==34 and old_shell.surface_get_material(i).resource_name.begins_with("handle brass"):
   # This original single pull is 1.81 m above the landing, directly
   # across the glazing. Keep the hardware in all the adjacent bays.
   var original=layer[Mesh.ARRAY_INDEX]
   var retained=PackedInt32Array()
   var latch=AABB(Vector3(-5.365,3.682,-.283),Vector3(.044,.249,.059))
   for j in range(0,original.size(),3):
    var inside=true
    for k in 3:
     if not latch.has_point(local*layer[Mesh.ARRAY_VERTEX][original[j+k]]):inside=false
    if not inside:retained.append_array(original.slice(j,j+3))
   if retained.size()==original.size()-36:layer[Mesh.ARRAY_INDEX]=retained
  open_shell.add_surface_from_arrays(old_shell.surface_get_primitive_type(i),layer)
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
  # Carry the pipe clear of the sandstone band and turn the discharge
  # towards the street. The former straight strip disappeared in the plinth.
  var z=front(x)+.234
  var foot=1.351+.024*x
  var bottom=Vector3(-x,foot+.26,z)
  spindle(bottom,Vector3(-x,6.835,z),.061)
  spindle(bottom,bottom+Vector3(0,-.153,.146),.061)
  spindle(bottom+Vector3(0,-.153,.146),bottom+Vector3(0,-.166,.239),.063)
  for y in [foot+.32,2.658,4.633,6.627]:
   tile(-x,y,.068,.064,front(x)-.03,z,.008,IRON)
   spindle(Vector3(-x,y-.032,z),Vector3(-x,y+.032,z),.073)
 # Transoms at the two entrances.
 for row in [BAYS[1],BAYS[3]]:
  rect(row[0],row[1],5.113,5.211,-.157,OAK)
  if row==BAYS[1]:
   # Bridge the old sill behind the paired lower panels. The two
   # halves and the raised toe plates stop at the central door seam.
   rect(row[0],row[1],2.229,2.541,-.186,OAK)
   for side in [-1.,1.]:
    var centre=AXIS+side*.272
    tile(-centre,2.369,.534,.303,-.193,-.151,.007,TEAL)
    tile(-centre,2.282,.484,.086,-.158,-.148,.003,BRASS*.77)
    tile(-centre,2.502,.522,.024,-.174,-.145,.004,OAK)
   tile(-AXIS,2.009,1.10,.025,-.331,-.14,.005,STONE)
  else:rect(row[0],row[1],2.239,2.504,-.152,TEAL)

 hotel_threshold()
 return_wall()
 upper_windows()
 dispensary()
 var signs=[[19.62,6.31,2.249,.664,Vector4(1632,54,1861,135)]]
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
 relief.albedo_texture=stucco_samples(hotel.mesh.surface_get_material(19).albedo_texture)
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
 pharmacy_words()

func enable(active:bool):
 if not detail:return
 var original=hotel.get_surface_override_material(20)
 if active and original!=masked:
  saved=original
  attic_saved=hotel.get_surface_override_material(19)
  ashlar_saved=hotel.get_surface_override_material(24)
  iron_saved=hotel.get_surface_override_material(23)
  side_saved=hotel.get_surface_override_material(21)
  hotel.mesh=open_shell
  hotel.set_surface_override_material(20,masked)
  hotel.set_surface_override_material(21,masked)
  hotel.set_surface_override_material(19,masked)
  hotel.set_surface_override_material(24,masked)
  hotel.set_surface_override_material(23,masked)
 elif not active and original==masked:
  hotel.mesh=old_shell
  hotel.set_surface_override_material(20,saved)
  hotel.set_surface_override_material(21,side_saved)
  hotel.set_surface_override_material(19,attic_saved)
  hotel.set_surface_override_material(24,ashlar_saved)
  hotel.set_surface_override_material(23,iron_saved)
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
  tile(-x+d*(r+.061),sill+.092,.135,.187,.062,.197,.012,edge)
  # Narrow stained timber fillet inside each reveal.
  tile(-x+d*(r-.047),sill+h*.5,.014,h-.033,.019,.037,.002,WALNUT)
 tile(-x,sill+h*.52,2*r,.057,.007,.046,.006,OAK)
 tile(-x,spring-.012,2*r,.054,.007,.046,.004,OAK)
 tile(-x,sill-.067,2*r+.39,.119,.001,.266,.017,edge)
 tile(-x,sill-.169,2*r+.30,.088,.001,.159,.011,plaster)
 if lower:
  for i in 3:tile(-x,spring+r+.093*i,.146+.045*i,.107,.081,.235,.011,edge)

func return_wall():
 var blue=Color(.616,.643,.634)
 basis=Transform3D(Basis(Vector3(-.05378,0,-.99855),Vector3.UP,Vector3(-.99855,0,.05378)),Vector3(24.85,0,-34.326))
 # Thick plinth, coursed render, pilasters, cast-iron downpipe.
 for i in 15:
  var y=1.043+.398*i
  tile(-2.141,y+.199,4.282,.398,-.018,.086,.009,BRICK*.86 if i<3 else blue*(.971+.024*cos(i*4.)))
 # Return the rough sandstone base around the corner. Alternate the
 # bond and the depth of the joints, following the courses at the bank.
 for row in 6:
  var left=0.
  var y=2.218-.177*row
  while left<4.279:
   var stone=cos(row*2.7+left*15.3)
   var end=minf(4.282,left+.414+.094*stone)
   if end>4.135:end=4.282
   var tint=Color(.631,.572,.497)*(.92+.108*stone)
   tile(-.5*(left+end),y-.089,end-left-.003,.174,.059,.129+.017*stone,.008,tint)
   left=end
 # The broad, blind panel beside the single first-floor light is
 # original. Carry the scored plaster and stone architraves onto it.
 for i in 11:
  var y=7.186+.397*i
  for span in [[.052,2.77],[3.784,4.266]]:
   var leaf=Color(.468,.623,.626)*(.978+.023*cos(i*2.81))
   tile(-.5*(span[0]+span[1]),y+.196,span[1]-span[0],.393,-.033,.043,.005,leaf)
 for x in [.146,2.721,3.813]:
  tile(-x,9.403,.073,4.408,-.01,.067,.006,PLASTER)
 for x in [.807,2.025,3.319]:
  for side in [-1,1]:
   tile(-x+side*.313,13.937,.083,3.186,-.017,.043,.009,PLASTER)
  tile(-x,15.28,.139,.203,-.02,.087,.013,TRIM)
 for dx in [-.191,.191]:
  tile(-3.319+dx,7.435,.085,.179,.046,.169,.012,TRIM)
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
 balcony_guard()
 stucco_frames()
 for x in [.514,23.827]:
  var z=wall_z(x)+.175
  tile(-x,12.21,.1,10.359,z-.167,z,.016,TEAL)
  for i in 5:tile(-x,7.465+i*2.166,.149,.061,z-.171,z+.028,.011,IRON)

# Surface 23 in Retained hotel wings: x=10.328..13.835, guard
# top y=8.159, outer stone lip at z=.846 and deck at y=7.252.
# The ornament and shallow bow are estimated from walowa_hotel.jpg.
const WROUGHT=Color(.052,.060,.064)
const IRON_EDGE=Color(.091,.099,.098)

func balcony_guard():
 var centre=-12.081
 # Bridge the old 32 mm gap between slab and rail. Tie both corbels
 # into the cornice and keep the doorway threshold visibly clear.
 palace_course(centre,.635,3.519,.494,7.236,7.284,LIME*.84)
 palace_course(centre,.846,3.558,.095,7.163,7.222,LIME)
 for d in [-1.,1.]:
  var x=centre+d*1.451
  tile(x,6.943,.258,.406,.209,.695,.031,LIME*.85)
  tile(x,7.053,.346,.144,.228,.816,.019,LIME)
  tile(x,6.795,.204,.137,.222,.574,.017,LIME*.83)
 # Iron returns are measured from the projected stone pier, not the
 # original photo wall. Both top and bottom rails enter the masonry.
 var ends=[]
 for i in 6:
  var u=(i-2.5)/2.5
  ends.append(Vector3(centre+u*1.704,0.,.816+.064*(1.-u*u)))
 for d in [-1.,1.]:
  var p=ends[0] if d<0. else ends[-1]
  var q=Vector3(p.x,0.,wall_z(-p.x)-.058)
  if d<0.:ends.push_front(q)
  else:ends.append(q)
 for i in range(ends.size()-1):
  var a=ends[i]
  var b=ends[i+1]
  var axis=(b-a).normalized()
  basis=HOTEL*Transform3D(Basis(axis,Vector3.UP,axis.cross(Vector3.UP)),(a+b)*.5)
  guard_panel(a.distance_to(b),i==0 or i==6)
 basis=HOTEL
 for i in range(1,7):
  var p=ends[i]
  var corner=i in [1,6]
  var width=.047 if corner else .032
  palace_course(p.x,p.z,width,width,7.253,8.166,WROUGHT)
  for level in [7.291,7.406,8.055,8.147]:
   palace_course(p.x,p.z,width+.023,width+.021,level-.022,level+.022,IRON_EDGE)
  if corner:palace_course(p.x,p.z,.064,.062,8.163,8.209,WROUGHT)

func guard_panel(span:float,returning:bool):
 palace_course(0.,0.,span+.019,.043,7.286,7.324,WROUGHT)
 palace_course(0.,0.,span+.019,.056,8.109,8.151,WROUGHT)
 palace_course(0.,0.,span+.021,.063,8.148,8.161,IRON_EDGE)
 for y in [7.382,8.057]:
  palace_course(0.,0.,span+.009,.024,y-.009,y+.009,WROUGHT)
 # Each mirrored S scroll ties into a rail and returns into a small eye.
 var r=.121 if returning else .145
 for side in [-1.,1.]:
  var c=span*.238*side
  var path=[]
  for j in 17:
   var a=-j*1.5*PI/16.
   var k=r*(.16+.84*j/16.)
   path.append(Vector2(c-side*k*sin(a),7.524+k*cos(a)))
  path.append(Vector2(side*.024,7.716))
  for j in 17:
   var a=-(16-j)*1.5*PI/16.
   var k=r*(1.-.84*j/16.)
   path.append(Vector2(c-side*k*sin(a),7.904-k*cos(a)))
  iron_ribbon(path,.012)
  for y in [7.385,8.052]:
   palace_course(c,0.,.024,.027,y-.074,y+.074,WROUGHT)
  palace_course(side*span*.414,0.,.017,.02,7.318,8.112,WROUGHT)
 var ring=[]
 for j in 17:ring.append(Vector2(.072*cos(j*TAU/16.),7.717+.083*sin(j*TAU/16.)))
 iron_ribbon(ring,.015)

func iron_ribbon(path:Array,r:float):
 var a:Vector3
 var b:Vector3
 for i in path.size():
  var p=path[i]
  var v=(path[mini(i+1,path.size()-1)]-path[maxi(i-1,0)]).normalized()
  var offset=Vector3(-v.y*r,v.x*r,0.)
  var c=Vector3(p.x,p.y,.011)+offset
  var d=Vector3(p.x,p.y,.011)-offset
  if i:
   var back=Vector3.FORWARD*.021
   quad(a,b,d,c,WROUGHT)
   quad(a,c,c+back,a+back,IRON_EDGE)
   quad(d,b,b+back,d+back,IRON_EDGE)
  a=c
  b=d

# Retain the distinct cast details of the two shields, but transfer only
# relief contrast. Never transfer the blue photographic wall to the plaster.
# All crops refer to the supplied 2048 x 930 front elevation.
func stucco_samples(source:Texture2D):
 var old=source.get_image()
 if old.is_compressed():old.decompress()
 if old.get_size()!=Vector2i(2048,930):old.resize(2048,930,Image.INTERPOLATE_BILINEAR)
 old.convert(Image.FORMAT_L8)
 var atlas=Image.create(512,256,false,Image.FORMAT_L8)
 atlas.fill(Color(.78,.78,.78))
 for sample in [[837,165,143,243,0,0],[1181,165,143,243,156,0],
                [708,580,46,46,314,0],[720,164,31,50,378,0],[667,444,138,18,314,69]]:
  atlas.blit_rect(old,Rect2i(sample[0],sample[1],sample[2],sample[3]),Vector2i(sample[4],sample[5]))
 var grey=atlas.get_data()
 for i in grey.size():grey[i]=clampi(190+int((grey[i]-126)*.86),56,244)
 atlas.set_data(512,256,false,Image.FORMAT_L8,grey)
 atlas.convert(Image.FORMAT_RGB8)
 atlas.generate_mipmaps()
 return ImageTexture.create_from_image(atlas)

func stucco_frames():
 # Project the moulded rings with the plain stone material. Their world
 # coordinates are not texture coordinates into the source photograph.
 for x in AXES:
  tile(-x,12.378,1.788,.224,wall_z(x)-.025,wall_z(x)+.041,.009,LIME*.87)
  tile(-x,15.14,.358,.497,wall_z(x)-.005,wall_z(x)+.122,.016,LIME)
  for k in 24:
   var a=TAU*k/24.
   var b=TAU*(k+1)/24.
   var base=Vector3(-x,10.666,wall_z(x))
   var v=Vector3(.32*cos(a),.292*sin(a),0)
   var t=Vector3(.32*cos(b),.292*sin(b),0)
   var lift=Vector3.BACK*.104
   quad(base+v,base+t,base+t+lift,base+v+lift,LIME*.84)
   quad(base+v+lift,base+t+lift,base+t*.81+lift,base+v*.81+lift,LIME)
 # Two strings of seven draped festoons. Leave the coursed wall visible
 # in the valleys between raised leaves, as in the actual hotel frieze.
 for group in 2:
  for k in 7:
   var x=2.478+1.231*k+group*12.69
   var z=wall_z(x)+.149
   var p=Vector3(-x-.616,16.91,z)
   for i in 12:
    var t=(i+1)/12.
    var q=Vector3(-x+1.232*(t-.5),16.91-.294*sin(t*PI),z)
    var h=Vector3.UP*(.058+.034*sin(t*PI))
    quad(p,q,q+h,p+h,LIME*.83)
    quad(p+Vector3.FORWARD*.094,q+Vector3.FORWARD*.094,q,p,STONE*.83)
    tile(q.x,q.y-.019,.081,.106,z-.059,z+.043,.021,LIME)
    p=q
   tile(-x+.616,16.923,.117,.154,z-.098,z+.077,.024,LIME)

func relief_vertex(x,y,z,uv:Vector2,tint:Color,normal:Vector3):
 batch.set_uv(uv/Vector2(512.,256.))
 batch.set_color(tint)
 batch.set_normal(HOTEL.basis*normal.normalized())
 batch.add_vertex(HOTEL*Vector3(-x,y,z))

func carving(x,y,w,h,z,src):
 for i in 12:
  for j in 10:
   for t in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]:
    var uv=(Vector2(i,j)+t)/Vector2(12.,10.)
    var q=uv*2.-Vector2.ONE
    if h>.5:
     q=Vector2(q.x*sqrt(1.-.5*q.y*q.y),q.y*sqrt(1.-.5*q.x*q.x))
     uv=q*.5+Vector2(.5,.5)
    var tex=Vector2(src.x,src.y)+Vector2(src.z-src.x,src.w-src.y)*uv
    var d=maxf(0.,1.-q.length_squared())
    relief_vertex(x+q.x*w*.5,y-q.y*h*.5,z+.057*d,tex,LIME,Vector3(-q.x*.19,-q.y*.19,1.))

func escutcheon(x:float,half:float,second:bool):
 # Profile traced at the shell, rolled shoulders, flanks and pendant.
 # The course faces under both shields must continue without a flat patch.
 var profile=[[4,60,78],[11,50,87],[27,52,86],[36,43,95],
              [48,30,110],[58,29,111],[67,34,106],[80,11,127],
              [93,6,131],[108,5,131],[124,8,127],[148,17,118],
              [155,24,111],[164,36,99],[179,48,88],[192,54,81],
              [207,55,80],[219,56,78],[227,62,70]]
 var z=wall_z(AXES[4 if second else 3]-.91)+.062
 for j in range(1,profile.size()):
  for i in 14:
   for t in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]:
    var row=profile[j-1+int(t.y)]
    var u=(i+t.x)/14.
    var v=row[0]/230.
    var sx=lerpf(row[1],row[2],u)
    var edge=sin(PI*u)*sin(PI*v)
    var depth=z-.013+.121*sqrt(maxf(0.,edge))+.031*edge
    var uv=Vector2(sx+(156. if second else 0.),row[0])
    relief_vertex(x+half*(sx-68.)/63.,15.881-2.879*v,depth,uv,LIME*1.08,Vector3(.38-.76*u,.27-.54*v,1.))

func carved_panels():
 for x in AXES:
  carving(x,10.666,.551,.507,wall_z(x)+.086,Vector4(316,2,358,44))
  carving(x,15.14,.383,.548,wall_z(x)+.129,Vector4(380,2,407,48))
  carving(x,12.378,1.756,.208,wall_z(x)+.046,Vector4(316,71,450,85))
 escutcheon(10.426,.641,false)
 escutcheon(14.611,.748,true)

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

func handgrip(start:Vector3,finish:Vector3):
 # One continuous tube with common section rings at each turn.
 var path=[Vector3(start.x,start.y,.106),start,finish]
 for i in 9:
  var angle=PI*i/8.
  path.append(finish+Vector3(0.,.062*(cos(angle)-1.),.034+.062*sin(angle)))
 path.append(finish+Vector3.DOWN*.124)
 var across=Vector3.RIGHT*.032
 var last=[]
 for j in path.size():
  var prev=(path[j]-path[maxi(0,j-1)]).normalized()
  var next=(path[mini(path.size()-1,j+1)]-path[j]).normalized()
  var along=(prev+next).normalized().cross(across)
  var ring=[]
  for i in 10:
   var theta=TAU*i/10.
   ring.append(path[j]+across*cos(theta)+along*sin(theta))
  if j>0:
   for i in 10:
    var k=(i+1)%10
    quad(last[i],last[k],ring[k],ring[i],HANDRAIL)
  last=ring

# Concentrate samples around the eight iron feet, in the stone batch.
# Use the actual tread plane, also for the long top landing.
func tread(y,end,run):
 var xs=[-.803,-.776,-.748,-.703,-.675,-.63,-.52,-.30,0.,.30,.52,.63,.675,.703,.748,.776,.803]
 var zs=[-run,-.255,-.205,-.176,-.150,-.112,-.071,-.046,-.016,.019]
 batch.set_normal(Vector3.UP)
 for i in xs.size()-1:
  for j in zs.size()-1:
   for idx in [0,1,3,0,3,2]:
    var x:float=xs[i+(idx>>1)]
    var z:float=zs[j+(idx&1)]
    var gap=Vector2(maxf(0.,absf(absf(x)-.748)-.047),maxf(0.,absf(z+.112)-.044)).length()
    var tone=lerpf(.43,1.,smoothstep(.0,.158,gap))
    tone*=lerpf(.69,1.,smoothstep(.0,.105,z+run))
    tone*=1.-.058*smoothstep(-.046,.019,z)+.034*(1.-smoothstep(.24,.64,absf(x)))
    var p=Vector3(x-AXIS,y+.001,end+z)
    batch.set_color(Color(.628*tone,.59*tone,.539*tone))
    batch.set_uv(Vector2(p.x,p.z)*1.12)
    batch.add_vertex(HOTEL*p)

# The projection along the stonework is not level. In this bay the
# 2.046 m threshold crosses 48 mm of grade and two pavement meshes.
# Stone is buried at least 35 mm below the lower of the two.
func course_grade(p:Vector3)->float:
 var w=HOTEL*p
 return .081+.014596*w.x-.026497*w.z

func dressed_quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,normal:Vector3,tint:Color,shade:Vector4):
 var pts=[a,b,c,d]
 batch.set_normal(HOTEL.basis*normal.normalized())
 # HOTEL mirrors local x. Wind each face like the existing tile()
 # so double-sided materials retain the supplied outward normal.
 var reverse=(b-a).cross(c-a).dot(normal)<0.
 for i in ([0,2,1,0,3,2] if reverse else [0,1,2,0,2,3]):
  var p=pts[i]
  var uv=Vector2(p.x,p.y)
  if absf(normal.y)>.7:uv=Vector2(p.x,p.z)
  elif absf(normal.x)>.7:uv=Vector2(p.z,p.y)
  batch.set_uv(uv*1.12)
  batch.set_color(tint*shade[i])
  batch.add_vertex(HOTEL*p)

# A single swept slab with a narrow rolled edge. The front and the
# two returns meet at the same profile vertices, including the underside.
# The separate top grid lands on the first row of this section exactly.
func nosing(cx:float,rear:float,tint:Color,profile:Array):
 for j in range(1,profile.size()):
  var u=profile[j-1]
  var v=profile[j]
  var a=Vector3(cx-u.x,u.y,u.z)
  var b=Vector3(cx+u.x,u.y,u.z)
  var c=Vector3(cx+v.x,v.y,v.z)
  var d=Vector3(cx-v.x,v.y,v.z)
  var normal=Vector3(.0,v.z-u.z,u.y-v.y).normalized()
  dressed_quad(a,b,c,d,normal,tint,Vector4(u.w,u.w,v.w,v.w))
  for side in [-1.,1.]:
   var p=a if side<0. else b
   var q=d if side<0. else c
   var back=Vector3(p.x,p.y,rear)
   var low=Vector3(q.x,q.y,rear)
   var cheek=Vector3(side*(u.y-v.y),v.x-u.x,.0).normalized()
   dressed_quad(back,p,q,low,cheek,tint,Vector4(.76*u.w,.91*u.w,.91*v.w,.76*v.w))

# Continuous risers and side faces. Darken under the stone drip and along
# the first damp centimetres above the grade. Never paint the pavement.
func step_wall(a:Vector3,b:Vector3,normal:Vector3,foot:float,tint:Color):
 var run=maxi(3,ceili(a.distance_to(b)/.102))
 var previous=[]
 for i in range(run+1):
  var top=a.lerp(b,float(i)/run)
  var grade=course_grade(top)
  var bottom=grade-.044 if foot<0. else foot
  var h=top.y-bottom
  var row=[]
  for t in [.0,.13,.31,.52,.71,.88,1.]:
   var p=top-Vector3.UP*(h*t)
   var stain=.005*sin(p.x*39.+p.z*25.)+.007*sin(p.x*17.-p.z*41.)
   var contact=.59+.41*smoothstep(-.008,.083,p.y-grade+stain)
   var under=.64+.36*smoothstep(.0,.046,h*t)
   var speck=.965+.033*cos(p.x*16.+p.z*13.+p.y*9.)
   row.append([p,under*contact*speck])
  if i>0:
   for j in range(1,row.size()):
    var a0=previous[j-1]
    var b0=row[j-1]
    var a1=previous[j]
    var b1=row[j]
    dressed_quad(a0[0],b0[0],b1[0],a1[0],normal,tint,Vector4(a0[1],b0[1],b1[1],a1[1]))
  previous=row

func grocery_sill(a:float,b:float,low:float,face:float):
 var centre=-(a+b)*.5
 var width=(b-a)*.5
 var rear=-.251
 var top=low+.007
 var edge=face+.139
 var base=face+.127
 var tint=Color(.654,.65,.667)
 nosing(centre,rear,tint,[
  Vector4(width-.009,top,edge,1.05),Vector4(width,low-.005,face+.149,.94),
  Vector4(width,low-.086,face+.149,.84),Vector4(width-.006,low-.101,face+.142,.77),
  Vector4(width-.014,low-.107,base,.67)])
 # Seat both sides on the same sloped grade behind a 22 mm drip.
 var left=Vector3(centre-width+.014,low-.107,base)
 var right=Vector3(centre+width-.014,low-.107,base)
 var stone=Color(.483,.453,.408)
 step_wall(left,right,Vector3.BACK,-1.,stone)
 for p in [left,right]:
  var n=Vector3(signf(p.x-centre),0.,0.)
  step_wall(Vector3(p.x,p.y,face-.046),p,n,-1.,stone)
 # The existing kick plate covers the back of the sill. Darken the
 # return at its actual front edge, with a smoother worn centre.
 var last=[]
 for j in 17:
  var offset=(width-.009)*(j*.125-1.)
  var row=[]
  for z in [rear,.195,.227,.296,.375,.457,edge-.025,edge]:
   var side=.74+.26*smoothstep(.0,.157,width-absf(offset))
   var jamb=.58+.42*smoothstep(.193,.327,z)
   var wear=1.+.069*cos(offset*4.3)*(1.-smoothstep(.42,.93,absf(offset)))
   row.append([Vector3(centre+offset,top,z),side*jamb*wear])
  if j>0:
   for k in range(1,row.size()):
    var l=last[k-1]
    var r=row[k-1]
    var m=row[k]
    var n=last[k]
    dressed_quad(l[0],r[0],m[0],n[0],Vector3.UP,tint,Vector4(l[1],r[1],m[1],n[1]))
  last=row

# Follow the bedding of each tread across both cheeks. The side
# never stops at a joint. It turns inward by 5 mm into a mortar bed,
# then returns to the face of the ashlar below it.
func bank_courses(start:Vector3,finish:Vector3,normal:Vector3,j:int,tint:Color):
 var run=maxi(4,ceili(start.distance_to(finish)/.118))
 var previous=[]
 for i in range(run+1):
  var top=start.lerp(finish,float(i)/run)
  var grade=course_grade(top)
  var row=[]
  var course=[Vector3(top.y,0.,.61),Vector3(top.y-.042,0.,1.)]
  for k in range(j+1,4):
   var bed=LANDING-.164*k
   course.append_array([Vector3(bed+.008,0.,.97),Vector3(bed+.002,.005,.54),
    Vector3(bed-.003,.005,.49),Vector3(bed-.01,0.,1.065)])
  course.append_array([Vector3(grade+.043,0.,.87),Vector3(grade+.007,0.,.59),Vector3(grade-.045,0.,.55)])
  for point in course:
   var p=Vector3(top.x,point.x,top.z)-normal*point.y
   var vein=.965+.033*cos(p.x*16.+p.z*13.+p.y*9.)
   row.append([p,point.z*vein])
  if i>0:
   for k in range(1,row.size()):
    var a=previous[k-1]
    var b=row[k-1]
    var c=row[k]
    var d=previous[k]
    var face=(b[0]-a[0]).cross(d[0]-a[0]).normalized()
    if face.dot(normal)<0.:face=-face
    dressed_quad(a[0],b[0],c[0],d[0],face,tint,Vector4(a[1],b[1],c[1],d[1]))
  previous=row

func hotel_threshold():
 for j in 4:
  var y=LANDING-.164*j
  var end=.813+.301*j
  var run=1.119 if j==0 else .301
  var rear=end-run
  # The rear of each cheek starts on the preceding riser. The old
  # stone stopped 28 mm short while the next block overlapped by 11.
  var tint=Color(.535,.493,.438)
  var base=y-.057
  var a=Vector3(-AXIS-.792,base,end)
  var b=Vector3(-AXIS+.792,base,end)
  step_wall(a,b,Vector3.BACK,-1. if j==3 else y-.163,tint)
  for p in [a,b]:
   var normal=Vector3(signf(p.x+AXIS),0.,0.)
   bank_courses(Vector3(p.x,p.y,rear),p,normal,j,tint*.92)
  nosing(-AXIS,rear,Color(.694,.662,.614),[
   Vector4(.803,y+.001,end+.019,1.02),Vector4(.8075,y-.006,end+.027,1.),
   Vector4(.8075,y-.043,end+.027,.889),Vector4(.802,y-.052,end+.021,.79),
   Vector4(.792,base,end,.65)])
  tread(y,end,run)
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
   # The two thin rails meet the end posts. Only the handgrip
   # returns to the wall and bends back into the bottom post.
   if h>.8:handgrip(start,finish)
   else:spindle(start,finish,.012)
 # Rough sandstone bond, cut off at each opening and the stairs.
 for span in [[.0,1.356],[1.356,3.085],[3.085,4.421],[5.542,7.176],[7.176,9.245],[9.245,10.891]]:
  var a=span[0]
  var b=span[1]
  var face=front(b)+.083
  var high=2.406 if a<7. else 2.358
  # Bed the courses in lime mortar, stopping at the stair opening.
  tile(-.5*(a+b),(high+1.18)*.5,b-a,high-1.18,face-.084,face-.009,.002,Color(.412,.389,.348))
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
