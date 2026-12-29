extends "res://v660/east.gd"

# Kopernika 4, 6, 8. Street segments and roof returns from infill.json.
# The historical photographs show the north side from the street.
# Read left to right from the east towards SP3. Do not straighten the bends.
const CHALK=Color("dfdcd2")
const GRAPHITE=Color("343134")
const SOOT=Color("605853")
const SILT=Color("88796c")
const LINEN=Color("beb5a4")
const ROSE=Color("967064")
const STEEL=Color("555759")
const BRASS=Color("a18553")
var ref_y=0.

func streets(district):
 d=district
 rng.seed=660468
 for pair in JSON.parse_string(FileAccess.get_file_as_string("res://v660/infill.json")):
  var row=pair[0]
  if row[0] not in ["E166","E165","E161"]:continue
  var heights=[]
  for p in row[1]:heights.append(d.height(p[0],p[1]))
  heights.sort()
  ref_y=heights[heights.size()/2]
  address={"E166":4,"E165":6,"E161":8}[row[0]]
  m.group="Kopernika_%02d_%s"%[address,row[0]]
  grades[m.group]=ref_y
  match address:
   4:four()
   6:six()
   8:eight()
  print("TW660 ",m.group," datum=",ref_y)
 install_fronts()

func span(xa,za,xb,zb,top,plinth,wall):
 var line=Vector2(xb-xa,zb-za)
 L=line.length()
 f=Transform3D(Basis(Vector3.UP,-line.angle()),Vector3(xa,ref_y,za))
 box(.5*L,(top-1.37)*.5,.117,L+.008,top+1.37,.168,wall)
 box(.5*L,(plinth-1.38)*.5,.178,L,plinth+1.38,.157,SOOT)
 box(.5*L,plinth,.249,L+.05,.084,.257,LINEN)
 box(.5*L,top-.084,.169,L+.08,.202,.361,GRAPHITE,2)
 box(.5*L,top+.036,.144,L+.145,.063,.527,STEEL,2)
 for j in ceili(L/1.76):
  var at=.796+j*1.76
  if at>L-.246:continue
  box(at,.424,.261,.067,1.396,.019,SILT.darkened(.13))

func glazing(x,y,w,b,n,trim,depth=.317,transom=true):
 # Recessed, unequal lights with a separately modelled upper ventilator.
 box(x,y,depth-.094,w+.23,b+.234,.174,SOOT)
 box(x,y,depth,w+.109,b+.097,.111,trim)
 var pane=(w-.047*(n+1))/n
 for k in n:
  var u=x+(k-.5*(n-1))*(pane+.047)
  var bright=rng.randf()<.245
  var sky=Color("455366") if rng.randf()<.4 else Color("313c48")
  box(u,y,depth+.059,pane,b-.113,.048,Color("d8b287") if bright else sky,3 if bright else 2)
  if not bright and n>=2:
   for s in [-1,1]:
    box(u+pane*.388*s,y,depth+.091,.09*pane,b-.152,.024,Color("696b71"),2)
   box(u,y+.345*b,depth+.091,pane*.916,.063,.024,Color("88867c"),2)
  if transom:
   box(u,y+b*.216,depth+.104,pane+.043,.067,.048,trim)
   box(u,y+b*.196,depth+.129,pane-.013,.012,.018,SOOT)
  if k==0 or k==n-1:
   box(u+pane*.342,y-.101,depth+.106,.018,.172,.037,STEEL,2)
 box(x,y-b*.5-.093,depth+.018,w+.275,.103,.341,LINEN)
 box(x,y-b*.5-.04,depth+.087,w+.319,.032,.311,STEEL,2)

func pipe(x,top):
 var ground=pt(x,0.,.466)
 var low=d.height(ground.x,ground.z)-ref_y+.149
 beam(Vector3(x,low,.474),Vector3(x,top,.474),.072,STEEL,2)
 beam(Vector3(x,low,.474),Vector3(x,low-.066,.667),.073,STEEL,2)
 for i in range(1,int(top),2):
  box(x,i,.408,.171,.071,.198,GRAPHITE,2)

