extends "res://v660/schody.gd"

# New wing of WSD. The original surveyed shell has the paired gables,
# round staircases and conical roofs. Retain the surveyed roof contours.
# Geometry of the verge boards comes from Survey backdrop -1 4.
const WSD_PLASTER=Color("f1e7d0")
const REVEAL=Color("baae98")
const EGGSHELL=Color("ebeae4")
const SEAMS=Color("3f4446")
const WOODWORK=Color("493832")
const SILLS=Color("6b6460")
const PAIRS=[
 [22,23,[3.19,16.334],[6.71,9.844],[10.19,16.304],10.204,10.054],
 [26,28,[3.34,16.304],[6.69,9.924],[10.13,16.384],10.094,9.984],
 [31,34,[3.21,16.234],[6.65,9.864],[10.18,16.294],10.214,10.004],
 [37,38,[3.36,16.304],[6.7,9.934],[],9.974,9.934],
 [84,85,[3.28,16.284],[6.75,9.924],[10.23,16.274],9.944,10.004],
 [112,114,[3.35,16.264],[6.71,9.944],[10.27,16.274],9.954,10.104],
 [135,136,[3.37,16.294],[6.75,9.804],[10.23,16.304],9.984,9.984]
]
var ring=[]
var counts=[]
var planes=0
var lights=0
var headroom=100.
var curved=0

func segment(i,j):
 planes+=1
 var a=ring[i]
 var b=ring[j]
 plane(Vector2(a[0],a[1]),Vector2(b[0],b[1]))

func seminary_build(city,row):
 d=city
 ring=row[1]
 rng.seed=221182593
 m.group="WSD_Garden_DDB9"
 grades[m.group]=-9.58
 for spec in PAIRS:
  segment(spec[0],spec[1])
  var valley=spec[3][0]
  gable(0.,L if spec[4].is_empty() else valley,spec[5],spec[2][0],spec[2][1],spec[3][1])
  if not spec[4].is_empty():gable(valley,L,spec[3][1],spec[4][0],spec[4][1],spec[6])
 # Remaining intervals are recessed and have narrower, paired joinery.
 for spec in [[17,18,2],[18,19,4],[19,20,4],[24,25,3],[29,30,3],[35,36,3],[40,41,2],[64,65,2],[65,66,1],[82,83,1],[86,87,1],[110,111,2],[115,116,2],[133,134,1],[137,138,3]]:
  segment(spec[0],spec[1])
  var top=6.916 if spec[0]==40 else 9.318
  var foot=bottom(L*.5)
  box(L*.5,(top+foot)*.5,.052,L,top-foot,.097,WSD_PLASTER)
  box(L*.5,top-.073,.116,L,.131,.253,SEAMS)
  for j in spec[2]:
   var x=L*(j+.5)/spec[2]
   for floor_no in (4 if top<7. else 5):
    var level=-3.479+floor_no*2.914
    headroom=minf(headroom,top-.139-(level+.847))
    seminary_sash(x,level,1.614,1.523)
   if spec[0]==17 and not j:
    entry(x)
   elif bottom(x)<-7.35:seminary_sash(x,-6.544,1.515,1.348)
 garden_stair()
 print("TW660 WSD returns ",JSON.stringify([curved,headroom]))
 # Round openings beneath the cone caps, facing the garden.
 for index in [0,73,99,126]:
  var a=ring[index]
  f=Transform3D(Basis(Vector3.UP,-PI/2.),Vector3(a[0],0.,a[1]))
  dot(0.,9.838,.023,.517,REVEAL,.165)
  dot(0.,9.838,.138,.428,WOODWORK,.079)
  dot(0.,9.838,.197,.366,SEAMS,.069)
  box(0.,9.838,.253,.835,.087,.07,EGGSHELL)
 install_fronts()
 print("TW660 WSD ",JSON.stringify([counts,lights,planes]))
 return planes

