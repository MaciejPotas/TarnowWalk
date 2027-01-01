extends RefCounted

# Wekslarska 11 / Zakatna 12, adjoining the shared passage at no. 9.
const EAST=Vector3(355.56,0.,-81.8)
const WEST=Vector3(350.45,0.,-80.29)
const SW=Vector3(352.6,0.,-60.73)
const SE=Vector3(361.89,0.,-63.48)
const END=Vector3(359.81,0.,-68.63)
const ENTRY=3.64
const IRON=Color("302c2c")
var d
var origin=EAST
var axis=EAST.direction_to(WEST)
var normal=axis.cross(Vector3.UP)
var yaw=atan2(-axis.z,axis.x)
var span=EAST.distance_to(WEST)
var mesh=preload("res://v660/models.gd").new()
var signs=[]
var bays=[]
var contacts=[]
var white
var black
var trim
var zinc
var rust

func face(a,b):
 origin=a
 axis=a.direction_to(b)
 normal=axis.cross(Vector3.UP)
 yaw=atan2(-axis.z,axis.x)
 span=a.distance_to(b)

func at(x,y,z):
 return origin+axis*x+Vector3.UP*y+normal*z

func box(x,y,z,w,h,t,mat,roll=0.):
 d.box(at(x,y,z),Vector3(w,h,t),mat,yaw,Color.WHITE,0.,roll)
 return AABB(Vector3(x-w*.5,y-h*.5,z-t*.5),Vector3(w,h,t))

func ground(x):
 return preload("res://v660/promenade.gd").floor_sample(d,at(x,0.,.326))

func letters(text,x,y,z,size,mat,depth=.027):
 var label=TextMesh.new()
 label.font=ThemeDB.fallback_font
 label.text=text
 label.font_size=96
 label.pixel_size=size/96.
 label.depth=depth
 var node=MeshInstance3D.new()
 node.mesh=label
 node.material_override=mat
 node.position=at(x,y,z)
 node.rotation.y=yaw
 node.visibility_range_end=53.
 d.add_child(node)
 if d.measuring:
  var bounds=label.get_aabb()
  signs.append([text,x,y,z,bounds.size.x,bounds.size.y])


func pipe(x,top,color):
 var base=ground(x)
 mesh.tube(at(x,base-.17,.253),at(x,top-.24,.253),.057,color,1,11)
 mesh.tube(at(x,top-.24,.253),at(x,top,.466),.057,color,1,11)
 mesh.tube(at(x,base-.17,.253),at(x,base+1.384,.253),.078,IRON,1,11)
 for y in [base+.331,base+1.365,base+3.173,top-.665]:
  box(x,y,.192,.168,.042,.28,black)
 mesh.tube(at(.0,top,.466),at(span,top,.466),.085,IRON,1,11)
 box(span*.5,top-.073,.235,span,.135,.424,black)

func register(side,k,i,x,y,w,h,door=false):
 var p=at(x,y,0.)
 bays.append([side,k,i,x,y,w,h,door])
 if d.measuring:d.survey_bays.append(["DC39",side,k,i,door,p.x,p.z,y,w,h])
 if door:
  d.entrance_points["DC39"]=[[p,normal,axis,h]]
  if d.measuring:d.survey_doors.append(["DC39",p,normal,axis,h,w,side,i])

func window(side,k,i,x,y,w,h):
 register(side,k,i,x,y,w,h)
 var reveal=box(x,y,.112,w+.279,h+.246,.087,trim) if side==2 else box(x,y,.109,w+.091,h+.109,.099,white)
 var frame=box(x,y,.169,w+.066,h+.082,.083,rust)
 contacts.append([side,(.0985 if side==2 else .085)-reveal.position.z,reveal.end.z-frame.position.z])
 box(x,y,.22,w,h,.064,d.panes[(k+i)%d.panes.size()])
 for q in [-1,1]:
  box(x+q*(w-.065)*.5,y,.269,.065,h,.068,white)
  box(x,y+q*(h-.065)*.5,.269,w,.065,.068,white)
 box(x,y,.263,.077,h-.095,.072,white)
 if side==7:box(x,y+h*.234,.26,w-.094,.053,.072,white)
 box(x,y-h*.5-.028,.267,w+.118,.064,.397 if side==2 else .383,black)
 if side!=2:return
 for q in [-1,1]:
  var u=x+q*.378
  var v=y-h*.5
  box(u,v+.057,.375,.148,.108,.146,zinc)
  for j in 6:
   var tip=at(u+.093*sin(j*2.7),v+.176+.052*cos(j*2.3),.381+.055*cos(j))
   mesh.tube(at(u,v+.073,.376),tip,.017,Color("3c562f"),1,6)
   mesh.tube(tip,tip+Vector3.UP*.044,.034,Color("b43929"),1,7)

