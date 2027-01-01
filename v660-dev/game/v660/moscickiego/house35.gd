extends "res://v660/moscickiego/fronts.gd"

# DF42, measured street front and service annex. Reference image from June 2019.
const KEY="DF42"
const BASE=-13.846
const LILAC=Color("c9c6d0")
const LIGHT=Color("f7f4ec")
const FILL=Color("dbd7dc")
const PLINTH=Color("535058")
const TIN=Color("75767b")
const FRAME=Color("ededef")
const FOOT=Color("cfc0aa")
const PATINA=Color("b1a6a0")
const POSTS=[.33,2.638,4.91,7.157,9.426,11.19]
var faces=[]

static func v(s,t,h):
 return [-797.17+.999968*s-.007943*t,72.7-.007943*s-.999968*t,BASE+h]

func part(x,y,z,w,h,b,c):
 m.box(pt(x,BASE+y,z),Vector3(w,h,b),c,GEO.PAINT if c in [LILAC,PLINTH] else GEO.MATTE,0.,rot)

func rod(x,y,z,u,h,t,r,c):
 tube(Vector3(x,BASE+y,z),Vector3(u,BASE+h,t),r,c)

func solid(x,y,z,w,h,b,id):
 var body=d.barrier(pt(x,BASE+y,z),Vector3(w,h,b))
 body.rotation.y=yaw
 body.name="DF42_"+id

func relief(x,y,w):
 # A shallow arch on a flat lintel. The leaves share the curved crown.
 var r=w*.5
 for i in 28:
  var offset=(i-13.5)*w/28.
  var h=.054+.323*sqrt(maxf(0.,1.-pow(offset/r,2.)))
  part(x+offset,y+h*.5,.039,w/28.+.001,h,.103,LIGHT)
 rod(x,y+.008,.114,x,y+.31,.114,.021,STONE)
 for s in BOTH:
  for i in 3:
   var a=x+s*(.206-i*.052)
   var b=y+.061+i*.084
   rod(x,y+.016+i*.062,.114,a,b,.114,.016,STONE)
   m.box(pt(a,BASE+b+.026,.137),Vector3(.119,.053,.048),LIGHT,1,0.,rot*Basis(Vector3.BACK,s*.57))
  for j in 9:
   var a=-.25+j*.63
   var b=a+.63
   var radius=.094-.006*j
   rod(x+s*(.164+radius*cos(a)),y+.114+radius*sin(a),.128,x+s*(.164+(radius-.006)*cos(b)),y+.114+(radius-.006)*sin(b),.128,.014,FILL)

func carving():
 var x=2.408
 part(x,2.721,.018,.346,1.036,.093,LILAC)
 for h in [2.223,2.862,3.089]:part(x,h,.059,.19,.134,.097,LIGHT)
 for s in BOTH:
  for i in 16:
   var a=i*PI/16.
   var b=(i+1)*PI/16.
   rod(x+s*.184*sin(a),2.484+.251*cos(a),.071,x+s*.184*sin(b),2.484+.251*cos(b),.071,.031,LIGHT)
  for i in 3:
   var h=2.917+i*.113
   rod(x+.035*s,h-.09,.092,x+.217*s,h,.093,.028,LIGHT)
   rod(x+.217*s,h,.093,x+.147*s,h+.082,.104,.026,FILL)
  for i in 4:
   rod(x+s*(.146+i*.033),2.529,.089,x+s*(.079+i*.031),2.26,.096,.014,LIGHT)
  part(x+s*.055,3.019,.164,.065,.022,.037,PATINA)
 part(x,3.001,.115,.181,.207,.081,LIGHT)
 for i in 7:
  var a=i*.449
  rod(x+.097*cos(a),3.037+.103*sin(a),.156,x+.122*cos(a+.19),3.084+.094*sin(a+.19),.159,.029,FILL)
 part(x,2.984,.171,.037,.067,.042,FILL)
 part(x,2.943,.16,.069,.014,.017,PATINA)
 for i in 3:part(x+(i-1)*.059,2.178,.082,.041,.092,.054,LIGHT)

func strip_wall(left,right,low,high,tone):
 if right<=left or high<=low:return
 part((left+right)*.5,(low+high)*.5,-.206,right-left,high-low,.412,tone)

