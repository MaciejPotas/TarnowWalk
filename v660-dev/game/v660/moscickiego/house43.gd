extends "res://v660/moscickiego/flats.gd"

# DF13, the long axis runs north. No street entrance on the south gable.
const KEY="DF13"
const BASE=-14.246
const W=65.32
const DEPTH=13.08
const AXES=[[1.4,3.7,6.7,9.5,11.9],[14.5,16.8,19.5,22.4,24.8],[27.4,29.9,32.7,35.4,37.9],[40.4,42.8,45.55,48.5,50.9],[53.3,55.8,58.6,61.4,63.8]]
const STUCCO=Color("dfd9c7")
const STRIPE=Color("c8c2ae")
const FOOT=Color("96918b")
const BLUE=Color("274472")

static func v(s,t,h):
 return [-893.17-.073336*s-.997307*t,43.6-.997307*s+.073336*t,BASE+h]

func side(s,t,u,r):
 var a=v(s,t,0.)
 var b=v(u,r,0.)
 plane(a[0],a[1],b[0],b[1])

func street():
 side(0.,-.109,W,-.109)
 var edge=0.
 for j in 5:
  var row=AXES[j]
  var x=row[2]
  var limit=13.01*(j+1) if j<4 else W
  var y=[.118,.064,.053,.064,.066][j]
  door_finish=BLUE
  var gate="Gate"+str(j)
  var height=15.288-.00107*x
  var panels=[[x,1.811,y,1.982,gate]]
  for n in 4:panels.append([x,1.421,4.02+2.797*n,.976])
  vertical(x-1.446,x+1.446,y,height,panels,PLASTER)
  for sign0 in BOTH:
   part(x+sign0*1.781,(height-1.524)*.5,-.202,.67,height+1.524,.404,SAND)
   part(x+sign0*1.17725,(y-1.524)*.5,-.206,.5375,y+1.524,.412,STRIPE)
  fill(x-.9085,x+.9085,-1.524,y-.222,STRIPE)
  part(x,y-.111,-.093,1.817,.222,.516,TIN)
  solid(x,y-.111,-.093,1.817,.222,.516,"Sill"+str(j))
  var canopy=[3.06,2.9,2.92,2.92,2.9][j]
  var fall=[.784,.679,.716,.693,.683][j]
  var reach=.086+fall/[.8,.65,.8,.7,.75][j]
  hood(x,canopy,fall,reach,[1.34,1.378,1.351,1.402,1.38][j],Color("263b62"))
  for interval in [[edge,x-.906],[x+.906,limit]]:
   var width=interval[1]-interval[0]
   solid(interval[0]+width*.5,6.9,-.185,width,16.71,.364,"Pier"+str(interval[0]))
  for k in [0,1,3,4]:
   var u=row[k]
   var a=[edge,(row[0]+row[1])*.5,0.,x+2.116,(row[3]+row[4])*.5][k]
   var b=[(row[0]+row[1])*.5,x-2.116,0.,(row[3]+row[4])*.5,limit][k]
   var w=1.194 if k in [0,4] else 1.312
   var holes=[]
   for n in 5:holes.append([u,w,2.01+n*2.801,1.34])
   course(a,b,-1.522,.761,[[u,.878,.219,.381]],FOOT,.018)
   if k<2:
    vertical(a,b,.761,3.892,[holes[0]],SAND)
    vertical(a,b,3.892,14.611,holes.slice(1),STUCCO)
    fill(a,b,14.611,height,SAND)
   else:
    vertical(a,b,.761,12.129,holes.slice(0,4),SAND)
    vertical(a,b,12.129,height,[holes[4]],STUCCO)
  var lamp=row[1]-.51
  rod(lamp,3.619,.038,lamp,3.857,.647,.034,TIN)
  part(lamp,3.617,.024,.185,.183,.081,IRON)
  part(lamp,3.894,.683,.341,.074,.472,TIN)
  part(lamp,3.849,.683,.261,.052,.412,FRAME)
  for k in 6:part(edge+.08,.559+k*2.67,.059,.142,.062,.197,TIN)
  rod(edge+.08,.277,.079,edge+.08,height,.079,.062,BLUE)
  edge=limit
 m.box(pt(W*.5,BASE+15.282,.029),Vector3(W+.161,.117,.349),TIN,GEO.MATTE,0.,rot*Basis(Vector3.BACK,-.00107))

