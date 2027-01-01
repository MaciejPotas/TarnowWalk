extends RefCounted
# North frontage of Tarnów's Rynek. Surveyed front endpoints and original
# lot grades are from market.json and market_build60.py in the project archive.
const FRONT=[
 [260.988,7.441958,-134.249,7.98080,.2915528,"D8DC"],
 [250.274,7.283637,-122.108,9.18085,.3024950,"D7CC"],
 [242.662,7.317803,-119.714,7.97959,.3047090,"D7CD"],
 [229.087,7.361739,-115.449,14.22923,.3044151,"D7CE"]]
const S=[-1.,1.]
const ROCK=Color(.73,.679,.604)
const LIME=Color(.913,.851,.742)
const DARK=Color(.19,.168,.148)
const IRON=Color(.199,.209,.191)
const GILD=Color(.763,.604,.293)
const WOOD=Color(.387,.261,.183)
const OCHRE=Color(.89,.727,.434)
const PINK=Color(.862,.655,.635)
const RUSSET=Color(.805,.455,.352)
const BRICK=Color(.586,.293,.216)
const TERRA=Color(.655,.381,.269)
const FRESCO=Color(.728,.501,.359)
const SLATE=Color(.282,.35,.364)
const ASH=Color(.506,.50,.48)
var d
var m=preload("res://v660/models.gd").new()
var f:Transform3D
var L:float
var address:int
var rng=RandomNumberGenerator.new()

static func build(district,world,loader=null):
 var work=new()
 work.generate(district,world)
 if loader:await loader.stage(83,"Wschodnia pierzeja Rynku")
 load("res://v660/east.gd").new().install(district,world)
 if loader:await loader.stage(83,"Zachodnia pierzeja Rynku")
 load("res://v660/west.gd").new().west(district,world)
 if loader:await loader.stage(83,"Południowa pierzeja Rynku")
 load("res://v660/south.gd").new().district_fronts(district,world)

 if loader:await loader.stage(83,"Muzeum")
 load("res://v660/museum.gd").new().courtyard(district)
 if loader:await loader.stage(83,"Oficyny przy Rynku")
 load("res://v660/market_wings.gd").new().build_wings(district)

 if loader:await loader.stage(83,"Zabudowa centrum")
 load("res://v660/krus.gd").new().renew(district,world)
 if loader:await loader.stage(83,"Początek Wałowej")
 load("res://v660/walowa4.gd").new().renew(district,world)

 if loader:await loader.stage(83,"Kamienice narożne")
 load("res://v660/gold.gd").new().crossroads(district)
 preload("res://v660/market_collision.gd").new().build(district,world)

func generate(district,world,corner_only=false,front20=false):
 d=district
 rng.seed=11181921
 for id in (range(1,4) if front20 else range(2 if corner_only else 4)):
  var r=FRONT[id]
  f=Transform3D(Basis(Vector3.UP,r[4]),Vector3(r[0],r[1],r[2]))
  address=18+id
  L=r[3]
  var old=world.get_node("Rynek/Rynek %d"%address)
  clear_obsolete(old)
  m.group="Rynek_%d"%address
  grades[m.group]=f.origin.y
  if address==18:townhouse(corner_only)
  else:
   gallery()
   if address==19:mercury()
   if address==20:heraldry()
   if address==21:museum()
 install_fronts()

var grades={}
func mineral(surface_height,pattern=false):
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://v660/market_lime.gdshader")
 mat.set_shader_parameter("grade",surface_height)
 mat.set_shader_parameter("powder",d.a.detail.fields.powder)
 mat.set_shader_parameter("sgraffito",pattern)
 return mat

func install_fronts():
 var meshes=m.bake()
 for group in meshes:
  var item=MeshInstance3D.new()
  item.name=group
  item.mesh=meshes[group]
  if grades.has(group):
   var finish=mineral(grades[group])
   if group in ["Lwowska_twL10","Kosciuszki_9_DA65","Bandrowskiego_6_0F7F","Taras_5_D63B","Taras_5a_D63C"]:finish.set_shader_parameter("barracks",true)
   for i in item.mesh.get_surface_count():
    if item.mesh.surface_get_material(i)==m._material(1):
     item.set_surface_override_material(i,finish)
  d.add_child(item)

func clear_obsolete(old):
 var replacement=ArrayMesh.new()
 var to_local=f.affine_inverse()*old.global_transform
 var totals={}
 var original=old.mesh
 for i in original.get_surface_count():
  var arrays=original.surface_get_arrays(i)
  var mat=old.get_active_material(i)
  var code=original.surface_get_material(i).resource_name
  if address==21 and code=="diamond ashlar60":
   mat=mineral(f.origin.y,true)
   old.set_surface_override_material(i,mat)
  var points=arrays[Mesh.ARRAY_VERTEX]
  var indices=arrays[Mesh.ARRAY_INDEX]
  if indices==null or indices.is_empty():indices=PackedInt32Array(range(points.size()))
  var keep=PackedInt32Array()
  var count=0
  var locked_surface=code in ["tile60","diamond ashlar60","sgraf60","arcade ribs60"]
  for k in range(0,indices.size(),3):
   var remove=not locked_surface or (code=="tile60" and address in [7,22])
   if remove:
    for j in 3:
     var p=to_local*points[indices[k+j]]
     if address==3:
      if p.y<15.949 or absf(p.z)>.982:
       remove=false
       break
     elif address in [7,22] and code=="tile60":
      # Discard only the artificial flat horizontal lid above the actual surveyed eaves.
      if absf(p.y-(12.805 if address==7 else 10.995))>.013:
       remove=false
       break
     elif address in [8,9,10,11,12,22,23,24]:
      if p.x<-.22 or p.x>L+.237 or p.z<-.642 or p.z>(1.77 if address in [9,10,22] and code in ["iron60","stone60"] else .836):
       remove=false
       break
     elif address in [2,5,6,7]:
      if p.x<-.198 or p.x>L+.198 or p.z<-.623 or p.z>.81:
       remove=false
       break
     elif address<18:
      # Preserve openings, adjoining walls and rear entrance planes.
      if p.x<-.128 or p.x>L+.128 or p.z<-.601 or p.z>.74 or (address<15 and p.y<4.862):
       remove=false
       break
     elif address==18:
      if p.x<-.33 or p.x>L+.32 or p.z<-.62 or p.z>.74 or p.y>14.72:
       remove=false
       break
     elif address in [19,20] and code in ["stone60","frame60","glass60"]:
      # Retire the original window surrounds and string course above the arches.
      if p.y<4.64 or absf(p.z)>.76 or p.x<-.34 or p.x>L+.34:
       remove=false
       break
     elif p.y<9.706 or absf(p.z)>.76 or p.x<-.34 or p.x>L+.34:
      remove=false
      break
   if remove:count+=1
   else:
    keep.append(indices[k])
    keep.append(indices[k+1])
    keep.append(indices[k+2])
  totals[code]=[count,indices.size()/3]
  if keep.is_empty():
   # Preserve surface indices used by weather and window controllers.
   # The retired patch stays behind the new solid wall inside this lot.
   for j in points.size():
    var p=to_local*points[j]
    points[j]=to_local.affine_inverse()*Vector3(clampf(p.x,.39,L-.39),clampf(p.y,.62,9.62),-1.42+p.z*.1)
   arrays[Mesh.ARRAY_VERTEX]=points
  else:arrays[Mesh.ARRAY_INDEX]=keep
  replacement.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
  replacement.surface_set_material(i,mat)
 old.mesh=replacement
 if address in [8,9,10,11,12,22,23,24]:
  print("SOUTH_REPLACED ",address," ",totals)
 else:
  print("NORTH_REPLACED " if address>=18 else ("EAST_REPLACED " if address>=13 else "WEST_REPLACED "),address," ",totals)

func pt(x,y,z):
 return f*Vector3(x,y,z)
func box(x,y,z,w,h,depth,c:Color,kind=1,angle=0.):
 m.box(pt(x,y,z),Vector3(w,h,depth),c,kind,0.,f.basis*Basis(Vector3.BACK,angle))
func beam(p:Vector3,q:Vector3,r,c:Color,kind=1,n=9):
 m.tube(f*p,f*q,r,c,kind,n,true)
func dot(x,y,z,r,c:Color,depth=.038,kind=1):
 beam(Vector3(x,y,z-depth*.5),Vector3(x,y,z+depth*.5),r,c,kind,16)
func display_light(x,y,z,reach,energy):
 var fill=OmniLight3D.new()
 fill.position=pt(x,y,z)
 fill.light_color=Color("ffd8a1")
 fill.light_energy=energy
 fill.omni_range=reach
 fill.distance_fade_enabled=true
 fill.distance_fade_begin=22.
 fill.distance_fade_length=12.
 d.add_child(fill)

