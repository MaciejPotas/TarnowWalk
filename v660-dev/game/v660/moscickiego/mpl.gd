extends "res://v660/moscickiego/fronts.gd"

# Mościckiego 14. Front, chamfer, and the long return on Malczewskiego.
# The attic vents sit above the fourth row of full-height windows.
const OCHRE=Color("c68e53")
const SAND=Color("edc995")
const PALE=Color("f4dfbb")
const BASE=Color("885534")
const IRON=Color("642d29")
const SPOUT=Color("af5731")
const COURSE=Color("a38368")
const SHADE=Color("463731")
var y0

func build(scene,datum):
 d=scene
 key="D7F4"
 m.group="MOS_D7F4"
 y0=datum
 plane(-327.44,30.08,-345.26,34.44)
 face([2.07,5.46,8.74,12.44,16.05],0)
 plane(-345.26,34.44,-347.,37.25)
 face([span*.5],1)
 crown(span*.5,y0+18.47)
 plane(-347.,37.25,-340.67,63.71)
 face([2.,5.47,8.27,11.07,13.87,16.31,19.1,22.17,25.19],2)
 plane(-340.54,63.67,-339.52,68.21)
 face([span*.5],3)
 var node=GEO._add(d,m.group,m.bake()[m.group],0.)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 print("TW_MOS D7F4 ",datum," ",d.entrance_points.get(key,[]).size())

func face(bays,part):
 var c=span*.5
 var top=y0+18.28
 var foot=WALK.floor_sample(d,pt(c,0.,.61))
 var belt=y0+4.29
 box(c,y0+11.17,.089,span,14.18,.096,OCHRE)
 box(c,belt-2.95,.095,span,5.91,.132,BASE.darkened(.29))
 box(c,y0-.35,.136,span,2.52,.118,Color("765545"))
 for i in 8:
  box(c,belt-.224-i*.431,.153,span,.407,.084,BASE.lightened(.009*(i%3)))
 for band in [[4.29,.17,.326,COURSE],[4.42,.091,.272,SAND],[8.65,.103,.188,SAND],
              [14.75,.142,.173,SAND],[16.29,.094,.218,PALE],[16.47,.182,.276,SAND],
              [17.54,.122,.277,SHADE],[17.71,.19,.433,IVORY],[17.88,.113,.616,PALE],
              [18.06,.232,.668,COURSE],[18.218,.102,.744,PALE],[18.331,.089,.799,SHADE]]:
  box(c,y0+band[0],band[2]*.5-.013,span+.029,band[1],band[2],band[3])
 var teeth=roundi(span/.192)
 for i in teeth:box((i+.5)*span/teeth,top-.831,.219,.102,.137,.129,SAND)
 if part!=1:
  var divisions=[span-.351] if part==3 else [.351,span-.351]
  if part==2:divisions.append_array([3.974,15.11,23.68])
  for x in divisions:
   for win in bays:
    if absf(x-win)<1.17:push_error("Pier overlaps opening "+str([part,x,win]))
  for x in divisions:
   pier(x)
  # Surveyed finials sit over the eaves independently of the pilasters.
  if part==0:
   for x in [.80,7.43,10.08,17.80]:finial(x)
  if part==2:
   for x in [.43,4.69,8.39,11.41,14.28,17.72,26.67]:finial(x)
  if part==3:finial(span-.47)
  for i in bays.size():
   var x=bays[i]
   if part==2 and i==5:
    portal(x)
   else:
    var height=2.24
    window(x,belt-1.812,1.43 if part!=2 or i!=0 else 1.87,height,0,false)
    vent(x,foot+.52)
   for level in range(1,4):
    var wide=part==2 and i==0
    var access=(part==0 and i==2 and level==2) or (part==2 and i==7 and level==1)
    var w=2.02 if wide else 1.46
    window(x,y0+[0.,6.38,10.22,14.17][level],w,2.31,level,access)
    if level==3 and ((part==2 and i in [1,2,3,4,6,7]) or (part==0 and i==0)):
     cooler(x,y0+13.2,w)
    if level==2 and part==2 and i==3:cooler(x,y0+9.25,w)
   if part!=3:
    box(x,top-1.24,.155,1.,.51,.118,SAND)
    box(x,top-1.24,.231,.737,.373,.061,SHADE.darkened(.41))
   var a=x+.52
   var b=bays[i+1]-.52 if i+1<bays.size() else span-.55
   if b-a>.64:festoon(a,b,top-1.)
  festoon(.53,bays[0]-.53,top-1.)
  if part==0:balcony(8.74,y0+8.78,2.91,1.14,IRON)
  if part==2:
   balcony(22.25,y0+4.65,9.74,1.12,SHADE)
   box(.451,foot+2.55,.227,.768,.246,.074,Color("2a4163"))
   kana_label("MALCZEWSKIEGO",.451,foot+2.55,.271,.00129,WHITE)
   scrolled_pediment(22.21,top+.138,8.42,1.78)
  for x in ([span-.923,.89] if part==0 else ([3.484,12.422] if part==2 else [span-.93])):
   pipe(x,top)
 else:
  window(c,belt-1.812,1.52,2.25,0,false)
  vent(c,foot+.52)
  for i in 3:
   var y=y0+[4.65,8.78,12.69][i]
   window(c,y+1.39,1.42,2.64,i+1,true)
   balcony(c,y,2.72,1.053,COURSE if i==1 else IRON)
  festoon(.13,c-.095,top-1.)
  festoon(c+.095,span-.13,top-1.)

