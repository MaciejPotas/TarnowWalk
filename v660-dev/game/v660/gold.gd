extends "res://v660/krus.gd"
# Wałowa at Goldhammera. Position, eaves and setbacks from the
# geodetic rings D64A and DAC2. Ornament and openings follow the
# street photographs F103, F115, F117 and F118. The restaurant and
# office names are period details. The rear fenestration is inferred.
const WHITE=Color("f0eddd")
const TAUPE=Color("9e8976")
const SAND=Color("d9c9ae")
const YELLOW=Color("e4d7b6")
const CUT=Color("b8a78e")
const GRAPHITE=Color("474a4a")
const SILVER=Color("acaeac")
const GREEN=Color("345d4c")

func crossroads(district):
 d=district
 rng.seed=266202
 m.group="Walowa26_D64A"
 edge(264.42,-249.51,277.75,-247.64,4.599)
 pizzeria(4,0)
 edge(277.75,-247.64,279.88,-249.,4.599)
 pizzeria(1,1)
 edge(279.88,-249.,282.3,-262.65,4.599)
 pizzeria(4,2)
 m.group="Goldhammera1_DAC2"
 edge(294.13,-265.46,291.75,-252.4,3.752)
 offices(6,0)
 edge(291.64,-252.41,290.34,-246.76,3.752)
 offices(2,1)
 edge(290.34,-246.76,291.10,-245.90,3.752)
 offices(0,2)
 edge(291.10,-245.9,297.57,-244.96,3.752)
 offices(3,3)
 edge(297.54,-244.71,301.34,-244.20,3.752)
 offices(2,4)
 edge(301.29,-243.93,308.06,-242.68,3.752)
 offices(3,5)
 edge(308.12,-242.81,311.19,-241.73,3.752)
 offices(2,6)
 var parts=m.bake()
 for group in parts:
  var holder=MeshInstance3D.new()
  holder.name=group
  holder.mesh=parts[group]
  d.add_child(holder)
 print("TW_GOLDHAMMERA ",parts.keys())

func edge(x,z,x1,z1,y):
 line(Vector2(x,z),Vector2(x1,z1))
 f.origin.y=y
 f.origin+=f.basis.z*.153

func corn(y,h,z,dep,col):
 box(L*.5,y,z,L+.061,h,dep,col)

func datum(x):
 var pos0=pt(x,0.,.511)
 var x0=floorf(pos0.x)
 var z0=floorf(pos0.z)
 return lerpf(lerpf(d.height(x0,z0),d.height(x0+1.,z0),pos0.x-x0),
     lerpf(d.height(x0,z0+1.),d.height(x0+1.,z0+1.),pos0.x-x0),pos0.z-z0)-f.origin.y

func downpipe(x,y):
 var base=datum(x)
 beam(Vector3(x,base-.17,.276),Vector3(x,y-.384,.276),.068,GRAPHITE,2,9)
 beam(Vector3(x,y-.386,.276),Vector3(x,y-.085,.462),.066,GRAPHITE,2,9)
 for n in 6:
  box(x,base+.568+n*2.557,.258,.174,.071,.221,IRON,2)

func storefront(x,w,door,finish,mode):
 var floor0=datum(x)
 var top=3.713
 var sill=floor0-.051 if door else maxf(.492,floor0+.81)
 var h=top-sill
 var y=(sill+top)*.5
 var glass=mode==1 and not door
 box(x,y,.019,w+.239,h+.201,.196,SILL)
 box(x,y,.131,w+.092,h+.129,.181,finish)
 d.box(pt(x,y,.247),Vector3(w-.144,h-.102,.041),d.panes[int(rng.randf()<.21)] if not door else d.glass,f.basis.get_euler().y)
 box(x,top-.666,.303,w-.042,.092,.111,finish)
 box(x,sill-.083,.161,w+.279,.079,.335,TAUPE)
 if door:
  box(x,sill+.237,.302,w,.489,.119,finish)
  box(x,y,.331,.089,h,.099,finish)
  for s in S:
   beam(Vector3(x+s*.128,floor0+1.037,.459),Vector3(x+s*.128,floor0+1.41,.459),.023,GILD,2,6)
   for yy in [1.046,1.396]:
    box(x+s*.128,yy+floor0,.367,.037,.046,.183,GILD,2)
  box(x,sill+.049,.347,w+.154,.12,.329,ROCK)
 elif mode==0:
  for t in S:box(x+t*w*.164,y,.298,.061,h-.085,.085,finish)
 elif glass:
  box(x,y,.298,.047,h-.104,.081,finish)
  for k in 6:
   box(x,sill+.143+k*.282,.303,w-.119,.026,.067,TAUPE)
 if mode==1 and not door:
  for k in 8:
   box(x+(k-3.5)*w/8.,y,.319,.035,h-.062,.061,GRAPHITE,2)

