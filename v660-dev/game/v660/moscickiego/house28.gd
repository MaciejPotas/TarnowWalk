extends "res://v660/moscickiego/fronts.gd"

# E056. Heights above H201.49 (including the LoD2 roof).
const BASE=-13.356
const RENDER=Color("eae7df")
const BLUE=Color("b1bfcc")
const STEEL=Color("6d7886")
const IRON=Color("48515d")
const SLAB=Color("8b8782")
const TILE=Color("635e5b")
const FRAME=Color("efefec")
const SHADE=Color("434952")
const GLASS=Color("576575")
var panes=0
var rail_index=0

func part(x,y,z,w,h,b,c):
 m.box(pt(x,y+BASE,z),Vector3(w,h,b),c,GEO.PAINT if c in [RENDER,BLUE,TILE] else GEO.MATTE,0.,rot)

func rod(x,y,z,u,v,t,r,c):
 tube(Vector3(x,BASE+y,z),Vector3(u,BASE+v,t),r,c)

func solid(x,y,z,w,h,b,id):
 var body=d.barrier(pt(x,BASE+y,z),Vector3(w,h,b))
 body.rotation.y=yaw
 body.name="E056_"+id
 return body

func build(scene,row):
 d=scene
 key="E056"
 m.group="MOS_E056"
 d.entrance_points[key]=[]
 assert(row[0]==key)
 plane(-482.18,79.22,-500.54,83.19)
 street()
 stairs()
 roof28()
 surroundings()
 plane(-479.83,91.39,-482.18,79.22)
 flank()
 plane(-499.23,95.59,-479.83,91.39)
 rear()
 var mesh=m.bake()[m.group]
 var node=GEO._add(d,m.group,mesh,0.)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 for j in mesh.get_surface_count():
  if mesh.surface_get_material(j)==GEO._material(GEO.PAINT):
   var finish=preload("res://v660/moscickiego/house17.gd").plaster17(scene,Color.WHITE)
   finish.set_shader_parameter("grade",BASE)
   node.set_surface_override_material(j,finish)
 print("TW_MOS E056 ",panes," ",d.entrance_points[key].size())

func infill28(a,b,y,h,z,c):
 if b-a>.001 and h-y>.001:part((a+b)*.5,(y+h)*.5,z-.172,b-a,h-y,.344,c)

# Cut each opening through the render instead of putting a frame on the face.
func strip(a,b,y,top,z,axes,c=RENDER):
 var edge=a
 for entry in axes:
  var x=entry[0]
  var w=entry[1]
  var base=entry[2]
  var h=entry[3]
  var kind=entry[4]
  var left=x-w*.5
  var right=x+w*.5
  infill28(edge,left,y,top,z,c)
  infill28(left,right,y,base,z,c)
  infill28(left,right,base+h,top,z,c)
  if kind in ["Main","Court"]:portal28(x,w,base,h,kind)
  else:sash(x,w,base,h,z,kind)
  edge=right
 infill28(edge,b,y,top,z,c)

func sash(x,w,y,h,z,kind):
 panes+=1
 var mid=y+h*.5
 part(x,mid,z-.298,w+.021,h+.039,.094,SLATE)
 glazing(x,mid+BASE,z-.211,w-.047,h-.071,panes%17==0)
 for s in BOTH:
  part(x+s*(w*.5-.036),mid,z-.157,.079,h,.105,FRAME)
  part(x,mid+s*(h*.5-.038),z-.142,w,.079,.119,FRAME)
 part(x,y-.028,z-.061,w+.159,.062,.441,IRON)
 part(x,y-.072,z+.151,w+.166,.051,.027,IRON)
 if kind in ["wide","reverse","door","upper"]:
  var dx=w*(.142 if kind=="reverse" else -.142)
  part(x+dx,mid,z-.144,.088,h,.126,FRAME)
  part(x+dx+.072,mid,z-.064,.019,.106,.039,STEEL)
 if kind=="door":part(x,y+.269,z-.127,w-.106,.475,.052,FRAME)
 if kind in ["clinic","shutter"]:
  part(x,y+h*.723,z-.14,w,.087,.104,FRAME)
  part(x,y+h-.039,z-.063,w,.094,.088,LIGHT28)
 if kind=="shutter":
  part(x,mid,z-.067,w-.044,h-.072,.057,LIGHT28)
  for j in 35:part(x,y+.061+j*.045,z-.036,w-.058,.011,.014,Color("b7b2a1"))
 if kind=="bars":
  for j in 6:part(x+(j-2.5)*.117,mid,z+.023,.025,h+.05,.032,FRAME)
  for j in 5:part(x,y+.163+j*.314,z+.027,w+.063,.027,.039,FRAME)

