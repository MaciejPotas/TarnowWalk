extends RefCounted

var d
var base:Vector3
var yaw:float
var frame:Basis
var stone
var bronze
var aged
var brick

func build(district,world):
 d=district
 stone=d.material("c2b5a2",.84)
 bronze=d.material("937347",.36,.71)
 aged=d.material("56382b",.73)
 brick=ShaderMaterial.new()
 brick.shader=preload("res://v660/masonry.gdshader")
 brick.set_shader_parameter("powder",d.a.detail.fields.powder)
 for name in ["Cathedral D719","Town Hall D7D1","Museum DD1B","Rynek 06"]:
  var n=world.get_node("Rynek/"+name)
  for i in n.mesh.get_surface_count():
   var mat=n.get_active_material(i)
   if mat and mat.resource_name=="brick60":n.set_surface_override_material(i,brick)
 preload("res://v660/hall.gd").build(self,world)
 preload("res://v660/column.gd").new().build(d)
 foundations()
 entrance()
 church()
 nave()
 town()
func foundations():
 preload("res://v660/motion_foundations.gd").new().build(d)
 for row in JSON.parse_string(FileAccess.get_file_as_string("res://v660/foundations.json")):
  # Rynek 4 has two surveyed meshes. The Rynek mesh begins at the
  # first floor (10.46 m). A609 and its glazed gallery already include
  # the ground-floor facade, vaulted entrances and passage side walls.
  # Adding a second base across this ring would seal both ends of Tertila.
  if row[0]=="Rynek/Rynek 04" and d.get_parent().has_node("approaches/A609 Rynek 4") and d.get_parent().has_node("approaches/Passage vaults piers and glazed gallery"):continue
  var ring=row[1]
  var sill=row[2]
  for i in ring.size():
   var p=Vector3(ring[i-1][0],0,ring[i-1][1])
   var q=Vector3(ring[i][0],0,ring[i][1])
   var length=p.distance_to(q)
   if length<.1:continue
   var low=sill
   for j in range(ceili(length)+1):
    var s=p.lerp(q,float(j)/ceili(length))
    low=minf(low,d.height(s.x,s.z))
   if low>sill-.035:continue
   var orientation=atan2(p.z-q.z,q.x-p.x)
   var m=(p+q)*.5+Vector3.UP*(low+sill-.55)*.5
   var size=Vector3(length+.08,sill-low+.88,.36)
   d.box(m,size,brick,orientation)
   var footing=d.barrier(m,size)
   footing.rotation.y=orientation
   footing.name="Foundation_"+row[0].get_file().replace(" ","_")+"_"+str(i)
   footing.set_meta("address",row[0])
   d.box(m+Vector3.UP*(sill-m.y+.12),Vector3(length+.08,.22,.46),stone,orientation)
func piece(x,y,z,w,h,depth,m,tilt=0.):
 d.box(base+frame*Vector3(x,y,z),Vector3(w,h,depth),m,yaw,Color.WHITE,0,tilt)
func hoop(x,y,z,r,thick,mat,from=0.,span=TAU):
 var count=ceili(span*6.)
 var angle=span/count
 for i in count:
  var t=from+angle*(i+.5)
  piece(x+r*cos(t),y+r*sin(t),z,thick,2.*r*tan(angle*.5)+.011,thick,mat,t)
