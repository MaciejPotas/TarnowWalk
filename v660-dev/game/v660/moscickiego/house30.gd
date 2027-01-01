extends "res://v660/moscickiego/fronts.gd"

# D74B. Height origin H201.37. Openings from three ALS campaigns.
# The deep western recess is closed. No pass-through in the survey.
const BASE=-13.476
const SAND=Color("e1c383")
const LIME=Color("f1e0b5")
const PALE=Color("e4d7bf")
const ROCK=Color("8b7b6c")
const SEAM=Color("a79987")
const FRAME=Color("f5eddf")
const METAL=Color("514943")
const PIPE=Color("804632")
const GLASS=Color("43515b")
const PORTALS=[[8.32,1.644,-.243,2.994,"Main"],[12.936,3.151,-.563,2.256,"Recess"]]
var panes=0

func part(x,y,z,w,h,b,c):
 m.box(pt(x,y+BASE,z),Vector3(w,h,b),c,GEO.PAINT if c in [SAND,LIME,PALE,ROCK] else GEO.MATTE,0.,rot)

func rod(x,y,z,u,v,t,r,c):
 tube(Vector3(x,BASE+y,z),Vector3(u,BASE+v,t),r,c)

func solid(x,y,z,w,h,b,id):
 var body=d.barrier(pt(x,BASE+y,z),Vector3(w,h,b))
 body.rotation.y=yaw
 body.name="D74B_"+id

static func collision(out,l,r,low,high):
 var along=l.direction_to(r)
 var face=along.cross(Vector3.UP)
 var prev=l
 var parts=[]
 for row in PORTALS:
  var a=l+along*(row[0]-row[1]*.5)
  var b=l+along*(row[0]+row[1]*.5)
  var back=face*row[2]
  parts.append_array([[prev,a,low],[a,a+back,low],[b+back,b,low],[a,b,BASE+row[3]]])
  prev=b
 parts.append([prev,r,low])
 for cut in parts:
  var a=cut[0]
  var b=cut[1]
  a.y=cut[2]
  b.y=a.y
  var up=Vector3.UP*(high-a.y)
  out.append_array(PackedVector3Array([a,b,b+up,a,b+up,a+up]))

static func profile(space):
 var f=preload("res://v660/moscickiego/fronts.gd").new()
 f.plane(-500.71,81.53,-516.83,84.45)
 for row in PORTALS:
  for s in [-.552,-.411,-.239,0.,.239,.411,.552]:
   for h in [.66,1.228,2.039]:
    var p=f.pt(row[0]+row[1]*s,BASE+h,0.)
    var inside=absf(s)<.5
    var ray=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+f.normal*.52,p-f.normal*.983))
    if not ray or str(ray.collider.name)!=("D74B_"+row[4] if inside else "Lot_D74B") or ray.position.distance_to(p+f.normal*(row[2] if inside else 0.))>.008:
     print("TW_MOS D74B miss ",p," ",ray)
     return false
 print("TW_MOS D74B profile 42")
 return true

func build(scene,row):
 d=scene
 key="D74B"
 m.group="MOS_D74B"
 d.entrance_points[key]=[]
 assert(row[0]==key)
 plane(-500.71,81.53,-516.83,84.45)
 street(false)
 roof30()
 plane(-516.83,84.45,-513.78,106.85)
 street(true)
 verge30()
 court()
 var mesh=m.bake()[m.group]
 var node=GEO._add(d,m.group,mesh,0.)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 for j in mesh.get_surface_count():
  if mesh.surface_get_material(j)==GEO._material(GEO.PAINT):
   var finish=preload("res://v660/moscickiego/house17.gd").plaster17(scene,Color.WHITE)
   finish.set_shader_parameter("grade",BASE)
   node.set_surface_override_material(j,finish)
 print("TW_MOS D74B ",panes," ",d.entrance_points[key].size())

func fill_wall(a,b,y,h,z,c):
 if b-a>.001 and h-y>.001:part((a+b)*.5,(y+h)*.5,z-.149,b-a,h-y,.298,c)

func band(a,b,y,h,z,c,openings):
 var prev=a
 for entry in openings:
  var x=entry[0]
  var w=entry[1]
  var left=x-w*.5
  var right=x+w*.5
  fill_wall(prev,left,y,h,z,c)
  if entry.size()==5 and entry[4] in ["Main","Recess"]:
   fill_wall(left,right,entry[3],h,z,c)
   portal(entry)
  else:
   var sill=entry[2]
   var top=entry[3]
   fill_wall(left,right,y,sill,z,c)
   fill_wall(left,right,top,h,z,c)
   sash(x,w,sill,top,z,entry.size()>4)
  prev=right
 fill_wall(prev,b,y,h,z,c)