# North-west rotunda. Survey edges 42..63 constrain every pane to its
# own chord. Four rows face the garden, with asymmetric upper glazing.
func garden_stair():
 garden_portico()
 for i in range(42,63):
  var a=ring[i]
  var b=ring[i+1]
  plane(Vector2(a[0],a[1]),Vector2(b[0],b[1]))
  var lower=bottom(.5*L)
  box(.5*L,16.386,.067,L+.047,.192,.299,SEAMS)
  var foot=-7.89 if i>=48 and i<62 else lower
  box(.5*L,(16.445+foot)*.5,.027,L+.012,16.445-foot,.071,EGGSHELL)
  if i>=48 and i<62:
   box(.5*L,-7.814,.048,L+.026,.152,.151,EGGSHELL)
   box(.5*L,-7.878,.093,L+.034,.024,.094,SILLS,2)
  else:
   box(.5*L,-10.511,.062,L+.012,.644,.081,Color("884f40"))
  if i in [48,49,50,51,53,54,55,56,58,59,60,61]:
   for k in 4:curve_pane(k*3.377-5.415,1.592)
  if i>=57 and i<=61:curve_pane(13.438,1.724)
  if i in [59,60,61]:curve_pane(11.637,1.709)
  if i==61:curve_pane(9.815,1.794)

# Only complete vertical triangles between consecutive surveyed chords may
# be replaced. A shared vertex on the roof is never enough to select it.
func open_chords():
 var tile=d.get_parent().get_node("City/Survey backdrop -1 4")
 var ids={}
 for j in range(48,63):
  ids[Vector2i(roundi(ring[j][0]*100.),roundi(ring[j][1]*100.))]=j
 var mesh=ArrayMesh.new()
 var cuts={}
 var sheet_slot=-1
 for slot in tile.mesh.get_surface_count():
  var arrays=tile.mesh.surface_get_arrays(slot)
  var verts=arrays[Mesh.ARRAY_VERTEX]
  var indices=arrays[Mesh.ARRAY_INDEX]
  if indices==null or indices.is_empty():indices=PackedInt32Array(range(verts.size()))
  var keep=PackedInt32Array()
  for j in range(0,indices.size(),3):
   var lo=100
   var hi=-1
   var low=INF
   var high=-INF
   for k in 3:
    var p=tile.global_transform*verts[indices[j+k]]
    var chord=ids.get(Vector2i(roundi(p.x*100.),roundi(p.z*100.)),-1)
    if chord<0:
     lo=-1
     break
    lo=mini(chord,lo)
    hi=maxi(chord,hi)
    low=minf(low,p.y)
    high=maxf(high,p.y)
   if lo>=48 and hi==lo+1 and absf(low+11.296)<.01 and absf(high-16.445)<.064:
    cuts[lo]=cuts.get(lo,0)+1
   else:
    for k in 3:keep.append(indices[j+k])
  arrays[Mesh.ARRAY_INDEX]=keep
  # Survey backdrop -1 4 also contains other buildings. Check every
  # transformed roof vertex before separating this face group from the
  # seasonal material replacements applied to the distant city.
  if tile.mesh.surface_get_material(slot).resource_name=="far roof1" and keep.size()==453*3:
   var area=AABB(Vector3(-82.,7.,-382.),Vector3(28.,15.1,102.))
   var inside=true
   for vertex_id in keep:
    if not area.has_point(tile.global_transform*verts[vertex_id]):
     inside=false
     break
   if inside:
    sheet_slot=slot
    arrays[Mesh.ARRAY_INDEX]=PackedInt32Array([0,0,0])
  mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
  mesh.surface_set_material(slot,tile.mesh.surface_get_material(slot))
  mesh.surface_set_name(slot,tile.mesh.surface_get_name(slot))
 if cuts.size()!=14 or not cuts.values().all(func(n):return n==2):
  push_error("Unexpected WSD survey "+str(cuts))
  return
 if sheet_slot>=0:
  var zinc=ShaderMaterial.new()
  zinc.resource_name="WSD standing seam"
  zinc.shader=preload("res://v660/wsd_roof.gdshader")
  zinc.set_shader_parameter("powder",d.a.detail.fields.powder)
  d.roof_materials.append(zinc)
  var panels=ArrayMesh.new()
  panels.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,tile.mesh.surface_get_arrays(sheet_slot))
  panels.surface_set_material(0,zinc)
  var cover=MeshInstance3D.new()
  cover.name="WSD_StandingSeam"
  cover.mesh=panels
  d.add_child(cover)
  cover.global_transform=tile.global_transform
 else:push_error("Unexpected WSD roof bounds")
 tile.mesh=mesh
 print("TW660 garden cuts ",JSON.stringify(cuts))

func garden_solid(label,x,y,z,w,h,depth):
 var body=d.barrier(pt(x,y,z),Vector3(w,h,depth))
 body.basis=f.basis
 body.name="WSD_"+label

