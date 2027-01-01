extends "res://v660/north.gd"
# Rynek 13-17, GML profiles projected into local façade planes.
# Proportions from Commons: Panorama z wieży ratuszowej w Tarnowie - 1,
# Kamienica Rynek 14 w Tarnowie, Kamienica przy Rynku 15 w Tarnowie - 1,
# Tarnow kamienica Rynek 13 1 and 2018 Tarnów, Rynek 16 i 17, Kamienice 03.
const EAST=[
 [287.153,5.839813,-82.072,9.767491,-1.254841,"D7A8",15.8],
 [283.589,6.111517,-93.188,11.673369,-1.260532,"E154",16.],
 [280.139,6.40396,-104.073,11.418657,-1.2638626,"DDB4",15.22],
 [276.865,6.693308,-115.063,11.467309,-1.2812606,"DC62",15.25],
 [273.153,7.004248,-127.699,13.169945,-1.2850705,"DDB3",15.83]]
const WALL=[Color("eacbca"),Color("eaddb5"),Color("c8632a"),Color("d9b265"),Color("cfbfb7")]
const IVORY=Color("f3eddc")
const DARK_OAK=Color("552d23")
const PATINA=Color("354d42")
const STOUT=Color("352923")
var h:float
var tint:Color

func install(district,world,only=0):
 d=district
 rng.seed=1314151617
 for i in 5:
  if only and i+13!=only:continue
  var r=EAST[i]
  address=i+13
  f=Transform3D(Basis(Vector3.UP,r[4]),Vector3(r[0],r[1],r[2]))
  L=r[3]
  h=r[6]
  tint=WALL[i]
  m.group="Rynek_%d"%address
  grades[m.group]=f.origin.y
  clear_obsolete(world.get_node("Rynek/Rynek %d"%address))
  var y0=4.874 if i<2 else -.563
  box(L*.5,(h+y0)*.5,-.043,L,h-y0,.114,tint)
  if i<2:arcades()
  else:
   box(L*.5,.204,.031,L,.847,.073,ROCK)
   for k in 6:box(L*.5,.78+.541*k,.029,L,.021,.048,ROCK)
   step_band(L*.5,4.412,.078,L,IVORY)
  match i:
   0:sakowicz()
   1:euro()
   2:jeweller()
   3:coffee()
   4:travel()
  if address==15:
   var run=[Vector3(.089,-.141,.208),Vector3(.089,3.935,.208),Vector3(.089,4.212,.484),Vector3(.089,12.453,.484),Vector3(.621,12.682,.509),Vector3(.621,h+.054,.509),Vector3(.621,h+.054,.386)]
   for j in run.size()-1:beam(run[j],run[j+1],.084,STOUT,2)
   for j in 7:
    var x=.089 if j<6 else .621
    var y=.83+j*2.227
    var z=.208 if j<2 else (.484 if j<6 else .509)
    beam(Vector3(x,y,.005),Vector3(x,y,z),.029,IRON)
    beam(Vector3(x,y-.033,z),Vector3(x,y+.033,z),.096,STOUT)
   beam(Vector3(.092,h+.054,.386),Vector3(L-.063,h+.054,.386),.094,IRON,2)
  else:rainwater(.069)
  step_band(L*.5,h-.269,.093,L,IVORY)
  box(L*.5,h-.054,.061,L,.171,.577,ROCK)
  box(L*.5,h+.059,.071,L+.032,.086,.741,STOUT)
  for j in 3:
   var idx=1.317+j*.42
   beam(Vector3(idx,h-.38,-2.015),Vector3(idx,h+1.191,-2.015),.084,STOUT)
   beam(Vector3(idx,h+1.127,-2.015),Vector3(idx,h+1.235,-2.015),.119,IRON)
 install_fronts()

func rainwater(x):
 beam(Vector3(x,-.171,.317),Vector3(x,h,.317),.082,STOUT,2)
 for j in range(ceili((h-.951)/2.228)):beam(Vector3(x,.9+j*2.228,.317),Vector3(x,.951+j*2.228,.317),.105,IRON)
 beam(Vector3(.092,h+.054,.386),Vector3(L-.063,h+.054,.386),.094,IRON,2)

func sash(x,y,w,b,wood:Color,rows=2,lintel=true,z=.158):
 box(x,y,z-.063,w+.297,b+.316,.164,IVORY)
 box(x,y,z+.026,w+.077,b+.09,.121,wood)
 var warm=rng.randf()<.163
 if address in [6,11]:
  # Abandoned houses with damaged facades at Rynek 6 and 11. The panes no longer emit light.
  box(x,y,z+.084,w-.098,b-.131,.049,Color("263037") if warm else Color("313437"),2)
 else:
  d.box(pt(x,y,z+.084),Vector3(w-.098,b-.131,.049),d.panes[1 if warm else 0],f.basis.get_euler().y)
 box(x,y,z+.123,.06,b,.065,wood)
 for j in range(1,rows):
  var yy=y+b*(.24 if rows==2 else (float(j)/rows-.5))
  box(x,yy,z+.121,w,.061,.071,wood)
 for s in S:box(x+s*(w*.5+.106),y,z+.048,.11,b+.201,.104,LIME)
 if address!=15 or b<3.:box(x,y-b*.5-.089,z+.101,w+.359,.111,.251,ROCK)
 if lintel:step_band(x,y+b*.5+.361,z+.061,w+.449,IVORY)

