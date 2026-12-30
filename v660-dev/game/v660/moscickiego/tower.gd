extends "res://v660/moscickiego/tile.gd"

# Krakowska 13. The short return meets the oriel at Mościckiego 4.
const EDGE=[Vector2(-191.6,92.94),Vector2(-175.93,83.46),Vector2(-174.79,80.54),
 Vector2(-181.71,68.81),Vector2(-188.14,65.66)]
const ROOF=[
 [-197.98,13.014,81.92],[-197.83,13.354,82.4],[-195.22,13.224,77.19],
 [-194.78,13.204,77.43],[-194.55,13.494,77.01],[-194.17,18.344,88.59],
 [-193.21,13.224,79.45],[-192.11,17.574,70.84],[-191.95,14.074,80.13],
 [-191.95,15.554,80.13],[-191.6,13.474,92.94],[-191.22,13.394,78.78],
 [-191.22,15.224,78.78],[-190.95,17.574,71.4],[-190.57,13.804,78.34],
 [-190.57,15.194,78.34],[-190.4,18.344,70.28],[-190.1,13.914,78.79],
 [-190.1,15.444,78.79],[-189.45,17.504,84.37],[-188.14,13.454,65.66],
 [-188.14,15.374,77.51],[-185.56,18.314,72.62],[-185.36,18.374,72.78],
 [-182.99,17.304,80.16],[-181.73,13.464,68.8],[-181.71,13.444,68.81],
 [-180.77,18.374,80.66],[-175.93,13.734,83.46],[-175.4,14.604,82.11],
 [-174.79,13.354,80.54]]
const PARTS=["metal650_498","render650_498","wall650_499","render650_499",
 "rooms650_499","oak650_499","lime650_499","wall650_498","oak650_498",
 "rooms650_498","lime650_498","metal650_499","roof650_3"]
const COUNTS=[812,7469,9,12028,116,3200,1091,1,1924,52,733,942,1258]
var sections=[]

func cut_face(a,b,c):
 var v=(a+b+c)/3.
 if v.x< -193. or v.x> -171. or v.z<62. or v.z>95.:return false
 if v.y>13. and Vector2(v.x+176.82,v.z-81.49).length_squared()<12.5316:return true
 for section in sections:
  var p=section[0]*v
  if p.x<section[1] or p.x>section[2]:continue
  if p.z>=(-2.62 if v.y>13.28 else -.005) and p.z<2.8:return true
 return false

func build(city):
 d=city
 rng.seed=13044
 m.group="Krakowska_13_E4BE"
 grades[m.group]=-5.5
 for n in 4:
  plane(EDGE[n],EDGE[n+1])
  sections.append([f.affine_inverse(),-.004 if n==0 else -.24,L+(.004 if n==3 else .24)])
 f=Transform3D.IDENTITY
 if not move_roof("E4BE",ROOF,33,"443e40",Vector2(.59,.86)):return false
 if not replace_tile("tower",PARTS,COUNTS,false):return false
 if not d.entrance_points.has("E4BE"):d.entrance_points["E4BE"]=[]
 for n in 4:
  plane(EDGE[n],EDGE[n+1])
  stores(n)
  if n!=1:upper(n)
  else:turret()
  if n>0:joint(n)
 roof_line()
 install_fronts()
 return true

const PALE13=Color("dfc7c3")
const ROSE13=Color("bf8581")
const GLAZE=Color("f0eeea")
const CREAM13=Color("e9ded8")
const ROCK13=Color("864d39")
const MAROON=Color("7d4037")
const ZINC13=Color("433c3c")
const LIGHT13=Color("ffe5ab")
const AQUA=Color("007979")
const LEAF=Color("43644b")
const BASE13=[
 [[1.95,2.44,-3.891,-.254],[5.342,2.552,-5.431,-.184],[9.447,1.144,-5.368,-.233],[13.15,2.28,-3.79,-.261],[16.65,2.24,-3.79,-.246]],
 [[1.46,1.486,-5.113,-.165]],
 [[2.454,2.67,-3.797,-.226],[7.023,3.126,-3.797,-.251],[11.578,2.561,-3.797,-.257]],
 [[2.7,1.421,-3.811,-.462],[5.602,1.436,-3.811,-.475]]]
const DOORS=[[0,4.6,-5.431,-.184,1.061,-3.25],[0,9.447,-5.368,-.233,1.144,-2.131],[1,1.643,-5.113,-.165,1.084,-2.016]]
const LIGHTS13=[[1.344,3.634,2.822],[5.432,7.79,6.874],[9.493,11.704,10.824]]
const AXES13=[[1.95,5.35,9.30,13.15,16.65],[],[2.58,6.92,11.33],[2.7,5.60]]

func store_wall(a,b,h,t):
 if b-a<.0005 or t<=h:return
 var u=(a+b)*.5
 box(u,(h+t)*.5,-.211,b-a,t-h,.496,ROSE13)
 frontage_solid(u,h,t,.063,b-a,.428)
 var hi=minf(t,-3.587)
 if hi<=h:return
 var count=maxi(1,roundi((b-a)/.86))
 var y=hi
 while y>h+.025:
  var low=maxf(h,y-.394)
  for j in count:
   box(a+(j+.5)*(b-a)/count,(low+y)*.5,.052,(b-a)/count-.012,y-low-.012,.079,ROCK13.lightened(rng.randf_range(.0,.104)))
  y=low
 if hi>=-3.588:box(u,-3.548,.085,b-a,.085,.133,MAROON)