func plaque(x,y,z,word:String,size,c:Color):
 var txt=Label3D.new()
 txt.text=word
 txt.font_size=96
 txt.pixel_size=size/72.
 txt.outline_size=0
 txt.modulate=c
 txt.double_sided=false
 txt.position=pt(x,y,z)
 txt.basis=f.basis
 txt.visibility_range_end=45.
 d.add_child(txt)
func arc(x,y,z,r,h,thickness,c:Color,start=0.,finish=PI):
 for j in 24:
  var a=lerpf(start,finish,j/24.)
  var b=lerpf(start,finish,(j+1)/24.)
  beam(Vector3(x+r*cos(a),y+h*sin(a),z),Vector3(x+r*cos(b),y+h*sin(b),z),thickness,c,1,7)
func step_band(x,y,z,width,c:Color):
 box(x,y-.15,z,width,.185,.294,c.darkened(.11))
 box(x,y-.033,z+.067,width+.049,.068,.333,c)
 box(x,y+.048,z+.092,width+.124,.092,.402,c.lightened(.05))
func profile(x,y,z,shell,c:Color,kind=1):
 for j in shell.size()-1:
  var lower=shell[j]
  var upper=shell[j+1]
  for k in 18:
   var a=k*TAU/18.
   var b=(k+1)*TAU/18.
   var u=Vector3(cos(a),0.,sin(a))
   var v=Vector3(cos(b),0.,sin(b))
   var p=pt(x,y+lower[0],z)
   var q=pt(x,y+upper[0],z)
   m.layer(kind).quad(p+f.basis*u*lower[1],p+f.basis*v*lower[1],q+f.basis*v*upper[1],q+f.basis*u*upper[1],f.basis*(u+v),c)
func urn(x,y,z,size=1.):
 var shell=[]
 for sample in [[0.,.248],[.077,.261],[.132,.132],[.213,.098],[.384,.227],[.482,.218],[.538,.132],[.594,.227],[.661,.201],[.745,.096],[.91,.003]]:
  shell.append([sample[0]*size,sample[1]*size])
 profile(x,y,z,shell,LIME)

func window(x,y,z,w,h,c:Color,head=true):
 box(x,y,z,w+.246,h+.252,.115,c)
 box(x,y,z+.055,w+.04,h+.048,.101,DARK)
 d.box(pt(x,y,z+.113),Vector3(w-.11,h-.118,.039),d.panes[1 if rng.randf()<.235 else 0],f.basis.get_euler().y)
 box(x,y,z+.145,.063,h-.084,.063,DARK)
 box(x,y+h*.148,z+.144,w-.073,.066,.059,DARK)
 box(x,y-h*.504,z+.085,w+.349,.115,.337,ROCK)
 for s in S:box(x+s*(w*.5+.074),y,z+.051,.093,h+.086,.131,c.lightened(.076))
 if head:
  step_band(x,y+h*.5+.306,z+.022,w+.284,c)
  dot(x,y+h*.5+.179,z+.215,.105,c.lightened(.117))

func relief(x,y,z,r,c:Color):
 for k in 8:
  var t=k*PI*.25
  dot(x+r*.639*cos(t),y+r*.639*sin(t),z,r*.263,c)
 dot(x,y,z+.024,r*.48,c.darkened(.116))
 dot(x,y,z+.044,r*.309,c.lightened(.096))


func townhouse(corner_only=false):
 # The narrow return east of the surveyed frontage connects the front plane
 # to the projection of the corner turret. It was missing below the eaves.
 var grey=Color("a29a8e")
 # Three sealed arcades, not open shop windows. Build a recessed stone
 # backing and return the voussoirs into it (Tarnow_III.JPG).
 box(4.01,6.37,-.198,8.142,13.804,.383,Color("e59375"))
 box(8.679,6.227,-.41,1.416,13.539,2.411,Color("e59375"))
 box(4.02,1.821,.018,8.111,5.035,.112,grey.darkened(.21))
 box(8.675,1.791,.812,1.41,5.13,.124,grey)
 var jamb=Vector3(.32,4.677,1.91)
 d.barrier(pt(8.077,1.945,-.24),jamb).basis=f.basis
 # The square and Plac Rybny have different fronts. The turret and
 # the memorial face the far end of the east wall, not the Rynek gable.
 for x in [2.03,5.975]:
  blind_bay(x,1.725,2.019,grey)
 for x in [.158,4.,7.867]:
  for j in 8:
   box(x,.09+j*.277,.193,.374,.269,.306,grey.darkened((j%3)*.033))
  step_band(x,2.06,.169,.429,grey)
 for x in [1.341,4.031,6.724]:
  for y in [6.537,10.329]:
   window(x,y,.111,1.261,2.197,ROCK,y<8.)
   for side in S:
    box(x+side*.819,y,.224,.098,2.377,.129,LIME)
   box(x,y-1.189,.298,1.836,.131,.412,DARK)
   if y<8.:
    box(x,5.013,.129,1.716,.511,.169,LIME)
    relief(x,5.026,.218,.193,ROCK)
 for i in 15:
  var x=.296+i*.531
  arc(x,12.546,.089,.256,.139,.022,LIME,PI,TAU)
  relief(x,12.562,.117,.072,LIME)
 for x in [.186,7.877]:
  box(x,8.658,.101,.312,8.518,.209,ROCK)
  for k in 6:
   box(x,4.597+k*1.398,.221,.238,1.22,.084,LIME)
   relief(x,4.518+k*1.398,.258,.096,ROCK)
 for i in 4:
  var u=.211+i*2.519
  box(u,13.338,.047,.427,.653,.463,ROCK)
  step_band(u,13.689,.072,.426,LIME)
  urn(u,13.761,.072,.939)
 for side in S:
  var u=4.003+side*2.743
  for k in 10:
   var dx=(k-4.5)*.216
   box(u+dx,13.484,.167,.032,.729,.039,IRON)
   arc(u+dx,13.486,.178,.098,.172,.013,IRON,.0,TAU)
  box(u,13.856,.169,2.26,.051,.056,IRON)
  box(u,13.169,.169,2.26,.049,.054,IRON)
 for j in 16:
  m.box(pt(4.036,13.128+.124*j,-.216-.197*j),Vector3(8.097,.071,.263),TERRA.darkened(.051*(j%3)),1,0.,f.basis*Basis(Vector3.RIGHT,.562))
 dormer(4.038)
 for x in [8.085,9.239]:
  box(x,8.632,.848,.221,8.672,.17,ROCK)
  for h in [6.545,10.629]:
   box(x,h,.948,.168,3.334,.071,LIME)
   relief(x,h-1.502,.989,.122,ROCK)
 for y in [4.354,13.032]:
  step_band(4.004,y,.102,8.075,LIME)
  step_band(8.676,y,.911,1.445,LIME)
 # Lit interior panes in the street windows continue around the corner.
 var original=f
 f=f*Transform3D(Basis(Vector3.UP,1.47),Vector3(9.398,0.,.795))
 box(1.206,6.279,-.094,2.417,13.554,.247,RUSSET)
 box(1.206,1.866,.056,2.416,4.937,.137,grey)
 for y in [4.354,13.032]:step_band(1.205,y,.126,2.408,LIME)
 for y in [6.351,10.392]:window(1.279,y,.098,1.0,2.204,LIME,y<7.)
 f=original*Transform3D(Basis(Vector3.UP,1.496),Vector3(8.834,0.,-1.618))
 box(8.516,6.171,-.126,17.121,13.842,.433,RUSSET)
 box(8.516,1.781,.146,17.121,5.153,.171,grey)
 for y in [4.384,13.064]:step_band(8.514,y,.224,17.109,LIME)
 for x in [1.245,3.836,6.217,8.815,11.38,14.286]:
  var offset=.757 if x in [6.217,11.38] else .197
  for y in [6.451,10.492]:window(x,y,offset,1.219,2.13,LIME,y<7.)
  box(x,1.585,offset+.111,1.454,3.354,.12,grey.darkened(.205))
  dot(x,3.041,offset+.114,.731,grey.darkened(.205))
  arc(x,3.041,offset+.241,.735,.731,.057,ROCK)
 f=original
 # Rynek 19 returns 4.836 metres to the left of the adjoining wing.
 # Close the seam to the surveyed tile surface along both party walls.
 var sage=Color("abb782")
 box(-2.409,6.462,-.064,4.851,14.041,.409,sage)
 box(-4.865,11.521,4.122,.443,3.887,8.557,PINK)
 box(-2.416,1.896,.199,4.833,4.936,.167,grey)
 for y in [4.375,8.448,12.868]:step_band(-2.413,y,.295,4.817,LIME)
 for a in [-3.627,-1.267]:
  window(a,6.393,.323,1.268,2.283,LIME)
  window(a,10.22,.316,1.272,2.205,LIME)
  attic_recess(a)
  var before=f
  f=f*Transform3D(Basis.IDENTITY,Vector3(0.,0.,.235))
  blind_bay(a,1.025,2.644,grey)
  f=before
 for a in [-4.718,-2.419,-.144]:
  box(a,8.536,.284,.227,8.146,.269,LIME)
  for y in [4.679,7.986,8.827,12.126]:
   step_band(a,y,.343,.315,ROCK)
 for j in 10:
  m.box(pt(-2.409,13.318+.117*j,-.127-.201*j),Vector3(4.837,.067,.261),TERRA,1,0.,f.basis*Basis(Vector3.RIGHT,.529))
 if corner_only:
  f=original
  return
 # All three E08B faces now belong to zydowska.gd.
 f=original
 beam(Vector3(8.546,3.349,1.011),Vector3(8.559,3.742,1.741),.041,IRON,2)
 d.box(pt(8.559,3.933,1.741),Vector3(.228,.429,.227),d.lit,f.basis.get_euler().y)
 profile(8.559,4.099,1.741,[[.0,.21],[.079,.229],[.215,.055],[.29,.013]],IRON)
 for s in S:box(8.559+.117*s,3.932,1.855,.032,.42,.032,IRON)
 f=original*Transform3D(Basis(Vector3.UP,1.496),Vector3(8.834,0.,-1.618))
 # The block continues over the cadastral seam between D8DC and DC6E.
 # Keep the existing gabled roofs and both measured collision polygons.
 f=f.translated_local(Vector3(16.897,0.,.419))
 box(6.371,6.212,-.23,12.827,13.858,.497,RUSSET)
 box(6.371,1.806,.081,12.827,5.067,.183,grey)
 for y in [4.354,13.032]:step_band(6.371,y,.205,12.827,LIME)
 for i in 5:
  var x=1.293+2.544*i
  for y in [6.351,10.392]:window(x,y,.147,1.186,2.184,LIME,y<7.)
  blind_bay(x,1.065,2.627,grey)
 f=f.translated_local(Vector3(12.707,0.,.038))
 memorial_front(grey)
 kapitulna15()
 f=original

