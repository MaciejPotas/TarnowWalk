extends RefCounted
# Original metric models. Ground origin, nose along -Z. Axles are symmetric
# about the origin so suspension samples can use +/- wheelbase/2.
const TYPES = ["Miejski","Hatchback","Sedan","Kombi","Klasyczny","SUV","Fastback","Dostawczy"]
# Width, height, length, wheelbase, rolling radius, belt height,
# cowl, roof front, roof rear, deck, roof half-width ratio, hood drop, paint.
const PROFILES = [
 [1.54,1.47,3.25,2.24,.275,.880,-1.15,-.54,.73,1.34,.790,.192,"c0533f"],
 [1.72,1.48,3.98,2.52,.305,.902,-1.26,-.53,.91,1.71,.793,.150,"286495"],
 [1.80,1.42,4.52,2.70,.315,.906,-1.25,-.42,.78,1.66,.787,.142,"948d84"],
 [1.83,1.53,4.61,2.73,.326,.943,-1.33,-.55,1.55,2.06,.819,.163,"355e54"],
 [1.69,1.43,4.27,2.49,.293,.838,-1.04,-.61,.80,1.29,.858,.056,"b49959"],
 [1.92,1.81,4.71,2.84,.376,1.099,-1.39,-.61,1.43,2.03,.841,.121,"4b535e"],
 [1.86,1.405,4.68,2.86,.340,.931,-1.53,-.42,.62,1.98,.769,.184,"edeae1"],
 [1.96,2.17,4.84,3.04,.351,1.015,-1.93,-1.32,2.23,2.31,.909,.151,"d1d6d7"]
]
const SIDES = [-1.0,1.0]
const GLASS_TONE=Color(.199,.322,.371)
const TRIM = Color(.082,.101,.117)
const VOID = Color(.021,.027,.039)
const ALLOY = Color(.740,.767,.786)
const RUBBER = Color(.126,.140,.151)
const CHROME = Color(.913,.928,.937)
const FROST = Color(.865,.900,.936)
const RED = Color(.698,.038,.057)
const AMBER = Color(1.0,.518,.081)
const LEATHER = Color(.181,.184,.198)
const PAINT = 0
const MATTE = 1
const METAL = 2
const GLASS = 3
const BEAM = 4
const STOP = 5
const POWDER = 6
const WINDSCREEN = 7
const DIAL_INK = 8
const DIAL_RED = 9
const DARK_GLASS = Color(.174,.244,.287,.42)
static var library = {}
static var materials = {}

static func dimensions(index:int)->Vector3:
 var p=PROFILES[index]
 return Vector3(p[0],p[1],p[2])

static func wheelbase(index:int)->float:
 return PROFILES[index][3]

static func cockpit(index:int)->Vector3:
 var p=PROFILES[index]
 return Vector3(-p[0]*.226,minf(p[1]-.215,p[5]+.403),p[7]+.361)

# Cluster and column share one datum with their animated meshes. Keep the
# full 140 km/h sweep above the apparent rim, including in the low coupé.
static func dash_line(i:int)->float:
 var belt0=PROFILES[i][5]
 return belt0+.013+maxf(0.,cockpit(i).y-belt0-.3)*.65

static func column(i:int)->Vector3:
 var eye=cockpit(i)
 return Vector3(eye.x,dash_line(i)-.107,eye.z-.385)

static func cluster(i:int,s:float)->Vector3:
 var eye=cockpit(i)
 return Vector3(eye.x+s*.082,dash_line(i)+.134,eye.z-.549)

static func _material(kind:int)->Material:
 if materials.has(kind):return materials[kind]
 if kind==WINDSCREEN:
  var glazing=ShaderMaterial.new()
  var pane=Shader.new()
  pane.code="""
shader_type spatial;
render_mode cull_disabled,blend_mix;
void fragment() {
 float edge=pow(1.0-clamp(abs(dot(NORMAL,VIEW)),0.0,1.0),2.6);
 vec3 ray=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
 float haze=smoothstep(-0.15,0.65,ray.y);
 ALBEDO=mix(vec3(0.013,0.034,0.046),vec3(0.074,0.133,0.171),haze);
 ROUGHNESS=0.084;
 METALLIC=0.32;
 SPECULAR=0.78;
 ALPHA=FRONT_FACING ? 0.53+0.4*edge : 0.082+0.149*edge;
}
"""
  glazing.shader=pane
  materials[kind]=glazing
  return glazing
 var m=StandardMaterial3D.new()
 m.vertex_color_use_as_albedo=true
 m.vertex_color_is_srgb=true
 # Keep the dial scale readable in shadow without using brake-light intensity.
 if kind in [DIAL_INK,DIAL_RED]:
  m.roughness=.68
  m.emission_enabled=true
  m.emission=Color(.86,.95,1.) if kind==DIAL_INK else Color(1.,.07,.03)
  m.emission_energy_multiplier=.24 if kind==DIAL_INK else .42
  materials[kind]=m
  return m
 m.roughness=[.242,.727,.252,.093,.162,.178,.887][kind]
 m.metallic=[.43,.017,.84,.21,.23,.23,0.][kind]
 if kind==PAINT:
  m.clearcoat_enabled=true
  m.clearcoat=.91
  m.clearcoat_roughness=.148
 elif kind==GLASS:
  m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
  m.cull_mode=BaseMaterial3D.CULL_DISABLED
 elif kind in [BEAM,STOP]:
  m.emission_enabled=true
  m.emission=Color(1.,.876,.674) if kind==BEAM else Color(1.,.016,.005)
  m.emission_energy_multiplier=3.0
 materials[kind]=m
 return m

# Surface batches preserve hard panel seams and explicit fillet normals.
class Faces:
 var v=PackedVector3Array()
 var n=PackedVector3Array()
 var c=PackedColorArray()
 var ids=PackedInt32Array()
 func quad(a:Vector3,b:Vector3,d:Vector3,e:Vector3,out:Vector3,col:Color,ns=[]):
  var normal=(d-a).cross(b-e)
  if normal.length_squared()<1e-17:return
  normal=normal.normalized()
  var flip=normal.dot(out)<0.
  if flip:normal=-normal
  var i=v.size()
  v.append(a)
  v.append(b)
  v.append(d)
  v.append(e)
  for j in 4:
   c.append(col)
   n.append(normal if ns.is_empty() else ns[j])
  ids.append(i)
  ids.append(i+2 if flip else i+1)
  ids.append(i+1 if flip else i+2)
  ids.append(i)
  ids.append(i+3 if flip else i+2)
  ids.append(i+2 if flip else i+3)
 func arrays():
  var a=[]
  a.resize(Mesh.ARRAY_MAX)
  a[Mesh.ARRAY_VERTEX]=v
  a[Mesh.ARRAY_NORMAL]=n
  a[Mesh.ARRAY_COLOR]=c
  a[Mesh.ARRAY_INDEX]=ids
  return a

var bins={}
var group="shell"
var idx:int
var w:float
var h:float
var l:float
var axle:float
var radius:float
var belt:float
var cowl:float
var roof_a:float
var roof_b:float
var deck:float
var crown:float
var drop:float
var paint:Color
var sill:float

func layer(kind:int)->Faces:
 if not bins.has(group):bins[group]={}
 if not bins[group].has(kind):bins[group][kind]=Faces.new()
 return bins[group][kind]

func bake():
 var result={}
 for part in bins:
  var mesh=ArrayMesh.new()
  for kind in bins[part]:
   var b=bins[part][kind]
   if b.v.is_empty():continue
   mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,b.arrays())
   mesh.surface_set_material(mesh.get_surface_count()-1,_material(kind))
  result[part]=mesh
 return result

func box(center:Vector3,size:Vector3,col:Color,kind:int=MATTE,r:float=0.,rot:Basis=Basis.IDENTITY):
 var side=layer(kind)
 var half=size*.5
 var rad=minf(r,half[half.min_axis_index()]*.98)
 var flat=half-Vector3.ONE*rad
 for axis in 3:
  var u=(axis+1)%3
  var v=(axis+2)%3
  var us=[-half[u],-flat[u],flat[u],half[u]] if rad>0. else [-half[u],half[u]]
  var vs=[-half[v],-flat[v],flat[v],half[v]] if rad>0. else [-half[v],half[v]]
  for s in SIDES:
   var dir=Vector3.ZERO
   dir[axis]=s
   var rows=[]
   var normals=[]
   for a in us:
    var row=[]
    var nr=[]
    for b in vs:
     var p=dir*half[axis]
     p[u]=a
     p[v]=b
     var core=p.clamp(-flat,flat)
     var normal=(p-core).normalized() if rad>0. else dir
     row.append(center+rot*(core+normal*rad))
     nr.append(rot*normal)
    rows.append(row)
    normals.append(nr)
   for i in us.size()-1:
    for j in vs.size()-1:
     side.quad(rows[i][j],rows[i+1][j],rows[i+1][j+1],rows[i][j+1],rot*dir,col,[normals[i][j],normals[i+1][j],normals[i+1][j+1],normals[i][j+1]])

func tube(a:Vector3,b:Vector3,r:float,col:Color,kind:int=MATTE,count:int=8,caps:bool=true):
 var dir=(b-a).normalized()
 var u=dir.cross(Vector3.UP if absf(dir.y)<.9 else Vector3.RIGHT).normalized()
 var v=dir.cross(u)
 var side=layer(kind)
 var start=u
 for i in count:
  var angle=TAU*(i+1)/count
  var end=u*cos(angle)+v*sin(angle)
  var p=start*r
  var q=end*r
  side.quad(a+p,b+p,b+q,a+q,start,col,[start,start,end,end])
  if caps:
   side.quad(a,a+p,a+q,a,-dir,col)
   side.quad(b,b+p,b+q,b,dir,col)
  start=end

func ring(o:Vector3,axis:Vector3,r:float,section:float,col:Color,kind:int=MATTE,count:int=32):
 var u=axis.cross(Vector3.UP if absf(axis.y)<.9 else Vector3.RIGHT).normalized()
 var v=axis.cross(u)
 var a=u
 var surface=layer(kind)
 for i in count:
  var t=TAU*(i+1)/count
  var b=u*cos(t)+v*sin(t)
  var p=o+a*r
  var q=o+b*r
  var na=a
  var nb=b
  for j in 8:
   var phi=(j+1)*TAU/8.
   var ma=a*cos(phi)+axis*sin(phi)
   var mb=b*cos(phi)+axis*sin(phi)
   surface.quad(p+na*section,q+nb*section,q+mb*section,p+ma*section,na,col,[na,nb,mb,ma])
   na=ma
   nb=mb
  a=b

func set_type(i:int):
 idx=i
 var p=PROFILES[i]
 w=p[0]*.5
 h=p[1]
 l=p[2]*.5
 axle=p[3]*.5
 radius=p[4]
 belt=p[5]
 cowl=p[6]
 roof_a=p[7]
 roof_b=p[8]
 deck=p[9]
 crown=p[10]*w
 drop=p[11]
 paint=Color(p[12])
 sill=radius*.535