func sash(x,w,sill,top,z,door):
 panes+=1
 var h=top-sill
 var y=(sill+top)*.5
 part(x,y,z-.264,w+.014,h+.013,.067,METAL)
 glazing(x,y+BASE,z-.182,w-.057,h-.076,panes%11==3)
 for s in BOTH:
  part(x+s*(w*.5-.041),y,z-.124,.086,h,.11,FRAME)
  part(x,y+s*(h*.5-.043),z-.124,w,.089,.111,FRAME)
 if w>1.08:part(x,y,z-.096,.083,h,.112,FRAME)
 if h>1.38:part(x,top-.517,z-.105,w,.071,.112,FRAME)
 if door:part(x,sill+.291,z-.096,w-.117,.417,.093,FRAME)
 part(x,sill-.051,z-.046,w+.122,.105,.431,LIME)
 part(x,sill-.017,z-.016,w+.161,.037,.397,METAL)

func portal(entry):
 var x=entry[0]
 var w=entry[1]
 var z=entry[2]
 var top=entry[3]
 var main=entry[4]=="Main"
 var sill=.158 if main else .241
 var y=(sill+top)*.5
 var h=top-sill
 # A tapered threshold closes the gap to the sloping public pavement.
 var toe=.181 if main else .208
 var bottom=.124 if main else .111
 var slope=atan2(sill-bottom,toe-z)
 var r=rot*Basis(Vector3.RIGHT,slope)
 var center=pt(x,BASE+(sill+bottom)*.5,(toe+z)*.5)-r.y*.104
 var size=Vector3(w+.011,.208,(toe-z)/cos(slope)+.062)
 m.box(center,size,ROCK,GEO.MATTE,0.,r)
 var slab=d.barrier(center,size)
 slab.basis=r
 slab.name="D74B_Slab"+entry[4]
 part(x,sill-.067,z-.156,w,.134,.309,ROCK)
 for s in BOTH:
  part(x+s*(w*.5+.032),y-.177,z*.5,.064,h+.354,-z+.014,PALE)
  part(x+s*(w*.5-.042),y,z,w*.052,h,.154,METAL)
 part(x,top+.035,z*.5,w,.071,-z+.023,PALE)
 part(x,y,z-.096,w,h,.166,METAL)
 var n=2 if main else 4
 for j in n:
  var u=x+(j-(n-1)*.5)*(w-.13)/n
  var width=(w-.13)/n-.056
  part(u,y,z-.013,width,h-.121,.054,WOOD if main else ROCK)
  var head=top-(.472 if main else .37)
  d.box(pt(u,BASE+head,z+.031),Vector3(width-.073,.473,.038),d.glass,yaw)
  for v in BOTH:part(u,head+v*.246,z+.041,width,.043,.064,METAL)
  if main:
   d.box(pt(u,BASE+1.419,z+.025),Vector3(width-.094,1.253,.033),d.glass,yaw)
   for v in BOTH:part(u,1.41+v*.637,z+.035,width-.043,.042,.054,BRASS)
  else:
   for k in 6:part(u+(k-2.5)*.11,.944,z+.023,.011,1.23,.019,METAL)
 for s in BOTH:part(x+s*.092,1.166,z+.077,.037,.342,.119,BRASS)
 solid(x,y,z-.068,w,h,.136,entry[4])
 if main:
  d.entrance_points[key].append([pt(x,BASE+y,z),normal,axis,h])
  part(x+1.174,2.457,.093,.422,.312,.206,Color("924338"))
  kana_label("30",x+1.174,BASE+2.457,.209,.0049,FRAME)
  part(x+1.094,1.473,.094,.156,.311,.183,METAL)
  for i in 4:part(x+1.094,1.572-i*.064,.189,.075,.039,.017,BRASS)

