extends "res://v660/moscickiego/fronts.gd"

# Mościckiego 17. Distances from the Krasińskiego corner, heights
# relative to the measured pavement at the door (202.37 m ALS).
const SALMON=Color("d89479")
const IVORY17=Color("e9e2d6")
const MOULD=Color("e5cdb1")
const COURSE=Color("b8a189")
const RECESS=Color("77695e")
const OAK=Color("432f2b")
const SASH=Color("533827")
const IRON=Color("383536")
const SLAB=Color("968578")
const ZINC=Color("948e86")
const ENTRY=15.995
const GATE=-.638
const CUT=1.332
const WIN=[7.30,10.4,13.10,ENTRY]
const BAL=[2.96,20.25]
var y0
var count=0
var rail_count=0

# Leave a real opening through the collider, with two returns
# extending to the back of the door recess.
static func portal_faces(out,a,b,low,high,datum):
 var along=(a-b).normalized()
 var front=along.cross(Vector3.UP)
 var left=b-front*.148
 var right=a-front*.148
 var l=left+along*(ENTRY-CUT*.5)
 var r=left+along*(ENTRY+CUT*.5)
 var inset=front*(GATE+.148)
 for piece in [[left,l],[l,l+inset],[r+inset,r],[r,right],[l,r]]:
  var x=piece[0]
  var y=piece[1]
  var lo=datum+3.055 if x==l and y==r else low
  x.y=lo
  y.y=lo
  var up=Vector3.UP*(high-lo)
  out.append_array(PackedVector3Array([x,y,y+up,x,y+up,x+up]))

static func deck_faces(out,datum):
 var axis17=Vector3(21.36,0.,-7.43).normalized()
 var frame=Transform3D(Basis(axis17,Vector3.UP,axis17.cross(Vector3.UP)),Vector3(-423.37,datum,45.70))
 # The outer cadastral ring wraps the raised landing. Above it the
 # collision returns along all five inner walls and the two reveals.
 var chain=[[7.28,23.41],[7.16,14.48],[17.44,14.46],[18.41,16.25],
            [17.28,17.32],[17.37,23.01],[19.05,22.98]]
 for j in range(1,chain.size()):
  var x=frame*Vector3(chain[j-1][0],1.313,-chain[j-1][1])
  var y=frame*Vector3(chain[j][0],1.313,-chain[j][1])
  var u=Vector3.UP*13.8
  out.append_array(PackedVector3Array([x,y,y+u,x,y+u,x+u]))

static func plaster17(scene,tone):
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://v660/moscickiego/aged.gdshader")
 mat.set_shader_parameter("tint",tone)
 mat.set_shader_parameter("grain",scene.a.detail.fields.powder)
 return mat

func build(scene,datum):
 d=scene
 key="E00F"
 m.group="MOS_E00F"
 y0=datum+.34
 plane(-423.37,45.70,-402.01,38.27)
 street()
 roofs()
 court()
 plane(-431.44,22.11,-423.37,45.70)
 west()
 var node=GEO._add(d,m.group,m.bake()[m.group],0.)
 for i in node.mesh.get_surface_count():
  if node.mesh.surface_get_material(i)==GEO._material(GEO.PAINT):
   node.set_surface_override_material(i,plaster17(scene,Color.WHITE))
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 print("TW_MOS E00F ",count," ",rail_count," ",y0)

func block17(x,y,z,w,h,b,c):
 if c in [SALMON,IVORY17,MOULD,COURSE,SLAB,RECESS]:
  m.box(pt(x,y0+y,z),Vector3(w,h,b),c,GEO.PAINT,0.,rot)
 else:box(x,y0+y,z,w,h,b,c)

func shaft(a,b,r,c,kind=1):
 tube(a+Vector3.UP*y0,b+Vector3.UP*y0,r,c,kind)

func slab17(x,y,z,w,h,b,c):
 block17(x,y,z-b*.5,w,h,b,c)

func relief(x,y,z,w,h,c):
 slab17(x,y,z,w,h,.053,c)

