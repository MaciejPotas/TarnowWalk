extends RefCounted

# Wekslarska 15, east to west. The pavement rises towards no. 13.
const EAST=Vector3(382.95,0.,-90.42)
const WEST=Vector3(364.73,0.,-84.55)
const AXES=[2.,4.81,8.08,10.74,13.12,15.03,17.67]
const SHOPS=[2.05,4.67,8.12,10.74,13.05,15.,17.8]
const WIDTHS=[1.23,1.39,1.23,1.04,1.2,.97,1.3]
const IRON=Color("302c2c")
var d
var origin=EAST
var axis=EAST.direction_to(WEST)
var normal=axis.cross(Vector3.UP)
var yaw=atan2(-axis.z,axis.x)
var span=EAST.distance_to(WEST)
var mesh=preload("res://v660/models.gd").new()
var signs=[]
var bays=[]
var thresholds=[]
var white
var black
var wood
var grey
var plaster
var trim
var stone
var glass
var zinc
var rust

func at(x,y,z):
 return origin+axis*x+Vector3.UP*y+normal*z

func box(x,y,z,w,h,t,mat,roll=0.):
 d.box(at(x,y,z),Vector3(w,h,t),mat,yaw,Color.WHITE,0.,roll)
 return AABB(Vector3(x-w*.5,y-h*.5,z-t*.5),Vector3(w,h,t))

func ground(x):
 return preload("res://v660/promenade.gd").floor_sample(d,at(x,0.,.326))

func letters(text,x,y,z,size,mat,depth=.027):
 var label=TextMesh.new()
 label.font=ThemeDB.fallback_font
 label.text=text
 label.font_size=96
 label.pixel_size=size/96.
 label.depth=depth
 var node=MeshInstance3D.new()
 node.mesh=label
 node.material_override=mat
 node.position=at(x,y,z)
 node.rotation.y=yaw
 node.visibility_range_end=53.
 d.add_child(node)
 if d.measuring:
  var bounds=label.get_aabb()
  signs.append([text,x,y,z,bounds.size.x,bounds.size.y])




func register(k,i,x,y,w,h,door=false):
 var p=at(x,y,0.)
 bays.append([k,i,x,y,w,h,door])
 if d.measuring:d.survey_bays.append(["DC37",1,k,i,door,p.x,p.z,y,w,h])
 if door:
  if not d.entrance_points.has("DC37"):d.entrance_points["DC37"]=[]
  d.entrance_points["DC37"].append([p,normal,axis,h])
  if d.measuring:d.survey_doors.append(["DC37",p,normal,axis,h,w,1,i])

func threshold(i,x,w):
 # Align each of eight bevelled sections to the sampled paving, including the
 # two end points which lie outside the clearance capsule's five centres.
 var data=[]
 var step=w/8.
 for j in 8:
  var left=x-w*.5+step*j
  var a=ground(left)
  var b=ground(left+step)
  var tilt=atan2(b-a,step)
  var length=Vector2(step,b-a).length()
  var y=(a+b)*.5
  box(left+step*.5+sin(tilt)*.063,y+.026-cos(tilt)*.063,.244,length+.0007,.126,.429,grey,tilt)
  if d.measuring:data.append([a,b,y+.026-ground(left+step*.5)])
 if d.measuring:thresholds.append([i,data])

func upper(k,i):
 var x=AXES[i]
 var low=9.248 if k==1 else 12.904
 var h=2.087 if k==1 else 1.858
 var y=low+h*.5
 var w=1.162
 register(k,i,x,y,w,h)
 box(x,y,.124,w+.332,h+.286,.134,trim if k==1 else rust)
 box(x,y,.185,w+.11,h+.09,.098,grey)
 box(x,y,.229,w,h,.067,d.panes[(i+2*k)%d.panes.size()])
 for q in [-1,1]:
  box(x+q*.547,y,.267,.071,h,.085,white)
  box(x,y+q*(h-.078)*.5,.267,w,.079,.085,white)
  box(x+q*.623,low-.159,.231,.093,.233,.271,trim)
 box(x,y+.176*h,.268,w-.094,.082,.083,white)
 box(x,y-.162*h,.262,.064,h*.672,.089,white)
 box(x,low-.069,.248,w+.484,.142,.399,trim)
 box(x,low+.014,.261,w+.543,.038,.435,wood)
 if k==1:
  for j in 4:
   box(x,low+h+.074+j*.088,.198+.017*j,w+.248+.078*j,.092,.211+.055*j,trim if j%2==0 else rust)
  box(x,low+h+.403,.252,w+.577,.048,.431,wood)