func grill(x,y,z,w,height,scroll=false):
 var count=maxi(4,int(w/.176))
 for yy in [y+.031,y+height]:
  box(x,yy,z,w,.049,.054,IRON,2)
 for i in count+1:
  var xx=x+w*(float(i)/count-.5)
  box(xx,y+height*.5,z,.026,height,.027,IRON,2)
  if address==15:
   if i<count:
    var pitch=w/count
    for side in S:
     var cx=xx+pitch*.5
     arc(cx,y+height*.5+side*.142,z,pitch*.45,.129,.011,IRON,.03,TAU-.03)
     beam(Vector3(xx,y+height*.5+side*.395,z),Vector3(cx,y+height*.5+side*.274,z),.01,IRON,2)
     beam(Vector3(xx+pitch,y+height*.5+side*.395,z),Vector3(cx,y+height*.5+side*.274,z),.01,IRON,2)
   continue
  if i%2==0:
   dot(xx,y+height*.5,z+.02,.051,GILD if scroll else IRON)
   if scroll:
    arc(xx,y+height*.5,z,.153,.211,.012,IRON,.02,TAU-.02)

func iron_lamp(x,y,z):
 beam(Vector3(x,y-.29,-.019),Vector3(x,y,z),.045,IRON,2)
 beam(Vector3(x,y-.13,.029),Vector3(x,y-.114,z-.147),.028,IRON,2)
 arc(x,y-.085,z-.122,.193,.19,.018,IRON)
 d.box(pt(x,y+.291,z),Vector3(.228,.466,.223),d.lit,f.basis.get_euler().y)
 profile(x,y+.49,z,[[0.,.21],[.07,.227],[.228,.063],[.324,.018]],IRON)
 for s in S:box(x+s*.115,y+.292,z+.106,.031,.491,.032,IRON)
 
func signboard(x,y,z,w,word,height,tone,ink):
 box(x,y,z,w,.489,.119,tone)
 plaque(x,y,z+.066,word,height,ink)

func door(x,y,z,w,b,wood:Color,arched=false):
 box(x,y+b*.5,z,w+.242,b+.164,.154,ROCK)
 box(x,y+b*.5,z+.087,w,b,.115,wood)
 if arched:
  dot(x,y+b,z+.069,w*.498,wood,.141)
  arc(x,y+b,z+.151,w*.523,w*.523,.076,ROCK)
  for j in 10:
   var t=j*PI/9.
   beam(Vector3(x,y+b,z+.154),Vector3(x+w*.464*cos(t),y+b+w*.464*sin(t),z+.154),.021,LIME)
 for s in S:
  var u=x+s*w*.245
  box(u,y+b*.483,z+.146,w*.444,b*.934,.056,wood.darkened(.24))
  for j in 3:
   var v=y+b*(.193+.298*j)
   box(u,v,z+.182,w*.362,b*.246,.049,wood)
   for k in S:
    box(u+k*w*.062,v,z+.216,.064,b*.191,.026,wood.lightened(.084),1,k*.364)
  box(x+s*.082,y+b*.471,z+.274,.054,.343,.066,GILD,2)

func display(x,z,w,b,bottom=.436):
 var y=bottom+b*.5
 box(x,y,z,w+.128,b+.176,.116,DARK_OAK)
 box(x,y,z+.071,w,b,.063,Color("282626"))
 for j in 3:
  var v=bottom+.172+j*.538
  box(x,v,z+.175,w-.141,.053,.141,WOOD)
  if address==16:
   d.box(pt(x,v+.388,z+.116),Vector3(w-.127,.023,.072),d.lit,f.basis.get_euler().y)
   for k in 6:
    var px=x+w*(k-2.5)*.136
    var u=Vector3(px,v+.023,z+.163)
    beam(u,u+Vector3.UP*.127,.072,IVORY,1,9)
    arc(px+.083,v+.087,z+.182,.044,.051,.011,IVORY)
   continue
  if address==17:
   var lit=[GILD,IVORY,OCHRE][j]
   box(x,v+.229,z+.181,w*.781,.407,.037,lit)
   plaque(x,v+.259,z+.211,["TARNÓW","KRAKÓW","WARSZAWA"][j],.067,IRON)
   box(x,v+.12,z+.215,w*.439,.021,.015,IRON)
   continue
  for i in 4:
   var u=x+(.2+i*.2-.5)*w
   var h1=rng.randf_range(.119,.319)
   box(u,v+h1*.5,z+.19,.161,h1,.073,[GILD,BRICK,PATINA,ROCK][(address+j+i)%4])
 box(x,y,z+.255,w-.051,b-.039,.018,Color(.24,.34,.39,.45),3)
 for s in S:box(x+s*w*.466,y,z+.284,.074,b,.071,DARK_OAK)
 box(x,y+b*.298,z+.277,w,.084,.093,DARK_OAK)
 d.box(pt(x,bottom+b-.164,z+.206),Vector3(w-.198,.032,.054),d.lit,f.basis.get_euler().y)

