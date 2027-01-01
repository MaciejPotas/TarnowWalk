extends RefCounted

# Public walk parallel to the seven exhibition niches. Local X runs north.
const E=Vector3(311.875,0.,-162.718)
const T=Vector3(-.166,0.,-.98612575)
const N=Vector3(.98612575,0.,-.166)
const TOP=7.329
const LAND=6.489
const STAIRS=19.772
const HALF=1.472
const RISE=.162
const RUN=.354
const END=13.641
const TONE=Color("85807a")
const IRON=Color("423a34")
var d
var mesh
var stone
var brick
var mortar
var yaw=atan2(-T.z,T.x)
var rng=RandomNumberGenerator.new()
var faces=PackedVector3Array()
var spans=[]

static func p(x,y,z):
 return E+T*x+N*z+Vector3.UP*y

func box(x,y,z,w,h,t,mat,solid=false):
 var centre=p(x,y,z)
 d.box(centre,Vector3(w,h,t),mat,yaw)
 if solid:
  var barrier=d.barrier(centre,Vector3(w,h,t))
  barrier.rotation.y=yaw

static func height(x):
 return lerpf(TOP,LAND,clampf((x-END)/(18.249-END),0.,1.))

func deck(x,z):
 var pos=p(x,0.,z)
 var h=height(x)
 var weight=clampf((z+14.23)/4.907,0.,1.)*clampf((26.898-x)/5.55,0.,1.)
 var y=preload("res://v660/promenade.gd").floor_sample(d,pos)
 return pos+Vector3.UP*lerpf(y-.112,h,weight)

func plane(xl,xr,zl,zr):
 var cols=ceili((xr-xl)/.638)
 var rows=ceili((zr-zl)/.545)
 var skin=mesh.layer(1)
 for i in cols:
  var u=lerpf(xl,xr,float(i)/cols)
  var v=lerpf(xl,xr,(i+1.)/cols)
  for j in rows:
   var a=lerpf(zl,zr,float(j)/rows)
   var b=lerpf(zl,zr,(j+1.)/rows)
   var tl=deck(u,a)
   var tr=deck(v,a)
   var br=deck(v,b)
   var bl=deck(u,b)
   var shade=TONE.lightened(rng.randf_range(.173,.326))
   skin.quad(tl,tr,br,bl,Vector3.UP,shade)
   faces.append_array(PackedVector3Array([tl,tr,br,tl,br,bl]))

func foot(x,z):
 var pos=p(x,0.,z)
 var h=preload("res://v660/bima_court.gd").court_grade(d,pos)
 var weight=clampf((4.578-z)/1.347,0.,1.)*clampf((1.881-absf(x-STAIRS))/.594,0.,1.)
 return pos+Vector3.UP*lerpf(h-.053,5.317,weight)

func apron():
 var end=.051+8.*RUN
 var skin=mesh.layer(1)
 for i in 12:
  var x=STAIRS+(i-6)*.317
  for j in 6:
   var z=end+j*.289
   var a=foot(x,z)
   var b=foot(x+.317,z)
   var c=foot(x+.317,z+.289)
   var e=foot(x,z+.289)
   skin.quad(a,b,c,e,Vector3.UP,TONE.lightened(rng.randf_range(.27,.39)))
   faces.append_array(PackedVector3Array([a,b,c,a,c,e]))
 # Continuous collision through the visible treads, as at Waska.
 var start=p(STAIRS,LAND,.016)
 var finish=p(STAIRS,5.317,end+.042)
 var basis=Basis(T,Vector3.UP,N).orthonormalized()*Basis(Vector3.RIGHT,atan2(LAND-5.317,end+.026))
 var ramp=d.barrier((start+finish)*.5-basis.y*.118,Vector3(HALF*2.,.236,start.distance_to(finish)))
 ramp.name="RybnySteps"
 ramp.basis=basis

func approach():
 apron()
 plane(-.218,6.273,-3.007,.051)
 for row in [[6.273,END],[END,18.249],[18.249,21.348],[21.348,26.898]]:
  for z in [[-14.23,-9.323],[-9.323,.051]]:plane(row[0],row[1],z[0],z[1])
 install_terrace()
 steps()

func install_terrace():
 var ground=StaticBody3D.new()
 ground.name="RybnyTerrace"
 var col=CollisionShape3D.new()
 var shape=ConcavePolygonShape3D.new()
 shape.backface_collision=true
 shape.set_faces(faces)
 col.shape=shape
 ground.add_child(col)
 d.add_child(ground)