func pizzeria(count,facade):
 var half=L*.5
 var blank=facade==1
 var pitch=L/count
 plaster(half,7.127,-.107,L+.124,15.46,.232,WHITE)
 plaster(half,2.073,-.044,L+.053,5.044,.158,Color("d5bd98"))
 for y in [.447,4.194,4.654,8.873,13.152]:
  corn(y,.121,.113,.265,TAUPE)
  corn(y+.092,.063,.193,.311,WHITE)
  corn(y+.144,.045,.214,.318,BASALT)
 for y in [13.827,14.499,14.672]:
  corn(y,.183,.126,.349,LIME)
  corn(y+.123,.101,.213,.503,WHITE)
 corn(14.842,.111,.259,.63,GRAPHITE)
 for i in count:
  var x=pitch*(i+.5)
  var w=1.462 if not blank else 1.109
  for level in 2:
   var y=6.565+level*4.211
   var paired=facade==0 and i in [0,count-1]
   if paired:
    for s in S:sash(x+s*.581,y,1.027,2.774,false)
    box(x,y,.228,.141,2.932,.161,WHITE)
    w=2.215
   else:
    sash(x,y,w,2.774,false)
   box(x,y-1.566,.141,w+.374,.086,.388,CUT)
   for sign0 in S:
    var post=x+sign0*(w*.5+.188)
    box(post,y,.157,.093,2.991,.151,LIME)
    box(post,y+1.399,.224,.153,.143,.161,CUT)
   if level==0:
    if blank or i==0 or i==count-1:pediment(x,y+1.612,w+.776)
    else:
     arc(x,y+1.594,.271,w*.695,.437,.069,TAUPE)
     arc(x,y+1.602,.299,w*.739,.49,.076,BONE)
     box(x,y+1.553,.187,w+.807,.084,.368,ROCK)
   else:
    step_band(x,y+1.674,.188,w+.663,BONE)
   if i>0 or blank:
    var p=x-pitch*.5+.116
    for side in S:
     box(p+side*.112,y,.138,.087,3.287,.223,BONE)
  box(x,13.542,.067,.486,.56,.117,SHADOW)
  box(x,13.545,.14,.318,.424,.04,BASALT)
  for n in 4:box(x,13.404+n*.094,.181,.35,.032,.06,TAUPE)
  var door=blank or (i==1 and facade==0)
  storefront(x,pitch*.706,door,WOOD,0)
 for n in ceili(L/.37):
  var x=(n+.5)*L/ceili(L/.37)
  box(x,14.363,.247,.152,.151,.237,WHITE)
 if facade!=2:
  var signcol=Color("31533f")
  box(half,3.916,.249,L-.249,.578,.29,BONE)
  if blank:
   plaque(half,3.921,.411,"26",.308,GRAPHITE)
   box(half,4.478,.715,1.244,.644,.122,WHITE)
   plaque(half,4.484,.783,"ŻAK",.289,Color("9c3528"))
  else:
   plaque(half-1.335,3.913,.411,"PIZZERIA    MARANTO",.377,signcol)
   box(L-1.639,4.592,.257,2.738,.493,.228,Color("982f22"))
   plaque(L-1.639,4.592,.382,"ŻAK",.251,CASING)
   canopy(half,L-.617,3.414,2.631)
   for i in 4:
    var lamp=(i+.5)*L/4.
    box(lamp,2.991,1.302,.481,.073,.161,GRAPHITE,2)
    d.box(pt(lamp,2.948,1.302),Vector3(.428,.048,.128),d.lit,f.basis.get_euler().y)
    display_light(lamp,2.844,1.302,3.22,.912)
   display_light(half-1.42,4.306,.962,4.64,.742)
   downpipe(.127,14.814)
 else:
  box(half,3.918,.237,3.598,.547,.325,Color("8b3025"))
  plaque(half,3.919,.408,"ŻAK",.276,WHITE)
  downpipe(L-.157,14.857)
  downpipe(.169,14.857)
  canopy(1.626,2.759,3.463,1.627)