func width_at(z:float)->float:
 var corner_length=.207 if idx in [4,7] else .345
 var cut=clampf((absf(z)-l+corner_length)/corner_length,0.,1.)
 var bend=(.089 if idx in [4,7] else .152)*(1.-sqrt(maxf(0.,1.-cut*cut)))
 return w*(1.-bend)

func top(z:float)->float:
 var nose=clampf((cowl-z)/(l+cowl),0.,1.)
 var tail=clampf((z-deck)/(l-deck),0.,1.)
 return belt-drop*nose*nose-(.067 if idx!=4 else .025)*tail*tail

func bottom(z:float)->float:
 var d=absf(absf(z)-axle)
 var arch=radius+.048
 if d>=arch+.015:return sill
 if d>arch:return lerpf(radius,sill,(d-arch)/.015)
 return radius+sqrt(maxf(0.,arch*arch-d*d))

func section(z:float,s:float):
 var width=width_at(z)
 var base=bottom(z)
 var peak=top(z)
 var pts=[]
 var flare=smoothstep(sill,radius*1.25,base)
 for shape in [[.924+.069*flare,0.],[.974+.027*flare,.092],[.997,.39],[1.,.705],[.996,.799],[.972,.902],[.924,.961],[.805,.989],[.610,.992],[.518,.982],[.275,.994],[0.,1.]]:
  var t=shape[1]
  # Compress the flank between the cut-out and the shoulder in one linear
  # mapping. Separate blends above/below the crease can fold over high arches.
  var shoulder=lerpf(sill,peak,.902)
  var vertical=lerpf(base,shoulder,t/.902) if t<.902 else lerpf(sill,peak,t)
  pts.append(Vector3(width*s*shape[0],vertical,z))
 return pts

# The fender opening is cut into the flank itself and returned inwards.
func shell():
 group="shell"
 var samples=[-l,l,0.,cowl,deck,roof_a,roof_b]
 for s in SIDES:
  for d in [.002,.008,.021,.049,.1,.18,.26,.38]:samples.append((l-d)*s)
  var arch=radius+.048
  for d in SIDES:samples.append(axle*s+d*(arch+.015))
  for j in 23:samples.append(axle*s+arch*cos(PI*j/22.))
  for j in 7:samples.append(axle*s*j/7.)
 samples.sort()
 var columns=[]
 for z in samples:
  if columns.is_empty() or z-columns[-1]>.0001:columns.append(z)
 for s in SIDES:
  var strips=[]
  for z in columns:strips.append(section(z,s))
  var normals=[]
  for i in strips.size():
   var row=[]
   var left=strips[maxi(0,i-1)]
   var right=strips[mini(i+1,strips.size()-1)]
   var strip=strips[i]
   for j in strip.size():
    var dy=strip[mini(j+1,strip.size()-1)]-strip[maxi(j-1,0)]
    var dz=(strip[j]-left[j]).normalized()+(right[j]-strip[j]).normalized()
    var n=dy.cross(dz).normalized()*s
    if j==strip.size()-1:n.x=0.
    if i==0:n=n.lerp(Vector3.FORWARD,.71)
    elif i==strips.size()-1:n=n.lerp(Vector3.BACK,.71)
    row.append(n.normalized())
   normals.append(row)
  for i in strips.size()-1:
   var a=strips[i]
   var b=strips[i+1]
   var na=normals[i]
   var nb=normals[i+1]
   var wheel=a[0].y>sill+.001 or b[0].y>sill+.001
   var inner=a[0].z>=cowl and b[0].z<=deck
   for j in a.size()-1:
    if inner and j>=6:continue
    var shade=paint
    if j==0:shade=paint.lerp(Color(.303,.287,.253),.299+.098*sin(i*.27))
    if j==1:shade=paint.lerp(Color(.361,.32,.294),.041+.015*cos(i*.21))
    if j==0 and idx in [5,7]:shade=RUBBER
    layer(PAINT).quad(a[j],a[j+1],b[j+1],b[j],na[j],shade,[na[j],na[j+1],nb[j+1],nb[j]])
   if inner:
    var lp=Vector3(s*w*.819,belt-.056,a[0].z)
    var rp=Vector3(s*w*.819,belt-.056,b[0].z)
    layer(MATTE).quad(a[6],b[6],rp,lp,Vector3.UP,TRIM)
    layer(MATTE).quad(lp,rp,Vector3(rp.x,sill,rp.z),Vector3(lp.x,sill,lp.z),Vector3.LEFT*s,LEATHER)
   var inset=Vector3(s*.304,0.,0.)
   layer(MATTE).quad(a[0],b[0],b[0]-inset,a[0]-inset,Vector3.DOWN,VOID)
   if wheel:
    var p=a[0]-inset
    var q=b[0]-inset
    layer(MATTE).quad(p,q,Vector3(q.x,sill,q.z),Vector3(p.x,sill,p.z),Vector3.RIGHT*s,VOID)
    tube(a[0],b[0],.017 if idx in [5,7] else .009,TRIM if idx in [5,7] else paint,PAINT,6,false)
  for end in SIDES:
   var rim=strips[0] if end<0. else strips[-1]
   var center=Vector3(0.,(rim[0].y+rim[-1].y)*.5,l*end)
   for j in rim.size()-1:
    layer(PAINT).quad(center,rim[j],rim[j+1],center,Vector3.BACK*end,paint)
   layer(PAINT).quad(center,Vector3(0.,sill,l*end),rim[0],center,Vector3.BACK*end,paint)
  for end in SIDES:
   var edge=section(l*end,s)
   for dist in [.002,.008,.021,.049,.1,.18,.26,.38]:
    var strip=section((l-dist)*end,s)
    var a=edge[2]+Vector3(s*.004,0.,end*.002)
    var b=strip[2]+Vector3(s*.004,0.,end*.002)
    if dist<.27:
     # Wrap lenses and side markers around each quarter panel.
     var tint=RED if end>0. else (AMBER if idx in [0,4,7] else ALLOY)
     var lo=top(l*end)-(.156 if end<0. else .192)
     var hi=lo+(.064 if end<0. else .086)
     var edge_lo=Vector3(a.x,lo+.105*absf(l*end-a.z),a.z)
     var edge_hi=Vector3(a.x,hi+.057*absf(l*end-a.z),a.z)
     var strip_lo=Vector3(b.x,lo+.105*dist,b.z)
     var strip_hi=Vector3(b.x,hi+.057*dist,b.z)
     var outward=Vector3(s,0.,end)
     layer(PAINT).quad(edge_lo,edge_hi,strip_hi,strip_lo,outward,tint)
     tube(edge_lo,strip_lo,.006,TRIM,MATTE,5,false)
     tube(edge_hi,strip_hi,.005,TRIM,MATTE,5,false)
    var strip_center=Vector3(b.x,sill+.126,b.z)
    var edge_center=Vector3(a.x,sill+.126,a.z)
    var trim=ALLOY if idx==4 else (TRIM if idx in [0,5,7] else paint.darkened(.24))
    if dist<l-axle-radius-.089:tube(edge_center,strip_center,.021,trim,PAINT,8,false)
    edge=strip
   var edge_length=l+cowl if end<0. else l-deck
   if edge_length>.28:
    var start=section(l*end,s)[7]
    for j in 17:
     var p=section((l-edge_length*(j+1)/17.)*end,s)[7]
     tube(start,p,.0033,paint.darkened(.69),MATTE,5,false)
     start=p
  var skirt=axle-radius-.08
  if idx==5:
   box(Vector3((w+.059)*s,sill+.011,.042),Vector3(.211,.087,2.*skirt-.068),TRIM,MATTE,.036)
   for step in 13:
    box(Vector3((w+.074)*s,sill+.061,skirt*(step/7.-.845)),Vector3(.127,.011,.036),ALLOY,METAL)
  box(Vector3((w-.045)*s,sill+.031,0.),Vector3(.080,.083,2.*skirt),TRIM if idx in [5,7] else paint,PAINT,.022)
  var guard=sill+(.264 if idx in [0,4,7] else .094)
  var moulding=TRIM if idx in [0,4,5,7] else paint.darkened(.139)
  box(Vector3((w-.009)*s,guard,0.),Vector3(.043,.056,2.*skirt+.031),moulding,PAINT,.019)
  if idx in [2,3,4,5]:
   box(Vector3((w+.012)*s,guard+.016,0.),Vector3(.009,.012,2.*skirt-.025),ALLOY,METAL)
  if s>0. and idx!=7:
   var port=Vector3(s*(w+.001),belt-.132,axle+.11)
   ring(port,Vector3.RIGHT,.072,.003,paint.darkened(.59),MATTE,28)
 box(Vector3(0.,sill+.038,0.),Vector3(w*1.41,.078,l*1.938),VOID)
 for zz in [cowl,deck]:
  box(Vector3(0.,(belt+sill)*.5-.023,zz),Vector3(w*1.67,belt-sill-.045,.044),TRIM)
 box(Vector3(0.,sill+.127,(cowl+deck)*.5),Vector3(w*1.65,.092,deck-cowl),VOID)
 cabin()
 faces()
 cabin_detail()
 coachwork()
 parked_snow()
 wheels()

func coachwork():
 group="detail"
 for s in SIDES:
  # Raised arch mouldings follow the wheel cut-out, including the flare.
  for end in SIDES:
   var last=null
   for i in 23:
    var z=axle*end+(radius+.048)*cos(PI*i/22.)
    var q=section(z,s)[0]+Vector3(s*.006,.004,0.)
    if last!=null:tube(last,q,.014 if idx in [5,7] else .009,ALLOY if idx in [0,4] else RUBBER,METAL if idx in [0,4] else MATTE,7,false)
    last=q
  var edge=w+.008
  if idx in [0,2,4,6]:
   tube(Vector3(s*edge,belt-.194,-l+.379),Vector3(s*edge,belt-.194,l-.379),.006,ALLOY,METAL)
  if idx in [0,4]:
   for end in SIDES:
    var bumper=Vector3(s*w*.624,sill+.12,end*(l+.069))
    box(bumper,Vector3(.084,.202,.064),TRIM,MATTE,.029)
    box(bumper+Vector3(0,0,end*.028),Vector3(.045,.174,.026),ALLOY,METAL,.012)
   tube(Vector3(s*w*.845,sill+.128,-l-.061),Vector3(s*w*.559,sill+.128,-l-.061),.017,CHROME,METAL)
  if idx in [1,3,5,6]:
   var indicator=corner(s,-1.,.142)+Vector3(s*.182,.016,.059)
   box(indicator,Vector3(.069,.015,.018),AMBER,0,.006)
 if idx in [0,4]:
  # Timber slats on chrome rain-gutter feet and a strapped valise.
  group="shell"
  var centre=(roof_a+roof_b)*.5
  for s in SIDES:
   for end in SIDES:
    var foot=Vector3(s*crown*.83,h-.034,centre+end*.399)
    tube(foot,foot+Vector3.UP*.135,.019,ALLOY,METAL)
   tube(Vector3(s*crown*.83,h+.108,centre-.452),Vector3(s*crown*.83,h+.108,centre+.452),.016,CHROME,METAL)
   box(Vector3(0,h+.083,centre+.396*s),Vector3(crown*1.72,.036,.048),ALLOY,METAL,.013)
  for j in 7:
   box(Vector3((j-3)*crown*.222,h+.112,centre),Vector3(.078,.023,.898),Color("945e3e"),1,.009)
  if idx==4:
   var bag=Vector3(.036,h+.243,centre)
   box(bag,Vector3(.829,.244,.504),Color("824932"),1,.049)
   box(bag+Vector3.UP*.036,Vector3(.835,.012,.51),Color("be8555"),1,.005)
   for s in SIDES:
    var buckle=bag+Vector3(s*.293,0,0)
    box(buckle,Vector3(.047,.256,.521),Color("412926"),1,.018)
    box(buckle+Vector3.BACK*.258,Vector3(.064,.046,.014),Color("d9a153"),2,.006)
   box(bag+Vector3.BACK*.272,Vector3(.169,.031,.033),TRIM,1,.014)

