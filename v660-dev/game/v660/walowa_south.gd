extends RefCounted

# Street edge indices run from vertex i - 1 to i. Leave the structural
# walls, roof mesh, rear elevations and collision faces in district.gd.
const STREET={"DAC3":[12,0],"DAC4":[1],"DC5F":[1],"DB72":[0,1],"D7A6":[1],"DB73":[1],"DB74":[1]}
var f
var key
var ink
var straw
var glaze
var rust

func build(host):
 prepare_facade(host)
 corner31()
 tobacco33()
 ceramics35()
 balcony37()
 forteczna()

func prepare_facade(host):
 f=host
 ink=f.d.material("342d29",.56)
 straw=f.d.material("e4cfa6",.84)
 glaze=f.d.material("becac4",.84)
 rust=f.d.material("aa5340",.86)

func start(id,a,b,level,cap,finish):
 key=id
 f.datum=level
 f.front(a,b)
 f.band((cap-.86)*.5,.124,cap+.86,finish,.081)
 f.band(.026,.197,.77,f.stone,.153)
 for y in [3.775,cap-.218]:
  f.band(y,.235,.148,f.cream,.265)
  f.band(y+.117,.287,.076,f.white,.383)
 f.band(cap+.025,.296,.074,f.zinc,.424)

func shop(x,w,entry,kind):
 var depth=.086 if key=="DB72" and entry and x>f.width*.5 else .236
 if key=="DB74" and entry and kind==44:
  west_door(x,w)
 else:
  f.retail(x,w,depth,entry,{"DAC3":31,"DAC4":33,"DC5F":35,"DB72":37}.get(key,kind))
 if not entry:return
 var foot=f.pos(x,0.,0.)
 var grade=f.d.height(foot.x,foot.z)
 var h=f.datum+3.155-grade
 foot.y=grade+h*.5
 if not f.d.entrance_points.has(key):f.d.entrance_points[key]=[]
 f.d.entrance_points[key].append([foot,f.basis.z,f.basis.x,h])

func baluster(x,y,z,side):
 var last=f.pos(x,y+.216,z)
 for t in range(1,13):
  var u=t/12.
  var bow=.314*sin(PI*u)*(1.25-u)
  var cur=f.pos(x+side*bow,y+.216+u*.823,z+(bow if side==0 else 0.))
  f.merchandise.tube(last,cur,.021,Color("27211e"),2,6)
  last=cur

func rail(x,y,w,bowed):
 for side in [-1,1]:
  f.box(x+w*.321*side,y-.34,.552,.217,.59,.873,f.cream,.069*side)
  f.box(x+w*.321*side,y-.177,.821,.287,.188,.752,f.white)
  f.box(x+side*(w*.5-.07),y+.556,.851,.062,1.016,.057,ink)
  for off in [.189,1.036]:f.box(x+side*(w*.5-.07),y+off,.742,.057,.063,1.047,ink)
 f.box(x,y,.762,w+.165,.17,1.216,f.cream)
 f.box(x,y+.092,.802,w+.192,.044,1.219,f.zinc)
 for off in [.213,.907,1.049]:f.box(x,y+off,1.31,w,.048,.053,ink)
 if bowed:
  for side in [-1,1]:
   for j in 6:baluster(x+side*(w*.5-.07),y,.367+j*.165,side)
   f.box(x+side*(w*.5+.171),y+.561,.849,.049,.048,1.103,ink)
   f.box(x+side*(w*.5-.07),y+.561,1.442,.05,.05,.314,ink)
  f.box(x,y+.561,1.578,w,.049,.043,ink)
 for j in 17:
  var u=x+(j-8)*w/17.
  if bowed:baluster(u,y,1.312,0)
  else:f.box(u,y+.607,1.307,.028,.851,.032,ink)
  if j%2==1:f.arc(u,y+.543,1.579 if bowed else 1.335,.132,.231,.022,.031,ink,0.,TAU,13)

func gable(x,y,w):
 for side in [-1,1]:
  f.box(x+side*w*.25,y+.196,.381,w*.554,.132,.287,f.white,-side*.367)
 f.box(x,y,.359,w+.1,.102,.247,f.cream)
 f.box(x,y+.148,.42,.186,.157,.111,f.white,.785)

