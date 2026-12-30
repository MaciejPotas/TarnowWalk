extends "res://v660/zydowska.gd"

# Western frontage and Bema return. Follow the party wall and the step in
# the surveyed plan. Heights of the glass, recess and joinery are estimates.
const CHALK_U=Color("f3f1e7")
const DUST_U=Color("bfb8a8")
const BRONZE_U=Color("493b31")
const CORNER_U=Vector2(-101.54,220.43)
const WEST_U=Vector2(-102.46,205.01)
const LANDING_U=-3.69
const LOW_U=4.14
const HIGH_U=9.51

func streets(city):
 d=city
 rng.seed=11810
 m.group="Urszulanki_11FA"
 grades[m.group]=-6.39
 plane(Vector2(-116.74,174.6),Vector2(-105.87,206.38))
 enclosure()
 m.group="Kolbe_11F6"
 grades[m.group]=-4.61
 plane(WEST_U,CORNER_U)
 glazing()
 porch()
 plane(CORNER_U,Vector2(-82.06,218.7))
 nave_return()
 install_fronts()
 print("TW660 Urszulanki ",JSON.stringify([11,3,8,LANDING_U,HIGH_U,LOW_U]))

func enclosure():
 # Eleven axes, in three groups. No balconies and no street doorway.
 var olive=Color("b5ab8d")
 var rusticated=Color("6d6659")
 var stone=Color("c2b9a2")
 var axes=[.058,.151,.244,.344,.422,.501,.58,.659,.738,.85,.942]
 box(.5*L,1.937,.099,L,8.513,.164,olive)
 box(.5*L,-4.821,.098,L,5.055,.168,rusticated.darkened(.23))
 for j in 10:
  box(.5*L,-6.488+j*.433,.184,L,.407,.124,rusticated)
 for x in [.015,.291,.792,.983]:
  box(x*L,1.79,.188,.291,8.21,.165,olive.darkened(.08))
  box(x*L,-4.586,.231,.332,4.421,.163,rusticated)
 for y in [-5.792,-2.433,-2.151,1.445,5.867,6.055]:
  box(.5*L,y,.255,L,.168,.397,stone if y<5. else rusticated)
  box(.5*L,y+.097,.302,L,.052,.408,SLATE)
 for i in axes.size():
  var x=axes[i]*L
  for j in 3:
   var cy=[-4.063,-.016,2.994][j]
   var h=[2.19,2.424,2.178][j]
   var w=1.154 if j>0 else 1.072
   sash(x,cy,w,h,CHALK_U,2,false,.319)
   box(x,cy,.461,.043,h,.042,CHALK_U)
   if j==0:
    grill(x,cy-h*.5,.515,w,h,false)
    box(x,cy+h*.5+.115,.505,.237,.381,.174,CHALK_U)
   if j==1:
    var apex=cy+h*.5+.315
    box(x,apex,.375,1.83,.153,.389,rusticated)
    if i in [1,2,9,10]:
     for side in S:
      box(x+side*.438,apex+.208,.387,1.039,.111,.463,rusticated,1,-side*.445)
   if j==2:
    box(x,cy+h*.5+.174,.356,.246,.264,.17,stone)
    box(x,5.292,.208,.37,.153,.084,DARK)
  for side in S:
   box(x+side*.412,-2.69,.351,.126,.343,.193,rusticated)
 for x in [.187,L*.795,L-.206]:
  beam(Vector3(x,level(x),.536),Vector3(x,6.102,.536),.066,SLATE,2)
  for y in [-4.6,-1.7,1.1,4.72]:dot(x,y,.535,.085,IRON,.15)

