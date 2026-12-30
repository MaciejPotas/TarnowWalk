extends RefCounted

# South stair block, return and sculpted attic. The sloping parapet rises
# east from the flat landing, with a square entrance at the far end.
# https://www.it.tarnow.pl/object/ratusz/
# https://www.rmfclassic.pl/galeria/Tarnowskie-Maszkarony%2C524.html
static func build(h,world):
 var hall=world.get_node("Rynek/Town Hall D7D1")
 var lime=ShaderMaterial.new()
 lime.shader=preload("res://v660/lime.gdshader")
 lime.set_shader_parameter("powder",h.d.a.detail.fields.powder)
 lime.set_shader_parameter("hall_finish",true)
 var origin=Vector3(237.3,6.47157,-70.9)
 var angle=atan2(4.3,11.15)
 var facade=Transform3D(Basis(Vector3.UP,angle),origin)
 var to_local=facade.affine_inverse()*hall.global_transform
 var front_frame=Transform3D(Basis(Vector3.UP,atan2(9.88,25.39)),Vector3(228.10,6.47157,-70.61))
 var to_main=front_frame.affine_inverse()*hall.global_transform
 var from_main=to_main.affine_inverse()
 var rear=Transform3D(Basis(Vector3.UP,atan2(-10.23,-25.43)),Vector3(248.73,6.47157,-92.38))
 var to_rear=rear.affine_inverse()*hall.global_transform
 var mesh=ArrayMesh.new()
 var removed=0
 for i in hall.mesh.get_surface_count():
  var src=hall.mesh.surface_get_arrays(i)
  var code=hall.mesh.surface_get_material(i).resource_name
  var mat=hall.get_active_material(i)
  var points=src[Mesh.ARRAY_VERTEX]
  # The source repeats a full two-sided crest at the left endpoint.
  # Fold only its overhanging half back to the measured corner.
  for j in points.size():
   var south=to_main*points[j]
   if south.x<-.23 and south.x> -1.754 and absf(south.z)<.43 and south.y>=13.315 and south.y<14.965:
    south.x=-.23+(south.x+.23)*.04
    points[j]=from_main*south
  src[Mesh.ARRAY_VERTEX]=points
  if code in ["stone60","tower dial","ochre60","umber60"]:
   for j in points.size():
    var p=to_main*points[j]
    if absf(p.x-8.99)<1.17 and p.z>=.04 and p.z<.57 and absf(p.y-10.52)<1.31:
     # Dial straddles the stone ledge between plaster and the recessed attic.
     points[j]=from_main*(p+Vector3(-.72,-1.689,.415))
    if code=="umber60" and p.z<-.21 and p.z>-.285 and absf(p.y-11.79)<.16:
     points[j]=from_main*(p-Vector3.UP*.038-Vector3.BACK*.13)
   src[Mesh.ARRAY_VERTEX]=points
  var indices=src[Mesh.ARRAY_INDEX]
  if indices==null or indices.is_empty():indices=PackedInt32Array(range(points.size()))
  var keep=PackedInt32Array()
  for k in range(0,indices.size(),3):
   var front=false
   var inside=true
   var back_trim=code in ["frame60","stone60","iron60","glass60","wood60","oak60"]
   var first_window=code in ["frame60","stone60","iron60","glass60","wood60","oak60"]
   for j in 3:
    var p=to_local*points[indices[k+j]]
    var south=to_main*points[indices[k+j]]
    var north=to_rear*points[indices[k+j]]
    if north.x<23.33 or north.x>26.019 or absf(north.z)>.73 or north.y<4.64 or north.y>8.34:back_trim=false
    if south.x<1.46 or south.x>4.92 or absf(south.z)>.64 or south.y>.01+8.28 or south.y<.64:first_window=false
    front=front or p.z> -1.35
    if p.x<-.55 or p.x>12.52 or p.y>7.69 or p.z< -3.2:inside=false
   if inside and front or first_window or back_trim:removed+=1
   else:
    for j in 3:keep.append(indices[k+j])
  if keep.is_empty():
   for j in points.size():
    var p=to_local*points[j]
    points[j]=to_local.affine_inverse()*Vector3(clampf(p.x,.39,11.),clampf(p.y,1.,4.),-1.42+p.z*.1)
   src[Mesh.ARRAY_VERTEX]=points
  else:src[Mesh.ARRAY_INDEX]=keep
  mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,src)
  mesh.surface_set_material(i,mat)
 hall.mesh=mesh
 preload("res://v660/hall_clock.gd").new().build(h.d,hall,mesh)
 for i in mesh.get_surface_count():
  if mesh.surface_get_material(i).resource_name=="cream60":hall.set_surface_override_material(i,lime)
 print("TW660 removed old porch triangles ",removed)
 h.yaw=atan2(9.88,25.39)
 h.frame=front_frame.basis
 h.base=front_frame.origin
 plinth(h,.0,8.74,.139)
 h.piece(3.41,4.478,-.057,4.877,7.844,.131,lime)
 h.piece(2.549,.742,.025,.942,.469,.124,h.stone)
 h.piece(2.549,.742,.116,.681,.294,.071,h.d.metal)
 for i in 5:h.piece(2.549+(i-2)*.108,.742,.165,.027,.297,.024,h.aged)
 h.yaw=angle
 h.frame=facade.basis
 h.base=origin
 var stone=h.d.material("bda07e",.82)
 var iron=h.d.metal
 var lead=h.d.material("535a56",.57,.32)
 var oak=h.aged
 var panel=h.d.material("75462a",.64)
 var snow=h.d.material("cad0d1",.87)
 # Build the front and returns in masonry. A shallow recess holds the door.
 h.piece(5.974,2.38,-1.62,11.95,5.32,2.94,lime)
 # The original market collider omitted the short western wall of the
 # stair block. Stop at the back of the recessed entrance.
 var stair_body=h.d.barrier(facade*Vector3(5.974,2.38,-1.62),Vector3(11.95,5.32,2.94))
 stair_body.rotation.y=angle
 stair_body.name="HallStairCore"
 stair_body.set_meta("address","Rynek/Town Hall D7D1")
 h.piece(2.203,2.39,-.068,4.412,5.31,.188,lime)
 h.piece(9.241,2.39,-.068,5.41,5.31,.188,lime)
 plinth(h,.0,3.98,.061)
 plinth(h,6.998,9.472,.061)
 plinth(h,10.687,11.948,.061)
 for i in 7:h.piece(-.039,.137,-.21-.44*i,.091,.309,.431,h.d.material("42332d",.73))
 h.piece(5.48,4.77,-.064,2.151,.562,.182,lime)
 for j in 2:
  h.piece(3.21,5.042+.106*j,-1.46,6.67+j*.173,.123,3.35+j*.182,stone if j==0 else lead)
 h.piece(5.489,2.42,-.104,2.16,3.98,.11,oak)
 h.piece(5.489,3.946,-.009,1.764,.78,.109,h.d.glass)
 for side in [-1,1]:
  var x=5.489+side*.517
  h.piece(x,2.11,-.041,.976,2.672,.133,oak)
  for yy in [1.476,2.732]:
   h.piece(x,yy,.028,.712,1.046,.078,panel)
   for j in [-1,1]:
    h.piece(x+.36*j,yy,.092,.057,1.116,.073,oak)
    h.piece(x,yy+.54*j,.092,.766,.044,.069,oak)
  h.piece(5.489+side*1.117,2.63,.133,.28,3.624,.387,stone)
  for j in range(3):
   h.piece(5.489+side*1.125,4.207+j*.075,.106,.423+j*.064,.077,.59,stone)
 for i in 7:
  var y=.775-.156*i
  var z=.46+.328*i
  h.piece(5.489,y-.549,z,2.81,1.09,.349,stone)
  h.piece(5.489,y-.042,z+.157,2.83,.08,.096,h.d.trim)
  h.d.barrier(facade*Vector3(5.489,y-.55,z),Vector3(2.81,1.09,.34)).rotation.y=angle
  for s in [-1,1]:
   h.piece(5.49+1.508*s,y-.279,z,.252,1.62,.35,stone)
   h.d.box(facade*Vector3(5.49+1.511*s,y+.555,z),Vector3(.326,.119,.389),lead,angle,Color.WHITE,.438)
 h.piece(5.489,4.868,.068,1.34,.285,.18,stone)
 for j in 5:
  h.piece(5.489,4.44+j*.104,.1,2.625-j*.422,.114,.254,stone)
 h.hoop(5.489,4.671,.264,.147,.031,h.bronze)
 # The actual stair roof climbs sideways. Close a triangular gable and cap in metal.
 var start=6.136
 var rise=3.252
 var run=11.94-start
 var t=atan2(rise,run)
 var length=sqrt(run*run+rise*rise)
 for j in 35:
  var dx=run/35.
  var ht=rise*(j+.5)/35.
  h.piece(start+(j+.5)*dx,5.+ht*.5,-1.513,dx+.004,ht+.18,3.09,lime)
 h.piece(start+run*.5,5.146+rise*.5,-1.46,length+.493,.126,3.51,lead,t)
 h.piece(start+run*.5,5.23+rise*.5,-1.461,length+.404,.057,3.446,snow,t)
 h.piece(3.205,5.25,-1.445,6.657,.059,3.416,snow)
 h.piece(10.084,1.147,.06,1.122,2.884,.196,stone)
 h.piece(10.084,1.118,.182,.916,2.665,.086,oak)
 for j in 5:h.piece(9.712+j*.185,1.142,.232,.021,2.552,.032,iron)
 for y in [.49,1.859]:h.piece(10.084,y,.25,.792,.064,.036,iron)
 for detail in [[8.506,.991,.479,.592],[10.084,2.994,.777,.496]]:
  var x=detail[0]
  var y=detail[1]
  var w=detail[2]
  var height=detail[3]
  h.piece(x,y,.067,w+.224,height+.226,.197,stone)
  h.piece(x,y,.184,w,height,.089,h.d.glass)
  h.piece(x,y+height*.5+.107,.153,w+.349,.103,.293,stone)
  for n in 4:h.piece(x+(n-1.5)*w*.218,y,.234,.031,height,.032,iron)
  for n in 3:h.piece(x,y+(n-1)*height*.262,.243,w,.028,.034,iron)
 for y in [5.26]:
  h.piece(10.084,y,.086,.847,1.182,.135,stone)
  h.piece(10.084,y,.174,.652,1.06,.105,h.d.glass)
  for j in 3:h.piece(9.914+j*.17,y,.247,.043,1.085,.042,iron)
 var plaque=Label3D.new()
 plaque.text="MUZEUM"
 plaque.font_size=96
 plaque.pixel_size=.0031
 plaque.outline_size=0
 plaque.modulate=Color("302619")
 h.d.add_child(plaque)
 plaque.transform=facade*Transform3D(Basis.IDENTITY,Vector3(10.084,3.951,.139))
 east_return(h,lime)
 north_elevation(h,lime,rear)
 preload("res://v660/hall_crest.gd").new().build(h,rear)