const LIGHT28=Color("ded8c4")

func portal28(x,w,y,h,id):
 var mid=y+h*.5
 part(x,mid,-.097,w,h,.121,SLATE)
 glazing(x,BASE+mid,-.024,w-.103,h-.107)
 for s in BOTH:
  part(x+s*(w*.5-.039),mid,.027,.088,h,.107,FRAME)
  part(x,mid+s*(h*.5-.036),.031,w,.089,.129,FRAME)
 part(x,y+.455,.024,w-.069,.891,.081,FRAME)
 part(x,y+.901,.066,w,.064,.071,FRAME)
 part(x-w*.18,mid,.035,.092,h,.095,FRAME)
 rod(x-.111,y+1.029,.161,x-.111,y+1.41,.161,.023,IRON)
 for v in [1.029,1.41]:rod(x-.111,y+v,.161,x-.111,y+v,.088,.022,IRON)
 for s in BOTH:part(x+.144+s*.153,y+1.64,.033,.252,.183,.022,FRAME)
 part(x+.163,y+1.343,.031,.391,.114,.019,Color("e1d6a5"))
 solid(x,mid,-.024,w,h,.114,id)
 d.entrance_points[key].append([pt(x,mid+BASE,.033),normal,axis,h])

func street():
 var axes=[]
 for x in [1.4,3.,4.65,6.6,8.2,10.2,12.1,13.65,15.75,17.35]:
  if x==10.2:axes.append([x,1.324,1.337,2.184,"Main"])
  else:axes.append([x,.937,2.348,1.638,"clinic" if x<10. else "shutter"])
 strip(0.,span,-.62,4.173,0.,axes,BLUE)
 part(span*.5,.135,.026,span,1.209,.103,TILE)
 part(.556,3.892,.046,.541,.334,.076,FRAME)
 kana_label("28",.556,BASE+3.892,.093,.00547,SLATE)
 part(10.2,3.762,.051,1.397,.398,.086,Color("eee3b9"))
 for j in 3:part(10.2,3.664+.096*j,.103,.931-.107*j,.032,.019,STEEL)
 for j in 4:
  var y=[5.53,8.47,11.36,14.24][j]
  var low=[4.173,7.671,10.552,13.463][j]
  var top=[7.671,10.552,13.463,17.573][j]
  strip(0.,5.196,low,top,0.,[[3.84,.981,y,1.529,"fixed"]])
  strip(16.638,span,low,top,0.,[[17.67,1.071,y,1.529,"wide"]])
  strip(5.196,16.638,low,minf(top,16.673),.913,[[7.23,1.536,y,1.513,"wide"],[10.91,1.536,y,1.513,"reverse"],[14.64,1.536,y,1.513,"wide"]])
 for x in [5.196,16.638]:part(x,10.873,.391,.207,13.401,1.13,RENDER)
 for x in [5.196,9.047,12.766,16.638]:
  part(x,10.504,1.014,.338,12.662,.383,STEEL)
  part(x,4.371,1.048,.443,.169,.429,IRON)
 part(10.91,16.514,1.026,3.928,.243,1.126,IRON)
 part(10.91,17.093,.186,3.923,1.047,.486,RENDER)
 for s in BOTH:
  part(10.91+s*1.837,16.938,.604,.144,.649,1.26,STEEL)
  part(10.91+s*1.885,17.239,.234,.14,.746,.517,STEEL)
 part(10.91,16.739,1.02,3.776,.216,1.176,FRAME)
 part(10.91,17.109,.486,3.873,.419,.443,STEEL)
 for row in [[0.,4.612],[9.768,12.041],[17.263,span]]:
  part((row[0]+row[1])*.5,17.593,.219,row[1]-row[0],.109,.531,FRAME)
  rod(row[0],17.604,.457,row[1],17.604,.457,.089,IRON)
 part(.016,17.631,.208,.228,.175,.44,IRON)
 m.box(pt(10.91,BASE+17.034,1.02),Vector3(3.884,.143,1.271),SHADE,GEO.MATTE,0.,rot*Basis(Vector3.RIGHT,atan(.5)))
 for x in [7.23,14.64]:arch28(x,1.104,false)
 rod(span-.087,-.112,.152,span-.087,17.641,.152,.091,Color("824437"))
 for k in 6:part(span-.087,1.421+2.831*k,.121,.211,.059,.239,IRON)