func awning(x,y,w,depth,color:Color,fall=.357):
 m.box(pt(x,y-fall*.5,depth*.5+.068),Vector3(w,.072,sqrt(depth*depth+fall*fall)),color,1,0.,f.basis*Basis(Vector3.RIGHT,atan(fall/depth)))
 box(x,y-fall-.083,depth+.045,w,.231,.072,color)
 for side in S:beam(Vector3(x+side*(w*.5-.114),y-.919,.065),Vector3(x+side*(w*.5-.114),y-fall,depth),.036,IRON,2)


func arcades():
 var hotel=address==14
 var plaster=WALL[1] if hotel else Color("dfbebb")
 var half=L*.194
 var spring=4.363-half
 box(L*.5,2.284,-2.613,L,5.651,.144,plaster.darkened(.101))
 for i in 2:
  var cx=L*(.255+.483*i)
  var w=half-.028
  # The clear arcade follows the original 2.95 m deep passage.
  for s in S:box(cx+s*(w+.067),spring*.5-.164,.065,.132,spring+.331,.194,plaster)
  for j in 28:
   var a=j*PI/28.
   var b=(j+1)*PI/28.
   var x0=cx+w*cos(a)
   var x1=cx+w*cos(b)
   m.layer(1).quad(pt(x0,spring+w*sin(a),.119),pt(x0,5.013,.119),pt(x1,5.013,.119),pt(x1,spring+w*sin(b),.119),f.basis.z,plaster)
  arc(cx,spring,.146,w,w,.044,plaster)
  box(cx,4.632,.041,L*.482,.744,.142,plaster)
  for s in S:box(cx+s*half,3.713,.033,.339,2.356,.142,plaster)
  if i==0:door(cx,.018,-2.385,1.437,2.387,DARK_OAK,true)
  else:display(cx,-2.331,2.487,2.228,.517)
  if hotel:
   # Attach the historic hanging grille to both reveals and leave headroom.
   grill(cx,2.103,-.113,w*2.091,.414,true)
   for s in S:
    for k in range(1,6):
     var u=cx+s*w*.178*k
     for side in S:
      for rise in S:
       box(u+side*.061,2.31+rise*.082,-.068,.019,.212,.023,IRON,2,side*rise*.637)
     dot(u,2.31,-.049,.028,GILD,.022)
   for s in S:box(cx+s*w*.994,2.307,-.066,.061,.434,.153,IRON)
   box(cx,2.311,-.061,.406,.391,.059,STOUT)
   plaque(cx,2.321,-.022,"U  J",.147,GILD)
   for k in range(-9,10):
    var dx=k*w*.094
    var upper=spring+sqrt(w*w-dx*dx)
    box(cx+dx,(upper+2.301)*.5,-.129,.018,upper-2.301,.023,IRON)
  # Keep the whole approach to the door free. Only the display
  # window bay contains the small table and two chairs.
  if i==1:
   var p=Vector3(cx+.083,.0,-1.272)
   beam(p,p+Vector3.UP*.716,.042,IRON,2)
   beam(p+Vector3.UP*.683,p+Vector3.UP*.757,.419,WOOD,1,18)
   for s in S:
    var q=p+Vector3(.661*s,0.,0.)
    beam(q,q+Vector3.UP*.421,.062,IRON)
    beam(q+Vector3.UP*.406,q+Vector3.UP*.465,.232,WOOD,1,12)
    box(q.x+.227*s,.637,q.z,.042,.394,.43,WOOD)
  var lamp=OmniLight3D.new()
  lamp.position=pt(cx,3.376,-1.416)
  lamp.light_color=Color("ffe2ad")
  lamp.light_energy=1.219
  lamp.omni_range=3.912
  lamp.distance_fade_enabled=true
  lamp.distance_fade_begin=22.
  lamp.distance_fade_length=11.
  d.add_child(lamp)
  d.box(pt(cx,3.655,-1.416),Vector3(.167,.241,.179),d.lit,f.basis.get_euler().y)
 for p in [[.027,.058],[.4965,.087],[.967,.065]]:
  box(L*p[0],2.368,.061,L*p[1],5.271,.151,plaster)
  box(L*p[0],.181,.101,L*p[1],.52,.144,ROCK)
 step_band(L*.5,5.516,.127,L,IVORY)
 plaque(L*.5,4.809,.195,"R E S T A U R A C J A    U   J A N A" if hotel else "POD ARKADAMI  →",.402 if hotel else .384,STOUT)
 signboard(L-.496,1.932,.188,.386,str(address),.123,STOUT,LIME)
 iron_lamp(L*.497,3.479,.617)