# Reuse the measured return, including its corner collider, in the local test.
func kapitulna15():
 var grey=Color("a29a8e")
 f=Transform3D(Basis(Vector3.UP,-2.97125),Vector3(261.408,FRONT[0][1],-175.331))
 box(4.884,6.372,-.153,9.831,13.831,.419,RUSSET)
 box(4.881,1.876,.082,9.829,5.027,.192,grey)
 for y in [4.354,13.032]:step_band(4.88,y,.184,9.828,LIME)
 for x in [1.672,4.873,8.005]:
  for y in [6.351,10.392]:
   window(x,y,.143,1.184,2.182,LIME,y<7.)
   box(x,y-1.651,.132,1.536,.548,.157,ROCK)
   box(x,y-1.651,.222,1.332,.399,.083,LIME)
   box(x,y-1.651,.263,1.168,.268,.067,RUSSET)
   dot(x,y-1.651,.304,.105,LIME,.046)
   for s in S:box(x+s*.369,y-1.651,.309,.354,.034,.051,LIME)
   if y<7.:
    step_band(x,y+1.611,.259,1.962,LIME)
    for s in S:
     box(x+s*.686,y+1.339,.271,.192,.305,.247,ROCK)
     box(x+s*.686,y+1.375,.39,.147,.207,.167,LIME)
  blind_bay(x,1.329,2.362,grey)
 d.barrier(pt(4.88,2.217,.073),Vector3(9.824,4.598,.531)).basis=f.basis

func attic_recess(x):
 box(x,12.141,.186,.812,.443,.117,LIME)
 box(x,12.146,.268,.687,.329,.074,IRON)
 box(x,12.146,.311,.046,.33,.041,ROCK)

func blind_bay(x,r,y,stone):
 for k in 23:
  var t=(k+.5)*PI/23.
  box(x+r*cos(t),y+r*sin(t),.223,.235 if k==11 else .196,2.*r*tan(PI/46.)-.008,.302,stone.darkened(.023*(k%4)),1,t)
 for k in 11:
  var h=.156+.317*k
  var edge=sqrt(maxf(.0,pow(r-.078,2.)-pow(maxf(.0,h+.153-y),2.)))
  if edge<.03:continue
  var n=4+k%2
  for i in n:
   box(x+edge*((i+.5)*2./n-1.),h,.113,2.*edge/n-.013,.307,.061,stone.darkened(.078+.033*((i+3*k)%5)))
 for side in S:
  box(x+side*r,y*.5,.221,.188,y,.296,stone)
  box(x+side*r,y,.242,.291,.122,.355,LIME)
 box(x,.055,.132,2.*r-.166,.173,.238,stone)

func memorial_front(grey):
 box(4.01,6.37,-.198,8.142,13.804,.383,Color("e59375"))
 box(4.02,1.821,.018,8.111,5.035,.112,grey.darkened(.21))
 for i in 4:
  var x=.153+2.565*i
  for k in 8:
   box(x,.004+.34*k,.19,.317,.332,.29,grey.darkened(.026*((k+i)%4)))
  box(x,2.526,.205,.415,.105,.389,LIME)
  box(x,.111,.201,.431,.388,.385,ROCK)
 for i in 25:
  var x=(i+.5)*8.08/25.
  box(x,4.041,.181,.318,.491,.261,grey.darkened(.021*(i%4)))
 for axis in [1.435,4.,6.565]:
  var center=axis==4.
  # Face joints are clipped against the circular head on every course.
  for row in 13:
   var y=-.166+row*.296
   var w=sqrt(maxf(.0,1.115*1.115-pow(maxf(.0,y+.142-2.529),2.)))
   if w<.04:continue
   var start=-w
   var edge=-.802-.34*(row%2)
   for k in 5:
    var stop=minf(w,edge+k*.729)
    if stop-start>.018:
     var tint=grey.darkened(.087+.031*((row*5+k*3)%5))
     box(axis+(start+stop)*.5,y,.093,stop-start-.011,.286,.043,tint)
     start=stop
  for k in 19:
   var t=(k+.5)*PI/19.
   var r=1.187
   var key=k==9
   var shade=grey.lightened(.065 if key else .016*(k%3))
   box(axis+r*cos(t),2.529+r*sin(t),.223,.232 if key else .178,.19,.372 if key else .29,shade,1,t)
   var dx=1.104*cos(t)
   var y0=2.529+1.11*sin(t)
   box(axis+dx,y0,.167,.093,.194,.161,grey.darkened(.22),1,t)
  for side in S:
   box(axis+side*1.066,1.12,.166,.081,2.835,.171,grey.darkened(.22))
  box(axis,.087,.136,2.134,.236,.234,grey.darkened(.28))
  if center:
   arc(axis,2.529,.141,1.02,1.014,.078,Color("884030"))
   for k in 27:
    var dx=(k-13)*.071
    var rise=sqrt(.954*.954-dx*dx)
    box(axis+dx,2.53+rise*.5,.135,.071,rise,.031,Color("a34436").darkened((k%5)*.021))
   box(axis,2.085,.146,1.287,.661,.047,LIME)
   plaque(axis,2.273,.176,"TARNÓW",.113,IRON)
   plaque(axis,2.094,.177,"STARE MIASTO",.085,IRON)
   plaque(axis,1.906,.178,"RYNEK   18",.071,IRON)
   relief(axis,3.051,.138,.26,GILD)
  else:
   box(axis,3.039,.137,.468,.435,.047,IRON)
   for j in 4:box(axis+(j-1.5)*.084,3.041,.157,.027,.421,.041,DARK)
 for x in [.067,7.934]:
  for j in range(4,13):
   box(x,.587+j*.927,.063,.193,.907,.168,ROCK)
   box(x,.192+j*.927,.126,.154,.039,.096,LIME)
 for x in [1.096,2.79,5.196,6.89]:
  window(x,6.351,.061,1.011,2.196,LIME)
  window(x,10.392,.057,1.063,2.139,LIME,false)
  box(x,4.944,.086,1.249,.565,.119,ROCK)
  box(x,4.959,.163,.967,.377,.062,LIME)
  relief(x,4.959,.192,.143,ROCK)
 for i in range(1,14):
  var x=i*.57
  arc(x,12.499,.082,.277,.137,.018,LIME,PI,TAU)
  dot(x-.26,12.467,.096,.043,LIME)
 box(3.993,5.861,.104,.874,.699,.159,IRON)
 plaque(3.993,5.996,.199,"RYNEK",.103,GILD)
 plaque(3.993,5.797,.199,"TARNÓW",.077,GILD)
 plaque(3.993,5.654,.199,"18",.079,GILD)
 dot(3.994,5.047,.167,.077,DARK)
 dot(4.022,5.179,.168,.069,DARK)
 for s in S:
  for i in 6:
   beam(Vector3(3.993,5.035-.008*i,.172),Vector3(3.993+s*(.285-.027*i),5.27-.055*i,.179),.027,DARK)
   beam(Vector3(3.993,4.997,.179),Vector3(3.993+s*.021*i,4.786+.014*i,.191),.02,DARK)
 relief(3.993,6.261,.207,.158,GILD)
 for y in [4.354,13.032]:step_band(4.004,y,.103,8.075,LIME)
 plaque(4.01,8.319,.246,"CENOTAPHIUM   YIDDISHER   HUIZ",.219,GILD)
 for x in [2.019,5.971]:dormer(x)
 for x in [.186,3.973,7.79]:urn(x,13.209,-.073,.937)
 profile(7.444,12.95,-.097,[[0.,.774],[.218,.851],[.382,.792],[2.102,.733],[2.143,.87],[2.332,.912]],RUSSET)
 profile(7.444,15.245,-.097,[[0.,.92],[.131,1.011],[.463,1.077],[.847,.879],[1.235,.47],[1.59,.195],[2.171,.091],[2.772,.012]],SLATE,2)
 for y in [13.147,15.08,15.191]:profile(7.444,y,-.097,[[0.,.856],[.077,.947],[.135,.897]],LIME)


