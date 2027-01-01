extends RefCounted

# Wekslarska 9. Distances from the joint with Zakątna 12 towards no. 7.
const EAST=Vector3(350.45,0.,-80.29)
const WEST=Vector3(339.03,0.,-76.91)
const LOWER=[3.107,6.016,8.615]
const UPPER=[1.66,4.11,6.76,9.21,11.02]
const ENTRY=6.016
const IRON=Color("302c2c")
var d
var axis=EAST.direction_to(WEST)
var normal=axis.cross(Vector3.UP)
var yaw=atan2(-axis.z,axis.x)
var span=EAST.distance_to(WEST)
var peach
var seam
var stone
var sand
var ivory
var wine
var black
var brass
var zinc
var wood
var mesh=preload("res://v660/models.gd").new()
var apertures=[]
var signs=[]

func at(x,y,z):
 return EAST+axis*x+Vector3.UP*y+normal*z

func box(x,y,z,w,h,t,mat,roll=0.):
 d.box(at(x,y,z),Vector3(w,h,t),mat,yaw,Color.WHITE,0.,roll)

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

func logo(x,y,z,r):
 # Small triangular enamel plate and the circular oven motif.
 var a=at(x-r,y-r*.73,z)
 var b=at(x+r,y-r*.73,z)
 var c=at(x,y+r*1.14,z)
 mesh.layer(1).quad(a,b,c,c,normal,Color("c5513a"))
 for edge in [[a,b],[b,c],[c,a]]:mesh.tube(edge[0],edge[1],r*.067,IRON,1,7)
 mesh.tube(at(x,y,z+.004),at(x,y,z+.019),r*.495,Color("e9be64"),1,18)
 mesh.ring(at(x,y,z+.022),normal,r*.511,.019*r,IRON,1,20)
 for j in 3:
  var p=at(x+cos(j*TAU/3.)*r*.267,y+sin(j*TAU/3.)*r*.267,z+.022)
  mesh.tube(p,p+normal*.009,r*.083,Color("a43c31"),1,6)

func signboard():
 var green=d.material("378a50",.637)
 var red=d.material("b03836",.651)
 for item in [["FORNAX",5.038,green],["PIZZA",6.976,red]]:
  letters(item[0],item[1],8.862,.291,.357,black,.081)
  letters(item[0],item[1],8.862,.346,.357,ivory)
  letters(item[0],item[1],8.862,.367,.357,item[2])
 letters("ITALIAN",4.736,8.619,.274,.087,black)
 letters("CUISINE",5.412,8.619,.274,.087,black)
 for j in 3:box(5.078+.048*(j-1),8.626,.281,.048,.077,.049,[green,ivory,red][j])
 box(6.036,8.748,.292,.239,.226,.103,black)
 logo(6.036,8.748,.352,.287)
 box(4.197,8.834,.326,.191,.297,.153,ivory)
 box(4.197,8.673,.362,.112,.063,.116,black)
 for slot in [[3.977,8.343,.222],[4.575,7.636,.164],[7.831,8.619,.324]]:
  var x=slot[0]
  var y=slot[1]
  var w=slot[2]
  box(x,y,.256,w,w,.026,wine if x<4. else seam)
  if x>7.:
   for j in 4:
    box(x+(j-1.5)*.069,y,.287,.021,w,.048,stone)
    box(x,y+(j-1.5)*.069,.287,w,.021,.048,stone)

func basket(x,y,w):
 for side in [-1,1]:
  box(x+side*(w*.5+.039),y,.366,.029,.251,.416,black)
  box(x+side*(w*.5+.039),y,.261,.057,.342,.075,black)
 for j in 2:box(x,y-.092+j*.177,.566,w+.148,.021,.025,black)
 box(x,y-.136,.379,w+.128,.025,.397,black)
 for j in 9:box(x+(j-4)*w*.121,y,.565,.016,.196,.016,black)
 for j in 2:
  var u=x+(j-.5)*w*.461
  box(u,y-.016,.382,w*.438,.211,.242,wood)
  box(u,y+.08,.382,w*.456,.036,.261,wine)
  # Dormant planting and snow on the rail in the winter edition.
  for k in 6:
   var p=at(u+.086*(k-2.5),y+.116,.386+.048*cos(k*8.))
   for q in [-1,1]:
    mesh.tube(p,p+axis*q*.089+Vector3.UP*(.085+.059*sin(k*2.+q))+normal*.035,.026,Color("405439"),1,5)
  box(u,y+.116,.391,w*.425,.039,.209,ivory)
 box(x,y+.109,.565,w+.131,.023,.039,ivory)

func bay(k,i,x,y,w,h,door=false):
 var p=at(x,y,0.)
 apertures.append([k,i,x,y,w,h,door])
 if d.measuring:d.survey_bays.append(["D9A4",2,k,i,door,p.x,p.z,y,w,h])
 if door:
  if not d.entrance_points.has("D9A4"):d.entrance_points["D9A4"]=[]
  d.entrance_points["D9A4"].append([p,normal,axis,h])
  if d.measuring:d.survey_doors.append(["D9A4",p,normal,axis,h,w,2,i])

