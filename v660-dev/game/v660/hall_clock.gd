extends RefCounted

# Reference for the projecting frame, light chapters and the hand ornaments:
# https://www.rmfclassic.pl/scratch/classic2013/static-images/7f/43a5a695915a9421.jpg
# The existing hands and the Roman dial stay in their surveyed planes.
# Use the vertices of each dial so both sides follow the actual tower.
var tool=SurfaceTool.new()
var centre=Vector3.ZERO
var right=Vector3.RIGHT
var normal=Vector3.BACK
const BRASS=Color("dfb46b")
const LIGHT=Color("ffe2a1")
const EDGE=Color("765333")
const BLACK=Color("302e2f")
const STONE=Color("cdbca3")

func vertex(p,depth,tone):
 tool.set_color(tone)
 tool.set_normal(normal)
 tool.add_vertex(centre+right*p.x+Vector3.UP*p.y+normal*depth)

func quad(a,b,c,d,near_depth,far_depth,tone,shade):
 vertex(a,near_depth,tone)
 vertex(b,near_depth,tone)
 vertex(c,far_depth,shade)
 vertex(a,near_depth,tone)
 vertex(c,far_depth,shade)
 vertex(d,far_depth,shade)

func frame(w,h,inner_w,inner_h,z0,z1,tone):
 var outer=[Vector2(-w,h),Vector2(w,h),Vector2(w,-h),Vector2(-w,-h)]
 var inner=[Vector2(-inner_w,inner_h),Vector2(inner_w,inner_h),Vector2(inner_w,-inner_h),Vector2(-inner_w,-inner_h)]
 for i in 4:
  var side=tone.darkened([.15,.0,.08,.28][i])
  quad(outer[i-1],outer[i],inner[i],inner[i-1],z0,z1,side,side.darkened(.07))

func band(r,width,z,tone):
 for i in 80:
  var a=Vector2.UP.rotated(TAU*i/80.)
  var b=Vector2.UP.rotated(TAU*(i+1)/80.)
  quad(a*r,b*r,b*(r-width),a*(r-width),z,z+.006,tone,tone.darkened(.18))

func leaf(direction,start,peak,finish,half,z):
 var side=direction.orthogonal()*half
 var a=direction*start
 var b=direction*peak
 var c=direction*finish
 for sign_x in [-1,1]:
  var shade=LIGHT if sign_x==1 else BRASS
  vertex(a,z,EDGE)
  vertex(b+side*sign_x,z,shade)
  vertex(b,z+.018,LIGHT)
  vertex(b,z+.018,LIGHT)
  vertex(b+side*sign_x,z,shade)
  vertex(c,z,BRASS)

func hand(angle,length,z):
 var axis=Vector2(0.,1.).rotated(-angle)
 var side=axis.orthogonal()
 var a=axis*(-.34)
 var b=axis*length
 quad(a-side*.022,a+side*.022,b+side*.014,b-side*.014,z,z,BLACK,EDGE)
 leaf(axis,length-.245,length-.115,length+.043,.055,z+.008)
 leaf(-axis,.114,.258,.401,.067,z+.008)

func face(points,start):
 centre=(points[start]+points[start+1])*.5
 right=(points[start+2]-points[start]).normalized()
 normal=right.cross(Vector3.UP).normalized()
 frame(1.126,1.26,1.085,1.218,-.014,.054,STONE)
 frame(1.085,1.218,1.041,1.167,.054,.013,Color("98846d"))
 band(.966,.021,.009,BRASS)
 band(.586,.014,.009,LIGHT)
 for i in 12:
  var direction=Vector2.UP.rotated(TAU*(i+.5)/12.)
  leaf(direction,.656,.741,.833,.019,.014)
 # Align with the two hands already present on both facades.
 hand(.674,.777,.084)
 hand(-.948,.448,.119)
 band(.102,.055,.156,EDGE)
 band(.079,.067,.174,LIGHT)

func build(d,hall,mesh):
 tool.begin(Mesh.PRIMITIVE_TRIANGLES)
 for slot in mesh.get_surface_count():
  if mesh.surface_get_material(slot).resource_name!="tower dial":continue
  var points=hall.global_transform*mesh.surface_get_arrays(slot)[Mesh.ARRAY_VERTEX]
  if points.size()!=8:
   push_error("Unexpected town hall dial geometry")
   return
  face(points,0)
  face(points,4)
  var mat=StandardMaterial3D.new()
  mat.resource_name="Hall clock relief"
  mat.vertex_color_use_as_albedo=true
  mat.cull_mode=BaseMaterial3D.CULL_DISABLED
  mat.roughness=.54
  mat.metallic=.18
  tool.set_material(mat)
  var pair=MeshInstance3D.new()
  pair.name="HallDials"
  pair.mesh=tool.commit()
  pair.visibility_range_end=108.
  pair.visibility_range_end_margin=8.
  d.add_child(pair)
  return
 push_error("Missing town hall dial")
