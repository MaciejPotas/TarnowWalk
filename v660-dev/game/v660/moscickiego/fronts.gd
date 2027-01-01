extends RefCounted

# Façade coordinates run left to right as seen from the street.
# Keep the surveyed collision and roof. Coordinates are absolute in Y.
const GEO=preload("res://v660/models.gd")
const WALK=preload("res://v660/promenade.gd")
const WHITE=Color("f1e7d6")
const IVORY=Color("e2d4bc")
const STONE=Color("948477")
const WOOD=Color("58301f")
const SLATE=Color("393740")
const BRASS=Color("c49a54")
const OXBLOOD=Color("853538")
const BOTH=[-1.,1.]
var m=GEO.new()
var d
var start:Vector3
var axis:Vector3
var normal:Vector3
var yaw:float
var span:float
var rot:Basis
var key:String

func spruce_at(base,h,r,tree_seed):
 var rng=RandomNumberGenerator.new()
 rng.seed=tree_seed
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


func plane(x,z,x1,z1):
 start=Vector3(x,0,z)
 var edge=Vector3(x1,0,z1)-start
 span=edge.length()
 axis=edge/span
 normal=axis.cross(Vector3.UP)
 yaw=atan2(-axis.z,axis.x)
 rot=Basis(Vector3.UP,yaw)

func pt(x,y,z):
 return start+axis*x+Vector3.UP*y+normal*z

func box(x,y,z,w,h,depth,tone,tilt=0.):
 m.box(pt(x,y,z),Vector3(w,h,depth),tone,1,0.,rot*Basis(Vector3.BACK,tilt))

func tube(a,b,r,c,kind=1):
 m.tube(pt(a.x,a.y,a.z),pt(b.x,b.y,b.z),r,c,kind,12)

func ribbed(center,size,tone,rows,metal):
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://v660/moscickiego/ribs.gdshader")
 mat.set_shader_parameter("surface_color",tone)
 mat.set_shader_parameter("rows",rows)
 mat.set_shader_parameter("metal",metal)
 d.box(center,size,mat,yaw)

func glazing(x,y,z,w,h,warm=false):
 d.box(pt(x,y,z),Vector3(w,h,.048),d.panes[int(warm)],yaw)

func glass_frame(x,y,z,w,h,color,split=.19):
 box(x,y,z-.05,w+.16,h+.16,.127,SLATE)
 glazing(x,y,z+.046,w,h,int(x*11+y*3)%4==0)
 for s in BOTH:
  box(x+s*w*.5,y,z+.106,.089,h+.117,.139,color)
  box(x,y+s*h*.5,z+.105,w,.11,.14,color)
 box(x,y,z+.098,.081,h,.093,color)
 box(x,y+h*split,z+.102,w,.091,.113,color)
 box(x,y-h*.5-.087,z+.14,w+.32,.106,.42,IVORY)

func install(scene,id,datum=0.):
 d=scene
 key=id
 m.group="MOS_"+key
 if key=="D6AD":
  plane(-322.85,13.82,-315.79,13.4)
  palace(true,-.08)
  plane(-315.84,12.93,-303.96,12.13)
  palace(false,-.08)
  plane(-303.92,12.61,-297.53,12.33)
  palace(true,-.08)
 elif key=="D7D7":
  plane(-297.53,12.74,-274.85,18.23)
  convent(datum)
 elif key=="E0CF":
  plane(-304.25,22.85,-323.28,25.81)
  kana(datum)
  plane(-302.12,35.92,-304.25,22.85)
  kana_gable(datum)
  plane(-323.28,25.81,-321.07,39.01)
  kana_west(datum)
 elif key=="E0D3":
  plane(-265.83,41.16,-299.34,46.73)
  clinic(datum)
 var mesh=m.bake()[m.group]
 var node=GEO._add(d,m.group,mesh,0.)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON

func entrance(x,z,w,h):
 var p=pt(x,0.,z)
 var y=WALK.floor_sample(d,p+normal*.22)
 if not d.entrance_points.has(key):d.entrance_points[key]=[]
 d.entrance_points[key].append([pt(x,y+h*.5,z-.0005),normal,axis,h])
 var body=d.barrier(pt(x,y+h*.5,z-.065),Vector3(w,h,.129))
 body.rotation.y=yaw
 body.name="MOS_Entry_"+key
 print("TW_MOS door ",JSON.stringify([key,p.x,y,p.z,normal.x,normal.z,w,h]))
 return y

