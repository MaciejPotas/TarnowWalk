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
  grades[m.group]=f.origin.y
  var base=world.get_node("Rynek/Rynek %02d"%address)
  if address in [2,3,5,6,7]:clear_obsolete(base)
  match address:
   2:florian()
   3:gallery_gables()
   4:passage_house(base)
   5:corner()
   6:ruin()
   7:tourism()
 m.group="Rynek_05"
 wing(Vector2(204.949,-38.623),Vector2(208.188,-39.699),6.1297,false)
 wing(Vector2(208.188,-39.699),Vector2(207.352,-42.034),6.1297,false)
 m.group="Rynek_06"
 wing(Vector2(212.322,-31.412),Vector2(215.714,-17.866),5.61858,true)
 passage()
 tertil_west()
 install_fronts()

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
  if i!=1:display_light(x,2.359,1.421,2.697,1.639)
  d.box(pt(x,2.694,1.173),Vector3(.651,.041,.107),d.lit,f.basis.get_euler().y)
  for s in S:beam(Vector3(x+s*.241,2.739,1.171),Vector3(x+s*.241,3.251,1.171),.014,IRON)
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
 # North return onto Katedralna. Use the same two surveyed bends as
 # the existing roof rather than extending a straight front into the lane.
 var original=f
 var length0=L
 for segment in [[190.285,-97.898,165.415,-93.148,7],[165.415,-93.148,154.995,-89.948,3]]:
  var delta=Vector2(segment[2]-segment[0],segment[3]-segment[1])
  f=Transform3D(Basis(Vector3.UP,atan2(-delta.y,delta.x)),Vector3(segment[0],original.origin.y,segment[1]))
  L=delta.length()
  var count=segment[4]
  box(L*.5,6.65,.258,L,14.529,.389,Color("ebdebd"))
  for j in 11:
   box(L*.5,.125+.39*j,.492,L,.027,.063,LIMESTONE)
  for y in [4.561,8.916,12.969,13.971]:step_band(L*.5,y,.566,L,IVORY)
  for j in count:
   var x=L*(j+.5)/count
   for y in [6.571,10.837]:
    sash(x,y,1.388,2.343,STOUT,2,false,.624)
    step_band(x,y+1.402,.683,1.976,LIME)
   box(x,13.531,.503,1.066,.432,.114,SLATE)
   box(x,13.53,.624,.047,.436,.063,WOOD)
   if count==7 and j==4:
    door(x,-.167,.653,2.587,2.749,DARK_OAK,true)
    for i in 21:
     var a=PI*(i+.5)/21.
     box(x+1.422*cos(a),2.589+1.421*sin(a),.787,.252,.204,.285,ROCK,1,a)
    for side in S:
     for k in 7:box(x+side*1.428,.155+k*.372,.764,.283,.362,.312,ROCK)
    display_light(x,3.561,1.536,4.724,.766)
   else:
    sash(x,1.994,1.281,2.452,WOOD,3,false,.655)
    grill(x,.806,.866,1.317,2.377)
  d.barrier(pt(L*.5,1.798,.443),Vector3(L,4.399,.733)).basis=f.basis
 f=original
 L=length0

func glass_arch(x,y,z,w,tall,frame:Color):
 var r=w*.5
 var rise=r*.891
 var top=y+tall-rise
 sash(x,(top+y)*.5,w,top-y,frame,2,false,z)
 for k in 18:
  var a=PI*k/18.
  var b=PI*(k+1)/18.
  var p=Vector3(x,top,z+.116)
  var aa=p+Vector3(r*cos(a),rise*sin(a),.0)
  var bb=p+Vector3(r*cos(b),rise*sin(b),.0)
  m.layer(1).quad(f*aa,f*bb,pt(bb.x,top-.026,z+.116),pt(aa.x,top-.026,z+.116),f.basis.z,Color("3e4650"))
 arc(x,top,z+.136,r,rise,.068,frame)
 arc(x,top,z+.061,r+.123,rise+.103,.093,LIME)
 box(x,top+rise+.094,z+.148,.199,.294,.164,LIMESTONE)
 beam(Vector3(x,top,z+.139),Vector3(x,top+rise,z+.139),.027,frame)
 
