extends "res://v660/moscickiego/fronts.gd"

# DF7E. All heights are relative to the west garden landing (203.09 m).
# The two storeys of the front meet a three-storey wing on Malczewskiego.
const GROUND=-11.756
const OCHRE=Color("dfac52")
const PALE=Color("f1e7d0")
const REVEAL=Color("b69061")
const STONE18=Color("a49985")
const SILL=Color("65584d")
const SASH=Color("432e25")
const PANEL=Color("714234")
const ZINC=Color("69786f")
const TRIM=Color("90775a")
const IRON=Color("453933")
const GLASSHOUSE=preload("res://v660/moscickiego/house17.gd")
const WEST=16.625
const SECOND=6.68
const PORCH=-.417
const TOP=1.07
var openings=0
var leaves=RandomNumberGenerator.new()

# For the two interior returns the survey runs opposite to the local
# coordinate frame. The reveal turns back to the actual position of the leaf.
static func recess(out,a,b,low,high,frontage):
 var u=(a-b).normalized()
 var n=u.cross(Vector3.UP)
 var center=WEST-14.157 if frontage else SECOND
 var w=.666 if frontage else .618
 var l=b+u*(center-w)
 var r=b+u*(center+w)
 var crown=GROUND+(3.294 if frontage else 3.78)
 for edge in [[b,l],[l,l+n*PORCH],[r+n*PORCH,r],[r,a],[l,r]]:
  var x=edge[0]
  var y=edge[1]
  if x==l and y==r:
   x.y=crown
   y.y=crown
  var up=Vector3.UP*(high-x.y)
  out.append_array(PackedVector3Array([x,y,y+up,x,y+up,x+up]))

# The edge midpoint lies in the western doorway. Check both jambs on
# the surveyed wall and three points on the separate recessed door.
static func porch_profile(space):
 var axis18=Vector3(-18.27,0.,6.44).normalized()
 var out=axis18.cross(Vector3.UP)
 var center=Vector3(-373.54,GROUND,54.67)+axis18*WEST
 for h in [.476,1.458,2.733]:
  for dx in [-.84,-.549,.141,.553,.84]:
   var p=center+axis18*dx+Vector3.UP*h
   var door=absf(dx)<.666
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+out*.197,p-out*.573,1))
   var target=p+out*PORCH if door else p
   var owner="MOS_Entry_DF7E" if door else "Lot_DF7E"
   if not hit or hit.position.distance_to(target)>.006 or str(hit.collider.name)!=owner or absf(hit.normal.dot(out))<.999:
    push_error("DF7E porch "+str([h,dx,hit,target]))
    return false
 return true

func build(scene):
 d=scene
 key="DF7E"
 m.group="MOS_DF7E"
 d.entrance_points[key]=[]
 plane(-373.54,54.67,-391.81,61.11)
 front18()
 leaves.seed=206588
 garden()
 roof18()
 plane(-361.87,58.19,-371.04,61.64)
 link18()
 plane(-371.04,61.64,-373.54,54.67)
 light(3.69,1.94,1.672,1.244,.013,0)
 bands(0.,span,.04,10.43)
 plane(-351.69,68.57,-355.52,52.4)
 east()
 rear()
 var parts=m.bake()
 GEO._add(d,"MOS_Firs18",parts["Firs"],158.).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 var mesh=GEO._add(d,m.group,parts[m.group],0.)
 for i in mesh.mesh.get_surface_count():
  if mesh.mesh.surface_get_material(i)==GEO._material(GEO.PAINT):
   var finish=GLASSHOUSE.plaster17(scene,Color.WHITE)
   finish.set_shader_parameter("grade",GROUND)
   mesh.set_surface_override_material(i,finish)
 mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 print("TW_MOS DF7E ",openings," ",d.entrance_points[key].size())

func brick(x,y,z,w,h,b,c,angle=0.):
 m.box(pt(x,y+GROUND,z),Vector3(w,h,b),c,GEO.PAINT if c in [OCHRE,PALE,STONE18,TRIM,REVEAL] else GEO.MATTE,0.,rot*Basis(Vector3.BACK,angle))

func bar18(a,b,r,c,kind=1):
 tube(a+Vector3.UP*GROUND,b+Vector3.UP*GROUND,r,c,kind)

func wall(a,b,low,top,z,c=OCHRE):
 if b-a>.001 and top-low>.001:brick(.5*(a+b),.5*(low+top),z-.156,b-a,top-low,.312,c)

