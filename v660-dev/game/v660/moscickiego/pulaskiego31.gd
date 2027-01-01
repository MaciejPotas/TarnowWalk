extends "res://v660/moscickiego/fronts.gd"

# Pułaskiego 31. Height zero H200.80. Raw survey contacts are shared with 35.
const KEY="DE7A"
const BASE=-14.046
const PLASTER=Color("dfd6c6")
const SAND=Color("c9beac")
const PLINTH=Color("83766f")
const FRAME=Color("f2efea")
const TIN=Color("53535a")
const IRON=Color("373439")
const OAK=Color("643732")
const PANEL=Color("94766a")
const LEVELS=[5.209,8.558,11.876]
var faces=[]
var slabs=PackedVector3Array()
var count=0

static func v(s,t,h):
 return [-808.85+.999938*s-.011129*t,72.83-.011129*s-.999938*t,BASE+h]

func part(x,y,z,w,h,b,c):
 m.box(pt(x,BASE+y,z),Vector3(w,h,b),c,GEO.PAINT if c in [PLASTER,SAND,PLINTH] else GEO.MATTE,0.,rot)

func rod(x,y,z,u,h,t,r,c):
 tube(Vector3(x,BASE+y,z),Vector3(u,BASE+h,t),r,c)

func solid(x,y,z,w,h,b,id):
 var body=d.barrier(pt(x,BASE+y,z),Vector3(w,h,b))
 body.rotation.y=yaw
 body.name=KEY+"_"+id

func fill(a,b,low,high,c,z=0.):
 if b<=a or high<=low:return
 part((a+b)*.5,(low+high)*.5,z-.207,b-a,high-low,.414,c)

func light(x,y,w,h,style="",z=-.196):
 count+=1
 var cy=y+h*.5
 var door=style=="Entry"
 var trim=OAK if door else FRAME
 part(x,cy,z-.104,w+.034,h+.031,.047,IRON)
 glazing(x,BASE+cy,z-.052,w-.074,h-.064,count%11==3)
 for j in BOTH:
  part(x+j*(w*.5-.04),cy,z,.08,h,.111,trim)
  part(x,cy+j*(h*.5-.04),z,w,.081,.111,trim)
 if door:
  portal(x,z)
  return
 if w>1.3:
  for j in BOTH:part(x+j*w*.193,cy,z,.072,h,.109,FRAME)
 elif w>.9:part(x,cy,z,.072,h,.109,FRAME)
 if style=="Long":
  part(x,y+.168,z,w,.314,.117,FRAME)
 else:
  part(x,y-.039,z+.133,w+.128,.078,.421,TIN)
 if style=="Grille":
  for j in BOTH:
   part(x+j*w*.46,cy,.08,.037,h+.172,.143,IRON)
   part(x,cy+j*h*.48,.142,w+.171,.033,.052,IRON)
  for i in 9:
   var u=x+(i-4)*w*.111
   rod(u,y-.073,.141,u,y+h+.072,.141,.018,IRON)
  for j in 3:rod(x-w*.5-.053,y+h*(.233+.27*j),.137,x+w*.5+.053,y+h*(.233+.27*j),.137,.017,IRON)