func attic(i):
 var x=AXES[i]
 box(x,16.376,.123,1.123,.773,.123,trim)
 if not i in [0,3,6]:
  box(x,16.349,.174,1.022,.677,.082,plaster)
  return
 register(3,i,x,16.374,.998,.634)
 box(x,16.374,.186,.998,.634,.068,black)
 for q in [-1,1]:
  box(x+q*.239,16.368,.224,.419,.501,.042,d.panes[0])

func gate(x,y):
 for j in 11:
  var u=x+(j-5)*.11
  mesh.tube(at(u,y+.041,.239),at(u,y+2.406,.239),.016,IRON,1,7)
 for h in [.202,.948,1.158,1.884,2.321]:
  box(x,y+h,.235,1.225,.046,.069,black)
 for q in [-1,1]:
  var u=x+q*.284
  for s in [-1,1]:
   var prev=at(u,y+1.529,.278)
   for j in 18:
    var angle=(j+1)*.349
    var radius=.191-.006*j
    var pt=at(u+q*s*radius*sin(angle),y+1.529+s*(.191-radius*cos(angle)),.278)
    mesh.tube(prev,pt,.015,IRON,1,6)
    prev=pt

func entry(i,x,w):
 var base=ground(x)
 var h={1:2.706,3:2.264,4:2.37,6:2.478}[i]
 var y=base+h*.5
 register(0,i,x,y,w,h,true)
 var frame=wood if i==1 else black
 box(x,y,.111,w+.146,h+.151,.136,stone)
 box(x,y-.058,.179,w,h+.116,.083,frame)
 threshold(i,x,w)
 if i==6:
  box(x,y,.224,w-.116,h-.104,.021,d.panes[0])
  gate(x,base)
  return
 if i==1:
  box(x,base+h-.164,.225,w-.154,.197,.028,d.panes[0])
  for q in [-1,1]:
   box(x+q*.305,base+1.305,.222,.502,1.912,.054,d.panes[0])
   box(x+q*.305,base+.863,.252,.547,.092,.057,wood)
   box(x+q*.081,base+1.041,.284,.034,.186,.126,zinc)
 else:
  box(x,base+h*.623,.224,w-.18,h*.652,.058,d.panes[0])
  box(x-.334,base+1.04,.267,.043,.253,.107,zinc)
  if i==4:
   box(x,base+1.069,.26,w-.135,.078,.063,black)
   box(x+.124,base+1.654,.26,.065,1.157,.059,black)

func display(i,x,w):
 var y=[5.994,0.,6.092,0.,0.,6.451][i]
 var h=1.647 if i!=5 else 1.503
 register(0,i,x,y,w,h)
 box(x,y,.134,w+.144,h+.123,.139,stone)
 box(x,y,.198,w,h,.088,wood if i!=5 else grey)
 box(x,y,.238,w-.122,h-.118,.047,d.panes[(i+2)%d.panes.size()])
 box(x,y-h*.5,.229,w+.094,.063,.341,grey)
 if i==5:return
 box(x,y,.364,w-.064,h-.049,.009,glass)
 for q in [-1,1]:
  box(x+q*(w-.036)*.5,y,.28,.044,h,.203,wood)
 box(x,y+h*.5-.029,.28,w,.054,.203,wood)
 for j in 6:
  var v=y-h*.5+.0315
  var u=x+(j-2.5)*.154
  var a=.142+(j%3)*.039
  box(u,v+a*.5,.298,.121,a,.068,[white,rust,grey][j%3])
  box(u,v+.079,.334,.096,.047,.015,wood)
 for j in 4:
  mesh.tube(at(x-.462+j*.296,y+h*.5-.084,.267),at(x-.347+j*.296,y+h*.5-.243,.267),.011,IRON,1,5)

