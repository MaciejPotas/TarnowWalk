extends "res://v660/switezianka.gd"

# MZB photographs after renovation. Edge indices end at vertex i.
const FACES_K={"DCFA":[2,0],"DCF9":[2,4],"DCF8":[2,0]}
const SALMON=Color("dfae9a")
const UMBER=Color("563b32")
const ORANGE=Color("d48559")
const DARK_KR=Color("261c19")
const SHELL=Color("f1e4d6")

func streets(district,only=[]):
 d=district
 rng.seed=111315
 var built={}
 for row in JSON.parse_string(FileAccess.get_file_as_string("res://v660/blocks.json")):
  var key=row[0]
  if not FACES_K.has(key) or (only and key not in only):continue
  address={"DCFA":11,"DCF9":13,"DCF8":15}[key]
  m.group="Zydowska_"+str(address)+"_"+key
  grades[m.group]=row[2]
  built[key]=[]
  var points=row[1]
  for i in FACES_K[key]:
   var a=points[i-1]
   var b=points[i]
   plane(Vector2(a[0],a[1]),Vector2(b[0],b[1]))
   var top=row[2]+row[8][i]
   var rear=i!=2
   var levels=3 if address==11 or (address==13 and not rear) else 2
   built[key].append([i,snappedf(L,.001),snappedf(top,.001),levels])
   if rear:kreta_side(top)
   else:zydowska_side(top)
  if key=="DCFA":return11()
 install_fronts()
 print("TW660 Kreta ",JSON.stringify(built))

func skin(top,tone):
 var low=level(.5*L)-1.046
 box(L*.5,(top+low)*.5,.124,L,top-low,.115,tone)
 for y in [top-.208,top-.119]:
  box(L*.5,y,.195,L,.094,.111,SHELL)
 box(.5*L,top-.026,.271,L,.109,.195,UMBER)
 d.barrier(pt(.5*L,low+2.,.136),Vector3(L,4.,.123)).basis=f.basis

func sash_k(x,y,w,b,col,z=.221):
 box(x,y,z,w+.117,b+.109,.131,UMBER if col==UMBER else Color("ad9382"))
 box(x,y,z+.064,w,b,.067,col)
 d.box(pt(x,y,z+.107),Vector3(w-.127,b-.106,.03),d.panes[0],f.basis.get_euler().y)
 box(x,y,z+.149,.063,b,.049,col)
 box(x,y+.204*b,z+.151,w,.066,.049,col)
 box(x,y-.5*b-.038,z+.129,w+.136,.063,.213,UMBER)
 if col==UMBER:box(x,y-.116*b,z+.149,w,.038,.045,UMBER)

func shop_leaf(x,w,head,pane=false):
 var bottom=level(x)+(.709 if pane else .086)
 var h=head-bottom
 var cy=bottom+.5*h
 box(x,cy,.214,w+.123,h+.127,.117,DARK_KR)
 box(x,cy,.291,w,h,.067,UMBER)
 box(x,cy+.031,.351,w-.131,h-.163,.038,Color("26343c"),2)
 box(x,cy-.214,.398,w,.079,.049,UMBER)
 if pane:
  box(x,bottom-.048,.354,w+.13,.066,.29,ROCK)
 else:
  box(x,bottom+.228,.392,w-.047,.472,.06,UMBER)
  box(x-.346,cy-.017,.43,.047,.293,.059,GILD,2)
  d.barrier(pt(x,cy,.297),Vector3(w,h,.217)).basis=f.basis
  var shop_id={11:"DCFA",13:"DCF9",15:"DCF8"}[address]
  d.storefronts[shop_id]=[pt(x,cy,.398),f.basis.x,f.basis.z,w,h]

