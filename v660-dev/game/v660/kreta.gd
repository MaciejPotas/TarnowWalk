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
  if key=="DCF9" and (not only or "DCFA" in only):join13()
  if key=="DCF8":seam15()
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
 if not (address==15 and col==SHELL):box(x,y+.204*b,z+.151,w,.066,.049,col)
 box(x,y-.5*b-.038,z+.129,w+.136,.063,.213,UMBER)
 if col==UMBER:box(x,y-.116*b,z+.149,w,.038,.045,UMBER)

func shop_leaf(x,w,head,pane=false):
 var bottom=level(x)+(.709 if pane else .086)
 var h=head-bottom
 var cy=bottom+.5*h
 box(x,cy,.214,w+.123,h+.127,.117,DARK_KR)
 box(x,cy,.291,w,h,.067,UMBER)
 box(x,cy+.031,.351,w-.131,h-.163,.038,Color("26343c"),2)
 if address==11 or (address==15 and not pane):box(x,cy-.214,.398,w,.079,.049,UMBER)
 if pane:
  box(x,bottom-.048,.354,w+.13,.066,.29,ROCK)
 else:
  if address!=13:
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
  leaf13(.152*L,1.074,base+2.69,.062,false)
  leaf13(.352*L,1.046,base+2.69,.019,true)
  shop_leaf(.643*L,1.29,base+2.709,true)
  shop_leaf(.853*L,1.327,base+2.709)
  boutique13(base)
  for pos in [[.231,5.611],[.491,5.611],[.486,8.569]]:
   box(pos[0]*L,base+pos[1],.209,.041,.396,.077,IRON)
 else:
  skin(top,ORANGE)
  for x in [.269*L,.709*L]:
   box(x,top-1.437,.211,1.297,1.969,.103,SHELL)
   sash_k(x,top-1.437,1.009,1.615,UMBER,.294)
  for y in [top-2.541,top-3.177]:
   box(.5*L,y,.229,L,.1,.152,ALMOND)
  entry15(.202*L,base+2.317)
  shop_leaf(.57*L,.943,base+2.317)
  shop_leaf(.811*L,.916,base+2.317,true)
  shop15(base,top)

func wall6(top,foot):
 var low=level(.5*L)-1.046
 var head=foot+2.768
 var x=L*.721
 var left=x-.587
 var right=x+.587
 for span in [[0.,left],[right,L]]:
  var width=span[1]-span[0]
  var mid=(span[0]+span[1])*.5
  box(mid,(top+low)*.5,.124,width,top-low,.115,ORANGE)
  d.barrier(pt(mid,low+2.,.136),Vector3(width,4.,.123)).basis=f.basis
 box(x,(head+top)*.5,.124,right-left,top-head,.115,ORANGE)
 for y in [top-.208,top-.119]:box(L*.5,y,.195,L,.094,.111,SHELL)
 box(.5*L,top-.026,.271,L,.109,.195,UMBER)
 for s in S:box(x+s*.575,(low+head)*.5,.106,.024,head-low,.138,Color("9d6043"))
 box(x,head-.012,.107,1.15,.027,.141,Color("8f5742"))

static func recess_probes(space):
 var edge=Vector3(347.35,0.,-124.10)-Vector3(343.46,0.,-123.2)
 var axis=edge.normalized()
 var out=axis.cross(Vector3.UP)
 var center=Vector3(343.46,0.,-123.2)+edge*.721
 var scans=[]
 for side in [-.453,0.,.453]:
  var p=center+axis*side
  var hits=[]
  for depth in [.259,.522,.844]:
   var start=p+out*depth
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(start+Vector3.UP*5.91,start+Vector3.UP*4.283,1))
   if not hit:return false
   hits.append(hit.position.y)
  var eye=p+Vector3.UP*6.148
  var door=space.intersect_ray(PhysicsRayQueryParameters3D.create(eye+out*1.382,eye-out*.111,1))
  if not door:return false
  hits.append((door.position-eye).dot(out))
  scans.append(hits)
 print("TW_DCF8_STEP ",JSON.stringify(scans))
 return true

