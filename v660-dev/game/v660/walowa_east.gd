extends RefCounted

# Façades on the measured DABB and DABA outlines, reference photographs F104/105.
# Store fit-outs are indicative. Heights follow the local LoD2 eaves.
var d
var basis
var yaw
var width
var origin
var cream
var ash
var stone
var white
var sage
var peach
var soot
var walnut
var zinc
var red
var roof
var pale
var metal
var clear_glass
var merchandise
var datum
func front(a,b):
 var v=b-a
 width=v.length()
 yaw=atan2(-v.y,v.x)
 basis=Basis(Vector3.UP,yaw)
 origin=Vector3(a.x,datum,a.y)
func pos(x,y,z):
 return origin+basis*Vector3(x,y,z)
func box(x,y,z,w,h,depth,m,tilt=0.):
 d.box(pos(x,y,z),Vector3(w,h,depth),m,yaw,Color.WHITE,0.,tilt)
func band(y,z,h,m,depth):
 box(width*.5,y,z,width+.03,h,depth,m)
func text(x,y,z,word,size):
 var label=Label3D.new()
 label.text=word
 label.modulate=Color("fce3a2")
 label.font_size=72
 label.pixel_size=size/72.
 label.position=pos(x,y,z)
 label.outline_size=0
 label.rotation.y=yaw
 label.visibility_range_end=47.
 d.add_child(label)
func arc(x,y,z,rx,ry,r,depth,m,lo=0.,span=PI,n=17):
 var last=Vector2(x+rx*cos(lo),y+ry*sin(lo))
 for i in range(1,n+1):
  var a=lo+span*i/n
  var pt=Vector2(x+rx*cos(a),y+ry*sin(a))
  var mid=(pt+last)*.5
  box(mid.x,mid.y,z,pt.distance_to(last)+r*.268,r,depth,m,(pt-last).angle())
  last=pt
func window(x,y,z,w,h,frame,lit):
 # Flat spring with segmental transom. Side mouldings stop at the spring.
 var top=y+h*.5
 box(x,y,z,w+.181,h+.154,.134,cream)
 box(x,y,z+.064,w,h,.107,frame)
 box(x,y,z+.139,w-.174,h-.115,.056,d.panes[int(lit)])
 box(x,y-.258,z+.197,.063,h-.613,.061,frame)
 box(x,top-.539,z+.207,w,.086,.073,frame)
 box(x,y-h*.5-.093,z+.106,w+.378,.115,.41,zinc)
 for k in 13:
  var dx=(k-6)*w/13.
  var rise=.245*sqrt(maxf(.0,1.-4.*dx*dx/(w*w)))
  box(x+dx,top+rise*.5-.028,z+.137,w/13.+.002,rise+.047,.058,d.glass)
 arc(x,top,z+.186,w*.5,.239,.088,.086,frame)
 arc(x,top,z+.071,w*.5+.086,.354,.081,.133,cream)
func cartouche(x,y,z,sz):
 for side in [-1,1]:
  arc(x+side*sz*.23,y+.057,z,sz*.227,.158,.057,.082,white,-.784,4.87,10)
  box(x+side*.182*sz,y-.182,z+.021,.431*sz,.092,.101,cream,.631*side)
  box(x+.33*side*sz,y+.181,z,.397*sz,.067,.071,white,.264*side)
 box(x,y,z+.062,.233,.233,.147,cream,.786)
 box(x,y-.383,z,.107,.232,.115,white)
