extends RefCounted

# Wekslarska 4, western return along Stara and rear facing Zakatek Bibi Sary.
# Face 1 is shared with no. 6. Keep the existing parcel and its collision intact.
const A=Vector3(332.98,0.,-84.13)
const B=Vector3(348.4,0.,-88.96)
const C=Vector3(340.5,0.,-115.55)
const D=Vector3(325.13,0.,-112.13)
const E=Vector3(325.07,0.,-111.65)
const F=Vector3(332.21,0.,-84.55)
const UPPER=[1.918,5.044,8.225,11.476,14.555]
const LOWER=[1.774,4.608,7.981,11.574,14.286]
const STARA=[1.964,5.249,8.899,12.285,15.683,19.274]
const REAR=[2.211,4.739,7.912,10.947,14.032]
const CREAM=Color("eae7db")
const BLACK=Color("3e3936")
var d
var base
var axis
var n
var yaw
var span
var side
var shell=preload("res://v660/models.gd").new()
var bays=[]
var doors=[]
var buff
var oak
var white
var metal
var dark
var zinc
var brown
var stone
var ivory
var recess
var gilt
var arch_shapes=[]
func frame(edge,a,b):
 side=edge
 base=a
 axis=a.direction_to(b)
 n=axis.cross(Vector3.UP)
 yaw=atan2(-axis.z,axis.x)
 span=a.distance_to(b)

func at(x,y,z):
 return base+axis*x+Vector3.UP*y+n*z

func level(x,z):
 return preload("res://v660/promenade.gd").floor_sample(d,at(x,0.,z))

func box(x,y,z,w,h,t,mat,roll=0.):
 d.box(at(x,y,z),Vector3(w,h,t),mat,yaw,Color.WHITE,0.,roll)

func bay(k,i,x,y,w,h,entry=false):
 var p=at(x,y,0.)
 bays.append([side,k,i,x,y,w,h,entry])
 if d.measuring:d.survey_bays.append(["DCF5",side,k,i,entry,p.x,p.z,y,w,h])
 if entry:
  doors.append([side,i,p.x,p.z,y,h])
  d.entrance_points["DCF5"].append([p,n,axis,h])
  if d.measuring:d.survey_doors.append(["DCF5",p,n,axis,h,w,side,i])

func lettering(text,x,y,z,size,mat,depth=.038):
 var letters=TextMesh.new()
 letters.font=ThemeDB.fallback_font
 letters.text=text
 letters.depth=depth
 letters.font_size=96
 letters.pixel_size=size/96.
 var node=MeshInstance3D.new()
 node.mesh=letters
 node.material_override=mat
 node.position=at(x,y,z)
 node.rotation.y=yaw
 node.visibility_range_end=56.
 d.add_child(node)


func wall(edge,a,b):
 frame(edge,a,b)
 var extra=.192 if edge in [3,5] else .045
 var top=14.038
 box(span*.5,8.511,.086,span+extra,11.054,.097,ivory)
 var count=ceili(span/.371)
 for j in count:
  var x=(j+.5)*span/count
  var y=level(x,.222)+.207
  box(x,y-.446,.163,span/count+.002,.892,.077,stone)
 for part in [[9.45,.082,.182,.239],[9.557,.126,.213,.312],[9.638,.044,.269,.347],
              [13.601,.283,.177,.211],[13.779,.099,.206,.325],[13.861,.076,.258,.387]]:
  box(span*.5,part[0],part[2],span+extra*3.,part[1],part[3],buff if part[0] in [9.557,13.861] else stone)
 shell.tube(at(-extra,top-.097,.343),at(span+extra,top-.097,.343),.091,BLACK,1,8)

func spout(x):
 var low=level(x,.247)
 var p=at(x,low+.283,.257)
 var above=at(x,9.951,.502)
 var below=at(x,9.147,.502)
 shell.tube(at(x,13.954,.343),at(x,13.485,.386),.084,BLACK,1,9)
 shell.tube(at(x,13.485,.386),above,.084,BLACK,1,9)
 shell.tube(above,below,.084,BLACK,1,9)
 shell.tube(below,p,.084,BLACK,1,9)
 shell.tube(p,at(x,low+.126,.429),.088,BLACK,1,9)
 for j in 5:box(x,low+.793+1.686*j,.32,.201,.053,.454,metal)

