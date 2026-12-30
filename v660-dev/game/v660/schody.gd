extends "res://v660/east.gd"

# Street elevations. Preserve the A768 roof and the cadastral footprint.
# Components at No. 7 are tentative, based on the visible part from Taras.
const SAND=Color("dfbd92")
const WASH=Color("ebd1ac")
const ASHLAR_BASE=Color("8b7664")
const CHERRY=Color("683e31")

func streets(district):
 d=district
 rng.seed=1103212
 address=1
 m.group="WielkieSchody_1_D892"
 grades[m.group]=5.6
 corner()
 address=4
 m.group="Krotka_4_D891"
 grades[m.group]=5.88
 krotka()
 address=24
 m.group="Krakowska_24a_D1B0"
 grades[m.group]=-7.936
 krakowska_door()
 address=7
 m.group="WielkieSchody_7_E15E"
 grades[m.group]=1.64
 slope()
 install_fronts()

func plane(a,b):
 var v=b-a
 L=v.length()
 f=Transform3D(Basis(Vector3.UP,-v.angle()),Vector3(a.x,0.,a.y))

func plaster_face(length,low,division,top):
 box(length*.5,(division+low)*.5,.293,length,division-low,.173,SAND)
 box(length*.5,(top+division)*.5,.293,length,top-division,.173,WASH)
 for y in [division,top-.394,top-.101]:
  box(length*.5,y,.371,length+.023,.151,.239,LIME)
  box(length*.5,y-.105,.356,length+.037,.076,.307,ROCK)
 for i in int(length/.391):
  box(.197+i*.391,top-.242,.481,.168,.182,.207,LIME)
 for y in [top+.041,top+.128]:
  box(.5*length,y,.378,length,.107,.301,CHERRY)
 d.barrier(pt(length*.5,(low+division)*.5,.273),Vector3(length,division-low,.334)).basis=f.basis

func high_sash(x,w):
 var y=11.954
 var b=2.295
 box(x,y,.398,w+.402,b+.469,.178,LIME)
 box(x,y,.496,w+.091,b+.096,.134,CHERRY)
 box(x,y,.579,w-.094,b-.067,.059,Color("3e4650") if x<5. else Color("575352"),2)
 for u in [-.5,.0,.5]:
  box(x+u*(w-.036),y,.628,.073,b,.064,CHERRY)
 box(x,y+.463,.632,w,.094,.069,CHERRY)
 box(x,y-1.304,.464,w+.493,.161,.358,ROCK)
 box(x,y-1.209,.581,w+.544,.058,.308,CHERRY)
 box(x,y+1.333,.512,.172,.177,.091,ROCK)