func shop():
 var navy=d.material("142049",.783)
 var base=ground(ENTRY)
 for i in 2:
  var x=[1.54,ENTRY][i]
  var bottom=base if i else 6.246
  var h=7.894-bottom
  var y=bottom+h*.5
  var w=1.018 if i else .964
  register(2,0,i,x,y,w,h,i==1)
  box(x,y,.149,w+.104,h+.063,.115,rust)
  box(x,y,.211,w,h,.085,black)
  box(x,7.718,.264,w-.113,.213,.047,d.panes[0])
  box(x,7.567,.279,w,.068,.065,black)
  box(x,6.928,.268,w-.113,1.121,.048,navy)
  letters("BROTHERHOOD" if i else "RIDERS OF IPA",x,7.366,.305,.088,white)
  letters("RESPECT" if i else "POLAND",x,6.512,.305,.117,white)
  # Original wheel and spokes on the blue panels.
  for r in [.18,.213]:
   mesh.ring(at(x,6.931,.307),normal,r,.012,Color("a7b3bd"),1,24)
  for j in 9:
   mesh.tube(at(x,6.931,.309),at(x+.18*sin(j*TAU/9.),6.931+.18*cos(j*TAU/9.),.309),.008,Color("abb2a5"),1,6)
  if i:
   box(x,base-.079,.289,w+.061,.216,.479,zinc)
   box(x-.437,6.587,.323,.037,.239,.088,zinc)
  else:box(x,bottom-.021,.234,w+.073,.054,.275,zinc)

func rear_dormer():
 # Small gabled projection above the eaves facing Zakatna.
 var x=4.903
 var roof=Color("904337")
 var a=at(x-1.024,13.314,-.52)
 var b=at(x,14.064,-.52)
 var c=at(x+1.024,13.314,-.52)
 var l=a-normal*.79
 var m=b-normal*2.65
 var r=c-normal*.79
 mesh.layer(1).quad(a,b,c,c,normal,Color("713a2a"))
 mesh.layer(1).quad(a,l,m,b,(Vector3.UP-axis*.73).normalized(),roof)
 mesh.layer(1).quad(b,m,r,c,(Vector3.UP+axis*.73).normalized(),roof)
 var sill=box(x,13.167,-.794,2.053,.297,.563,rust)
 # Intersect the surveyed slope under both cheeks.
 for pair in [[a,l,-axis],[c,r,axis]]:
  var bottom=pair[0]-Vector3.UP*.316
  mesh.layer(1).quad(pair[0],pair[1],pair[1]-Vector3.UP*.316,bottom,pair[2],Color("713a2a"))
 if d.measuring:print("TW_W11_FIT ",JSON.stringify([contacts,sill.position.y,sill.end.y]))
 box(x,13.437,-.496,.793,.32,.067,black)
 for j in 7:box(x,13.303+j*.048,-.449,.788,.019,.058,rust)
 for pair in [[a,b,l,m],[b,c,m,r]]:
  mesh.tube(pair[0],pair[1],.059,Color("b66241"),1,9)
  for j in 9:
   mesh.tube(pair[0].lerp(pair[1],j/9.),pair[2].lerp(pair[3],j/9.),.026,Color("a85840"),1,7)

func cabling():
 for sag in [.83,1.224]:
  for j in 24:
   var u=j/24.
   var v=(j+1)/24.
   mesh.tube(at(2.+4.12*u,9.85-sag*4.*u*(1.-u),.177),at(2.+4.12*v,9.85-sag*4.*v*(1.-v),.177),.011,IRON,1,6)
 box(4.932,8.678,.136,.163,.224,.123,black)
 mesh.tube(at(4.932,8.751,.176),at(4.932,8.863,.176),.015,IRON,1,6)

