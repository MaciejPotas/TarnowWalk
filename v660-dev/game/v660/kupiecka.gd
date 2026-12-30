extends "res://v660/lwowska.gd"

# Fronts observed from the north end of Kupiecka and from Waryńskiego.
# The courtyard on no. 9 is open towards the street.
const EDGES={"twKU1":[1],"twKU3":[1],"twKU5":[1,2,3],"twWR9":[1,2,3,4,5],"twWR10":[1]}
const CREAM_K=Color("f1e7d0")
const TAN_K=Color("cbae86")
const OCHRE_K=Color("e4b85e")
const RUST_K=Color("904e3a")
const COCOA_K=Color("735d52")

func streets(district):
 d=district
 rng.seed=27349
 var report={}
 for row in JSON.parse_string(FileAccess.get_file_as_string("res://v660/eastern.json")):
  var key=row[0]
  if not EDGES.has(key):continue
  var base=[]
  for p in row[1]:base.append(d.height(p[0],p[1]))
  base.sort()
  ground=base[base.size()/2]
  eave_y=ground+row[3]
  address=int(key.substr(4))
  m.group="Kupiecka_"+key
  grades[m.group]=ground
  report[key]=[]
  if key=="twWR9":
   courtyard_bench()
   for x in [409.732,414.577,452.141,457.468]:
    for z in [-266.91,-256.70,-243.11]:
     chimney_nine(Vector2(x,z),eave_y+1.172)
  for i in EDGES[key]:
   var u=row[1][i]
   var v=row[1][i-1]
   if key=="twWR10":
    var temp=u
    u=v
    v=temp
   plane(Vector2(u[0],u[1]),Vector2(v[0],v[1]))
   match key:
    "twKU1":one_k()
    "twKU3":three_k()
    "twKU5":paint_shop(i)
    "twWR9":courtyard_nine(i)
    "twWR10":yellow_ten()
   report[key].append([i,row[5],snappedf(L,.001)])
 install_fronts()
 print("TW660 Kupiecka ",JSON.stringify(report))

func wall_k(split,tone,foot):
 wall(eave_y,ground+split,tone,foot,.159,true)
 step_band(L*.5,eave_y-.227,.323,L,CREAM_K)
 box(L*.5,ground+.124,.248,L,1.121,.122,foot.darkened(.312))
 d.barrier(pt(.5*L,ground+.124,.248),Vector3(L,1.121,.122)).basis=f.basis

func loggia_k(x,y):
 plain_sash(x,y-.202,1.32,2.38,CREAM_K,.39)
 parapet(x,y-1.446,1.923,1.157,false)
 for s in S:box(x+s*.651,y-1.762,.584,.149,.22,.935,COCOA_K)

func one_k():
 wall_k(3.41,Color("eedec0"),COCOA_K)
 for j in 5:
  var x=L*[.115,.302,.501,.702,.88][j]
  for k in 2:
   var y=ground+5.164+3.156*k
   if j==0:loggia_k(x,y)
   else:plain_sash(x,y,1.325,1.862,CREAM_K,.371)
  if j==2:
   gate(x,1.388,2.71,WOOD)
   step_band(x,ground+2.942,.511,1.855,CREAM_K)
   signboard(x+1.104,ground+2.503,.427,.369,"1",.195,SLATE,MILK)
  else:plain_sash(x,ground+1.812,1.278,1.732,CREAM_K,.401)
 downpipe(L-.617,eave_y)

func three_k():
 wall_k(3.533,Color("e1d3bc"),Color("6b6259"))
 for j in 5:
  var x=L*(j+.5)/5.
  for k in 2:
   var y=ground+5.35+3.147*k
   plain_sash(x,y,1.449,1.88,CREAM_K,.398)
   box(x,y-.985,.489,1.772,.086,.221,CREAM_K)
  if j==2:
   gate(x,1.664,2.733,COCOA_K)
   step_band(x,ground+2.982,.474,2.079,CREAM_K)
   dot(x,ground+3.146,.519,.211,MILK,.162)
   dot(x,ground+3.146,.621,.13,TAN_K)
   plaque(x,ground+3.145,.657,"3",.134,WOOD)
  else:plain_sash(x,ground+1.827,1.411,1.795,CREAM_K,.378)
 downpipe(.322,eave_y)

func paint_shop(i):
 var ochre=Color("c4a46f")
 wall_k(3.617,ochre,Color("d8b576"))
 step_band(.5*L,ground+7.86,.284,L,COCOA_K)
 var count=4 if i==1 else (8 if i==2 else 4)
 for j in count:
  var x=L*(j+.5)/count
  var w=1.453 if i==1 else 1.323
  plain_sash(x,ground+9.374,w,1.966,CREAM_K,.39)
  if i==2 and j in [2,5]:
   loggia_k(x,ground+5.733)
  else:
   var y=ground+6.546
   fan_head(x,y,.394,w*.655,COCOA_K)
   fan_head(x,y,.463,w*.59,Color("564e42"))
   arc(x,y,.512,w*.664,w*.69,.086,CREAM_K)
   arc(x,y,.528,w*.761,w*.784,.042,BUFF)
   box(x,y-1.177,.314,w*1.345,2.481,.124,COCOA_K)
   plain_sash(x,y-1.152,w,2.27,CREAM_K,.454)
   box(x,y,.511,w+.27,.14,.181,CREAM_K)
 if i==1:
  # North to south. The first bay is only partially visible on DSC01463.
  plain_sash(L*.124,ground+1.97,1.327,1.877,CREAM_K,.383)
  portal(L*.343,1.776,ground+2.731,.115,1,CREAM_K,false,.391,true)
  signboard(L*.342,ground+3.122,.481,3.54,"TIKKURILA",.261,MILK,SLATE)
  dot(L*.255,ground+3.135,.569,.16,BRICK,.052)
  dot(L*.49,ground+2.191,.323,.552,BUFF,.133)
  dot(L*.49,ground+2.191,.409,.47,EBONY,.079)
  for t in [.635,.874]:
   plain_sash(L*t,ground+1.895,1.623,1.947,BROWN,.386)
   grill(L*t,ground+.91,.593,1.698,1.968)
 elif i==2:
  for t in [.138,.433,.731]:
   shop(L*t,4.629,2.719,3,CREAM_K,Shelf.TEXTILES)
   portal(L*(t+.14),1.822,ground+2.764,.148,1,WOOD,false,.411,true)
  signboard(L*.428,ground+3.131,.494,5.219,"F A R B Y",.288,SLATE,CREAM_K)
 else:
  portal(L*.18,1.79,ground+2.689,.153,1,CREAM_K,false,.436,true)
  shop(L*.364,3.178,2.716,2,CREAM_K,Shelf.BREAD)
  signboard(L*.286,ground+3.149,.524,5.747,"P I E K A R N I A",.235,Color("a83e30"),CREAM_K)
  for t in [.654,.876]:plain_sash(L*t,ground+1.817,1.448,1.746,CREAM_K,.388)
 downpipe(L-.526,eave_y)

