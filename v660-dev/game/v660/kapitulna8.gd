extends "res://v660/north.gd"

# Kapitulna 8. Heights are world elevations. The two southern survey
# segments form one straight frontage with a 2.06 m opening.
const CHALK=Color("f6f0df")
const COAL=Color("4a4745")
const TIN=Color("777b78")
const PALE=Color("c9b991")
const BLUE=Color("43545a")
const INK=Color("211d1e")

func install(district):
 d=district
 m.group="Kapitulna_8"
 grades[m.group]=9.54
 var axis=Vector3(12.37,0.,-1.71).normalized()
 f=Transform3D(Basis(axis,Vector3.UP,axis.cross(Vector3.UP)),Vector3(214.97,0.,-176.82))
 L=12.488
 kapitulna()
 gallery()
 install_fronts()

func glazing_record(x,y,w,h,z,edge,level,index):
 if d.measuring:
  var p=pt(x,y,z)
  d.survey_bays.append(["E0B4",edge,level,index,false,p.x,p.z,y,w,h])

func glazed(x,y,w,h,z,trim=CHALK):
 box(x,y,z,w+.225,h+.24,.152,trim)
 box(x,y,z+.064,w+.062,h+.068,.098,INK)
 d.box(pt(x,y,z+.121),Vector3(w,h,.037),d.panes[0],f.basis.get_euler().y)
 for s in S:
  box(x+s*(w*.5-.035),y,z+.15,.073,h,.075,CHALK)
  box(x,y+s*(h*.5-.035),z+.15,w,.074,.077,CHALK)
 box(x,y,z+.162,.058,h,.071,CHALK)
 box(x,y+h*.192,z+.162,w,.069,.077,CHALK)
 if h<2.48:box(x,y-h*.5-.095,z+.139,w+.31,.103,.293,ROCK)