func vent(x,y):
 var floor0=-INF
 for dx in [-.48,0.,.48]:
  floor0=maxf(floor0,WALK.floor_sample(d,pt(x+dx,0.,.367)))
 var limit=y0+1.12
 var h=minf(.624,limit-floor0-.065)
 if h<.42:push_error("Sunken clinic vent "+str([pt(x,y,0.),floor0,h]))
 y=clampf(y,floor0+.062+h*.5,limit-h*.5)
 box(x,y,.19,.946,h,.143,COURSE)
 box(x,y,.268,.812,h-.119,.027,SHADE)
 for i in 8:box(x-.343+i*.098,y,.291,.022,h-.11,.025,STONE)
 for j in 3:box(x,y+(j-1)*h*.228,.307,.829,.021,.022,STONE)

func pipe(x,top):
 var ground=WALK.floor_sample(d,pt(x,0.,.32))
 tube(Vector3(x,top-.53,.324),Vector3(x,ground+.12,.324),.073,SPOUT,2)
 for i in 9:
  var y=top-.94-i*1.92
  tube(Vector3(x,y,.324),Vector3(x,y+.051,.324),.086,COURSE,2)
 tube(Vector3(x,ground+.12,.324),Vector3(x,ground+.071,.435),.072,SPOUT,2)

func window(x,y,w,h,level,access):
 var trim=PALE if level>0 else COURSE
 if access and level==2:h=2.72
 if access and level==1:h=2.82
 var sill=y-h*.5
 var head=y+h*.5
 box(x,y,.153,w+.329,h+.281,.102,trim)
 box(x,y,.215,w+.121,h+.093,.064,SHADE)
 glazing(x,y,.257,w,h,int(x*13+level)%7==0)
 for s in BOTH:
  box(x+s*(w*.5-.029),y,.292,.068,h,.079,WHITE)
  box(x,y+s*(h*.5-.033),.292,w,.066,.079,WHITE)
 box(x,head-.652,.304,w,.083,.086,WHITE)
 if w>1.8:
  for s in BOTH:box(x+s*w*.23,y,.296,.074,h,.074,WHITE)
 else:box(x,y-.331,.301,.076,h-.664,.102,WHITE)
 if access:
  box(x,sill-.022,.269,w+.126,.062,.27,SHADE)
  return
 box(x,sill-.106,.222,w+.47,.133,.436,COURSE)
 box(x,sill-.021,.287,w+.53,.047,.421,SHADE)
 if level in [1,2]:
  for s in BOTH:
   box(x+s*w*.439,sill-.337,.221,.161,.371,.224,SAND)
   box(x+s*w*.439,sill-.226,.29,.221,.14,.208,IVORY)
  m.ring(pt(x,sill-.35,.216),normal,.118,.043,IVORY,1,16)
 if level==1:
  box(x,head+.21,.207,w+.39,.462,.197,COURSE)
  box(x,head+.481,.233,w+.623,.116,.398,SAND)
  box(x,head+.56,.266,w+.737,.058,.42,SHADE)

