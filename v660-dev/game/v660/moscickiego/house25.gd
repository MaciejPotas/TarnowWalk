extends "res://v660/moscickiego/fronts.gd"

# D967. Relative to H201.50 for the facades. LoD2 uses H200.07.
# Sign faces follow the September 2020 photo, not a current tenant survey.
const BASE=-13.346
const STUCCO=Color("d5d6d8")
const BAND=Color("e4ded9")
const PLINTH=Color("77686a")
const STONE25=Color("d5c7b8")
const ALLOY=Color("9c8a6a")
const PIPE=Color("733437")
const RUBY=Color("cd2c2e")
const DARK=Color("333034")
const LEAF=Color("612b35")
const WIDTH=26.80
const X=13.44
var panes25=0
var gutter_ends=[]

func part(x,y,z,w,h,b,c):
 m.box(pt(x,y+BASE,z),Vector3(w,h,b),c,GEO.PAINT if c in [STUCCO,BAND,PLINTH,STONE25] else GEO.MATTE,0.,rot)

func rod(x,y,z,u,v,t,r,c):
 tube(Vector3(x,BASE+y,z),Vector3(u,BASE+v,t),r,c)

func solid(x,y,z,w,h,b,id):
 var body=d.barrier(pt(x,BASE+y,z),Vector3(w,h,b))
 body.rotation.y=yaw
 body.name="D967_"+id

# The older LoD2 ring loses the northeast corner. The OSM footprint
# and 788/863 ALS samples on the two roof extensions agree here.
static func complete_corner(row,polygons):
 var c=[-543.479,44.712,9.71]
 row[1][2]=[c[0],c[1]]
 row[8][2]=9.71
 var rear=polygons[1][1]
 var east=polygons[2][1]
 var joint=rear[3]
 var corner=[c[0],c[1],0.]
 polygons[1][1]=[corner,rear[1],rear[2],c]
 polygons[2][1]=[east[0],corner,c,east[3]]
 var hip=polygons[14][1]
 polygons[14][1]=[hip[0],c,joint,hip[3],hip[4],hip[5]]
 polygons[17][1].insert(1,c)

static func profile(space):
 var f=preload("res://v660/moscickiego/fronts.gd").new()
 f.plane(-566.63,67.89,-540.23,63.27)
 for s in [-1.47,-1.147,-.603,0.,.603,1.147,1.47]:
  for y in [.48,1.132,2.528]:
   var p=f.pt(X+s,BASE+y,0.)
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+f.normal*.451,p-f.normal*1.221))
   var jamb=absf(s)>1.29
   var expected=("D967_Jamb"+str(int(signf(s))) if jamb else "D967_Entry")
   if not hit or str(hit.collider.name)!=expected or hit.position.distance_to(p-f.normal*(.7955 if jamb else .8))>.009:
    print("TW_MOS miss25 ",p," ",hit)
    return false
 return true

func build(scene,row):
 d=scene
 key="D967"
 d.entrance_points[key]=[]
 m.group="MOS_D967"
 var ring=row[1]
 for i in [11,10,9,6,5,4,3,2,1,0]:
  var a=ring[i]
  var b=ring[i-1]
  if i==9:b=ring[6]
  plane(a[0],a[1],b[0],b[1])
  match i:
   11,5:
    elevation([3.8],[3.8])
    sign25(.48,span-.48,3.994)
   9:elevation([2.0,9.8],[2.0,9.8])
   4:elevation([3.8,6.6,9.85,12.6],[4.4,10.4,12.2],1.385)
   0:
    elevation([9.033,14.578],[6.7,9.3,14.9],1.771)
    parking()
   2:elevation([],[])
   1:
    elevation([8.701,12.26,14.965],[8.701,12.26,14.965],1.632)
    canopy()
   _:elevation([],[])
  gutter_ends.append([pt(0.,BASE+8.141,.223),pt(span,BASE+8.141,.223)])
  if i in [0,4,1,5,11,9]:
   var u=.144
   var y=WALK.floor_sample(d,pt(u,0.,.315))-BASE
   rod(u,y+.19,.218,u,8.209,.218,.073,PIPE)
   rod(u,y+.19,.218,u,y+.105,.386,.073,PIPE)
   for h in [1.046,3.419,5.102,7.646]:part(u,h,.144,.152,.062,.243,PIPE)
 for j in gutter_ends.size():
  m.tube(gutter_ends[j-1][1],gutter_ends[j][0],.091,PIPE,GEO.MATTE,12)
 plane(-566.63,67.89,-540.23,63.27)
 vestibule()
 roof25()
 shrubs()
 # Both deciduous trees along the roadway already come from groves.json.
 var foot=pt(18.18,0.,.74)
 foot.y=WALK.floor_sample(d,foot)-.127
 spruce_at(foot,9.117,1.854,2518)
 var parts=m.bake()
 GEO._add(d,"MOS_Fir25",parts["Firs"],158.).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 var mesh=parts[m.group]
 var node=GEO._add(d,m.group,mesh,0.)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 for j in mesh.get_surface_count():
  if mesh.surface_get_material(j)==GEO._material(GEO.PAINT):
   var finish=preload("res://v660/moscickiego/house17.gd").plaster17(scene,Color.WHITE)
   finish.set_shader_parameter("grade",BASE)
   node.set_surface_override_material(j,finish)
 print("TW_MOS D967 ",panes25," ",d.entrance_points[key].size())