func yellow_ten():
 wall_k(1.004,Color("f6dc94"),Color("986946"))
 for j in 16:
  var x=L*(j+.5)/16.
  for k in 3:
   var y=ground+2.385+3.092*k
   plain_sash(x,y,1.207,1.867,CREAM_K,.328)
   if k==1 and j in [1,4,8,13]:
    box(x,y-.88,.554,1.099,.214,.252,RUST_K)
    for n in 6:dot(x-.439+.173*n,y-.747,.558,.113,Color("4b6443"),.206)
 for t in [.011,.494,.985]:downpipe(t*L,eave_y)
 signboard(L*15./16.,ground+1.929,.401,.522,"10",.174,BRICK,MILK)

func pair_k(x,y,spacing):
 box(x,y,.242,spacing+1.482,1.887,.148,Color("d9b178"))
 for s in S:plain_sash(x+s*spacing*.5,y,1.19,1.628,CREAM_K,.39)

func courtyard_nine(i):
 var short_side=i==1 or i==5
 wall_k(4.127,Color("f6ead1"),Color("eac786"))
 box(L*.5,ground+.422,.311,L,1.798,.12,RUST_K)
 box(L*.5,ground+4.126,.428,L,.26,.095,Color("c2783d"))
 if short_side:
  for j in 4:
   var x=L*(.158+.228*j)
   plain_sash(x,ground+2.608,1.314,2.104,MILK,.383)
   grill(x,ground+1.571,.568,1.271,2.065)
  for k in 2:
   pair_k(L*.5,ground+5.746+3.073*k,2.428)
  if i==5:
   plaque(L-1.026,ground+4.981,.348,"9",.71,RUST_K)
   plaque(L-1.031,ground+4.441,.348,"UL. WARYŃSKIEGO",.117,COCOA_K)
 else:
  for j in 4:
   var x=L*[.107,.369,.631,.893][j]
   box(x,ground+7.13,.238,5.683,5.639,.147,MILK)
   for k in 2:pair_k(x,ground+5.753+3.072*k,2.537)
   for s in S:plain_sash(x+s*1.268,ground+2.52,1.247,1.865,CREAM_K,.374)
  for t in [.235,.765]:
   var x=t*L
   box(x,ground+7.187,.303,2.065,5.532,.148,TAN_K)
   plain_sash(x,ground+6.979,1.262,2.727,CREAM_K,.434)
   for y in [4.951,9.194]:plain_sash(x,ground+y,1.191,.654,CREAM_K,.436)
   portal(x,1.491,ground+2.954,.157,1,WOOD,false,.404)
   box(x,ground+3.156,.717,2.131,.125,1.157,TRIM)
   downpipe(x+1.018,eave_y)
 downpipe(.333,eave_y)

func chimney_nine(p,y):
 var height_m=eave_y+5.818-y
 m.box(Vector3(p.x,y+height_m*.5,p.y),Vector3(.653,height_m,1.236),Color("904e3a"),1)
 for k in 8:
  m.box(Vector3(p.x,eave_y+5.69-k*.179,p.y),Vector3(.677,.018,1.253),Color("b38771"),1)
 m.box(Vector3(p.x,eave_y+5.818,p.y),Vector3(.789,.154,1.345),COCOA_K,1)
 for s in S:m.box(Vector3(p.x,eave_y+5.905,p.y+s*.27),Vector3(.476,.044,.403),EBONY,1)

func courtyard_bench():
 for z in [-250.9,-264.73]:
  var x=437.32
  var y=d.height(x,z)
  var s=1. if z< -260. else -1.
  for u in S:
   var p=Vector3(x+u*.823,y+.228,z)
   m.box(p,Vector3(.096,.693,.413),IRON,2)
   m.box(p+Vector3(0.,.403,s*.232),Vector3(.075,.779,.071),IRON,2)
  for n in 5:
   m.box(Vector3(x,y+.625,z+(n-2)*.098),Vector3(2.161,.072,.089),WOOD,1)
  for n in 3:
   m.box(Vector3(x,y+.752+n*.117,z+s*.245),Vector3(2.159,.101,.078),RUST_K,1)
  d.barrier(Vector3(x,y+.298,z),Vector3(2.156,.737,.516))
  d.barrier(Vector3(x,y+.846,z+s*.245),Vector3(2.149,.393,.093))
