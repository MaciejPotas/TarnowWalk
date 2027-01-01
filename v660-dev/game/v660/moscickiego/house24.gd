extends "res://v660/moscickiego/fronts.gd"

# DF7B. All facade heights relative to H202.00, LoD2 origin H201.93.
const BASE=-12.846
const ROSE=Color("ce9982")
const TOP=Color("ddbaa0")
const EDGE=Color("edcfaf")
const LIME=Color("afa497")
const RUST=Color("b8806b")
const PALE=Color("f3eee5")
const PIPE=Color("604844")
const RECESS=Color("352e32")
const X=8.67
const WIDTH=1.54
const LEAF=-1.071
var count24=0
var gutters={}

static func collision(out,i,l,r,low,high):
 var list=[[l,r,low]]
 if i==1:
  var u=l.direction_to(r)
  var back=u.cross(Vector3.UP)*LEAF
  var a=l+u*(X-WIDTH*.5)
  var b=l+u*(X+WIDTH*.5)
  list=[[l,a,low],[a,a+back,low],[b+back,b,low],[b,r,low],[a,b,BASE+3.89]]
 for row in list:
  var a=row[0]
  var b=row[1]
  a.y=row[2]
  b.y=a.y
  var up=Vector3.UP*(high-a.y)
  out.append_array(PackedVector3Array([a,b,b+up,a,b+up,a+up]))

static func profile(space):
 var f=preload("res://v660/moscickiego/fronts.gd").new()
 f.plane(-445.81,67.87,-462.52,72.49)
 for h in [.946,1.87,2.911]:
  for s in [-.594,-.444,0.,.444,.594]:
   var p=f.pt(X+s*WIDTH,BASE+h,0.)
   var leaf=absf(s)<.5
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+f.normal*.351,p-f.normal*1.263))
   if not hit or str(hit.collider.name)!=("DF7B_Main" if leaf else "Lot_DF7B") or hit.position.distance_to(p+f.normal*(LEAF if leaf else 0.))>.008:return false
 print("TW_MOS DF7B profile 15")
 return true

func build(scene,row):
 d=scene
 key="DF7B"
 d.entrance_points[key]=[]
 m.group="MOS_DF7B"
 var ring=row[1]
 for i in [3,2,1,6,7,8,10,13,15]:
  var a=ring[i]
  var b=ring[i-1]
  plane(a[0],a[1],b[0],b[1])
  match i:
   3:street24(i,[1.92,4.12,6.99,10.11,12.93,16.01,18.03])
   2:street24(i,[span*.5])
   1:
    street24(i,[1.95,4.05,6.25,X,10.85,13.1,15.2])
    door24()
    part(.815,2.081,.148,.312,.471,.152,Color("696b62"))
    part(.815,2.121,.234,.224,.261,.031,Color("555951"))
    part(.815,2.052,.258,.081,.064,.037,IVORY)
    var cable=Vector3(.815,BASE+1.891,.203)
    for k in 21:
     var angle=k*TAU/20.
     var next=Vector3(.704+.123*cos(angle),BASE+1.671+.226*sin(angle),.204+.027*k/20.)
     tube(cable,next,.012,RECESS)
     cable=next
    tube(cable,Vector3(.578,BASE+2.409,.158),.013,RECESS)
    tube(Vector3(.578,BASE+2.409,.158),Vector3(.578,BASE+4.601,.158),.014,PIPE)
    roof24()
   6,7,8,10,13,15:yard24(i)
 for pair in [[3,2],[2,1]]:
  m.tube(gutters[pair[0]][1],gutters[pair[1]][0],.086,PIPE,GEO.MATTE,12)
 var mesh=m.bake()[m.group]
 var node=GEO._add(d,m.group,mesh,0.)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 for j in mesh.get_surface_count():
  if mesh.surface_get_material(j)==GEO._material(GEO.PAINT):
   var finish=preload("res://v660/moscickiego/house17.gd").plaster17(scene,Color.WHITE)
   finish.set_shader_parameter("grade",BASE)
   finish.set_shader_parameter("rustication",true)
   node.set_surface_override_material(j,finish)
 print("TW_MOS DF7B ",count24," ",d.entrance_points[key].size())

func part(x,y,z,w,h,b,c):
 m.box(pt(x,y+BASE,z),Vector3(w,h,b),c,GEO.PAINT if c in [ROSE,TOP,LIME,RUST] else GEO.MATTE,0.,rot)

