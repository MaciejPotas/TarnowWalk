extends "res://v660/north.gd"

# Kapitulna 10, DC66 edge 12. Heights in world coordinates.
const CHALK=Color("dfdcd2")
const CREAM=Color("f2ede1")
const MUSTARD=Color("c89c59")
const TRIM=Color("a87a42")
const TIN=Color("a0a09b")
const INK=Color("241e1d")
const BARK=Color("45302b")
const AXES=[2.534,6.195,9.968,13.574,17.392]

func install(district,corner,axis,front,length,low,high):
 d=district
 m.group="Kapitulna_10"
 grades[m.group]=9.1
 L=length
 f=Transform3D(Basis(axis,Vector3.UP,front),corner)
 var split=13.348
 box(L*.5,(low+split)*.5,.049,L,split-low,.106,CHALK)
 box(L*.5,(split+high)*.5,.049,L,high-split,.106,MUSTARD)
 box(L*.5,(low+9.587)*.5,.077,L,9.587-low,.09,Color("84837d"))
 box(L*.5,split-.172,.127,L,.085,.159,CHALK.darkened(.19))
 box(L*.5,split-.079,.146,L,.128,.191,CHALK)
 box(L*.5,split,.166,L,.062,.293,CREAM)
 for pair in [[.326,.13,.19],[.156,.22,.316],[.04,.086,.467]]:
  box(L*.5,high-pair[0],.148,L,pair[1],pair[2],TRIM)
 beam(Vector3(0.,high,.352),Vector3(L,high,.352),.113,TIN)
 for x in [.158,L-.133]:
  var pipe=Vector3(x,0.,.222)
  beam(pipe+Vector3.UP*low,pipe+Vector3.UP*10.286,.103,IRON)
  beam(pipe+Vector3.UP*10.28,pipe+Vector3.UP*13.383,.094,CHALK)
  beam(pipe+Vector3.UP*13.381,pipe+Vector3.UP*(high-.11),.089,TIN)
  beam(pipe+Vector3.UP*(high-.129),Vector3(x,high,.352),.09,TIN)
  for y in [9.56,10.31,11.538,13.271,15.567,17.86]:
   beam(pipe+Vector3.UP*y,pipe+Vector3.UP*(y+.047),.111,TIN)
 for i in AXES.size():
  var x=AXES[i]
  var w=2.357 if i in [0,4] else 1.174
  sash(x,15.446,w,2.428,i in [0,4],true)
  record(x,15.446,w,2.428,1,i,false)
  var grade=preload("res://v660/promenade.gd").floor_sample(d,pt(x,0.,.52))
  if i in [0,3]:
   var tall=2.164 if i==0 else 2.013
   var span=2.179 if i==0 else 1.125
   var center=12.493-tall*.5
   if i==0:display(x,center,span,tall,false)
   else:sash(x,center,span,tall,false,false)
   record(x,center,span,tall,0,i,false)
   var vent=.796 if i==0 else .533
   box(x,grade+.458,.137,vent,.383,.058,INK)
   for j in 8:box(x+(j-3.5)*vent/8.,grade+.458,.179,.013,.361,.042,IRON)
  elif i==1:
   var height=12.493-grade
   display(x,grade+height*.5,1.229,height,true)
   record(x,grade+height*.5,1.229,height,0,i,true)
  elif i==2:
   gate(x,grade)
   record(x,grade+1.5545,2.674,3.109,0,i,true)
  else:
   grille(x,grade)
   record(x+.917,grade+.352+1.149,.916,2.298,0,i,true)
 box(.757,10.15,.161,.543,.554,.136,Color("947553"))
 box(.716,10.236,.238,.295,.073,.019,Color("d4b578"))
 box(.816,10.049,.239,.11,.094,.022,IRON)
 # Flaking render and the few exposed courses at the grille jamb.
 for j in 8:
  var x=15.783+.042*(j%2)
  box(x,9.279+j*.093,.139,.206+.087*sin(j*3.1),.084,.034,Color("aa6948").lightened(.053*(j%3)))
 for j in 34:
  var x=.669+fmod(j*1.728,18.75)
  if (x>5.38 and x<6.95) or (x>8.34 and x<11.63) or (x>15.59 and x<19.):continue
  var y=9.591-.122*absf(sin(j*.834))
  box(x,y,.131,.071+.092*absf(cos(j*4.)),.086+.099*sin(j*.148)*sin(j*.148),.015,Color("a7a29a"),1,.283*sin(j*4.))
 install_fronts()

func record(x,y,w,h,level,index,door):
 var p=pt(x,y,0.)
 if door:
  if not d.entrance_points.has("DC66"):d.entrance_points["DC66"]=[]
  d.entrance_points["DC66"].append([p,f.basis.z,f.basis.x,h])
  if d.measuring:d.survey_doors.append(["DC66",p,f.basis.z,f.basis.x,h,w,12,index])
 if d.measuring:d.survey_bays.append(["DC66",12,level,index,door,p.x,p.z,y,w,h])