func dormer(x):
 var outer=1.177
 box(x,13.672,-.279,outer*2.,1.263,.684,RUSSET)
 dot(x,14.242,-.164,outer,RUSSET,.493)
 arc(x,14.241,.156,outer,outer,.109,LIME)
 box(x,13.681,.147,1.166,1.168,.095,DARK)
 dot(x,14.213,.152,.584,DARK,.117)
 arc(x,14.213,.254,.648,.657,.061,ROCK)
 for s in S:
  box(x+s*.978,13.773,.186,.154,1.378,.217,LIME)
  box(x+s*.975,14.398,.202,.328,.113,.28,ROCK)
  arc(x+s*1.374,14.081,.128,.26,.312,.046,LIME,PI*.24,PI*1.81)
 relief(x,15.029,.146,.169,LIME)
 box(x,13.552,.222,.056,1.04,.046,IRON)
 for k in 13:box(x+(k-6)*.131,13.351,.332,.024,.512,.028,IRON)
 box(x,13.61,.327,1.678,.036,.051,IRON)

func buttress(x,width,depth):
 # Dressed stone in tapered courses. The collision follows the angled front.
 var h=4.748
 var slope=atan((depth-.18)/h)
 if address==19:
  var base=d.barrier(pt(x,.087,depth*.5),Vector3(width+.104,.231,depth+.106))
  base.basis=f.basis
  base.name="Rynek_19_Buttress"
  var points=PackedVector3Array()
  for side in S:
   for y in [0.,h]:
    for z in [0.,lerpf(depth+.047,.227,y/h)]:
     points.append(Vector3(side*width*.5,y-.087,z-depth*.5))
  var hull=CollisionShape3D.new()
  hull.shape=ConvexPolygonShape3D.new()
  hull.shape.points=points
  base.add_child(hull)
 else:
  var bar=d.barrier(pt(x,h*.39,depth*.365),Vector3(width,h*.839,depth*.678))
  bar.basis=f.basis
 for j in 11:
  var y0=h*j/11.
  var y1=h*(j+1)/11.
  var lower=lerpf(depth,.18,j/11.)
  var upper=lerpf(depth,.18,(j+1)/11.)
  var tint=Color("cbbb9d").darkened(.087*rng.randf()+.132*(1.-j/11.))
  var pitch=f.basis*Basis(Vector3.RIGHT,-slope)
  var seam=(-.21 if j%2==0 else .19)*width
  m.box(pt(x+seam,(y0+y1)*.5,(upper+lower)*.5+.042),Vector3(.013,(y1-y0)/cos(slope),.009),tint.darkened(.35),1,0.,pitch)
  m.box(pt(x,y0+.009,lower+.042),Vector3(width,.015,.013),tint.darkened(.33),1,0.,pitch)
  m.box(pt(x,(y0+y1)*.5,(upper+lower)*.5),Vector3(width,(y1-y0)/cos(slope)-.007,.085),tint,1,0.,f.basis*Basis(Vector3.RIGHT,-slope))
  for s in S:
   box(x+(width*.5+.002)*s,y0+.006,lower*.5,.012,.014,lower+.051,tint.darkened(.31))
   var edge=x+width*.5*s
   m.layer(1).quad(pt(edge,y0,-.153),pt(edge,y1,-.153),pt(edge,y1,upper),pt(edge,y0,lower),f.basis.x*s,tint.darkened(.111))
 box(x,4.76,.025,width,.082,.376,ROCK)
 box(x,.087,depth*.5,width+.104,.231,depth+.106,ROCK)

func portal20():
 # Museum arcade. Keep all fittings on the recessed wall.
 var oak=Color("4b2b21")
 var trim=Color("cdbda4")
 var ink=Color("251e1a")
 var x=1.496
 var spring=2.485
 box(x,1.235,-3.716,1.86,2.52,.209,oak)
 dot(x,spring,-3.704,.952,ink,.21)
 for side in S:
  var cx=x+side*.458
  box(cx,1.183,-3.613,.899,2.361,.038,oak.darkened(.21))
  for half in S:
   for row in range(-1,6):
    var low=maxf(0.,-.2*row)
    var high=minf(.447,1.154-.2*row)
    if high-low<.012:continue
    for end in S:
     var a=Vector3(cx+half*low,1.183+end*(.2*row+low),-3.579)
     var b=Vector3(cx+half*high,1.183+end*(.2*row+high),-3.579)
     box((a.x+b.x)*.5,(a.y+b.y)*.5,a.z,a.distance_to(b),.127,.052,oak.lightened(.018*posmod(row,3)),1,half*end*PI*.25)
     if row>0:dot(a.x+half*.058,a.y+end*.056,-3.544,.012,ink,.018)
  box(x+side*1.019,1.175,-3.641,.213,2.617,.237,trim)
  box(x+side*1.015,.181,-3.594,.262,.376,.239,ROCK)
  box(x+side*.902,1.184,-3.559,.046,2.37,.056,ink)
 box(x,1.185,-3.55,.043,2.363,.045,ink)
 box(x,2.421,-3.558,1.833,.128,.09,oak)
 box(x,2.49,-3.54,1.84,.041,.093,ink)
 arc(x,spring,-3.558,.919,.919,.04,ink)
 for r in [.944,1.015,1.122]:
  arc(x,spring,-3.624,r,r,.083 if r==1.015 else .046,trim if r!=1.122 else ROCK)
 # Intersect 45-degree bars with the half disc and the transom.
 for i in range(-5,4):
  var b=.237*i
  var q=sqrt(2.*.901*.901-b*b)
  var lo=maxf(.006,(q*-1.-b)*.5)
  var hi=(q-b)*.5
  if hi<=lo:continue
  for s in S:
   beam(Vector3(x+s*(lo+b),spring+lo,-3.568),Vector3(x+s*(hi+b),spring+hi,-3.568),.014,ink,2,6)
 box(x+.084,1.177,-3.537,.059,.322,.096,ink)
 dot(x+.084,1.249,-3.472,.033,ink,.081,2)
 for y in [1.029,1.338]:dot(x+.084,y,-3.477,.044,ink)
 beam(Vector3(x+.084,1.249,-3.439),Vector3(x+.289,1.258,-3.439),.022,ink,2)
 dot(x+.27,1.257,-3.436,.034,ink)
 box(x,.092,-3.565,1.896,.203,.367,ROCK)
 box(x,.161,-3.556,1.925,.061,.408,trim)
 barred20(3.256,1.954,.621,1.263,3,5,true)
 box(3.191,2.969,-3.658,1.16,.154,.242,trim)
 box(3.191,3.051,-3.653,1.21,.062,.285,LIME)
 plaque(3.084,3.343,-3.617,"Nro 101",.166,Color("624631"))
 barred20(3.447,.39,.472,.49,3,2,true)
 box(3.447,.234,-3.494,.49,.287,.047,trim)
 barred20(6.11,1.958,1.055,1.334,5,6,false)
 mural20()

func barred20(x,y,w,h,n,v,stone):
 var iron=Color("29231f")
 box(x,y,-3.744,w+.218,h+.207,.125,ROCK if stone else Color("ad8d65"))
 box(x,y,-3.672,w+.051,h+.052,.054,iron)
 d.box(pt(x,y,-3.629),Vector3(w-.073,h-.091,.016),d.panes[0],f.basis.get_euler().y)
 if not stone:box(x,y,-3.597,.042,h,.052,WOOD)
 for s in S:
  box(x+s*(w*.5+.052),y,-3.624,.091,h+.135,.192,LIME if stone else ROCK)
  box(x,y+s*(h*.5+.047),-3.618,w+.236,.106,.227,LIME if stone else ROCK)
 for k in n+1:box(x+w*(float(k)/n-.5),y,-3.547,.022,h,.033,iron,2)
 for j in v+1:box(x,y+h*(float(j)/v-.5),-3.521,w,.024,.036,iron,2)

