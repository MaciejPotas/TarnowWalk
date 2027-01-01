extends "res://v660/moscickiego/fronts.gd"

# DF11. The west end faces Wilsona. Elevations in the local street frame.
const KEY="DF11"
const BASE=-14.076
const PLASTER=Color("bcc0bf")
const SAND=Color("a2a3a2")
const PLINTH=Color("595955")
const TRIM=Color("ddddda")
const FRAME=Color("f4f1eb")
const TIN=Color("404044")
const IRON=Color("393539")
const RED=Color("b6b2ab")
var faces=[]
var count=0

static func v(s,t,h):
 return [-928.54+.968401*s+.249398*t,67.29+.249398*s-.968401*t,BASE+h]

func side(s,t,u,r):
 var a=v(s,t,0.)
 var b=v(u,r,0.)
 plane(a[0],a[1],b[0],b[1])

func part(x,y,z,w,h,b,c):
 m.box(pt(x,BASE+y,z),Vector3(w,h,b),c,GEO.PAINT if c in [PLASTER,SAND,PLINTH,TRIM] else GEO.MATTE,0.,rot)

func rod(x,y,z,u,h,t,r,c):
 tube(Vector3(x,BASE+y,z),Vector3(u,BASE+h,t),r,c)

func solid(x,y,z,w,h,b,id):
 var body=d.barrier(pt(x,BASE+y,z),Vector3(w,h,b))
 body.rotation.y=yaw
 body.name=KEY+"_"+id

func fill(a,b,low,high,c,z=0.):
 if b<=a or high<=low:return
 part((a+b)*.5,(low+high)*.5,z-.207,b-a,high-low,.414,c)

func roofs():
 side(0.,0.,15.76,0.)
 var a=v(-.118,-.64,8.454)
 var b=v(15.91,-.64,8.505)
 var c=v(13.806,5.551,12.008)
 var e=v(-.211,5.61,12.)
 var f=v(-.312,11.704,8.489)
 var g=v(11.659,11.704,8.476)
 faces.append(["Roof",[a,b,c,e]])
 faces.append(["Roof",[f,g,c,e]])
 for pair in [[a,b],[a,e],[b,c],[e,c],[f,g],[f,e],[g,c]]:
  var p=pair[0]
  var q=pair[1]
  var ridge=p==e and q==c
  var gutter=p in [a,f] and q in [b,g]
  m.tube(Vector3(p[0],p[2],p[1]),Vector3(q[0],q[2],q[1]),.101 if ridge else .072,TIN if gutter else RED,1,10)
 for s in [2.2,4.1,6.4,9.7,10.6,12.6,13.6,2.]:
  var t=4.8 if s==2. else 1.361
  var h=8.818+.0032*s+.56716*t
  var slope=rot*Basis(Vector3.RIGHT,.516)
  var center=pt(s,BASE+h+.038,-t)
  m.box(center,Vector3(.833,.103,1.411),TIN,GEO.MATTE,0.,slope)
  m.box(center+slope.y*.061,Vector3(.716,.054,1.288),TRIM,GEO.MATTE,0.,slope)
  m.box(center+slope.y*.087,Vector3(.599,.023,1.138),SLATE,GEO.MATTE,0.,slope)
 for t in [.172,2.526]:
  var end=15.71-.35*t
  var h=8.818+.56716*t
  for i in 23:
   var x=.172+(end-.255)*i/22.
   rod(x,h+.0032*x-.039,-t,x,h+.0032*x+.224,-t+.072,.024,TIN)
  for delta in [.132,.217]:
   rod(.172,h+delta,-t+.061,end,h+delta+.0032*end,-t+.061,.024,TIN)
 for item in [[.125,5.76,.75,1.34,12.77],[3.89,5.625,.94,.65,12.7],[10.68,5.49,2.,.68,12.76],[4.675,8.735,.79,1.81,11.56],[7.405,8.855,.71,2.33,11.65],[12.945,7.52,.69,1.22,12.26]]:
  var x=item[0]
  var z=-item[1]
  var w=item[2]
  var depth=item[3]
  var top=item[4]
  var cutoff=11.424 if x<.3 else 10.557 if x>12. else top-2.548
  part(x,(cutoff+top-.131)*.5,z,w,top-.131-cutoff,depth,SAND)
  if x<.3:part(.232,11.239,z,.482,.389,depth,SAND)
  if x>12.:part(12.686,10.223,z,.317,.746,depth,SAND)
  part(x,top-.074,z,w+.112,.148,depth+.113,TIN)
  for k in 3:
   var along=w>depth
   part(x+((k-1)*w*.301 if along else 0.),top,z+(0. if along else (k-1)*depth*.301),w*(.19 if along else .551),.035,depth*(.54 if along else .19),IRON)
 for j in 2:
  var left=[1.16,7.6][j]
  var right=[4.49,10.82][j]
  var x=(left+right)*.5
  var w=right-left
  var h=10.334+j*.021
  var slope=rot*Basis(Vector3.RIGHT,-.121)
  m.box(pt(x,BASE+h+.202,-9.782),Vector3(w+.088,.118,3.519),RED,GEO.MATTE,0.,slope)
  for edge in [left+.069,right-.069]:
   m.box(pt(edge,BASE+h-.759,-9.782),Vector3(.138,1.843,3.407),RED,GEO.MATTE,0.,slope)
  part(x,h-.16,-8.139,w,.994,.137,RED)
  part(x,8.981,-11.295,w,.706,.227,SAND)
  part(x,10.17,-11.296,w,.201,.226,RED)
  part(x,9.65,-11.206,w,.976,.049,IRON)
  for k in 3:
   var u=x+(k-1)*.924
   part(u,9.68,-11.302,.887,.833,.055,SLATE)
   for sign0 in BOTH:
    part(u+sign0*.439,9.68,-11.35,.067,.856,.11,FRAME)
    part(u,9.68+sign0*.403,-11.35,.92,.063,.109,FRAME)
  for sign0 in BOTH:part(x+sign0*(w*.25+.693),9.68,-11.303,(w-2.772)*.5,.861,.158,RED)
  part(x,9.249,-11.379,w,.077,.169,TIN)