func retail(x,w,z,entry,kind):
 var pt=pos(x,0.,0.)
 var bottom=d.height(pt.x,pt.z)-datum
 var high=3.155-bottom
 var middle=bottom+high*.5
 box(x,middle,z,w+.17,high+.11,.167,cream)
 box(x,middle,z+.098,w,high,.139,walnut)
 box(x,middle+.062,z+.184,w-.176,high-.347,.064,d.panes[int(kind==2)])
 var panels=2 if w<2.1 else 3
 box(x,middle+.074,z+.418,w-.075,high-.375,.012,clear_glass)
 for j in range(1,panels):box(x+w*(float(j)/panels-.5),middle,z+.258,.069,high,.062,walnut)
 box(x,2.411,z+.258,w,.103,.067,walnut)
 box(x,bottom+.206,z+.229,w,.419,.103,walnut if entry else stone)
 if entry:
  for s in [-1,1]:
   box(x+s*.11,bottom+1.246,z+.337,.042,.431,.073,metal)
   box(x+s*.353,bottom+.634,z+.273,.513,.352,.062,walnut)
  box(x,bottom+.029,z+.168,w+.183,.102,.382,stone)
 else:
  if kind in [31,33,35,37]:
   preload("res://v660/walowa_south.gd").display(self,x,bottom,w,z,kind)
   return
  if kind in [34,43,44]:
   # Roller shades in the low wing. Office furniture belongs behind glass.
   var shade=.538 if kind==34 else .278
   if x<4.:shade+=.417
   box(x,2.994-shade*.5,z+.305,w-.198,shade,.043,cream if kind==34 else sage)
   box(x,2.988-shade,z+.315,w-.182,.039,.084,walnut)
   if kind==34:
    if x<8.:
     box(x,bottom+.513,z+.273,w-.228,.159,.079,white)
     for j in range(-2,3):
      box(x+j*.167,bottom+.717,z+.32,.106,.251-.024*j,.071,sage,.144*j)
    return
   box(x,bottom+.862,z+.297,w-.239,.103,.182,walnut)
   for side in [-1,1]:
    box(x+side*w*.333,bottom+.611,z+.269,.076,.431,.11,soot)
   if kind==43:
    var px=x+(.344 if x<3. else -.238)
    box(px,bottom+1.062,z+.273,.088,.303,.065,soot)
    box(px,bottom+1.311,z+.305,.691,.442,.089,soot)
    box(px,bottom+1.315,z+.357,.631,.381,.021,d.panes[0])
    for i in 3:box(x+(i-1)*.142,bottom+.931+i*.028,z+.328,.308,.026,.097,white)
   else:
    for side in [-1,1]:
     var u=x+side*.393
     var drop=.114 if side==1 else 0.
     box(u,2.351+drop,z+.322,.014,.719,.023,soot)
     box(u,1.814+drop,z+.333,.545,.758,.051,white)
     box(u,2.098+drop,z+.37,.476,.106,.035,red)
     for i in 4:box(u,1.941+drop-.096*i,z+.368,.391-i*.046,.021,.029,walnut)
   return
  if kind==30:
   # The second window under the projecting bay, beside the door.
   for i in 2:
    var y=bottom+.657+i*.808
    box(x,y,z+.305,w-.198,.062,.183,walnut)
    for j in [-1,1]:
     var c=pos(x+j*.341,y+.297,z+.317)
     merchandise.tube(c,c+basis.z*.043,.267,Color("f7ead0"),1,24)
     merchandise.ring(c+basis.z*.054,basis.z,.204,.016,Color("315679"),1,24)
     merchandise.tube(c+basis.z*.047,c+basis.z*.058,.085,Color("315679"),1,16)
   return
  if kind==6 or kind==3:
   # Counter display with shallow oak cases, stacked boxes and tins.
   box(x,bottom+.61,z+.283,w-.203,.394,.156,walnut)
   box(x,bottom+.825,z+.289,w-.178,.062,.183,stone)
   for i in 3:
    var px=x+(i-1)*w*.251
    var y=bottom+.876
    for j in (3 if i==1 else 1):
     var tint=[sage,peach,cream][(i+j+kind)%3]
     box(px,y+.112,z+.289,w*.199,.224,.141,tint)
     box(px,y+.212,z+.294,w*.209,.032,.155,walnut)
     box(px,y+.114,z+.364,.096,.073,.011,white)
     box(px,y+.114,z+.373,.056,.021,.013,soot)
     y+=.235
    for j in [-1,0,1]:
     var c=pos(px+j*.109,y,z+.291)
     merchandise.tube(c,c+Vector3.UP*.163,.049,Color("94704d") if j!=0 else Color("7c9485"),2,16)
     merchandise.tube(c+Vector3.UP*.16,c+Vector3.UP*.178,.052,Color("d5bd85"),2,16)
   for j in [-1,1]:
    box(x+j*w*.334,2.24,z+.276,.013,.284,.016,soot)
    box(x+j*w*.334,2.094,z+.278,.271,.098,.141,metal)
    box(x+j*w*.334,2.036,z+.28,.257,.027,.132,d.lit)
   return
  for k in 2:
   var y=bottom+.72+k*.704
   box(x,y,z+.241,w-.181,.061,.14,walnut)
   var count=4+(kind+k)%4
   for j in count:
    var dx=(j+.5-count*.5)*(w-.30)/count
    var rise=.235+.076*((j+kind+k)%3)
    var center=pos(x+dx,y+.035,z+.302)
    var color=[Color("503029"),Color("516549"),Color("c27833"),Color("353935")][(j+kind+k)%4]
    # Bottles with foil tops, paper labels and a turned shoulder.
    var up=Vector3.UP*rise
    merchandise.tube(center,center+up*.687,.061,color,0,12)
    merchandise.tube(center+up*.674,center+up*.788,.043,color,0,12)
    merchandise.tube(center+up*.759,center+up*.987,.021,color,0,12)
    merchandise.tube(center+up*.848,center+up,.026,Color("d8b576"),2,12)
    merchandise.tube(center+up*.165,center+up*.552,.0625,Color("ebcc95") if j%2 else Color("af633d"),1,12)
    box(x+dx,y+.035+rise*.378,z+.368,.064,.043,.012,soot)
    box(x+dx,y-.016,z+.354,.091,.052,.025,white)
  box(x,2.362,z+.265,w-.121,.038,.057,d.lit)

func build(parent):
 prepare_facade(parent)
 hungarian_square()
 gate23()
 number24()
 number30()
 number32()
 preload("res://v660/walowa_south.gd").new().build(self)
 advertising_column()

func prepare_facade(parent):
 d=parent
 clear_glass=ShaderMaterial.new()
 clear_glass.shader=preload("res://v660/shops.gdshader")
 clear_glass.set_shader_parameter("powder",d.a.detail.fields.powder)
 merchandise=preload("res://v660/models.gd").new()
 cream=d.material("eedbc1",.88)
 white=d.material("f5edda",.81)
 ash=d.material("b3c2cb",.92)
 pale=d.material("d7d2ab",.87)
 sage=d.material("b3ad82",.87)
 peach=d.material("d49876",.89)
 stone=d.material("bc9576",.84)
 walnut=d.material("523125",.58)
 zinc=d.material("766e65",.427,.361)
 soot=d.material("3c3934",.64)
 metal=d.material("9f845c",.36,.637)
 red=d.material("84232b",.73)
 roof=d.material("ae5148",.485,.324)

func relief30(x,y,z):
 var base=.966 if z>1. else .193
 box(x,y-.07,(base+z)*.5,.926,.919,z-base+.012,ash)
 cartouche(x,y,z,1.28)
 arc(x,y-.035,z+.051,.354,.323,.064,.109,cream,0.,TAU,21)
 for side in [-1,1]:
  arc(x+side*.405,y+.099,z+.071,.091,.131,.042,.076,white,0.,TAU,12)
  box(x+side*.18,y-.334,z+.103,.353,.054,.089,white,side*.655)
 box(x,y-.519,z+.085,.108,.108,.107,white,.785)