func opening(k,i,x,y,w,h):
 bay(k,i,x,y,w,h)
 var front=side==0
 var trim=white if k or not front else dark
 var t=y+.5*h
 var b=t-h
 box(x,y,.173,w+.168,h+.162,.107,recess)
 box(x,y,.232,w-.091,h-.068,.051,d.panes[(side+k+i)%3])
 for dir in [-1,1]:
  box(x+dir*(w*.5-.045),y,.292,.088,h+.027,.133,trim)
  box(x,y+dir*(h*.5-.043),.294,w,.084,.132,trim)
  box(x+dir*(w*.5+.054),y,.218,.107,h+.167,.183,buff)
  if front and k:
   box(x+dir*(w*.5+.124),y+.056,.259,.113,h+.278,.221,stone)
   box(x+dir*(w*.5+.174),y+.054,.359,.032,h+.271,.086,buff)
   box(x+dir*(w*.5+.209),y+.054,.267,.038,h+.292,.193,buff)
 box(x,y+.168*h,.294,w,.122,.129,trim)
 if k or not front:box(x,y-.151*h,.297,.083,h*.664,.122,trim)
 box(x,t+.064,.196,w+.239,.127,.148,buff)
 box(x,b-.055,.211,w+.364,.121,.277,buff)
 if k or not front:box(x,b+.002,.331,w+.405,.041,.203,metal)
 if front and k:
  for v in [[.107,.181,.393,.233,.22],[.223,.074,.505,.268,.314],[.287,.058,.614,.306,.384],
            [.346,.066,.757,.338,.444]]:
   box(x,t+v[0],v[3],w+v[2],v[1],v[4],stone if v[0] in [.107,.287] else buff)
  box(x,b-.16,.254,w+.45,.104,.284,stone)
  box(x,b-.236,.243,w+.367,.051,.211,buff)

func arch_pt(x,y,r,z,t):
 return at(x+r*cos(t),y+r*sin(t),z)

func arch(x,spring,r,z,color,inner,thick):
 var mesh=shell.layer(1)
 for j in 26:
  var a=PI*j/26.
  var b=PI*(j+1)/26.
  var u=arch_pt(x,spring,r,z,a)
  var v=arch_pt(x,spring,r,z,b)
  if inner==0.:
   var hub=at(x,spring,z)
   mesh.quad(hub,u,v,hub,n,color)
  else:
   mesh.quad(arch_pt(x,spring,inner,z,a),u,v,arch_pt(x,spring,inner,z,b),n,color)
  if thick>0.:
   mesh.quad(u,v,v-n*thick,u-n*thick,(u+v)*.5-at(x,spring,z),color)

# Mirror the documented diagonal planks of the left door.
# Clip both ends at the threshold and at the inner semicircle.
func diagonal_gate(x,low,spring,r,z):
 var mesh=shell.layer(1)
 for sign_x in [-1,1]:
  for j in range(-6,21):
   var start=low+.176*j
   var paint=Color("373130") if j%2 else Color("423b38")
   for k in 20:
    var pts=[]
    for u in [k,k+1]:
     var dx=(r-.076)*u/20.
     var limit=spring+sqrt(maxf(0.,pow(r-.076,2.)-dx*dx))
     for offset in [0.,.161]:
      var y=clampf(start+dx*.746+offset,low+.031,limit)
      pts.append(at(x+sign_x*dx,y,z))
    if pts[0]!=pts[1] or pts[2]!=pts[3]:
     mesh.quad(pts[0],pts[2],pts[3],pts[1],n,paint)
 arch(x,spring,r-.022,z+.023,Color("282422"),r-.099,.045)

func threshold(x,w,low):
 var high=low
 for dx in [-w*.55,w*.55]:
  for dz in [.012,.497]:high=maxf(high,level(x+dx,dz))
 box(x,high-.09,.251,w+.109,.214,.494,stone)