func panel(a,b,low,top):
 if b<=a or top<=low:return
 var u=(a+b)*.5
 var w=b-a
 for stripe in [[4.43,6.049],[6.049,6.414],[6.414,6.809],[6.809,7.331],[7.331,7.914],[7.914,8.527],[8.527,9.386]]:
  var l=maxf(low,stripe[0])
  var h=minf(top,stripe[1])
  if h-l<.014:continue
  var plinth=l<6.809
  var gap=.004 if plinth else .008
  var n=ceili(w/.746) if plinth else 1
  for j in n:
   var mat=peach
   if plinth:mat=sand if (j+int(l*10))%4 else stone
   box(a+(j+.5)*w/n,(h+l)*.5,.165,w/n-.003 if plinth else w,h-l-gap*2,.17,mat)
  if l==6.049:box(u,l,.258,w,.038,.057,stone)

func shop():
 var prev=0.
 for i in 3:
  var x=LOWER[i]
  var entry=i==1
  var floor_=ground(x)
  var low=floor_ if entry else 6.449
  var high=8.374
  var y=(high+low)*.5
  var h=high-low
  var w=1.168 if entry else 1.415
  bay(0,i,x,y,w,h,entry)
  panel(prev,x-w*.5,4.43,9.386)
  panel(x-w*.5,x+w*.5,high,9.386)
  panel(x-w*.5,x+w*.5,4.43,low)
  prev=x+w*.5
  box(x,y,.085,w,h,.029,black)
  box(x,y,.113,w-.086,h-.091,.024,d.panes[0] if not entry else d.glass)
  for q in [-1,1]:
   box(x+q*(w*.5-.041),y,.141,.078,h,.068,wine)
   box(x,y+q*(h*.5-.043),.141,w,.078,.068,wine)
  box(x,7.991,.139,w,.095,.075,wine)
  if entry:
   box(x,low+.137,.142,w-.092,.205,.048,wine)
   box(x,y-.182,.129,w-.218,h-.599,.021,d.panes[0])
   for q in [-1,1]:box(x+.508*q,y,.176,.041,h-.092,.126,ivory)
   for q in [-1,1]:box(x+.427,low+1.079+q*.196,.159,.039,.037,.126,brass)
   box(x+.427,low+1.079,.209,.029,.443,.071,brass)
   box(x,low-.012,.166,w,.048,.204,stone)
   box(x+.978,low+1.411,.269,.079,.123,.051,ivory)
   box(x+.978,low+1.411,.304,.039,.041,.023,black)
  else:
   box(x,6.873,.14,w,.083,.061,wine)
   box(x,low-.021,.233,w+.073,.055,.324,sand)
   logo(x,7.46,.163,.111)
   basket(x,low+.166,w)
   box(x,5.824,.26,.663,.346,.036,black)
   for j in 6:box(x,5.695+j*.052,.292,.627,.027,.059,ivory)
 panel(prev,span,4.43,9.386)
 signboard()

func upper():
 var lilac=d.material("d6c9d0",.952)
 box(span*.5,11.096,.089,span,3.519,.067,lilac)
 for i in UPPER.size():
  var x=UPPER[i]
  var w=1.069
  var y=11.102
  var h=1.951
  bay(1,i,x,y,w,h)
  box(x,y,.133,w+.138,h+.116,.045,stone)
  box(x,y,.167,w,h,.051,d.panes[(i+2)%d.panes.size()])
  for q in [-1,1]:
   box(x+q*(w*.5-.036),y,.212,.075,h,.067,ivory)
   box(x,y+q*(h*.5-.033),.209,w,.074,.061,ivory)
  box(x,y+.496,.211,w,.082,.062,ivory)
  box(x,y-.228,.211,.073,h-.455,.067,ivory)
  box(x,y-h*.5-.044,.234,w+.163,.071,.302,zinc)
 for band in [[9.317,.076,.336],[9.387,.081,.423],[12.656,.161,.386],[12.776,.073,.526]]:
  box(span*.5,band[0],band[2]*.5,span+.089,band[1],band[2],stone)
 var u=7.864
 for q in [-1,1]:
  box(u+q*.312,9.657,.347,.053,.048,.486,zinc)
  box(u+q*.312,9.789,.151,.053,.318,.104,zinc)
 box(u,9.961,.39,.877,.569,.357,ivory)
 for j in 11:box(u,9.736+.046*j,.575,.78,.021,.027,zinc)
 mesh.ring(at(u-.092,9.963,.602),normal,.228,.017,IRON,1,26)

