extends RefCounted

# Wałowa. Positions and depths follow the survey. Entrance at 18 taken
# from the Salon Jesienny photograph. Shop signs reference local registers.
var d
var f:Transform3D
var yaw:float
var width:float
var trim
var wood
var iron
var shop
var olive
var tile
var light
var book=[]
var glazing
func set_front(a,b):
 var v=b-a
 width=v.length()
 yaw=atan2(-v.y,v.x)
 f=Transform3D(Basis(Vector3.UP,yaw),Vector3(a.x,d.height(a.x,a.y),a.y))
func solid(x,y,z,w,h,depth,m,tilt=0.):
 d.box(f*Vector3(x,y,z),Vector3(w,h,depth),m,yaw,Color.WHITE,0,tilt)
func lettering(x,y,z,value,size,col):
 var l=Label3D.new()
 l.text=value
 l.font_size=96
 l.pixel_size=size/73.
 l.modulate=Color(col)
 l.outline_size=0
 l.visibility_range_end=54.
 l.double_sided=false
 d.add_child(l)
 l.transform=f*Transform3D(Basis.IDENTITY,Vector3(x,y,z))
func pane(x,y,w,h,frame,warm,splits):
 solid(x,y,.155,w+.164,h+.176,.154,trim)
 solid(x,y,.237,w+.04,h+.04,.063,frame)
 solid(x,y,.282,w-.138,h-.153,.048,d.panes[int(warm)])
 for k in range(1,splits):solid(x-w*.5+w*k/splits,y,.331,.056,h,.068,frame)
 solid(x,y+h*.192,.342,w,.057,.063,frame)
 solid(x,y-h*.5-.093,.265,w+.312,.116,.398,trim)
func door(x,w,h):
 solid(x,h*.5,.191,w+.231,h+.22,.196,trim)
 solid(x,h*.5,.315,w,h,.102,wood)
 solid(x,h-.324,.388,w-.139,.48,.068,shop)
 for side in [-1,1]:
  var xx=x+side*w*.24
  for level in 2:
   var y=.528+level*(h-1.026)*.58
   solid(xx,y,.383,w*.398,.822+level*.473,.066,iron)
   solid(xx,y,.419,w*.327,.713+level*.472,.058,wood)
  solid(x+side*.073,1.14,.48,.043,.218,.088,light)
 solid(x,h+.203,.342,w+.482,.178,.578,trim)
 solid(x,.052,.452,w+.29,.115,.642,trim)
func cornice(y,m):
 for j in 3:solid(width*.5,y+j*.091,.156,width+.034,.081,.235+j*.114,m)