func wall(a,b,low,top):
 if b-a>.001 and top-low>.001:part((a+b)*.5,(low+top)*.5,-.172,b-a,top-low,.344,STUCCO)

func elevation(lower,upper,w=1.863):
 part(span*.5,.014,-.131,span,.975,.402,PLINTH)
 for j in 2:
  var y=1.048 if not j else 4.555
  var h=1.898
  var low=.498 if not j else 3.559
  var top=3.559 if not j else 8.116
  var edge=0.
  var list=lower if not j else upper
  for x in list:
   var left=x-w*.5
   var right=x+w*.5
   wall(edge,left,low,top)
   wall(left,right,low,y)
   wall(left,right,y+h,top)
   sash(x,y,w,h)
   edge=right
  wall(edge,span,low,top)
 for r in [[.537,.083,.177],[3.402,.052,.18],[3.507,.131,.253],[6.897,.084,.173],[7.087,.097,.241],
           [7.703,.277,.261],[7.921,.143,.358],[8.113,.162,.321]]:
  part(span*.5,r[0],.024,span+.066,r[1],r[2],BAND)
 rod(0.,8.141,.223,span,8.141,.223,.091,PIPE)

func sash(x,y,w,h):
 panes25+=1
 var mid=y+h*.5
 part(x,mid,-.273,w+.021,h+.039,.094,DARK)
 glazing(x,mid+BASE,-.19,w-.036,h-.071,panes25%9==0)
 for s in BOTH:
  part(x+s*(w*.5-.037),mid,-.129,.087,h,.119,ALLOY)
  part(x,mid+s*(h*.5-.036),-.118,w,.084,.12,ALLOY)
  part(x+s*(w*.5+.102),mid,.012,.222,h+.058,.146,BAND)
 for k in 13:
  var u=x+(k-6)*w/14.
  part(u,mid,-.155,.044,h-.121,.012,Color("897e69") if k%4 else ALLOY)
 part(x,mid,-.093,.082,h,.123,ALLOY)
 part(x,y+h*.689,-.084,w,.091,.133,ALLOY)
 part(x,y-.05,-.049,w+.437,.118,.433,BAND)
 part(x,y+h+.224,.018,w+.425,.461,.141,BAND)

func sign25(a,b,y):
 var x=(a+b)*.5
 part(x,y,.136,b-a,.654,.23,RUBY)
 kana_label("Santander",x+.151,BASE+y,.264,.00641,Color.WHITE)
 # Simple white oval and rising strokes from the dated street view.
 var u=x-1.071
 for j in 16:
  var t=j*TAU/16.
  var next=(j+1)*TAU/16.
  rod(u+.189*cos(t),y-.081+.062*sin(t),.262,u+.189*cos(next),y-.081+.062*sin(next),.262,.022,WHITE)
 for j in 3:
  var p=u+(j-1)*.067
  rod(p+.031,y-.078,.259,p-.036,y+.051,.259,.022,WHITE)
  rod(p-.036,y+.051,.259,p,y+(.207 if j==1 else .141),.259,.019,WHITE)