func solid(x,y,z,w,h,b,id):
 var body=d.barrier(pt(x,y+BASE,z),Vector3(w,h,b))
 body.rotation.y=yaw
 body.name="DF7B_"+id

func wall(a,b,low,top,tone):
 if b-a>.001 and top-low>.001:part((a+b)*.5,(low+top)*.5,-.177,b-a,top-low,.354,tone)

func relief(a,b,y,h,pattern=false):
 if b-a<.16:return
 var center=(a+b)*.5
 part(center,y,.026,b-a-.021,h-.031,.055,ROSE)
 var skin=m.layer(GEO.PAINT)
 var inner=PackedVector3Array()
 var outer=PackedVector3Array()
 for dir in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
  inner.append(pt(center+dir.x*((b-a)*.5-.076),BASE+y+dir.y*(h*.5-.071),.099))
  outer.append(pt(center+dir.x*((b-a)*.5-.018),BASE+y+dir.y*(h*.5-.021),.052))
 skin.quad(inner[0],inner[1],inner[2],inner[3],normal,RUST if pattern else ROSE)
 for j in 4:skin.quad(outer[j],outer[(j+1)%4],inner[(j+1)%4],inner[j],normal,ROSE)

func pier(a,b):
 if b-a<.024:return
 wall(a,b,-.88,1.071,LIME)
 wall(a,b,1.071,4.731,ROSE)
 for j in 5:relief(a,b,1.421+j*.693,.693,j%2==1)

func cellar(x,w):
 wall(x-w*.5,x-.324,-.82,1.071,LIME)
 wall(x+.324,x+w*.5,-.82,1.071,LIME)
 wall(x-.324,x+.324,-.82,.314,LIME)
 part(x,.531,-.212,.653,.439,.059,RECESS)
 var layer=m.layer(GEO.PAINT)
 for j in 14:
  var a=(j-7)*.648/14.
  var b=(j-6)*.648/14.
  var p=pt(x+a,BASE+.749-.53*a*a,0.)
  var q=pt(x+b,BASE+.749-.53*b*b,0.)
  layer.quad(p,q,pt(x+b,BASE+1.071,0.),pt(x+a,BASE+1.071,0.),normal,LIME)
  layer.quad(p,q,q-normal*.208,p-normal*.208,-Vector3.UP,LIME)
 for k in 6:part(x+(k-2.5)*.096,.503,-.105,.018,.387,.019,PIPE)
 part(x,.297,-.013,.718,.061,.356,STONE)

func window24(x,y,w,h,upper,plain=false):
 count24+=1
 var mid=y+h*.5
 part(x,mid,-.286,w+.026,h+.025,.069,RECESS)
 glazing(x,mid+BASE,-.192,w-.041,h-.081,count24%11==0)
 for s in BOTH:
  part(x+s*(w*.5-.042),mid,-.135,.098,h,.136,PALE)
  part(x,mid+s*(h*.5-.048),-.124,w,.101,.117,PALE)
  if not plain:part(x+s*(w*.5+.054),mid,.044,.113,h+.112,.176,EDGE)
 part(x,mid,-.105,.089,h,.141,PALE)
 part(x,y+h-.541,-.083,w,.103,.124,PALE)
 part(x,y-.038,-.014,w+.249,.079,.541,STONE)
 if plain:return
 part(x,y+h+.036,.042,w+.298,.139,.197,EDGE)
 if upper:
  part(x,5.234,.032,w-.032,.538,.079,Color("be907a"))
  for s in BOTH:
   part(x+s*w*.5,5.247,.084,.093,.642,.182,EDGE)
   part(x,5.237+s*.249,.087,w,.072,.159,EDGE)
  part(x,4.946,.14,w+.203,.093,.252,IVORY)
  part(x,y+h+.158,.092,w+.382,.112,.277,IVORY)

