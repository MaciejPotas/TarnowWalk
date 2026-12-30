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
  elif key=="patina":
   primitive=QuadMesh.new()
   primitive.size=Vector2.ONE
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
  if key=="patina":
   var shade=Image.create(96,96,false,Image.FORMAT_RGBA8)
   for y in 96:
    for x in 96:
     var r=Vector2(x-47.5,y-47.5)/47.5
     shade.set_pixel(x,y,Color(.094,.034,.017,.737*(1.-smoothstep(.064,1.,r.length_squared()))))
   shade.generate_mipmaps()
   mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
   mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
   mat.albedo_texture=ImageTexture.create_from_image(shade)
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
  if key=="patina":instance.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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

# Continuous fluted surfaces. Each ring gives the height, half-width, depth,
# lateral shift and the sweep of the pleats. The mantle opens over the tunic.
var folds=SurfaceTool.new()
func drape(levels,cloth,opening=0.):
 var last=[]
 for k in levels.size():
  var row=levels[k]
  var ring=[]
  for j in 57:
   var a=opening+(TAU-2*opening)*float(j)/56.
   var fold=1.+.086*cos(13.*a+row[4])+.052*sin(6.*a-row[4])
   var dy=.008*sin(3.*a+row[4]) if not k else .011*cos(2.*a)
   var point=Vector3(row[3]+row[1]*sin(a)*fold,row[0]+dy,row[2]*cos(a)*fold)
   ring.append(point)
   if k and j:
    var tone=GOLD if (k==1 or (opening>0. and j in [1,56])) else cloth
    for v in [last[j-1],last[j],point,last[j-1],point,ring[j-1]]:
     folds.set_color(tone)
     folds.add_vertex(frame*v)
  last=ring

func saint(x,y,z,h,mantle,tunic,hat=false,beard=false,pose="prayer"):
 var old=frame
 frame=frame*Transform3D(Basis.from_scale(Vector3.ONE*h),Vector3(x,y,z))
 spindle(0,.026,0,.382,.052,BRASS)
 var lean=-.015 if beard else .021
 var hair=Color("645147") if pose=="vincent" else Color("503225")
 drape([[.069,.156,.132,.003,0.],[.076,.155,.132,.003,.01],[.178,.128,.116,-lean,.23],[.351,.097,.095,-lean,.84],[.514,.088,.074,0.,1.16],[.616,.104,.081,lean,.46],[.72,.121,.072,lean,.2],[.789,.049,.043,lean,0.]],tunic)
 drape([[.114,.186,.155,.005,.77],[.124,.187,.153,.005,.78],[.33,.142,.118,.004,1.36],[.54,.122,.11,lean,2.4],[.651,.131,.094,lean,.95],[.736,.139,.085,lean,.16],[.762,.105,.06,lean,.11],[.786,.046,.039,lean,0.]],mantle,.69 if not hat else .35)
 oval(lean,.698,0,.237,.147,.147,tunic)
 spindle(lean,.79,0,.077,.102,SKIN)
 for side in [-1,1]:
  oval(side*.05,.072,.077,.052,.04,.131,OAK)
  var elbow=Vector3(lean+side*.155,.548,.055)
  var hand=Vector3(lean+side*.022,.628,.146)
  if hat:hand=Vector3(-.193,.578,.132) if side<0 else Vector3(.012,.608,.128)
  if pose=="vincent":hand=Vector3(-.129,.439,.181) if side<0 else Vector3(-.077,.572,.2)
  if pose=="heart" or pose=="mary":
   elbow.x=side*.178
   hand=Vector3(side*.255,.436,.158) if side<0 or pose=="mary" else Vector3(.04,.67,.136)
  if pose=="father":hand=Vector3(side*.19,.616,.188)
  var shoulder=Vector3(lean+side*.094,.719,0.)
  var wrist=hand.lerp(elbow,.184)
  rod(shoulder,elbow,.092,mantle)
  oval(shoulder.x,shoulder.y,0,.089,.092,.096,mantle)
  oval(elbow.x,elbow.y,elbow.z,.103,.101,.092,mantle)
  rod(elbow,wrist,.084,mantle)
  rod(wrist,wrist.lerp(elbow,.083),.091,GOLD)
  rod(wrist,hand,.039,SKIN)
  oval(hand.x,hand.y,hand.z,.04,.048,.045,SKIN)
  for j in 4:
   var root=hand+Vector3(0,0,(j-1.5)*.009)
   rod(root,root+(hand-elbow).normalized()*(.049-.003*abs(j-1)),.009,SKIN)
  var a=Vector3(lean+side*.079,.756,.059)
  rod(a,Vector3(lean,.706,.082),.008,GOLD)
  oval(lean+side*.089,.753,.061,.018,.017,.013,GOLD)
 if pose=="heart":
  for signum in [-1,1]:oval(lean+.016*signum,.679,.092,.043,.039,.018,RED)
  part("spire",Vector3(lean,.655,.094),Vector3(.069,.043,.017),RED,Basis(Vector3.RIGHT,PI))
  cross_at(lean,.719,.096,.041,GOLD)
 elif pose=="mary":
  for j in 12:
   var a=j*PI/6.
   oval(lean+.18*sin(a),.875+.18*cos(a),-.051,.028,.028,.014,GOLD)
 elif pose=="vincent":
  for s in [-1,1]:panel(lean+s*.018,.751,.079,.031,.067,.009,CREAM)
  for j in 9:oval(lean,.593-.041*j,.087,.011,.011,.01,EDGE)
 oval(lean,.876,-.087,.271,.271,.012,GOLD)
 oval(lean,.876,-.079,.243,.243,.011,BRASS)
 var body=frame
 frame=body*Transform3D(Basis(Vector3.BACK,lean*5.)*Basis(Vector3.RIGHT,.095 if pose!="vincent" else .312),Vector3(lean,.865,.029))
 oval(0,0,-.013,.129,.15,.14,hair)
 oval(0,-.012,.013,.112,.141,.129,SKIN)
 oval(0,-.022,.076,.015,.029,.017,SKIN)
 oval(0,-.047,.07,.029,.005,.007,Color("9d5346"))
 for side in [-1,1]:
  oval(side*.054,-.017,.014,.017,.035,.021,SKIN)
  oval(side*.022,-.011,.073,.021,.005,.005,DARK)
  oval(side*.024,.002,.071,.028,.004,.006,hair)
  oval(side*.039,.043,.053,.028,.048,.03,hair)
  for j in 6:
   var angle=j*.236
   oval(side*.052*sin(angle),.061-.035*angle,.049*cos(angle),.036,.039,.051,hair)
   if beard:oval(side*.046*cos(angle),-.041-.036*sin(angle),.047+.017*sin(angle),.028,.051,.028,hair)
   if pose in ["heart","mary"]:oval(side*.061,-j*.023,-.01,.035,.065,.074,hair if beard else CREAM)
 if hat:
  spindle(0,.118,0,.164,.161,CREAM,"spire")
  spindle(0,.068,0,.163,.024,GOLD)
  cross_at(0,.118,.05,.077,BRASS)
 if pose=="vincent":spindle(0,.067,0,.148,.043,DARK)
 frame=body
 if hat:
  spindle(-.2,.511,.12,.016,1.005,GOLD)
  var a=Vector3(-.2,.983,.12)
  for i in 12:
   var b=Vector3(-.166-.034*cos((i+1)*PI/7.),.983+.043*sin((i+1)*PI/7.),.12)
   rod(a,b,.012,GOLD)
   a=b
 frame=old

