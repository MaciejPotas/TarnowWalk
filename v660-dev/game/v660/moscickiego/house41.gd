extends "res://v660/moscickiego/fronts.gd"

# DF14. The street openings are inferred from ALS, not a measured door.
const KEY="DF14"
const BASE=-13.936
const PLASTER=Color("dfbf84")
const SAND=Color("90847b")
const PLINTH=Color("655954")
const TRIM=Color("efe3c9")
const FRAME=Color("f4f1eb")
const TIN=Color("52393a")
const IRON=Color("393539")
const RED=Color("983e30")
var faces=[]
var count=0

static func v(s,t,h):
 return [-880.87+.999942*s+.010814*t,71.58+.010814*s-.999942*t,BASE+h]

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

func window(x,w,h,top,z):
 count+=1
 var y=(h+top)*.5
 var height=top-h
 part(x,y,z-.328,w+.038,height+.05,.047,IRON)
 glazing(x,BASE+y,z-.273,w-.091,height-.082,count==3)
 for e in BOTH:
  part(x+e*(w*.5-.041),y,z-.223,.082,height,.114,FRAME)
  part(x,y+e*(height*.5-.039),z-.223,w,.08,.113,FRAME)
  part(x+e*(w*.5+.053),y,z+.018,.109,height+.206,.064,TRIM)
 part(x,y,z-.211,.075,height,.104,FRAME)
 part(x,top-.538,z-.209,w,.075,.113,FRAME)
 part(x,h-.065,z-.067,w+.351,.124,.472,TIN)
 part(x,top+.066,z+.037,w+.324,.128,.139,TRIM)
 part(x,top+.132,z+.071,w+.414,.067,.185,TRIM)

func entrance(x,z):
 var y=1.867
 part(x,y,z-.238,1.22,2.775,.102,IRON)
 for e in BOTH:
  part(x+e*.572,y,z-.104,.094,2.762,.238,PLINTH)
  part(x+e*.674,y,z+.016,.112,2.963,.114,TRIM)
 part(x,3.329,z+.039,1.534,.168,.113,TRIM)
 part(x,1.522,z-.161,1.035,2.054,.119,Color("3a2825"))
 for i in 6:part(x-.427+i*.171,1.531,z-.097,.152,1.933,.021,Color("493330"))
 part(x,2.893,z-.129,1.024,.625,.048,SLATE)
 part(x+.026,2.202,z-.071,.407,.24,.046,FRAME)
 part(x+.384,1.641,z-.034,.159,.044,.091,TIN)
 solid(x,y,z-.142,1.201,2.762,.127,"Entry")
 d.entrance_points[key].append([pt(x,BASE+y,z-.0785),normal,axis,2.762])

func facade(front):
 if front:side(0.,-.13,13.859,-.13)
 else:side(13.606,9.943,-.398,9.943)
 var tone=PLASTER if front else SAND
 var openings=[[2.078,1.201,1.472,3.319],[4.01,1.186,1.469,3.336],[7.124,1.296,1.445,3.302],[10.207,1.185,1.423,3.316],[12.042,1.136,1.412,3.302]] if front else [[1.918,1.171,1.445,3.29],[4.117,1.206,1.451,3.295],[7.006,1.222,.486,3.258],[11.011,1.177,1.433,3.286]]
 var last=0.
 var high=5.45 if front else 5.296
 for a in openings:
  var left=a[0]-a[1]*.5
  var right=a[0]+a[1]*.5
  fill(last,left,.698,high,tone)
  fill(left,right,.698,a[2],tone)
  fill(left,right,a[3],high,tone)
  if a[2]<1.:
   entrance(a[0],0.)
  else:
   window(a[0],a[1],a[2],a[3],0.)
  last=right
 fill(last,span,.698,high,tone)
 for interval in [[0.,span]] if front else [[0.,6.395],[7.617,span]]:
  var w=interval[1]-interval[0]
  var x=interval[0]+w*.5
  fill(interval[0],interval[1],-1.6,.698,PLINTH if front else TRIM,.034)
  part(x,.697,.048,w,.097,.116,TIN)
  solid(x,2.042,-.13,w,6.422,.286,"Front" if front else "Rear"+str(x))
 if not front:
  fill(6.395,7.617,-1.62,.486,PLINTH,.033)
  part(13.16,1.081,.059,.322,.346,.139,TIN)
  part(12.774,1.137,.05,.287,.229,.128,TRIM)
 for e in [.129,span-.144]:
  rod(e,.272,.106,e,4.369,.106,.064,TIN)
  rod(e,4.369,.106,e,4.909 if front else 4.731,.89 if front else .981,.068,TIN)
  for y in [.49,2.29,4.19]:part(e,y,.113,.174,.059,.147,IRON)
 part(span*.5,4.917,.093,span,.142,.258,TRIM)
 part(span*.5,4.787,.071,span,.087,.163,TRIM)

