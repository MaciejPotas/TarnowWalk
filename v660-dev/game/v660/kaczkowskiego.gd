extends "res://v660/kazimierza.gd"

# Street faces identified by their surveyed endpoints, not row ordering.
const REBUILT={
 "0EFD":[[-219.56,238.58],[-197.31,234.98],[-216.4,240.3]],
 "0EFC":[[-174.27,226.7]],
 "E86F":[[-188.18,167.47],[-187.17,173.02]]
}
const HONEY_WALL=Color("d4a671")
const CHALK_K=Color("f6ebd6")
const BRICK_K=Color("924c40")
const COPING=Color("796354")

static func owns(r):
 for corner in REBUILT.get(r[0],[]):
  if Vector2(r[1],r[2]).distance_to(Vector2(corner[0],corner[1]))<.002:return true
 return false

func streets(district):
 d=district
 rng.seed=617
 m.group="Kaczkowskiego_6_0EFD"
 address=6
 grades[m.group]=-6.39
 plane(Vector2(-226.6,214.57),Vector2(-219.56,238.58))
 ochre_wing(5,6.164)
 plane(Vector2(-219.56,238.58),Vector2(-216.4,240.3))
 corner_bays()
 plane(Vector2(-216.4,240.3),Vector2(-197.31,234.98))
 ochre_wing(4,6.394)
 m.group="Bema_17_0EFC"
 grades[m.group]=-6.368
 address=17
 plane(Vector2(-197.25,233.12),Vector2(-174.27,226.7))
 ochre_annex()
 address=5
 m.group="Urszulanska_5_E86F"
 grades[m.group]=-5.705
 plane(Vector2(-188.07,180.01),Vector2(-187.17,173.02))
 pavilion(false)
 plane(Vector2(-187.17,173.02),Vector2(-188.18,167.47))
 pavilion(true)
 bank()
 install_fronts()
 print("TW660 Kaczkowskiego ",JSON.stringify([5,4,2,2]))
 return 6

# Krakowska 11 and Nowy Świat. The bank and both balconies occupy
# the short diagonal face, between two wings with attic vents.
func bank():
 m.group="Krakowska_11_DDD5"
 address=11
 grades[m.group]=-4.345
 plane(Vector2(-159.305,50.622),Vector2(-154.025,69.852))
 bank_wing(5,false)
 plane(Vector2(-154.025,69.852),Vector2(-151.365,70.932))
 bank_wing(1,true)
 plane(Vector2(-151.365,70.932),Vector2(-131.825,59.982))
 bank_wing(7,false)
 print("TW660 bank ",JSON.stringify([5,1,7,2,L]))

func bank_wing(n,corner):
 var pearl=Color("f6ead7")
 var putty=Color("d4c7ad")
 var high=12.042
 wall(high,.422,putty,Color("d9cdb6"),.349,true)
 step_band(L*.5,11.67,.536,L,pearl)
 for j in 3:box(L*.5,11.79-j*.114,.524,L,.047,.216,TRIM)
 for j in 13:
  var x=L*(j+.5)/13.
  var ht=level(x)
  box(x,ht+.091,.446,L/13.+.002,2.218,.142,STONE_C)
  box(x,ht+1.106,.546,L/13.+.002,.117,.141,BUFF)
 for i in n:
  var x=L*(i+.5)/n
  for s in S:
   var edge=clampf(x+s*L/(2.*n),.132,L-.132)
   box(edge,5.971,.489,.262,10.974,.189,TRIM)
   step_band(edge,11.413,.536,.338,pearl)
  box(x,10.706,.505,.912,.753,.176,pearl)
  box(x,10.706,.633,.642,.465,.143,OAK_C)
  for y in [2.763,7.757]:
   if corner:
    plain_sash(x,y-.354,1.479,3.588,pearl,.609)
    rail(x,y-2.116,2.214)
   else:
    plain_sash(x,y,1.467,2.75,pearl,.609)
    box(x,y-1.566,.501,1.74,.256,.215,TRIM)
    for s in S:box(x+s*.751,y-1.767,.528,.116,.239,.23,TRIM)
   step_band(x,y+1.753,.561,1.861,pearl)
  if corner:
   portal(x,1.522,-.718,.17,1,OAK_C,false,.576,true)
   var base_y=maxf(level(x-.66968),maxf(level(x),level(x+.66968)))
   box(x,base_y-.223,1.241,1.756,.446,.411,ROCK)
   box(x,base_y-.037,1.241,1.779,.074,.427,LIME)
   d.barrier(pt(x,base_y-.223,1.241),Vector3(1.779,.446,.427)).basis=f.basis
   display_light(x,-.744,1.147,3.152,.749)
  elif n==7 and i in [3,4]:
   box(x,-1.89,.479,1.676,2.791,.163,pearl)
   box(x,-1.89,.588,1.42,2.592,.083,Color("544c47"))
   for k in 6:box(x,-2.712+k*.319,.672,1.17,.169,.034,Color("90877c"))
  else:bay(x,-.645,1.804)
  if corner or (n==7 and i==0):
   box(x,-.114,.621,2.652,.655,.195,pearl)
   box(x-.972,-.114,.756,.322,.265,.069,Color("2f756c"),1,.271)
   plaque(x+.195,-.11,.758,"CREDIT AGRICOLE",.196,Color("235852"))
 for x in [.093,L-.356]:
  if not corner:downpipe(x,11.839)