func fittings():
 var green=d.material("215346",.855)
 var faded=d.material("958b7e",.917)
 box(4.694,7.452,.221,3.124,.642,.263,white)
 letters("ZDROWA ŻYWNOŚĆ",4.694,7.571,.363,.235,green)
 letters("SKLEP ZIELARSKO-MEDYCZNY",4.694,7.333,.363,.177,green)
 for q in [-1,1]:
  for j in 3:
   var p=at(4.694+q*1.418,7.267+.088*j,.355)
   mesh.tube(p,p+Vector3.UP*.098+axis*q*(.071 if j%2 else -.071),.022,Color("3c735a"),1,6)
 letters("SPOŻYWCZY",13.761,7.846,.108,.376,faded)
 box(17.823,7.931,.264,1.814,.515,.341,black)
 letters("PAZURKI",17.951,7.945,.445,.263,white)
 box(17.131,7.945,.451,.306,.361,.057,white)
 for j in 4:box(17.035+j*.061,7.976,.481,.03,.161-j*.014,.031,black)
 # Compressor on paired steel brackets, fan, protective grille and drain.
 for q in [-1,1]:
  box(16.214+.303*q,7.471,.342,.065,.059,.571,black)
  box(16.214+.303*q,7.617,.139,.065,.35,.092,black)
 box(16.214,7.809,.358,.93,.631,.411,grey)
 mesh.tube(at(16.098,7.802,.545),at(16.098,7.802,.581),.264,IRON,1,19)
 for j in 5:mesh.ring(at(16.098,7.802,.589),normal,.048+j*.048,.008,Color("a7a29a"),1,22)
 for q in [-1,1]:box(16.098,7.802,.601,.015,.529,.022,zinc,q*.774)
 for j in 6:box(16.518,7.698+j*.047,.572,.183,.017,.024,black)
 mesh.tube(at(16.43,7.527,.174),at(16.43,5.013,.174),.026,Color("796e5b"),1,8)
 box(7.278,7.762,.191,.178,.507,.212,black)
 d.wall_lamp(at(7.278,7.965,.159),axis,normal,yaw)
 # Shallow blocked niche between the door and window of the grocer.
 box(14.057,6.192,.101,.563,1.414,.024,faded)
 for j in 17:
  var dx=(j-8)*.033
  var h=sqrt(.283*.283-dx*dx)
  box(14.057+dx,6.897+h*.5,.101,.033,h+.004,.024,faded)
 box(9.49,5.597,.136,.924,.569,.123,zinc)
 box(9.271,5.759,.199,.204,.082,.021,white)
 box(11.873,5.182,.172,.401,.467,.168,d.material("d0ab3f",.816))
 for x in [2.414,6.422,15.137]:box(x,ground(x)+.259,.19,.387,.374,.124,zinc)

const CORNER=Vector3(387.92,0.,-71.74)
const BEVEL=Vector3(383.51,0.,-90.06)

func lane_render():
 # Local wall coordinates give continuous limewash across the bevel and
 # the long wall without projecting a street photograph onto the building.
 var coat=ShaderMaterial.new()
 var shader=Shader.new()
 shader.code="""shader_type spatial;
 varying vec2 local_wall;
 void vertex(){
  vec3 world=(MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
  local_wall=vec2(dot(world.xz-vec2(387.92,-71.74),vec2(-.234035,-.972228)), world.y);
 }
 float grain(vec2 q){
  vec3 h=fract(q.xyx*vec3(.1031,.1030,.0973));
  h+=dot(h,h.yzx+33.33);
  return fract((h.x+h.y)*h.z);
 }
 float cloud(vec2 q){
  vec2 i=floor(q);
  vec2 a=fract(q);
  a=a*a*(3.0-2.0*a);
  return mix(mix(grain(i),grain(i+vec2(1.,0.)),a.x),
             mix(grain(i+vec2(0.,1.)),grain(i+vec2(1.)),a.x),a.y);
 }
 void fragment(){
  vec2 p=local_wall;
  float u=p.x;
  float v=p.y-3.31-.023*u;
  float noise1=cloud(p*1.35);
  float noise2=cloud(p*6.7);
  float dust=cloud(p*23.0);
  float fade=1.0-smoothstep(.018,.073,length(fwidth(p)));
  float mottling=.38*noise1+.27*noise2+.19*mix(.5,dust,fade)+.16*cloud(p*vec2(3.41,.54));
  float cutoff=1.0-smoothstep(6.67,7.36,u+.29*(noise2-.5));
  vec3 warm=vec3(.572,.266,.087);
  vec3 soot=mix(vec3(.135,.115,.092),vec3(.367,.304,.239),smoothstep(2.0,12.0,v+2.*noise1));
  vec3 col=mix(soot,warm,cutoff);
  float stain=1.0-smoothstep(.04,1.52,v-.71*mottling);
  float exposed=smoothstep(.59,.68,mottling+.21*stain);
  col=mix(col,vec3(.229,.197,.159),exposed*.69);
  float rain=cloud(vec2(p.x*6.0,p.y*.31))*.15*smoothstep(9.,14.,v);
  col*=.67+.68*mottling-.34*stain-rain;
  ALBEDO=col;
  ROUGHNESS=.956;
 }"""
 coat.shader=shader
 return coat