func mural20():
 var red=Color("a75f41")
 var grey=Color("675345")
 var sand=Color("d4b68a")
 box(6.,2.012,-3.77,3.927,4.264,.066,sand)
 for s in S:
  var x=6.11+1.422*s
  var prev=[]
  for j in 71:
   var y=.033+j*.053+(.932 if s<0. else 0.)
   if y>3.625:break
   var w=.801+.127*cos(j*.131)+.051*sin(j*2.311)
   var row=[]
   for k in 12:
    var u=x+(float(k)/11.-.5)*w+.064*sin(j*.319+k*.47)
    row.append(pt(u,y+.023*sin(j*.429+k*3.),-3.734))
    if k and j:
     var shade=.48+.168*sin(j*.524+k*.437)+.16*cos(k*1.487+j*.186)+.095*cos(j*3.+k)
     m.layer(1).quad(prev[k-1],prev[k],row[k],row[k-1],f.basis.z,red.lerp(sand,shade))
   prev=row
   if j%2==0:
    box(x+.315*cos(j*3.1),y,-3.723,.079+.045*cos(j),.028,.007,sand.lerp(red,.357),1,sin(j)*.82)
  arc(x,3.012,-3.717,.398,.401,.036,grey,0.,PI)
  arc(x-.219*s,3.428,-3.71,.19,.177,.026,grey,PI*.21,PI*1.61)
  for j in 3:box(x,2.901+j*.081,-3.712,.704,.052,.009,grey,1,s*.316)
 for k in 19:
  var t=k*PI/18.
  beam(Vector3(6.11+.481*cos(t),3.397+.481*sin(t),-3.721),Vector3(6.11+.669*cos(t),3.397+.669*sin(t),-3.721),.035,red)
  if k%3==0:dot(6.11+.721*cos(t),3.397+.721*sin(t),-3.72,.035,grey)
 for i in 28:
  var h=(i+.5)*.018
  box(6.11,3.397+h,-3.733,2.*sqrt(.515*.515-h*h),.021,.009,grey.lightened(.05*sin(i*2.)))
 arc(6.11,3.397,-3.701,.537,.537,.042,red)

static func check20(space):
 var r=FRONT[2]
 var frame=Transform3D(Basis(Vector3.UP,r[4]),Vector3(r[0],r[1],r[2]))
 var rear=[]
 var clear=[]
 var good=true
 for pair in [[1.496,-3.436],[3.256,-3.494],[6.11,-3.494]]:
  for dx in [-.182,0.,.182]:
   for y in [1.459,1.763,2.184]:
    var x=pair[0]+dx
    var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(frame*Vector3(x,y,-1.),frame*Vector3(x,y,-4.21),1))
    var depth=(frame.affine_inverse()*hit.position).z if hit else 0.
    rear.append(depth)
    if not hit or hit.collider.name!="MarketContact_20" or absf(depth-pair[1])>.002:good=false
 for test in [[1.496,.153,-3.352],[3.447,.39,-3.47]]:
  for dx in [-.148,0.,.148]:
   var u=test[0]+dx
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(frame*Vector3(u,test[1],-3.18),frame*Vector3(u,test[1],-4.),1))
   var depth=(frame.affine_inverse()*hit.position).z if hit else 0.
   rear.append(depth)
   if not hit or hit.collider.name!="MarketContact_20" or absf(depth-test[2])>.002:good=false
 var piers=[]
 for x in [.621,4.104,7.443]:
  for dx in [-.334,0.,.334]:
   for test in [[.387,.545],[.82,.5695],[1.231,.177],[1.967,.2595],[2.491,.177]]:
    var u=x+dx
    var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(frame*Vector3(u,test[0],1.61),frame*Vector3(u,test[0],-.82),1))
    var depth=(frame.affine_inverse()*hit.position).z if hit else -9.
    piers.append(depth)
    if not hit or hit.collider.name!="MarketContact_20" or absf(depth-test[1])>.002:good=false
 print("TW_R20_PIERS ",JSON.stringify(piers))
 var capsule=CapsuleShape3D.new()
 capsule.radius=.31
 capsule.height=1.79
 var query=PhysicsShapeQueryParameters3D.new()
 query.collision_mask=1
 query.shape=capsule
 var tracks=[]
 for z in [-1.22,-1.92,-2.62]:tracks.append([Vector3(.51,0.,z),Vector3(7.46,0.,z),30])
 for x in [2.26,5.972]:
  for dx in [-.433,0.,.433]:tracks.append([Vector3(x+dx,0.,1.4),Vector3(x+dx,0.,-2.861),19])
 for track in tracks:
  var count=0
  for i in track[2]:
   var p=frame*track[0].lerp(track[1],float(i)/(track[2]-1))
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*1.24,p-Vector3.UP*1.17,1))
   if hit.is_empty() or hit.normal.y<.85 or absf(hit.position.y-p.y)>.57:continue
   query.transform=Transform3D(Basis.IDENTITY,hit.position+Vector3.UP*.976)
   if space.intersect_shape(query,1).is_empty():count+=1
  clear.append(count)
  if count!=track[2]:good=false
 print("TW_R20_PROFILE ",JSON.stringify([rear,clear]))
 return good

func gallery():
 var n=address
 var base_color=Color("d9cdb6") if n==21 else (Color("cfb797") if n==20 else Color("cdad97"))
 box(L*.5,2.38,-3.873,L,5.699,.164,base_color)
 for x in [.138,L*.5,L-.138]:
  box(x,2.109,-3.738,.206,4.63,.32,ROCK)
  box(x,3.98,-3.612,.395,.215,.376,LIME)
 if n==20:
  rng.randf() # Retain the former single glass draw before the adjoining house.
  portal20()
 for i in (0 if n==20 else 2):
  var door=i==1
  var x=L*([.254,.704][i] if n==21 else [.251,.75][i])
  if door:
   box(x,1.176,-3.749,1.579,2.611,.132,WOOD)
   dot(x,2.416,-3.749,.797,WOOD,.131)
   arc(x,2.416,-3.594,.874,.874,.125,ROCK)
   for s in S:
    box(x+s*.88,1.161,-3.607,.191,2.534,.293,ROCK)
    box(x+s*.362,1.155,-3.664,.682,2.341,.069,DARK if n==21 else WOOD.darkened(.273))
    for k in 4:
     box(x+s*.357,.339+.512*k,-3.612,.521,.431,.071,WOOD.darkened(.377 if n==21 else .117))
    box(x+s*.079,1.182,-3.527,.043,.423,.059,GILD,2)
   for j in 9:
    var t=j*PI/8.
    beam(Vector3(x,2.423,-3.608),Vector3(x+.734*cos(t),2.423+.734*sin(t),-3.608),.021,GILD)
   plaque(x,2.322,-3.524,"MUZEUM" if n==21 else "19",.17,LIME)
  else:
   var count=2 if n==21 else 1
   for j in count:
    var a=x+(j-.5*(count-1))*2.176
    window(a,1.963,-3.719,.771,1.166,ROCK,false)
    for k in 5:box(a+(k-2)*.154,1.943,-3.498,.031,1.385,.066,IRON)
    for k in 3:box(a,1.956+(k-1)*.37,-3.477,.943,.037,.063,IRON)
   box(x,1.038,-3.684,.544,.266,.144,IRON)
   plaque(x,1.037,-3.595,str(n),.126,GILD)
 if n==21:
  for u in [L*.254-1.088,L*.254+1.088,L-1.071]:
   box(u,1.235,-3.636,1.194,.098,.414,LIME)
   box(u,1.145,-3.664,1.028,.083,.234,ROCK)
   box(u,2.697,-3.636,1.132,.144,.291,LIME)
   for s in S:
    box(u+s*.473,1.951,-3.618,.103,1.349,.228,LIME)
    for y in [1.587,2.325]:dot(u+s*.41,y,-3.45,.039,IRON,.04)
  for s in S:box(L*.5+s*.131,2.076,-3.617,.058,4.075,.127,LIME)
  box(L*.5,.252,-3.614,.417,.599,.284,ROCK)
  beam(Vector3(L-.055,.051,.451),Vector3(L-.055,10.278,.451),.077,IRON,2)
  beam(Vector3(L-.055,3.503,.481),Vector3(L-.055,3.722,1.128),.039,IRON,2)
  d.box(pt(L-.055,3.991,1.127),Vector3(.284,.586,.291),d.lit,f.basis.get_euler().y)
  profile(L-.055,4.264,1.127,[[.0,.243],[.069,.263],[.241,.063],[.361,.031]],IRON)
  for s in S:box(L-.055+s*.145,3.987,1.274,.027,.591,.027,IRON)
  window(L-1.071,1.97,-3.73,.733,1.165,ROCK,false)
  for j in 6:box(L-1.071+(j-2.5)*.136,1.973,-3.543,.031,1.313,.064,IRON)
 for x in ([] if n==20 else [L*.5,L-.164]):
  for course in [[.758,.173,.463],[.654,.671,.553],[.586,1.397,.931],[.736,1.971,.158],[.816,2.097,.143]]:
   box(x,course[1],-.227,course[0],course[2],.796,ROCK)
 var lamp=OmniLight3D.new()
 lamp.position=pt(L*.492,3.778,-2.445)
 lamp.omni_range=5.81
 lamp.light_color=Color("ffcea3")
 lamp.light_energy=2.28
 lamp.distance_fade_enabled=true
 lamp.distance_fade_begin=27.
 lamp.distance_fade_length=13.
 d.add_child(lamp)
 beam(Vector3(L*.492,4.948,-2.445),Vector3(L*.492,4.114,-2.445),.029,IRON)
 d.box(pt(L*.492,4.009,-2.445),Vector3(.171,.216,.171),d.lit,f.basis.get_euler().y)
 step_band(L*.5,9.918,.117,L,LIME)