func build(district):
 d=district
 trim=d.material("d7c6a9",.81)
 wood=d.material("743f2e",.56)
 iron=d.material("29333a",.51,.49)
 shop=d.material("293d4b",.212,.27)
 olive=d.material("435c54",.65)
 tile=d.material("a29782",.87)
 light=d.material("dca566",.38,.26)
 for c in ["93775c","4b777e","afb7af","6b3336","b98754","637880","c2a371"]:book.append(d.material(c,.87))
 glazing=ShaderMaterial.new()
 glazing.shader=preload("res://v660/shops.gdshader")
 glazing.set_shader_parameter("powder",d.a.detail.fields.powder)
 eleven()
 fourteen()
 # Wałowa 18 retains a projecting central bay. The gallery moved to number 16.
 var ivory=d.material("eee6d4",.88)
 var ochre=d.material("c79f68",.88)
 var ruby=d.material("9f4935",.87)
 var white=d.material("ede9d9",.68)
 var brass=d.material("a48a63",.54,.268)
 var ends=[Vector2(155.015,-237.138),Vector2(162.295,-239.588),Vector2(173.625,-243.178),Vector2(180.635,-245.698)]
 for j in 3:
  set_front(ends[j],ends[j+1])
  var front=d.material("e4d7ae" if j!=1 else "e5dfbf",.9)
  f.origin.y=3.778
  solid(width*.5,4.608,.086,width+.077,10.529,.139,front)
  solid(width*.5,.204,.172,width+.094,1.966,.168,ruby)
  for k in 13:solid(width*.5,.048+k*.09,.259,width+.068,.009,.012,wood)
  for edge in [.0,width]:
   solid(edge,.204,.257,.185,1.975,.149,ruby)
   solid(edge,2.7,.169,.145,3.019,.096,ivory)
  cornice(4.272,ivory)
  cornice(9.459,ivory)
  var bays=3 if j==1 else 2
  for i in bays:
   var x=(i+.5)*width/bays
   var point=f*Vector3(x,0.,0.)
   var level=d.height(point.x,point.z)-f.origin.y
   if i==1 and j==1:
    var recess=d.material("352c22",.873)
    var passage=d.material("9d692c",.904)
    solid(x,1.994,.254,2.78,4.012,.151,ochre)
    solid(x,1.69,.351,2.39,3.575,.086,recess)
    solid(x-.841,1.694,.409,.676,3.474,.031,passage)
    for k in 21:
     var r=(k-10)*.112
     var crown=.308*sqrt(maxf(.0,1.-r*r/1.398))
     solid(x+r,3.746+crown*.5,.356,.114,.558-crown,.116,ochre)
     solid(x+r,3.486+crown,.458,.14,.118,.181,ivory)
     solid(x+r,1.686+crown*.5,.449,.037,3.565+crown,.043,iron)
    for side in [-1,1]:
     solid(x+side*1.301,1.794,.422,.228,3.74,.243,ivory)
     solid(x+side*1.296,.374,.454,.278,.966,.278,ruby)
     for y in [.604,2.878]:
      solid(x+side*1.111,y,.511,.355,.072,.054,iron)
      solid(x+side*1.164,y,.544,.078,.164,.067,brass)
    solid(x,1.699,.469,.074,3.853,.079,iron)
    for y in [.13,1.029,2.914,3.408]:solid(x,y,.49,2.42,.054,.077,iron)
    solid(x+.121,1.161,.536,.091,.206,.037,iron)
    solid(x+.172,1.19,.589,.191,.034,.059,brass)
    solid(x+1.661,2.314,.232,.449,.337,.089,white)
    lettering(x+1.661,2.314,.281,"18",.209,"293139")
   else:
    pane(x,2.41,1.408,2.356,white,(i+j)%3==1,2)
    if level<.38:solid(x,.47,.273,.907,.359,.099,iron)
   pane(x,6.627,1.483,2.694,white,(i+j)%3==1,2)
   solid(x,8.187,.213,1.879,.132,.308,ivory)
   for side in [-1,1]:
    solid(x+.849*side,6.715,.176,.122,2.849,.169,ivory)
    solid(x+.812*side,8.053,.237,.275,.211,.342,trim)
   solid(x,9.081,.213,.478,.303,.132,ochre)
   if j==1:
    for side in [-1,1]:
     solid(x+side*1.491,6.821,.159,.177,4.796,.205,ivory)
    for k in 27:
     var a=(k+.5)*PI/27.
     solid(x+1.471*cos(a),8.127+.974*sin(a),.219,.151,.117,.209,ivory,a-PI*.5)
    solid(x,9.124,.273,.241,.282,.242,trim)
 # Ground floor at Wałowa 16. The gallery and the clothing display share the frontage.
 set_front(Vector2(129.015,-225.778),Vector2(155.015,-237.138))
 var sage=d.material("c2c8a9",.84)
 solid(width*.5,1.697,.147,width,3.83,.288,sage)
 solid(width*.5,7.156,.098,width,6.659,.146,ivory)
 for edge in [.025,.216,.784,.975]:
  for j in 10:solid(width*edge,.142+j*.403,.248,.917,.384,.227,trim)
  solid(width*edge,6.489,.174,.866,4.362,.226,trim)
 for i in 7:
  var x=width*[.108,.277,.386,.5,.614,.723,.892][i]
  var wide=i in [0,6]
  var w=2.492 if wide else 1.472
  if i in [0,3]:
   door(x,1.805,3.049)
  elif wide or i==1:
   solid(x,1.694,.337,w+.486,2.733,.196,wood)
   solid(x,1.716,.464,w+.279,2.472,.083,shop)
   for j in 2:
    var u=x+(j-.5)*(w*.476)
    solid(u,1.612,.517,w*.416,1.307,.073,trim)
    solid(u,1.612,.561,w*.361,1.144,.052,book[(j+i)%7])
    solid(u,1.583,.604,.473,.315+.284*j,.032,book[(j+i+3)%7],.14*(i-j))
   solid(x,2.834,.571,w+.243,.067,.159,d.lit)
  else:
   solid(x,2.039,.306,1.684,2.284,.164,trim)
   solid(x,2.039,.408,1.526,2.121,.092,wood)
   solid(x,2.039,.487,1.363,1.973,.091,d.panes[int(i==4)])
   solid(x,2.039,.56,.056,2.082,.054,wood)
   solid(x,2.457,.551,1.483,.073,.064,wood)
   solid(x,.892,.402,1.833,.127,.533,trim)
  pane(x,6.276 if i!=3 else 5.994,w,2.821 if i!=3 else 3.49,wood,i%4==0,2)
  solid(x,8.166,.218,w+.614,.163,.412,trim)
  for side in [-1,1]:
   solid(x+side*(w*.5+.116),6.613,.219,.147,3.109,.206,trim)
   solid(x+side*(w*.5+.116),8.053,.347,.256,.354,.257,white)
  solid(x,9.485,.19,.542,.433,.237,tile)
  solid(x,9.485,.321,.441,.326,.047,iron)
 d.balcony(f*Vector3(width*.5,4.281,.215),f.basis.x,f.basis.z,yaw,3.712)
 solid(width*.192,3.366,.444,7.636,.533,.495,olive)
 lettering(width*.192,3.376,.728,"GALERIA   ARTEKA",.31,"ebdfc9")
 lettering(width*.151,2.41,.349,"16",.168,"414139")
 for y in [4.215,8.747,9.952]:cornice(y,trim)
 # The bookseller at Wałowa 20.
 set_front(Vector2(180.64,-245.7),Vector2(194.68,-247.8))
 # Set the threshold from the lintel centreline. The stone base
 # spans all four window wells on the sloping pavement.
 var sill_site=f*Vector3(width*.5,0.,.572)
 f.origin.y=d.height(sill_site.x,sill_site.z)+.037
 var stone_base=d.material("703b32",.772)
 var pointing=d.material("552e29",.944)
 var yellow_wall=d.material("e3bc87",.874)
 solid(width*.5,1.792,.11,width,4.203,.142,yellow_wall)
 for i in 8:solid(width*.5,1.+i*.276,.18,width,.024,.038,trim)
 for side in [-1,1]:
  var x=width*.5+side*(width+2.104)*.25
  var run_length=(width-2.104)*.5
  solid(x,.031,.217,run_length,1.721,.145,stone_base)
  solid(x,.887,.284,run_length,.098,.183,trim)
  for n in 10:solid(x+(n-4.5)*run_length/10.,.341,.292,.012,1.,.017,pointing)
  solid(x,.489,.293,run_length,.017,.024,pointing)
 for i in 5:
  var x=width*(i+.5)/5.
  if i==2:door(x,1.827,2.741)
  else:
   var site=f*Vector3(x,0.,.526)
   var vent_y=maxf(.431,d.height(site.x,site.z)-f.origin.y+.313)
   solid(x,vent_y,.317,.949,.462,.137,pointing)
   solid(x,vent_y,.387,.818,.368,.036,iron)
   for bar in 6:solid(x+(bar-2.5)*.135,vent_y,.429,.027,.384,.029,stone_base)
   solid(x,1.982,.216,1.851,2.108,.239,white)
   solid(x,1.982,.336,1.563,2.029,.073,wood)
   solid(x,1.982,.371,1.412,1.917,.081,shop)
   solid(x,1.004,.37,1.977,.124,.417,iron)
   solid(x,2.413,.419,1.463,.086,.091,white)
   for side in [-1,1]:
    solid(x+side*.844,1.986,.354,.047,2.061,.072,trim)
    solid(x+side*.367,2.176,.427,.011,.425,.013,brass)
    solid(x+side*.367,1.985,.457,.176,.09,.024,ivory)
   for j in 2:
    solid(x,1.141+j*.446,.432,1.357,.047,.155,wood)
    var floor_y=1.168+j*.446
    var stack=(j+i)%2==0
    var cursor=-.639
    var copies=10 if stack else 13
    for k in copies:
     var spine=.044+.009*((k*3+i+2*j)%5)
     var rise=.186+.018*((i*5+k+j*3)%9)
     var pos=x+cursor+spine*.5
     var material=book[(i+2*j+3*k)%7]
     var depth=.478+.009*(k%3)
     solid(pos,floor_y+rise*.5,depth,spine,rise,.128,material)
     solid(pos,floor_y+rise*.72,depth+.066,spine*.78,.014,.009,ivory)
     if k%3!=0:solid(pos,floor_y+.041,depth+.067,spine*.96,.013,.008,trim)
     cursor+=spine+.008
    if stack:
     for k in 5:
      var pos=x+.424+.028*cos(i+2*k)
      solid(pos,floor_y+.034+k*.057,.493,.338,.036,.134,ivory)
      solid(pos,floor_y+.058+k*.057,.493,.354,.013,.15,book[(i+j+k)%7])
    else:
     solid(x+.501,floor_y+.161,.483,.202,.315,.107,book[(i+j)%7],.098)
     for k in 3:solid(x+.491,floor_y+.242-.028*k,.542,.13-.023*k,.014,.01,ivory,.098)
   solid(x,2.824,.394,1.322,.044,.094,d.lit)
   if i in [1,3]:
    var lamp=OmniLight3D.new()
    lamp.position=f*Vector3(x,2.707,1.081)
    lamp.light_color=Color("ffdaa6")
    lamp.light_energy=.828
    lamp.omni_range=3.699
    lamp.distance_fade_enabled=true
    lamp.distance_fade_begin=27.
    d.add_child(lamp)
  for k in 2:
   var y=6.113+4.752*k
   pane(x,y,1.479,2.476,white,(i+2*k)%5==0,2)
   for side in [-1,1]:solid(x+.904*side,y,.171,.12,2.773,.23,trim)
   solid(x,y+1.456,.219,2.124,.126,.384,trim)
   if k==0:
    for side in [-1,1]:solid(x+.464*side,y+1.696,.241,1.102,.092,.225,trim,-side*.329)
 solid(width*.5,3.244,.402,width,.416,.192,white)
 lettering(width*.5,3.278,.672,"K S I Ę G A R N I A    W S P Ó Ł C Z E S N A",.274,"9a2c31")
 solid(width*.5+1.438,2.172,.273,.574,.371,.156,wood)
 lettering(width*.5+1.438,2.174,.367,"20",.182,"f5e7c4")
 cornice(3.571,trim)
 cornice(8.242,trim)
 cornice(13.247,trim)
 for i in 33:solid(width*(i+.5)/33.,13.132,.229,.173,.162,.241,trim)
 # Longer outpatient clinic frontage, including a stepped central volume.
 set_front(Vector2(194.68,-247.8),Vector2(231.21,-250.64))
 var main=f
 for i in 14:
  var x=width*(i+.5)/14.
  f=main
  if i>=5 and i<=9:
   f.origin+=f.basis.z*.568
   solid(x,5.13,-.202,2.644,10.497,.551,d.plaster)
   solid(x,3.456,.117,2.664,.202,.355,tile)
   solid(x,10.438,.123,2.678,.243,.466,trim)
  var center=i==8
  if center:
   door(x,2.23,2.991)
   solid(x,3.376,.426,2.781,.219,.63,trim)
   solid(x+1.323,2.313,.239,.47,.722,.168,iron)
   lettering(x+1.323,2.313,.334,"22",.153,"faf4e1")
   for k in 2:
    solid(x-1.304,2.644-k*.519,.246,.452,.464,.154,book[1])
    for j in 3:solid(x-1.301,2.667-k*.519-j*.047,.329,.327,.019,.016,ivory)
  else:
   pane(x,2.366,1.341,2.049,white,i%4==0,2)
   solid(x,.491,.223,.812,.431,.181,iron)
   for j in 5:solid(x+(j-2)*.158,.491,.334,.021,.434,.059,tile)
  pane(x,6.948,1.397,2.631,white,(i+3)%5==0,2)
  for s in [-1,1]:
   solid(x+s*.817,6.913,.149,.159,2.941,.193,trim)
   solid(x+s*.811,8.439,.297,.21,.431,.356,ochre)
   for j in 3:solid(x+s*.811,8.293+.126*j,.487,.184,.053,.064,ivory)
   if i%2:solid(x+s*.538,8.988,.322,1.192,.134,.427,ivory,-s*.397)
  solid(x,8.707,.256,2.171,.158,.506,trim)
  solid(x,4.428,.181,2.459,.612,.119,ochre)
  for j in [-1,1]:
   solid(x+j*.633,4.433,.262,.832,.259,.109,ivory)
   solid(x+j*.633,4.433,.329,.248,.248,.086,trim,.7854)
  solid(x,4.433,.289,.292,.292,.177,ivory,.7854)
  for k in range(-2,3):
   var u=x+k*.518
   solid(u,9.797,.175,.458,.444,.157,ochre)
   for j in 8:
    var t=j*PI*.25
    solid(u+.121*cos(t),9.798+.121*sin(t),.275,.114,.044,.058,ivory,t+PI*.5)
   solid(u,10.233,.262,.173,.264,.378,ivory)
  if i in [0,5,9,13]:solid(x-1.212,5.231,.124,.234,10.451,.165,tile)
 f=main
 cornice(3.918,trim)
 cornice(4.762,trim)
 cornice(9.336,trim)
 cornice(10.318,trim)