func sakowicz():
 var bronze=Color("ae7747")
 for i in 4:
  var x=L*(.133+i*.221)
  sash(x,7.618,1.122,1.986,IVORY,2,false)
  sash(x,11.798,1.116,2.157,IVORY,2,false)
  step_band(x,9.25,.182,1.893,LIME)
  step_band(x,13.416,.182,1.884,LIME)
  for y in [5.901,8.868,13.021]:
   box(x,y,.096,1.542,.484,.125,IVORY)
   relief(x,y,.217,.202,bronze)
  for k in S:
   box(x+.644*k,6.142,.177,.138,.34,.337,bronze)
   for j in 3:
    var xx=x+k*(.143+.19*j)
    relief(xx,10.236,.195,.116,bronze)
    arc(xx,10.232,.189,.14,.151,.018,IVORY,PI,TAU)
  grill(x,6.617,.413,1.437,.308)
 for i in 10:
  var x=.396+(L-.792)*i/9.
  box(x,14.61,.111,.809,.659,.126,IVORY)
  box(x,14.61,.186,.692,.529,.065,DARK if i in [3,5] else PINK)
  box(x-.435,14.673,.168,.141,.765,.228,bronze)
 for y in [10.513,14.083,15.175]:step_band(L*.5,y,.114,L,IVORY)
 for k in 27:box(.218+.353*k,10.177,.128,.097,.225,.21,LIME)
 # Main facade and side return at the corner of the passage.
 var old=f
 f=f*Transform3D(Basis(Vector3.UP,PI*.501),Vector3(L,0.,.0))
 for y in [5.503,10.513,14.083]:step_band(8.013,y,.116,16.021,IVORY)
 for x in [4.131,7.576,10.977,13.958]:
  for y in [7.659,11.812]:sash(x,y,1.11,2.151,IVORY)
  display(x,.087,1.704,2.114,.637)
 f=old

func euro():
 for i in 4:
  var x=L*(.142+.234*i)
  box(x,7.922,.069,1.697,2.631,.114,IVORY)
  dot(x,9.231,.068,.846,IVORY,.118)
  arc(x,9.228,.142,.841,.841,.038,LIME)
  for y in [7.694,11.996]:
   sash(x,y,1.177,2.142,STOUT,2,false)
   for j in [-.396,-.203,.203,.396]:box(x+j,y,.291,.012,2.033,.013,ROCK)
   for j in 8:box(x,y-.789+.243*j,.292,1.066,.013,.012,ROCK)
  plaque(x,9.461,.214,["€","U","R","O"][i],.822,STOUT)
 for i in 5:
  var x=L*(.024+.237*i)
  box(x,9.868,.068,.649,8.794,.161,IVORY)
  step_band(x,14.341,.158,.694,IVORY)
  for j in 4:relief(x-.226+.146*j,13.982,.176,.1,ROCK)
  for j in 6:
   var a=x-.269+.107*j
   beam(Vector3(a,14.404,.244),Vector3(a,14.602,.235),.034,STOUT)
  if i in [0,4]:continue
  box(x,9.789,.188,.522,.117,.141,ROCK)
  box(x,9.896,.181,.646,.121,.207,LIME)
  for s in S:
   dot(x+s*.233,9.89,.297,.073,IVORY,.059)
   dot(x+s*.233,9.89,.329,.032,ROCK,.034)
  box(x,9.994,.195,.788,.089,.294,IVORY)
  for j in 7:
   var y=6.125+.559*j
   for k in 3:box(x,y,.229,.05,.334,.061,STOUT,1,k*PI/3.)
 for y in [6.508,10.726,14.561]:step_band(L*.5,y,.114,L,LIME)
 for i in range(-2,3):plaque(L*.5+.597*i,10.192,.254,"HOTEL"[i+2],.229,STOUT)
 # Three small skylights and the double sash above the right-hand window.
 var slope=.573
 for j in 4:
  var x=L*[.195,.491,.763,.852][j]
  var axis=f.basis*Basis(Vector3.RIGHT,slope)
  var p=pt(x,17.146,-3.137)
  m.box(p,Vector3(.899,.174,1.336),STOUT,1,0.,axis)
  m.box(p+axis.y*.097,Vector3(.728,.107,1.134),SLATE,2,0.,axis)
  m.box(p+axis.y*.147,Vector3(.062,.04,1.102),IRON,1,0.,axis)