func kapitulna():
 var charcoal=Color("514f4d")
 for band in [[0.,5.81],[7.89,L]]:
  var x=(band[0]+band[1])*.5
  var w=band[1]-band[0]
  box(x,10.96,.081,w,3.98,.057,INK)
  for j in 9:box(x,9.183+j*.445,.107,w,.435,.047,charcoal)
  box(x,9.54,.136,w,.758,.082,COAL)
 box(L*.5,13.119,.101,L,.826,.07,charcoal)
 box(L*.5,13.636,.16,L,.176,.287,COAL)
 box(L*.5,13.764,.213,L,.095,.379,IRON)
 for y in [15.99,20.07]:
  for x in [1.32,3.29,6.45,9.38,11.15]:
   var h=2.371 if y<18 else 2.073
   var index=[1.32,3.29,6.45,9.38,11.15].find(x)
   glazing_record(x,y,1.254,h,0.,11 if index<2 else 12,1 if y<18 else 2,index)
   glazed(x,y,1.254,h,.099)
  for pair in [[2.305,3.728],[6.45,1.765],[10.265,3.518]]:
   var sill=y-(1.353 if y<18 else 1.197)
   box(pair[0],sill,.205,pair[1],.122,.347,ROCK)
   if y<18:
    for j in 3:box(pair[0],17.337+.084*j,.173+.039*j,pair[1]+.101*j,.092,.225+.066*j,PALE)
 for j in 3:box(L*.5,21.851+.169*j,.121+.054*j,L,.175,.239+.104*j,PALE)
 box(L*.5,22.304,.219,L,.086,.51,TIN)
 for x in [1.379,10.922]:
  glazing_record(x,11.255,1.334,1.978,0.,11 if x<5 else 12,0,0 if x<5 else 1)
  box(x,11.255,.142,1.491,2.094,.088,INK)
  box(x,11.255,.198,1.334,1.978,.051,BLUE)
  box(x,10.166,.218,1.521,.084,.331,TIN)
 for j in 31:box(1.379,10.318+.061*j,.233,1.315,.026,.024,TIN)
 for y in [10.264,12.241]:box(10.922,y,.216,1.363,.048,.114,IRON)
 for j in 7:box(10.301+.208*j,11.25,.25,.022,2.038,.036,IRON)
 for i in 6:
  for j in 3:
   var a=Vector3(10.301+.208*i,10.247+.67*j,.273)
   for s in S:
    var rise=.335*s
    beam(a+Vector3.UP*(.335-rise),a+Vector3(.208,.335+rise,0.),.013,IRON,1,6)
 shop(3.763,11,1,true)
 shop(8.948,12,0,false)
 box(2.519,12.747,.198,4.128,.937,.166,CHALK)
 box(2.519,12.747,.29,4.036,.842,.046,INK)
 plaque(2.51,12.761,.323,"pomaLOVE",.346,CHALK)
 box(5.45,12.39,.151,.269,.355,.056,CHALK)
 plaque(5.45,12.39,.189,"8",.227,Color("193358"))
 box(4.994,10.629,.159,.248,.453,.067,IRON)
 for i in 3:dot(4.994,10.523+.072*i,.204,.026,CHALK)
 for x in [5.347,8.214]:
  box(x,9.961,.191,.436,.634,.048,TIN)
  for i in 4:box(x,9.821+.062*i,.219,.306,.022,.021,COAL)
 for x in [12.057]:
  var finish=TIN
  beam(Vector3(x,9.35,.312),Vector3(x,18.403,.312),.071,finish)
  beam(Vector3(x,18.403,.312),Vector3(x+.179,18.69,.374),.071,finish)
  beam(Vector3(x+.179,18.69,.374),Vector3(x+.179,22.31,.374),.071,finish)
  for j in 6:
   beam(Vector3(x,9.929+j*1.52,.312),Vector3(x,10.003+j*1.52,.312),.089,IRON)
   beam(Vector3(x,9.964+j*1.52,.051),Vector3(x,9.964+j*1.52,.312),.023,IRON)
  beam(Vector3(x+.179,22.26,.374),Vector3(x+.179,22.26,.143),.079,TIN)
 # Short dish arm, two braces and feed on the upper wall.
 beam(Vector3(7.46,15.137,.05),Vector3(7.46,15.137,.572),.031,TIN)
 beam(Vector3(7.46,15.137,.532),Vector3(7.46,15.667,.532),.026,IRON)
 var plate=pt(7.46,15.679,.532)
 var normal=f.basis*Vector3(-.86,.28,.426).normalized()
 m.tube(plate,plate+normal*.037,.363,ASH,1,32,true)
 beam(Vector3(7.46,15.355,.589),Vector3(6.991,15.611,.776),.019,TIN)
 dot(6.991,15.611,.776,.057,PALE,.12)
 # Single street lamp anchored to the adjoining white wall of no. 10.
 box(12.931,13.094,.088,.099,.488,.128,IRON)
 beam(Vector3(12.931,13.248,.092),Vector3(12.931,13.248,.691),.032,IRON)
 beam(Vector3(12.931,12.931,.092),Vector3(12.931,13.248,.623),.019,IRON)
 m.ring(pt(12.931,13.124,.334),f.basis.x,.109,.016,IRON)
 m.ring(pt(12.931,13.309,.616),f.basis.x,.066,.015,IRON)
 beam(Vector3(12.931,13.222,.666),Vector3(12.931,13.365,.666),.042,IRON)
 box(12.931,13.518,.666,.232,.419,.247,CHALK)
 for s in S:
  for t in S:beam(Vector3(12.931+s*.107,13.285,.666+t*.108),Vector3(12.931+s*.144,13.755,.666+t*.154),.021,IRON)
 box(12.931,13.781,.666,.366,.057,.379,IRON)
 box(12.931,13.839,.666,.248,.073,.261,IRON)
 dot(12.931,13.914,.666,.053,IRON,.092)
 display_light(12.931,13.469,.666,4.1,.31)

