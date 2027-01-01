extends "res://v660/zydowska.gd"

# Facing Rybna, lot E0B1. Tile module and motifs scaled between the six
# surviving window axes. Ridge and the party walls remain on the GML lot.
const TILE_GOLD=Color("c9a96f")
const TILE_ROSE=Color("863e39")
const TILE_MORTAR=Color("8b7854")
const BUFF=Color("ead5b4")
const CREAM_STONE=Color("eed9b7")
const FOREST=Color("23433b")

func streets(district):
 d=district
 rng.seed=220211
 address=2
 m.group="Rybna_2_E0B1"
 grades[m.group]=5.76
 plane(Vector2(268.86,-198.44),Vector2(272.24,-216.89))
 wall(19.503,10.578,TILE_GOLD,BUFF)
 box(L*.5,18.653,.246,L,1.324,.114,CREAM_STONE)
 step_band(L*.5,18.046,.319,L,BUFF)
 for k in 10:box(L*.5,6.487+k*.424,.246,L,.019,.02,CARVED)
 var spacing=L/6.
 var tile=spacing/22.
 for j in 52:box(L*.5,10.684+tile*j,.246,L,.009,.014,TILE_MORTAR)
 for k in 131:box(tile*(k+1),14.313,.247,.009,7.218,.014,TILE_MORTAR)
 for j in 7:
  var cx=j*spacing
  for k in 2:
   var row=12. if k==0 else 37.
   for ix in range(-4,4):
    var u=cx+(ix+.5)*tile
    if u<.01 or u>L-.01:continue
    for iy in range(-10,11):
     var n=absf(ix+.5)+absf(iy*.625)
     if n>4.4 and abs(iy)<9 and rng.randf()>.133:continue
     var burgundy=(n>=2.95 and n<3.96) or (absf(ix+.5)<1. and abs(iy) in [0,8,9])
     var tone=TILE_ROSE if burgundy else TILE_GOLD.darkened(rng.randf_range(.032,.19))
     box(u,10.684+tile*(row+iy+.5),.258,tile-.009,tile-.009,.021,tone)
 for i in 6:
  var x=spacing*(i+.5)
  box(x,18.584,.309,.883,.288,.089,EBONY)
  box(x,18.43,.347,.937,.054,.143,ROCK,2)
  for y in [12.885,16.441]:
   box(x,y,.328,1.822,2.411,.147,CREAM_STONE)
   plain_sash(x,y,1.473,2.108,EBONY,.455)
   box(x,y-1.153,.514,1.975,.076,.287,EBONY,2)
   box(x,y-1.616,.321,1.906,.851,.141,BUFF)
   box(x,y-1.606,.401,1.565,.602,.044,CARVED)
   box(x,y-1.566,.439,1.482,.554,.061,ALMOND)
   step_band(x,y-1.991,.343,1.94,CREAM_STONE)
  var low=level(x)
  if i in [1,4,5]:
   portal(x,1.486 if i==1 else 1.334,9.405 if i!=4 else 9.842,.197,2,EBONY if i!=5 else ALMOND)
   if i==1:
    plain_sash(x,7.99,1.301,2.689,EBONY,.563)
    box(x+.504,7.744,.722,.047,.69,.067,ALMOND,2)
  elif i==0:
   plain_sash(x,8.231,1.815,2.246,EBONY,.392)
  elif i in [2,3]:
   hatch(x,low+.126,8.679,1.813,true)
   if i==3:
    for s in S:
     for k in 4:
      beam(Vector3(x,low+.19+k*.549,.539),Vector3(x+.83*s,low+1.069+k*.549,.539),.028,FOREST,2)
   box(x,9.059,.343,1.926,.671,.123,ALMOND)
   box(x,9.059,.429,1.598,.242,.062,Color("903659") if i==3 else CARVED,2)
  if i==3:iron_lamp(x-.464,9.528,1.23)
  if i==4:
   box(x-1.048,8.793,.381,.349,.425,.069,EBONY)
   plaque(x-1.048,8.793,.432,"2",.211,IVORY)
 signboard(spacing,9.936,.382,5.208,"brafitting di claudia",.32,EBONY,IVORY)
 downpipe(.072,19.373)
 rybna_corner()
 install_fronts()