func tertil_west():
 # The through arch is the surveyed 10.2101 to 13.3091 m opening.
 # Keep the lower passage clear. This layer dresses the roof and the corner.
 m.group="Kazimierza_2_D888"
 var delta=Vector2(5.071,23.321)
 L=delta.length()
 f=Transform3D(Basis(Vector3.UP,atan2(-delta.y,delta.x)),Vector3(134.632,5.752,-61.555))
 grades[m.group]=f.origin.y
 var center=11.76
 var cream=Color("f1e7d0")
 var moss=Color("b1a47d")
 var steel=Color("393938")
 var roof=Color("51494a")
 var eaves=19.127
 # Continuous masonry behind the arch and the two raking cornices.
 for k in 47:
  var span=7.923-(k+.5)*7.885/47.
  box(center,18.781+.083*k,.194,span,.089,.549,cream)
  for s in S:box(center+span*s*.491,18.795+.083*k,.423,.103,.096,.117,moss)
 for side in S:
  var x=center+side*7.419
  box(x,eaves+.41,-1.23,1.832,1.817,1.558,roof)
  box(x,eaves+.572,-.389,1.472,1.296,.188,STOUT)
  for s in S:
   box(x+s*.343,eaves+.538,-.269,.599,1.041,.079,SLATE)
   box(x+s*.343,eaves+.729,-.221,.616,.059,.044,IVORY)
  box(x,eaves+.53,-.213,.068,1.089,.061,IVORY)
  for i in 12:
   var y=eaves+1.236+i*.053
   box(x,y,-1.33,2.246-i*.077,.057,2.337,roof)
  step_band(x,eaves+1.221,-.29,1.856,SLATE)
  box(x,eaves-.079,-.149,1.962,.121,.442,SLATE)
  for k in 4:
   var y=4.293+k*4.724
   box(center+side*1.528,y,.946,.836,.224,.492,cream)
   for j in 3:relief(center+side*(1.243+.273*j),y,1.192,.094,moss)
 # Three-light arched loggia below the gable, with a forged rail.
 box(center,19.511,.472,3.456,2.761,.913,cream)
 glass_arch(center,18.792,.978,2.43,2.953,STOUT)
 for s in S:
  box(center+s*.471,20.07,1.141,.089,2.416,.111,IVORY)
  box(center+s*1.408,19.853,1.042,.201,2.707,.288,ROCK)
  for k in 3:
   var y=18.713+.149*k
   beam(Vector3(center+4.397*s,y,.914+.096*k),Vector3(center,22.608+.149*k,1.03+.096*k),.119 if k!=1 else .074,cream if k!=1 else moss)
  for k in 3:
   var y=5.968+k*4.706
   for j in 17:box(center+s*6.186+.113*(j-8),y+.744,.148,.037,3.516,.066,LIMESTONE)
   for j in 2:
    var x=center+s*(3.624 if j==0 else 8.372)
    step_band(x,y-1.566,.277,1.628 if j==0 else 2.337,LIMESTONE)
    for h_index in 3:relief(x+(h_index-1)*.312,y-1.823,.312,.126,cream)
 for i in 31:
  var u=(i-15)*.102
  var dy=sqrt(maxf(.0,1.57*1.57-u*u))
  box(center+u,20.775+dy*.5,.436,.106,dy+.021,.914,cream)
 arc(center,20.691,.966,1.517,1.553,.11,ROCK)
 box(center,18.691,1.024,3.377,.215,1.93,ROCK)
 grill(center,18.799,1.899,3.237,.962,true)
 for side in S:box(center+1.607*side,19.272,1.495,.044,.968,.877,steel)
 for y in [4.069,8.843,13.63,18.449]:
  box(center,y,1.287,2.379,.149,.227,cream)
 for x in [L*.081,L*.264,L*.702,L*.89]:
  var w=1.363 if x<L*.2 or x>L*.65 else .826
  for s in S:box(x+w*s,1.566,.169,.103,3.18,.242,moss)
  for j in 3:box(x+(j-1)*w*.502,1.688,.127,.046,1.902,.081,WOOD)
  arc(x,2.619,.167,w,.921,.066,ROCK)
  box(x,2.603,.192,w*2.,.089,.041,WOOD)
  if x<L*.2:
   display_light(x,2.56,.843,3.61,.894)
 # A recessed transom closes only the old arch spandrel. The vaulted
 # through-route below remains completely open at pedestrian height.
 for k in 27:
  var dx=(k-13)*.113
  var dy=.476+.756*sqrt(maxf(0.,1.-pow(dx/1.557,2)))
  box(center+dx,2.704+dy*.5,.252,.115,dy,.111,SLATE,2)
  if k%4==1:box(center+dx,2.704+dy*.5,.344,.043,dy,.096,STOUT)
 box(center,2.705,.308,3.126,.119,.306,STOUT)
 arc(center,3.17,.304,1.533,.765,.092,ROCK)
 for u in [3.922,L-1.11]:
  glass_arch(u,.167,.187,1.173,3.301,STOUT)
  box(u,.29,.327,1.224,.663,.179,STOUT)
  box(u,1.211,.395,.057,2.238,.066,WOOD)
  for side in S:box(u+side*.093,1.208,.448,.025,.386,.084,GILD,2)
 # Rounded corner overlooking the side street. Use short tangent panels
 # to turn the sash frames and the floor edges around the same radius.
 var old=f
 var pivot=pt(L-.674,0.,-.622)
 for k in 10:
  var a=(k+.5)*PI*.05
  var radial=old.basis*Vector3(sin(a),0.,cos(a))
  f=Transform3D(old.basis*Basis(Vector3.UP,a),pivot+radial*1.856)
  box(0.,10.971,-.295,.326,14.334,.631,cream)
  for y in [4.084,8.802,13.582,18.137]:
   box(0.,y,.071,.357,.236,.272,ROCK)
   if y>13.:
    box(0.,y+.127,.326,.426,.108,.792,ROCK)
    box(0.,y+.627,.71,.026,.978,.029,IRON,2)
    for t in [.221,1.093]:box(0.,y+t,.71,.417,.044,.05,IRON,2)
  if k in [1,2,3,6,7,8]:
   for y in [6.671,11.413,16.086]:
    box(0.,y,.087,.286,2.72,.091,SLATE,2)
    box(0.,y+.695,.148,.326,.059,.059,STOUT)
    box(0.,y-1.422,.144,.352,.127,.262,ROCK)
  else:box(0.,11.232,.119,.327,14.159,.156,cream)
 f=old

