extends RefCounted

# Wałowa 39 and 41. Positive Z faces the street, X runs left to right.
# The district keeps the surveyed wall, roof and collision on both parcels.
const FACES={
 "D7A6":[[340.91,-212.54],[329.18,-217.63],2.92,16.73,[1.656,4.876,8.059,11.154]],
 "DB73":[[354.8,-206.37],[340.91,-212.54],2.625,16.22,[1.412,4.568,7.621,10.692,13.755]]}
const COSMETICS_OFFSET=.537
const DOORS={"D7A6":[0,1,2],"DB73":[0,2,4]}
const BALCONIES={"D7A6":[[1],[1]],"DB73":[[2],[1,3]]}
const MODELS=preload("res://v660/models.gd")
const SIDES=[-1.,1.]
const BONE=Color("f8efdc")
const CREAM=Color("e1cfb1")
const HONEY=Color("dbc294")
const STONE=Color("b49e83")
const ASH=Color("827364")
const DUST=Color("bd7e72")
const ROSE=Color("e2b6af")
const CLAY=Color("975947")
const OAK=Color("58382a")
const WHITE=Color("fff9ed")
const IRON=Color("302e30")
const SHADE=Color("211d21")
const GOLD=Color("c69c58")
var d
var key
var frame:Transform3D
var yaw:float
var width:float
var roof:float
var m
var glazing

func build(parent):
 d=parent
 glazing=ShaderMaterial.new()
 glazing.shader=preload("res://v660/shops.gdshader")
 glazing.set_shader_parameter("powder",d.a.detail.fields.powder)
 for lot in FACES:
  key=lot
  var data=FACES[key]
  var a=Vector2(data[0][0],data[0][1])
  var b=Vector2(data[1][0],data[1][1])
  var v=b-a
  width=v.length()
  yaw=atan2(-v.y,v.x)
  frame=Transform3D(Basis(Vector3.UP,yaw),Vector3(a.x,data[2],a.y))
  roof=data[3]-data[2]
  m=MODELS.new()
  if key=="D7A6":ochre(data[4])
  else:rose_brick(data[4])
  var node=MeshInstance3D.new()
  node.name="WalowaDetail"+key
  node.transform=frame
  node.mesh=m.bake()["shell"]
  node.visibility_range_end=88.
  node.visibility_range_end_margin=8.
  d.add_child(node)
  if d.measuring:print("TW660 walowa39 ",JSON.stringify([key,a.x,a.y,b.x,b.y,data[3],data[4],DOORS[key],BALCONIES[key]]))

func pos(x,y,z):
 return frame*Vector3(x,y,z)

func grade(x):
 var p=pos(x,0.,.44)
 return d.height(p.x,p.z)-frame.origin.y

func box(x,y,z,w,h,depth,tone,tilt=0.):
 d.box(pos(x,y,z),Vector3(w,h,depth),d.plaster,yaw,tone,0.,tilt)

func pane(x,y,z,w,h,material):
 d.box(pos(x,y,z),Vector3(w,h,.026),material,yaw)

func band(y,z,h,depth,tone):
 box(width*.5,y,z,width,h,depth,tone)

func signboard(x,y,z,word,size,tone):
 var sign=Label3D.new()
 sign.text=word
 sign.font_size=80
 sign.pixel_size=size/72.
 sign.modulate=tone
 sign.outline_size=0
 sign.double_sided=false
 sign.visibility_range_end=42.
 sign.transform=frame*Transform3D(Basis.IDENTITY,Vector3(x,y,z))
 d.add_child(sign)

func line(a,b,r,tone):
 m.tube(a,b,r,tone,1,7,false)

func arc(x,y,z,rx,ry,r,tone,start=0.,sweep=PI,n=16):
 var last=Vector3(x+rx*cos(start),y+ry*sin(start),z)
 for i in range(1,n+1):
  var a=start+sweep*i/n
  var pt=Vector3(x+rx*cos(a),y+ry*sin(a),z)
  line(last,pt,r,tone)
  last=pt