func vestibule():
 var x=X
 var y=.179
 var top=3.582
 var mid=(y+top)*.5
 # Extents of returns measured from both ALS profiles, d -2.50 to -0.80.
 for s in BOTH:
  var u=x+s*1.584
  part(u,1.703,-1.649,.591,3.789,1.707,STONE25)
  solid(u,1.703,-1.649,.591,3.789,1.707,"Jamb"+str(int(s)))
  for k in 7:part(u,.442+k*.46,-.789,.591,.016,.026,PLINTH)
  part(x+s*1.291,mid,-.826,.094,top-y,.163,ALLOY)
  part(x+s*.828,mid,-.789,.086,top-y,.114,ALLOY)
  part(x+s*.074,1.491,-.733,.05,.419,.063,IVORY)
  part(x+s*.419,1.311,-.741,.242,.079,.023,Color("d9d4c9"))
  part(x+s*1.037,1.738,-.736,.271,.114,.021,Color("736456"))
  part(x+s*.69,3.525,.37,.352,.093,.684,WHITE)
 part(x,mid,-.988,2.597,top-y,.207,DARK)
 part(x,mid,-.864,2.544,top-y,.061,Color("465257"))
 for s in BOTH:
  part(x+s*.624,2.028,-.821,.297,1.109,.021,Color("505f63"))
  part(x+s*.429,1.596,-.754,.219,.174,.017,RUBY)
  part(x+s*.429,1.597,-.741,.151,.034,.014,WHITE)
  part(x+s*1.026,1.841,-.752,.148,.217,.023,BAND)
 part(x,3.102,-.826,2.52,.724,.022,Color("667b83"))
 part(x,mid,-.791,.083,top-y,.125,ALLOY)
 for level in [.207,1.093,2.685,3.506]:part(x,level,-.782,2.629,.094,.133,ALLOY)
 part(x,.122,-.812,2.695,.114,.42,STONE)
 solid(x,mid,-.87,2.586,top-y,.14,"Entry")
 d.entrance_points[key].append([pt(x,mid+BASE,-.8),normal,axis,top-y])
 kana_label("25",11.853,BASE+2.599,-.727,.00423,SLATE)
 part(x,3.679,-.63,4.024,.216,3.756,STONE25)
 part(x,4.069,1.196,4.043,.792,.117,RUBY)
 for j in 3:
  var u=x+(j-1)*.102
  rod(u+.028,3.911,1.282,u-.048,4.079,1.282,.032,WHITE)
  rod(u-.048,4.079,1.282,u,4.229,1.282,.026,WHITE)
 for j in 14:
  var a=TAU*j/14.
  var b=TAU*(j+1)/14.
  rod(x+.29*cos(a),3.94+.079*sin(a),1.281,x+.29*cos(b),3.94+.079*sin(b),1.281,.026,WHITE)
 solid(x,3.679,-.63,4.024,.216,3.756,"Hood")
 for s in BOTH:
  part(x+s*1.968,4.065,-.624,.112,.798,3.718,PLINTH)
  solid(x+s*1.968,4.065,-.624,.112,.798,3.718,"Edge"+str(int(s)))
 for j in 7:part(x+(j-3)*.527,3.805,-.62,.041,.046,3.684,PIPE)
 for j in 6:part(x,3.807,-2.163+j*.57,3.91,.039,.037,PIPE)
 # Vertical front light, followed by two sloping rows to the eaves.
 var skin=m.layer(GEO.MATTE)
 part(x,4.136,-1.395,3.127,.63,2.2,STONE25)
 var points=[[.30,4.45],[.30,6.52],[1.03,7.02],[1.52,7.32],[1.95,7.74],[2.102,7.96],[2.497,7.981]]
 for j in range(1,points.size()):
  var a=points[j-1]
  var b=points[j]
  var lt=pt(x-1.534,BASE+a[1],-a[0])
  var rt=pt(x+1.534,BASE+a[1],-a[0])
  var up=pt(x-1.534,BASE+b[1],-b[0])
  var end=pt(x+1.534,BASE+b[1],-b[0])
  skin.quad(lt,rt,end,up,normal+Vector3.UP,Color("405261") if j<3 else Color("556979"))
  for side in BOTH:
   var u=x+side*1.534
   skin.quad(pt(u,BASE+a[1],-a[0]),pt(u,BASE+b[1],-b[0]),pt(u,BASE+b[1],-2.502),pt(u,BASE+a[1],-2.502),axis*side,Color("7d8587"))
  for k in 4:m.tube(lt.lerp(rt,k/3.),up.lerp(end,k/3.),.041,ALLOY,GEO.MATTE,8)
  if j!=3 and j!=4:m.tube(up,end,.039,ALLOY,GEO.MATTE,8)
  if j==1:m.tube(lt,rt,.047,ALLOY,GEO.MATTE,8)