# The two ridges come directly from the GML. Chimney clusters and skylights
# are estimates from the oblique aerial view, reference F140.
static func roofline(town,id,base):
 var gallery=id=="D709"
 var a=Vector3(132.525,15.78+base,-234.738) if gallery else Vector3(153.385,14.97+base,-243.598)
 var b=Vector3(153.345,15.91+base,-243.768) if gallery else Vector3(180.295,14.97+base,-252.708)
 var axis=(b-a).normalized()
 var out=Vector3(-axis.z,0.,axis.x).normalized()
 var rot=atan2(-axis.z,axis.x)
 var coping=town.material("625a52",.787)
 var flash=town.material("5f6669",.423,.45)
 var brick=town.material("a9664a" if gallery else "865846",.883)
 var vent=town.material("342c28",.69)
 var ridge=town.roof_material("b93937" if gallery else "b27148")
 town.box((a+b)*.5+Vector3.UP*.046,Vector3(a.distance_to(b),.174,.273),ridge,rot)
 var stacks=[.054,.211,.416,.678,.893] if gallery else [.161,.635,.726]
 for i in stacks.size():
  var at=a.lerp(b,stacks[i])
  var near_ridge=i%2==0
  var offset=.44 if near_ridge else 2.48
  var center=at-out*offset
  var top=1.514 if near_ridge else .848
  var length=.785 if i%2==0 else .518
  town.box(center+Vector3.UP*(top-1.947),Vector3(length,3.892,.524),brick,rot)
  for j in 9:
   town.box(center+Vector3.UP*(top-.123-j*.124),Vector3(length+.014,.013,.539),coping,rot)
  town.box(center+Vector3.UP*top,Vector3(length+.184,.145,.69),coping,rot)
  town.box(center+Vector3.UP*(top+.094),Vector3(length+.171,.057,.679),ridge,rot)
  for side in [-1,1]:
   town.box(center+Vector3.UP*(top-.192)+out*side*.275,Vector3(length-.269,.154,.038),vent,rot)
 for u in ([.337,.795] if gallery else [.475]):
  var grade=.648 if gallery else .738
  var center=a.lerp(b,u)+out*2.96+Vector3.UP*(.121-2.96*grade)
  town.box(center,Vector3(.961,.145,1.421),flash,rot,Color.WHITE,atan(grade))
  town.box(center+Vector3.UP*.092,Vector3(.815,.112,1.226),town.glass,rot,Color.WHITE,atan(grade))