func panel(a,b,y,t,z,c):
 if t-y<.001 or b-a<.001:return
 slab17((a+b)*.5,(y+t)*.5,z,b-a,t-y,.413,c)

func course(a,b,z):
 for band in [[5.315,.166,.061],[5.439,.091,.153],[5.513,.057,.091],[13.636,.155,.095],[13.789,.13,.042],[14.622,.133,.183],[14.774,.177,.318],[14.935,.16,.437]]:
  slab17((a+b)*.5,band[0],z+band[2],b-a,band[1],band[2]+.066,MOULD if band[0]<14.9 else COURSE)
 # Bridge to the exact edge of the survey roof.
 block17((a+b)*.5,15.01,.018,b-a,.096,.391,RECESS)

func street():
 for field in [[0.,5.72,-.132],[5.72,17.95,-.274],[17.95,span,-.132]]:
  var a=field[0]
  var b=field[1]
  var z=field[2]
  var openings=[]
  if a==5.72:
   for x in WIN:openings.append([x,1.31 if x!=ENTRY else CUT,0])
  else:openings.append([BAL[0] if a==0. else BAL[1],2.152,1])
  wall(a,b,z,openings)
 for x in [5.72,17.95]:
  block17(x,9.653,-.161,.213,8.192,.175,Color("ddb7a6"))
  block17(x,2.964,-.165,.124,4.683,.209,SALMON)
 for x in [2.96,7.3,10.4,13.1,ENTRY,20.25]:
  var z=-.132 if x in BAL else -.274
  relief(x,14.107,z+.014,.619,.377,COURSE)
  relief(x,14.11,z+.036,.533,.271,IRON)
  for s in BOTH:relief(x+s*.116,14.11,z+.045,.02,.28,RECESS)
 for i in 2:
  var x=BAL[i]
  for y in [5.67,9.818]:
   balcony(x,y,-.132,2.824 if i==0 else 2.93,1.205,true)
 spout(6.1,-.169,SASH)
 spout(span-.06,.005,ZINC)
 portal()
 flowers()
 aerial()

func wall(a,b,z,openings):
 for level in 3:
  var low=[-.964,5.435,9.675][level]
  var high=[5.435,9.675,15.091][level]
  var paint=SALMON if level==0 else IVORY17
  var cursor=a
  for item in openings:
   var x=item[0]
   var w=item[1]
   var pair=item[2] in [1,3]
   var passage=level==0 and x==ENTRY and z<-.22
   var balcony_door=level>0 and (item[2]==1 or item[2]==2 and level==1)
   var bottom=[2.311,6.476,10.613][level]
   if balcony_door:bottom=[0.,5.719,9.865][level]
   if passage:bottom=low
   var top=[4.567,8.78,12.931][level]
   var l=x-w*.5
   var r=x+w*.5
   panel(cursor,l,low,high,z,paint)
   panel(l,r,low,bottom,z,paint)
   panel(l,r,top,high,z,paint)
   if level==0:
    stone17(cursor,l,z)
    if not passage:
     stone17(l,r,z)
     if pair:
      for s in BOTH:grate(x+s*.632,z)
     else:grate(x,z)
   if not passage:
    if pair and level==0:
     for s in BOTH:
      sash(x+s*.635,bottom,top,z,.813,1,WHITE if x<5. or item[2]==3 else SASH,level)
     panel(x-.232,x+.232,bottom,top,z+.065,MOULD)
    else:
     var n=3 if pair or w>1.72 else 2
     sash(x,bottom,top,z,w,n,WHITE if level==0 else SASH,level)
    surround(x,bottom,top,w,z,level,balcony_door)
   cursor=r
  panel(cursor,b,low,high,z,paint)
  if level==0:stone17(cursor,b,z)
 course(a,b,z)

func stone17(a,b,z):
 if b-a>.001:
  slab17((a+b)*.5,.367,z+.126,b-a,2.258,.154,COURSE)
  slab17((a+b)*.5,1.471,z+.16,b-a,.077,.154,MOULD)
  slab17((a+b)*.5,-.116,z+.157,b-a,.526,.195,RECESS)