func entrance():
 yaw=atan2(4.3,11.15)
 frame=Basis(Vector3.UP,yaw)
 base=Vector3(237.3,6.47157,-70.9).lerp(Vector3(248.45,6.47157,-75.2),.46)+Vector3.UP*.798
 var limestone=d.material("c2a077",.748)
 var honey=d.material("d5bb94",.817)
 var umber=d.material("795940",.769)
 for side in [-1,1]:
  for j in 9:
   piece(side*1.14,.79+.302*j,.301,.255,.287,.093,limestone)
  for j in 3:
   piece(side*1.14,3.27+j*.11,.31,.36+.046*j,.08,.28,d.trim)
  for k in 4:
   hoop(side*(.994+k*.096),3.409,.502,.065,.028,bronze)
   piece(side*(.994+k*.092),3.24,.495,.046,.263,.067,stone,.186*side)
  for x in [.12,.76]:
   piece(x*side,1.56,.017,.081,2.77,.079,aged)
  piece(.117*side,1.56,.092,.057,.27,.112,bronze)
  for y in [.49,2.45]:
   piece(side*.69,y,.059,.382,.058,.068,d.metal)
   piece(side*.51,y,.091,.11,.11,.04,bronze,PI*.25)
  for k in range(3):
   piece(side*(1.022+.121*k),1.433,.364,.088,2.865,.107,[honey,umber,limestone][k])
  for k in [0,1]:
   piece(side*1.169,.243+.096*k,.327,.556-.044*k,.108,.424,limestone)
  piece(side*.696,3.962,.413,1.64,.147,.419,limestone,-side*.47)
  piece(side*.734,4.031,.454,1.711,.083,.46,honey,-side*.47)
  piece(side*.684,3.848,.459,1.541,.061,.251,umber,-side*.47)
  if side==1:
   portal_lamp()
   piece(2.161,2.72,.551,.084,.085,1.091,d.metal)
   piece(2.161,2.423,.18,.166,.741,.16,d.metal)
   for j in 5:piece(2.161,2.113+j*.132,.19+j*.153,.07,.195,.184,d.metal)
 for j in range(4):
  piece(0.,3.447+.057*j,.429,2.617+j*.147,.062,.371+.048*j,[limestone,honey,umber,honey][j])
 for j in 19:
  var dx=.138
  var y=.648*(1.-absf(j-9)*dx/1.351)
  piece((j-9)*dx,3.581+y*.5,.34,dx+.003,y,.327,limestone)
 hoop(0,2.56,.269,.934,.141,limestone,0.,PI)
 hoop(0,2.56,.357,.999,.072,honey,0.,PI)
 for j in range(1,12):
  var t=j*PI/12.
  piece(cos(t)*.98,2.56+sin(t)*.98,.401,.163,.019,.019,umber,t)
 for j in 7:
  var t=j*PI/6.
  piece(cos(t)*.44,2.56+sin(t)*.44,.2,.91,.033,.049,d.metal,t)
 piece(0,2.56,.2,1.89,.089,.092,stone)
 piece(0,3.867,.556,.249,.249,.146,honey,PI*.25)
 hoop(0,3.872,.611,.163,.041,bronze)

 # Leliwa. Shallow gilded relief on the portal medallion.
 var gilt=d.material("e8bb64",.42,.51)
 var planks=[d.material("714b31",.82),d.material("67412a",.82)]
 var recess=d.material("695043",.86)
 for i in range(-9,10):
  var y=i*.015
  piece(0.,3.872+y,.644,2.*sqrt(.145*.145-y*y),.0154,.02,recess)
 for i in range(-10,11):
  var x=i*.0114
  var f=x/.12
  var y=.094*f*f
  var height=.043*(1.-f*f)
  piece(x,3.765+y+height*.5,.663,.0118,height,.024,gilt)
 for j in 3:piece(0.,3.91,.667,.038,.129,.026,gilt,PI*j/3.)
 for hand in [-1,1]:
  for j in 6:
   var x=hand*(.246+j*.083)
   var y=3.817+.025*sin(j*1.6)
   piece(x,y,.556,.046,.128-j*.012,.086,honey,.7*hand)
   piece(x,y-.038,.566,.049,.107-j*.009,.091,limestone,-.61*hand)
  for j in 13:
   var x=hand*(.184+.059*j)
   piece(x,1.343,.152,.055,2.33,.038,aged if j%3==0 else planks[j%2])
  for y in [.49,2.45]:
   piece(hand*.656,y,.194,.596,.059,.06,d.metal)
   for i in 5:piece(hand*(.395+.128*i),y,.231,.036,.036,.024,bronze,.785)
  for i in 2:
   piece(hand*.13,1.5+.217*i,.163,.099,.098,.128,bronze,.785)
  piece(hand*.13,1.607,.247,.043,.245,.056,bronze)
  for i in 17:
   var y=.665+i*.145
   piece(hand*1.146,y,.445,.087,.094,.049,honey,.785)
   piece(hand*1.146,y,.473,.033,.036,.018,umber,.785)
 for j in 17:
  var x=(j-8)*.127
  piece(x,3.519,.689,.061,.067,.053,limestone,.785)
  piece(x,3.519,.72,.027,.028,.023,honey,.785)

