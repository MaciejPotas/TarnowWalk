extends RefCounted

# East facade from Ratusz_w_Tarnowie_-_3.jpg. Local X runs south to north.
# The continuous lime coat conceals the misaligned imported frames behind it.
const AXES=[3.69,7.064,12.688]
const GATE=6.98
const PIPE=9.79
var h
var stone
var light
var shade
var metal
var oak
var recess

func build(host,lime):
 h=host
 stone=h.d.material("b79a76",.78)
 light=h.d.material("eadabb",.79)
 shade=h.d.material("987d5d",.87)
 metal=h.d.material("363534",.54,.46)
 oak=h.d.material("79412a",.78)
 recess=h.d.material("251c19",.94)
 h.piece(8.028,4.122,.185,16.095,8.656,.37,lime)
 for strip in [[-.03,GATE-1.071],[GATE+1.071,16.079]]:
  var count=ceili((strip[1]-strip[0])/.159)
  var w=(strip[1]-strip[0])/count
  for j in count:
   var x=strip[0]+(j+.5)*w
   var tint=["633e30","573d31","644436","755342","664435"][(j*19+floori(j*.2))%5]
   h.piece(x,.065,.398,w-.008,.322,.115,h.d.material(tint,.81))
 for b in [[8.211,.065,.138],[8.294,.112,.171],[8.391,.072,.264]]:
  h.piece(8.027,b[0],.348,16.236,b[1],b[2],light)
 for x in AXES:upper(x)
 door()
 grille()
 drain()
 if "--historic" in OS.get_cmdline_user_args():
  print("TW_HALL_OPENINGS ",JSON.stringify([AXES,GATE,PIPE,h.base,h.base+h.frame*Vector3(16.06,0.,0.)]))

func upper(x):
 var y=5.695
 h.piece(x,5.861,.395,1.552,2.642,.176,stone)
 h.piece(x,y,.49,1.219,1.979,.1,recess)
 h.piece(x,y,.556,1.099,1.894,.036,h.d.glass)
 for side in [-1,1]:
  for k in 3:
   h.piece(x+side*(.615+.067*k),y,.539-.032*k,.058,2.148,.091,light if k!=1 else shade)
  h.piece(x+side*.564,y,.59,.056,1.942,.054,recess)
 for k in 3:h.piece(x+(k-1)*.269,y,.6,.078 if k==1 else .029,1.916,.061,recess)
 for k in 7:h.piece(x,y-.934+k*.312,.602,1.13,.098 if k==4 else .033,.056,recess)
 for b in [[4.577,1.689,.089,.261],[4.651,1.821,.063,.365],[6.727,1.417,.07,.235],[7.066,1.717,.091,.239],[7.147,1.902,.074,.345],[7.21,2.022,.049,.428]]:
  h.piece(x,b[0],.482,b[1],b[2],b[3],light if b[0]>7.1 else stone)
 h.piece(x,7.249,.493,2.032,.029,.438,light)

func door():
 var x=GATE
 var y=1.485
 h.piece(x,.732,.417,1.476,1.526,.116,recess)
 for i in range(-12,13):
  var dx=i*.056
  var height=y+sqrt(.72*.72-dx*dx)
  h.piece(x+dx,height*.5,.485,.057,height,.064,recess)
  h.piece(x+dx,height*.5,.519,.052,height-.086,.025,oak if i%4 else h.d.material("663823",.85))
 for s in [-1,1]:
  for i in 4:h.piece(x+s*.887,.186+i*.372,.497,.353,.369,.27,stone if i!=1 else shade)
  h.piece(x+s*.739,.741,.621,.058,1.49,.117,light)
  h.piece(x+s*.044,.762,.566,.069,1.511,.063,recess)
  for yy in [.312,1.283]:
   h.piece(x+s*.455,yy,.563,.439,.052,.044,metal)
  h.hoop(x+s*.144,.878,.598,.069,.021,metal)
 for i in 15:
  var t=(i+.5)*PI/15.
  h.piece(x+.89*cos(t),y+.89*sin(t),.51,.359,.192,.252,stone if i%2 else h.d.material("c2a582",.78),t)
 h.hoop(x,y,.626,.735,.061,light,0.,PI)
 h.hoop(x,y,.598,1.071,.049,light,0.,PI)
 h.piece(x,.017,.571,1.434,.111,.514,shade)
 h.piece(x,2.99,.471,.946,.836,.198,light)
 h.piece(x,2.99,.573,.737,.691,.08,recess)
 for j in range(-2,3):
  h.piece(x+.138*j,2.99,.643,.03,.705,.032,metal)
  h.piece(x,2.99+.13*j,.641,.744,.023,.021,metal)

func grille():
 var x=AXES[2]
 var y=1.99
 h.piece(x,y,.426,1.283,1.813,.192,stone)
 h.piece(x,y,.531,1.032,1.637,.077,recess)
 h.piece(x,y,.585,.924,1.525,.052,h.d.glass)
 h.piece(x,y-.91,.54,1.506,.093,.422,light)
 for s in [-1,1]:
  h.piece(x+.676*s,y,.74,.052,1.714,.053,metal)
  h.piece(x,y+s*.836,.739,1.395,.056,.055,metal)
  for i in range(-5,6):
   var dy=i*.273
   var a=maxf(-.66,-.83-dy)
   var b=minf(.66,.83-dy)
   var mid=(a+b)*.5
   h.piece(x+mid*s,y+mid+dy,.719+s*.014,(b-a)*sqrt(2.),.031,.031,metal,s*PI*.25)
 for k in range(-2,3):h.hoop(x+k*.256,2.917,.731,.092,.026,metal)

func drain():
 var copper=h.d.material("495049",.514,.421)
 h.piece(PIPE,4.048,.543,.172,8.171,.177,copper)
 for y in [.261,1.954,4.218,6.506,7.966]:
  h.piece(PIPE,y,.51,.245,.068,.321,metal)
 for k in 5:h.piece(PIPE,8.073+.081*k,.551,.212+k*.107,.088,.226+k*.063,copper)
 h.piece(PIPE,8.477,.55,.705,.098,.538,metal)