func barred(x,w,foot,head,steps=false):
 var b=head-foot
 var y=.5*(foot+head)
 box(x,y,.406,w+.183,b+.13,.118,ASHLAR_BASE)
 box(x,y,.481,w,b,.075,Color("292224"))
 box(x,.5*(foot+head),.527,w-.114,b-.114,.045,Color("393333"),2)
 if steps:
  # Lit recessed steps behind the jambs. Keep the public landing level.
  # A full tread under the capsule before the closed door.
  for i in 3:
   var z=1.462-i*.367
   var level=foot+.067*(i+1)
   box(x,level-.175,z,w-.143,.302,.367,ASHLAR_BASE)
   box(x,level-.012,z,w-.137,.024,.367,LIME)
   var tread=d.barrier(pt(x,level-.163,z),Vector3(w-.137,.326,.367))
   tread.name="ChapelStep_%d"%i
   tread.basis=f.basis
  var entrance=d.barrier(pt(x,y,.492),Vector3(w,b,.115))
  entrance.name="ChapelDoor"
  entrance.basis=f.basis
  for s in S:box(x+s*(w*.5-.06),y,.783,.147,b,.179,ROCK)
  box(x,head-.054,.779,w,.103,.288,LIME)
  for s in S:box(x+s*(w*.5-.059),y,.63,.156,b,.216,ASHLAR_BASE)
  box(x,head+.156,.771,.867,.857,.191,IRON,2)
  box(x,head+.156,.893,.742,.765,.068,LIME)
  box(x,head+.171,.946,.044,.519,.055,CHERRY)
  box(x,head+.235,.946,.324,.054,.054,CHERRY)
  display_light(x,head-.378,.884,3.312,.851)
 else:
  for j in 6:
   var u=x+(j-2.5)*w/6.
   for s in S:
    var r=w/12.
    for k in 6:
     var yy=foot+b*k/6.
     beam(Vector3(u+r*s,yy,.621),Vector3(u-r*s,yy+b/6.,.621),.012,IRON,2,5)
  box(x,head-.375,.62,w,.079,.094,IRON,2)
  box(x,y,.602,.059,b,.091,IRON,2)
 box(x,foot-.342,.668,w+.193,.566,.871,ROCK)
 box(x,foot-.035,.668,w+.214,.07,.871,LIME)
 d.barrier(pt(x,foot-.316,.668),Vector3(w+.214,.632,.871)).basis=f.basis
 if steps:
  box(x,foot-.348,1.532,w+.214,.696,.878,ROCK)
  d.barrier(pt(x,foot-.348,1.532),Vector3(w+.214,.696,.878)).basis=f.basis
  for s in S:
   box(x+s*(w*.5+.011),foot+.099,1.072,.128,.203,1.168,ASHLAR_BASE)
   box(x+s*(w*.5+.011),foot+.212,1.072,.149,.032,1.168,LIME)
   d.barrier(pt(x+s*(w*.5+.011),foot+.114,1.072),Vector3(.149,.228,1.168)).basis=f.basis
 elif address==1 and x<1.4:
  box(x,foot-.312,1.251,w+.183,.344,.302,ROCK)
  box(x,foot-.161,1.251,w+.198,.056,.302,LIME)
  d.barrier(pt(x,foot-.301,1.251),Vector3(w+.198,.336,.302)).basis=f.basis

func corner():
 plane(Vector2(207.335,-23.528),Vector2(204.265,-33.248))
 plaster_face(L,4.267,9.309,14.01)
 for u in [1.315,3.825,7.218]:high_sash(u,1.136 if u<2. else 1.311)
 barred(1.315,1.33,5.104,8.474)
 barred(3.825,1.327,5.679,8.474,true)
 barred(7.218,1.689,5.768,8.474)
 signboard(4.771,8.517,.554,.298,"1",.164,LIME,STOUT)
 box(5.463,7.52,.46,1.476,1.278,.121,IVORY)
 for k in 6:
  box(5.463,7.898-k*.151,.528,1.113 if k%2 else .863,.026,.023,ASHLAR_BASE)
 iron_lamp(8.948,8.727,.98)
 for x in [.269,L-.284]:
  beam(Vector3(x,4.647,.617),Vector3(x,8.437,.617),.078,CHERRY,2)
  beam(Vector3(x,8.437,.617),Vector3(x+.188,9.414,.648),.078,CHERRY,2)
  beam(Vector3(x+.188,9.414,.648),Vector3(x+.188,14.082,.648),.078,CHERRY,2)
 # Short arc of the rendered corner follows both cornices.
 var hinge=pt(L,0.,0.)
 for j in 12:
  var basis=f.basis*Basis(Vector3.UP,PI*.5*(j+.5)/12.)
  for spec in [[6.983,4.733,.391,SAND],[11.634,4.612,.391,WASH],[9.309,.212,.53,LIME],[13.828,.316,.538,LIME],[14.103,.155,.537,CHERRY]]:
   d.box(hinge+basis*Vector3(0.,spec[0],spec[2]-.125),Vector3(.097,spec[1],.271),d.plaster,basis.get_euler().y,spec[3])
 plane(Vector2(204.265,-33.248),Vector2(182.575,-26.738))
 plaster_face(L,4.867,9.309,14.01)
 for k in 6:
  var u=[1.83,5.16,8.513,11.947,15.46,19.711][k]
  high_sash(u,1.138)
  if k in [1,2,3,5]:
   var site=pt(u,0.,.733)
   barred(u,1.514,d.height(site.x,site.z)+.094,8.577)
 box(1.02,10.64,.742,.981,.688,.591,ROCK)
 dot(1.113,10.635,1.066,.262,STOUT)
 for k in 8:box(1.117,10.425+k*.058,1.104,.539,.018,.036,IVORY)
 iron_lamp(13.461,8.799,1.02)