func kreta_side(top):
 var foot=level(.5*L)
 if address==15:wall6(top,foot)
 else:skin(top,SALMON if address==11 else SHELL)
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
   var threshold=5.244
   var h=foot+2.768-threshold
   box(x,threshold+h*.5,.077,1.156,h,.032,Color("483934"))
   d.barrier(pt(x,threshold+h*.5,.083),Vector3(1.152,h,.055)).basis=f.basis
   for j in 2:
    var lip=threshold-j*.177
    var depth=.391+j*.254
    var centre=.092+depth*.5
    box(x,lip-.227,centre,1.327,.454,depth,ROCK)
    box(x,lip-.037,centre,1.35,.074,depth+.025,LIME)
    d.barrier(pt(x,lip-.227,centre),Vector3(1.35,.454,depth+.025)).basis=f.basis
   box(x,threshold+h*.5,.099,1.112,h,.026,Color("251e1d"))
   for dy in [.713,1.429,2.113]:
    arc(x,foot+dy,.123,.236,.249,.017,IRON,0.,TAU)
    for s in S:arc(x+s*.189,foot+dy,.124,.157,.142,.017,IRON,0.,TAU)
   dot(x-.409,foot+1.4,.144,.064,ASH,.082)
   continue
  var sill=level(x)+.864
  sash_k(x,sill+.904,1.038,1.802,UMBER)
  if address in [13,15]:diamond_grille(x,sill-.085)
  else:grill(x,sill-.085,.513,1.214,1.978)
  for s in S:
   for h in [-.054,1.893]:box(x+s*.607,sill+h,.329,.046,.048,.396,IRON)
   for h in [.352,1.459]:box(x+s*.607,sill+h,.341,.021,.022,.342,IRON)
  arc(x,sill+1.896,.516,.568,.244,.017,IRON)
  for s in S:arc(x+s*.146,sill+2.128,.515,.122,.115,.014,IRON,0.,TAU)
  box(x,sill+2.187,.516,.031,.416,.03,IRON,2)
 if address==11:balcony11(top)
 elif address==13:
  beam(Vector3(.223,level(.223),.273),Vector3(.223,top-.07,.273),.069,IRON)
  for y in [6.231,8.54,10.972,13.497]:box(.223,y,.214,.16,.069,.132,IRON)
 else:
  beam(Vector3(L-.133,level(L-.133),.259),Vector3(L-.133,top-.041,.259),.069,IRON)
  for dy in [1.035,3.456,6.406]:box(L-.133,foot+dy,.206,.153,.059,.163,IRON)
  dot(L-.133,level(L-.133)+.417,.324,.083,DARK_KR,.123)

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
 var low=level(.144)
 beam(Vector3(.144,low-.056,.293),Vector3(.144,low+.909,.293),.084,DARK_KR)
 dot(.144,low+.73,.367,.106,DARK_KR,.123)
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

func join13():
 # Close the exposed upper side of 11 between the two surveyed pitches.
 plane(Vector2(334.05,-121.05),Vector2(331.21,-131.25))
 m.layer(1).quad(pt(0.,15.379,.079),pt(L,15.379,.079),pt(L,19.405,.079),pt(0.,17.515,.079),f.basis.z,SALMON)
 box(.022,15.602,.054,.296,3.862,.188,SALMON)
 beam(Vector3(-.085,17.509,.079),Vector3(L,19.405,.079),.054,UMBER)
 if d.measuring:print("TW_DCF9_JOIN ",JSON.stringify([f.basis.z.x,f.basis.z.z,L]))

static func tracks13(space):
 var routes=[]
 for edge in [[Vector3(338.64,0.,-143.12),Vector3(328.46,0.,-141.12)],[Vector3(334.05,0.,-121.05),Vector3(343.46,0.,-123.2)]]:
  var out=edge[0].direction_to(edge[1]).cross(Vector3.UP)
  for offset in [1.041,1.341,1.574,1.866]:
   routes.append([edge[0]+out*offset,edge[1]+out*offset,108])
 return preload("res://v660/wekslarska13.gd").check_tracks(space,routes,"TW_DCF9_FOOT ")

