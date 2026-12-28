extends RefCounted
# North frontage of Tarnów's Rynek. Surveyed front endpoints and original
# lot grades are from market.json and market_build60.py in the project archive.
const FRONT=[
 [260.988,7.441958,-134.249,7.98080,.2915528,"D8DC"],
 [250.274,7.283637,-122.108,9.18085,.3024950,"D7CC"],
 [242.662,7.317803,-119.714,7.97959,.3047090,"D7CD"],
 [229.087,7.361739,-115.449,14.22923,.3044151,"D7CE"]]
const S=[-1.,1.]
const ROCK=Color(.73,.679,.604)
const LIME=Color(.913,.851,.742)
const DARK=Color(.19,.168,.148)
const IRON=Color(.199,.209,.191)
const GILD=Color(.763,.604,.293)
const WOOD=Color(.387,.261,.183)
const OCHRE=Color(.89,.727,.434)
const PINK=Color(.862,.655,.635)
const RUSSET=Color(.805,.455,.352)
const BRICK=Color(.586,.293,.216)
const TERRA=Color(.655,.381,.269)
const FRESCO=Color(.728,.501,.359)
const SLATE=Color(.282,.35,.364)
const ASH=Color(.506,.50,.48)
var d
var m=preload("res://v660/models.gd").new()
var f:Transform3D
var L:float
var address:int
var rng=RandomNumberGenerator.new()

static func build(district,world):
 var work=new()
 work.generate(district,world)
 load("res://v660/east.gd").new().install(district,world)
 load("res://v660/west.gd").new().west(district,world)
 load("res://v660/south.gd").new().district_fronts(district,world)

 load("res://v660/museum.gd").new().courtyard(district)

 load("res://v660/krus.gd").new().renew(district,world)

 load("res://v660/gold.gd").new().crossroads(district)

func generate(district,world):
 d=district
 rng.seed=11181921
 for id in 4:
  var r=FRONT[id]
  f=Transform3D(Basis(Vector3.UP,r[4]),Vector3(r[0],r[1],r[2]))
  address=18+id
  L=r[3]
  var old=world.get_node("Rynek/Rynek %d"%address)
  clear_obsolete(old)
  m.group="Rynek_%d"%address
  if address==18:townhouse()
  else:
   gallery()
   if address==19:mercury()
   if address==20:heraldry()
   if address==21:museum()
 var meshes=m.bake()
 for group in meshes:
  var item=MeshInstance3D.new()
  item.name=group
  item.mesh=meshes[group]
  d.add_child(item)