func pediment(x,y,w):
 box(x,y,.178,w,.138,.306,TAUPE)
 box(x,y+.122,.246,w+.174,.106,.373,WHITE)
 for j in 9:
  var dy=(j+.5)*.045
  box(x,y+.164+dy,.168,w*(1.-dy/.409),.046,.224,LIME)
 for sign0 in S:
  var corner=Vector3(x+sign0*(w*.5+.082),y+.122,.314)
  var crest0=Vector3(x,y+.664,.314)
  beam(corner,crest0,.087,WHITE,1,6)
  beam(corner+Vector3.UP*.097,crest0+Vector3.UP*.096,.045,CUT,1,6)
 relief(x,y+.345,.307,.121,WHITE)

func canopy(x,width,y,length0):
 var count=ceili(width/.54)
 var pitch=width/count
 var far_y=y-.354*length0
 var shade=Color("30714e")
 for i in count:
  var posx=x+(i+.5-count*.5)*pitch
  var c=shade if i%2 else shade.darkened(.117)
  m.box(pt(posx,(y+far_y)*.5,.251+length0*.5),Vector3(pitch,.053,length0*1.065),c,1,.0,f.basis*Basis(Vector3.RIGHT,.341))
  box(posx,far_y-.081,.254+length0,pitch,.193,.06,c)
  box(posx,far_y-.154,.262+length0,pitch,.035,.065,LIME)
 for sign0 in S:
  var u=x+sign0*(width*.5-.107)
  beam(Vector3(u,y-.796,.234),Vector3(u,far_y-.026,.214+length0),.044,BASALT,2,7)
  beam(Vector3(u,y-.838,.212),Vector3(u,y,.212),.041,BASALT,2,7)