func belts(top,stone):
 wall(top,-1.468,HONEY_WALL,Color("94664e") if stone else BRICK_K,.137,true)
 var low=-4.926
 box(.5*L,-5.921,.219,L,2.104,.13,Color("955e52"))
 box(.5*L,low+.224,.262,L,.547,.199,Color("c7b4a1"))
 for j in ceili(L/.712):
  box((j+.5)*L/ceili(L/.712),low+.227,.364,.019,.517,.028,COPING)
 step_band(.5*L,low+.504,.278,L,CHALK_K)
 box(.5*L,2.349,.239,L,.095,.16,COPING)
 if stone:
  for i in 7:box(.5*L,-1.855-i*.409,.229,L,.037,.048,COPING)
 step_band(.5*L,top-.161,.331,L,CHALK_K)
 for i in int(L/.351):
  box(.166+i*.351,top-.499,.369,.136,.146,.204,CHALK_K)

func keystone(x):
 var frame=Color("f2eadc")
 box(x,-2.16,.313,1.836,1.18,.182,frame)
 arched_bay(x,-2.886,1.311,.439,false,-4.332)
 box(x,-3.589,.681,.056,1.4,.046,CHALK_K)
 box(x,-2.882,.682,1.288,.081,.043,CHALK_K)
 for s in S:dot(x+s*.637,-1.924,.441,.104,COPING)

func upper_pair(x,j):
 plain_sash(x,.266,1.44,2.218,CHALK_K,.385)
 step_band(x,-.911,.412,1.872,CHALK_K)
 step_band(x,1.64,.388,1.884,COPING)
 if j%2==0:
  for s in S:box(x+s*.468,1.853,.442,1.057,.128,.213,CHALK_K,1,-.324*s)
 else:
  arc(x,1.65,.465,.951,.394,.071,CHALK_K)
  arc(x,1.65,.45,.951,.5,.041,COPING)
 for s in S:box(x+s*.762,1.349,.466,.153,.31,.173,COPING)
 plain_sash(x,4.049,1.205,1.984,CHALK_K,.356)
 step_band(x,3.012,.392,1.49,COPING)
 dot(x,5.267,.298,.128,CHALK_K)
 for s in S:arc(x+s*.148,5.116,.342,.223,.126,.041,CHALK_K)

func ochre_wing(n,top):
 belts(top,n==5)
 for j in n:
  var x=L*(j+.5)/n
  upper_pair(x,j)
  if n==5 and j==2:
   portal(x,1.932,-2.822,.17,1,Color("9b6039"),false,.53,true)
   fan_head(x,-2.822,.691,.965,OAK_C)
   arc(x,-2.822,.701,1.002,1.002,.097,CHALK_K)
   step_band(x,-1.776,.632,2.258,TRIM)
   box(x+1.317,-3.187,.596,.385,.572,.119,BRICK_K)
   plaque(x+1.317,-3.187,.675,"6",.248,IVORY)
  else:keystone(x)
  if n==5 or j==0:
   box(x+.823,-5.491,.349,.564,.394,.114,COPING)
   box(x+.823,-5.491,.433,.464,.297,.096,EBONY)
 if n==5:
  box(L-1.026,.627,.372,1.794,.414,.167,CHALK_K)
  plaque(L-1.026,.631,.488,"MPEC",.303,Color("236d6b"))
 else:
  # First bay has the same rustication as the corner.
  box(2.011,-2.953,.242,4.022,2.792,.066,Color("94664e"))
  for i in 7:box(2.022,-1.855-i*.409,.296,4.022,.032,.048,COPING)
 downpipe(.092 if n==5 else L-.282,top)

func corner_bays():
 belts(6.164,true)
 var x=.5*L
 keystone(x)
 for i in 2:
  var y=-.962+3.705*i
  plain_sash(x,y+1.191,1.525,2.398,CHALK_K,.417)
  step_band(x,y+2.617,.434,1.849,CHALK_K)
  for s in S:
   arc(x+s*.328,y-.413,.446,.317,.194,.055,CHALK_K,0.,TAU)
   dot(x+s*.121,y-.31,.594,.17,COPING)
  var deck=m.layer(1)
  for j in 28:
   var a=PI*j/28.
   var b=PI*(j+1)/28.
   var u=x+1.223*cos(a)
   var v=x+1.223*cos(b)
   var z=.241+1.184*sin(a)
   var t=.241+1.184*sin(b)
   var rim=Vector3(cos((a+b)*.5),0.,sin((a+b)*.5))
   deck.quad(pt(u,y-.175,z),pt(u,y,z),pt(v,y,t),pt(v,y-.175,t),f.basis*rim,CHALK_K)
   deck.quad(pt(u,y,.214),pt(u,y,z),pt(v,y,t),pt(v,y,.214),Vector3.UP,CHALK_K)
   deck.quad(pt(u,y-.175,.214),pt(v,y-.175,.214),pt(v,y-.175,t),pt(u,y-.175,z),Vector3.DOWN,BUFF)
   for h in [.051,.87,.96]:beam(Vector3(u,y+h,z),Vector3(v,y+h,t),.025,IRON,2)
   var bulge=rim*(.126 if i==0 else .024)
   var center=Vector3(u,y+.353,z)+bulge
   beam(Vector3(u,y+.04,z),center,.019,IRON,2)
   beam(center,Vector3(u,y+.952,z),.019,IRON,2)
  beam(Vector3(x-1.223,y,.241),Vector3(x-1.223,y+.956,.241),.027,IRON,2)
 dot(x,5.592,.413,.183,TRIM)

