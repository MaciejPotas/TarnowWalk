extends "res://v660/schody.gd"

# New wing of WSD. The original surveyed shell has the paired gables,
# round staircases and conical roofs. Retain every one of its vertices.
# Geometry of the verge boards comes from Survey backdrop -1 4.
const WSD_PLASTER=Color("f1e7d0")
const REVEAL=Color("baae98")
const EGGSHELL=Color("ebeae4")
const SEAMS=Color("3f4446")
const WOODWORK=Color("493832")
const SILLS=Color("6b6460")
const PAIRS=[
 [22,23,[3.19,16.334],[6.71,9.844],[10.19,16.304],10.204,10.054],
 [26,28,[3.34,16.304],[6.69,9.924],[10.13,16.384],10.094,9.984],
 [31,34,[3.21,16.234],[6.65,9.864],[10.18,16.294],10.214,10.004],
 [37,38,[3.36,16.304],[6.7,9.934],[],9.974,9.934],
 [84,85,[3.28,16.284],[6.75,9.924],[10.23,16.274],9.944,10.004],
 [112,114,[3.35,16.264],[6.71,9.944],[10.27,16.274],9.954,10.104],
 [135,136,[3.37,16.294],[6.75,9.804],[10.23,16.304],9.984,9.984]
]
var ring=[]
var counts=[]
var planes=0
var lights=0
var headroom=100.
var curved=0

func segment(i,j):
 planes+=1
 var a=ring[i]
 var b=ring[j]
 plane(Vector2(a[0],a[1]),Vector2(b[0],b[1]))

func seminary_build(city,row):
 d=city
 ring=row[1]
 rng.seed=221182593
 m.group="WSD_Garden_DDB9"
 grades[m.group]=-9.58
 for spec in PAIRS:
  segment(spec[0],spec[1])
  var valley=spec[3][0]
  gable(0.,L if spec[4].is_empty() else valley,spec[5],spec[2][0],spec[2][1],spec[3][1])
  if not spec[4].is_empty():gable(valley,L,spec[3][1],spec[4][0],spec[4][1],spec[6])
 # Remaining intervals are recessed and have narrower, paired joinery.
 for spec in [[17,18,2],[18,19,4],[19,20,4],[24,25,3],[29,30,3],[35,36,3],[40,41,2],[64,65,2],[65,66,1],[82,83,1],[86,87,1],[110,111,2],[115,116,2],[133,134,1],[137,138,3]]:
  segment(spec[0],spec[1])
  var top=6.916 if spec[0]==40 else 9.318
  var foot=bottom(L*.5)
  box(L*.5,(top+foot)*.5,.052,L,top-foot,.097,WSD_PLASTER)
  box(L*.5,top-.073,.116,L,.131,.253,SEAMS)
  for j in spec[2]:
   var x=L*(j+.5)/spec[2]
   for floor_no in (4 if top<7. else 5):
    var level=-3.479+floor_no*2.914
    headroom=minf(headroom,top-.139-(level+.847))
    seminary_sash(x,level,1.614,1.523)
   if spec[0]==17 and not j:
    entry(x)
   elif bottom(x)<-7.35:seminary_sash(x,-6.544,1.515,1.348)
 garden_stair()
 print("TW660 WSD returns ",JSON.stringify([curved,headroom]))
 # Round openings beneath the cone caps, facing the garden.
 for index in [0,73,99,126]:
  var a=ring[index]
  f=Transform3D(Basis(Vector3.UP,-PI/2.),Vector3(a[0],0.,a[1]))
  dot(0.,9.838,.023,.517,REVEAL,.165)
  dot(0.,9.838,.138,.428,WOODWORK,.079)
  dot(0.,9.838,.197,.366,SEAMS,.069)
  box(0.,9.838,.253,.835,.087,.07,EGGSHELL)
 install_fronts()
 print("TW660 WSD ",JSON.stringify([counts,lights,planes]))
 return planes

# North-west rotunda. Survey edges 42..63 constrain every pane to its
# own chord. Four rows face the garden, with asymmetric upper glazing.
func garden_stair():
 for i in range(42,63):
  var a=ring[i]
  var b=ring[i+1]
  plane(Vector2(a[0],a[1]),Vector2(b[0],b[1]))
  var lower=bottom(.5*L)
  box(.5*L,16.386,.067,L+.047,.192,.299,SEAMS)
  box(.5*L,5.835,.027,L+.006,20.865,.059,EGGSHELL)
  if i in [47,52,57,62]:
   box(L*.5,(-4.598+lower)*.5,.123,.331,-4.598-lower,.292,EGGSHELL)
  elif i>46:
   box(L*.5,(-4.598+lower)*.5,.042,L+.019,-4.598-lower,.086,SEAMS)
  box(.5*L,-4.515,.086,L+.022,.166,.216,EGGSHELL)
  if i in [48,49,50,51,53,54,55,56,58,59,60,61]:
   for k in 4:curve_pane(k*2.914-1.715,1.483)
  if i>=57 and i<=61:curve_pane(13.438,1.724)
  if i in [59,60,61]:curve_pane(11.637,1.709)
  if i==61:curve_pane(9.815,1.794)