func candle(x,y,z,h):
 spindle(x,y+0.023,z,0.171,0.046,BRASS)
 spindle(x,y+h*0.22,z,0.047,h*0.44,GOLD)
 spindle(x,y+h*0.4,z,0.147,0.037,GOLD)
 spindle(x,y+h*0.7,z,0.066,h*0.59,CREAM)
 oval(x,y+h+0.033,z,0.027,0.079,0.027,FLAME)

func shrine(side,chapel=false,return_wall=false):
 var main = side == 0
 var scale_factor = 1.0 if main else 0.59
 frame = Transform3D(Basis.from_scale(Vector3.ONE*scale_factor),Vector3(side*6.38,0.36 if main else 0.0,-26.0 if main else -16.0))
 if chapel:frame=Transform3D(Basis.from_scale(Vector3.ONE*.695),Vector3(-7.5,.239,-26.91))
 if return_wall:frame=Transform3D(Basis(Vector3.UP,PI).scaled_local(Vector3.ONE*.61),Vector3(side*10.08,0,-3.93))
 if chapel or main or (return_wall and side<0):
  carved_shrine(main,chapel)
  return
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
 panel(0,4.7,-.225,2.11,3.19,.062,Color("a16334"))
 for i in range(-10,11):
  var y=6.126+1.031*(1.-abs(i)/10.)
  panel(i*.099,(y+6.04)*.5,-.211,.107,y-6.04,.092,OAK)
 for i in range(-6,7):
  for j in range(0,8):
   var x=.139*i
   var y=3.271+j*.361+.173*(i%2)
   if abs(i)<3 and y<5.35:continue
   part("box",Vector3(x,y,-.178),Vector3(.073,.073,.018),BRASS,Basis(Vector3.BACK,.7854))
 for i in [-1,0,1]:
  var x=i*1.694
  var w=.918 if not i else .478
  var base=Vector3(x,3.112,-.161)
  part("patina",Vector3(x+.067,4.191,-.15),Vector3(w*1.822,2.546,1.),Color.WHITE)
  part("patina",Vector3(x,3.291,-.139),Vector3(w*1.613,.541,1.),Color.WHITE)
  spindle(x,3.117,.027,w*1.22,.045,DARK)
  spindle(x,3.146,.027,w*1.178,.026,BRASS)
  for j in 9:
   var theta=.597*j-2.388
   oval(x+w*.526*sin(theta),3.124,.027+w*.526*cos(theta),.052,.058,.052,GOLD)
  for k in [-1,1]:
   var last=base+Vector3(w*k,2.102,0)
   rod(base+Vector3(w*k,0,0),last,.048,BRASS)
   for j in range(1,13):
    var a=j*PI/24
    var next=base+Vector3(k*w*cos(a),2.102+w*sin(a),0)
    rod(last,next,.05,GOLD)
    oval(last.x,last.y,last.z+.021,.056,.076,.059,BRASS)
    last=next
  for j in range(1,14):
   var a=PI*j/14.
   oval(x+w*.86*cos(a),5.214+w*.86*sin(a),-.111,.056,.078,.062,GOLD)
 for k in [-1,1]:
  for j in 3:
   var x=k*(.457+.215*j)
   var y=6.103-.207*j
   rod(Vector3(x,y,.228),Vector3(x*.67,y+.408,.228),.052,GOLD)
   rod(Vector3(x,y,-.211),Vector3(x,y,.228),.047,OAK)
   oval(x,y,.228,.102,.127,.106,BRASS)
 cross_at(0,6.51,.226,.444,BRASS)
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
  elif side<0:
   saint(s*1.7,3.14,.028,1.821,Color("487264") if s<0 else CREAM,CREAM if s<0 else BLUE,false,s>0)
  else:saint(s*1.7,3.14,.028,1.86,RED if s<0 else CREAM,CREAM if s<0 else RED,true,s<0)
 canopy(0,5.63,0.34,2.28,1.634)
 if return_wall:
  if side>0:
   var saved=frame
   frame=frame*Transform3D(Basis.from_scale(Vector3.ONE*.926),Vector3(0,3.21,.143))
   panel(0,1.551,0,.154,3.152,.152,OAK)
   panel(0,2.278,0,2.27,.138,.152,OAK)
   body_of_cross()
   frame=saved
  cross_at(0,7.983,.329,.783,GOLD)
 else:
  saint(0,3.14,0,2.37,BLUE if side<0 else RED,CREAM,false,side>0,"heart" if side>0 else "mary")
  cross_at(0,7.983,0.329,0.783,GOLD)