# D7D1, southern projection. The two endpoints of the measured facade are
# (248.515,-74.968) and (254.765,-77.508), 3.34 and 3.24 m forward of the
# long wall. A closed volume and three elevations keep the joint watertight.
static func east_return(h,lime):
 var run=Vector2(6.25,2.54).length()
 var depth=3.39
 var frame=Transform3D(Basis(Vector3.UP,atan2(2.54,6.25)),Vector3(248.515,6.47157,-74.968))
 h.yaw=atan2(2.54,6.25)
 h.frame=frame.basis
 h.base=frame.origin
 var brick=h.brick
 var stone=h.d.material("b49875",.81)
 var chalk=h.d.material("eee4d0",.86)
 var ash=h.d.material("42332d",.73)
 var iron=h.d.metal
 var lip=h.d.material("8c4a36",.89)
 var copper=h.d.material("504337",.529,.29)
 var width=run*.5
 h.piece(width,4.027,-depth*.5,run,9.276,depth,lime)
 h.d.barrier(frame*Vector3(width,3.8,-depth*.5),Vector3(run,9.08,depth)).rotation.y=h.yaw
 h.piece(width,.157,.028,run,.374,.074,stone)
 plinth(h,.0,run,.074)
 for i in 2:
  var x=4.427-.351*i
  var y=1.992+4.487*i
  var w=.991+.372*i
  var height=2.017+.47*i
  h.piece(x,y,.037,w+.354,height+.351,.14,stone)
  h.piece(x,y,.113,w+.217,height+.219,.104,chalk)
  h.piece(x,y,.168,w+.069,height+.088,.062,ash)
  h.piece(x,y,.205,w,height,.035,h.d.glass)
  h.piece(x,y,.247,.057,height,.054,ash)
  h.piece(x,y+.281,.243,w,.054,.041,ash)
  for n in 7:h.piece(x+(n-3)*w*.15,y,.288,.033,height+.036,.033,iron)
  for n in 5:h.piece(x,y+(n-2)*height*.197,.289,w+.012,.033,.036,iron)
  for side in [-1,1]:
   h.piece(x+side*(w*.5+.108),y,.184,.078,height+.268,.134,chalk)
   h.piece(x,y+side*(height*.5+.127),.191,w+.336,.119,.193,chalk)
  if i==1:
   h.piece(x,7.991,.126,2.026,.108,.392,stone)
   h.piece(x,8.094,.171,2.21,.113,.491,chalk)
  else:
   for n in 6:h.piece(x+(n-2.5)*.177,y+.171,.34,.069,.069,.097,iron,PI*.25)
 h.piece(width,10.81,-depth*.5-.117,run,4.59,depth-.232,brick)
 # Long horizontal brick courses trace the two exterior corners continuously.
 for spec in [[8.662,.123,.093],[8.788,.087,.191],[12.984,.161,.115],[13.164,.167,.214],[13.306,.13,.295]]:
  h.piece(width,spec[0],-depth*.5,run+spec[2]*2.,spec[1],depth+spec[2]*2.,lip)
 h.piece(width,13.418,-depth*.5,run+.56,.082,depth+.56,copper)
 for j in 2:
  var x=width*(j+.5)
  for side in [-1,1]:
   h.piece(x+side*(width*.25+.624),10.893,-.074,width*.5-1.246,4.218,.258,brick)
   h.piece(x+side*1.257,10.109,.078,.115,2.574,.172,brick)
  for i in 36:
   var dx=2.5/36.
   var off=(i-17.5)*dx
   var y=11.42+sqrt(maxf(0.,1.558-off*off))
   h.piece(x+off,(13.029+y)*.5,-.076,dx+.001,13.029-y,.263,brick)
  h.hoop(x,11.419,.094,1.252,.148,brick,.0,PI)
  h.piece(x,11.709,-.211,.219,.219,.069,iron)
 h.hoop(width,11.472,.119,.194,.071,lip)
 h.piece(width,11.471,.071,.288,.296,.086,ash)
 for j in 3:
  var x=.04+(run-.08)*.5*j
  for s in [-1,1]:
   if (j==0 and s<0) or (j==2 and s>0):continue
   h.hoop(x+s*.551,13.742,.142,.176,.082,brick)
   h.piece(x+s*.781,13.614,-.014,1.57,.196,.413,brick,-s*.208)
  h.piece(x,13.662,-.018,.529,.471,.56,brick)
  h.piece(x,13.929,-.016,.656,.137,.643,lip)
  if j==1:
   h.piece(x,14.187,.013,.381,.443,.481,stone)
   h.piece(x,14.417,.014,.489,.097,.509,stone)
   h.piece(x,14.178,.294,.117,.244,.13,chalk)
   for s in [-1,1]:
    h.piece(x+s*.109,14.268,.294,.163,.061,.092,ash,s*.263)
    h.hoop(x+s*.191,14.297,.234,.091,.042,chalk)
  else:
   h.piece(x,14.153,.014,.337,.381,.347,stone)
   for n in 6:h.piece(x,14.315+.076*n,.016,.278-.044*n,.088,.278-.044*n,chalk)
   h.piece(x,14.256,.006,.398,.089,.395,lip)
 # The lateral wall returns to the original roof plane beside the stairs.
 for s in [-1,1]:
  h.yaw=atan2(2.54,6.25)+s*PI*.5
  h.frame=Basis(Vector3.UP,h.yaw)
  h.base=frame*Vector3(width+s*width,0.,-depth*.5)
  for sign0 in [-1,1]:
   h.piece(sign0*1.159,10.115,.067,.112,2.499,.143,brick)
   h.hoop(sign0*.613,13.694,.082,.171,.087,brick)
   h.piece(sign0*.839,13.591,-.036,1.722,.146,.414,brick,sign0*.166)
  h.hoop(0.,11.385,.062,1.161,.123,brick,.0,PI)
  h.piece(0.,11.732,.041,.199,.204,.107,lip)
  h.piece(0.,.157,.034,depth,.36,.076,stone)
  plinth(h,-depth*.5,depth*.5,.082)
 print("TW_HALL_RETURN ",frame.origin," ",frame*Vector3(run,0.,0.))