func bands(a,b,z,eave):
 var x=(a+b)*.5
 for band in [[.968,.133,.154],[1.077,.064,.115],[4.867,.123,.114],[4.975,.093,.198],[5.067,.092,.139],[eave-.524,.176,.107],[eave-.27,.28,.181],[eave-.112,.103,.313]]:
  if band[0]<1.11 and b==span and a>14.:
   for edge in [[a,WEST-.694],[WEST+.694,b]]:
    brick((edge[0]+edge[1])*.5,band[0],z+.057,edge[1]-edge[0],band[1],.172,TRIM)
   continue
  brick(x,band[0],z+band[2]*.42,b-a,band[1],1.16*band[2],PALE if band[0]>.999 else TRIM)
 brick(x,eave-.034,z+.176,b-a,.084,.524,SILL)
 bar18(Vector3(a,eave+.012,z+.409),Vector3(b,eave+.012,z+.409),.082,ZINC)
 for k in ceili((b-a)/.35):
  brick(a+.163+k*.35,eave-.297,z+.238,.141,.205,.117,PALE)

func drain(x,z,top):
 var y=WALK.floor_sample(d,pt(x,0.,z+.2))-GROUND
 bar18(Vector3(x,y+.089,z+.326),Vector3(x,y+.219,z),.079,SASH)
 bar18(Vector3(x,y+.209,z),Vector3(x,top-.358,z),.071,SASH)
 bar18(Vector3(x,top-.36,z),Vector3(x,top+.011,z+.29),.076,SASH)
 for j in 5:bar18(Vector3(x,.623+j*2.206,z),Vector3(x,.675+j*2.206,z),.083,IRON)

# Type 0 is square, 1 has a semicircular fanlight, 2 a blind arch,
# 3 opens onto the balcony. The rear masonry has a different rhythm.
func light(x,b,h,w,z,kind,inset=false):
 openings+=1
 var level=b+h*.5
 var u=z+(-.239 if inset else .079)
 var f=u+.077
 var round_top=kind in [1,2]
 var radius=.5*w
 var spring=b+h-(radius if round_top else 0.)
 if inset:
  for sign0 in BOTH:
   brick(x+sign0*(radius-.024),level,z-.116,.05,h,.278,REVEAL)
  brick(x,b+h-.042,z-.12,w,.088,.287,REVEAL)
 brick(x,level,u-.054,w+.03,h-(.214 if round_top else -.016),.092,SILL)
 glazing(x,level+GROUND,u,w-.088,h-.14,openings%11==4)
 for s in BOTH:
  brick(x+s*(radius-.039),.5*(spring+b),f,.08,spring-b,.109,SASH)
  if not round_top:
   brick(x+s*(radius+.097),level,z+.056,.194,h+.206,.162,PALE)
   brick(x+s*(radius+.17),level,z+.118,.043,h+.245,.084,REVEAL)
 brick(x,b+.06,f,w,.124,.133,SASH)
 var rails=3 if kind==3 else 2
 for j in range(1,rails):
  brick(x+w*(float(j)/rails-.5),level,f,.073,h,.124,SASH)
 if round_top:
  for j in 30:
   var a=PI*(j+.5)/30.
   var y=sin(a)*radius
   var dx=cos(a)*radius
   brick(x+dx,spring+.5*(y+radius),u+.059,w/18.,radius-y+.046,.131,OCHRE)
   brick(x+dx,spring+y,u+.105,radius*.123,.065,.09,SASH if kind==1 else PALE,a-PI*.5)
  if kind==2:
   for j in 28:
    var rel=(j-13.5)/14.
    var rise=radius*sqrt(1.-rel*rel)
    brick(x+radius*rel,spring+rise*.5,f+.027,w/28.,rise,.111,PALE)

  brick(x,spring,f+.043,w,.111,.095,SASH)
 else:
  brick(x,b+h-.058,f,w,.12,.166,SASH)
  brick(x,b+h+.103,z+.071,w+.418,.203,.169,PALE)
  brick(x,b+h+.233,z+.131,w+.527,.083,.237,PALE)
  brick(x,b+h-.61,f,w,.096,.131,SASH)
 if kind==3:
  brick(x,b+.335,f,w,.573,.118,PANEL)
  for s in [-1,0,1]:brick(x+s*w/3.,b+.341,f+.076,w*.264,.388,.058,SASH)
 brick(x,b-.055,z+.094,w+.391,.102,.434,SILL)
 brick(x,b-.148,z+.07,w+.297,.092,.259,PALE)