func sculpture():
 var work=preload("res://v660/misjonarzy/relief.gd").new()
 add_child(work)
 work.transform=frame
 return work

func carved_shrine(main,chapel):
 var work=sculpture()
 if main:
  work.family()
  # Return panels face the side passage as well as the opposite stalls.
  for s in [-1,1]:
   for tier in [[2.28,.627,.82,.127,.862],[2.133,2.142,1.756,-.133,.634]]:
    var x=s*tier[0]
    var y=tier[1]
    var h=tier[2]
    var z=tier[3]
    var w=tier[4]
    panel(x,y,z,.082,h,w,OAK)
    panel(x+s*.045,y,z,.026,h-.077,w-.09,DARK)
    for k in [-1,1]:
     var upright=z+k*(w*.5-.056)
     spindle(x+s*.063,y,upright,.057,h,EDGE)
     for ends in [-1,1]:
      spindle(x+s*.063,y+ends*(h*.5-.079),upright,.081,.051,BRASS)
     rod(Vector3(x+s*.062,y+h*.194,upright),Vector3(x+s*.062,y+h*.43,z),.032,BRASS)
     panel(x+s*.064,y-h*.102,z+k*w*.21,.021,h*.536,.024,EDGE)
    oval(x+s*.065,y+h*.148,z,.042,.078,.073,BRASS)
    panel(x+s*.066,y-h*.42,z,.026,.031,w-.069,BRASS)
  panel(0,.067,0,4.86,.134,1.42,DARK)
  for y in [1.124,3.145]:
   panel(0,y,-.066,4.92,.109,1.26,OAK)
   panel(0,y+.056,-.066,4.94,.04,1.29,GOLD)
  for x in [-2.235,-1.053,1.053,2.235]:
   spindle(x,4.62,.205,.117,2.88,DARK)
   for y in [3.28,3.5,5.63,5.95]:
    spindle(x,y,.205,.189,.07,BRASS)
   finial(x,5.96,.204,2.95 if abs(x)<1.5 else 1.86,.186)
  for x in [-.657,.657]:
   rod(Vector3(x*.64,6.432,-.084),Vector3(x,7.046,-.17),.115,OAK)
   spindle(x,6.315,-.17,.142,1.465,DARK)
   for y in [6.534,6.907,7.053,7.794,8.48]:spindle(x,y,-.17,.201,.068,BRASS)
   spindle(x,7.88,-.17,.142,1.81,EDGE)
   finial(x,8.52,-.17,1.95,.187)
  spindle(0,7.52,-.122,.834,.606,OAK)
  spindle(0,7.8,-.102,.929,.067,BRASS)
  panel(0,8.26,-.401,1.28,1.85,.357,DARK)
  for k in [-1,1]:
   for i in range(1,6):
    var col=k*(.417+i*.038)
    spindle(col,8.279,-.184,.031,1.781,GOLD if i%2 else EDGE)
   for j in range(1,10):
    var p=Vector3(k*.501*cos(j*PI/18.),8.744+.533*sin(j*PI/18.),-.124)
    oval(p.x,p.y,p.z,.109,.159,.116,BRASS)
   finial(k*.531,8.851,-.106,1.199,.155)
   rod(Vector3(k*.612,7.467,-.206),Vector3(k*.964,6.889,.097),.086,GOLD)
   for j in 5:oval(k*.474,7.484+.228*j,-.094,.073,.085,.081,GOLD)
  for j in 23:
   var a=j*PI/22.
   rod(Vector3(.203*cos(a),8.888+.203*sin(a),-.166),Vector3(.409*cos(a),8.888+.409*sin(a),-.166),.021,GOLD)
  saint(0,7.82,-.075,1.27,RED,CREAM,false,true,"father")
  var old=frame
  frame=old*Transform3D(Basis.from_scale(Vector3.ONE*.293),Vector3(0,7.875,.179))
  cross_at(0,1.458,0,3.012,DARK)
  body_of_cross()
  frame=old
  canopy(0,8.91,-.142,1.42,.965)
  cross_at(0,10.36,-.143,.654,GOLD)
  for y in [1.043,3.03]:
   for i in 35:
    oval((i-17)*.131,y,.645 if y<2 else .578,.077,.081,.048,BRASS)
  panel(0,1.121,.673,3.76,.114,.044,CREAM)
  for i in range(-11,12):
   oval(i*.156,1.06,.685,.158,.121,.023,CREAM)
   oval(i*.156,1.046,.699,.038,.038,.013,GOLD)
  for side in [-1,1]:
   var vase=Vector3(1.724*side,1.18,.413)
   flowers(vase,.319)
   for i in 2:
    var bloom=vase+Vector3((.077-.195*i)*side,.731-.181*i,.097)
    rod(vase+Vector3.UP*.095,bloom,.014,Color("3d5429"))
    for j in 17:
     var angle=j*TAU/17.
     var petal=bloom+Vector3(cos(angle),sin(angle),0)*.083
     part("oval",petal,Vector3(.039,.099,.022),Color("f6ae22") if j%2 else Color("fac742"),Basis(Vector3.BACK,angle-PI/2))
    part("oval",bloom,Vector3(.126,.126,.055),Color("432616"))
   for k in range(-4,5):
    var tip=vase+Vector3(.092*k,.88-.028*abs(k),-.113)
    var joint=vase+Vector3(.051*k,.548,-.073)
    rod(vase+Vector3.UP*.142,joint,.008,Color("b89c65"))
    rod(joint,tip,.008,Color("dac291"))
    part("oval",tip,Vector3(.031,.129,.036),Color("dcc389"),Basis(Vector3.BACK,-.11*k))
   candle(1.03*side,1.18,.54,.616)
   for i in 5:
    var x=(1.34+.188*i)*side
    spindle(x,2.02,.292,.034,1.423,BRASS)
    spindle(x,2.66,.292,.078,.084,GOLD)
 else:
  panel(0,.586,0,4.37,1.17,1.39,OAK)
  panel(0,1.204,0,4.66,.12,1.49,CREAM)
  panel(0,1.114,.753,4.67,.184,.033,CREAM)
  for i in range(-11,12):
   oval(.198*i,1.021,.76,.201,.19,.026,CREAM)
   oval(.198*i,.999,.781,.049,.044,.023,GOLD)
  for i in range(-2,3):
   panel(.82*i,.55,.708,.77,.814,.049,DARK)
   cross_at(.82*i,.526,.743,.411,BRASS)
  work.position.y+=1.27*frame.basis.y.length()
  if chapel:
   work.rosary()
   for side in [-1,1]:
    spindle(side*1.775,4.274,.05,.145,1.28,EDGE)
    spindle(side*.84,6.03,-.15,.122,1.062,EDGE)
    finial(side*1.775,4.863,.05,2.43,.148)
    finial(side*.84,6.51,-.15,2.04,.133)
   spindle(0,7.49,-.145,.162,.597,DARK)
   finial(0,7.51,-.145,2.42,.217)
   spindle(.57,2.36,.652,.096,2.21,GOLD)
   for y in [1.34,2.75,3.13]:spindle(.57,y,.655,.52,.082,GOLD)
   oval(.57,2.94,.668,.275,.373,.271,FLAME)
   cross_at(.57,3.58,.651,.451,BRASS)
  else:
   work.joseph()
   for x in [-1.57,-.85,.85,1.57]:
    finial(x,5.139,.043,2.36 if abs(x)<1 else 1.47,.128)
   cross_at(0,8.91,.068,.51,GOLD)
  for side in [-1,1]:
   flowers(Vector3(side*1.67,1.24,.41),.279)
   candle(side*1.053,1.26,.5,.843)