func number30():
 var mint=d.material("a4c7be",.85)
 datum=3.213
 var ends=[[310.97,-241.22],[314.83,-239.71],[314.69,-239.44],[316.93,-238.54],[327.22,-234.37],[327.35,-234.64],[331.38,-233.05]]
 for k in [0,2,3,5]:
  front(Vector2(ends[k][0],ends[k][1]),Vector2(ends[k+1][0],ends[k+1][1]))
  band(1.528,.116,4.42,mint,.153)
  band(7.955,.118,8.514,ash,.163)
  for level in [3.733,7.98,11.771]:
   band(level,.186,.181,cream,.312)
   band(level+.127,.227,.072,white,.398)
  for j in 7:band(.103+.536*j,.197,.025,stone,.022)
  var projecting=k==3
  if projecting:
   box(4.642,7.896,.545,7.211,8.31,.862,ash)
   for y in [3.887,4.032,8.009,11.692,11.89]:
    box(4.642,y,.983,7.27,.147,.289,cream)
   for x in [2.841,6.443]:
    # Deep undercroft. Only two arched openings below the bay.
    retail(x,1.534,.217,x<4.,30)
    if x<4.:register_door("DABB",x,3.155)
    arc(x,2.407,.779,1.769,1.248,.174,.688,cream,0.,PI,31)
    arc(x,2.407,1.135,1.734,1.173,.067,.088,white,0.,PI,31)
    for j in 28:
     var dx=(j-13.5)*3.602/28.
     var spring=2.407+1.248*sqrt(maxf(0.,1.-dx*dx/3.129))
     box(x+dx,(spring+3.853)*.5,.75,.131,3.853-spring,.641,cream)
    relief30(x,7.231,1.084)
    for side in [-1,1]:
     box(x+.851*side,7.564,1.024,1.824,.111,.103,white,-.296*side)
     for floor_i in 2:window(x+side*.711,5.384+3.983*floor_i,1.025,1.115,2.161,walnut,floor_i==1 and side==1)
   for floor_i in 2:window(9.557,5.384+3.983*floor_i,.238,1.16,2.161,walnut,false)
   cartouche(9.557,7.172,.322,.98)
   for pier in [1.04,4.642,8.244]:
    for j in 6:
     box(pier,2.054+j*.112,.682+j*.02,.172+j*.058,.114,.446+.057*j,white if j==3 else cream)
    box(pier,2.286,1.046,.159,.411,.109,white)
   retail(9.625,1.813,.226,false,6)
   crest30()
  else:
   var mid=width*.5
   var bays=1 if k==2 else 2
   for i in bays:
    var x=mid+(i-(bays-1)*.5)*1.489
    for level in 2:window(x,5.384+3.983*level,.247,1.177,2.18,walnut,(i+k+level)%4==0)
   if k==2:cartouche(mid,7.161,.374,1.29)
   else:relief30(mid,7.161,.374)
   if k!=2:
    for side in [-1,1]:
     var edge=mid+side*(mid-.215)
     box(edge,7.938,.241,.422,8.162,.151,ash)
     for i in 16:
      box(edge,4.157+.482*i,.348,.425,.456,.254,white)
      box(edge,4.361+.482*i,.476,.398,.028,.052,cream)
     box(mid+side*1.126,6.874,.286,.413,.088,.106,cream)
     box(mid+side*.526,7.391,.303,1.197,.082,.141,white,-.388*side)
   if k==0:
    oak_gate(mid)
    register_door("DABB",mid,3.071)
   else:retail(mid,width-.641 if k==2 else width-.968,.239,false,k)
   if k==5:
    box(mid,3.352,.434,2.964,.42,.161,soot)
    text(mid,3.363,.525,"YAYOI RAMEN",.187)
   if k==2:box(.077,5.857,.398,.129,12.46,.136,soot)
  band(12.103,.261,.142,zinc,.514)
  copper30(k)

func copper30(k):
 # Standing seams, two rectangular roof lights and raised ridge.
 var sz=3.148
 var angle=-.49
 var centre=pos(width*.5,13.403,-.272)
 d.box(centre,Vector3(width+.018,sz,.147),roof,yaw,Color.WHITE,angle)
 var count=ceili(width/.704)
 for i in count:
  d.box(pos((i+.5)*width/count,13.438,-.188),Vector3(.034,sz,.051),red,yaw,Color.WHITE,angle)
 band(14.788,-1.018,.132,zinc,.244)
 if k in [0,5]:
  var x=width*.5
  box(x,13.036,.116,.935,1.02,.617,red)
  box(x,13.052,.459,.679,.744,.075,d.glass)
  box(x,13.56,.199,1.027,.102,.744,zinc)
  box(x,12.577,.462,.966,.066,.206,stone)
  for side in [-1,1]:box(x+side*.366,13.05,.51,.068,.846,.076,zinc)

func crest30():
 # Double curvature, a stucco cipher on a solid field.
 var prev=Vector2(1.012,12.02)
 for j in range(1,65):
  var dx=(j/64.-.5)*7.26
  var rise=2.247/(1.+pow(absf(dx)/1.467,4.))
  var pt=Vector2(4.642+dx,12.02+rise)
  var c=(prev+pt)*.5
  box(c.x,(c.y+11.884)*.5,.838,.118,c.y-11.884,.387,ash)
  for off in [0.,-.23]:
   box(c.x,c.y+off,1.035,pt.distance_to(prev)+.043,.133 if off==0. else .067,.262 if off==0. else .121,cream if off==0. else white,(pt-prev).angle())
  prev=pt
 arc(4.642,13.154,1.081,.493,.589,.112,.156,cream,0.,PI,21)
 cartouche(4.642,13.092,1.128,1.62)
 for side in [-1,1]:
  box(4.642+side*.261,12.941,1.142,.092,.772,.103,white)
  box(4.642+side*.13,13.028,1.165,.063,.527,.109,cream,.49*side)

func oak_gate(x):
 var foot=pos(x,0.,0.)
 var b=d.height(foot.x,foot.z)-datum
 var h=3.071-b
 var oak=d.material("38211c",.62)
 box(x,b+h*.5,.277,2.623,h,.207,oak)
 for side in [-1,1]:
  var u=x+side*.581
  box(u,b+h*.5,.405,1.074,h-.21,.104,walnut)
  box(u,2.583,.481,.967,.561,.068,d.glass)
  box(u,2.307,.543,1.108,.109,.111,oak)
  box(u,1.568,.477,.833,1.139,.059,d.panes[0])
  for k in [-1,1]:
   box(u+.449*k,1.569,.522,.068,1.276,.088,oak)
   box(u,1.569+.609*k,.524,.935,.073,.088,oak)
   box(u+.482*k,2.584,.537,.067,.59,.084,oak)
  box(u,b+.48,.489,.824,.557,.069,oak)
  box(u,b+.48,.53,.707,.458,.062,walnut)
  box(x+.134*side,1.138,.613,.046,.342,.085,metal)
  box(x+side*1.287,b+.157,.453,.245,.391,.332,stone)
 box(x,3.413,.42,2.978,.569,.136,red)
 for side in [-1,1]:box(x+side*1.385,3.414,.527,.052,.538,.062,metal)
 text(x,3.432,.522,"RESTAURACJA",.185)

