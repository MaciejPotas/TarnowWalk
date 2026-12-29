extends "res://v660/switezianka.gd"

# Dom Konckich, Powstańców Warszawy 4. Retain the surveyed hipped roof
# and the polygonal southern bay. The street is east of the building.
const MORTAR_K=Color("c9ac87")
const CLINKER_K=Color("ac785b")
const TRIM_K=Color("e6cfa7")

func streets(district):
 d=district
 rng.seed=1906
 m.group="Konckich_E190"
 grades[m.group]=-12.531
 address=4
 plane(Vector2(-527.31,167.64),Vector2(-527.47,163.29))
 gallery()
 plane(Vector2(-527.25,163.28),Vector2(-527.43,158.38))
 two_levels(true)
 crest()
 plane(Vector2(-527.65,158.39),Vector2(-527.83,153.41))
 two_levels(false)
 plane(Vector2(-533.53,167.84),Vector2(-527.31,167.64))
 two_levels(false)
 plane(Vector2(-540.82,167.97),Vector2(-536.99,167.96))
 two_levels(false)
 install_fronts()

func base_k():
 wall(-2.379,-7.663,CLINKER_K,MORTAR_K,.139,true)
 box(L*.5,-12.003,.235,L,1.52,.148,Color("80695b"))
 for k in 8:
  var y=-11.056+.427*k
  box(L*.5,y,.221,L,.031,.042,COCOA_V)
  for j in 4:
   box((j+.26+.5*(k%2))*L/4.,y+.213,.222,.018,.386,.034,COCOA_V)
 step_band(L*.5,-7.633,.277,L,TRIM_K)
 step_band(L*.5,-2.62,.301,L,TRIM_K)

const COCOA_V=Color("856549")

func two_levels(center):
 base_k()
 var w=minf(.973,L*.214)
 var count=2 if center else 3
 for j in count:
  var x=L*.5+(j-(count-1)*.5)*(w+.129)
  plain_sash(x,-9.558,w,2.273,TRIM_K,.362)
  if j==0 or j+1==count:box(x,-8.209,.361,.251,.384,.237,TRIM_K)
 for j in 3:
  var x=L*.5+(j-1)*(w+.156)
  plain_sash(x,-5.464,w,2.804,TRIM_K,.383)
  dot(x,-3.96,.276,.326,COCOA_V,.151)
  box(x,-4.025,.437,w+.268,.166,.251,TRIM_K)
  arc(x,-3.933,.394,.387,.373,.063,MORTAR_K)
 step_band(L*.5,-6.966,.433,3.*w+.639,TRIM_K)
 for s in S:box(L*.5+s*(L*.5-.129),-5.113,.281,.252,4.481,.192,MORTAR_K)
 if not center:downpipe(L-.428,-2.352)

func crest():
 var x=L*.5
 box(x,-2.282,.357,L,.876,.31,CLINKER_K)
 for q in [[-1.11,-1.96,1.331],[1.11,-1.96,1.331],[0.,-.962,1.332]]:
  dot(x+q[0],q[1],.333,q[2],CLINKER_K,.426)
  arc(x+q[0],q[1],.549,q[2],q[2],.109,MORTAR_K,0. if q[0]>=0 else PI*.5,PI if q[0]<=0 else PI*.5)
 box(x,-1.879,.567,2.491,1.736,.113,CLINKER_K)
 arc(x,-2.733,.672,1.294,1.81,.095,MORTAR_K)
 fan_head(x,-2.46,.651,.541,EBONY)
 box(x,-2.794,.654,1.061,.682,.107,EBONY)
 box(x,-2.575,.748,.073,1.113,.092,TRIM_K)
 box(x,-2.467,.734,1.057,.072,.088,TRIM_K)
 step_band(x,-3.152,.638,1.37,TRIM_K)

func gallery():
 base_k()
 for k in 2:
  var floor_y=-11.804+4.366*k
  box(.5*L,floor_y+2.106,.278,L-.219,4.112,.204,COCOA_V)
  plain_sash(.535*L,floor_y+1.558,1.411,2.949,WOOD,.539)
  dot(.21*L,floor_y+2.465,.478,.421,EBONY,.106)
  for s in S:box(.21*L,floor_y+2.465,.581,.057,.816,.046,TRIM_K,1,s*.659)
  parapet(.5*L,floor_y,L-.481,1.672,true)
  for s in S:
   var x=.5*L+s*(.5*L-.273)
   box(x,floor_y+.628,1.627,.509,1.256,.499,TRIM_K)
   step_band(x,floor_y+1.263,1.569,.522,TRIM_K)
   beam(Vector3(x,floor_y+1.335,1.617),Vector3(x,floor_y+3.908,1.617),.158,MORTAR_K,1,14)
   box(x,floor_y+3.91,1.617,.465,.277,.476,TRIM_K)
   box(x,floor_y+4.077,1.617,.688,.102,.573,MORTAR_K)
   box(x,floor_y+4.213,.931,.483,.299,1.792,MORTAR_K)
  step_band(L*.5,floor_y+4.369,1.591,L,TRIM_K)
 box(L*.5,-2.732,.911,L+.221,.412,2.011,COCOA_V)
 step_band(L*.5,-2.456,1.762,L+.144,TRIM_K)
 d.barrier(pt(.5*L,-11.488,.813),Vector3(L,1.426,1.763)).basis=f.basis