func aisle_altars():
 for side in [-1,1]:
  frame=Transform3D(Basis(Vector3.UP,-side*PI/2).scaled_local(Vector3.ONE*.514),Vector3(side*9.38,0,5.))
  if side<0:
   var work=sculpture()
   work.position.y+=.965
   work.anthony()
   panel(0,3.603,0,4.661,.131,.691,EDGE)
   panel(0,3.66,0,4.648,.029,.738,GOLD)
   for x in [-1.29,1.29]:
    spindle(x,5.47,0,.12,1.375,EDGE)
    finial(x,6.14,0,2.57,.196)
  else:
   panel(0,4.04,-.262,3.83,4.28,.362,STONE)
   panel(0,4.18,-.034,2.411,4.24,.121,Color("775344"))
   part("patina",Vector3(.076,4.152,.044),Vector3(1.992,4.072,1.),Color.WHITE)
   part("patina",Vector3(-.386,4.479,.055),Vector3(1.257,1.675,1.),Color.WHITE)
   for k in [-1,1]:
    panel(k*1.04,4.113,.157,.199,3.956,.552,STONE)
    panel(k*1.163,4.113,.377,.072,3.961,.187,BRASS)
    rod(Vector3(k*1.029,6.019,.162),Vector3(0,7.166,.162),.11,CREAM)
    for y in [2.26,2.394,5.966,6.122]:
     spindle(k*1.584,y,.25,.489,.091,GOLD)
   for i in range(-10,11):
    var y=6.143+1.437*(1.-abs(i)/10.)
    panel(i*.169,(y+6.05)*.5,-.208,.182,y-6.048,.164,STONE)
   cross_at(0,6.678,.073,.721,BRASS)
   spindle(0,2.133,.239,1.678,.641,STONE)
   spindle(0,2.377,.246,1.775,.102,GOLD)
   saint(0,2.418,.225,3.34,DARK,DARK,false,true,"vincent")
   oval(-.442,3.856,.791,.488,.171,.336,DARK)
   rod(Vector3(-.442,3.875,.594),Vector3(-.442,3.856,.791),.202,DARK)
   saint(-.461,3.883,.784,1.196,CREAM,CREAM)
   canopy(0,6.01,0,3.87,1.75)
   for x in [-1.584,1.584]:
    spindle(x,4.12,.254,.372,4.25,CREAM)
    finial(x,6.19,.224,1.64,.225)
  panel(0,.92,0,4.39,1.84,1.6,OAK if side<0 else STONE)
  panel(0,1.846,0,4.77,.164,1.77,CREAM)
  if side>0:
   for j in range(-2,3):
    panel(j*.812,.959,.836,.721,1.231,.095,CREAM)
    panel(j*.812,.964,.896,.632,1.135,.038,STONE)
    cross_at(.812*j,.937,.931,.539,BRASS)
   for y in [.101,.227,1.589]:panel(0,y,.048,4.631,.121,1.788,CREAM)
  for k in range(-9,10):oval(k*.239,1.726,.9,.248,.232,.033,CREAM)
  for k in [-1,1]:candle(k*1.76,1.952,.543,1.029)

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
 folds.begin(Mesh.PRIMITIVE_TRIANGLES)
 metalwork()
 pulpit()
 corpus()
 chandelier()
 aisle_altars()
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
 panel(0,.026,0,1.746,.049,.973,DARK)
 panel(0,0.074,0,1.58,0.148,0.835,STONE)
 panel(0,0.49,0,1.422,0.728,0.749,STONE)
 panel(0,.812,0,2.096,.076,.893,DARK)
 panel(0,0.907,0,2.432,0.147,0.981,STONE)
 panel(0,0.994,0,2.476,0.033,1.002,CREAM)
 cross_at(0,0.499,.396,.614,DARK)
 cross_at(0,0.499,.428,.541,GOLD)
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
 folds.generate_normals()
 folds.index()
 var robes=MeshInstance3D.new()
 robes.mesh=folds.commit()
 var silk=StandardMaterial3D.new()
 silk.vertex_color_use_as_albedo=true
 silk.vertex_color_is_srgb=true
 silk.cull_mode=BaseMaterial3D.CULL_DISABLED
 silk.roughness=.53
 robes.material_override=silk
 add_child(robes)
 flush_geometry()

