extends RefCounted

# Frontage only. The courtyard at Zakatna 14 is screened by the adjoining wings.
const EAST=Vector3(364.73,0.,-84.55)
const WEST=Vector3(355.56,0.,-81.8)
const AXES=[1.34,3.68,5.87,8.26]
const IRON=Color("4b322b")
var d
var origin=EAST
var axis=EAST.direction_to(WEST)
var normal=axis.cross(Vector3.UP)
var yaw=atan2(-axis.z,axis.x)
var span=EAST.distance_to(WEST)
var mesh=preload("res://v660/models.gd").new()
var glass
var fit=[]
var signs=[]
var bays=[]
var white
var black
var wood
var grey
var tile
var plaster
var zinc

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



func register(k,i,x,y,w,h,door=false):
 var p=at(x,y,0.)
 bays.append([k,i,x,y,w,h,door])
 if d.measuring:d.survey_bays.append(["DC38",2,k,i,door,p.x,p.z,y,w,h])
 if door:
  if not d.entrance_points.has("DC38"):d.entrance_points["DC38"]=[]
  d.entrance_points["DC38"].append([p,normal,axis,h])
  if d.measuring:d.survey_doors.append(["DC38",p,normal,axis,h,w,2,i])

func panel(a,b,low,top):
 if b<=a or top<=low:return
 var x=(a+b)*.5
 var w=b-a
 box(x,(low+top)*.5,.117,w,top-low,.208,plaster)
 var limit=minf(top,6.682)
 if low>=limit:return
 box(x,(low+limit)*.5,.226,w,limit-low,.019,grey)
 for j in 17:
  var left=maxf(a,.588*j)
  var right=minf(b,.588*(j+1))
  if right-left<=.012:continue
  for k in 6:
   var bottom=maxf(low,4.522+.36*k)
   var cap=minf(limit,4.882+.36*k)
   if cap-bottom>.012:
    box((left+right)*.5,(bottom+cap)*.5,.241,right-left-.011,cap-bottom-.011,.021,tile)

func dress(x,y,col,shelf,pane):
 # Folded skirt, fitted jacket and sleeves on a brass shop stand.
 mesh.tube(at(x,shelf.end.y+.012,.164),at(x,y+.495,.164),.017,Color("be996c"),1,9)
 var stand=box(x,6.306,.165,.281,.036,.115,black)
 fit.append([stand.position.y-shelf.end.y,pane.position.z-maxf(stand.end.z,.171+.055)])
 for side in [-1,1]:
  var a=at(x+side*.12,y+.383,.166)
  var b=at(x+side*.202,y+.151,.171)
  mesh.tube(a,b,.055,col,1,8)
  mesh.tube(b,at(x+side*.212,y+.014,.167),.042,col,1,8)
 var rings=[[.41,.138],[.263,.155],[.099,.103],[-.012,.151],[-.306,.234]]
 for j in 4:
  var a=rings[j]
  var b=rings[j+1]
  mesh.layer(1).quad(at(x-a[1],y+a[0],.176),at(x+a[1],y+a[0],.176),at(x+b[1],y+b[0],.176),at(x-b[1],y+b[0],.176),normal,col.darkened(.052*j))
 for j in 6:
  var dx=(j-2.5)*.069
  mesh.tube(at(x+dx*.61,y-.015,.18),at(x+dx,y-.301,.18),.009,col.darkened(.3),1,6)
 box(x,y+.066,.188,.225,.048,.022,wood)

func display(i,x,w):
 register(0,i,x,6.991,w,1.572)
 box(x,6.991,.064,w,1.572,.083,black)
 box(x,6.981,.111,w-.083,1.458,.038,d.panes[i%d.panes.size()])
 for q in [-1,1]:
  box(x+q*(w-.071)*.5,6.99,.171,.073,1.571,.177,black)
  box(x,6.99+q*.752,.171,w,.069,.177,black)
 var shelf=box(x,6.258,.162,w-.097,.06,.148,black)
 var pane=box(x,6.991,.247,w-.091,1.472,.009,glass)
 dress(x-.231,6.87,Color("9dada1" if i==1 else "49587a"),shelf,pane)
 dress(x+.261,6.855,Color("544436" if i==1 else "b5a689"),shelf,pane)
 box(x,6.205,.162,w,.046,.183,grey)

func entry(i,x,w):
 var base=ground(x)
 var top=7.503
 var y=(base+top)*.5
 var h=top-base
 register(0,i,x,y,w,h,true)
 box(x,y,.088,w,h,.129,wood)
 box(x,7.64,.123,w,.274,.197,plaster)
 box(x,base-.079,.201,w,.198,.39,grey)
 if i==3:
  box(x,6.861,.157,w-.171,1.076,.071,d.panes[0])
  box(x-.329,7.214,.201,.217,.138,.024,d.material("943535",.71))
  for j in 2:box(x-.329,7.208+.054*j,.218,.172,.011,.014,white)
  box(x-w*.5+.116,6.351,.205,.048,.221,.117,zinc)
 else:
  for j in 3:box(x,5.941+.568*j,.161,w-.148,.494,.036,black)
  box(x+.298,6.411,.21,.048,.161,.084,zinc)
  mesh.tube(at(x,7.643,.209),at(x,7.643,.246),.078,IRON,1,13)
  box(x+.63,7.629,.243,.252,.254,.067,grey)
  box(x+.63,7.629,.281,.217,.219,.026,white)
  letters("13",x+.63,7.629,.311,.148,black)