func corner(s:float,end:float,t:float):
 var a=cowl if end<0. else deck
 var b=roof_a if end<0. else roof_b
 var x=lerpf(width_at(a)*.924,crown,t)+sin(t*PI)*.024
 return Vector3(s*x,lerpf(belt-.035,h-.057,t),lerpf(a,b,t))

func flank(s:float,t:float,z:float):
 var a=corner(s,-1.,t)
 var b=corner(s,1.,t)
 return Vector3(a.x+(b.x-a.x)*clampf((z-a.z)/(b.z-a.z),0.,1.),a.y,z)

func windshield(end:float,t:float,x:float):
 var p=corner(1.,end,t)
 p.x*=x
 p.z+=end*(1.-x*x)*(.0 if idx==7 and end>0. else (.070 if idx!=4 else .030))*sin(t*PI)
 if idx==7 and end>0.:
  # Flush cargo doors follow the rear face down to the bumper. The
  # lateral shoulder rounds into the wraparound corner lamp recess.
  var outer=smoothstep(.72,1.,absf(x))
  p.z=lerpf(l+.004-t*.035,p.z,outer)
  p.y-=.039*(1.-t)*(1.-outer)
 else:
  p.y+=.037*(1.-x*x)
 return p

# Swept elbow with shared ring normals. The turn is tangent to the last
# pillar segment at the base and to the longitudinal rail at the crown.
func shoulder_joint(side:float,sign0:float,flange:float):
 var apex=corner(side,sign0,1.)
 var lift=(apex-corner(side,sign0,5./6.)).normalized()
 var rail=-sign0*Vector3.BACK
 var start=apex-lift*.057
 var finish=apex+rail*.057
 var axis=lift.cross(rail).normalized()
 var prev=[]
 var old_ns=[]
 for j in 9:
  var t=j*.125
  var q=start.lerp(apex,t).lerp(apex.lerp(finish,t),t)
  var tangent=lift.lerp(rail,t).normalized()
  var radial=tangent.cross(axis)
  var radius0=lerpf(flange,.043,t)
  var row=[]
  var ns=[]
  for k in 16:
   var a=TAU*k/16.
   var n=axis*cos(a)+radial*sin(a)
   row.append(q+n*radius0)
   ns.append(n)
  if j:
   for k in 16:
    layer(PAINT).quad(prev[k-1],prev[k],row[k],row[k-1],ns[k],paint,[old_ns[k-1],old_ns[k],ns[k],ns[k-1]])
  prev=row
  old_ns=ns

func cabin():
 group="shell"
 var front=roof_a+.66
 var rear=roof_b-.19 if idx!=7 else front+.105
 for s in SIDES:
  for j in 6:
   var t=j/6.
   var u=(j+1)/6.
   var a=corner(s,-1.,t)
   var b=corner(s,-1.,u)
   var c=corner(s,1.,u)
   var d=corner(s,1.,t)
   var door_end=front if idx==7 else d.z
   var door_top=front if idx==7 else c.z
   layer(WINDSCREEN).quad(a,b,flank(s,u,door_top),flank(s,t,door_end),Vector3.RIGHT*s,DARK_GLASS)
   if idx==7:
    layer(PAINT).quad(flank(s,t,front),flank(s,u,front),c,d,Vector3.RIGHT*s,paint)
   var forward0=(b-a).normalized()
   var back0=(c-d).normalized()
   var rear_size=.061 if idx in [1,3,5,7] else .046
   tube(a-forward0*.008,b+forward0*(-.054 if j==5 else .008),.043,paint,PAINT,16)
   tube(d-back0*.009,c+back0*(-.054 if j==5 else .009),rear_size,paint,PAINT,16)
   if j==5:
    shoulder_joint(s,-1.,.043)
    shoulder_joint(s,1.,rear_size)
   var post=front+(.188 if idx==0 else (.103 if idx==6 else .0))
   var post0=flank(s,.051 if j==0 else t,post)
   var post1=flank(s,.943 if j==5 else u,post)
   var post_axis=(post1-post0).normalized()
   tube(post0-post_axis*.009,post1+post_axis*.009,.039,TRIM,MATTE,12,true)
   if idx in [1,3,5]:
    tube(flank(s,t,rear+.19*(1.-t)),flank(s,u,rear+.19*(1.-u)),.023,TRIM,MATTE,6,false)
  tube(corner(s,-1.,0.),corner(s,1.,0.),.042,paint,PAINT)
  tube(corner(s,-1.,1.)+Vector3.BACK*.054,corner(s,1.,1.)-Vector3.BACK*.054,.043,paint,PAINT,16)
  tube(corner(s,-1.,.082),corner(s,1.,.082),.012,TRIM,MATTE)
  tube(corner(s,-1.,.064),corner(s,1.,.064),.009,ALLOY,METAL)
  # Triangular opaque sail panels at the rear edge of each window.
  if idx!=7:
   var span=[.097,.203,.176,.183,.137,.229,.193,.137][idx]
   for j in 6:
    var p=corner(s,1.,j/6.)+Vector3.RIGHT*s*.002
    var q=corner(s,1.,(j+1)/6.)+Vector3.RIGHT*s*.002
    var a=p-Vector3.BACK*span*(1.-j/9.)
    var b=q-Vector3.BACK*span*(1.-(j+1)/9.)
    layer(PAINT).quad(a,b,q,p,Vector3.RIGHT*s,paint)
    layer(MATTE).quad(a,b,q,p,Vector3.LEFT*s,LEATHER)
    tube(a,b,.012,TRIM,MATTE,6,false)
  if idx in [3,5]:
   var aa=Vector3(s*crown*.83,h+.043,roof_a+.12)
   var bb=Vector3(s*crown*.83,h+.043,roof_b-.18)
   tube(aa,bb,.023,ALLOY,METAL)
   for p in [aa,bb]:tube(p,p+Vector3.DOWN*.080,.033,TRIM)
  if idx==7:
   for z in [front+.069,1.128]:
    var lower=section(z,s)
    for k in 6:tube(lower[k],lower[k+1],.005,VOID,MATTE,6,false)
    var lastp=lower[6]
    for k in 7:
     var p=flank(s,k/6.,z)+Vector3.RIGHT*s*.009
     tube(lastp,p,.007,TRIM,MATTE,6,false)
     lastp=p
   tube(flank(s,.943,front+.075),flank(s,.943,1.118),.007,TRIM)
   box(Vector3(s*w,.789,front+.247),Vector3(.051,.047,.227),TRIM,MATTE,.019)
   for z in [front+.197,1.261]:
    var extent=1.114-z if z<1. else .889
    for t in [.086,.879]:
     tube(flank(s,t,z),flank(s,t,z+extent),.015,paint.darkened(.142),PAINT)
    for zz in [z,z+extent]:
     for k in 5:
      tube(flank(s,.086+k*.1586,zz),flank(s,.086+(k+1)*.1586,zz),.015,paint.darkened(.142),PAINT)
   box(Vector3(s*w,.789,1.408),Vector3(.018,.064,1.390),TRIM)
 for end in SIDES:
  for i in 12:
   var x=i/6.-1.
   var xx=(i+1)/6.-1.
   for j in 6:
    var t=j/6.
    var u=(j+1)/6.
    var a=windshield(end,t,x)
    var b=windshield(end,t,xx)
    var c=windshield(end,u,xx)
    var d=windshield(end,u,x)
    var opaque=idx==7 and end>0.
    layer(PAINT if opaque else WINDSCREEN).quad(a,b,c,d,Vector3.BACK*end,paint if opaque else DARK_GLASS)
    if j==0 and not opaque:tube(a.lerp(b,-.031),b.lerp(a,-.031),.026,TRIM,MATTE,10)
    if j==5:tube(c.lerp(d,-.042),d.lerp(c,-.042),.028,paint,PAINT,12)
   var a=windshield(-1.,1.,x)
   var b=windshield(-1.,1.,xx)
   var c=windshield(1.,1.,xx)
   var d=windshield(1.,1.,x)
   if end<0.:
    layer(PAINT).quad(a,b,c,d,Vector3.UP,Color("eeddb8") if idx in [0,4] else paint)
    layer(MATTE).quad(a,b,c,d,Vector3.DOWN,LEATHER)
    var aa=a.lerp(d,.055+.026*sin(14.*x))
    var bb=b.lerp(c,.055+.026*sin(14.*xx))
    var cc=b.lerp(c,.945+.012*cos(19.*xx))
    var dd=a.lerp(d,.945+.012*cos(19.*x))
    var lift=Vector3.UP*.029
    group="snow"
    layer(POWDER).quad(aa+lift,bb+lift,cc+lift,dd+lift,Vector3.UP,FROST)
    for pair in [[aa,bb],[cc,dd]]:tube(pair[0]+lift,pair[1]+lift,.016,FROST,POWDER,6,false)
    group="shell"
 if idx!=7:
  group="detail"
  for step in 7:
   var t=.184+.086*step
   var prev=windshield(1.,t,-.897)
   for k in 10:
    var point=windshield(1.,t,(k+1)*.1794-.897)
    tube(prev,point,.0013,Color(.247,.142,.104),METAL,4,false)
    prev=point
  group="shell"
 if idx==5:
  for z in [roof_a+.383,roof_b-.391]:
   box(Vector3(0.,h+.084,z),Vector3(crown*1.774,.041,.086),TRIM,MATTE,.017)
   for s in SIDES:box(Vector3(crown*.833*s,h+.064,z),Vector3(.11,.086,.159),TRIM,MATTE,.036)
 if idx in [1,3,5,6]:
  box(Vector3(0.,h-.035,roof_b+.051),Vector3(crown*1.96,.053,.17),paint,PAINT,.024)
 if idx==7:
  for j in 6:
   var o=Vector3.BACK*.003
   tube(windshield(1.,j/6.,0.)+o,windshield(1.,(j+1)/6.,0.)+o,.007,TRIM,MATTE,6,false)
  tube(Vector3(0.,sill+.07,l+.006),Vector3(0.,belt-.063,l+.006),.008,TRIM)
  tube(Vector3(0.,belt-.063,l+.006),windshield(1.,0.,0.)+Vector3.BACK*.003,.007,TRIM)
  for j in 12:
   var a=windshield(1.,0.,j/6.-1.)
   var b=windshield(1.,0.,(j+1)/6.-1.)
   layer(PAINT).quad(a,b,b-Vector3.UP*.046,a-Vector3.UP*.046,Vector3.BACK,paint)
  for s in SIDES:
   tube(Vector3(.346*s,sill+.059,l+.009),Vector3(.346*s,belt-.061,l+.009),.004,paint.darkened(.41))
  for s in SIDES:
   for yr in [1.223,1.899]:
    box(Vector3(s*crown*.896,yr,2.307-(yr-1.223)*.078),Vector3(.108,.047,.045),ALLOY,METAL,.017)
  box(Vector3(.119,1.186,l+.021),Vector3(.154,.061,.046),TRIM,MATTE,.012)
  for s in SIDES:
   tube(Vector3(.641*s,sill+.062,l+.006),Vector3(.641*s,belt-.063,l+.006),.005,TRIM)
   tube(Vector3(.641*s,belt-.063,l+.006),Vector3(.641*s,h-.146,l-.031),.005,TRIM)
   tube(Vector3(.641*s,h-.146,l-.031),Vector3(.0,h-.146,l-.031),.005,TRIM)
  box(Vector3(0.,1.183,-.441),Vector3(1.746,1.684,.072),LEATHER,MATTE,.032)