func corner31():
 start("DAC3",Vector2(297.77,-228.71),Vector2(284.9,-231.12),4.115,13.335,straw)
 for i in 5:
  var x=f.width*(i+.5)/5.
  for level in 2:
   f.window(x,5.854+4.152*level,.247,1.346,2.447,ink,i==1 and level==1)
   f.box(x,7.353+4.152*level,.361,1.957,.188,.357,f.white)
  shop(x,1.922,i==1,3)
  for j in 3:f.box(x+(j-1)*.517,12.761,.304,.177,.394,.268,f.cream)
 f.band(8.028,.235,.161,f.white,.291)
 for j in 5:
  var u=f.width*(j+.5)/5.
  f.box(u,8.48,.272,1.795,.49,.103,f.cream)
  f.box(u,8.48,.343,1.59,.334,.061,straw)
  f.box(u,8.48,.416,.247,.247,.084,f.white,.785)
 f.band(3.432,.337,.439,ink,.118)
 f.text(f.width*.5,3.421,.419,"FTAROWSKI",.241)
 # Wałowa side of the chamfer, with the iron stay in the vertical plane of the arm.
 var mount=f.pos(f.width-.32,3.319,.204)
 var out=(f.basis.z-.44*f.basis.x).normalized()
 f.d.wall_lamp(mount,out.cross(Vector3.UP),out,f.yaw-atan(.44))
 f.merchandise.ring(mount+out*.365-Vector3.UP*.075,out.cross(Vector3.UP),.183,.022,Color("342d29"),2,18)
 start("DAC3",Vector2(284.9,-231.12),Vector2(282.81,-229.7),4.115,13.335,straw)
 var c=f.width*.5
 shop(c,1.737,true,3)
 # Flat transom under the triangular pediment. No segmental fanlight.
 f.box(c,5.534,.271,1.776,3.247,.239,f.cream)
 f.box(c,5.534,.414,1.471,3.129,.097,ink)
 f.box(c,5.534,.478,1.337,2.994,.054,f.d.panes[0])
 f.box(c,5.534,.532,.061,3.033,.072,ink)
 f.box(c,6.525,.542,1.39,.081,.069,ink)
 for side in [-1,1]:
  f.box(c+side*.813,5.564,.416,.145,3.165,.194,f.white)
  f.box(c+side*.912,5.564,.346,.052,3.215,.153,f.cream)
  f.box(c+side*.813,7.074,.461,.274,.137,.245,f.white)
  f.box(c+side*.547,7.421,.36,1.234,.137,.331,f.white,-side*.424)
  f.box(c+side*.403,7.351,.418,.88,.056,.104,f.cream,-side*.424)
 f.box(c,7.166,.379,2.249,.097,.365,f.white)
 f.box(c,11.739,.347,1.971,.154,.315,f.white)
 f.box(c,11.855,.382,2.082,.078,.36,f.cream)
 f.window(c,9.979,.281,1.346,2.483,ink,true)
 rail(c,3.881,2.238,false)
 for side in [-1,1]:
  var endpoint=c+side*.737
  for j in 5:f.box(endpoint,3.119+.131*j,.478+j*.062,.231+.042*j,.136,.471+.175*j,f.cream)
  f.arc(endpoint,3.431,1.074,.146,.172,.051,.094,f.white,0.,TAU,14)
 for side in [-1,1]:f.box(c+side*1.099,8.491,.224,.198,9.412,.183,f.cream)

func attic33():
 # The two parapet crowns follow the paired bays in Jeff031908 views 10 and 11.
 # Limit this skin to the street wall. Keep the surveyed roof and party walls.
 var pitch=f.width*.25
 f.band(13.655,.028,3.29,f.cream,.288)
 for i in 4:
  var x=pitch*(i+.5)
  f.box(x,13.305,.198,1.33,1.894,.107,ink)
  f.box(x,13.305,.262,1.195,1.758,.049,f.d.panes[0])
  f.box(x,13.305,.308,.064,1.776,.064,ink)
  f.box(x,13.792,.311,1.24,.068,.071,ink)
  f.box(x,12.327,.251,1.534,.078,.324,f.zinc)
 var crowns=preload("res://v660/models.gd").new()
 var surface=crowns.layer(1)
 for pair in [1,3]:
  var x=pair*pitch
  var shoulder=pitch-.82
  var profile=[Vector2(-pitch,15.3),Vector2(-shoulder,16.548),Vector2(shoulder,16.548),Vector2(pitch,15.3)]
  var a=f.pos(x-pitch,15.3,.172)
  var b=f.pos(x-shoulder,16.548,.172)
  var c=f.pos(x+shoulder,16.548,.172)
  var d=f.pos(x+pitch,15.3,.172)
  var back=f.basis.z*.288
  surface.quad(a,b,c,d,f.basis.z,Color("eedbc1"))
  surface.quad(a-back,d-back,c-back,b-back,-f.basis.z,Color("eedbc1"))
  for j in 3:
   var p=profile[j]
   var q=profile[j+1]
   var mid=p.lerp(q,.5)
   f.box(x+mid.x,mid.y,.028,p.distance_to(q)+.051,.095,.404,f.roof,(q-p).angle())
  f.box(x,16.47,.22,.134,.159,.079,f.red,.785)

 var node=MeshInstance3D.new()
 node.name="DAC4Parapet"
 node.mesh=crowns.bake()["shell"]
 node.visibility_range_end=148.
 node.visibility_range_end_margin=12.
 f.d.add_child(node)