func grate(x,z):
 relief(x,.591,z+.151,.747,.552,STONE)
 relief(x,.591,z+.182,.672,.488,SLATE)
 for i in 7:relief(x+(i-3)*.091,.591,z+.205,.019,.488,IRON)
 for j in 3:relief(x,.591+(j-1)*.139,z+.212,.685,.018,IRON)

func sash(x,low,high,z,w,n,c,level):
 count+=1
 var h=high-low
 var y=(high+low)*.5
 var back=z-(.253 if level==0 else .349)
 slab17(x,y,back,w+.012,h+.132,.061,IRON)
 glazing(x,y+y0,back+.04,w-.104,h-.072,count%6==1)
 for sign in BOTH:
  block17(x+sign*(w*.5-.037),y,back+.086,.085,h,.135,c)
  block17(x,y+sign*(h*.5-.054),back+.087,w,.108,.142,c)
 for j in range(1,n):block17(x+w*(j/float(n)-.5),y,back+.093,.074,h,.138,c)
 block17(x,high-.693,back+.104,w,.106,.133,c)
 for s in BOTH:
  slab17(x+s*(w*.5-.017),y,z+.013,.039,h,z-back,MOULD)
 block17(x,high-.031,(back+z)*.5,w,.062,z-back,COURSE)
 block17(x,low+.031,(back+z)*.5,w,.062,z-back,COURSE)
 if level==0 and count%2==1:
  for i in 9:
   block17(x,high-.165-i*.051,back+.076,w-.18,.032,.011,Color("b0a698"))

func surround(x,b,t,w,z,level,open):
 for s in BOTH:
  relief(x+s*(w*.5+.092),(b+t)*.5,z+.048,.19,t-b+.2,MOULD)
  relief(x+s*(w*.5+.178),(b+t)*.5,z+.073,.049,t-b+.32,IVORY17)
 relief(x,t+.116,z+.051,w+.393,.235,MOULD)
 slab17(x,b-.042,z+.195,w+.357,.097,.424,RECESS)
 if not open:
  relief(x,b-.251,z+.047,w+.371,.317,MOULD)
  for k in 25:
   var u=k/12.-1.
   var a=(w+.366)/25.
   var h=.091+.134*u*u
   block17(x+(k-12)*a,b-.409-h*.5,z+.02,a,h+.003,.053,MOULD)
  for s in BOTH:relief(x+s*(w*.5+.049),b-.6,z+.053,.19,.168,MOULD)
  if level>0:
   relief(x,t+.394,z+.056,w+.383,.354,IVORY17)
   flower(x,t+.343,z+.094,.139)

func flower(x,y,z,r):
 for j in 8:
  var a=TAU*j/8.
  box(x+cos(a)*r*.61,y0+y+sin(a)*r*.61,z,r*.926,r*.34,.066,MOULD,a)
 shaft(Vector3(x,y,z),Vector3(x,y,z+.06),r*.249,COURSE)