func front18():
 for row in [[0.,5.046,.007,[2.7]],[5.046,14.157,-.288,[6.8,9.7,12.5]],[14.157,span,.007,[WEST]]]:
  var a=row[0]
  var b=row[1]
  var z=row[2]
  var c=a
  for x in row[3]:
   var balcony=x==9.7
   var w=1.682 if balcony else 1.332
   var l=x-w*.5
   var r=x+w*.5
   var top=5.121 if balcony else 5.994
   wall(c,l,-1.7,10.52,z)
   wall(c,l,-1.7,.978,z+.075,STONE18)
   if x!=WEST:
    wall(l,r,-1.7,1.88,z)
    wall(l,r,-1.7,.978,z+.075,STONE18)
    light(x,1.88,2.284,w,z,0,true)
   else:portal18(x,.172,w,3.294,true)
   wall(l,r,4.164 if x!=WEST else 3.294,top,z)
   wall(l,r,8.52,10.52,z)
   light(x,top,8.52-top,w,z,3 if balcony else 0,true)
   c=r
  wall(c,b,-1.7,10.52,z)
  wall(c,b,-1.7,.978,z+.075,STONE18)
  bands(a,b,z,10.42)
 for x in [5.046,14.157]:
  brick(x,5.235,-.165,.194,10.485,.413,PALE)
  brick(x,4.98,-.054,.302,.242,.55,PALE)
 for x in [.244,19.113]:drain(x,.172,10.419)
 for x in [6.377,17.704]:
  brick(x,11.154,-.231,.208,1.744,.373,PALE)
 # A wide, low extension on the street slope. Its existing break
 # in pitch is part of the survey envelope and remains in place.
 brick(12.034,12.117,-.002,11.462,.185,.924,PALE)
 brick(12.034,12.216,-.041,11.587,.087,.962,ZINC)
 balcony18()
 canopy()

func landing(x,z,y,w,b):
 var h=maxf(.242,y+1.576)
 d.barrier(pt(x,GROUND+y-h*.5,z),Vector3(w,h,b)).rotation.y=yaw
 brick(x,y-h*.5,z,w,h,b,STONE18)
 brick(x,y-.038,z,w+.024,.076,b+.023,TRIM)
 brick(x,y-.008,z+b*.5-.026,w+.02,.026,.057,SILL)

func portal18(x,y,w,top,primary):
 var height=top-y
 var mid=(y+top)*.5
 var pos=pt(x,GROUND+mid,PORCH)
 var stop=d.barrier(pos-normal*.066,Vector3(w,height,.132))
 stop.rotation.y=yaw
 stop.name="MOS_Entry_DF7E" if primary else "DF7E_Link"
 d.entrance_points[key].append([pos,normal,axis,height])
 brick(x,mid,PORCH-.059,w,height,.114,SASH)
 for sign0 in BOTH:
  var leaf=x+sign0*w*.245
  brick(x+sign0*(w*.5+.086),mid,-.155,.187,height+.283,.628,PALE)
  brick(x+sign0*(w*.5+.143),mid,.169,.073,height+.338,.076,REVEAL)
  brick(leaf,y+1.144,PORCH+.025,w*.463,2.218,.062,PANEL)
  for level in [[.475,.672],[1.574,1.203]]:
   brick(leaf,y+level[0],PORCH+.062,w*.356,level[1],.044,SASH)
   if level[0]<1.:brick(leaf,y+level[0],PORCH+.099,w*.284,level[1]-.103,.057,PANEL)
   else:glazing(leaf,GROUND+y+level[0],PORCH+.109,w*.319,level[1]-.074)
  brick(leaf,y+1.567,PORCH+.15,.039,1.184,.057,SASH)
  brick(leaf,y+1.711,PORCH+.151,w*.356,.039,.037,SASH)
  brick(leaf,y+.123,PORCH+.089,w*.434,.126,.041,BRASS)
  brick(x+.101*sign0,y+1.047,PORCH+.148,.034,.218,.048,BRASS)
 brick(x,top+.085,-.176,w+.472,.17,.723,PALE)
 brick(x,top+.208,.142,w+.534,.092,.259,PALE)
 var transom=height-2.332
 glazing(x,GROUND+top-transom*.5,PORCH+.03,w-.156,transom-.107)
 for k in [-1,0,1]:brick(x+k*w*.226,top-transom*.5,PORCH+.092,.05,transom,.086,SASH)
 brick(x,y+2.298,PORCH+.065,w,.094,.127,SASH)
 if primary:
  landing(x,-.103,y,w+.221,.753)
  brick(x-.997,1.94,.119,.296,.245,.097,Color("192739"))
  kana_label("18",x-.997,GROUND+1.94,.177,.003,WHITE)
  brick(x+.986,1.501,.137,.135,.283,.127,IRON)
  for j in 5:brick(x+.986,1.443+j*.027,.21,.091,.012,.018,BRASS)
  print("TW660 portal DF7E ",JSON.stringify([pos.x,pos.z,height,w,GROUND+y]))
 else:
  landing(x,.396,y,2.31,1.642)
  for j in 5:landing(x,1.362+j*.303,y-.153*(j+1),2.31,.303)
  for s in BOTH:
   var a=x+1.103*s
   bar18(Vector3(a,y+1.,.07),Vector3(a,y+1.,1.218),.038,SASH)
   bar18(Vector3(a,y+1.,1.218),Vector3(a,y+.188,2.813),.039,SASH)
   for j in 15:
    var t=.15+j*.184
    var b=y-maxf(0.,t-1.218)*.509
    bar18(Vector3(a,b-.164,t),Vector3(a,b+1.,t),.018,SASH)
   d.barrier(pt(a,GROUND+y+.011,1.465),Vector3(.046,1.564,2.746)).rotation.y=yaw