func street24(i,xs):
 var a=0.
 var length=span
 for x in xs:
  var door=i==1 and x==X
  var w=WIDTH if door else 1.181 if i==2 else 1.334
  var l=x-w*.5
  var r=x+w*.5
  pier(a,l)
  if door:wall(l,r,3.89,4.731,ROSE)
  else:
   var y=1.997 if i==2 or (i==3 and x>17.) else 1.867
   cellar(x,w)
   wall(l,r,1.071,y,ROSE)
   relief(l,r,1.423,.69,true)
   window24(x,y,w,2.127,false)
   wall(l,r,y+2.127,4.731,ROSE)
   relief(l,r,4.328,.499)
  wall(a,l,4.731,9.968,TOP)
  wall(l,r,4.731,5.716,TOP)
  window24(x,5.716,w,2.279,true)
  wall(l,r,7.995,9.968,TOP)
  a=r
 pier(a,length)
 wall(a,length,4.731,9.968,TOP)
 for row in [[4.598,.081,.224,EDGE],[4.694,.127,.326,IVORY],[4.793,.088,.391,STONE],
             [5.586,.105,.282,EDGE],[8.839,.081,.152,EDGE],[9.486,.213,.316,TOP],
             [9.629,.104,.489,IVORY],[9.786,.228,.416,EDGE],[9.941,.091,.54,STONE]]:
  part(length*.5,row[0],.047,length+.128,row[1],row[2],row[3])
 for j in ceili(length/.605):
  var x=(j+.5)*length/ceili(length/.605)
  part(x,9.326,.096,.192,.204,.221,IVORY)
 for segment in ([[0.,X-WIDTH*.5],[X+WIDTH*.5,length]] if i==1 else [[0.,length]]):
  part((segment[0]+segment[1])*.5,1.067,.033,segment[1]-segment[0],.079,.176,STONE)
 gutters[i]=[pt(0.,BASE+10.024,.251),pt(length,BASE+10.024,.251)]
 m.tube(gutters[i][0],gutters[i][1],.086,PIPE,GEO.MATTE,12)
 for x in ([.226,length-.204] if i==2 else [length-.245] if i==1 else [.327]):
  var y=WALK.floor_sample(d,pt(x,0.,.34))
  tube(Vector3(x,y+.244,.243),Vector3(x,BASE+10.024,.243),.076,PIPE)
  tube(Vector3(x,y+.244,.243),Vector3(x,y+.121,.412),.079,PIPE)
  for level in [1.436,3.754,5.667,8.483]:part(x,level,.163,.189,.051,.274,PIPE)

func door24():
 var x=X
 var z=LEAF
 for s in BOTH:
  part(x+s*.86,1.899,z*.5,.194,4.031,-z,ROSE)
  part(x+s*.833,1.922,.103,.119,4.012,.216,EDGE)
  part(x+s*.704,2.182,z+.037,.09,3.399,.143,STONE)
  var u=x+s*.342
  for j in 3:
   var y=.951+j*.899
   part(u,y,z+.064,.571,.772,.103,Color("67483a"))
   if j==2:glazing(u,BASE+y,z+.149,.468,.699)
   else:part(u,y,z+.131,.457,.652,.062,WOOD)
  tube(Vector3(x+s*.113,BASE+1.519,z+.153),Vector3(x+s*.113,BASE+1.789,z+.153),.02,BRASS)
 part(x,3.918,z*.5,WIDTH,.061,-z,IVORY)
 part(x,4.031,.109,1.991,.135,.322,EDGE)
 relief(x-.764,x+.764,4.341,.467)
 part(x,2.178,z-.059,WIDTH,3.424,.118,RECESS)
 glazing(x,BASE+3.517,z+.113,1.33,.568)
 part(x,3.517,z+.159,.076,.578,.087,WOOD)
 part(x,3.19,z+.091,1.427,.118,.139,WOOD)
 solid(x,2.178,z-.059,WIDTH,3.424,.118,"Main")
 d.entrance_points[key].append([pt(x,BASE+2.178,z),normal,axis,3.424])
 var edge=.238
 for j in 3:
  var back=[-.171,-.581,z][j]
  var y=[.156,.318,.466][j]
  var mid=(edge+back)*.5
  part(x,y-.409,mid,WIDTH-.016,.818,edge-back,STONE)
  solid(x,y-.409,mid,WIDTH-.016,.818,edge-back,"Step"+str(j))
  edge=back