func offices(count,facet):
 var half=L*.5
 var stone0=Color("c4b097")
 var eaves=14.629
 if facet==2:eaves=14.113
 var frontage=facet>=3
 var backing=Color("ddd5be")
 var buffer=0.246 if facet==2 else .098
 plaster(half,(eaves-.917)*.5,-.106,L+buffer,eaves+.948,.29,backing)
 plaster(half,1.96,-.079,L+buffer,5.786,.298,stone0)
 for y in [4.402,5.11,9.338,10.276,13.886]:
  corn(y,.178,.095,.297,BONE)
  corn(y+.103,.073,.181,.341,SILL)
  corn(y+.194,.121,.156,.284,WHITE)
 corn(eaves-.268,.159,.162,.384,WHITE)
 corn(eaves-.149,.173,.207,.55,TAUPE)
 corn(eaves-.061,.084,.274,.677,GRAPHITE)
 for j in 9:
  var y=.073+.52*j
  corn(y,.039,.079,.077,TAUPE)
 for i in ceili(L/.738):
  var x=(i+.5)*L/ceili(L/.738)
  var ground=datum(x)
  var n=maxi(1,ceili((.556-ground)/.321))
  for j in n:
   var dy=(.603-ground+.216)/n
   box(x,ground-.216+dy*(j+.5),.087,L/ceili(L/.738)-.026,dy-.031,.139,CUT.darkened(.076*absf(sin(i+j))))
 if facet==2:
  var sign=Color("4b6680")
  box(half,2.38,.126,.936,1.49,.216,CASING)
  plaque(half,2.923,.249,"SATORA",.175,sign)
  var subjects=["MATEMATYKA","RYSUNEK","KURSY","JĘZYKI"]
  for j in 4:plaque(half,2.502-.189*j,.249,subjects[j],.084,GRAPHITE)
  for col in S:
   box(half+col*.423,7.283,.151,.066,3.519,.139,WHITE)
  arc(half,5.624,.147,.358,.227,.039,WHITE,PI,TAU)
  for j in 3:corn(11.147+j*.838,.057,.091,.119,CUT)
  return
 var width=L/count
 var upper=count
 var prows=4 if facet==0 else (2 if facet==5 else 1)
 for i in range(prows+1):
  var x=clampf(i*L/prows,.174,L-.174)
  stucco_post(x,facet)
 var clusters=ceili(L/.612)
 for i in clusters:
  var x=L*(i+.5)/clusters
  var w=L/clusters*.37
  var level=eaves-.916
  arc(x,level,.157,w,.336,.046,WHITE)
  box(x,level+.243,.076,w,.124,.144,CUT)
  box(x,level-.079,.146,w*1.12,.154,.211,CUT)
  box(x,level+.026,.219,w*1.22,.119,.265,WHITE)
 # Pairs on Goldhammera. Simpler single rows and an oriel on the
 # Wałowa side. Work with the real joints between roof returns.
 for i in upper:
  var projected=facet==3 and i<2
  var x=(i+.5)*width
  if facet==0:x+=(.169 if i%2==0 else -.169)
  if facet==1:x=half+(i-.5)*1.913
  if facet==3:x=[1.239,2.914,5.257][i]
  var w=minf(1.364,width*.671)
  if facet==1:w=1.451
  if projected:w=1.191
  for storey in 2:
   var y=6.917+storey*5.059
   var h=2.683 if not storey else 2.391
   var open_rail=facet==1 and storey==0
   if open_rail:
    h+=.431
    y-=.216
   var save=f
   if projected:f.origin+=f.basis.z*.523
   tall_lights(x,y,w,h,storey)
   var below=y-.5*h-.338
   if not open_rail:
    box(x,below,.089,w+.073,.291,.129,BONE)
    box(x,below,.173,w-.181,.223,.053,SAND)
   if storey==0:
    box(x,8.936,.129,.474,.486,.133,CUT)
    box(x,8.936,.203,.39,.39,.08,TAUPE)
    relief(x,8.936,.251,.166,LIME)
   f=save
 if facet==1:
  wrought(half,5.017,4.846)
  for x in [.715,half,L-.715]:
   for i in 5:
    box(x,4.532+i*.091,.194+i*.071,.312,.106,.436+i*.153,TAUPE.lightened(.071*i))
  for y in [5.401,5.727]:
   for n in 9:
    var x=half+(n-4)*.478
    arc(x,y,1.194,.153,.143,.019,IRON,0.,TAU)
 if facet==3:oriel()
 if facet in [0,1,3,5]:downpipe(.144,14.633)
 if facet==3:downpipe(L-.142,14.539)
 if facet==5:lamp()
 # Wide shopfronts are divided by dressed roughcast piers. The main
 # entrance is in the second bay on the Wałowa elevation.
 var lower=4 if facet==0 else 2 if facet in [1,3,5] else 1
 for k in lower:
  var x=(k+.5)*L/lower
  var door=(facet==4 or facet==0 and k==2)
  var w=L/lower*.622
  if facet==4:
   entrance(x,2.11)
  else:
   storefront(x,w,door,GRAPHITE,1 if facet==1 else 2)
  if not door:
   box(x,3.789,.178,w+.143,.121,.274,CUT)
   var y=maxf(1.083,datum(x)+1.126)
   if (facet==0 and k==0) or facet==6:
    box(x,1.893,.285,w-.223,1.512,.166,BONE)
    box(x,2.435,.385,w-.319,.286,.062,Color("3c6087"))
    for j in 5:
     var xx=x+(-1. if j%2 else 1.)*.095
     box(xx,2.079-j*.158,.383,w*(.583+.038*j),.063,.052,CUT)
   if facet==0 and k==1:
    box(x,1.617,.308,w-.211,.589,.086,Color("42698b"))
    plaque(x,1.617,.353,"SATORA",.177,WHITE)
 if facet==0:
  box(L-.887,3.748,.262,.826,.482,.207,CASING)
  plaque(L-.887,3.758,.374,"1",.258,GRAPHITE)
 for i in range(1,lower):
  var xx=i*L/lower
  for j in 8:
   box(xx,.789+j*.479,.164,.477,.457,.222,stone0.darkened(.129))
   for k in 5:
    var x=xx+rng.randf_range(-.152,.152)
    var y=.789+j*.479+rng.randf_range(-.176,.176)
    box(x,y,.287,.097,.097,.046,CUT,1,.659)

