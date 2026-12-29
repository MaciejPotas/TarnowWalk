extends RefCounted

# A separate pen drawing in the gable's local plane. The broken skyline,
# double enceinte, foreground road and Leliwa follow the view of Tarnow in 1644.
var vertices=PackedVector3Array()
var rng=RandomNumberGenerator.new()
var roofs=0
var towers=0
func stroke(x,y,u,v,t=.022):
 var p=Vector2(x,y)
 var q=Vector2(u,v)
 var n=(q-p).normalized().orthogonal()*t*.5
 for r in [p-n,p+n,q+n,p-n,q+n,q-n]:
  vertices.append(Vector3(-9.284,r.y,7.211-r.x))
func arc(x,y,a,b,start=0.,finish=TAU,t=.021):
 var steps=maxi(8,ceili(24.*absf(finish-start)/TAU))
 for i in steps:
  var r=lerpf(start,finish,float(i)/steps)
  var s=lerpf(start,finish,float(i+1)/steps)
  stroke(x+a*cos(r),y+b*sin(r),x+a*cos(s),y+b*sin(s),t)
func window(x,y,h):
 for s in [-1,1]:stroke(x+s*.033,y,x+s*.033,y+h,.026)
 arc(x,y+h,.034,.057,0.,PI,.027)
func cottage(x,y,w,h,roof):
 roofs+=1
 var crest=y+h
 var b=x+w
 var peak=crest+roof
 var m=x+w*.31
 stroke(x,y,x,crest)
 stroke(x,crest,m,peak)
 stroke(m,peak,x+w*.609,crest)
 stroke(m,peak,x+w*.827,peak)
 stroke(x+w*.827,peak,b,crest)
 stroke(b,crest,b,y)
 stroke(x,crest,b,crest)
 stroke(x+w*.609,y,x+w*.609,crest)
 stroke(x,y,b,y)
 stroke(m,crest+.03,m,crest+.109,.042)
 for j in 3:
  var d=j*w*.115
  stroke(x+w*.446+d,peak-.03,x+w*.637+d,crest+.023,.011)
 for j in 2:
  var c=x+w*(.19+j*.221)
  stroke(c,y+h*.32,c,y+h*.73,.039)
 if w>.46:stroke(x+.784*w,y+h*.22,x+.784*w,y+h*.63,.052)
func turret(x,y,w,h,r,style):
 towers+=1
 var b=y+h
 for s in [-1,1]:
  var a=x+w*s
  stroke(a,y,a,b,.032)
  stroke(a+.052*s,b,x,b+r,.029)
  stroke(a-.071*s,b,x,b+r-.225,.014)
  window(x+.47*w*s,b-.44,.208)
  if style==2:
   stroke(a,b-.66,x+s*w*1.227,b-.56)
   stroke(x+s*w*1.227,b-.56,x+s*w*1.227,b-.38)
  if style==1:
   stroke(a,b-.012,a,b+.383,.031)
   stroke(a-.121,b+.383,a,b+.711)
   stroke(a+.121,b+.383,a,b+.711)
   stroke(a,b+.711,a,b+.89,.022)
 for k in [0.,-.113,-.652]:
  stroke(x-w*1.123,b+k,x+w*1.123,b+k,.024)
 for j in int(h/.165):
  var y0=y+.113+j*.165
  stroke(x-w+.017,y0,x-w+.094+.032*(j%3),y0+.059,.013)
 stroke(x,b+r,x,b+r+.476,.026)
 if style==2:arc(x,b+r+.233,.069,.092)
 else:stroke(x-.125,b+r+.29,x+.125,b+r+.29,.025)
func wall(x):
 return 8.311+.065*x*x+.063*sin(x*1.88)
func arms():
 var x=4.83
 var y=6.473
 for s in [-1,1]:
  stroke(x,y-.548,x+s*.423,y-.271,.033)
  stroke(x+s*.423,y-.271,x+s*.456,y+.355,.033)
  stroke(x+s*.456,y+.355,x,y+.42,.033)
  for j in 5:
   var z=x+s*(.505+.072*sin(j*1.11))
   arc(z,y-.432+.211*j,.104,.159,-.82*PI,.76*PI,.019)
   stroke(z,y-.477+.211*j,z+s*.147,y-.565+.211*j,.016)
  stroke(x+s*.26,y+.46,x+s*.39,y+.657)
  stroke(x+s*.39,y+.657,x,y+.55)
  stroke(x+s*.162,y+.62,x,y+.849)
 arc(x,y+.002,.329,.313,PI,TAU,.038)
 arc(x,y+.025,.274,.243,PI,TAU,.021)
 for i in 12:
  var a=PI*i/6.
  var b=PI*(i+1)/6.
  var r=.193 if i%2==0 else .087
  var q=.087 if i%2==0 else .193
  stroke(x+r*sin(a),y+.078+r*cos(a),x+q*sin(b),y+.078+q*cos(b),.028)