func street(side):
 var axes=[2.7,7.4,15.1,19.7] if side else [3.55,12.85]
 var ground=[]
 if side:
  for x in axes:ground.append([x,1.623,2.184,4.217])
 else:ground=[[2.45,1.386,2.221,4.217],[4.70,1.386,2.221,4.217],PORTALS[0],PORTALS[1]]
 band(0.,span,-1.,4.83,0.,PALE,ground)
 rustication(ground)
 for row in [[4.685,.13,.177],[4.801,.094,.291],[4.907,.094,.159],[17.904,.117,.127],[18.142,.166,.218],[18.278,.121,.34],[18.477,.232,.404]]:
  if row[0]<17.:part(span*.5,row[0],.024,span,row[1],row[2],LIME)
  else:
   var left=9.20 if side else 6.21
   var right=13.50 if side else 10.1
   part(left*.5,row[0],.024,left,row[1],row[2],LIME)
   part((right+span)*.5,row[0],.024,span-right,row[1],row[2],LIME)
 var a=9.20 if side else 5.318
 var b=13.39 if side else 11.069
 var mid=(a+b)*.5
 var z=1.36 if side else 1.20
 for j in 3:
  var y=[4.83,9.12,12.996][j]
  var top=[9.12,12.996,18.586][j]
  var sill=[6.157,10.031,13.902][j]
  var openings=[]
  for x in axes:openings.append([x,1.68,sill,sill+2.127])
  if j==2:
   openings.insert(2 if side else 1,[mid,1.692,13.104,16.029,true])
   balcony(a-.043,b+.043,13.042,z+.123,0.)
  band(0.,span,y,top,0.,SAND,openings)
  for x in axes:
   for s in BOTH:part(x+s*.931,sill+1.069,.026,.148,2.217,.071,LIME)
   part(x,sill+2.198,.042,2.031,.127,.118,LIME)
  if j<2:
   band(a,b,y,top,z,LIME,[[mid,1.688,sill-.022,sill+2.127]])
   for s in BOTH:
    var wall=a if s<0. else b
    var u=pt(wall,0.,0.)
    var v=pt(wall,0.,z)
    var old=start
    var end=pt(span,0.,0.)
    if s<0.:plane(u.x,u.z,v.x,v.z)
    else:plane(v.x,v.z,u.x,u.z)
    band(0.,span,y,top,0.,LIME,[[z*.5,.663,sill,sill+2.127]])
    plane(old.x,old.z,end.x,end.z)
   part(mid,y+.132,z*.5,b-a+.112,.204,z+.192,LIME)
   for s in BOTH:
    part(mid+s*((b-a)*.5-.269),y+(top-y)*.5,z+.022,.273,top-y,.068,PALE)
    part(mid+s*1.416,sill+.98,z+.011,.109,2.012,.076,SAND)
   for k in 4:part(mid,sill-.783+.11*k,z+.023,1.625,.058,.094,SAND)
 part(mid,4.837,z*.5,b-a+.142,.116,z+.088,ROCK)
 for s in BOTH:part(mid+s*((b-a)*.5-.258),4.634,z*.363,.281,.411,z*.73,LIME)
 gable(side)
 var left_cap=6.45 if side else 4.32
 var right_cap=16.09 if side else 12.03
 rod(0.,18.501,.239,left_cap,18.501,.239,.103,PIPE)
 rod(right_cap,18.501,.239,span,18.501,.239,.103,PIPE)
 for x in [left_cap,right_cap]:
  part(x,18.502,.239,.036,.223,.227,METAL)
  part(x,18.576,.139,.132,.262,.241,LIME)
 if not side:wear30()
 for x in ([.232,18.428] if side else [.239,16.108]):
  pipe30(x,.19,18.37)

func rustication(axes):
 # Split horizontal channels at each actual opening.
 for i in 11:
  var y=.554+i*.398
  var left=0.
  var col=.67 if i%2 else 1.297
  for entry in axes+[[span,0.,0.,9.]]:
   if entry.size()<5 and (y<entry[2]-.1 or y>entry[3]+.02):continue
   var right=entry[0]-entry[1]*.5
   if right>left:
    part((left+right)*.5,y,.007,right-left,.024,.021,SEAM)
    while col<right-.015:
     if col>left+.015 and y<4.346:part(col,y+.197,.009,.021,.387,.019,SEAM)
     col+=1.294
   left=entry[0]+entry[1]*.5
 for r in ([[0.,span]] if axes[0][0]>2.5 else [[0.,7.498],[9.142,11.36],[14.512,span]]):
  part((r[0]+r[1])*.5,-.168,.041,r[1]-r[0],1.433,.103,ROCK)
  part((r[0]+r[1])*.5,.537,.064,r[1]-r[0],.087,.167,LIME)