func portal(x,z):
 part(x,-.107,z+.117,1.414,.277,.299,TIN)
 solid(x,-.107,z+.117,1.414,.277,.299,"Threshold")
 part(x,1.314,z,.088,2.617,.125,OAK)
 part(x,2.723,z+.028,1.64,.267,.153,PLINTH)
 for sign0 in BOTH:
  var u=x+sign0*.352
  part(u,.336,z,.65,.617,.131,OAK)
  part(u,.362,z+.068,.498,.451,.034,PANEL)
  for y in [.865,1.019,1.975,2.132]:
   part(u,y,z+.089,.641,.045,.054,OAK)
  part(x+sign0*.222,3.389,z,.072,1.211,.109,OAK)
  part(x+sign0*.871,2.036,-.024,.329,4.118,.317,PLINTH)
  for j in 5:part(x+sign0*(.747+j*.051),2.014,.143,.021,3.988,.022,SAND)
  for j in 37:
   var y=.069+j*.108
   rod(x+sign0*.735,y,.158,x+sign0*.683,y+.073,.158,.013,IVORY)
   rod(x+sign0*.683,y,.158,x+sign0*.735,y+.073,.158,.013,IVORY)
 part(x,4.278,.131,2.43,.178,.569,TIN)
 part(x,4.161,.048,2.179,.122,.378,PLINTH)
 for j in 12:
  var u=x-.759+j*.128
  part(u,2.775,z+.139,.118,.023,.042,SAND)
  part(u+.048,2.716,z+.139,.022,.129,.042,SAND)
  part(u+.014,2.66,z+.139,.078,.021,.042,SAND)
  part(u-.017,2.689,z+.139,.019,.071,.042,SAND)
 part(x,2.712,z+.17,.336,.199,.043,PANEL)
 rod(x-.137,.826,z+.174,x-.137,1.676,z+.174,.027,TIN)
 for y in [.871,1.629]:rod(x-.137,y,z+.058,x-.137,y,z+.174,.027,TIN)
 part(x+1.328,2.87,.061,.346,.433,.148,Color("284477"))
 kana_label("31",x+1.328,BASE+2.852,.146,.0039,FRAME)
 part(x-.812,1.299,.17,.106,.23,.041,IRON)
 part(x-.812,1.264,.201,.057,.055,.022,TIN)
 solid(x,2.062,z,1.407,4.078,.124,"Entry")
 d.entrance_points[key].append([pt(x,BASE+2.062,z+.062),normal,axis,4.078])

func course(a,b,y,h,list,c,z=0.):
 var prev=a
 for panel in list:
  var x=panel[0]
  var w=panel[1]
  var sill=panel[2]
  var high=sill+panel[3]
  var style=panel[4] if panel.size()>4 else ""
  var left=x-w*.5
  var right=x+w*.5
  fill(prev,left,y,h,c,z)
  fill(left,right,y,sill,c,z)
  fill(left,right,high,h,c,z)
  light(x,sill,w,panel[3],style,z-.196)
  prev=right
 fill(prev,b,y,h,c,z)

# Surveyed edge polylines. Bevel the intermediate points twice to round the rails.
func round_edge(a):
 var poly=a
 for k in 2:
  var curve=[poly.front()]
  for i in range(1,poly.size()):
   for f in [.25,.75]:curve.append(poly[i-1].lerp(poly[i],f))
  curve.append(poly.back())
  poly=curve
 return poly

func ledge(border,y,bars=4):
 var origin=Vector2.ZERO
 for p in border:origin+=p
 origin/=border.size()
 var center=pt(origin.x,BASE+y,origin.y)
 var down=Vector3.DOWN*.195
 var layer=m.layer(1)
 var triangles=Geometry2D.triangulate_polygon(PackedVector2Array(border))
 for i in range(0,triangles.size(),3):
  var top=[]
  for j in 3:
   var p=border[triangles[i+j]]
   top.append(pt(p.x,BASE+y,p.y))
  var a=top[0]
  var b=top[1]
  var c=top[2]
  if (b-a).cross(c-a).y>0.:
   b=top[2]
   c=top[1]
  layer.quad(a,b,c,c,Vector3.UP,TIN)
  layer.quad(a+down,c+down,b+down,b+down,Vector3.DOWN,PLASTER)
  if y<5.4:slabs.append_array(PackedVector3Array([a+down,c+down,b+down]))
 var next=0.
 var length=0.
 for j in border.size():
  var a=border[j]
  var b=border[(j+1)%border.size()]
  var l=pt(a.x,BASE+y,a.y)
  var r=pt(b.x,BASE+y,b.y)
  if l.distance_to(r)<.002:continue
  var n=(r-l).cross(Vector3.UP).normalized()
  if n.dot(l-center)<0.:n=-n
  layer.quad(l,r,r+down,l+down,n,TIN)
  if j==border.size()-1 or (border.size()>22 and a.y< -.084 and b.y< -.084 and j>border.size()*.7):continue
  l-=n*.063
  r-=n*.063
  for k in bars:
   var rise=Vector3.UP*(.181+k*.848/(bars-1))
   m.tube(l+rise,r+rise,.029 if k==bars-1 else .018,IRON,1,7)
  var run=r.distance_to(l)
  while next<length+run:
   var pos=l.lerp(r,(next-length)/run)
   for step in [-.052,0.,.052]:
    var base=pos+(r-l).normalized()*step
    m.tube(base,base+Vector3.UP*1.038,.017,IRON,1,6)
   next+=.831
  length+=run