# Wałowa 14 at the Legionów pedestrian junction. Survey W14 provides
# four bays and the stone course elevations. Frieze and oriel from F101,
# F111. The return towards Legionów is a provisional interpretation.
func fourteen():
 var stone=d.material("eee1cc",.814)
 var gild=d.material("cfaa66",.882)
 var coral=d.material("bd806e",.896)
 var ash=d.material("a99f97",.846)
 var timber=d.material("f5eadb",.636)
 var leaf=d.material("607265",.796)
 for face in 2:
  var tip=Vector2(120.695,-220.408)
  if face==0:set_front(Vector2(107.235,-210.358),tip)
  else:set_front(tip,Vector2(113.805,-235.988))
  f.origin.y=0.
  var center=width*.5
  solid(center,5.04,.074,width,4.432,.141,ash)
  solid(center,13.418,.061,width,12.364,.135,gild if face==0 else coral)
  for y in [7.05,15.434,19.36]:
   cornice(y,stone)
  solid(center,19.672,.252,width+.182,.142,.514,iron)
  solid(center,3.54,.18,width,.286,.187,tile)
  solid(center,17.521,.129,width,2.944,.074,coral)
  for j in 17:
   if face==1:solid(center,7.44+j*.474,.138,width,.016,.028,ash)
   solid((j+.5)*width/17.,19.252,.288,.217,.177,.373,stone)
  for i in 4:
   var x=[2.19,6.12,10.48,14.547][i] if face==0 else width*(i+.5)/4.
   var entry=i==2 if face==0 else i==3
   var y0=d.height((f*Vector3(x,0.,0.)).x,(f*Vector3(x,0.,0.)).z)
   if entry:
    f.origin.y=y0
    door(x,1.763,6.7-y0)
    solid(x+1.201,2.107,.203,.466,.353,.114,iron)
    lettering(x+1.201,2.107,.267,"14" if face==0 else "2",.211,"fff0d6")
    solid(x,6.726-y0,.439,2.483,.431,.129,leaf)
    lettering(x,6.726-y0,.515,"WAŁOWA" if face==0 else "LEGIONÓW",.218,"fff0dd")
    f.origin.y=0.
   else:
    solid(x,5.188,.192,2.881,3.28,.173,stone)
    solid(x,5.183,.294,2.613,3.144,.101,iron)
    display(x,3.758,2.418,2.342,false,i+face*4)
    solid(x,6.535,.372,2.402,.479,.054,d.panes[0])
    solid(x,6.314,.461,2.538,.063,.078,timber)
    for s in [-1,1]:
     solid(x+s*.677,5.174,.446,.057,2.934,.085,timber)
     solid(x+s*1.389,5.069,.311,.212,3.423,.313,stone)
    solid(x,3.671,.326,2.538,.179,.394,tile)
   for level in 3:
    var fx=x+(.097 if level>0 else 0.)
    var y=[9.245,13.34,17.61][level]
    var h=[2.724,2.547,2.232][level]
    var w=1.54 if level==0 else 1.449
    solid(fx,y,.183,w+.316,h+.193,.224,stone)
    solid(fx,y,.309,w+.069,h+.062,.121,timber)
    solid(fx,y,.395,w-.113,h-.126,.101,d.panes[int((i+2*level+face)%5==0)])
    solid(fx,y,.459,.067,h,.081,timber)
    solid(fx,y+.227*h,.467,w,.064,.076,timber)
    solid(fx,y-.5*h-.094,.313,w+.382,.16,.472,stone)
    if level==0:
     solid(x,10.933,.311,2.367,.172,.536,stone)
     for dx in [-.82,0.,.82]:
      solid(x+dx,11.306,.274,.266,.627,.267,stone)
      solid(x+dx,11.622,.292,.39,.122,.375,trim)
      solid(x+dx,11.34,.425,.24,.229,.093,trim,.785)
    if level==2 and i<3:
     var mid=x+2.01
     solid(mid,17.59,.195,1.57,2.246,.14,stone)
     solid(mid,17.59,.282,1.406,2.097,.064,coral)
     for s in [-1,1]:
      solid(mid+s*.306,17.59,.337,.567,.571,.091,trim,.785)
      solid(mid+s*.306,17.59,.394,.364,.373,.046,coral,.785)
      solid(mid,17.59+s*.643,.34,.401,.392,.078,trim,.785)
     solid(mid,17.59,.442,.206,.198,.096,stone,.785)
  var x=width-1.747 if face==0 else 1.811
  solid(x,9.374,.496,2.211,4.981,.842,trim)
  for side in [-1,1]:
   solid(x+side*.943,9.448,.964,.243,5.043,.172,stone)
  for y in [7.116,11.106,11.813]:
   solid(x,y,.792,2.558,.204,1.037,stone)
  for y in [9.18]:
   solid(x,y,.977,1.477,2.486,.134,timber)
   solid(x,y,1.071,1.327,2.357,.107,d.panes[0])
   solid(x,y,1.148,.069,2.364,.073,timber)
   solid(x,y+.488,1.157,1.366,.071,.074,timber)
  d.balcony(f*Vector3(x,11.957,.287),f.basis.x,f.basis.z,yaw,2.121)
  for k in 6:
   solid(x+(k-2.5)*.303,15.116,.434,.158,1.196,.195,stone)
   solid(x+(k-2.5)*.303,15.509,.539,.192,.24,.171,leaf)
  var downpipe=width-.027 if face==0 else width-.226
  solid(downpipe,11.333,.464,.113,16.407,.136,iron)
  for j in 8:solid(downpipe,4.084+1.872*j,.426,.178,.072,.296,iron)

