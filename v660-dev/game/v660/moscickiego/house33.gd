extends "res://v660/moscickiego/fronts.gd"

# D6A9 / DF41. Survey frame in dom33.md. Datum H200.80.
const BASE=-14.046
const TIN=Color("645f58")
const PALE=Color("e7d7b6")
const SAND=Color("d4c7b1")
const PLINTH=Color("87796c")
const FRAME=Color("ece7d9")
const ROOF=Color("963d34")
var count=0

static func vertex(s,t,h):
 return [-786.33+.998907*s-.046733*t,53.38-.046733*s-.998907*t,h]

static func slope(p,points):
 var face=[]
 for v in points:face.append(vertex(v[0],v[1],v[2]))
 p.append(["Roof",face])

static func wall(faces,a,b,ha,hb):
 var c=Vector3(b.x,BASE+hb,b.z)
 var e=Vector3(a.x,BASE+ha,a.z)
 faces.append_array(PackedVector3Array([a,b,c,a,c,e]))

static func collision(faces,i,a,b):
 if i==3 or i==8:
  var split=a.lerp(b,4.79/8.30 if i==3 else 1.25/16.06)
  if i==3:
   wall(faces,a,split,5.019,5.045)
   wall(faces,split,b,1.65,1.65)
  else:
   wall(faces,a,split,1.65,1.65)
   wall(faces,split,b,3.627,3.555)
   var end=vertex(0.,-4.79,0.)
   wall(faces,Vector3(split.x,BASE+1.65,split.z),Vector3(end[0],BASE+1.65,end[1]),3.627,5.045)
 elif i in [4,5,6,7]:wall(faces,a,b,1.65,1.65)
 elif i==0:wall(faces,a,b,3.555,4.969)
 else:wall(faces,a,b,4.969,5.019)

static func prepare(row,p):
 var shop=row[0]=="DF41"
 for i in p.size():
  if p[i][0]!="Wall":continue
  for v in p[i][1]:
   var s=(v[0]+786.33)*.998907-(v[1]-53.38)*.046733
   var t=-(v[0]+786.33)*.046733-(v[1]-53.38)*.998907
   if shop:
    if v[2]>3.:v[2]=5.019+.254*s-.005*t-.018
    elif v[2]>0.:v[2]=1.64
    elif i==2 or i==8:v[2]=1.43 if i==2 else 3.406
    continue
   if v[2]>6.:
    v[2]=8.224+.31*s-.001*t-.019 if v[2]>9.21 or s<3.51 else 9.713-.226*s-.019
    if i==16 or (i in [8,14] and absf(s-3.71)<.06):
     v[2]=9.38 if v[2]>9.21 else 8.846
   elif v[2]>0.:v[2]=minf(3.743+.431*s+.002*t,minf(6.409-.444*s-.009*t,9.814+.007*s-.55*t))-.012
   elif i in [0,1,3,5,8,10]:
    v[2]=3.344 if i in [0,1] else 7.824
 if shop:
  p.resize(10)
  p[2][1]=[vertex(0.,-8.3,1.43),vertex(0.,-4.76,1.43),vertex(0.,-4.76,3.41),vertex(0.,0.,3.41),vertex(0.,0.,4.996),vertex(0.,-4.79,5.02),vertex(0.,-4.79,1.64),vertex(0.,-8.3,1.64)]
  slope(p,[[-5.66,-4.73,3.605],[.01,-4.79,5.045],[.01,10.53,4.969],[-5.66,10.53,3.529]])
  slope(p,[[0.,-4.77,1.65],[-5.57,-4.71,1.65],[-5.57,-5.98,1.65],[-5.22,-5.99,1.65],[-5.21,-8.31,1.65],[0.,-8.3,1.65]])
  return
 p.resize(17)
 # Two roof levels. Shorten both planes to the single, measured vertical return.
 slope(p,[[-.19,-1.94,8.167],[3.733,-1.94,9.381],[3.68,8.2,9.357],[-.19,8.2,8.157]])
 slope(p,[[3.733,-1.94,8.869],[7.187,-1.94,8.089],[7.187,-.211,8.089],[8.49,-.211,7.794],[8.49,4.36,7.794],[7.128,4.36,8.102],[7.128,8.2,8.102],[3.68,8.2,8.881]])
 var a=[2.907,8.075,5.012]
 var b=[2.902,8.761,5.003]
 var l=[-.69,11.538,3.468]
 var r=[6.51,11.793,3.413]
 slope(p,[[6.51,8.075,3.446],a,b,r])
 slope(p,[[-.69,8.075,3.462],a,b,l])
 slope(p,[l,b,r,[6.51,12.54,2.964],[-.69,12.54,2.912]])
 # Hipped entrance canopy
 var crown=[5.053,-2.131,4.251]
 var tail=[5.091,-1.49,4.284]
 var left=[2.94,-3.85,3.186]
 var right=[7.295,-3.85,3.039]
 slope(p,[left,crown,tail,[2.94,-1.49,3.205]])
 slope(p,[right,crown,tail,[7.295,-1.49,3.19]])
 slope(p,[left,right,crown])