func portal():
 var x=ENTRY
 var sill=WALK.floor_sample(d,pt(x,0.,-.18))+.062
 var step=sill-y0
 var h=2.715-step
 var stop=d.barrier(pt(x,sill+h*.5,GATE-.057),Vector3(CUT,h,.114))
 stop.rotation.y=yaw
 stop.name="MOS_Entry_E00F"
 d.entrance_points[key]=[[pt(x,sill+h*.5,GATE),normal,axis,h]]
 var base=d.barrier(pt(x,sill-.146,-.346),Vector3(CUT,.292,.63))
 base.rotation.y=yaw
 base.name="MOS_Sill_E00F"
 block17(x,step-.146,-.346,CUT,.292,.63,RECESS)
 slab17(x,step+h*.5,GATE,CUT,h,.11,IRON)
 for s in BOTH:
  var j=x+.324*s
  slab17(j,step+h*.5,GATE+.016,.628,h-.043,.039,OAK)
  for level in [.612,1.872]:
   relief(j,level,GATE+.032,.48,1.075,Color("362421"))
   for k in BOTH:
    relief(j+k*.229,level,GATE+.056,.034,1.011,SASH)
    relief(j,level+.5*k,GATE+.058,.491,.033,SASH)
   for k in 7:relief(j+(k-3)*.061,level,GATE+.044,.022,.945,OAK)
  for k in 4:
   box(j,y0+1.649+.155*k,GATE+.066,.557,.035,.038,SASH,-s*.55)
  var post=x+s*.837
  block17(x+s*.676,1.397,-.362,.045,2.77,.569,STONE)
  relief(post,1.344,-.071,.348,2.848,MOULD)
  for k in [-1,0,1]:
   relief(post+.093*k,2.574,-.038,.052,.317,COURSE)
   relief(post+.093*k,2.55,-.024,.033,.29,IVORY17)
   relief(post+.093*k,2.26,-.013,.064,.071,COURSE)
  slab17(post,2.354,.016,.399,.078,.297,COURSE)
  slab17(post,.22,-.047,.368,.572,.35,COURSE)
  relief(post,4.027,-.182,.329,1.248,IVORY17)
 relief(x,3.012,-.111,2.035,.584,MOULD)
 relief(x,3.042,-.067,1.336,.254,COURSE)
 relief(x,3.042,-.049,1.266,.201,MOULD)
 relief(x+1.141,2.598,-.042,.16,.216,COURSE)
 relief(x+1.147,2.57,-.013,.051,.114,IRON)
 shaft(Vector3(x+1.11,2.585,-.014),Vector3(x+1.226,2.295,-.048),.011,IRON)
 for j in 14:relief(x-.948+j*.146,2.738,-.016,.098,.104,COURSE)
 slab17(x,2.838,.012,2.083,.078,.292,IVORY17)
 block17(x,2.767,-.367,CUT,.113,.64,COURSE)
 shaft(Vector3(x+.092,1.252,GATE+.064),Vector3(x+.092,1.068,GATE+.064),.02,BRASS,2)
 shaft(Vector3(x+.092,1.222,GATE+.066),Vector3(x+.206,1.222,GATE+.066),.024,BRASS,2)
 sash(x,3.553,4.547,-.286,1.37,2,OAK,1)
 slab17(x,4.683,-.156,1.997,.288,.222,IVORY17)
 for j in 37:
  var u=(j-18)*.056
  var y=3.381+.216*(1.-smoothstep(.19,.57,absf(u)))
  block17(x+u,(y+3.146)*.5,-.233,.056,y-3.146,.318,MOULD)
  block17(x+u,y+.036,-.104,.056,.124,.345,IVORY17)
  if j%2==0:block17(x+u,y-.054,-.041,.068,.071,.172,COURSE)
 relief(x-.848,2.097,.002,.22,.186,Color("1c2a42"))
 kana_label("17",x-.848,y0+2.097,.009,.00231,WHITE)
 print("TW_MOS door ",JSON.stringify([key,stop.position.x,sill,stop.position.z,normal.x,normal.z,CUT,h]))