func portal_lamp():
 var p=base+frame*Vector3(2.161,2.745,1.061)
 # Tapered panes on the wrought iron arm. The light stays local.
 for i in 14:
  var w=.117+i*.015
  piece(2.161,2.794+i*.034,1.061,w,.035,w,d.lit)
 for i in 4:
  var axis=frame*Vector3(1,0,1).rotated(Vector3.UP,i*PI*.5)
  d.box(p+axis*.119+Vector3.UP*.269,Vector3(.028,.505,.027),d.metal,yaw-PI*.25+i*PI*.5,Color.WHITE,0.,-.291)
 for j in 6:
  var w=.421-j*.069
  piece(2.161,3.269+j*.032,1.061,w,.038,w,d.metal)
 piece(2.161,3.493,1.061,.026,.172,.026,d.metal)
 piece(2.161,2.759,1.061,.201,.066,.201,d.metal)
 for i in 3:
  var r=.121-.026*i
  for j in 18:
   var t=j*TAU/18.
   d.box(p-frame.z*(.683-i*.237+r*cos(t))-Vector3.UP*(.189-i*.031+r*sin(t)),Vector3(.037,r*.371,.023),d.metal,yaw,Color.WHITE,-t)
 var light=OmniLight3D.new()
 light.light_color=Color("ffbf7e")
 light.omni_range=7.6
 light.light_energy=2.2
 light.omni_attenuation=1.44
 light.distance_fade_enabled=true
 light.distance_fade_begin=28.
 light.distance_fade_length=22.
 light.position=p+frame.z*.31-Vector3.UP*.44
 d.add_child(light)

func church():
 yaw=atan2(1.1,8.88)
 frame=Basis(Vector3.UP,yaw)
 base=Vector3(138.92,8.049,-125.05).lerp(Vector3(147.8,8.049,-126.15),.48)
 # Masonry return and sandstone approach from the sloping cathedral square.
 for side in [-1,1]:
  piece(3.146*side,3.737,.084,2.127,7.683,.338,brick)
  piece(side*2.821,3.404,.309,1.122,6.943,.413,brick)
  for j in 4:
   piece(side*(2.61+.366*j),.372,.382,.362,.973,.443,stone)
  for j in 7:
   var y=7.65-.638*j
   var x=side*(.4+j*.612)
   piece(x,y-.354,.042,.624,1.524,.608,brick)
   piece(x,y+.447,.082,.727,.092,.74,stone)
   piece(x,y+.634,.125,.17,.354,.217,brick)
   piece(x,y+.844,.112,.13,.099,.149,stone)
  piece(side*2.27,5.896,1.143,.106,2.231,.151,stone)
  lamp(3.386*side,1.115,1.813,.912,7.4)

 for side in [-1,1]:
  piece(2.29*side,-.38,.745,.87,.94,1.22,stone)
 for i in 6:
  var tread=.106-.15*i
  var ledge=1.21+i*.337
  piece(0.,tread-.59,ledge,4.03+i*.098,1.18,.366,stone)
  piece(0.,tread-.031,ledge+.17,4.04+i*.098,.077,.081,d.trim)
  d.barrier(base+frame*Vector3(0.,tread-.59,ledge),Vector3(4.03+i*.098,1.18,.366)).rotation.y=yaw
 for side in [-1,1]:
  for j in 4:
   piece(2.284*side,7.36+j*.36,.6,.54-j*.12,.13,.59-j*.11,stone)
  for j in 12:
   piece(2.28*side,.61+j*.54,1.,.51,.069,.14,stone if j in [0,6,11] else brick)
  piece(side*2.28,.38,.76,.82,.81,1.17,stone)
  for j in 4:
   piece(side*(1.625+.14*j),3.12,.623+j*.13,.229,.24,.315,stone)
   piece(side*(1.625+.14*j),.59,.623+j*.13,.24,.147,.31,stone)
  for y in [.68,1.57,2.52]:
   piece(.998*side,y,.483,.76,.058,.074,d.metal)
   hoop(.73*side,y,.51,.125,.032,d.metal)
  hoop(.163*side,1.46,.557,.093,.027,bronze)
  hoop(.55*side,4.14,.615,.435,.075,stone)
  for k in 3:
   var a=k*TAU/3.+PI*.5
   hoop(.55*side+cos(a)*.186,4.14+sin(a)*.186,.622,.177,.04,stone)
 hoop(0,5.02,.669,.45,.067,stone)
 for i in 6:
  var t=i*PI/3.
  hoop(.261*cos(t),5.02+.261*sin(t),.67,.132,.047,stone)
 shrine()

