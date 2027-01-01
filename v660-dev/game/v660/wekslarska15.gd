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

const SW=Vector3(369.17,0.,-71.56)
const SE=Vector3(378.31,0.,-74.36)
const RETURN=Vector3(379.73,0.,-70.11)
const SOUTH=Vector3(379.54,0.,-69.35)
const YARD=[1.592,3.669,6.526]
const WING=[1.394,4.528,7.281]
var rear_bays=[]
var rear_fit=[]
var handles=[]
var return_gap=99.
const STAND=[.797,.902]
var ochre
var ivory
var steel
var slate

func face(a,b):
 origin=a
 axis=a.direction_to(b)
 normal=axis.cross(Vector3.UP)
 yaw=atan2(-axis.z,axis.x)
 span=a.distance_to(b)

func rear_bay(side,k,i,x,y,w,h,door=false):
 var p=at(x,y,0.)
 rear_bays.append([side,k,i,x,y,w,h,door])
 if d.measuring:d.survey_bays.append(["DC37",side,k,i,door,p.x,p.z,y,w,h])
 if door:
  d.entrance_points["DC37"].append([p,normal,axis,h])
  if d.measuring:d.survey_doors.append(["DC37",p,normal,axis,h,w,side,i])
 box(x,y,.124,w+.115,h+.106,.134,stone)
 box(x,y,.196,w,h,.064,d.panes[(k+2*i)%d.panes.size()])
 if k==3:
  box(x,y,.253,.061,h,.062,black)
  return
 for q in [-1,1]:
  box(x+w*.469*q,y,.252,.078,h,.068,ivory)
  box(x,y+(h-.071)*.5*q,.252,w,.071,.068,ivory)
 box(x,y,.251,.066,h-.073,.066,ivory)
 box(x,y+h*.234,.253,w-.064,.062,.069,ivory)
 if not door and not (k==2 and side==3 and i in [1,2]):
  box(x,y-h*.5-.041,.205,w+.097,.086,.311,grey)
 if door and side==3:
  handles.append(box(x-.112,y-.201,.279,.046,.262,.141,steel).end.z)
 if door and side==7:
  # Closed protective leaf, with its own frame, hinges and handle outside.
  for q in [-1,1]:
   box(x+q*.572,y,.333,.052,h-.067,.062,zinc)
   box(x,y+q*(h*.5-.062),.333,1.173,.067,.062,zinc)
   box(x+.596,y+q*.795,.314,.087,.152,.168,black)
  for j in 7:box(x+(j-3)*.14,y,.329,.021,h-.144,.028,zinc)
  box(x-.468,y-.051,.397,.175,.284,.128,steel)
  handles.append(box(x-.41,y-.034,.459,.164,.043,.057,black).end.z)
 elif k==0 and side==7:
  for j in 8:
   box(x+w*(j-3.5)*.117,y,.315,.019,h+.129,.028,zinc)
  for q in [-1,0,1]:box(x,y+q*h*.468,.266,w+.194,.039,.266,zinc)

func back_wall(side,axes):
 box(span*.5,10.013,.061,span,14.962,.083,ochre)
 box(span*.5,16.978,.139,span,.129,.213,wood)
 box(span*.5,17.274,.307,span,.252,.641,wood)
 for j in 17:box(span*(j+.5)/17.,17.078,.282,.112,.166,.516,stone)
 mesh.tube(at(.0,17.391,.595),at(span,17.391,.595),.086,IRON,1,10)
 for j in 26:
  var x=span*(j+.5)/26.
  var h=ground(x)+(.857 if side==3 else .672)
  box(x,(h+2.56)*.5,.117,span/26.+.001,h-2.56,.058,grey)
 for i in 3:
  var x=axes[i]
  var base=ground(x)
  if i==0:
   var height=2.411 if side==3 else 2.385
   rear_bay(side,0,i,x,base+height*.5,1.284,height,true)
   var steps=thresholds.size()
   threshold(side,x,1.284)
   if d.measuring:rear_fit.append(thresholds.pop_at(steps))
  else:rear_bay(side,0,i,x,base+1.462,1.226,2.131)
  rear_bay(side,1,i,x,9.247 if side==3 else 8.946,1.249,1.927)
  if side==3 and i==1:rear_bay(side,2,i,x,13.305,1.367,2.426)
  else:rear_bay(side,2,i,x,13.086 if side==3 else 12.948,1.243,1.846)
  if side==3:rear_bay(side,3,i,x,15.763,.916,.574)