func arch_fill(x,y,z,rx,ry,depth,tone):
 var skin=m.layer(1)
 var top=Vector3(x+rx,y,z)
 for j in range(1,21):
  var angle=j*PI/20.
  var pt=Vector3(x+rx*cos(angle),y+ry*sin(angle),z)
  skin.quad(top,pt,Vector3(pt.x,y-.012,z),Vector3(top.x,y-.012,z),Vector3.BACK,tone)
  skin.quad(top,pt,pt-Vector3.BACK*depth,top-Vector3.BACK*depth,top+pt-2.*Vector3(x,y,z),tone)
  top=pt

func rosette(x,y,z,r,tone):
 for j in 7:
  var dir=Vector3(cos(j*TAU/7.),sin(j*TAU/7.),0.)
  var p=Vector3(x,y,z)+dir*r*.56
  m.tube(p,p+Vector3.BACK*.056,r*.314,tone,1,6)
 var o=Vector3(x,y,z)
 m.tube(o,o+Vector3.BACK*.079,r*.38,CREAM,1,9)

func threshold(x,base,top,w,stairs=false):
 var h=top-base
 if not d.entrance_points.has(key):d.entrance_points[key]=[]
 d.entrance_points[key].append([pos(x,base+h*.5,0.),frame.basis.z,frame.basis.x,h])
 if stairs:
  for j in 3:
   var depth=.779-.186*j
   var rise=.054*(j+1)
   box(x,base-.162+rise*.5-.041,depth*.5+.057,w+.172, rise+.082,depth,IRON)
   box(x,base-.162+rise+.004,depth*.5+.063,w+.188,.027,depth+.016,STONE)
  return
 box(x,base+.011,.31,w+.132,.079,.546,ASH)
 box(x,base+.037,.349,w+.082,.054,.441,STONE)

func pipe(x):
 var base=grade(x)
 box(x,(roof+base)*.5,.367,.12,roof-base,.143,OAK)
 for i in 6:box(x,base+.481+2.54*i,.374,.164,.063,.17,IRON)

func cornice(tone,left,right):
 var size=right-left
 var x=left+size*.5
 box(x,roof-.489,.223,size,.126,.184,tone)
 box(x,roof-.286,.266,size,.258,.331,BONE)
 box(x,roof-.126,.29,size,.097,.482,CREAM)
 box(x,roof-.035,.329,size,.073,.557,IRON)
 var count=floori(size/.32)
 for j in count:box(left+(j+.5)*size/count,roof-.531,.326,.124,.171,.172,BONE)

func upper(x,level,balcony,brick):
 var sill=([4.922,9.047] if brick else [5.36,9.678])[level]
 var top=([7.151,11.251] if brick else [7.85,12.137])[level]
 var deck=([4.252,8.538] if brick else [4.625,8.825])[level]
 var foot=deck+.067 if balcony else sill
 var w=1.415 if brick else 1.47
 var h=top-foot
 var y=(foot+top)*.5
 var tone=IRON if brick else BONE
 box(x,y,.215,w+.255,h+.151,.136,ASH)
 box(x,y,.285,w,h,.074,tone)
 pane(x,y,.328,w-.146,h-.171,d.panes[int(int(x)%4==level)])
 box(x,y,.369,.073,h,.061,tone)
 box(x,top-.641,.369,w,.082,.062,tone)
 for s in SIDES:
  var px=x+s*(.5*w+.097)
  box(px,y,.32,.187,h+.101,.204,WHITE)
  box(px+s*.086,y,.41,.035,h+.124,.076,ROSE if brick else CREAM)
  box(px,top-.188,.416,.247,.305,.137,ROSE if brick else CREAM)
  if not brick:
   for j in 2:
    box(x+s*(.234+j*.193),top-.333,.374,.028,.522,.024,BONE)
    box(x+s*.36,top-.231-j*.196,.371,.623,.023,.027,BONE)
   if level==0:arc(x+s*.351,top-.339,.398,.287,.283,.027,WHITE)
 box(x,foot-.047,.349,w+.483,.121,.437,BONE)
 box(x,foot+.02,.37,w+.532,.039,.452,ASH)
 if brick:pediment(x,top,level)
 else:
  box(x,top+.132,.287,w+.458,.243,.251,BONE)
  arch_fill(x,top+.248,.384,.91,.233,.21,CREAM)
  arc(x,top+.246,.41,.902,.223,.031,BONE)
  for s in SIDES:box(x+s*.845,top-.258,.409,.098,.525,.129,BONE)
 if balcony:
  if brick:iron_balcony(x,deck)
  else:stone_balcony(x,deck)
 else:apron(x,sill,brick,level)