func rear():
 side(W,DEPTH,0.,DEPTH)
 var bays=[[.38,3.36,4.67,5.5,6.77,8.71,9.77,12.79],
  [13.23,16.24,17.30,18.37,19.70,21.61,22.69,25.69],
  [26.38,29.42,30.49,31.49,32.80,34.78,35.85,38.80],
  [39.31,42.30,43.47,44.44,45.72,47.64,48.75,51.62],
  [52.20,55.21,56.33,57.23,58.62,60.45,61.72,64.62]]
 var prev=0.
 fill(0.,W,-1.62,1.136,FOOT,.035)
 solid(W*.5,6.88,-.175,W,17.615,.386,"Garden")
 for i in 5:
  var row=bays[4-i]
  var a=W-row[7]
  var b=W-row[6]
  var c=W-row[1]
  var e=W-row[0]
  var limit=14.912
  fill(prev,a,1.136,limit,SAND)
  var join=W-row[4]+.466
  for j in 5:
   var y=1.136+2.797*j
   var top=y+2.797 if j<4 else limit
   course(b,join,y,top,pair_lights(W-row[5],W-row[4],y),SAND)
   course(join,c,y,top,[[W-(row[2]+row[3])*.5,row[3]-row[2],y+.84,1.443]],STUCCO)
   rail(W-row[4]-.867,W-row[4]+.049,y,1.01,.229,0)
   if (i+j)%3==1:
    var x=W-row[4]-.391
    for side0 in BOTH:rod(x+.32*side0,y+.976,.216,x+.32*side0,y+1.021,.705,.013,TIN)
    for k in 4:rod(x-.322,y+.983+k*.011,.337+k*.122,x+.322,y+.983+k*.011,.337+k*.122,.011,TIN)
  for interval in [[a,b],[c,e]]:
   var w=interval[1]-interval[0]
   var mid=interval[0]+w*.5
   for j in 5:
    var y=1.136+2.797*j
    var top=y+2.797 if j<4 else limit
    course(interval[0],interval[1],y,top,pair_lights(mid-1.11,mid+1.11,y,interval[0]==a),PLASTER,-.853)
    part(mid,y-.089,-.422,w,.179,.911,CREAM)
    rail(interval[0]+.057,interval[1]-.057,y,.993,-.016,0)
   for dir in BOTH:part(mid+dir*(w*.5-.043),8.024,-.422,.089,13.787,.863,PLASTER)
   part(mid,limit-.064,-.422,w,.135,.911,CREAM)
  prev=e
 fill(prev,W,1.136,14.912,SAND)
 fill(0.,W,14.912,16.047,STUCCO)
 m.box(pt(W*.5,BASE+16.102,.031),Vector3(W+.16,.208,.346),TIN,GEO.MATTE,0.,rot*Basis(Vector3.BACK,.00107))

func ends():
 for south in [true,false]:
  if south:side(-.141,DEPTH-.037,-.141,-.085)
  else:side(W+.017,-.085,W+.017,DEPTH-.037)
  var y=15.32 if south else 15.25
  fill(0.,span,-1.632,.786,FOOT,.017)
  fill(0.,span,.786,2.43,Color("773434"))
  fill(0.,span,2.43,4.88,SAND)
  fill(0.,span,4.88,5.67,FRAME)
  fill(0.,span,5.67,y-.03,SAND)
  var twist=rot*Basis(Vector3(0.,0.,1.),-.06165 if south else .06165)
  m.box(pt(span*.5,BASE+y-.055,-.208),Vector3(span,.957,.404),SAND,GEO.MATTE,0.,twist)
  m.box(pt(span*.5,BASE+y+.409,-.034),Vector3(span+.23,.118,.292),TIN,GEO.MATTE,0.,twist)
  solid(span*.5,7.,-.213,span,17.,.426,"South" if south else "North")
  if south:
   kana_label("UL.MOŚCICKIEGO 43",span-1.677,BASE+5.312,.025,.00459,IRON)