func shop(x,edge,index,left):
 var w=1.208 if left else 1.105
 var h=2.631
 var p=pt(x,0.,.0545)
 var grade=preload("res://v660/promenade.gd").floor_sample(d,p+f.basis.z*.52)
 var y=grade+h*.5
 p.y=y
 if not d.entrance_points.has("E0B4"):d.entrance_points["E0B4"]=[]
 d.entrance_points["E0B4"].append([p,f.basis.z,f.basis.x,h])
 if d.measuring:
  d.survey_doors.append(["E0B4",p,f.basis.z,f.basis.x,h,w,edge,index])
  d.survey_bays.append(["E0B4",edge,0,index,true,p.x,p.z,y,w,h])
 var trim=CHALK if left else INK
 box(x,y,.147,w+.211,h+.147,.061,INK)
 box(x,y,.195,w,h,.067,trim)
 box(x,y+.167,.237,w-.206,h-.764,.037,BLUE if left else Color("ad637d"))
 box(x,y+.742,.264,w-.1,.108,.042,trim)
 if not left:
  box(x,y-.533,.265,w-.142,.531,.04,INK)
  for j in 4:arc(x-.1,y-.111,.269,.25-j*.038,.32-j*.045,.015,Color("f7c4c3"),-.42,3.72)
 else:
  plaque(x,y+.133,.269,"pomaLOVE",.081,CHALK)
 for dy in [-.394,.058]:beam(Vector3(x-.448,y+dy,.206),Vector3(x-.448,y+dy,.291),.021,TIN)
 beam(Vector3(x-.448,y-.394,.291),Vector3(x-.448,y+.058,.291),.024,TIN)
 box(x,grade+.069,.246,w+.216,.177,.424,ROCK)
 box(x,grade+.019,.517,w+.28,.069,.193,ROCK)
 print("TW_K8_ENTRY ",JSON.stringify([edge,index,p.x,p.z,grade,w]))

func gallery():
 # At Basztowa the east wing projects 1.1 m beyond the portal.
 var axis=Vector3(-4.35,0.,.48).normalized()
 f=Transform3D(Basis(axis,Vector3.UP,axis.cross(Vector3.UP)),Vector3(225.73,0.,-195.81))
 var slate=Color("4e5051")
 var brass=Color("c39750")
 var clay=Color("de886a")
 box(2.188,12.929,.077,4.366,9.206,.046,slate)
 box(2.188,19.754,.077,4.366,4.444,.046,clay)
 # The opening at the top of the stairs must remain unobstructed.
 box(5.96,15.319,-1.021,3.239,4.432,.071,slate)
 box(5.96,19.969,-1.021,3.239,4.868,.071,clay)
 box(4.414,15.318,-.492,.166,4.434,1.161,slate)
 box(4.414,19.756,-.492,.166,4.442,1.161,clay)
 for y in [14.946,19.176]:
  var level=1 if y<16. else 2
  var trim=slate if level==1 else clay
  var door_y=y-.085
  glazing_record(1.134,y,1.043,2.02,0.,2,level,0)
  glazing_record(2.775,door_y,1.066,2.487,0.,2,level,1)
  glazing_record(5.533,door_y,1.13,2.487,-1.102,4,level,0)
  glazed(1.134,y,1.043,2.02,.083,trim)
  glazed(2.775,door_y,1.066,2.487,.083,trim)
  glazed(5.533,door_y,1.13,2.487,-1.022,trim)
 for band in [[2.187,4.434,.171,21.921],[5.98,3.316,-.927,22.341]]:
  box(band[0],band[3],band[2],band[1],.146,.321,IRON)
  box(band[0],band[3]-.144,band[2]-.03,band[1],.158,.205,clay.darkened(.13))
 upper_deck()
 box(3.538,13.521,.618,6.767,.187,1.261,COAL)
 box(5.643,13.521,-.553,2.564,.187,1.081,COAL)
 for i in 7:
  var x=.23+1.092*i
  var back=.051 if i<4 else -1.104
  beam(Vector3(x,13.062,back),Vector3(x,13.437,1.133),.046,IRON)
  box(x,13.436,(1.204+back)*.5,.087,.134,1.204-back,IRON)
  box(x,14.124,1.212,.049,1.104,.056,IRON)
  for y in [13.786,14.514]:
   box(x,y,1.246,.212,.126,.041,brass)
   dot(x,y,1.276,.039,COAL)
  if i<6:
   for j in range(1,6):box(x+j*.182,14.1,1.212,.023,1.014,.028,IRON)
   for y in [14.469,14.517]:arc(x+.546,y,1.248,.546,.349,.017,brass,PI,TAU)
 for y in [13.749,14.483,14.657]:
  box(3.506,y,1.216,6.672,.042,.064,IRON)
  box(.228,y,.642,.042,.044,1.176,IRON)
  box(6.784,y,.113,.042,.044,2.245,IRON)
 for i in 11:
  box(6.784,14.105,1.028-.187*i,.026,1.04,.031,IRON)
  if i<5:box(.228,14.105,1.028-.187*i,.026,1.04,.031,IRON)
 beam(Vector3(7.041,8.85,-.934),Vector3(7.041,22.304,-.934),.061,IRON)
 for i in 7:
  var y=9.781+i*1.889
  beam(Vector3(7.041,y,-1.082),Vector3(7.041,y,-.934),.023,IRON)
  beam(Vector3(7.041,y-.035,-.934),Vector3(7.041,y+.035,-.934),.074,COAL)

 glass_blocks()

