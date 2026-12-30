extends "res://v660/zydowska.gd"

# Shared Krakowska meshes contain both the baked letters and a second
# set of signboards. Retire only triangles on the two measured sign strips.
func streets(district,only_six=false):
 d=district
 rng.seed=6515
 var removed={}
 if not only_six:
  m.group="Krakowska_15_signs"
  plane(Vector2(-207.18,102.1),Vector2(-191.6,92.94))
  for material in ["render","oak"]:
   var chunk=material+"650_498"
   removed[chunk]=strip(chunk,Vector3(.279,-2.588,.283),Vector3(11.426,-1.737,.459))
  sign_panel(2.346,-2.188,4.527,.537,"PIEKARNIA   KLICH   CUKIERNIA",.178,Color("d4b68e"),Color("633129"))
  sign_panel(6.142,-2.112,1.913,.468,"KOŁDERKA",.219,Color("594440"),IVORY)
  sign_panel(9.26,-2.172,3.994,.643,"GABINETY LEKARSKIE",.174,Color("d7c8a9"),BROWN_A,.084)
  plaque(9.26,-2.314,.543,"ANALITYKA   CYTOLOGIA",.167,BROWN_A)
 plane(Vector2(-204.85,57.75),Vector2(-221.94,50.93))
 for chunk in ["render650_499","render650_599","oak650_499"]:
  removed[chunk]=strip(chunk,Vector3(.221,-3.011,.278),Vector3(6.955,-2.717,.445))
 var canopy=strip("render650_599",Vector3(11.57,-3.76,.618),Vector3(17.91,-3.107,1.14))
 print("TW660 removed awning ",canopy)
 preload("res://v660/moscickiego/six.gd").new().build(d)
 print("TW660 sign panels ",JSON.stringify(removed))
 preload("res://v660/moscickiego/four.gd").new().build(d)
 if not only_six:
  if not preload("res://v660/moscickiego/tower.gd").new().build(d):push_error("Krakowska 13")
  install_fronts()

const BROWN_A=Color("4b3329")
const BUFF_A=Color("dbcbaa")

func sign_panel(x,y,w,h,word,size,paint,ink,offset=0.):
 box(x,y,.422,w,h,.155,paint)
 for s in S:box(x,y+s*h*.486,.497,w,.026,.057,WOOD)
 plaque(x,y+offset,.544,word,size,ink)

func strip(chunk,low,high,branch="Krakowska/",projection=-INF):
 var old=d.get_parent().get_node(branch+chunk)
 var inv=f.affine_inverse()*old.global_transform
 var revised=ArrayMesh.new()
 var removed=0
 for part in old.mesh.get_surface_count():
  var arrays=old.mesh.surface_get_arrays(part)
  var pts=arrays[Mesh.ARRAY_VERTEX]
  var indices=arrays[Mesh.ARRAY_INDEX]
  if indices==null or indices.is_empty():indices=PackedInt32Array(range(pts.size()))
  var keep=PackedInt32Array()
  for i in range(0,indices.size(),3):
   var inside=true
   var outer=-INF
   for j in 3:
    var p=inv*pts[indices[i+j]]
    outer=maxf(outer,p.z)
    if p.x<low.x or p.x>high.x or p.y<low.y or p.y>high.y or p.z<low.z or p.z>high.z:
     inside=false
     break
   if inside and outer>=projection:removed+=1
   else:
    for j in 3:keep.append(indices[i+j])
  if keep.is_empty():continue
  arrays[Mesh.ARRAY_INDEX]=keep
  revised.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
  revised.surface_set_material(revised.get_surface_count()-1,old.mesh.surface_get_material(part))
 if removed==0 or revised.get_surface_count()==0:push_error("Unexpected sign mesh "+chunk)
 else:old.mesh=revised
 return removed