func upper(i,x):
 var y=10.382
 var w=1.044
 var h=1.632
 register(1,i,x,y,w,h)
 box(x,y,.063,w,h,.077,grey)
 box(x,y,.105,w-.067,h-.082,.062,d.panes[(i+2)%d.panes.size()])
 for q in [-1,1]:
  box(x+q*(w-.062)*.5,y,.148,.066,h,.063,white)
  box(x,y+q*(h-.062)*.5,.148,w,.066,.063,white)
 box(x,y+.337,.149,w-.059,.057,.063,white)
 box(x,y-.239,.149,.061,1.144,.063,white)
 box(x,y-h*.5,.204,w+.093,.047,.236,wood)

func install(scene):
 d=scene
 glass=StandardMaterial3D.new()
 glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 glass.albedo_color=Color(.176,.244,.335,.319)
 glass.roughness=.206
 white=d.material("eeeae2",.864)
 black=d.material("211d21",.682)
 wood=d.material("302427",.743)
 grey=d.material("918373",.926)
 tile=d.material("bfa895",.947)
 plaster=d.material("c2baaa",.958)
 zinc=d.material("898889",.657,.23)
 var cursor=0.
 var high=0.
 for i in 4:
  var x=AXES[i]
  var w=[.96,1.49,1.53,1.25][i]
  panel(cursor,x-w*.5,4.522,7.777)
  if i in [0,3]:
   panel(x-w*.5,x+w*.5,4.522,ground(x))
   entry(i,x,w)
  else:
   panel(x-w*.5,x+w*.5,4.522,6.205)
   display(i,x,w)
  cursor=x+w*.5
  var u=[1.42,3.75,5.95,8.13][i]
  panel(high,u-.522,9.566,11.198)
  upper(i,u)
  high=u+.522
 panel(cursor,span,4.522,7.777)
 panel(0.,span,7.777,9.566)
 panel(high,span,9.566,11.198)
 panel(0.,span,11.198,12.531)
 box(4.702,8.196,.29,1.635,.632,.173,black)
 letters("odzież włoska",4.702,8.311,.392,.206,white)
 letters("Mon imag'e",4.971,8.093,.393,.144,white)
 for j in 17:
  var a=3.98+j*.07
  mesh.tube(at(a,8.007+.026*sin(j*.41),.386),at(a+.07,8.007+.026*sin((j+1)*.41),.386),.012,Color("9d283e"),1,6)
 box(3.612,5.838,.262,.786,.648,.061,wood)
 box(3.452,6.042,.298,.25,.102,.017,d.material("d5ad42",.789))
 box(6.084,5.623,.264,.41,.329,.062,black)
 for j in 5:box(6.084,5.515+.053*j,.302,.35,.017,.031,grey)
 box(2.038,6.035,.269,.247,.322,.059,d.material("d1b465",.924))
 box(span*.5,12.313,.239,span,.139,.235,plaster)
 box(span*.5,12.44,.27,span,.128,.296,plaster)
 mesh.tube(at(.002,12.515,.424),at(span,12.515,.424),.084,IRON,1,11)
 mesh.tube(at(.177,ground(.177)-.156,.305),at(.177,12.247,.305),.069,IRON,1,11)
 mesh.tube(at(.177,12.247,.305),at(.177,12.515,.424),.069,IRON,1,11)
 for j in 5:box(.177,5.939+j*1.426,.301,.157,.052,.171,wood)
 var node=MeshInstance3D.new()
 node.name="Wekslarska13"
 node.mesh=mesh.bake()["shell"]
 node.visibility_range_end=91.
 d.add_child(node)
 if d.measuring:print("TW_W13_FIT ",JSON.stringify(fit))
 if d.measuring:print("TW_W13 ",JSON.stringify([bays,signs]))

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
 for offset in [.927,1.329,1.747]:
  routes.append([EAST+street*offset,WEST+street*offset,98])
 for i in [0,3]:
  for offset in [-.27,0.,.27]:
   var p=EAST+along*(AXES[i]+offset)
   routes.append([p+street*.613,p+street*1.78,17])
 for route in routes:
  var track=[]
  for j in route[2]:
   var pos=route[0].lerp(route[1],float(j)/(route[2]-1))
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(pos+Vector3.UP*7.451,pos+Vector3.UP*2.7,1))
   if not hit:return false
   q.transform=Transform3D(Basis.IDENTITY,hit.position+Vector3.UP*.931)
   if not space.intersect_shape(q,1).is_empty():
    print("W13 obstruction ",pos)
    return false
   track.append(hit.position.y)
  tracks.append(track)
 print("TW_W13_FOOT ",JSON.stringify(tracks))
 return true
