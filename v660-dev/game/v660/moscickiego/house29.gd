extends "res://v660/moscickiego/fronts.gd"

# DF43. Survey origin H200.95. Window rhythm and joinery inferred.
const BASE=-13.896
const PLASTER=Color("dfd0af")
const BASEMENT=Color("90857a")
const EAVE=Color("795644")
const SASH=Color("ede6d7")
const ZINC=Color("696866")
const METAL=Color("4e4c49")
var count=0

func part(x,y,z,w,h,b,c):
 m.box(pt(x,y+BASE,z),Vector3(w,h,b),c,GEO.PAINT if c in [PLASTER,BASEMENT] else GEO.MATTE,0.,rot)

func rod(x,y,z,u,v,t,r,c):
 tube(Vector3(x,BASE+y,z),Vector3(u,BASE+v,t),r,c)

func solid(x,y,z,w,h,b,id):
 var body=d.barrier(pt(x,BASE+y,z),Vector3(w,h,b))
 body.rotation.y=yaw
 body.name="DF43_"+id

static func vertex(s,t,h):
 return [-724.99+.998846*s-.048031*t,71.15-.048031*s-.998846*t,h]

static func slope29(s,t):
 return minf(3.88093-.01344*s+.55633*t,8.92999+.015886*s-.555669*t)

static func roof29(p):
 # Measured roof is skew to the walls. Make both planes share one ridge.
 var ends=[]
 for s in [-.45,20.8]:
  var side=[]
  for t in [-1.34+.026*s,(5.04906+.029326*s)/1.111999,10.48+.026*s]:
   side.append(vertex(s,t,slope29(s,t)))
  ends.append(side)
 var a=ends[0]
 var b=ends[1]
 p[4][1]=[a[1],a[0],b[0],b[1]]
 p[5][1]=[b[1],b[2],a[2],a[1]]
 for i in 4:
  for v in p[i][1]:
   if v[2]==0.:
    v[2]=2.884
   else:
    var along=Vector2(.998846,-.048031)
    var pos=Vector2(v[0]+724.99,v[1]-71.15)
    v[2]=slope29(along.dot(pos),-along.cross(pos))-.022

static func profile(space):
 var f=preload("res://v660/moscickiego/fronts.gd").new()
 f.plane(-724.99,71.15,-704.61,70.17)
 for x in [10.08,10.31,10.55,10.79,11.02]:
  for y in [.23,1.119,2.173]:
   var p=f.pt(x,-13.896+y,.033)
   var ray=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+f.normal*.84,p-f.normal*.17))
   if not ray or str(ray.collider.name)!="DF43_Main" or ray.position.distance_to(p)>.005:return false
 return true

func build(scene,row):
 d=scene
 key="DF43"
 m.group="MOS_DF43"
 d.entrance_points[key]=[]
 var ring=row[1]
 for i in [3,0,1,2]:
  var a=ring[i]
  var b=ring[i-1]
  plane(a[0],a[1],b[0],b[1])
  match i:
   3:
    elevation([[1.88,1.75],[4.648,1.858],[7.56,1.93],[10.55,1.382],[13.318,1.862],[16.18,1.838],[18.88,1.617]],true)
    roof_details()
    signs()
    garden()
    fence()
   0:elevation([[2.51,1.34],[6.79,1.26]])
   1:elevation([[2.52,1.312],[5.143,1.335],[8.49,1.33],[12.35,1.305],[15.465,1.251],[18.226,1.275]])
   2:elevation([[2.87,1.44],[6.811,1.43]])
 var mesh=m.bake()[m.group]
 var node=GEO._add(d,m.group,mesh,0.)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 for j in mesh.get_surface_count():
  if mesh.surface_get_material(j)==GEO._material(GEO.PAINT):
   var finish=preload("res://v660/moscickiego/house17.gd").plaster17(scene,Color.WHITE)
   finish.set_shader_parameter("grade",BASE)
   node.set_surface_override_material(j,finish)
 print("TW_MOS DF43 ",count," ",d.entrance_points[key].size())

func fill_wall(a,b,y,h):
 if b<=a or h<=y:return
 part((a+b)*.5,(y+h)*.5,-.177,b-a,h-y,.354,PLASTER)