func stores(n):
 var cursor=0.
 var i=0
 for slot in BASE13[n]:
  var x=slot[0]
  var w=slot[1]
  var h=slot[2]
  var z=slot[3]
  var a=x-w*.5
  var b=x+w*.5
  var top=-.656
  store_wall(cursor,a,-7.641,.42)
  store_wall(a,b,-7.641,h-.02)
  store_wall(a,b,top,.42)
  var door=(i-1 if n==0 and i in [1,2] else (2 if n==1 else -1))
  var lip=.189 if door>=0 else .127
  var front=z+.042
  box(x,h-.084,(lip+z-.072)*.5,w+.08,.168,lip-z+.072,ROCK if door>=0 else MAROON,6)
  frontage_solid(x,h-.168,h,lip,w+.08,lip-z+.072)
  for sign_x in S:box(x+sign_x*(w*.5-.023),(h+top)*.5,(z+.045)*.5,.047,top-h,.045-z,ROSE13.darkened(.21))
  box(x,top-.026,(z+.045)*.5,w,.052,.045-z,ROSE13.darkened(.23))
  if door>=0:
   var entry=DOORS[door]
   var tag=["_Sajbazar","_hall",""][door]
   frontage_solid(x,h,top,z,w,.135,"MOS_Entry_E4BE"+tag)
   d.entrance_points["E4BE"].append([pt(entry[1],(h+entry[5])*.5,z),f.basis.z,f.basis.x,entry[5]-h])
  else:
   frontage_solid(x,h,top,z,w,.165)
   basement(x,w,h)
  for side in S:
   box(x+side*(w*.5-.066),(h+top)*.5,front,.079,top-h,.109,GLAZE)
   box(x,(h+top)*.5+side*((top-h)*.5-.062),front,w-.065,.094,.118,GLAZE)
  var transom=-1.724 if n==0 and i==0 else (-2.016 if door==2 else -1.73)
  if door==0:transom=-3.25
  if door==1:transom=-2.131
  box(x,transom,front,w-.06,.083,.122,GLAZE)
  if door>=0:
   var post=(5.151 if door==0 else (1.052 if door==2 else 9.102))
   var t=top if door==0 else transom
   box(post,(t+h)*.5,front,.082,t-h,.116,GLAZE)
   var handle=post+(-.169 if door==0 else .162)
   box(handle,h+1.07,front+.115,.037,.454,.051,SLATE,2)
   for side in S:box(handle,h+1.07+side*.189,front+.064,.035,.043,.132,SLATE,2)
   if door==0:
    box(4.62,h+.078,front,1.07,.095,.105,GLAZE)
    box(4.62,-3.363,front,1.07,.057,.089,GLAZE)
  elif n==2 or i==0 and n==0:
   for side in S:box(x+side*w*.295,(h+top)*.5,front,.067,top-h,.105,GLAZE)
  else:box(x,(h+top)*.5,front,.065,top-h,.101,GLAZE)
  if n==0 and i<2:display13(x,h,z,w,i)
  elif door>=0:
   box(x,(h+top)*.5,z-.065,w,top-h,.086,CHARCOAL13)
   d.box(pt(x,(h+top)*.5,z-.018),Vector3(w-.117,top-h-.119,.025),d.panes[0],f.basis.get_euler().y)
   if door==1:intercom(x,front)
   else:
    box(x,-1.23,z+.009,w-.194,.162,.024,Color("b9bbae"))
    box(x+.188,-3.767,z+.005,.311,.201,.015,BASE13_PAPER)
    for j in 3:box(x+.188,-3.728-.035*j,z+.017,.192,.013,.008,IRON,2)
  else:
   box(x,(h+top)*.5,z-.324,w,top-h,.107,CHARCOAL13)
   d.box(pt(x,(h+top)*.5,z-.037),Vector3(w-.074,top-h-.092,.026),d.panes[0],f.basis.get_euler().y)
   if n==2:
    box(x,h+.69,z-.011,w-.124,1.37,.024,Color("be9c69") if i!=1 else Color("968364"))
    for j in 3:box(x+(j-1)*w*.327,h+.69,z+.004,.014,1.358,.014,Color("937750"))
   if n!=0 or i>2:
    box(x,-.211,.045,w,.453,.039,ROSE13.darkened(.12))
    box(x,-.229,.062,w-.066,.404,.027,ROSE13)
  cursor=b
  i+=1
 store_wall(cursor,L,-7.641,.42)
 for band in [[.188,.204,.188],[.321,.083,.276],[.396,.065,.285]]:
  box(L*.5,band[0],.067,L,band[1],band[2],MAROON if band[0]>.39 else CREAM13)
 if n==0:
  box(3.819,-.154,.154,6.057,.922,.181,Color("96714b"))
  box(3.819,-.154,.254,5.996,.843,.054,AQUA)
  for k in 58:box(.899+k*.102,-.154,.283,.019,.814,.015,Color("005453"))
  shop_script()
  box(18.025,-.881,.097,.122,.139,.162,ZINC13,2)
  box(.008,-.559,.136,.062,10.052,.417,CREAM13)
  frontage_solid(.008,-5.585,4.467,.342,.062,.395)
  box(18.025,-.874,.282,.206,.214,.342,CREAM13,1,.438)
  dot(18.025,-.908,.468,.068,IRON,.058,2)
 if n==1:
  # Narrow missing sector between two independent sidewalk strips.
  var a=pt(L-.001,-5.167,-.002)
  var b=pt(L-.001,-5.157,.368)
  var c=pt(L+.209,-5.175,.162)
  var paver=Color("929294")
  m.layer(6).quad(a,b,c,c,Vector3.UP,paver)
  for edge in [[a,c],[c,b]]:
   var p=edge[0]
   var q=edge[1]
   m.layer(6).quad(p,q,q+Vector3.DOWN*.06,p+Vector3.DOWN*.06,(q-p).cross(Vector3.UP),paver.darkened(.17))
  var body=StaticBody3D.new()
  body.name="sidewalk_E4BE_corner"
  var shape=ConcavePolygonShape3D.new()
  shape.set_faces(PackedVector3Array([a,b,c]))
  shape.backface_collision=true
  var collider=CollisionShape3D.new()
  collider.shape=shape
  body.add_child(collider)
  d.add_child(body)
 if n==3:
  var x=.135
  beam(Vector3(x,-5.433,.128),Vector3(x,13.278,.128),.065,ROCK13,2)
  for j in 9:box(x,-5.06+j*2.186,.134,.153,.045,.171,ZINC13,2)
  beam(Vector3(x,-5.368,.128),Vector3(x,-3.45,.128),.099,ROCK13,2)
  dot(x,-4.984,.228,.068,SHADE13,.048,2)

