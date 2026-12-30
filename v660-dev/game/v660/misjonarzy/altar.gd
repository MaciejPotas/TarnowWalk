extends Node3D
# Tarnow, Swieta Rodzina. M. Sztorc's sanctuary view (tarnow_kosciol_misjonarzy30.jpg)
# and the parish inventory guide proportions and iconography. Sculptures are studies.
const OAK = Color("5b2c1d")
const DARK = Color("301917")
const EDGE = Color("935030")
const GOLD = Color("edb451")
const BRASS = Color("b97629")
const CREAM = Color("f6e7c7")
const RED = Color("912431")
const BLUE = Color("375f92")
const SKIN = Color("deaa81")
const STONE = Color("c8bbb0")
const FLAME = Color("ffdb83")
var batches = {}
var frame = Transform3D.IDENTITY

func part(kind, p, size, tint, rot=Basis.IDENTITY):
 var key = kind
 if tint == GOLD or tint == BRASS:
  key += "_gilt"
 if tint == FLAME:
  key += "_lit"
 if not batches.has(key):
  batches[key] = []
 batches[key].append([frame * Transform3D(rot * Basis.from_scale(size), p), tint])

func panel(x,y,z,w,h,d,c):
 part("box",Vector3(x,y,z),Vector3(w,h,d),c)

func oval(x,y,z,w,h,d,c):
 part("oval",Vector3(x,y,z),Vector3(w,h,d),c)

func spindle(x,y,z,w,h,c,kind="post"):
 part(kind,Vector3(x,y,z),Vector3(w,h,w),c)

func rod(p,q,w,c):
 var v = q-p
 part("post",(p+q)*0.5,Vector3(w,v.length(),w),c,Basis(Quaternion(Vector3.UP,v.normalized())))

func flush_geometry():
 for key in batches:
  var primitive
  if key.begins_with("box"):
   primitive = BoxMesh.new()
   primitive.size = Vector3.ONE
  elif key.begins_with("oval"):
   primitive = SphereMesh.new()
   primitive.height = 1.0
   primitive.radius = 0.5
   primitive.radial_segments = 12
   primitive.rings = 7
  else:
   primitive = CylinderMesh.new()
   primitive.height = 1.0
   primitive.radial_segments = 8
   primitive.bottom_radius = 0.5
   primitive.top_radius = 0.0 if key.begins_with("spire") else (0.25 if key.begins_with("robe") else 0.5)
  var mat = StandardMaterial3D.new()
  mat.vertex_color_use_as_albedo = true
  mat.vertex_color_is_srgb = true
  if key.ends_with("_gilt"):
   mat.metallic = 0.48
   mat.roughness = 0.28
   mat.emission_enabled = true
   mat.emission = Color("ffb342")
   mat.emission_energy_multiplier = 0.11
  if key.ends_with("_lit"):
   mat.emission_enabled = true
   mat.emission = FLAME
   mat.emission_energy_multiplier = 4.0
  primitive.material = mat
  var mm = MultiMesh.new()
  mm.transform_format = MultiMesh.TRANSFORM_3D
  mm.use_colors = true
  mm.mesh = primitive
  mm.instance_count = batches[key].size()
  for i in mm.instance_count:
   mm.set_instance_transform(i,batches[key][i][0])
   mm.set_instance_color(i,batches[key][i][1])
  var instance = MultiMeshInstance3D.new()
  instance.multimesh = mm
  instance.name = "Reredos_" + key
  add_child(instance)
 batches.clear()

func cross_at(x,y,z,h,c):
 panel(x,y,z,h*0.095,h,h*0.08,c)
 panel(x,y+h*0.17,z,h*0.61,h*0.095,h*0.081,c)

func finial(x,y,z,h,w):
 spindle(x,y+h*0.17,z,w,h*0.34,OAK)
 spindle(x,y+h*0.33,z,w*1.25,h*0.044,EDGE)
 spindle(x,y+h*0.64,z,w*1.15,h*0.61,DARK,"spire")
 for i in 4:
  var a = i*PI*0.5
  rod(Vector3(x+w*0.53*cos(a),y+h*0.35,z+w*0.53*sin(a)),Vector3(x,y+h*0.947,z),w*0.074,EDGE)
 for j in 4:
  spindle(x,y+h*(0.39+j*0.143),z,w*(1.16-j*0.25),w*0.09,BRASS)
 oval(x,y+h*0.96,z,w*0.26,w*0.43,w*0.26,GOLD)