func portal(i,x,w,top):
 var r=w*.5
 var low=level(x,.229)
 var spring=top-r
 var h=spring-low
 var y=low+h*.5
 var gate=i==2
 var surround=i==3
 var glazed=i==1
 var wood=Color("554033")
 bay(0,i,x,(low+top)*.5,w,top-low,true)
 arch_shapes.append([i,x,r,spring,top])
 if surround:
  box(x,7.393,.119,2.351,3.988,.038,stone)
  for dir in [-1,1]:
   for k in 6:
    box(x+dir*.988,5.785+.574*k,.347,.371,.567,.168,stone if k%2 else zinc)
  for j in 5:box(x+(j-2)*.469,9.117,.347,.463,.514,.166,stone if j%2 else zinc)
 var depth=.172 if surround else .109
 var lip=.116 if gate else .093
 box(x,y,depth-.017,w+.024,h,.149,recess)
 arch(x,spring,r+.012,depth+.059,Color("282524"),0.,.11)
 arch(x,spring,r,depth+.074,wood,0.,.022)
 arch(x,spring,r+lip,depth+.143,Color("afa89a") if surround else CREAM,r+.016,.112)
 for dir in [-1,1]:
  box(x+dir*(r+lip*.5),y,depth+.082,lip+.009,h,.12,buff if surround else ivory)
  box(x+dir*(r-.047),y,depth+.064,.096,h,.104,dark if gate else brown)
 if glazed:
  arch(x,spring,r-.066,depth+.093,Color("ede8db"),0.,.019)
  arch(x,spring,r,depth+.123,Color("413934"),r-.074,.056)
  box(x,y,depth+.074,w-.153,h-.039,.041,d.panes[0])
  for dir in [-1,1]:box(x+dir*(r-.048),y,depth+.095,.091,h,.108,dark)
  box(x,low+.137,depth+.102,w-.094,.277,.076,dark)
  box(x+.083,y,depth+.107,.084,h,.113,dark)
  box(x+.178,low+1.116,depth+.162,.041,.392,.062,metal)
  box(x-.311,low+1.37,depth+.114,.297,.326,.032,buff)
  for j in 3:box(x-.315,low+1.463-j*.076,depth+.133,.223-j*.017,.028,.021,brown)
  threshold(x,w,low)
 else:
  var planks=16 if gate else 10
  box(x,y,depth+.049,w-.112,h,.042,dark if gate else oak)
  for k in planks:
   var dx=w*((k+.5)/planks-.5)
   var crown=sqrt(maxf(0.,r*r-pow(absf(dx)+.49*w/planks,2.)))
   box(x+dx,y+crown*.5,depth+.086,w/planks-.009,h+crown,.049,dark if gate else (brown if k%3 else oak))
  if gate:diagonal_gate(x,low,spring,r,depth+.114)
  box(x,y+.5*r-.027,depth+.123,.081,h+r-.054,.062,metal if gate else oak)
  for dir in [-1,1]:
   for dy in [.246,h-.176]:
    box(x+dir*r*.74,low+dy,depth+.134,r*.492,.075,.062,metal)
    for k in 3:
     var p=at(x+dir*r*(.584+.148*k),low+dy,depth+.163)
     shell.tube(p,p+n*.024,.022,BLACK,1,6)
  box(x+.163,low+1.096,depth+.156,.093,.316,.122,metal)
  box(x+.211,low+1.139,depth+.243,.236,.045,.072,gilt)
  threshold(x,w,low)
 if glazed:
  box(x,spring,depth+.131,w,.081,.087,dark)
 elif not gate:
  box(x,spring,depth+.135,w,.097,.083,oak)
  for j in range(1,8):
   shell.tube(at(x,spring,depth+.175),arch_pt(x,spring,r,depth+.139,j*PI/8.),.023,BLACK,1,6)
  arch(x,spring,.196,depth+.185,Color("54483b"),0.,.056)