func apron(x,y,brick,level):
 if brick and level==0:
  for j in 4:box(x,y-.172-.128*j,.246,1.682,.127,.144+.036*(j%2),BONE if j%2==0 else ROSE)
  return
 var tall=not brick and level==0
 var h=.657 if tall else .314
 box(x,y-h*.5-.089,.228,1.323,h,.187,CREAM if tall else BONE)
 for s in SIDES:
  box(x+s*.654,y-h*.5-.091,.301,.127,h,.133,BONE)
  arc(x+s*.31,y-.163,.351,.257,h*.54,.044,DUST if brick else BONE,PI,PI,10)
  if tall:rosette(x+s*.471,y-.457,.351,.151,BONE)
 rosette(x,y-h*.49-.108,.362,.151 if tall else .091,GOLD if brick else WHITE)

func pediment(x,y,level):
 box(x,y+.135,.302,1.967,.225,.244,WHITE)
 box(x,y+.097,.434,1.76,.11,.041,ROSE)
 box(x,y+.364,.291,1.665,.276,.171,BONE)
 if level==0:
  for s in SIDES:
   box(x+s*.422,y+.525,.35,1.009,.143,.274,ROSE,-s*.516)
   box(x+s*.422,y+.613,.36,1.064,.057,.311,CLAY,-s*.516)
   box(x+s*.904,y+.349,.349,.32,.103,.313,ROSE)
   box(x+s*.923,y+.416,.36,.328,.04,.329,CLAY)
   arc(x+s*.287,y+.337,.427,.204,.082,.021,GOLD,PI,PI,8)
  box(x,y+.477,.285,.46,.46,.235,BONE,.785)
 else:
  box(x,y+.562,.337,1.899,.142,.27,ROSE)
  box(x,y+.663,.35,2.067,.073,.352,CLAY)
  for s in SIDES:
   box(x+s*.721,y+.342,.379,.141,.227,.144,WHITE)
   arc(x+s*.348,y+.316,.402,.225,.091,.022,GOLD)
 rosette(x,y+.381,.452,.177 if level==0 else .118,GOLD)

func iron_balcony(x,deck):
 var half=1.145
 box(x,deck-.078,.722,2.411,.161,1.271,ASH)
 box(x,deck-.056,1.342,2.414,.137,.085,CREAM)
 for s in SIDES:
  var px=x+s*half
  box(px,deck+.48,1.302,.067,.981,.066,IRON)
  for j in 6:box(px,deck+.471,.406+j*.156,.026,.841,.026,IRON)
  for y in [.115,.839,.975]:box(px,deck+y,.798,.051,.041,1.035,IRON)
  box(x+s*.763,deck-.247,.455,.167,.286,.642,ASH)
 for y in [.112,.839,.973]:box(x,deck+y,1.301,2.36,.046,.054,IRON)
 for j in 6:
  var px=x+(j-2.5)*.381
  box(px,deck+.473,1.296,.026,.766,.03,IRON)
  for s in SIDES:
   arc(px+s*.067,deck+.479,1.31,.091,.268,.014,IRON,0.,TAU,13)
   arc(px+s*.114,deck+.217,1.308,.061,.071,.013,IRON,.012,TAU,9)
   arc(px+s*.114,deck+.734,1.308,.061,.071,.013,IRON,.012,TAU,9)

 # Empty timber planters and sparse winter stems on the rails.
 for side in SIDES:
  if deck>6. and side>0.:continue
  var center=x+side*.851
  box(center,deck+.945,1.387,.541,.204,.221,Color("80503b"))
  box(center,deck+1.053,1.389,.576,.035,.239,ASH)
  for j in 5:
   var stem=Vector3(center+(j-2)*.091,deck+1.069,1.407)
   line(stem,stem+Vector3(.039*cos(j*2.),.087+.053*sin(j),0.),.012,Color("6b6344"))

