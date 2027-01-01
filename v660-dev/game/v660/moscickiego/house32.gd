extends "res://v660/moscickiego/fronts.gd"

# DF78. The upper floors continue over the yard access. H201.45.
const BASE=-13.396
const PLASTER=Color("e4ddcc")
const CORE=Color("c9b8a0")
const SOCK=Color("796f64")
const METAL=Color("696b6b")
const FRAME=Color("eee9e1")
const BRICK=Color("974435")
const SLAB=Color("b9b2a7")
const TIERS=[1.38,4.2,7.02,9.89,12.7]
var count=0

static func vertex(s,t,h):
 return [-545.54-.991575*s+.129537*t,88.36+.129537*s+.991575*t,h]

static func height32(s,t):
 return 15.807+.00346*s+.07402*t

static func prepare(p):
 p.clear()
 var cap=[]
 var corners=[[-4.27,0.],[12.97,0.],[14.41,10.71],[-4.46,10.95]]
 for v in corners:cap.append(vertex(v[0],v[1],height32(v[0],v[1])))
 for i in [0,1,3]:
  var a=cap[i]
  var b=cap[i-1]
  p.append(["Wall",[a,b,[b[0],b[1],15.62],[a[0],a[1],15.62]]])
 # Blind shared wall. Its base participates in the original lot survey.
 p.append(["Wall",[cap[1],cap[2],vertex(14.41,10.71,0.),vertex(12.97,0.,0.)]])
 p.append(["Roof",cap])

func part(x,y,z,w,h,b,c):
 m.box(pt(x,y+BASE,z),Vector3(w,h,b),c,GEO.PAINT if c in [PLASTER,CORE,SOCK] else GEO.MATTE,0.,rot)

func rod(x,y,z,u,v,t,r,c):
 tube(Vector3(x,BASE+y,z),Vector3(u,BASE+v,t),r,c)

func solid(x,y,z,w,h,b,id):
 var body=d.barrier(pt(x,BASE+y,z),Vector3(w,h,b))
 body.rotation.y=yaw
 body.name="DF78_"+id

func fill(a,b,y,h,c):
 if b>a and h>y:part((a+b)*.5,(y+h)*.5,-.177,b-a,h-y,.354,c)

func build(scene,row):
 d=scene
 key="DF78"
 m.group="MOS_DF78"
 d.entrance_points[key]=[]
 plane(-545.54,88.36,-558.40,90.04)
 front()
 passage()
 stacks()
 var ring=row[1]
 plane(ring[2][0],ring[2][1],ring[1][0],ring[1][1])
 fill(0.,span,-.8,3.83,CORE)
 part(span*.5,.13,.021,span,1.26,.058,SOCK)
 solid(span*.5,.13,.021,span,1.26,.058,"Plinth")
 plane(-539.70,98.64,-541.31,87.81)
 for i in range(1,5):
  var y=TIERS[i]-.4
  band(0.,span,3.69 if i==1 else y,15.62 if i==4 else TIERS[i+1]-.4,[[span-2.,1.34,y+.966,1.421]],PLASTER)
 plane(-558.44,100.85,-539.70,98.64)
 gallery()
 var mesh=m.bake()[m.group]
 var node=GEO._add(d,m.group,mesh,0.)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 for j in mesh.get_surface_count():
  if mesh.surface_get_material(j)==GEO._material(GEO.PAINT):
   var finish=preload("res://v660/moscickiego/house17.gd").plaster17(scene,Color.WHITE)
   finish.set_shader_parameter("grade",BASE)
   node.set_surface_override_material(j,finish)
 print("TW_MOS DF78 ",count," ",d.entrance_points[key].size())