func pane(x,w,h,top,depth):
 count+=1
 var y=(h+top)*.5
 var z=-depth
 var height=top-h
 part(x,y,z-.067,w+.04,height+.024,.106,IRON)
 glazing(x,BASE+y,z+.012,w-.106,height-.112,count in [1,6])
 for e in BOTH:
  part(x+e*(w*.5-.043),y,z+.034,.086,height,.118,FRAME)
  part(x,y+e*(height*.5-.044),z+.035,w,.088,.121,FRAME)
  part(x+e*(w*.5+.04),y,z*.5,.078,height,depth,PLASTER)
 part(x,y,z+.046,.074,height,.096,FRAME)
 part(x,top-.572,z+.045,w,.073,.105,FRAME)
 part(x,h-.046,z*.5+.042,w+.156,.093,depth+.164,TIN)
 part(x,top+.033,z*.5,w+.128,.066,depth+.025,TRIM)

func door(x,w,h,depth,id):
 var top=h+2.611
 var frame=TIN if id!=3 else Color("62483c")
 var z=-depth
 var mid=(h+top)*.5
 var center=x-(w-1.11)*.5
 var glass=w-1.11
 part(x,mid,z-.09,w,2.611,.14,IRON)
 for e in BOTH:
  part(x+e*(w*.5-.041),mid,z,.082,2.611,.115,frame)
  part(x+e*(w*.5+.04),mid,z*.5,.079,2.611,depth,SAND)
  part(x,mid+e*1.263,z,w,.085,.121,frame)
 part(x,top+.05,z*.5,w+.142,.1,depth+.069,SAND)
 part(x,top-.272,z,w-.19,.337,.044,SLATE)
 part(x,top-.514,z,w,.11,.13,frame)
 part(center+.538,h+1.069,z,.085,2.115,.128,frame)
 glazing(center,BASE+h+1.133,z+.017,.924,1.688,false)
 if glass>.304:
  glazing(center+.553+glass*.5,BASE+h+1.133,z+.017,glass-.129,1.688,true)
  part(center+.538+glass*.5,h+.245,z,glass,.066,.149,frame)
 part(center,h+.171,z,1.071,.205,.135,frame)
 part(center+.379,h+1.128,z+.125,.038,.523,.048,TRIM)
 for sign0 in BOTH:part(center+.379,h+1.128+sign0*.225,z+.069,.042,.032,.112,TRIM)
 solid(x,mid,z-.049,w,2.611,.142,"Door"+str(id))
 d.entrance_points[key].append([pt(x,BASE+mid,z+.022),normal,axis,2.611])
 var stages=[[.272,.456,h],[.271,.448,h],[.287,.464,h],[.198,.348,h]][id]
 for j in 3:
  var left=[-.809,-.485,-.171][j]
  var right=[-.485,-.171,depth+.04][j]
  var at=-(left+right)*.5
  var b=right-left
  var width=w+(.21 if j<2 else .003)
  var high=stages[j]
  part(x,high-.354,at,width,.622,b,SAND)
  part(x,high-.044,at+.013,width+.018,.088,b+.026,PLINTH)
  solid(x,high-.333,at,width,.666,b,"Step"+str(id)+"_"+str(j))