static func plinth(h,a,b,z):
 var count=ceili((b-a)/.471)
 var width=(b-a)/count
 var ash=h.d.material("42332d",.73)
 for k in count:
  h.piece(a+(k+.5)*width,.137,z,width-.01,.309,.093,ash)


# North elevation from Ratusz_w_Tarnowie1.jpg and the surveyed wall.
# The furthest bay is plastered over, with a square brick witness to its
# left. The first bay at the opposite end keeps a blind stone surround.
static func north_elevation(h,lime,rear):
 h.base=rear.origin
 h.frame=rear.basis
 h.yaw=atan2(-10.23,-25.43)
 var reveal=h.d.material("8c7762",.89)
 var ash=h.d.material("dbc8a7",.81)
 var grille=h.d.material("302a24",.54,.48)
 var width=Vector2(25.43,10.23).length()
 h.piece(width*.9,6.492,-.052,1.923,3.319,.123,lime)
 h.piece(width*.9-1.024,5.336,.026,1.981,2.411,.044,h.brick)
 for i in 18:
  var t=(i+.5)*PI/18.
  h.piece(width*.9-1.024+.72*cos(t),5.429+.72*sin(t),.056,.191,.116,.032,h.brick,t)
 for row in [[.726,7.631,.287,.707],[width-.866,7.68,.478,.694],[width-3.891,3.154,.285,.28]]:
  h.piece(row[0],row[1],.026,row[2]+.113,row[3]+.106,.069,reveal)
  h.piece(row[0],row[1],.078,row[2],row[3],.062,grille)
  for s in [-1,1]:h.piece(row[0]+s*row[2]*.217,row[1],.119,.022,row[3],.032,h.aged)
 for i in 3:
  var x=width*(.1+.2*i)
  if i==0:h.piece(x,6.482,-.044,1.343,2.504,.088,lime)
  for side in [-1,1]:
   h.piece(x+side*.746,6.48,.064,.148,2.543,.189,reveal)
   h.piece(x+side*.761,6.48,.142,.094,2.561,.117,ash)
  h.piece(x,5.196,.134,1.806,.117,.375,h.stone)
  h.piece(x,7.792,.074,1.744,.244,.268,reveal)
  for k in 3:h.piece(x,7.881+.063*k,.172,1.819+.114*k,.072,.314+.075*k,ash if k!=1 else h.stone)
  if i>0:
   for j in 5:h.piece(x+(j-2)*.231,6.468,.021,.027,2.376,.043,grille)
   for j in 6:h.piece(x,5.484+j*.392,.023,1.274,.027,.039,grille)
 for u in [.09,.36,.56]:
  var x=width*u
  for side in [-1,1]:
   h.piece(x+side*.609,2.19,.128,.053,2.19,.056,grille)
   for j in 5:
    var cx=x+side*(.061+.117*j)
    h.piece(cx,2.231,.131,.026,2.122,.049,grille)
    h.hoop(cx,3.382,.159,.061,.022,grille)
    h.piece(cx,3.438,.147,.027,.177,.038,grille)
  for j in 8:h.piece(x,1.144+j*.308,.149,1.258,.033,.036,grille)
  for j in 7:h.hoop(x+(j-3)*.153,3.521+.139*(1.-absf(j-3)/3.),.135,.083,.026,grille)
 for k in 3:h.piece(width*.5,8.448+.096*k,.061,width,.097,.192+.104*k,ash)
 plinth(h,.0,width,.115)
 h.base=Vector3(232.175,6.47157,-85.438)
 h.yaw=atan2(.365,.931)+PI
 h.frame=Basis(Vector3.UP,h.yaw)
 # Enclose the actual projecting brick tower, down to its stone socle.
 # The north market wall behind it belongs to the main hall.
 var tower=h.d.barrier(h.base+h.frame*Vector3(0.,5.72,.92),Vector3(4.406,12.58,2.566))
 tower.rotation.y=h.yaw
 tower.name="HallTowerCore"
 tower.set_meta("address","Rynek/Town Hall D7D1")
 for y in [1.451,5.453]:
  h.piece(0.,y,2.219,.391,.68,.054,grille)
  for side in [-1,1]:
   h.piece(side*.102,y+.414,2.223,.238,.189,.058,grille,-side*.693)
   h.piece(side*.228,y,2.257,.082,.691,.117,h.brick)
   h.piece(side*.137,y+.446,2.262,.353,.094,.101,h.brick,-side*.693)
   if y>3.:h.piece(side*.079,y,2.266,.027,.694,.029,reveal)
  h.piece(0.,y-.376,2.247,.508,.077,.131,h.stone)
 for y in [12.034,13.368]:
  h.piece(.0,y,2.253,4.594,.137,.201,h.brick)
 h.piece(.0,.245,2.28,4.695,.537,.426,reveal)
 h.piece(.0,.542,2.393,4.806,.094,.482,h.stone)