# Registration glyphs are original 3x5 stamped dies. All codes fictional.
const DIGITS = ["75557","26227","71747","71717","55711","74717","74757","71111","75757","75717","72222","55755","55557"]
func plate(end:float,y:float):
 var pos=Vector3(0.,y,end*(l+(.083 if end<0. else .042)))
 box(pos,Vector3(.548,.135,.030),VOID)
 box(pos+Vector3.BACK*end*.017,Vector3(.524,.112,.009),Color(.866,.874,.823))
 box(pos+Vector3(-end*.238,0.,end*.023),Vector3(.040,.108,.005),Color(.064,.163,.480),PAINT)
 var code=[10,11,12,idx+1,(idx*3+9)%10,(idx*7+1)%10,(idx*2+3)%10]
 for i in code.size():
  var glyph=DIGITS[code[i]]
  for j in 5:
   for k in 3:
    if int(glyph[j])&(4>>k):
     var p=pos+Vector3(end*(-.194+i*.062+k*.015+(.020 if i>=3 else 0.)),(2-j)*.016,end*.026)
     layer(MATTE).quad(p+Vector3(-.0077,.0081,0.),p+Vector3(.0077,.0081,0.),p+Vector3(.0077,-.0081,0.),p+Vector3(-.0077,-.0081,0.),Vector3.BACK*end,VOID)