func balcony(x,y,z,w,depth,ornament):
 rail_count+=1
 var rise=1.062 if ornament else .97
 block17(x,y-.092,(depth+z)*.5,w,.173,depth-z,SLAB)
 block17(x,y-.021,(depth+z)*.5,w+.08,.047,depth-z+.044,ZINC)
 var out=depth-.083
 for s in BOTH:
  var u=x+s*(w*.5-.087)
  for h in [.137,rise-.11,rise]:
   shaft(Vector3(u,y+h,z),Vector3(u,y+h,out),.019,IRON)
  for j in 7:
   var dep=lerpf(z,out,j/6.)
   shaft(Vector3(u,y,dep),Vector3(u,y+rise,dep),.015,IRON)
 for h in [.108,.188,rise-.103,rise]:
  shaft(Vector3(x-w*.5+.058,y+h,out),Vector3(x+w*.5-.058,y+h,out),.021,IRON)
 var n=8 if ornament else ceili(w/.14)
 for j in n+1:
  var u=x+(w-.185)*(j/float(n)-.5)
  shaft(Vector3(u,y,out),Vector3(u,y+rise,out),.015,IRON)
  if ornament and j<n:
   for row in 2:
    var center=Vector3(u+(w-.185)*.0625,y+.394+row*.379,out)
    for k in 13:
     var a=TAU*k/13.
     var b=TAU*(k+1)/13.
     shaft(center+Vector3(.144*cos(a),.171*sin(a),0.),center+Vector3(.144*cos(b),.171*sin(b),0.),.0115,IRON)
 if not ornament:return
 for s in BOTH:
  var u=x+s*(w*.5-.237)
  for j in 8:
   var dep=depth*(.869-.68*sqrt(j/7.))
   block17(u,y-.263-j*.122,(z+dep)*.5,.251,.133,dep-z,MOULD)
  block17(u,y-1.163,z+.051,.235,.391,.287,COURSE)
  for k in [-1,0,1]:block17(u+k*.077,y-1.386,z+.142,.052,.187,.063,IVORY17)
  flower(u,y-.289,depth*.87+.033,.101)
  for k in BOTH:relief(u+.062*k,y-1.024,z+.201,.039,.434,IVORY17)
 relief(x,y-.659,z+.111,w-.774,.687,MOULD)
 flower(x,y-.824,z+.173,.173)
 for j in 27:
  var t=(j-13)/13.
  relief(x+t*.083,y-.782-.249*t*t,z+.113,.084,.173,MOULD)

func flowers():
 for j in 3:
  var x=19.48+j*.824
  block17(x,6.178,1.11,.623,.191,.19,Color("874431"))
  for k in 9:
   var u=x+(k-4)*.068
   var h=6.446+.062*sin(k*2.+j)
   shaft(Vector3(u,6.234,1.143),Vector3(u,h,1.275),.047,Color("444e25"))
   shaft(Vector3(u,h,1.243),Vector3(u,h+.025,1.316),.065,Color("a82f42") if k%4 else Color("de5163"))

func aerial():
 shaft(Vector3(21.291,6.383,1.082),Vector3(21.817,7.166,1.183),.035,ZINC,2)
 shaft(Vector3(21.838,7.194,1.193),Vector3(21.864,7.217,1.242),.386,Color("4b505b"))
 shaft(Vector3(21.838,7.194,1.193),Vector3(21.742,7.173,1.449),.026,SLATE,2)

func spout(x,z,c):
 var foot=WALK.floor_sample(d,pt(x,0.,z+.176))-y0
 var run=maxf(z,.034)
 shaft(Vector3(x,foot+.153,z),Vector3(x,5.051,z),.067,c,2)
 shaft(Vector3(x,5.051,z),Vector3(x,5.371,run+.161),.067,c,2)
 shaft(Vector3(x,5.371,run+.161),Vector3(x,5.715,run),.067,c,2)
 shaft(Vector3(x,5.715,run),Vector3(x,14.591,run),.067,c,2)
 shaft(Vector3(x,foot+.162,z),Vector3(x,foot+.081,z+.228),.078,c,2)
 shaft(Vector3(x,14.591,run),Vector3(x,14.974,.398),.069,c,2)
 for j in 7:
  var offset=z if j<3 else run
  shaft(Vector3(x,.48+j*2.236,offset),Vector3(x,.53+j*2.236,offset),.081,ZINC,2)
  shaft(Vector3(x,.49+j*2.236,offset),Vector3(x,.49+j*2.236,-.295),.031,ZINC,2)