const CHARCOAL13=Color("383232")
const SHADE13=Color("98766e")
const BASE13_PAPER=Color("d8cbb5")

func basement(x,w,h):
 var y=h-.47
 box(x,y,.111,minf(.856,w*.569),.516,.066,SHADE13)
 box(x,y,.149,.689,.389,.038,CHARCOAL13,2)
 for j in 11:box(x+(j-5)*.064,y,.169,.02,.375,.029,IRON,2)

func intercom(x,z):
 box(x,-2.595,z+.11,1.209,.394,.153,Color("702739"))
 box(x,-1.468,z+.056,1.053,1.405,.122,CHARCOAL13)
 dot(x,-1.472,z+.144,.309,Color("80252c"),.053)
 plaque(x,-1.468,z+.182,"13",.249,GLAZE)
 box(x+.842,-3.358,.134,.426,1.05,.093,Color("a7a5a1"))
 for j in 8:
  for col in 2:
   box(x+.748+col*.197,-2.937-j*.119,.193,.153,.085,.037,BASE13_PAPER)
   dot(x+.779+col*.197,-2.937-j*.119,.223,.022,ZINC13,.012,2)
 box(x-.728,-3.672,.133,.119,.388,.092,SLATE,2)

func shop_script():
 # Tube lettering on the teal fascia. Coordinates follow the photographed
 # baseline, descender and loops, in metres relative to the left flourish.
 var script=[
  [[.34,.32],[.41,.45],[.36,.54],[.23,.52],[.081,.392],[.038,.226],[.091,.112],[.197,.02],[.243,-.064],[.203,-.14],[.087,-.172],[.104,-.098],[.393,.079]],
  [[.554,.144],[.498,.159],[.408,.079],[.402,.012],[.455,.005],[.548,.122],[.533,.016],[.586,.027],[.626,.127],[.607,.017],[.644,.011],[.694,.149],[.652,-.339],[.599,-.464],[.529,-.408],[.545,-.261],[.687,.006],[.775,.223],[.803,.517],[.774,.585],[.727,.523],[.72,.354],[.736,.0],[.796,.148],[.848,.147],[.861,.079],[.82,.011],[.778,.002],[.783,.052],[.971,.149]],
  [[1.018,.14],[.978,.156],[.887,.061],[.895,.011],[.948,.02],[1.021,.151],[1.003,.022],[1.064,.037],[1.112,.132],[1.165,.159],[1.21,.145],[1.202,.108],[1.113,.023],[1.183,.018],[1.169,-.079],[1.075,-.21],[1.069,-.143],[1.287,.092]],
  [[1.398,.135],[1.343,.146],[1.263,.08],[1.265,.006],[1.323,.023],[1.397,.144],[1.382,.023],[1.427,.024],[1.48,.142],[1.457,.007],[1.53,.152],[1.602,.124]]]
 for path in script:
  var last
  for p in path:
   var a=Vector3(2.85+p[0]*1.075,-.442+p[1]*1.08,.354)
   if last!=null:beam(last,a,.018,LIGHT13,m.BEAM,6)
   last=a
 dot(3.606,-.202,.354,.023,LIGHT13,.041,m.BEAM)