func parking():
 sign25(7.84,span-.536,3.994)
 part(3.022,2.77,.462,3.606,.104,.947,Color("899697"))
 solid(3.022,2.77,.462,3.606,.104,.947,"ServiceRoof")
 for u in [1.804,4.201]:
  part(u,1.321,.042,.98,2.242,.176,PLINTH)
  part(u,1.321,.146,.871,2.104,.094,Color("b1aca4"))
  part(u,1.517,.202,.713,.641,.079,SLATE)
  part(u,1.512,.255,.492,.368,.036,Color("45626a"))
  part(u,1.064,.216,.732,.179,.209,STONE)
  if u<3.:
   part(u,1.879,.211,.589,.086,.049,DARK)
   for j in 3:part(u+.28,1.004+j*.043,.325,.057,.024,.015,WHITE)
  else:
   part(u,1.338,.263,.283,.026,.032,WHITE)
   part(u,.742,.229,.513,.198,.079,SLATE)
  solid(u,1.321,.151,.981,2.242,.312,"Kiosk"+str(int(u)))
  rod(u,2.797,.759,u,3.096,.027,.029,PIPE)
 part(2.952,3.819,.574,.103,.779,1.221,RUBY)
 for sign_side in BOTH:
  for j in 3:
   var offset=.628+j*.087
   rod(2.952+sign_side*.061,3.682,offset,2.952+sign_side*.061,3.86,offset-.062,.033,WHITE)
 rod(2.937,2.637,.038,2.937,2.637,1.081,.036,SLATE)
 for i in 7:
  var x=1.328+1.149*i
  var h=WALK.floor_sample(d,pt(x,0.,1.362))-BASE
  rod(x,h,1.361,x,h+.968,1.361,.027,ALLOY)
  if i<6:
   var y=WALK.floor_sample(d,pt(x+1.149,0.,1.362))-BASE
   for rise in [.526,.962]:rod(x,h+rise,1.361,x+1.149,y+rise,1.361,.029,ALLOY)
   solid(x+.574,h+.461,1.361,1.155,.978,.063,"Ramp"+str(i))
 for loc in [[12.86,4.938],[10.461,4.466]]:
  var x=loc[0]
  var y=maxf(4.704,loc[1]-.314)
  part(x,y,.471,.874,.623,.419,BAND)
  rod(x-.126,y,.646,x-.126,y,.687,.236,PLINTH)
  for j in 6:part(x-.125,y+(j-2.5)*.064,.699,.373,.024,.021,BAND)
  for s in BOTH:
   part(x+s*.311,y-.327,.322,.053,.048,.654,SLATE)
   part(x+s*.311,y,.057,.048,.729,.19,SLATE)

func canopy():
 part(5.263,3.572,.737,10.488,.236,1.534,PIPE)
 solid(5.263,3.572,.737,10.488,.236,1.534,"RearRoof")
 for u in [1.,5.,9.713]:
  rod(u,2.902,-.021,u,3.495,1.403,.041,SLATE)