func wall_light19(x):
 var black=Color("2d2926")
 box(x,7.99,.079,.087,.309,.405,black)
 beam(Vector3(x,7.881,.169),Vector3(x,8.068,.469),.026,black)
 dot(x,8.178,.469,.118,Color("d9d4c2"),.157)
 arc(x,8.178,.557,.128,.144,.019,black,0.,TAU)
 for s in S:box(x+s*.115,8.178,.472,.022,.146,.164,black)
 profile(x,8.263,.469,[[0.,.134],[.045,.139],[.098,.041],[.151,.012]],black)

func cross_window19(x,y,side_wall=false):
 if side_wall:box(x,7.375,.054,1.726,3.535,.218,PINK)
 window(x,y,.181,1.239,2.532,LIME,false)
 for s in S:box(x+s*.763,y,.22,.059,2.894,.104,LIME)
 box(x,y+1.414,.22,1.591,.063,.104,LIME)
 box(x,y-1.304,.293,1.826,.051,.435,IRON)
 box(x,y-1.397,.253,1.716,.128,.344,LIME)
 for i in [-1,1]:
  box(x+i*.288,y,.339,.014,2.417,.025,PALE19)
 for i in 8:
  box(x,y-1.11+i*.32,.339,1.156,.014,.026,PALE19)
 box(x,y+.376,.357,1.261,.109,.066,DARK)
 box(x,y,.357,.066,2.506,.066,DARK)
 for side in S:wall_light19(x+side*1.217)

const PALE19=Color("cabfad")
const KILN19=Color("783931")
const GOLD19=Color("c79a43")
const BROWN19=Color("291b1c")

func attic_light19(x,y):
 # A shallow segment in brick above a single dark pane.
 box(x,y,.324,.784,.923,.092,BROWN19)
 box(x,y-.038,.377,.652,.785,.026,Color("495463"))
 box(x,y-.493,.4,.832,.057,.237,IRON)
 for i in 11:
  var u=(i-5)*.084
  box(x+u,y+.518-.446*u*u,.344,.079,.153,.104,KILN19.lightened(.084 if i%2 else .02),1,-.85*u)
 box(x,y-.056,.395,.012,.761,.014,PALE19)
 for s in S:
  arc(x+.067*s,y-.062,.401,.168,.184,.011,GOLD19,-.45,TAU-.69)
  for i in 4:
   beam(Vector3(x+s*(.042+i*.04),y+.034,.408),Vector3(x+s*(.115+i*.041),y+.152-i*.023,.411),.017,GOLD19)
 relief(x,y-.046,.407,.123,GOLD19)
 dot(x,y+.124,.411,.043,GOLD19)

func attic19(width:float,count:int):
 # The street and return share the corner pier. Finish both cornices
 # past the wall so there is no slit where the two faces meet.
 box(width*.5,11.027,.023,width,2.273,.497,KILN19)
 box(width*.5,12.663,.032,width,.978,.332,KILN19)
 for row in 36:
  var y=10.063+.082*row
  var z=.275 if y<12.193 else .202
  box(width*.5,y,z,width,.009,.017,BROWN19)
  for j in floori(width/.256):
   var x=.082+.256*j+.128*(row%2)
   box(x,y+.041,z,.011,.078,.016,BROWN19)
 step_band(width*.5,12.242,.265,width+.067,LIME)
 step_band(width*.5,13.239,.216,width+.09,LIME)
 for y in [12.259,13.302]:
  box(width*.5,y,.311,width+.135,.074,.566,KILN19)
  for i in roundi(width/.246):
   beam(Vector3(i*.246,y+.028,.075),Vector3(i*.246,y+.027,.607),.049,TERRA,1,7)
 for i in count:
  var x=.412+(width-.824)*i/(count-1.)
  box(x,12.476,.33,.352,.211,.342,LIME)
  box(x,12.764,.271,.221,.683,.228,LIME)
  profile(x,12.521,.39,[[0.,.127],[.059,.165],[.206,.197],[.273,.177],[.354,.086],[.478,.153],[.516,.181]],LIME)
  for j in 5:arc(x,12.67,.565,.021+j*.024,.147,.011,ROCK,-1.23,1.284)
  box(x,13.046,.34,.331,.089,.383,LIME)
  var scale=1.16 if i in [0,count-1] else 1.
  for part in [[.061,.554,.123],[.163,.347,.107],[.281,.236,.195],[.419,.387,.096],[.488,.451,.059],[.562,.144,.087],[.625,.084,.071]]:
   box(x,13.338+part[0]*scale,.215,part[1]*scale,part[2]*scale,part[1]*scale,LIME)

func oval19(x,y,z,w,h,color):
 for i in 40:
  var a=TAU*i/40.
  var b=TAU*(i+1)/40.
  m.layer(1).quad(pt(x,y,z),pt(x+w*cos(a),y+h*sin(a),z),pt(x+w*cos(b),y+h*sin(b),z),pt(x,y,z),f.basis.z,color)

func lion19(x,y):
 # Gilt winged lion with book, following the 2021 photograph.
 oval19(x,y,.28,.559,.449,LIME)
 oval19(x,y,.291,.474,.374,BROWN19)
 arc(x,y,.284,.498,.403,.026,LIME,0.,TAU)
 for side in S:
  for t in S:
   arc(x+.419*side,y+.289*t,.273,.139,.111,.039,LIME,0.,TAU)
   relief(x+.479*side,y+.293*t,.299,.082,LIME)
  relief(x+.616*side,y+.054,.271,.123,LIME)
  relief(x,y+.472*side,.271,.111,LIME)
 var gold=GOLD19
 box(x,y-.218,.315,.68,.019,.042,gold)
 oval19(x+.031,y+.022,.313,.191,.087,gold)
 dot(x-.163,y+.064,.332,.105,gold,.058)
 for j in 9:
  var t=j*.697
  dot(x-.163+.089*cos(t),y+.064+.089*sin(t),.353,.021,Color("a7732a"))
 for side in S:dot(x-.163+side*.038,y+.078,.366,.009,DARK)
 for j in 6:
  beam(Vector3(x-.083,y+.071+.019*j,.321),Vector3(x+.124+.031*j,y+.111+.027*j,.321),.016,gold)
 for u in [-.122,.096,.224]:
  beam(Vector3(x+u-.039,y+.021,.329),Vector3(x+u+.013,y-.092,.329),.036,gold)
  beam(Vector3(x+u+.013,y-.092,.329),Vector3(x+u,y-.185,.329),.024,gold)
  box(x+u-.012,y-.192,.33,.076,.031,.039,gold)
 box(x-.264,y-.133,.329,.144,.154,.038,gold)
 for j in 3:box(x-.264,y-.098-.037*j,.352,.109,.012,.014,BROWN19)
 arc(x+.243,y-.068,.317,.045,.112,.011,gold,-PI*.5,PI*.541)
 plaque(x,4.489,.17,"A.D. 1565",.108,DARK)
 plaque(x,4.343,.17,"AB IMIS 1997",.074,DARK)