func front():
 plane(-797.17,72.7,-785.84036,72.61)
 var prev=0.
 for spec in [[1.112,1.278],[3.77,1.401],[5.574,1.406],[8.99,1.43]]:
  var x=spec[0]
  var w=spec[1]
  var left=x-w*.5
  var right=x+w*.5
  var door=x<2.
  var low=.452 if door else 2.129
  var z=-.314 if door else -.183
  var h=4.265-low
  var mid=low+h*.5
  strip_wall(prev,left,-.91,1.119,PLINTH)
  strip_wall(prev,left,1.119,6.434,LILAC)
  if not door:
   strip_wall(left,right,-.91,1.119,PLINTH)
   strip_wall(left,right,1.119,low,LILAC)
   part(x,low-.072,.042,w+.345,.119,.306,TIN)
   for s in BOTH:
    part(x+s*.497,low-.178,.024,.143,.179,.172,LIGHT)
    part(x+s*.497,low-.261,.027,.093,.112,.115,FILL)
  strip_wall(left,right,4.265,6.434,LILAC)
  part(x,mid,z-.116,w+.017,h+.019,.071,SLATE)
  glazing(x,mid+BASE,z-.041,w-.12,h-.104,x>8.)
  for s in BOTH:
   part(x+s*(w*.5-.052),mid,z,.104,h,.113,FRAME)
   part(x,mid+s*(h*.5-.049),z,w,.098,.121,FRAME)
   var trim=x+s*(w*.5+.082)
   var bottom=1.177 if door else 2.087
   part(trim,(4.274+bottom)*.5,.043,.157,4.274-bottom,.128,LIGHT)
   for y in [2.529,3.088,4.063]:
    part(trim,y,.081,.169,.103,.151,FILL)
    part(trim,y-.104,.076,.094,.125,.129,LIGHT)
  part(x,3.588,z,w,.099,.149,FRAME)
  if door:
   part(x,2.669,z,w,.127,.144,FRAME)
   part(x,1.551,z,.079,2.294,.129,FRAME)
   part(x,.598,z,w,.268,.147,FRAME)
   part(x+.377,1.646,z+.142,.036,.687,.048,SLATE)
   for y in [1.357,1.948]:part(x+.377,y,z+.092,.052,.043,.111,SLATE)
   solid(x,mid,z,w,h,.121,"Entry")
   d.entrance_points[key].append([pt(x,mid+BASE,z+.0605),normal,axis,h])
   for i in 3:
    var height=.146*(i+1)
    var depth=[.526,.258,-.012][i]
    var center=(depth-.405)*.5
    part(x,height-.104,center,1.302,.208,depth+.405,FOOT)
    part(x,height-.019,depth,1.317,.039,.037,STONE)
    solid(x,height-.104,center,1.302,.208,depth+.405,"Step"+str(i))
  else:
   part(x,2.854,z,.093,1.471,.121,FRAME)
   for s in BOTH:part(x+s*.073,2.826,z+.076,.023,.163,.039,TIN)
  if x<5. or x>8.:
   var width=3.54 if x>3. and x<5. else w+.361
   part(4.672 if width>3. else x,4.36,.063,width,.192,.192,LIGHT)
  relief(x,4.449,w+.058)
  prev=right
 strip_wall(prev,span,-.91,1.119,PLINTH)
 strip_wall(prev,span,1.119,6.434,LILAC)
 for seg in [[.0,.48],[1.75,11.33]]:
  for a in [[1.073,.115,.122,SLATE],[1.164,.109,.134,LIGHT],[1.283,.124,.091,FILL]]:
   part((seg[0]+seg[1])*.5,a[0],.017,seg[1]-seg[0],a[1],a[2],a[3])
 for seg in [[1.908,2.918],[6.441,8.107],[9.872,11.32]]:
  var w=seg[1]-seg[0]
  part(seg[0]+w*.5,3.309,.021,w,.402,.104,FILL)
  for y in [3.101,3.514]:part(seg[0]+w*.5,y,.037,w,.053,.115,LIGHT)
  for i in roundi(w/.27):
   var x=seg[0]+.127+i*.27
   for s in BOTH:
    rod(x-.126,3.32,.08,x,3.32+.113*s,.08,.019,LIGHT)
    rod(x+.126,3.32,.08,x,3.32+.113*s,.08,.019,LIGHT)
   part(x,3.32,.084,.093,.097,.083,LIGHT)
 carving()
 part(2.18,.49,.078,.561,.628,.182,PATINA)
 part(2.18,.49,.183,.515,.571,.049,FRAME)
 part(2.18,.643,.217,.194,.073,.018,Color("f9c525"))
 part(7.26,4.033,.012,.708,.862,.031,FILL)
 part(7.26,3.966,.041,.086,.117,.072,WOOD)
 for i in 14:
  var h=.063+.298*sin(i*PI/14.)+.053*sin(i*3.661)
  part(7.005+i*.062,1.343+h*.5,.006,.062,h,.018,Color("c6ac8b"))
  rod(7.005+i*.062,1.343+h,.009,7.043+i*.062,1.299+h,.01,.031,PATINA)
 for a in [[5.318,.134,.218],[5.429,.088,.153],[6.096,.089,.261]]:
  part(span*.5,a[0],.027,span,a[1],a[2],LIGHT)
 for i in POSTS.size()-1:
  var x=(POSTS[i]+POSTS[i+1])*.5
  var w=POSTS[i+1]-POSTS[i]-.346
  part(x,5.741,.021,w,.298,.091,FILL)
  for y in [5.586,5.902]:part(x,y,.069,w,.039,.049,LIGHT)
  for n in 14:part(x+w*((n+.5)/14.-.5),5.759,.073,.043,.148,.029,LIGHT)
 for x in POSTS:
  part(x,5.855,.086,.091,.796,.148,WOOD)
  part(x,6.113,.33,.109,.118,.681,WOOD)
  rod(x,5.621,.121,x,6.122,.583,.047,WOOD)
  rod(x,6.117,.057,x,5.826,.318,.036,WOOD)
 part(span*.5,6.166,.35,span,.065,.713,WOOD)
 rod(.01,6.134,.771,11.34,6.154,.771,.089,TIN)
 rod(11.34,6.154,.771,11.161,5.832,.139,.068,TIN)
 rod(11.161,5.832,.139,11.161,-.14,.139,.068,TIN)
 for y in [.48,2.315,4.287,5.62]:part(11.161,y,.099,.156,.044,.231,TIN)

