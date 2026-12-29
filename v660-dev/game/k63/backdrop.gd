extends RefCounted

# Endpoints follow the existing Survey walls. The window patterns are illustrative.
# Keep one surface per wall so the renderer can cull each elevation independently.
const WALLS=[
 [-556.64,236.83,-526.39,236.28,-12.28,14.7,9,4,0],
 [-526.39,236.28,-526.68,207.15,-12.28,14.7,8,4,0],
 [-526.68,207.15,-526.78,198.35,-12.28,14.7,2,4,0],
 [-573.70,257.30,-559.64,253.46,-13.66,13.4,5,3,1],
 [-559.64,253.46,-562.97,241.45,-13.66,12.5,4,3,1],
 [-445.11,386.21,-457.54,389.23,-12.58,12.6,4,3,2],
 [-457.54,389.23,-452.96,408.00,-12.58,12.6,6,3,2],
 [-473.68,379.84,-485.11,382.91,-11.90,3.8,4,1,1],
 [-485.11,382.91,-482.17,393.85,-11.90,3.8,3,1,1],
 [-470.74,390.78,-473.68,379.84,-11.90,3.8,3,1,1]
]
const GLASS=[Color("405364"),Color("56636a"),Color("36434a"),Color("796857"),Color("566876")]
static func quad(st,a,b,c,d,color):
 st.set_color(color)
 st.set_normal((c-a).cross(b-a).normalized())
 var points=[a,b,c,d]
 var coords=[Vector2.DOWN,Vector2.ZERO,Vector2.RIGHT,Vector2.ONE]
 for j in [0,1,2,0,2,3]:
  st.set_uv(coords[j])
  st.add_vertex(points[j])

static func panel(st,x,y,w,h,z,color,depth=0.0):
 var a=Vector3(x-w*.5,y-h*.5,z)
 var b=a+Vector3.UP*h
 var c=b+Vector3.RIGHT*w
 var d=a+Vector3.RIGHT*w
 quad(st,a,b,c,d,color)
 if depth>0:
  var back=Vector3.FORWARD*depth
  quad(st,b,b+back,c+back,c,color.lightened(.09))
  quad(st,d,d+back,a+back,a,color.darkened(.32))
  quad(st,a,a+back,b+back,b,color.darkened(.15))
  quad(st,c,c+back,d+back,d,color.darkened(.15))

static func apply(_world,folder):
 var mat=StandardMaterial3D.new()
 mat.vertex_color_use_as_albedo=true
 mat.vertex_color_is_srgb=true
 mat.roughness=.85
 for id in WALLS.size():
  # E9B5 now uses the surveyed service court and a raised roof. Its
  # three former facades are 5.2 metres below the new floor datum.
  # E9B7 now starts at -6.30. The upper panes of the old three-storey
  # layout cut its two-storey facade and the plinth on the north and west.
  if id in [5,6,7,8,9] and not "--baseline-geometry" in OS.get_cmdline_user_args():continue
  var row=WALLS[id]
  var origin=Vector3(row[0],row[4],row[1])
  var axis=Vector3(row[2],row[4],row[3])-origin
  var w=axis.length()
  var h=row[5]
  var pitch=(h-1.0)/row[7]
  var style=row[8]
  var stone=[Color("d6c9b0"),Color("c7baa6"),Color("e1d4c2")][style]
  var frame=[Color("b8ad96"),Color("795644"),Color("eee3cb")][style]
  var st=SurfaceTool.new()
  st.begin(Mesh.PRIMITIVE_TRIANGLES)
  st.set_uv2(Vector2.ZERO)
  panel(st,w*.5,.59,w,1.18,.06,stone.darkened(.39),.072)
  panel(st,w*.5,h-.36,w,.38,.07,stone.darkened(.18),.08)
  panel(st,w*.5,h-.11,w,.2,.29,stone,.31)
  if row[7]>1:panel(st,w*.5,1.0+pitch,w,.16,.17,stone,.19)
  for floor_id in row[7]:
   for i in row[6]:
    var x=(i+.5)*w/row[6]
    var y=1.0+pitch*(floor_id+.52)
    var width=[1.54,1.22,1.42][style]
    var height=minf(2.06,pitch*.61)
    var shade=GLASS[(id*3+i*7+floor_id*3+i*floor_id)%GLASS.size()]
    panel(st,x,y,width+.32,height+.29,.064,stone,.075)
    panel(st,x,y,width+.12,height+.12,.09,Color("3c3836"))
    panel(st,x,y,width,height,.115,frame)
    var seed=1+posmod(59*id+29*i+37*floor_id+11*i*floor_id,97)
    st.set_uv2(Vector2(1,seed/98.))
    panel(st,x,y,width-.16,height-.16,.14,shade)
    st.set_uv2(Vector2.ZERO)
    panel(st,x,y,.077,height-.12,.164,frame)
    panel(st,x,y+height*.19,width-.12,.075,.18,frame)
    panel(st,x,y-height*.5-.13,width+.5,.14,.26,stone,.28)
    if style==1:panel(st,x,y+height*.5+.14,width+.4,.13,.2,stone,.22)
  st.index()
  var node=MeshInstance3D.new()
  node.name="TW_Facade_%02d"%id
  node.mesh=st.commit()
  node.material_override=mat
  var right=axis.normalized()
  node.transform=Transform3D(Basis(right,Vector3.UP,right.cross(Vector3.UP)),origin)
  folder.add_child(node)