func balcony(x,y,w,depth,tone):
 var edge=depth+.19
 box(x,y-.115,.144+depth*.5,w+.161,.197,depth+.13,COURSE)
 box(x,y-.01,.144+depth*.5,w+.201,.043,depth+.19,SHADE)
 var sides=ceili(w/.154)
 for i in sides+1:
  var offset=w*(i/float(sides)-.5)
  box(x+offset,y+.516,edge,.021,.992,.025,tone)
 for h in [.084,.218,.861,1.01]:
  box(x,y+h,edge,w+.054,.029,.041,tone)
  for s in BOTH:box(x+s*w*.5,y+h,edge-depth*.5,.029,.032,depth,tone)
 for s in BOTH:
  for i in 6:box(x+s*w*.5,y+.51,edge-.16*(i+1),.023,.99,.023,tone)
 var panels=maxi(2,roundi(w*.94))
 for j in panels:
  var xc=x+w*((j+.5)/panels-.5)
  for h in [.383,.693]:
   m.ring(pt(xc,y+h,edge+.016),normal,.134,.016,tone,2,12)
 for i in panels+1:
  var q=x+(w-.456)*(i/float(panels)-.5)
  box(q,y-.371,.531,.197,.311,.66,COURSE)
  box(q,y-.528,.352,.162,.178,.317,SAND)

func cooler(x,y,w):
 var xc=x+.095
 box(xc,y,.521,.843,.501,.361,IVORY)
 box(xc,y-.277,.543,.936,.052,.553,SHADE)
 m.tube(pt(xc-.138,y,.695),pt(xc-.138,y,.724),.195,SLATE,1,16)
 for j in range(1,5):m.ring(pt(xc-.138,y,.736),normal,j*.042,.009,STONE,1,14)
 for j in 4:box(xc+w*.181,y+.035*j,.708,.15,.014,.025,STONE)

func pier(x):
 box(x,y0+10.38,.171,.595,11.86,.22,SAND)
 for j in 5:box(x+(j-2)*.096,y0+12.39,.286,.043,7.13,.061,COURSE)
 for y in [4.67,8.52,16.14,16.343]:
  box(x,y0+y,.254,.782,.153,.293,PALE)
 box(x,y0+17.,.193,.697,.854,.224,SAND)
 m.ring(pt(x,y0+17.01,.324),normal,.209,.037,COURSE,1,14)

func finial(x):
 box(x,y0+18.641,.107,.52,.591,.507,COURSE)
 box(x,y0+18.942,.115,.61,.094,.561,SAND)
 for j in range(-4,5):
  var y=y0+19.218+j*.051
  m.tube(pt(x,y-.026,.117),pt(x,y+.026,.117),sqrt(.055-j*j*.0026),COURSE,1,12)

func festoon(a,b,y):
 if b-a<.37:return
 var prev=Vector3(a,y,.19)
 for i in range(1,13):
  var t=i/12.
  var p=Vector3(lerpf(a,b,t),y-1.42*t*(1.-t),.19)
  tube(prev,p,.043,SAND)
  if i%2:box(p.x,p.y-.013,.203,.093,.132,.093,PALE,.5-t)
  prev=p