func zydowska_side(top):
 var base=level(.5*L)
 if address==11:
  skin(top,SALMON)
  roof11(top)
  for t in [.293,.729]:
   for y in [top-1.719,top-4.815]:sash_k(t*L,y,1.14,1.784,UMBER)
  shop_leaf(.191*L,1.039,base+2.581)
  shop_leaf(.465*L,.856,base+2.581,true)
  var x=.795*L
  var foot=level(x)+.059
  box(x,foot+1.069,.25,1.181,2.141,.181,UMBER)
  fan_head(x,foot+2.132,.336,.591,UMBER)
  for j in 6:
   for s in S:box(x+.268*s,foot+.237+j*.301,.354,.611,.019,.022,DARK_KR,2,s*.54)
  box(x,foot+.008,.287,1.229,.089,.37,ROCK)
  box(x,foot+1.142,.372,.038,2.211,.075,DARK_KR)
  box(x-.113,foot+1.06,.412,.153,.045,.047,GILD,2)
  d.barrier(pt(x,foot+1.12,.286),Vector3(1.195,2.24,.148)).basis=f.basis
  box(.46*L,base+.389,.205,.319,.353,.077,DARK_KR)
  for j in 4:box(.46*L-.113+.077*j,base+.389,.252,.017,.319,.026,IRON)
  box(L-.301,foot+.609,.202,.315,.347,.081,Color("ba7531"))
  box(L-.301,foot+.609,.248,.251,.275,.023,Color("b09446"))
  signboard(.19*L,base+3.031,.252,.425,"11",.129,SHELL,DARK_KR)
 elif address==13:
  skin(top,SHELL)
  var split=base+3.72
  box(.5*L,split-2.412,.191,L,4.824,.092,Color("deb492"))
  box(.5*L,split,.247,L,.114,.104,UMBER)
  for t in [.141,.354,.647,.854]:
   for y in [top-1.637,top-4.671]:sash_k(t*L,y,1.204,1.826,UMBER)
  portal(.152*L,1.074,base+2.69,.062,1,UMBER)
  portal(.352*L,1.046,base+2.69,.094,1,UMBER)
  shop_leaf(.643*L,1.29,base+2.709,true)
  shop_leaf(.853*L,1.327,base+2.709)
  box(.492*L,base+.603,.283,.914,1.148,.082,Color("3c3936"))
  box(.646*L,base+.32,.284,.297,.316,.057,DARK_KR)
  plaque(.837*L,base+3.107,.306,"WINO",.291,DARK_KR)
  downpipe(L-.32,top-.147)
 else:
  skin(top,ORANGE)
  for x in [.269*L,.709*L]:
   box(x,top-1.437,.211,1.297,1.969,.103,SHELL)
   sash_k(x,top-1.437,1.009,1.615,UMBER,.294)
  for y in [top-2.541,top-3.177]:
   box(.5*L,y,.229,L,.1,.152,ALMOND)
  portal(.202*L,.869,base+2.317,.076,1,UMBER)
  shop_leaf(.57*L,.943,base+2.317)
  shop_leaf(.811*L,.916,base+2.317,true)
  signboard(.688*L,base+2.695,.349,2.077,"ANIA",.225,Color("443039"),SHELL)
  iron_lamp(.317*L,base+2.87,.929)
  downpipe(L-.309,top-.062)

func kreta_side(top):
 var foot=level(.5*L)
 skin(top,SALMON if address==11 else (SHELL if address==13 else ORANGE))
 var axes=[.279,.721] if address!=13 else [.139,.417,.64,.854]
 for t in axes:
  var x=t*L
  if address==11:
   sash_k(x,top-7.621,1.089,1.802,SHELL)
   sash_k(x,top-3.891 if t<.5 else top-3.616,1.092,2.369 if t<.5 else 1.791,SHELL)
   box(x,top-.852,.206,.526,.611,.092,UMBER)
   box(x,top-.852,.254,.415,.509,.024,Color("483a35"))
   for j in 5:box(x,top-1.038+j*.092,.286,.442,.039,.058,IRON)
  else:sash_k(x,top-1.837,1.083,1.761,SHELL)
  if address==15 and t>.5:
   portal(x,1.136,foot+2.768,.362,2,DARK_KR)
   continue
  var sill=level(x)+.864
  sash_k(x,sill+.904,1.038,1.802,UMBER)
  grill(x,sill-.085,.513,1.214,1.978)
  if address==11:
   for s in S:
    for h in [-.054,1.893]:box(x+s*.607,sill+h,.329,.046,.048,.396,IRON)
    for h in [.352,1.459]:box(x+s*.607,sill+h,.341,.021,.022,.342,IRON)
  arc(x,sill+1.896,.516,.568,.244,.017,IRON)
  for s in S:arc(x+s*.146,sill+2.128,.515,.122,.115,.014,IRON,0.,TAU)
  box(x,sill+2.187,.516,.031,.416,.03,IRON,2)
 if address==11:balcony11(top)
 elif address!=13:downpipe(L-.327,top-.072)