func install(scene):
 d=scene
 white=d.material("eeeae2",.864)
 black=d.material("211d21",.682)
 trim=d.material("cc9369",.944)
 zinc=d.material("84858a",.721,.235)
 rust=d.material("735341",.918)
 var cream=d.material("e6decc",.94)
 var honey=d.material("e5c67d",.947)
 var tile=d.material("bd965b",.918)
 var wash=d.material("8596a7",.913)
 var gas=d.material("dcab21",.737)
 box(span*.5,6.412,.067,span,4.217,.063,cream)
 box(span*.5,10.312,.067,span,3.588,.063,honey)
 box(span*.5,8.52,.118,span,.103,.069,trim)
 box(span*.5,5.693,.107,span,2.025,.036,tile)
 for j in 9:box(.328+.583*j,5.91,.132,.012,1.58,.018,trim)
 for j in 5:box(span*.5,5.638+.265*j,.132,span,.012,.018,trim)
 box(2.649,5.952,.164,.543,.538,.065,black)
 box(2.649,5.952,.211,.472,.466,.048,gas)
 for j in 6:
  for q in [-1,1]:box(2.468+j*.072,5.952+q*.178,.239,.027,.039,.017,black)
 for x in [.653,4.508,.138,5.111]:
  var y=5.823 if x>.4 and x<5. else 6.293
  mesh.tube(at(x,y,.109),at(x,y,.177),.064,IRON,1,14)
  mesh.ring(at(x,y,.183),normal,.064,.012,Color("d9d4c6"),1,15)
  for j in [-1,0,1]:box(x,y+.028*j,.192,.094,.012,.012,zinc)
 shop()
 window(2,1,0,1.581,10.29,1.021,1.67)
 window(2,1,1,3.636,10.29,1.021,1.67)
 for j in 4:box(span*.5,11.876+.082*j,.132+j*.031,span,.093,.162+j*.032,trim if j%2==0 else honey)
 pipe(.364,12.208,Color("92867e"))
 for j in 18:
  var a=span*j/18.
  var b=span*(j+1)/18.
  mesh.tube(at(a,8.59-.06*sin(a*1.72),.185),at(b,8.59-.06*sin(b*1.72),.185),.009,IRON,1,5)
 face(SW,SE)
 box(span*.5,8.639,.059,span,8.442,.052,white)
 box(span*.5,5.444,.076,span,1.891,.064,wash)
 for i in 4:
  var x=[2.,3.87,6.12,8.47][i]
  window(7,0,i,x,7.475,1.121,1.735)
  window(7,1,i,x,10.86,1.132,1.927)
 for x in [2.97,7.292]:
  var y=ground(x)+.267
  box(x,y,.139,.641,.409,.085,black)
  for j in 7:box(x-.252+j*.084,y,.191,.021,.398,.028,zinc)
 pipe(span-.168,12.842,Color("7e4432"))
 for x in [1.01,4.92,7.47]:
  for q in [-1,1]:box(x,12.232,.119,.028,.497,.046,black,q*.056)
 rear_dormer()
 cabling()
 face(SE,END)
 box(span*.5,8.635,.058,span,8.43,.055,white)
 box(span*.5,5.444,.077,span,1.891,.067,wash)
 var node=MeshInstance3D.new()
 node.name="Wekslarska11"
 node.mesh=mesh.bake()["shell"]
 node.visibility_range_end=93.
 d.add_child(node)
 if d.measuring:print("TW_W11 ",JSON.stringify([bays,signs]))

static func probes(space):
 var tracks=[]
 var capsule=CapsuleShape3D.new()
 capsule.radius=.348
 capsule.height=1.77
 var q=PhysicsShapeQueryParameters3D.new()
 q.shape=capsule
 q.collision_mask=1
 var along=EAST.direction_to(WEST)
 var street=along.cross(Vector3.UP)
 var routes=[]
 for offset in [.93,1.37,1.78]:
  routes.append([EAST+street*offset,WEST+street*offset,56])
 for offset in [-.27,0.,.27]:
  var p=EAST+along*(ENTRY+offset)
  routes.append([p+street*.613,p+street*1.78,17])
 var rear=SW.direction_to(SE).cross(Vector3.UP)
 var side=SE.direction_to(END)
 var out=side.cross(Vector3.UP)
 for x in [.97,1.36,1.76]:
  routes.append([SW+rear*x,SE+rear*x,99])
  routes.append([SE+out*x,SE+side*4.53+out*x,47])
 for route in routes:
  var track=[]
  for j in route[2]:
   var pos=route[0].lerp(route[1],float(j)/(route[2]-1))
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(pos+Vector3.UP*7.451,pos+Vector3.UP*2.7,1))
   if not hit:return false
   q.transform=Transform3D(Basis.IDENTITY,hit.position+Vector3.UP*.931)
   if not space.intersect_shape(q,1).is_empty():
    print("W11 obstruction ",pos)
    return false
   track.append(hit.position.y)
  tracks.append(track)
 print("TW_W11_FOOT ",JSON.stringify(tracks))
 return true
