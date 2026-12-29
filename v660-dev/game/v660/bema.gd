extends "res://v660/switezianka.gd"

# Bema 20: the gallery's exterior photograph resolves the shop front,
# not the whole block. The shop occupies the middle cadastral segment
# provisionally. Number 18 is separate and has no confirmed photograph.
const OAK=Color("955634")
const LIGHT_OAK=Color("b67b50")
const GRANITE=Color("878487")
const WINE=Color("704544")
const PLASTER_GREY=Color("a7a5a2")
const MOSS=Color("465534")

func streets(district):
 d=district
 rng.seed=201624
 m.group="Bema_20_D277"
 grades[m.group]=-6.63
 address=20
 gallery()
 m.group="Bema_16_CEA4"
 grades[m.group]=-6.654
 address=16
 cream_house()
 m.group="Brodzinskiego_D64C"
 grades[m.group]=5.05
 address=0
 medallions()
 m.group="Bema_18_D400"
 grades[m.group]=-6.657
 address=18
 gate18()
 m.group="Bema_12_D4D1"
 grades[m.group]=-6.498
 address=12
 meander12()
 install_fronts()
 return 5

func gallery():
 plane(Vector2(-56.81,228.72),Vector2(-74.07,230.39))
 wall(-3.586,-3.84,BUFF,Color("d4c3ae"))
 var base=level(10.85,.54)
 box(L*.5,base-.17,.276,L,1.176,.126,GRANITE)
 for x in [1.32,3.951,6.636,14.379,16.202]:
  trimmed(x,level(x)+1.528,.367,1.126,1.319,false,BROWN)
 # Three individual granite sills. Offset the doors and jambs
 # independently so the glass does not cross the oak mullions.
 var left=8.489
 var span=1.583
 var sill=base+.163
 var head=-4.034
 var tall=head-sill
 var middle=(sill+head)*.5
 var center=left+span*1.5
 box(center,middle,.364,span*3+.256,tall+.19,.172,OAK)
 box(center,head+.088,.473,span*3+.36,.176,.262,OAK)
 box(center,head+.024,.609,span*3+.347,.028,.034,LIGHT_OAK)
 for j in 4:
  var x=left+j*span
  box(x,middle,.546,.349,tall,.27,OAK)
  box(x,middle,.683,.233,tall-.137,.024,LIGHT_OAK)
  box(x,middle,.701,.216,tall-.157,.017,OAK)
  box(x,sill-.233,.554,.37,.467,.308,GRANITE)
 for j in 3:
  var x=left+(j+.5)*span
  box(x,middle,.463,1.243,tall,.086,EBONY)
  d.box(pt(x,middle,.524),Vector3(1.128,tall-.11,.037),d.panes[0],f.basis.get_euler().y)
  box(x,sill-.185,.655,1.215,.369,.539,GRANITE)
  box(x,sill-.024,.657,1.221,.049,.574,CHALK)
  if j==2:
   box(x-.492,sill+1.156,.602,.025,.79,.07,LIGHT_OAK,2)
   plaque(x-.175,sill+1.435,.56,"Galeria\nBema20",.108,MILK)
   continue
  beam(Vector3(x,sill,.748),Vector3(x,sill+.396,.748),.137,GRANITE,1,16)
  for t in 9:
   var a=t*2.399
   var tip=Vector3(x+.124*cos(a),sill+.605+t*.025,.748+.111*sin(a))
   beam(Vector3(x,sill+.361,.748),tip,.009,MOSS)
   for h in [0.,.094]:
    dot(tip.x,tip.y-h,tip.z,.047+(.011 if t%2 else 0.),MOSS,.076)
  if j==1:
   # Original abstract exhibition card, with no imported artwork.
   box(x,sill+1.579,.561,.719,.914,.026,MILK)
   for k in 6:
    box(x-.284+k*.113,sill+1.645,.58,.111,.665,.013,[PLASTER_GREY,WINE,EBONY,MOSS,GRANITE,OAK][k])
   plaque(x,sill+1.224,.593,"WYSTAWA",.067,EBONY)
 d.barrier(pt(center,middle,.504),Vector3(4.99,tall,.366)).basis=f.basis
 for x in [left+.5*span,left+1.5*span]:
  d.barrier(pt(x,sill+.194,.75),Vector3(.269,.39,.272)).basis=f.basis
 downpipe(.136,-3.641)
 downpipe(L-.265,-3.641)

func cream_house():
 # The junction visible on the photograph of No.14 fixes the gate,
 # cream renders, simple sills, narrow surrounds and the iron emblem.
 plane(Vector2(-24.73,222.35),Vector2(-41.01,226.53))
 wall(4.294,-2.841,Color("f0e2bd"),Color("e1d5bc"))
 box(L*.5,-6.459,.273,L,.983,.157,TRIM)
 for j in 6:
  var x=1.382+j*(L-2.764)/5.
  for y in [-1.125,2.403]:
   trimmed(x,y,.372,1.162,2.053,false,MILK)
   for s in S:box(x+s*.614,y,.447,.072,2.27,.064,BUFF)
   box(x,y+1.118,.477,1.299,.086,.083,BUFF)
   box(x,y-1.071,.55,1.467,.061,.274,TRIM)
  if j:
   trimmed(x,-4.764,.371,1.278,1.963,false,MILK)
 step_band(L*.5,.549,.371,L,BUFF)
 step_band(L*.5,3.983,.347,L,MILK)
 portal(1.363,1.963,-3.863,.087,1,EBONY)
 dot(1.363,-3.48,.424,.198,EBONY)
 for side in S:
  arc(1.363+side*.176,-3.471,.465,.128,.138,.043,EBONY)
 box(1.363,-3.69,.438,.589,.041,.087,EBONY)
 box(.233,-4.34,.392,.303,.24,.051,EBONY)
 plaque(.233,-4.34,.433,"16",.139,MILK)
 downpipe(L-.277,4.031)