func gallery_gables():
 plaque(L*.504,4.676,.441,"MUZEUM",.196,DARK_OAK)
 box(L*.5,10.151,.193,L,11.353,.153,Color("d8caa5"))
 for y in [5.071,9.748,14.299]:step_band(L*.5,y,.373,L,LIME)
 for i in 3:
  var x=L*(.161+.335*i)
  box(x,15.137,.324,.859,.458,.139,STOUT)
  for y in [7.427,12.163]:
   sash(x,y,1.486,2.488,DARK_OAK,3,false,.337)
   if y>10.:
    arc(x,y+1.195,.479,.875,.377,.092,IVORY)
    arc(x,y+1.194,.455,.782,.274,.068,DARK_OAK)
    box(x,y+1.365,.539,.166,.324,.136,ROCK)
   else:step_band(x,y+1.495,.417,2.036,IVORY)
  # The three dormers sit on the original tiled roof.
  box(x,16.817,-.768,2.294,1.763,2.084,IVORY)
  for s in S:
   m.box(pt(x+s*.612,17.989,-.792),Vector3(1.532,.096,2.321),TERRA,1,0.,f.basis*Basis(Vector3.BACK,-s*.59))
  sash(x,16.757,1.081,1.245,DARK_OAK,2,false,.347)
  arc(x,17.281,.494,.682,.397,.079,LIMESTONE)
  for s in S:
   beam(Vector3(x+1.244*s,17.574,.276),Vector3(x,18.384,.267),.112,TERRA)
 for i in 2:
  var x=L*[.226,.693][i]
  var radius=[1.726,2.647][i]
  var jamb_end=x-radius
  var free_start=.0 if i==0 else L*.226+1.726
  box((jamb_end+free_start)*.5,3.456,.104,jamb_end-free_start+.009,2.418,.114,Color("d1c59d"))
  if i==1:
   var edge=x+radius
   box((edge+L)*.5,3.456,.104,L-edge+.009,2.418,.114,Color("d1c59d"))
   box((free_start+jamb_end)*.5,1.121,.133,jamb_end-free_start,2.316,.214,LIMESTONE)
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
   var offset=Vector3(0.,0.,-.683)
   var inner=Vector3(-cos((a+b)*.5),-sin((a+b)*.5),0.)
   m.layer(1).quad(f*aa,f*bb,f*(bb+offset),f*(aa+offset),f.basis*inner,IVORY)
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
 signboard(L*.412,1.976,.385,.348,"3",.136,LIME,STOUT)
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
 # Five openings with four triangular pediments and a segmental crown over
 # the French doors. Keep the existing ironwork on the balcony slab.
 for i in 5:
  var cx=L*[.1,.29,.5,.71,.9][i]
  var center=i==2
  if center:
   sash(cx,5.932,1.682,2.723,IVORY,2,false,.324)
   box(cx,4.663,.423,1.761,.139,.227,ROCK)
   arc(cx,7.971,.405,1.287,.662,.126,IVORY)
   arc(cx,7.966,.477,1.169,.494,.049,ROCK)
  else:
   for s in S:
    beam(Vector3(cx+s*1.208,7.991,.451),Vector3(cx,8.558,.451),.094,IVORY)
    beam(Vector3(cx+s*1.066,7.99,.524),Vector3(cx,8.453,.524),.046,ROCK)
  step_band(cx,7.931,.393,2.292,IVORY)
  for s in S:
   arc(cx+s*.418,7.584,.441,.286,.19,.043,ROCK,.0,TAU)
   box(cx+s*.812,7.583,.365,.127,.477,.224,IVORY)
  box(cx,7.613,.441,.313,.311,.171,LIME,1,.785)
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
 culture_centre()
 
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
   box(x,3.319,.282,1.687,.474,.136,LIME)
   plaque(x,3.326,.372,"K E B A B",.171,Color("75312a"))
   box(x,3.583,.289,1.823,.063,.193,WOOD)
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
 # Framed visitor information case, glass, map and two separate notices.
 var board=L*.54
 box(board,.898,.259,.907,1.183,.192,ROCK)
 box(board,.9,.366,.849,1.126,.044,IRON)
 box(board,.9,.393,.785,1.057,.029,IVORY)
 box(board,1.301,.409,.737,.167,.016,BLUE)
 plaque(board,1.311,.426,"TARNÓW",.081,IVORY)
 box(board,.958,.407,.712,.451,.023,Color("d4d7b6"))
 for j in 8:
  var a=.294*j
  box(board+.211*cos(a*3.),.955+.131*sin(a*4.),.424,.232,.023,.009,ROCK,1,a)
 for s in S:
  box(board+s*.177,.566,.415,.315,.244,.017,LIME)
  for j in 5:box(board+s*.177,.618-.033*j,.429,.227-.021*(j%3),.011,.008,IRON)
  for y in [.417,1.378]:dot(board+s*.397,y,.409,.013,GILD,.026,2)
  box(cx+s*.934,1.19,.25,.041,2.411,.263,DARK)
  box(cx+s*1.052,.222,.34,.461,.427,.228,LIMESTONE)
  step_band(cx+s*1.047,2.346,.291,.441,LIMESTONE)
 box(board,.898,.448,.804,1.071,.009,Color(.39,.55,.72,.126),3)
 display_light(cx,3.277,.955,3.307,1.151)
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
   box(x,y+spring+.058,-2.243,pier[j]+.253,.034,1.143,IRON)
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
    m.layer(1).quad(f*(mid+aa),f*(mid+bb),f*(mid+b2),f*(mid+a2),f.basis.z,IVORY.darkened(.013*((k*7+j)%4)))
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
 # Second glazed crossing above the existing gallery. Both span
 # the narrow end, with continuous dark mullions and corner braces.
 var lane=f
 f=f*Transform3D(Basis(Vector3.UP,-PI*.5),Vector3(head-.29,hh,0.))
 box(0.,9.796,-.099,5.377,4.201,.186,IVORY)
 gallery_window(.0,7.966,.044,4.889,3.428,9,6)
 for column in [-2.119,-1.572,1.572,2.119]:
  for s in S:beam(Vector3(column-.232,8.194,.197),Vector3(column+.232,8.194+s*.511,.197),.018,IRON,2)
 for y in [7.817,11.623]:step_band(.0,y,.131,5.368,LIME)
 f=lane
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
  # Flaking render, a low waterproofed plinth and boarded openings
  # down Wielkie Schody. The pavement drops towards the second bay.
  var face=MeshInstance3D.new()
  face.name="WielkieSchody_Rynek06"
  var plaster=BoxMesh.new()
  plaster.size=Vector3(span,10.481,.261)
  var finish=mineral(base_y)
  finish.set_shader_parameter("stairs_wall",true)
  plaster.material=finish
  face.mesh=plaster
  face.transform=f.translated_local(Vector3(span*.5,2.127,.074))
  d.add_child(face)
  d.barrier(pt(span*.5,1.52,.045),Vector3(span,8.247,.273)).basis=f.basis
  for i in 37:
   var x=(i+.5)*span/37.
   var y=d.height(pt(x,0.,.61).x,pt(x,0.,.61).z)-base_y
   var height=maxf(.21,.097-y)
   box(x,y+height*.5-.071,.233,span/37.-.013,height+.119,.104,Color("8b7b62").darkened((i%5)*.032))
  for x in [4.266,11.774]:
   for upper in [true,false]:
    var y=5.732 if upper else 1.409
    var w=1.377 if upper else 1.122
    var h0=1.998 if upper else 1.584
    box(x,y,.228,w+.239,h0+.241,.111,Color("b29b7a"))
    box(x,y,.303,w,h0,.073,STOUT)
    box(x,y,.355,w-.124,h0-.118,.058,Color("273033"),2)
    for s in S:box(x+s*(w*.5+.058),y,.306,.093,h0+.182,.165,Color("aa8766"))
    box(x,y+h0*.5+.198,.329,w+.553,.181,.289,ROCK)
    box(x,y-h0*.5-.091,.329,w+.368,.161,.309,SLATE)
    if upper:
     box(x,y,.411,.059,h0,.051,WOOD)
     box(x,y+.424,.404,w,.057,.061,WOOD)
    else:
     grill(x,y-h0*.5,.414,w,h0)
  for j in 17:
   var x=.341+.739*j
   box(x,7.144,.287,.726,.069,.153,Color("90352d"))
  for y in [.082,3.864]:
   box(span*.5,y,.28,span,.058,.099,Color("4b3b34"))

  for j in 108:box((j+.5)*span/108.,7.422,.144,.069,.542,.127,SLATE,2)
  box(span*.5,7.412,.041,span,.53,.127,ASH)
  step_band(span*.5,3.924,.218,span,Color("80705e"))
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
 box(x,7.043,z,minf(2.694,L-.04),4.795,.137,sand)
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

