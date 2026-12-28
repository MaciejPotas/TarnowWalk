extends "res://v660/east.gd"
# OSM lots and local grade from market_build60.py. Photographic reference
# Kamienica przy Rynku 2 w Tarnowie - 1, Panorama z wieży ratuszowej - 3,
# Kamienica Rynek 7 w Tarnowie, and the 2025 survey photo of the closed nr 6.
const WEST=[
 [194.623,7.246411,-84.381,14.168232,1.8399826,"DD51",14.5,2],
 [197.625,6.930889,-73.907,10.895718,1.849928,"D7D2",16.,3],
 [202.657,6.547923,-55.,19.565165,1.8309114,"D887",14.41,4],
 [206.206,6.129702,-41.726,13.74025,1.8320504,"DD20",10.06,5],
 [226.034,5.61858,-35.391,14.277653,-2.8591657,"osm-213811939",7.488,6],
 [235.752,5.577891,-39.464,10.537023,-2.7447137,"DC2E",9.873,7]]
const BLUE=Color("213464")
const LIMESTONE=Color("c7b39b")

func west(district,world):
 d=district
 rng.seed=227660
 for row in WEST:
  f=Transform3D(Basis(Vector3.UP,row[4]),Vector3(row[0],row[1],row[2]))
  address=row[7]
  L=row[3]
  h=row[6]
  m.group="Rynek_%02d"%address
  var base=world.get_node("Rynek/Rynek %02d"%address)
  if address in [2,3,6,7]:clear_obsolete(base)
  match address:
   2:florian()
   3:gallery_gables()
   4:passage_house(base)
   5:corner()
   6:ruin()
   7:tourism()
 m.group="Rynek_05"
 wing(Vector2(208.188,-39.699),Vector2(204.949,-38.623),6.1297,false)
 wing(Vector2(208.188,-39.699),Vector2(207.352,-42.034),6.1297,false)
 m.group="Rynek_06"
 wing(Vector2(212.322,-31.412),Vector2(215.714,-17.866),5.61858,true)
 passage()
 var meshes=m.bake()
 for group in meshes:
  var item=MeshInstance3D.new()
  item.name=group
  item.mesh=meshes[group]
  d.add_child(item)

func florian():
 box(L*.5,7.001,.041,L,15.013,.217,Color("d9d5ce"))
 box(L*.5,2.104,.198,L,5.332,.184,Color("decca9"))
 d.barrier(pt(L*.5,1.876,.111),Vector3(L,4.659,.315)).basis=f.basis
 for j in 9:
  var y=.705+.443*j
  box(L*.5,y,.283,L,.031,.048,LIMESTONE)
  for i in 12:
   var x=L*(i+.281+.455*(j%2))/12.
   box(x,y+.213,.279,.026,.419,.063,LIMESTONE)
 for y in [4.813,8.898,13.155,14.395]:step_band(L*.5,y,.237,L,IVORY)
 for k in 5:
  var x=L*[.129,.305,.485,.692,.871][k]
  for y in [6.835,10.917]:
   sash(x,y,1.219,2.287,STOUT,2,false,.242)
   box(x,y+.522,.367,1.195,.078,.073,DARK_OAK)
   for s in S:box(x+s*.276,y+.838,.364,.038,.484,.063,STOUT)
  box(x,13.657,.173,.776,.461,.108,ROCK)
  box(x,13.646,.236,.672,.366,.058,DARK)
  box(x,13.654,.281,.036,.362,.024,IRON)
 for i in 56:
  box((i+.5)*L/56.,14.081,.37,.137,.145,.164,LIME)
 for i in 3:
  var x=L*(.122+.141*i)
  display(x,.319,1.442,2.389,.726)
  dot(x,1.961,.607,.524,Color("413835"),.042)
  arc(x,1.959,.634,.482,.48,.019,GILD,0.,TAU)
  plaque(x,1.965,.647,"WARKA",.155,IVORY)
 awning(L*.242,3.719,L*.441,2.356,Color("a5907a"),.911)
 door(L*.756,.053,.29,1.761,3.033,STOUT)
 box(L*.756,2.116,.619,1.243,1.499,.041,Color("35302c"))
 dot(L*.756,2.05,.651,.414,DARK_OAK)
 plaque(L*.756,2.079,.685,"WARKA",.162,LIME)
 signboard(L*.574,4.098,.486,3.17,"P I W I A R N I A",.304,STOUT,LIME)
 signboard(L-.757,4.428,.362,.87,"RYNEK",.121,BLUE,IVORY)
 signboard(L-.757,3.739,.367,.387,"2",.143,IVORY,DARK)
 for j in 3:
  var x=L*(.111+j*.192)
  beam(Vector3(x,.0,1.738),Vector3(x,.739,1.738),.048,IRON)
  beam(Vector3(x,.722,1.738),Vector3(x,.786,1.738),.456,WOOD,1,16)
  for s in S:
   var u=x+s*.67
   box(u,.459,1.739,.427,.068,.451,STOUT)
   box(u+.181*s,.673,1.739,.054,.473,.44,STOUT)
   for k in S:
    for l in S:box(u+.177*k,.193,1.739+.181*l,.038,.474,.033,IRON)
  d.barrier(pt(x,.356,1.738),Vector3(1.742,.784,.433)).basis=f.basis
 # Carved relief on a corbel between the third and fourth first-floor axes.
 var c=L*.591
 var color=Color("bcad96")
 profile(c,5.692,.342,[[0.,.132],[.242,.408],[.321,.437],[.391,.339]],color)
 for s in S:
  var toe=Vector3(c+s*.118,6.082,.487)
  beam(toe,Vector3(c+s*.094,6.767,.427),.082,LIME)
  beam(toe,toe+Vector3(.0,.017,.127),.092,color)
 profile(c,6.543,.413,[[.0,.319],[.266,.237],[.509,.185],[.833,.251],[.951,.163],[.981,.079]],LIME)
 profile(c,7.438,.427,[[0.,.082],[.132,.158],[.307,.144],[.398,.084]],color)
 profile(c,7.711,.427,[[.0,.198],[.055,.231],[.173,.128],[.201,.018]],ROCK)
 beam(Vector3(c-.537,6.026,.513),Vector3(c-.348,8.145,.362),.028,ROCK)
 for s in S:
  var elbow=Vector3(c+s*.293,6.988,.573)
  beam(Vector3(c+s*.191,7.358,.416),elbow,.092,LIME)
  beam(elbow,Vector3(c+s*.417,7.182,.638),.067,color)
  beam(Vector3(c+s*.226,6.51,.539),Vector3(c+s*.142,7.292,.453),.026,ROCK)
 rainwater(L-.069)