# Kapitulna 14 / plac Rybny 2. Three measured edges, one shared corner.
const SALMON14=Color("da9e94")
const CHALK14=Color("eee3cf")
const PINK14=Color("deb3a6")
const BASE14=Color("a96e61")
const DARK14=Color("371f21")

func corner_only(district):
 d=district
 address=2
 rybna_corner()
 install_fronts()

func base14(edge):
 var n=ceili(L/.504)
 box(.5*L,7.838,.143,L+.269,5.586,.193,SALMON14)
 box(.5*L,14.211,.148,L+.269,7.164,.183,CHALK14)
 for j in 9:box(.5*L,7.503+j*.365,.242,L+.279,.019,.016,BASE14)
 for j in n:
  var x=L*(j+.5)/n
  var low=level(x)-.631
  if edge==0:low=6.715
  box(x,low+.667,.254,L/n+(.227 if edge==0 else .0),1.334,.059,BASE14)
  for k in 3:
   box(x,low+1.222-.194*k,.297,L/n+(.209 if edge==0 else -.011),.183,.048,SALMON14.darkened(.164+.017*((j+k)%3)))
 for y in [10.647,17.716]:
  step_band(L*.5,y,.198,L+.429,CHALK14)
  box(L*.5,y+.095,.292,L+.548,.039,.461,CARVED)
 var body=d.barrier(pt(L*.5,7.838,.176),Vector3(L+.215,5.586,.352))
 body.basis=f.basis
 body.name="E0B2_Face_"+str(edge)

func quoin14(x,w):
 for j in 15:
  box(x,10.926+j*.444,.258,w,.438,.116,PINK14 if j%2==0 else BISQUE)

func record14(edge,storey,i,x,y,w,h,opening=false):
 var p=pt(x,y,.352)
 if opening:
  if not d.entrance_points.has("E0B2"):d.entrance_points["E0B2"]=[]
  d.entrance_points["E0B2"].append([p,f.basis.z,f.basis.x,h])
  if d.measuring:d.survey_doors.append(["E0B2",p,f.basis.z,f.basis.x,h,w,edge,i])
 if d.measuring:d.survey_bays.append(["E0B2",edge,storey,i,opening,p.x,p.z,y,w,h])

func upper14(edge,x,index):
 for j in 2:
  var y=12.472 if j==0 else 15.713
  var blind=edge==1 and index==0
  var balcony=edge==1 and j==0 and index==1
  var h=1.893 if j==0 else 1.707
  if balcony:
   h+=.548
   y-=.274
  var top=y+h*.5
  for s in S:box(x+s*.693,y,.318,.138,h+.119,.186,PINK14)
  box(x,top+.077,.318,1.522,.154,.186,PINK14)
  if not blind:
   plain_sash(x,y,1.172,h,IVORY,.347)
   record14(edge,j+1,index,x,y,1.172,h)
  else:box(x,y,.253,1.263,h,.067,CHALK14.darkened(.023))
  if not balcony:
   box(x,y-h*.5-.092,.342,1.774,.115,.394,CARVED)
   for s in S:
    box(x+s*.692,y-h*.5-.202,.319,.213,.174,.241,PINK14)
    if j==0:
     for tooth in 3:box(x+s*.692+(tooth-1)*.063,y-h*.5-.302,.347,.042,.083,.192,BASE14)
  if j==0:
   for row in 9:box(x,top+.176+row*.046,.301,1.511-.078*row,.049,.153,PINK14)
   box(x,top+.619,.356,.996,.087,.303,CARVED)
   dot(x,top+.348,.416,.105,BASE14,.11)
  else:box(x,top+.102,.393,.211,.284,.162,PINK14)