func arch28(x,z,rear_face):
 var w=2.055
 var bottom=16.673
 var peak=21.253
 var cut=19.694
 var opening=2.259 if rear_face else 1.53
 var sill=16.634 if rear_face else 17.11
 if rear_face:bottom=16.229
 strip(x-w,x+w,bottom,cut,z,[[x,opening,sill,2.073 if rear_face else 1.534,"door" if rear_face else "wide"]])
 var skin=m.layer(GEO.PAINT)
 for j in 28:
  var left=-1.+2.*j/28.
  var right=left+2./28.
  var a=peak-.871*left*left
  var b=peak-.871*right*right
  var p=pt(x+w*left,BASE+a,z)
  var q=pt(x+w*right,BASE+b,z)
  var r=pt(x+w*right,BASE+cut,z)
  var t=pt(x+w*left,BASE+cut,z)
  skin.quad(t,r,q,p,normal,RENDER)
  var depth=z+.08
  skin.quad(p,q,q-normal*depth,p-normal*depth,Vector3.UP,SHADE)
  skin.quad(p-normal*depth,q-normal*depth,r-normal*depth,t-normal*depth,-normal,RENDER)
  for rim in [left,right]:
   if absf(rim)>.999:
    var u=x+w*rim
    part(u,19.031,z*.493,.088,2.638,z+.104,STEEL)
  m.tube(p,q,.076,IRON,GEO.MATTE,8)
 for s in BOTH:
  part(x+s*(w-.065),.5*(bottom+peak-.871),z*.49,.134,peak-.871-bottom,z+.147,STEEL)
  part(x+s*(w-.094),.5*(bottom+peak-.871),z+.033,.19,peak-.871-bottom,.197,STEEL)

func flank():
 strip(0.,span,-.66,4.173,0.,[[6.15,.737,3.18,.915,"fixed"]],BLUE)
 for j in 4:
  var y=[5.55,8.46,11.27,14.25][j]
  var sill=[6.14,9.,11.89,15.06][j]
  strip(0.,span,[4.173,7.621,10.534,13.423][j],[7.621,10.534,13.423,17.549][j],0.,[[6.15,.749,sill,.883,"fixed"],[10.3,1.42,y,1.503,"wide"]])
 sash(6.15,.742,17.76,.889,.239,"fixed")
 for x in [4.25,8.12]:
  part(x,3.475,.051,.618,.363,.094,Color("893336"))
  for j in 3:part(x,3.395+.079*j,.103,.461,.021,.014,FRAME)
 for s in BOTH:
  var x=span*.5
  var angle=atan((17.621-21.233)/(s*x))
  var basis=rot*Basis(Vector3.BACK,angle)
  m.box(pt(x+x*s*.5,BASE+19.349,.217),Vector3(7.267,.154,.544),FRAME,GEO.MATTE,0.,basis)
  rod(x,21.224,.481,x+x*s,17.619,.481,.105,IRON)
  rod(x,21.224,.143,x+x*s,17.619,.143,.117,IRON)
  rod(x,21.113,.134,x+x*s,17.508,.134,.097,LIGHT28)

func railing(a,b,h,k,z):
 var n=ceili((b-a)/1.307)
 for j in n+1:
  var t=float(j)/n
  var x=lerpf(a,b,t)
  var y=lerpf(h,k,t)
  rod(x,y-.08,z,x,y+.984,z,.028,STEEL)
 for i in 5:
  var y=.171+.204*i
  rod(a,h+y,z,b,k+y,z,.025 if i==4 else .015,STEEL)
 rail_index+=1
 var rise=k-h
 var ang=atan2(rise,b-a)
 var body=solid((a+b)*.5,(h+k)*.5+.451,z,Vector2(b-a,rise).length(),1.062,.062,"Rail"+str(rail_index))
 body.basis=rot*Basis(Vector3.BACK,ang)