func canopy():
 # 1.24 m radius from the 2017 and 2025 point clouds.
 var mat=StandardMaterial3D.new()
 mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 mat.albedo_color=Color(.317,.392,.391,.386)
 mat.roughness=.21
 mat.metallic=.23
 var length=1.547
 var y=3.498
 for i in 30:
  var a=PI*i/30.
  var b=PI*(i+1)/30.
  var mid=(a+b)*.5
  d.box(pt(WEST+1.237*cos(mid),GROUND+y+1.237*sin(mid),length*.5),Vector3(.1296,.014,length),mat,yaw,Color.WHITE,0.,mid-PI*.5)
  for z in [.056,.547,1.039,1.513]:
   bar18(Vector3(WEST+1.24*cos(a),y+1.24*sin(a),z),Vector3(WEST+1.24*cos(b),y+1.24*sin(b),z),.026,IRON)
  if i%5==0:brick(WEST+1.224*cos(a),y+1.224*sin(a),length*.5,.038,.045,length,IRON)
 for s in BOTH:
  var x=WEST+s*1.234
  d.box(pt(x,GROUND+y-.242,length*.5),Vector3(.014,.484,length),mat,yaw)
  for z in [.056,.547,1.039,1.513]:brick(x,y-.242,z,.053,.541,.052,IRON)
  for h in [y,y-.5]:brick(x,h,length*.5,.065,.066,length+.071,IRON)
  bar18(Vector3(x,2.358,.022),Vector3(x,3.012,1.229),.029,IRON)
  brick(x,2.596,.058,.103,.956,.091,IRON)

func balcony18():
 brick(9.625,4.939,.36,2.73,.207,1.35,STONE18)
 brick(9.625,5.006,.36,2.806,.077,1.389,PALE)
 for sign0 in BOTH:
  var x=9.625+sign0*1.29
  for h in [5.176,5.96,6.042]:brick(x,h,.34,.037,.039,1.32,IRON)
  for j in 10:brick(x,5.54,-.267+.135*j,.029,1.,.029,IRON)
  for k in 6:
   var reach=.633-.566*sqrt(k/5.)
   brick(x-sign0*.146,4.744-.105*k,reach*.5-.15,.231,.118,reach+.3,PALE)
 for h in [5.137,5.254,5.906,6.042]:brick(9.625,h,.965,2.626,.04,.046,IRON)
 for j in 17:
  var x=9.625+(j-8)*.161
  brick(x,5.532,.966,.031,1.02,.034,IRON)
  if j%2==0:
   for s in BOTH:brick(x+.06*s,5.57,.96,.027,.421,.028,IRON,s*.297)

func link18():
 wall(0.,SECOND-.618,-1.62,10.58,.007)
 wall(SECOND+.618,span,-1.62,10.58,.007)
 wall(SECOND-.618,SECOND+.618,3.78,10.58,.007)
 portal18(SECOND,TOP,1.236,3.78,false)
 for x in [1.696,4.311,SECOND]:
  if x!=SECOND:light(x,1.94,1.83,1.213,.031,0)
  if x==1.696:light(x,8.037,1.671,1.186,.041,0)
  light(x,5.041,2.187,1.195,.021,0)
 bands(0.,span,.029,10.512)
 drain(.271,.224,10.51)

func east():
 # Side wing, with a much closer pitch between floors.
 var a=INF
 var b=-INF
 for j in 24:
  var x=span*(j+.5)/24.
  var ground=WALK.floor_sample(d,pt(x,0.,.229))
  a=minf(a,ground)
  b=maxf(b,ground)
  brick(x,(ground-GROUND-.739)*.5+.924,.061,span/24.-.009,1.105-(ground-GROUND)+.94,.185,STONE18)
 print("TW660 DF7E footing ",JSON.stringify([24,a,b]))
 for x in [2.45,4.6,7.9,11.,13.2]:
  for y in [1.929,4.893,7.973]:light(x,y,1.718,1.216,.026,0)
 for y in [1.469,4.117,7.205,10.18]:brick(span*.5,y,.106,span,.135,.284,PALE)
 for x in [.213,span-.264]:drain(x,.19,11.31)
 brick(span*.5,11.261,.112,span,.164,.707,SILL)
 bar18(Vector3(0.,11.306,.516),Vector3(span,11.306,.516),.091,ZINC)
 # Raised plane on the east hip, measured slope 0.442 m/m.
 for j in 21:
  var t=.65+(j+.5)*3.76/21.
  var h=12.358+.442*t
  var w=11.9-(t-.65)*1.047
  brick(8.9,h-.116,-t,w,.172,.181,ZINC)
  brick(8.9,h-.879,-t,w-.041,1.477,.178,OCHRE)
 brick(8.9,11.61,-.632,11.866,1.826,.149,PALE)

