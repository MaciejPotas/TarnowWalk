extends RefCounted

# Shelter details after the Krakowska-Planty photograph (wezel0.jpg).
# OSM 2110437637 locates the stop, not the corners of its glass panels.
const Ground=preload("res://v660/promenade.gd")
var d
var origin
var axes
var yaw

func paving():
 # The masked DEM has two legacy roof returns inside the old booth.
 # Ground physics here uses the original Krakowska surface. Interpolate
 # the two unused samples locally, then restore the survey untouched.
 var saved={}
 for x in [-668,-665]:
  var at=3*((454-d.Z)*d.W+x-d.X)
  var base=(d.height(x,453)+d.height(x,455))*.5
  if d.data[at+2]<0. and d.data[at]-base>2.5:
   saved[at]=d.data[at]
   d.data[at]=base
 var surface=SurfaceTool.new()
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 for row in 33:
  for j in 126:
   var uv=Vector2(-15.+.2*j,-1.6+.2*row)
   var p=origin+axes*Vector3(uv.x,0.,uv.y)
   var y=Ground.floor_sample(d,p)+.064
   if uv.y>4.:
    y=maxf(y,Ground.floor_sample(d,origin+axes*Vector3(uv.x,0.,4.))+.064)
   surface.set_uv(uv)
   surface.set_normal(Vector3.UP)
   surface.add_vertex(Vector3(uv.x,y-origin.y,uv.y))
   if j and row:
    var k=row*126+j
    for i in [k-127,k-126,k,k-127,k,k-1]:surface.add_index(i)
 for at in saved:d.data[at]=saved[at]
 var material=ShaderMaterial.new()
 material.shader=preload("res://v660/planty_paving.gdshader")
 material.set_shader_parameter("powder",d.a.detail.fields.powder)
 d.roof_materials.append(material)
 var walk=MeshInstance3D.new()
 walk.mesh=surface.commit()
 walk.material_override=material
 walk.name="PlantyPavement"
 walk.transform=Transform3D(axes,origin)
 walk.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 walk.visibility_range_end=110.
 d.add_child(walk)

func part(x,y,z,w,h,b,m,tint=Color.WHITE):
 d.box(origin+axes*Vector3(x,y,z),Vector3(w,h,b),m,yaw,tint)

func wall(key,x,y,z,w,h,b):
 var body=d.barrier(origin+axes*Vector3(x,y,z),Vector3(w,h,b))
 body.name="Planty"+key
 body.rotation.y=yaw

func build(kiosk):
 d=kiosk.d
 axes=kiosk.orient
 yaw=kiosk.YAW
 origin=kiosk.origin
 paving()
 origin+=axes*Vector3(-8.,0.,1.16)
 origin.y=Ground.floor_sample(d,origin)+.064
 var alu=d.material("a4aaad",.34,.47)
 var pane=d.material("ffffff",.137,.22)
 pane.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 pane.albedo_color=Color(.49,.69,.73,.265)
 pane.cull_mode=BaseMaterial3D.CULL_BACK
 var cap=d.material("abbec1",.29,.21)
 for i in 5:
  var x=(i-2)*1.13
  part(x,1.128,0.,.079,2.4,.103,alu)
  part(x,.097,0.,.123,.192,.141,kiosk.steel)
  part(x,2.348,.766,.061,.075,1.71,alu)
  if i==4:continue
  part(x+.565,1.19,0.,1.062,1.945,.018,pane)
  part(x+.565,2.342,.769,1.101,.031,1.645,cap)
  for y in [.21,2.18]:part(x+.565,y,0.,1.081,.052,.066,alu)
  for j in 6:part(x+.146+j*.167,1.383,.013,.081,.028,.004,kiosk.finish)
 part(0.,2.253,0.,4.59,.131,.119,alu)
 part(0.,2.341,1.603,4.617,.091,.086,alu)
 for side in [-1,1]:
  var x=side*2.26
  part(x,1.14,1.454,.089,2.395,.084,alu)
  part(x,1.206,.733,.02,1.974,1.376,pane)
  for y in [.213,2.197]:part(x,y,.723,.062,.059,1.427,alu)
  wall("Left" if side<0 else "Right",x,1.135,.725,.091,2.41,1.54)
 wall("Back",0.,1.135,0.,4.58,2.41,.109)
 wall("Roof",0.,2.35,.76,4.61,.083,1.71)
 # End display with graphic blocks only, no current line or timetable data.
 part(-2.234,1.27,.741,.066,1.651,1.12,alu)
 part(-2.193,1.27,.741,.018,1.563,1.041,kiosk.finish)
 for i in 4:
  part(-2.181,1.859-.342*i,.737,.008,.047,.951,kiosk.navy)
  part(-2.18,1.697-.342*i,.442,.011,.217,.34,cap)
  for j in 5:part(-2.18,1.78-.342*i-.041*j,.933,.01,.009,.482,kiosk.steel)
 part(.41,2.186,1.591,2.04,.22,.076,kiosk.finish)
 for y in [2.068,2.305]:part(.41,y,1.591,2.106,.031,.112,alu)
 var label=Label3D.new()
 label.text="KRAKOWSKA - PLANTY"
 label.modulate=Color("16437a")
 label.font_size=72
 label.pixel_size=.145/72.
 label.outline_size=0
 label.rotation.y=yaw
 label.position=origin+axes*Vector3(.41,2.186,1.636)
 label.visibility_range_end=56.
 d.add_child(label)
 for x in [-1.34,0.,1.34]:
  part(x,.188,.384,.087,.48,.087,alu)
  part(x,.421,.379,.078,.073,.509,alu)
  part(x,.69,.18,.063,.563,.063,alu)
 for i in 5:
  part(0.,.478,.194+.093*i,3.376,.043,.082,kiosk.wood,Color("ae7541"))
  if i<3:part(0.,.707+i*.106,.226,3.376,.091,.043,kiosk.wood,Color("be8040"))
 wall("Bench",0.,.465,.381,3.38,1.026,.513)
 part(-3.04,.319,1.244,.453,.72,.453,d.material("807969",.89))
 part(-3.04,.676,1.244,.401,.024,.401,kiosk.steel)
 for i in [-1,1]:
  part(-3.04+.213*i,.698,1.244,.032,.048,.464,alu)
  part(-3.04,.698,1.244+.213*i,.408,.048,.032,alu)
 wall("Bin",-3.04,.318,1.244,.46,.802,.46)