func corpus():
 frame=Transform3D(Basis.IDENTITY,Vector3(0,9.44,-16.88))
 body_of_cross()

# Successive elliptical sections share vertices across the joints.
func limb(sections,up,c):
 var previous=[]
 for i in sections.size():
  var row=sections[i]
  var tangent=(sections[min(i+1,sections.size()-1)][0]-sections[max(i-1,0)][0]).normalized()
  var across=tangent.cross(up).normalized()
  var along=across.cross(tangent).normalized()
  var ring=[]
  for j in 17:
   var theta=TAU*j/16.
   var v=row[0]+across*row[1]*cos(theta)+along*row[2]*sin(theta)
   ring.append(v)
   if i and j:
    for pt in [previous[j-1],previous[j],v,previous[j-1],v,ring[j-1]]:
     folds.set_color(c)
     folds.add_vertex(frame*pt)
  previous=ring

func body_of_cross():
 var bronze=Color("957151")
 var original=frame
 frame=frame*Transform3D(Basis.IDENTITY,Vector3(0,0,.184))
 drape([[1.34,.153,.104,-.028,0.],[1.35,.157,.114,-.027,0.],[1.546,.139,.108,-.02,0.],[1.691,.128,.097,-.015,.15],[1.829,.177,.125,0.,.086],[1.951,.211,.119,.006,.02],[2.02,.148,.086,0.,.26],[2.074,.065,.064,-.021,.18]],bronze)
 frame=original
 for side in [-1,1]:
  oval(.084*side,1.916,.282,.194,.134,.06,bronze)
  for j in 3:oval(.052*side-.01,1.797-j*.077,.281,.107,.079,.041,bronze)
 oval(-.043,2.185,.222,.237,.31,.248,DARK)
 part("oval",Vector3(-.059,2.168,.288),Vector3(.191,.245,.201),bronze,Basis(Vector3.BACK,.39))
 oval(-.096,2.081,.317,.141,.136,.106,OAK)
 for s in [-1,1]:
  var shoulder=Vector3(s*.183,1.968,.168)
  var elbow=Vector3(s*.61,2.121,.163)
  var palm=Vector3(s*1.013,2.279,.127)
  limb([[shoulder-Vector3(s*.056,0,0),.059,.054],[shoulder,.078,.073],
   [shoulder.lerp(elbow,.154),.075,.069],[shoulder.lerp(elbow,.42),.063,.059],
   [shoulder.lerp(elbow,.83),.041,.039],[elbow,.046,.039],
   [elbow.lerp(palm,.217),.05,.048],[elbow.lerp(palm,.491),.043,.038],
   [elbow.lerp(palm,.86),.026,.028],[palm,.053,.031],[palm+Vector3(s*.036,0,0),.047,.023]],Vector3.BACK,bronze)
  for j in 4:
   var a=palm+Vector3(.026*s,(j-1.5)*.021,0.)
   rod(a,a+Vector3((.069-.009*abs(j-1))*s,.015*j,-.036),.018,bronze)
  rod(palm,palm+Vector3(-.03*s,.071,0),.025,bronze)
  oval(palm.x,palm.y,.163,.029,.03,.021,DARK)
  var knee=Vector3(.082*s-.042,.793,.326)
  var hip=Vector3(.081*s-.031,1.35,.174)
  var ankle=Vector3(.019*s,.241,.124)
  limb([[hip,.081,.084],[hip.lerp(knee,.286),.087,.101],
   [hip.lerp(knee,.651),.071,.078],[hip.lerp(knee,.864),.062,.062],
   [knee,.068,.071],[knee.lerp(ankle,.113),.059,.053],
   [knee.lerp(ankle,.314),.068,.074],[knee.lerp(ankle,.482),.059,.065],
   [knee.lerp(ankle,.806),.039,.042],[ankle,.044,.043]],Vector3.BACK,bronze)
  oval(.018*s,.194,.181,.103,.188,.144,bronze)
  oval(.038*s,1.375,.187,.33,.298,.25,CREAM)
  for j in 3:
   var y=1.328+j*.043
   rod(Vector3(-.195,y+.087,.273),Vector3(.168,y-.061,.31),.033,STONE)
 panel(0,2.882,.101,.452,.175,.047,CREAM)
 var titulus=Label3D.new()
 titulus.text="INRI"
 titulus.font_size=68
 titulus.outline_size=0
 titulus.pixel_size=.0021
 titulus.modulate=DARK
 titulus.transform=frame*Transform3D(Basis.IDENTITY,Vector3(0,2.882,.133))
 add_child(titulus)
 for a in 20:
  var dir=Vector3(cos(a*PI/10),sin(a*PI/10),0)
  var head=Vector3(0,2.239,.091)
  rod(head+dir*.156,head+dir*(.354 if a%2 else .465),.015,GOLD)