static func check15(space):
 var r=EAST[2]
 var frame=Transform3D(Basis(Vector3.UP,r[4]),Vector3(r[0],r[1],r[2]))
 var paths=[]
 var good=true
 for spot in [[1.89,.37],[3.415,.37],[5.926,.29],[8.462,.37],[9.982,.37]]:
  for side in [-.29,0.,.29]:
   var x=spot[0]+side
   var row=[]
   for y in [.51,1.52,2.38]:
    var a=frame*Vector3(x,y,1.04)
    var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(a,frame*Vector3(x,y,-.19),1))
    var depth=(frame.affine_inverse()*hit.position).z if hit else -1.
    row.append(depth)
    if not hit or hit.collider.name!="MarketContact_15" or absf(depth-spot[1])>.003:good=false
   paths.append(row)
 print("TW_R15_PROFILE ",JSON.stringify(paths))
 return good

func shop15(s):
 var left=s<0.
 var x=1.89 if left else 9.982
 var entry=3.415 if left else 8.462
 var oak=Color("76432f") if left else Color("3b2521")
 # Preserve the 12 display choices per side for the adjoining shops.
 for i in 12:rng.randf_range(.119,.319)
 box(x,1.763,.078,1.104,2.52,.148,oak)
 box(x,1.758,.169,.948,2.372,.055,Color("263036") if left else Color("271d1c"))
 if left:
  for i in 3:
   var y=.792+i*.535
   box(x,y,.224,.929,.049,.119,WOOD)
   for side in S:
    var px=x+side*.211
    box(px,y+.131,.225,.245,.238,.052,PATINA)
    arc(px,y+.233,.263,.102,.164,.009,IVORY,PI,TAU)
    dot(px,y+.064,.273,.024,GILD)
  d.box(pt(x,2.775,.266),Vector3(.862,.041,.045),d.lit,f.basis.get_euler().y)
  box(x,1.753,.289,.926,2.289,.015,Color(.25,.36,.38,.26),3)
 else:
  box(x,1.713,.238,.902,2.219,.059,Color("402827"))
  for t in S:box(x+t*.21,1.763,.282,.346,1.987,.046,Color("211d1a"))
 box(x,.526,.18,1.161,.089,.323,ROCK)
 for y in [.612,1.286,2.605,3.081]:
  box(x,y,.361,1.164,.032,.031,IRON,2)
  for t in S:beam(Vector3(x+t*.533,y,.008),Vector3(x+t*.533,y,.366),.019,IRON,2)
 for j in 7:
  var u=x+(j-3)*.166
  box(u,1.929,.354,.024,2.702,.028,IRON,2)
  dot(u,3.286,.355,.033,IRON,.05)
  for y in [.71,1.287,3.081]:
   for t in S:arc(u+t*.063,y+.046,.366,.054,.072,.009,IRON,-1.15,PI*1.52)
 box(x,.206,.083,.466,.272,.061,STOUT)
 for j in 5:box(x+(j-2)*.074,.211,.125,.024,.263,.031,IRON)
 # Each commercial entrance is inside its own transom and frame.
 box(entry,1.533,.106,1.191,3.046,.2,oak)
 box(entry,1.347,.217,1.035,2.399,.051,oak.lightened(.061))
 box(entry,1.51,.252,.829,1.526,.038,Color("232426"))
 box(entry,2.765,.219,1.032,.412,.048,Color("201d1b"))
 box(entry,2.463,.245,1.206,.076,.114,oak)
 box(entry,.443,.261,.889,.398,.041,oak.darkened(.142))
 for j in 7:box(entry+(j-3)*.154,2.849,.296,.019,.666,.032,IRON)
 for t in S:beam(Vector3(entry+t*.458,2.623,.183),Vector3(entry+t*.458,2.623,.304),.023,IRON)
 for y in [2.614,3.106]:box(entry,y,.292,1.139,.032,.081,IRON)
 if left:
  for j in 3:
   for i in 3:
    var u=entry+(j-1)*.243
    var y=1.061+i*.438
    arc(u,y,.294,.117,.211,.012,IRON,0.,TAU)
    dot(u,y-.206,.305,.032,GILD)
  for t in S:box(entry+t*.352,1.498,.287,.019,1.535,.039,IRON)
 else:
  box(entry,2.815,.31,1.116,.494,.066,Color("19181a"))
  plaque(entry,2.815,.357,"PUB",.328,IVORY)
  for side in S:
   arc(entry+.124*side,1.503+.354*side,.29,.221,.291,.016,IRON,-.91,4.33)
   beam(Vector3(entry+.347*side,2.211,.29),Vector3(entry-.347*side,.806,.29),.014,IRON)
   box(entry+.347*side,1.503,.281,.022,1.489,.067,IRON)
  box(entry,1.987,.28,.811,.054,.084,oak)
 var handle=entry+s*.435
 for y in [1.124,1.421]:beam(Vector3(handle,y,.214),Vector3(handle,y,.342),.018,GILD)
 beam(Vector3(handle,1.124,.342),Vector3(handle,1.421,.342),.021,GILD)
 box(entry,.036,.235,1.272,.136,.303,ROCK)
 if not left:box(entry,.101,.21,1.252,.056,.245,ROCK)
 var sign_x=2.701 if left else 9.154
 box(sign_x,3.738,.077,3.144,.58,.181,STOUT)
 plaque(sign_x,3.738,.179,"ARTES  JUBILER" if left else "HELL’S  KUŹNIA",.216,IVORY if left else Color("d36b60"))