func west():
 wall(0.,span,-.036,[[1.90,1.3,0],[5.,1.3,0],[8.3,1.3,0],[12.98,1.32,2],[16.19,1.31,2],[19.25,1.3,0],[22.62,2.14,3]])
 balcony(14.595,5.67,-.036,4.83,1.54,false)
 for h in [5.82,10.05]:
  relief(22.62,h,.091,.403,.397,COURSE)
  flower(22.62,h,.13,.159)
 spout(11.13,.061,ZINC)
 spout(.21,.054,ZINC)
 shaft(Vector3(0.,14.988,.398),Vector3(span,14.988,.398),.09,ZINC)
 var pipe=Color("c39332")
 shaft(Vector3(20.633,.052,.213),Vector3(20.633,3.892,.213),.04,pipe,2)
 shaft(Vector3(20.633,3.892,.213),Vector3(20.633,3.892,-.116),.04,pipe,2)
 slab17(20.633,1.229,.321,.461,.567,.252,pipe)
 for x in [1.9,5.,8.3,12.98,16.19,19.25,22.62]:
  relief(x,14.113,-.012,.648,.371,COURSE)
  relief(x,14.113,.016,.541,.272,SLATE)

func roofs():
 shaft(Vector3(0.,14.997,.39),Vector3(span,14.997,.39),.087,ZINC)
 shaft(Vector3(7.16,19.10,-7.19),Vector3(7.29,19.16,-24.91),.101,RECESS)
 shaft(Vector3(7.16,19.10,-7.19),Vector3(22.97,19.034,-7.13),.115,RECESS)
 shaft(Vector3(.091,15.083,0.),Vector3(7.16,19.1,-7.19),.084,RECESS)
 # ALS tips in the local street frame (s, t), heights in metres PL.
 for row in [[5.62,7.05,1.84,.79,222.18],[12.20,6.99,2.84,.79,222.25],[9.15,10.42,.98,2.96,221.34],
             [5.52,13.93,2.56,.87,222.16],[5.39,21.92,2.61,.90,221.97],[2.39,21.81,1.12,.88,219.54],
             [7.17,11.605,.76,2.47,222.38],[4.31,17.43,.71,.35,220.52],[6.955,17.97,.41,.44,221.86],
             [22.57,3.21,.43,.98,221.78],[22.64,5.025,.46,1.95,221.84],[22.78,8.49,.55,2.5,222.21],
             [23.14,15.7,.42,1.31,220.75],[23.33,19.93,.60,2.31,220.82]]:
  var x=row[0]
  var t=row[1]
  var w=row[2]
  var b=row[3]
  # Set every shaft within the east sawtooth instead of exposing the
  # bottom on the blind wall. Keep the larger flashing above the tiles.
  x=minf(x,span+.049*(t-.5*b)-.5*w-.07)
  var h=row[4]-202.37
  var cap=OXBLOOD if t in [8.49,6.99,10.42] else (Color("a15c41") if t==5.025 else COURSE)
  block17(x,(h+14.)*.5,-t,w,h-14.,b,Color("be907a"))
  block17(x,h-.087,-t,w+.108,.137,b+.108,cap)
  var n=maxi(1,roundi(maxf(w,b)/.36))
  for j in n:
   var off=((j+.5)/n-.5)
   block17(x+(off*w if w>b else 0.),h-.013,-t+(off*b if b>w else 0.),.207,.026,.214,IRON)

func balustrade(x,z,u,v,y):
 var a=Vector3(x,y,z)
 var b=Vector3(u,y,v)
 var n=ceili(a.distance_to(b)/.148)
 for h in [.14,.871,.991]:shaft(a+Vector3.UP*h,b+Vector3.UP*h,.025,IRON)
 for j in n+1:
  var p=a.lerp(b,j/float(n))
  shaft(p,p+Vector3.UP,.014,IRON)