func palace(pair,top):
 var center=span*.5
 var bays=[center-.94,center+.94] if pair else [1.89,center,span-1.89]
 var base=-10.89
 var podium=-9.34
 var belt=-5.34
 # Cut rustication, projecting courses and separate brickwork on each return.
 box(center,-10.51,.086,span,2.38,.215,Color("696465"))
 box(center,-7.34,.084,span,4.02,.192,Color("b89784"))
 for j in 13:
  box(center,podium+.154+j*.305,.192,span-.012,.279,.112,Color("efcebd"))
  box(center,podium+.294+j*.305,.21,span-.02,.022,.03,Color("987062"))
 box(center,-2.82,.076,span,5.08,.181,Color("9d7363"))
 for j in 49:
  var n=ceili(span/.273)
  var pitch=span/n
  for i in n+(j%2):
   var u=maxf(0.,(i-.5*(j%2))*pitch)
   var v=minf(span,u+pitch if i>0 or j%2==0 else .5*pitch)
   var shade=Color("a64e3c").darkened(.065+.057*sin(i*8.46+j*5.13))
   box((u+v)*.5,-4.63+.087*j,.176,v-u-.009,.078,.057,shade)
 for band in [[podium,.142,.365],[-9.17,.109,.293],[belt,.151,.353],[-5.19,.084,.307],[-4.86,.603,.217],[-4.49,.112,.351],[top-.47,.164,.317],[top-.11,.201,.439]]:
  if not pair and band[0]<-8.:
   var width=center-1.189
   for side in BOTH:box(center+side*(center-width*.5),band[0],band[2]*.5+.103,width,band[1],band[2],IVORY)
  else:box(center,band[0],band[2]*.5+.103,span+.031,band[1],band[2],IVORY)
 for x in [.235,span-.235] if pair else [.236,center-1.55,center+1.55,span-.236]:
  for j in 12:box(x,-4.27+.319*j,.276,.46,.305,.203,WHITE)
  box(x,-.61,.38,.594,.273,.225,IVORY)
  box(x,-.402,.396,.663,.13,.299,WHITE)
 box(center,top-.346,.309,span,.226,.103,SLATE)
 for j in floori(span/.49):
  box(.297+j*.49,top-.305,.407,.161,.287,.411,STONE)
  m.ring(pt(.54+j*.49,top-.346,.376),normal,.067,.013,BRASS,2,10)
 for j in floori(span/.83):
  var u=.417+j*.83
  if pair or absf(u-center)>1.38:
   box(u,-10.228,.199,.819,1.583,.047,Color("766e69").darkened(.035+.031*sin(j*9.)))
 for x in bays:
  box(x,-4.878,.248,1.51,.476,.152,WHITE)
  box(x,-4.88,.328,1.332,.351,.033,IVORY)
  if pair or x!=center:
   box(x,-9.045,.331,1.269,.278,.142,IVORY)
   box(x,-9.045,.411,1.186,.214,.048,WHITE)
 var width=4.82 if pair else 3.73
 box(center,-5.56,.342,width,.432,.224,STONE)
 for j in 12:
  box(center+(j-5.5)*width/12.,-5.559,.477,.178,.389,.262,WHITE)
  box(center+(j-5.5)*width/12.,-5.535,.619,.099,.149,.054,IVORY)
 for y in [-5.305,-5.828]:box(center,y,.415,width+.26,.12,.593,WHITE)
 for x in bays:
  var portal=not pair and x==center
  var papal=not pair and x==bays[-1]
  palace_light(x,papal)
  if portal:
   palace_door(x)
   continue
  glass_frame(x,-7.595,.219,1.31,2.27,WOOD)
  for s in BOTH:
   box(x+s*.802,-7.618,.339,.187,2.61,.249,WHITE)
   box(x+s*.735,-6.271,.396,.228,.255,.284,IVORY)
   box(x+s*.779,-9.048,.378,.186,.335,.268,STONE)
  box(x,-6.288,.336,1.65,.194,.22,IVORY)
  box(x,-6.06,.387,1.934,.147,.397,WHITE)
  box(x,-5.961,.447,2.011,.068,.497,IVORY)
  box(x,-9.904,.207,.68,.362,.084,SLATE)
  m.tube(pt(x,-9.736,.214),pt(x,-9.736,.25),.339,SLATE,1,20)
  for j in 5:box(x+(j-2)*.12,-9.789,.27,.031,.51,.027,STONE)
 if pair:
  tube(Vector3(center,-8.93,.494),Vector3(center,-6.29,.494),.164,Color("bda47d"))
  for y in [-8.876,-6.362]:box(center,y,.49,.45,.187,.412,IVORY)
  var pipe=.136 if start.x< -320. else span-.136
  tube(Vector3(pipe,base-.55,.439),Vector3(pipe,top,.439),.063,Color("6d6055"),2)
  for j in 6:
   box(pipe,base+.626+j*1.891,.32,.137,.064,.351,STONE)
   m.ring(pt(pipe,base+.626+j*1.891,.439),Vector3.UP,.071,.015,SLATE,2,12)