func chandelier():
 frame=Transform3D(Basis.IDENTITY,Vector3(0,0,-18.05))
 spindle(0,12.27,0,.026,6.91,BRASS)
 for j in 13:
  var y=8.762+j*.102
  oval(0,y,0,.087 if j%2 else .048,.135,.048 if j%2 else .087,GOLD)
 spindle(0,7.61,0,.069,2.59,GOLD)
 for y in [6.379,6.592,7.31,7.562,7.963,8.514]:
  spindle(0,y,0,.236,.065,BRASS)
  oval(0,y+.079,0,.198,.193,.196,GOLD)
 oval(0,6.313,0,.199,.328,.21,GOLD)
 for tier in 2:
  var y=7.21+.918*tier
  var r=1.151-.499*tier
  var count=24-8*tier
  for i in count:
   var angle=i*TAU/count
   var axis=Vector3.RIGHT.rotated(Vector3.UP,angle)
   var point=Vector3.UP*y+axis*r
   var next=Vector3.UP*y+axis.rotated(Vector3.UP,TAU/count)*r
   for dy in [-.062,0.,.062]:
    rod(point+Vector3.UP*dy,next+Vector3.UP*dy,.021 if dy else .042,GOLD)
   var low=(point+next)*.5-Vector3.UP*.149
   rod(point,low,.013,BRASS)
   rod(next,low,.013,BRASS)
   oval(low.x,low.y-.031,low.z,.049,.097,.049,GOLD)
   var arm=point+axis*.107
   rod(point-Vector3.UP*.052,arm+Vector3.UP*.043,.039,GOLD)
   spindle(arm.x,y+.119,arm.z,.034,.176,BRASS)
   spindle(arm.x,y+.202,arm.z,.125,.032,GOLD)
   spindle(arm.x,y+.293,arm.z,.044,.166,CREAM)
   oval(arm.x,y+.404,arm.z,.054,.103,.054,FLAME)
   if i%2==0:
    var last=point
    for j in range(1,11):
     var t=j*PI/20
     var q=axis*(r*cos(t))+Vector3.UP*(y-r*.698*sin(t))
     rod(last,q,.025,GOLD)
     oval(q.x,q.y,q.z,.042,.063,.042,BRASS)
     last=q
   if i%4==0:
    var hanger=Vector3.UP*(y+1.013)
    rod(point,hanger,.019,BRASS)
    for j in range(1,9):
     var q=point.lerp(hanger,j/9.)
     oval(q.x,q.y,q.z,.059,.087,.059,GOLD)