func draw_city():
 rng.seed=1644
 # Different church and civic silhouettes, with the highest spire off centre.
 turret(-2.844,10.725,.317,1.52,1.025,0)
 turret(-1.616,10.385,.424,2.073,1.796,1)
 turret(-.846,10.351,.18,1.17,.622,0)
 turret(.57,10.293,.362,2.53,1.087,2)
 turret(2.237,10.532,.249,1.526,.742,2)
 turret(3.128,10.779,.206,.823,.63,0)
 for j in 4:
  var x=.935+.256*j
  stroke(x,11.774,x,12.038)
  stroke(x,12.038,x+.151,12.038)
  stroke(x+.151,12.038,x+.151,11.774)
  stroke(x,11.774,x+.26,11.774)
  window(x+.083,11.098,.214)
 stroke(.936,10.717,.936,11.773)
 stroke(1.945,10.741,1.945,11.773)
 stroke(.892,11.613,1.969,11.613)
 for j in 4:
  var x=-5.378+j*.422
  var bound=5.28-j*.452
  while x<bound-.38:
   var w=minf(bound-x,rng.randf_range(.395,.886))
   var y=wall(x+w*.5)+.478+j*.612+rng.randf_range(-.069,.122)
   if not (j>=2 and (absf(x+w*.5+1.6)<.47 or absf(x+w*.5-.57)<.414)):
    cottage(x,y,w,rng.randf_range(.245,.428),rng.randf_range(.144,.372))
   x+=w+.023
 for j in 58:
  var x=-5.54+j*.191
  var y=wall(x)
  var b=wall(x+.191)
  if absf(x+.494)<.542:continue
  for k in [0.,.11,.446,-.605,-.793,-.917,-1.082]:
   stroke(x,y+k,x+.191,b+k,.024 if k==-.793 else .016)
  if j%2==0:
   stroke(x,y-.564,x,y-.248)
   stroke(x,y-.248,x+.181,b-.248)
   stroke(x+.181,b-.248,x+.181,b-.56)
   stroke(x+.05,y+.222,x+.05,y+.31,.051)
  if j%3!=1:stroke(x,y-1.11,x+.102,y-1.334,.012)
 turret(-.424,7.312,.413,1.381,.858,0)
 for s in [-1,1]:
  stroke(-.424+s*.209,7.312,-.424+s*.209,7.728,.044)
  stroke(-.424+s*.152,7.315,-.727+s*.332,6.311)
  stroke(-.727+s*.332,6.311,-1.615+s*.542,5.673)
 arc(-.424,7.728,.21,.272,0.,PI,.041)
 for j in 14:
  var x=-4.907+j*.626
  if absf(x+.948)<.921:continue
  cottage(x,6.04+.052*x*x,.536,rng.randf_range(.277,.49),.298)
 for j in 63:
  var x=rng.randf_range(-5.369,5.369)
  var y=6.25+.045*x*x+rng.randf_range(-.37,.338)
  if absf(x+.972)<.523 or x>4.:continue
  stroke(x,y,x-.302,y-.071,.012)
 arms()
func build(plaza):
 draw_city()
 var arrays=[]
 arrays.resize(Mesh.ARRAY_MAX)
 arrays[Mesh.ARRAY_VERTEX]=vertices
 var normals=PackedVector3Array()
 normals.resize(vertices.size())
 normals.fill(Vector3.RIGHT)
 arrays[Mesh.ARRAY_NORMAL]=normals
 var ink=plaza.d.material("3d332b",.94)
 ink.cull_mode=BaseMaterial3D.CULL_DISABLED
 var mesh=ArrayMesh.new()
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
 mesh.surface_set_material(0,ink)
 var panel=MeshInstance3D.new()
 panel.name="Bernardynska1644"
 panel.mesh=mesh
 panel.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 plaza.d.add_child(panel)
 panel.transform=Transform3D(plaza.axis,plaza.origin)
 var glass=plaza.d.material("86b6bc",.14)
 glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 glass.albedo_color=Color(.47,.697,.739,.213)
 glass.cull_mode=BaseMaterial3D.CULL_DISABLED
 for j in 9:
  var z=2.031+.973*(j+.5)
  var y=plaza.grade(-8.689,z)
  plaza.block(-8.724,(y+4.613)*.5,z,.027,4.613-y,.835,glass)
  plaza.block(-9.003,4.941,z,1.258,.033,.931,glass)
  for level in [y+.142,4.512]:
   plaza.block(-8.706,level,z,.051,.035,.845,plaza.steel)
 print("TW660 Bernardynska ",JSON.stringify([towers,roofs,vertices.size()/6,9,9]))
