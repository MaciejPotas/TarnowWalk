extends "res://v660/east.gd"

# Kopernika 5, survey D6B6. Street order west to east, positive z faces the
# road. Preserve the stepped GML wall, including the 0.30 m central offset.
# References: Commons Tarnow szkola miejska 1, 2, 3 and 4, kolb4609.
const CREAM=Color("f1e6d4")
const BISCUIT=Color("d9c2a8")
const SAND=Color("c49f7b")
const BASEMENT=Color("746e68")
const FRAME=Color("f2efe9")
const CARVED=Color("95775a")
const LETTER=Color("963f26")
const VARNISH=Color("674435")
var sills=[]
var counts=[]
var datum=0.

func rebuild(city,row,level):
 d=city
 datum=level
 m.group="Kopernika_5_D6B6"
 grades[m.group]=datum
 rng.seed=1874
 address=5
 for section in [[1,2,5,16.63],[3,4,3,16.72],[5,6,2,18.],[7,9,3,18.],[10,11,2,18.],[12,13,3,16.7],[14,15,5,16.62]]:
  var start=row[1][section[0]]
  var finish=row[1][section[1]]
  var line=Vector2(finish[0]-start[0],finish[1]-start[1])
  f=Transform3D(Basis(Vector3.UP,-line.angle()),Vector3(start[0],datum,start[1]))
  L=line.length()
  var count=section[2]
  var middle=section[0]==7
  var main=section[3]==18.
  var wing=count==5
  var height=section[3]
  var render=BISCUIT if main or wing else SAND
  var crown=height-.38
  counts.append(count)
  box(L*.5,(height-1.42)*.5,.103,L,height+1.42,.133,render)
  box(L*.5,.014,.196,L,2.795,.131,BASEMENT)
  for course in [1.459,2.227,5.959,10.804,crown]:
   if middle and course<2.3:continue
   if wing and course<2.3:
    var span=L*.5-1.621
    for side in S:step_band(L*.5+side*(L-span)*.5,course,.217,span,ROCK)
   else:step_band(L*.5,course,.217,L,CREAM if course>2.3 else ROCK)
  for j in 6:
   box(L*.5,2.612+.546*j,.181,L,.017,.041,render.darkened(.235))
  box(L*.5,crown-.371,.256,L,.187,.246,CREAM)
  box(L*.5,crown+.157,.319,L,.058,.673,SLATE)
  box(L*.5,crown+.194,.325,L,.02,.71,FRAME,6)
  if main:
   for j in roundi(L/.344):
    box(.155+.344*j,crown-.229,.437,.141,.15,.188,CARVED)
  var pitch=L/count
  for i in count:
   var x=(i+.5)*pitch
   var center=i==count/2
   if middle or (wing and center):
    gateway(x,center,middle)
   else:
    light(x,2.25,4.632,1.356,true,false)
    box(x,1.805,.215,pitch-.22,.525,.113,CREAM)
    box(x,1.805,.276,pitch-.312,.427,.037,render)
    var ground=local_grade(x)
    if ground<.647:cellar(x,ground)
   var broad=middle and center
   light(x,7.016,9.982,1.55 if middle else 1.465,false,false)
   light(x,11.774,14.934 if main else 15.307,2.28 if broad else 1.44,main,broad)
   if not main and not wing:
    for floor_y in [10.33,15.54]:
     box(x,floor_y,.289,1.92,.133,.326,CREAM)
     if floor_y<11.:
      for k in 11:box(x+.151*(k-5),floor_y-.133,.334,.077,.113,.153,CARVED)
   else:
    if middle or (wing and center):rail(x,6.192,pitch-.382)
    else:
     box(x,6.542,.21,pitch-.419,.562,.118,render.lightened(.174))
     if wing:dot(x,6.54,.285,.119,CARVED)
    for side in S:
     var u=x+side*(pitch*.5-.146)
     if u<.225 or u>L-.225:continue
     pier(u,6.074,10.372,.208 if not middle else .323)
     pier(u,10.88,16.398 if main else 15.838,.264 if not middle else .351)
  if main or wing:
   for side in S:
    var end=L*.5+side*(L*.5-.065)
    # The two joints between the central pavilion and its cheeks
    # already have pilasters on the projecting plane.
    if section[0]==5 and side>0. or section[0]==10 and side<0.:continue
    for part in [[1.237,5.91],[6.033,10.72],[10.822,crown-.437]]:
     pier(end,part[0],part[1],.474)
  if wing:
   pediment(L*.5,crown+.172,4.35,.90)
  if middle:inscriptions()
  if section[0] in [3,12]:
   var pipe=.099 if section[0]==3 else L-.099
   beam(Vector3(pipe,local_grade(pipe)+.117,.491),Vector3(pipe,crown,.491),.079,STOUT,2)
   for ring in 7:box(pipe,1.52+ring*2.235,.376,.204,.058,.352,STOUT)
 install_fronts()
 print("TW660 Kopernika 5 ",JSON.stringify([counts,sills]))

func local_grade(x):
 var p=pt(x,0.,.52)
 return preload("res://v660/promenade.gd").floor_sample(d,p)-datum