static func check19(space):
 var r=FRONT[1]
 var frame=Transform3D(Basis(Vector3.UP,r[4]),Vector3(r[0],r[1],r[2]))
 var slopes=[]
 var rear=[]
 var clear=[]
 var good=true
 for off in [-.42,0.,.42]:
  for y in [.34,.95,1.67,2.38,3.54,4.27]:
   var u=r[3]-.265+off
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(frame*Vector3(u,y,3.),frame*Vector3(u,y,-.4),1))
   var depth=(frame.affine_inverse()*hit.position).z if hit else -1.
   slopes.append(depth)
   if not hit or hit.collider.name!="Rynek_19_Buttress" or absf(depth-(2.515-2.288*y/4.748))>.008:good=false
 for i in 3:
  var u=r[3]*[.251,.37,.75][i]
  for y in [.47,1.43,2.03]:
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(frame*Vector3(u,y,1.5),frame*Vector3(u,y,-4.18),1))
   var depth=(frame.affine_inverse()*hit.position).z if hit else 0.
   rear.append(depth)
   if not hit or hit.collider.name!="MarketContact_19" or absf(depth-[-3.51,-3.791,-3.567][i])>.002:good=false
 for z in [-1.32,-1.93]:
  for y in [.38,1.77]:
   clear.append(space.intersect_ray(PhysicsRayQueryParameters3D.create(frame*Vector3(.82,y,z),frame*Vector3(r[3]-.81,y,z),1)).is_empty())
 print("TW_R19_PROFILE ",JSON.stringify([slopes,rear,clear]))
 return good and not false in clear

func mercury():
 buttress(L-.265,1.185,2.468)
 attic19(L,6)
 for x in [L*.27,L*.71]:
  attic_light19(x,11.12)
  cross_window19(x,7.653)
 for y in [12.242,13.239]:
  step_band(L+.316,y-.005,.246,.634,LIME)
 for y in [12.259,13.302]:
  box(L+.32,y+.004,.31,.642,.074,.579,KILN19)
 box(L+.214,9.831,.193,.436,.191,.398,LIME)
 box(L*.5,7.133,.06,L,5.93,.176,PINK)
 lion19(L*.454,5.447)
 var original=f
 f=f*Transform3D(Basis(Vector3.UP,PI*.5),Vector3(L,0.,0.))
 attic19(8.367,5)
 attic_light19(2.46,11.12)
 step_band(4.186,9.918,.117,8.372,LIME)
 var before_return=rng.state
 cross_window19(2.46,7.443,true)
 rng.state=before_return
 relief(2.46,5.757,.073,.193,LIME)
 dot(2.46,5.757,.149,.075,GOLD19)
 f=original

func heraldry():
 box(L*.5,11.343,.039,L,2.853,.54,LIME)
 for i in 4:
  var x=L*(i+.5)*.25
  var w=.739 if i in [0,3] else 1.063
  box(x,11.099,.329,w,1.383,.066,OCHRE)
  dot(x,11.74,.337,w*.5,OCHRE,.059)
  arc(x,11.74,.386,w*.5,w*.5,.065,ROCK)
  for s in S:box(x+s*(w*.5+.058),11.013,.39,.113,1.551,.124,ROCK)
 for i in 5:
  var x=.196+(L-.392)*i/4.
  box(x,11.532,.344,.212,2.174,.247,LIME)
  box(x,12.969,.077,.32,.721,.419,LIME)
  for s in S:
   arc(x+.449*s,12.989,.211,.377,.452,.109,LIME,PI if s>0. else PI*1.5,PI*1.5 if s>0. else TAU)
  for s in S:
   for j in 8:
    box(x+s*(.186+.044*j),13.227-j*.068,.084,.093,.173,.339,LIME)
  urn(x,13.238,.066,1.182)
 step_band(L*.5,12.68,.288,L,LIME)
 box(L*.5,10.231,.392,L,.438,.223,LIME)
 box(L*.5,10.431,.459,L,.068,.296,TERRA)
 piers20()
 # Back the original window voids after retiring the old joinery.
 box(L*.5,6.943,-.053,L,4.71,.32,Color("dfbd82"))
 var sepia=Color("926644")
 for x in [L*.125,L*.875]:
  box(x,10.759,.387,.096,.313,.033,Color("3a2920"))
 box(L*.5,9.638,.121,L,.714,.323,LIME)
 step_band(L*.5,9.365,.254,L,LIME)
 for k in 69:box(.049+k*.116,9.189,.216,.063,.078,.147,ROCK)
 box(L*.5,6.359,.117,L,.081,.086,FRESCO)
 box(L*.5,4.118,.185,L,.063,.085,sepia)
 for a in [[.08,9.41],[.759,9.04]]:
  profile(a[0],a[1]-.349,.417,[[0.,.068],[.259,.131],[.308,.159],[.332,.12]],IRON,2)
  beam(Vector3(a[0],a[1]-.346,.417),Vector3(-.052,a[1]-.548,.45),.061,IRON,2)
 for x in [L*.303,L*.673]:
  sash20(x,sepia)
 var mid=L*.488
 oval19(mid,7.526,.205,.211,.369,FRESCO)
 oval19(mid,7.526,.213,.177,.317,Color("c49f71"))
 for s in S:
  for t in S:arc(mid+.144*s,7.528+t*.327,.217,.064,.062,.015,FRESCO,-.84,PI*1.635)
  box(mid+.215*s,7.526,.211,.027,.408,.018,FRESCO)
 elephant20(L*.522,4.965)

func sash20(x,sepia):
 var ash=Color("cac0a9")
 var iron=Color("382d26")
 box(x,6.161,.164,2.371,.399,.088,Color("b98757"))
 box(x,7.426,.154,2.268,2.167,.092,Color("ba8755"))
 for s in S:
  for i in 5:box(x+s*(.948+i*.041),7.427,.211,.012,1.874,.013,sepia)
  for v in [6.453,8.361]:
   box(x+s*1.032,v,.219,.268,.064,.046,sepia)
   arc(x+s*1.021,v+.067,.223,.083,.061,.019,sepia,0.,TAU)
  arc(x+s*.763,8.811,.229,.113,.082,.021,sepia,0.,TAU)
  box(x+s*.997,8.781,.216,.474,.092,.032,FRESCO,1,-s*.298)
  arc(x+s*.242,8.722,.242,.193,.162,.026,sepia)
  arc(x+s*.306,5.864,.214,.127,.089,.023,sepia,0.,TAU)
  arc(x+s*.525,6.031,.22,.331,.247,.025,sepia,PI*1.126,PI*1.856)
  arc(x+s*.872,5.894,.225,.056,.049,.016,sepia,0.,TAU)
 box(x,8.677,.23,2.416,.079,.063,sepia)
 box(x,7.408,.234,1.878,2.057,.198,LIME)
 box(x,7.312,.327,1.476,1.744,.103,iron)
 var pane=d.panes[1 if rng.randf()<.235 else 0]
 for s in S:
  var cx=x+s*.384
  for row in [[6.952,.873],[7.829,.582]]:
   var y=row[0]
   var h=row[1]
   d.box(pt(cx,y,.389),Vector3(.581,h,.017),pane,f.basis.get_euler().y)
   box(cx,y,.404,.027,h,.028,iron)
   box(cx,y,.405,.577,.024,.027,iron)
  box(x+s*.817,7.328,.381,.148,1.917,.172,ash)
 box(x,7.316,.414,.126,1.758,.163,ash)
 box(x,7.46,.414,1.561,.143,.163,ash)
 box(x,8.236,.361,1.881,.173,.205,ash)
 step_band(x,8.483,.302,1.996,LIME)
 box(x,6.391,.338,2.026,.117,.415,ROCK)
 box(x,6.453,.363,2.041,.033,.438,iron)

func elephant20(x,y):
 var grey=Color("756960")
 var shadow=Color("554a43")
 var skin=Color("908071")
 box(x,y-.399,.205,.746,.52,.085,grey)
 box(x,y-.392,.261,.633,.407,.045,skin)
 box(x,y-.392,.292,.571,.333,.028,grey)
 # The small inscription is only partly legible in the source.
 for i in 3:
  var count=[5,9,7][i]
  for j in count:
   box(x+(j-.5*(count-1))*.042,y-.312-.081*i,.311,.024,.029+.004*cos(j),.008,shadow)
 for i in 3:box(x,y-.131+.043*i,.197,.846+.172*i,.047,.148,skin.lightened(i*.063))
 box(x,y-.019,.198,1.321,.043,.202,shadow)
 for s in S:
  arc(x+s*.392,y-.241,.22,.077,.089,.025,grey,-PI*.24,PI*1.57)
  arc(x+s*.401,y-.333,.218,.048,.066,.016,grey,PI,TAU)
 # Projected side view, ears, tusks, curled trunk and raised tail.
 for j in 4:
  var u=x+[-.277,-.142,.166,.271][j]
  var tint=skin if j%2 else grey
  var z=.234+.007*j
  var dx=[-.087,-.023,.022,.031][j]
  box(u+dx*.5,y+.163,z,.083,.301,.025,tint,1,dx*3.18)
  oval19(u+dx-.012,y+.031,z+.015,.064,.03,tint)
 oval19(x-.012,y+.438,.271,.371,.211,skin)
 oval19(x+.136,y+.459,.275,.208,.213,skin)
 oval19(x+.231,y+.378,.279,.133,.161,skin)
 oval19(x-.26,y+.416,.276,.174,.197,skin)
 for j in 4:
  arc(x+.107,y+.441,.286,.148+j*.037,.103+j*.04,.005,grey,.146,1.714)
 arc(x-.012,y+.433,.284,.364,.194,.009,grey,.064,PI*.793)
 oval19(x-.143,y+.433,.289,.124,.151,grey)
 oval19(x-.157,y+.441,.297,.098,.127,skin)
 arc(x-.144,y+.449,.301,.09,.121,.007,shadow,PI*.821,PI*1.624)
 oval19(x-.339,y+.448,.306,.019,.013,shadow)
 oval19(x-.345,y+.451,.31,.005,.004,LIME)
 for i in 12:
  var cy=y+.372-.022*i
  var u=x-.397-.018*sin(i*.21)
  oval19(u,cy,.299,.051-.0027*i,.041,skin)
  if i%2==0:box(u,cy,.305,.057,.006,.007,grey)
 arc(x-.478,y+.116,.301,.067,.068,.018,grey,PI*.925,TAU)
 for s in S:
  arc(x-.441,y+.389+s*.022,.321,.135,.119,.012,ROCK,PI*1.32,PI*1.94)
 arc(x+.361,y+.334,.281,.04,.143,.01,grey,-.253,1.424)
 arc(x+.436,y+.292,.283,.039,.037,.009,grey,PI,TAU+.319)