func register_door(lot,x,lintel):
 var pt=pos(x,0.,0.)
 var grade=d.height(pt.x,pt.z)
 var h=datum+lintel-grade
 pt.y=grade+h*.5
 if not d.entrance_points.has(lot):d.entrance_points[lot]=[]
 d.entrance_points[lot].append([pt,basis.z,basis.x,h])

func gate32(x):
 var foot=pos(x,0.,0.)
 var base=d.height(foot.x,foot.z)-datum
 var oak=d.material("39221c",.62)
 var h=3.186-base
 box(x,base+h*.5,.297,1.73,h,.199,oak)
 for side in [-1,1]:
  var u=x+side*.366
  box(u,2.822,.454,.659,.492,.078,d.glass)
  box(u,2.514,.435,.727,.125,.189,walnut)
  box(u,(base+2.493)*.5,.424,.651,2.418-base,.088,walnut)
  box(u,1.682,.475,.454,1.194,.047,oak)
  box(u,1.682,.503,.346,1.043,.021,d.panes[0])
  box(u,base+.522,.474,.453,.668,.05,oak)
  box(u,base+.522,.507,.342,.543,.05,walnut)
  box(x+side*.775,base+h*.5,.451,.114,h,.127,oak)
  box(x+side*.111,1.217,.566,.054,.271,.097,metal)
 box(x,base+.04,.329,1.761,.097,.642,zinc)
 box(x,3.313,.34,.286,.247,.233,white)
 register_door("DABA",x,3.186)

func lamp32(x):
 # The wrought bracket on Kupiecka has a circular stay and a tapered glass lantern.
 box(x,2.803,.478,.068,1.424,.114,soot)
 box(x-.481,3.366,.528,1.121,.064,.117,soot)
 arc(x-.308,3.039,.534,.28,.284,.054,.091,soot,0.,TAU,22)
 box(x-.896,3.261,.542,.061,.266,.078,soot)
 var u=x-.896
 for j in 8:
  var sz=.269+.017*j
  box(u,2.772+j*.046,.521,sz,.048,sz,d.lit)
  for side in [-1,1]:box(u+side*sz*.5,2.772+j*.046,.534+sz*.5,.037,.057,.032,soot)
 box(u,2.717,.529,.303,.066,.296,soot)
 box(u,3.135,.529,.506,.082,.496,soot)
 box(u,3.201,.529,.321,.062,.316,soot)
 box(u,2.639,.529,.077,.136,.076,soot)

func frieze32():
 var count=ceili(width/.721)
 var step=width/count
 band(11.326,.353,.579,cream,.105)
 for i in count:
  var x=(i+.5)*step
  for side in [-1,1]:
   var last=Vector2(x+side*step*.435,11.021)
   for j in range(1,8):
    var t=j/7.
    var pt=Vector2(x+side*step*.435*(1.-t*t),11.021+.462*t)
    var c=pt.lerp(last,.5)
    box(c.x,c.y,.464,pt.distance_to(last)+.021,.067,.157,white,(pt-last).angle())
    last=pt
  box(x-step*.5,11.014,.444,.168,.132,.206,cream)
  box(x-step*.5,10.965,.475,.137,.076,.228,white)

func plinth32(k):
 # Short and long masonry courses with recessed mortar joints.
 for course in 3:
  var count=ceili(width/.393)+course%2
  var step=width/count
  for i in count:
   var u=(i+.5)*step
   if k==0 and absf(u-5.973)<.865+step*.5:continue
   if k==2 and absf(u-width*.5)<1.719+step*.5:continue
   var depth=.393+.006*((3*i+course)%5)
   var shade=Color.WHITE.darkened(.038*((i+3*course)%4))
   d.box(pos(u,.035+course*.221,(depth+.20)*.5),Vector3(step-.016,.206,depth-.20),stone,yaw,shade)