func glazing():
 # Continuous folded roof behind the asymmetric western glazing.
 var far_left=Vector3(-80.4,HIGH_U,196.72)
 var far_right=Vector3(-82.06,LOW_U,218.7)
 var a=pt(0.,HIGH_U,.28)
 var b=pt(L,LOW_U,.28)
 m.layer(1).quad(a,b,far_right,far_left,Vector3.UP,SLATE)
 m.layer(1).quad(far_left,far_right,far_right-Vector3.UP*5.,far_left-Vector3.UP*10.,Vector3.RIGHT,CHALK_U)
 var width=L/16.
 for j in 16:
  var x=(j+.5)*width
  var top=lerpf(HIGH_U,LOW_U,x/L)-.56
  var metal=Color("525556")
  box(x,.691,.184,width+.012,2.776,.286,CHALK_U)
  box(x-width*.5,.819,.358,.085,2.629,.114,metal)
  var lower=1.974
  var tint=[Color("536579"),Color("647b87"),Color("5c7383"),Color("485e75")][(j*7)%4]
  var x0=x-width*.5
  var x1=x+width*.5
  var h0=lerpf(HIGH_U,LOW_U,x0/L)-.53
  var h1=lerpf(HIGH_U,LOW_U,x1/L)-.53
  var bands=maxi(1,roundi((top-lower)/.67))
  for k in bands:
   var u=k/float(bands)
   var v=(k+1)/float(bands)
   var pane=tint.lightened(.086*u).darkened(rng.randf_range(.0,.089))
   m.layer(2).quad(pt(x0,lerpf(lower,h0,u),.173),pt(x1,lerpf(lower,h1,u),.173),
     pt(x1,lerpf(lower,h1,v),.173),pt(x0,lerpf(lower,h0,v),.173),f.basis.z,pane)
  box(x0,(lower+h0)*.5,.249,.068,h0-lower+.08,.176,DUST_U)
  if j<2:
   for slat in int((top-lower)/.193):
    box(x,lower+.071+slat*.193,.328,width,.111,.131,SLATE,2)
  else:
   for bar in int((top-lower)/1.18):
    box(x,lower+1.12+bar*1.18,.228,width,.031,.064,metal,2)
 var delta=HIGH_U-LOW_U
 box(L*.5,(HIGH_U+LOW_U)*.5-.286,.243,sqrt(L*L+delta*delta)+.23,.809,.722,CHALK_U,1,-atan2(delta,L))
 box(L*.5,1.974,.24,L,.164,.398,IRON)
 box(.102,5.684,.414,.383,15.07,.399,CHALK_U)
 box(.102,11.816,.411,3.83,.287,.329,CHALK_U)
 box(L-.186,1.197,.227,.612,6.094,.609,CHALK_U)
 box(L*.5,-.511,.663,L+.53,.356,1.614,CHALK_U)
 box(L*.5,-.292,1.409,L+.58,.072,.191,SLATE)

func porch():
 # The lower facade is recessed in the southern part of the footprint.
 var start=5.44
 var depth=-2.271
 var stop=L-.387
 var center=(start+stop)*.5
 box(start*.5,-3.331,.382,start,5.324,.168,DUST_U)
 box(center,-3.132,depth,stop-start,5.338,.182,DUST_U)
 box(center,-.714,-.886,stop-start,.191,3.068,DUST_U)
 for x in [start,stop]:
  box(x,-2.282,-.966,.238,3.43,2.889,DUST_U)
  d.barrier(pt(x,-2.328,-.966),Vector3(.238,3.664,2.889)).basis=f.basis
 for j in 2:
  var x=center+(j-.5)*1.354
  box(x,LANDING_U+1.337,depth+.154,1.34,2.675,.168,BRONZE_U,2)
  for n in 5:
   for k in 3:
    var face=BRONZE_U.lightened(rng.randf_range(.01,.161))
    box(x+(k-1)*.399,LANDING_U+.32+n*.5,depth+.263,.384,.48,.052,face,2)
  box(x+(1.-2.*j)*.532,LANDING_U+1.107,depth+.374,.049,.485,.109,GILD,2)
 box(center,LANDING_U+2.787,depth+.178,3.012,.202,.254,SLATE)
 for x in [2.83,center+3.108]:
  var z=.53 if x<start else depth+.142
  box(x,-2.008,z,1.611,.836,.118,BRONZE_U)
  for i in 3:box(x+(i-1)*.459,-2.004,z+.072,.402,.628,.042,CHALK_U)
 box(center,LANDING_U-.743,-.793,stop-start,1.486,2.943,ROCK)
 d.barrier(pt(center,LANDING_U-.743,-.793),Vector3(stop-start,1.486,2.943)).basis=f.basis
 # At the northern end of the steps the pavement is lower. Continue
 # the same risers into the hill until even the low edge meets grade.
 for j in 13:
  var z=.859+j*.319
  var top=LANDING_U-j*.142
  box(center,top-.706,z,stop-start,1.412,.324,ROCK)
  box(center,top-.034,z,stop-start,.068,.34,DUST_U)
  d.barrier(pt(center,top-.706,z),Vector3(stop-start,1.412,.324)).basis=f.basis
 display_light(center,-1.045,-1.529,3.61,.537)

func nave_return():
 var ivory=Color("eee8d8")
 var ashlar=Color("c8c0b4")
 box(L*.5,-1.158,.048,L,10.505,.264,ivory)
 box(L*.5,-4.832,.214,L,3.365,.174,ashlar)
 for i in 7:box(L*.5,-2.962+i*.331,.204,L,.034,.05,DUST_U)
 step_band(L*.5,3.773,.216,L,ivory)
 box(L*.5,4.079,.209,L,.146,.576,SLATE)
 for j in 8:
  var x=(j+.5)*L/8.
  box(x,1.074,.211,1.219,3.049,.101,DUST_U)
  for i in 16:
   var dx=(i-7.5)*.076
   var height=sqrt(.61*.61-dx*dx)
   box(x+dx,2.586+height*.5,.212,.077,height+.024,.099,DUST_U)
  for s in S:box(x+s*.645,1.075,.303,.121,3.056,.226,ivory)
  arc(x,2.603,.315,.645,.642,.077,ivory)
  box(x,-.45,.284,1.451,.124,.366,ashlar)
 box(.258,-1.089,.227,.497,10.313,.426,CHALK_U)
 d.barrier(pt(1.364,-2.85,.064),Vector3(2.777,3.78,.203)).basis=f.basis