func band(start_x,end_x,low,high,axes,c):
 var prev=start_x
 for v in axes:
  var x=v[0]
  var w=v[1]
  var y=v[2]
  var h=v[3]
  var entry=v.size()>4 and v[4]=="door"
  var balcony=v.size()>4 and v[4]=="balcony"
  var z=-.019 if entry else -.197
  var mid=y+h*.5
  var left=x-w*.5
  var right=x+w*.5
  fill(prev,left,low,high,c)
  fill(left,right,low,y,c)
  fill(left,right,y+h,high,c)
  var frame=METAL if entry else FRAME
  part(x,mid,z-.116,w+.01,h+.04,.07,SLATE)
  glazing(x,mid+BASE,z-.041,w-.082,h-.071,count%9==4)
  for sign0 in BOTH:
   part(x+sign0*(w*.5-.043),mid,z,.086,h,.115,frame)
   part(x,mid+sign0*(h*.5-.047),z,w,.094,.117,frame)
  if entry:
   part(x+.332,mid,z,.089,h,.121,frame)
   part(x,y+.221,z,w,.357,.132,frame)
   part(x,y+h-.399,z,w,.088,.122,frame)
   rod(x+.195,y+.83,.123,x+.195,y+1.273,.123,.023,SLATE)
   for yy in [.83,1.273]:rod(x+.195,y+yy,.123,x+.195,y+yy,.037,.023,SLATE)
   part(x,y-.153,-.031,w+.034,.306,.179,SLAB)
   solid(x,mid,-.027,w,h,.115,"Entry")
   d.entrance_points[key].append([pt(x,mid+BASE,.0305),normal,axis,h])
  else:
   count+=1
   if w>1.91:
    for s in BOTH:part(x+s*w/6.,mid,z,.083,h,.112,frame)
   elif w>1.:part(x+.131,mid,z,.077,h,.112,frame)
   if balcony:part(x,y+.307,z,w,.526,.104,FRAME)
   else:
    part(x,y-.031,-.072,w+.153,.064,.378,METAL)
    part(x,y-.085,.112,w+.156,.053,.021,METAL)
   part(x-.23,mid,z+.067,.019,.134,.037,METAL)
  prev=right
 fill(prev,end_x,low,high,c)

func front():
 for i in 5:
  var low=-.82 if i==0 else TIERS[i]-.401
  var high=15.62 if i==4 else TIERS[i+1]-.401
  var y=[2.302,5.104,7.963,10.753,13.583][i]
  band(0.,6.41,low,high,[[1.92,1.748,y,1.387],[4.7,1.434,y+.218,1.235]],PLASTER)
  band(8.771,span,low,high,[[10.91,2.218,y,1.401]],PLASTER)
  if i==0:band(6.41,8.771,low,high,[[7.59,1.389,.142,2.428,"door"]],CORE)
  else:band(6.41,8.771,low,high,[[7.59,1.204,TIERS[i]+.249,1.621]],CORE)
 fill(-4.27,0.,3.838,15.62,PLASTER)
 for v in [[0.,6.88],[8.301,span]]:
  part((v[0]+v[1])*.5,.158,.014,v[1]-v[0],1.412,.041,SOCK)
 for x in [1.971,4.14,10.601]:
  part(x,.572,.045,.557,.218,.08,SLATE)
  for j in 5:part(x,.494+j*.038,.092,.567,.016,.046,METAL)
 part(6.622,1.384,.054,.167,.34,.123,METAL)
 for i in 6:part(6.622,1.498-i*.046,.122,.103,.015,.025,IVORY)
 part(8.572,2.288,.018,.358,.252,.058,SLATE)
 kana_label("32",8.572,BASE+2.288,.057,.00393,FRAME)
 part(7.59,2.808,.113,.691,.136,.207,FRAME)
 for x in [6.358,8.857]:
  rod(x,.161,.132,x,15.642,.132,.071,METAL)
  for j in 7:part(x,.42+j*2.39,.113,.162,.055,.186,SLATE)
 rod(-4.264,15.661,.097,12.949,15.736,.097,.097,METAL)

func passage():
 part(-2.082,3.923,-5.47,4.384,.213,10.94,SLAB)
 solid(-2.082,3.923,-5.47,4.384,.213,10.94,"Soffit")
 part(-2.179,3.829,-10.856,4.5,.276,.279,CORE)
 solid(-2.179,3.829,-10.856,4.5,.276,.279,"Lintel")
 for v in [[-4.137,1.123,.351,.642],[-4.289,7.256,.337,2.438],[-4.018,10.617,.764,.753]]:
  part(v[0],1.646,-v[1],v[2],4.6,v[3],PLASTER)
  solid(v[0],1.646,-v[1],v[2],4.6,v[3],"Pier"+str(int(v[1])))
  solid(v[0],.156,-v[1],v[2]+.031,1.489,v[3]+.042,"PierFoot"+str(int(v[1])))
  part(v[0],.156,-v[1],v[2]+.031,1.489,v[3]+.042,SOCK)
 for t in [1.16,6.12,8.412,10.621]:
  part(-2.153,3.84,-t,4.274,.133,.251,CORE)
  solid(-2.153,3.84,-t,4.274,.133,.251,"Beam"+str(int(t)))
 for t in [3.6,9.09]:
  part(-2.06,3.802,-t,.243,.059,1.134,METAL)
  part(-2.06,3.768,-t,.212,.021,1.044,FRAME)
  solid(-2.06,3.784,-t,.243,.053,1.134,"Lamp"+str(int(t)))