func gallery_gables():
 for y in [5.071,9.748,14.299]:step_band(L*.5,y,.097,L,LIME)
 for i in 3:
  var x=L*(.161+.335*i)
  box(x,15.137,.062,.859,.458,.139,STOUT)
  for y in [6.132,10.921]:
   box(x,y,.124,1.887,.113,.291,ROCK)
  # The three dormers sit on the original tiled roof.
  box(x,16.817,-.768,2.294,1.763,2.084,IVORY)
  for s in S:
   m.box(pt(x+s*.612,17.989,-.792),Vector3(1.532,.096,2.321),TERRA,1,0.,f.basis*Basis(Vector3.BACK,-s*.59))
  sash(x,16.757,1.081,1.245,DARK_OAK,2,false,.347)
  arc(x,17.281,.494,.682,.397,.079,LIMESTONE)
  for s in S:
   beam(Vector3(x+1.244*s,17.574,.276),Vector3(x,18.384,.267),.112,TERRA)
 for i in 2:
  var x=L*[.263,.72][i]
  var radius=[1.937,2.214][i]
  for s in S:
   var u=x+s*(radius+.161)
   box(u,.939,.048,.355,2.82,.474,LIMESTONE)
   box(u,2.267,.088,.412,.153,.568,LIME)
   box(u,.229,.077,.467,.623,.529,ROCK)
  for j in 28:
   var a=PI*j/28.
   var b=PI*(j+1)/28.
   var aa=Vector3(x+radius*cos(a),2.251+2.015*sin(a),.156)
   var bb=Vector3(x+radius*cos(b),2.251+2.015*sin(b),.156)
   m.layer(1).quad(f*aa,f*bb,pt(bb.x,4.489,.156),pt(aa.x,4.489,.156),f.basis.z,Color("d1c59d"))
   beam(aa,bb,.071,LIME)
  for s in S:
   box(x+s*1.508,1.312,-2.841,.134,2.762,.436,ROCK)
   box(x+s*1.496,.254,-2.775,.284,.493,.472,LIMESTONE)
  arc(x,2.535,-2.686,1.514,1.103,.091,LIMESTONE)
  for s in S:
   box(x+.936*s,1.348,-2.775,.577,1.044,.089,DARK_OAK)
   box(x+.936*s,1.344,-2.718,.489,.937,.039,LIME)
   relief(x+.936*s,1.389,-2.671,.185,BRICK)
  box(x,2.511,-2.629,3.126,.107,.163,STOUT)
 standing_lamp(L*.624,3.866)
 signboard(L*.481,1.976,.385,.348,"3",.136,LIME,STOUT)
 rainwater(.067)

# CityGML ID-1263-289CB8DD-D887-049C-E053-CC2BA8C00B14.
# Grade 221.76, eave falls from 236.17 (south) to 236.07 (north).
# The tiled GML slopes already intersect at this height. Only rescale
# the added upper courses, preserving the original ground-floor passage.
func passage_house(original):
 var remap=f.affine_inverse()*original.global_transform
 var local=remap.affine_inverse()
 var mesh=ArrayMesh.new()
 var moved=0
 var high=-INF
 for i in original.mesh.get_surface_count():
  var rows=original.mesh.surface_get_arrays(i)
  var mat=original.mesh.surface_get_material(i)
  var surface=mat.resource_name if mat else ""
  var verts=rows[Mesh.ARRAY_VERTEX]
  if surface=="tile60":
   # The original builder filled the whole plan at h-.055. Lower this
   # single artificial layer below the surveyed eaves, leaving all slopes.
   var retired=0
   for j in verts.size():
    var p=remap*verts[j]
    if absf(p.y-15.945)<.0025:
     p.y=13.534
     verts[j]=local*p
     retired+=1
   print("TW_D887 infill_vertices=",retired)
  elif not surface in ["slate60","roof"]:
   for j in verts.size():
    var p=remap*verts[j]
    if p.x<-.23 or p.x>L+.23 or p.z<-.96 or p.z>1.396 or p.y<4.35 or p.y>16.89:continue
    var eave=lerpf(14.41,14.31,clampf(p.x/L,0.,1.))
    p.y=4.35+(p.y-4.35)*(eave-4.35)/(16.-4.35)
    verts[j]=local*p
    high=maxf(high,p.y)
    moved+=1
  rows[Mesh.ARRAY_VERTEX]=verts
  mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,rows)
  mesh.surface_set_material(i,mat)
 original.mesh=mesh
 print("TW_D887 upper_vertices=",moved," max_height=",high)
 # Window rooms are a separate render layer with their own UV2 atlas.
 var windows=d.a.window_nodes[0].find_child("Rynek 04",true,false)
 if windows and windows.mesh:
  var tf=f.affine_inverse()*windows.global_transform
  var inv=tf.affine_inverse()
  var rooms=ArrayMesh.new()
  var changed=0
  for i in windows.mesh.get_surface_count():
   var rows=windows.mesh.surface_get_arrays(i)
   var verts=rows[Mesh.ARRAY_VERTEX]
   for j in verts.size():
    var p=tf*verts[j]
    if p.x<0. or p.x>L or absf(p.z)>1. or p.y<4.35:continue
    var eave=lerpf(14.41,14.31,clampf(p.x/L,0.,1.))
    p.y=4.35+(p.y-4.35)*(eave-4.35)/(16.-4.35)
    verts[j]=inv*p
    changed+=1
   rows[Mesh.ARRAY_VERTEX]=verts
   rooms.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,rows)
   if windows.mesh.surface_get_material(i):rooms.surface_set_material(i,windows.mesh.surface_get_material(i))
  windows.mesh=rooms
  print("TW_D887 room_vertices=",changed)
 gateway()
 for x in [L*.018,L*.385,L*.614,L*.982]:
  for j in 7:box(x-.168+.056*j,9.185,.169,.031,8.073,.143,LIME)
  step_band(x,13.508-.1*x/L,.188,.756,LIME)
 for k in 13:
  var x=L*(k+.5)/13.
  arc(x,13.716-.1*x/L,.26,.581,.217,.024,ROCK,PI,TAU)
  dot(x-.597,13.732-.1*x/L,.267,.119,ROCK)
 for x in [L*.102,L*.296,L*.694,L*.899]:
  grill(x,5.431,.382,1.871,.412)
 rainwater(L-.058)
 