func balcony():
 var iron=Color("54453d")
 var red=Color("a74339")
 var leaf=Color("47633a")
 var deck=box(4.543,11.971,.845,4.574,.243,1.864,grey)
 for x in [2.335,4.533,6.743]:
  box(x,11.794,.853,.093,.132,1.731,steel)
  mesh.tube(at(x,10.634,.079),at(x,11.792,1.556),.066,iron,1,8)
 for x in [2.335,6.743]:
  box(x,13.501,1.671,.118,2.972,.118,steel)
  box(x,14.926,.871,.119,.131,1.742,steel)
 for j in 30:
  box(2.335+j*.152,12.611,1.674,.031,1.086,.034,steel)
 for y in [12.159,12.792,13.118]:
  box(4.54,y,1.67,4.518,.067,.068,steel)
  for x in [2.335,6.743]:
   var rail=box(x,y,1.073,.059,.069,1.244,steel)
   return_gap=minf(return_gap,rail.position.z-.286)
 for x in [2.335,6.743]:
  for j in 8:box(x,12.61,.469+j*.153,.036,1.07,.037,steel)
 for j in 13:
  var u=2.271+j*.377
  d.box(at(u,15.087,.922),Vector3(.048,.075,1.983),steel,yaw,Color.WHITE,.136)
 d.box(at(4.533,15.125,.927),Vector3(4.665,.043,2.061),glass,yaw,Color.WHITE,.136)
 box(4.538,14.956,1.884,4.699,.117,.099,steel)
 for t in 4:
  var u=2.937+t*1.078
  box(u,13.093,1.738,.738,.199,.195,wood)
  for j in 9:
   var a=at(u+.071*(j-4),13.156,1.749)
   var b=a+Vector3.UP*(.189+.121*cos(j+t))+normal*(.14*sin(j*3.7)+.094)
   mesh.tube(a,b,.051,leaf,1,7)
   mesh.tube(b,b+Vector3.UP*.081,.063,red if (j+t)%3 else Color("d2a153"),1,6)
 var arm=at(2.125,12.214,.108)
 var end=at(2.125,12.912,.913)
 mesh.tube(arm,end,.041,iron,1,8)
 var dish=(normal-axis*.731+Vector3.UP*.263).normalized()
 mesh.tube(end,end+dish*.074,.393,Color("858b91"),1,26)
 mesh.tube(end-dish*.032,end+dish*.242-Vector3.UP*.178,.027,iron,1,8)
 return [deck.end.y,deck.position.z,deck.end.z]

func glazing():
 # The shaft-like enclosure has no identified function in the available views.
 var h=14.516
 var foot=ground(8.562)-.443
 var tall=h-foot
 var y=(h+foot)*.5
 var u=8.559
 var w=1.862
 var depth=2.042
 box(u,y,depth*.5,w-.139,tall-.124,depth-.114,slate)
 box(u,y,depth*.5,w,tall,depth,glass)
 var barrier=d.barrier(at(u,y,depth*.5),Vector3(w+.048,tall,depth+.059))
 barrier.rotation.y=yaw
 for q in [-1,1]:
  for z in [.031,depth-.031]:
   box(u+q*(w-.061)*.5,y,z,.135,tall,.137,steel)
 for j in 9:
  var v=h-j*tall/8.
  box(u,v,depth,1.941,.128,.116,steel)
  for q in [-1,1]:box(u+q*w*.5,v,depth*.5,.135,.119,depth+.097,steel)
 box(u,h+.025,depth*.5,2.035,.119,depth+.242,zinc)
 for j in 3:
  var v=foot+2.688+j*3.243
  box(u,v,depth-.042,1.791,.114,.089,grey)
  box(u,v+.327,depth-.033,.062,.76,.101,grey)
 return [u-w*.5,u+w*.5,depth]