func faces():
 var front_y=top(-l)-.116
 var rear_y=top(l)-.144
 var retro=idx==4
 for end in SIDES:
  group="shell"
  var y=sill+.115
  box(Vector3(0.,y,end*(l-.069)),Vector3(w*1.751,.205,.251),TRIM if idx in [4,5,7] else paint,PAINT,.089)
  box(Vector3(0.,sill+.028,end*(l+.006)),Vector3(w*1.58,.069,.059),RUBBER,MATTE,.021)
  if end>0.:
   for s in SIDES:
    box(Vector3(w*s*.583,y+.038,l+.053),Vector3(.162,.041,.016),RED,PAINT,.008)
    for i in [1,2]:tube(Vector3(s*w*i*.279,y,l+.052),Vector3(s*w*i*.279,y,l+.058),.016,TRIM)
  box(Vector3(0.,y-.068,end*(l+.021)),Vector3(w*1.555,.041,.067),ALLOY if retro else TRIM,METAL,.017)
  if end<0.:
   box(Vector3(0.,y+.037,-l-.051),Vector3(w*1.06,.124,.049),VOID,MATTE,.021)
   for j in 3:
    box(Vector3(0.,y-.003+j*.033,-l-.078),Vector3(w*1.026,.009,.009),LEATHER,METAL)
   for j in 7:
    box(Vector3(w*(j-3)*.131,y+.039,-l-.077),Vector3(.009,.107,.008),TRIM,METAL)
   if idx in [5,7]:
    var ht=.359 if idx==5 else .411
    var y0=front_y-.091
    box(Vector3(0.,y0,-l-.037),Vector3(w*.84,ht,.113),ALLOY,METAL,.055)
    box(Vector3(0.,y0,-l-.089),Vector3(w*.802,ht-.041,.051),VOID,MATTE,.025)
    if idx==5:
     for n in 11:
      box(Vector3((n-5)*.064,y0,-l-.116),Vector3(.018,ht-.066,.025),ALLOY,METAL,.006)
    else:
     for n in 5:
      box(Vector3(0.,y0+(n-2)*.064,-l-.116),Vector3(.702,.023,.024),LEATHER,METAL,.007)
    tube(Vector3(0.,y0,-l-.125),Vector3(0.,y0,-l-.149),.056,ALLOY,METAL,18)
   elif idx==2:
    for s in SIDES:
     var a=Vector3(s*w*.208,front_y-.017,-l-.037)
     var rot=Basis(Vector3.BACK,s*.093)
     box(a,Vector3(.366,.185,.102),CHROME,METAL,.05,rot)
     box(a+Vector3.FORWARD*.046,Vector3(.341,.151,.041),VOID,MATTE,.018,rot)
     for n in 7:
      box(a+rot*Vector3((n-3)*.045,0.,-.067),Vector3(.01,.129,.012),ALLOY,METAL,0.,rot)
   elif idx!=6:
    box(Vector3(0.,front_y,-l-.010),Vector3(w*.865,.153,.045),ALLOY,METAL,.021)
    box(Vector3(0.,front_y,-l-.024),Vector3(w*.843,.137,.036),VOID,MATTE,.016)
    for i in (6 if idx in [5,7] else 4):
     box(Vector3(0.,front_y-.053+i*(.021 if idx in [5,7] else .034),-l-.044),Vector3(w*.787,.007,.009),ALLOY if retro else LEATHER,METAL)
   else:
    box(Vector3(0.,front_y,-l-.01),Vector3(w*1.15,.036,.03),TRIM)
   if idx not in [5,7]:tube(Vector3(0.,front_y,-l-.043),Vector3(0.,front_y,-l-.071),.043,ALLOY,METAL,12)
  else:
   box(Vector3(0.,rear_y,l+.009),Vector3(w*.894,.036,.051),ALLOY if idx!=6 else RED,METAL,.013)
   if idx!=6:
    tube(Vector3(-.51,sill+.032,l-.119),Vector3(-.51,sill+.032,l+.035),.044,ALLOY,METAL,14)
    tube(Vector3(-.51,sill+.032,l+.036),Vector3(-.51,sill+.032,l+.038),.035,VOID,MATTE,14)
  group="detail"
  var inset=sill+.23 if idx in [5,7] else maxf(front_y-.189,sill+.263)
  plate(end,inset if end<0. else rear_y-.143)
 for s in SIDES:
  group="shell"
  var pos=Vector3(s*w*.633,front_y,-l-(.006 if idx in [0,1] else .031))
  var tilt=Basis(Vector3.BACK,s*[.116,.237,.119,.067,0.,.019,.197,.043][idx])
  if retro:
   for i in 2:
    var p=pos+Vector3.RIGHT*s*(i-.5)*.165
    tube(p+Vector3.BACK*.037,p+Vector3.FORWARD*.023,.081,CHROME,METAL,18)
    tube(p+Vector3.FORWARD*.023,p+Vector3.FORWARD*.029,.069,ALLOY,PAINT,18)
    ring(p+Vector3.FORWARD*.029,Vector3.FORWARD,.054,.004,TRIM,METAL,18)
    for j in range(-4,5):
     var half=sqrt(.052*.052-j*j*.000121)
     var center=p+Vector3(j*.011,0.,-.030)
     tube(center-Vector3.UP*half,center+Vector3.UP*half,.002,CHROME,METAL,4,false)
    group="beam"
    tube(p+Vector3.FORWARD*.030,p+Vector3.FORWARD*.032,.064,CHROME,BEAM,18)
    group="shell"
  else:
   var tall=[.157,.136,.128,.145,.135,.169,.103,.179][idx]
   if idx in [0,1]:
    var rounded=pos+Vector3.BACK*.034
    box(rounded,Vector3(w*.441,tall*1.387,.121),paint,PAINT,.056,tilt)
    var shade=pos+Vector3.FORWARD*.029
    box(shade,Vector3(w*.395,tall*.963,.031),VOID,MATTE,.015,tilt)
   else:
    box(pos,Vector3(w*.395,tall,.087),TRIM,PAINT,.029,tilt)
   box(pos+Vector3.FORWARD*.023,Vector3(w*.375,tall*.799,.04),ALLOY if idx not in [1,6] else GLASS_TONE,METAL,.018,tilt)
   if idx==0:
    tube(pos+Vector3.FORWARD*.027,pos+Vector3.FORWARD*.045,.084,CHROME,METAL,22)
    tube(pos+Vector3.FORWARD*.045,pos+Vector3.FORWARD*.049,.071,GLASS_TONE,PAINT,22)
   if idx in [1,2,6]:
    var cap=pos+tilt*Vector3(-s*w*.184,-tall*.147,-.028)
    var d=Vector3(-s*.114,tall*.331,0.)
    layer(METAL).quad(cap,cap+d,cap+Vector3.UP*tall*.481,cap,Vector3.FORWARD,ALLOY)
   if idx in [3,5,7]:
    var sink=pos+Vector3(0.,-.162,-.008)
    box(sink,Vector3(w*.352,.134,.061),TRIM,PAINT,.024)
    for k in 3:
     box(sink+Vector3(0.,-.043+.042*k,-.032),Vector3(.233,.014,.017),CHROME if idx==5 else ALLOY,METAL)
   if idx in [1,2,6]:
    var node=pos+Vector3(s*w*.084,-.139,.004)
    var lean=Basis(Vector3.BACK,s*.167)
    box(node,Vector3(.176,.155,.069),paint.darkened(.28),PAINT,.03,lean)
    box(node+Vector3.FORWARD*.029,Vector3(.146,.139,.043),TRIM,MATTE,.021,lean)
    if idx==6:
     for line in 3:
      box(node+lean*Vector3((line-1)*.039,0.,-.052),Vector3(.013,.092,.008),ALLOY,METAL)
    else:
     tube(node+Vector3.FORWARD*.049,node+Vector3.FORWARD*.058,.046,ALLOY,METAL,18)
     tube(node+Vector3.FORWARD*.058,node+Vector3.FORWARD*.060,.036,GLASS_TONE,PAINT,18)
   var lenses=[1,2,2,3,2,2,4,1][idx]
   for i in lenses:
    var p=pos+tilt*Vector3(s*w*(i-(lenses-1)*.5)*.298/lenses,0.,-.044)
    if idx in [3,6,7]:
     var scale_w=w*.253/lenses
     box(p,Vector3(scale_w,.57*tall,.019),TRIM,MATTE,.007,tilt)
     box(p+Vector3.FORWARD*.012,Vector3(scale_w*.811,.391*tall,.012),GLASS_TONE,PAINT,.006,tilt)
     group="beam"
     box(p+Vector3.FORWARD*.019,Vector3(scale_w*.805,.328*tall,.005),CHROME,BEAM,0.,tilt)
     group="shell"
     continue
    var r=minf(tall*.326,.051)
    tube(p,p+Vector3.FORWARD*.008,r,ALLOY,PAINT,12)
    ring(p+Vector3.FORWARD*.008,Vector3.FORWARD,r,.004,CHROME,METAL,16)
    tube(p+Vector3.FORWARD*.008,p+Vector3.FORWARD*.009,r*.657,Color(.194,.264,.307),PAINT,12)
    group="beam"
    tube(p+Vector3.FORWARD*.009,p+Vector3.FORWARD*.010,r*.932,CHROME,BEAM,12)
    group="shell"
   box(pos+tilt*Vector3(0.,.342*tall,-.044),Vector3(.330*w,.011,.013),CHROME,METAL,0.,tilt)
   group="beam"
   box(pos+tilt*Vector3(0.,.342*tall,-.047),Vector3(.330*w,.011,.013),CHROME,BEAM,0.,tilt)
   group="shell"
  box(pos+Vector3(s*w*.19,.009,-.017),Vector3(.033,.051,.030),AMBER,PAINT,.012)
  if idx in [0,1]:
   # Continuous molded lens extending into the stamped headlamp recess.
   var slope=.015 if idx==0 else .023
   var edge=layer(WINDSCREEN)
   for step in 16:
    var t=step/8.-1.
    var u=(step+1)/8.-1.
    var y1=.086*sqrt(maxf(.0,1.-t*t))
    var y2=.086*sqrt(maxf(.0,1.-u*u))
    var a=pos+tilt*Vector3(t*w*.189,.0,-.045-slope*(1.-t*t))
    var b=pos+tilt*Vector3(u*w*.189,.0,-.045-slope*(1.-u*u))
    var high=tilt*Vector3.UP
    edge.quad(a+high*y1,b+high*y2,b-high*y2,a-high*y1,Vector3.FORWARD,DARK_GLASS)
    tube(a+high*y1,b+high*y2,.005,ALLOY,METAL,6,false)
    tube(a-high*y1,b-high*y2,.005,ALLOY,METAL,6,false)
   if idx==0:
    var center=Vector3(s*w*.642,sill+.237,-l-.016)
    box(center,Vector3(.157,.121,.061),TRIM,MATTE,.029)
    tube(center+Vector3.FORWARD*.027,center+Vector3.FORWARD*.036,.046,ALLOY,METAL,15)
    tube(center+Vector3.FORWARD*.036,center+Vector3.FORWARD*.038,.034,GLASS_TONE,PAINT,15)
  var tail=Vector3(s*w*.621,rear_y,l+.016)
  var size=Vector3(w*.426,.127,.067)
  if idx==1:
   tail.y-=.036
   size=Vector3(.242,.185,.069)
  if idx in [2,6]:
   var ext=Vector3(.36*s,rear_y+.036,l+.034)
   box(ext,Vector3(.195,.058,.044),RED,PAINT,.019)
  if idx==5:
   var edge=Vector3(.748*s,rear_y-.092,l+.014)
   box(edge,Vector3(.133,.271,.071),RED,PAINT,.032)
  if idx==4:
   size=Vector3(.322,.168,.075)
   box(tail,Vector3(.356,.189,.069),CHROME,METAL,.016)
  if idx in [1,2,3,5,6]:
   var a=Vector3(.454*s,rear_y+.088,l+.006)
   var b=a-Vector3.UP*.396
   tube(a,b,.004,TRIM)
   tube(b,Vector3(.0,b.y,b.z),.004,TRIM)
   tube(a,Vector3(s*.485,belt-.061,l-.032),.004,TRIM)
  if idx in [3,7]:
   size=Vector3(.131,.371,.073)
   tail.x=s*w*.749
   tail.y-=.088
  box(tail,size,RED,PAINT,.032)
  box(tail+Vector3(0.,-size.y*.206,.033),Vector3(size.x*.89,.027,.014),ALLOY,METAL)
  for j in 9:
   box(tail+Vector3(size.x*(j-4)*.096,.263*size.y,.033),Vector3(.003,.394*size.y,.005),Color(.426,.039,.037),PAINT)
  group="tail"
  box(tail+Vector3(0.,size.y*.230,.035),Vector3(size.x*.84,.03,.014),RED,STOP)
  group="brake"
  box(tail+Vector3(0.,size.y*.018,.035),Vector3(size.x*.84,.022,.014),RED,STOP)
  group="detail"
  box(Vector3(s*w*.652,sill+.129,-l-.037),Vector3(.154,.059,.034),TRIM,MATTE,.016)
  box(Vector3(s*w*.652,sill+.129,-l-.057),Vector3(.107,.027,.019),ALLOY,METAL)
  # Door sail and folding mount are anchored at the inclined pillar.
  var joint=corner(s,-1.,.142)
  var foot=corner(s,-1.,.014)
  var tail_mount=foot+Vector3.BACK*.273
  var base=joint+Vector3(s*.018,-.015,.057)
  var outer=joint+Vector3(s*.009,.0,.118)
  layer(MATTE).quad(foot,joint,outer,tail_mount,Vector3.RIGHT*s,TRIM)
  layer(MATTE).quad(foot,joint,outer,tail_mount,Vector3.LEFT*s,LEATHER)
  tube(outer,tail_mount,.012,TRIM)
  tube(joint,outer,.012,TRIM)
  var mirror=base+Vector3(s*.164,.031,.064)
  tube(base+Vector3.LEFT*s*.018,mirror,.023,TRIM,MATTE,12)
  box(base,Vector3(.047,.046,.102),TRIM,MATTE,.019)
  box(mirror,Vector3(.226,.111,.125),paint,PAINT,.035)
  var glass_center=mirror+Vector3.BACK*.075
  var rot=Basis(Vector3.UP,-s*.174)
  box(mirror+Vector3.BACK*.061,Vector3(.199,.109,.037),TRIM,MATTE,.018,rot)
  for n in 23:
   var a=TAU*n/23.
   var b=TAU*(n+1)/23.
   var p=glass_center+rot*Vector3(cos(a)*.094,sin(a)*.046,.009)
   var q=glass_center+rot*Vector3(cos(b)*.094,sin(b)*.046,.009)
   var facet=Color(.272,.356,.428) if sin(a)<.03 else Color(.547,.636,.721)
   layer(METAL).quad(glass_center+Vector3.BACK*.016,p,q,glass_center+Vector3.BACK*.016,Vector3.BACK,facet)
   tube(p,q,.005,TRIM,MATTE,5,false)
  var split=roof_a+.66+(.188 if idx==0 else (.103 if idx==6 else .0))
  var last=split if idx in [0,6,7] else minf(deck-.12,axle-.139)
  var first=maxf(-axle+radius+.032,cowl+.106)
  for z in [first,split,last] if last>split else [first,split]:
   var p=section(z,s)
   for j in 6:
    tube(p[j],p[j+1],.004,VOID,MATTE,5,false)
   tube(p[6],flank(s,.037,z)+Vector3.RIGHT*s*.033,.005,TRIM,MATTE,5,false)
   if z>first:
    var anchor=Vector3(s*w,belt-.184,z-.134)
    box(anchor+Vector3(.009*s,0.,0.),Vector3(.036,.039,.161),ALLOY if idx in [2,3,4,5] else paint,PAINT,.017)
  var path=windshield(-1.,.092,s*.37)
  tube(path+Vector3(-.269,.012,-.015),path+Vector3(.201,.036,-.007),.009,TRIM)
  tube(path+Vector3(.093,.016,-.016),windshield(-1.,.016,s*.17),.009,TRIM)
 group="brake"
 box(Vector3(0.,h-.071,l-.022 if idx==7 else roof_b+.029),Vector3(.42,.025,.031),RED,STOP)

func instrument_num(o:Vector3,value:int,scale_m:float,ink:int=METAL):
 var digits=str(value)
 var display=layer(ink)
 for i in digits.length():
  var bits=DIGITS[int(digits[i])]
  for y in 5:
   for x in 3:
    if int(bits[y])&(4>>x):
     var center=o+Vector3((i-(digits.length()-1)*.5)*4.+x-1.,2.-y,0.)*scale_m
     var a=Vector3.RIGHT*scale_m*.533
     var b=Vector3.UP*scale_m*.533
     display.quad(center-a-b,center-a+b,center+a+b,center+a-b,Vector3.BACK,CHROME)