func krotka():
 # A868 has a complete roof, party walls and collision in approaches.
 # Its old window and eaves projections end 0.325 m from this line.
 plane(Vector2(182.575,-26.738),Vector2(174.565,-24.608))
 var bronze=Color("80503a")
 var ochre=Color("b58862")
 box(.5*L,9.864,.302,L,9.396,.192,ochre)
 box(.5*L,7.963,.419,L,4.466,.093,Color("946146"))
 for y in [10.149,14.078,14.388]:step_band(.5*L,y,.472,L,Color("ecd1a5"))
 box(.5*L,14.539,.429,L,.134,.583,CHERRY)
 for k in 24:box((k+.5)*L/24.,14.225,.667,.113,.163,.199,LIME)
 for j in 3:
  var x=L*(j+.5)/3.
  sash(x,12.284,1.327,2.38,bronze,2,false,.529)
  box(x,10.729,.415,1.59,.396,.145,LIME)
  box(x,10.729,.496,1.434,.27,.078,ochre)
 for x in [.193,3.015,L-3.015,L-.193]:
  box(x,7.828,.479,.369,4.206,.299,Color("c69c76"))
  box(x,9.84,.522,.49,.136,.398,LIME)
  box(x,6.016,.512,.448,.753,.367,ASHLAR_BASE)
 for x in [1.617,L-1.617]:
  box(x,6.056,.472,2.484,1.192,.243,ASHLAR_BASE)
  box(x,6.654,.578,2.579,.159,.372,ROCK)
  box(x,8.118,.501,2.514,2.816,.141,STOUT)
  d.box(pt(x,8.113,.589),Vector3(2.31,2.649,.053),d.panes[0],f.basis.get_euler().y)
  box(x,8.904,.649,2.457,.113,.105,bronze)
  for s in S:box(x+s*.677,8.143,.641,.072,2.744,.103,bronze)
 var mid=L*.5
 var here=pt(mid,0.,.952)
 var foot=d.height(here.x,here.z)+.129
 door(mid,foot,.533,1.396,2.958,STOUT)
 box(mid,9.171,.527,1.537,.526,.185,bronze)
 box(mid,9.171,.634,1.387,.383,.059,Color("504643"),2)
 box(mid,foot-.305,.769,1.871,.61,.867,ROCK)
 d.barrier(pt(mid,foot-.305,.769),Vector3(1.871,.61,.867)).basis=f.basis
 d.barrier(pt(mid,7.687,.332),Vector3(L,4.887,.481)).basis=f.basis
 # Projecting trade sign in the historic view from the stairway.
 signboard(mid,9.714,.656,2.745,"KANTOR",.251,CHERRY,IVORY)
 for y in [8.829,9.558]:box(.316,y,1.033,.048,.061,1.23,IRON,2)
 box(.316,9.193,1.297,.143,.684,.671,CHERRY)
 for s in S:
  box(.316+s*.078,9.193,1.297,.019,.574,.57,LIME)
  for j in 2:
   box(.316+s*.102,9.129+j*.157,1.297,.042,.054,.336,CHERRY)
   box(.316+s*.102,9.129+j*.157,1.297+(.128 if j else -.128),.047,.139,.047,CHERRY)
 display_light(mid,9.404,1.008,3.57,.978)