func shrine():
 # Stepped sandstone courses, termination cross and draped figure.
 # Keep the glazed aperture until the full sculpted tympanum is modelled.
 var planks=[d.material("714b31",.82),d.material("67412a",.82)]
 var recess=d.material("594339",.89)
 var relief=d.material("c4b499",.79)
 for side in [-1,1]:
  for j in 3:
   var x=side*(2.37-.576*j)
   var y=4.05+.894*j
   piece(x,y,1.125,.123,.971,.225,relief)
   piece(x-.274*side,y+.474,1.131,.69,.129,.229,relief)
   for i in 4:
    piece(x-side*(.092+.127*i),y+.355,1.114,.07,.131,.15,stone)
  piece(side*.68,7.004,.963,.246,2.246,.733,brick)
  piece(side*.68,8.173,1.,.352,.158,.863,relief)
  piece(side*.68,8.556,1.,.17,.652,.228,relief)
  for j in 4:piece(side*.68,8.875+.127*j,1.,.258-j*.046,.119,.265-j*.045,relief)
  piece(side*.939,6.514,1.109,.147,1.245,.264,relief)
  piece(side*1.52,6.273,1.013,.248,1.273,.354,brick)
  for j in 5:piece(side*1.52,6.932+.127*j,1.,.352-j*.054,.136,.37-j*.056,relief)
 piece(0.,6.933,.841,1.242,2.315,.895,brick)
 piece(0.,6.882,1.301,1.069,1.674,.071,recess)
 hoop(0.,7.723,1.336,.553,.081,stone,0.,PI)
 for j in 4:piece(0.,5.807+.09*j,1.373,.73+.158*j,.092,.464+.109*j,relief)
 var plinth=base+frame*Vector3(0.,6.116,1.469)
 var scale=.916
 var transform=Transform3D(frame.scaled(Vector3.ONE*scale),plinth-Vector3.UP*(scale*6.301))
 preload("res://v660/column.gd").new().niche(d,transform)
 piece(0.,8.204,.991,1.125,.657,.579,brick)
 piece(0.,8.583,.983,1.343,.124,.662,relief)
 piece(0.,9.144,.997,.213,1.063,.227,relief)
 piece(0.,9.184,.997,.871,.185,.217,relief)
 for i in 3:
  var x=[-.408,0.,.408][i]
  hoop(x,9.718 if i==1 else 9.185,1.,.081,.078,stone)
 lamp(0.,7.23,2.562,1.06,3.985)

func lamp(x,y,z,energy,radius):
 var l=OmniLight3D.new()
 d.add_child(l)
 l.position=base+frame*Vector3(x,y,z)
 l.light_color=Color("ffcc92")
 l.omni_range=radius
 l.omni_attenuation=1.27
 l.light_energy=energy
 l.distance_fade_enabled=true
 l.distance_fade_begin=71.
 l.distance_fade_length=38.