func gable(west):
 if west:side(-.408,9.947,.002,-.116)
 else:side(13.869,-.112,13.616,9.934)
 var finish=Color("e5d6b7") if west else PLASTER
 var band=2.208 if west else .697
 fill(0.,span,-1.47,band,PLINTH,.007)
 fill(0.,span,band,4.91,finish)
 var ring=[pt(0.,BASE+4.879,0.),pt(span,BASE+4.879,0.),pt(span,BASE+(5.51 if west else 5.33),0.),pt(5.017,BASE+8.932,0.),pt(0.,BASE+(5.33 if west else 5.51),0.)]
 m.layer(1).quad(ring[0],ring[1],ring[2],ring[4],normal,finish)
 m.layer(1).quad(ring[4],ring[2],ring[3],ring[3],normal,finish)
 solid(span*.5,1.94,-.149,span,6.523,.334,"West" if west else "East")
 if west:
  for i in 23:
   var y=.91+.278*sin(i*1.117)+.163*sin(i*.619)
   rod(2.91+i*.126,y,.042,3.036+i*.126,.91+.278*sin((i+1)*1.117)+.163*sin((i+1)*.619),.042,.037,SLATE if i%4 else TRIM)
  rod(.443,.187,.055,.443,5.48,.055,.022,TIN)

func stairs():
 # Side approach from the western gate. First two treads below the landing.
 for i in 2:
  var y=.176+i*.142
  var x=4.939+i*.338
  part(x,y-.303,-10.52,.333,.474,1.143,SAND)
  solid(x,y-.27,-10.52,.343,.54,1.143,"Step"+str(i))
  part(x,y-.032,-10.54,.339,.064,1.181,TRIM)
 part(6.518,.094,-10.51,2.142,.747,1.158,SAND)
 part(6.518,.409,-10.51,2.164,.132,1.204,TRIM)
 solid(6.518,.105,-10.51,2.142,.74,1.16,"Landing")
 for i in 12:
  var x=5.641+i*.172
  rod(x,.466,-11.021,x,1.398,-11.021,.021,IRON)
 for y in [.638,1.37]:
  rod(5.604,y,-11.021,7.536,y,-11.021,.031,IRON)
  rod(7.536,y,-11.021,7.536,y,-9.957,.031,IRON)
 solid(6.563,.914,-11.027,1.947,1.011,.089,"Rail")
 solid(7.539,.914,-10.482,.076,1.011,1.075,"RailSide")

func roofs():
 # Eaves on both sides project about a metre. Trim the east verge at the block.
 var a=v(-.124,-1.02,4.916)
 var b=v(13.946,-1.02,4.889)
 var c=v(13.82,4.91,8.925)
 var e=v(-.372,4.91,8.958)
 var f=v(-.624,10.92,4.744)
 var g=v(13.526,10.92,4.711)
 faces.append(["Roof",[a,b,c,e]])
 faces.append(["Roof",[f,g,c,e]])
 for pair in [[a,b],[a,e],[b,c],[e,c],[f,g],[f,e],[g,c]]:
  var s=pair[0]
  var t=pair[1]
  var ridge=s==e and t==c
  var gutter=pair[0] in [a,f] and pair[1] in [b,g]
  m.tube(Vector3(s[0],s[2],s[1]),Vector3(t[0],t[2],t[1]),.101 if ridge else .072,TIN if gutter else RED,1,10)
 for front in [true,false]:
  var t=.536 if front else -10.412
  var h=5.103 if front else 4.953
  var slope=.597 if front else -.612
  m.box(pt(6.757,BASE+h,t),Vector3(14.029,.138,1.304),TIN,GEO.MATTE,0.,rot*Basis(Vector3.RIGHT,slope))
 for j in 2:
  var x=[5.548,8.019][j]
  var z=[-5.866,-5.622][j]
  var top=[9.366,9.72][j]
  var w=[.694,.617][j]
  var depth=[1.11,.837][j]
  part(x,top-1.11,z,w,2.088,depth,RED if j==0 else TRIM)
  part(x,top-.074,z,w+.091,.148,depth+.093,RED if j==0 else TIN)
  for k in 3:part(x,top,z+(k-1)*depth*.289,w*.497,.035,.191,IRON)
  if j==1:
   for s in BOTH:part(x+s*.254,top+.051,z,.052,.246,.56,TIN)
   part(x,top+.177,z,.795,.057,1.018,TIN)
 m.box(pt(9.33,BASE+8.432,-5.727),Vector3(.848,.137,1.08),TIN,GEO.MATTE,0.,rot*Basis(Vector3.RIGHT,-.612))
 for i in 32:
  var s=-.226+i*.433
  rod(s,5.483,-9.902,s,5.617,-9.785,.028,TIN)
 rod(-.279,5.624,-9.786,13.418,5.589,-9.786,.039,RED)