func west_plane(x,z,u,t):
 # u runs north, increasing to the left when viewed from the street.
 plane(x,z,u,t)
 normal=-normal
 yaw+=PI
 rot=Basis(Vector3.UP,yaw)

func curves():
 west_plane(-812.24,71.79,-812.96561,61.81636)
 var s=round_edge([Vector2(-1.59,-3.438),Vector2(-1.3,0.),Vector2(-1.25,.56),Vector2(-1.08,.77),Vector2(-.92,.96),Vector2(-.48,1.28),Vector2(.15,1.34),Vector2(1.35,1.32),Vector2(1.96,1.12),Vector2(2.19,.89),Vector2(2.39,.7),Vector2(2.49,.14),Vector2(2.56,-.11)])
 # Return against both walls of the corner, without cutting the inside turn.
 s.append(Vector2(.104,-.091))
 s.append(Vector2(-.057,-3.438))
 var n=round_edge([Vector2(17.2,-.311),Vector2(17.32,.29),Vector2(17.57,.85),Vector2(18.07,1.12),Vector2(18.77,1.15),Vector2(19.35,1.26),Vector2(19.55,1.22),Vector2(20.62,.86),Vector2(20.8,.60),Vector2(21.,.28),Vector2(21.05,-1.13)])
 for y in LEVELS:
  ledge(s,y)
  ledge(n,y)
 part(4.76,3.54,.063,.982,.736,.126,IRON)
 kana_label("PUŁASKIEGO",4.76,BASE+3.746,.141,.00183,FRAME)
 kana_label("31",4.76,BASE+3.446,.143,.00621,FRAME)
 part(4.76,5.691,.084,.144,.49,.199,IRON)
 part(.258,4.889,.303,.168,.27,.189,IRON)
 rod(.258,4.776,.312,.046,4.654,.454,.073,FRAME)
 rod(.046,4.654,.454,.016,4.632,.474,.048,IRON)

func base_band(a,b):
 part((a+b)*.5,2.528,.063,b-a,.123,.164,TIN)
 part((a+b)*.5,2.592,.081,b-a,.036,.191,FRAME)
 var x=a+.152
 while x<b:
  part(x,1.163,.006,.014,2.644,.016,SAND)
  x+=1.638

func upper_band(a,b,top):
 part((a+b)*.5,8.52,.053,b-a,.148,.166,TIN)
 part((a+b)*.5,8.623,.108,b-a,.058,.232,SAND)
 part((a+b)*.5,top-.182,.011,b-a,.222,.098,SAND)
 part((a+b)*.5,top-.035,.018,b-a+.057,.078,.426,TIN)

func main_face():
 plane(-808.85,72.83,-797.17,72.7)
 var x=9.619
 var a=7.923
 var b=11.333
 var height=15.821
 course(0.,a,-1.62,2.537,[[2.35,.973,.817,.988,"Grille"],[5.8,1.112,.821,.992,"Grille"]],PLINTH)
 fill(b,span,-1.62,2.537,PLINTH)
 course(a,b,-1.62,1.844,[[9.624,.967,.828,.983,"Grille"]],PLINTH)
 base_band(0.,a)
 base_band(b,span)
 part(x,1.768,-.856,b-a,.152,1.217,TIN)
 solid(span*.5,.449,-.149,span,4.19,.298,"Street")
 for j in 3:
  var y=2.537 if j==0 else LEVELS[j-1]
  var sill=[2.632,6.042,9.428][j]
  course(0.,a,y,LEVELS[j],[[2.35,1.741,sill,1.964],[5.8,1.844,sill,1.966]],PLASTER)
  fill(b,span,y,LEVELS[j],PLASTER)
  if j==0:y=1.844
  for sign0 in BOTH:part(x+sign0*1.701,(y+LEVELS[j])*.5,-.781,.089,LEVELS[j]-y,1.55,PLASTER)
  course(a,b,y,LEVELS[j],[[x-.412,1.613,y+.103,2.294,"Long"],[x+.852,.731,sill,1.844]],SAND,-1.461)
  part(x,LEVELS[j]-.104,-.667,b-a,.209,1.634,PLASTER)
  if j==0:part(x,2.243,-.084,b-a,.798,.176,SAND)
  else:ledge([Vector2(a,-.117),Vector2(a,.026),Vector2(b,.026),Vector2(b,-.117)],y,3)
 course(0.,span,LEVELS[2],height,[[2.376,.482,13.417,1.143],[5.801,.495,13.412,1.143],[9.562,.467,13.433,1.111]],PLASTER)
 upper_band(0.,span,height)
 rod(span-.078,.163,.123,span-.078,15.731,.123,.069,TIN)

