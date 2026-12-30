extends RefCounted

# D719. See docs/v660/cathedral111.md for the parcel coordinates and camera axes.
# The semicircular portal faces east along the nave. The square faces a shrine.
const RECESS=Vector3(146.565,8.049,-128.938)
const SOUTH=Vector3(143.44,8.049,-125.818)
const STEPS=[[0.0,1.90,8.10,2.83],[1.90,2.26,7.95,3.09],[2.26,2.62,7.80,3.35]]
var h
var stone
var brick
var edge
var umber
var metal
var bronze
var patina

func align(at,angle):
 h.base=at
 h.yaw=angle
 h.frame=Basis(Vector3.UP,angle)

func build(host,world):
 h=host
 stone=h.stone
 brick=h.brick
 edge=h.d.material("cab899",.79)
 umber=h.d.material("482920",.92)
 metal=h.d.metal
 bronze=h.d.material("72533b",.48,.63)
 patina=h.d.material("3b4943",.61,.39)
 align(SOUTH,atan2(.82,8.41))
 retire_south(world.get_node("Rynek/Cathedral D719"))
 shrine()
 align(RECESS,atan2(1.78,-.20))
 portal()
 if "--historic" in OS.get_cmdline_user_args():
  print("TW_D719_PORCH ",JSON.stringify([h.base,h.frame.z,STEPS]))

func solid(x,y,z,w,height,depth,mat,label):
 h.piece(x,y,z,w,height,depth,mat)
 var body=h.d.barrier(h.base+h.frame*Vector3(x,y,z),Vector3(w,height,depth))
 body.rotation.y=h.yaw
 body.name=label

func statue(x,y,z,scale):
 var foot=h.base+h.frame*Vector3(x,y,z)
 var place=Transform3D(h.frame.scaled(Vector3.ONE*scale),foot-Vector3.UP*(scale*6.301))
 preload("res://v660/column.gd").new().niche(h.d,place)

func pinnacle(x,y,z,scale):
 for i in 7:
  var span=(.328-.039*i)*scale
  h.piece(x,y+(.055+.112*i)*scale,z,span,.12*scale,span,stone)
 h.piece(x,y+.811*scale,z,.207*scale,.148*scale,.209*scale,stone,PI*.25)

func crosspiece(x,y,z):
 h.piece(x,y,z,.127,1.527,.169,stone)
 h.piece(x,y+.412,z,.948,.112,.166,stone)
 for offset in [[-.463,.414],[.463,.414],[.0,.779]]:
  h.hoop(x+offset[0],y+offset[1],z,.069,.061,edge)
 h.piece(x,y-.783,z,.269,.183,.221,stone)

# Pointed surround around a blind recess. Each half follows a separate arc.
func pointed(x,sy,z,r,width,mat):
 for side in [-1,1]:
  for k in 10:
   var a=(k+.5)*PI/30.
   h.piece(x+side*r*(2.*cos(a)-1.),sy+2.*r*sin(a),z,width,r*.218,.154,mat,side*a)

func shrine():
 # The original shell has a southern door leaf and glazing. The solid lining
 # closes those panels and adds a matching stop for pedestrians at the niche.
 solid(0.,3.603,.407,8.478,7.76,.808,brick,"D719_SouthWall")
 h.piece(0.,-.13,.798,8.501,1.642,.254,stone)
 for side in [-1,1]:
  for i in 3:
   var x=side*(1.448+i*.35)
   var top=8.83-.97*i
   h.piece(x,top*.5,1.034,.347,top,.545,brick)
   h.piece(x,top,1.047,.424,.129,.613,edge)
   pinnacle(x,top+.051,1.04,.843)
  h.piece(1.552*side,.471,1.102,.477,1.247,.624,stone)
  for k in 3:
   h.piece(side*(2.714+.472*k),6.766,.938,.313,.908,.229,umber)
   h.hoop(side*(2.714+.472*k),7.214,.951,.161,.064,brick,0.,PI)
  h.piece(3.127*side,6.214,.978,1.639,.189,.432,stone)
  h.piece(3.127*side,7.487,.885,1.952,.17,.516,brick)
  h.lamp(2.121*side,2.116,2.251,.77,5.3)
 h.piece(0.,3.18,.838,2.633,3.49,.036,umber)
 for i in 22:
  var a=asin((i+.5)*sin(PI/3.)/22.)
  h.piece(0.,4.925+(i+.5)*.103,.837,2.62*(2.*cos(a)-1.),.105,.039,umber)
 for i in 3:
  var r=1.28+.09*i
  pointed(0.,4.887,1.008+.102*i,r,.119,brick if i!=1 else edge)
  for side in [-1,1]:h.piece(r*side,3.154,1.008+.102*i,.119,3.466,.172,brick if i!=1 else edge)
 h.piece(0.,.834,1.042,2.587,1.163,.596,brick)
 h.piece(0.,1.414,1.135,2.687,.147,.803,edge)
 for b in [[1.63,1.78],[1.828,1.488],[2.105,1.15],[2.382,1.354]]:
  h.piece(0.,b[0],1.281,b[1],.297,.81,stone)
 statue(0.,2.55,1.275,1.47)
 h.piece(0.,8.012,.639,2.738,1.129,.455,brick)
 crosspiece(0.,8.76,1.123)
 h.lamp(.18,5.212,2.212,1.73,4.52)