# Street-level masonry stands proud of the recessed doors and shopfronts.
# Follow the curve of each opening down to the actual jamb, including its soffit.
func recessed_front():
 var mesh=shell.layer(1)
 var face=.354
 var back=.119
 var crown=9.493
 var foot=5.164
 var last=0.
 var holes=[[1.774,.589,8.514],[4.608,.7555,8.57],[7.981,1.395,8.996],
            [11.574,.77,8.645],[14.286,.604,8.533]]
 for i in holes.size():
  var x=holes[i][0]
  var r=holes[i][1]
  var top=holes[i][2]
  var spring=top-r
  var left=x-r
  var right=x+r
  var stone_cut=i==3
  var z=.413 if stone_cut else face
  var tint=Color("beb5a7") if stone_cut else CREAM
  var depth=(back+face)*.5
  box((last+left)*.5,(crown+foot)*.5,depth,left-last,crown-foot,face-back,ivory)
  if i==0 or i==4:
   var bottom=6.131
   box(x,(bottom+foot)*.5,depth,r*2.,bottom-foot,face-back,ivory)
   box(x,(top+crown)*.5,depth,r*2.,crown-top,face-back,ivory)
   box(x,bottom-.053,.329,r*2.+.19,.114,.281,stone)
   box(x,bottom+.005,.413,r*2.+.212,.037,.209,metal)
  else:
   var high=8.869 if stone_cut else crown
   for k in 26:
    var a=arch_pt(x,spring,r,z,PI*k/26.)
    var b=arch_pt(x,spring,r,z,PI*(k+1)/26.)
    mesh.quad(a,b,Vector3(b.x,high,b.z),Vector3(a.x,high,a.z),n,tint)
    mesh.quad(a,b,b-n*(z-.157),a-n*(z-.157),at(x,spring,z)-(a+b)*.5,Color("9d978e"))
   if stone_cut:
    for dir in [-1,1]:box(x+dir*(r+.132),(foot+high)*.5,.269,.263,high-foot,.293,stone)
  last=right
 box((last+span)*.5,(crown+foot)*.5,(back+face)*.5,span-last,crown-foot,face-back,ivory)
 box(span*.5,crown,.296,span,.094,.242,stone)
 # Small vent to the left of the central gate.
 box(6.217,5.949,.345,.317,.231,.083,recess)
 for j in 4:box(6.099+.077*j,5.949,.404,.027,.236,.054,metal)

func street():
 wall(0,A,B)
 recessed_front()
 for i in 5:opening(1,i,UPPER[i],11.589,1.291,2.218)
 opening(0,0,LOWER[0],7.311,1.194,2.466)
 portal(1,LOWER[1],1.487,8.558)
 portal(2,LOWER[2],2.766,8.984)
 portal(3,LOWER[3],1.516,8.633)
 opening(0,4,LOWER[4],7.321,1.222,2.485)
 box(10.006,8.338,.379,.449,.454,.163,metal)
 lettering("4",10.006,8.351,.489,.309,white)
 box(10.006,7.452,.371,.226,.399,.218,zinc)
 for j in 4:box(10.006,7.544-.059*j,.49,.116,.024,.044,metal)
 # Short projecting iron bracket retained between the two arches.
 var p=at(5.799,7.991,.352)
 shell.tube(p,p+n*.656,.032,BLACK,1,7)
 shell.tube(p-Vector3.UP*.416,p+n*.588,.026,BLACK,1,7)
 box(5.799,7.784,.371,.083,.526,.108,metal)

# Zakatek Bibi Sary. The photo only covers the two eastern bays.
func bibi_shutter(i,x):
 var low=level(x,.213)+.387
 var high=8.391
 var y=(high+low)*.5
 var h=high-low
 var w=1.194
 bay(0,i,x,y,w,h)
 box(x,y,.117,w+.144,h+.13,.118,recess)
 var red=d.material("934041",.924)
 var faded=d.material("a34845",.941)
 for j in 10:box(x-.533+.1185*j,y,.169,.113,h,.068,red if (i+j)%3 else faded)
 for dir in [-1,1]:
  box(x+dir*.582,y,.189,.083,h,.104,brown)
  box(x,y+dir*(h*.5-.056),.211,w,.102,.063,brown)
 for j in 7:
  var u=x-.531+.177*j
  box(u,y,.259,.021,h+.022,.032,metal)
  for dir in [-1,1]:box(u,y+dir*(h*.5+.012),.209,.025,.025,.139,metal)
 for dy in [-.673,.668]:
  box(x,y+dy,.264,1.224,.032,.045,metal)
  for dir in [-1,1]:box(x+dir*.608,y+dy,.213,.04,.055,.155,metal)
 box(x,low-.042,.218,w+.121,.081,.235,zinc)
 var pos=at(x+.077,high-.126,.218)
 shell.tube(pos-n*.061,pos+n*.052,.042,BLACK,1,6)
 for j in [-1,1]:box(x+j*.087,y,.211,.022,h,.029,oak)