func court():
 # Low deck, exterior galleries and separate flight behind the west wing.
 for h in [5.65,9.82]:
  block17(7.84,h-.083,-19.96,1.392,.166,3.32,SLAB)
  balustrade(8.47,-18.3,8.47,-21.62,h)
  for t in [18.3,21.62]:balustrade(7.2,-t,8.47,-t,h)
 block17(13.612,9.667,-14.85,7.704,.185,1.07,SLAB)
 block17(16.85,9.648,-18.204,1.116,.18,6.052,SLAB)
 balustrade(9.76,-14.48,9.76,-15.34,9.76)
 balustrade(9.76,-15.34,16.35,-15.34,9.76)
 balustrade(16.35,-15.34,16.35,-21.22,9.74)
 balustrade(16.35,-21.22,17.37,-21.22,9.74)
 for s in [9.76,12.33,14.89,17.1]:
  block17(s,9.367,-14.772,.163,.479,.891,STONE)
 for t in [18.409,21.032]:
  for s in [7.529,17.08]:block17(s,9.39,-t,.887,.414,.183,STONE)
 # 2017 returns show a break between the two first-floor runs.
 block17(11.335,5.562,-14.87,3.21,.176,1.02,SLAB)
 balustrade(9.73,-15.33,12.94,-15.33,5.65)
 for x in [9.73,12.94]:balustrade(x,-14.45,x,-15.33,5.65)
 block17(16.925,5.62,-19.015,1.11,.18,4.61,SLAB)
 for h in [5.65,9.74]:
  for t in [18.75,21.08]:
   for s in [7.699,16.91]:block17(s,h-.249,-t,1.116,.229,.173,COURSE)
 for s in [9.97,12.731]:block17(s,5.363,-14.722,.174,.322,1.045,COURSE)
 balustrade(16.411,-16.71,16.411,-21.32,5.71)
 for t in [16.71,21.32]:balustrade(16.411,-t,17.92 if t<17. else 17.35,-t,5.71)
 # The last return at 16.59 is 77 cm from the wall. Continue to the
 # masonry to close the drop, keeping the flight free to the west.
 for end in [[17.367,-21.96],[8.429,-23.47]]:
  balustrade(8.68,-21.96,end[0],end[1],1.029)
  var a=pt(8.68,y0+1.52,-21.96)
  var b=pt(end[0],y0+1.52,end[1])
  d.barrier((a+b)*.5,Vector3(a.distance_to(b),1.02,.067)).rotation.y=atan2(a.z-b.z,b.x-a.x)
 for s in [7.419,8.439]:
  for t in [21.81,23.552]:block17(s,2.478-.225*(s-7.89),-t,.064,2.944-.45*(s-7.89),.064,IRON)
 box(7.89,y0+3.965,-22.74,1.321,.09,1.88,ZINC,-.423)
 for j in 10:
  var h=1.018-j*.147
  var z=-23.532-.251*j
  block17(7.806,h-.707,z,1.109,1.414,.252,STONE)
  block17(7.806,h-.026,z-.099,1.113,.052,.059,COURSE)
  d.barrier(pt(7.806,y0+h-.707,z),Vector3(1.109,1.414,.251)).rotation.y=yaw
 # Turn to face the courtyard. The stair flights have staggered lights.
 var aa=pt(17.44,0.,-14.46)
 var bb=pt(7.16,0.,-14.48)
 var cc=pt(7.28,0.,-23.41)
 var ee=pt(17.28,0.,-17.32)
 var ff=pt(17.37,0.,-23.01)
 plane(aa.x,aa.z,bb.x,bb.z)
 for h in [3.37,7.123,11.382]:
  for s in [8.23,11.35,13.46]:
   var passage=h>6. and s==11.35
   var y=h if not passage else (6.882 if h<10. else 10.989)
   glass_frame(17.44-s,y0+y,.052,1.128,2.372 if passage else 2.094,SASH,.372)
 for h in [2.41,5.35,8.429,12.98]:glass_frame(1.563,y0+h,.056,.991,1.631,WHITE,.291)
 for p in [[bb,cc,5.32,2.05],[ff,ee,3.767,1.34]]:
  plane(p[0].x,p[0].z,p[1].x,p[1].z)
  for h in [3.104,6.936,11.065]:
   glass_frame(p[2],y0+h,.059,1.046,2.333,SASH,.412)
   glass_frame(p[3],y0+h+.213,.059,1.097,1.823,WHITE,.246)
  shaft(Vector3(.31,1.13,.1),Vector3(.31,14.927,.1),.072,ZINC,2)