func cabin_detail():
 group="interior"
 var eye=cockpit(idx)
 var y=dash_line(idx)
 var z=eye.z-.574
 var rise0=[.008,.023,.004,.013,.011,.036,.0,.052][idx]
 var dash_base=Color("2d2c2d") if idx in [0,4] else (Color("383532") if idx in [2,3] else TRIM)
 box(Vector3(0.,y-.142,z-.149),Vector3(w*1.72,.322,.357),dash_base,MATTE,.064)
 # Glovebox fronts, passenger airbag lid, pull and contrast seam.
 var flap_w=w*(.576 if idx in [0,4] else (.749 if idx in [5,7] else .673))
 var edge0=Vector3(w*.481,y-.026+rise0,z+.023)
 box(edge0,Vector3(flap_w,.105,.093),dash_base.lightened(.053),MATTE,.037)
 box(edge0+Vector3(.0,-.139,.021),Vector3(flap_w,.141,.04),dash_base,MATTE,.018)
 box(edge0+Vector3(.0,-.103,.046),Vector3(.172,.028,.017),ALLOY,METAL,.007)
 if idx in [2,3,5,6]:
  for n in 19:box(edge0+Vector3((n-9)*flap_w*.047,.034,.045),Vector3(.014,.0025,.004),Color("9d8b7b"))
 box(Vector3(0.,y-.015,(z+cowl)*.5-.005),Vector3(w*1.71,.053,z-cowl+.035),TRIM,MATTE,.022)
 box(Vector3(0.,y-.294,z+.077),Vector3(.317,.433,.192),LEATHER,MATTE,.036)
 box(Vector3(0.,y-.447,eye.z),Vector3(.266,.173,.941),TRIM,MATTE,.05)
 tube(Vector3(0.,y-.418,eye.z-.22),Vector3(0.,y-.221,eye.z-.168),.021,ALLOY,METAL)
 box(Vector3(0.,y-.219,eye.z-.168),Vector3(.062,.066,.089),TRIM,MATTE,.03)
 var luxury=idx in [2,3,4,5]
 var inlay=[paint,paint,Color(.432,.242,.135),Color(.306,.221,.148),Color(.554,.332,.121),Color(.427,.348,.277),GLASS_TONE,TRIM][idx]
 for s in SIDES:
  box(Vector3(w*s*.472,y-.076,z+.041),Vector3(w*.683,.049 if luxury else .018,.037),inlay,PAINT,.006)
  if luxury:box(Vector3(w*s*.472,y-.102,z+.043),Vector3(w*.683,.005,.028),ALLOY,METAL)
 if idx in [0,1,7]:
  box(Vector3(0.,y+.022,z+.034),Vector3(.267,.115,.057),LEATHER,MATTE,.021)
  box(Vector3(0.,y+.024,z+.062),Vector3(.162,.069,.009),GLASS_TONE,PAINT)
  instrument_num(Vector3(-.017,y+.024,z+.068),106,.006)
  box(Vector3(.023,y+.012,z+.068),Vector3(.007,.007,.002),CHROME,METAL)
  instrument_num(Vector3(.041,y+.024,z+.068),1,.006)
  for s in SIDES:
   var knob_pos=Vector3(s*.106,y+.023,z+.062)
   tube(knob_pos,knob_pos+Vector3.BACK*.011,.016,ALLOY,METAL,12)
 for s in SIDES:
  var x=s*absf(eye.x)
  var leather=Color(.33,.216,.147) if idx in [2,4] else LEATHER
  box(Vector3(s*w*.809,belt-.177,eye.z+.083),Vector3(.076,.124,1.105),TRIM,MATTE,.037)
  box(Vector3(s*w*.779,belt-.167,eye.z-.207),Vector3(.036,.024,.185),ALLOY,METAL,.011)
  for seat_z in [eye.z+.246,eye.z+1.013]:
   if seat_z>roof_b or (idx==7 and seat_z>eye.z+.4):continue
   box(Vector3(x,belt-.372,seat_z-.208),Vector3(.493,.131,.534),leather,MATTE,.052)
   box(Vector3(x,belt-.136,seat_z),Vector3(.504,.588,.156),leather,MATTE,.063,Basis(Vector3.RIGHT,.106))
   box(Vector3(x,belt+.237,seat_z+.034),Vector3(.249,.204,.132),leather,MATTE,.06)
   for a in SIDES:tube(Vector3(x+a*.058,belt+.101,seat_z+.023),Vector3(x+a*.058,belt+.177,seat_z+.027),.009,ALLOY,METAL)
  box(Vector3(s*w*.692,y-.014,z+.038),Vector3(.143,.054,.047),VOID)
  for n in 3:box(Vector3(s*w*.692,y-.031+.015*n,z+.064),Vector3(.139,.004,.006),LEATHER)
  var diag=cluster(idx,s)
  tube(diag,diag+Vector3.BACK*.041,.076,VOID,MATTE,24)
  ring(diag+Vector3.BACK*.043,Vector3.BACK,.063,.003,ALLOY,METAL,20)
  for mark in 29:
   var theta=PI*(1.249-mark*1.492/28.)
   var v=Vector3(cos(theta),sin(theta),0.)
   var pos=diag+Vector3.BACK*.045
   tube(pos+v*.061,pos+v*(.049 if mark%4==0 else .056),.00164,CHROME if mark<25 else RED,DIAL_INK if mark<25 else DIAL_RED,5)
   if mark%4==0:
    instrument_num(pos+v*.039,int(mark*(5. if s<0. else .25)),.00225,DIAL_INK)
  group="speed" if s<0. else "rpm"
  tube(Vector3.ZERO,Vector3(.058,0.,0.),.00271,RED,STOP,9)
  group="interior"
  tube(diag+Vector3.BACK*.048,diag+Vector3.BACK*.054,.008,ALLOY,METAL)
 var center=cluster(idx,.0)
 box(center+Vector3(.0,-.078,-.059),Vector3(.317,.144,.171),TRIM,MATTE,.023)
 if idx==4:
  for side0 in SIDES:
   var bezel=cluster(idx,side0)
   tube(bezel-Vector3.BACK*.104,bezel+Vector3.BACK*.016,.083,Color("463425"),MATTE,32)
   ring(bezel+Vector3.BACK*.019,Vector3.BACK,.081,.005,ALLOY,METAL,32)
 elif idx in [0,1,6]:
  box(center+Vector3(0.,-.01,-.05),Vector3(.362,.181,.159),TRIM,MATTE,.052)
  for n in 18:
   var a=PI*n/18.
   var b=PI*(n+1)/18.
   var hood=center+Vector3(0.,0.,.019)
   tube(hood+Vector3(.179*cos(a),.084*sin(a),.0),hood+Vector3(.179*cos(b),.084*sin(b),.0),.009,paint if idx==0 else LEATHER,MATTE,10)
 else:
  box(center+Vector3(0.,-.011,-.051),Vector3(.373,.185,.153),TRIM,MATTE,.033)
  box(center+Vector3(0.,.083,-.050),Vector3(.36,.019,.157),LEATHER,MATTE,.009)
  for s in SIDES:
   box(center+Vector3(s*.183,.007,.014),Vector3(.005,.103,.015),ALLOY,METAL,.002)
 if idx in [2,3,5,6]:
  box(Vector3(0.,y+.061,z+.022),Vector3(.248,.154,.052),VOID,MATTE,.018)
  box(Vector3(0.,y+.063,z+.049),Vector3(.222,.122,.009),Color(.071,.169,.207),PAINT)
  var map_center=Vector3(0.,y+.063,z+.055)
  for n in 6:
   var p=map_center+Vector3((n-2.5)*.032,0.,0.)
   tube(p+Vector3(-.017,-.057,0.),p+Vector3(.017,.057,0.),.0013,Color(.288,.446,.483))
  for n in 3:
   var p=map_center+Vector3(0.,(n-1)*.033,0.)
   tube(p+Vector3(-.081,.012,0.),p+Vector3(.081,-.012,0.),.0013,Color(.288,.446,.483))
  var route=[[-.041,-.052],[-.031,-.018],[.029,-.028],[.038,.014],[.086,.034]]
  for n in 4:
   var p=map_center+Vector3(route[n][0],route[n][1],.002)
   var q=map_center+Vector3(route[n+1][0],route[n+1][1],.002)
   tube(p,q,.0031,AMBER)
  tube(map_center+Vector3(.039,.015,.003),map_center+Vector3(.039,.015,.006),.008,CHROME)
 for s in SIDES:
  var vent=Vector3(.079*s,y-.136,z+.181)
  box(vent,Vector3(.137,.071,.028),VOID,MATTE,.012)
  for j in 4:box(vent+Vector3(0.,(j-1.5)*.014,.016),Vector3(.122,.003,.008),ALLOY,METAL)
  var knob=Vector3(.088*s,y-.214,z+.178)
  tube(knob,knob+Vector3.BACK*.029,.031,ALLOY,METAL,18)
  tube(knob+Vector3.BACK*.029,knob+Vector3.BACK*.036,.026,TRIM,MATTE,18)
  instrument_num(knob+Vector3.BACK*.037,21,.003)
 for j in 5:
  box(Vector3((j-2)*.051,y-.301,z+.188),Vector3(.042,.027,.016),TRIM,MATTE,.005)
  box(Vector3((j-2)*.051,y-.301,z+.197),Vector3(.011,.005,.003),AMBER,METAL)
 box(Vector3(0.,y-.214,z+.184),Vector3(.046,.037,.023),RED,PAINT,.006)
 var wheel=column(idx)
 tube(wheel,Vector3(eye.x,y-.092,z),.049,TRIM)
 var pivot=Vector3(0.,.345,.938).normalized()
 group="steering"
 ring(Vector3.ZERO,Vector3.BACK,.172,.018 if idx in [3,5,7] else .016,inlay if idx==4 else LEATHER)
 for spoke in [0.,PI]:
  var t=Basis(Vector3.BACK,spoke)
  box(t*Vector3(.117,.0,.0),Vector3(.098,.055,.041),LEATHER,MATTE,.016,t)
  box(t*Vector3(.117,-.016,.021),Vector3(.086,.009,.006),inlay,PAINT,0.,t)
  if idx in [1,2,3,5,6]:
   for k in 3:
    box(t*Vector3(.093+k*.019,.006,.022),Vector3(.014,.019,.008),TRIM,MATTE,0.,t)
 for t in [0.,PI,PI*1.5]:tube(Vector3.ZERO,Vector3(cos(t),sin(t),0.)*.164,.022,LEATHER)
 tube(Vector3.FORWARD*.029,Vector3.BACK*.03,.077,TRIM,MATTE,20)
 tube(Vector3.BACK*.03,Vector3.BACK*.036,.021,ALLOY,METAL,16)
 group="interior"
 var mirror=Vector3(0.,h-.117,roof_a-.019)
 tube(mirror,mirror+Vector3.UP*.096,.013,TRIM)
 box(mirror,Vector3(.26,.083,.045),TRIM,MATTE,.021)
 for j in 17:
  var y0=(j-8.)*.00371
  var tint=Color(.104,.133,.168).lerp(Color(.499,.599,.654),smoothstep(.0,16.,j))
  box(mirror+Vector3(0.,y0,.023),Vector3(.232-.013*pow(absf(y0)*32.,3.),.00384,.008),tint,METAL)
 for s in SIDES:
  var a=mirror+Vector3(s*.078,.028,.028)
  tube(a,a+Vector3(s*.019,-.056,0.),.004,TRIM)
  box(mirror+Vector3(s*.039,-.021,.028),Vector3(.043,.021,.006),LEATHER,MATTE,.003)
 if idx!=7:
  var aerial=Vector3(0.,h-.029,roof_b-.209)
  tube(aerial,aerial+Vector3(0.,.119,.118),.006,TRIM)

func accumulation(x:float)->float:
 return .078+.022*sin(5.42*x+idx)+.012*sin(13.71*x)+.004*cos(33.*x+idx*.47)