func palace_light(x,papal):
 var y=-3.021
 glass_frame(x,y,.209,1.327,2.497,WOOD)
 for s in BOTH:
  box(x+s*.818,y,.381,.249,2.638,.234,WHITE)
  box(x+s*.819,y,.505,.13,2.254,.025,IVORY)
  box(x+s*.817,-1.749,.394,.337,.165,.357,IVORY)
 box(x,-1.283,.242,1.828,.931,.07,Color("3e3532"))
 for j in 22:
  var a=PI*(j+.5)/22.
  box(x+.823*cos(a),-1.71+.823*sin(a),.383,.127,.218,.221,WHITE,a-PI*.5)
  box(x+.745*cos(a),-1.71+.745*sin(a),.506,.112,.033,.059,IVORY,a-PI*.5)
 box(x,-.897,.494,.188,.345,.208,IVORY)
 box(x,-.736,.362,2.112,.091,.492,WHITE)
 box(x,-.641,.391,2.23,.093,.526,IVORY)
 for offset in [-.401,0.,.401]:
  var r=.224 if offset==0. else .114
  m.ring(pt(x+offset,-1.594+r,.296),normal,r,.023,BRASS,2,18)
  for j in 6:
   var a=TAU*j/6.
   box(x+offset+r*.57*cos(a),-1.594+r+r*.57*sin(a),.303,.075,.035,.038,BRASS,a)
 for side in BOTH:
  var prev=Vector3(x,-1.62,.324)
  for j in 19:
   var theta=.35*j
   var r=.244-.009*j
   var next=Vector3(x+side*(.401+r*sin(theta)),-1.398-r*cos(theta),.324)
   tube(prev,next,.018,BRASS,2)
   prev=next
 if papal:
  for s in BOTH:
   box(x,-2.575,.501,.073,.93,.084,BRASS,.77*s)
  m.tube(pt(x,-2.98,.513),pt(x,-2.98,.604),.237,SLATE,1,24)
  for s in BOTH:
   m.ring(pt(x+.31*s,-2.936,.51),normal,.065,.021,BRASS,2,14)
   box(x+s*.311,-2.265,.529,.116,.065,.061,BRASS,s*.77)
  box(x,-2.792,.553,.474,.583,.104,SLATE)
  box(x,-2.791,.625,.069,.589,.063,WHITE)
  box(x,-2.724,.628,.489,.069,.066,WHITE)
  for j in 3:box(x,-2.434+.051*j,.558,.293-.061*j,.043,.125,BRASS)
  for s in BOTH:
   box(x+.123+s*.061,-2.906,.62,.018,.137,.025,WHITE)
   box(x+.123+s*.029,-2.878,.62,.017,.089,.025,WHITE,-.661*s)

func palace_door(x):
 var base=entrance(x,.422,2.,4.324)
 box(x,(base-6.12)*.5,.268,2.32,-6.12-base,.177,WOOD)
 box(x,-7.04,.408,1.893,.993,.062,Color("28212a"))
 for j in 13:box(x+(j-6)*.141,-7.04,.45,.019,.968,.022,SLATE)
 for j in 6:box(x,-7.04+(j-2.5)*.167,.451,1.893,.021,.022,SLATE)
 for s in BOTH:
  var leaf=x+s*.487
  box(leaf,(base-7.625)*.5,.385,.942,-7.625-base,.131,Color("90451e"))
  for panel in [[.266,.343],[1.566,2.067]]:
   var y=base+panel[0]
   box(leaf,y,.466,.737,panel[1],.067,WOOD)
   box(leaf,y,.505,.618,panel[1]-.1,.042,Color("9a5429"))
   for edge in BOTH:box(leaf+edge*.349,y,.501,.034,panel[1],.046,Color("ae7146"))
  box(x+s*1.17,(base-6.072)*.5,.428,.216,-6.072-base,.382,Color("bc9c76"))
  box(x+s*1.646,-7.037,.259,.175,.192,.076,SLATE)
  for q in BOTH:tube(Vector3(x+s*1.646,-7.037,.281),Vector3(x+s*1.646+q*.134,-6.833,.584),.024,SLATE,2)
  box(x+s*.126,-9.31,.576,.051,.365,.096,BRASS)
 box(x,-6.239,.476,2.732,.313,.526,Color("c4a878"))
 box(x+1.184,-9.064,.647,.136,.346,.081,SLATE)
 for j in 5:box(x+1.184,-9.154+.044*j,.695,.083,.012,.024,IVORY)
 for side in BOTH:
  var u=x+(3.338 if side<0. else 4.837)
  var foot=WALK.floor_sample(d,pt(u,0.,.384))
  box(u,foot+.351,.374,.504,.751,.323,Color("bf962e") if side>0. else OXBLOOD)
  box(u,foot+.725,.371,.523,.061,.356,STONE)
  box(u,foot+.574,.553,.202,.037,.023,SLATE)
 box(x,-7.604,.437,2.067,.139,.177,WOOD)
 m.tube(pt(x-1.945,-8.224,.291),pt(x-1.945,-8.224,.417),.365,SLATE,1,24)
 box(x-1.945,-8.555,.354,.732,.811,.144,SLATE)
 m.tube(pt(x-1.945,-8.256,.43),pt(x-1.945,-8.256,.469),.161,Color("84623f"),2,18)
 m.ring(pt(x-1.945,-8.313,.434),normal,.249,.032,BRASS,2,22)
 for j in 4:box(x-1.945,-8.67-j*.054,.438,.482,.017,.026,BRASS)
 m.ring(pt(x+1.648,-7.448,.284),normal,.079,.019,SLATE,1,15)
 box(x+1.706,-7.533,.29,.034,.18,.036,SLATE,-.239)