func passage():
 # IMG_9288 looks along this wall towards Wekslarska. A single barred
 # opening remains in the ochre section. The upper plaster is estimated.
 origin=CORNER
 axis=CORNER.direction_to(BEVEL)
 normal=axis.cross(Vector3.UP)
 yaw=atan2(-axis.z,axis.x)
 span=CORNER.distance_to(BEVEL)
 var pale=d.material("a3947d",.947)
 var split=7.014
 var coat=lane_render()
 box(span*.5,9.992,.043,span,14.921,.123,coat)
 var x=5.629
 var base=ground(x)
 var y=base+1.489
 var pos=at(x,y,0.)
 if d.measuring:d.survey_bays.append(["DC37",8,0,0,false,pos.x,pos.z,y,.967,2.554])
 box(x,y,.131,1.075,2.659,.112,pale)
 box(x,y,.184,.967,2.554,.065,d.panes[0])
 for q in [-1,1]:
  box(x+q*.449,y,.227,.072,2.562,.071,white)
  box(x,y+q*1.243,.227,.965,.072,.071,white)
 for j in 7:box(x+(j-3)*.125,y,.266,.024,2.493,.03,white)
 for j in [-1,0,1]:box(x,y+j*.645,.261,.97,.072,.046,white)
 box(x,base+.186,.182,1.046,.072,.288,stone)
 box(span*.5,17.377,.149,span,.194,.296,wood)
 mesh.tube(at(.04,17.5,.272),at(span,17.5,.272),.068,IRON,1,9)
 mesh.tube(at(.166,ground(.166)-.161,.202),at(.166,17.482,.202),.068,IRON,1,11)
 for j in 8:box(.166,4.238+j*1.786,.163,.162,.058,.197,black)
 var edge=BEVEL.direction_to(EAST)
 var length=BEVEL.distance_to(EAST)
 var center=(BEVEL+EAST)*.5+edge.cross(Vector3.UP)*.059
 d.box(center+Vector3.UP*9.982,Vector3(length+.116,14.973,.141),coat,atan2(-edge.z,edge.x))
 if d.measuring:print("TW_W15_SIDE ",JSON.stringify([span,split,x,base,y]))

static func passage_probes(space):
 var along=CORNER.direction_to(BEVEL)
 var street=along.cross(Vector3.UP)
 var routes=[]
 for offset in [.804,.988,1.164]:
  routes.append([CORNER+street*offset,BEVEL+street*offset,191])
 var hotel=preload("res://v660/zakatna19.gd")
 var west=hotel.A.direction_to(hotel.B)
 for dx in [-.29,0.,.29]:
  var p=hotel.A+west*(hotel.ENTRY+dx)
  var n=west.cross(Vector3.UP)
  routes.append([p+n*.791,p+n*1.312,9])
 # Decorative sills are not physics bodies. Check the horizontal footprint
 # of all four west windows against the entire capsule, even near the edge.
 var clearance=10.
 for route in routes.slice(0,3):
  for j in 191:
   var delta=route[0].lerp(route[1],j/190.)-hotel.A
   for x in hotel.WEST:
    var longitudinal=maxf(0.,absf(delta.dot(west)-x)-(.946+.177)*.5)
    var lateral=maxf(0.,delta.dot(west.cross(Vector3.UP))-(.171+.173+.126))
    clearance=minf(clearance,Vector2(longitudinal,lateral).length()-.348)
 print("TW_W15_SILL ",clearance)
 if clearance<.035:return false
 return check_tracks(space,routes,"TW_W15_LANE ")