func bibi_wall():
 frame(2,C,D)
 var ochre=d.material("d6a358",.935)
 var umber=d.material("956837",.965)
 var faded=d.material("b68242",.945)
 box(span*.5,8.919,.089,span+.036,10.06,.107,ochre)
 # Recess the shutter leaves and ironwork behind the ochre returns.
 var edge=0.
 var limit=6.548
 for i in 2:
  var x=REAR[i]
  var sill=level(x,.213)+.387
  box((edge+x-.597)*.5,6.928,.202,x-.597-edge,4.657,.195,ochre)
  box(x,(4.6+sill)*.5,.202,1.194,sill-4.6,.195,ochre)
  box(x,8.824,.202,1.194,.866,.195,ochre)
  edge=x+.597
 box((limit+edge)*.5,6.928,.202,limit-edge,4.657,.195,ochre)
 box(limit*.5,9.276,.276,limit,.124,.167,umber)
 # Eroded limewash follows the slope. A continuous irregular edge
 # avoids rectangular patches repeated at a fixed interval.
 var plaster=shell.layer(1)
 var previous=[]
 for j in 137:
  var x=span*j/136.
  var low=level(x,.197)
  var h=low+.23+.069*sin(x*2.636)+.039*sin(x*11.737)+.021*cos(x*21.2)
  var side_z=.307 if x<limit else .151
  var line=[at(x,low-.46,side_z),at(x,h,side_z),
            at(x,minf(low+.366,h+.106+.055*cos(3.43*x)+.036*cos(13.32*x)),side_z)]
  if j>0:
   for k in 2:
    var tint=Color("ad7947") if k==0 else Color("c4945b")
    plaster.quad(previous[k],line[k],line[k+1],previous[k+1],n,tint)
  previous=line
 for j in 3:box(span*.5,9.216+.068*j,.176,span+.072,.064,.125+.029*j,umber if j==0 else faded)
 box(2.518,8.961,.302,.031,.717,.119,metal)
 box(2.518,9.068,.346,.159,.059,.089,metal)
 for j in 28:
  var x=(j+.5)*span/28.
  box(x,13.835,.306,.113,.171,.603,brown)
 box(span*.5,13.948,.342,span+.08,.094,.657,oak)
 var patina=Color("763e39")
 shell.tube(at(-.063,13.976,.618),at(span+.063,13.976,.618),.097,patina,1,9)
 var foot=level(.116,.277)
 shell.tube(at(.116,13.989,.618),at(.116,13.583,.39),.086,patina,1,9)
 shell.tube(at(.116,13.583,.39),at(.116,foot+.216,.39),.086,patina,1,9)
 shell.tube(at(.116,foot+.216,.39),at(.116,foot+.118,.512),.087,patina,1,9)
 for j in 5:box(.116,foot+.721+j*1.674,.306,.207,.043,.366,metal)
 spout(span-.161)

func return_walls():
 bibi_wall()
 for i in 5:
  var x=REAR[i]
  opening(1,i,x,11.419,1.128,2.009)
  if i<2:bibi_shutter(i,x)
  elif i!=2:opening(0,i,x,7.142,1.134,1.921)
  else:
   var low=level(x,.222)
   var h=7.873-low
   var y=low+h*.5
   bay(0,i,x,y,1.353,h,true)
   box(x,y,.172,1.631,h+.253,.159,stone)
   box(x,y,.256,1.38,h,.134,oak)
   for j in 8:box(x-.556+.159*j,y,.337,.147,h-.12,.056,brown)
   for k in [-1,1]:box(x,y+k*.824,.426,1.31,.123,.144,oak)
   box(x+.491,low+1.191,.408,.206,.047,.145,metal)
   threshold(x,1.353,low)
 wall(3,D,E)
 wall(4,E,F)
 # The last part at Stara is blind, with an enamel plate below the gable.
 for i in 6:
  opening(1,i,STARA[i],11.487,1.182,1.989)
  opening(0,i,STARA[i],7.296,1.156,1.825)
 spout(.227)
 spout(span-.316)
 box(span-1.719,8.639,.187,1.421,.483,.142,brown)
 lettering("STARA",span-1.719,8.639,.28,.234,white,.023)
 wall(5,F,A)
 var finish=A+A.direction_to(B).cross(Vector3.UP)*.354
 var start=A+n*.144-axis*.169
 var across=start.direction_to(finish)
 var center=(start+finish)*.5-across.cross(Vector3.UP)*.052
 d.box(center+Vector3.UP*7.338,Vector3(start.distance_to(finish)+.012,4.357,.106),ivory,atan2(-across.z,across.x))