func roof18():
 for row in [[11.02,7.34,.903,.921,218.85],[8.43,7.2,1.994,1.191,218.82],[12.71,10.61,.894,1.495,217.59],
             [-8.73,13.27,2.52,1.04,217.78],[-3.91,9.48,3.719,.957,216.52],[4.49,7.23,2.596,1.104,217.79],
             [-12.54,5.34,.812,2.476,218.40],[-11.98,10.5,1.019,3.349,218.4]]:
  var x=row[0]
  var t=row[1]
  var w=row[2]
  var b=row[3]
  var h=row[4]-203.09
  brick(x,h-2.069,-t,w,4.031,b,Color("bea47f"))
  brick(x,h-.087,-t,w+.159,.163,b+.154,Color("a09e95") if h<15. else SILL)
  for j in ceili(maxf(w,b)/.43):
   var u=(j+.5)/ceilf(maxf(w,b)/.43)-.5
   brick(x+(u*w if w>b else 0.),h,-t+(u*b if b>w else 0.),.264,.041,.267,IRON)
 for v in [[7.762,7.424,17.58],[8.29,6.828,18.]]:
  bar18(Vector3(v[0],15.7,-v[1]),Vector3(v[0],v[2],-v[1]),.14,IRON,2)
  bar18(Vector3(v[0],v[2]-.067,-v[1]),Vector3(v[0],v[2],-v[1]),.183,ZINC,2)

 # Three more caps sit entirely on the convent side of the west party
 # wall. Build the fourth cap spanning the boundary here once for both.
 plane(-391.81,61.11,-385.18,81.87)
 for row in [[8.89,.66,1.16,.93,218.18],[14.26,.88,1.84,.96,218.02],
             [17.53,.96,1.15,.96,216.77],[21.4,-.24,.96,2.24,217.2]]:
  var h=row[4]-203.09
  # Shorten only the back edge of the shared shaft. The surveyed cap
  # retains its centre and overhang above the garage.
  var cut=.067 if row[0]>21. else 0.
  brick(row[0]-cut*.5,h-2.121,-row[1],row[2]-.113-cut,4.05,row[3]-.124,Color("bea47f"))
  brick(row[0],h-.082,-row[1],row[2],.164,row[3],SILL)
  for j in ceili(maxf(row[2],row[3])/.418):
   var u=(j+.5)/ceilf(maxf(row[2],row[3])/.418)-.5
   brick(row[0]+(u*row[2] if row[2]>row[3] else 0.),h,-row[1]+(u*row[3] if row[3]>row[2] else 0.),.211,.031,.198,IRON)

func rear():
 plane(-376.73,71.25,-362.61,66.03)
 bands(0.,8.592,.032,10.468)
 drain(8.816,.318,10.485)
 for x in [1.507,3.491,6.454,11.241]:
  light(x,1.943,2.264,1.303,.027,1 if x<8. else 2)
  light(x,5.997 if x<8. else 5.054,2.233 if x<8. else 1.811,1.302,.041,0)
 for y in [5.055,8.084]:light(13.806,y,1.759,1.193,.027,0)
 light(11.241,8.084,1.759,1.303,.027,0)
 for x in [.246,8.232]:brick(x,7.674,.071,.328,4.853,.233,PALE)
 for j in 9:brick(4.294,1.152+j*.432,.036,8.59,.036,.034,REVEAL)
 brick(4.279,9.563,.101,8.402,.326,.174,PALE)
 brick(4.279,9.573,.206,7.841,.117,.086,REVEAL)
 brick(span*.5,.442,.047,span,1.366,.091,STONE18)
 service_door(13.724,1.1)
 plane(-361.53,70.86,-351.69,68.57)
 for x in [1.541,3.875,6.174,8.627]:
  for h in [1.999,4.997,8.04]:light(x,h,1.719,1.227,.039,0)
 drain(.286,.215,11.185)
 plane(-377.98,79.31,-380.18,73.43)
 # The upper arch is open to a deep gallery. Preserve solid masonry
 # at street level with a real soffit, parapet and two side returns.
 wall(0.,span,-1.7,5.422,0.)
 wall(0.,3.194,5.422,10.06,0.)
 wall(5.713,span,5.422,10.06,0.)
 wall(3.194,5.713,8.973,10.06,0.)
 light(1.694,1.933,2.268,1.335,.031,1)
 light(1.694,6.009,2.261,1.335,.034,0)
 service_door(4.493,1.145)
 # Sheltered upper gallery above the rear flight.
 brick(4.456,7.257,-1.225,2.74,3.818,.178,REVEAL)
 brick(4.456,7.075,-1.085,1.491,2.76,.09,SASH)
 for x in [3.23,5.677]:brick(x,7.192,-.612,.159,3.589,1.342,PALE)
 for j in 36:
  var u=(j-17.5)/18.
  var rise=1.148*sqrt(1.-u*u)
  brick(4.455+u*1.155,8.336+.5*rise,-.531,.065,1.356-rise,1.131,OCHRE)
 brick(4.455,5.492,-.439,2.72,.218,1.719,STONE18)
 brick(4.455,6.001,.088,2.436,.868,.089,Color("894836"))
 for j in 25:brick(3.304+j*.096,6.032,.15,.062,.957,.059,Color("6b3128"))
 brick(4.455,6.556,.168,2.548,.09,.133,PANEL)
 bands(0.,span,.04,10.046)
 plane(-380.18,73.43,-376.44,72.07)
 light(1.818,1.911,2.24,1.39,.041,1)
 light(1.818,6.024,2.271,1.39,.036,0)
 bands(0.,span,.037,10.044)
 drain(span-.21,.265,10.006)
 plane(-362.61,66.03,-361.53,70.86)
 for y in [1.979,5.091,8.064]:light(2.664,y,1.692,1.176,.021,0)