func yard():
 var posts=[[Vector2(-.482,10.02),Vector2(-.654,14.01)],[Vector2(-.654,14.01),Vector2(-1.11,20.62)],[Vector2(-1.11,20.62),Vector2(11.76,22.047)],[Vector2(11.76,22.047),Vector2(13.187,10.05)]]
 for j in posts.size():
  var line=posts[j]
  side(line[0].x,line[0].y,line[1].x,line[1].y)
  var n=ceili(span/.131)
  for i in n+1:
   var x=span*i/n
   if j==0 and x>.611 and x<2.701:continue
   var h=1.723-.119*j
   rod(x,-.207,0.,x,h,0.,.041 if i%16==0 else .015,IRON)
  for strip in [[0.,.609],[2.701,span]] if j==0 else [[0.,span]]:
   for y in [.208,1.429-.118*j]:rod(strip[0],y,0.,strip[1],y,0.,.029,TIN)
   solid((strip[0]+strip[1])*.5,.809,0.,strip[1]-strip[0],2.116,.074,"Fence"+str(j)+str(strip[0]))
 # Detached garden building with two red slopes.
 side(3.884,13.925,11.44,14.832)
 var depth=4.812
 for z in [0.,-depth]:
  part(span*.5,.986,z,span,2.194,.164,FRAME)
  part(span*.5,.019,z,span+.036,.476,.201,PLINTH)
  rod(0.,2.148,z,span,2.148,z,.061,TIN)
 for x in [.032,span-.032]:
  part(x,.986,-depth*.5,.112,2.193,depth,FRAME)
  part(x,.014,-depth*.5,.138,.482,depth,PLINTH)
  var e=pt(x,BASE+2.057,0.)
  var a=pt(x,BASE+2.057,-depth)
  var b=pt(x,BASE+3.536,-depth*.5)
  m.layer(1).quad(e,a,b,b,axis,FRAME)
  m.layer(1).quad(a,e,b,b,-axis,FRAME)
 solid(span*.5,1.068,-depth*.5,span,2.613,depth+.15,"Outbuilding")
 rod(-.113,3.562,-2.406,span+.113,3.562,-2.406,.09,RED)
 for sign0 in BOTH:
  var z=-depth*.5+sign0*1.243
  m.box(pt(span*.5,BASE+2.835,z),Vector3(span+.23,.121,2.871),RED,GEO.MATTE,0.,rot*Basis(Vector3.RIGHT,sign0*.512))
  for j in 44:
   var x=-.06+j*.18
   rod(x,3.608,-2.406,x,2.212,-2.406+sign0*2.489,.03,Color("82332b"))
 var p=v(4.024,12.919,0.)
 var q=v(6.461,13.039,0.)
 hedge(p[0],p[1],q[0],q[1],1.683,BASE,"DF14")

func record(scene):
 d=scene
 key=KEY
 m.group="MOS_DF14"
 d.entrance_points[key]=[]
 facade(true)
 facade(false)
 gable(true)
 gable(false)
 side(0.,0.,13.87,0.)
 stairs()
 roofs()
 yard()
 faces.append(["Wall",[v(.44,0.,0.),v(.44,9.91,0.),v(.44,9.91,5.31),v(.44,0.,5.42)]])
 var node=GEO._add(d,m.group,m.bake()[m.group],0.)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 for j in node.mesh.get_surface_count():
  if node.mesh.surface_get_material(j)==GEO._material(GEO.PAINT):
   var finish=preload("res://v660/moscickiego/house17.gd").plaster17(scene,Color.WHITE)
   finish.set_shader_parameter("grade",BASE)
   node.set_surface_override_material(j,finish)
 print("TW_MOS DF14 ",count," ",d.entrance_points[key].size())
 return [BASE,faces]