func screen(a,b,tone):
 fill(a,b,-1.43,.636,PLINTH,.016)
 fill(a,b,.636,3.951,tone)
 solid((a+b)*.5,2.663,-.184,b-a,7.912,.377,"Wall"+str(int(a)))

func upper(axes):
 var edge=0.
 for a in axes:
  var x=a[0]
  var w=a[1]
  var l=x-w*.5
  var r=x+w*.5
  fill(edge,l,3.951,8.739,PLASTER)
  fill(l,r,3.951,5.024,PLASTER)
  fill(l,r,7.122,8.739,PLASTER)
  pane(x,w,5.024,7.122,.346)
  edge=r
 fill(edge,span,3.951,8.739,PLASTER)
 part(span*.5,8.293,.042,span,.128,.145,TRIM)
 part(span*.5,8.405,.074,span,.093,.198,SAND)

func street():
 side(0.,-.109,15.791,-.109)
 var edge=0.
 for a in [[2.406,2.24,.637,.386,0],[5.72,1.294,.631,.627,1],[9.055,2.238,1.413,.48,-1],[13.305,2.337,.646,.411,2]]:
  var x=a[0]
  var w=a[1]
  var l=x-w*.5
  var r=x+w*.5
  screen(edge,l,PLASTER)
  if a[4]<0:
   fill(l,r,-1.43,.636,PLINTH,.016)
   fill(l,r,.636,a[2],PLASTER)
   pane(x,w,a[2],3.242,a[3])
   solid(x,1.811,-.161,w,5.133,.347,"ShopPane")
  else:door(x,w,a[2],a[3],a[4])
  fill(l,r,a[2]+2.611 if a[4]>=0 else 3.242,3.951,PLASTER)
  edge=r
 screen(edge,span,PLASTER)
 upper([[2.45,1.249],[5.85,1.196],[8.75,1.17],[13.45,1.221]])
 for side0 in [.193,15.481]:
  rod(side0,.161,.117,side0,8.044,.117,.077,TIN)
  rod(side0,8.044,.117,side0,8.461,.529,.081,TIN)
  for n in 4:part(side0,.462+n*2.293,.106,.188,.051,.157,IRON)
 for board in [[2.612,3.906,"932834"],[6.157,2.731,"232224"],[11.716,7.271,"e5dfcd"]]:
  var x=board[0]
  var w=board[1]
  part(x,3.893,.112,w,.721,.201,TIN)
  part(x,3.893,.224,w-.098,.618,.038,Color(board[2]))
 part(4.337,2.742,.049,.374,.322,.099,Color("3b4859"))
 kana_label("47",4.337,BASE+2.742,.105,.00372,FRAME)