func culture_centre():
 # Rynek 5, TCK. The building on the square has five axes and a stone
 # buttress at the southern edge. Its narrow return is a separate plane.
 var sand=Color("f39b66")
 var ochre=Color("edac65")
 var stone=Color("bdab93")
 var oak=Color("68371f")
 var center=L*.51
 box(L*.5,6.777,.089,L,5.25,.211,ochre)
 box(L*.5,1.918,.108,L,5.011,.231,sand)
 for i in 5:
  var x=L*(i+.524)/5.
  cafe_window(x,.189)
  cafe_header(x,L*.2,.179)
 for side in S:
  var edge=center+side*4.479
  box(edge,1.811,.251,1.502,2.127,.106,STOUT)
  d.box(pt(edge,1.829,.316),Vector3(1.34,1.954,.05),d.panes[int(side>0)],f.basis.get_euler().y)
  for s in S:box(edge+s*.72,1.84,.377,.091,2.109,.139,WOOD)
  for row in [.78,2.869]:box(edge,row,.368,1.543,.111,.19,ROCK)
  grill(edge,.811,.479,1.491,2.033,true)
  for j in 17:
   var y=-.37+.219*j
   var w=1.069
   if y>1.853:w=sqrt(maxf(0.,1.069*1.069-pow(y-1.853+.103,2.)))
   if w>.013:box(center+side*w*.5,y,.252,w,.221,.061,oak)
  for j in 11:
   var dx=.05+j*.095
   var h0=1.854+sqrt(1.07*1.07-dx*dx)
   var shade=oak.darkened(.05+.057*(j%3))
   box(center+side*dx,h0*.5-.16,.297,.093,h0+.32,.049,shade)
  for j in 12:
   var y=.082+j*.162
   for k in 2:
    var dx=.31+.461*k
    if y+dx*.61<2.391:
     box(center+side*dx,y+dx*.612,.33,.534,.155,.029,oak.lightened(.018*(j%5)),1,side*.553)
  for y in [.315,1.569]:
   box(center+side*.799,y,.36,.507,.064,.03,IRON,2)
   for k in 3:dot(center+side*(.615+.17*k),y,.383,.017,GILD)
  box(center+side*.041,1.032,.349,.067,2.19,.043,STOUT)
  dot(center+side*.157,1.121,.382,.063,GILD,.083,2)
  for j in 6:
   box(center+side*1.214,.073+j*.319,.346,.323,.311,.322,stone.darkened((j%3)*.035))
  box(center+side*1.223,1.879,.385,.435,.145,.388,ROCK)
  box(center+side*1.223,.066,.358,.417,.437,.384,ROCK)
  for x in [center+1.566*side,edge]:
   box(x,.081,.235,2.579 if x==edge else .584,.465,.083,stone)
  var pole=Vector3(center+side*2.381,3.126,.332)
  beam(pole,pole+Vector3(.0,1.536,1.01),.032,IRON)
  for k in 12:
   var top=pole+Vector3(.0,1.536,1.01)-Vector3(.0,.069,.045)*k
   for stripe in 2:
    var end=top+Vector3(.035*sin(k*.426),-.273*stripe,.017)
    beam(end,end+Vector3(.027,-.299,.022),.045,LIME if stripe==0 else Color("be2a32"),1,6)
 for i in 19:
  var a=(i+.5)*PI/19.
  box(center+1.215*cos(a),1.857+1.215*sin(a),.353,.412 if i==9 else .318,.197,.318,stone.darkened(.026*(i%4)),1,a)
 arc(center,1.856,.483,1.072,1.072,.026,ROCK)
 box(center,-.056,.462,2.31,.187,.579,ROCK)
 plaque(center,3.653,.278,"TARNOWSKIE CENTRUM KULTURY",.228,STOUT)
 signboard(center+1.648,2.588,.304,.327,"5",.133,LIME,STOUT)
 var lamp=center-1.724
 box(lamp,2.592,.483,.088,.123,.515,IRON)
 box(lamp,2.374,.68,.241,.362,.227,STOUT)
 d.box(pt(lamp,2.369,.694),Vector3(.195,.288,.235),d.lit,f.basis.get_euler().y)
 display_light(lamp,2.326,.907,3.99,1.427)
 for j in 15:
  var depth=2.197-.129*j
  var y=-.173+.311*j
  box(.366,y,depth*.5,.837,.304,depth,stone.darkened(.051*(j%3)))
  for k in 2:box(.165+.411*k,y,depth,.399,.304,.061,stone.darkened(.043*((j+k)%4)))
 for j in 4:
  var depth=2.212-.478*j
  d.barrier(pt(.363,.347+j*1.081,depth*.5),Vector3(.853,1.13,depth)).basis=f.basis
 rainwater(L-.107)