func part(x,y,z,w,h,b,c):
 m.box(pt(x,BASE+y,z),Vector3(w,h,b),c,GEO.PAINT if c in [PALE,SAND,PLINTH] else GEO.MATTE,0.,rot)

func rod(x,y,z,u,v,t,r,c):
 tube(Vector3(x,BASE+y,z),Vector3(u,BASE+v,t),r,c)

func solid(x,y,z,w,h,b,id):
 var body=d.barrier(pt(x,BASE+y,z),Vector3(w,h,b))
 body.rotation.y=yaw
 body.name=key+"_"+id

func fill(a,b,low,high):
 if b>a and high>low:part((a+b)*.5,(low+high)*.5,-.172,b-a,high-low,.344,SAND if key=="DF41" else PALE)

func band(low,high,axes,left=0.,right=-1.):
 var prev=left
 for v in axes:
  var x=v[0]
  var w=v[1]
  var y=v[2]
  var h=v[3]
  var door=v.size()>4
  var a=x-w*.5
  var b=x+w*.5
  fill(prev,a,low,high)
  fill(a,b,low,y)
  fill(a,b,y+h,high)
  var mid=y+h*.5
  var z=-.021 if door else -.164
  var sash=WOOD if door or key=="DF41" else FRAME
  part(x,mid,z-.116,w+.01,h+.026,.075,SLATE)
  glazing(x,mid+BASE,z-.041,w-.087,h-.082,count%6==1)
  for sign0 in BOTH:
   part(x+sign0*(w*.5-.041),mid,z,.082,h,.112,sash)
   part(x,mid+sign0*(h*.5-.043),z,w,.086,.117,sash)
  part(x,y+h*.732,z,w,.071,.112,sash)
  if door:
   part(x,y+.496,z,w,.924,.117,WOOD)
   for i in 3:part(x,y+.216+i*.265,z+.072,w-.192,.221,.042,Color("824932"))
   part(x+.288,y+1.084,z+.119,.201,.031,.047,BRASS)
   part(x+.359,y+1.09,z+.092,.047,.142,.054,BRASS)
   part(x,y-.176,-.04,w+.023,.352,.171,PLINTH)
   solid(x,mid,-.027,w,h,.115,"Entry")
   d.entrance_points[key].append([pt(x,mid+BASE,.0305),normal,axis,h])
  else:
   count+=1
   part(x,mid,z,.073,h,.111,sash)
   part(x,y-.032,-.062,w+.161,.069,.368,TIN)
   part(x,y-.085,.117,w+.165,.055,.022,TIN)
   part(x-.043,mid,z+.071,.019,.136,.047,TIN)
  prev=b
 fill(prev,span if right<0. else right,low,high)