func corner():
 cafe()
 
func ruin():
 # Recorded pre-fire openings and shuttered fronts retained in their order.
 var render=Color("a87f70")
 box(L*.5,3.54,.013,L,8.272,.183,render)
 for j in 17:
  var y=.274+.422*j
  box(L*.5,y,.101,L,.028,.049,Color("866352"))
  box(L*.5,y+.027,.096,L,.019,.043,render.lightened(.18))
 for j in 340:
  var x=rng.randf_range(.061,L-.062)
  var y=rng.randf_range(.075,7.339)
  if y>1.795 and minf(x,L-x)>1.713 and y<7.028 and j%5!=0:continue
  var c=[ROCK,ASH,LIMESTONE,Color("c89b83"),Color("897266")][j%5]
  var w=rng.randf_range(.033,.447)
  box(x,y,.132+j*.000019,w,.057+w*.34,.015,c,1,rng.randf_range(-.163,.169))
  if j%3==0:box(x+.061,y-.074,.142+j*.000011,w*.863,.074,.016,c.darkened(.16))
 for x in [L*.176,L*.428,L*.582,L*.825]:
  sash(x,5.822,1.161,1.891,STOUT)
  box(x,4.403,.147,1.482,.835,.154,LIME)
  box(x,4.404,.235,1.162,.579,.081,ROCK)
  box(x,4.401,.291,.912,.382,.063,LIMESTONE)
 step_band(L*.5,3.947,.195,L,ROCK)
 for i in 2:
  var x=L*[.182,.503][i]
  var w=[1.83,3.875][i]
  var y=[2.482,3.365][i]
  box(x,y*.5,.181,w,y,.143,Color("c3915e"))
  for k in 130:
   box(x+rng.randf_range(-w*.479,w*.479),rng.randf_range(.032,y-.035),.257+k*.00001,.021,rng.randf_range(.027,.113),.012,Color("b1875b").lightened(.229*(k%3)),1,rng.randf_range(-1.5,1.5))
  if i==1:
   for s in S:box(x+s*.693,1.347,.271,.016,2.669,.023,WOOD)
   box(x,2.675,.274,1.404,.021,.027,WOOD)
   box(x-.608,1.179,.313,.273,.086,.049,IRON)
   box(x,3.459,.146,w+.732,.266,.161,WOOD)
  else:
   signboard(x,2.808,.29,w,"G R I L L",.212,Color("723839"),LIME)
   plaque(x,3.125,.348,"K E B A B",.194,Color("75312a"))
   arc(x,3.029,.358,.482,.191,.033,LIME)
 door(L*.821,.035,.16,1.468,2.661,STOUT)
 signboard(L*.821,3.105,.384,1.666,"P A S J A",.174,Color("68454a"),LIME)
 arc(L*.821,3.296,.417,.541,.204,.039,LIME)
 plaque(L*.821,3.356,.469,"Cafe",.106,LIME)
 box(L*.715,.469,.246,.812,.878,.178,STOUT)
 signboard(L-.367,3.286,.202,.27,"6",.124,LIME,STOUT)
 # Corrugated rain protection around the masonry shell.
 box(L*.5,7.526,.094,L,.537,.184,Color("858b91"),2)
 for j in 117:box((j+.5)*L/117.,7.528,.21,.036,.529,.053,SLATE,2)
 box(L*.5,7.516,-6.812,L,.117,13.763,Color("88898a"),2)
 for i in 12:
  box((i+.5)*L/12.,7.601,-6.744,.078,.073,13.544,SLATE,2)
 for x in [.081,L-.198]:box(x,7.078,-6.614,.147,1.294,13.408,BRICK)
 box(L*.5,7.064,-13.251,L,1.243,.135,BRICK)
 standing_lamp(L*.611,3.502)
 rainwater(.061)