func stacked(x,w,corner=false):
 var openings=[]
 for j in 3:
  var sill=[2.629,6.014,9.382][j]
  var y=2.537 if j==0 else LEVELS[j-1]
  var door=corner and j>0
  openings.append([x,w,y+.094 if door else sill,2.297 if door else 1.94,"Long" if door else ""])
 return openings

func western():
 # Southern bay, first section at Pułaskiego and its offset northern return.
 plane(-812.24,71.79,-808.87,71.73)
 course(0.,span,-1.62,2.537,[[1.397,.815,.739,.977,"Grille"]],PLINTH)
 for j in 3:
  var y=2.537 if j==0 else LEVELS[j-1]
  course(0.,span,y,LEVELS[j],[stacked(1.397,1.798,true)[j]],SAND)
 course(0.,span,LEVELS[2],15.764,[[.379,.399,12.181,2.132,"Long"]],SAND)
 solid(span*.5,.442,-.152,span,4.173,.304,"Corner")
 base_band(0.,span)
 upper_band(0.,span,15.764)
 west_plane(-812.24,71.79,-813.09,60.4)
 var c=10.15
 course(0.,c-.704,-1.62,2.537,[[1.524,.813,.621,.956,"Grille"],[8.039,1.263,.294,1.319,"Grille"]],PLINTH)
 fill(c+.704,span,-1.62,2.537,PLINTH)
 base_band(0.,c-.96)
 base_band(c+1.036,span)
 solid((c-.704)*.5,.436,-.152,c-.704,4.184,.304,"WestA")
 solid((span+c+.704)*.5,.436,-.152,span-c-.704,4.184,.304,"WestB")
 light(c,.023,1.408,4.078,"Entry")
 for j in 3:
  var y=2.537 if j==0 else LEVELS[j-1]
  var windows=[stacked(1.518,1.887,true)[j],stacked(8.078,1.817)[j]]
  if j>0:windows.append([c,.672,5.641+3.341*(j-1),2.197])
  course(0.,c-.704 if j==0 else span,y,LEVELS[j],windows,PLASTER)
  if j==0:
   fill(c+.704,span,y,LEVELS[j],PLASTER)
   fill(c-.704,c+.704,4.101,LEVELS[j],PLASTER)
 course(0.,span,LEVELS[2],15.764,[[.383,.421,12.181,2.13,"Long"],[8.068,.469,13.473,1.024]],PLASTER)
 upper_band(0.,span,15.764)
 for j in 4:
  var u=7.49+.981*j
  part(u,5.071,.243,.956,1.149,.121,TIN)
  part(u,5.071,.311,.921,1.116,.045,FRAME)
  for n in 4:part(u,5.329-.138*n,.337,.716-.056*n,.031,.011,PLINTH if n!=0 else OAK)
 part(9.108,4.446,.191,4.947,.11,.547,TIN)
 solid(9.108,4.415,.19,4.947,.137,.546,"Hood")
 part(9.108,4.372,.162,4.822,.064,.466,SAND)
 west_plane(-812.87,60.37,-813.77,50.76)
 course(0.,span,-1.62,2.537,[[2.161,1.227,.317,1.293,"Grille"],[7.93,.842,.537,.931,"Grille"]],PLINTH)
 solid(span*.5,.437,-.151,span,4.184,.302,"North")
 for j in 3:
  var y=2.537 if j==0 else LEVELS[j-1]
  course(0.,span,y,LEVELS[j],[stacked(2.161,1.862)[j],stacked(7.93,1.734)[j]],SAND)
 course(0.,span,LEVELS[2],14.913,[[2.163,.517,12.962,1.116],[8.49,.513,12.018,2.224,"Long"]],SAND)
 base_band(0.,span)
 upper_band(0.,span,14.913)
 rod(.114,-.328,.094,.114,14.853,.094,.062,TIN)
 curves()