func install(scene):
 d=scene
 glass=StandardMaterial3D.new()
 glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 glass.albedo_color=Color(.19,.254,.33,.32)
 glass.roughness=.235
 white=d.material("e3e3da",.847)
 black=d.material("272424",.633)
 wood=d.material("76442b",.777)
 grey=d.material("9f9688",.942)
 plaster=d.material("b2a593",.948)
 trim=d.material("a76a4d",.941)
 rust=d.material("c19278",.953)
 stone=d.material("796c5c",.938)
 zinc=d.material("777877",.616,.27)
 box(span*.5,5.665,.058,span,5.351,.079,d.material("bfbcbc",.928))
 box(span*.5,12.919,.058,span,9.174,.079,plaster)
 for j in 35:
  var seg=span/35.
  var x=(j+.5)*seg
  box(x,ground(x)+.027,.108,seg-.006,1.056,.072,grey)
 for i in 7:
  var x=SHOPS[i]
  var w=WIDTHS[i]
  if i in [1,3,4,6]:entry(i,x,w)
  else:display(i,x,w)
  upper(1,i)
  upper(2,i)
  attic(i)
 box(span*.5,8.345,.134,span,.08,.157,grey)
 box(span*.5,8.412,.147,span,.039,.188,stone)
 for y in [15.731,17.185]:
  for j in 4:
   box(span*.5,y+.071*j,.134+j*.037,span,.087,.134+j*.059,[trim,grey,stone,wood][j])
 for x in [.125,span-.149]:
  mesh.tube(at(x,ground(x)-.162,.223),at(x,17.204,.223),.076,IRON,1,11)
  mesh.tube(at(x,17.204,.223),at(x,17.471,.407),.076,IRON,1,11)
  for j in 7:box(x,ground(x)+.48+j*1.806,.183,.181,.044,.248,black)
 mesh.tube(at(0.,17.471,.407),at(span,17.471,.407),.081,IRON,1,10)
 for j in 36:
  var u=j*span/36.
  var v=(j+1)*span/36.
  mesh.tube(at(u,8.419-.135*abs(sin(u*.799)),.239),at(v,8.419-.135*abs(sin(v*.799)),.239),.012,IRON,1,6)
 fittings()
 passage()
 var node=MeshInstance3D.new()
 node.name="Wekslarska15"
 node.mesh=mesh.bake()["shell"]
 node.visibility_range_end=93.
 d.add_child(node)
 if d.measuring:print("TW_W15 ",JSON.stringify([bays,signs,thresholds]))

static func probes(space):
 var routes=[]
 var along=EAST.direction_to(WEST)
 var street=along.cross(Vector3.UP)
 for offset in [.927,1.329,1.747]:
  routes.append([EAST+street*offset,WEST+street*offset,193])
 for i in [1,3,4,6]:
  for offset in [-.27,0.,.27]:
   var p=EAST+along*(SHOPS[i]+offset)
   routes.append([p+street*.613,p+street*1.78,17])
 return check_tracks(space,routes,"TW_W15_FOOT ")

static func check_tracks(space,routes,key):
 var tracks=[]
 var capsule=CapsuleShape3D.new()
 capsule.radius=.348
 capsule.height=1.77
 var q=PhysicsShapeQueryParameters3D.new()
 q.shape=capsule
 q.collision_mask=1
 for route in routes:
  var track=[]
  for j in route[2]:
   var pos=route[0].lerp(route[1],float(j)/(route[2]-1))
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(pos+Vector3.UP*7.451,pos+Vector3.UP*2.7,1))
   if not hit:return false
   q.transform=Transform3D(Basis.IDENTITY,hit.position+Vector3.UP*.931)
   if not space.intersect_shape(q,1).is_empty():
    print("W15 obstruction ",pos)
    return false
   track.append(hit.position.y)
  tracks.append(track)
 print(key,JSON.stringify(tracks))
 return true