func clear_obsolete(old):
 var replacement=ArrayMesh.new()
 var to_local=f.affine_inverse()*old.global_transform
 var totals={}
 var original=old.mesh
 for i in original.get_surface_count():
  var arrays=original.surface_get_arrays(i)
  var mat=old.get_active_material(i)
  var code=original.surface_get_material(i).resource_name
  var points=arrays[Mesh.ARRAY_VERTEX]
  var indices=arrays[Mesh.ARRAY_INDEX]
  if indices==null or indices.is_empty():indices=PackedInt32Array(range(points.size()))
  var keep=PackedInt32Array()
  var count=0
  var locked_surface=code in ["tile60","diamond ashlar60","sgraf60","arcade ribs60"]
  for k in range(0,indices.size(),3):
   var remove=not locked_surface or (code=="tile60" and address in [7,22])
   if remove:
    for j in 3:
     var p=to_local*points[indices[k+j]]
     if address==3:
      if p.y<15.949 or absf(p.z)>.982:
       remove=false
       break
     elif address in [7,22] and code=="tile60":
      # Discard only the artificial flat horizontal lid above the actual surveyed eaves.
      if absf(p.y-(12.805 if address==7 else 10.995))>.013:
       remove=false
       break
     elif address in [8,9,10,11,12,22,23,24]:
      if p.x<-.22 or p.x>L+.237 or p.z<-.642 or p.z>(1.77 if address in [9,10,22] and code in ["iron60","stone60"] else .836):
       remove=false
       break
     elif address in [2,6,7]:
      if p.x<-.198 or p.x>L+.198 or p.z<-.623 or p.z>.81:
       remove=false
       break
     elif address<18:
      # Preserve openings, adjoining walls and rear entrance planes.
      if p.x<-.128 or p.x>L+.128 or p.z<-.601 or p.z>.74 or (address<15 and p.y<4.862):
       remove=false
       break
     elif address==18:
      if p.x<-.33 or p.x>L+.32 or p.z<-.62 or p.z>.74 or p.y>14.72:
       remove=false
       break
     elif p.y<9.706 or absf(p.z)>.76 or p.x<-.34 or p.x>L+.34:
      remove=false
      break
   if remove:count+=1
   else:
    keep.append(indices[k])
    keep.append(indices[k+1])
    keep.append(indices[k+2])
  totals[code]=[count,indices.size()/3]
  if keep.is_empty():
   # Preserve surface indices used by weather and window controllers.
   # The retired patch stays behind the new solid wall inside this lot.
   for j in points.size():
    var p=to_local*points[j]
    points[j]=to_local.affine_inverse()*Vector3(clampf(p.x,.39,L-.39),clampf(p.y,.62,9.62),-1.42+p.z*.1)
   arrays[Mesh.ARRAY_VERTEX]=points
  else:arrays[Mesh.ARRAY_INDEX]=keep
  replacement.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
  replacement.surface_set_material(i,mat)
 old.mesh=replacement
 if address in [8,9,10,11,12,22,23,24]:
  print("SOUTH_REPLACED ",address," ",totals)
 else:
  print("NORTH_REPLACED " if address>=18 else ("EAST_REPLACED " if address>=13 else "WEST_REPLACED "),address," ",totals)

func pt(x,y,z):
 return f*Vector3(x,y,z)
func box(x,y,z,w,h,depth,c:Color,kind=1,angle=0.):
 m.box(pt(x,y,z),Vector3(w,h,depth),c,kind,0.,f.basis*Basis(Vector3.BACK,angle))
func beam(p:Vector3,q:Vector3,r,c:Color,kind=1,n=9):
 m.tube(f*p,f*q,r,c,kind,n,true)
func dot(x,y,z,r,c:Color,depth=.038,kind=1):
 beam(Vector3(x,y,z-depth*.5),Vector3(x,y,z+depth*.5),r,c,kind,16)
func plaque(x,y,z,word:String,size,c:Color):
 var txt=Label3D.new()
 txt.text=word
 txt.font_size=96
 txt.pixel_size=size/72.
 txt.outline_size=0
 txt.modulate=c
 txt.double_sided=false
 txt.position=pt(x,y,z)
 txt.basis=f.basis
 txt.visibility_range_end=45.
 d.add_child(txt)
func arc(x,y,z,r,h,thickness,c:Color,start=0.,finish=PI):
 for j in 24:
  var a=lerpf(start,finish,j/24.)
  var b=lerpf(start,finish,(j+1)/24.)
  beam(Vector3(x+r*cos(a),y+h*sin(a),z),Vector3(x+r*cos(b),y+h*sin(b),z),thickness,c,1,7)
func step_band(x,y,z,width,c:Color):
 box(x,y-.15,z,width,.185,.294,c.darkened(.11))
 box(x,y-.033,z+.067,width+.049,.068,.333,c)
 box(x,y+.048,z+.092,width+.124,.092,.402,c.lightened(.05))
func profile(x,y,z,shell,c:Color,kind=1):
 for j in shell.size()-1:
  var lower=shell[j]
  var upper=shell[j+1]
  for k in 18:
   var a=k*TAU/18.
   var b=(k+1)*TAU/18.
   var u=Vector3(cos(a),0.,sin(a))
   var v=Vector3(cos(b),0.,sin(b))
   var p=pt(x,y+lower[0],z)
   var q=pt(x,y+upper[0],z)
   m.layer(kind).quad(p+f.basis*u*lower[1],p+f.basis*v*lower[1],q+f.basis*v*upper[1],q+f.basis*u*upper[1],f.basis*(u+v),c)