func rear(segments):
 # Each stack has its own floor elevations and horizontal extent.
 for i in [0,1,3,4]:
  var line=segments[i][1]
  var a=line[0]
  var b=line[1]
  plane(a[0],a[1],b[0],b[1])
  var top=14.885 if i in [0,1] else 15.662
  if i==0:
   var cut=span-3.816
   course(0.,span,-1.62,2.537,[[4.918,.781,.793,.954,"Grille"]],PLINTH)
   for j in 3:
    var y=2.537 if j==0 else LEVELS[j-1]
    course(0.,cut,y,LEVELS[j],[[4.987,.706,[3.43,6.85,10.18][j],1.463]],SAND)
    course(cut,span,y,LEVELS[j],[[cut+1.661,1.912,y+.033,2.293,"Long"]],SAND,-1.056)
    part(cut,(y+LEVELS[j])*.5,-.511,.144,LEVELS[j]-y,1.178,SAND)
    part((cut+span)*.5,y-.064,-.531,span-cut,.161,1.284,TIN)
    ledge([Vector2(cut,-.092),Vector2(cut,.033),Vector2(span-.332,.033),Vector2(span-.332,-.11)],y)
   part((cut+span)*.5,11.774,-.556,span-cut,.218,1.296,SAND)
   course(0.,span,LEVELS[2],top,[[4.918,.771,12.331,1.311]],SAND)
   base_band(0.,span)
  else:
   var x={1:3.817,3:2.621,4:3.335}[i]
   var w={1:2.224,3:2.492,4:1.946}[i]
   var ys=[2.18,5.801,9.221] if i==3 else [1.996,5.193,8.537]
   fill(0.,span,-1.62,ys[0],PLINTH)
   for j in 3:
    var next=ys[j+1] if j<2 else 11.851
    var line_up=[[x,1.271,ys[j]+.037,2.264,"Long"]]
    if i==1:line_up.push_front([1.13,.91,ys[j]+.585,1.719])
    if i==4:line_up.push_front([1.194,.671,[3.104,6.461,9.862][j],1.471])
    course(0.,span,ys[j],next,line_up,SAND)
    var z=1.264 if i!=4 else 1.091
    ledge([Vector2(x-w*.5,-.077),Vector2(x-w*.5,z),Vector2(x+w*.5,z),Vector2(x+w*.5,-.077)],ys[j],3)
   fill(0.,span,11.851,top,SAND)
   if i==4:part(x,11.776,.471,w,.151,1.27,TIN)
  solid(span*.5,5.918,-.157,span,14.994,.314,"Rear"+str(i))
  upper_band(0.,span,top)
  rod(.114,-.411,.113,.114,top-.153,.113,.056,TIN)
 plane(-798.45,60.162,-798.519,49.576)
 part(5.242,.861,.031,10.664,2.879,.199,PLINTH)
 part(5.242,2.277,.023,10.731,.099,.302,TIN)
 solid(5.242,.861,.031,10.664,2.879,.199,"Yard")

static func pitch(s,t):
 if t>12.41 and (s<1.78 or t>15.731):return 13.62-.046*s-.0012*t
 return maxf(14.664+.0016*s-.0402*t,14.406-.0408*s-.0027*t)