func sash(x,y,w,h,wide,upper):
 var edge=TRIM if upper else CHALK.darkened(.153)
 box(x,y,.131,w+.39,h+.391,.051,edge)
 box(x,y,.156,w+.107,h+.092,.047,INK)
 d.box(pt(x,y,.19),Vector3(w,h,.031),d.panes[0],f.basis.get_euler().y)
 var count=4 if wide else 2
 for j in count+1:
  var u=x+(float(j)/count-.5)*w
  box(u,y,.239,.083 if j*2==count else .056,h+.037,.081,CREAM)
 for dy in [-.5,.168,.5]:
  box(x,y+h*dy,.244,w+.072,.079,.087,CREAM)
 if not upper:
  box(x,y-h*.169,.239,w,.041,.067,CREAM)
  box(x,y+h*.332,.239,w,.041,.067,CREAM)
 box(x,y-h*.5-.099,.208,w+.393,.116,.263,edge)
 box(x,y-h*.5-.046,.231,w+.46,.039,.384,IRON)

func display(x,y,w,h,door):
 box(x,y,.148,w+.211,h+.117,.104,INK)
 d.box(pt(x,y,.213),Vector3(w,h,.037),d.panes[0],f.basis.get_euler().y)
 for s in S:box(x+s*w*.5,y,.252,.079,h,.066,BARK)
 for dy in [-h*.5,h*.5-.487,h*.5]:
  box(x,y+dy,.248,w,.087,.078,BARK)
 if door:
  box(x,y-h*.5+.123,.24,w,.236,.065,TIN)
  for dy in [-.582,.072]:beam(Vector3(x-.461,y+dy,.206),Vector3(x-.461,y+dy,.324),.023,TIN)
  beam(Vector3(x-.461,y-.582,.324),Vector3(x-.461,y+.072,.324),.027,TIN)
 else:
  box(x,y-h*.5-.057,.193,w+.384,.098,.326,IRON)


func gate(x,y):
 var w=2.674
 var h=3.109
 box(x,y+h*.5,.087,w+.087,h+.064,.181,INK)
 for s in S:
  var leaf=x+s*.647
  box(leaf,y+1.238,.189,1.278,2.411,.079,BARK)
  for j in 9:
   box(leaf+(j-4)*.134,y+1.239,.237,.008,2.338,.009,INK)
  for h0 in [.218,1.013,1.968,2.367]:
   box(leaf,y+h0,.25,1.267,.067,.039,BARK.lightened(.045))
  for edge in S:box(leaf+edge*.571,y+1.211,.245,.068,2.416,.056,BARK)
  box(leaf,y+2.787,.179,1.244,.552,.046,Color("353538"))
  for i in 6:box(leaf+(i-2.5)*.212,y+2.787,.223,.026,.566,.041,IRON)
  for offset in [-.31,.31]:
   box(leaf+offset,y+2.793,.217,.037,.528,.068,BARK)
  box(x+s*1.41,y+.186,.235,.234,.448,.323,ROCK)
  dot(x+s*1.41,y+.395,.233,.118,ROCK,.156)
 box(x,y+2.474,.237,w,.109,.066,BARK)
 box(x,y+1.5,.251,.086,h,.099,BARK)
 box(x-.17,y+1.143,.271,.094,.237,.102,IRON)
 beam(Vector3(x-.166,y+1.19,.292),Vector3(x-.166,y+1.19,.347),.023,IRON)
 beam(Vector3(x-.166,y+1.19,.347),Vector3(x-.349,y+1.19,.347),.023,IRON)
 box(x+1.93,y+.916,.169,1.001,1.039,.169,Color("563b32"))
 box(x+1.747,y+1.279,.257,.47,.105,.016,Color("cbaa66"))
 box(x+1.787,y+.983,.265,.124,.213,.031,IRON)
 box(x-1.719,y+1.546,.155,.243,.27,.15,ROCK)
 box(x-1.719,y+1.559,.245,.169,.154,.046,INK)

func grille(x,y):
 var rust=Color("904e39")
 var steel=Color("4a4040")
 var height=3.172
 box(x,y+height*.5,.101,2.935,height,.102,INK)
 box(x-.481,y+1.593,.167,1.874,2.934,.089,Color("3c3530"))
 box(x+.917,y+1.528,.163,.916,2.449,.061,Color("6c4a34"))
 box(x+.938,y+2.67,.235,1.005,.074,.119,steel)
 box(x+.917,y+1.551,.217,.789,2.061,.079,Color("452e28"))
 box(x-.484,y+.734,.231,1.877,.764,.056,rust)
 for u in [-1.395,.451,1.403]:
  box(x+u,y+1.738,.267,.083,2.789,.124,steel)
 for h in [.374,1.084,3.073]:
  box(x-.474,y+h,.273,1.894,.062,.107,steel)
 for row in 5:
  for col in 8:
   var u=x-1.355+col*.223
   var v=y+1.106+row*.392
   for s in S:
    beam(Vector3(u+.111*s+.111,v,.286),Vector3(u-.111*s+.111,v+.392,.286),.012,steel)
   dot(u+.111,v+.196,.299,.019,TIN)
 for i in 3:
  var depth=1.054-.275*i
  var h=y+.118+.117*i
  var bottom=y-.21 if i==0 else h-.117
  var center=Vector3(x,(h+bottom)*.5,depth*.5)
  var size=Vector3(2.971,h-bottom,depth)
  box(center.x,center.y,center.z,size.x,size.y,size.z,ROCK.darkened(.043*i))
  var step=d.barrier(f*center,size)
  step.basis=f.basis
  step.name="DC66_Step_"+str(i)