func piers20():
 var wall=Color("dfbd82")
 var paint=Color("87593f")
 var trim=Color("ac7850")
 var light=Color("c79c70")
 var stone=Color("b8ab96")
 var spring=2.009
 var r=1.193
 var crown=3.665
 box(L*.5,4.132,.071,L,.934,.206,wall)
 for x in [2.351,5.866]:
  for j in 36:
   var a=j*PI/36.
   var b=(j+1)*PI/36.
   var ax=x+r*cos(a)
   var bx=x+r*cos(b)
   var ay=spring+1.516*sin(a)
   var by=spring+1.516*sin(b)
   m.layer(1).quad(pt(ax,ay,.174),pt(bx,by,.174),pt(bx,crown,.174),pt(ax,crown,.174),f.basis.z,wall)
   m.layer(1).quad(pt(ax,ay,.174),pt(bx,by,.174),pt(bx,by,-.627),pt(ax,ay,-.627),f.basis*Vector3(-cos(a),-sin(a),0.),stone)
  arc(x,spring,.186,r+.036,1.551,.032,trim)
  arc(x,spring,.19,r+.094,1.619,.011,paint)
  for s in S:arc(x+.089*s,3.713,.198,.067,.096,.021,trim)
  oval19(x,3.754,.211,.054,.126,trim)
 box(L*.5,3.667,.193,L,.039,.022,trim)
 for pair in [[0.,1.158],[3.544,4.673],[7.059,L]]:
  var w=pair[1]-pair[0]
  var x=pair[0]+w*.5
  box(x,2.837,-.226,w,1.656,.8,wall)
  box(x,.963,-.221,w-.019,2.189,.797,stone)
  for j in 4:box(x,.294+j*.416,.183,w-.029,.012,.014,ROCK)
  # Dress the shared survey foot without removing either neighbour.
  var left=pair[0]-(.281 if x<1. else .017)
  var right_edge=pair[1]+(.281 if x>6. else .017)
  var base_x=(left+right_edge)*.5
  var span=right_edge-left
  box(base_x,.369,-.046,span,.876,1.182,ROCK)
  box(base_x,.827,-.036,span+.036,.074,1.211,LIME)
  for j in 2:box(base_x,.326+j*.291,.547,span,.014,.009,stone.darkened(.088))
  box(x,1.886,-.21,w+.037,.106,.881,ROCK)
  box(x,1.973,-.21,w+.082,.071,.939,LIME)
  for s in S:
   for j in 3:
    var angle=0. if s<0. else PI
    arc(x+s*(w*.5-.017),1.366,.197,.082+j*.039,.449,.012,stone.darkened(.13 if j==1 else .043),angle-PI*.5,angle+PI*.5)
  var mid=x>2. and x<6.
  var right=x>6.
  var y=3.171
  var face=light if mid else trim
  oval19(x,y,.207,.122,.143,paint)
  oval19(x-.021,y-.011,.214,.079,.102,face)
  oval19(x-.038,y+.083,.22,.123,.051,paint)
  if right:oval19(x+.046,y+.143,.21,.111,.062,paint)
  for s in S:oval19(x-.028+s*.033,y+.008,.224,.009,.009,DARK)
  box(x,y-.297,.204,.201,.361,.026,paint,1,-.091)
  box(x-.012,y-.285,.223,.126,.302,.015,trim,1,-.091)
  if mid:
   m.layer(1).quad(pt(x-.089,2.766,.218),pt(x+.089,2.766,.218),pt(x+.457,2.021,.218),pt(x-.457,2.021,.218),f.basis.z,trim)
   for k in range(-5,6):
    beam(Vector3(x+k*.014,2.725,.227),Vector3(x+k*.082,2.039,.227),.009,paint)
   arc(x,2.039,.236,.387,.559,.024,light)
   for s in S:oval19(x+.146*s,2.988,.197,.082,.108,paint)
  elif right:
   for j in 4:oval19(x+.048*j,2.686-j*.066,.206,.167-.014*j,.128,paint)
   for j in 3:
    arc(x+.107,2.697-j*.053,.215+j*.004,.159,.087,.013,light,PI,TAU)
   oval19(x+.195,2.416,.222,.109,.049,trim)
   box(x-.263,2.911,.231,.232,.033,.023,paint)
   oval19(x-.318,3.022,.222,.046,.09,paint)
  else:
   beam(Vector3(x-.235,3.428,.235),Vector3(x+.285,2.296,.235),.013,paint)
   oval19(x-.247,3.447,.239,.027,.077,paint)
   for s in S:
    beam(Vector3(x+s*.07,2.754,.214),Vector3(x+s*.163,2.443,.218),.054,paint)
    beam(Vector3(x+s*.163,2.443,.213),Vector3(x+s*.196,2.09,.212),.034,trim)
    oval19(x+s*.196-.033,2.071,.223,.08,.033,paint)
  for s in S:
   var u=x+s*(.413 if mid else .237)
   var hand=3.071 if mid else 2.981+.112*s
   beam(Vector3(x+.072*s,3.017,.224),Vector3(x+.191*s,2.896,.223),.048,paint)
   beam(Vector3(x+.191*s,2.896,.223),Vector3(u,hand,.224),.031,trim)
   oval19(x+.144*s,2.962,.228,.066,.059,trim)
   oval19(u,hand,.241,.045,.041,paint)

func museum():
 buttress(.619,1.554,2.915)
 buttress(L*.522,1.224,2.089)
 box(L*.5,11.418,.019,L,2.926,.457,LIME)
 for j in 6:
  var x=L*(j+.5)/6.
  box(x,11.433,.236,1.872,2.418,.205,ROCK)
  box(x,11.433,.319,1.283,1.869,.064,ASH.lightened(.433))
  for s in S:
   box(x+s*1.023,11.427,.216,.209,2.672,.225,LIME)
   for t in S:box(x+s*.774,11.435+t*1.063,.352,.391,.046,.048,ASH,1,s*t*.763)
  if j==1:
   box(x,10.819,.371,.431,.62,.053,DARK)
   for k in 3:box(x,10.673+k*.141,.403,.392,.033,.036,IRON)
 step_band(L*.5,10.179,.313,L,LIME)
 box(L*.5,10.231,.392,L,.124,.453,TERRA)
 step_band(L*.5,12.939,.17,L,LIME)
 box(L*.5,12.718,.297,L,.072,.187,ROCK)
 box(L*.5,12.813,.323,L+.041,.109,.284,LIME)
 for i in 36:box(L*(i+.5)/36.,12.611,.335,.164,.149,.171,LIME)
 box(L*.5,13.071,.241,L+.075,.084,.563,TERRA)
 for j in 6:
  var x=L*(j+.5)/6.
  for s in S:
   box(x+s*.793,11.435,.363,.264,1.927,.091,LIME)
   box(x,11.435+s*1.081,.366,1.231,.283,.093,LIME)
 for s in S:
  var x=L*.5+(L*.5-.315)*s
  box(x,13.246,.112,.489,.677,.623,ROCK)
  urn(x,13.553,.072,1.013)
  arc(x-.757*s,13.738,.225,.562,.662,.121,LIME,PI if s<0. else PI*1.5,PI*1.5 if s<0. else TAU)
 for x in [L*.22,L*.50,L*.79]:
  for s in S:
   box(x+s*.999,7.435,.069,.109,3.514,.191,ASH)
  step_band(x,9.299,.131,2.378,ASH)
  box(x,5.708,.193,2.413,.129,.333,ROCK)
  for side in S:
   box(x+side*.946,7.431,.154,.08,3.319,.152,ROCK)
   box(x+side*1.058,7.431,.155,.056,3.403,.147,LIME)