func stucco_post(x,facet):
 box(x,9.268,.079,.346,9.578,.206,BONE)
 for j in 8:
  var y=.779+j*.493
  var c=Color("b8a58d").darkened((j%3)*.035)
  box(x,y,.137,.371,.47,.168,c)
  for s in S:box(x+s*.128,y,.239,.045,.354,.058,LIME)
 for y in [4.799,5.285,9.031,9.564,10.103,13.459]:
  box(x,y,.148,.448,.201,.292,WHITE)
  box(x,y+.117,.231,.445,.07,.29,CUT)
 if facet==5 or facet==0:
  for i in 8:
   box(x,10.667+i*.392,.166,.419,.377,.212,LIME)

func tall_lights(x,y,w,h,stor):
 var y1=y+h*.5
 var y0=y-h*.5
 var B=Color("eae8dc")
 box(x,y,.095,w+.211,h+.067,.116,B)
 box(x,y,.157,w+.077,h+.062,.093,SHADOW)
 d.box(pt(x,y,.22),Vector3(w-.076,h-.053,.059),d.panes[int(rng.randf()<.314)],f.basis.get_euler().y)
 for n in 12:
  var t=(n+.5)/6.-1.
  var ht=.199*sqrt(maxf(.04,1.-t*t))
  box(x+t*w*.5,y1+ht*.5,.221,w/12.+.002,ht,.041,GRAPHITE,2)
 arc(x,y1,.246,w*.5,.202,.057,WHITE)
 arc(x,y1,.164,w*.5+.108,.302,.061,CASING)
 for s in S:
  box(x+s*w*.5,y,.269,.082,h+.038,.094,B)
  for n in [1,2]:
   var u=x+s*w*.158*n
   box(u,y1-.141,.269,.019,.517,.059,B)
  box(x+s*.086*w,y-.114,.261,.027,h-.217,.072,B)
 box(x,y1-.443,.285,w,.081,.099,B)
 box(x,y,.272,.072,h+.268,.089,B)
 box(x,y0,.272,w,.077,.089,B)
 box(x,y0-.126,.211,w+.259,.119,.339,B)
 box(x,y0-.049,.231,w+.301,.062,.358,BASALT)
 if stor:
  box(x,y-.531,.266,w,.029,.071,CASING)
  for s in S:box(x+s*w*.359,y-.218,.261,.031,h-.455,.074,CASING)

func entrance(x,w):
 var ground=datum(x)
 box(x,1.943,.086,w+.284,3.731,.098,SHADOW)
 box(x,1.869,.155,w-.124,3.424,.076,GRAPHITE)
 d.box(pt(x,2.156,.214),Vector3(w-.381,1.847,.039),d.glass,f.basis.get_euler().y)
 box(x,1.843,.259,.095,3.138,.079,TAUPE)
 for sign0 in S:
  box(x+sign0*w*.51,2.041,.249,.239,3.833,.455,SAND)
  box(x+sign0*.176,1.678,.357,.051,.451,.053,GILD,2)
  beam(Vector3(x+w*.452*sign0,1.136,.469),Vector3(x+w*.452*sign0,.914,1.021),.041,GRAPHITE,2)
 box(x,3.772,.261,w+.481,.561,.465,CUT)
 box(x,3.429,.269,w+.512,.134,.55,ROCK)
 for i in 3:
  var y=ground+.057+i*.108
  box(x,y,.592-i*.139,w+.429,.125,.917-.258*i,SILL)
  box(x,y+.071,.596-i*.139,w+.443,.028,.944-.258*i,LIME)