func urn(x,y,z,size=1.):
 var shell=[]
 for sample in [[0.,.248],[.077,.261],[.132,.132],[.213,.098],[.384,.227],[.482,.218],[.538,.132],[.594,.227],[.661,.201],[.745,.096],[.91,.003]]:
  shell.append([sample[0]*size,sample[1]*size])
 profile(x,y,z,shell,LIME)

func window(x,y,z,w,h,c:Color,head=true):
 box(x,y,z,w+.246,h+.252,.115,c)
 box(x,y,z+.055,w+.04,h+.048,.101,DARK)
 d.box(pt(x,y,z+.113),Vector3(w-.11,h-.118,.039),d.panes[1 if rng.randf()<.235 else 0],f.basis.get_euler().y)
 box(x,y,z+.145,.063,h-.084,.063,DARK)
 box(x,y+h*.148,z+.144,w-.073,.066,.059,DARK)
 box(x,y-h*.504,z+.085,w+.349,.115,.337,ROCK)
 for s in S:box(x+s*(w*.5+.074),y,z+.051,.093,h+.086,.131,c.lightened(.076))
 if head:
  step_band(x,y+h*.5+.306,z+.022,w+.284,c)
  dot(x,y+h*.5+.179,z+.215,.105,c.lightened(.117))

func relief(x,y,z,r,c:Color):
 for k in 8:
  var t=k*PI*.25
  dot(x+r*.639*cos(t),y+r*.639*sin(t),z,r*.263,c)
 dot(x,y,z+.024,r*.48,c.darkened(.116))
 dot(x,y,z+.044,r*.309,c.lightened(.096))