func number32():
 datum=2.633
 var pts=[Vector2(331.55,-233.41),Vector2(342.39,-229.09),Vector2(342.23,-228.67),Vector2(348.07,-226.3),Vector2(348.75,-227.04),Vector2(349.95,-234.77),Vector2(349.67,-234.82),Vector2(352.63,-253.07)]
 for k in range(7):
  front(pts[k],pts[k+1])
  var mid=width*.5
  band(1.539,.112,4.489,stone,.188)
  band(7.753,.127,8.231,pale,.178)
  for level in [3.483,4.33,7.199,8.027,11.632]:
   band(level,.222,.102,zinc if level==4.33 else cream,.27)
   band(level+.091,.236,.071,white,.323)
  for j in 3:band(.053+j*.22,.207,.21,peach,.042)
  for i in range(ceili(width/.494)):
   var x=(i+.5)*width/ceili(width/.494)
   box(x,11.251,.239,.159,.537,.177,cream)
   box(x,11.072,.317,.215,.136,.212,white)
   box(x,11.441,.318,.341,.13,.256,cream)
  if width>1.6:frieze32()
  if k in [0,2,3,4]:
   for i in 8:
    band(8.344+.397*i,.248,.041,cream,.074)
   plinth32(k)
   if k in [2,3,4]:
    for j in 4:
     var length=width if k==3 else (1.121 if k==2 else .575)
     var u=width-length*.5 if k==2 else length*.5
     box(u,8.52+j*.786,.276,length,.315,.161,cream)
  if width<1.6:
   band(5.762,.225,2.38,sage,.047)
   continue
  var count=[6,0,2,0,3,0,7][k]
  for j in count:
   var x=(j+.5)*width/count
   if k==2:x=mid+(j-.5)*1.674
   for level in 2:
    window(x,5.699+3.683*level,.247,1.218,2.141,cream,(level*3+k+j)%5==1)
    if level==1:arc(x,10.451,.368,.782,.529,.068,.096,white)
   box(x,7.616,.223,.341,.522,.173,cream,.111)
   for i in 3:box(x+(i-1)*.086,7.596,.327,.044,.289,.106,white,-.074)
   for side in [-1,1]:
    box(x+side*.466,4.041,.307,.163,.388,.166,cream)
    box(x+side*.466,3.911,.374,.207,.085,.136,white)
   if k in [0,2,4]:
    box(x,4.041,.286,.813,.382,.15,cream)
    box(x,4.041,.352,.692,.263,.074,pale)
    box(x,3.842,.364,.641,.057,.127,white)
    for s in [-1,1]:
     box(x+s*.36,3.915,.373,.179,.048,.083,white,s*.871)
   if k>2:
    if j==2 and k==6:retail(x,1.431,.115,true,j)
    else:window(x,1.982,.216,1.115,2.097,walnut,false)
  for side in [-1,1]:
   var x=mid+side*(mid-.372)
   for j in 6:
    var corner=k==2 or (k==4 and side==-1)
    var span=.708 if corner and j%2==0 else .662
    var depth=.293 if corner else .186
    box(x,.858+j*.443,.261,span,.419,depth,cream)
    if corner:box(x,.858+j*.443,.415,span-.075,.352,.045,white)
   if k in [2,4]:
    box(x,6.057,.278,.453,3.71,.123,sage)
    for s in [-1,1]:box(x+.164*s,6.017,.347,.063,3.04,.073,white)
    arc(x,7.515,.356,.169,.241,.052,.079,white)
  if k==0:
   retail(2.312,3.15,.269,false,1)
   gate32(5.973)
   retail(9.143,2.71,.281,false,3)
   box(7.391,2.492,.263,.421,.328,.085,soot)
   text(7.391,2.492,.313,"32",.165)
   for dormer in [2.614,8.85]:
    box(dormer,12.373,.036,.833,1.135,.743,zinc)
    box(dormer,12.363,.421,.595,.788,.105,cream)
    box(dormer,12.374,.489,.432,.623,.059,d.glass)
    box(dormer,12.952,.153,.969,.105,.839,zinc)
   for j in 3:box(2.309+(j-1)*.834,3.307,.347,.713,.411,.113,cream)
  if k==2:
   retail(mid,3.438,.223,true,1)
   register_door("DABA",mid,3.155)
   lamp32(width-.455)
   box(mid,3.453,.711,width+.077,.243,1.414,cream)
   box(mid,3.297,.857,width+.052,.123,1.013,white)
   box(mid,3.484,1.435,2.73,.361,.056,walnut)
   text(mid,3.485,1.479,"OK COFFEE",.224)
   for side in [-1,1]:
    for j in 4:box(mid+side*(mid-.553),3.051+.068*j,.584,.276+.087*j,.088,.514+.176*j,cream)
   box(mid,12.227,-.042,2.28,1.622,.434,soot)
   window(mid,12.286,.249,1.316,1.084,cream,false)
   arc(mid,12.878,.248,1.183,.762,.173,.323,zinc)

func number24():
 datum=5.072
 var brick=ShaderMaterial.new()
 brick.shader=preload("res://v660/masonry.gdshader")
 brick.set_shader_parameter("powder",d.a.detail.fields.powder)
 var points=[Vector2(250.98,-268.42),Vector2(249.94,-252.93),Vector2(251.44,-251.53),Vector2(264.42,-249.51)]
 for i in 3:
  front(points[i],points[i+1])
  var mid=width*.5
  var bays=[5,1,4][i]
  band(1.688,.109,5.221,d.material("d8b979",.87),.165)
  band(9.557,.122,10.614,brick,.165)
  for level in [4.243,5.29,8.35,10.511,14.392,14.791]:
   band(level,.217,.151,stone if level!=4.243 else roof,.208)
  band(.081,.221,.313,stone,.113)
  band(14.947,.256,.108,soot,.475)
  for j in ceili(width/.363):
   box((j+.5)*width/ceili(width/.363),14.427,.294,.171,.221,.208,stone)
  var n=ceili(width/.91)
  for j in n:
   var x=(j+.5)*width/n
   arc(x,13.775,.223,width/n*.5,.442,.089,.147,brick)
   if (j%3==1 and i!=1) or (i==1 and j==1):
    for k in 6:box(x,13.815,.227,.466,.102,.107,soot,k*PI/6.)
    arc(x,13.815,.297,.25,.25,.076,.129,brick,0.,TAU,19)
  for j in bays:
   var x=(j+.5)*width/bays
   if i==1:
    box(x,1.336,.281,1.374,2.733,.251,walnut)
    for s in [-1,1]:
     box(x+s*.311,.881,.418,.542,1.522,.074,soot)
     for y in [.493,1.236]:
      box(x+s*.311,y,.461,.454,.664,.068,walnut)
      box(x+s*.311,y,.513,.333,.554,.044,soot)
     box(x+s*.101,1.177,.594,.043,.359,.081,metal)
    box(x,.024,.386,1.695,.118,.673,stone)
    box(x,2.132,.418,1.061,.723,.062,d.glass)
    for k in 6:box(x+(k-2.5)*.177,2.129,.462,.035,.747,.032,zinc)
    box(x,3.319,.268,.673,.572,.164,soot)
    text(x,3.32,.361,"24",.189)
   else:
    box(x,2.133,.249,1.402,2.492,.166,walnut)
    box(x,2.133,.352,1.258,2.321,.066,d.panes[0])
    box(x,2.873,.391,1.327,.105,.113,walnut)
    box(x,.818,.287,1.558,.144,.498,zinc)
    for k in 9:box(x+(k-4)*.154,2.121,.492,.02,2.456,.029,soot)
    for k in 8:box(x,1.066+k*.304,.492,1.361,.027,.039,soot)
    box(x,4.841,.213,1.438,.792,.064,cream)
   var h=3.276 if i==1 else 2.441
   for k in 2:
    var y=[6.786,11.816][k]-(.395 if i==1 else .0)
    if k==1:window(x,y,.231,1.293,h,white,j%4==2)
    else:
     box(x,y,.219,1.342,h+.113,.126,soot)
     box(x,y,.315,1.227,h-.086,.074,d.panes[int(j==1)])
     box(x,y,.384,.069,h,.064,white)
     box(x,y+.252*h,.382,1.213,.094,.069,white)
     box(x,y+h*.5+.197,.253,1.594,.186,.23,stone)
    if i==1:
     var sill=y-h*.5-.073
     box(x,sill,.467,1.728,.167,.919,zinc)
     for edge in [-1,1]:box(x+.766*edge,sill+.872,.638,.037,.053,.513,soot)
     for a in range(-2,3):
      arc(x+a*.277,sill+.512,.922,.128,.26,.024,.038,soot,0.,TAU,14)
     for y1 in [.178,.865]:
      for segment in 17:
       var a=PI*segment/17.
       var b=PI*(segment+1)/17.
       var u=Vector3(x+.779*cos(a),sill+y1,.74+.421*sin(a))
       var v=Vector3(x+.779*cos(b),sill+y1,.74+.421*sin(b))
       var pt=(u+v)*.5
       d.box(pos(pt.x,pt.y,pt.z),Vector3(u.distance_to(v)+.012,.045,.049),soot,yaw+atan2(u.z-v.z,v.x-u.x))
       if y1<.3:box(pt.x,sill+.523,pt.z,.023,.692,.027,soot)
   if i==2 and j==0:
    box(x+.767,3.836,.912,.054,.074,1.59,soot)
    box(x+.767,3.579,1.579,.052,.517,.049,soot)
    box(x+.767,3.258,1.579,.29,.492,.289,d.lit)
    for dy in [-.291,.291]:box(x+.767,3.258+dy,1.579,.343,.09,.336,soot)