func portal(x,w,head,depth,num):
 var floor_y=-INF
 for sign_x in [-1,0,1]:
  var at=pt(x+sign_x*w*.56,0.,depth+.425)
  floor_y=maxf(floor_y,d.height(at.x,at.z)-ref_y+.113)
 var tall=head-floor_y
 box(x,floor_y-.236,depth+.134,w+.57,.467,.855,SOOT)
 box(x,floor_y-.045,depth+.163,w+.554,.106,.939,LINEN)
 for k in 3:
  var side=w*.5+.289-k*.097
  for s in S:box(x+s*side,floor_y+tall*.5,depth+k*.047,.119,tall+.438-k*.189,.212,SILT.darkened(.15*k))
  box(x,head+.207-k*.094,depth+k*.047,2.*side,.123,.212,SILT.darkened(.15*k))
 box(x,head-.5*tall,depth+.067,w,tall,.137,GRAPHITE)
 var door_top=minf(head-.069,floor_y+2.873)
 for s in S:
  var u=x+s*w*.248
  box(u,(door_top+floor_y)*.5,depth+.148,w*.452,door_top-floor_y-.087,.076,WOOD.darkened(.347))
  box(u,door_top-.999,depth+.21,w*.365,1.783,.051,Color("2e3540"),2)
  for j in 4:
   var y=door_top-.257-j*.393
   for side in S:beam(Vector3(u-side*w*.169,y,.248+depth),Vector3(u+side*w*.169,y-.397,.248+depth),.012,STEEL,2)
  box(u,floor_y+.303,depth+.21,w*.348,.408,.046,BRASS,2)
  box(x+s*.11,floor_y+1.21,depth+.282,.044,.414,.075,BRASS,2)
 if head-door_top>.19:
  var gap=head-door_top
  box(x,door_top+gap*.5,depth+.166,w-.099,gap-.086,.074,Color("303639"),2)
  for k in 7:box(x+w*(k-3)*.116,door_top+gap*.5,depth+.236,.031,gap,.046,STEEL)
 signboard(x+w*.5+.544,floor_y+2.816,depth+.095,.344,str(num),.175,CHALK,GRAPHITE)
 display_light(x,door_top+.054,depth+.885,2.921,.711)
 d.barrier(pt(x,floor_y+tall*.5,depth+.144),Vector3(w+.162,tall,.266)).basis=f.basis

func four():
 # The third occupied floor belongs only to the eastern wing.
 span(-40.34,-196.17,-48.52,-196.46,14.499,2.738,LINEN)
 for x in [1.209,6.771]:
  for y in [4.11,7.877,11.553]:
   box(x,y,.213,2.809,3.187,.166,SILT)
   glazing(x,y,1.978,2.37,3,CHALK,.348)
 for x in [1.06,3.897,6.742]:glazing(x,.876,.287,1.012,1,GRAPHITE,.293,false)
 span(-48.53,-196.32,-59.15,-196.72,11.181,2.738,Color("a19a8c"))
 for y in [5.87,9.85]:box(L*.5,y,.195,L,1.427,.197,Color("786f65"))
 for j in 4:
  var x=[1.196,3.628,6.191,8.678][j]
  var w=.819 if j%2==0 else 1.979
  glazing(x,7.877,w,2.37,1 if j%2==0 else 3,CHALK,.347)
  if j>0:
   glazing(x,4.11,w,2.37,1 if j%2==0 else 3,CHALK,.347)
   glazing(x,1.121,w,1.446,1 if j%2==0 else 2,GRAPHITE,.357,false)
  glazing(x,10.43,.231,.475,1,GRAPHITE,.356,false)
 portal(1.218,1.68,5.048,.347,4)
 for y in [2.781,6.521]:box(L*.5,y,.374,L,.056,.317,CHALK)
 pipe(L-.171,11.127)