func roof_detail():
 plane(-808.85,72.83,-798.85062,72.71871)
 for q in [[.4,4.9,15.25,1.71],[3.6,5.6,15.12,.881],[8.3,7.6,15.2,1.43],[-.2,9.7,15.21,1.422],[1.8,9.7,15.05,.936],[1.5,13.,15.1,1.14],[-.3,16.3,15.15,1.564],[2.014,18.447,15.05,1.777],[2.616,19.066,15.05,.661]]:
  var x=q[0]
  var z=-q[1]
  var h=q[2]
  var w=q[3]
  var b=pitch(x,-z)-.414
  part(x,(h+b)*.5,z,w,h-b,.656,SAND)
  part(x,h-.149,z,w+.041,.152,.681,IRON)
  part(x,h-.034,z,w+.206,.102,.828,TIN)
  for j in maxi(1,int(w/.36)):part(x-w*.5+.197+.341*j,h+.022,z,.217,.015,.296,IRON)
  if x in [.4,8.3,1.5]:
   rod(x,h,z,x,16.41,z,.082,TIN)
   rod(x,16.366,z,x,16.44,z,.137,SLATE)
 plane(-798.26,59.93,-797.17,72.7)
 part(span*.5,14.826,-.097,span,1.978,.206,PLASTER)
 part(span*.5,15.806,-.097,span+.103,.078,.321,TIN)

static func delta(a):
 var s=(a[0]+808.85)*.999938-.011129*(a[1]-72.83)
 var t=-(a[0]+808.85)*.011129-.999938*(a[1]-72.83)
 return .258+.0424*s-.0375*t

func split(polygon):
 var seam=[]
 for sign0 in BOTH:
  var loop=[]
  for i in polygon.size():
   var a=polygon[i-1]
   var b=polygon[i]
   var l=sign0*delta(a)
   var r=sign0*delta(b)
   if l*r<0.:
    var k=l/(l-r)
    var x=lerpf(a[0],b[0],k)
    var z=lerpf(a[1],b[1],k)
    var s=(x+808.85)*.999938-.011129*(z-72.83)
    var t=-(x+808.85)*.011129-.999938*(z-72.83)
    var y=BASE+14.664+.0016*s-.0402*t
    loop.append([x,z,y])
    if sign0>0.:seam.append(Vector3(x,y+.037,z))
   if r>=0.:loop.append(b)
  faces.append(["Roof",loop])
 if seam.size()==2:m.tube(seam[0].move_toward(seam[1],.104),seam[1].move_toward(seam[0],.104),.049,TIN,1,7)

func record(scene,raw):
 d=scene
 key=KEY
 m.group="MOS_DE7A"
 d.entrance_points[key]=[]
 var segments=raw[1]
 for i in segments.size():
  if i in [0,1,3,4,6,8,9,11]:continue
  var face=segments[i]
  for a in face[1]:
   if absf(a[2]-raw[0])<.001:a[2]=BASE
   else:
    var s=(a[0]+808.85)*.999938-.011129*(a[1]-72.83)
    var t=-(a[0]+808.85)*.011129-.999938*(a[1]-72.83)
    if i==15 or (i in [2,12,13,14] and a[2]<0.):a[2]=BASE+13.62-.046*s-.0012*t
    elif i in [7,10]:a[2]=BASE+(15.764 if i==7 else 14.916)
    else:a[2]=BASE+maxf(14.664+.0016*s-.0402*t,14.406-.0408*s-.0027*t)
  if i==16:split(face[1])
  else:faces.append(face)
 main_face()
 western()
 rear(segments)
 roof_detail()
 var body=StaticBody3D.new()
 var collider=CollisionShape3D.new()
 collider.shape=ConcavePolygonShape3D.new()
 collider.shape.backface_collision=true
 collider.shape.set_faces(slabs)
 body.name="DE7A_Slabs"
 body.add_child(collider)
 d.add_child(body)
 var node=GEO._add(d,m.group,m.bake()[m.group],0.)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 for j in node.mesh.get_surface_count():
  if node.mesh.surface_get_material(j)==GEO._material(GEO.PAINT):
   var finish=preload("res://v660/moscickiego/house17.gd").plaster17(scene,Color.WHITE)
   finish.set_shader_parameter("grade",BASE)
   node.set_surface_override_material(j,finish)
 print("TW_MOS DE7A ",count," ",d.entrance_points[key].size())
 return [BASE,faces]