func leaf13(x,w,head,rise,slats):
 var low=maxf(level(x-w*.44),maxf(level(x),level(x+w*.44)))+rise
 var h=head-low
 var tint=Color("683e29") if slats else Color("412b27")
 box(x,low+h*.5,.269,w+.112,h+.12,.109,Color("a98064"))
 box(x,low+h*.5,.338,w,h,.107,tint)
 if slats:
  box(x,head-.275,.397,w-.128,.437,.035,Color("37404b"))
  box(x,head-.275,.421,.041,.44,.037,UMBER)
  for j in 9:box(x+(j-4)*.098,low+(h-.585)*.5,.402,.094,h-.622,.036,tint.darkened(.036*(j%3)))
  for j in 12:
   var y=-.394+j*.176
   var left=maxf(-.436,(y-1.189)/1.138)
   var right=minf(.436,(y-.05)/1.138)
   if right<=left:continue
   var u=(left+right)*.5
   box(x+u,low+y-1.138*u,.433,(right-left)*1.515,.056,.036,WOOD,1,-.85)
 else:
  for i in 3:
   box(x,low+.45+.827*i,.399,w-.146,.742,.025,DARK_KR)
   box(x,low+.45+.827*i,.417,w-.223,.661,.023,tint)
 box(x-.337,low+1.062,.423,.06,.244,.092,GILD)
 box(x-.268,low+1.093,.486,.186,.035,.057,GILD)
 d.barrier(pt(x,(head+low)*.5,.452),Vector3(w+.162,h,.234)).basis=f.basis
 if slats:
  box(x,low-.056,.409,w+.036,.112,.187,ROCK)
  return
 box(x,low-.227,.484,w+.047,.454,.272,ROCK)
 box(x,low-.037,.503,w+.071,.074,.298,LIME)
 d.barrier(pt(x,low-.227,.503),Vector3(w+.071,.454,.298)).basis=f.basis

func letter13(code,x,y,ink):
 # Small cast letters. The rear of each stroke meets the plaster at z=.237.
 for s in S:
  if code!="I":
   box(x-.113,y+s*.148,.266,.117,.034,.071,ink)
  if code in ["M","N","I"]:
   box(x+(.113 if code!="I" else 0.),y+s*.148,.266,.118,.034,.071,ink)
 if code!="I":box(x-.114,y,.267,.058,.312,.074,ink)
 if code=="I":box(x,y,.267,.064,.312,.074,ink)
 if code in ["N","M"]:box(x+.114,y,.267,.058,.313,.074,ink)
 if code=="N":box(x,y,.267,.057,.354,.074,ink,1,.649)
 if code=="M":
  for s in S:box(x+s*.055,y+.053,.267,.05,.22,.074,ink,1,-s*.491)
 if code in ["B","E"]:
  for h in [-.144,0.,.144]:box(x-.014,y+h,.267,.23,.043,.074,ink)
  if code=="B":
   for s in S:box(x+.098,y+.072*s,.267,.066,.12,.074,ink)
  else:
   for s in S:box(x+.096,y+.121*s,.267,.04,.085,.074,ink)
   box(x+.047,y,.267,.041,.096,.074,ink)