func tobacco33():
 start("DAC4",Vector2(307.11,-226.59),Vector2(297.77,-228.71),3.833,12.067,straw)
 for i in 4:
  var x=f.width*(i+.5)/4.
  for level in 2:
   f.window(x,5.872+3.766*level,.228,1.343,2.336,ink,i==level)
   f.box(x,7.196+3.766*level,.362,1.707,.162,.209,f.cream)
  f.box(x,4.031,.312,1.092,.328,.13,f.cream)
  f.box(x,4.031,.381,.928,.216,.041,straw)
  for side in [-1,1]:
   f.box(x+.534*side,4.037,.411,.043,.329,.074,f.white)
   f.box(x,4.031+.138*side,.407,1.052,.043,.068,f.white)
 attic33()
 f.band(11.748,.227,.075,f.cream,.173)
 for pair in [1,3]:
  for y in [7.417,11.173]:
   f.box(f.width*pair*.25,y,.355,4.286,.162,.316,f.white)
   f.box(f.width*pair*.25,y+.121,.397,4.379,.063,.323,f.cream)
 shop(1.057,1.287,true,3)
 shop(3.582,3.017,false,3)
 shop(6.103,1.343,true,3)
 shop(8.176,2.034,false,6)
 f.box(5.5,3.409,.42,6.422,.573,.181,ink)
 f.text(5.294,3.407,.534,"TABAK",.382)
 # Hang the blade from the pier between the door and the right display.
 var blade=7.014
 var gold=f.d.material("daa340",.49,.18)
 for side in [-1,1]:
  f.box(5.5+3.1*side,3.41,.532,.067,.507,.087,f.metal)
  f.box(5.5,3.41+.264*side,.532,6.20,.045,.072,f.metal)
  f.text(blade+side*.092,3.087,1.14,"TABAK",.142)
  var sign_node=f.d.get_child(-1)
  sign_node.modulate=Color("2a1b13")
  sign_node.rotation.y=f.yaw+side*PI*.5
  f.box(blade,3.317,1.14+side*.303,.039,.185,.041,ink)
 f.box(blade,3.424,.994,.078,.067,1.231,ink)
 f.box(blade,3.087,1.14,.161,.32,.837,gold)

# A continuous eaves course spans the exposed cut edges of the survey.
# Follow the party wall to the rear instead of overlapping the neighbour.
func apron(eave,rise,run,west,east):
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var a=f.pos(-.021,eave,.108)
 var b=f.pos(f.width+.021,eave,.108)
 var c=f.pos(f.width+west,eave+rise,-run)
 var d=f.pos(east,eave+rise,-run)
 var n=(b-a).cross(d-a).normalized()
 for pt in [a,c,b,a,d,c]:
  st.set_normal(n)
  st.add_vertex(pt)
 var course=MeshInstance3D.new()
 course.mesh=st.commit()
 course.material_override=f.d.roof_material("756660")
 f.d.add_child(course)
 f.band(eave-.034,.142,.118,f.zinc,.204)