func service_door(x,y):
 brick(x,y+1.316,.064,1.63,2.662,.123,PALE)
 brick(x,y+1.272,.14,1.384,2.609,.094,SASH)
 for s in BOTH:
  brick(x+s*.331,y+.427,.209,.593,.729,.084,PANEL)
  glazing(x+s*.332,GROUND+y+1.617,.227,.561,1.406)
  brick(x+s*.325,y+2.005,.287,.59,.056,.091,SASH)
 for k in 34:
  var u=(k-16.5)/17.
  var rise=.729*sqrt(1.-u*u)
  brick(x+u*.739,y+2.601+rise*.5,.13,.044,rise+.016,.102,PALE if x>10. else SASH)
  if x<10. and k%7==3:brick(x+u*.74,y+2.601+rise*.5,.201,.023,rise,.049,TRIM)
 for s in BOTH:
  for j in 7:brick(x+s*(.317+.053*j),y+1.628,.297,.017,1.294,.037,SASH)
 brick(x,y+.155,.246,1.234,.137,.075,TRIM)
 var stop=d.barrier(pt(x,GROUND+y+1.31,.158),Vector3(1.376,2.62,.242))
 stop.rotation.y=yaw
 stop.name="DF7E_Rear" if x>10. else "DF7E_Gallery"
 d.entrance_points[key].append([pt(x,GROUND+y+1.31,.279),normal,axis,2.62])
 var h=y-(WALK.floor_sample(d,pt(x,0.,2.192))-GROUND)
 var n=maxi(1,ceili(h/.166))
 landing(x,.44,y,1.81,.885)
 for j in range(1,n):landing(x,.742+j*.282,y-j*h/n,1.81,.282)
 for s in BOTH:
  var post=x+s*.823
  var length18=.811+n*.282
  d.barrier(pt(post,GROUND+y+.146,length18*.5),Vector3(.048,1.666,length18)).rotation.y=yaw
  bar18(Vector3(post,y+.96,.124),Vector3(post,y+.96,.811),.033,PANEL)
  bar18(Vector3(post,y+.96,.811),Vector3(post,y+.96-h,.811+n*.282),.036,PANEL)
  for j in n*2:
   brick(post,y+.452-.5*j*h/n,.812+j*.141,.032,1.077,.032,Color("873f33"))
  for j in 6:brick(post,y+.467,.161+j*.119,.031,1.057,.031,Color("873f33"))