func boutique13(base):
 var x=.853*L
 var y=base+3.122
 var ink=Color("211d24")
 # Raised lettering and a solid heart between the two words.
 for pair in [["B",-.938],["E",-.596],["M",.169],["I",.433],["N",.699],["E",1.046]]:
  letter13(pair[0],x+pair[1],y,ink)
 for s in S:dot(x-.229+s*.083,y+.069,.264,.098,ink,.081)
 for j in 14:
  var h=j/14.
  box(x-.229,y+.065-.224*h,.264,.348*(1.-h),.024,.082,ink)
 box(x-1.306,y+.174,.311,.183,.348,.171,Color("f7edda"))
 box(x-1.306,y+.031,.407,.132,.066,.037,Color("9e3029"))
 var p=.492*L
 box(p,base+.716,.269,1.249,.968,.091,SLATE)
 for s in S:
  box(p+s*.294,base+.716,.331,.564,.872,.044,Color("303742"))
  dot(p+s*.061,base+.826,.371,.038,GILD)
 box(p-.211,base+.997,.368,.206,.099,.037,GILD)
 box(p-.521,base+1.559,.249,.141,.227,.057,Color("ac3526"))
 box(p-.521,base+1.583,.281,.093,.041,.018,LIME)
 for u in [.241*L,.646*L]:
  box(u,level(u)+.342,.269,.297,.316,.094,DARK_KR)
  for j in 4:box(u+.066*j-.099,level(u)+.342,.331,.02,.307,.037,IRON)
 box(.275*L,base+.852,.259,.235,.687,.092,Color("ae7741"))
 # Dress form behind the left display.
 var a=.643*L
 var b=level(a)+.862
 dot(a,b+1.489,.378,.122,Color("dbd2bd"),.043)
 box(a,b+1.337,.372,.088,.146,.039,ROCK)
 for i in 15:
  var w=.295+.203*absf(float(i)-8.)/8.
  box(a,b+.297+.069*i,.383,w,.075,.033,Color("78888e").darkened((i%3)*.033))
 for s in S:
  box(a+s*.112,b+.071,.381,.063,.425,.024,ROCK)
  box(a+s*.142,b-.097,.407,.124,.082,.091,IRON)
  box(a+s*.239,b+1.015,.382,.063,.471,.033,ROCK,1,s*.208)
  box(a+s*.209,b+1.226,.385,.116,.135,.036,SLATE)
 box(a,b-.133,.389,.484,.038,.06,IRON)
 var sill=level(x)+.086
 box(x,sill+.44,.398,1.261,.889,.069,UMBER)
 box(x,sill+.889,.392,1.277,.047,.093,UMBER)
 box(x,sill+.436,.44,1.082,.625,.034,DARK_KR)
 box(x,sill+.436,.468,.995,.555,.027,WOOD)
 dot(x+.116,sill+1.185,.382,.113,Color("eae2ca"),.031)
 box(x-.5,sill+1.122,.42,.048,.314,.117,GILD)
 if d.measuring:print("TW_DCF9_SHOP ",JSON.stringify([x,y,sill,a,b,L]))

static func tracks15(space):
 if not recess_probes(space):return false
 var routes=[]
 var v=Vector3(338.64,0.,-143.12)-Vector3(342.99,0.,-143.72)
 var door=Vector3(342.99,0.,-143.72)+v*.57
 var mat=[]
 for offset in [.431,.883]:
  for dx in [-.39,0.,.39]:
   var p=door+v.normalized()*dx+v.normalized().cross(Vector3.UP)*offset
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*5.299,p+Vector3.UP*4.456,1))
   if not hit:return false
   mat.append(hit.position.y)
 print("TW_DCF8_MAT ",JSON.stringify(mat))
 for edge in [[Vector3(342.99,0.,-143.72),Vector3(338.64,0.,-143.12)],[Vector3(343.46,0.,-123.2),Vector3(347.35,0.,-124.1)]]:
  var out=edge[0].direction_to(edge[1]).cross(Vector3.UP)
  for offset in [1.289,1.522,1.785]:
   routes.append([edge[0]+out*offset,edge[1]+out*offset,48])
 return preload("res://v660/wekslarska13.gd").check_tracks(space,routes,"TW_DCF8_FOOT ")

func diamond_grille(x,y):
 for h in [0.,1.978]:box(x,y+h,.513,1.246,.056,.059,IRON)
 for s in S:
  box(x+s*.607,y+.989,.513,.043,2.018,.046,IRON)
  for j in range(-4,16):
   var u=j*.197
   var a=maxf(0.,-u/.439)
   var b=minf(1.978,(1.214-u)/.439)
   if b<=a:continue
   beam(Vector3(x+s*(u+.439*a-.607),y+a,.513),Vector3(x+s*(u+.439*b-.607),y+b,.513),.011,IRON,2,6)