func roof():
 side(0.,0.,W,0.)
 faces.append(["Roof",[v(-.18,-.204,15.317),v(W+.128,-.204,15.247),v(W+.128,DEPTH+.186,16.078),v(-.18,DEPTH+.186,16.15)]])
 for offsets in [[[.36,2.57],[10.64,12.96],[13.108,15.44],[23.65,26.043],[26.17,28.69],[36.82,39.12],[39.24,41.53],[49.6,51.984],[52.074,54.41],[62.61,64.86]],[[3.67,5.44],[7.82,9.4],[16.52,18.27],[20.68,22.32],[29.99,31.68],[33.82,35.52],[42.72,44.48],[46.06,48.39],[55.62,57.4],[58.88,61.35]]]:
  for pair in offsets:
   var u=(pair[0]+pair[1])*.5
   var w=pair[1]-pair[0]
   var z=-4.981 if offsets[0][0]<1. else -6.122
   var y=16.952-.00107*u
   part(u,y-.83,z,w,1.44,.814,STUCCO)
   part(u,y-.074,z,w+.096,.148,.942,TIN)
   for e in BOTH:
    for i in 5:part(u+(i-2)*w*.19,y-.327,z+e*.404,.18,.193,.054,IRON)
   if int(u)%3==1:
    rod(u,y,z,u,18.118,z,.111,TIN)
    part(u,18.136,z,.342,.074,.336,IRON)

func record(scene):
 d=scene
 key=KEY
 m.group="MOS_DF13"
 floor_y=BASE
 d.entrance_points[key]=[]
 facilities()
 approach()
 street()
 rear()
 ends()
 roof()
 faces.append(["Wall",[v(.41,.069,0.),v(.41,12.96,0.),v(.41,12.96,15.863),v(.41,.069,15.18)]])
 var node=GEO._add(d,m.group,m.bake()[m.group],0.)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 for j in node.mesh.get_surface_count():
  if node.mesh.surface_get_material(j)==GEO._material(GEO.PAINT):
   var finish=preload("res://v660/moscickiego/house17.gd").plaster17(scene,Color.WHITE)
   finish.set_shader_parameter("grade",BASE)
   node.set_surface_override_material(j,finish)
 print("TW_MOS DF13 ",count," ",d.entrance_points[key].size())
 return [BASE,faces]

func approach():
 side(0.,0.,W,0.)
 for post in [3.1,40.25]:
  var y=WALK.floor_sample(d,pt(post,0.,4.416))-BASE
  rod(post,y-.18,4.416,post,6.158,4.416,.073,Color("968f80"))
  solid(post,y+2.982,4.416,.163,6.539,.163,"Post"+str(post))
  rod(post,6.05,4.416,post,6.24,4.643,.049,TIN)
  part(post,6.232,4.667,.425,.106,.687,TIN)
  part(post,6.164,4.667,.357,.066,.633,FRAME)
 for i in 5:
  var left=AXES[i][2]+1.229
  var right=AXES[i+1][2]-1.243 if i<4 else 64.561
  low_hedge(left,right,i)
 low_hedge(.411,5.427,5)
 for i in 5:
  var s=[5.67,18.57,31.64,44.44,57.51][i]
  var z=[2.47,2.71,2.5,2.5,2.86][i]
  var h=WALK.floor_sample(d,pt(s,0.,z))-BASE
  for e in BOTH:
   part(s,h+.22,z+e*.681,.436,.524,.071,TIN)
   part(s-.182,h+.623,z+e*.681,.059,.608,.059,TIN)
  for k in 4:part(s-.168+k*.109,h+.447,z,.104,.065,1.778,OAK)
  for k in 3:part(s-.167,h+.589+k*.128,z,.057,.103,1.785,OAK)
  solid(s,h+.438,z,.468,.882,1.781,"Bench"+str(i))
 for tree in [Vector2(-4.,1.25),Vector2(-1.7,3.8)]:
  var h=WALK.floor_sample(d,pt(tree.x,0.,tree.y))-BASE
  for e in BOTH:
   rod(tree.x+e*.327,h-.14,tree.y,tree.x+e*.327,h+1.949,tree.y,.037,OAK)
  part(tree.x,h+1.88,tree.y+.036,.754,.101,.078,OAK)
  part(tree.x,h+1.773,tree.y,.222,.036,.189,IRON)
 # Green chain-link court behind the parking row. The distant sides remain open to refinement.
 var green=Color("2b5851")
 for n in 14:
  var x=27.793+2.617*n
  rod(x,-.364,9.698,x,3.231,9.698,.049,green)
 for j in 17:rod(27.793,.017+j*.197,9.698,61.815,.017+j*.197,9.698,.009,green)
 for j in 171:rod(27.793+j*.199,-.209,9.698,27.793+j*.199,3.192,9.698,.008,green)
 solid(44.812,1.399,9.698,34.041,3.69,.097,"CourtFence")
 for e in BOTH:
  var end=44.809+e*16.938
  var x=end-e*1.789
  rod(end,-.44,16.911,end,3.347,16.911,.091,CAP)
  rod(end,2.105,16.911,x,3.126,16.911,.069,CAP)
  rod(end,3.343,16.911,x,3.343,16.911,.061,CAP)
  part(x,3.144,16.911,.082,1.193,1.812,FRAME)
  for k in BOTH:
   part(x-e*.048,3.096+k*.212,16.911,.022,.042,.629,CAP)
   part(x-e*.048,3.096,16.911+k*.293,.022,.432,.042,CAP)
  for k in 18:
   var a=TAU*k/18.
   var b=TAU*(k+1)/18.
   rod(x-e*.321+.226*cos(a),2.877,16.911+.226*sin(a),x-e*.321+.226*cos(b),2.877,16.911+.226*sin(b),.018,CAP)
  part(x-e*.095,2.877,16.911,.172,.051,.172,CAP)
  solid(end,1.49,16.911,.192,3.944,.192,"Hoop"+str(e))