func six():
 span(-59.15,-196.72,-62.15,-196.85,9.86,.634,ROSE)
 six_band()
 portal(1.469,1.344,3.79,.357,6)
 box(1.469,4.852,.327,1.298,.925,.234,LINEN)
 box(1.469,4.857,.466,.973,.727,.062,SILT)
 small_rail(1.488,6.129,1.728)
 glazing(1.488,7.216,1.376,2.051,2,GRAPHITE,.362)
 pipe(.198,9.835)
 span(-62.15,-197.01,-70.13,-197.37,10.064,.634,ROSE)
 six_band()
 for j in 3:
  var x=[1.316,3.989,6.661][j]
  var w=1.46 if j==1 else .882
  for y in [2.907,7.216]:
   var b=2.446 if y<5. else 2.051
   glazing(x,y,w,b,2 if j==1 else 1,CHALK if y<5. else GRAPHITE,.358)
   small_rail(x,y-.5*b-.031,w+.303)
  box(x,1.104,.316,w+.324,.933,.183,SILT)
  box(x,1.127,.417,w+.171,.794,.052,LINEN)
  for s in S:
   arc(x+s*w*.18,1.289,.476,w*.179,.276,.027,ROCK,PI,TAU)
   relief(x+s*w*.362,1.297,.483,.077,ROCK)
  relief(x,1.043,.495,.123,LIME)
 for k in 31:
  var x=(k+.5)*L/31.
  relief(x,9.383,.393,.083,LINEN)
 for x in [1.498,3.999,6.495]:relief(x,9.38,.421,.169,LIME)
 # Raised centre with circular attic light and paired scrolls.
 var mid=L*.5
 for j in 64:
  var x=(j+.5)*L/64.
  var dist=absf(x-mid)
  var rise=.245+.48*(1.-dist/mid)+sqrt(maxf(0.,1.09*1.09-dist*dist))*.847
  box(x,10.036+rise*.5,.204,L/64.+.006,rise+.063,.274,ROSE)
  box(x,10.046+rise,.23,L/64.+.018,.123,.378,LINEN)
 dot(mid,10.611,.397,.418,GRAPHITE,.097)
 arc(mid,10.611,.459,.436,.436,.075,LINEN,.0,TAU)
 for side in S:
  arc(mid+side*3.721,10.502,.323,.196,.186,.061,ROCK,0.,TAU)
  beam(Vector3(mid+side*3.841,10.309,.379),Vector3(mid+side*1.086,10.681,.379),.058,ROCK)
 step_band(mid,9.96,.437,L+.191,LIME)
 span(-70.13,-197.22,-74.17,-197.43,9.825,.634,ROSE)
 six_band()
 for y in [2.907,7.216]:glazing(2.011,y,1.588,2.176,2,CHALK if y<5. else GRAPHITE,.362)
 small_rail(2.011,6.094,1.914)
 glazing(2.011,.141,1.132,.612,2,GRAPHITE,.331,false)
 pipe(L-.176,9.796)

func six_band():
 step_band(L*.5,8.875,.264,L,LINEN)
 step_band(L*.5,9.75,.256,L,ROCK)
 for k in 13:box(L*.5,.742+k*.356,.219,L,.023,.047,SOOT)
 for k in int(L/.29):
  var x=.134+k*.29
  box(x,9.616,.307,.157,.128,.189,LINEN)
  if L<5.:
   box(x,7.436,.226,.261,.049,.066,LINEN)
   box(x-.094,7.502,.232,.057,.168,.069,LINEN)
   box(x,7.582,.226,.257,.038,.066,LINEN)
   box(x+.099,7.539,.232,.052,.086,.069,LINEN)

func small_rail(x,y,w):
 for j in 2:box(x,y+.094+j*.156,.607,w,.036,.042,GRAPHITE,2)
 for k in 9:
  var u=x+w*(k-4)*.111
  box(u,y+.143,.611,.023,.287,.024,GRAPHITE,2)
  if k<8:arc(u+w*.055,y+.149,.612,w*.046,.086,.012,STEEL,.0,TAU)

func eight():
 span(-74.17,-197.43,-82.47,-197.88,10.393,2.177,Color("aaa393"))
 for y in [3.349,7.326]:
  box(4.984,y,.247,6.547,2.071,.153,SILT)
  for x in [3.721,6.361]:glazing(x,y,1.961,1.784,3,CHALK,.37,false)
 for x in [4.067,6.63]:
  glazing(x,.558,.652,.568,2,GRAPHITE,.312,false)
  box(x,9.585,.243,.211,.284,.063,GRAPHITE)
 for y in [8.463,10.361]:box(.5*L,y,.232,L,.102,.218,SOOT)
 span(-82.47,-197.88,-90.24,-198.19,12.192,2.177,Color("a9a392"))
 box(1.614,5.978,.233,3.209,12.422,.183,Color("8f8878"))
 portal(1.59,1.398,2.547,.398,8)
 box(1.59,6.189,.359,1.671,7.359,.128,GRAPHITE)
 for k in 8:
  for side in S:box(1.59+side*.397,3.061+k*.881,.442,.728,.813,.073,Color("485564") if k%4 else Color("73757b"),2)
 for side in S:box(1.59+side*.874,6.331,.404,.119,7.839,.223,SILT)
 box(1.59,2.472,.561,1.922,.119,.539,STEEL,2)
 for y in [3.349,7.326]:glazing(6.361,y,1.584,1.811,2,CHALK,.307,false)
 for j in 3:
  box(1.616,10.716+j*.102,.436,.818,.046,.078,GRAPHITE,2,-.25)
 pipe(L-.208,12.157)