func entry15(x,head):
 var floor15=level(x)
 var h=head-floor15
 box(x,floor15+h*.5,.227,.929,h+.064,.191,DARK_KR)
 box(x,floor15+h*.5,.33,.859,h,.075,UMBER)
 for i in 4:
  box(x,floor15+h*(i+.5)*.25,.375,.767,h*.228,.041,Color("502c24"))
  box(x,floor15+h*(i+.5)*.25,.401,.693,h*.215,.029,UMBER)
 box(x-.322,floor15+1.121,.424,.044,.194,.053,GILD)
 box(x-.259,floor15+1.164,.448,.149,.032,.042,GILD)
 box(x,floor15-.044,.361,.997,.117,.459,ROCK)
 d.barrier(pt(x,floor15+h*.5,.359),Vector3(.929,h,.157)).basis=f.basis

func lamp15(x,y):
 box(x,y,.173,.092,.454,.161,IRON)
 box(x,y,.722,.057,.061,1.137,IRON)
 beam(Vector3(x,y-.182,.158),Vector3(x,y,1.197),.029,IRON)
 for j in 17:
  var r=.151-.006*j
  var a=j*.352
  var b=(j+1)*.352
  beam(Vector3(x,y-.162+r*cos(a),.586+r*sin(a)),Vector3(x,y-.162+(r-.006)*cos(b),.586+(r-.006)*sin(b)),.014,IRON)
 for i in 16:
  var a=TAU*i/16.
  var b=TAU*(i+1)/16.
  beam(Vector3(x,y-.088+.091*cos(a),.413+.091*sin(a)),Vector3(x,y-.088+.091*cos(b),.413+.091*sin(b)),.014,IRON)
 box(x,y+.13,1.213,.072,.264,.079,IRON)
 box(x,y+.246,1.213,.306,.058,.306,IRON)
 for j in 6:
  var w=.221+j*.026
  box(x,y+.315+.077*j,1.213,w,.079,w,Color("f6dfac"))
 for s in S:
  for t in S:beam(Vector3(x+s*.126,y+.243,1.213+t*.126),Vector3(x+s*.201,y+.743,1.213+t*.201),.019,IRON)
 profile(x,y+.731,1.213,[[0.,.311],[.054,.302],[.218,.063],[.348,.028]],IRON)
 display_light(x,y+.502,1.477,3.717,.47)

func mat15(x):
 # Two strips use the six pavement heights verified by tracks15.
 var border=[]
 for row in [[.431,4.913206,4.928403,4.945744],[.883,4.895995,4.909865,4.922692]]:
  for i in 3:border.append(pt(x+(i-1)*.39,row[i+1]+.029,row[0]))
 for i in 2:
  var a=border[i]
  var b=border[i+1]
  var c=border[i+4]
  var e=border[i+3]
  m.layer(1).quad(a,b,c,e,Vector3.UP,DARK_KR)
  for j in 8:
   var t=(j+.5)/8.
   m.tube(a.lerp(b,t),e.lerp(c,t),.006,IRON,1,6)
 for pair in [[0,1],[1,2],[2,5],[5,4],[4,3],[3,0]]:
  var a=border[pair[0]]
  var b=border[pair[1]]
  m.layer(1).quad(a,b,b-Vector3.UP*.036,a-Vector3.UP*.036,Vector3.UP.cross(b-a),DARK_KR)