func jeweller():
 for x in [L*.167,L*.293,L*.521,L*.738,L*.867]:
  var middle=absf(x-L*.521)<.01
  for y in [6.545,10.919]:
   if middle and y<7.:
    sash(x,6.239,1.121,3.058,DARK_OAK,3,false)
    box(x,5.082,.302,1.119,.053,.049,DARK_OAK)
   else:sash(x,y,1.121,2.447,DARK_OAK,3,false)
  for y in [4.951,8.231]:
   if middle and y<5.:continue
   box(x,y,.086,1.447,.641,.144,IVORY)
   box(x,y,.17,1.188,.388,.086,LIME)
   for s in S:
    box(x+s*.55,y,.224,.046,.388,.068,IVORY)
    box(x,y+s*.172,.232,1.141,.041,.093,IVORY)
    if y>8.:
     box(x+s*.238,y,.256,.491,.057,.088,ROCK,1,s*.312)
     box(x+s*.238,y+.026,.29,.472,.018,.048,IVORY,1,s*.312)
   if y>8.:dot(x,y-.038,.274,.087,IVORY,.065)
 for i in 3:
  var x=L*[.23,.521,.8025][i]
  var w=2.979 if i!=1 else 1.916
  for y in [7.967,12.432]:
   box(x,y,.085,w,.428,.167,IVORY)
   box(x,y-.189,.191,w+.066,.067,.261,ROCK)
   box(x,y+.153,.228,w+.119,.081,.324,IVORY)
   step_band(x,y+.331,.184,w+.204,IVORY)
  box(x,9.614,.153,w,.098,.356,IVORY)
 for y in [13.091,13.964,14.755]:step_band(L*.5,y,.156,L,IVORY)
 # Five vents separate four fields. The inner two carry paired diamonds.
 for i in [2,3,6,9,10]:
  var x=L*i/12.
  box(x,13.509,.083,.814,.393,.152,DARK_OAK)
  box(x,13.506,.177,.727,.296,.057,Color("28211f"))
 for i in [1.,4.5,7.5,11.]:
  var pair=i>1. and i<11.
  var x=L*i/12.
  box(x,13.509,.078,1.81 if pair else .829,.396,.152,IVORY)
  for offset in ([-.415,.415] if pair else [0.]):
   for s in S:
    for t in S:beam(Vector3(x+offset+s*.283,13.507,.16),Vector3(x+offset,13.507+t*.086,.16),.017,ROCK)
 var mid=L*.519
 box(mid,4.629,.518,2.977,.178,1.031,IVORY)
 grill(mid,4.693,.984,2.879,1.126,true)
 for s in S:
  var old=f
  f=f*Transform3D(Basis(Vector3.UP,s*PI*.5),Vector3(mid+s*1.436,0.,.505))
  grill(0.,4.693,0.,.966,1.126)
  f=old
 var wood=Color("895035")
 box(mid,1.602,.091,1.526,3.072,.17,wood)
 for s in S:
  var cx=mid+s*.353
  box(cx,1.438,.184,.671,2.552,.061,wood.darkened(.21))
  for j in 3:
   var y=.582+.849*j
   box(cx,y,.218,.549,.708,.052,wood)
   for t in S:
    for u in S:beam(Vector3(cx+t*.205,y,.255),Vector3(cx,y+u*.284,.255),.028,wood.lightened(.086),1,6)
  box(mid+s*.085,1.442,.259,.052,.261,.073,GILD,2)
 for i in 4:box(mid,.091-i*.043,.419+i*.126,1.886,.112,.232,ROCK)
 for s in S:shop15(s)
 box(mid,2.921,.211,1.341,.376,.101,Color("2b2220"))
 box(mid,2.921,.281,.058,.381,.063,WOOD)
 box(mid,2.722,.174,1.408,.069,.246,STOUT)
 box(mid-1.339,2.94,.081,.234,.289,.148,IVORY)
 plaque(mid-1.339,2.94,.168,"15",.142,DARK)
 for y in [1.894,2.427]:
  box(mid-1.287,y,.082,.638,.382,.151,GILD)
  for j in 3:box(mid-1.287,y+.074-j*.078,.162,.437,.016,.02,DARK)
 beam(Vector3(L-.084,-.18,.212),Vector3(L-.084,h,.212),.072,STOUT,2)
 for j in 7:beam(Vector3(L-.084,1.12+j*2.15,.016),Vector3(L-.084,1.12+j*2.15,.213),.026,IRON)