func parked_snow():
 group="snow"
 # Serrated banks at the wipers and rear pane. Leave central glass clear.
 for end in SIDES:
  if idx==7 and end>0.:continue
  for i in 44:
   var x0=i/23.-.9565
   var x1=(i+1)/23.-.9565
   var a=windshield(end,.0,x0)
   var b=windshield(end,.0,x1)
   var c=windshield(end,accumulation(x1),x1)
   var d=windshield(end,accumulation(x0),x0)
   var lift=Vector3(0.,.017,.017*end)
   layer(POWDER).quad(a+lift,b+lift,c+lift,d+lift,Vector3.BACK*end,FROST)
   tube(a+lift,b+lift,.036,FROST,POWDER,6,false)
   var down=Vector3(0.,.031,.02*end)
   layer(POWDER).quad(c+lift,d+lift,d+lift-down,c+lift-down,Vector3.UP,FROST)
  var distance=l+cowl if end<0. else l-deck
  if distance<.34:continue
  var rows=[]
  for j in 9:
   var row=[]
   for i in 23:
    var x=(i-11)/11.
    var start=.137+.044*sin(x*7.+idx)+.026*cos(x*14.)
    var z=end*(l-distance*(start+(.978-start)*j/8.))
    var depth=(.028+.013*cos(x*8.+j*.591))*smoothstep(-.2,1.31,float(j))-.022*pow(absf(x),4.)
    row.append(Vector3(x*w*(.772+.039*cos(j*2.)),top(z)+depth-x*x*.013,z))
   rows.append(row)
  for j in 8:
   var a=rows[j]
   var b=rows[j+1]
   for i in 22:
    layer(POWDER).quad(a[i],a[i+1],b[i+1],b[i],Vector3.UP,FROST.darkened(.024*absf(sin(i+j))))
    if j==0:
     var d=Vector3.DOWN*.019
     layer(POWDER).quad(a[i],a[i+1],a[i+1]+d,a[i]+d,Vector3.BACK*end,FROST)
   for i in [0,22]:
    var d=Vector3.DOWN*.045
    layer(POWDER).quad(a[i],b[i],b[i]+d,a[i]+d,Vector3.RIGHT*signf(a[i].x),FROST)
 for s in SIDES:
  tube(corner(s,-1.,1.)+Vector3.UP*.037,corner(s,1.,1.)+Vector3.UP*.037,.022,FROST,POWDER,8)

# Flush metal and rubber bands share the two existing wheel surfaces.
func wheel_band(offset:float,inner:float,outer:float,tone:Color,kind:int):
 var surface=layer(kind)
 var center=Vector3.RIGHT*offset
 var a=Vector3.UP
 for j in 32:
  var t=(j+1)*TAU/32.
  var b=Vector3(0.,cos(t),sin(t))
  surface.quad(center+a*inner,center+a*outer,center+b*outer,center+b*inner,Vector3.RIGHT,tone)
  a=b

func wheel_insert(r:float,side:float):
 var axis=Vector3.RIGHT
 var lip=axis*side*1.013
 wheel_band(side*1.009,.678*r,.691*r,TRIM,MATTE)
 wheel_band(side*1.008,.776*r,.786*r,Color(.174,.183,.193),MATTE)
 # A single valve between spokes also makes small wheel rotations legible.
 var angle=PI/float([7,5,9,10,12,6,5,8][idx])
 var valve=Vector3(0.,cos(angle),sin(angle))
 tube(lip+valve*.612*r,lip+axis*.009+valve*.514*r,.0057,VOID,MATTE,6)
 if idx in [4,7]:
  # Domed bright centre on the classic. Recessed steel on the delivery van.
  var van=idx==7
  var tone=Color(.462,.491,.529) if van else CHROME
  var rim=.549 if van else .423
  tube(axis*side*.92,lip,r*rim,tone,METAL,32)
  wheel_band(lip.x+.001,.315*r,.351*r,TRIM,MATTE)
  var count=8 if van else 12
  for j in count:
   var rot=Basis(axis,(j+.5)*TAU/count)
   var at=lip+rot*Vector3(0.,r*(.451 if van else .383),0.)
   tube(at,at+axis*.002,r*(.059 if van else .026),VOID,MATTE,8)
  if not van:
   tube(lip,lip+axis*.016,.302*r,ALLOY,METAL,28)
   tube(lip+axis*.016,lip+axis*.021,.227*r,CHROME,METAL,28)
   tube(lip+axis*.021,lip+axis*.024,.107*r,paint,METAL,16)
 else:
  # Machined rotor track and countersunk ventilation holes behind the spokes.
  var face=side*.614
  wheel_band(face,.244*r,.448*r,Color(.533,.547,.562),METAL)
  wheel_band(face+.0007,.387*r,.397*r,TRIM,METAL)
  if idx in [2,5,6]:
   for j in 24:
    var theta=TAU*j/24.
    var hole=Vector3(face,.349*r*cos(theta),.349*r*sin(theta))
    tube(hole,hole+axis*.002,.0045,TRIM,MATTE,5)

func wheels():
 group="wheel"
 var r=radius
 var axis=Vector3.RIGHT
 var side=.104 if idx!=0 else .094
 var profile=[[-side,.58],[-side,.853],[-side*.903,.951],[-side*.695,.993],[-side*.32,1.],[side*.32,1.],[side*.695,.993],[side*.903,.951],[side,.853],[side,.58]]
 var tire=layer(MATTE)
 for j in 32:
  var a=Vector3(0.,cos(j*TAU/32.),sin(j*TAU/32.))
  var b=Vector3(0.,cos((j+1)*TAU/32.),sin((j+1)*TAU/32.))
  for i in profile.size()-1:
   var p=profile[i]
   var q=profile[i+1]
   var dir=(a*(q[0]-p[0])+axis*r*(p[1]-q[1])).normalized()
   tire.quad(axis*p[0]+a*r*p[1],axis*q[0]+a*r*q[1],axis*q[0]+b*r*q[1],axis*p[0]+b*r*p[1],dir,RUBBER)
 for j in 44:
  var theta=TAU*j/44.
  var rot=Basis(axis,theta)
  for s in SIDES:
   var q=rot*Vector3(s*side*.251,r+.0008,.0)
   var d=rot*Vector3(s*side*.513,-.005,r*.051)
   tube(q,q+d,.0028,VOID,MATTE,4,false)
  if j%2==0:
   var pos=rot*Vector3(side*.996,r*.735,.0)
   box(pos,Vector3(.004,r*.044,.006),Color(.189,.191,.184),MATTE,0.,rot)
 tube(axis*(-side*.86),axis*side*.57,r*.646,VOID,MATTE,26)
 tube(axis*side*.57,axis*side*.61,r*.469,Color(.304,.324,.349),METAL,24)
 ring(axis*side*.951,axis,r*.624,.013,CHROME,METAL)
 ring(axis*side*.977,axis,r*.815,.004,TRIM,MATTE)
 var spokes=[7,5,9,10,12,6,5,8][idx]
 for j in spokes:
  var t=j*TAU/spokes
  var rot=Basis(axis,t)
  var z=.058 if idx in [1,5,6] else .031
  if idx in [2,6]:
   # Forks meet the outer rim independently while sharing the cast hub.
   box(rot*Vector3(side*.85,.24*r,0.),Vector3(.032,r*.226,.048),ALLOY,METAL,0.,rot)
   for sign0 in SIDES:
    var sweep=.245 if idx==2 else .372
    var split=rot*Basis(axis,sweep*sign0)
    var center=rot*Vector3(side*.896,.455*r,sign0*.156*r*tan(sweep))
    box(center,Vector3(.025,r*.371,.019 if idx==2 else .027),CHROME,METAL,0.,split)
  else:
   box(rot*Vector3(side*.832,.359*r,0.),Vector3(.038,r*.537,z),ALLOY,METAL,0.,rot)
  if idx in [1,5]:
   box(rot*Vector3(side*1.027,.417*r,0.),Vector3(.005,r*.329,.018),TRIM,MATTE,0.,rot)
 tube(axis*.062,axis*.114,r*.211,ALLOY,METAL,16)
 for i in 5:
  var a=Vector3(.114,cos(i*TAU/5.)*.044,sin(i*TAU/5.)*.044)
  tube(a,a+axis*.004,.009,TRIM,METAL,6)
 tube(axis*.114,axis*.122,.026,LEATHER,METAL,12)
 wheel_insert(r,side)

func skate():
 group="shell"
 var maple=Color(.693,.442,.214)
 var grip=Color(.085,.096,.110)
 var ink=Color(.075,.261,.315)
 var rows=[]
 for j in 35:
  var z=.406*sin((j/34.-.5)*PI)
  var kick=smoothstep(.219,.418,absf(z))
  var width=.1005+.005*cos(z*12.)
  if absf(z)>.301:width*=sqrt(maxf(.00041,1.-pow((absf(z)-.301)/.105,2.)))
  var row=[]
  for k in 13:
   var ratio=k/6.-1.
   row.append(Vector3(ratio*width,.099+.042*kick+.007*ratio*ratio*(1.-kick),z))
  rows.append(row)
 var ply=Vector3.DOWN*.011
 for j in rows.size()-1:
  var a=rows[j]
  var b=rows[j+1]
  for i in 12:
   var hue=grip.lightened(.021*absf(sin(i*12.+j*23.)))
   if j==23 or (j==24 and i in [3,4,7,8]):hue=Color(.806,.454,.151)
   layer(MATTE).quad(a[i],a[i+1],b[i+1],b[i],Vector3.UP,hue)
   var graphic=ink if (i+j)%11>2 else maple
   layer(PAINT).quad(a[i]+ply,a[i+1]+ply,b[i+1]+ply,b[i]+ply,Vector3.DOWN,graphic)
  for s in SIDES:
   var i=0 if s<0. else 12
   layer(MATTE).quad(a[i],a[i]+ply,b[i]+ply,b[i],Vector3.RIGHT*s,maple)
   tube(a[i]+ply*.49,b[i]+ply*.49,.0011,ink,MATTE,5,false)
 for s in SIDES:
  var tip=rows[0] if s<0. else rows[-1]
  for j in 12:
   layer(MATTE).quad(tip[j],tip[j+1],tip[j+1]+ply,tip[j]+ply,Vector3.BACK*s,maple)
  var z=s*.183
  box(Vector3(0.,.083,z),Vector3(.059,.011,.078),TRIM,METAL,.004)
  tube(Vector3(0.,.080,z-.018*s),Vector3(0.,.034,z),.014,ALLOY,METAL)
  tube(Vector3(0.,.077,z+.025*s),Vector3(0.,.031,z),.010,ALLOY,METAL)
  tube(Vector3(-.092,.028,z),Vector3(.092,.028,z),.005,CHROME,METAL)
  tube(Vector3(-.072,.028,z),Vector3(.072,.028,z),.009,ALLOY,METAL)
  tube(Vector3(0.,.058,z-.011*s),Vector3(0.,.047,z-.006*s),.016,AMBER,PAINT)
  for x in SIDES:
   for d in SIDES:
    var bolt=Vector3(x*.021,.093,z+d*.027)
    tube(bolt,bolt+Vector3.UP*.007,.0037,ALLOY,METAL,8)
 group="wheel"
 tube(Vector3.LEFT*.014,Vector3.RIGHT*.014,.028,Color(.905,.829,.663),MATTE,20)
 ring(Vector3.RIGHT*.014,Vector3.RIGHT,.021,.0018,ink,MATTE,20)
 tube(Vector3.RIGHT*.014,Vector3.RIGHT*.015,.011,TRIM,MATTE,14)
 tube(Vector3.RIGHT*.015,Vector3.RIGHT*.017,.006,ALLOY,METAL,6)
 box(Vector3(.015,.018,0.),Vector3(.002,.011,.003),RED)

