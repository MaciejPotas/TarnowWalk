extends "res://v660/zydowska.gd"

# Sowińskiego 2, two photographs from the Mościckiego junction.
# The shared datum belongs to the cornice, not to the sloping pavement.
const SANDSTONE=Color("98836c")
const PUTTY=Color("b8a995")
const WARM=Color("dbc7aa")
const SHADE=Color("735f51")
const FRAME=Color("eae4da")

func streets(district):
 d=district
 rng.seed=221854
 address=2
 m.group="Sowinskiego_2_D7D4"
 grades[m.group]=-6.22
 plane(Vector2(-230.11,36.28),Vector2(-214.19,42.62))
 stonework(false)
 plane(Vector2(-214.19,42.62),Vector2(-211.,40.04))
 stonework(true)
 install_fronts()

func stonework(corner):
 wall(3.721,-.409,WARM,SANDSTONE)
 box(L*.5,-5.875,.246,L,3.664,.113,PUTTY)
 box(L*.5,-6.302,.316,L,1.091,.084,SHADE)
 step_band(L*.5,-4.067,.324,L,PUTTY)
 var axes=[L*.5] if corner else [1.32,3.765,6.195,9.117,11.203,14.808]
 var piers=[.235,L-.235] if corner else [.201,7.535,12.407,L-.235]
 for pane in 9:
  var h=-3.779+.367*pane
  box(L*.5,h,.248,L,.344,.068,SANDSTONE.lightened(rng.randf_range(.006,.054)))
  for k in int(L/.391):
   var u=(k+.5)*.391
   var clear=true
   for x in axes:
    if absf(x-u)<.887 and pane>0 and pane<8:clear=false
   if clear:
    box(u,h,.293,.208,.173,.07,PUTTY)
    box(u,h+.024,.326,.168,.132,.023,SANDSTONE)
 for x in piers:
  for k in 9:
   box(x,-3.779+.367*k,.328,.429,.332,.171,SHADE)
   box(x,-3.779+.367*k,.408,.393,.301,.058,SANDSTONE)
  box(x,1.364,.277,.392,2.788,.219,PUTTY)
  box(x,1.362,.397,.264,2.521,.063,WARM)
  step_band(x,2.859,.338,.475,SANDSTONE)
  for side in S:dot(x+side*.126,2.728,.577,.089,PUTTY,.085)
 box(L*.5,-.06,.269,L,.504,.14,PUTTY)
 box(L*.5,.221,.374,L,.082,.231,SHADE)
 box(L*.5,3.129,.285,L,.468,.138,SANDSTONE)
 box(L*.5,2.907,.367,L,.083,.194,PUTTY)
 for k in int(L/.444):
  var u=.211+k*.444
  dot(u,3.119,.393,.123,SHADE,.057)
  dot(u,3.119,.429,.083,PUTTY,.041)
 for i in axes.size():
  var x=axes[i]
  var w=1.226 if corner or i==5 else 1.101
  var foot=level(x)
  if !corner and i==1:
   portal(x,1.043,-4.39,.082,1,EBONY)
  else:
   var top=-4.542
   hatch(x,foot+.118,top,w-.19,true)
   for sign_x in S:
    beam(Vector3(x+sign_x*.417,foot+.149,.524),Vector3(x-sign_x*.417,top,.524),.019,IRON,2)
  plain_sash(x,-2.28,w,2.162,FRAME,.416)
  box(x,-3.468,.427,w+.267,.178,.292,PUTTY)
  box(x,-3.742,.339,w+.106,.387,.136,SANDSTONE)
  box(x,-1.052,.423,.241,.293,.19,SHADE)
  for k in 3:box(x+(k-1)*.063,-1.048,.536,.037,.24,.051,PUTTY)
  var low=.011 if corner else .244
  plain_sash(x,(low+2.199)*.5,w,2.199-low,FRAME,.339)
  for side in S:
   box(x+side*(w*.5+.089),1.277,.383,.128,2.131,.206,PUTTY)
   box(x+side*(w*.5+.089),1.291,.482,.065,1.969,.055,WARM)
  if i==5 or corner:
   for t in 2:arc(x,2.329+t*.118,.437,.816,.332,.064,PUTTY if t else SHADE)
   for k in 5:dot(x+(k-2)*.124,2.377+sin(k*PI/4.)*.044,.412,.068,SANDSTONE,.092)
  elif i<3:
   dot(x,2.371,.407,.124,SANDSTONE,.093)
   dot(x,2.372,.462,.056,WARM,.056)
  step_band(x,2.32,.314,w+.218,PUTTY)
  box(x,-.068,.357,w+.098,.296,.074,SANDSTONE)
  box(x,-.068,.402,w-.017,.221,.04,PUTTY)
 if corner:
  balcony()
 else:
  downpipe(7.398,3.628)
  step_band(10.16,2.641,.377,3.85,SANDSTONE)
  box(16.388,-4.394,.343,.338,.254,.079,Color("3a6176"),2)
  plaque(16.388,-4.394,.402,"2",.129,IVORY)

func balcony():
 var x=L*.5
 box(x,-.025,.905,2.668,.218,1.273,PUTTY)
 box(x,.082,.915,2.715,.045,1.313,SHADE,2)
 for y in [.199,1.091]:
  box(x,y,1.491,2.586,.055,.051,IRON,2)
  for s in S:box(x+s*1.261,y,.944,.058,.057,1.151,IRON,2)
 for k in 13:
  var t=x+(k-6)*.21
  box(t,.635,1.484,.034,.926,.032,IRON,2)
  if k%2==1:
   for s in S:
    beam(Vector3(t,.234,1.499),Vector3(t+s*.208,.644,1.499),.018,IRON,2)
    beam(Vector3(t,.994,1.499),Vector3(t+s*.208,.644,1.499),.018,IRON,2)
 for s in S:
  for k in 6:box(x+s*1.26,.632,.418+.18*k,.034,.926,.034,IRON,2)
  box(x+s*.887,-.294,.763,.184,.333,.934,SANDSTONE)
  beam(Vector3(x+s*.516,4.479,.37),Vector3(x+s*1.503,4.123,.37),.079,PUTTY)
 box(x,3.928,.157,3.399,.557,.443,SANDSTONE)
 for k in 16:
  var t=(k-7.5)*.167
  var h=.056+.571*exp(-t*t*2.65)
  box(x+t,4.171+h*.5,.148,.168,h,.434,PUTTY)
  box(x+t,4.17+h,.178,.182,.065,.531,SHADE)
 dot(x,4.384,.37,.229,SANDSTONE,.101)
 dot(x,4.384,.447,.113,WARM,.062)
 box(x-1.026,-3.283,.467,1.414,.257,.117,Color("6b4038"),2)
 plaque(x-1.026,-3.283,.542,"Mościckiego",.137,IVORY)