func gate23():
 # Wrought double door, narrow iron bands, 6 oval grilles and a paired diamond base.
 datum=4.82
 front(Vector2(193.18,-232.22),Vector2(179.49,-228.54))
 var x=width*.305
 var step=pos(x,0.,.511)
 origin.y=d.height(step.x,step.z)
 var black=d.material("28262a",.522,.612)
 var iron=d.material("564e4d",.431,.523)
 var backing=d.material("625958",.823)
 var wire=d.material("302e2c",.58,.317)
 box(x,1.546,.184,1.842,3.456,.212,cream)
 box(x,1.587,.319,1.342,3.148,.125,black)
 box(x,.046,.387,1.786,.139,.634,zinc)
 for side in [-1,1]:
  var middle=x+side*.315
  box(middle,1.616,.396,.601,2.978,.059,backing)
  for j in 34:
   box(middle+(j-16.5)*.016,1.904,.431,.0036,2.403,.002,wire)
  for j in 96:
   box(middle,.737+.0245*j,.433,.531,.004,.002,wire)
  box(middle,.414,.43,.582,.564,.052,black)
  for y in [.152,.674,1.902,2.462,3.128]:box(middle,y,.455,.605,.041,.045,iron)
  for k in range(-1,2):
   var u=middle+.136*k
   box(u,1.315,.438,.019,1.131,.031,black)
   arc(u,1.517,.486,.056,.091,.013,.024,iron,0.,TAU,11)
   box(u,2.176,.427,.02,.531,.036,black)
   arc(u,2.256,.465,.045,.112,.014,.026,black,0.,TAU,11)
  for s in [-1,1]:
   box(middle+.264*s,1.636,.469,.036,3.036,.051,iron)
   box(middle+.25*s,1.189,.476,.018,.905,.036,black)
   for t in [-1,1]:
    box(middle+s*.076,.414+t*.076,.486,.219,.013,.034,iron,-s*t*.7854)
   for y in [.82,2.258,2.553,3.026]:box(middle+.256*s,y,.504,.039,.039,.026,zinc,.7854)
  for h in [.768,2.476,2.557]:
   for j in 10:
    var dx=(j+.5)/10.
    box(x+side*dx*.606,h+.121*cos(dx*PI*.86),.484,.072,.026,.067,iron,-side*.424*sin(dx*PI*.86))
 arc(x,2.894,.482,.149,.154,.032,.073,iron,0.,TAU,21)
 for i in 12:
  var a=TAU*i/12.
  box(x+.162*cos(a),2.894+.162*sin(a),.524,.092,.032,.039,zinc,a+.895)
 box(x,2.316,.538,.219,.16,.042,black)
 text(x,2.331,.563,"23",.112)
 text(x,2.272,.565,"UL. WAŁOWA",.023)
 for side in [-1,1]:
  box(x+side*.107,2.319,.565,.006,.154,.009,cream)
  box(x,2.318+side*.077,.565,.218,.007,.008,cream)
 for j in range(10):
  arc(x+.003,1.021+j*.108,.521,.026,.057,.007,.017,zinc,0.,TAU,11)
 box(x-.071,1.284,.572,.026,.34,.079,zinc)
 for side in [-1,1]:
  var cx=x+side*1.531
  var lime=d.material("6ec676",.591)
  box(cx,1.616,.284,1.295,3.308,.178,white)
  box(cx,1.583,.399,1.149,2.807,.075,soot)
  box(cx,1.531,.452,1.109,2.423,.04,lime if side<0 else white)
  box(cx,2.687,.514,1.129,.496,.143,lime if side<0 else soot)
  box(cx,.226,.503,1.118,.117,.107,zinc)
  if side<0:
   for i in 12:
    var theta=TAU*i/12.
    arc(cx+.207*cos(theta),1.752+.206*sin(theta),.516,.064,.123,.023,.021,white,0.,TAU,10)
   box(cx,2.69,.598,.294,.099,.022,white)
   box(cx,2.69,.595,.099,.279,.022,white)
  else:
   # The surviving right panel of the doorway is unlettered in F102.
   # Preserve the vents, service door, latch and electrical cabinet plate.
   for j in 13:
    box(cx-.527+j*.087,2.947,.56,.008,.086,.009,iron,.15*sin(j))
   box(cx-.371,1.784,.539,.118,.145,.013,cream)
   box(cx-.371,1.784,.547,.093,.122,.009,white)
   for j in 4:box(cx-.371,1.755+j*.02,.553,.063,.003,.006,iron)
   box(cx-.311,.348,.555,.244,.092,.017,d.material("dfc256",.81))
   box(cx-.311,.352,.569,.137,.018,.009,soot)
   box(cx-.339,1.054,.497,.104,.164,.062,zinc)
   box(cx-.339,1.082,.538,.066,.081,.027,cream)
  box(cx,1.507,.528,1.097,2.23,.01,clear_glass)

 # Three storeys on the survey frontage above the surviving grille.
 for h in [3.528,3.911,8.483,12.884,13.139]:
  band(h,.186,.143,cream,.382)
 for j in 5:
  var u=width*(j+.5)/5.
  if j not in [0,1,2]:retail(u,2.489,.154,j==4,3)
  for level in 2:
   var y=5.998+level*4.426
   var is_bay=j==2
   window(u,y-(.299 if is_bay else 0.),.211,1.602,3.529 if is_bay else 2.682,walnut,(j+level)%4==2)
   for side in [-1,1]:
    box(u+side*.977,y,.319,.164,3.171,.173,cream)
    box(u+side*.959,y+1.636,.321,.278,.288,.283,white)
   if is_bay:
    d.balcony(pos(u,y-1.998,.218),basis.x,basis.z,yaw,2.88)
    for side in [-1,1]:
     box(u+side*1.142,y-2.207,.697,.171,.312,1.081,stone)
    for k in 10:arc(u+(k-4.5)*.291,y-1.516,1.322,.135,.316,.018,.024,iron,.0,TAU,12)
   else:cartouche(u,y+1.932,.356,.911)
 for k in 39:box((k+.5)*width/39.,12.717,.253,.164,.191,.231,white)
 for j in 4:
  for side in [-1,1]:
   arc(x+.302*side,2.778+.071*j,.491,.311,.117,.023,.042,iron,.0,PI,14)