func coffee():
 # Panelled upper storeys behind the projecting giant order.
 box(L*.5,13.994,.109,L,2.369,.297,Color("ae9474"))
 for i in 4:
  var x=L*[.146,.36,.592,.851][i]
  for y in [6.367,10.278]:
   sash(x,y,1.296,2.185,STOUT,3,false)
   box(x,y+1.236,.237,1.636,.071,.129,ROCK)
 for i in 5:
  var x=L*[.044,.249,.47,.688,.962][i]
  box(x,8.758,.108,.547,8.199,.285,IVORY)
  step_band(x,12.949,.247,.561,IVORY)
 for y in [5.146,8.358,12.677]:step_band(L*.5,y,.122,L,IVORY)
 var cx=L*.456
 # Raised round pediment and the small central crest.
 for j in 35:
  var dx=(j-17)*.161
  var dy=1.759*sqrt(maxf(0.,1.-dx*dx/7.917))
  box(cx+dx,12.745+dy*.5,.426,.166,dy,.163,OCHRE)
 arc(cx,12.721,.505,2.851,1.866,.137,IVORY)
 arc(cx,12.721,.521,2.579,1.619,.064,ROCK)
 relief(cx,13.496,.577,.397,FRESCO)
 box(L*.5,4.679,.141,L,.481,.153,Color("d89c65"))
 for i in 16:
  var x=L*(i+.5)/16.
  arc(x,4.693,.261,.287,.189,.024,FRESCO,0.,TAU)
  for j in 8:
   var a=j*PI*.25
   box(x+.132*cos(a),4.693+.091*sin(a),.258,.151,.061,.041,BRICK,1,a)
 box(L*.5,1.906,.096,L,4.528,.096,LIME)
 for i in 3:
  var x=L*(.122+.212*i)
  display(x,.197,1.932,2.135,.51)
  box(x,.491,.591,1.739,.257,.244,WOOD)
  for j in 11:
   var a=x+(j-5)*.144
   var y=.59+.064*sin(j*1.912+i*2.43)
   dot(a,y,.634,.13,Color("3e7245"),.212)
   if j%3==1:relief(a,y+.058,.749,.062,Color("a83e50"))
 door(L*.853,.109,.147,1.595,2.839,DARK_OAK,true)
 awning(L*.329,4.173,L*.636,3.516,Color("26735f"),1.387)
 plaque(L*.329,2.703,3.604,"K A W I A R N I A",.126,IVORY)
 for side in S:
  var x=L*.329+side*2.448
  plaque(x,2.711,3.607,"•     1 6     •",.109,IVORY)
  var anchor=Vector3(x,.0,1.928)
  beam(anchor,anchor+Vector3.UP*.803,.049,IRON)
  beam(anchor+Vector3.UP*.754,anchor+Vector3.UP*.837,.418,WOOD,1,15)
  for k in S:
   var p=anchor+Vector3(.636*k,0.,.062)
   beam(p,p+Vector3.UP*.479,.074,IRON)
   beam(p+Vector3.UP*.447,p+Vector3.UP*.506,.244,WOOD,1,11)
   box(p.x+.232*k,.764,p.z,.042,.523,.456,WOOD)
 for j in 3:
  var xx=L*(.211+.211*j)
  var green=Color("2b533f")
  profile(xx,.0,2.874,[[0.,.226],[.467,.343],[.533,.36]],TERRA)
  beam(Vector3(xx,.461,2.874),Vector3(xx,1.621,2.874),.044,DARK_OAK)
  for k in 6:
   var r=.37-k*.042
   var y=.437+.174*k
   profile(xx,y,2.874,[[.0,r],[.068,r*.942],[.444,.021]],green.lightened(.026*k))
   for l in 7:
    var a=l*TAU/7.+k
    var u=Vector3(xx,y+.248,2.874)
    beam(u,u+Vector3(cos(a)*r,-.219,sin(a)*r),.043,green.lightened(.014*(k+l)))
 iron_lamp(L*.672,3.107,.694)