# Small shop displays set back from the outside of the glass.
func display(x,bottom,w,h,footwear,index):
 var back=book[2 if index%2==0 else 6]
 solid(x,bottom+h*.5,.221,w,h,.064,back)
 solid(x,bottom+h-.119,.391,w-.072,.042,.101,d.lit)
 solid(x,bottom+.053,.384,w,.087,.312,wood)
 for edge in [-1,1]:
  solid(x+edge*(w*.5-.041),bottom+h*.5,.378,.087,h,.307,wood)
 if footwear:
  for k in 3:
   var y=bottom+.359+k*.617
   solid(x,y,.385,w-.05,.071,.293,wood)
   for j in 4:
    var foot=x+(j-1.5)*w*.222
    var upper=book[(index+j*2+k)%7] if (index+k+j)%4 else iron
    solid(foot,y+.07,.428,.369,.046,.138,trim)
    solid(foot-.027,y+.125,.439,.314,.087,.123,upper)
    solid(foot+.089,y+.191,.438,.165,.119+.122*(k%2),.129,upper)
    solid(foot-.004,y+.178,.431,.167,.061,.14,upper,.493)
    for r in 3:solid(foot-.042+.024*r,y+.172+r*.012,.508,.014,.032,.011,light,-.57)
 else:
  solid(x,bottom+h-.375,.364,w-.155,.038,.045,iron)
  for j in 3:
   var cx=x+(j-1)*w*.306
   var y=bottom+h-.627
   var coat=book[(index*3+j)%7] if j!=1 else olive
   var length=.801+.116*((index+j)%4)
   solid(cx,y+.176,.376,.032,.234,.041,iron)
   for side in [-1,1]:
    solid(cx+side*.104,y+.08,.389,.262,.064,.073,wood,-side*.395)
    solid(cx+side*.246,y-.302,.383,.119,.738,.155,coat,side*.163)
    solid(cx+side*.054,y-.096,.478,.071,.253,.034,trim,-side*.413)
   solid(cx,y-length*.5,.373,.404,length,.177,coat)
   solid(cx,y-length+.025,.376,.454,.164,.191,coat)
   for k in 4:solid(cx,y-.28-k*.127,.472,.022,.026,.018,light)
   solid(cx,bottom+.159,.404,.508,.126,.23,book[(index+j+3)%7])
   solid(cx,bottom+.27,.406,.483,.089,.222,book[(index+j+4)%7])
 solid(x,bottom+h*.5,.555,w-.072,h-.041,.014,glazing)