func nave():
 # South wall and upper window band tie to surveyed eaves.
 yaw=.0792
 frame=Basis(Vector3.UP,yaw)
 base=Vector3(146.9,8.049,-131.7)
 for ix in 5:
  var x=5.367*ix
  if ix>0:
   for level in 3:
    var height=2.78
    var width=.66-.078*level
    var depth=.92-.228*level
    piece(x,level*height+height*.5,depth*.5,width,height,depth,brick)
    d.box(base+frame*Vector3(x,(level+1)*height+.061,depth*.5),Vector3(width+.1,.146,depth+.15),stone,yaw,Color.WHITE,.23)
   piece(x,.69,.52,.752,1.42,1.12,brick)
   piece(x,1.47,.56,.817,.139,1.176,stone)
  if ix<4:
   for side in [-1,1]:
    var center=x+2.68+side*.532
    hoop(center,6.936,.174,.391,.046,stone)
    for k in 3:
     var t=k*TAU/3.+PI*.5
     hoop(center+.169*cos(t),6.936+.169*sin(t),.189,.166,.029,stone)
   hoop(x+2.68,7.716,.153,.31,.05,stone)
   piece(x+2.68,2.822,.189,3.126,.169,.38,stone)
 for i in 80:
  piece(.269*i,9.295,.105,.148,.251,.186,brick,PI*.25)
 piece(10.73,9.568,.07,21.64,.148,.382,d.metal)
 piece(10.73,.27,.15,21.56,.68,.39,stone)
 for x in [3.7,14.4,20.78]:
  lamp(x,1.08,1.86,1.41,9.)
 base=Vector3(129.6,8.049,-136.7)
 for j in 6:
  var x=2.04+4.092*j
  lancet(x,13.71,.145,1.48,3.85)
 # Two short openings in the east choir above the lower roof.
 for x in [29.27,34.77]:
  lancet(x,13.69,-.011,1.816,2.284)
  piece(x,13.621,-.021,2.095,.132,.366,stone)
 for j in 3:
  var x=4.4+j*7.72
  piece(x,21.58,-1.53,1.03,1.77,2.08,d.metal)
  lancet(x,21.02,-.44,.628,1.235)
  for side in [-1,1]:
   piece(x+.341*side,22.72,-1.437,1.364,.135,2.31,d.metal,-side*1.013)
  piece(x,23.61,-.58,.054,.98,.054,bronze)
 # Crenellated return between the higher nave and the choir.
 base=Vector3(153.62,8.049,-145.78)
 yaw+=PI*.5
 frame=Basis(Vector3.UP,yaw)
 for i in range(-6,7):
  var top=32.94-1.762*abs(i)
  piece(i*1.105,top-1.96,0,1.115,4.12,.51,brick)
  piece(i*1.105,top+.121,0,1.192,.128,.816,d.metal)
  piece(i*1.105,top+.241,0,1.213,.117,.753,stone)
  piece(i*1.105,top+.576,0,.346,.649,.482,brick)
  piece(i*1.105,top+.936,0,.432,.124,.556,stone)
  piece(i*1.105,top+.989,0,.067,.525,.107,bronze)
  piece(i*1.105,top-1.035,-.299,.32,1.229,.128,d.glass)
  piece(i*1.105,top-.81,.279,.272,1.18,.076,d.glass)
 piece(0,34.34,0,.043,1.625,.062,bronze)
 piece(0,34.73,0,.862,.055,.062,bronze)
 # Distinct belfry stages on the four faces.
 base=Vector3(127.195,8.049,-143.458)
 for k in 4:
  yaw=.08+PI*.5*k
  frame=Basis(Vector3.UP,yaw)
  for side in [-1,1]:
   lancet(side*1.165,25.17,4.64,1.353,4.19)
   for bar in 10:piece(side*1.165,25.434+bar*.264,4.712,1.138,.108,.107,d.metal)
   piece(side*2.99,32.31,4.351,.632,7.04,.559,brick)
   for j in 5:
    piece(side*2.99,36.03+j*.422,4.351,.681-j*.126,.455,.66-j*.116,brick)
  for i in range(-5,6):
   piece(.765*i,38.04,4.6,.358,1.76,.564,brick)
   piece(.765*i,38.91,4.7,.516,.17,.636,stone)
  for y in [24.51,35.81,39.19,40.13]:
   piece(0,y,4.37,9.016,.26,.59,brick)
  # Stone arcading under the belfry and a projecting stringcourse.
  for j in range(-4,5):
   hoop(j*.944,36.792,4.659,.401,.107,brick,0.,PI)
   piece(j*.944,37.31,4.688,.225,.23,.103,stone,PI*.25)
  piece(0.,39.966,4.524,9.321,.314,.622,stone)
  lamp(0.,36.35,7.,2.8,11.)
 crown()

