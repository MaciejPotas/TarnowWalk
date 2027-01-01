extends "res://v660/moscickiego/fronts.gd"

# Common datum and roof fits from references/dom36.md and dom40.md.
const BASE=-13.606
const TIN=Color("645954")
const RUST=Color("a04435")
const TRIM=Color("392f2c")
const GOLD=Color("ffcc55")
const RED=Color("ae1922")
var cafe
const COOL=Color("e4e6df")

static func low(s,t):
 return 2.628+.0012*s+.1337*t

static func prepare(id,p):
 for face in p:
  if face[0]=="Roof" and face[1][0][2]<4.:
   face[0]="Skip"
   continue
  for a in face[1]:
   var s=-.999706*(a[0]+624.)-.024252*(a[1]-94.21)
   var t=-.024252*(a[0]+624.)+.999706*(a[1]-94.21)
   if a[2]==0.:a[2]=-.81
   elif id=="DA70":a[2]-=.024
   elif a[2]<4.:a[2]=low(s,t)+.132*minf(0.,s)-.122*maxf(0.,s-20.07)
   else:a[2]=4.604-.0001*s+.1125*t

func part(x,y,z,w,h,b,c):
 box(x,y+BASE,z,w,h,b,c)

func rod(x,y,z,u,h,t,r,c):
 tube(Vector3(x,BASE+y,z),Vector3(u,BASE+h,t),r,c)

func label(text,x,y,z,k,c):
 kana_label(text,x,y+BASE,z,k,c)

func pipe(x,h,z=.113):
 rod(x,-.06,z,x,h,z,.064,TIN)
 for y in [.29,1.64,h-.18]:
  part(x,y,z*.5,.047,.034,z,TIN)
  rod(x,y,z,x,y+.04,z,.077,SLATE)

func opening(x,w,y,h,door=false,yellow=false):
 var cy=y+h*.5
 var trim=TRIM if door or yellow else COOL
 part(x,cy,.021,w+.12,h+.08,.047,SLATE)
 if yellow:part(x,cy,.055,w,h,.032,Color("d9a333"))
 elif door:
  if not cafe:
   cafe=d.panes[0].duplicate()
   cafe.set_shader_parameter("shopfront",true)
   cafe.set_shader_parameter("counter",key=="DEBD")
  d.box(pt(x,BASE+cy,.063),Vector3(w,h,.048),cafe,yaw)
 else:glazing(x,BASE+cy,.063,w,h)
 for j in BOTH:
  part(x+j*w*.5,cy,.094,.084,h+.064,.082,trim)
  part(x,cy+j*h*.5,.094,w,.081,.082,trim)
 if door:
  for j in BOTH:
   part(x+j*w*.22,cy,.102,.069,h,.091,trim)
   if key!="DEBD":continue
   part(x+j*w*.36,y+.33,.103,.425,.384,.021,RED)
   for i in 3:part(x+j*w*.36,y+.26+i*.064,.117,.29-i*.044,.015,.007,WHITE)
  part(x,y+.614,.104,w,.048,.077,trim)
  rod(x+.34,y+.81,.187,x+.34,y+1.29,.187,.024,BRASS)
  for yy in [.83,1.27]:rod(x+.34,y+yy,.108,x+.34,y+yy,.187,.019,BRASS)
  part(x,y-.117,.135,w+.08,.234,.29,STONE)
  var step=d.barrier(pt(x,BASE+y-.117,.135),Vector3(w+.08,.234,.29))
  step.rotation.y=yaw
  var leaf=d.barrier(pt(x,BASE+cy,.061),Vector3(w,h,.122))
  leaf.rotation.y=yaw
  leaf.name=key+"_Shop"+str(d.entrance_points[key].size())
  d.entrance_points[key].append([pt(x,BASE+cy,.122),normal,axis,h])
 else:
  part(x,cy,.101,w,.056,.067,trim)
  var n=4 if yellow else 2
  for i in range(1,n):part(x+w*(float(i)/n-.5),cy,.105,.052,h,.067,trim)
  part(x,y-.072,.104,w+.172,.078,.304,TIN)