func low_bands():
 var ivory=d.material("e4b789",.881)
 var plinth=d.material("b2a08c",.82)
 band(1.724,.112,5.206,white,.164)
 band(6.854,.123,5.106,ivory,.176)
 band(.457,.206,1.668,plinth,.134)
 for y in [.477,.882]:band(y,.274,.016,stone,.012)
 var tiles=roundi(width/.462)
 for k in range(1,tiles):box(k*width/tiles,.457,.275,.015,1.66,.012,stone)
 for y in [4.119,4.264,8.845,9.112,9.285]:band(y,.233,.125,white,.289)
 band(9.419,.305,.154,soot,.236)

func low_opening(x,blind=false):
 box(x,6.389,.268,1.512,2.641,.161,cream if blind else white)
 box(x,6.389,.384,1.265,2.467,.088,zinc if blind else d.panes[int(x>12. and x<16.)])
 if blind:
  box(x,6.389,.437,1.168,2.381,.029,d.material("afa796",.94))
 else:
  box(x,6.389,.467,.083,2.496,.077,white)
  box(x,6.962,.467,1.272,.111,.077,white)
  for side in [-1,1]:box(x+side*.594,6.389,.467,.053,2.496,.067,white)
 box(x,4.993,.358,1.743,.151,.449,soot)

func low_drain(x):
 box(x,4.744,.372,.128,9.433,.161,soot)
 for j in 5:box(x,1.058+1.777*j,.392,.179,.077,.198,zinc)

func kupiecka():
 # The corner shop has two display windows on the return and a single
 # door centred on the chamfer. Keep the cadastral wall behind both.
 front(Vector2(359.46,-230.82),Vector2(357.88,-220.5))
 low_bands()
 for x in [3.211,8.176]:
  low_opening(x)
  retail(x,1.436,.224,false,34)
  box(x,8.651,.242,.464,.172,.143,soot)
 low_drain(9.246)
 front(Vector2(357.88,-220.5),Vector2(359.27,-217.91))
 low_bands()
 var x=width*.5
 low_opening(x)
 box(x,8.651,.242,.464,.172,.143,soot)
 var pt=pos(x,0.,0.)
 var grade=d.height(pt.x,pt.z)-datum
 var h=3.155-grade
 var y=grade+h*.5
 box(x,y,.328,1.248,h,.182,walnut)
 box(x,y+.133,.443,1.031,h-.521,.081,d.panes[0])
 box(x,2.481,.519,1.093,.082,.107,walnut)
 box(x-.437,grade+1.123,.573,.071,.452,.084,metal)
 box(x,grade+.036,.272,1.429,.088,.523,stone)
 register_door("DD15",x,3.155)
 box(x,3.647,.349,2.584,.667,.215,red)
 text(x-.29,3.64,.473,"Pasmanteria",.237)
 for side in [-1,1]:
  arc(x+.595,3.647+side*.103,.486,.074,.068,.017,.024,metal,0.,TAU,12)
  box(x+.878,3.647,.481,.471,.041,.027,cream,side*.287)