func elevation(openings,front=false):
 var prev=0.
 for row in openings:
  var x=row[0]
  var w=row[1]
  var door=front and x==10.55
  var left=x-w*.5
  var right=x+w*.5
  var sill=.018 if door else .637 if front else 1.078
  var top=2.437 if front else 2.337
  fill_wall(prev,left,-1.,2.884)
  fill_wall(left,right,-1.,sill)
  fill_wall(left,right,top,2.884)
  var mid=(sill+top)*.5
  var z=.012 if door else -.172
  var h=top-sill
  part(x,mid,z-.126,w+.012,h+.029,.084,METAL)
  if door:
   d.box(pt(x,mid+BASE,z-.054),Vector3(w-.054,h-.087,.048),d.glass,yaw)
   part(x,1.493,-.011,.238,.218,.019,IVORY)
   for j in 3:part(x,1.548-j*.051,.002,.16,.012,.008,ZINC)
  else:glazing(x,mid+BASE,z-.054,w-.054,h-.087,count%7==3)
  for sign0 in BOTH:
   part(x+sign0*(w*.5-.046),mid,z,.094,h,.116,SASH)
   part(x,mid+sign0*(h*.5-.043),z,w,.087,.116,SASH)
  part(x+(.218 if door else 0.),mid,z,.087,h,.119,SASH)
  part(x,top-.359,z,w,.071,.11,SASH)
  if door:
   part(x,.255,.016,w-.126,.357,.101,SASH)
   rod(x+.202,.93,.153,x+.202,1.301,.153,.022,METAL)
   for y in [.93,1.301]:rod(x+.202,y,.153,x+.202,y,.009,.021,METAL)
   solid(x,mid,-.024,w,h,.114,"Main")
   d.entrance_points[key].append([pt(x,mid+BASE,.033),normal,axis,h])
   for side in BOTH:part(x+side*((w*.5+5.1)*.5),-.268,.017,5.1-w*.5,1.218,.041,BASEMENT)
  else:
   count+=1
   part(x,sill-.031,-.082,w+.152,.067,.41,ZINC)
   part(x,sill-.082,.122,w+.153,.054,.021,ZINC)
   part(x-.031,mid,z+.07,.019,.138,.042,METAL)
  prev=right
 fill_wall(prev,span,-1.,2.884)
 if not front:part(span*.5,-.268,.018,span,1.218,.044,BASEMENT)
 else:
  part(2.725,-.268,.017,5.45,1.218,.041,BASEMENT)
  part((15.65+span)*.5,-.268,.017,span-15.65,1.218,.041,BASEMENT)

func signs():
 part(9.536,2.26,.044,.396,.273,.102,SASH)
 kana_label("29",9.536,BASE+2.26,.106,.0045,METAL)
 part(10.39,3.396,1.292,1.68,.481,.141,METAL)
 part(10.39,3.396,1.368,1.626,.436,.027,SASH)
 for x in [9.79,11.02]:rod(x,3.28,1.289,x,3.365,.708,.026,ZINC)
 part(15.86,2.677,1.64,.166,.541,1.324,METAL)
 for side in BOTH:part(15.86+side*.086,2.677,1.64,.021,.488,1.249,SASH)
 for z in [1.046,1.276]:rod(15.86,2.891,z,15.86,3.163,z-.331,.029,METAL)

func roof_details():
 for rear in [false,true]:
  var t0=10.48 if rear else -1.34
  var sign0=-1. if rear else 1.
  var height=slope29(0.,t0)
  var run=1.36 if not rear else .939
  for i in 35:
   var x=-.45+(i+.5)*21.25/35.
   var t=t0+.026*x
   var y=slope29(x,t)
   var slope=rot*Basis(Vector3.RIGHT,sign0*.5076)
   m.box(pt(x,BASE+y+run*.278-.11,-t-sign0*run*.5),Vector3(.611,.135,run*1.145),EAVE,GEO.MATTE,0.,slope)
   part(x,y-.089,-t,.612,.211,.106,EAVE)
  rod(-.45,height-.146,-t0+.012+sign0*.118,20.8,slope29(20.8,t0+.541)-.146,-t0-.541+sign0*.118,.084,ZINC)
  for s in [.18,20.18]:
   var t=t0+.026*s
   var y=slope29(s,t)
   var wall=.105 if not rear else -9.742-.013*s
   rod(s,y-.133,-t+sign0*.118,s,2.52,wall,.066,ZINC)
   rod(s,2.52,wall,s,-.5,wall,.066,ZINC)
   for h in [.446,2.17]:part(s,h,wall,.134,.043,.19,METAL)
   solid(s,1.012,wall,.132,3.027,.132,"Drain"+str(s)+"_"+str(rear))
  for s in [-.45,20.8]:
   var t=t0+.026*s
   var ridge=(5.04906+.029326*s)/1.111999
   var y=slope29(s,t)
   var high=slope29(s,ridge)
   var length=Vector2(t-ridge,y-high).length()
   var basis=rot*Basis(Vector3.RIGHT,sign0*.5076)
   m.box(pt(s,BASE+(y+high)*.5-.076,-(t+ridge)*.5),Vector3(.105,.207,length),EAVE,GEO.MATTE,0.,basis)
   m.box(pt(s+(.235 if s<0. else -.235),BASE+(y+high)*.5-.057,-(t+ridge)*.5),Vector3(.61,.092,length),EAVE,GEO.MATTE,0.,basis)
 for r in [[5.32,4.67,.52,.57,7.11],[15.15,4.96,.83,.51,7.06],[9.28,8.69,.75,1.34,6.01]]:
  var size=r[4]-slope29(r[0],r[1])+.49
  part(r[0],r[4]-size*.5,-r[1],r[2],size,r[3],PLASTER if r[1]>7. else EAVE)
  part(r[0],r[4]-.061,-r[1],r[2]+.128,.128,r[3]+.128,METAL)
  for j in 2:part(r[0],r[4]+.026,-r[1]+(j-.5)*r[3]*.477,.301,.073,r[3]*.36,SLATE)