func medallions():
 # Photo looking along Brodzinskiego past the brick corner at Walowa 24.
 plane(Vector2(252.13,-283.58),Vector2(250.98,-268.42))
 wall(18.434,9.156,PLASTER_GREY,WINE)
 step_band(L*.5,17.119,.333,L,BUFF)
 step_band(L*.5,18.212,.372,L,TRIM)
 box(L*.5,5.034,.254,L,.973,.128,TRIM)
 for j in 5:
  var x=1.632+(L-3.264)*j/4.
  box(x,17.654,.311,.754,.507,.145,TRIM)
  box(x,17.654,.396,.614,.359,.059,EBONY)
  for y in [11.168,15.095]:
   var balcony=j==1 and y<13. or j==2 and y>13.
   var h=2.879 if balcony else 2.213
   var mid=y-(h-2.213)*.5
   var frame=Color("edc65e") if y>13. else BUFF
   box(x,mid,.324,1.776,h+.296,.17,frame)
   plain_sash(x,mid,1.303,h,MILK,.457)
   for s in S:box(x+s*.819,mid,.483,.121,h+.267,.143,MILK)
   step_band(x,y+1.276,.472,1.982,BUFF)
   if y<13.:
    box(x,y+1.46,.536,.367,.328,.096,GRAIN,1,.785)
    for s in S:dot(x+s*.568,y+1.466,.508,.096,BUFF)
   if balcony:
    var deck=mid-h*.5-.057
    parapet(x,deck,2.317,1.421,false)
    for s in S:
     box(x+s*.76,deck-.367,.772,.21,.339,.677,TRIM)
     box(x+s*.598,deck+.862,1.477,.914,.205,.211,BROWN)
     for b in 12:
      var bx=x+s*.598+(b-5.5)*.069
      dot(bx,deck+1.016+rng.randf_range(-.039,.098),1.541,.093,MOSS,.119)
      if b%2:dot(bx,deck+1.091,1.607,.054,Color("b74348"))
   else:box(x,y-1.159,.544,1.918,.127,.391,TRIM)
  var foot=level(x)+.106
  var spring=7.682
  var mid=(spring+foot)*.5
  box(x,mid,.373,1.818,spring-foot,.169,BROWN)
  d.box(pt(x,mid,.481),Vector3(1.677,spring-foot-.127,.036),d.panes[0],f.basis.get_euler().y)
  fan_head(x,spring,.468,.916,EBONY)
  arc(x,spring,.529,.974,.974,.102,BUFF)
  for s in S:box(x+s*.97,mid,.517,.118,spring-foot,.156,BUFF)
  box(x,spring,.516,1.849,.089,.129,BROWN)
  box(x,mid,.523,.065,spring-foot,.057,EBONY)
  if j==2:
   box(x+.132,foot+.98,.614,.046,.388,.092,LIGHT_OAK,2)
   box(x,foot-.147,.621,1.906,.294,.609,TRIM)
  if j<4:
   var axis=x+(L-3.264)/8.
   for y in [8.387,15.959]:
    dot(axis,y,.373,.435,BUFF,.148)
    dot(axis,y,.481,.337,WINE if y<9. else PLASTER_GREY,.08)
    dot(axis,y,.54,.173,GRAIN,.069)
    for k in 8:dot(axis+.219*cos(k*PI/4.),y+.219*sin(k*PI/4.),.568,.049,MILK)
 downpipe(.182,18.34)
 downpipe(L-.28,18.34)


func gate18():
 # Bema 18. The building outline and brown gate with intercom are
 # confirmed. Axis and joinery are provisional until a street photo.
 plane(Vector2(-41.01,226.53),Vector2(-56.81,228.72))
 var x=L*.5
 var y=level(x,.533)
 var top=y+2.886
 for side in S:
  var post=x+side*1.229
  box(post,y+1.451,.235,.204,2.918,.202,BUFF)
  box(post,y+.222,.271,.256,.522,.247,TRIM)
  step_band(post,top-.116,.307,.376,GRAIN)
 box(x,top+.011,.256,2.712,.179,.233,BUFF)
 portal(x,2.201,top-.076,.092,1,Color("62412e"),false,.282)
 box(x+1.224,y+1.373,.395,.168,.298,.092,EBONY)
 box(x+1.224,y+1.419,.449,.121,.113,.028,GRANITE,2)
 for k in 3:box(x+1.224,y+1.303+.027*k,.45,.114,.019,.019,MILK)
 box(x-1.534,y+2.181,.289,.379,.277,.072,Color("273b60"))
 plaque(x-1.534,y+2.18,.343,"18",.159,MILK)

func meander12():
 # Only the last pier and the border survive in the photo of No.14.
 plane(Vector2(28.51,194.97),Vector2(-4.65,213.16))
 var x=L-1.621
 box(x,-2.987,.333,3.221,7.598,.096,Color("d4ac66"))
 box(x,-6.483,.431,3.221,1.261,.184,Color("938273"))
 box(x,-2.947,.434,3.221,.367,.117,MILK)
 step_band(x,-2.685,.493,3.25,GRAIN)
 for k in 13:
  var left=x-1.59+k*.244
  var red=Color("99442c")
  box(left+.119,-2.829,.504,.245,.031,.024,red)
  box(left+.012,-2.944,.504,.031,.247,.024,red)
  box(left+.101,-3.058,.504,.191,.031,.024,red)
  box(left+.195,-2.982,.504,.031,.164,.024,red)
  box(left+.131,-2.917,.504,.123,.032,.024,red)
  box(left+.087,-2.956,.504,.033,.098,.024,red)
 downpipe(L-.149,.86)