# Octagonal pulpit against the west crossing pier. The projecting canopy
# and stair rails can be seen from both directions along the central aisle.
func pulpit():
 var root=Transform3D(Basis.IDENTITY,Vector3(-3.23,0,-4.32))
 frame=root
 spindle(0,.122,0,.998,.244,DARK)
 spindle(0,.789,0,.653,1.19,OAK)
 part("robe",Vector3(0,1.224,0),Vector3(1.589,.723,1.589),OAK,Basis(Vector3.RIGHT,PI))
 for ring in [[.28,.979],[1.13,.862],[1.322,1.255],[1.59,1.641],[1.683,1.749],[2.665,1.634],[2.755,1.764],[4.327,2.079],[4.448,2.217]]:
  spindle(0,ring[0],0,ring[1],.084,DARK)
  spindle(0,ring[0]-.048,0,ring[1]+.021,.025,BRASS)
 panel(-.68,3.126,0,.108,2.591,.825,OAK)
 for k in [-1,1]:
  panel(-.614,3.464,k*.307,.084,.886,.074,EDGE)
  spindle(-.568,3.464,k*.294,.026,.833,GOLD)
  panel(-.606,3.464+k*.422,0,.092,.057,.669,BRASS)
  rod(Vector3(-.566,3.882,k*.292),Vector3(-.566,4.057,0),.044,GOLD)
  oval(-.556,3.897,k*.265,.044,.069,.056,BRASS)
 panel(-.583,3.019,0,.171,.075,.767,EDGE)
 part("box",Vector3(.581,2.854,0),Vector3(.374,.049,.485),EDGE,Basis(Vector3.BACK,.29))
 rod(Vector3(.596,2.79,-.292),Vector3(.52,3.109,-.242),.014,DARK)
 rod(Vector3(.52,3.109,-.242),Vector3(.278,3.136,-.138),.017,DARK)
 oval(.273,3.138,-.137,.087,.042,.044,DARK)
 for i in 48:
  var dir=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/48.)
  for ring in [[1.608,.782],[4.312,1.016]]:
   var p=dir*ring[1]+Vector3.UP*ring[0]
   spindle(p.x,p.y-.061,p.z,.074,.133,BRASS,"robe")
   oval(p.x,p.y-.124,p.z,.037,.053,.037,GOLD)
 spindle(0,4.234,0,1.931,.093,DARK)
 spindle(0,4.177,0,1.673,.034,BLUE)
 for j in 24:
  var dir=Vector3.RIGHT.rotated(Vector3.UP,j*PI/12.)
  rod(Vector3.UP*4.143+dir*.16,Vector3.UP*4.143+dir*(.786 if j%2 else .537),.028,GOLD)
  oval(dir.x*.822,4.129,dir.z*.822,.081,.097,.083,BRASS)
 oval(0,4.116,0,.323,.127,.146,CREAM)
 for s in [-1,1]:
  for j in 6:
   var wing=Vector3(s*(.139+j*.051),4.099,.213-j*.045)
   rod(Vector3(0,4.103,0),wing,.057,CREAM)
 spindle(0,4.717,0,1.714,.526,DARK,"robe")
 spindle(0,5.668,0,1.05,1.512,OAK)
 spindle(0,6.821,0,1.147,.911,DARK,"spire")
 finial(0,7.088,0,.977,.166)
 for j in 8:
  frame=root*Transform3D(Basis(Vector3.UP,(j+.5)*PI/4),Vector3.ZERO)
  if not j in [3,4]:
   panel(0,2.159,.697,.584,.948,.077,OAK)
   panel(0,2.161,.741,.423,.737,.049,DARK)
   for side in [-1,1]:
    spindle(side*.246,2.177,.762,.058,.948,BRASS)
    for y in [1.761,2.437]:
     spindle(side*.246,y,.762,.086,.055,GOLD)
    for k in 4:
     oval(side*(.231-k*.059),2.484+k*.054,.805,.045,.058,.042,BRASS)
    rod(Vector3(side*.237,2.39,.801),Vector3(side*.122,2.419,.801),.021,BRASS)
    rod(Vector3(side*.122,2.419,.801),Vector3(0,2.556,.801),.021,BRASS)
    rod(Vector3(side*.25,2.426,.801),Vector3(0,2.648,.801),.036,GOLD)
   spindle(0,1.755,.792,.267,.059,BRASS)
   saint(0,1.784,.804,.671,[RED,BLUE,CREAM,DARK][j%4],CREAM,false,j%2==1)
  panel(0,5.547,.494,.422,1.068,.06,DARK)
  spindle(0,5.026,.573,.329,.059,BRASS)
  spindle(0,4.977,.573,.278,.043,EDGE)
  saint(0,5.051,.579,.913,[BLUE,EDGE,RED,DARK][j%4],CREAM,j%3==0,j%2==1)
  for side in [-1,1]:
   spindle(side*.206,5.625,.526,.049,1.394,BRASS)
   rod(Vector3(side*.386,4.483,.957),Vector3(0,4.831,.957),.05,GOLD)
   rod(Vector3(side*.196,4.483,.958),Vector3(0,4.694,.958),.036,BRASS)
  rod(Vector3(.224,4.432,.917),Vector3(.224,5.077,.526),.079,OAK)
  spindle(.224,5.519,.526,.102,.946,OAK)
  finial(.224,5.971,.526,1.119,.105)
  oval(0,4.28,.963,.076,.184,.078,GOLD)
 frame=root
 for i in 9:
  var h=(9-i)*.179
  var z=-.712-i*.211
  panel(0,h-.049,z,.773,.098,.254,OAK)
  for side in [-1,1]:
   if i<8:
    var peak=Vector3(.357*side,h+.641,z-.106)
    rod(peak,Vector3(.357*side,h+.602,z),.046,EDGE)
    rod(peak,Vector3(.357*side,h+.423,z-.211),.046,EDGE)
    oval(peak.x,peak.y,peak.z,.053,.071,.048,BRASS)
   spindle(.357*side,h+.36,z,.05,.783,OAK)
   for dh in [.109,.209,.509,.615]:
    spindle(.357*side,h+dh,z,.083,.045,BRASS)
   oval(.357*side,h+.361,z,.087,.194,.087,EDGE)
   panel(.357*side,h-.148,z,.06,.265,.239,DARK)
 for side in [-1,1]:
  rod(Vector3(.357*side,2.441,-.593),Vector3(.357*side,.86,-2.496),.093,EDGE)