func convent(datum):
 var c=span*.5
 var top=datum+13.81
 var bottom=datum-1.6
 box(c,(top+bottom)*.5,.121,span,top-bottom,.178,Color("d4caba"))
 box(c,datum-.432,.225,span,2.38,.166,Color("a49990"))
 for i in 23:
  var x=(i+.5)*span/23.
  if absf(x-c)<1.07:continue
  var foot=WALK.floor_sample(d,pt(x,0.,.327))
  var cap=maxf(datum+.75,foot+.448)
  box(x,(cap+foot-.42)*.5,.248,span/23.-.008,cap-foot+.42,.191,Color("968f86"))
  box(x,cap,.279,span/23.-.005,.099,.302,IVORY)
 for y in [datum+4.73,datum+8.99,top-.224]:
  box(c,y,.281,span+.062,.135,.309,WHITE)
  box(c,y-.143,.263,span,.127,.234,IVORY)
 for x in [.279,6.655,span-6.655,span-.279]:
  box(x,datum+8.986,.256,.421,8.925,.187,WHITE)
  for y in [datum+4.91,datum+8.738,datum+9.178,top-.589]:
   box(x,y,.345,.599,.198,.252,IVORY)
 for j in 42:
  box((j+.5)*span/42.,top-.479,.369,.154,.302,.238,STONE)
 for j in 7:
  var x=c+(j-3)*3.155
  for level in 3:
   var y=datum+[2.654,6.818,11.186][level]
   var w=1.255 if level!=1 else 1.323
   if j==3 and level==0:
    var foot=entrance(x,.444,2.183,datum+3.99-WALK.floor_sample(d,pt(x,0.,.651)))
    var h=datum+3.088-foot
    box(x,foot+h*.5,.306,2.232,h,.144,SLATE)
    for s in BOTH:
     var u=x+s*.527
     box(u,foot+h*.5,.41,1.023,h,.122,Color("a99c77"))
     for k in 3:
      box(u,foot+(k+.5)*h/3.,.479,.813,h/3.-.165,.079,Color("786644"))
      box(u,foot+(k+.5)*h/3.,.527,.723,h/3.-.253,.038,Color("bbad88"))
     box(x+s*.115,foot+1.184,.593,.039,.266,.103,BRASS)
     box(x+s*1.243,foot+h*.5+.423,.391,.233,h+.935,.366,IVORY)
    box(x,datum+3.55,.374,2.138,.893,.065,SLATE)
    for i in 5:box(x+(i-2)*.364,datum+3.55,.424,.028,.893,.055,WOOD)
    box(x,datum+4.088,.412,2.83,.219,.569,WHITE)
    continue
   glass_frame(x,y,.228,w,2.3,Color("d4cbb8"),.184)
   if level==1:box(x,y+1.23,.526,.266,.342,.119,IVORY)
   for s in BOTH:box(x+s*(w*.5+.132),y,.351,.153,2.611,.216,IVORY)
   box(x,y+1.314,.394,w+.55,.163,.349,WHITE)
   if level==0:
    box(x,y+1.468,.473,w+.747,.121,.674,IVORY)
    for k in 8:box(x+(k-3.5)*.151,y,.436,.027,2.248,.033,SLATE)
    for k in BOTH:box(x,y+k*.557,.453,w,.031,.039,SLATE)
    var foot=WALK.floor_sample(d,pt(x,0.,.377))
    if foot<datum+.387:box(x,foot+.214,.383,.673,.269,.079,SLATE)
 for s in BOTH:
  var x=c+s*(c-.137)
  tube(Vector3(x,bottom,.535),Vector3(x,top,.535),.071,Color("77695a"),2)
 for stack in [[2.153,5.165,.961],[3.307,4.915,.664],[10.577,5.456,1.174],[19.251,4.896,.927],[20.418,5.099,.631]]:
  box(stack[0],top+stack[1]-1.322,-6.18,stack[2],2.65,.793,Color("924e3c"))
  box(stack[0],top+stack[1],-6.18,stack[2]+.176,.165,.917,STONE)
 tube(Vector3(2.162,top+4.983,-6.),Vector3(2.162,top+6.977,-6.),.028,SLATE,2)
 for j in 4:box(2.162,top+6.434+j*.13,-6.,.875,.021,.029,SLATE)

func sign_text(text,x,y,z):
 var label=Label3D.new()
 label.text=text
 label.font_size=42
 label.pixel_size=.00168 if "EPIDEMIOLOGICZNA" in text else .00217
 label.outline_size=0
 label.modulate=Color.WHITE
 label.position=pt(x,y,z)
 label.rotation.y=yaw
 label.visibility_range_end=32.
 label.visibility_range_end_margin=3.
 d.add_child(label)
 return label