func tourism():
 var sand=Color("c7b397")
 box(L*.5,4.624,-.057,L,10.481,.249,sand)
 for i in 24:box((i+.5)*L/24.,.176,.083,L/24.-.024,.762,.11,ROCK)
 for x in [L*.149,L*.629,L*.839]:
  sash(x,1.789,1.106,1.718,STOUT,2,false)
  for s in S:
   for j in 6:
    var dx=-.478+j*.191
    beam(Vector3(x+dx-s*.064,.918,.321),Vector3(x+dx+s*.064,2.672,.321),.017,IRON,2)
  for k in S:box(x,1.791+k*.873,.333,1.217,.039,.037,IRON)
 var cx=L*.359
 door(cx,.02,.074,1.737,2.394,DARK_OAK,true)
 for s in S:
  for i in 8:
   box(cx+1.062*s,.081+.302*i,.237,.4,.282,.299,ROCK)
 for j in 9:
  var a=PI*(j+.5)/9.
  box(cx+1.093*cos(a),2.282+.981*sin(a),.258,.393,.388,.297,ROCK,1,a-PI*.5)
 signboard(cx,3.821,.368,1.972,"INFORMACJA  TURYSTYCZNA",.088,DARK,LIME)
 plaque(cx,3.712,.442,"TOURIST  INFORMATION",.077,LIME)
 box(L*.54,.898,.259,.907,1.183,.192,LIME)
 signboard(L*.523,3.131,.316,.25,"7",.108,LIME,DARK)
 for i in 4:
  var x=L*(.146+.216*i)
  sash(x,6.072,1.219,2.374,STOUT)
  step_band(x,7.939,.22,1.775,IVORY)
  grill(x,4.922,.431,1.666,.307)
  for j in 8:
   var y=4.78+.116*sin(j*4.)
   beam(Vector3(x-.726+.206*j,4.979,.462),Vector3(x-.726+.206*j,y,.462),.011,IRON)
   dot(x-.726+.206*j,y,.466,.065,[GILD,BRICK,PATINA,IVORY][(i+j)%4],.119)
  dot(x,9.027,.121,.199,STOUT,.135)
  arc(x,9.028,.208,.216,.216,.036,LIME,.0,TAU)
 for y in [8.681,9.644]:step_band(L*.5,y,.091,L,LIME)
 for i in 3:
  var x=L*(.255+i*.216)
  signboard(x,6.951,.211,.548,["B","H","i"][i],.239,BLUE,IVORY)
 signboard(L*.312,8.279,.236,2.493,"Informacja Turystyczna",.151,BLUE,IVORY)
 signboard(L*.635,8.279,.236,2.559,"Tourist Information",.163,BLUE,IVORY)
 signboard(L*.473,8.279,.237,.503,"i",.269,IVORY,BLUE)
 rainwater(L-.101)
 box(L*.5,9.849,.148,L,.169,.347,STOUT)
 # The surveyed hip spans 9.52–9.92 m here. Tile fields follow the original pitch.
 for j in 23:
  var depth=.275*j
  var y=9.868+.663*depth
  var axis=f.basis*Basis(Vector3.RIGHT,.623)
  m.box(pt(L*.5,y,-depth),Vector3(L,.077,.356),Color("914838").darkened((j%3)*.035),1,0.,axis)
 for j in 46:
  var x=L*(j+.5)/46.
  beam(Vector3(x,9.939,.001),Vector3(x,13.967,-6.061),.037,TERRA)
 for x in [.284,L-.388]:
  box(x,12.126,-3.487,.613,2.573,.773,BRICK)
  box(x,13.351,-3.487,.737,.127,.919,ROCK)


func walk_grade(x:float,z=0.):
 var p=f*Vector3(x,0.,z)
 var amount=clampf((p.x-96.)/78.,0.,1.)
 return lerpf(.014596393*p.x-.026496755*p.z,-.011364231*p.x-.022961532*p.z+7.30742,amount)+.035

func globe(x,y,z,reach,energy):
 var base=Vector3(x,y,z+reach)
 for s in S:beam(Vector3(x,y+s*.033,z),Vector3(x,y+s*.033,z+reach),.023,IRON,2)
 beam(base+Vector3.DOWN*.081,base+Vector3.UP*.243,.041,IRON,2)
 beam(base+Vector3.UP*.104,base+Vector3.UP*.198,.094,STOUT)
 beam(Vector3(x,y-.188,z),Vector3(x,y+.131,z),.053,IRON)
 var ball=SphereMesh.new()
 ball.radius=.141
 ball.height=.288
 ball.material=d.lit
 ball.rings=8
 ball.radial_segments=14
 var holder=MeshInstance3D.new()
 holder.mesh=ball
 holder.position=f*(base+Vector3.UP*.327)
 holder.visibility_range_end=56.
 d.add_child(holder)
 var light=OmniLight3D.new()
 light.position=f*(base+Vector3.UP*.298)
 light.light_color=Color("ffdaa2")
 light.light_energy=energy
 light.omni_range=4.376
 light.distance_fade_enabled=true
 light.distance_fade_begin=22.
 light.distance_fade_length=11.
 d.add_child(light)