func gable(west):
 if west:side(-.247,11.19,-.04,-.107)
 else:side(15.791,-.109,11.807,11.31)
 var base=8.665 if west else 8.682
 fill(0.,span,-1.47,.621,PLINTH,.011)
 fill(0.,span,.621,base,PLASTER)
 var ring=[pt(0.,BASE+base,0.),pt(span,BASE+base,0.),pt(span,BASE+8.737,0.),pt(span*.504,BASE+11.998,0.),pt(0.,BASE+8.757,0.)]
 m.layer(GEO.PAINT).quad(ring[0],ring[1],ring[2],ring[4],normal,PLASTER)
 m.layer(GEO.PAINT).quad(ring[4],ring[2],ring[3],ring[3],normal,PLASTER)
 solid(span*.5,3.98,-.158,span,9.87,.302,"West" if west else "East")
 if not west:return
 # The billboard is only partly visible in the January 2022 photograph.
 part(6.278,4.729,.028,9.058,5.984,.055,Color("c74229"))
 part(6.278,3.41,.063,9.033,3.317,.019,Color("b3372b"))
 kana_label("GEMINI PARK",5.86,BASE+6.414,.082,.0163,FRAME)
 kana_label("30",9.171,BASE+3.606,.086,.041,FRAME)
 for i in 12:
  var a=i*PI/6.
  rod(9.841+cos(a)*.191,6.43+sin(a)*.191,.094,9.841+cos(a)*.612,6.43+sin(a)*.612,.094,.049,FRAME)
 for z in [.318,span-.307]:
  rod(z,.172,.074,z,8.514,.074,.068,TIN)

func rear():
 for j in 2:
  var a=[4.13,11.807][j]
  var b=[-.247,7.62][j]
  side(a,11.238,b,11.238)
  var edge=0.
  var axes=[.714,2.533] if j==0 else [1.804]
  for x in axes:
   fill(edge,x-.611,-1.14,3.951,SAND)
   fill(x-.611,x+.611,-1.14,1.428,SAND)
   pane(x,1.222,1.428,3.221,.218)
   fill(x-.611,x+.611,3.221,3.951,SAND)
   edge=x+.611
  fill(edge,span,-1.14,3.951,SAND)
  solid(span*.5,3.61,-.147,span,9.764,.302,"Yard"+str(j))
  upper([[.736,1.065],[2.569,1.204]] if j==0 else [[1.793,1.215],[3.484,.982]])
 for side0 in BOTH:
  if side0<0:side(4.13,12.631,4.13,11.238)
  else:side(7.62,11.238,7.62,12.631)
  fill(0.,span,-1.142,7.974,SAND)
  solid(span*.5,3.61,-.137,span,9.131,.291,"Wing"+str(side0))
 side(7.62,11.238,4.13,11.238)
 fill(0.,span,7.949,8.739,PLASTER)
 side(7.62,12.631,4.13,12.631)
 screen(0.,.684,SAND)
 screen(1.922,span,SAND)
 door(1.303,1.238,.484,.413,3)
 fill(.684,1.922,3.095,3.951,SAND)
 fill(0.,.836,3.951,8.011,SAND)
 pane(1.411,1.15,3.951,5.381,.373)
 fill(.836,1.986,5.381,8.011,SAND)
 fill(1.986,span,3.951,8.011,SAND)
 part(span*.5,8.038,-.739,span+.174,.167,1.895,TIN)
 for a in [[-.69,.3,-5.19,.3],[-5.19,.3,-6.99,6.1]]:
  var p=v(a[0],a[1],0.)
  var q=v(a[2],a[3],0.)
  hedge(p[0],p[1],q[0],q[1],1.858,BASE,KEY)
func record(scene):
 d=scene
 key=KEY
 m.group="MOS_DF11"
 d.entrance_points[key]=[]
 street()
 rear()
 gable(true)
 gable(false)
 roofs()
 faces.append(["Wall",[v(.44,0.,0.),v(.44,9.91,0.),v(.44,9.91,4.31),v(.44,0.,4.42)]])
 var node=GEO._add(d,m.group,m.bake()[m.group],0.)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 for j in node.mesh.get_surface_count():
  if node.mesh.surface_get_material(j)==GEO._material(GEO.PAINT):
   var finish=preload("res://v660/moscickiego/house17.gd").plaster17(scene,Color.WHITE)
   finish.set_shader_parameter("grade",BASE)
   node.set_surface_override_material(j,finish)
 print("TW_MOS DF11 ",count," ",d.entrance_points[key].size())
 return [BASE,faces]