func metalwork():
 for s in [-1,1]:
  for j in (11 if s<0 else 14):
   frame=Transform3D(Basis(Vector3.UP,-s*PI/2),Vector3(s*3.244,3.361,-17.534-j*.602))
   finial(0,0,0,.574 if j%2 else .873,.107)
   for k in [-1,1]:
    finial(k*.273,-.162,0,.447,.056)
    rod(Vector3(k*.273,-.068,0),Vector3(0,.094,0),.034,OAK)
   oval(0,-.224,.035,.092,.096,.061,BRASS)
  for z in [-17.,-3.,2.33,7.67,13.]:
   frame=Transform3D(Basis(Vector3.UP,-s*PI/2),Vector3(3.488*s,2.96,z))
   oval(0,0,0,.131,.471,.152,BRASS)
   for dy in [-.239,.239]:
    oval(0,dy,.036,.089,.111,.075,GOLD)
   for k in [-1,0,1]:
    var tip=Vector3(k*.166,.22 if not k else -.074,.356 if k else .244)
    var last=Vector3(0,-.153,.038)
    for i in range(1,10):
     var t=i/9.
     var p=last.lerp(tip,1./(10-i))
     p.y=lerpf(-.153,tip.y,t)-.095*sin(PI*t)
     rod(last,p,.027,BRASS)
     last=p
    spindle(tip.x,tip.y,tip.z,.107,.081,GOLD,"robe")
    oval(tip.x,tip.y+.109,tip.z,.124,.197,.126,FLAME)
    spindle(tip.x,tip.y+.139,tip.z,.143,.078,CREAM,"robe")
    oval(tip.x,tip.y+.197,tip.z,.053,.085,.054,FLAME)
 # Sanctuary lamp beneath the north-west window.
 frame=Transform3D(Basis.IDENTITY,Vector3(-3.113,2.69,-26.118))
 rod(Vector3(-.638,1.7,0),Vector3(0,1.7,0),.032,BRASS)
 rod(Vector3(-.638,1.39,0),Vector3(-.116,1.7,0),.022,BRASS)
 rod(Vector3(0,1.7,0),Vector3(0,.734,0),.012,DARK)
 for j in 3:
  var d=Vector3.RIGHT.rotated(Vector3.UP,TAU*j/3)
  rod(d*.192,Vector3.UP*.734,.008,BRASS)
  oval(.192*d.x,0,.192*d.z,.045,.052,.045,GOLD)
 spindle(0,-.047,0,.366,.154,BRASS,"robe")
 spindle(0,.023,0,.411,.026,GOLD)
 spindle(0,-.154,0,.111,.14,DARK)
 oval(0,-.234,0,.058,.081,.058,GOLD)
 spindle(0,.089,0,.083,.121,EDGE)
 oval(0,.221,0,.136,.178,.136,Color("d5182b"))
 spindle(0,.294,0,.115,.019,BRASS)
 oval(0,.327,0,.022,.054,.022,FLAME)
 for pos in [[4.,-.335],[-4.,-.335],[4.,5.],[-4.,5.],[4.,10.335],[-4.,10.335],[0.,15.4],[-6.48,-23.86]]:
  frame=Transform3D(Basis.IDENTITY,Vector3(pos[0],3.98,pos[1]))
  for j in 16:
   var p=Vector3.RIGHT.rotated(Vector3.UP,j*TAU/16.)*.414
   spindle(p.x,.106,p.z,.053,.16,GOLD,"spire")
   oval(p.x,-.094,p.z,.07,.092,.073,BRASS)
   if j%2==0:oval(p.x,-.163,p.z,.074,.11,.08,FLAME)
 for k in range(-3,4):
  var h=[3.516,1.987,2.879,1.858][abs(k)]
  frame=Transform3D(Basis(Vector3.UP,PI),Vector3(k*1.055,7.73,14.45+.16*(abs(k)%2)))
  var ground=Color("2a6a67") if abs(k)%2 else Color("97352a")
  panel(0,.146,.114,.999,.31,.069,ground)
  panel(0,.309,.156,1.036,.029,.084,BRASS)
  panel(0,.025,.166,1.026,.028,.049,GOLD)
  for j in range(-3,4):
   var x=j*.138
   panel(x,.143,.157,.081,.217,.037,DARK)
   for u in [-1,1]:
    spindle(x+.054*u,.136,.184,.023,.228,GOLD)
    rod(Vector3(x+.057*u,.187,.191),Vector3(x,.269,.191),.021,GOLD)
   oval(x,.111,.197,.038,.058,.024,RED if abs(k)%2 else BLUE)
  var r=.432
  for i in 16:
   var a=i*PI/16.
   var b=(i+1)*PI/16.
   var p=Vector3(r*cos(a),h-.628+r*sin(a),.173)
   var q=Vector3(r*cos(b),h-.628+r*sin(b),.173)
   rod(p,q,.064,ground)
   rod(p+Vector3.BACK*.039,q+Vector3.BACK*.039,.023,GOLD)
   oval(p.x,h-.632+r*sin(a),.215,.033,.044,.032,BRASS)
   if i%2==1:
    oval(p.x*.885,h-.634+.387*sin(a),.185,.071,.104,.041,GOLD)
    oval(p.x*.885,h-.634+.387*sin(a),.202,.037,.063,.029,RED)
  for j in range(-4,5):
   var length=h-.18-abs(j)*.117
   var low=.353+.052*abs(j)
   spindle(j*.111,(low+length)*.5,0,.104,length-low,Color("d4d3cc"))
   spindle(j*.111,low*.5,0,.046,low,Color("938d84"))
   part("robe",Vector3(j*.111,low-.067,0),Vector3(.101,.139,.101),Color("cdc8bf"),Basis(Vector3.RIGHT,PI))
   panel(j*.111,low+.031,.049,.063,.034,.013,DARK)
   spindle(j*.111,low+.081,0,.109,.013,GOLD)
   oval(j*.111,length-.003,.121,.083,.167,.041,BRASS)
  for s in [-1,1]:
   if abs(k)%2 and s==1:
    var rise=.685 if abs(k)==1 else .432
    panel(0,h+.269,-.211,.924,rise,.124,ground)
    for j in range(-2,3):
     var point=Vector3(.171*j,h+.061,-.109)
     rod(point,point+Vector3.UP*(rise-.167),.04,GOLD)
     oval(point.x,h+rise-.09,-.119,.089,.147,.05,GOLD)
    panel(0,h+rise-.037,-.183,1.019,.063,.206,BRASS)
   finial(s*.494,h-.573,.133,.955,.111)
   for i in 6:
    var p=Vector3(s*(.055+i*.074),h-.195-.082*i,.164)
    oval(p.x,p.y,p.z,.075,.126,.065,GOLD)
    rod(p,p+Vector3(s*.056,.158,0),.026,BRASS)
  for i in 8:
   oval((i-3.5)*.123,-.053,.195,.065,.065,.051,BRASS)