func wear30():
 # Scattered areas of exposed render and brick near the party line.
 var rng=RandomNumberGenerator.new()
 rng.seed=30061
 for patch in [[.726,3.54,.79,.48],[1.016,11.458,1.151,.438],[1.7,17.004,1.569,.86],[2.931,17.323,.337,.201]]:
  var x=patch[0]
  var y=patch[1]
  var rows=ceili(patch[3]/.088)
  for i in rows:
   var dy=(i-rows*.5)*.088
   var w=patch[2]*sqrt(maxf(.04,1.-pow(2.*dy/patch[3],2.)))*rng.randf_range(.53,1.04)
   var dx=rng.randf_range(-.079,.099)+dy*.32
   part(x+dx,y+dy,.012,w,.092,.032,Color("c7b9a1"))
   if y<15.:continue
   for k in range(-2,3):
    var cx=.253*k+.118*(i%2)
    if absf(cx)+.134<w*.47:
     part(x+dx+cx,y+dy,.029,.234,.071,.016,Color("ab7054").lightened(rng.randf_range(.0,.21)))

func pipe30(x,z,top):
 rod(x,-.249,z,x,top,z,.073,PIPE)
 rod(x,top,z,x,top+.138,z+.042,.086,PIPE)
 rod(x,.356,z,x,1.77,z,.089,ROCK)
 for i in 6:part(x,1.21+i*3.302,z*.5,.171,.066,z+.157,METAL)
 solid(x,1.823,z,.166,4.148,.166,"Rain"+str(x))

func gable(side):
 var steps=[6.45,8.22,9.20,13.50,14.31,16.09] if side else [4.32,5.17,6.21,10.1,11.20,12.03]
 var levels=[20.05,20.66,21.44] if side else [19.93,20.72,21.36]
 var x=11.26 if side else 8.17
 for i in 5:
  var a=steps[i]
  var b=steps[i+1]
  var y=levels[mini(i,4-i)]
  var holes=[]
  if i==2:holes.append([x,1.186,17.704,19.416])
  band(a,b,18.515 if i!=2 else 17.635,y-.09,.241,LIME,holes)
  part((a+b)*.5,y-.063,.119,b-a+.081,.126,.42,METAL)
  part((a+b)*.5,y-.18,.196,b-a,.109,.186,PALE)
  if i!=2:part((a+b)*.5,18.492,.193,b-a,.333,.157,LIME)
 for s in BOTH:
  part(x+s*1.174,19.741,.249,.281,1.95,.123,SAND)
  part(x+s*.698,18.631,.266,.128,1.994,.129,PALE)
 part(x,19.559,.267,1.522,.177,.155,PALE)
 part(x,17.648,.24,1.61,.14,.245,METAL)

func balcony(a,b,y,z,offset):
 var x=(a+b)*.5
 part(x,y-.106,(offset+z)*.5,b-a,.212,z-offset,LIME)
 part(x,y-.028,z,.019+b-a,.076,.084,METAL)
 for h in [.146,.893,1.017]:
  rod(a,y+h,z,b,y+h,z,.026,METAL)
  for u in [a,b]:rod(u,y+h,z,u,y+h,offset-.021,.026,METAL)
 var n=ceili((b-a)/.136)
 for i in n+1:
  var u=lerpf(a,b,float(i)/n)
  rod(u,y,z,u,y+1.03,z,.023 if i%6==0 else .013,METAL)
 for u in [a,b]:
  for i in 8:
   var v=lerpf(z,offset,(i+1)/9.)
   rod(u,y+.13,v,u,y+1.03,v,.013,METAL)

func court():
 plane(-502.88,95.33,-499.31,94.81)
 yard_wall(.0,span,0.,true)
 plane(-503.10,106.17,-504.02,98.22)
 yard_wall(.0,span,1.36,false)
 for x in [.083,span-.083]:
  part(x,8.666,.62,.173,19.372,1.41,PALE)
 solid(span*.5,1.59,.671,span,4.603,1.341,"GardenWing")
 part(span*.5,18.418,.58,span,.177,1.786,METAL)
 part(5.842,16.217,1.967,3.82,.158,1.246,ROCK)
 for x in [4.23,7.338]:
  rod(x,15.542,1.338,x,16.151,2.447,.037,METAL)
 pipe30(.385,1.493,18.337)
 plane(-504.93,97.13,-505.3,93.3)
 for j in 4:
  var y=[4.33,8.27,12.09,15.93][j]
  band(0.,span,[-1.,6.44,10.34,14.28][j],[6.44,10.34,14.28,18.438][j],.901,PALE,[[2.45,.866,y,y+1.745]])
 for x in [.079,span-.079]:part(x,8.818,.46,.184,19.231,.98,PALE)
 part(span*.5,18.471,.449,span,.091,1.176,METAL)
 solid(span*.5,1.428,.443,span,4.581,.888,"Stairs")