func canopy(x,y,z,w,h):
 for side in [-1,1]:
  var foot = Vector3(x+side*w*0.5,y,z)
  var tip = Vector3(x,y+h,z)
  rod(foot,tip,w*0.083,EDGE)
  rod(foot+Vector3.BACK*w*0.045,tip+Vector3.BACK*w*0.045,w*0.022,GOLD)
  for i in range(1,8):
   var knot = foot.lerp(tip,i/8.0)
   part("oval",knot+Vector3(side*0.031,0.038,0)*w,Vector3(0.046,0.074,0.05)*w,BRASS)
  var prior = foot
  for i in range(1,10):
   var t = i/9.0
   var next = Vector3(x+side*w*0.5*(1.0-t*t),y+h*0.72*t,z)
   rod(prior,next,w*0.035,GOLD)
   prior = next
 finial(x,y+h,z,w*0.38,w*0.092)

func saint(x,y,z,h,mantle,tunic,hat=false,beard=false):
 var old = frame
 frame = frame * Transform3D(Basis.from_scale(Vector3.ONE*h),Vector3(x,y,z))
 spindle(0,0.027,0,0.38,0.054,BRASS)
 spindle(0,0.36,0,0.34,0.62,tunic,"robe")
 oval(0,0.663,0,0.295,0.31,0.205,mantle)
 for side in [-1,1]:
  rod(Vector3(side*0.09,0.735,0.025),Vector3(side*0.127,0.116,0.091),0.105,mantle)
  rod(Vector3(side*0.055,0.732,0.085),Vector3(side*0.097,0.123,0.151),0.013,GOLD)
  rod(Vector3(side*0.123,0.711,0.022),Vector3(side*0.155,0.54,0.086),0.098,mantle)
  rod(Vector3(side*0.155,0.54,0.086),Vector3(side*0.051,0.612,0.168),0.078,tunic)
  oval(side*0.03,0.626,0.182,0.055,0.087,0.05,SKIN)
  for i in 3:
   rod(Vector3(side*(0.014+0.026*i),0.07,0.157-i*0.005),Vector3(side*0.018*i,0.537,0.1),0.023,tunic)
 oval(0,0.86,-0.113,0.3,0.3,0.021,GOLD)
 oval(0,0.86,-0.098,0.27,0.27,0.013,BRASS)
 oval(0,0.863,-0.017,0.186,0.231,0.17,DARK if beard else mantle)
 oval(0,0.85,0.038,0.149,0.185,0.157,SKIN)
 oval(0,0.845,0.115,0.027,0.042,0.02,SKIN)
 for side in [-1,1]:
  oval(side*0.031,0.866,0.109,0.023,0.008,0.009,OAK)
 if beard:
  oval(0,0.788,0.064,0.123,0.106,0.092,OAK)
 if hat:
  spindle(0,0.99,0,0.188,0.193,CREAM,"spire")
  spindle(0,0.916,0,0.19,0.028,GOLD)
  cross_at(0,0.967,0.065,0.078,BRASS)
  spindle(-0.2,0.511,0.12,0.018,1.005,GOLD)
  oval(-0.2,1.035,0.12,0.071,0.083,0.021,GOLD)
 frame = old

func candle(x,y,z,h):
 spindle(x,y+0.023,z,0.171,0.046,BRASS)
 spindle(x,y+h*0.22,z,0.047,h*0.44,GOLD)
 spindle(x,y+h*0.4,z,0.147,0.037,GOLD)
 spindle(x,y+h*0.7,z,0.066,h*0.59,CREAM)
 oval(x,y+h+0.033,z,0.027,0.079,0.027,FLAME)