func roofs():
 faces.append(["Roof",[v(.032,-.77,6.169),v(11.47,-.77,6.188),v(11.273,6.27,8.498),v(-.479,6.24,8.468)]])
 faces.append(["Roof",[v(-.479,6.24,8.468),v(11.273,6.27,8.498),v(11.013,12.,6.782),v(6.206,12.,6.765),v(6.202,13.89,6.2),v(-.997,13.89,6.174)]])
 rod(-.472,8.481,-6.24,11.279,8.51,-6.27,.086,TIN)
 rod(11.47,6.168,.77,11.273,8.496,-6.27,.074,TIN)
 rod(11.273,8.496,-6.27,11.013,6.764,-12.,.074,TIN)
 rod(11.013,6.734,-12.,6.206,6.723,-12.,.065,TIN)
 rod(6.202,6.144,-13.89,-.997,6.117,-13.89,.072,TIN)
 for a in [[.37,1.3,9.23,.521,.375],[.37,3.1,9.33,.508,.388],[.37,4.85,9.374,.539,.381],[3.183,7.88,9.561,1.281,.926],[6.12,5.975,9.393,.582,.591],[10.544,5.995,9.691,1.014,1.18]]:
  var x=a[0]
  var z=-a[1]
  var h=a[2]
  var depth=2.761 if x<1. else 1.893
  part(x,h-depth*.5,z,a[3],depth,a[4],Color("a78678") if x>1. else PLINTH)
  part(x,h-.065,z,a[3]+.087,.13,a[4]+.072,TIN)
  for i in ceili(a[3]/.53):
   part(x-a[3]*.5+(i+.5)*a[3]/ceili(a[3]/.53),h,z,.228,.033,a[4]*.573,SLATE)
 rod(10.464,9.55,-6.091,10.464,11.34,-6.091,.029,TIN)
 rod(10.464,11.23,-6.64,10.464,11.23,-5.398,.024,SLATE)
 for i in 7:
  var r=.31+i*.041
  rod(10.464-r,11.23,-6.55+i*.17,10.464+r,11.23,-6.55+i*.17,.014,TIN)
 rod(10.464,10.659,-6.09,9.49,8.184,-5.33,.009,SLATE)
 rod(10.464,10.659,-6.09,10.821,8.134,-7.41,.009,SLATE)

 part(9.49,8.171,-5.33,.183,.141,.174,TIN)
 part(10.821,8.154,-7.41,.181,.143,.169,TIN)