func garden():
 # Two documented conifers, a hedge with the gap aligned to the central axis.
 for run in [[-.316,9.10],[10.45,19.395]]:
  var x=(run[0]+run[1])*.5
  var w=run[1]-run[0]
  brick(x,-.487,9.947,w,2.249,.357,STONE18)
  brick(x,.66,9.947,w,.125,.437,SILL)
  d.barrier(pt(x,GROUND-.48,9.947),Vector3(w,2.317,.382)).rotation.y=yaw
  var count=ceili(w/.45)
  for i in count:
   var u=run[0]+(i+.5)*w/count
   for j in 4:
    brick(u,.49-j*.322,10.129,w/count-.012,.311,.073,Color("847864").darkened(.155*absf(sin(72.*u+j))))
   var h=2.29+.077*cos(i*2.71)
   brick(u,h*.5-.083,9.103,w/count+.01,h+.26,.917,Color("354323"))
   for k in 44:
    var level=leaves.randf_range(.041,h)
    var z=9.107+(.457 if k%2 else -.457)
    if k%6==0:
     level=h
     z=leaves.randf_range(8.617,9.561)
    shrub(clampf(u+leaves.randf_range(-.158,.158),run[0]+.271,run[1]-.271),level,z,.232,Color("465523"))
  for end in run:
   for j in 45:shrub(end+(.19 if end==run[0] else -.19),leaves.randf_range(.271,2.312),leaves.randf_range(8.746,9.438),.18,Color("364c2a"))
  d.barrier(pt(x,GROUND+1.143,9.104),Vector3(w,2.663,.996)).rotation.y=yaw
 for x in [9.018,10.539]:
  brick(x,.296,9.943,.166,2.669,.415,STONE18)
  brick(x,1.646,9.943,.234,.118,.481,SILL)
 # Leave an accessible path. The historical scans do not establish the
 # position of the moving gate leaf.
 for j in 11:brick(9.246,.662,9.928-.114*j,.03,1.771,.027,IRON)
 for y in [-.116,1.499]:
  brick(9.246,y,9.361,.038,.058,1.184,IRON)
  brick(9.157,y,9.928,.194,.047,.034,IRON)
  brick(9.246,y,9.928,.057,.168,.055,IRON)
 d.barrier(pt(9.246,GROUND+.662,9.36),Vector3(.047,1.77,1.21)).rotation.y=yaw
 var boundary=[Vector3(-368.35,GROUND-.111,52.84),Vector3(-366.70,GROUND-.111,56.55),Vector3(-363.28,GROUND-.111,55.35)]
 for i in 2:
  var a=boundary[i]
  var b=boundary[i+1]
  var delta=b-a
  var axis18=Basis(Vector3.UP,atan2(-delta.z,delta.x))
  var center=(a+b)*.5
  var size=Vector3(delta.length()+.045,2.119,.32)
  m.box(center,size,STONE18,1,0.,axis18)
  d.barrier(center,size).basis=axis18
  var cap=Vector3(size.x+.067,.11,size.z+.068)
  m.box(center+Vector3.UP*1.09,cap,SILL,1,0.,axis18)
  m.box(center+Vector3.UP*2.207,Vector3(size.x,.061,.061),IRON,1,0.,axis18)
  for j in range(i,27):
   m.box(a.lerp(b,j/26.)+Vector3.UP*1.67,Vector3(.033,1.114,.033),IRON,1,0.,axis18)
 spruce(4.33,4.56,12.72,2.249,821)
 spruce(14.44,5.03,11.91,2.14,173)
 for x in [2.78,7.3,11.469,14.286]:
  for k in 19:
   var u=x+(k-9)*.237
   if u>15.29:continue
   for j in 4:
    shrub(u,leaves.randf_range(.116,.387),1.858+leaves.randf_range(-.295,.326),.251,Color("53602c"))
 island()

func shrub(x,y,z,r,c):
 var center=pt(x,GROUND+y,z)
 var tone=c.lightened(leaves.randf_range(.013,.154))
 var size=Vector3(r*1.421,r*1.362,r*1.431)
 var orientation=Basis.from_euler(Vector3(leaves.randf(),leaves.randf()*3.,leaves.randf()))
 m.box(center,size,tone,1,0.,orientation)
 for j in 5:
  var dir=Vector3.FORWARD.rotated(Vector3.UP,j*2.399)
  var p=center+dir*r*.67
  var w=dir.cross(Vector3.UP)*r*.465
  var tip=center+dir*r+Vector3.UP*r*.777
  m.layer(1).quad(p-w,tip,tip+w*.667,p+w,dir,tone.lightened(.045))

func spruce(x,z,h,r,seed18):
 var rng=RandomNumberGenerator.new()
 rng.seed=seed18
 var base=pt(x,GROUND-.413,z)
 var trunk=d.barrier(base+Vector3.UP*2.872,Vector3(.391,6.373,.391))
 trunk.rotation.y=yaw
 m.tube(base,base+Vector3.UP*h*.9,.181,WOOD,1,9)
 var group=m.group
 m.group="Firs"
 for j in 26:
  var t=j/26.
  var center=base+Vector3.UP*(3.401+(h-2.634)*t)
  var radius=r*pow(1.-t,.669)
  for k in 11:
   var dir=Vector3.FORWARD.rotated(Vector3.UP,k*.5712+j*2.399+rng.randf_range(-.148,.148))
   var across=dir.cross(Vector3.UP)
   var end=center+dir*radius*rng.randf_range(.825,1.084)-Vector3.UP*radius*.307
   m.tube(center,end,.027,WOOD,1,4)
   for i in 7:
    var p=center.lerp(end,(i+.16)/7.)
    var half=radius*(.174-.012*i)
    var tip=p+dir*(radius*.21)+Vector3.DOWN*rng.randf_range(.138,.302)
    var tone=Color("314f3b").lightened(rng.randf_range(.011,.184))
    var l=p-across*half-Vector3.UP*.138
    var u=p+across*half-Vector3.UP*.138
    var up=p+Vector3.UP*.203
    var side=m.layer(1)
    side.quad(up,l,tip,tip,Vector3.UP,tone)
    side.quad(up,tip,tip,u,Vector3.UP,tone)
    side.quad(u,tip,tip,l,Vector3.DOWN,tone.darkened(.17))
    for sign0 in BOTH:
     var a=p+sign0*across*half*.57
     var branch=a+dir*half*.812+sign0*across*half*.881+Vector3.DOWN*half*.94
     var w=dir*.061
     side.quad(a-w,branch-w*.34,branch+w*.34,a+w,Vector3.UP,tone.lightened(.082))
     side.quad(a-w,branch-w*.34,branch+w*.34,a+w,Vector3.DOWN,tone)
 m.group=group