func townhouse():
 # The narrow return east of the surveyed frontage connects the front plane
 # to the projection of the corner turret. It was missing below the eaves.
 var grey=Color("858687")
 box(4.01,6.37,-.198,8.142,13.804,.383,RUSSET)
 box(8.679,6.227,-.41,1.416,13.539,2.411,RUSSET)
 box(4.02,1.821,.023,8.111,5.035,.13,grey)
 box(8.675,1.791,.812,1.41,5.13,.124,grey)
 var jamb=Vector3(.32,4.677,1.91)
 d.barrier(pt(8.077,1.945,-.24),jamb).basis=f.basis
 for axis in [1.435,4.,6.565]:
  var center=axis==4.
  box(axis,1.162,.094,2.242,2.845,.051,grey.darkened(.227))
  dot(axis,2.529,.095,1.122,grey.darkened(.221))
  arc(axis,2.529,.137,1.137,1.133,.056,ASH)
  for s in S:box(axis+s*1.155,1.197,.133,.146,2.795,.155,ASH)
  if center:
   arc(axis,2.529,.147,1.02,1.014,.078,Color("884030"))
   box(axis,2.085,.146,1.287,.661,.047,LIME)
   plaque(axis,2.273,.176,"TARNÓW",.113,IRON)
   plaque(axis,2.094,.177,"STARE MIASTO",.085,IRON)
   plaque(axis,1.906,.178,"RYNEK   18",.071,IRON)
   relief(axis,3.051,.138,.26,GILD)
  else:
   box(axis,3.039,.137,.468,.435,.047,IRON)
   for j in 4:box(axis+(j-1.5)*.084,3.041,.157,.027,.421,.041,DARK)
 for x in [.095,2.694,5.298,7.898]:
  for j in range(1,10):
   box(x,j*.427,.102,.259,.023,.082,grey.darkened(.169))
 for x in [1.096,2.79,5.196,6.89]:
  window(x,6.351,.061,1.011,2.196,LIME)
  window(x,10.392,.057,1.063,2.139,LIME,false)
  box(x,4.944,.086,1.249,.565,.119,ROCK)
  box(x,4.959,.163,.967,.377,.062,LIME)
  relief(x,4.959,.192,.143,ROCK)
 for i in range(1,14):
  var x=i*.57
  arc(x,12.499,.082,.277,.137,.018,LIME,PI,TAU)
  dot(x-.26,12.467,.096,.043,LIME)
 box(3.993,5.861,.104,.874,.699,.159,IRON)
 plaque(3.993,5.996,.199,"RYNEK",.103,GILD)
 plaque(3.993,5.797,.199,"TARNÓW",.077,GILD)
 plaque(3.993,5.654,.199,"18",.079,GILD)
 dot(3.994,5.047,.167,.077,DARK)
 dot(4.022,5.179,.168,.069,DARK)
 for s in S:
  for i in 6:
   beam(Vector3(3.993,5.035-.008*i,.172),Vector3(3.993+s*(.285-.027*i),5.27-.055*i,.179),.027,DARK)
   beam(Vector3(3.993,4.997,.179),Vector3(3.993+s*.021*i,4.786+.014*i,.191),.02,DARK)
 relief(3.993,6.261,.207,.158,GILD)
 for x in [8.085,9.239]:
  box(x,8.632,.848,.221,8.672,.17,ROCK)
  for h in [6.545,10.629]:
   box(x,h,.948,.168,3.334,.071,LIME)
   relief(x,h-1.502,.989,.122,ROCK)
 for y in [4.354,13.032]:
  step_band(4.004,y,.102,8.075,LIME)
  step_band(8.676,y,.911,1.445,LIME)
 # Lit interior panes in the street windows continue around the corner.
 var original=f
 f=f*Transform3D(Basis(Vector3.UP,1.47),Vector3(9.398,0.,.795))
 box(1.206,6.279,-.094,2.417,13.554,.247,RUSSET)
 box(1.206,1.866,.056,2.416,4.937,.137,grey)
 for y in [4.354,13.032]:step_band(1.205,y,.126,2.408,LIME)
 for y in [6.351,10.392]:window(1.279,y,.098,1.0,2.204,LIME,y<7.)
 f=original*Transform3D(Basis(Vector3.UP,1.496),Vector3(8.834,0.,-1.618))
 box(12.611,6.171,-.126,25.298,13.842,.433,RUSSET)
 box(12.611,1.781,.146,25.298,5.153,.171,grey)
 for y in [4.384,13.064]:step_band(12.535,y,.224,25.169,LIME)
 for x in [1.245,3.836,6.217,8.815,11.38,14.286,17.177,20.129,23.41]:
  var offset=.757 if x in [6.217,11.38] else .197
  for y in [6.451,10.492]:window(x,y,offset,1.219,2.13,LIME,y<7.)
  box(x,1.585,offset+.111,1.454,3.354,.12,grey.darkened(.205))
  dot(x,3.041,offset+.114,.731,grey.darkened(.205))
  arc(x,3.041,offset+.241,.735,.731,.057,ROCK)
 f=original
 # Rynek 19 returns 4.836 metres to the left of the adjoining wing.
 # Close the seam to the surveyed tile surface along both party walls.
 box(-2.409,11.551,-.155,4.851,3.911,.553,PINK)
 box(-4.865,11.521,4.334,.443,3.887,8.981,PINK)
 step_band(-2.421,12.858,.113,4.819,ROCK)
 for a in [-3.663,-1.316]:
  window(a,7.955,.187,1.153,2.217,ROCK)
  window(a,2.785,.226,1.097,1.786,ROCK)
  box(a,1.713,.271,1.381,.238,.271,ROCK)
 box(-2.412,1.401,.116,4.806,3.371,.169,ROCK)
 # E08B across the lane, actual wall endpoints from GML.
 for row in [[274.27,-136.56,272.29,-144.30,3],[272.29,-144.3,268.94,-159.02,6],[289.44,-140.18,274.85,-136.24,6]]:
  var delta=Vector2(row[2]-row[0],row[3]-row[1])
  var w=delta.length()
  f=Transform3D(Basis(Vector3.UP,PI-delta.angle()),Vector3(row[2],7.392,row[3]))
  box(w*.5,1.888,.036,w,4.912,.195,Color("d2c3ab"))
  for y in [4.166,8.202]:step_band(w*.5,y,.068,w,LIME)
  for j in row[4]:
   var xx=(j+.5)*w/row[4]
   for y in [2.261,6.072,9.992]:
    window(xx,y,.2,1.195,2.024,ROCK,y<9.)
 f=original
 beam(Vector3(8.546,3.349,1.011),Vector3(8.559,3.742,1.741),.041,IRON,2)
 d.box(pt(8.559,3.933,1.741),Vector3(.228,.429,.227),d.lit,f.basis.get_euler().y)
 profile(8.559,4.099,1.741,[[.0,.21],[.079,.229],[.215,.055],[.29,.013]],IRON)
 for s in S:box(8.559+.117*s,3.932,1.855,.032,.42,.032,IRON)
 # A pair of rounded dormers, with pilasters, cartouches and metal railings.
 box(4.028,14.041,-.728,7.79,2.132,.392,RUSSET)
 step_band(4.027,15.178,-.621,7.841,LIME)
 for x in [2.019,5.971]:
  var outer=1.177
  box(x,13.672,-.279,outer*2.,1.263,.684,RUSSET)
  dot(x,14.242,-.164,outer,RUSSET,.493)
  arc(x,14.241,.156,outer,outer,.109,LIME)
  box(x,13.681,.147,1.166,1.168,.095,DARK)
  dot(x,14.213,.152,.584,DARK,.117)
  arc(x,14.213,.254,.648,.657,.061,ROCK)
  for s in S:
   box(x+s*.978,13.773,.186,.154,1.378,.217,LIME)
   box(x+s*.975,14.398,.202,.328,.113,.28,ROCK)
   arc(x+s*1.374,14.081,.128,.26,.312,.046,LIME,PI*.24,PI*1.81)
  relief(x,15.029,.146,.169,LIME)
  box(x,13.552,.222,.056,1.04,.046,IRON)
  for k in 13:box(x+(k-6)*.131,13.351,.332,.024,.512,.028,IRON)
  box(x,13.61,.327,1.678,.036,.051,IRON)
 for x in [.186,3.973,7.79]:urn(x,15.209,-.603,.937)
 profile(8.648,12.95,-.097,[[0.,.774],[.218,.851],[.382,.792],[2.102,.733],[2.143,.87],[2.332,.912]],RUSSET)
 profile(8.648,15.245,-.097,[[0.,.92],[.131,1.011],[.463,1.077],[.847,.879],[1.235,.47],[1.59,.195],[2.171,.091],[2.772,.012]],SLATE,2)
 for y in [13.147,15.08,15.191]:profile(8.648,y,-.097,[[0.,.856],[.077,.947],[.135,.897]],LIME)