func krakowska_door():
 # Door centre and sides measured on render650_696 in the imported GLB.
 # The jamb must project past the former uninterrupted 0.336 m socle.
 plane(Vector2(-288.25,197.68),Vector2(-292.39,197.82))
 var x=1.036
 var foot=-7.862
 box(x,-6.207,.337,1.632,3.407,.116,STOUT)
 for s in S:
  var leaf=x+.348*s
  box(leaf,-6.241,.427,.684,3.242,.119,CHERRY)
  box(leaf,foot+.567,.499,.526,.821,.056,STOUT)
  box(leaf,foot+.567,.542,.461,.739,.038,CHERRY)
  box(leaf,foot+2.064,.499,.536,1.924,.061,Color("26333e"),2)
  box(leaf,foot+2.542,.541,.564,.06,.053,CHERRY)
  box(x+s*.087,foot+1.097,.572,.043,.346,.083,GILD,2)
  box(x+s*.782,-6.237,.449,.157,3.277,.212,ROCK)
 box(x,foot-.239,.547,1.786,.478,.877,ROCK)
 box(x,foot-.035,.667,1.816,.07,.718,LIME)
 d.barrier(pt(x,foot-.218,.657),Vector3(1.816,.436,.738)).basis=f.basis
 d.barrier(pt(x,-6.241,.34),Vector3(1.732,3.242,.419)).basis=f.basis
 box(x,-4.491,.481,1.785,.112,.297,CHERRY)

func slope():
 # First return is uphill. The longer, slightly angled return faces Taras.
 for leg in 2:
  var pivot=Vector2(213.475,.972)
  if leg==0:plane(pivot,Vector2(210.795,-9.628))
  else:plane(Vector2(212.795,17.532),pivot)
  var bays=4 if leg==0 else 6
  var ochre=Color("edcf89")
  box(L*.5,4.545,.108,L+.012,12.328,.164,ochre)
  for y in [5.084,9.615,10.393,10.675]:
   step_band(L*.5,y,.197,L,ROCK if y<6. else LIME)
  for k in int(L/.314):
   box(.152+k*.314,10.104,.228,.106,.157,.109,LIME)
  for j in bays:
   var x=L*(j+.5)/bays
   var at=pt(x,0.,.627)
   var grade=d.height(at.x,at.z)
   var foot=grade+.159
   var top=4.449
   var opening=(leg==1 and j==4) or (leg==0 and j==0)
   var h=top-foot
   var socle=foot-.126
   box(x,(socle-1.714)*.5,.181,L/bays+.014,socle+1.714,.123,ASHLAR_BASE)
   sash(x,7.473,1.191,2.211,Color("94664e"),2,false,.319)
   box(x,5.827,.224,1.655,.792,.129,ROCK)
   box(x,5.827,.295,1.421,.581,.075,ochre)
   step_band(x,8.847,.359,1.751,LIME)
   if opening:
    door(x,foot,.324,1.406,minf(3.18,h),STOUT)
    box(x,foot-.347,.482,1.829,.696,.996,ROCK)
    box(x,foot-.031,.531,1.887,.088,1.028,LIME)
    d.barrier(pt(x,foot-.339,.485),Vector3(1.831,.687,.997)).basis=f.basis
    signboard(x+.995,foot+2.25,.354,.331,"7",.147,LIME,STOUT)
   elif leg==1 and j in [0,1,2]:
    var span=[.878,1.475,2.219][j]
    var sill=maxf(foot+.366,1.209 if j==2 else .651)
    var opening_h=top-sill
    box(x,(top+sill)*.5,.242,span+.16,opening_h+.175,.13,CHERRY)
    box(x,(top+sill)*.5,.318,span-.09,opening_h-.096,.059,Color("34353c"),2)
    for s in S:
     box(x+s*(span*.5+.109),(top+sill)*.5,.341,.171,opening_h+.321,.349,ROCK)
    box(x,top-.489,.388,span,.067,.111,CHERRY)
    box(x,sill-.067,.356,span+.393,.134,.418,LIME)
    if j==2:
     for s in S:box(x+s*.369,(top+sill)*.5,.373,.062,opening_h,.089,CHERRY)
     display_light(x,top-.263,.623,2.8,.433)
    elif j==0:grill(x,sill,.463,span,opening_h)
   else:
    var rise=minf(2.093,h-.379)
    sash(x,top-.5*rise,1.239,rise,CHERRY,2,false,.319)
    grill(x,top-rise,.577,1.314,rise)
  var toe=pt(.127,0.,.344)
  beam(Vector3(.127,d.height(toe.x,toe.z)+.147,.419),Vector3(.127,10.683,.419),.071,CHERRY,2)