func stone_balcony(x,deck):
 box(x,deck-.071,.719,2.883,.185,1.248,CREAM)
 box(x,deck-.158,.746,2.937,.077,1.252,BONE)
 box(x,deck+.107,.761,2.705,.194,1.129,STONE)
 box(x,deck+.981,1.268,2.787,.14,.245,ASH)
 for j in 3:
  var px=x+(j-1)*1.194
  box(px,deck+.564,1.237,.215,.806,.215,STONE)
  box(px,deck+1.068,1.247,.308,.071,.299,ASH)
  rosette(px,deck+.557,1.34,.116,CREAM)
 for s in SIDES:
  var center=x+s*.598
  # The two shallow, pierced panels hang from the rail.
  for j in 5:box(center+(j-2)*.178,deck+.713,1.251,.063,.425,.127,CREAM)
  arc(center,deck+.883,1.25,.515,.467,.079,STONE,PI,PI)
  box(x+s*1.193,deck+.981,.755,.207,.142,1.08,ASH)
  box(x+s*1.193,deck+.546,.706,.176,.811,.211,STONE)
  # Stepped corbels under the slab, with a round scroll visible in profile.
  var px=x+s*1.102
  for j in 7:
   var reach=.967-.117*j
   box(px,deck-.269-j*.098,.197+reach*.5,.269,.127,reach,BONE)
  box(px,deck-.929,.343,.337,.137,.331,CREAM)
  m.tube(Vector3(px-.187,deck-.416,.987),Vector3(px+.187,deck-.416,.987),.171,CREAM,1,18)
  m.ring(Vector3(px+s*.192,deck-.416,.987),Vector3.RIGHT,.095,.023,BONE,1,16)
  rosette(px,deck-.687,.788,.117,WHITE)

func iron_gate(x):
 var base=grade(x)
 var top=2.984
 var h=top-base
 box(x,top-h*.5,.255,1.878,h,.143,SHADE)
 arch_fill(x,top,.326,.939,.875,.125,SHADE)
 for j in 13:
  var a=(j+.5)*PI/13.
  box(x+1.11*cos(a),top+1.071*sin(a),.291,.381,.264,.217,CREAM if j%2==0 else BONE,a)
  line(Vector3(x,top,.349),Vector3(x+.88*cos(a),top+.82*sin(a),.349),.024,IRON)
 arc(x,top,.366,.912,.852,.045,IRON)
 arc(x,top,.376,.45,.43,.037,ASH)
 box(x,top,.37,1.911,.109,.094,IRON)
 box(x,top-h*.5,.381,.072,h,.094,IRON)
 for s in SIDES:
  var px=x+s*.453
  box(x+s*.999,top-h*.5,.269,.14,h,.175,CREAM)
  for y in [.269,.934,2.275,2.769]:
   box(px,base+y,.355,.78,.073,.064,IRON)
  for y in [.566,1.591,2.535]:
   var ry=.525 if y==1.591 else .194
   arc(px,base+y,.376,.291,ry,.027,Color("484444"),0.,TAU)
   for direction in SIDES:
    arc(px+direction*.125,base+y,.411,.102,.136,.019,ASH,0.,TAU,11)
  box(x+s*.123,base+1.165,.449,.039,.249,.075,GOLD)
 threshold(x,base,top,1.852)