func ceramics35():
 start("DC5F",Vector2(314.03,-224.59),Vector2(307.11,-226.59),3.599,7.974,rust)
 apron(8.357,2.284,3.6,-.251,.271)
 f.band(1.624,.168,4.282,f.white,.073)
 var c=f.width*.5
 for j in 8:f.band(.219+j*.457,.217,.019,f.stone,.024)
 for side in [-1,1]:
  var x=c+side*1.624
  shop(x,2.029,side==1,6)
  f.arc(x,2.648,.615,1.198,.927,.17,.237,f.cream,0.,PI,23)
  for i in 23:
   var dx=(i-11)*.097
   var h=.878*sqrt(maxf(.0,1.-dx*dx/1.26))
   f.box(x+dx,2.648+h*.5,.663,.1,h+.012,.046,f.d.glass)
  var foot=f.pos(x,0.,0.)
  var low=f.d.height(foot.x,foot.z)-f.datum
  for k in [-1,1]:
   f.box(x+k*1.198,(2.671+low)*.5,.615,.171,2.671-low,.235,f.cream)
   f.box(x+k*1.198,2.643,.652,.269,.111,.301,f.white)
   f.box(x+k*1.103,(low+2.644)*.5,.671,.047,2.644-low,.146,f.white)
  f.arc(x,2.648,.677,1.106,.84,.052,.149,f.white,0.,PI,31)
  f.window(x,5.446,.241,1.573,2.062,ink,side==-1)
  f.box(x,6.794,.287,2.024,.193,.183,f.white)
  f.box(x,7.375,.268,1.423,.51,.157,f.cream)
  f.box(x,7.375,.365,1.149,.328,.088,ink)
  f.box(x,7.375,.438,.064,.336,.044,f.white)
  for k in [-1,1]:
   f.box(x+k*.904,5.499,.313,.153,2.452,.182,f.white)
   for i in 4:f.box(x+k*1.044,4.551+i*.607,.295,.212,.133,.127,f.white)
 f.band(7.228,.172,1.042,f.white,.082)
 # Run the coping to the full extent of the wall.
 var half=f.width*.5
 var prev=Vector2(0.,8.267)
 var copper=f.d.material("7d948c",.62)
 for i in range(1,65):
  var u=f.width*i/64.
  var pt=Vector2(u,8.267+1.872*exp(-pow(absf(u-half)/1.77,3.)))
  var mid=prev.lerp(pt,.5)
  f.box(mid.x,(mid.y+7.884)*.5,.164,f.width/64.+.001,mid.y-7.884,.298,f.white)
  f.box(mid.x,mid.y,.134,prev.distance_to(pt)+.041,.133,.583,copper,(pt-prev).angle())
  f.box(mid.x,mid.y+.083,.138,prev.distance_to(pt)+.035,.051,.554,f.white,(pt-prev).angle())
  prev=pt
 # Recessed dark oculus inside the stone lip.
 var recess=MeshInstance3D.new()
 var disk=CylinderMesh.new()
 disk.top_radius=.487
 disk.bottom_radius=.487
 disk.height=.041
 disk.radial_segments=32
 recess.mesh=disk
 recess.material_override=ink
 recess.transform=Transform3D(f.basis*Basis(Vector3.RIGHT,PI*.5),f.pos(c,8.927,.332))
 recess.visibility_range_end=148.
 recess.visibility_range_end_margin=12.
 f.d.add_child(recess)
 f.arc(c,8.927,.376,.498,.498,.102,.127,f.stone,0.,TAU,32)
 f.arc(c,8.927,.411,.602,.602,.054,.096,f.cream,0.,TAU,36)
 for line in range(-2,3):
  f.box(c,8.927+line*.143,.382,2.*sqrt(.206-line*line*.020449),.031,.033,f.zinc)
 f.box(c,10.277,.214,.359,.412,.357,f.cream)
 f.box(c,10.456,.214,.441,.093,.436,copper)
 var globe=MeshInstance3D.new()
 var ball=SphereMesh.new()
 ball.radius=.219
 ball.height=.438
 ball.radial_segments=18
 ball.rings=10
 globe.mesh=ball
 globe.material_override=f.metal
 globe.position=f.pos(c,10.643,.219)
 globe.visibility_range_end=148.
 globe.visibility_range_end_margin=12.
 f.d.add_child(globe)
 f.box(c,3.974,.415,3.479,.395,.126,ink)
 f.text(c,3.982,.512,"KROPKA NA KUBKU",.168)

func balcony37():
 start("DB72",Vector2(329.18,-217.63),Vector2(314.03,-224.59),3.252,8.519,f.cream)
 apron(8.704,2.284,3.6,-.264,-.207)
 var c=f.width*.5
 for i in 5:
  var x=f.width*(i+.5)/5.
  f.window(x,5.633 if i==2 else 5.952,.235,1.611,3.157 if i==2 else 2.367,f.white if i<3 else ink,i==3)
  for side in [-1,1]:
   f.box(x+side*.922,5.907,.322,.111,2.826,.17,f.white)
  f.box(x,7.436,.346,2.267,.154,.302,f.white)
  # Leave the central bay clear for the pediment.
  if i!=2:
   f.box(x,7.906,.245,2.688,.496,.185,f.white)
   f.box(x,7.906,.352,2.482,.33,.054,f.cream)
   f.box(x,7.906,.394,2.344,.238,.042,glaze)
  if i==3:
   for side in [-1,1]:
    f.box(x+side*.917,1.583,.328,.161,3.187,.397,f.white)
   f.box(x,3.124,.333,1.977,.124,.458,f.cream)
  shop(x,[2.059,1.522,2.875,1.63,2.818][i],i in [1,3],3 if i==0 else 6)
 f.box(f.width*.703,3.364,.426,f.width*.565,.49,.181,ink)
 f.text(f.width*.701,3.371,.543,"SOLARIUM",.234)
 gable(c,7.61,2.761)
 rail(c,3.958,3.062,true)
 for i in 32:
  var dx=(i-15.5)*.179
  var rise=clampf((2.885-absf(dx))*1.56,.055,2.517)
  f.box(c+dx,8.492+rise*.5,-.148,.184,rise,.983,glaze)
 for side in [-1,1]:
  f.box(c+side*2.087,9.748,-.132,3.112,.153,1.144,f.zinc,-side*1.001)
 f.box(c,11.021,-.131,2.675,.152,1.146,f.zinc)
 f.window(c,9.64,.392,1.533,1.433,f.white,false)
 f.box(f.width-.16,4.026,.432,.139,8.889,.148,f.zinc)
 f.box(f.width-.277,3.869,.942,.108,.107,1.417,ink)
 f.merchandise.ring(f.pos(f.width-.277,3.534,.769),f.basis.x,.286,.027,Color("28201b"),2,24)
 f.box(f.width-.277,3.496,1.51,.419,.516,.422,f.d.lit)
 for j in [-1,1]:f.box(f.width-.277,3.496+j*.281,1.51,.531,.079,.55,ink)