func upper_deck():
 var y=17.751
 box(3.538,y,.618,6.767,.187,1.261,COAL)
 box(5.643,y,-.553,2.564,.187,1.081,COAL)
 box(3.538,y+.056,1.249,6.781,.064,.043,TIN)
 for i in 7:
  var x=.23+1.092*i
  var back=.051 if i<4 else -1.104
  beam(Vector3(x,y-.465,back),Vector3(x,y-.084,1.133),.046,IRON)
  box(x,y-.085,(1.204+back)*.5,.087,.134,1.204-back,IRON)
  box(x,y+.625,1.212,.049,1.104,.056,IRON)
  if i<6:
   for j in range(1,6):box(x+j*.182,y+.613,1.212,.021,1.054,.026,IRON)
 for lift in [.184,.917,1.137]:
  box(3.506,y+lift,1.216,6.617,.042,.064,IRON)
  box(.228,y+lift,.642,.042,.044,1.176,IRON)
  box(6.784,y+lift,.093,.042,.044,2.285,IRON)
 for i in 11:
  box(6.784,y+.611,1.028-.187*i,.026,1.041,.031,IRON)
  if i<5:box(.228,y+.611,1.028-.187*i,.026,1.041,.031,IRON)

func glass_blocks():
 var axis=Vector3(-4.84,0.,.70).normalized()
 f=Transform3D(Basis(axis,Vector3.UP,axis.cross(Vector3.UP)),Vector3(218.04,0.,-195.76))
 var lime=Color("c9c4b8")
 box(2.438,15.911,.083,4.891,15.158,.063,lime)
 box(2.438,23.474,.096,4.933,.097,.252,TIN)
 var x=2.36
 var y=19.067
 glazing_record(x,y,1.398,1.797,0.,8,2,0)
 box(x,y,.132,1.581,1.976,.096,lime.darkened(.12))
 box(x,y,.181,1.427,1.827,.061,INK)
 for i in 7:
  for j in 9:
   var u=x+(i-3)*.199
   var h=y+(j-4)*.199
   box(u,h,.213,.184,.184,.041,BLUE.lightened(.041*((i*13+j*3)%5)))
   box(u,h+.072,.235,.148,.019,.011,TIN)
 box(x,y-.959,.188,1.606,.076,.279,TIN)