# Reference F31. The exterior gallery has an open raised arcade, a separate
# cross-gallery and climbing plants. Align to the route62 measured axis.
func passage():
 m.group="Tertila_E1CB"
 f=Transform3D(Basis(Vector3.UP,atan2(7.25,35.091)),Vector3(150.695,0.,-52.873))
 L=Vector2(35.091,7.25).length()
 var bay=[4.4,3.7,3.3,3.8,3.65,4.2,3.8,4.35,4.]
 var pier=[0.,0.,0.,.73,.63,.69,.60,.76,.71]
 var rise=[0.,0.,0.,.82,.93,1.10,.96,1.20,1.03]
 var ratio=[0.,0.,0.,.75,.79,.81,.80,.83,.78]
 var sand=Color("dfc384")
 var x=0.
 for j in 9:
  var pitch=L*bay[j]/35.2
  var u=x+pitch*.5
  var y=walk_grade(u)
  if j>=3:
   var spring=3.56-rise[j]
   var r=pitch*ratio[j]*.5
   box(x,y+spring*.5-.037,-2.248,pier[j]+.022,spring-.193,.922,sand)
   box(x,y+.142,-2.248,pier[j]+.178,.362,1.047,ROCK)
   for k in 3:
    box(x,y+spring-.13+k*.061,-2.243,pier[j]+.135+.049*k,.059,1.063+k*.028,LIME)
   box(u,y+3.702,-2.021,pitch,.412,.101,sand)
   for side in S:
    var offset=(pitch*.5-r)*.5
    box(u+side*(r+offset),y+spring+.407,-2.004,2.*offset+.007,.875,.144,sand)
   for k in 22:
    var a=PI*k/22.
    var b=PI*(k+1)/22.
    var mid=Vector3(u,y+spring,-1.944)
    var aa=Vector3(r*cos(a),rise[j]*sin(a),0.)
    var bb=Vector3(r*cos(b),rise[j]*sin(b),0.)
    m.layer(1).quad(f*(mid+aa),f*(mid+bb),f*(mid+Vector3(bb.x,3.889-spring,0.)),f*(mid+Vector3(aa.x,3.889-spring,0.)),f.basis.z,sand)
    var a2=Vector3((r+.204)*cos(a),(rise[j]+.211)*sin(a),.018)
    var b2=Vector3((r+.204)*cos(b),(rise[j]+.211)*sin(b),.018)
    m.layer(1).quad(f*(mid+aa),f*(mid+bb),f*(mid+b2),f*(mid+a2),f.basis.z,IVORY.darkened(.021*(k%3)))
    beam(mid+aa,mid+a2,.009,LIMESTONE,1,5)
   globe(x,y+3.989,-2.107,.822,1.362)
   trellis(x,y,-1.651,1.)

  else:
   if j==1:globe(x,y+3.887,-2.144,.715,1.1)
  box(u,y+4.246,-2.069,pitch,.682,.217,LIME)
  box(u,y+7.928,-2.043,pitch,1.052,.228,LIME)
  for offset in [-1.0,1.0]:box(u+offset*pitch*.441,y+6.17,-2.044,pitch*.122,3.236,.195,LIME)
  gallery_window(u,y+4.454,-1.927,pitch*.732,3.154,7,5)
  box(u,y+4.396,-1.994,pitch,.124,.33,ROCK)
  box(u,y+4.479,-1.89,pitch,.048,.193,IRON)
  x+=pitch
 var south=[2.7,3.6,3.6,3.4,4.5,4.3,3.65,3.8,4.]
 x=0.
 for j in 9:
  var pitch=L*south[j]/33.55
  var u=x+pitch*.5
  var y=walk_grade(u)
  if j in [2,4,7]:trellis(x,y,2.489,-1.)
  if j in [1,3,4,5,7,8]:
   var w=pitch*.544
   box(u,y+.529,2.708,w,.422,.241,STOUT)
   for k in 2:
    box(u,y+.697+k*.419,2.653,w,.051,.172,ROCK)
    for l in 7:
     var h0=.082+rng.randf_range(.017,.218)
     var xx=u+w*((l+.5)/7.-.5)
     var c=[DARK_OAK,LIMESTONE,ASH,BRICK,SLATE,GILD][rng.randi()%6]
     profile(xx,y+.738+k*.419,2.642,[[.0,.07],[h0*.584,.094],[h0*.908,.036],[h0,.035]],c)
   d.box(pt(u,y+1.619,2.749),Vector3(w*.853,.022,.041),d.lit,f.basis.get_euler().y)
  x+=pitch
 var head=L-2.67
 var hh=walk_grade(head)
 # Cross-gallery spring and soffit. The original glass and transoms remain.
 for j in 24:
  var a=PI*j/24.
  var b=PI*(j+1)/24.
  var aa=Vector3(head-.023,hh+2.492+.869*sin(a),2.287*cos(a))
  var bb=Vector3(head-.023,hh+2.492+.869*sin(b),2.287*cos(b))
  var top=hh+3.764
  m.layer(1).quad(f*aa,f*bb,pt(aa.x,top,bb.z),pt(aa.x,top,aa.z),-f.basis.x,sand)
  beam(aa,bb,.105,IVORY.darkened(.023*(j%3)),1,9)
  var inset=Vector3.RIGHT*2.761
  m.layer(1).quad(f*aa,f*bb,f*(bb+inset),f*(aa+inset),-f.basis.y,LIME)
 for s in S:
  box(head+.092,hh+1.147,s*2.445,.488,2.636,.429,sand)
  box(head+.069,hh+2.426,s*2.427,.587,.143,.619,LIME)
  box(head+.078,hh+.171,s*2.432,.568,.456,.571,ROCK)
  box(head-.168,hh+5.661,s*2.536,.186,3.852,.343,IVORY)
 box(head-.063,hh+7.682,0.,.358,.162,5.437,IVORY)
 for k in 2:
  box(head-.081,hh+3.914+k*3.526,0.,.142,.083,5.231,STOUT)
 vault()
 
func gallery_window(x,y,z,w,tall,nx,ny):
 var crown=.52
 var up=tall-crown
 box(x,y+up*.5,z,w,up,.083,SLATE)
 for i in nx:
  var u=x+w*((i+.5)/nx-.5)
  var c=Color("43505b").lightened(rng.randf_range(.0,.148))
  if rng.randf()<.076:c=Color("937e67")
  box(u,y+up*.5,z+.053,w/nx-.031,up,.048,c)
  var peak=crown*sqrt(maxf(.0,1.-pow(2.*(u-x)/w,2.)))
  box(u,y+up+peak*.412,z+.041,w/nx,peak*.873,.061,c)
 for i in nx+1:
  var dx=w*(float(i)/nx-.5)
  var l=up+crown*sqrt(maxf(.0,1.-pow(2.*dx/w,2.)))
  box(x+dx,y+l*.5,z+.094,.041,l,.081,IRON)
 for i in ny+1:box(x,y+up*i/ny,z+.106,w,.046,.069,IRON)
 arc(x,y+up,z+.124,w*.5,crown,.054,IRON)
 arc(x,y+up,z+.029,w*.5+.092,crown+.116,.081,IVORY)
 for i in 12:
  var a=PI*i/12.
  var b=PI*(i+1)/12.
  var a0=Vector3(w*.5*cos(a),crown*sin(a),.096)
  var b0=Vector3(w*.5*cos(b),crown*sin(b),.096)
  var base=Vector3(x,y+up,z)
  var aa=base+a0
  var bb=base+b0
  m.layer(1).quad(f*aa,f*bb,pt(bb.x,bb.y-b0.y-.016,bb.z),pt(aa.x,aa.y-a0.y-.016,aa.z),f.basis.z,SLATE)
 