func shrine(side,chapel=false,return_wall=false):
 var main = side == 0
 var scale_factor = 1.0 if main else 0.59
 frame = Transform3D(Basis.from_scale(Vector3.ONE*scale_factor),Vector3(side*7,0.36 if main else 0.0,-26.0 if main else -16.0))
 if chapel:frame=Transform3D(Basis.from_scale(Vector3.ONE*.695),Vector3(-7.5,0,-26.91))
 if return_wall:frame=Transform3D(Basis(Vector3.UP,PI).scaled_local(Vector3.ONE*.61),Vector3(side*10.08,0,-3.93))
 panel(0,0.099,0,5.08,0.198,1.48,DARK)
 panel(0,0.756,0,4.7,1.13,1.16,OAK)
 panel(0,1.362,0,4.93,0.114,1.37,CREAM)
 panel(0,1.275,0.64,4.92,0.136,0.04,CREAM)
 for i in range(-4,5):
  panel(i*0.497,0.714,0.593,0.438,0.8,0.043,BRASS)
  panel(i*0.497,0.714,0.625,0.38,0.73,0.032,DARK)
  cross_at(i*0.497,0.713,0.653,0.35,GOLD)
 panel(0,2.214,-0.127,4.82,1.59,0.7,DARK)
 for i in range(-7,8):
  var px = i*0.309
  spindle(px,2.224,0.25,0.069,1.48,BRASS)
  spindle(px,2.82,0.25,0.128,0.086,GOLD)
  canopy(px+0.154,2.565,0.287,0.3,0.315)
 panel(0,3.012,-0.04,5,0.121,0.981,EDGE)
 panel(0,3.078,-0.04,5.04,0.041,1.0,GOLD)
 panel(0,1.935,0.343,0.97,1.02,0.494,OAK)
 panel(0,1.947,0.61,0.79,0.91,0.066,GOLD)
 for s in [-1,1]:
  panel(0.176*s,1.948,0.654,0.33,0.81,0.035,BRASS)
  for j in 3:
   candle(s*(1.19+j*0.417),1.423,0.457,0.84-j*0.091)
 cross_at(0,1.935,0.69,0.56,GOLD)
 canopy(0,2.44,0.54,1.04,0.76)
 panel(0,4.66,-0.376,4.65,3.13,0.25,DARK)
 panel(0,4.7,-0.225,2.11,3.19,0.062,BRASS)
 for s in [-1,1]:
  for j in 2:
   var col = s*(1.11+j*1.17)
   spindle(col,4.547,0.208,0.168,2.92,OAK)
   for k in [-1,1]:
    spindle(col+k*0.09,4.537,0.257,0.045,2.9,BRASS)
   for ring in [3.23,3.38,5.664,5.83]:
    spindle(col,ring,0.208,0.26,0.079,GOLD)
   finial(col,5.97,0.208,2.513-j*0.876,0.288)
  canopy(s*1.697,5.48,0.22,1.128,1.311)
  if return_wall:
   saint(s*1.7,3.14,.028,1.63,BLUE if s<0 else DARK,CREAM)
  elif chapel:
   saint(s*1.7,3.14,.028,1.46,DARK,CREAM)
  else:saint(s*1.7,3.14,0.028,1.86,RED if s<0 else CREAM,CREAM if s<0 else RED,true,true)
 canopy(0,5.63,0.34,2.28,1.634)
 if main:
  saint(-0.551,3.14,0.04,2.135,BLUE,CREAM)
  saint(0.551,3.14,0.04,2.226,EDGE,CREAM,false,true)
  saint(0,3.23,0.304,1.369,CREAM,CREAM)
  panel(0,7.24,-0.229,1.39,2.2,0.261,DARK)
  saint(0,6.608,-0.017,1.457,RED,CREAM,false,true)
  cross_at(0,7.121,0.334,1.238,GOLD)
  for s in [-1,1]:
   spindle(0.681*s,7.422,0.041,0.158,1.72,EDGE)
   finial(0.681*s,8.205,0.041,1.48,0.215)
  canopy(0,8.031,0.22,1.347,1.112)
  finial(0,9.138,0,1.061,0.366)
  cross_at(0,10.204,0,0.48,GOLD)
 elif return_wall:
  if side<0:
   saint(.11,3.14,0,2.38,EDGE,CREAM,false,true)
   saint(-.27,4.23,.33,.94,CREAM,CREAM)
   spindle(.6,4.3,.24,.046,2.26,BRASS)
   for i in 3:oval(.6+.087*(i-1),5.46-.069*abs(i-1),.24,.088,.213,.093,CREAM)
  else:
   panel(0,4.55,.14,.12,2.75,.081,OAK)
   panel(0,5.26,.14,1.92,.1,.082,OAK)
   oval(0,5.2,.26,.23,.3,.2,SKIN)
   oval(0,4.79,.24,.33,.62,.155,SKIN)
   for s in [-1,1]:
    rod(Vector3(0,4.99,.23),Vector3(s*.82,5.26,.23),.092,SKIN)
    rod(Vector3(.08*s,4.46,.24),Vector3(.034*s,3.64,.24),.108,SKIN)
   panel(0,4.45,.24,.372,.224,.197,CREAM)
  cross_at(0,7.983,.329,.783,GOLD)
 elif chapel:
  saint(0,3.14,0,2.25,BLUE,CREAM)
  saint(-.32,4.12,.34,.92,CREAM,CREAM)
  flowers(Vector3(1.47,1.4,.4),.292)
  for i in 24:
   var a=PI*i/24.
   var b=PI*(i+1)/24.
   for r in [1.71,2.02]:
    rod(Vector3(r*cos(a),4.24+r*sin(a),.44),Vector3(r*cos(b),4.24+r*sin(b),.44),.068,GOLD)
   if i%2==0:
    var x=1.86*cos(a)
    var y=4.24+1.86*sin(a)
    oval(x,y,.44,.32,.32,.09,BRASS)
    oval(x,y,.49,.21,.21,.044,RED if i%4==0 else BLUE)
  for i in 17:
   var x=(i-8)*.283
   rod(Vector3(x-.141,1.26,.719),Vector3(x,1.11,.719),.058,CREAM)
   rod(Vector3(x+.141,1.26,.719),Vector3(x,1.11,.719),.058,CREAM)
 else:
  saint(0,3.14,0,2.37,BLUE if side<0 else RED,CREAM, false,side>0)
  cross_at(0,7.983,0.329,0.783,GOLD)