func advert():
 opening(2.91,2.73,.71,1.41,false,true)
 part(2.91,2.406,.09,3.01,.453,.137,Color("a6346e"))
 for j in 17:
  part(1.63+j*.158,2.41,.165,.075,.106+.065*sin(j*4.),.01,COOL)
 part(1.823,3.654,.084,3.23,1.582,.174,TIN)
 part(1.823,3.654,.177,3.16,1.51,.031,Color("f6f1dc"))
 label("AUTO BRECH",1.82,4.089,.202,.0059,TRIM)
 for j in 4:
  part(1.866,3.804-j*.183,.201,2.45-.29*j,.058,.013,TIN if j!=2 else RED)
 pipe(.129,5.51)

func menu(x,y,k):
 part(x,y,.07,1.376*k,1.701*k,.157,RED)
 label("Menu",x+.076,y+.679*k,.176,.0032*k,GOLD)
 rod(x-.48*k,y+.661*k,.146,x-.48*k,y+.661*k,.172,.12*k,GOLD)
 for j in 6:
  for i in BOTH:
   var u=x+i*.324*k
   var h=y+(.481-.179*j)*k
   part(u,h,.164,.576*k,.105*k,.023,OXBLOOD)
   part(u,h+.024*k,.181,.434*k,.021*k,.013,WHITE)
   part(u,h-.029*k,.183,.279*k,.019*k,.013,GOLD)
   rod(u+.219*k,h,.171,u+.219*k,h,.194,.058*k,BRASS)
 part(x,y-.723*k,.157,1.354*k,.246*k,.026,Color("24797c"))
 for i in BOTH:part(x+i*.31*k,y-.718*k,.181,.433*k,.019*k,.012,WHITE)

func shop():
 for x in [7.62,11.63]:opening(x-3.71,2.495,.066,2.19,true)
 pipe(.108,2.486)
 pipe(5.916,2.458)
 rod(5.916,2.458,.113,5.916,2.389,1.08,.063,TIN)
 menu(1.822,1.411,1.)
 for x in [1.73,5.56]:part(x,2.917,1.014,.042,.746,.055,SLATE)
 part(3.64,2.922,1.032,4.76,.876,.214,TRIM)
 part(3.64,2.922,1.147,4.723,.835,.051,RED)
 rod(1.747,2.918,1.166,1.747,2.918,1.185,.345,GOLD)
 rod(1.747,2.918,1.183,1.747,2.918,1.193,.29,OXBLOOD)
 for j in 7:part(1.747,2.772+j*.049,1.208,.103+.027*j,.038,.029,GOLD)
 rod(1.747,2.686,1.209,1.747,3.163,1.209,.017,GOLD)
 label("Mustafa Kebab",4.013,2.957,1.189,.00752,GOLD)

func triangle(a,b):
 var l=pt(a,BASE+3.082,.054)
 var r=pt(b,BASE+3.082,.054)
 var u=pt(b,BASE+4.396,.054)
 var glass=m.layer(1)
 for sign0 in BOTH:glass.quad(l,r,u,u,normal*sign0,Color("415361"))
 for edge in [[l,r],[r,u],[u,l]]:m.tube(edge[0],edge[1],.049,COOL,1,7)
 rod(b,3.083,.076,lerpf(b,a,.55),3.083,.076,.028,SLATE)

func sheet(s,t,h,w,b,slope,c):
 var basis=rot*Basis(Vector3.BACK,atan(slope))
 m.box(pt(s,BASE+h,-t),Vector3(w*sqrt(1.+slope*slope),.09,b),c,1,0.,basis)
 for k in int(b/.269):
  var z=-t-b*.5+.14+k*.269
  rod(s-w*.5,h+.05-slope*w*.5,z,s+w*.5,h+.05+slope*w*.5,z,.019,c.lightened(.18))