func trellis(x,y,z,side):
 box(x,y+.184,z,.818,.408,.393,WOOD)
 for j in 4:box(x,y+.057+j*.089,z+.202*side,.816,.074,.034,Color("946c3c"))
 box(x,y+.389,z,.783,.032,.365,DARK_OAK)
 for i in 4:
  var xx=x-.348+.232*i
  box(xx,y+.91,z,.029,1.047,.031,WOOD)
  box(x,y+.473+.297*i,z,.706,.031,.029,WOOD)
  var old=Vector3(xx,y+.382,z)
  for j in 6:
   var next=Vector3(xx+rng.randf_range(-.076,.071),old.y+rng.randf_range(.074,.19),z+rng.randf_range(-.092,.077))
   beam(old,next,.012,STOUT,1,6)
   if rng.randf()<.57:
    beam(next,next+Vector3(rng.randf_range(-.17,.169),.078,.04),.007,WOOD,1,5)
   old=next


# East passage vault. Rebuild the intrados underneath the original 22-segment
# shell and add transverse ribs at the sprung piers. Keep the centreline clear.
func vault():
 f=Transform3D(Basis(Vector3.UP,atan2(2.863,14.817)),Vector3(185.786,0.,-60.123))
 L=Vector2(14.817,2.863).length()
 for k in 28:
  var a=PI*k/28.
  var b=PI*(k+1)/28.
  var lo=Vector3(-.14,walk_grade(0.)+2.581,0.)
  var hi=Vector3(L-.297,walk_grade(L)+2.581,0.)
  var aa=Vector3(0.,.925*sin(a),1.609*cos(a))
  var bb=Vector3(0.,.925*sin(b),1.609*cos(b))
  var norm=Vector3(0.,-sin(a),-cos(a))
  m.layer(1).quad(f*(lo+aa),f*(hi+aa),f*(hi+bb),f*(lo+bb),f.basis*norm,LIME.darkened(.012*(k%2)))
  for t in [.0,.206,.502,.81,.975]:
   var p=lo.lerp(hi,t)
   beam(p+aa,p+bb,.081,ROCK.lightened(.115),1,8)
 for s in S:
  for t in [.0,.206,.502,.81,.975]:
   var x=lerpf(-.14,L-.297,t)
   var g=walk_grade(x)
   box(x,g+1.123,s*1.617,.182,2.918,.117,LIME)
   box(x,g+.297,s*1.567,.262,.739,.104,ROCK)
   box(x,g+2.493,s*1.578,.331,.148,.157,ROCK)
  for t in [.31,.72]:
   var x=L*t
   var y=walk_grade(x)
   if s>0.:x=L-x
   box(x,y+1.286,s*1.629,1.234,2.624,.074,STOUT)
   for i in S:
    var u=x+i*.286
    for j in 3:
     box(u,y+.398+.711*j,s*1.564,.512,.632,.07,WOOD)
     box(u,y+.398+.711*j,s*1.518,.425,.543,.022,DARK_OAK)
   for j in 8:box(x-.493+j*.146,y+2.407,s*1.556,.096,.376,.064,DARK)
   box(x,y+1.19,s*1.475,.232,.057,.086,GILD)
  for j in 3:globe(1.383+j*5.051,walk_grade(1.383+j*5.051)+2.122,s*1.618,-s*.266,1.083)
 # Complete the head wall surrounding the barrel vault.
 for s in S:
  box(-.072,walk_grade(.0)+1.562,s*2.016,.138,3.966,.792,LIMESTONE)
  box(-.179,walk_grade(.0)+1.622,s*2.038,.132,3.801,1.002,ROCK)
 for i in 28:
  var a=PI*i/28.
  var b=PI*(i+1)/28.
  var base=Vector3(-.25,walk_grade(.0)+2.521,0.)
  var aa=base+Vector3(0.,.872*sin(a),1.547*cos(a))
  var bb=base+Vector3(0.,.872*sin(b),1.547*cos(b))
  m.layer(1).quad(f*aa,f*bb,pt(-.25,base.y+1.153,bb.z),pt(-.25,base.y+1.153,aa.z),-f.basis.x,ROCK)
  beam(aa,bb,.072,LIMESTONE)

func gateway():
 var x=8.249
 var y=2.729
 var metal=Color("4b4642")
 for s in S:
  var u=x+s*1.531
  box(u,.936,.017,.165,2.247,.182,IVORY)
  for i in 5:
   var yy=.163+i*.398
   var edge=.082*s
   var corner=Vector3(u,yy,.119)
   var up=Vector3.UP*.191
   var dx=Vector3(edge,.11,0.)
   var left=Vector3(-edge,-.11,0.)
   m.layer(1).quad(f*(corner+left),f*(corner+dx),f*(corner+dx+up),f*(corner+left+up),f.basis.z,BRICK)
  for i in 4:
   for j in 6:
    var xx=-.431-j*.186
    var yy=.323+.69*i
    for k in 10:
     var a=TAU*k/10.
     var b=TAU*(k+1)/10.
     beam(Vector3(u,yy+.192*sin(a),xx+.104*cos(a)),Vector3(u,yy+.192*sin(b),xx+.104*cos(b)),.013,IRON,2,6)
 arc(x,y+.053,-.101,1.577,1.095,.033,IRON)
 for v in [y,y+.243]:box(x,v,-.081,3.167,.043,.051,IRON)
 for i in 21:
  var u=x-1.42+.142*i
  arc(u,y+.126,-.08,.085,.119,.012,IRON,0.,TAU)
  for s in S:
   beam(Vector3(u,y+.026,-.074),Vector3(u+s*.083,y+.228,-.074),.009,IRON,2,5)
  var a=PI*(i+1)/22.
  arc(x+1.483*cos(a),y+.067+.979*sin(a),-.097,.081,.078,.016,IRON,.0,1.731*PI)
 for s in S:
  arc(x+s*.556,y+.513,-.095,.569,.197,.014,IRON,.0,TAU)
  for j in 8:
   var dy=j*.067
   beam(Vector3(x+s*.121,y+.472+dy*.39,-.021),Vector3(x+s*(.339+.336*dy),y+.437+dy,-.023),.036,metal,2)
  beam(Vector3(x+s*.049,y+.329,-.028),Vector3(x+s*.198,y+.242,-.024),.038,metal,2)
  beam(Vector3(x,y+.329,-.026),Vector3(x+s*.101,y+.061,-.026),.043,metal,2)
 profile(x,y+.232,-.031,[[.0,.047],[.21,.154],[.38,.141],[.53,.039],[.612,.089],[.683,.048]],metal,2)
 beam(Vector3(x,y+.842,-.041),Vector3(x-.127,y+.823,-.017),.035,metal,2)
 signboard(x+2.226,2.528,.096,1.153,"Pasaż Tertila",.116,IVORY,STOUT)
 signboard(x+2.017,3.465,.08,.356,"4",.144,LIME,DARK)
 monument(x+2.23)
 