func stairs():
 var run=9.19
 var slope=atan2(1.337-.328,run)
 var r=rot*Basis(Vector3.BACK,slope)
 var length=run/cos(slope)
 var middle=pt(run*.5,BASE+.8325,.681)-r.y*.124
 m.box(middle,Vector3(length,.248,1.362),SLAB,GEO.MATTE,0.,r)
 var body=solid(run*.5,.8325,.681,length,.248,1.362,"Ramp")
 body.position=middle
 body.basis=r
 for i in 54:
  var x=(i+.5)*run/54.
  var h=.328+1.009*x/run-.124
  part(x,h*.5-.004,.669,run/54.,h+.008,1.327,TILE)
 for i in 13:
  var y=.23+i*.077
  var start_x=maxf(0.,(y-.164)/.1098)
  if start_x<run:part((start_x+run)*.5,y,1.341,run-start_x,.008,.021,SLAB)
 railing(.039,run,.332,1.337,1.312)
 part(10.871, .656,.85,3.362,1.362,1.7,TILE)
 solid(10.871,.656,.85,3.362,1.362,1.7,"Landing")
 for i in 15:part(10.871,.271+i*.07,1.707,3.348,.008,.021,SLAB)
 for i in 9:part(9.263+i*.4,.793,1.706,.011,1.054,.018,SLAB)
 for j in 5:rod(run,1.508+j*.204,1.312,run,1.508+j*.204,1.565,.025 if j==4 else .015,STEEL)
 for j in 8:part(9.416+j*.409,1.338,.828,.009,.006,1.61,SLAB)
 for j in 4:part(10.871,1.338,.202+j*.412,3.331,.006,.009,SLAB)
 railing(run,12.552,1.337,1.337,1.565)
 for i in 7:
  var x=12.552+(i+.5)*.381
  var y=[1.196,1.041,.889,.736,.582,.432,.281][i]
  part(x,y*.5,.78,.381,y,1.56,SLAB)
  solid(x,y*.5,.78,.381,y,1.56,"Stair"+str(i))
  part(x+.153,y-.026,.78,.094,.056,1.586,IRON)
 railing(12.552,15.219,1.337,.259,1.515)
 for x in [5.1,12.688]:
  rod(x,-.027,1.638,x,4.073,1.638,.077,IRON)
  rod(x,.617,1.638,x,.937,1.638,.094,SHADE)
  solid(x,2.023,1.638,.151,4.1,.151,"Drain"+str(int(x)))
 rod(12.481,4.061,1.388,12.481,3.892,1.388,.041,FRAME)
 rod(12.545,3.942,1.388,12.367,3.825,1.388,.072,IRON)
 rod(12.367,3.825,1.388,12.352,3.815,1.388,.047,SHADE)
 part(10.902,4.162,.793,12.663,.174,1.713,IRON)
 part(10.902,4.067,.798,12.557,.041,1.684,FRAME)
 rod(4.529,4.131,1.673,17.224,4.131,1.673,.094,SHADE)
 solid(10.902,4.162,.793,12.663,.174,1.713,"Awning")