func crest(x):
 # The centre bay continues above the roofline as two piers and a curved cap.
 var y=roof+.063
 box(x,y-.111,.107,3.271,.782,.371,HONEY)
 arch_fill(x,y+.185,.317,1.433,.781,.411,HONEY)
 arc(x,y+.184,.339,1.491,.807,.099,CREAM)
 arc(x,y+.223,.355,1.541,.87,.057,ASH)
 for s in SIDES:
  var px=x+s*1.476
  box(px,y+.295,.282,.471,1.383,.486,CREAM,-s*.071)
  box(px+s*.048,y+1.024,.304,.625,.102,.585,ASH)
  box(px+s*.048,y+1.11,.304,.526,.055,.497,BONE)
  for j in 3:rosette(px,y+.293+.233*j,.527,.113,BONE)
  arc(x+s*.411,y-.166,.431,.327,.207,.053,CREAM,PI,TAU)
  box(x+s*.459,y+.169,.434,.652,.124,.141,BONE,-s*.426)
 m.tube(Vector3(x,y-.058,.351),Vector3(x,y-.058,.501),.342,STONE,1,22)
 m.ring(Vector3(x,y-.058,.523),Vector3.BACK,.333,.045,BONE,1,24)
 rosette(x,y-.058,.51,.187,CREAM)
 arch_fill(x,y+1.11,.244,.6,.537,.248,CREAM)
 arc(x,y+1.11,.266,.605,.535,.053,ASH)
 for j in 7:
  var a=(j+.5)*PI/7.
  line(Vector3(x,y+1.109,.261),Vector3(x+.462*cos(a),y+1.111+.462*sin(a),.261),.023,BONE)
 # Dark metal eagle, splayed primaries, raised head and split tail.
 var bird=Vector3(x,y+1.682,.182)
 m.box(bird+Vector3.UP*.147,Vector3(.241,.452,.214),IRON,2,.091)
 m.tube(bird+Vector3.UP*.264,bird+Vector3(.119,.548,.0),.087,IRON,2,9)
 m.box(bird+Vector3(.18,.594,.0),Vector3(.163,.132,.136),IRON,2,.054)
 m.box(bird+Vector3(.283,.569,.0),Vector3(.098,.054,.084),ASH,2,.022,Basis(Vector3.BACK,-.28))
 for s in SIDES:
  m.box(bird+Vector3(.149*s,-.013,0),Vector3(.109,.277,.072),IRON,2,.035,Basis(Vector3.BACK,s*.591))
  m.box(bird+Vector3(s*.326,.321,.0),Vector3(.634,.225,.129),IRON,2,.058,Basis(Vector3.BACK,s*.477))
  for j in 6:
   var end=bird+Vector3(s*(.446+j*.093),.075+.054*j,-.017)
   var start=bird+Vector3(s*(.273+j*.066),.401+.023*j,.0)
   m.tube(start,end,.062,IRON,2,8)

func cosmetics(x):
 # The street door takes the right 44 percent of the first bay.
 var hinge=x+COSMETICS_OFFSET
 var base=grade(hinge)
 var sill=base+.166
 var lintel=2.677
 var height=lintel-sill
 var middle=(lintel+sill)*.5
 var left=x-.477
 box(x,middle,.293,2.035,height+.067,.141,OAK)
 box(x,3.073,.289,2.041,.811,.127,OAK)
 box(x,3.062,.374,1.889,.672,.058,BONE)
 signboard(x,3.176,.418,"Kosmetyki",.262,SHADE)
 signboard(x,2.941,.418,"z natury",.174,OAK)
 # Fixed pane, recessed shop display and timber kick panel.
 box(left,middle,.403,1.014,height,.094,SHADE)
 box(left,sill+.227,.486,1.018,.473,.077,OAK)
 box(left,sill+.23,.533,.883,.314,.051,CLAY)
 for j in 2:
  var y=sill+.568+.394*j
  box(left,y,.483,.965,.042,.148,STONE)
  for k in 6:
   var p=Vector3(left+(k-2.5)*.142,y+.022,.506)
   var h=.167+.047*((j+k)%3)
   m.tube(p,p+Vector3.UP*h,.054,[BONE,ROSE,HONEY][(j+k)%3],1,12)
   m.tube(p+Vector3.UP*h,p+Vector3.UP*(h+.044),.037,GOLD,2,12)
 pane(left,middle+.229,.577,.981,height-.584,glazing)
 # Door leaf and its own handle. Nothing crosses the shop name.
 box(hinge,middle,.392,.903,height,.127,OAK)
 pane(hinge,middle+.229,.481,.717,height-.707,d.panes[0])
 box(hinge,sill+.279,.478,.661,.308,.071,CLAY)
 for side in SIDES:
  box(hinge+side*.408,middle,.502,.087,height,.082,OAK)
  box(x+side*.995,middle,.456,.082,height+.108,.191,OAK)
 box(hinge-.317,sill+1.062,.568,.055,.239,.093,GOLD)
 box(hinge-.237,sill+1.127,.613,.185,.054,.056,GOLD)
 box(hinge+.13,sill+1.652,.516,.307,.183,.034,Color("85a550"))
 box(x,lintel,.44,2.041,.112,.216,OAK)
 for j in 2:
  var depth=.986-j*.291
  var rise=.083*(j+1)
  box(hinge,base+rise*.5-.035,.213+depth*.5,1.045,rise+.07,depth,ASH)
  box(hinge,base+rise-.013,.228+depth*.5,1.058,.026,depth+.019,STONE)
 if not d.entrance_points.has(key):d.entrance_points[key]=[]
 d.entrance_points[key].append([pos(hinge,middle,0.),frame.basis.z,frame.basis.x,height])