# Only the beginning of Bema 17 is visible in the reference. Recessed
# shopfront, projecting sill and vertical panels continue provisionally.
func ochre_annex():
 wall(7.581,-2.841,Color("dbaa68"),Color("7d6a53"),.162,true)
 box(L*.5,-2.736,.421,L,.412,.779,STONE_C)
 box(L*.5,-2.522,.468,L,.078,.833,TRIM)
 for j in 8:
  var x=L*(j+.5)/8.
  box(x,2.411,.313,L/8.-.112,9.801,.163,Color("e0b269") if j%2 else Color("daaa67"))
  for k in 3:
   var y=-.901+3.263*k
   plain_sash(x,y,1.411,1.842,TRIM,.532)
   box(x,y-1.153,.531,1.618,.139,.312,STONE_C)
  if j==2:portal(x,1.93,-3.276,.152,1,OAK_C,false,.334,true)
  else:
   box(x,-4.608,.308,2.615,2.494,.176,OAK_C)
   d.box(pt(x,-4.608,.422),Vector3(2.427,2.303,.079),d.panes[0],f.basis.get_euler().y)
   box(x,-4.608,.49,.079,2.373,.082,OAK_C)
   box(x,-5.942,.389,2.64,.226,.27,STONE_C)
   d.barrier(pt(x,-4.639,.348),Vector3(2.615,2.649,.236)).basis=f.basis
  box(x-L/16.,-4.674,.557,.225,3.686,.492,STONE_C)
  d.barrier(pt(x-L/16.,-4.674,.557),Vector3(.225,3.686,.492)).basis=f.basis

func pavilion(doorway):
 var grey=Color("3b4147")
 var top=-2.844
 var x=L*.5
 box(x,-4.782,.144,L,3.873,.247,grey)
 d.barrier(pt(x,-4.782,.144),Vector3(L,3.873,.247)).basis=f.basis
 for j in 15:box(x,top-.12-j*.181,.284,L,.019,.022,Color("252932"),2)
 box(x,top,.514,L,.218,1.185,grey,2)
 box(x,top+.112,.514,L,.048,1.19,IVORY)
 for z in [.406,.998]:box(x,top-.155,z,L,.153,.104,EBONY,2)
 for j in 4:box((j+.5)*L/4.,top-.194,.686,.078,.097,.87,IRON,2)
 for s in S:
  var u=x+s*L*.344
  box(u,-4.544,.349,L*.279,2.037,.108,EBONY)
  box(u,-4.544,.423,L*.265,1.907,.054,Color("41505a"),2)
  box(u,-4.664,.476,L*.264,.786,.046,Color("657582"),2)
  for j in 3:box(u,-4.489-j*.106,.519,.833-j*.072,.044,.023,TRIM)
 if doorway:
  portal(x,1.882,-3.461,.103,1,EBONY,false,.381,true)
  box(x,-3.269,.405,2.258,.343,.115,CHALK_K)
  plaque(x,-3.269,.479,"KOMPUTRONIK",.167,Color("284364"))
  var h=-3.461-.103-maxf(level(x-.82808),maxf(level(x),level(x+.82808)))
  print("TW660 E86F entrance ",h)
  for s in S:
   var u=x+s*L*.344
   if s>0:
    box(u,-4.417,.548,1.443,.385,.044,Color("ae3845"))
    plaque(u,-4.417,.585,"PONAD 100 000",.138,IVORY)
   else:
    box(u,-4.024,.548,1.217,.392,.044,CHALK_K)
    for k in 2:box(u,-3.957-k*.14,.574,.918,.05,.024,Color("284364"))
   for k in 3:
    box(u+.457*(k-1),-5.144,.538,.281,.191,.04,TRIM,1,.26)
    box(u+.457*(k-1),-5.144,.563,.222,.131,.034,grey,1,.26)
 else:
  box(x,-4.519,.397,L*.359,2.156,.117,EBONY)
  box(x,-4.519,.476,L*.336,1.996,.051,Color("394451"),2)
  for j in 2:box(x+(j-.5)*.847,-4.519,.53,.071,2.019,.063,EBONY,2)
  box(L-.192,-4.342,.337,.374,2.729,.147,Color("b35d41"))