func display13(x,h,z,w,i):
 var depth=.738 if i==0 else 1.724
 var y0=(h-.66)*.5
 var u=x if i==0 else 5.86
 var length=w-.145 if i==0 else 1.277
 box(x,y0,z-depth,w,-.66-h,.126,Color("d0a469"))
 for edge in S:box(x+edge*(w*.5-.046),y0,z-depth*.5,.091,-.66-h,depth,Color("cd9b72"))
 box(x,h+.014,z-depth*.5,w,.039,depth,Color("b1875f"))
 box(x,-.669,z-depth*.5,w,.042,depth,Color("ebd1af"))
 box(x,y0,z-.024,w-.104,-.798-h,.011,Color(.283,.399,.419,.146),m.GLASS)
 if i==1:
  box(4.62,h+.044,z-.244,1.003,.024,.434,MAROON)
  box(4.717,-3.744,z-1.621,1.075,2.185,.071,Color("f7c687"))
  for j in 4:
   box(4.762,-4.764+j*.368,z-1.55,1.021,.037,.103,WOOD)
   for k in 6:box(4.362+k*.158,-4.663+j*.368,z-1.54,.133,.161,.087,[CREAM13,ROCK13,LEAF][(k+j)%3])
  for j in 2:
   beam(Vector3(4.459+.317*j,-.758,z-1.137),Vector3(4.459+.317*j,-2.631-.19*j,z-1.137),.01,WOOD,2)
   dot(4.459+.317*j,-2.631-.19*j,z-1.137,.063,LIGHT13,.112,m.BEAM)
  box(5.982,-3.519,z-1.604,1.22,3.519,.086,Color("294533"))
  plaque(5.982,-3.432,z-1.536,"Sajbazar",.157,LIGHT13)
 for j in (5 if i==0 else 3):
  var y=h+.177+j*.421
  box(u,y,z-.469,length,.056,.332,WOOD)
  var count=8 if i==0 else 4
  for k in count:
   var a=u+((k+.5)/count-.5)*length
   var height=rng.randf_range(.144,.367)
   box(a,y+.024+height*.5,z-.439,.221,height,.14,[ROCK13,CREAM13,LEAF,LIGHT13,MAROON][(j+k+i)%5])
   box(a,y+.092,z-.359,.11,.08,.019,CREAM13)
 for k in 3:
  var pos=x+(k-1)*.706
  var y=-1.286-.119*((k+i)%2)
  beam(Vector3(pos,-.702,z-.242),Vector3(pos,y,z-.242),.01,ZINC13,2)
  dot(pos,y,z-.225,.186,Color("9d3441"),.137)
  box(pos,y+.098,z-.193,.371,.086,.165,Color("dda6a6"))
  for j in 3:box(pos+(j-1)*.022,y-.282,z-.225,.014,.243,.023,MAROON)
 box(x,-.763,z-.234,w-.147,.064,.148,LIGHT13,m.DIAL_INK)

func window13(x,b,t,crossbar,w,z,count=2):
 var mid=(t+b)*.5
 var h=t-b
 box(x,mid,z-.115,w,h,.086,SHADE13)
 d.box(pt(x,mid,z-.052),Vector3(w-.082,h-.092,.023),d.panes[1 if rng.randf()<.122 else 0],f.basis.get_euler().y)
 for side in S:
  box(x+side*(w*.5-.032),mid,z,.072,h,.111,GLAZE)
  box(x,mid+side*(h*.5-.034),z,w,.071,.103,GLAZE)
  box(x+side*(w*.5+.039),mid,z+.058,.106,h+.117,.219,CREAM13)
 for j in range(1,count):box(x+w*(float(j)/count-.5),mid,z+.012,.073,h,.093,GLAZE)
 box(x,crossbar,z+.021,w,.074,.092,GLAZE)
 box(x,b-.042,z+.095,w+.237,.073,.284,MAROON)
 box(x,t+.037,z+.067,w+.198,.081,.177,CREAM13)
 if count==3:
  for side in S:
   var u=x+side*w*.333
   dot(u,crossbar+.411,z+.015,.104,IRON,.029,2)
   dot(u,crossbar+.411,z+.034,.078,CREAM13,.018)
   for k in 3:box(u,crossbar+.411,z+.05,.152,.014,.023,ZINC13,2,k*PI/3.)

func ornament13(u,z,row,w):
 if row==1:
  box(u,4.088,z+.05,w,.497,.06,CREAM13)
  box(u,4.088,z+.091,w-.085,.423,.047,PALE13)
  for j in 3:box(u,5.193-.138*j,z+.06,w*(.972-.165*j),.212,.139,CREAM13)
  for side in S:box(u+side*w*.27,4.875,z+.134,.144,.146,.039,GLAZE)
 elif row==2:
  for j in 3:box(u,9.318-j*.111,z+.05,w*(1.-.124*j),.126,.111,CREAM13)
  arc(u,11.794,z+.085,w*.445,.195,.026,CREAM13)
 else:
  box(u,.867,z+.043,w,.628,.066,CREAM13)
  box(u,.867,z+.081,w-.075,.501,.036,PALE13)
  for j in 5:box(u+(j-2)*w*.159,.86,z+.106,.29,.027,.02,CREAM13,1,.75)

func panel13(a,b,low,high):
 if b-a>.001 and high>low:box((a+b)*.5,(low+high)*.5,-.211,b-a,high-low,.42,PALE13)