func travel():
 # Thin masonry courses in the ground floor arcade.
 var ashlar=Color("dfd6c6")
 box(L*.5,1.869,.086,L,4.582,.144,ashlar)
 for j in 9:
  var y=.389+.424*j
  for k in 10:
   var x=L*(k+.5)*.1
   box(x,y+.213,.18,L*.1-.041,.386,.088,ashlar.lightened(.032*((j+k)%3)))
   box(x,y+.039,.19,L*.1-.053,.026,.067,ROCK)
  box(L*.5,y,.158,L,.036,.039,ROCK)
  for i in 10:box(L*(i+.187+.455*(j%2))*.1,y+.21,.166,.027,.409,.025,ROCK)
 for i in 5:
  var x=L*[.136,.273,.512,.733,.869][i]
  var w=1.261 if i!=2 else 1.447
  if i in [1,2,3]:
   var offset=.294 if i in [1,2] else .15
   if i==2:door(x,offset,.316,w,2.553,DARK_OAK,true)
   else:
    box(x,offset+1.276,.389,w+.146,2.636,.164,ROCK)
    box(x,offset+1.276,.513,w,2.551,.159,STOUT)
    arc(x,offset+2.55,.518,w*.51,w*.51,.097,ROCK)
    for side in S:
     box(x+side*.267,offset+.348,.618,.474,.546,.087,DARK_OAK)
     box(x+side*.267,offset+.348,.671,.342,.394,.071,STOUT)
    box(x-.514,offset+1.051,.689,.048,.314,.087,GILD,2)
   if i!=2:
    box(x,1.897,.621,w*.712,1.676,.039,Color("304047"))
    box(x,1.899,.654,.044,1.659,.033,STOUT)
    for k in 2:box(x,1.638+k*.552,.648,w*.707,.051,.041,STOUT)
    if i==1:plaque(x,1.657,.703,"BIURO",.121,IVORY)
   if i in [1,2]:
    for j in 3:
     var yy=.267-j*.112
     var r=.816+.119*j
     var p=pt(x,yy,.397)
     for segment in 16:
      var t=PI*segment/16.
      var u=PI*(segment+1)/16.
      var a=p+f.basis*Vector3(cos(t)*r,0.,sin(t)*r)
      var b=p+f.basis*Vector3(cos(u)*r,0.,sin(u)*r)
      m.layer(1).quad(p.lerp(a,.001),a,b,p.lerp(b,.001),Vector3.UP,ROCK)
      m.layer(1).quad(a,b,b-Vector3.UP*.13,a-Vector3.UP*.13,(a+b-p*2.).normalized(),ROCK.darkened(.127))
   else:box(x,.049,.512,w+.253,.184,.491,ROCK)
  else:
   display(x,.237,w,2.037,.747)
   display_light(x,2.173,.931,2.096,.804)
   dot(x,2.758,.391,w*.51,STOUT,.139)
   arc(x,2.778,.455,w*.529,w*.537,.079,IVORY)
  box(x,3.541,.367,.256,.373,.241,IVORY)
  if i<2:signboard(x,2.952,.583,w*.947,"LOT" if i==0 else "GROMADA",.152,Color("613741") if i==0 else PATINA,IVORY)
  sash(x,11.798,1.057,2.144,STOUT,2,false)
  sash(x,7.199,1.095,2.568,IVORY,2,false)
  grill(x,5.977,.437,1.232,.451)
  box(x,5.282,.071,1.261,.739,.156,ROCK)
  box(x,5.276,.196,1.151,.591,.128,LIME)
 for j in 3:
  var x=L*[.205,.512,.806][j]
  var w=2.241 if j==1 else 3.529
  box(x,8.759,.149,w,.408,.233,IVORY)
  step_band(x,9.083,.284,w,ROCK)
  if j==1:
   arc(x,9.154,.373,w*.487,.586,.133,IVORY)
   arc(x,9.165,.376,w*.421,.429,.083,ROCK)
  else:
   for s in S:beam(Vector3(x+w*.508*s,9.114,.356),Vector3(x,9.697,.367),.094,IVORY)
  for s in S:
   var a=x+s*(w*.5-.132)
   box(a,7.27,.227,.261,2.884,.373,LIME)
   relief(a,8.482,.429,.176,ROCK)
 for i in 21:
  var x=L*(i+.5)/21.
  box(x,14.571,.109,.281,.612,.211,IVORY)
  relief(x,14.592,.242,.112,ROCK)
  if i%4==1:box(x+.262,14.439,.139,.297,.31,.173,STOUT)
 for y in [4.714,5.799,14.018,15.123]:step_band(L*.5,y,.214,L,IVORY)
 # Chamfer and adjoining north return of the corner balcony.
 var old=f
 f=f*Transform3D(Basis(Vector3.UP,-.812),Vector3(-1.884,0.,-1.339))
 box(1.116,7.559,-.221,2.301,16.187,.615,tint)
 for y in [7.221,11.843]:sash(1.109,y,1.138,2.226,IVORY)
 arc(1.127,9.161,.292,.834,.426,.098,LIME)
 box(1.111,5.796,.712,2.299,.187,1.489,ROCK)
 grill(1.1,5.895,1.438,2.256,.981,true)
 iron_lamp(1.118,2.784,.754)
 for s in S:
  var last=f
  f=f*Transform3D(Basis(Vector3.UP,s*PI*.5),Vector3(1.1+s*1.118,0.,.755))
  grill(0.,5.895,0.,1.372,.981,true)
  f=last
 f=old*Transform3D(Basis(Vector3.UP,-1.618),Vector3(-1.658,0.,-1.565))
 for j in 7:
  var x=-1.396-j*2.601
  for y in [7.082,11.721]:sash(x,y,1.234,2.169,STOUT)
  if j==4:door(x,.052,.187,1.56,2.913,DARK_OAK)
  else:display(x,.117,1.584,1.851,.917)
 for y in [4.717,5.858,14.015]:step_band(-9.149,y,.187,18.176,IVORY)
 f=old