func clinic(datum):
 # The crest is 13.22 m from the left corner in the LoD2 gable.
 var c=13.22
 var h=11.016
 var base=entrance(c,1.206,2.37,2.71)
 box(span*.5,datum+4.453,.133,span,11.817,.202,Color("c4bdbe"))
 for j in 205:
  var u=(j+.5)*span/205.
  var rise=11.07 if u<10.02 else 11.89+.06*(u-17.)/17.
  var roof_edge=14.03-(c-u)*.557 if u<c else 14.03-(u-c)*.537
  if u>10.02:rise=maxf(rise,roof_edge)
  box(u,datum+(rise+8.065)*.5,.206,span/205.+.001,rise-8.065,.218,OXBLOOD)
  box(u,datum+(rise+8.065)*.5,.326,.032,rise-8.065,.052,Color("953e45"))
 for j in 11:
  var x=c+(-1. if j<4 else 1.)*(3.974+(j if j<4 else j-4)*2.591)
  for level in 3:
   var y=datum+[1.912,5.522,9.52][level]
   var w=1.508 if level<2 else 1.169
   var height=1.877 if level<2 else 1.597
   glass_frame(x,y,.261 if level<2 else .318,w,height,WHITE,.173)
   if level==0:
    box(x,y+1.104,.399,w+.152,.236,.243,Color("554540"))
    if j==1 or j==6:
     for k in 17:box(x,y+.882-.095*k,.488,w,.087,.058,IVORY)
 for s in BOTH:
  var x=c+s*2.88
  tube(Vector3(x,datum-.71,.546),Vector3(x,datum+h,.546),.098,OXBLOOD,2)
  box(x,datum+5.31,.353,.691,11.391,.321,Color("d3c9c1"))
 box(c,datum+6.701,.444,5.02,8.602,.106,Color("37536a"))
 for j in 7:box(c+(j-3)*.839,datum+6.699,.532,.078,8.64,.126,WHITE)
 for j in 7:box(c,datum+2.449+1.419*j,.529,5.021,.067,.123,WHITE)
 for s in BOTH:
  var x=c+s*1.626
  box(x,base+3.838,1.596,3.682,.173,2.878,OXBLOOD,-s*.468)
  box(x,base+3.827,3.016,3.728,.196,.181,Color("a44448"),-s*.468)
  for j in 11:
   box(x,base+3.968,.321+.252*j,3.688,.036,.047,Color("673136"),-s*.468)
  box(c+s*2.619,base+1.529,.737,.256,3.176,1.019,IVORY)
  var wall=d.barrier(pt(c+s*2.619,base+1.529,.737),Vector3(.256,3.176,1.019))
  wall.rotation.y=yaw
  for x0 in [1.035,2.101]:
   box(c+s*x0,base+1.558,1.259,.083,3.188,.141,WHITE)
  box(c+s*.178,base+1.14,1.401,.048,.572,.119,STONE)
 box(c,base+1.629,1.163,5.017,3.215,.123,Color("2e4750"))
 for s in BOTH:
  var wing=d.barrier(pt(c+s*1.841,base+1.59,1.141),Vector3(1.315,3.18,.13))
  wing.rotation.y=yaw
  for x0 in [1.035,2.101]:
   box(c+s*x0,base+1.22,1.332,.079,2.42,.053,WHITE)
 box(c,base+1.573,1.244,.098,3.175,.153,WHITE)
 box(c,base+2.467,1.248,5.071,.124,.136,WHITE)
 for side in BOTH:
  m.layer(1).quad(pt(c,base+3.19,1.223),pt(c+2.55*side,base+3.19,1.223),pt(c+2.55*side,base+3.389,1.223),pt(c,base+4.67,1.223),normal,Color("2e4750"))
 for j in [-2.101,-1.035,0.,1.035,2.101]:
  var top=4.669-absf(j)*.505
  box(c+j,base+(3.139+top)*.5,1.265,.081,top-3.139,.094,WHITE)
 box(c,base+3.194,1.257,5.07,.112,.129,WHITE)
 for badge in [[c-2.62,base+2.17,1.373],[c,base+4.368,3.187]]:
  var pos=pt(badge[0],badge[1],badge[2])
  m.tube(pos-normal*.093,pos,.184,Color("a32224"),1,18)
  var x=badge[0]
  var y=badge[1]
  var z=badge[2]+.012
  for s in BOTH:
   box(x+s*.071,y+.047,z,.113,.034,.022,WHITE,.38*s)
   for feather in 4:
    box(x+s*(.054+.022*feather),y+.008+.009*feather,z,.015,.077,.022,WHITE,-.19*s)
   box(x+s*.03,y-.074,z,.029,.074,.022,WHITE,.61*s)
   box(x+s*.063,y-.059,z,.064,.013,.022,BRASS,.28*s)
  box(x,y,z,.056,.139,.022,WHITE)
  box(x-.011,y+.087,z,.053,.041,.022,WHITE)
  box(x-.046,y+.08,z,.024,.015,.022,BRASS)
  box(x-.009,y+.119,z,.046,.017,.022,BRASS)
 # Three ventilation risers with curved steel elbows and dark mouths.
 var bank=c-5.664
 for j in 3:
  var x=bank+(j-1)*.71
  var foot=WALK.floor_sample(d,pt(x,0.,4.065))
  tube(Vector3(x,foot-.242,4.065),Vector3(x,base+2.816,4.065),.282,OXBLOOD)
  for k in 8:
   var a=k*PI/16.
   var b=a+PI/16.
   tube(Vector3(x,base+2.816+.516*sin(a),4.581-.516*cos(a)),Vector3(x,base+2.816+.516*sin(b),4.581-.516*cos(b)),.275,Color("bec1c2"),2)
  tube(Vector3(x,base+3.332,4.59),Vector3(x,base+3.332,4.613),.256,SLATE)
 var blocker=d.barrier(pt(bank,base+1.385,4.065),Vector3(2.011,2.969,.59))
 blocker.rotation.y=yaw
 for s in BOTH:
  var y=base+2.111+s*.303
  box(bank,y,4.336,1.411,.601,.091,WHITE)
  box(bank,y,4.397,1.344,.551,.04,Color("9d232b"))
  var title="PAŃSTWOWY POWIATOWY\nINSPEKTOR SANITARNY\nw TARNOWIE" if s>0. else "POWIATOWA STACJA\nSANITARNO-EPIDEMIOLOGICZNA\nw TARNOWIE"
  sign_text(title,bank,y,4.444)
 for j in 8:
  var x=c-2.95-j*1.454
  var y=WALK.floor_sample(d,pt(x,0.,2.55))
  tube(Vector3(x,y-.05,2.55),Vector3(x,y+1.055,2.55),.033,WOOD,2)
  if j==0:continue
  var y0=WALK.floor_sample(d,pt(x+1.454,0.,2.55))
  for rise in [.492,1.041]:
   tube(Vector3(x,y+rise,2.55),Vector3(x+1.454,y0+rise,2.55),.035,WOOD,2)
  box(x+.727,(y+y0)*.5-.07,2.55,1.461,.529,.25,STONE,atan2(y0-y,1.454))
  var rail=d.barrier(pt(x+.727,(y+y0)*.5+.52,2.55),Vector3(1.468,1.069,.091))
  rail.rotation.y=yaw