func tiled_pitch():
 # Follow the three original front triangles above the eaves. Do not
 # extend the tiles onto the courtyard pitch or adjacent parcels.
 var skin=mesh.layer(1)
 var top=Vector3.UP*.063
 var p=[Vector3(352.69,17.734,-72.6206),Vector3(339.0296,12.8741,-76.91),
        Vector3(350.45,12.864,-80.29),Vector3(340.7898,17.1841,-70.0405),
        Vector3(340.9995,17.7141,-69.21)]
 var tile=Color("894735")
 for tri in [[0,1,2],[0,3,1],[0,4,3]]:
  var v=[p[tri[0]]+top,p[tri[1]]+top,p[tri[2]]+top]
  skin.quad(v[0],v[1],v[2],v[2],Vector3.UP,tile)
  for j in 28:
   var y=13.008+j*.173
   var cuts=[]
   for k in 3:
    var a=v[k-1]
    var b=v[k]
    if (a.y<y)!=(b.y<y):cuts.append(a.lerp(b,(y-a.y)/(b.y-a.y)))
   if cuts.size()==2 and cuts[0].distance_to(cuts[1])>.024:
    mesh.tube(cuts[0],cuts[1],.031,Color("9d5940"),1,6,false)
 mesh.tube(p[0]+top,p[4]+top,.104,tile,1,10)
 for x in [2.632,5.932,9.232]:
  # The photo from the west shows the raised roofs above the gutter.
  box(x,14.028,-2.331,1.379,1.615,2.445,wood)
  box(x,14.178,-1.103,.958,1.071,.133,ivory)
  box(x,14.178,-1.028,.813,.892,.053,d.glass)
  box(x,14.178,-.988,.048,.901,.046,ivory)
  box(x,14.304,-.988,.831,.051,.041,ivory)
  box(x,13.633,-1.018,1.117,.068,.297,zinc)
  var ridge=at(x,15.446,-1.112)
  var a=at(x-.686,14.825,-1.112)
  var b=at(x+.686,14.825,-1.112)
  skin.quad(a,b,ridge,ridge,normal,Color("6b4236"))
  for q in [-1,1]:
   var side=a if q<0 else b
   skin.quad(side,ridge,ridge-normal*3.337,side-normal*3.337,axis*q+Vector3.UP,Color("824338"))
   box(x+q*.409,15.104,-2.691,1.082,.112,3.713,wood,-q*.702)
   for j in 15:
    var z=-.882-j*.253
    mesh.tube(at(x,15.498,z),at(x+q*.836,14.797,z),.059,Color("9b5140"),1,7)
   mesh.tube(at(x+q*.835,14.751,-.849),at(x+q*.835,14.751,-4.513),.059,IRON)
  mesh.tube(at(x,15.522,-.857),at(x,15.522,-4.529),.074,tile,1,9)

func install(scene):
 d=scene
 peach=d.material("c87c68",.942)
 seam=d.material("854e43",.958)
 stone=d.material("b4a58c",.926)
 sand=d.material("c7baa4",.935)
 ivory=d.material("ede6de",.827)
 wine=d.material("452327",.763)
 black=d.material("2b2626",.674,.271)
 brass=d.material("ae8a56",.551,.334)
 zinc=d.material("827d79",.592,.322)
 wood=d.material("7e483a",.85)
 box(span*.5,6.86,.064,span,5.032,.04,seam)
 shop()
 upper()
 tiled_pitch()
 for x in [.158,span-.161]:
  mesh.tube(at(x,ground(x)-.187,.354),at(x,12.794,.354),.082,IRON,1,12)
  for j in 5:box(x,6.012+j*1.574,.298,.188,.041,.296,black)
 mesh.tube(at(-.031,12.825,.488),at(span+.031,12.825,.488),.088,IRON,1,12)
 box(.711,8.929,.248,.195,.621,.129,black)
 d.wall_lamp(at(.711,8.929,.142),axis,normal,yaw)
 mesh.tube(at(.711,8.706,.344),at(.711,9.034,.857),.021,IRON,1,7)
 for j in 3:
  var r=.106-.025*j
  mesh.ring(at(.711,9.035-r,.456+j*.135),axis,r,.013,IRON,1,19)
 mesh.tube(at(.711,8.571,.865),at(.711,8.484,.865),.033,IRON,1,7)
 var node=MeshInstance3D.new()
 node.name="Wekslarska9"
 node.mesh=mesh.bake()["shell"]
 node.visibility_range_end=91.
 d.add_child(node)
 if d.measuring:print("TW_W9 ",JSON.stringify([apertures,signs]))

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
 for offset in [1.029,1.417,1.826]:
  routes.append([EAST+street*offset,WEST+street*offset,123])
 for offset in [-.282,0.,.282]:
  var p=EAST+along*(ENTRY+offset)
  routes.append([p+street*.613,p+street*1.826,17])
 for route in routes:
  var track=[]
  for j in route[2]:
   var pos=route[0].lerp(route[1],float(j)/(route[2]-1))
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(pos+Vector3.UP*7.451,pos+Vector3.UP*2.7,1))
   if not hit:return false
   q.transform=Transform3D(Basis.IDENTITY,hit.position+Vector3.UP*.931)
   if not space.intersect_shape(q,1).is_empty():
    print("W9 obstruction ",pos)
    return false
   track.append(hit.position.y)
  tracks.append(track)
 print("TW_W9_FOOT ",JSON.stringify(tracks))
 return true