func garden_portico():
 open_chords()
 var a=Vector2(ring[48][0],ring[48][1])
 var b=Vector2(ring[62][0],ring[62][1])
 plane(a,b)
 var x=.5*L
 var entry_x=x+.282
 var base=-INF
 var terrain=preload("res://v660/promenade.gd")
 for j in 17:
  for z in [.72,.88,1.03]:
   var sample=pt(entry_x+(j-8)*.232,0.,z)
   base=maxf(base,terrain.floor_sample(d,sample)+.136+.093)
 var top=-7.89
 var sill=base-.12
 var h=top-sill+1.
 box(x,top-.5*h,-.098,L+.044,h,.196,Color("d4c9b3"))
 box(x,top-.085,.011,L,.17,.025,Color("afa690"))
 box(x,top-.014,.042,L,.028,.08,REVEAL)
 garden_solid("Return",x,top-.5*h,-.098,L+.044,h,.196)
 box(x,sill-.153,.019,L,.983,.049,Color("874b3d"))
 box(x,sill+.352,.043,L,.035,.126,SILLS,2)
 for row in 6:
  var y=sill+.313-.078*row
  box(x,y,.045,L,.009,.006,Color("b79b84"))
  for j in 28:
   var u=.14+.279*j+.139*(row%2)
   box(u,y-.039,.045,.009,.072,.006,Color("ac8a74"))
 # Lower glazing and door are inside the shadow of the slab. The brick
 # plinth continues around the piers, with a folded cap above the masonry.
 box(entry_x,base+1.316,.056,3.456,2.632,.124,WOODWORK)
 for side in S:
  for j in 2:
   var cx=entry_x+side*(.427+j*.829)
   d.box(pt(cx,base+1.217,.129),Vector3(.746,1.973,.038),d.panes[0],f.basis.get_euler().y)
   d.box(pt(cx,base+2.406,.129),Vector3(.746,.287,.038),d.panes[0],f.basis.get_euler().y)
   box(cx,base+.118,.142,.763,.147,.061,SILLS,2)
  box(entry_x+side*.131,base+1.088,.218,.048,.501,.074,EGGSHELL,2)
  box(entry_x+side*1.773,base+1.333,.102,.107,2.666,.216,EGGSHELL)
 box(entry_x,base+2.669,.133,3.677,.103,.293,EGGSHELL)
 garden_solid("Door",entry_x,base+1.316,.074,3.456,2.632,.148)
 for n in 2:
  var depth=.72+n*.31
  var y=base-.136*n
  box(entry_x,y-.276,.5*depth,3.711,.552,depth,ROCK)
  garden_solid("Tread"+str(n),entry_x,y-.276,.5*depth,3.711,.552,depth)
 # Triangulate the exact curved soffit against the straight inner chord.
 var center=pt(x,top,0.)
 var faces=PackedVector3Array()
 for i in range(48,62):
  var p=Vector3(ring[i][0],top,ring[i][1])
  var q=Vector3(ring[i+1][0],top,ring[i+1][1])
  m.layer(1).quad(center,p,q,center,Vector3.DOWN,EGGSHELL)
  faces.append_array(PackedVector3Array([center,p,q]))
 var slab=StaticBody3D.new()
 slab.name="WSD_Soffit"
 var col=CollisionShape3D.new()
 col.shape=ConcavePolygonShape3D.new()
 col.shape.set_faces(faces)
 col.shape.backface_collision=true
 slab.add_child(col)
 d.add_child(slab)
 for i in [47,52,57,62]:
  plane(Vector2(ring[i][0],ring[i][1]),Vector2(ring[i+1][0],ring[i+1][1]))
  var low=bottom(.5*L)
  var mid=(low+top)*.5
  box(.5*L,mid,-.041,.371,top-low,.418,EGGSHELL)
  box(.5*L,low+.314,-.041,.414,.628,.456,Color("874b3d"))
  box(.5*L,low+.642,-.041,.429,.043,.461,SILLS,2)
  garden_solid("Pier"+str(i),.5*L,mid,-.041,.371,top-low,.418)
 print("TW660 garden datum ",base)