# See references/starowolskiego.md. Rear service door stays on surveyed edge 3.
const HONEY=Color("dda956")
const COPPER=Color("492c24")
const KANA_INK=[Color("233b83"),Color("789c37"),Color("df9329"),Color("bd302d")]

func kana_window(x,y,z,w,h,trim):
 if trim:
  for s in BOTH:
   box(x+s*(w*.5+.09),y,z-.039,.185,h+.323,.214,WHITE)
   box(x,y+s*(h*.5+.081),z-.038,w+.242,.173,.206,WHITE)
 glass_frame(x,y,z-.072,w,h,COPPER,.174)
 for s in BOTH:
  for i in [-.27,-.054]:
   box(x+s*w*.25,y+h*i,z+.033,w*.47,.029,.043,WOOD)
 box(x,y-h*.5-.026,z+.077,w+.202,.049,.368,COPPER)

func kana_label(text,x,y,z,scale,tone):
 var l=sign_text(text,x,y,z)
 l.modulate=tone
 l.pixel_size=scale
 l.font_size=64
 l.visibility_range_end=66.

func kana_plinth(y,stages):
 # The stonework steps down towards the street and again to the west.
 var left=0.
 for stage in stages:
  var length=stage[0]-left
  var x=left+length*.5
  var top=y+stage[1]
  var z=stage[2]
  var n=ceili(length/.58)
  var w=length/n
  # Start behind the wall plane even below the projecting centre bay.
  var depth=z+.161
  box(x,top-.63,z+.121-depth*.5,length,1.173,depth,Color("89725a"))
  for j in 3:
   for i in n:
    box(left+w*(i+.5),top-.141-j*.183,z+.124,w-.015,.17,.025,Color("ab906d").darkened(.035*((i*7+j)%5)))
  box(x,top-.026,z+.097,length,.052,.161,STONE)
  left=stage[0]

func kana(y):
 var c=span*.5
 kana_plinth(y,[[c-2.12,.638,0.],[c+2.12,.462,.177],[15.35,.296,0.],[span,.129,0.]])
 box(c,y+4.554,.151,4.24,8.71,.203,HONEY)
 var axes=[2.19,5.75,c,span-5.75,span-2.19]
 for x in axes:
  var z=.18 if x==c else 0.
  for level in 2:
   kana_window(x,y+2.32+4.18*level,.153+z,1.384,2.338,true)
   for s in BOTH:
    var a=x+s*1.078
    var b=y+4.111+level*4.162
    box(a,b,.094+z,.296,.107,.049,Color("715433"))
    for j in 5:box(a-.112+j*.056,b,.123+z,.023,.073,.016,SLATE)
 for part in [[(c-2.12)*.5,c-2.12,0.],[c,4.24,.177],[span-(c-2.12)*.5,c-2.12,0.]]:
  for r in [[4.591,.122,.249],[4.696,.046,.314],[8.712,.082,.258],[8.828,.177,.308],[8.989,.158,.437],[9.134,.124,.54]]:
   box(part[0],y+r[0],part[2]+r[2]*.5,part[1],r[1],r[2],WHITE)
 box(c,y+9.238,.268,span+.277,.097,.603,SLATE)
 tube(Vector3(-.14,y+9.245,.576),Vector3(span+.14,y+9.245,.576),.098,COPPER,2)
 for x in [.014,span-.043]:
  var t=x-.103 if x<1. else x+.103
  tube(Vector3(t,y-.713,.094),Vector3(t,y+8.945,.094),.069,COPPER,2)
  tube(Vector3(t,y+8.945,.094),Vector3(t,y+9.245,.576),.072,COPPER,2)
  for b in [1.01,3.54,6.14,8.67]:m.ring(pt(t,y+b,.094),Vector3.UP,.075,.011,STONE,2,12)
 for x in [.664]:
  kana_label("12",x,y+3.89,.121,.0046,COPPER)
  for j in [5.046,7.828]:box(x,y+j,.227,.098,.092,.331,SLATE)
  box(x,y+6.531,.394,1.03,3.517,.161,WHITE)
  for j in 4:
   var b=y+7.86-j*.669
   box(x,b,.49,.79,.621,.041,KANA_INK[j])
   kana_label("KANA"[j],x,b,.528,.00738,Color.WHITE)
  kana_label("KATOLICKIE\nCENTRUM\nEDUKACJI\nMŁODZIEŻY",x,y+5.139,.499,.00199,SLATE)
 box(3.904,y+1.822,.095,.786,1.292,.059,HONEY.darkened(.083))
 box(3.904,y+1.822,.128,.739,1.243,.046,HONEY)
 box(3.625,y+1.815,.162,.042,.137,.049,STONE)
 # Four paired skylights and small vents mapped from the aerial survey.
 for pair in [[2.97,1.81],[8.46,2.14],[2.91,10.21],[14.12,10.228]]:
  for side in BOTH:kana_light(pair[0]+side*.525,y,pair[1])
 for pos in [[12.51,4.52],[2.52,4.9],[7.865,8.902]]:
  var h=12.48-.476*absf(6.6-pos[1])
  box(pos[0],y+h+.19,-pos[1],.482,.789,.485,STONE)
  box(pos[0],y+h+.641,-pos[1],.58,.116,.582,SLATE)
 var chimney=5.19
 box(chimney,y+12.225,-5.22,1.068,1.954,.697,Color("a4563c"))
 for i in 12:
  box(chimney,y+11.69+.128*i,-5.22,1.084,.013,.712,Color("bc8469"))
  for j in 3:box(chimney-.438+.327*j+.16*(i%2),y+11.752+.128*i,-4.868,.013,.119,.021,Color("bc8469"))
 box(chimney,y+13.25,-5.22,1.24,.112,.849,SLATE)