func flowers(center,r):
 var leaf=Color("2f5830")
 spindle(center.x,center.y+.09,center.z,r*.94,.177,BRASS)
 for i in 27:
  var dir=Vector3.RIGHT.rotated(Vector3.UP,i*2.4)
  var h=(.46+float(i%7)*.055)*r
  var p=center+dir*r*(.28+float(i%5)*.167)+Vector3.UP*(.17+h)
  rod(center+Vector3.UP*.1,p,.012,leaf)
  var tip=center+dir*r*1.14+Vector3.UP*(.14+h*.38)
  var axis=tip-center
  part("oval",center+Vector3.UP*.11+axis*.53,Vector3(.059,axis.length(),.073),leaf,Basis(Quaternion(Vector3.UP,axis.normalized())))
  for j in 5:
   var offset=Vector3(cos(j*TAU/5),sin(j*TAU/5),.05)*.029
   part("oval",p+offset,Vector3(.051,.055,.05),CREAM if i%5 else Color("be3941"))
  oval(p.x,p.y,p.z+.033,.037,.036,.028,GOLD)

func furnish():
 for side in [0,-1,1]:
  shrine(side)
 shrine(-1,true)
 for side in [-1,1]:shrine(side,false,true)
 frame = Transform3D(Basis.IDENTITY,Vector3(0,0.36,-18.5))
 flowers(Vector3(0,0,.736),.38)
 for i in 25:
  var x=(i-12)*.097
  rod(Vector3(x-.048,.971,.511),Vector3(x,.91,.511),.017,CREAM)
  rod(Vector3(x+.048,.971,.511),Vector3(x,.91,.511),.017,CREAM)
  oval(x,.9,.511,.034,.029,.022,CREAM)
 panel(0,0.074,0,1.58,0.148,0.835,STONE)
 panel(0,0.49,0,1.422,0.728,0.749,STONE)
 panel(0,0.907,0,2.432,0.147,0.981,STONE)
 panel(0,0.994,0,2.476,0.033,1.002,CREAM)
 cross_at(0,0.499,0.394,0.511,BRASS)
 for side in [-1,1]:
  panel(side*1.221,0.762,0,0.032,0.47,1.002,CREAM)
  panel(side*1.221,0.589,0,0.039,0.031,1.011,BRASS)
 for i in 3:
  candle(0.615+i*0.212,1.01,0.111,0.443)
 panel(-2.45,0.054,0.1,0.654,0.108,0.614,STONE)
 panel(-2.45,0.58,0.1,0.482,0.969,0.384,STONE)
 cross_at(-2.45,0.621,0.303,0.355,GOLD)
 part("box",Vector3(-2.45,1.128,0.1),Vector3(0.663,0.094,0.54),OAK,Basis(Vector3.RIGHT,-0.25))
 rod(Vector3(-2.686,1.211,0.265),Vector3(-2.56,1.455,-0.152),0.019,DARK)
 oval(-2.56,1.455,-0.152,0.042,0.049,0.082,DARK)
 flush_geometry()