func distant():
 group="low"
 var side=layer(MATTE)
 var prev=[]
 for pair in [[-l,top(-l)], [cowl,belt],[roof_a,h],[roof_b,h],[deck,belt],[l,top(l)]]:
  var z=pair[0]
  var y=pair[1]
  var ext=width_at(z)
  var cap=crown if y==h else ext*.929
  var row=[Vector3(-ext,sill,z),Vector3(-ext,minf(belt,y),z),Vector3(-cap,y,z),Vector3(cap,y,z),Vector3(ext,minf(belt,y),z),Vector3(ext,sill,z)]
  if not prev.is_empty():
   for j in 5:
    var normal=Vector3.UP if j==2 else (Vector3.LEFT if j<2 else Vector3.RIGHT)
    var glass=(j==2 and (z==roof_a or z==deck)) or (j in [1,3] and idx!=7)
    side.quad(prev[j],prev[j+1],row[j+1],row[j],normal,TRIM if glass else paint)
  if absf(z)==l:side.quad(row[0],row[1],row[4],row[5],Vector3.BACK*signf(z),paint)
  prev=row
 for s in SIDES:
  for end in SIDES:
   var p=Vector3((w-.01)*s,radius,axle*end)
   tube(p,p-Vector3.RIGHT*.18*s,radius,TRIM,MATTE,10)
   box(Vector3(w*s*.60,top(l*end)-.11,(l+.009)*end),Vector3(.328,.121,.023),RED if end>0. else CHROME)

static func _add(parent:Node3D,id:String,mesh:Mesh,limit:float)->MeshInstance3D:
 var node=MeshInstance3D.new()
 node.name=id
 node.mesh=mesh
 if limit>0.:
  node.visibility_range_end=limit
  node.visibility_range_end_margin=.5
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if id in ["shell","low","wheel"] else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 parent.add_child(node)
 return node

static func _build(i:int)->Node3D:
 var is_car=i>=0
 if not library.has(i):
  var generator=new()
  if is_car:
   generator.set_type(i)
   generator.shell()
   generator.distant()
  else:generator.skate()
  library[i]=generator.bake()
 var meshes=library[i]
 var root=Node3D.new()
 root.name="Motor_%d"%i if is_car else "Cruiser"
 root.set_meta("index",i)
 var shell_node=_add(root,"shell",meshes.shell,58. if is_car else 43.)
 if is_car:
  var low=_add(root,"low",meshes.low,205.)
  low.visibility_range_begin=58.
  low.visibility_range_begin_margin=.5
  for part in ["detail","interior","snow","beam","brake","tail","steering"]:
   var extra=_add(shell_node,part,meshes[part],{"detail":27.,"interior":19.,"steering":12.}.get(part,58.))
   if part in ["beam","brake","tail"]:extra.hide()
   if part=="steering":
    extra.position=column(i)
    extra.rotation.x=-.352
  for needle in ["speed","rpm"]:
   var dial=_add(shell_node,needle,meshes[needle],5.)
   dial.position=cluster(i,-1. if needle=="speed" else 1.)+Vector3.BACK*.048
   dial.rotation.z=PI*1.249
  for j in 2:
   var lamp=SpotLight3D.new()
   lamp.name="Light%d"%j
   lamp.position=Vector3(SIDES[j]*PROFILES[i][0]*.317,PROFILES[i][5]-PROFILES[i][11]-.116,-PROFILES[i][2]*.5-.09)
   lamp.rotation=Vector3(-.081,-SIDES[j]*.054,0.)
   lamp.light_color=Color(1.,.876,.674)
   lamp.spot_range=28.
   lamp.spot_angle=24.
   lamp.light_energy=5.1
   lamp.spot_attenuation=1.38
   lamp.hide()
   shell_node.add_child(lamp)
 var r=PROFILES[i][4] if is_car else .028
 root.set_meta("radius",r)
 for j in 4:
  var wheel=Node3D.new()
  wheel.name="Axle%d"%j
  var side=SIDES[j%2]
  wheel.position=Vector3((PROFILES[i][0]*.5-.117 if is_car else .091)*side,r,(wheelbase(i)*.5 if is_car else .183)*(-1. if j<2 else 1.))
  root.add_child(wheel)
  var rim=_add(wheel,"wheel",meshes.wheel,58. if is_car else 32.)
  rim.rotation.y=PI if side<0. else 0.
 return root

static func car(index:int)->Node3D:
 return _build(posmod(index,8))

static func board()->Node3D:
 return _build(-1)

# The driver belongs to the active body. Vacant parked cars retain empty seats.
# Hands follow the rim up to the point where a driver would regrip.
static func occupy(model:Node3D,active:bool):
 var cabin=model.get_node("shell")
 if cabin.has_node("Motorist"):
  cabin.get_node("Motorist").visible=active
  return
 if not active:return
 var idx0=model.get_meta("index")
 var eye=cockpit(idx0)
 var g=new()
 var coat=Color("2d5056")
 var cuff=Color("213039")
 var skin=Color("bc8469")
 var lock=Color("382d26")
 var denim=Color("303840")
 var hip=Vector3(eye.x,PROFILES[idx0][5]-.24,eye.z+.018)
 g.box(eye+Vector3(0.,-.359,.05),Vector3(.387,.449,.226),coat,MATTE,.083,Basis(Vector3.RIGHT,.12))
 g.box(hip,Vector3(.351,.192,.194),denim,MATTE,.056)
 g.tube(eye+Vector3(0.,-.237,.02),eye,.069,skin)
 g.ring(eye+Vector3(0.,-.158,.023),Vector3.UP,.099,.042,cuff,MATTE,16)
 g.tube(eye+Vector3(-.171,-.183,-.052),hip+Vector3(.167,.022,-.109),.022,TRIM)
 for s in SIDES:
  var knee=hip+Vector3(.102*s,.007,-.311)
  g.tube(hip+Vector3(.106*s,0.,0.),knee,.085,denim)
  g.tube(knee,knee+Vector3(0.,-.229,-.109),.069,denim)
  g.tube(eye+Vector3(.155*s,-.236,.059),eye+Vector3(.214*s,-.446,-.097),.073,coat,MATTE,12)
  g.box(eye+Vector3(.169*s,-.229,.043),Vector3(.139,.134,.159),coat,MATTE,.061)
 g.group="head"
 g.box(Vector3(0.,-.029,.009),Vector3(.171,.224,.19),skin,MATTE,.077)
 g.box(Vector3(0.,.068,.022),Vector3(.187,.105,.208),lock,MATTE,.05)
 g.box(Vector3(0.,.024,.083),Vector3(.183,.162,.076),lock,MATTE,.035)
 g.box(Vector3(0.,-.012,-.088),Vector3(.026,.044,.023),skin,MATTE,.009)
 g.box(Vector3(0.,-.064,-.086),Vector3(.054,.008,.009),Color("6d3c31"),MATTE,.003)
 for s in SIDES:
  g.box(Vector3(.037*s,.002,-.085),Vector3(.026,.009,.009),lock,MATTE,.003)
  g.box(Vector3(.037*s,.022,-.086),Vector3(.042,.008,.007),lock,MATTE,.002)
  g.box(Vector3(.087*s,-.014,.016),Vector3(.025,.054,.03),skin,MATTE,.012)
  g.box(Vector3(.081*s,.019,.017),Vector3(.013,.079,.086),lock,MATTE,.005)
 g.group="sleeve"
 g.tube(Vector3.ZERO,Vector3.BACK,.055,coat,MATTE,16)
 g.tube(Vector3.BACK*.831,Vector3.BACK*.962,.056,cuff,MATTE,16)
 g.tube(Vector3.BACK*.845,Vector3.BACK*.867,.058,Color("d4a75d"),MATTE,16)
 g.group="grip"
 g.box(Vector3.ZERO,Vector3(.074,.091,.069),skin,MATTE,.033)
 for n in 4:
  g.box(Vector3(.007,.032-.019*n,-.023),Vector3(.039,.017,.041),skin,MATTE,.007)
 var packed=g.bake()
 var rider=_add(cabin,"Motorist",packed.shell,30.)
 _add(rider,"Face",packed.head,30.).position=eye
 for k in 2:
  var sleeve=_add(rider,"Sleeve%d"%k,packed.sleeve,26.)
  sleeve.position=eye+Vector3(.214*SIDES[k],-.446,-.097)
  _add(rider,"Grip%d"%k,packed.grip,26.)
 steer_hands(cabin,0.)

static func head(model:Node3D,on:bool):
 var face=model.get_node_or_null("shell/Motorist/Face")
 if face:face.visible=on

static func steer_hands(cabin:Node3D,steer:float):
 var driver=cabin.get_node_or_null("Motorist")
 if not driver or not driver.visible:return
 var helm=cabin.get_node("steering")
 var frame=Basis(Vector3.RIGHT,-.352)*Basis(Vector3.BACK,.66*tanh(steer*5.2))
 for k in 2:
  var palm=driver.get_node("Grip%d"%k)
  var elbow=driver.get_node("Sleeve%d"%k)
  palm.position=helm.position+frame*Vector3(.161*SIDES[k],.064,.014)
  palm.basis=frame
  var span=palm.position-elbow.position
  elbow.basis=Basis.looking_at(-span.normalized(),Vector3.UP)*Basis.from_scale(Vector3(1.,1.,span.length()))

static func parked(model:Node3D,snow:bool):
 if model.has_node("shell/snow"):model.get_node("shell/snow").visible=snow

static func pose(model:Node3D,distance_m:float,steer_radians:float,lights:bool=false,braking:bool=false,pitch:float=0.,roll:float=0.,lift:float=0.,heights=PackedFloat32Array(),speed_mps:float=0.):
 var r:float=model.get_meta("radius")
 var is_car=model.get_meta("index")>=0
 var shell_node=model.get_node("shell")
 shell_node.rotation=Vector3(pitch,0.,roll)
 shell_node.position.y=lift
 if is_car:
  for key in ["beam","tail","Light0","Light1"]:shell_node.get_node(key).visible=lights
  shell_node.get_node("brake").visible=braking
  shell_node.get_node("speed").rotation.z=PI*(1.249-1.492*clampf(absf(speed_mps)*3.6/140.,0.,1.))
  var rpm=0. if absf(speed_mps)<.05 else .84+absf(speed_mps)*.129
  shell_node.get_node("rpm").rotation.z=PI*(1.249-1.492*minf(1.,rpm/7.))
  steer_hands(shell_node,steer_radians)
  shell_node.get_node("steering").basis=Basis(Vector3.RIGHT,-.352)*Basis(Vector3.BACK,steer_radians*4.6)
 for j in 4:
  var axle_node=model.get_node("Axle%d"%j)
  axle_node.position.y=r+(heights[j] if j<heights.size() else 0.)
  var steer=steer_radians if j<2 else (0. if is_car else -steer_radians)
  axle_node.basis=Basis(Vector3.UP,steer)*Basis(Vector3.RIGHT,-distance_m/r)

