extends "res://v660/zydowska.gd"

# Shared Krakowska meshes contain both the baked letters and a second
# set of signboards. Retire only triangles on the two measured sign strips.
func streets(district):
 d=district
 rng.seed=6515
 m.group="Krakowska_15_signs"
 plane(Vector2(-207.18,102.1),Vector2(-191.6,92.94))
 var removed={}
 for material in ["render","oak"]:
  var chunk=material+"650_498"
  removed[chunk]=strip(chunk,Vector3(.279,-2.588,.283),Vector3(11.426,-1.737,.459))
 sign_panel(2.346,-2.188,4.527,.537,"PIEKARNIA   KLICH   CUKIERNIA",.178,Color("d4b68e"),Color("633129"))
 sign_panel(6.142,-2.112,1.913,.468,"KOŁDERKA",.219,Color("594440"),IVORY)
 sign_panel(9.26,-2.172,3.994,.643,"GABINETY LEKARSKIE",.174,Color("d7c8a9"),BROWN_A,.084)
 plaque(9.26,-2.314,.543,"ANALITYKA   CYTOLOGIA",.167,BROWN_A)
 m.group="Moscickiego_6_E0D4"
 plane(Vector2(-204.85,57.75),Vector2(-221.94,50.93))
 for chunk in ["render650_499","render650_599","oak650_499"]:
  removed[chunk]=strip(chunk,Vector3(.221,-3.011,.278),Vector3(6.955,-2.717,.445))
 sign_panel(2.829,-2.864,4.981,.323,"PIEKARNIA",.199,Color("866052"),IVORY)
 # The left gate leaf ends at x=9.0. Back the blank half beneath
 # the existing fan with timber, preserve the curb and surveyed lintel.
 var foot=level(9.712,.35)
 var top=-3.362
 var h=top-foot
 box(9.709,top-h*.5,.221,1.422,h,.084,Color("28292b"),2)
 for j in 20:
  var u=(j+.5)/20.
  var rise=.427*sqrt(1.-u*u)
  box(9.+1.409*u,top+.5*rise,.204,.072,rise+.016,.052,Color("3b4042"),2)
 for j in 10:box(9.077+j*.141,top-h*.5,.281,.035,h,.048,Color("202329"),2)
 for y in [foot+.171,foot+1.191,top-.187]:
  box(9.711,y,.318,1.414,.071,.061,IRON,2)
 box(9.017,top-h*.5,.316,.082,h,.091,IRON,2)
 for s in S:box(9.+s*.121,foot+1.118,.391,.046,.29,.066,GILD,2)
 # Clear just the former scalloped awning and its raised lettering.
 var canopy=strip("render650_599",Vector3(11.57,-3.76,.618),Vector3(17.91,-3.107,1.14))
 print("TW660 removed awning ",canopy)
 # Warm timber shop frames with two illuminated menu cases.
 for x in [12.651,14.749,16.777]:
  var w=1.177 if x<16. and x>14. else 2.01
  var b=-5.983 if w<1.5 else -5.516
  for s in S:box(x+s*(w*.5-.027),(-3.006+b)*.5,.379,.079,-3.006-b,.135,Color("c68e5e"))
  for y in [-3.038,-3.735,b]:box(x,y,.398,w,.103,.119,Color("c79466"))
 box(14.749,-3.752,.454,1.247,.254,.114,Color("d5ac80"))
 plaque(14.749,-3.746,.527,"SOPRANO",.159,BROWN_A)
 for x in [12.651,16.777]:
  box(x,-5.411,.536,1.978,.164,.297,Color("533830"))
  for j in 17:
   var u=x+(j-8)*.111
   var y=-5.263+.038*cos(3.54*j)
   dot(u,y,.603,.089,Color("365237"),.178)
   dot(u-.031,y+.039,.688,.046,IVORY)
   dot(u+.031,y-.029,.698,.031,Color("d3cfe0"))
   if j%2==0:arc(u,y-.153,.728,.071,.074,.011,IRON,0.,TAU)
 for x in [13.891,15.557]:
  box(x,-4.568,.424,.358,.588,.123,WOOD)
  box(x,-4.568,.493,.305,.533,.031,BUFF_A)
  for k in 6:box(x,-4.731+k*.064,.518,.207 if k%2==0 else .156,.013,.012,BROWN_A)
  box(x,-3.197,.608,.18,.33,.182,IRON,2)
  box(x,-3.192,.643,.14,.208,.172,IVORY)
  display_light(x,-3.348,.833,2.095,.69)
 print("TW660 sign panels ",JSON.stringify(removed))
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