func steps():
 for j in 8:
  var z=.051+(j+.5)*RUN
  var y=LAND-j*RISE
  var thick=y-4.839
  box(STAIRS,y-thick*.5,z,HALF*2.,thick,RUN,mortar)
  box(STAIRS,y-.038,z-.012,HALF*2.+.042,.076,RUN+.048,stone)
 for side in [-1,1]:
  var x=STAIRS+side*HALF
  for j in 8:
   var z=.051+(j+.5)*RUN
   var y=LAND-j*RISE+.142
   var thick=y-4.934
   box(x,y-thick*.5,z,.254,thick,RUN,brick,true)
   box(x,y+.014,z,.285,.074,RUN+.004,stone)
   if j in [0,3,7]:
    var pole=p(x,y,z)
    mesh.tube(pole,pole+Vector3.UP*.898,.033,IRON,1,7)
  for h in [.596,1.05]:
   var corner=18.237 if side<0 else x
   mesh.tube(p(corner,LAND+h+.021,-.101),p(x,LAND+h+.057,.136),.034,IRON,1,7)
   mesh.tube(p(x,LAND+h+.057,.136),p(x,LAND+h-7.*RISE-.055,2.795),.034,IRON,1,7)
  if side>0:
   var prev=p(x,LAND+.021,-.101)
   mesh.tube(prev-Vector3.UP*.044,prev+Vector3.UP*1.065,.033,IRON,1,7)
   for k in [3,6,9,11]:
    var station=21.284+k*.42
    var node=p(station,deck(station,0.).y+.021,-.101)
    mesh.tube(node-Vector3.UP*.044,node+Vector3.UP*1.065,.033,IRON,1,7)
    for h in [.596,1.05]:
     mesh.tube(prev+Vector3.UP*h,node+Vector3.UP*h,.034,IRON,1,7)
    var barrier=d.barrier((prev+node)*.5+Vector3.UP*.502,Vector3(node.distance_to(prev),1.04,.082))
    var along=prev.direction_to(node)
    barrier.basis=Basis(along,N.cross(along),N).orthonormalized()
    prev=node
  box(x,5.403,3.136,.336,.527,.672,brick,true)
  box(x,5.702,3.136,.376,.083,.706,stone)
 # The sloping end runs into the existing footway before the arch.
 for j in 12:
  var x=21.284+j*.42
  var deck_y=deck(x,0.).y
  if deck_y>4.858:
   box(x,(deck_y+4.456)*.5,.008,.421,deck_y-4.456,.291,brick,true)
   box(x,deck_y+.033,.018,.425,.082,.329,stone)

func rail(x0,x1,count,base_height):
 var last=[]
 for j in count+1:
  var x=lerpf(x0,x1,float(j)/count)
  var y=height(x)+base_height
  var node=p(x,y,-.101)
  mesh.tube(node-Vector3.UP*.093,node+Vector3.UP*1.012,.03,IRON,1,8)
  if j>0:
   for dy in [.095,.515,.994]:
    mesh.tube(last[0]+Vector3.UP*dy,node+Vector3.UP*dy,.021 if dy<.97 else .029,IRON,1,7)
   var duration=last[0].distance_to(node)
   var centre=(last[0]+node)*.5+Vector3.UP*.449
   var fence=d.barrier(centre,Vector3(duration,.971,.079))
   fence.rotation.y=yaw
  last=[node]

func tile(x,y,z,w,h):
 var tone=Color("904930").lerp(Color("c8764d"),rng.randf_range(.017,.954))
 var u=T*w*.5
 var v=Vector3.UP*h*.5
 var c=p(x,y,z)
 var skin=mesh.layer(1)
 skin.quad(c-u-v,c+u-v,c+u+v,c-u+v,N,tone)
 skin.quad(c-u+v,c+u+v,c+u+v-N*.019,c-u+v-N*.019,Vector3.UP,tone.lightened(.166))

func panel(i,x):
 var low=6.162
 var top=7.261
 spans.append([i,x,low,top])
 box(x,6.707,.059,.841,1.084,.154,stone)
 # Recessed illustrated panels, original diagrams with no scanned photographs.
 var paper=d.material("ded1b2",.919)
 box(x,6.706,.145,.791,1.036,.047,paper)
 var ink=Color("463c35")
 var layer=mesh.layer(1)
 for j in 14:
  var dx=.168 if (i+j/7)%2==0 else -.168
  var y=7.098-.0631*j
  var w=rng.randf_range(.219,.314)
  for k in 3:
   var centre=p(x+dx,y-.016*k,.174)
   layer.quad(centre-T*w*.5,centre+T*w*.5,centre+T*w*.5+Vector3.UP*.006,centre-T*w*.5+Vector3.UP*.006,N,ink)
 for j in 2:
  var dx=-.168 if (i+j)%2==0 else .168
  var centre=p(x+dx,6.918-j*.448,.175)
  var u=T*.147
  var v=Vector3.UP*.174
  layer.quad(centre-u-v,centre+u-v,centre+u+v,centre-u+v,N,Color("77695a"))
  for k in 4:
   var window=centre+T*(k-.5*3)*.061
   var a=window-Vector3.UP*.144
   var b=a+Vector3.UP*(.121+rng.randf_range(.032,.118))
   layer.quad(a-T*.027,a+T*.027,b+T*.027,b-T*.027,N,Color("b1a08a"))
 var title=Label3D.new()
 title.text="ŻYDZI W TARNOWIE"
 title.position=p(x,7.17,.179)
 title.rotation.y=yaw
 title.font_size=84
 title.pixel_size=.000734
 title.outline_size=0
 title.modulate=Color("695139")
 title.double_sided=false
 title.visibility_range_end=19.
 d.add_child(title)
 for side in [-1,1]:
  box(x+side*.464,6.706,.166,.079,1.184,.277,mortar)
 for j in 11:tile(x+(j-5)*.084,7.394,.307,.077,.247)