func upper(n):
 var axes=AXES13[n]
 var mid=9.30 if n==0 else 6.92
 var span=4.36 if n==0 else 4.12
 var reach=1.332 if n==0 else 1.152
 # Build reveals around each aperture, including balcony doors.
 for row in 3:
  var y0=[.42,3.825,8.389][row]
  var y1=[3.825,8.389,13.458][row]
  var start=0.
  for u in axes:
   var bay=n!=3 and absf(mid-u)<.012
   var w=1.326 if n==3 else (1.705 if bay and row==2 else 1.412)
   var a=u-w*.5
   var low=8.588 if bay and row==2 else LIGHTS13[row][0]
   var high=LIGHTS13[row][1]
   panel13(start,a,y0,y1)
   if bay and row<2:panel13(a,a+w,y0,y1)
   else:
    panel13(a,a+w,y0,low)
    panel13(a,a+w,high,y1)
   start=a+w
  panel13(start,L,y0,y1)
 for band in [[1.237,.057,.091],[3.804,.068,.142],[4.408,.076,.094],[8.354,.154,.172],[8.481,.053,.204],[12.863,.133,.237],[13.016,.138,.319],[13.197,.248,.412],[13.36,.097,.482],[13.438,.067,.513]]:
  box(L*.5,band[0],band[2]*.49,L,band[1],band[2]+.009,MAROON if band[0] in [8.481,13.438] else CREAM13)
 for i in axes.size():
  var u=axes[i]
  var bay=n!=3 and absf(mid-u)<.012
  if bay:oriel13(u,span,reach)
  for row in 3:
   var light=LIGHTS13[row]
   var w=1.412 if n!=3 else 1.326
   var z=-.063
   var low=light[0]
   if bay:
    if row==2:
     low=8.588
     w=1.705
    else:
     w=1.945
     z=reach+.097
   window13(u,low,light[1],light[2],w,z,3 if bay and row<2 else 2)
   if not bay or row!=2:ornament13(u,maxf(.011,z),row,w+.105)
  if i>0:
   var lamp=(u+axes[i-1])*.5
   box(lamp,1.496,.104,.391,.086,.173,ZINC13,2)
   box(lamp,1.487,.193,.31,.05,.025,GLAZE)
   for side in S:box(lamp+.151*side,1.427,.057,.026,.13,.112,IRON,2)
 if n==3:
  box(6.981,6.931,.059,.095,13.021,.17,MAROON)
 if n==2:
  beam(Vector3(11.13,3.83,.065),Vector3(11.13,3.83,1.02),.031,IRON,2)
  beam(Vector3(11.13,3.83,1.02),Vector3(11.13,3.49,1.02),.033,IRON,2)
  for j in 7:beam(Vector3(11.13,3.52-j*.062,1.02),Vector3(11.13,3.46-j*.062,1.02),.068+.138*sin(j*PI/6.),GLAZE,1,12)
 for x in axes:
  if n==3 and x>4.:continue
  dormer(x)

func oriel13(x,w,z):
 box(x,4.365,z*.462,w-.329,7.912,z*.904,PALE13)
 for side in S:
  var u=x+side*(w*.5-.084)
  for dir in S:
   var length=z*.499-.285
   box(u,4.365,z*.523+dir*(.285+length*.5),.172,7.912,length,PALE13)
  for strip in [[.409,1.344],[3.634,5.432],[7.79,8.321]]:
   box(u,(strip[0]+strip[1])*.5,z*.523,.172,strip[1]-strip[0],.572,PALE13)
 box(x,4.365,z-.029,w,7.912,.075,PALE13)
 for j in 9:
  var r=sqrt(1.-pow(1.-float(j+1)/9.,2))
  box(x,-.311+j*.075,z*.483,w*(.6+.417*r),.079,z*(.376+.635*r),ROSE13)
 for y in [.439,8.392]:
  box(x,y,z*.474,w+.107,.253,z+.439,CREAM13)
  box(x,y+.155,z*.485,w+.219,.07,z+.613,MAROON)
 box(x,4.373,z*1.005,w,.107,.166,CREAM13)
 for side in S:
  var old=f
  f=Transform3D(f.basis*Basis(Vector3.UP,side*PI*.5),pt(x+side*w*.5,0.,z*.523))
  for j in 2:
   var light=LIGHTS13[j]
   window13(0.,light[0],light[1],light[2],.569,-.017,1)
  f=old
 var length=w+.049
 var front=z+.219
 for y in [8.63,9.183,9.483]:
  box(x,y,front,length,.035,.038,ZINC13,2)
  for side in S:box(x+side*length*.5,y,front*.5,.029,.035,front,ZINC13,2)
 for j in 29:box(x+length*(j/28.-.5),9.036,front,.018,.92,.024,ZINC13,2)
 for k in 7:
  var u=x+length*(k-3)/7.
  arc(u,8.913,front+.014,.21,.23,.015,IRON,0.,TAU)
 for side in S:
  for j in 9:box(x+side*length*.5,9.036,front*j/9.,.017,.904,.027,ZINC13,2)
  for j in 3:
   var u=x+side*(1.015+.347*j)
   box(u,8.72,z-.077,.307,.281,.299,CREAM13 if j==1 else MAROON)
   for k in 4:box(u+.076*(k-1.5),8.941,z-.084,.063,.288,.072,LEAF,2,(k-1.5)*.295)

func dormer(x):
 box(x,14.369,-1.269,1.558,1.762,2.211,CREAM13)
 box(x,14.449,-.155,1.197,1.014,.08,ZINC13)
 for j in [-1,0,1]:box(x+j*.584,14.451,-.098,.072,1.041,.101,GLAZE)
 for side in S:box(x,14.447+.482*side,-.101,1.211,.064,.091,GLAZE)
 for j in 18:
  var dx=(j-8.5)*.086
  box(x+dx,15.215+.143*sin((j+.5)*PI/18.),-.714,.086,.361,1.09,CREAM13)
  var a=PI*j/18.
  var b=PI*(j+1)/18.
  var p=Vector3(x+.874*cos(a),15.39+.309*sin(a),-.051)
  var q=Vector3(x+.874*cos(b),15.39+.309*sin(b),-.051)
  var slope=Vector3(0.,.219,-2.36)
  m.layer(1).quad(f*p,f*q,f*(q+slope),f*(p+slope),Vector3.UP,ZINC13)
  beam(p,q,.045,ZINC13,2,6)