func buttress(x,width,depth):
 # Dressed stone in tapered courses. The collision follows the angled front.
 var h=4.748
 var slope=atan((depth-.18)/h)
 var bar=d.barrier(pt(x,h*.39,depth*.365),Vector3(width,h*.839,depth*.678))
 bar.basis=f.basis
 for j in 11:
  var y0=h*j/11.
  var y1=h*(j+1)/11.
  var lower=lerpf(depth,.18,j/11.)
  var upper=lerpf(depth,.18,(j+1)/11.)
  var tint=ROCK.darkened(.122*rng.randf())
  m.box(pt(x,(y0+y1)*.5,(upper+lower)*.5),Vector3(width,(y1-y0)/cos(slope)-.007,.085),tint,1,0.,f.basis*Basis(Vector3.RIGHT,-slope))
  for s in S:
   var edge=x+width*.5*s
   m.layer(1).quad(pt(edge,y0,-.153),pt(edge,y1,-.153),pt(edge,y1,upper),pt(edge,y0,lower),f.basis.x*s,tint.darkened(.111))
 box(x,4.76,.025,width,.082,.376,ROCK)
 box(x,.087,depth*.5,width+.104,.231,depth+.106,ROCK)

func gallery():
 var n=address
 var base_color=Color("d9cdb6") if n==21 else (Color("cfb797") if n==20 else Color("cdad97"))
 box(L*.5,2.38,-3.873,L,5.699,.164,base_color)
 for x in [.138,L*.5,L-.138]:
  box(x,2.109,-3.738,.206,4.63,.32,ROCK)
  box(x,3.98,-3.612,.395,.215,.376,LIME)
 for i in 2:
  var door=(n==20 and i==0) or (n!=20 and i==1)
  var x=L*([.254,.704][i] if n==21 else [.251,.75][i])
  if door:
   box(x,1.176,-3.749,1.579,2.611,.132,WOOD)
   dot(x,2.416,-3.749,.797,WOOD,.131)
   arc(x,2.416,-3.594,.874,.874,.125,ROCK)
   for s in S:
    box(x+s*.88,1.161,-3.607,.191,2.534,.293,ROCK)
    box(x+s*.362,1.155,-3.664,.682,2.341,.069,DARK if n==21 else WOOD.darkened(.273))
    for k in 4:
     box(x+s*.357,.339+.512*k,-3.612,.521,.431,.071,WOOD.darkened(.377 if n==21 else .117))
    box(x+s*.079,1.182,-3.527,.043,.423,.059,GILD,2)
   for j in 9:
    var t=j*PI/8.
    beam(Vector3(x,2.423,-3.608),Vector3(x+.734*cos(t),2.423+.734*sin(t),-3.608),.021,GILD)
   plaque(x,2.322,-3.524,"MUZEUM" if n==21 else ("GALERIA" if n==20 else "19"),.17,LIME)
  else:
   var count=2 if n==21 else 1
   for j in count:
    var a=x+(j-.5*(count-1))*2.176
    window(a,1.963,-3.719,.771,1.166,ROCK,false)
    for k in 5:box(a+(k-2)*.154,1.943,-3.498,.031,1.385,.066,IRON)
    for k in 3:box(a,1.956+(k-1)*.37,-3.477,.943,.037,.063,IRON)
   box(x,1.038,-3.684,.544,.266,.144,IRON)
   plaque(x,1.037,-3.595,str(n),.126,GILD)
 if n==21:
  beam(Vector3(L-.055,.051,.451),Vector3(L-.055,10.278,.451),.077,IRON,2)
  beam(Vector3(L-.055,3.503,.481),Vector3(L-.055,3.722,1.128),.039,IRON,2)
  d.box(pt(L-.055,3.991,1.127),Vector3(.284,.586,.291),d.lit,f.basis.get_euler().y)
  profile(L-.055,4.264,1.127,[[.0,.243],[.069,.263],[.241,.063],[.361,.031]],IRON)
  for s in S:box(L-.055+s*.145,3.987,1.274,.027,.591,.027,IRON)
  window(L-1.071,1.97,-3.73,.733,1.165,ROCK,false)
  for j in 6:box(L-1.071+(j-2.5)*.136,1.973,-3.543,.031,1.313,.064,IRON)
 for x in [L*.5,L-.164]:
  for course in [[.758,.173,.463],[.654,.671,.553],[.586,1.397,.931],[.736,1.971,.158],[.816,2.097,.143]]:
   box(x,course[1],-.227,course[0],course[2],.796,ROCK)
 var lamp=OmniLight3D.new()
 lamp.position=pt(L*.492,3.778,-2.445)
 lamp.omni_range=5.81
 lamp.light_color=Color("ffcea3")
 lamp.light_energy=2.28
 lamp.distance_fade_enabled=true
 lamp.distance_fade_begin=27.
 lamp.distance_fade_length=13.
 d.add_child(lamp)
 beam(Vector3(L*.492,4.948,-2.445),Vector3(L*.492,4.114,-2.445),.029,IRON)
 d.box(pt(L*.492,4.009,-2.445),Vector3(.171,.216,.171),d.lit,f.basis.get_euler().y)
 step_band(L*.5,9.918,.117,L,LIME)