func rear():
 strip(0.,span,-.51,4.173,0.,[[9.605,1.435,1.278,2.126,"Court"],[16.525,.69,2.34,1.42,"fixed"],[18.034,.779,1.471,2.289,"bars"]],BLUE)
 for j in 4:
  var y=[5.53,8.47,11.36,14.24][j]
  var h=[4.62,7.55,10.44,13.36][j]
  strip(0.,span,[4.173,7.423,10.351,13.286][j],[7.423,10.351,13.286,17.573][j],0.,
       [[2.05,1.433,y,1.51,"wide"],[5.391,2.046,h+.043,2.337,"door"],[9.083,1.18,y-.681,1.603,"wide"],[12.78,2.046,h+.043,2.337,"door"],[17.3,1.471,y,1.51,"wide"]])
 for x in [5.39,12.78]:
  for s in BOTH:
   part(x+s*1.796,10.297,.166,.326,13.14,.344,STEEL)
  for y in [4.62,7.55,10.44,13.36,16.337]:balcony(x,y)
  arch28(x,.403,true)
  rod(x-1.826,16.356,.21,x-1.826,18.713,.21,.041,FRAME)
  for i in 5:
   var a=PI*i/5.
   var b=a+PI/5.
   var p=pt(x+1.832*cos(a),BASE+18.717,1.841*sin(a)+.21)
   var q=pt(x+1.832*cos(b),BASE+18.717,1.841*sin(b)+.21)
   var top=pt(x,BASE+19.216,.143)
   m.layer(GEO.MATTE).quad(p,q,top,top.lerp(p,.5),Vector3.UP,IRON)
   m.tube(p,q,.059,SHADE,GEO.MATTE,8)
   var direction=p.direction_to(q)
   var frame=Basis(direction,Vector3.UP,direction.cross(Vector3.UP))
   var mid=p.lerp(q,.5)
   m.box(mid-Vector3.UP*1.147,Vector3(p.distance_to(q),2.245,.034),GLASS,GEO.MATTE,0.,frame)
   m.tube(mid,mid-Vector3.UP*2.352,.027,FRAME,GEO.MATTE,8)
   m.tube(p-Vector3.UP*1.311,q-Vector3.UP*1.311,.038,FRAME,GEO.MATTE,8)
   rod(x+1.826*cos(a),16.356,1.825*sin(a)+.21,x+1.826*cos(a),18.713,1.825*sin(a)+.21,.041,FRAME)
 for x in [.331,15.311,19.571]:
  rod(x,.434,.162,x,17.596,.162,.076,IRON)
  for j in 6:part(x,1.812+j*2.881,.122,.18,.061,.251,STEEL)
 part(9.16,1.015,1.259,3.746,.526,2.518,TILE)
 solid(9.16,1.015,1.259,3.746,.526,2.518,"Porch")
 for j in 3:
  var y=1.137-j*.151
  part(9.604,y-.167,2.6885+j*.341,1.478,.334,.341,SLAB)
  solid(9.604,y-.167,2.6885+j*.341,1.478,.334,.341,"RearStep"+str(j))
  part(9.604,y-.018,2.841+j*.341,1.483,.039,.043,IRON)
 railing(7.325,8.862,1.278,1.278,2.318)
 railing(10.346,10.998,1.278,1.278,2.318)
 part(9.061,3.82,1.106,4.312,.187,2.401,IRON)
 solid(9.061,3.82,1.106,4.312,.187,2.401,"RearRoof")
 for x in [7.221,11.041]:
  rod(x,.411,2.228,x,3.792,2.228,.054,STEEL)
  solid(x,2.102,2.228,.099,3.38,.099,"Post"+str(int(x)))

func balcony(x,y):
 var skin=m.layer(GEO.MATTE)
 var middle=pt(x,BASE+y,0.)
 for j in 32:
  var a=PI*j/32.
  var b=PI*(j+1)/32.
  var p=pt(x+1.696*cos(a),BASE+y,.095+1.629*sin(a))
  var q=pt(x+1.696*cos(b),BASE+y,.095+1.629*sin(b))
  var drop=Vector3.UP*.172
  skin.quad(p,q,middle,middle.lerp(p,.5),Vector3.UP,SLAB)
  skin.quad(q-drop,p-drop,middle-drop,middle.lerp(q,.5)-drop,Vector3.DOWN,FRAME)
  skin.quad(q,p,p-drop,q-drop,(p-middle).normalized(),BLUE)
  m.tube(p,p+Vector3.UP*.977,.019,STEEL,GEO.MATTE,7)
  for level in [.144,.987]:m.tube(p+Vector3.UP*level,q+Vector3.UP*level,.032,IRON,GEO.MATTE,7)
 solid(x,y-.092,.671,3.057,.178,1.368,"Balcony"+str(int(x))+"_"+str(int(y)))

