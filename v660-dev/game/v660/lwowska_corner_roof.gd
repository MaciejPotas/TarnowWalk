extends RefCounted

# Hip at the Wałowa / Lwowska junction. Coordinates along Wałowa start
# at Lwowska. The north end facing the square is hipped.
const RUN=4.5
const NORTH_SETBACK=4.5
const DORMERS=[23.88,29.69,38.35,41.52]
const DIVIDER=35.24
const CHIMNEYS=[12.27,26.86,39.92]
const PLAN=[[0,1,7],[0,6,7],[6,9,7],[1,2,7],[2,9,7],[2,3,9],[3,4,8],[3,8,9],[5,6,9],[5,9,8]]
const ENDS=[[4,5,8]]
var d
var frame
var yaw
var pitch
var flashing
var plaster
var dark
var chimney
var roof

func at(x,y,z):
 return frame*Vector3(x,y,z)

func box(x,y,z,w,h,depth,tone,tilt=0.):
 d.box(at(x,y,z),Vector3(w,h,depth),tone,yaw,Color.WHITE,tilt)

func build(town,ring,eave,rise,tiles):
 d=town
 var along=(ring[0]-ring[6]).normalized()
 yaw=-along.angle()
 frame=Transform3D(Basis(Vector3.UP,yaw),Vector3(ring[6].x,eave,ring[6].y))
 pitch=atan2(rise,RUN)
 var points=[]
 for pt in ring:points.append(Vector3(pt.x,eave,pt.y))
 var inverse=frame.affine_inverse()
 var a=inverse*points[0]
 var b=inverse*points[1]
 var e=inverse*points[4]
 var f=inverse*points[5]
 points.append(at(lerpf(a.x,b.x,(RUN-a.z)/(b.z-a.z))-NORTH_SETBACK,rise,RUN))
 points.append(at(RUN,rise,lerpf(f.z,e.z,(RUN-f.x)/(e.x-f.x))))
 points.append(at(RUN,rise,RUN))
 flashing=d.material("635853",.49,.288)
 plaster=d.material("ede4c9",.81)
 dark=d.material("373234",.64)
 chimney=d.material("925743",.86)
 roof=tiles
 var mesh=ArrayMesh.new()
 var area=0.
 var smallest=1.
 for section in [PLAN,ENDS]:
  var st=SurfaceTool.new()
  st.begin(Mesh.PRIMITIVE_TRIANGLES)
  for ids in section:
   var p=points[ids[0]]
   var q=points[ids[1]]
   var r=points[ids[2]]
   var up=(r-p).cross(q-p)
   if section==PLAN:
    area+=absf(up.y)*.5
    smallest=minf(smallest,absf(up.normalized().y))
    if up.y<0.:
     var swap=q
     q=r
     r=swap
   for vertex in [p,q,r]:st.add_vertex(vertex)
  st.generate_normals()
  st.commit(mesh)
 mesh.surface_set_material(0,tiles)
 mesh.surface_set_material(1,plaster)
 var node=MeshInstance3D.new()
 node.name="Ridge"
 node.mesh=mesh
 d.get_node("Lot_twL02").add_child(node)
 # Low party parapet between the two pairs of dormers.
 var slope=Vector2(RUN,rise).length()
 box(DIVIDER,rise*.5+.082,RUN*.5,.249,.309,slope+.23,plaster,-pitch)
 box(DIVIDER,rise*.5+.287,RUN*.5,.284,.063,slope+.27,flashing,-pitch)
 for x in DORMERS:dormer(x)
 for x in CHIMNEYS:
  box(x,rise+.241,4.099,.736,2.193,.557,chimney)
  box(x,rise+1.251,4.099,.865,.141,.682,flashing)
  for j in [-1,1]:box(x+j*.154,rise+1.379,4.099,.177,.193,.208,dark)
 if "--inspect" in OS.get_cmdline_user_args():
  var vertices=[]
  for p in points:vertices.append([p.x,p.y,p.z])
  print("TW_L02_ROOF ",JSON.stringify([vertices,area,smallest,DORMERS,mesh.get_surface_count()]))

func dormer(x):
 var z=1.974
 var sill=tan(pitch)*z-.068
 # Set the cheeks into the pitch. The cap runs out over the opening.
 box(x,sill+.387,z+.408,.991,.863,.969,plaster)
 box(x,sill+.381,z-.104,.786,.673,.103,flashing)
 box(x,sill+.381,z-.172,.651,.533,.048,d.panes[0])
 box(x,sill+.381,z-.211,.057,.558,.043,plaster)
 box(x,sill+.051,z-.113,.983,.079,.419,flashing)
 box(x,sill+.77,z+.426,.969,.247,1.021,plaster,-.182)
 box(x,sill+.923,z+.504,1.155,.109,1.468,roof,-.182)
 box(x,sill+.807,z-.238,1.171,.105,.092,flashing)