func crown():
 # The clock and gables rise above the projecting gallery. The existing
 # survey contains the tip of the slate spire and a slender metal finial.
 var lead=d.material("323e43",.534,.58)
 var edge=d.material("526367",.473,.572)
 var gold=d.material("dbb660",.303,.81)
 var shadow=d.material("182529",.615)
 for k in 8:
  yaw=.08+PI*.25*k
  frame=Basis(Vector3.UP,yaw)
  piece(0.,47.253,2.653,2.283,6.057,.469,lead)
  piece(0.,47.435,2.924,1.732,4.777,.145,shadow)
  for side in [-1,1]:
   piece(side*.921,47.664,2.981,.182,5.067,.257,edge)
   piece(side*.473,49.045,2.977,1.564,.149,.244,edge,-side*.944)
  for band in [[49.944,3.126,.21],[50.164,3.29,.19],[50.367,3.374,.093]]:
   piece(0.,band[0],band[1],band[1]*.851,band[2],.371,edge)
  for i in range(10):
   piece(0.,50.45+i*.231,3.333-i*.115,2.76-.094*i,.276,.279,lead)
  for j in 5:piece(0.,64.07+j*.197,1.087-j*.043,.947,.079,.162,edge)
  piece(0.,63.942,1.198,.944,.131,.291,gold)
  piece(0.,65.,1.129,.317,.793,.206,edge)
  piece(0.,65.448,1.129,.243,.343,.142,gold,PI*.25)
  if k%2:continue
  # Gabled clock housing with matching corner pinnacles.
  piece(0.,41.893,3.704,5.13,3.938,.811,brick)
  for j in range(-8,9):
   var h=3.331-.382*abs(j)
   piece(.3*j,43.789+h*.5,3.728,.308,h,.824,brick)
   piece(.3*j,43.826+h,3.758,.394,.174,.913,stone)
  for side in [-1,1]:
   var x=3.006*side
   piece(x,42.761,3.264,.808,5.846,.889,brick)
   for y in [40.9,43.611,45.439]:piece(x,y,3.264,1.038,.171,1.052,stone)
   for j in 8:
    piece(x,45.627+.222*j,3.264,.915-.106*j,.261,.915-.106*j,brick)
   piece(x,47.65,3.264,.096,.792,.092,gold)
  piece(0.,42.238,4.145,2.298,2.298,.122,shadow)
  hoop(0,42.238,4.259,1.291,.201,stone)
  hoop(0,42.238,4.275,1.154,.071,gold)
  for i in 12:
   var a=i*PI/6.
   piece(.957*cos(a),42.238+.957*sin(a),4.291,.297,.068,.073,d.trim,a)
  piece(.339,42.6,4.308,1.041,.099,.085,d.trim,.817)
  piece(-.263,42.383,4.318,.784,.133,.066,d.trim,-.511)
  hoop(0,45.084,4.221,.342,.096,stone)
 yaw=.08
 frame=Basis(Vector3.UP,yaw)
 piece(0.,70.791,0.,.144,2.492,.143,gold)
 piece(0.,71.319,0.,1.433,.152,.151,gold)
 for y in [69.78,69.99,70.181]:piece(0.,y,0.,.368,.192,.369,gold,PI*.25)