func mercury():
 buttress(L-.265,1.185,2.468)
 # Red brick attic with two tiny lancet openings and a balustraded cap.
 box(L*.5,11.027,.023,L,2.273,.497,BRICK)
 for row in 25:
  var y=10.063+.082*row
  box(L*.5,y,.28,L,.009,.017,BRICK.darkened(.255))
  for j in 31:
   var x=.075+.293*j+.135*(row%2)
   box(x,y+.041,.282,.011,.078,.016,BRICK.darkened(.295))
 for x in [L*.27,L*.71]:
  box(x,11.12,.314,.54,.861,.079,DARK)
  dot(x,11.478,.31,.267,DARK,.08)
  arc(x,11.418,.388,.303,.321,.047,ROCK)
  box(x,10.664,.361,.681,.094,.186,ROCK)
  box(x,11.197,.359,.049,.991,.031,IRON)
  box(x,11.293,.367,.524,.048,.042,IRON)
  box(x,7.383,.059,1.674,3.407,.179,PINK)
  window(x,7.443,.181,1.239,2.532,ROCK,false)
  for side in S:
   relief(x+side*1.217,8.166,.177,.187,ROCK)
   dot(x+side*1.217,8.166,.23,.087,IRON)
 step_band(L*.5,12.242,.265,L,LIME)
 box(L*.5,13.178,.161,L,.186,.734,TERRA)
 box(L*.5,12.663,.032,L,.978,.332,BRICK.darkened(.21))
 for row in 9:
  box(L*.5,12.354+row*.081,.201,L,.01,.017,BRICK.darkened(.376))
 for i in 5:
  var cx=.242+(L-.484)*i/4.
  box(cx,12.739,.294,.209,.914,.281,LIME)
  box(cx,13.038,.311,.376,.129,.332,ROCK)
 for i in 5:
  var x=.242+(L-.484)*i/4.
  urn(x,12.248,.345,.948)
  urn(x,13.252,.173,.902)
 var cx=L*.49
 dot(cx,5.673,.164,.501,LIME,.176)
 for j in 12:
  var a=TAU*j/12.
  relief(cx+.485*cos(a),5.673+.485*sin(a),.24,.111,LIME)
 dot(cx,5.673,.267,.422,Color("ffcd5b"),.068)
 arc(cx,5.673,.345,.441,.441,.024,GILD,0.,TAU)
 arc(cx,5.673,.316,.399,.399,.036,IRON,0.,TAU)
 for j in 12:
  var a=PI*j/6.
  beam(Vector3(cx+.299*cos(a),5.673+.299*sin(a),.324),Vector3(cx+.375*cos(a),5.673+.375*sin(a),.324),.014,DARK)
 beam(Vector3(cx,5.667,.325),Vector3(cx-.229,5.951,.653),.025,IRON)
 plaque(cx,5.063,.226,"RYNEK 19",.108,DARK)