func curve_pane(y,h):
 var x=L*.5
 box(x,y,.111,L+.031,h+.15,.132,WOODWORK)
 d.box(pt(x,y,.185),Vector3(L-.067,h,.036),d.panes[0],f.basis.get_euler().y)
 box(x,y-h*.5-.064,.163,L+.042,.083,.237,SILLS)
 curved+=1

func bottom(x):
 var site=pt(x,0.,.419)
 return d.height(site.x,site.z)-.23

func seminary_sash(x,y,w,h):
 box(x,y,.147,w+.159,h+.171,.097,REVEAL)
 box(x,y,.196,w,h,.107,WOODWORK)
 d.box(pt(x,y,.257),Vector3(w-.132,h-.109,.03),d.panes[int(rng.randf()<.087)],f.basis.get_euler().y)
 box(x,y,.298,.058,h,.067,WOODWORK)
 box(x,y-h*.5-.037,.252,w+.194,.085,.313,SILLS,2)
 lights+=1

func entry(x):
 var base=bottom(x)+.339
 box(x,base+1.236,.195,2.127,2.486,.162,WOODWORK)
 for s in S:
  d.box(pt(x+.491*s,base+1.433,.309),Vector3(.854,1.886,.055),d.panes[0],f.basis.get_euler().y)
  box(x+s*.152,base+1.127,.406,.055,.533,.085,SEAMS,2)
 box(x,base-.193,.478,2.336,.386,.878,ROCK)
 d.barrier(pt(x,base-.193,.478),Vector3(2.336,.386,.878)).basis=f.basis
 box(x,base+2.608,.572,2.852,.177,1.132,EGGSHELL)

func gable(a,b,left,peak,high,right):
 var w=b-a
 var center=(a+b)*.5
 var foot=bottom(center)
 var edge=minf(left,right)-.065
 box(center,(foot+edge)*.5,.052,w-.038,edge-foot,.099,WSD_PLASTER)
 box(center,foot+.338,.129,w-.006,.727,.133,REVEAL)
 for side in S:
  var end=a if side<0. else b
  var eave=left if side<0. else right
  var dx=peak-end
  var dy=high-eave
  var slope_length=sqrt(dx*dx+dy*dy)
  # Half gables meet at the existing, slightly asymmetric apex.
  var p=pt(end,edge,.109)
  var q=pt(peak,edge,.109)
  var r=pt(peak,high-.087,.109)
  var t=pt(end,eave-.066,.109)
  m.layer(1).quad(p,q,r,t,f.basis.z,WSD_PLASTER)
  var angle=atan2(dy,dx)
  box((peak+end)*.5,(high+eave)*.5-.206,.237,slope_length,.373,.343,EGGSHELL,1,angle)
  box((peak+end)*.5,(high+eave)*.5,.283,slope_length+.072,.101,.406,SEAMS,2,angle)
  box(end-side*.113,(foot+eave)*.5,.187,.219,eave-foot,.314,EGGSHELL)
  var x=center+side*w*.213
  for floor_no in 5:seminary_sash(x,-3.479+floor_no*3.218,1.674,1.516)
  var base=bottom(x)
  var sill=maxf(-7.594,base+.575)
  var head=-5.264
  var mid=(sill+head)*.5
  box(x,mid,.137,2.131,head-sill,.067,SEAMS)
  for s in S:
   var edge_x=x+s*.993
   box(edge_x,mid,.196,.134,head-sill,.169,REVEAL)
   box(x+s*.441,mid,.197,.788,head-sill-.172,.051,WOODWORK)
   d.box(pt(x+s*.441,mid,.243),Vector3(.699,head-sill-.276,.028),d.panes[0],f.basis.get_euler().y)
  box(x,head,.209,2.187,.194,.232,REVEAL)
  box(x,mid,.254,.086,head-sill,.064,WOODWORK)
  box(x,sill-.067,.218,2.124,.142,.365,SILLS)
  var h=sill-.138-base
  box(x,base+h*.5,.146,2.126,h,.057,REVEAL)
  var tx=peak+side*.834
  var p1=pt(tx-side*.32,12.377,.146)
  var p2=pt(tx+side*.32,12.377,.146)
  var p3=pt(tx-side*.32,13.858,.146)
  m.layer(1).quad(p1,p2,p3+f.basis.x*side*.036,p3,f.basis.z,WOODWORK)
  box(tx,12.317,.198,.777,.083,.231,SILLS)
 counts.append([snappedf(peak,.01),snappedf(high,.001)])