func wing():
 sheet(3.831,17.477,4.929,4.14,7.982,-.34595,Color("bbb6aa"))
 part(1.889,5.206,-17.476,.217,.761,8.01,COOL)
 part(3.84,4.379,-13.213,4.04,.132,.779,STONE)
 for j in 21:
  var s=1.881+j*.192
  var h=4.929-.34595*(s-3.831)
  part(s,(h+4.325)*.5,-13.57,.196,h-4.325,.162,COOL)
 cap(-.2,16.08,5.75,.93,.49)
 rod(-4.52,5.701,-12.68,-4.79,5.76,-21.61,.083,RUST)
 sheet(11.821,15.77,2.241,3.756,10.99,-.13333,Color("c9c4ba"))
 for t in [10.43,15.79,21.08]:
  part(13.547,1.101,-t,.088,1.87,.088,TIN)
  var post=d.barrier(pt(13.547,BASE+1.101,-t),Vector3(.108,1.87,.108))
  post.rotation.y=yaw
 # Low outer edge protected by a continuous rail.
 for h in [.649,1.196]:
  rod(13.547,h,-10.43,13.547,h,-21.08,.042,TIN)
  for t in [10.43,21.08]:rod(13.547,h,-t,11.629,h,-t,.042,TIN)
 for t in [10.43,21.08]:
  part(11.629,1.23,-t,.083,2.021,.083,TIN)
  d.barrier(pt(12.59,BASE+.797,-t),Vector3(1.99,1.21,.112)).rotation.y=yaw
 d.barrier(pt(13.547,BASE+.797,-15.75),Vector3(.112,1.21,10.68)).rotation.y=yaw
 # Close the inner edge before the falling roof reaches standing height.
 for h in [.649,1.196]:
  rod(11.629,h,-10.43,11.629,h,-21.08,.042,TIN)
 part(11.629,1.23,-15.79,.083,2.021,.083,TIN)
 d.barrier(pt(11.629,BASE+.797,-15.75),Vector3(.104,1.21,10.68)).rotation.y=yaw
 var body=d.barrier(pt(11.821,BASE+2.241,-15.77),Vector3(3.79,.09,10.99))
 body.basis=rot*Basis(Vector3.BACK,-.13255)

func cap(x,t,y,w,b):
 part(x,y-1.11,-t,w,2.19,b,IVORY)
 part(x,y-.16,-t,w+.017,.136,b+.015,TRIM)
 part(x,y-.05,-t,w+.125,.103,b+.125,TIN)

func awning():
 # Hip cuts terminate at the chamfers. Cover the existing pitch to the fold.
 var canopy=d.barrier(pt(10.035,BASE+2.493,.57),Vector3(20.07,.108,1.15))
 canopy.basis=rot*Basis(Vector3.RIGHT,.13291)
 var corners=[[0.,-1.14],[20.07,-1.14],[23.36,2.29],[22.53,2.59],[20.07,2.62],[0.,2.62],[-2.441,2.43],[-3.04,1.882]]
 var edge=[]
 for a in corners:
  var s=a[0]
  var t=a[1]
  var h=low(s,t)+.028
  if s<0.:h+=.132*s
  if s>20.07:h-=.122*(s-20.07)
  edge.append(pt(s,BASE+h,-t))
 for quad in [[0,1,4,5],[1,2,3,4],[5,6,7,0]]:
  var a=edge[quad[0]]
  var b=edge[quad[1]]
  var c=edge[quad[2]]
  var e=edge[quad[3]]
  var down=Vector3.DOWN*.108
  m.layer(1).quad(a,b,c,e,Vector3.UP,RUST)
  m.layer(1).quad(e+down,c+down,b+down,a+down,Vector3.DOWN,Color("665149"))
 for j in [0,1,2,6,7]:
  var a=edge[j]
  var b=edge[(j+1)%8]
  m.tube(a+Vector3.DOWN*.098,b+Vector3.DOWN*.098,.078,TIN,1,10)
  m.tube(a,b,.055,RUST,1,10)
 for j in 54:
  var s=j*.378
  rod(s,low(s,-1.14)+.04,1.14,s,low(s,2.6)+.04,-2.6,.017,Color("bd6250"))
 for s in [17.02,18.42,19.26,20.72,21.85]:
  rod(s,4.912,-2.572,s,5.556,-8.332,.042,Color("baada1"))
 cap(8.71,.66,5.446,.633,1.112)
 part(8.71,3.782,-.66,.633,1.97,1.112,IVORY)
 part(8.71,4.893,-.092,.604,.441,.051,RED)
 label("24h",8.71,4.893,-.052,.0048,WHITE)
 cap(11.21,7.42,7.134,.506,.629)
 cap(3.383,4.29,6.422,.235,.259)