func fence():
 # One straight run on each side of the foot gate, including the western garden.
 for row in [[-737.297,73.313,-714.773,73.151],[-713.529,73.141,-705.137,73.086]]:
  plane(row[0],row[1],row[2],row[3])
  panel29()
 plane(-714.773,73.151,-714.842,71.994)
 panel29()
 # Open drive, posts on the surveyed boundary.
 plane(-705.137,73.086,-701.018,72.999)
 for x in [.081,span-.079]:
  part(x,.938,0.,.144,1.782,.144,METAL)
  part(x,1.84,0.,.179,.053,.179,ZINC)
  solid(x,.938,0.,.144,1.782,.144,"Drive"+str(int(x)))
 plane(-702.315,55.361,-701.294,70.137)
 for j in 34:
  var x=(j+.5)*span/34.
  var y=WALK.floor_sample(d,pt(x,0.,0.))-BASE
  part(x,y+.427,0.,.467,.803,.351,Color("3b5429"))
  for k in 6:
   part(x+.141*cos(k*2.7),y+.794+sin(j+k)*.096,.114*sin(k*2.7),.192,.284,.194,Color("496237").lightened(.041*cos(j*2.3+k)))
  solid(x,y+.461,0.,.438,.863,.353,"Hedge"+str(j))

func panel29():
 for row in [[0.,span]]:
  var n=ceili((row[1]-row[0])/2.39)
  for j in n:
   var a=lerpf(row[0],row[1],float(j)/n)
   var b=lerpf(row[0],row[1],float(j+1)/n)
   var x=(a+b)*.5
   var z=0.
   for y in [.261,1.379]:part(x,y,z,b-a,.04,.043,METAL)
   var bars=ceili((b-a)/.136)
   for k in bars:part(a+(k+.5)*(b-a)/bars,.876,z,.025,1.318,.023,METAL)
   part(a,.776,z,.077,1.664,.077,ZINC)
   if j==n-1:part(b,.776,z,.077,1.664,.077,ZINC)
   part(x,.032,z,b-a,.317,.113,BASEMENT)
   solid(x,.727,z,b-a,1.644,.109,"Rail"+str(int(x)))

func garden():
 var rng=RandomNumberGenerator.new()
 rng.seed=292014
 for row in [[.987,1.04,1.07,.744],[2.415,1.11,1.533,.741],[3.638,1.21,1.515,.849],[4.836,1.26,1.251,.696],
             [6.417,1.323,1.409,.839],[7.512,1.363,1.427,.778],[9.236,1.532,1.742,.547],[11.763,1.673,1.789,.52],
             [13.912,1.574,2.224,.964],[15.496,1.56,1.48,.745],[16.912,1.6,1.452,.891]]:
  var x=row[0]
  var z=row[1]
  var bottom=WALK.floor_sample(d,pt(x,0.,z))-BASE
  var height=row[2]-bottom
  var surface=m.layer(GEO.MATTE)
  for i in 13:
   var a=TAU*i/13.
   var dx=cos(a)*row[3]
   var dz=sin(a)*row[3]
   rod(x,bottom,z,x+dx*.826,bottom+height*.643,z+dz*.826,.023,WOOD)
   for j in 9:
    var t=(j+.5)*PI/9.
    var radius=sin(t)*rng.randf_range(.741,1.)
    var c=Color("354c21").lightened(rng.randf_range(.012,.134))
    var size=rng.randf_range(.162,.233)
    var center=pt(x+dx*radius,BASE+bottom+height*(.541+.399*cos(t)),z+dz*radius)
    var direction=rot*Vector3(cos(a)*sin(t),cos(t),sin(a)*sin(t))
    var u=rot*Vector3(-sin(a),0.,cos(a))
    var v=u.cross(direction)
    m.box(center-direction*.076,Vector3(size,size,size),c,GEO.MATTE,0.,Basis(u,v,-direction))
    for k in 3:
     var tangent=u.rotated(direction,k*2.4)
     var w=direction.cross(tangent)*.048
     var tip=center+tangent*size*.86+direction*rng.randf_range(.041,.125)
     surface.quad(center-w,tip-w*.373,tip+w*.419,center+w,direction,c.lightened(.039))
  solid(x,bottom+height*.43,z,row[3]*1.441,height*.87,row[3]*1.431,"Bush"+str(int(x)))