func low_hedge(a,b,k):
 var n=ceili((b-a)/.33)
 var h=.446+.081*cos(k*1.41)
 var g=WALK.floor_sample(d,pt((a+b)*.5,0.,4.674))-BASE
 for j in n:
  var x=a+(j+.5)*(b-a)/n
  var base=WALK.floor_sample(d,pt(x,0.,4.674))-BASE
  for i in 12:
   var theta=i*2.399+j
   var c=Color("354619").lightened(.043+.041*cos(theta))
   var pos=pt(x+.126*cos(theta),BASE+base+h*(.218+i*.052),4.674+.178*sin(theta))
   m.box(pos,Vector3(.228,.216,.247),c,GEO.MATTE,0.,rot*Basis(Vector3.UP,theta)*Basis(Vector3.RIGHT,theta*.54))
 solid((a+b)*.5,g+h*.44,4.674,b-a,h,.493,"Hedge"+str(k))

func facilities():
 side(0.,0.,W,0.)
 var x=-6.6
 var z=11.
 var h=WALK.floor_sample(d,pt(x,0.,z))-BASE
 rod(x,h-.196,z,x,h+2.748,z,.038,TIN)
 solid(x,h+1.317,z,.109,2.911,.109,"NoStopping")
 rod(x-.048,h+2.548,z,x-.082,h+2.548,z,.336,FRAME)
 rod(x-.083,h+2.548,z,x-.092,h+2.548,z,.319,Color("ae2532"))
 rod(x-.093,h+2.548,z,x-.098,h+2.548,z,.257,BLUE)
 for e in BOTH:rod(x-.103,h+2.358,z+e*.19,x-.103,h+2.738,z-e*.19,.027,Color("ae2532"))
 for j in 2:
  var y=h+2.058-j*.337
  part(x-.069,y,z,.049,.294,.532,FRAME)
  for n in 3:part(x-.096,y+.068-n*.064,z,.007,.021,.362-.059*n,IRON)
 plane(-881.37,44.33,-874.2,43.74)
 var bins=[[0.,.9,"353335"],[2.05,.9,"c7932a"],[3.942,.75,"307147"],[5.791,.75,"2d5477"],[7.194,.55,"664337"]]
 for i in bins.size():
  var b=bins[i]
  var g=WALK.floor_sample(d,pt(b[0],0.,0.))-BASE
  var top=[1.52,1.51,1.54,1.64,1.72][i]
  var tone=Color(b[2])
  rod(b[0],g-.096,0.,b[0],top-.211,0.,b[1]*.952,tone)
  rod(b[0],top-.233,0.,b[0],top-.142,0.,b[1],TIN)
  rod(b[0],top-.142,0.,b[0],top-.058,0.,b[1]*.928,tone)
  rod(b[0],top-.058,0.,b[0],top,0.,b[1]*.69,tone)
  part(b[0],top-.476,b[1]*.945,.424,.183,.034,IRON)
  solid(b[0],(top+g)*.5,0.,1.776*b[1],top-g,1.754*b[1],"Bin"+str(i))