func joint(n):
 var x=EDGE[n]
 for band in [[-7.64,-3.645,.135,ROCK13],[-3.645,.314,.11,ROSE13],[.314,.438,.25,MAROON],[.438,12.875,.103,PALE13],[12.875,13.474,.461,CREAM13]]:
  beam(Vector3(0.,band[0],-.033),Vector3(0.,band[1],-.033),band[2],band[3],1,12)
 var solid=d.barrier(Vector3(x.x,-3.504,x.y),Vector3(.171,5.813,.17))
 solid.basis=f.basis

func ring13(c,y0,y1,r0,r1,steps,paint,start=-PI,stop=PI):
 var layer=m.layer(1)
 for i in steps:
  var a=lerpf(start,stop,float(i)/steps)
  var b=lerpf(start,stop,float(i+1)/steps)
  var p=Vector3(sin(a),0.,cos(a))
  var q=Vector3(sin(b),0.,cos(b))
  var u=c+Vector3.UP*y0
  var v=c+Vector3.UP*y1
  layer.quad(f*(u+p*r0),f*(u+q*r0),f*(v+q*r1),f*(v+p*r1),f.basis*(p+q),paint)

func turret():
 const T=Vector3(1.41,0.,-.30)
 box(L*.5,6.937,-.19,L,13.066,.379,PALE13)
 # The two convex courses carry the lower bowl and the upper cornice.
 var y=-.341
 var r=.847
 for row in [[-.252,1.128],[-.114,1.388],[.039,1.578],[.188,1.694],[.287,1.81],[.392,1.83]]:
  ring13(T,y,row[0],r,row[1],32,ROSE13 if row[0]<.287 else CREAM13)
  y=row[0]
  r=row[1]
 ring13(T,-.374,-.341,.01,.847,32,SHADE13)
 ring13(T,.391,.465,1.862,1.862,32,MAROON)
 ring13(T,.458,13.047,1.674,1.674,40,PALE13)
 for band in [[.489,.117,1.806],[1.299,.123,1.732],[3.851,.101,1.755],[4.104,.468,1.711],[4.397,.127,1.754],[8.284,.27,1.73],[8.501,.114,1.777],[11.815,.103,1.778],[12.879,.14,1.79],[13.019,.175,1.882],[13.217,.25,2.035],[13.38,.118,2.168]]:
  var radius=band[2]
  var lo=band[0]-band[1]*.5
  var hi=band[0]+band[1]*.5
  var paint=MAROON if band[0]==8.501 else CREAM13
  ring13(T,lo-.011,lo,1.63,radius,32,paint)
  ring13(T,lo,hi,radius,radius,32,paint)
  ring13(T,hi,hi+.011,radius,1.63,32,paint)
 for j in 17:
  var a=(j-8)*.144
  var u=T+Vector3(sin(a)*1.716,4.104,cos(a)*1.716)
  m.box(f*u,Vector3(.191,.29,.034),PALE13,1,0.,f.basis*Basis(Vector3.UP,a))
 for j in 3:
  var a=(j-1)*.745
  var old=f
  f=Transform3D(f.basis*Basis(Vector3.UP,a),f*(T+Vector3(sin(a)*1.716,0.,cos(a)*1.716)))
  for k in 3:
   var light=LIGHTS13[k]
   var w=1.114 if j==1 else .466
   window13(0.,light[0],light[1],light[2],w,.048,2 if j==1 else 1)
   if k==1:
    for side in S:box(side*.36*w,5.201,.018,w*.231,.271,.13,CREAM13)
   if k==2:box(0.,9.2,.023,w*.763,.39,.122,CREAM13)
  f=old
 # Eight sided sheet-metal base, ogee and lantern.
 y=13.421
 r=1.781
 for stage in [[13.53,1.874],[13.62,1.82],[14.812,1.824],[14.89,1.931],[14.976,1.917],[15.084,1.988],[15.211,1.827],[15.32,1.767],[16.14,1.717],[17.064,1.621],[17.307,1.546],[17.812,1.25],[18.07,1.079],[18.345,.913],[19.498,.823],[19.572,.921],[19.687,.973],[19.886,.872],[20.064,.852],[20.421,.789],[20.762,.637],[21.074,.379],[21.264,.098]]:
  ring13(T,y,stage[0],r,stage[1],8,ZINC13 if stage[1]<1.9 else CHARCOAL13,-PI*.125,PI*1.875)
  y=stage[0]
  r=stage[1]
 for k in 8:
  var angle=k*PI*.25
  var old=f
  f=Transform3D(f.basis*Basis(Vector3.UP,angle),f*T)
  box(0.,14.051,1.693,.857,.571,.054,GLAZE)
  box(0.,14.051,1.73,.713,.394,.035,Color("26343d"),2)
  if k in [0,1,7]:
   box(0.,16.489,1.624,.598,.64,.379,ZINC13)
   box(0.,16.194,1.774,.625,.073,.331,CHARCOAL13,2)
   box(0.,16.478,1.83,.347,.357,.066,CREAM13)
   box(0.,16.478,1.87,.267,.273,.041,SLATE,2)
   for side in S:
    var p=Vector3(0.,17.361,1.973)
    var q=Vector3(side*.417,16.76,1.973)
    var depth=Vector3.FORWARD*.833
    var e=Vector3(0.,16.762,1.957)
    m.layer(1).quad(f*(p+Vector3.FORWARD*.016),f*(q+Vector3.FORWARD*.016),f*e,f*e,f.basis.z,ZINC13)
    beam(p,q,.021,CHARCOAL13,2,6)
    m.layer(1).quad(f*p,f*q,f*(q+depth),f*(p+depth),Vector3.UP,CHARCOAL13)
   box(0.,17.414,1.71,.033,.314,.034,ZINC13,2)
   dot(0.,17.564,1.72,.071,SHADE13,.118)
  if k==0:box(0.,15.08,1.871,.211,.12,.171,GLAZE)
  for y13 in [13.689,14.499,14.662]:
   box(0.,y13,1.685,1.39,.024,.021,CHARCOAL13,2)
  # Staggered diamond laps follow the tapered, octagonal bell.
  for j in 10:
   var y13=15.31+j*.167
   var z13=1.644-.057*(y13-15.31)-.043*maxf(0.,y13-16.14)
   for col in 7:
    var x13=(col-3)*.196+.098*(j%2)
    if absf(x13)>.55 or (k in [0,1,7] and absf(x13)<.387 and j>4):continue
    for side in S:
     var a=Vector3(x13,y13,z13)
     var b=Vector3(x13+side*.098,y13+.167,z13-(.0095 if j<5 else .0167))
     beam(a,b,.0067,CHARCOAL13,2,4)
  f=old
 beam(T+Vector3.UP*21.18,T+Vector3.UP*22.744,.029,ZINC13,2)
 for j in 6:
  var y0=PI*j/6.
  var y1=PI*(j+1)/6.
  ring13(T,21.864-.146*cos(y0),21.864-.146*cos(y1),.146*sin(y0),.146*sin(y1),12,Color("95734b"))
 var p=pt(T.x,22.69,T.z)
 var q=p-Vector3.UP*.309
 var v=q-f.basis.x*.475
 for side in S:m.layer(2).quad(p,q,v,v,f.basis.z*side,ZINC13)