func shop(x,w,entry,kind):
 var base=grade(x)
 var top=3.326 if key=="DB73" else 3.481
 var inset=entry and kind==2
 var stairs=inset and key=="DB73"
 var foot=base+(.162 if stairs else 0.) if entry else base+(.817 if key=="DB73" else .574)
 var h=top-foot
 var tone=OAK if key=="D7A6" else IRON
 var y=foot+h*.5
 var back=.176 if inset else 0.
 box(x,y,.213-back*.63,w+.133,h+.147,.176,STONE)
 box(x,y,.298-back*.61,w,h,.067,tone)
 box(x,y,.337-back*.625,w-.124,h-.173,.041,SHADE)
 if inset:
  for s in SIDES:
   box(x+s*(w*.5-.024),y,.338,.095,h,.414,ROSE if stairs else CREAM)
   box(x+s*(w*.5-.118),y,.256,.087,h,.089,tone)
  box(x,top-.074,.366,w+.16,.135,.411,ROSE if stairs else CREAM)
 else:
  for s in SIDES:box(x+s*(w*.5-.037),y,.412,.092,h,.256,tone)
  box(x,top-.037,.423,w,.079,.256,tone)
 box(x,top-.705,.462-back,w,.084,.173,tone)
 box(x,foot+.057,.431-back,w,.114,.169,tone)
 if entry:
  for s in SIDES:
   var px=x+s*w*.23
   var tall=h-.964
   if kind==0:
    box(px,foot+tall*.5+.116,.38,w*.451,tall,.061,IRON)
    for j in 3:
     box(px,foot+.492+j*.696,.411,w*.324,.559,.046,SHADE)
     box(px,foot+.492+j*.696,.434,w*.263,.479,.032,IRON)
   else:
    pane(px,foot+tall*.5+.137,.424-back,w*.398,tall,d.panes[int(kind==4 or key=="D7A6")])
    if inset:box(px,foot+.236,.288,w*.404,.234,.062,tone)
   box(x+s*.092,foot+1.228,.498-back,.038,.34,.084,GOLD)
  box(x,foot+(h-.701)*.5,.461-back,.076,h-.701,.131,tone)
  threshold(x,foot,top-.705,w,stairs)
 else:
  merchandise(x,w,foot,kind)
  pane(x,y,.519,w-.122,h-.122,glazing)
  box(x,foot-.045,.397,w+.166,.123,.396,ASH)
  box(x,y-.354,.538,.054,h-.708,.051,tone)
 var value=""
 if key=="DB73":
  if kind==4:value="VANNI"
  if kind==0:value="41"
 else:value="KEBAB" if kind==2 else ""
 if value!="":
  var panel=CLAY if key=="D7A6" else SHADE
  box(x,top-.356,.501,w-.138,.586,.092,panel)
  signboard(x,top-.302,.556,value,.225 if kind==4 else .18,WHITE)
  if kind==4:signboard(x,top-.514,.555,"pizzeria",.119,BONE)
 else:
  pane(x,top-.351,.427-back,w-.174,.533,d.panes[0])
  if key=="DB73":box(x,top-.349,.48-back,.047,.61,.062,tone)