func oriel():
 var x=2.06
 var width=3.951
 box(x,9.506,.287,width,10.067,.636,YELLOW)
 for j in 6:
  box(x,3.988+j*.096,.098+j*.053,3.082+j*.169,.109,.213+j*.134,CUT.lightened(.044*j))
 for y in [4.507,5.219,9.291,10.271,13.821,14.474]:
  box(x,y,.398,width+.113,.142,.617,WHITE)
  box(x,y+.133,.482,width+.136,.092,.592,TAUPE)
 for sign0 in S:
  var u=x+sign0*(width*.5-.132)
  beam(Vector3(u,4.489,.487),Vector3(u,14.678,.487),.211,BONE,1,12)
  for n in 14:
   var y=4.632+n*.718
   beam(Vector3(u,y,.458),Vector3(u,y+.053,.458),.223,TAUPE,1,12)
  box(x+sign0*1.737,7.208,.615,.074,2.978,.126,WHITE)
  for y in [4.797,9.747]:
   box(x+sign0*.667,y,.634,.929,.307,.13,YELLOW)
   box(x+sign0*.667,y,.692,.714,.22,.077,BONE)
 # F115 shows pitched sheet-metal cheeks and a thin ridge finial.
 var tin=Color("858988")
 box(x,14.812,.262,width+.239,.683,.729,SILVER,2)
 box(x,14.711,.462,width+.371,.134,.703,GRAPHITE,2)
 for j in 22:
  var t=(j+.5)/11.-1.
  var ht=1.177+(1.-absf(t))*1.322
  box(x+t*1.479,15.024+ht*.5,-.455,.14,ht,2.989,tin,2)
 box(x,15.934,1.049,1.118,1.443,.073,GRAPHITE,2)
 for n in 8:box(x,15.35+n*.157,1.117,1.147,.054,.14,ASH,2)
 box(x,15.887,1.181,.058,1.309,.065,SILVER,2)
 for sign0 in S:
  box(x+sign0*.613,15.921,1.128,.134,1.49,.192,SILVER,2)
  box(x+sign0*.998,15.327,1.106,.102,.557,.139,SILVER,2)
  var p0=Vector3(x,17.54,1.203)
  var p1=Vector3(x+sign0*1.669,16.087,1.203)
  var ridge=Vector3.FORWARD*3.276
  var up=Vector3(sign0*.872,1.,0.).normalized()
  m.layer(2).quad(pt(p0.x,p0.y,p0.z),pt(p1.x,p1.y,p1.z),pt(p1.x,p1.y,p1.z+ridge.z),pt(p0.x,p0.y,p0.z+ridge.z),f.basis*up,GRAPHITE)
  beam(p0,p1,.099,IRON,2,8)
  beam(p0-Vector3.UP*.081,p1-Vector3.UP*.081,.064,SILVER,2,8)
  beam(p0-Vector3.UP*.174,p1-Vector3.UP*.174,.036,ASH,2,8)
  for n in 5:beam(p0+ridge*(n*.25),p1+ridge*(n*.25),.024,SILVER,2,5)
  beam(p1,p1+ridge,.082,IRON,2,7)
 beam(Vector3(x,17.461,1.093),Vector3(x,18.261,1.093),.028,BASALT,2,8)
 box(x,17.732,1.093,.165,.165,.159,GILD,2,PI*.25)
 beam(Vector3(x,17.547,1.093),Vector3(x,17.636,1.093),.121,IRON,2,8)