func yard_wall(a,b,z,short_side):
 for j in 4:
  var y=[-1.,5.33,9.20,13.05][j]
  var top=[5.33,9.20,13.05,18.37][j]
  var openings=[]
  if not short_side:openings.append([2.331,1.11,[2.19,6.15,10.06,13.914][j],[4.237,8.243,12.227,16.023][j]])
  var mid=2.052 if short_side else 5.819
  if j==0:openings.append([mid,1.54,2.069,4.181])
  else:
   openings.append([mid-.588,.857,y+.054,y+2.79,true])
   openings.append([mid+.443,1.153,y+.863,y+2.79])
   if short_side:balcony(.911,3.336,y,1.058,z)
   else:balcony(1.55 if j==1 else 4.053,7.506,y,2.569,z)
  band(a,b,y,top,z,PALE,openings)
 part((a+b)*.5,.063,z+.021,b-a,1.831,.071,ROCK)

func roof30():
 for row in [[6.255,6.21,.36,.41,21.54],[9.31,6.005,1.88,.93,21.49],[13.055,6.17,2.03,.72,21.48],
             [11.145,10.46,1.17,4.08,21.54],[7.96,13.075,1.92,.69,21.53],[11.105,14.245,.45,.75,21.6],
             [11.385,17.90,.93,2.62,21.55],[9.745,19.29,1.35,.50,21.53],[11.37,22.98,1.44,.22,21.31]]:
  var x=row[0]
  var y=row[4]
  var z=-row[1]
  part(x,y-1.63,z,row[2],3.146,row[3],PALE)
  part(x,y-.08,z,row[2]+.095,.16,row[3]+.106,METAL)
  var n=maxi(1,floori(maxf(row[2],row[3])/.371))
  for j in n:
   var delta=(j-(n-1)*.5)*.371
   part(x+(delta if row[2]>row[3] else 0.),y+.036,z+(delta if row[3]>row[2] else 0.),.223,.071,.18,SLATE)
 for i in 2:
  var p=pt(12.3 if i==0 else 15.5,BASE+(19.585 if i==0 else 19.213),-2.7 if i==0 else -2.8)
  var basis=rot*(Basis(Vector3.RIGHT,.247) if i==0 else Basis(Vector3.BACK,-.261))
  m.box(p,Vector3(.899,.243,1.205) if i==0 else Vector3(1.205,.243,.899),METAL,GEO.MATTE,0.,basis)
  m.box(p+basis.y*.134,Vector3(.762,.059,1.062) if i==0 else Vector3(1.062,.059,.762),GLASS,GEO.MATTE,0.,basis)

func verge30():
 var rng=RandomNumberGenerator.new()
 rng.seed=301200
 for row in [[2.962,2.88,.55,.533],[4.166,2.95,.524,.536],[5.3,2.704,.586,.53],
             [6.61,2.74,3.717,.716],[7.471,2.824,2.243,.618],[8.614,2.745,1.936,.536],
             [10.054,2.838,5.56,.913],[11.396,2.88,2.44,.719],[12.156,2.815,1.18,.564],
             [16.4,2.722,2.531,.706],[18.014,2.58,4.114,.713],[19.1,2.78,1.199,.586]]:
  var x=row[0]
  var z=row[1]
  var bottom=WALK.floor_sample(d,pt(x,0.,z))-BASE
  var height=row[2]-bottom
  var surface=m.layer(GEO.MATTE)
  for i in 11:
   var a=TAU*i/11.
   var dx=cos(a)*row[3]
   var dz=sin(a)*row[3]
   rod(x,bottom,z,x+dx*.826,bottom+height*.643,z+dz*.826,.023,WOOD)
   for j in 8:
    var t=(j+.5)*PI/8.
    var radius=sin(t)*rng.randf_range(.741,1.)
    var c=Color("354a26").lightened(rng.randf_range(.012,.134))
    var size=rng.randf_range(.162,.233)
    var center=pt(x+dx*radius,BASE+bottom+height*(.541+.399*cos(t)),z+dz*radius)
    var direction=rot*Vector3(cos(a)*sin(t),cos(t),sin(a)*sin(t))
    var u=rot*Vector3(-sin(a),0.,cos(a))
    var v=u.cross(direction)
    m.box(center-direction*.076,Vector3(size,size,size),c,GEO.MATTE,0.,Basis(u,v,-direction))
    for k in 3:
     var tangent=u.rotated(direction,k*2.4)
     var w=direction.cross(tangent)*.048
     var tip=center+tangent*size*.86+direction*rng.randf_range(.041,.125)
     surface.quad(center-w,tip-w*.373,tip+w*.419,center+w,direction,c.lightened(.039))
  solid(x,bottom+height*.43,z,row[3]*1.441,height*.87,row[3]*1.431,"Bush"+str(int(x)))