# D712. Historic footwear trade, no assumption of a current tenant.
func eleven():
 set_front(Vector2(88.325,-160.388),Vector2(80.465,-144.798))
 f.origin.y=0.
 var facade=d.material("cabb9c",.844)
 var sill=d.material("8a755e",.826)
 for i in 5:
  var x=[2.033,5.344,8.48,11.337,14.864][i]
  var w=[2.305,2.117,1.43,2.506,2.574][i]
  var base=3.831+.024*x
  if i==2:
   f.origin.y=base
   door(x,w,3.349)
   f.origin.y=0.
   solid(x+.981,6.263,.284,.412,.322,.149,olive)
   lettering(x+.981,6.263,.364,"11",.194,"fff6ce")
  else:
   solid(x,5.891,.126,w+.792,3.979,.128,facade)
   solid(x,5.867,.212,w+.227,3.001,.145,iron)
   display(x,4.562,w,2.642,true,i)
   solid(x,4.391,.367,w+.292,.273,.469,sill)
   for k in [-1,1]:
    solid(x+k*(w*.5+.068),5.912,.372,.128,2.975,.411,olive)
   solid(x,7.292,.411,w+.172,.234,.291,olive)
 solid(width*.5,7.548,.353,width,.391,.246,olive)
 lettering(3.191,7.554,.491,"O B U W I E",.241,"f9e4b6")
 lettering(14.708,7.554,.491,"G A L A N T E R I A",.223,"f9e4b6")
 d.balcony(f*Vector3(10.764,7.944,.153),f.basis.x,f.basis.z,yaw,2.941)
 for side in [-1,1]:
  solid(10.764+side*1.107,7.652,.604,.213,.354,1.138,sill)
  solid(10.764+side*1.107,7.511,.544,.208,.311,1.025,trim)
  solid(10.764+side*1.602,8.468,.749,.051,1.059,1.074,iron)
  for k in 7:solid(10.764+side*1.602,8.468,.29+k*.141,.024,1.018,.027,iron)
 solid(10.764,9.685,.264,1.691,3.426,.176,trim)
 solid(10.764,9.685,.399,1.487,3.327,.13,wood)
 for s in [-1,1]:
  solid(10.764+s*.357,9.913,.474,.633,2.663,.077,shop)
  solid(10.764+s*.36,8.319,.479,.586,.399,.081,olive)
 solid(10.764,10.597,.532,1.41,.071,.061,wood)
 for j in 35:
  solid((j+.5)*width/35.,12.193,.276,.214,.181,.367,trim)
 for y in [7.871,12.432]:cornice(y,trim)
 for j in 6:
  var x=1.316+j*2.883
  solid(x,11.816,.219,1.691,.152,.358,trim)
  for s in [-1,1]:solid(x+s*.628,11.659,.268,.127,.211,.229,sill)