func entry14(edge,x,w,head):
 var y=preload("res://v660/promenade.gd").floor_sample(d,pt(x,0.,.857))
 var h=head-y
 var mid=y+h*.5
 record14(edge,0,0,x,mid,w,h,true)
 box(x,mid,.298,w+.158,h+.092,.132,DARK14)
 box(x,head-.301,.384,w-.135,.449,.057,EBONY)
 box(x,head-.578,.389,w,.081,.072,DARK14)
 if edge==6:
  box(x,mid-.176,.38,w-.163,h-.92,.071,Color("3a4247"))
  box(x,y+.365,.425,w,.096,.07,DARK14)
  box(x-w*.383,y+1.112,.436,.059,.399,.082,IRON)
  for k in 7:box(x+(k-3)*.153,head+.062-.007*(k-3)*(k-3),.327,.154,.093,.173,BASE14)
 else:
  for s in S:
   for j in 3:
    var hh=(h-.707)/3.
    box(x+s*w*.236,y+.077+hh*(j+.5),.373,w*.418,hh-.078,.057,Color("55332a"))
   dot(x+s*.112,y+1.078,.422,.033,GILD,.131)
  box(x-.112,y+1.055,.398,.087,.226,.083,IRON)
  beam(Vector3(x-.112,y+1.078,.479),Vector3(x-.287,y+1.078,.479),.021,GILD)
 box(x,y+.028,.403,w+.077,.082,.201,ROCK)

func grille14(x,y,w,h):
 # Clip the two families of diagonal bars to the four sides of the frame.
 var pitch=w/8.
 var rise=2.14
 for k in range(-ceili(h/(pitch*rise)),8):
  var start=maxf(0.,-pitch*k)
  var stop=minf(h/rise,w-pitch*k)
  if stop-start<.002:continue
  for s in S:
   var a=Vector3(x+s*(start+pitch*k-w*.5),y+start*rise,.437)
   var b=Vector3(x+s*(stop+pitch*k-w*.5),y+stop*rise,.437)
   beam(a,b,.012,IRON,1,6)
 for s in S:box(x+s*w*.5,y+h*.5,.436,.059,h,.061,IRON)
 for v in [y,y+h*.78,y+h]:box(x,v,.445,w,.053,.069,IRON)
 var step_size=Vector3(w+.221,.281,.721)
 box(x,y-.144,.524,step_size.x,step_size.y,step_size.z,Color("684333"))
 var step=d.barrier(pt(x,y-.144,.524),step_size)
 step.basis=f.basis
 step.name="E0B2_GrilleStep"

func street14(x,word):
 box(x,10.237,.298,.864,.192,.136,Color("213452"))
 plaque(x,10.237,.376,word,.085,IVORY)