func shop15(base,top):
 var x=.692*L
 var y=base+2.691
 box(x,y,.212,2.073,.631,.107,Color("49323c"))
 plaque(x+.142,y+.131,.271,"FIRMA HANDLOWA",.133,SHELL)
 plaque(x+.12,y-.108,.272,"ANIA",.202,SHELL)
 dot(x-.789,y,.262,.152,Color("a96d84"),.058)
 dot(x-.789,y+.071,.303,.051,SHELL,.045)
 box(.364*L,base+1.147,.206,.229,.464,.089,DARK_KR)
 box(.817*L,base+.362,.201,.237,.309,.074,DARK_KR)
 mat15(.57*L)
 for i in 3:box(.817*L+.063*(i-1),base+.362,.254,.014,.305,.058,IRON)
 var u=.811*L
 for i in 3:
  var a=u-.216+i*.213
  var b=level(u)+1.037+i*.124
  var tint=[Color("4a7281"),Color("865363"),Color("54807b")][i]
  box(a,b+.341,.383,.197,.692,.033,tint)
  for s in S:box(a+s*.078,b+.661,.387,.087,.134,.039,tint,1,s*.32)
 lamp15(.359*L,base+2.582)
 for y0 in [top-.183,top-.291,top-.375]:box(L*.5,y0,.261,L,.079,.208,SHELL)
 var r=L-.109
 var low=level(r)
 beam(Vector3(r,low,.261),Vector3(r,top-.045,.261),.067,ASH)
 beam(Vector3(r,low-.056,.261),Vector3(r,low+.852,.261),.088,IRON)
 for dy in [.771,2.887,4.995]:box(r,low+dy,.213,.161,.064,.149,IRON)
 if d.measuring:print("TW_DCF8_FRONT ",JSON.stringify([base,top,x,y,L]))

func seam15():
 plane(Vector2(343.46,-123.2),Vector2(347.35,-124.10))
 m.layer(1).quad(pt(0.,13.21,.074),pt(L,13.21,.074),pt(L,13.545,.074),pt(0.,13.755,.074),f.basis.z,ORANGE)
 beam(Vector3(0.,13.755,.088),Vector3(L,13.545,.088),.063,UMBER)
 # Street gable shared with 13. Keep the cadastral wall behind the plaster.
 plane(Vector2(338.64,-143.12),Vector2(340.89,-133.83))
 m.layer(1).quad(pt(0.,10.996,-.128),pt(L,10.996,-.128),pt(L,20.224,-.128),pt(0.,15.574,-.128),-f.basis.z,SHELL)
 beam(Vector3(0.,15.574,-.136),Vector3(L,20.224,-.136),.07,UMBER)
 box(.067,13.245,-.065,.166,4.692,.237,SHELL)
 # No. 17 rises on both sides of the short central roof.
 plane(Vector2(347.35,-124.10),Vector2(342.99,-143.72))
 var ridge=Vector3(345.19,20.944,-133.81)
 var mid=f.affine_inverse()*ridge
 for e in [[0.,14.954,mid.x,mid.y],[mid.x,mid.y,L,14.644]]:
  m.layer(1).quad(pt(e[0],10.986,-.092),pt(e[2],10.986,-.092),pt(e[2],e[3],-.092),pt(e[0],e[1],-.092),-f.basis.z,Color("e8dac7"))
  beam(Vector3(e[0],e[1],-.102),Vector3(e[2],e[3],-.102),.068,UMBER)
 box(L-.057,12.775,-.057,.162,3.737,.178,Color("e8dac7"))
 box(.062,13.919,-.068,.17,2.088,.183,Color("e8dac7"))
 var a=Vector3(340.7392,17.9041,-136.9904)
 var b=Vector3(344.2894,17.8041,-137.8806)
 var c=Vector3(345.299,17.694,-133.3205)
 var e=Vector3(341.7699,17.874,-132.5403)
 for pair in [[a,b],[b,c],[c,e],[e,a]]:
  var normal=Vector3.UP.cross(pair[1]-pair[0]).normalized()
  m.layer(1).quad(pair[0],pair[1],pair[1]-Vector3.UP*3.86,pair[0]-Vector3.UP*3.86,normal,Color("d9c6af"))
 if d.measuring:print("TW_DCF8_JOIN ",JSON.stringify([mid.x,mid.y,L]))