static func inspect(space,d):
 var booth=d.get_node("Lot_osm-1570125472")
 var tr=booth.global_transform.translated(Vector3.DOWN*1.345)
 var q=PhysicsRayQueryParameters3D.new()
 q.collision_mask=1
 var walk=d.get_node("PlantyPavement")
 var verts=walk.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
 var worst=0.
 var low=INF
 var high=-INF
 for k in verts.size():
  var y=walk.to_global(verts[k]).y
  low=minf(low,y)
  high=maxf(high,y)
  if k%126:worst=maxf(worst,absf(verts[k].y-verts[k-1].y))
  if k>=126:worst=maxf(worst,absf(verts[k].y-verts[k-126].y))
 print("TW660 Planty vertices ",JSON.stringify([verts.size(),low,high,worst]))
 var contacts=[]
 for pair in [[[-8.,1.,.52],[-8.,1.,1.4]],[[-8.,.44,2.32],[-8.,.44,1.28]],[[-8.,1.,2.],[-8.,2.7,2.]],[[-11.04,1.43,2.4],[-11.04,.22,2.4]],[[-10.8,1.,2.],[-9.8,1.,2.]],[[-5.21,1.,2.],[-6.4,1.,2.]]]:
  q.from=tr*Vector3(pair[0][0],pair[0][1],pair[0][2])
  q.to=tr*Vector3(pair[1][0],pair[1][1],pair[1][2])
  var hit=space.intersect_ray(q)
  contacts.append(str(hit.collider.name) if hit else "")
 var readings=[]
 for path in [[-12.,4.1,6.,4.1],[-12.,4.58,6.,4.58],[-9.,4.,-9.,2.1],[-8.,4.,-8.,2.1],[-7.,4.,-7.,2.1],[2.65,4.,2.65,.3],[0.,4.,0.,1.35]]:
  var a=tr*Vector3(path[0],0.,path[1])
  var b=tr*Vector3(path[2],0.,path[3])
  var blocks=[]
  var floor_points=[]
  for y in [.28,1.1,1.84]:
   q.from=a+Vector3.UP*y
   q.to=b+Vector3.UP*y
   var hit=space.intersect_ray(q)
   blocks.append(str(hit.collider.name) if hit else "")
  for j in 41:
   var p=a.lerp(b,j/40.)
   q.from=p+Vector3.UP*.25
   q.to=p-Vector3.UP*.31
   var hit=space.intersect_ray(q)
   var local=walk.to_local(p)
   var u=(local.x+15.)*5.
   var v=(local.z+1.6)*5.
   var k=floori(u)+126*floori(v)
   var dx=u-floorf(u)
   var dz=v-floorf(v)
   var drawn=verts[k]*(1.-maxf(dx,dz))+verts[k+127]*minf(dx,dz)+verts[k+1]*maxf(dx-dz,0.)+verts[k+126]*maxf(dz-dx,0.)
   floor_points.append([hit.position.y,hit.normal.y,walk.to_global(drawn).y-hit.position.y] if hit else null)
  readings.append([blocks,floor_points])
 print("TW660 Planty stop ",JSON.stringify([contacts,readings]))