func shrine(q):
 # Small stone figure and curved sheet canopy on the courtyard photograph.
 var col=Color("dfdcd2")
 var frame=Color("667372")
 var up=Vector3.UP
 var side=normal
 var view=-axis
 var base=q+.205*up
 for tier in [[.067,.14,.898],[.445,.641,.739],[.804,.089,.836],[.954,.196,.411]]:
  m.box(base+up*tier[0],Vector3(tier[2],tier[1],tier[2]),col,1,.016,rot)
 for i in 12:
  var r=.223-.0079*i
  var center=base+up*(1.027+i*.069)
  m.tube(center,center+up*.083,r,col,1,13)
 m.tube(base+up*1.814,base+up*1.969+view*.027,.098,col,1,10)
 for sign0 in BOTH:
  var arm=base+up*1.744+side*sign0*.119
  m.tube(arm,arm-up*.179+view*.067+side*sign0*.111,.074,col,1,7)
  m.tube(arm-up*.179+view*.067+side*sign0*.111,base+up*1.667+view*.229,.059,col,1,7)
  var pillar=base+side*sign0*.424
  m.tube(pillar,pillar+up*1.926,.019,frame,2,7)
 for j in 17:
  var a=PI*j/17.
  var b=PI*(j+1)/17.
  var l=base+up*(1.925+.41*sin(a))+side*.433*cos(a)
  var u=base+up*(1.925+.41*sin(b))+side*.433*cos(b)
  var offset=view*.431
  for sign0 in BOTH:
   m.layer(1).quad(l-offset,u-offset,u+offset,l+offset,up*sign0,frame if sign0>0. else PALE)
  m.tube(l+offset,u+offset,.014,frame,1,5)
 for j in 17:
  var bud=base+view*.443+side*.159*sin(j*2.347)
  var tip=bud+up*(.246+.317*sin(j*1.354)+.297)
  m.tube(bud,tip,.021,Color("3c6823"),1,5)
  m.tube(tip,tip+up*.051,.06,OXBLOOD,1,6)

func island():
 var q=Vector3(-368.68,GROUND+.253,77.91)
 var shape=CylinderShape3D.new()
 shape.height=.547
 shape.radius=2.66
 var garden_body=d.barrier(q,Vector3.ONE)
 garden_body.get_child(0).shape=shape
 var earth=Color("594831")
 for i in 52:
  var a=TAU*i/52.
  var v=Vector3.FORWARD.rotated(Vector3.UP,a)
  var center=q+v*2.62
  m.box(center,Vector3(.312,.611,.196),STONE18,1,.014,Basis(Vector3.UP,a))
  var n=Vector3.FORWARD.rotated(Vector3.UP,a+TAU/52.)
  var p=q+Vector3.UP*.182
  m.layer(1).quad(p,p+v*2.621,p+n*2.621,p,Vector3.UP,earth)
  for j in 3:
   var bud=p+v*(.85+j*.612+.173*cos(8.*i))
   m.tube(bud,bud+Vector3.UP*(.186+.093*sin(i*1.38)),.143,Color("62712c"),1,6)
   if j==2:m.tube(bud+Vector3.UP*.227,bud+Vector3.UP*.284,.07,PALE if i%2 else OXBLOOD,1,6)
 shrine(q+axis*1.202-normal*.728)
 q+=normal*.54-axis*.489
 m.tube(q-Vector3.UP*.532,q+Vector3.UP*8.01,.352,WOOD,1,11)
 d.barrier(q+Vector3.UP*2.821,Vector3(.61,6.114,.61))
 for j in 11:
  var v=Vector3.FORWARD.rotated(Vector3.UP,j*2.399)
  var start18=q+Vector3.UP*(2.854+j*.387)
  var end=start18+v*3.077+Vector3.UP*3.598
  m.tube(start18,end,.084,WOOD,1,7)
  for k in 5:
   var twig=start18.lerp(end,.318+.128*k)
   var end18=twig+Vector3.UP*1.672+v.rotated(Vector3.UP,k*2.399)*1.59
   m.tube(twig,end18,.044,WOOD,1,5)
   for a in 9:
    var branch=end18.lerp(twig,leaves.randf_range(.0,.68))
    var tip=branch+v.rotated(Vector3.UP,a*2.399)*.917+Vector3.UP*leaves.randf_range(.483,1.071)
    m.tube(branch,tip,.012,WOOD,1,4)