static func tracks11(space):
 var routes=[]
 # Verify that the end wall exists beyond all three yard walks.
 var wall=[]
 var across=Vector3(319.585,0.,-128.308).direction_to(Vector3(325.755,0.,-129.748))
 for offset in [.883,1.204,1.584]:
  var corner=Vector3(325.755,6.6,-129.748)+across.cross(Vector3.UP)*offset
  var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(corner-across*.542,corner+across*.32,1))
  if not hit or hit.collider.name!="Lot_DCFA":return false
  wall.append(hit.position.distance_to(corner-across*.542))
 print("TW_DCFA_WALL ",JSON.stringify(wall))
 for edge in [[Vector3(328.46,0.,-141.12),Vector3(323.07,0.,-139.93)],[Vector3(328.57,0.,-119.82),Vector3(334.05,0.,-121.05)]]:
  var out=edge[0].direction_to(edge[1]).cross(Vector3.UP)
  for offset in [.986,1.241,1.595]:
   routes.append([edge[0]+out*offset,edge[1]+out*offset,59])
 return preload("res://v660/wekslarska13.gd").check_tracks(space,routes,"TW_DCFA_FOOT ")

func return11():
 plane(Vector2(325.76,-129.75),Vector2(328.57,-119.82))
 if d.measuring:print("TW_DCFA_RETURN ",JSON.stringify([f.basis.z.x,f.basis.z.z,L]))
 # Roof edge follows two different heights along the west return.
 m.layer(1).quad(pt(0.,5.,.097),pt(L,5.,.097),pt(L,17.554,.097),pt(0.,19.344,.097),f.basis.z,SALMON)
 beam(Vector3(0.,19.365,.107),Vector3(3.783,18.724,.107),.071,UMBER)
 beam(Vector3(3.783,18.724,.107),Vector3(L,17.554,.107),.071,UMBER)
 for y in [10.26,13.683]:sash_k(1.446,y,1.037,1.521,SHELL,.153)
 for y in [9.122,12.549,15.917]:
  for s in S:box(L-.298,y,.144,.054,.821,.114,IRON,1,s*.228)
  box(L-.298,y,.146,.142,.613,.141,IRON)

func balcony11(top):
 var deck=top-5.096
 var width=L-.897
 var x=L*.5
 box(x,deck-.103,.691,width+.163,.206,1.314,SALMON)
 for dx in [-.48,0.,.48]:
  box(x+width*dx,deck-.247,.721,.089,.092,1.241,IRON)
 for s in S:
  var post=x+s*width*.5
  for z in [.232,1.297]:box(post,deck+.508,z,.055,1.031,.055,IRON)
  for j in 7:box(post,deck+.52,.312+.137*j,.023,.936,.023,IRON)
  for h in [.084,1.002]:
   box(post,deck+h,.732,.04,.043,1.144,IRON)
   box(post,deck+h,.187,.117,.086,.128,IRON)
 for j in 32:box(x-width*.5+width*(j+1)/33.,deck+.529,1.297,.021,.937,.021,IRON)
 for h in [.084,1.002]:box(x,deck+h,1.297,width+.079,.041,.046,IRON)
 if d.measuring:print("TW_DCFA_BALCONY ",JSON.stringify([deck,width,top,level(x)]))
 for y in [8.98,12.32,16.158]:
  for s in S:box(.236,y,.216,.047,.769,.082,IRON,1,s*.285)
  box(.236,y,.234,.142,.528,.09,IRON)
 beam(Vector3(L-.159,level(L-.159),.274),Vector3(L-.159,top-.052,.274),.079,DARK_KR)
 for y in [6.554,9.12,12.35,15.858]:box(L-.159,y,.231,.188,.068,.186,IRON)

func roof11(top):
 # The first pitch rises by 3.43 m over 7.04 m from the street.
 for x in [.279,L-.305]:
  beam(Vector3(x,top-.081,.127),Vector3(x,top-.081,.407),.043,IRON)
 beam(Vector3(0.,top-.069,.387),Vector3(L,top-.069,.387),.097,IRON)
 beam(Vector3(.144,level(.144),.293),Vector3(.144,top-.09,.293),.068,IRON)
 for y in [6.78,9.058,12.259,15.21]:box(.144,y,.252,.166,.057,.18,IRON)
 var axis=L*.5
 for j in 9:
  var z=-1.945-.106*j
  var y=top+.089-.501*z
  box(axis,y-.164,z,.757,.311,.111,UMBER)
  box(axis,y,z,.779,.075,.132,SLATE)
  if j>0 and j<8:box(axis,y+.047,z,.646,.042,.131,Color("3a4956"))
  for s in S:box(axis+s*.353,y+.044,z,.065,.108,.13,IRON)
 box(L*.247,top+2.931,-4.793,.76,2.053,.633,ROCK)
 box(L*.247,top+3.976,-4.793,.865,.114,.759,SLATE)
 box(L*.247,top+4.064,-4.793,.874,.071,.771,SHELL)