func cellar(x,ground):
 var lo=ground+.168
 var height=1.179-lo
 box(x,(lo+1.179)*.5,.266,1.503,height,.119,ROCK)
 box(x,(lo+1.179)*.5,.325,1.23,height-.155,.114,SLATE)
 for i in 7:
  box(x+(i-3)*.153,(lo+1.179)*.5,.397,.023,height-.12,.039,IRON,2)
 box(x,lo+.52*height,.401,1.267,.034,.044,IRON,2)

func pier(x,lo,hi,width):
 box(x,(hi+lo)*.5,.287,width,hi-lo,.268,CREAM)
 for foot in [lo+.11,hi-.103]:
  box(x,foot,.36,width+.082,.216,.231,CREAM.darkened(.104))
  for side in S:box(x,foot+side*.095,.392,width+.108,.034,.23,CREAM)
 if hi<16.75 and lo>6.:
  box(x,hi-.11,.473,width+.074,.166,.064,CARVED)
  for side in S:dot(x+side*width*.316,hi-.079,.516,.068,ROCK,.056)
  dot(x,hi-.129,.523,.074,CARVED.lightened(.12),.051)

# Two extruded voussoir bands around each semicircular head. The mullions
# meet the underside of the fanlight, leaving the central glazing unobstructed.
func curve(x,y,z,r,thick,c,span=PI):
 var layer=m.layer(1)
 for j in 20:
  var a=PI*.5+span*(j/20.-.5)
  var b=PI*.5+span*((j+1)/20.-.5)
  var u=Vector3(cos(a),sin(a),0.)
  var v=Vector3(cos(b),sin(b),0.)
  var base=Vector3(x,y,z)
  var p=base+u*r
  var q=base+v*r
  var t=q+v*thick
  var s=p+u*thick
  var back=Vector3.FORWARD*.11
  layer.quad(f*p,f*q,f*t,f*s,f.basis.z,c)
  layer.quad(f*p,f*q,f*(q+back),f*(p+back),-(f.basis*u),c.darkened(.21))
  layer.quad(f*t,f*s,f*(s+back),f*(t+back),f.basis*v,c)

func light(x,bottom,top,width,round_top,wide):
 var height=top-bottom
 var center=(bottom+top)*.5
 var glass_tone=Color("4b596a") if rng.randf()>.177 else Color("ad8762")
 box(x,center,.217,width+.174,height+.103,.119,CREAM)
 box(x,center,.295,width,height,.095,FRAME)
 d.box(pt(x,center,.349),Vector3(width-.126,height-.129,.032),d.panes[1 if glass_tone.r>.5 else 0],f.basis.get_euler().y)
 box(x,bottom-.043,.354,width+.29,.096,.36,STOUT)
 for s in S:box(x+s*(width*.5+.086),center,.319,.07,height,.084,CREAM)
 for i in [-1,0,1] if wide else [0]:
  box(x+i*width*.226,center,.397,.055,height,.073,FRAME)
 for frac in [.326,.674]:box(x,bottom+frac*height,.395,width,.057,.058,FRAME)
 if round_top:
  dot(x,top,.229,width*.50,FRAME,.179)
  dot(x,top,.32,width*.5-.045,glass_tone,.043,2)
  curve(x,top,.348,width*.5,.108,CREAM)
  curve(x,top,.392,width*.5+.074,.049,CREAM.lightened(.09))
  for j in [-1,0,1]:
   var theta=PI*.5+j*.706
   beam(Vector3(x,top,.372),Vector3(x+cos(theta)*width*.489,top+sin(theta)*width*.489,.372),.017,FRAME,1,6)
  box(x,top,.414,width,.07,.068,FRAME)
 else:
  box(x,top+.077,.35,width+.269,.122,.18,CREAM)
  box(x,top+.183,.309,width+.316,.053,.172,ROCK)

func rail(x,y,width):
 for edge in [0.,.571]:box(x,y+edge,.429,width,.073,.267,ROCK)
 for i in 9:
  var u=x+(i-4)*width/9.
  beam(Vector3(u,y,.429),Vector3(u,y+.567,.429),.039,ROCK,1,7)
  beam(Vector3(u,y+.085,.429),Vector3(u,y+.269,.429),.077,CARVED,1,8)
  for dy in [.086,.427]:box(u,y+dy,.429,.117,.072,.118,CREAM)