func portal():
 for i in STEPS.size():
  var row=STEPS[i]
  var top=row[2]-RECESS.y
  var length=row[1]-row[0]
  solid(0.,top-.33,(row[0]+row[1])*.5,row[3],.66,length,stone,"D719_EastStep"+str(i))
  h.piece(0.,top-.049,row[1]+.009,row[3]+.025,.075,.039,edge)
 # A recessed pair of dark bronze doors, fanlight and round brick archivolts.
 preload("res://v660/cathedral_relief.gd").new().build(h)
 # Fill the spandrels above a real opening without a square patch over the arch.
 for k in 32:
  var dx=(k-15.5)*.056
  var bottom=2.226+sqrt(maxf(0.,.895*.895-dx*dx))
  h.piece(dx,(3.94+bottom)*.5,.598,.0564,3.94-bottom,.834,brick)
 h.piece(0.,5.486,.552,4.726,3.132,.944,brick)
 for side in [-1,1]:
  h.piece(side*1.665,1.944,.678,1.529,4.017,.78,brick)
  h.piece(side*1.693,.033,.791,1.562,.961,.713,stone)
  h.piece(side*1.417,.42,1.134,.771,.148,.225,edge)
  for j in 13:
   h.piece(side*1.389,.641+.13*j,1.092,.091,.072,.118,brick)
 var reds=[h.d.material("a95236",.87),h.d.material("823f30",.87)]
 for i in 3:
  var r=.892+.134*i
  var z=.412+.32*i
  for side in [-1,1]:h.piece(side*r,1.343,z,.151,1.774,.427,brick)
  h.hoop(0.,2.226,z,r,.165,brick,0.,PI)
  for k in 31:
   var t=(k+.5)*PI/31.
   var tint=bronze if i==0 and k%7==0 else reds[1 if (k+i)%4==0 else 0]
   h.piece(r*cos(t),2.226+r*sin(t),z+.113,.132,r*.095,.082,tint,t)
 for k in 31:
  var t=(k+.5)*PI/31.
  h.piece(1.379*cos(t),2.226+1.379*sin(t),1.109,.121,.07,.131,brick,t)
 for side in [-1,1]:
  for k in 3:
   var x=side*(1.498-.356*k)
   var y=2.68+.546*k
   h.piece(x,y,1.152,.107,.641,.231,stone)
   h.piece(x-side*.177,y+.282,1.156,.476,.103,.234,stone)
  var u=side*1.064
  h.piece(u,5.242,1.053,.485,1.055,.084,umber)
  blind(u,5.744,1.144,.236)
  h.piece(u,4.702,1.152,.568,.069,.352,stone)
  for p in [[.503,7.706],[1.441,6.347]]:
   h.piece(side*p[0],(p[1]+4.52)*.5,1.118,.265,p[1]-4.52,.449,brick)
   pinnacle(side*p[0],p[1],1.107,1.)
 h.piece(0.,4.273,1.172,1.638,.144,.352,edge)
 inscription()
 h.piece(0.,5.309,1.064,.777,1.59,.117,umber)
 blind(0.,6.099,1.191,.401)
 h.piece(0.,4.462,1.239,.853,.128,.554,edge)
 statue(0.,4.531,1.246,.908)
 crosspiece(0.,7.174,1.351)
 h.piece(2.129,3.447,1.167,.106,7.327,.142,metal)
 h.piece(2.001,2.591,1.457,.093,5.754,.114,metal)
 h.base+=h.frame.z*.494
 h.portal_lamp()
 h.base=RECESS