# Bronze monument beside the entrance. F30 gives the proportions of the
# resting stance, walking stick, long coat and flat granite plinth.
func monument(x):
 var c=Color("705646")
 var coat=Color("53453e")
 var z=.685
 box(x,.033,z,1.321,.192,1.131,DARK)
 box(x,.134,z,.748,.064,.751,ASH)
 for s in S:
  var p=Vector3(x+s*.13,.189,z-s*.108)
  var knee=Vector3(x+s*.109,.585,z-s*.066+.051)
  beam(p,p+Vector3(.013*s,.014,.186),.068,coat,2,12)
  beam(p,knee,.081,c,2,12)
  beam(knee,Vector3(x+.082*s,.998,z),.094,c,2,12)
  beam(knee+Vector3(.044*s,.016,-.023),Vector3(x+.13*s,.938,z-.06),.047,coat,2)
 profile(x,.866,z,[[0.,.182],[.211,.164],[.39,.191],[.571,.222],[.652,.158],[.706,.088]],c,2)
 profile(x,1.511,z+.027,[[0.,.067],[.119,.061],[.188,.092],[.302,.112],[.36,.097],[.397,.047]],c,2)
 profile(x,1.839,z+.011,[[0.,.113],[.047,.098],[.077,.042]],coat,2)
 beam(Vector3(x,1.776,z+.115),Vector3(x-.015,1.736,z+.157),.022,c,2)
 for i in 3:dot(x,1.178+.112*i,z+.202,.016,GILD,.018,2)
 for s in S:
  var shoulder=Vector3(x+s*.193,1.462,z)
  var elbow=Vector3(x+s*.239,1.18,z-.034)
  var hand=Vector3(x+s*.209,1.001,z+.166)
  beam(shoulder,elbow,.089,coat,2,12)
  beam(elbow,hand,.067,c,2,12)
  beam(hand,hand+Vector3(0.,-.082,.023),.049,c,2)
  beam(Vector3(x+s*.111,1.554,z+.111),Vector3(x,1.241,z+.196),.021,coat,2)
  dot(x+s*.043,1.786,z+.131,.013,coat,.015,2)
 for i in 13:
  var a=PI*i/12.
  beam(Vector3(x+.191*cos(a),1.489,z-.134*sin(a)),Vector3(x+.295*cos(a),.576+.119*cos(a),z-.244*sin(a)),.067,coat,2)
 beam(Vector3(x-.212,.993,z+.187),Vector3(x-.269,.153,z+.296),.019,coat,2)
 d.barrier(pt(x,.836,z),Vector3(.651,1.755,.51)).basis=f.basis


# Side walls defined by their individual footprint segments in market.json.
func wing(a,b,base_y,is_ruin):
 var delta=b-a
 var span=delta.length()
 L=span
 h=7.489 if is_ruin else 10.064
 f=Transform3D(Basis(Vector3.UP,atan2(-delta.y,delta.x)),Vector3(a.x,base_y,a.y))
 if is_ruin:
  box(span*.5,3.456,.061,span,7.681,.174,Color("946f61"))
  for j in 17:
   var y=.274+.422*j
   box(span*.5,y,.163,span,.025,.048,Color("71554b"))
   for k in 6:
    var x=rng.randf_range(.27,span-.26)
    var w=rng.randf_range(.098,.502)
    box(x,y+.138,.188+.00047*j,w,.132,.029,Color("c6a188").darkened(rng.randf_range(.0,.32)))
  for i in 4:
   var x=span*(i+.411)/4.
   box(x,4.681,.208,.281,5.614,.223,Color("a78171"))
   box(x,1.301,.221,.436,2.573,.347,Color("a78171"))
  for j in 108:box((j+.5)*span/108.,7.422,.144,.069,.542,.127,SLATE,2)
  box(span*.5,7.412,.041,span,.53,.127,ASH)
  step_band(span*.5,3.924,.168,span,ROCK)
  signboard(1.047,3.387,.261,1.021,"RYNEK",.153,BLUE,LIME)
  rainwater(.191)
  return
 var clay=Color("df9960")
 box(span*.5,4.75,.045,span,10.631,.254,clay)
 cafe_window(span*.5,.186)
 cafe_header(span*.5,span,.17)
 sash(span*.5,1.925,1.213,2.423,STOUT,2,false,.241)
 grill(span*.5,1.163,.464,1.467,.879)
 if span>3.:rainwater(span-.107)
# Cast street furniture at the museum and the old cafe frontage, references F12/F13.
func standing_lamp(x,z):
 profile(x,-.119,z,[[.0,.186],[.238,.174],[.259,.137],[.511,.114],[.561,.143],[.612,.073],[.987,.069],[1.046,.102],[1.099,.052],[3.577,.043],[3.656,.135],[3.682,.086],[3.723,.141]],IRON,2)
 for s in S:arc(x+.135*s,3.546,z,.109,.131,.017,IRON,.0,1.52*PI)
 for s in S:
  for t in S:beam(Vector3(x+s*.11,3.547,z+t*.114),Vector3(x+s*.194,4.104,z+t*.193),.026,IRON,2)
 for j in 9:
  var y=3.626+j*.057
  var w=.216+j*.017
  d.box(pt(x,y,z),Vector3(w,.068,w),d.lit,f.basis.get_euler().y)
 profile(x,4.049,z,[[0.,.267],[.055,.279],[.211,.076],[.314,.042],[.386,.0]],IRON,2)
 d.barrier(pt(x,1.136,z),Vector3(.279,2.573,.279)).basis=f.basis
 