# Wałowa 41 photograph, left margin. Keep the entrance probe on the
# survey line shared with the adjoining shops. Fit-out is indicative.
func west_door(x,w):
 var foot=f.pos(x,0.,0.)
 var b=f.d.height(foot.x,foot.z)-f.datum
 var h=3.155-b
 f.box(x,b+h*.5,.252,w+.212,h+.083,.127,f.cream)
 f.box(x,b+h*.5,.349,w,h,.121,f.walnut)
 f.box(x,2.833,.429,w-.176,.472,.065,f.d.panes[0])
 f.box(x,b+(2.396-b)*.5,.427,w-.218,2.396-b,.063,f.d.panes[0])
 f.box(x,2.498,.466,w-.084,.133,.079,f.walnut)
 # Two separate offers on the lower panel and glazing, using generic text.
 var green=f.d.material("337549",.69)
 f.box(x,b+.444,.467,w-.178,.813,.049,f.walnut)
 f.box(x,b+.45,.501,w-.319,.679,.033,green)
 f.text(x-.081,b+.581,.526,"KREDYTY",.137)
 for j in 3:f.box(x-.078,b+.423-j*.071,.528,.59-j*.058,.019,.013,f.pale)
 f.box(x+.034,b+1.063,.477,.519,.257,.027,green)
 f.box(x+.034,b+1.119,.503,.412,.068,.028,f.cream)
 f.box(x+.034,b+1.119,.523,.337,.036,.014,f.red)
 f.text(x+.034,b+1.018,.503,"RATY",.074)
 f.box(x,b+1.817,.473,.334,.145,.024,f.white)
 f.box(x-.513,b+1.284,.533,.054,.416,.18,f.metal)
 f.box(x,b+.019,.402,w+.151,.071,.524,f.zinc)
 f.box(x+.926,2.842,.277,.215,.267,.129,f.soot)
 f.box(x+.926,2.874,.367,.121,.121,.068,f.white)

func west_guard(x):
 # The short guard stands on the first floor sill, in front of the glazing.
 for off in [-.692,.692]:
  f.box(x+off,4.963,.641,.037,.454,.039,ink)
  f.box(x+off,5.124,.525,.037,.033,.265,ink)
 for y in [4.821,5.124]:f.box(x,y,.641,1.464,.032,.036,ink)
 for j in range(-4,5):
  var u=x+j*.143
  f.box(u,4.997,.641,.021,.372,.026,ink)
  if j%2==0:f.arc(u,4.974,.664,.089,.111,.019,.022,ink,0.,TAU,12)
 for y in [4.298,7.514]:
  f.box(x,y,.309,1.677,.584,.193,f.cream)
  for j in range(-1,2):
   f.box(x+j*.524,y,.416,.457,.411,.043,f.pale)
   f.box(x+j*.524,y,.443,.381,.349,.029,f.cream)
  f.box(x,y+.312,.369,1.814,.092,.218,f.white)
 f.box(x,7.911,.413,1.874,.094,.355,f.zinc)

func west_relief(x):
 f.box(x,12.254,.306,1.789,1.044,.161,f.white)
 f.arc(x,12.269,.433,.289,.184,.073,.102,f.stone,0.,TAU,22)
 f.box(x,12.268,.416,.492,.246,.13,f.metal)
 for side in [-1,1]:
  f.arc(x+side*.318,12.209,.448,.157,.179,.049,.097,f.cream,0.,PI,12)
  for j in 3:
   f.box(x+side*(.351+j*.079),12.267-j*.065,.481,.084,.144,.094,f.white,-side*.615)
 f.box(x,11.798,.406,1.817,.071,.231,f.zinc)