const P=[
 Vector3(341.9598,16.5739,-110.641),
 Vector3(345.4294,16.4439,-98.9402),
 Vector3(347.4893,16.3041,-92.02029),
 Vector3(341.3193,16.414,-112.7907),
 Vector3(325.129,14.084,-112.1305),
 Vector3(340.4989,14.0241,-115.5503),
 Vector3(325.0892,14.364,-111.7704),
 Vector3(328.2797,16.444,-109.9201),
 Vector3(341.4699,16.0441,-112.2706),
 Vector3(340.2998,13.964,-100.1807),
 Vector3(337.8699,13.8941,-108.2706),
 Vector3(345.5094,16.134,-98.7004),
 Vector3(332.2096,14.4541,-84.55009),
 Vector3(348.3999,13.9941,-88.9601),
 Vector3(332.9789,13.9941,-84.13),
 Vector3(346.5389,18.794,-95.2206),
 Vector3(331.4889,16.534,-87.3007),
 Vector3(333.1893,18.8041,-91.07059),
 Vector3(329.9689,16.7041,-93.0701),
 Vector3(334.8798,14.014,-98.4203),
 Vector3(332.8793,13.704,-106.8903),
 Vector3(332.73,16.4741,-94.2503),
 Vector3(340.3496,14.104,-100.0007),
 Vector3(334.9296,14.184,-98.20029),
 Vector3(329.0689,14.1241,-96.47079),
 Vector3(325.0693,14.3241,-111.6504),
 Vector3(332.7997,13.9741,-107.2604),
 Vector3(337.8088,14.054,-108.4907),
 Vector3(325.0894,14.3638,-111.7703),
 Vector3(325.07,14.3239,-111.6506),
 Vector3(325.1291,14.0839,-112.1303)]
const PLAN=[[0,1,2],[3,4,5],[3,6,4],[3,7,6],[8,9,10],[8,11,9],[12,13,14],[12,15,13],[16,15,12],[17,15,16],[18,17,16],[19,7,20],[21,7,19],[11,22,9],[23,21,19],[11,23,22],[21,18,24],[11,21,23],[15,21,11],[15,18,21],[15,17,18],[25,21,24],[6,21,25],[7,21,6],[7,26,20],[27,8,10],[7,27,26],[7,8,27],[7,3,8],[28,29,30]]
func roof():
 var skin=shell.layer(1)
 var up=Vector3.UP*.068
 var tile=Color("a5533e")
 for tri in PLAN:
  var corners=[P[tri[0]]+up,P[tri[1]]+up,P[tri[2]]+up]
  var shade=tile if (corners[0].z+corners[1].z+corners[2].z)/3. > -97. else Color("844636")
  skin.quad(corners[0],corners[1],corners[2],corners[2],Vector3.UP,shade)
  for j in 28:
   var y=13.226+.211*j
   var cuts=[]
   for k in 3:
    var a=corners[k-1]
    var b=corners[k]
    if (a.y<=y)==(b.y<=y):continue
    cuts.append(a.lerp(b,(y-a.y)/(b.y-a.y)))
   if cuts.size()==2 and cuts[0].distance_to(cuts[1])>.014:
    shell.tube(cuts[0],cuts[1],.031,shade.lightened(.103),1,6,false)
 # Gable and reveals around the inner court. Keep the original survey below.
 for pair in [[4,5],[5,3],[3,8],[8,11],[11,15],[15,13],[13,14],[14,12],[12,16],[16,18],
              [18,24],[24,25],[25,6],[6,4],[9,10],[10,27],[27,26],[26,20],[20,19],[19,23],[23,22],[22,9]]:
  var a=P[pair[0]]+up
  var b=P[pair[1]]+up
  var outward=(a-b).cross(Vector3.UP).normalized()
  if pair[0] in [4,5,3,8,11,15,13,14,12,16,18,24,25,6]:
   var offset=outward*.104
   skin.quad(a,b,b+offset,a+offset,Vector3.UP,BLACK)
   a+=offset
   b+=offset
  var low=13.276 if pair[0] in [4,5,3,8,11,15,13,14,12,16,18,24,25,6] else 5.29
  skin.quad(a,b,Vector3(b.x,low,b.z),Vector3(a.x,low,a.z),outward,CREAM)
  shell.tube(a,b,.061,BLACK,1,8)
 for pair in [[17,15],[17,18],[18,21],[21,7],[7,3],[0,2]]:
  shell.tube(P[pair[0]]+up,P[pair[1]]+up,.103,tile,1,8)
 for v in [[334.157,19.394,-91.245],[343.091,19.554,-94.487],[329.459,17.093,-105.086]]:
  var p=Vector3(v[0],v[1],v[2])
  d.box(p-Vector3.UP*1.084,Vector3(.899,2.168,.713),stone,.303)
  d.box(p,Vector3(1.026,.111,.819),dark,.303)
  for j in [-1,1]:
   var u=p+Vector3(.207*j,0.,-.064*j)
   shell.tube(u,u+Vector3.UP*.367,.121,BLACK,1,9)
 var mast=Vector3(334.489,18.212,-90.982)
 shell.tube(mast,mast+Vector3.UP*3.483,.027,BLACK,1,7)
 for j in 6:
  var p=mast+Vector3.UP*(2.44+.181*j)
  var right=Vector3(.483-.032*j,0.,-.162)
  shell.tube(p-right,p+right,.019,BLACK,1,6)