func heraldry():
 box(L*.5,11.343,.039,L,2.853,.54,LIME)
 for i in 4:
  var x=L*(i+.5)*.25
  var w=.739 if i in [0,3] else 1.063
  box(x,11.099,.329,w,1.383,.066,OCHRE)
  dot(x,11.74,.337,w*.5,OCHRE,.059)
  arc(x,11.74,.386,w*.5,w*.5,.065,ROCK)
  for s in S:box(x+s*(w*.5+.058),11.013,.39,.113,1.551,.124,ROCK)
 for i in 5:
  var x=.196+(L-.392)*i/4.
  box(x,11.532,.344,.212,2.174,.247,LIME)
  box(x,12.969,.077,.32,.721,.419,LIME)
  for s in S:
   arc(x+.449*s,12.989,.211,.377,.452,.109,LIME,PI if s>0. else PI*1.5,PI*1.5 if s>0. else TAU)
  for s in S:
   for j in 8:
    box(x+s*(.186+.044*j),13.227-j*.068,.084,.093,.173,.339,LIME)
  urn(x,13.238,.066,.829)
 step_band(L*.5,12.68,.288,L,LIME)
 box(L*.5,10.231,.392,L,.438,.223,LIME)
 box(L*.5,10.431,.459,L,.068,.296,TERRA)
 box(L*.5,6.392,.067,L,.032,.114,FRESCO)
 box(L*.5,4.876,.088,L,.054,.107,FRESCO)
 for x in [L*.26,L*.74]:
  box(x,7.391,.099,2.486,3.732,.234,OCHRE)
  window(x,7.413,.232,1.624,2.349,LIME)
  box(x,7.427,.409,.116,2.461,.128,ROCK)
  box(x,7.836,.419,1.735,.145,.12,ROCK)
  for s in S:
   arc(x+.553*s,6.043,.24,.392,.241,.031,FRESCO,PI,TAU)
   arc(x+.889*s,8.991,.245,.37,.233,.061,FRESCO)
   relief(x+.919*s,8.83,.237,.161,FRESCO)
  relief(x,9.079,.238,.196,FRESCO)
 # Low-relief ochre cartouche, animal silhouette and flanking figures.
 var center=L*.5
 box(center,5.197,.144,.729,.492,.064,FRESCO)
 box(center,5.483,.191,.976,.079,.087,FRESCO)
 for j in 9:
  dot(center+(j-4)*.042,5.827,.174,.192-.0027*pow(j-4,2),FRESCO)
 dot(center-.143,5.821,.228,.119,FRESCO.lightened(.096))
 dot(center-.394,5.894,.246,.021,DARK)
 arc(center+.318,5.714,.191,.079,.161,.019,FRESCO,0.,PI*.61)
 dot(center-.348,5.859,.166,.183,FRESCO)
 for x in [-.271,-.167,.184,.302]:
  box(center+x,5.601,.181,.074,.273,.041,FRESCO)
 arc(center-.466,5.781,.214,.099,.202,.04,FRESCO,PI,TAU)
 for x in [.287,L*.5,L-.278]:
  var signum=-1. if x<1. else 1.
  var mid=x==L*.5
  dot(x,3.204,.17,.086,FRESCO)
  dot(x+.027*signum,3.167,.198,.064,FRESCO.lightened(.093))
  beam(Vector3(x,3.122,.166),Vector3(x,2.822,.166),.082,FRESCO)
  if mid:
   for j in 10:dot(x,2.731-j*.027,.162,.204-j*.009,FRESCO)
  for s in S:
   var y=3.116+.121*s*signum
   beam(Vector3(x+.071*s,3.056,.149),Vector3(x+.197*s,y,.149),.039,FRESCO)
   beam(Vector3(x+.197*s,y,.149),Vector3(x+.201*s,y+.089*s*signum,.149),.028,FRESCO)
   if not mid:
    beam(Vector3(x+.039*s,2.819,.149),Vector3(x+.133*s,2.607,.149),.058,FRESCO)
    beam(Vector3(x+.133*s,2.607,.149),Vector3(x+.153*s-.042*signum,2.414,.149),.039,FRESCO)
 relief(center,7.819,.149,.397,FRESCO)