func kana_gable(y):
 kana_plinth(y,[[3.47,.913,0.],[7.98,.812,0.],[span,.709,0.]])
 for r in [[4.591,.122,.249],[4.696,.046,.314]]:
  box(span*.5,y+r[0],r[2]*.5,span,r[1],r[2],WHITE)
 for x in [6.379,9.282]:kana_window(x,y+2.34,.154,1.048,2.249,false)
 for x in [6.85,10.185]:kana_window(x,y+6.532,.154,.99,2.193,false)
 var c=span-6.576
 for pair in [[-.18,9.259],[span+.18,9.296]]:
  tube(Vector3(pair[0],y+pair[1],.12),Vector3(c,y+12.501,.12),.086,SLATE)
  for t in [.181,.453,.81]:
   box(lerpf(pair[0],c,t),y+lerpf(pair[1],12.501,t)-.548,.09,.266,.093,.069,Color("73512b"))
 var top=y+9.716
 box(c,top-.535,.163,.97,1.113,.09,SLATE)
 for i in 20:
  var a=PI*i/20.
  var b=PI*(i+1)/20.
  var p=Vector3(c+.477*cos(a),top+.345*sin(a),.204)
  var q=Vector3(c+.477*cos(b),top+.345*sin(b),.204)
  tube(p,q,.049,COPPER)
  m.layer(1).quad(pt(p.x,top,.18),pt(q.x,top,.18),pt(q.x,q.y,.18),pt(p.x,p.y,.18),normal,Color("43535d"))
 for dx in [-.476,0.,.476]:box(c+dx,top-.525,.227,.058,1.097,.098,COPPER)
 box(c,top+.141,.227,.062,.36,.088,COPPER)
 box(c,top-.392,.231,.954,.054,.084,COPPER)
 box(c,top-1.11,.201,1.205,.07,.39,COPPER)
 for pair in [[4.77,4.834],[11.492,5.08]]:
  var x=pair[0]
  var b=y+pair[1]
  box(x,b,.432,1.013,.716,.428,Color("c2baab"))
  for s in BOTH:
   box(x+s*.398,b-.389,.346,.056,.065,.713,SLATE)
   box(x+s*.398,b-.198,.14,.05,.467,.064,SLATE)
  m.tube(pt(x-.128,b,.649),pt(x-.128,b,.665),.287,SLATE,1,24)
  for j in range(1,8):m.ring(pt(x-.128,b,.683),normal,j*.041,.009,STONE,2,24)
  for j in 4:box(x-.128,b,.701,.565,.016,.018,IVORY,PI*.25*j)
 box(3.41,y+6.011,.169,4.597,1.937,.135,COPPER)
 box(3.41,y+6.011,.25,4.442,1.809,.041,WHITE)
 for j in 4:box(1.47,y+6.655-j*.43,.284,.434,.395,.035,KANA_INK[j])
 kana_label("KANA",3.42,y+6.367,.298,.0097,KANA_INK[0])
 box(3.036,y+5.874,.282,2.256,.214,.027,KANA_INK[3])
 for j in 5:box(2.117+.63*j,y+5.371,.282,.47,.128,.024,KANA_INK[j%4])
 # Flag brackets beside the downpipe.
 for s in BOTH:
  tube(Vector3(span-.437,y+4.551,.123),Vector3(span-.437+s*.382,y+5.867,1.073),.024,COPPER)
 box(span-.437,y+4.554,.136,.227,.264,.141,SLATE)

 box(1.91,y+3.548,.173,.202,.191,.179,SLATE)
 box(1.91,y+3.523,.291,.141,.082,.084,WHITE)
 var upper=Vector3(span-.819,y+5.867,1.073)
 var lower=Vector3(span-.661,y+5.323,.681)
 for j in 9:
  var corners=[]
  for t in [j/9.,(j+1)/9.]:
   var shift=Vector3(.107*sin(10.*t),-1.11*t,.674*t+.071*sin(t*9.))
   for k in [0.,.5,1.]:
    var a=upper.lerp(lower,k)+shift
    corners.append(pt(a.x,a.y,a.z))
  for j0 in 2:
   var a=corners[j0]
   var b=corners[j0+1]
   var e=corners[j0+3]
   var f=corners[j0+4]
   var n=(b-a).cross(e-a).normalized()
   var tone=WHITE if j0==0 else KANA_INK[3]
   m.layer(1).quad(a,b,f,e,n,tone)
   m.layer(1).quad(e,f,b,a,-n,tone)