func gateway(x,center,middle):
 var ground=local_grade(x)
 var width=1.94 if center else 1.65
 var spring=4.449 if center else 3.037
 var clear=spring-ground
 sills.append([pt(x,0.,0.).x,datum+ground])
 # Dark reveals in the secondary openings, separate stone archivolts.
 box(x,(spring+ground)*.5,.257,width+.084,clear,.141,VARNISH)
 dot(x,spring,.245,width*.5,VARNISH,.123)
 dot(x,spring,.322,width*.438,Color("282420"))
 for s in S:
  var u=x+s*width*.235
  box(u,ground+clear*.5,.335,width*.435,clear-.104,.092,VARNISH.lightened(.064))
  box(u,ground+clear*.601,.388,width*.327,clear*.604,.046,VARNISH.darkened(.279))
  d.box(pt(u,ground+clear*.602,.421),Vector3(width*.241,clear*(.374 if center else .515),.029),d.panes[0],f.basis.get_euler().y)
  box(u,ground+clear*.161,.399,width*.348,clear*.197,.062,VARNISH.darkened(.19))
  box(u,ground+clear*.159,.437,width*.285,clear*.146,.028,VARNISH)
  box(x+s*.086,ground+1.13,.493,.033,.361,.076,GILD,2)
  var post=x+s*(width*.5+.149)
  box(post,(ground+spring)*.5,.311,.272,clear,.319,CREAM)
  box(post,spring,.392,.359,.132,.332,ROCK)
  box(post,ground+.344,.39,.32,.747,.26,BASEMENT)
 for j in 7:
  var t=PI*j/6.
  beam(Vector3(x,spring,.364),Vector3(x+.44*width*cos(t),spring+.44*width*sin(t),.364),.018,IRON,2,6)
 curve(x,spring,.459,width*.5,.208,CREAM)
 curve(x,spring,.493,width*.5+.147,.062,ROCK)
 box(x,ground+.014,.333,width+.146,.114,.559,ROCK)
 box(x,spring,.379,width,.089,.129,VARNISH)
 if not center:
  box(x,4.987,.199,width-.076,.794,.134,Color("594e43"))
  for side in S:
   var edge=x+side*(width*.5-.045)
   box(edge,4.987,.372,.138,.815,.358,ROCK)
   box(edge-side*.154,5.118,.496,.185,.597,.376,CREAM)
   for k in 4:
    box(edge-side*.154,5.061+.11*k,.621+.052*k,.198+.019*k,.122,.207+.082*k,CARVED)
  box(x,5.347,.376,width,.121,.407,CREAM)
  profile(x,4.589,.397,[[0.,.183],[.12,.117],[.297,.113],[.493,.281],[.631,.315],[.69,.359]],CARVED)
  box(x,5.504,.237,width+.399,.158,.853,CREAM)
 if center:
  for s in S:
   var u=x+s*(width*.5+.47)
   pier(u,ground-.04,5.611,.411)
   box(u,3.588,.457,.069,1.187,.088,CARVED,2)
   box(u,5.838,.527,.482,.48,.448,CARVED)
   for side in S:dot(u+side*.104,5.79,.768,.093,ROCK,.092)
  box(x,5.628,.472,1.196,.539,.204,CARVED)
  for j in 9:
   var t=j*.339-1.355
   box(x+.429*sin(t),5.511+.132*cos(t),.606,.061,.356,.139,ROCK,1,-t)
  if middle:
   box(x-2.779,4.15,.501,1.031,.454,.037,LETTER)
   plaque(x-2.779,4.211,.533,"SZKOŁA",.081,FRAME)
   plaque(x-2.779,4.081,.533,"PODSTAWOWA",.069,FRAME)
   box(x+1.362,2.786,.604,.245,.31,.043,Color("254575"))
   display_light(x,4.994,1.936,7.527,1.17)
   plaque(x+1.362,2.786,.642,"5",.175,FRAME)

func pediment(x,y,width,rise):
 var radius=(width*width*.25+rise*rise)/(2.*rise)
 var angle=2.*asin(width*.5/radius)
 for layer in [[.0,.078,ROCK],[.061,.075,CREAM],[.122,.048,CARVED]]:
  curve(x,y+rise-radius,.498+layer[0],radius+layer[0],layer[1],layer[2],angle)
 box(x,y,.442,width+.384,.122,.481,CREAM)
 dot(x,y+.28,.481,.106,CARVED)

func inscriptions():
 var x=L*.5
 box(x,10.551,.443,L+.164,.422,.151,CREAM)
 for s in S:
  var u=x+2.886*s
  box(u,10.96,.417,2.52,.102,.197,ROCK)
  box(u,11.31,.37,2.489,.404,.127,CARVED)
  for k in 9:dot(u+.221*(k-4),11.31,.472,.079,ROCK)
 pediment(x,10.926,3.462,.586)
 plaque(x,10.566,.541,"W ROKU     WYBUDOWANA     1 8 7 4.",.307,LETTER)
 box(x,16.925,.351,L,.546,.32,CREAM)
 plaque(x,16.907,.539,"S Z K O Ł A    M I A S T A    T A R N O W A",.297,LETTER)
 for s in S:
  var u=x+s*1.082
  dot(u,16.07,.439,.149,CARVED)
  for k in 4:
   dot(u-s*.17*k,16.075+.116*k,.477,.114,ROCK)
 box(x,18.127,.074,6.602,.946,.438,CREAM)
 box(x,18.621,.09,6.739,.132,.631,ROCK)
 for offset in [-2.814,-1.272,1.272,2.814]:
  box(x+offset,18.324,.099,.321,.967,.512,BISCUIT)
  box(x+offset,18.826,.099,.434,.089,.573,STOUT)