func roof_line():
 for item in [[-190.21,72.10,2.72,.47,.90,.43,18.994],[-185.71,74.59,1.54,.52,.75,.66,19.064],
  [-181.39,79.19,2.86,.51,.86,-.50,18.984],[-184.76,81.03,1.91,.73,.86,-.5,18.914],
  [-188.39,83.23,1.05,.45,.92,-.40,19.044],[-194.889,86.55,2.83,.52,.48,.88,18.914]]:
  var a=Vector2(item[0],item[1])
  plane(a,a+Vector2(item[4],item[5]))
  var w=item[2]
  var b=item[3]
  var y=item[6]
  box(0.,y-1.651,0.,w,3.187,b,Color("945441"))
  box(0.,y-.08,0.,w+.126,.159,b+.135,ZINC13,2)
  var stops=maxi(2,roundi(w/.433))
  for k in stops:
   for side in S:box(((k+.5)/stops-.5)*w,y-.258,side*b*.5,.205,.135,.02,CHARCOAL13,2)
 for item in [[-184.,80.8],[-184.31,80.99],[-184.17,80.97]]:
  m.tube(Vector3(item[0],17.22,item[1]),Vector3(item[0],20.01,item[1]),.081,ZINC13,2,9,true)
 plane(EDGE[3],EDGE[4])
 # Both triangles here rise 0.949–0.951 m per metre towards the ridge.
 var basis=f.basis*Basis(Vector3.RIGHT,atan(.95))
 var center=pt(5.733,14.606,-1.207)
 m.box(center,Vector3(.986,.141,1.185),ZINC13,1,0.,basis)
 m.box(center+basis.y*.079,Vector3(.782,.039,.962),SLATE,2,0.,basis)

 # The two roof ridges differ in height by 25 cm. Cap the shared
 # wall along the measured breaks, including the 1 cm cadastral step.
 var seam=[Vector3(-188.145,15.55,65.66),Vector3(-190.42,18.609,70.31),Vector3(-190.95,17.859,71.40),Vector3(-192.11,17.861,70.84),Vector3(-195.225,13.279,77.19)]
 for j in seam.size()-1:
  var p=seam[j]
  var q=seam[j+1]
  var out=(q-p).cross(Vector3.UP).normalized()
  for side in S:
   var x=p+out*side*.021
   var y=q+out*side*.021
   m.layer(1).quad(x,y,y-Vector3.UP*2.52,x-Vector3.UP*2.52,out*side,SHADE13)
  m.tube(p,q,.064,MAROON,2,8,true)

# The entrance on inspection edge 5 (survey nodes 10–11) is 233 mm behind the cadastral line.
# Check the actual collision planes and both jambs of each opening.
static func hall_profile(space):
 var start=Vector3(EDGE[0].x,0.,EDGE[0].y)
 var axis=Vector3(15.67,0.,-9.48).normalized()
 var out=axis.cross(Vector3.UP)
 var count=0
 for u in [3.78,4.013,4.2,4.6,5.25,5.99,6.51,6.66,7.4,8.802,9.,9.157,9.447,9.89,10.105,10.28]:
  var shop=u>4.066 and u<6.618
  var hall=u>8.875 and u<10.019
  var depth=-.184 if shop else (-.233 if hall else .063)
  for h in [-4.95,-3.93,-2.61]:
   var p=start+axis*u+Vector3.UP*h
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+out*.7,p-out*.7,1))
   if not hit or hit.position.distance_to(p+out*depth)>.002 or hit.normal.dot(out)<.999:return false
   if shop and str(hit.collider.name)!="MOS_Entry_E4BE_Sajbazar":return false
   if hall and str(hit.collider.name)!="MOS_Entry_E4BE_hall":return false
   count+=1
 return count==48