func kana_light(x,y,inset):
 var sign0=1. if inset<6.6 else -1.
 var h=12.485-.477*absf(6.62-inset)
 var frame=rot*Basis(Vector3.RIGHT,sign0*.446)
 var p=pt(x,y+h,-inset)
 m.box(p,Vector3(.967,.227,1.461),SLATE,1,0.,frame)
 m.box(p+frame.y*.125,Vector3(.855,.071,1.357),Color("adb0ac"),2,0.,frame)
 m.box(p+frame.y*.167,Vector3(.724,.055,1.213),Color("354854"),2,0.,frame)

func kana_west(y):
 # The former shop footprint is open on current cadastral maps.
 # IMG_5395 shows a mesh enclosure and a narrow hedge beside this wall.
 box(1.58,y+6.85,.171,2.977,3.126,.088,STONE)
 box(1.58,y+6.85,.223,2.858,3.034,.038,HONEY)
 box(1.14,y+4.827,.346,.916,.665,.529,IVORY)
 m.tube(pt(1.003,y+4.827,.61),pt(1.003,y+4.827,.646),.269,SLATE,1,24)
 for j in range(1,7):m.ring(pt(1.003,y+4.827,.663),normal,j*.044,.008,STONE,2,20)
 for side in BOTH:
  box(1.14+side*.357,y+4.458,.346,.068,.071,.592,SLATE)
 for pair in [[-.128,9.259],[span+.08,9.245]]:
  tube(Vector3(pair[0],y+pair[1],.083),Vector3(6.72,y+12.48,.083),.073,SLATE)

 # Mesh screen, viewed edge-on from Mościckiego.
 plane(-323.25,26.0,-327.42,30.20)
 var h=WALK.floor_sample(d,pt(span*.5,0.,.122))
 box(span*.5,h-.041,0.,span,1.281,.284,Color("c49f75"))
 box(span*.5,h+.597,0.,span,.063,.323,STONE)
 for j in 5:box(.103+(span-.206)*j*.25,h+1.713,0.,.078,2.267,.082,STONE)
 for x in [.043,span-.043]:
  for j in 3:box(x,h+.78+j*.94,0.,.157,.056,.06,SLATE)
 box(span*.5,h+2.84,0.,span,.07,.092,SLATE)
 for j in 54:box(.103+(span-.206)*(j+.5)/54.,h+1.706,0.,.016,2.227,.025,SLATE)
 for j in 16:box(span*.5,h+.668+j*.138,0.,span-.184,.017,.024,STONE)
 for j in 33:
  var leaf=Color("674f37").lightened(.024*(j%6))
  var top=2.719+.093*sin(j*17.24)
  box((j+.5)*span/33,h+top*.5,-.221,.156,top,.157+.083*sin(j*71.7),leaf)
 var body=d.barrier(pt(span*.5,h+1.366,-.052),Vector3(span,2.819,.335))
 body.name="MOS_112_Screen"
 body.rotation.y=yaw

func hedge(x,z,u,v,height,datum,label):
 plane(x,z,u,v)
 var n=ceili(span/.52)
 for i in n:
  var s=(i+.5)*span/n
  var y=WALK.floor_sample(d,pt(s,0.,0.))
  var top=height*(.84+.091*sin(i*1.41)+.073*cos(i*.531))
  var r=.372+.071*sin(i*2.519)
  tube(Vector3(s,y,0.),Vector3(s,y+top*.81,0.),.037,WOOD)
  for j in 35:
   var a=j*2.399+i
   var h=.091+.854*j/35.
   var radius=r*sqrt(1.-pow((h-.5)*2.,2.))
   var p=pt(s+radius*cos(a),y+top*h,radius*sin(a))
   var c=Color("314520").lightened(.061*cos(a)+.045*h)
   m.box(p,Vector3(.349,.429,.31),c,GEO.MATTE,0.,rot*Basis(Vector3.UP,a)*Basis(Vector3.RIGHT,a*.671))
   for k in 4:
    var direction=rot*Vector3(cos(a),.31,sin(a))
    var mid=p+direction*.231
    var edge=rot*Vector3(-sin(a),0.,cos(a))
    var b=k*1.571
    var across=(edge*sin(b)+Vector3.UP*cos(b))*.051
    var tip=direction*.096+(edge*cos(b)-Vector3.UP*sin(b))*.147
    m.layer(GEO.MATTE).quad(mid-across,mid+tip,mid+across,mid-tip*.44,direction,c.lightened(.042))
 var body=d.barrier(pt(span*.5,datum+.883,0.),Vector3(span,1.85,.61))
 body.rotation.y=yaw
 body.name="Screen"+label+"_"+str(n)