func scrolled_pediment(x,y,w,h):
 for j in 32:
  var u=(j+.5)/32.-.5
  var dy=(.068+cos(PI*u)**2)*h
  box(x+u*w,y+dy*.5,.094,w/32.+.003,dy,.264,OCHRE)
  for sign0 in [0.,1.]:
   var start0=Vector3(x+w*(j/32.-.5),y+h*(.068+sin(PI*j/32.)**2)+sign0*.097,.241)
   var end0=Vector3(x+w*((j+1)/32.-.5),y+h*(.068+sin(PI*(j+1)/32.)**2)+sign0*.097,.241)
   tube(start0,end0,.066,PALE if sign0 else COURSE)
 if w>4.:
  m.tube(pt(x,y+h*.57,.138),pt(x,y+h*.57,.264),.483,COURSE,1,32)
  m.ring(pt(x,y+h*.57,.281),normal,.443,.078,IVORY,1,28)
  m.ring(pt(x,y+h*.57,.281),normal,.308,.038,SAND,1,24)
 else:m.ring(pt(x,y+h*.57,.281),normal,.366,.086,IVORY,1,22)

func crown(x,y):
 box(x,y+.424,.048,span,.993,.306,OCHRE)
 box(x,y+.94,.056,span,.085,.408,SHADE)
 for s in BOTH:
  box(x+s*.491,y+.68,.219,.233,1.4,.334,IVORY)
  box(x+s*.49,y+1.25,.25,.297,.102,.382,PALE)
  m.ring(pt(x+s*.815,y+.233,.284),normal,.217,.078,COURSE,1,16)
  tube(Vector3(x+s*.522,y+.714,.289),Vector3(x+s*1.03,y+.374,.289),.098,SAND)
 box(x,y+.699,.128,1.112,1.289,.307,SHADE)
 box(x,y+.624,.312,.617,.824,.084,SAND)
 for i in 12:
  var a=PI*i/12.
  var b=PI*(i+1)/12.
  tube(Vector3(x+cos(a)*.387,y+.918+sin(a)*.346,.369),
   Vector3(x+cos(b)*.387,y+.918+sin(b)*.346,.369),.074,IVORY)
 box(x,y+1.353,.224,1.512,.145,.548,COURSE)
 scrolled_pediment(x,y+1.424,1.547,.39)

func portal(x):
 var foot=entrance(x,.221,1.743,3.126)
 box(x,foot+1.287,.192,2.064,2.653,.212,COURSE)
 box(x,foot+.007,.363,2.071,.058,.466,STONE)
 box(x,foot+1.245,.301,1.712,2.56,.117,SHADE)
 for i in 20:
  var offset=(i-9.5)*.084
  var dy=sqrt(.852**2-offset**2)
  box(x+offset,foot+2.469+dy*.5,.302,.0843,dy+.025,.113,SHADE)
 for s in BOTH:
  var leaf=x+s*.398
  box(leaf,foot+1.226,.359,.769,2.454,.084,WOOD)
  for j in 3:
   box(leaf,foot+.42+j*.78,.404,.623,.661,.037,SHADE)
   box(leaf,foot+.42+j*.78,.429,.534,.569,.029,WOOD)
  box(x+s*.093,foot+1.23,.467,.041,.32,.067,BRASS)
 for j in 16:
  var a=PI*(j+.5)/16.
  box(x+.937*cos(a),foot+2.464+.899*sin(a),.341,.209,.189,.207,SAND,a+PI*.5)
 glazing(x,foot+2.713,.392,1.32,.427)
 box(x,foot+2.723,.43,.048,.52,.061,WOOD)
 box(x-1.214,foot+2.217,.251,.291,.312,.093,Color("21436b"))
 kana_label("14",x-1.214,foot+2.217,.308,.0032,WHITE)