func install(scene):
 d=scene
 d.entrance_points["DCF5"]=[]
 buff=d.material("e3dac6",.941)
 oak=d.material("664132",.867)
 white=d.material("f8f6e9",.968)
 metal=d.material("413d3b",.664,.286)
 dark=d.material("343638",.882)
 zinc=d.material("9f9792",.659,.222)
 brown=d.material("744a3d",.897)
 stone=d.material("c2baaa",.95)
 ivory=d.material("eae8db",.944)
 recess=d.material("292724",.955)
 gilt=d.material("deb974",.56,.228)
 street()
 return_walls()
 roof()
 var model=MeshInstance3D.new()
 model.mesh=shell.bake()["shell"]
 model.name="Wekslarska4"
 model.visibility_range_end=146.
 d.add_child(model)
 if d.measuring:print("TW_W4 ",JSON.stringify([bays,doors,arch_shapes]))

static func probes(space):
 var tracks=[]
 var capsule=CapsuleShape3D.new()
 capsule.radius=.348
 capsule.height=1.77
 var q=PhysicsShapeQueryParameters3D.new()
 q.shape=capsule
 q.collision_mask=1
 var street=A.direction_to(B).cross(Vector3.UP)
 var end=C.direction_to(D).cross(Vector3.UP)
 var west=E.direction_to(F).cross(Vector3.UP)
 var routes=[[C+end*1.384,D+end*1.384,117],
             [D+end*1.384,E+west*1.367,25],
             [E+west*1.367,F+west*1.367,207],
             [F+west*1.367,A+street*1.411,31],
             [A+street*1.411,B+street*1.411,129]]
 for v in [[A,B,LOWER[1]],[A,B,LOWER[2]],[A,B,LOWER[3]],[C,D,REAR[2]]]:
  var along=v[0].direction_to(v[1])
  var front=along.cross(Vector3.UP)
  for offset in [-.283,0.,.283]:
   var p=v[0]+along*(v[2]+offset)
   routes.append([p+front*.423,p+front*1.876,19])
 for route in routes:
  var track=[]
  for j in route[2]:
   var pos=route[0].lerp(route[1],float(j)/(route[2]-1))
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(pos+Vector3.UP*7.452,pos+Vector3.UP*2.7,1))
   if not hit:return false
   q.transform=Transform3D(Basis.IDENTITY,hit.position+Vector3.UP*.931)
   var blockers=space.intersect_shape(q,1)
   if not blockers.is_empty():
    print("W4 obstruction ",pos," ",blockers[0].collider.name)
    return false
   track.append(hit.position.y)
  tracks.append(track)
 print("TW_W4_FOOT ",JSON.stringify(tracks))
 return true