func hungarian_square():
 # The corner seen behind the square is a single low, stepped street wing.
 # Surveyed eave is 10.5 m, ridge ranges from 11.48 m to 13.13 m in world space.
 datum=1.18
 front(Vector2(359.27,-217.91),Vector2(395.68,-200.38))
 var stain=walnut
 low_bands()
 for x in [1.223,3.856,6.461]:
  retail(x,1.466,.221,false,34)
 for row in [[9.167,1.349,true],[11.281,2.04,false],[14.666,1.402,true],[18.711,4.726,false]]:
  retail(row[0],row[1],.247,row[2],34)
  if row[2]:register_door("DD15",row[0],3.155)
 for row in [[10.413,4.221],[17.511,7.48]]:
  box(row[0],3.542,.372,row[1],.611,.22,peach if row[0]<12. else red)
  box(row[0]-row[1]*.32,3.542,.496,row[1]*.333,.52,.056,white)
 text(11.029,3.54,.51,"UBEZPIECZENIA",.137)
 text(18.427,3.54,.51,"KREDYTY",.191)
 for i in 3:
  var x=18.711+(i-1)*1.577
  box(x,2.127,.613,1.058,1.339,.048,red)
  box(x,2.326,.643,.919,.296,.024,white)
  for j in 3:box(x,1.907-j*.086,.647,.752-j*.119,.035,.017,cream)
 for x in [7.512,22.31]:low_drain(x)
 d.wall_lamp(pos(7.658,3.822,.452),basis.x,basis.z,yaw)
 merchandise.ring(pos(7.658,3.766,.819),basis.x,.174,.022,Color("302927"),2,18)
 # Oblique photograph, December 2019. West to east, the first opening
 # is blocked, followed by two windows, three pairs, then five singles.
 var axes=[1.14,3.93,6.02,8.75,10.69,13.53,15.62,18.12,20.26,24.04,26.51,29.98,34.0,37.8]
 for x in axes:low_opening(x,x==axes[0])
 for x in [1.14,6.02,10.69,15.62,20.26,26.51,34.0,37.8]:
  box(x,8.652,.24,.452,.148,.135,soot)
 for i in range(9,14):
  var entry=i==12
  var x=axes[i]
  var w=1.414 if entry else 1.711
  retail(x,w,.236,entry,34 if i<11 else 44)
  if entry:register_door("DD15",x,3.155)
 box(32.,3.612,.312,6.476,.494,.174,cream)
 for i in 3:arc(32.+(i-1)*.52,3.611,.433,.18,.146,.028,.03,walnut,0.,TAU,16)
 d.wall_lamp(pos(36.117,3.778,.292),basis.x,basis.z,yaw)
 # Roof tiles, vents and sheet-metal water table. Approximate dormers follow
 # the published square photograph. A small pitch change follows the ridge.
 var terracotta=d.roof_material("994331")
 for part in 2:
  var run=22.317 if part==0 else width-22.31
  var x=run*.5+22.31*part
  var slope=.314 if part==0 else .282
  var rise=1.24 if part==0 else 2.78
  var length=rise/sin(slope)
  d.box(pos(x,9.36+rise*.5,.41-cos(slope)*length*.5),Vector3(run,.165,length),terracotta,yaw,Color.WHITE,slope)
  box(x,9.38+rise,.398-cos(slope)*length,run,.234,.279,roof)
 for x in [3.58,12.42,19.86,28.61,35.42]:
  box(x,10.158,-1.91,.714,.692,.698,walnut)
  box(x,10.172,-1.531,.536,.447,.072,d.glass)
  box(x,10.183,-1.47,.049,.46,.046,stain)
  box(x,10.528,-2.262,.998,.108,1.92,zinc)
 for x in [6.931,17.634,26.728,38.867]:
  var y=10.667 if x<22.3 else 11.13
  box(x,y,-3.123,.628,1.852,.694,stone)
  box(x,y+.934,-3.123,.773,.176,.834,soot)
  for j in [-1,1]:box(x+j*.148,y+.698,-2.76,.152,.118,.053,soot)


 kupiecka()

func advertising_column():
 # Free-standing poster drum by the return into Kupiecka. Independent of windows.
 var mesh=preload("res://v660/models.gd")
 var m=merchandise
 var axis=Vector3.UP
 var p=Vector3(350.018,0.,-224.751)
 p.y=preload("res://v660/promenade.gd").floor_sample(d,p)
 var green=Color("2e5b46")
 var bronze=Color("433b36")
 var linen=Color("e2d9bf")
 m.tube(p-axis*.1,p+axis*.233,.577,bronze,2,36)
 m.tube(p+axis*.151,p+axis*2.821,.531,linen,1,36)
 for h in [.269,2.624,2.731,2.812]:
  m.ring(p+axis*h,axis,.558,.034,bronze,2,36)
 var colors=[Color("b34233"),Color("cba035"),Color("276987"),Color("3c4436"),Color("aa3259"),Color("dadaca")]
 for i in 12:
  var frame=Basis(axis,i*TAU/12.)
  for j in 4:
   var y=.589+.586*j
   var center=p+frame*Vector3(0.,y,.544)
   var n=(i*3+j*5)%6
   var ink=colors[(n+3)%6] if n==5 else linen
   m.box(center,Vector3(.279,.537,.015),colors[n],1,0.,frame)
   for k in 6:
    m.box(center+frame*Vector3(-.013,.185-k*.026,.012),Vector3(.191-.025*((i+j+k)%3),.015,.007),ink,1,0.,frame)
   m.tube(center+frame*Vector3(0.,-.072,.011),center+frame*Vector3(0.,-.072,.019),.102,colors[(n+1)%6],1,16)
   m.box(center+frame*Vector3(.034,-.196,.021),Vector3(.171,.025,.008),ink,1,0.,frame)
 var cap=[[2.793,.688],[2.852,.704],[2.889,.658],[2.954,.589],[3.32,.419],[3.443,.275],[3.521,.072],[3.568,.026]]
 for j in range(1,cap.size()):
  var u=cap[j-1]
  var v=cap[j]
  for i in 32:
   var a=Vector3(sin(i*TAU/32.),0.,cos(i*TAU/32.))
   var b=Vector3(sin((i+1)*TAU/32.),0.,cos((i+1)*TAU/32.))
   var low=p+axis*u[0]
   var high=p+axis*v[0]
   m.layer(2).quad(low+a*u[1],low+b*u[1],high+b*v[1],high+a*v[1],a+b+axis,green)
 m.tube(p+axis*3.48,p+axis*3.63,.042,bronze,2,12)
 m.ring(p+axis*3.61,axis,.044,.036,bronze,2,14)
 var node=mesh._add(d,"Kupiecka",m.bake()["shell"],87.)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 d.barrier(p+axis*1.35,Vector3(1.09,2.76,1.09))