func platform():
 # The elevated landing is distinct from the below-grade driveway.
 part(3.473,1.109,-15.576,1.092,.182,5.474,STONE)
 solid(3.473,1.109,-15.576,1.092,.182,5.474,"Landing")
 part(1.22,1.109,-18.919,5.614,.182,1.212,STONE)
 solid(1.22,1.109,-18.919,5.614,.182,1.212,"Deck")
 part(4.45,1.109,-13.684,.862,.182,1.69,STONE)
 solid(4.45,1.109,-13.684,.862,.182,1.69,"Turn")
 for z in [13.62,16.15,18.947]:
  part(3.903,.165,-z,.207,1.874,.199,PLINTH)
  solid(3.903,.165,-z,.207,1.874,.199,"Support"+str(int(z)))
 for i in 9:
  var h=1.2-.162*i
  var z=-14.729-i*.4
  part(4.444,h-.142,z,.887,.284,.4,PATINA)
  part(4.444,h-.023,z-.185,.89,.049,.051,STONE)
  solid(4.444,h-.142,z,.887,.284,.4,"Rear"+str(i))
 for x in [4.085,4.803]:
  rod(x,-.363,-17.953,x,1.058,-14.532,.081,PLINTH)
 for i in 6:
  var t=14.36+.742*i
  rod(3.984,1.178,-t,3.984,2.104,-t,.026,SLATE)
  var h=2.1-.405*(t-14.36)
  rod(4.876,h-1.153,-t,4.876,h,-t,.027,TIN)
 for h in [1.681,2.083]:
  rod(3.984,h,-14.36,3.984,h,-19.458,.038,SLATE)
  rod(3.984,h,-19.458,-1.511,h,-19.458,.038,SLATE)
  rod(4.876,h,-14.36,4.876,h-1.526,-18.12,.034,TIN)
  rod(4.876,h,-14.36,4.876,h,-12.972,.034,TIN)
 for i in 7:rod(3.973-i*.908,1.182,-19.458,3.973-i*.908,2.097,-19.458,.029,SLATE)
 solid(3.988,1.615,-16.906,.089,1.029,5.109,"Rail")
 solid(1.217,1.632,-19.45,5.598,1.025,.089,"RailBack")
 solid(4.876,1.622,-13.72,.071,1.041,1.542,"Return")
 rod(4.876,1.152,-13.107,4.876,2.104,-13.107,.032,TIN)
 for j in 9:
  solid(4.878,1.516-.162*j,-14.729-j*.4,.057,1.213,.402,"Outer"+str(j))
 part(-1.591,.523,-18.013,.16,3.028,9.94,PLINTH)
 solid(-1.591,.523,-18.013,.16,3.028,9.94,"WestReturn")
 for i in 8:
  var y=-.341-i*.034
  part(2.753,y-.35,-19.757-i*.501,.118,.709,.501,PLINTH)
  solid(2.753,y-.35,-19.757-i*.501,.118,.709,.501,"Ramp"+str(i))

func annex():
 var ring=[[-798.26,59.93],[-798.70,54.35],[-794.32,54.11],[-793.98,59.73]]
 var cap=[]
 for a in ring:
  var s=(a[0]+797.17)*.999968-(a[1]-72.7)*.007943
  var t=-(a[0]+797.17)*.007943-(a[1]-72.7)*.999968
  cap.append([a[0],a[1],BASE+4.334-.0063*s-.0145*t])
 faces.append(["Roof",cap])
 for i in ring.size():
  var a=ring[i-1]
  var b=ring[i]
  var c=cap[i-1]
  var e=cap[i]
  faces.append(["Wall",[[a[0],a[1],BASE],[b[0],b[1],BASE],e,c]])
  plane(a[0],a[1],b[0],b[1])
  part(span*.5,4.221,-.068,span,.418,.157,LILAC)
  part(span*.5,4.444,-.065,span+.089,.078,.243,TIN)
  if i!=0:part(span*.5,.018,.029,span,2.611,.076,PLINTH)
  if i==2:
   rod(.152,4.487,.145,.152,-.071,.145,.067,TIN)
   rod(.152,4.479,.145,.152,4.479,-.252,.063,TIN)

func record(scene,raw):
 d=scene
 key=KEY
 m.group="MOS_DF42"
 d.entrance_points[key]=[]
 for i in 8:
  if i==4:continue
  var face=raw[1][i]
  for a in face[1]:
   if absf(a[2]-raw[0])<.001:a[2]=BASE
   else:
    var s=(a[0]+797.17)*.999968-(a[1]-72.7)*.007943
    var t=-(a[0]+797.17)*.007943-(a[1]-72.7)*.999968
    a[2]=BASE+minf(6.421+.0017*s+.3282*t,10.332+.0036*s-.2991*t)-.008
  faces.append(face)
 # Keep the door recess free. Windows use separate blocking panes.
 # The street elevation is built up in bands, including the blind piers.
 front()
 solid(.236,2.724,-.161,.472,7.389,.321,"West")
 solid(6.541,2.724,-.161,9.579,7.389,.321,"East")
 solid(1.112,5.338,-.161,1.279,2.149,.321,"Lintel")
 roofs()
 platform()
 annex()
 var node=GEO._add(d,m.group,m.bake()[m.group],0.)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 for j in node.mesh.get_surface_count():
  if node.mesh.surface_get_material(j)==GEO._material(GEO.PAINT):
   var finish=preload("res://v660/moscickiego/house17.gd").plaster17(scene,Color.WHITE)
   finish.set_shader_parameter("grade",BASE)
   node.set_surface_override_material(j,finish)
 print("TW_MOS DF42 ",faces.size()," ",d.entrance_points[key].size())
 return [BASE,faces]