func lancet(x,y,z,w,h):
 var straight=h-w*.672
 piece(x,y+straight*.5,z,w,straight,.13,d.glass)
 for side in [-1,1]:
  piece(x+w*.5*side,y+straight*.5,z+.07,w*.065,straight,.177,stone)
  piece(x+w*.244*side,y+straight+w*.332,z+.064,w*.839,.096,.18,stone,-.949*side)
 for j in 11:
  piece(x,y+straight+(j+.5)*w*.06,z,w*(1.-j/11.),w*.069,.123,d.glass)
 piece(x,y+straight*.49,z+.079,.048,straight,.061,stone)

func town():
 base=Vector3(228.10,6.47157,-70.61)
 yaw=atan2(9.88,25.39)
 frame=Basis(Vector3.UP,yaw)
 var bay=27.244/8.
 for j in 6:
  var x=bay*(j+.5)
  for side in [-1,1]:
   piece(x+side*1.28,10.14,.136,.136,2.479,.204,brick)
  hoop(x,11.43,.132,1.277,.153,brick,0,PI)
  if j in [0,2,4]:
   hoop(x+bay*.5,11.463,.098,.179,.066,stone)
   piece(x+bay*.5,11.463,.073,.261,.261,.069,d.metal)
  piece(x,11.795,-.207,.424,.424,.037,brick)
  if j%2==0:lamp(x,8.45,2.56,2.,9.)
 for j in 7:
  var x=27.244*j/9.
  for side in [-1,1]:
   if j==0 and side<0:continue
   hoop(x+side*.549,13.69,.22,.189,.067,brick)
   piece(x+side*1.054,13.59,.188,1.101,.086,.211,brick,-side*.27)
  piece(x,13.986,.037,.393,.25,.433,stone)
  if j%2==1:
   piece(x,14.279,.152,.423,.433,.415,stone)
   piece(x,14.134,.233,.313,.273,.418,stone)
   piece(x,14.473,.108,.504,.124,.522,d.trim)
   for side in [-1,1]:
    piece(x+.105*side,14.339,.361,.163,.078,.073,d.metal,-side*.2)
    piece(x+.153*side,14.248,.402,.125,.095,.102,d.trim,-side*.69)
    piece(x+.105*side,14.41,.422,.214,.064,.136,stone,.34*side)
    hoop(x+.201*side,14.354,.274,.087,.055,stone)
   piece(x,14.268,.461,.089,.215,.136,d.trim)
   piece(x,14.135,.454,.186,.035,.026,d.metal)
   piece(x,14.048,.421,.16,.104,.126,stone,PI*.25)
  else:
   for i in 6:piece(x,14.196+i*.12,.063,.221-.033*i,.126,.221-.033*i,d.trim)
   piece(x,14.21,.081,.235,.235,.236,stone,PI*.25)
 for j in [1]:
  var x=27.244*(j+.5)/5.
  for i in range(-2,3):piece(x+i*.223,6.491,.019,.036,2.39,.088,d.metal)
  for y in [5.477,5.973,6.459,6.964,7.461]:piece(x,y,.031,1.33,.034,.064,d.metal)
 base=Vector3(237.3,6.47157,-70.9)
 for x in [1.32]:
  piece(x,1.458,.038,.964,1.532,.142,stone)
  piece(x,1.458,.131,.791,1.319,.072,d.glass)
  for j in range(-2,3):piece(x+.143*j,1.458,.19,.031,1.344,.062,d.metal)
  for j in range(-1,2):piece(x,1.458+.415*j,.223,.807,.041,.046,d.metal)
  piece(x,.703,.156,1.073,.115,.37,stone)

 base=Vector3(232.175,6.47157,-85.438)
 for j in 16:
  yaw=TAU*j/16.
  frame=Basis(Vector3.UP,yaw)
  hoop(0,24.438,2.568,.307,.083,stone,0.,PI)
  for side in [-1,1]:piece(side*.289,24.179,2.571,.056,.568,.091,stone)
  piece(0.,24.246,2.559,.454,.505,.042,d.metal)
  piece(0.,23.864,2.535,.703,.097,.225,stone)
  if j%4==0:lamp(0,22.64,4.28,1.98,7.)