func gallery():
 # The survey line follows the plinth. Recess the upper walls so
 # that the rails run along t=11.2 over the entire rear facade.
 part(7.265,.209,.017,14.53,1.514,.069,SOCK)
 part(7.265,1.077,-.263,14.53,.345,.57,PLASTER)
 part(span*.5,16.528,0.,span+.102,.176,.196,BRICK)
 part(span*.5,15.557,-.184,span,.148,.496,PLASTER)
 var a0=vertex(14.381,10.578,0.)
 var b0=vertex(-4.429,10.578,0.)
 plane(a0[0],a0[1],b0[0],b0[1])
 for i in 5:
  var y=TIERS[i]
  var a=0.
  var b=14.53 if i==0 else span
  var seats=[]
  for j in (4 if i==0 else 5):
   var x=1.98+j*3.536
   seats.append([x-.405,1.66,y+.899,1.481])
   seats.append([x+1.018,.909,y+.051,2.329,"balcony"])
  band(a,b,1.165 if i==0 else y-.501,15.62 if i==4 else TIERS[i+1]-.501,seats,PLASTER)
  var length=b-a
  var mid=(a+b)*.5
  part(mid,y-.083,.336,length,.166,.733,SLAB)
  solid(mid,y-.083,.336,length,.166,.733,"Deck"+str(i))
  part(mid,y-.023,.706,length+.018,.062,.032,METAL)
  for h in [.112,.904]:rod(a,y+h,.622,b,y+h,.622,.031,METAL)
  var n=ceili(length/1.49)
  for j in n:
   var x=a+j*length/n
   part(x,y+.428,.622,.044,.938,.047,METAL)
   for k in range(1,10):
    part(x+k*.1*length/n,y+.508,.622,.017,.794,.019,METAL)
  for x in [a+.036,b-.036]:
   part(x,y+.423,.622,.053,.936,.05,METAL)
   rod(x,y+.904,.622,x,y+.904,0.,.031,METAL)
   for k in 5:part(x,y+.46,.056+k*.116,.022,.891,.021,METAL)
 part(span-.037,9.797,.193,.108,11.616,.419,PLASTER)

func stacks():
 for side in [[-4.27,0.,-4.46,10.95],[12.97,0.,14.41,10.71]]:
  var x=side[0]
  var t=side[1]
  var u=side[2]
  var v=side[3]
  rod(x,height32(x,t),-t,u,height32(u,v),-v,.096,BRICK)
 for rec in [[.023,1.755,.571,2.49,16.99],[-.377,2.697,.433,.595,16.99],[.021,5.365,.565,2.29,16.96],[9.6,5.46,.60,2.82,16.9],[7.81,3.54,.36,.484,17.15]]:
  chimney(rec[0],rec[1],rec[2],rec[3],rec[4])
 plane(-558.4,90.04,-558.44,100.85)
 chimney(4.504,.04,4.474,.59,16.82)

func chimney(x,t,w,b,h):
 part(x,h-1.153,-t,w,2.214,b,Color("c49b86"))
 part(x,h-.061,-t,w+.185,.122,b+.177,METAL)
 var n=maxi(1,int(maxf(w,b)/.496))
 for j in n:
  var dx=((j+.5)/n-.5)*w if w>b else 0.
  var dt=((j+.5)/n-.5)*b if w<b else 0.
  part(x+dx,h,-t+dt,.241,.014,.235,SLATE)
  for sign0 in BOTH:
   if w>b:part(x+dx,h-.245,-t+sign0*b*.5,.221,.141,.024,SLATE)
   else:part(x+sign0*w*.5,h-.245,-t+dt,.02,.144,.211,SLATE)