func build(scene,row):
 d=scene
 key=row[0]
 m.group="MOS_"+key
 d.entrance_points[key]=[]
 var ring=row[1]
 for i in ring.size():
  var a=ring[i]
  var b=ring[i-1]
  plane(a[0],a[1],b[0],b[1])
  if key=="DF41":
   if i==3:
    band(-1.,1.43,[],0.,3.55)
    band(-1.,3.41,[[4.81,1.138,.102,2.322,true],[6.888,1.713,1.178,1.441]],3.55)
    part(2.104,.219,.016,4.208,1.084,.053,PLINTH)
    part(6.868,.219,.016,2.858,1.084,.053,PLINTH)
   elif i==0:
    band(-1.06,3.406,[[1.54,1.728,1.331,1.284],[4.113,1.421,1.331,1.284]])
    part(span*.5,.191,.018,span,1.772,.055,PLINTH)
   continue
  match i:
   1:band(-1.05,3.344,[[1.837,1.58,1.446,1.496],[4.417,1.525,1.446,1.496]])
   2:band(-1.05,3.344,[[1.723,1.414,1.401,1.457]])
   4,6,9,11:
    for j in 3:
     var low=-1. if j==0 else .233+j*2.554
     var high=7.824 if j==2 else .233+(j+1)*2.554
     var y=[1.06,3.711,6.324][j]
     if i==9:
      if j==0:band(low,high,[[1.691,1.181,.153,2.326,true]])
      elif j==1:band(low,high,[[1.689,1.284,4.404,.87]])
      else:band(low,high,[[1.181,1.358,6.796,.895]])
     elif i==11:band(low,high,[[1.756,1.52,1.592 if j==0 else y,1.141 if j==0 else 1.382]])
     else:band(low,high,[[span*.5,1.702,y,1.381]])
  if i==9:
   for x in [.537,span-.54]:part(x,.122,.021,1.087,1.228,.052,PLINTH)
   part(2.743,2.239,.039,.384,.262,.074,FRAME)
   kana_label("33",2.743,BASE+2.239,.083,.0043,SLATE)
  elif i not in [12,13]:part(span*.5,.161,.019,span,1.536,.047,PLINTH)
 plane(-786.33,53.38,-776.34093,52.91267)
 if key=="D6A9":residence()
 else:annex()
 var mesh=m.bake()[m.group]
 var node=GEO._add(d,m.group,mesh,0.)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 for j in mesh.get_surface_count():
  if mesh.surface_get_material(j)==GEO._material(GEO.PAINT):
   var finish=preload("res://v660/moscickiego/house17.gd").plaster17(scene,Color.WHITE)
   finish.set_shader_parameter("grade",BASE)
   node.set_surface_override_material(j,finish)
 print("TW_MOS ",key," ",count," ",d.entrance_points[key].size())