func merchandise(x,w,base,kind):
 # No product artwork. Simple recessed displays stop short of the glass.
 var at=base+.575
 box(x,base+.287,.42,w-.129,.568,.161,OAK)
 box(x,at,.427,w-.136,.054,.169,CREAM)
 if key=="DB73" and kind==1:
  for j in 3:
   var px=x+(j-1)*.434
   var y=at+.31+.123*(j%2)
   box(px,y,.421,.38,.555,.077,[DUST,STONE,HONEY][j])
   box(px,at+.094,.413,.041,.19,.037,GOLD)
   box(px,at+.03,.422,.26,.027,.154,GOLD)
   for k in 5:box(px,y+.11-k*.057,.466,.242-.014*k,.022,.018,WHITE)
 elif key=="D7A6":
  var spit=x-.503
  box(spit,at+.605,.434,.026,1.237,.036,ASH)
  for j in 17:
   var y=at+.178+.046*j
   var slice_width=.277+.009*j-.029*cos(1.7*j)
   box(spit,y,.431,slice_width,.046,.118,[CLAY,Color("c28248"),Color("885140")][j%3],.056*sin(j))
  box(spit,at+.108,.426,.484,.038,.153,CREAM)
  for j in 2:
   box(spit,at+1.184+.053*j,.428,.679-.124*j,.053,.138,ASH)
  # Recessed warming cabinet with lit shelves.
  for j in 3:
   var shelf=at+.403*j
   box(x+.473,shelf,.426,.837,.044,.148,ASH)
   for k in 3:
    var px=x+.476+(k-1)*.274
    var pile=[Color("aa643d"),Color("9baf72"),Color("c5886a"),HONEY,Color("ca9156")][(j+k)%5]
    box(px,shelf+.079,.421,.259,.121,.133,CREAM)
    m.box(Vector3(px,shelf+.156,.428),Vector3(.246,.102,.127),pile,1,.047)
  box(x+.473,at+1.132,.431,.843,.093,.149,IRON)
  d.box(pos(x+.473,at+1.071,.435),Vector3(.833,.027,.113),d.lit,yaw)
 else:
  for j in 2:
   var px=x+(j-.5)*w*.41
   # Small table with red and white cloth, stemware and a vase.
   for r in 3:
    for k in 6:
     box(px+.106*(k-2.5),at-.047-.092*r,.498,.106,.092,.03,CLAY if (r+k)%2 else BONE)
   box(px,at+.029,.426,.654,.044,.166,BONE)
   var vase=Vector3(px+.097,at+.05,.432)
   m.tube(vase,vase+Vector3.UP*.179,.067,Color("739278"),1,12)
   for side in SIDES:
    line(vase+Vector3.UP*.154,vase+Vector3(side*.081,.359,0.),.015,Color("709051"))
    rosette(px+.097+side*.081,at+.41,.414,.062,CLAY)
   var stem=Vector3(px-.146,at+.05,.451)
   m.tube(stem,stem+Vector3.UP*.115,.013,CREAM,1,7)
   m.tube(stem+Vector3.UP*.104,stem+Vector3.UP*.23,.051,Color("b66d61"),1,11)
   var bulb=Vector3(px,2.127,.435)
   line(bulb,bulb+Vector3.UP*.587,.011,IRON)
   m.tube(bulb,bulb+Vector3.UP*.091,.065,GOLD,2,12)
   m.box(bulb-Vector3.UP*.047,Vector3(.114,.112,.114),CREAM,MODELS.BEAM,.049)

func ochre(axes):
 band(roof*.5-.465,.109,roof+.93,.091,HONEY)
 band(1.663,.158,5.074,.089,CREAM)
 band(.001,.193,1.598,.082,Color("a57362"))
 for j in 6:band(.997+.491*j,.192,.453,.093,HONEY)
 band(4.095,.205,.512,.129,BONE)
 # Repeating meander under the first floor.
 var count=floori(width/.416)
 var step=width/count
 for j in count:
  var x=(j+.5)*step
  if absf(x-axes[1])<1.46:continue
  box(x,4.102,.277,step*.788,.244,.029,CLAY)
  box(x,4.104,.296,step*.59,.164,.021,BONE)
  box(x+.051,4.094,.313,step*.41,.044,.022,CLAY)
 band(4.372,.241,.096,.292,WHITE)
 band(4.473,.217,.094,.181,ASH)
 cornice(BONE,0.,axes[1]-1.636)
 cornice(BONE,axes[1]+1.636,width)
 box(axes[1],(4.391+roof)*.5,.163,3.376,roof-4.391,.075,Color("c9b491"))
 for j in axes.size():
  var x=axes[j]
  if j==0:cosmetics(x)
  elif j==1:iron_gate(x)
  else:shop(x,2.041 if j!=2 else 1.375,j in DOORS[key],j)
  for level in 2:upper(x,level,j in BALCONIES[key][level],false)
 var fascia=(axes[2]+axes[3])*.5
 box(fascia,3.682,.284,4.478,.339,.183,Color("71363b"))
 signboard(fascia,3.686,.383,"ELIT   KEBAB",.212,BONE)
 box(axes[1]+1.286,2.664,.284,.319,.231,.093,IRON)
 signboard(axes[1]+1.286,2.664,.337,"39",.118,BONE)
 crest(axes[1])
 pipe(width-.133)