func build(scene,row):
 d=scene
 key=row[0]
 m.group="MOS_"+key
 var ring=row[1]
 d.entrance_points[key]=[]
 for i in {"DEBC":[1,2,3,4,5],"DEBD":[1,4],"DEBE":[1,2,3,0],"DA70":[3,4,5,10,11,0]}[key]:
  var a=ring[i]
  var b=ring[i-1]
  plane(a[0],a[1],b[0],b[1])
  part(span*.5,-.043,.006,span,.912,.029,TIN if key=="DA70" else WOOD)
  if key=="DEBC":
   if i==1:opening(1.886,2.86,.664,1.479,false,true)
   if i==3:opening(span*.5,1.353,.097,2.178,true)
   if i==5:advert()
  if key=="DEBD" and i==1:shop()
  if key=="DEBE":
   if i==1:
    opening(1.911,.971,.858,1.332)
    part(1.066,.483,.737,1.234,1.202,1.023,Color("5d6758"))
    part(1.066,1.09,.737,1.296,.114,1.087,SLATE)
    rod(.459,1.089,.737,1.673,1.089,.737,.184,TIN)
    d.barrier(pt(1.066,BASE+.56,.737),Vector3(1.274,1.214,1.09)).rotation.y=yaw
    pipe(.35,2.741)
   if i==2:
    part(span*.5,1.39,.031,span,2.166,.058,OXBLOOD)
    opening(span*.5,1.652,.614,1.59)
   if i==3:
    # The museum photograph places the menu across the cadastral seam.
    menu(.397,1.522,.878)
    opening(3.21,1.541,.064,2.17,true)
    part(1.816,1.43,.029,1.19,2.314,.078,OXBLOOD)
    part(-.663,.644,.079,.584,.592,.161,BRASS)
    rod(-.951,-.02,.108,-.951,.48,.108,.023,BRASS)
    for j in BOTH:
     part(-1.317+j*.17,.231,.316,.028,.518,.027,TIN)
     part(-1.317+j*.17,.42,.625,.028,.894,.027,TIN)
    part(-1.317,.49,.466,.406,.051,.391,RED)
    d.barrier(pt(-1.317,BASE+.414,.466),Vector3(.405,.854,.394)).rotation.y=yaw
    part(-1.317,.843,.624,.413,.139,.043,RED)
   if i==0:pipe(1.06,5.46)
  if key=="DA70":
   if i==3:triangle(1.271,-.577)
   if i==4:
    triangle(.051,1.688)
    part(1.63,1.861,.083,3.163,1.51,.097,Color("eee3cf"))
    for j in 5:part(1.65,2.34-j*.224,.142,2.616-.18*j,.081,.013,RED if j==0 else TIN)
   if i==5:
    # The sign projects from the blind wall in all four surveys.
    part(3.381,2.489,.083,5.34,2.543,.178,TIN)
    part(3.381,2.489,.178,5.244,2.462,.025,IVORY)
    part(3.381,1.602,.199,5.241,.611,.021,Color("824538"))
    for j in 4:part(2.917,3.311-.33*j,.202,3.679-.54*j,.092,.017,TRIM)
   if i==10:
    for y in [1.1,3.31]:opening(1.97,1.162,y,1.361)
   if i==11:
    for x in [.446,3.036,6.004]:opening(x,1.118,3.332,1.268)
 plane(-624.,94.21,-633.99706,93.96748)
 if key=="DA70":wing()
 if key=="DEBD":
  awning()
  opening(13.948,1.043,.58,1.672)
 if key=="DEBE":
  plane(-639.94,96.314,-646.6,96.23)
  opening(3.487,1.372,3.446,.879)
  for x in [-.716,.347]:
   part(x,3.376,.363,.896,.612,.816,COOL)
   for j in BOTH:
    part(x+j*.327,3.047,.315,.054,.096,.906,TIN)
    part(x+j*.327,3.283,-.072,.062,.546,.199,TIN)
   rod(x-.088,3.376,.774,x-.088,3.376,.798,.236,TIN)
   for j in range(-4,5):part(x-.088,3.376+j*.046,.812,.402,.014,.021,COOL)
  for x in [1.023,1.201]:
   rod(x,2.973,.087,x,3.982,.087,.067,TRIM)
   part(x,3.648,.031,.067,.039,.159,TIN)
  for s in [.671,1.049,2.547,2.882]:
   rod(s,5.234,-4.432,s,5.643,-4.432,.104,RUST)
   rod(s,5.619,-4.432,s,5.686,-4.432,.155,RUST)
  for y in [3.26,4.633]:part(6.513,y,.053,.066,.044,.193,TIN)
  rod(6.513,2.974,.145,6.513,2.671,.193,.066,RUST)
  rod(6.513,4.87,.145,6.513,4.91,.039,.066,RUST)
  rod(6.513,2.974,.145,6.513,4.87,.145,.066,RUST)
 var node=GEO._add(d,m.group,m.bake()[m.group],0.)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 print("TW_MOS ",key," ",d.entrance_points[key].size())