func residence():
 rod(3.733,9.381,1.94,3.68,9.357,-8.2,.068,TIN)
 rod(2.94,3.186,3.85,5.053,4.251,2.131,.084,ROOF)
 rod(7.295,3.039,3.85,5.053,4.251,2.131,.084,ROOF)
 rod(2.94,3.132,3.85,7.295,2.993,3.85,.069,TIN)
 part(5.117,3.112,3.414,3.879,.214,.178,WOOD)
 for x in [3.336,6.901]:
  var left=x<5.
  part(x,3.228 if left else 3.169,2.443,.136,.284 if left else .154,2.002,WOOD)
  part(x+(.114 if left else -.114),3.027,1.53,.279,.357,.313,WOOD)
  part(x,1.514,3.414,.159,3.447,.159,WOOD)
  solid(x,1.514,3.414,.159,3.447,.159,"Post"+str(int(x)))
  part(x,.141,3.414,.252,.652,.252,PLINTH)
  part(x,3.011,2.484,.149,.217,2.044,WOOD)
  rod(x,2.24,3.421,x,2.96,2.597,.087,WOOD)
 for row in [[.18,-.675,.61,.671,9.37],[.18,-6.84,.61,1.19,9.39],[6.56,1.005,.24,.77,9.2]]:
  var x=row[0]
  var z=row[1]
  var h=row[4]
  part(x,h-.633,z,row[2],1.242,row[3],Color("a4684b"))
  part(x,h-.056,z,row[2]+.132,.112,row[3]+.131,TIN)
  part(x,h,z,row[2]*.63,.022,row[3]*.71,SLATE)
 for s in BOTH:
  var y=8.224+.31*(1.16+.407*s)
  rod(1.16+.407*s,y,-2.61,1.16+.407*s,y,-3.85,.057,TIN)
 m.box(pt(1.16,BASE+8.602,-3.23),Vector3(.774,.074,1.246),SLATE,GEO.MATTE,0.,rot*Basis(Vector3.BACK,.301))
 rod(-.69,3.468,-11.538,2.902,5.003,-8.761,.072,ROOF)
 rod(6.51,3.413,-11.793,2.902,5.003,-8.761,.072,ROOF)
 rod(-.69,2.91,-12.54,6.51,2.967,-12.54,.072,TIN)
 rod(-.19,8.107,1.94,-.19,8.092,-8.2,.078,TIN)
 rod(-.19,8.096,.091,.14,7.815,.091,.066,TIN)
 rod(.14,7.815,.091,.14,-.074,.091,.063,TIN)
 rod(.14,.211,.091,.14,.211,.273,.069,TIN)
 for y in [.48,2.77,5.25,7.48]:part(.14,y,.068,.186,.044,.214,TIN)
 rod(-.19,8.134,1.94,3.733,9.35,1.94,.075,ROOF)
 rod(3.733,8.84,1.94,7.187,8.059,1.94,.075,ROOF)
 rod(7.295,3.018,3.85,7.018,2.665,3.426,.05,TIN)
 rod(7.018,2.665,3.426,7.018,-.217,3.426,.05,TIN)
 gate()

func annex():
 rod(-5.66,3.537,4.73,-5.66,3.48,-10.51,.091,TIN)
 rod(-5.66,3.605,4.73,.01,5.045,4.79,.069,TIN)
 rod(-5.66,3.529,-10.53,.01,4.969,-10.53,.069,TIN)
 part(-2.78,1.612,4.796,5.593,.121,.133,TIN)
 for z in [6.02,7.14]:part(-2.584,1.66,z,5.178,.047,.061,TIN)
 part(.016,3.412,2.393,.087,.113,4.809,PLINTH)
 part(.017,1.573,6.546,.089,.175,3.514,TIN)
 rod(-5.561,3.523,-10.085,-.009,4.936,-10.089,.066,TIN)
 rod(-.011,4.94,-10.11,-.011,4.977,.02,.081,TIN)
 rod(-5.641,3.476,-10.51,-5.431,3.21,-10.184,.062,TIN)
 rod(-5.431,3.21,-10.184,-5.431,-.16,-10.184,.062,TIN)

func gate():
 plane(-782.17,73.04,-772.9,73.11)
 for i in 6:
  var x=i*span/5.
  part(x,1.028,0.,.143,1.931,.142,TIN)
  part(x,2.002,0.,.184,.063,.193,SLATE)
 part(span*.5,.252,0.,span,.441,.149,PLINTH)
 for y in [.593,1.811]:part(span*.5,y,0.,span,.067,.067,TIN)
 for i in 70:part((i+.5)*span/70.,1.161,0.,.039,1.564,.034,TIN)
 solid(span*.5,1.058,0.,span+.142,1.922,.157,"Fence")
 # Gate leaf retracted along the inside of the east fence.
 for y in [.462,1.84]:part(1.758,y,-.149,3.631,.076,.061,WOOD)
 for i in 25:part((i+.5)*.142,1.158,-.149,.119,1.543,.042,WOOD)
 hedge(-781.82,72.19,-772.93,72.21,2.04,BASE+.24,"33")