func curve_pane(y,h):
 var x=L*.5
 box(x,y,.111,L+.031,h+.15,.132,WOODWORK)
 d.box(pt(x,y,.185),Vector3(L-.067,h,.036),d.panes[0],f.basis.get_euler().y)
 box(x,y-h*.5-.064,.163,L+.042,.083,.237,SILLS)
 curved+=1

func bottom(x):
 var site=pt(x,0.,.419)
 return d.height(site.x,site.z)-.23

func seminary_sash(x,y,w,h):
 box(x,y,.147,w+.159,h+.171,.097,REVEAL)
 box(x,y,.196,w,h,.107,WOODWORK)
 d.box(pt(x,y,.257),Vector3(w-.132,h-.109,.03),d.panes[int(rng.randf()<.087)],f.basis.get_euler().y)
 box(x,y,.298,.058,h,.067,WOODWORK)
 box(x,y-h*.5-.037,.252,w+.194,.085,.313,SILLS,2)
 lights+=1

func entry(x):
 var base=bottom(x)+.339
 box(x,base+1.236,.195,2.127,2.486,.162,WOODWORK)
 for s in S:
  d.box(pt(x+.491*s,base+1.433,.309),Vector3(.854,1.886,.055),d.panes[0],f.basis.get_euler().y)
  box(x+s*.152,base+1.127,.406,.055,.533,.085,SEAMS,2)
 box(x,base-.193,.478,2.336,.386,.878,ROCK)
 d.barrier(pt(x,base-.193,.478),Vector3(2.336,.386,.878)).basis=f.basis
 box(x,base+2.608,.572,2.852,.177,1.132,EGGSHELL)

func gable(a,b,left,peak,high,right):
 var w=b-a
 var center=(a+b)*.5
 var foot=bottom(center)
 var edge=minf(left,right)-.065
 box(center,(foot+edge)*.5,.052,w-.038,edge-foot,.099,WSD_PLASTER)
 box(center,foot+.338,.129,w-.006,.727,.133,REVEAL)
 for side in S:
  var end=a if side<0. else b
  var eave=left if side<0. else right
  var dx=peak-end
  var dy=high-eave
  var slope_length=sqrt(dx*dx+dy*dy)
  # Half gables meet at the existing, slightly asymmetric apex.
  var p=pt(end,edge,.109)
  var q=pt(peak,edge,.109)
  var r=pt(peak,high-.087,.109)
  var t=pt(end,eave-.066,.109)
  m.layer(1).quad(p,q,r,t,f.basis.z,WSD_PLASTER)
  var angle=atan2(dy,dx)
  box((peak+end)*.5,(high+eave)*.5-.206,.237,slope_length,.373,.343,EGGSHELL,1,angle)
  box((peak+end)*.5,(high+eave)*.5,.283,slope_length+.072,.101,.406,SEAMS,2,angle)
  box(end-side*.113,(foot+eave)*.5,.187,.219,eave-foot,.314,EGGSHELL)
  var x=center+side*w*.213
  for floor_no in 5:seminary_sash(x,-3.479+floor_no*3.218,1.674,1.516)
  var base=bottom(x)
  var sill=maxf(-7.594,base+.575)
  var head=-5.264
  var mid=(sill+head)*.5
  box(x,mid,.137,2.131,head-sill,.067,SEAMS)
  for s in S:
   var edge_x=x+s*.993
   box(edge_x,mid,.196,.134,head-sill,.169,REVEAL)
   box(x+s*.441,mid,.197,.788,head-sill-.172,.051,WOODWORK)
   d.box(pt(x+s*.441,mid,.243),Vector3(.699,head-sill-.276,.028),d.panes[0],f.basis.get_euler().y)
  box(x,head,.209,2.187,.194,.232,REVEAL)
  box(x,mid,.254,.086,head-sill,.064,WOODWORK)
  box(x,sill-.067,.218,2.124,.142,.365,SILLS)
  var h=sill-.138-base
  box(x,base+h*.5,.146,2.126,h,.057,REVEAL)
  var tx=peak+side*.834
  var p1=pt(tx-side*.32,12.377,.146)
  var p2=pt(tx+side*.32,12.377,.146)
  var p3=pt(tx-side*.32,13.858,.146)
  m.layer(1).quad(p1,p2,p3+f.basis.x*side*.036,p3,f.basis.z,WOODWORK)
  box(tx,12.317,.198,.777,.083,.231,SILLS)
 counts.append([snappedf(peak,.01),snappedf(high,.001)])