func yard24(i):
 var list=[span*.31,span*.74] if i==8 else [2.79] if i==15 else [1.124] if i==7 else [span*.5]
 if i==13:
  var x=1.35
  wall(0.,x-.521,-.84,8.558,TOP)
  wall(x+.521,span,-.84,8.558,TOP)
  wall(x-.521,x+.521,-.84,3.713,TOP)
  window24(x,3.713,1.042,1.574,false,true)
  wall(x-.521,x+.521,5.287,8.558,TOP)
  return
 var edge=0.
 for x in list:
  var w=1.109
  var left=x-w*.5
  var right=x+w*.5
  wall(edge,left,-.84,8.558,TOP)
  var sill=1.806 if i==15 else 1.86
  wall(left,right,-.84,sill,TOP)
  window24(x,sill,w,1.89,false,true)
  wall(left,right,sill+1.89,5.641,TOP)
  window24(x,5.641,w,1.955,true,true)
  wall(left,right,7.596,8.558,TOP)
  edge=right
 wall(edge,span,-.84,8.558,TOP)
 if i==10:
  # Survey levels .32/.52/.69/.93. Interpolate one extra tread in
  # the upper rise, above the 19 cm climbing limit of the walker.
  for step in [[0.,.572,.932,"Court"],[.572,.864,.813,"CourtMid"],
               [.864,1.177,.684,"Court1"],[1.177,1.481,.501,"Court2"]]:
   var z=(step[0]+step[1])*.5
   var h=step[2]+.206
   part(1.135,step[2]-h*.5,z,1.929,h,step[1]-step[0],LIME)
   solid(1.135,step[2]-h*.5,z,1.929,h,step[1]-step[0],step[3])
  part(1.135,4.754,.418,1.939,.174,.913,LIME)
  solid(1.135,4.754,.418,1.939,.174,.913,"CourtUpper")
  for j in 15:part(.211+j*.131,5.321,.823,.029,.963,.031,PIPE)
  part(1.13,5.812,.823,1.868,.048,.045,PIPE)
  for s in BOTH:
   part(1.13+s*.922,5.812,.407,.043,.049,.834,PIPE)
   for j in 6:part(1.13+s*.922,5.321,.103+j*.115,.027,.964,.028,PIPE)
 if i in [8,15]:
  var x=.183
  var y=WALK.floor_sample(d,pt(x,0.,.367))+.26
  var z=9.802 if i==8 else 9.078
  var length=span if i==8 else span-1.024
  tube(Vector3(x,y,.123),Vector3(x,BASE+z,.123),.068,PIPE)
  tube(Vector3(x,y,.123),Vector3(x,y-.142,.327),.071,PIPE)
  tube(Vector3(0.,BASE+z,.123),Vector3(length,BASE+z+.052,.123),.084,PIPE)
  for level in [1.672,4.611,7.752]:part(x,level,.078,.152,.036,.219,PIPE)
  for j in 5:part((j+.5)*length/5.,z-.038,.051,.041,.087,.164,PIPE)

func roof24():
 for a in [[2.88,6.81,.9,.77,214.8],[5.45,6.69,3.46,.64,214.93],[7.42,4.51,.76,1.38,214.64],
           [10.31,7.13,1.34,.99,215.4],[13.97,7.,.9,1.97,214.86],[4.63,12.725,2.68,.81,213.85],
           [6.645,16.035,.79,1.23,213.38],[7.51,9.95,.82,1.12,214.4],[9.789,9.287,.69,1.07,214.59],[13.245,9.335,1.01,2.57,214.67]]:
  var y=a[4]-202.
  part(a[0],y-1.11,-a[1],a[2]-.073,2.014,a[3]-.087,Color("b39481"))
  part(a[0],y-.056,-a[1],a[2],.112,a[3],STONE)
  for j in int(maxf(a[2],a[3])/.387):
   var u=a[0] if a[2]<a[3] else a[0]-a[2]*.5+.235+j*.387
   var v=a[1] if a[2]>=a[3] else a[1]-a[3]*.5+.235+j*.387
   part(u,y+.021,-v,.196,.054,.191,PIPE)
 tube(Vector3(7.42,BASE+12.61,-4.51),Vector3(7.42,BASE+14.406,-4.51),.031,STONE)
 for j in 3:part(7.42,13.964+j*.179,-4.51,.81,.028,.033,PIPE)
 tube(Vector3(16.766,BASE+11.418,-7.5),Vector3(16.766,BASE+12.576,-7.5),.041,STONE)
 tube(Vector3(16.766,BASE+12.362,-7.5),Vector3(16.769,BASE+12.413,-7.381),.349,IVORY)
 for k in 2:
  for j in 30:
   var x=1.502+j*.521+.186*k
   var t=.531+k*.482
   var y=10.113-.00323*x+.32087*t
   part(x,y+.046,-t,.118,.146,.082,PIPE)
  for j in 32:
   var t=3.12+j*.502+.194*k
   var x=-1.613+.121*t+.477*k
   var y=10.523+.30883*x-.03491*t
   part(x,y+.045,-t,.084,.144,.118,PIPE)