func museum():
 buttress(.619,1.554,2.915)
 buttress(L*.522,1.224,2.089)
 box(L*.5,11.418,.019,L,2.926,.457,LIME)
 for j in 6:
  var x=L*(j+.5)/6.
  box(x,11.433,.236,1.872,2.418,.205,ROCK)
  box(x,11.433,.319,1.283,1.869,.064,ASH.lightened(.226))
  for s in S:
   box(x+s*1.023,11.427,.216,.209,2.672,.225,LIME)
   for t in S:box(x+s*.774,11.435+t*1.063,.352,.391,.046,.048,ASH,1,s*t*.763)
  if j==1:
   box(x,10.819,.371,.431,.62,.053,DARK)
   for k in 3:box(x,10.673+k*.141,.403,.392,.033,.036,IRON)
 step_band(L*.5,10.179,.313,L,LIME)
 box(L*.5,10.231,.392,L,.124,.453,TERRA)
 step_band(L*.5,12.939,.17,L,LIME)
 box(L*.5,13.071,.241,L+.075,.084,.563,TERRA)
 for j in 6:
  var x=L*(j+.5)/6.
  for s in S:
   box(x+s*.793,11.435,.363,.264,1.927,.091,LIME)
   box(x,11.435+s*1.081,.366,1.231,.283,.093,LIME)
 for s in S:
  var x=L*.5+(L*.5-.315)*s
  box(x,13.246,.112,.489,.677,.623,ROCK)
  urn(x,13.553,.072,1.013)
  arc(x-.757*s,13.738,.225,.562,.662,.121,LIME,PI if s<0. else PI*1.5,PI*1.5 if s<0. else TAU)
 for x in [L*.22,L*.50,L*.79]:
  for s in S:
   box(x+s*.999,7.435,.069,.109,3.514,.191,ASH)
  step_band(x,9.299,.131,2.378,ASH)
  box(x,5.708,.193,2.413,.129,.333,ROCK)