func rybna_corner():
 rng.seed=21402
 m.group="Rybna_corner_E0B2"
 grades[m.group]=6.702
 plane(Vector2(261.51,-183.18),Vector2(268.6,-184.14))
 base14(6)
 for i in 3:upper14(6,[1.78,3.575,5.41][i],i)
 quoin14(.216,.409)
 beam(Vector3(.521,6.968,.397),Vector3(.521,17.654,.397),.074,BASE14)
 beam(Vector3(.521,17.598,.397),Vector3(.521,17.791,.322),.074,BASE14)
 for y in [7.985,10.494,13.844,16.843]:box(.521,y,.345,.175,.038,.238,BASE14)
 entry14(6,1.817,1.026,10.069)
 for i in 2:
  var x=3.673+i*1.832
  pane2(x,1.099,8.096,10.073,Color("38383a"))
  box(x,9.441,.351,1.059,.063,.071,DARK14)
  box(x,8.773,.351,.054,1.322,.071,DARK14)
  record14(6,0,i+1,x,9.0845,1.099,1.977)
 box(4.589,10.281,.301,3.043,.316,.163,Color("522332"))
 plaque(4.589,10.282,.391,"Szafa Zosi",.196,Color("eed39a"))
 # Two original fashion silhouettes and a rail of garments.
 box(2.728,8.981,.276,.679,1.582,.128,Color("946044"))
 for i in 7:
  var x=2.473+.084*i
  var y=9.514+i*.031
  beam(Vector3(x-.033,y,.352),Vector3(x+.031,y+.102,.352),.013,GILD)
  box(x,8.946,.349+.004*i,.094,1.221,.015,[BISQUE,BASE14,IVORY,EBONY][i%4],1,.084)
 beam(Vector3(2.417,9.613,.35),Vector3(3.018,9.831,.35),.024,CARVED)
 for j in 2:
  var x=4.59 if j==0 else 6.399
  var coat=EBONY if j==0 else Color("476564")
  var hat=Color("cfa387") if j==0 else EBONY
  box(x,9.066,.274,.721,1.876,.129,ROSE if j==0 else ALMOND)
  oval19(x,9.302,.344,.287,.589,DARK14)
  oval19(x,9.351,.349,.197,.311,Color("f6c6ab"))
  for side in S:oval19(x+.083*side,9.379,.354,.035,.02,EBONY)
  oval19(x,9.224,.357,.056,.018,Color("a33544"))
  oval19(x,9.686,.358,.258,.261,hat)
  box(x,9.531,.37,.681,.083,.024,hat,1,.144)
  for k in 21:
   box(x,8.179+.041*k,.357,.687-.0011*k*k,.043,.019,coat)
  for side in S:box(x+.117*side,8.809,.369,.111,.437,.018,ALMOND,1,-.4*side)
  if j==1:
   plaque(x,8.731,.39,"SZAFA",.136,IVORY)
   plaque(x,8.468,.39,"ZOSI",.145,IVORY)
 box(2.695,9.954,.277,.163,.189,.132,IVORY)
 plaque(2.695,9.953,.35,"14",.089,EBONY)
 street14(6.626,"ul. Kapitulna")
 plane(Vector2(268.6,-184.14),Vector2(268.94,-184.77))
 base14(0)
 quoin14(L*.5,L+.213)
 iron_lamp(L*.5,10.161,.982)
 profile(L*.5,10.122,.982,[[0.,.079],[.092,.162],[.128,.158]],IRON)
 beam(Vector3(.171,10.661,.448),Vector3(L*.5,10.037,.343),.011,IRON)
 var grade=level(L*.5,.519)
 profile(L*.5,grade-.129,.467,[[0.,.221],[.887,.188],[1.046,.117],[1.091,.056]],ROCK)
 d.barrier(pt(L*.5,grade+.428,.471),Vector3(.376,1.047,.376)).basis=f.basis
 plane(Vector2(268.94,-184.77),Vector2(268.4,-198.44))
 base14(1)
 for x in [5.82,8.789,L-.279]:quoin14(x,.499)
 var axes=[2.07,4.043,7.273,10.373,12.117]
 for i in 5:upper14(1,axes[i],i)
 entry14(1,7.273,1.28,10.117)
 var sill=preload("res://v660/promenade.gd").floor_sample(d,pt(11.203,0.,1.19))+.137
 pane2(11.203,1.673,sill,9.923,EBONY)
 grille14(11.203,sill,1.729,9.956-sill)
 record14(1,0,1,11.203,(sill+9.923)*.5,1.673,9.923-sill)
 box(.755,10.237,.298,.632,.247,.136,Color("263557"))
 box(.755,10.237,.369,.609,.228,.012,IVORY)
 plaque(.755,10.303,.384,"U L I C A",.047,Color("213452"))
 plaque(.755,10.201,.384,"RYBNA",.116,Color("213452"))
 box(1.121,8.529,.308,1.095,.756,.17,Color("583a32"))
 box(.867,8.718,.403,.229,.109,.023,GILD)
 var bx=axes[1]
 box(bx,10.891,.752,2.38,.164,1.186,BUFF)
 for s in S:
  var u=bx+s*1.126
  for k in 9:
   var z=.257+.137*k
   beam(Vector3(u,10.959,z),Vector3(u,11.876,z),.015,FOREST,2)
  for y in [11.013,11.783,11.876]:
   beam(Vector3(u,y,.214),Vector3(u,y,1.351),.022,FOREST,2)
 for n in 17:
  var px=bx+(n-8)*.14
  beam(Vector3(px,10.959,1.341),Vector3(px,11.876,1.341),.014,FOREST,2)
  if n%2==0 and n<16:arc(px+.07,11.459,1.337,.065,.187,.011,FOREST,0.,TAU)
 for y in [11.013,11.783,11.876]:box(bx,y,1.341,2.284,.034,.048,FOREST,2)
 for item in [[2.831,.91,-3.112,20.724],[7.455,.754,-3.302,20.636],[11.693,1.052,-3.181,20.512]]:
  var x=item[0]
  var w=item[1]
  var z=item[2]
  var top=item[3]
  box(x,(17.4+top)*.5,z,w,top-17.4,.594,BASE14)
  box(x,top,z,w+.128,.103,.692,CARVED)
  for i in 3:box(x+(i-1)*w*.271,top-.153,z+.303,.116,.118,.023,EBONY)
 downpipe(L-.149,17.713)