# Forteczna corner. The two western axes (against 41) have photographic
# coverage. The remaining rhythm and shop layout are provisional.
func forteczna():
 start("DB74",Vector2(369.74,-198.58),Vector2(354.8,-206.37),2.37,13.44,straw)
 var shader=Shader.new()
 shader.code="""
shader_type spatial;
varying vec2 facade;
void vertex(){
 vec3 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 facade=vec2(dot(world.xz,normalize(MODEL_MATRIX[0].xz)),world.y);
}
void fragment(){
 vec2 uv=facade/vec2(.269,.079);
 vec2 footprint=fwidth(uv);
 uv.x+=mod(floor(uv.y),2.)*.5;
 vec2 edge=.5-abs(fract(uv)-.5);
 float seed=fract(sin(dot(mod(floor(uv),53.),vec2(17.27,4.38)))*1583.71);
 vec2 joint=smoothstep(vec2(.016,.038)-footprint*.48,vec2(.023,.061)+footprint*.48,edge);
 vec3 fired=mix(vec3(.53,.384,.168),vec3(.785,.622,.358),seed);
 ALBEDO=mix(mix(vec3(.36,.28,.187),fired,joint.x*joint.y),vec3(.614,.483,.273),smoothstep(.2,.88,footprint.y));
 ROUGHNESS=.89;
}
"""
 var brick=ShaderMaterial.new()
 brick.shader=shader
 f.band(8.576,.191,9.418,brick,.047)
 f.band(1.962,.192,3.675,f.cream,.048)
 # The photographed entrance has a warmer render and a tiled base.
 var west=5.*f.width/6.
 var sand=f.d.material("e8cf99",.88)
 var tile=f.d.material("be907d",.86)
 f.box(west,1.959,.221,f.width/3.,3.643,.039,sand)
 for i in 12:
  var length=f.width/36.
  var u=west+(i-5.5)*length
  if i in [7,8,9,10]:continue
  f.box(u,.077,.263,length-.011,.634,.037,tile)
 for i in 8:f.band(.401+i*.433,.248,.018,f.stone,.019)
 var spacing=f.width/6.
 f.box(f.width-spacing,12.931,.247,spacing*2.,.319,.083,f.white)
 for i in 6:
  var x=spacing*(i+.5)
  var entry=i in [2,5]
  shop(x,1.378 if entry else 2.094,entry,43 if i<3 else 44)
  for level in 2:
   var balcony=i==0 or (i==4 and level==1)
   var y=5.998+level*4.467
   var h=3.086 if balcony else 2.382
   if balcony:y-=.352
   f.box(x,y,.294,1.661,h+.171,.148,f.cream)
   var frame=f.walnut if i==5 and level==0 else f.white
   f.box(x,y,.376,1.47,h,.097,frame)
   f.box(x,y,.437,1.293,h-.164,.051,f.d.panes[int(i==2 and level==0)])
   var single_light=i==5
   f.box(x,y-(.332 if single_light else 0.),.491,.068,h-(.821 if single_light else .156),.059,frame)
   f.box(x,y+h*.5-.762,.498,1.403,.093,.063,frame)
   f.box(x,y-h*.5-.096,.448,1.873,.112,.388,f.zinc)
   if i==5:
    if level==0:west_guard(x)
    else:west_relief(x)
    continue
   if not balcony:
    f.box(x,y-h*.5-.503,.319,1.674,.617,.219,f.cream)
    f.box(x,y-h*.5-.517,.442,1.408,.421,.079,straw)
    for k in range(-2,3):f.box(x+k*.292,y-h*.5-.508,.493,.049,.433,.061,f.white)
   if level==0:
    f.box(x,7.636,.352,1.921,.138,.326,f.white)
    for j in range(-3,4):f.box(x+j*.219,7.463,.371,.097,.171,.218,f.cream)
   elif i==4:west_relief(x)
   else:
    f.box(x,12.254,.306,1.789,.832,.161,f.white)
    f.arc(x,12.263,.442,.397,.227,.072,.089,f.stone,0.,TAU,24)
    f.box(x,12.25,.466,.261,.261,.117,f.metal,.785)
    for side in [-1,1]:
     f.arc(x+side*.446,12.261,.459,.164,.129,.054,.079,f.cream,0.,TAU,14)
  if i==0:
   for deck in [4.079,8.546]:iron43(x,deck)
  if i==4:iron43(x,8.546)
  if i in [0,5]:f.box(x+(1.218 if i else -1.218),6.433,.354,.112,13.513,.126,f.zinc)
 # Only the western crown is visible on the photograph of number 41.
 for i in [1,4]:
  # Leave the consoles above the first shop clear of the fascia.
  if i==4:
   var center=spacing*5.03
   var length=spacing*1.61
   f.box(center,3.437,.357,length+.066,.517,.149,ink)
   f.box(center,3.437,.428,length,.466,.044,f.red)
   f.text(center,3.538,.481,"finanse i kredyty",.31)
   f.text(center,3.301,.481,"niezależny doradca finansowy",.15)
  else:
   var center=spacing*1.98
   f.box(center,3.439,.363,spacing*1.844,.457,.172,ink)
   f.text(center,3.435,.477,"USŁUGI",.193)

 crown43(f.width*.75)
 return43(brick)