func yellow_brick():
 # Metric staggered courses in local metres. Fade the joints below pixel size.
 var sh=Shader.new()
 sh.code="""
shader_type spatial;
varying vec2 coords;
void vertex(){
 vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 coords=vec2(dot(p.xz,normalize(MODEL_MATRIX[0].xz)),p.y);
}
void fragment(){
 vec2 uv=coords/vec2(.274,.081);
 vec2 px=fwidth(uv);
 uv.x+=.5*mod(floor(uv.y),2.);
 float n=fract(sin(dot(mod(floor(uv),vec2(67.,83.)),vec2(32.143,23.651)))*1571.36);
 vec2 inset=.5-abs(fract(uv)-.5);
 vec2 edge=smoothstep(vec2(.019,.059)-px*.42,vec2(.028,.073)+px*.42,inset);
 float far_mix=smoothstep(.22,1.,px.y);
 vec3 clay=mix(vec3(.614,.429,.186),vec3(.829,.644,.308),n);
 ALBEDO=mix(mix(vec3(.343,.261,.176),clay,edge.x*edge.y),vec3(.667,.478,.237),far_mix);
 ROUGHNESS=.89;
}
"""
 var brick=ShaderMaterial.new()
 brick.shader=sh
 d.box(pos(width*.5,8.269,.124),Vector3(width,8.268,.091),brick,yaw)

func rose_brick(axes):
 yellow_brick()
 band(1.593,.124,5.047,.098,DUST)
 for j in 8:band(1.161+.401*j,.153,.379,.104,ROSE)
 band(.037,.135,1.846,.084,ASH)
 for j in 3:
  var blocks=22+j%2
  for k in blocks:
   var step=width/blocks
   box((k+.5)*step,.088+.341*j,.174,step-.012,.328,.085,[STONE,Color("ae947d"),Color("c5ab8d")][(j+2*k)%3])
 band(4.074,.222,.119,.201,ASH)
 band(4.171,.247,.082,.268,WHITE)
 band(12.067,.202,.117,.211,CLAY)
 band(12.184,.231,.104,.239,ROSE)
 band(12.627,.158,.784,.158,CREAM)
 for j in axes.size():
  var x=axes[j]
  var entry=j in DOORS[key]
  shop(x,1.382 if entry else 2.062,entry,j)
  for level in 2:upper(x,level,j in BALCONIES[key][level],true)
  vent(x)
  if j>0:
   var px=(axes[j-1]+x)*.5
   box(px,12.598,.256,1.593,.611,.121,BONE)
   box(px,12.598,.321,1.423,.461,.056,CREAM)
 cornice(ROSE,0.,width)
 pipe(.119)
 for x in [2.629,8.845]:d.wall_lamp(pos(x,3.502,.052),frame.basis.x,frame.basis.z,yaw)
 roof_iron()

func vent(x):
 var y=12.448
 box(x,y-.05,.275,.816,.108,.103,IRON)
 arch_fill(x,y,.329,.401,.321,.103,SHADE)
 arc(x,y,.359,.439,.36,.069,ROSE)
 for s in SIDES:box(x+s*.433,y-.043,.354,.178,.169,.145,DUST)
 box(x,y+.011,.356,1.047,.054,.136,ASH)
 for j in 5:box(x+(j-2)*.13,y+.104,.354,.019,.182,.026,IRON)

func roof_iron():
 var y=roof+.029
 var middle=width*.5
 var span=width-2.415
 for h in [.036,.377]:box(middle,y+h,.243,span,.028,.03,IRON)
 for j in 28:
  var x=middle+span*((j+.5)/28.-.5)
  arc(x,y+.042,.246,span/56.,.28,.016,IRON)
  box(x,y+.21,.247,.019,.354,.019,IRON)
 for x in [middle-span*.5,middle,middle+span*.5]:
  arc(x,y+.319,.249,.472,.271,.022,IRON,0.,TAU,24)
  for j in 3:box(x+(j-1)*.231,y+.32,.256,.023,.467,.026,IRON)