func roof28():
 for row in [[1.38,4.89,2.09,.76,223.14],[2.233,7.65,3.77,.679,223.14],[9.48,7.21,.82,.94,223.19],
             [12.73,2.19,.646,2.62,222.5],[12.73,4.464,.646,1.81,222.75],[12.73,6.48,.65,1.76,223.19],[18.906,5.69,.781,6.03,223.047]]:
  var y=row[4]-201.49
  part(row[0],y-1.742,-row[1],row[2]-.083,3.328,row[3]-.084,BLUE)
  part(row[0],y-.081,-row[1],row[2],.162,row[3],IRON)
  var n=floori(maxf(row[2],row[3])/.42)
  for j in n:
   var offset=(j-(n-1)*.5)*.409
   part(row[0]+(offset if row[2]>row[3] else 0.),y+.013,-row[1]+(offset if row[3]>row[2] else 0.),.223,.044,.197,SLATE)
 for row in [[2.466,2.713],[3.607,2.71],[10.58,2.949],[2.55,9.58],[3.653,9.58],[18.17,9.713]]:
  var t=row[1]
  var front=t<6.
  var y=17.646+t*.58 if front else 24.886-.577*t
  var basis=rot*Basis(Vector3.RIGHT,atan(.58 if front else -.577))
  var p=pt(row[0],BASE+y+.08,-t)
  if not front:m.box(p-basis.y*.062,Vector3(.852,.183,1.222),IRON,GEO.MATTE,0.,basis)
  m.box(p,Vector3(.874,.136,1.237),FRAME,GEO.MATTE,0.,basis)
  m.box(p+basis.y*.071,Vector3(.773,.061,1.139),SHADE,GEO.MATTE,0.,basis)
 rod(12.792,21.364,-6.45,12.792,24.26,-6.45,.039,STEEL)
 for j in 5:rod(12.64,23.5+j*.115,-6.949+j*.231,13.058,23.5+j*.115,-6.949+j*.231,.016,IRON)

func surroundings():
 var post=d.height(-482.47,77.9)-BASE
 rod(-.116,post-.18,1.35,-.116,post+2.886,1.35,.037,STEEL)
 solid(-.116,post+1.398,1.35,.074,2.976,.074,"Parking")
 part(-.116,post+2.637,1.35,.597,.681,.059,FRAME)
 part(-.116,post+2.637,1.383,.56,.643,.012,Color("224b99"))
 part(-.116,post+2.144,1.35,.57,.228,.048,FRAME)
 for a in [[-.102,2.631,.065,.431],[.018,2.814,.212,.064],[.019,2.629,.211,.061],[.117,2.722,.067,.185]]:
  part(a[0]-.116,post+a[1],1.393,a[2],a[3],.012,FRAME)
 for p in [Vector2(-485.4,74.9),Vector2(-488.3,75.4),Vector2(-493.6,76.5),Vector2(-496.5,76.9)]:
  var base=Vector3(p.x,d.height(p.x,p.y)-.06,p.y)
  for j in 5:m.tube(base+Vector3.UP*j*.192,base+Vector3.UP*(j+1)*.192,.057,OXBLOOD if j%2==0 else FRAME,GEO.MATTE,12)
  d.barrier(base+Vector3.UP*.48,Vector3(.114,.96,.114))
 plane(-480.261,91.485,-479.601,98.541)
 fence28(0.,3.04,STEEL,0)
 fence28(4.95,span,STEEL,1)
 plane(-479.601,98.541,-492.684,98.898)
 fence28(0.,span,OXBLOOD,2)
 var foot=Vector3(-480.09,d.height(-480.09,96.97)-.152,96.97)
 var top=Vector3(-480.09,-3.476,96.97)
 m.tube(foot,top,.096,STEEL,GEO.MATTE,12)
 d.barrier((foot+top)*.5,Vector3(.192,top.y-foot.y,.192))
 for point in [Vector3(-479.84,-3.041,96.956),Vector3(-479.32,-2.726,96.9),Vector3(-477.81,-2.046,96.45)]:
  m.tube(top,point,.048,STEEL,GEO.MATTE,10)
  top=point
 m.box(top,Vector3(.836,.147,.289),IRON,GEO.MATTE,0.,Basis(Vector3.UP,.29))
 m.box(top-Vector3.UP*.077,Vector3(.727,.053,.247),FRAME,GEO.MATTE,0.,Basis(Vector3.UP,.29))

func fence28(a,b,c,id):
 var mid=(a+b)*.5
 var n=ceili((b-a)/2.31)
 solid(mid,1.34,0.,b-a,2.097,.071,"Fence"+str(id))
 for j in n+1:part(lerpf(a,b,float(j)/n),1.313,0.,.079,2.201,.079,c)
 for y in [.806,2.19]:part(mid,y,0.,b-a,.047,.049,c)
 var count=ceili((b-a)/.124)
 for j in range(1,count):part(lerpf(a,b,float(j)/count),1.502,0.,.055 if id==2 else .025,1.773,.027,c)
 part(mid,.47,0.,b-a,.423,.127,SLAB)