func iron43(x,deck):
 rail(x,deck,2.334,false)
 # Close both ends of the cantilever. Scrolls on the ironwork.
 for side in [-1,1]:
  var u=x+side*1.097
  for i in 6:
   f.box(u,deck+.609,.36+i*.158,.038,.826,.039,ink)
  f.box(u,deck+.926,.776,.057,.032,1.128,ink)
  f.box(u,deck+.603,1.308,.061,.948,.062,ink)
  f.box(u,deck+1.108,1.308,.094,.094,.094,f.metal,.785)
  for j in 3:
   var a=x+side*(.142+.279*j)
   f.arc(a,deck+.776,1.34,.097,.097,.019,.034,ink,0.,TAU,13)

func return43(brick):
 # Edge 0, facing the square. Keep the existing street door station.
 start("DB74",Vector2(364.06,-189.27),Vector2(369.74,-198.58),2.37,13.44,straw)
 var buff=f.d.material("d0ab71",.87)
 var plinth=f.d.material("be8d78",.89)
 f.band(1.534,.187,4.478,f.d.material("edc57d",.88),.095)
 f.band(.463,.294,.091,buff,.114)
 f.band(.037,.266,.936,plinth,.096)
 for i in 8:f.band(.542+i*.409,.236,.026,buff,.031)
 f.band(8.486,.194,9.112,brick,.081)
 for side in [-1,1]:
  f.box(f.width*.5+side*(f.width*.5-.403),8.52,.252,.807,9.182,.135,buff)
  f.box(f.width*.5+side*(f.width*.5-.821),8.49,.288,.087,9.246,.173,straw)
 for y in [4.112,12.919]:
  f.box(f.width*.5,y,.28,f.width-1.566,.235,.151,buff)
  f.box(f.width*.5,y,.369,f.width-1.566,.067,.073,straw)
 f.band(3.683,.296,.127,buff,.175)
 # Street plate between the rainwater pipe and the corner (April 2018).
 var pipe=f.width-.914
 var plate=f.width-.414
 var slate=f.d.material("2b3a54",.61)
 f.box(pipe,6.758,.422,.112,13.511,.124,f.zinc)
 f.box(pipe,.373,.435,.149,1.164,.158,ink)
 for y in [.884,3.588,8.473,12.898]:
  f.box(pipe,y,.414,.167,.051,.23,ink)
 f.box(plate,2.38,.309,.649,.18,.091,f.white)
 f.box(plate,2.38,.367,.622,.155,.037,slate)
 f.text(plate,2.38,.401,"ul. Forteczna",.087)
 for row in 2:
  for i in 18:
   var u=(i+.5)*f.width/18.
   if absf(u-f.width*.625)<1.13:continue
   f.box(u,.031+.286*row,.326,f.width/18.-.009,.276,.023,plinth)
 var x=f.width*.625
 var p=f.pos(x,0.,0.)
 var grade=f.d.height(p.x,p.z)-f.datum
 var lintel=grade+2.52
 var center=grade+1.26
 f.box(x,center,.335,1.618,2.592,.199,plinth)
 f.box(x,center,.444,1.403,2.522,.133,ink)
 for side in [-1,1]:
  var u=x+side*.321
  f.box(u,center,.519,.607,2.389,.061,f.walnut)
  f.box(u,grade+1.724,.558,.475,1.169,.037,f.d.panes[0])
  for j in 3:f.box(u,grade+1.411+j*.331,.59,.489,.048,.045,ink)
  f.box(u,grade+.601,.56,.446,.72,.041,ink)
  f.box(u,grade+.601,.592,.373,.62,.042,f.walnut)
  f.box(x+side*.081,grade+1.044,.627,.041,.301,.073,f.metal)
 f.box(x,grade+.021,.493,1.676,.092,.453,f.stone)
 f.box(x,lintel+.053,.385,1.674,.117,.258,f.stone)
 f.register_door("DB74",x,lintel)
 f.box(x-1.916,grade+.529,.306,1.395,.568,.116,f.walnut)
 f.box(x-1.916,grade+.531,.373,1.292,.492,.065,ink)
 for k in 6:f.box(x-1.916,grade+.379+k*.057,.413,1.163,.021,.037,f.soot)
 f.box(.311,6.531,.394,.108,13.39,.134,f.zinc)
 for i in 7:f.box(.311,.65+i*1.87,.405,.148,.053,.172,ink)