func check_paving(space):
 plane(EDGE[1],EDGE[2])
 var count=0
 for sample in [[.019,.133],[.041,.208],[.022,.302],[.098,.177],[.136,.174],
   [-.022,.171],[-.021,.312],[.074,.34],[.151,.266],[.226,.203],[.238,.131]]:
  var p=pt(L+sample[0],-5.,sample[1])
  var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p,p+Vector3.DOWN*.35,1))
  if not hit or not str(hit.collider.name).begins_with("sidewalk") or hit.position.y< -5.225 or hit.position.y> -5.143 or hit.normal.y<.978 or (count<5 and str(hit.collider.name)!="sidewalk_E4BE_corner"):
   push_error("K13 pavement tip "+str([sample,hit]))
   return false
  count+=1
 return count==11

func check_turns(space,query):
 var turns=0
 for n in 4:
  plane(EDGE[n],EDGE[n+1])
  var v=Vector3(EDGE[n+1].x,0.,EDGE[n+1].y)
  var edge=(EDGE[n+2] if n<3 else Vector2(-204.85,57.75))-EDGE[n+1]
  var finish=Vector3(-edge.y,0.,edge.x).normalized()
  var path=[v+f.basis.z*.939-f.basis.x*1.1]
  for k in 17:path.append(v+f.basis.z.slerp(finish,k/16.)*.939)
  path.append(v+finish*.939+Vector3.UP.cross(finish)*1.1)
  var prev
  for x in path:
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(x,x-Vector3.UP*9.,1))
   if not hit or not str(hit.collider.name).begins_with("sidewalk"):
    push_error("K13 turn pavement "+str([n,x,hit]))
    return false
   if prev!=null:
    for side in S:
     query.transform=Transform3D(Basis.IDENTITY,(prev if side>0. else hit.position)+Vector3.UP*.976)
     query.motion=(hit.position-prev)*side
     if space.intersect_shape(query,1) or space.cast_motion(query)[0]<.999:
      push_error("K13 turn obstruction "+str([n,x,side]))
      return false
     turns+=1
   prev=hit.position
 return turns==144

# Only masonry and trim belong to this mesh. Test both panes of each
# recessed window up to the separate room glass, including balcony doors.
func check_openings():
 var mesh=d.get_node("Krakowska_13_E4BE").mesh
 var wall=mesh.generate_triangle_mesh()
 var count=0
 for n in [0,2,3]:
  plane(EDGE[n],EDGE[n+1])
  for x in AXES13[n]:
   var bay=n!=3 and x in [9.30,6.92]
   for j in 3:
    if bay and j<2:continue
    for side in S:
     var u=x+side*.304
     var y=LIGHTS13[j][0]+.67
     var hit=wall.intersect_segment(pt(u,y,.75),pt(u,y,-.101))
     if hit:
      push_error("K13 blind opening "+str([n,x,j,side,hit]))
      return false
     count+=1
 return count==52

func check13(city):
 d=city
 var space=city.get_world_3d().direct_space_state
 var query=PhysicsShapeQueryParameters3D.new()
 var capsule=CapsuleShape3D.new()
 capsule.radius=.38
 capsule.height=1.76
 query.shape=capsule
 if not check_paving(space) or not hall_profile(space) or not check_turns(space,query) or not check_openings():return false
 print("TW_MOS tower hall 48 turns 144 clear 52 paving 11")
 var rays=0
 var sweeps=0
 var steps=[]
 for n in 4:
  plane(EDGE[n],EDGE[n+1])
  var count=[92,16,68,36][n]
  for i in count:
   var x=L*(i+.5)/count
   var p=pt(x,-3.,.939)
   var floor_hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p,p-Vector3.UP*5.,1))
   if not floor_hit or not str(floor_hit.collider.name).begins_with("sidewalk"):
    push_error("K13 pavement "+str([n,x,floor_hit]))
    return false
   query.transform=Transform3D(Basis.IDENTITY,floor_hit.position+Vector3.UP*.976)
   for side in S:
    query.motion=f.basis.x*side*.203
    if space.intersect_shape(query,1) or space.cast_motion(query)[0]<.999:
     push_error("K13 blocked "+str([n,x,side]))
     return false
    sweeps+=1
   for y in [.49,1.091,1.682,2.911]:
    var a=pt(x,floor_hit.position.y+y,.771)
    var wall=space.intersect_ray(PhysicsRayQueryParameters3D.create(a,a-f.basis.z*1.417,1))
    if not wall or wall.collider.get_parent()!=d:
     push_error("K13 wall "+str([n,x,y,wall]))
     return false
    rays+=1
 for entry in DOORS:
  plane(EDGE[entry[0]],EDGE[entry[0]+1])
  for side in [-.217,0.,.217]:
   var u=entry[1]+side
   var p=pt(u,entry[2]+.46,.324)
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p,p-Vector3.UP*1.,1))
   var v=pt(u,entry[2]+.46,.131)
   var sill=space.intersect_ray(PhysicsRayQueryParameters3D.create(v,v-Vector3.UP*1.,1))
   var back=space.intersect_ray(PhysicsRayQueryParameters3D.create(pt(u,entry[2]+1.1,.64),pt(u,entry[2]+1.1,-.62),1))
   if not hit or not sill or not back:return false
   var step=entry[2]-hit.position.y
   if step<.043 or step>.11 or absf(sill.position.y-entry[2])>.002 or back.position.distance_to(pt(u,entry[2]+1.1,entry[3]))>.002:
    push_error("K13 step "+str([u,step,sill,back]))
    return false
   steps.append(snappedf(step,.001))
 print("TW_MOS tower profile ",rays," ",sweeps," ",JSON.stringify(steps))
 return true