func hedge(a,b,count):
 var rng=RandomNumberGenerator.new()
 rng.seed=count*1237
 var low=99.
 var high=-99.
 var width=(b-a)/count
 var screen=d.material("5f493e",.917)
 var wicker=d.material("795940",.95)
 var z=2.948
 for j in count:
  var x=a+width*(j+.5)
  var y=preload("res://v660/promenade.gd").floor_sample(d,at(x,0.,z))
  low=minf(low,y)
  high=maxf(high,y)
  var height=rng.randf_range(3.811,4.322)
  var leaf=Color("2e5230").lightened(rng.randf_range(.0,.053))
  mesh.tube(at(x,y-.162,z),at(x,y+height-.245,z),.082,Color("534533"),1,7)
  # Stagger the shoots around a continuous column of foliage.
  var previous=[]
  for k in 17:
   var ratio=k/16.
   var v=y+.728+ratio*(height-.728)
   var radius=width*(.653-.577*pow(ratio,2.4))
   var ring=[]
   for r in 12:
    var angle=r*TAU/12.+.088*(k%2)
    var dir=axis*cos(angle)+normal*sin(angle)
    var tangent=dir.cross(Vector3.UP)
    var p=at(x,v,z)+dir*radius*rng.randf_range(.836,1.079)
    ring.append(p)
    var color=leaf.lightened(rng.randf_range(.0,.064))
    if k>0:
     var prev_index=(r+11)%12
     if r>0:mesh.layer(1).quad(previous[prev_index],previous[r],p,ring[prev_index],dir,color)
     if r==11:mesh.layer(1).quad(previous[r],previous[0],ring[0],p,axis,color)
    for branch in 2:
     var twig=p+tangent*rng.randf_range(-.063,.063)
     var shoot=twig+Vector3.UP*rng.randf_range(.159,.376)+dir*.064
     var w=tangent*rng.randf_range(.073,.112)
     mesh.layer(1).quad(twig-w,shoot,shoot+w*.163,twig+w,dir,color.lightened(.061*branch))
     if k>4 and rng.randf()<.117:
      var cap=shoot+dir*.008
      mesh.layer(1).quad(cap-w*.243-Vector3.UP*.079,cap,cap+w*.159,cap+w*.239-Vector3.UP*.054,dir,Color("c9ced2"))
   previous=ring
  box(x,y+.639,z+.403,width+.01,1.592,.075,screen)
  for r in 13:
   box(x+width*(r-6)/13.,y+.639,z+.449,.035,1.561,.037,screen if r%2==0 else wicker)
 var mid=(a+b)*.5
 var body=d.barrier(at(mid,(low+high)*.5+1.481,z),Vector3(b-a,high-low+3.478,.927))
 body.rotation.y=yaw
 for offset in [.314,1.281]:
  box(mid,(low+high)*.5+offset,z+.489,b-a,.046,.048,steel)

func courtyard():
 ochre=d.material("d49e48",.953)
 ivory=d.material("ede8dd",.874)
 steel=d.material("61574f",.59,.37)
 slate=d.material("364352",.285,.174)
 face(SW,SE)
 back_wall(3,YARD)
 var deck=balcony()
 var enclosure=glazing()
 hedge(-1.949,.345,3)
 hedge(2.824,6.927,6)
 face(SE,RETURN)
 box(span*.5,10.017,.059,span,14.938,.091,ochre)
 box(span*.5,5.937,.093,span,4.568,.065,grey)
 mesh.tube(at(3.549,3.719,.273),at(3.549,17.334,.273),.079,IRON,1,9)
 for j in 7:box(3.549,4.863+j*1.846,.182,.199,.059,.276,steel)
 box(span*.5,17.293,.261,span,.234,.553,wood)
 face(RETURN,Vector3(379.36,0.,-70.))
 box(span*.5,10.017,.037,span+.052,14.938,.093,ochre)
 face(Vector3(379.36,0.,-70.),SOUTH)
 box(span*.5,10.017,.039,span+.092,14.938,.091,ochre)
 face(SOUTH,CORNER)
 back_wall(7,WING)
 mesh.tube(at(7.86,12.974,.129),at(7.86,13.082,.681),.041,IRON,1,7)
 var dish=(normal+axis*.689+Vector3.UP*.212).normalized()
 mesh.tube(at(7.86,13.082,.681),at(7.86,13.082,.681)+dish*.073,.362,Color("bab4a9"),1,23)
 if d.measuring:
  print("TW_Z16 ",JSON.stringify([rear_bays,rear_fit,deck,enclosure]))
  print("TW_Z16_CLEAR ",JSON.stringify([STAND[0]-.348-handles[0],STAND[1]-.348-handles[1],return_gap]))

static func court_probes(space):
 var routes=[]
 for line in [[SW,SE,YARD[0]],[SOUTH,CORNER,WING[0]]]:
  var along=line[0].direction_to(line[1])
  var street=along.cross(Vector3.UP)
  var yard=line[0]==SW
  for offset in ([.966,1.487] if yard else [.971,1.323,1.724]):
   var end=(SW+along*6.926 if yard else CORNER)
   routes.append([line[0]+street*offset,end+street*offset,95])
  for dx in [-.288,0.,.288]:
   var p=line[0]+along*(line[2]+dx)
   routes.append([p+street*STAND[0 if yard else 1],p+street*(4.422 if yard else 1.821),48 if yard else 17])
  if yard:
   for offset in [3.978,4.423]:
    routes.append([SW+street*offset,SW+street*offset+along*8.373,91])
 return check_tracks(space,routes,"TW_Z16_FOOT ")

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
 courtyard()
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