func cafe_window(x,z):
 var sand=Color("df9960")
 box(x,7.043,z,2.904,4.795,.137,sand)
 sash(x,6.826,1.298,2.651,STOUT,2,false,z+.158)
 arc(x,8.128,z+.242,.776,.419,.072,IVORY)
 box(x,8.421,z+.237,1.856,.094,.369,ROCK)
 step_band(x,8.573,z+.222,1.901,IVORY)
 for s in S:box(x+s*.719,6.898,z+.293,.133,2.821,.11,LIME)
 box(x,8.217,z+.312,.183,.406,.167,ROCK)
 box(x,5.386,z+.357,1.652,.269,.367,STOUT)
 for i in 23:
  var u=x-.705+i*.064
  var top=Vector3(u,5.584,z+.46)
  var tail=top+Vector3(rng.randf_range(-.09,.1),-.38-rng.randf_range(.032,.435),.144)
  beam(top+Vector3(0.,-.084,-.174),top,.059,Color("3b5439"))
  beam(top,tail,.037,Color("344336"))
  for k in 5:
   var p=top.lerp(tail,k*.19)
   var q=p+Vector3(rng.randf_range(-.09,.11),.027,.049)
   beam(p,q,.028,Color("325039").lightened(rng.randf_range(.0,.091)))
   if rng.randf()<.23:dot(q.x,q.y,q.z,.032,BRICK,.052)
 for i in 4:
  var v=x-.69+i*.46
  box(v,5.54,z+.449,.389,.038,.171,IVORY)
 
func cafe_header(x,w,z):
 for y in [4.485,8.911,9.94]:step_band(x,y,z+.118,w,IVORY)
 box(x,9.426,z+.07,w,.987,.433,IVORY)
 box(x,9.423,z+.287,w,.289,.039,Color("dd9659"))
 dot(x,9.419,z+.323,.283,LIME,.041)
 dot(x,9.419,z+.354,.175,DARK,.029)
 arc(x,9.421,z+.383,.183,.188,.026,ROCK,0.,TAU)
 
func cafe():
 var sand=Color("df9960")
 # Four axes on the main section plus one bay on the measured corner return.
 box(L*.5,7.075,.061,L,5.621,.135,sand)
 for i in 4:
  var x=L*(i+.504)/4.
  cafe_window(x,.156)
  cafe_header(x,L*.25,.137)
 for i in 3:
  var x=L*(i+1)/4.
  box(x,6.806,.225,.676,4.677,.118,sand)
  box(x,9.433,.444,.157,.289,.041,LIME)
 for s in S:box(L*.5+s*(L*.5-.216),6.87,.264,.51,4.691,.128,sand)
 # Canvas canopy, raised side drops and furnished windbreak.
 var width=8.459
 var x=4.206
 var cloth=Color("d9c6a9")
 awning(x,3.779,width,2.758,cloth,.864)
 for i in 3:
  var u=x+width*(i-1)/3.
  plaque(u,2.817,2.842,"C A F E   G A L E R I A",.102,STOUT)
  box(u,.534,2.761,width/3.-.073,.717,.079,STOUT)
  for s in S:
   var v=u+1.38*s
   box(v,1.381,2.751,.069,2.901,.097,IVORY)
   box(v,1.299,2.654,.282,.471,.131,WOOD)
   box(v,1.363,2.727,.224,.198,.041,LIME)
  for j in 8:box(u-1.189+.346*j,.534,2.814,.022,.703,.046,WOOD)
  box(u,.909,2.786,width/3.-.056,.099,.156,WOOD)
  var pos=Vector3(u,.088,1.607)
  beam(pos,pos+Vector3.UP*.708,.055,IRON)
  beam(pos+Vector3.UP*.712,pos+Vector3.UP*.779,.396,WOOD,1,16)
  for s in S:
   box(u+s*.667,.423,1.618,.457,.069,.412,STOUT)
   box(u+s*.864,.696,1.618,.077,.543,.427,STOUT)
   for t in S:
    for side in S:box(u+s*.667+side*.176,.21,1.618+t*.185,.045,.477,.042,IRON)
 d.barrier(pt(x,.472,2.761),Vector3(width,.955,.137)).basis=f.basis
 for s in S:
  var v=x+s*(width*.5-.069)
  box(v,.566,1.391,.074,.949,2.721,cloth)
  box(v,1.907,.287,.087,3.023,.552,cloth)
  box(v,1.519,2.588,.082,2.621,.376,cloth)
  d.barrier(pt(v,.61,1.399),Vector3(.116,1.319,2.738)).basis=f.basis
 for j in 3:
  var u=x+width*(j-1)/3.
  box(u,.072,2.77,width/3.-.042,.206,.113,WOOD)
  box(u,.796,1.616,.124,.211,.119,LIME)
  box(u,.899,1.616,.131,.044,.127,STOUT)
  box(u,1.315,2.584,.809,.116,.443,WOOD)
  box(u,1.131,2.703,.043,.436,.059,STOUT)
  for k in 6:
   var v=u-.326+.131*k
   var h0=1.538+.052*sin(k*2.347+j)
   beam(Vector3(v,1.378,2.673),Vector3(v,h0,2.663),.056,Color("405037"))
   beam(Vector3(v-.077,h0-.118,2.714),Vector3(v+.091,h0-.039,2.662),.044,Color("535f4c"))
   dot(v,h0,2.685,.062,Color("8e352b"))
 standing_lamp(10.14,3.231)
 rainwater(L-.107)