func blind(x,sy,z,r):
 # Dark curved backing keeps a pointed outline above the rectangular shaft.
 for i in 14:
  var y=(i+.5)*sqrt(3.)*r/14.
  var w=2.*(sqrt(4.*r*r-y*y)-r)
  h.piece(x,sy+y,z-.04,w,sqrt(3.)*r/14.+.002,.048,umber)
 pointed(x,sy,z+.043,r,.069,brick)

func text_line(line,x,y,z,scale,angle=0.):
 var label=Label3D.new()
 label.text=line
 label.font_size=72
 label.outline_size=0
 label.pixel_size=scale
 label.modulate=Color("2d2117")
 label.visibility_range_end=35.
 label.visibility_range_end_margin=4.
 h.d.add_child(label)
 label.transform=Transform3D(h.frame*Basis(Vector3.BACK,angle),h.base+h.frame*Vector3(x,y,z))

func inscription():
 # Kalendarium rocznic Tarnowa 2017, 14 IV 1972.
 var wording="SANKTUARIUM MATKI BOŻEJ BOLESNEJ"
 for i in wording.length():
  if wording[i]==" ":continue
  var a=1.061-2.122*i/(wording.length()-1.)
  text_line(wording[i],-1.298*sin(a),2.226+1.298*cos(a),1.169,.00134,a)
 text_line("BAZYLIKA MNIEJSZA",0.,3.823,1.176,.00166)
 text_line("14 IV 1972",0.,3.691,1.177,.00154)
 for side in [-1,1]:
  h.piece(.119*side,3.985,1.181,.353,.028,.045,metal,.427*side)
  h.hoop(.267*side,4.049,1.186,.038,.026,metal)
  h.hoop(.189*side,3.911,1.187,.036,.023,metal)
 h.piece(0.,4.074,1.187,.174,.198,.077,patina)
 h.piece(0.,3.984,1.192,.121,.121,.076,patina,.785)
 h.piece(0.,4.185,1.192,.186,.036,.091,bronze)

func retire_south(node):
 # The imported mesh still has its own stair treads and projecting tracery.
 # Keep every surface index intact because the footing survey reads surface 0.
 var local=Transform3D(h.frame,h.base).affine_inverse()*node.global_transform
 var output=ArrayMesh.new()
 var removed=0
 for i in node.mesh.get_surface_count():
  var src=node.mesh.surface_get_arrays(i)
  var vertices=src[Mesh.ARRAY_VERTEX]
  var indices=src[Mesh.ARRAY_INDEX]
  if indices==null or indices.is_empty():indices=PackedInt32Array(range(vertices.size()))
  var keep=PackedInt32Array()
  for k in range(0,indices.size(),3):
   var old_step=true
   var old_trim=true
   for j in 3:
    var v=local*vertices[indices[k+j]]
    if absf(v.x)>3.15 or v.y>1.31 or v.y< -1.73 or v.z< -.83 or v.z>4.43:old_step=false
    if absf(v.x)>2.38 or v.y>8.52 or v.y< -.49 or v.z< -.76 or v.z>2.55:old_trim=false
   if old_step or old_trim:removed+=1
   else:
    for j in 3:keep.append(indices[k+j])
  if keep.is_empty():
   for j in vertices.size():vertices[j]=local.affine_inverse()*Vector3(.0,3.,-1.)
   src[Mesh.ARRAY_VERTEX]=vertices
  else:src[Mesh.ARRAY_INDEX]=keep
  output.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,src)
  output.surface_set_material(i,node.mesh.surface_get_material(i))
 node.mesh=output
 if "--historic" in OS.get_cmdline_user_args():print("TW_D719_RETIRED ",removed)