func roof25():
 for s in [7.38,9.07,12.72,14.36,18.04,19.51]:
  var t=4.989
  var basis=rot*Basis(Vector3.RIGHT,atan(.446))
  var center=pt(s,BASE+8.24+(t-2.5)*.446,-t)
  m.box(center,Vector3(.951,.176,1.264),PLINTH,GEO.MATTE,0.,basis)
  m.box(center+basis.y*.104,Vector3(.811,.048,1.109),Color("393743"),GEO.MATTE,0.,basis)
 for r in [[6.72,7.75,1.04,.68,212.8],[8.005,7.585,.61,.63,212.8],[7.32,8.75,.68,1.1,212.8],
           [1.355,5.225,.33,.49,211.06],[6.255,1.925,.37,.43,211.03],[25.745,11.065,.53,.43,211.05],[7.435,11.135,.49,1.189,212.51],[18.9,7.825,1.133,.968,212.81],
           [24.515,7.665,1.781,.824,211.89],[13.3,16.5,1.1,1.24,211.28],
           [.445,15.785,.71,1.17,211.07],[9.375,16.31,.67,1.4,211.84],[14.495,16.25,.81,.74,211.97],
           [17.5,16.585,.62,1.07,211.84],[11.235,7.7,.57,.66,212.87],[12.06,11.175,.44,1.05,212.59],
           [21.43,16.05,.32,.46,211.47]]:
  var h=r[4]-201.5
  part(r[0],h-1.153,-r[1],r[2]-.064,2.177,r[3]-.062,Color("9d413a") if r[0]!=13.3 else STONE)
  part(r[0],h-.062,-r[1],r[2],.124,r[3],PIPE if r[0]!=13.3 else WHITE)
  if r[0]==13.3:continue
  for j in int(r[2]/.392):part(r[0]-r[2]*.5+.211+.392*j,h+.013,-r[1],.206,.031,r[3]*.514,DARK)
 # Camera bracket near the west end of the historical fascia.
 rod(.758,3.199,.045,.758,3.199,.424,.044,IVORY)
 part(.694,3.213,.435,.246,.119,.146,BAND)
 part(.56,3.208,.438,.038,.085,.098,DARK)

func shrubs():
 var rng=RandomNumberGenerator.new()
 rng.seed=251905
 var bed=m.layer(GEO.MATTE)
 for j in 28:
  var corners=[]
  for offset in [[0,.09],[1,.09],[1,1.35],[0,1.35]]:
   var p=pt(1.23+(j+offset[0])*.25,0.,offset[1])
   p.y=WALK.floor_sample(d,p)+.018
   corners.append(p)
  bed.quad(corners[0],corners[1],corners[2],corners[3],Vector3.UP,Color("59473d"))
  m.tube(corners[2],corners[3],.043,STONE,GEO.MATTE,6)
 for row in [[2.21,.75,1.77,.711],[4.62,.601,1.97,.754],[7.54,.69,1.55,.691]]:
  var x=row[0]
  var z=row[1]
  var bottom=WALK.floor_sample(d,pt(x,0.,z))-BASE
  var height=row[2]-bottom
  var surface=m.layer(GEO.MATTE)
  for i in 21:
   var a=TAU*i/21.
   var dx=cos(a)*row[3]
   var dz=sin(a)*row[3]
   rod(x,bottom,z,x+dx*.826,bottom+height*.643,z+dz*.826,.023,PIPE)
   for j in 13:
    var t=(j+.5)*PI/13.
    var radius=sin(t)*rng.randf_range(.741,1.)
    var c=LEAF.lightened(rng.randf_range(.012,.134))
    var size=rng.randf_range(.162,.233)
    var center=pt(x+dx*radius,BASE+bottom+height*(.541+.399*cos(t)),z+dz*radius)
    var direction=rot*Vector3(cos(a)*sin(t),cos(t),sin(a)*sin(t))
    var u=rot*Vector3(-sin(a),0.,cos(a))
    var v=u.cross(direction)
    m.box(center-direction*.076,Vector3(size,size,size),c,GEO.MATTE,0.,Basis(u,v,-direction))
    for k in 5:
     var tangent=u.rotated(direction,k*2.4)
     var w=direction.cross(tangent)*.048
     var tip=center+tangent*size*.86+direction*rng.randf_range(.041,.125)
     surface.quad(center-w,tip-w*.373,tip+w*.419,center+w,direction,c.lightened(.039))
  solid(x,bottom+height*.43,z,row[3]*1.441,height*.87,row[3]*1.431,"Bush"+str(int(x)))