func wall():
 box(END*.5,6.429,-.071,END,2.591,.339,mortar,true)
 box(END*.5,5.633,.155,END,1.042,.269,brick)
 box(END*.5,7.529,.161,END,.533,.269,brick)
 box(END*.5,7.807,.025,END+.107,.113,.681,stone)
 var pitch=END/7.
 for i in 7:panel(i,(i+.5)*pitch)
 for i in 8:
  var left=maxf(0.,pitch*i-pitch*.5+.43)
  var right=minf(END,pitch*i+pitch*.5-.43)
  box((left+right)*.5,6.708,.166,right-left,1.123,.242,brick)
 for row in 25:
  var y=5.577+row*.09
  for col in 50:
   var x=.14+col*.281-.14*(row%2)
   if x>END or (y>6.116 and y<7.53 and absf(fposmod(x,pitch)-pitch*.5)<.561):continue
   var start=maxf(0.,x-.1365)
   var stop=minf(END,x+.1365)
   tile(.5*(start+stop),y,.306,stop-start,.081)
 rail(.013,END,8,.516)
 for j in 14:
  var x=END+(j+.5)*.331
  var h=height(x)
  box(x,(h+4.886)*.5,.048,.333,h-4.886,.436,brick,true)
  box(x,h+.027,.045,.346,.081,.485,stone)
 rail(END,18.237,4,.065)
 for segment in [[8.061,15.791,1.942],[12.046,17.861,3.076]]:
  var x=(segment[0]+segment[1])*.5
  var z=segment[2]
  var w=segment[1]-segment[0]
  var top=5.969 if z>3. else 6.033
  box(x,top-.525,z,w,1.05,.347,brick,true)
  box(x,top+.018,z,w+.077,.069,.389,stone)
 box(15.692,5.532,1.081,.293,1.,1.759,brick,true)
 box(15.692,6.052,1.081,.336,.072,1.771,stone)

func build(scene,model):
 d=scene
 mesh=model
 rng.seed=8138
 brick=d.material("a85137",.943)
 mortar=d.material("897364",.957)
 stone=d.material("a99f91",.922)
 approach()
 wall()
 if d.measuring:print("TW_TERRACE8 ",JSON.stringify([spans,TOP,LAND,STAIRS,HALF,RUN,RISE]))

# The stair runs perpendicular to the wall. Sample both ends, including the
# transition to the public surface. These stationary probes do not simulate input.
static func probes(space):
 var tracks=[]
 var routes=[
  [p(.501,0.,-1.071),p(25.982,0.,-1.071),135],
  [p(10.,0.,-.751),p(10.,0.,-14.65),75],
  [p(.739,0.,1.024),p(14.979,0.,1.024),76],
  [Vector3(306.776,0.,-188.976),Vector3(307.673,0.,-175.16),76],
  [Vector3(316.841,0.,-145.467),Vector3(313.676,0.,-158.106),70],
  [Vector3(313.676,0.,-158.106),Vector3(312.79,0.,-162.511),25]]
 for dx in [-.943,0.,.943]:
  routes.append([p(STAIRS+dx,0.,.051-RUN),p(STAIRS+dx,0.,.051+RUN*13.),29])
 var ax=Vector3(10.27,0.,-1.51).normalized()
 for dx in [-.46,0.,.46]:
  var pos=Vector3(305.745,0.,-144.078)+ax*(7.982+dx)
  var normal=ax.cross(Vector3.UP)
  routes.append([pos+normal*1.097,pos+normal*.369,3])
 routes.append([Vector3(309.952,0.,-189.161),Vector3(306.776,0.,-188.976),22])
 var capsule=CapsuleShape3D.new()
 capsule.radius=.348
 capsule.height=1.77
 var q=PhysicsShapeQueryParameters3D.new()
 q.shape=capsule
 q.collision_mask=1
 var ok=true
 for i in routes.size():
  var route=routes[i]
  var track=[]
  for j in route[2]:
   var pos=route[0].lerp(route[1],float(j)/(route[2]-1))
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(pos+Vector3.UP*8.31,pos+Vector3.UP*3.1,1))
   if not hit:
    print("Z8 missing ",i," ",j," ",pos)
    ok=false
    break
   var h=hit.position.y
   var stairs=i>=9 and i<12
   q.transform=Transform3D(Basis.IDENTITY,hit.position+Vector3.UP*(1.088 if stairs else .929))
   var bodies=space.intersect_shape(q,1)
   if not bodies.is_empty() or (j>0 and absf(track[-1]-h)>(.178 if stairs else .121)):
    print("Z8 blocked ",i," ",j," ",pos," ",h," ",bodies[0].collider.name if not bodies.is_empty() else track[-1])
    ok=false
   track.append(h)
  tracks.append(track)
 print("TW_Z8_FOOT ",JSON.stringify(tracks))
 return ok