func crown43(x):
 var half=f.width*.25
 var previous=Vector2(x-half,13.511)
 for k in range(1,49):
  var u=(k/24.-1.)*half
  var h=.74+1.106*exp(-pow(absf(u)/1.346,2.))
  var p=Vector2(x+u,13.497+h)
  if k==1:previous.y=p.y
  var center=previous.lerp(p,.5)
  f.box(center.x,(center.y+13.396)*.5,.117,half/24.+.001,center.y-13.396,.308,f.white)
  f.box(center.x,center.y,.179,p.distance_to(previous)+.026,.117,.459,f.zinc,(p-previous).angle())
  previous=p
 for j in range(-1,2):
  var h=.839 if j==0 else .646
  f.box(x+j*.547,13.857+h*.5,.312,.286,h,.123,ink)
 f.box(x,13.804,.357,1.671,.095,.248,f.zinc)
# Shallow shop interiors are illustrative. Glass at z + .418, opaque
# backing at z + .216. Use turned profiles for the ceramic displays.
static func display(host,x,b,w,z,kind):
 var gold=Color("c19458")
 var ivory=Color("f6f1dc")
 var blue=Color("244476")
 var m=host.merchandise
 if kind==35:
  for shelf in 3:
   var y=b+.63+shelf*.562
   host.box(x,y,z+.299,w-.151,.049,.17,host.walnut)
   for j in 5:
    var u=x+(j-2)*(w-.346)/5.
    var p=host.pos(u,y+.023,z+.31)
    var scale=.81+.081*((j+2*shelf)%5)
    var levels=[0.,.042,.153,.196,.231,.279,.303] if j%2 else [0.,.021,.067,.121,.156,.198,.227]
    var radii=[.055,.083,.086,.073,.043,.049] if j%2 else [.052,.066,.074,.084,.085,.088]
    for k in 6:
     var tone=blue if k in [0,3,5] else ivory
     m.tube(p+Vector3.UP*levels[k]*scale,p+Vector3.UP*levels[k+1]*scale,radii[k],tone,1,12)
    for dot in [-1,0,1]:
     host.box(u+dot*.041,y+.023+scale*.103,z+.391-.011*abs(dot),.019,.025,.01,host.soot,.785)
 elif kind==31:
  host.box(x,b+.879,z+.297,w*.77,.088,.167,host.walnut)
  for side in [-1,1]:
   var u=x+side*w*.274
   host.box(u,b+.644,z+.243,.291,.465,.05,host.peach)
   host.box(u,b+.638,z+.323,.071,.452,.068,host.walnut)
   var pt=host.pos(u,b+.944,z+.316)
   m.tube(pt,pt+Vector3.UP*.105,.078,ivory,1,15)
   host.box(u,b+1.049,z+.318,.155,.018,.14,host.cream)
  host.box(x,2.663,z+.286,.016,.818,.019,host.soot)
  for j in 5:host.box(x,2.314-j*.049,z+.291,.175+j*.062,.051,.157,host.metal)
  host.box(x,2.061,z+.298,.343,.037,.139,host.d.lit)
 elif kind==33:
  for shelf in 3:
   var y=b+.721+shelf*.461
   host.box(x,y,z+.299,w-.146,.046,.169,host.walnut)
   for j in 7:
    var u=x+(j-3)*(w-.318)/7.
    host.box(u,y+.168,z+.31,w*.093,.261,.125,[host.soot,host.walnut,host.sage][(j+shelf)%3])
    host.box(u,y+.225,z+.38,w*.094,.051,.026,host.metal)
 elif x<3. or x>13.:
  # Narrow left and wide right bays flank the paired panels in the centre.
  var count=1 if x<3. else 3
  for i in count:
   var u=x+((i+.5)/count-.5)*(w-.21)
   var rise=.28 if i==1 else 0.
   host.box(u,b+.82+rise,z+.291,(w-.33)/count-.07,.842,.132,host.walnut)
   host.box(u,b+1.273+rise,z+.31,(w-.33)/count,.065,.187,host.metal)
   var p=host.pos(u,b+1.59+rise,z+.298)
   m.tube(p,p+host.basis.z*.061,.285,gold if i==1 else ivory,1,24)
   m.ring(p+host.basis.z*.068,host.basis.z,.222,.018,blue,1,24)
 else:
  for side in [-1,1]:
   var u=x+side*w*.212
   host.box(u,b+1.46,z+.298,w*.253,1.657,.043,host.walnut)
   host.box(u,b+1.46,z+.327,w*.228,1.588,.021,host.peach if side==1 else host.sage)
   var p=host.pos(u,b+1.654,z+.352)
   m.tube(p,p+host.basis.z*.029,.279,gold,2,24)
   for j in 3:host.box(u,b+.86+j*.091,z+.358,w*.133-j*.047,.021,.017,host.white)
