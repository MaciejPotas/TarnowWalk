extends "res://v660/moscickiego/fronts.gd"

const BASE=-13.306 # H201.54
const GOLD=Color("da9f48")
const CREAM=Color("ebe6df")
const FILL=Color("d9cdc1")
const TRIM=Color("f7f2e9")
const UMBER=Color("42281e")
const IRON=Color("413a39")
const INK=Color("26212a")
var panes23=0
var gutter_ends={}

# Collision follows the measured wall and returns to the recessed leaves.
const ENTRIES={
 10:[1.94,.8,.73,.48,"Main"],0:[8.52,.845,1.24,.92,"West"],
 2:[5.96,.622,.71,1.076,"Wing"],3:[1.096,.616,.92,.697,"Court"]}

static func collision(out,i,a,b,low,high):
 if i==7:return
 var u=a.direction_to(b)
 var n=u.cross(Vector3.UP)
 var end=a.distance_to(b)
 var walls=[[0.,end,low,high,0.,0.]]
 if i in ENTRIES:
  var e=ENTRIES[i]
  var x=e[0]
  var r=e[1]
  var z=-e[2]
  walls=[[0.,x-r,low,high,0.,0.],[x+r,end,low,high,0.,0.],
         [x-r,x+r,BASE+4.2,high,0.,0.],[x-r,x-r,low,BASE+4.2,0.,z],
         [x+r,x+r,low,BASE+4.2,z,0.]]
 for w in walls:
  var left=a+u*w[0]+n*w[4]
  var right=a+u*w[1]+n*w[5]
  left.y=w[2]
  right.y=w[2]
  var lift=Vector3.UP*(w[3]-w[2])
  out.append_array(PackedVector3Array([left,right,right+lift,left,right+lift,left+lift]))

static func profile(space,i,origin,direction):
 var e=ENTRIES[i]
 var n=direction.cross(Vector3.UP)
 var count=0
 for h in [1.29,2.117,3.012]:
  for s in [-1.12,-.91,0.,.91,1.12]:
   var p=origin+direction*(e[0]+s*e[1])
   p.y=BASE+h
   var leaf=absf(s)<1.
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+n*.261,p-n*1.41))
   if not hit or str(hit.collider.name)!=("DA10_"+e[4] if leaf else "Lot_DA10") or hit.position.distance_to(p-n*(e[2] if leaf else 0.))>.008:
    print("TW_MOS DA10 mismatch ",i," ",p," ",hit)
    return false
   count+=1
 print("TW_MOS DA10 profile ",i," ",count)
 return count==15

func build(scene,row):
 d=scene
 key="DA10"
 d.entrance_points[key]=[]
 m.group="MOS_DA10"
 var ring=row[1]
 # Local coordinates on each return follow the actual, slightly skewed footprint.
 for i in [12,10,8,0,1,2,3,4,5,6]:
  var a=ring[i]
  var b=ring[i-1]
  plane(a[0],a[1],b[0],b[1])
  match i:
   12:
    elevation([1.9,4.02,7.73,10.08],i)
    salon()
   10:
    elevation([1.94],i)
    portal(i)
   8:elevation([1.83,4.33,7.87,10.06],i)
   0:
    elevation([4.45,8.52,12.25,15.55,19.5,22.],i)
    portal(i)
   1:elevation([3.4,6.3],i)
   2:
    elevation([3.56,5.96,9.78],i)
    portal(i)
    landing()
   3:
    elevation([1.096],i)
    portal(i)
   6:
    elevation([2.53,4.97,8.26,10.83],i)
    balcony()
   _:elevation([],i)
 plane(-516.34,68.33,-485.19,61.86)
 for pair in [[0,12],[12,10],[10,8]]:
  m.tube(gutter_ends[pair[0]][1],gutter_ends[pair[1]][0],.092,UMBER,GEO.MATTE,12)
 roof23()
 var mesh=m.bake()[m.group]
 var node=GEO._add(d,m.group,mesh,0.)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 for j in mesh.get_surface_count():
  if mesh.surface_get_material(j)==GEO._material(GEO.PAINT):
   var finish=preload("res://v660/moscickiego/house17.gd").plaster17(scene,Color.WHITE)
   finish.set_shader_parameter("grade",BASE)
   node.set_surface_override_material(j,finish)
 print("TW_MOS DA10 ",panes23," ",d.entrance_points[key].size())

func part(x,y,z,w,h,b,c):
 m.box(pt(x,y+BASE,z),Vector3(w,h,b),c,GEO.PAINT if c in [FILL,GOLD,CREAM] else GEO.MATTE,0.,rot)

func barrier(x,y,z,w,h,b,id):
 var body=d.barrier(pt(x,y+BASE,z),Vector3(w,h,b))
 body.rotation.y=yaw
 body.name="DA10_"+id

func wall(a,b,low,top,tone):
 if b-a>.001 and top-low>.001:part((a+b)*.5,(low+top)*.5,-.177,b-a,top-low,.354,tone)

func elevation(xs,i):
 var street=i in [8,10,12]
 var main=street or i==0
 var edge=0.
 var paint=GOLD if main else Color("debc85")
 for x in xs:
  var door=i in ENTRIES and x==ENTRIES[i][0]
  var w=ENTRIES[i][1]*2. if door else (1.533 if street else 1.295)
  if i==8 and x==4.33:w=2.026
  var l=x-w*.5
  var r=x+w*.5
  wall(edge,l,-.93,1.34,FILL)
  wall(edge,l,1.34,5.156,CREAM)
  if door:
   wall(l,r,4.2,5.156,CREAM)
  else:
   var y=1.575 if i==0 and x>11. else 1.966
   if street:
    wall(l,x-.39,-.93,1.34,FILL)
    wall(x+.39,r,-.93,1.34,FILL)
    wall(x-.39,x+.39,-.93,.386,FILL)
    wall(x-.39,x+.39,.822,1.34,FILL)
    part(x,.603,-.114,.79,.448,.053,INK)
    for k in 5:part(x+(k-2)*.14,.603,-.048,.024,.434,.028,IRON)
   else:wall(l,r,-.93,1.34,FILL)
   wall(l,r,1.34,y,CREAM)
   window23(x,y,w,2.088,TRIM)
   wall(l,r,y+2.088,5.156,CREAM)
   part(x,y-.145,.073,w+.199,.054,.21,FILL)
  var topw=minf(w,1.32) if door else w
  var sill=5.162 if (i==6 and x==8.26) or (i==2 and door) else 6.079
  var left=x-topw*.5
  wall(edge,left,5.156,10.163,paint)
  wall(left,left+topw,5.156,sill,paint)
  window23(x,sill,topw,8.385-sill,UMBER if i==12 and x<5. else TRIM)
  wall(left,left+topw,8.385,10.163,paint)
  wall(left+topw,r,5.156,10.163,paint)
  edge=r
 wall(edge,span,-.93,1.34,FILL)
 wall(edge,span,1.34,5.156,CREAM)
 wall(edge,span,5.156,10.163,paint)
 for row in [[5.019,.096,.134,STONE],[5.104,.094,.211,IVORY],[5.181,.065,.247,TRIM],
             [9.814,.11,.158,WHITE],[10.106,.198,.366,IVORY]]:
  part(span*.5,row[0],.053,span+.036,row[1],row[2],row[3])
 if main:
  part(span*.5,5.91,.013,span,.079,.18,IVORY)
  var count=maxi(1,roundi(span/.552))
  for j in count:
   var x=(j+.5)*span/count
   part(x,9.956,.115,.162,.232,.321,TRIM)
   if j%5==1:part(x+.244,9.934,.012,.194,.113,.044,IRON)
  if i!=10:
   for row in [[1.292,.144,.158],[1.405,.056,.205]]:
    if i==0:
     for e in [[0.,7.675],[9.365,span]]:part((e[0]+e[1])*.5,row[0],.047,e[1]-e[0],row[1],row[2],IVORY)
    else:part(span*.5,row[0],.047,span,row[1],row[2],IVORY)
  gutter_ends[i]=[pt(0.,BASE+10.949,.239),pt(span,BASE+10.949,.239)]
  tube(Vector3(0.,BASE+10.949,.239),Vector3(span,BASE+10.949,.239),.092,UMBER)
  for j in ceili(span/.94):part((j+.5)*span/ceili(span/.94),10.883,.114,.051,.082,.336,IRON)
  for level in [5.533,8.678,9.239]:
   part(span*.5,level,.014,span,.022,.035,Color("be8542"))
 if i in [12,0,6,2]:
  var x=6.37 if i==12 else span-.416
  var bottom=WALK.floor_sample(d,pt(x,0.,.31))+.218
  var lip=10.949
  if i==6 or i==2:
   lip=10.214 if i==6 else 10.501
   var start_h=10.343 if i==6 else 10.504
   tube(Vector3(0.,BASE+start_h,.224),Vector3(span,BASE+lip,.224),.09,UMBER)
   for j in ceili(span/.96):
    var f=(j+.5)/ceili(span/.96)
    part(f*span,lerpf(start_h,lip,f)-.071,.114,.054,.084,.307,IRON)
  tube(Vector3(x,bottom,.224),Vector3(x,BASE+lip,.224),.069,UMBER)
  tube(Vector3(x,bottom,.224),Vector3(x,bottom-.139,.412),.079,UMBER)
  for y in [1.73,4.56,6.93,9.31]:part(x,y,.131,.171,.037,.274,IRON)

func window23(x,y,w,h,tone):
 panes23+=1
 var mid=y+h*.5
 part(x,mid,-.273,w+.028,h+.057,.078,SLATE)
 glazing(x,mid+BASE,-.19,w-.019,h-.019,panes23%9==0)
 for s in BOTH:
  part(x+s*(w*.5-.041),mid,-.129,.09,h,.129,tone)
  part(x,mid+s*(h*.5-.045),-.115,w,.098,.113,tone)
  part(x+s*(w*.5+.047),mid,.001,.097,h+.162,.117,WHITE)
 part(x,mid,-.123,.087,h,.135,tone)
 part(x,y+h-.592,-.109,w,.098,.133,tone)
 part(x,y+h+.038,.013,w+.24,.084,.144,WHITE)
 part(x,y-.048,-.025,w+.253,.104,.499,TRIM)

func portal(i):
 var e=ENTRIES[i]
 var x=e[0]
 var r=e[1]
 var z=-e[2]
 var y=e[3]
 var top=4.2
 var mid=(y+top)*.5
 for s in BOTH:part(x+s*(r+.048),mid,z*.5,.098,top-y,-z,CREAM)
 part(x,4.23,z*.5,r*2.,.087,-z,IVORY)
 part(x,mid,z-.053,r*2.,top-y,.106,UMBER)
 barrier(x,mid,z-.053,r*2.,top-y,.106,e[4])
 d.entrance_points[key].append([pt(x,mid+BASE,z),normal,axis,top-y])
 var door_top=3.21 if i==10 else 3.17
 part(x,(top+door_top)*.5,z+.013,r*2.,top-door_top,.041,INK)
 for s in BOTH:
  var u=x+s*r*.5
  for j in 3:
   var h=(door_top-y)/3.
   var v=y+h*(j+.5)
   part(u,v,z+.029,r-.139,h-.093,.085,WOOD)
   part(u,v,z+.077,r-.221,h-.186,.021,UMBER)
   part(u,v,z+.097,r-.288,h-.245,.041,Color("57382a"))
   if j==1 and i==10:
    for k in 8:
     var a=k*PI/4.
     box(u+.092*cos(a),v+BASE+.092*sin(a),z+.142,.153,.045,.043,WOOD,a)
    tube(Vector3(u,BASE+v,z+.122),Vector3(u,BASE+v,z+.179),.043,UMBER)
   if j==2 and i!=10:
    glazing(u,v+BASE,z+.153,r-.161,h-.127)
    part(u,v,z+.198,.047,h-.124,.038,IRON)
   if j==2 and i==10:
    for side in BOTH:box(u+side*.095,v+BASE,z+.131,.048,.327,.055,UMBER,side*.774)
  tube(Vector3(x+s*.092,BASE+y+1.,z+.159),Vector3(x+s*.092,BASE+y+1.236,z+.159),.023,BRASS)
 part(x,door_top,z+.044,r*2.,.106,.102,WOOD)
 if i==0:
  part(x,3.682,z+.048,.09,1.02,.049,WOOD)
  part(x,3.738,z+.051,2.*r,.091,.058,WOOD)
 if i==3:
  for j in 5:part(x,3.312+j*.19,z+.073,2.*r,.055,.059,IRON)
 if i==10:
  for s in BOTH:
   var u=x+s*1.262
   part(u,2.351,.104,.583,3.682,.336,Color("d9c9b9"))
   for side in BOTH:part(u+side*.248,2.686,.288,.062,3.219,.071,TRIM)
   part(u,4.244,.113,.586,.187,.412,FILL)
   for ledge in [[.476,.891,.861,.51],[.949,.097,.933,.607],[1.048,.084,.783,.434],
                 [4.354,.163,.684,.446],[4.485,.112,.837,.513],[4.581,.084,.931,.581]]:
    part(u,ledge[0],.133,ledge[2],ledge[1],ledge[3],TRIM)
   part(x+s*.87,1.934,.049,.156,2.707,.178,WHITE)
  var surface23=m.layer(GEO.MATTE)
  for j in 48:
   var theta=PI*(j+.5)/48.
   for a in [[.837,.087,.063],[.958,.082,.154]]:
    box(x+a[0]*cos(theta),BASE+3.285+a[0]*sin(theta),a[2],a[1],.071,.163,TRIM if a[0]>.9 else FILL,theta)
   var angle=PI*j/48.
   var next=PI*(j+1)/48.
   var a=pt(x+.8*cos(angle),BASE+3.285+.8*sin(angle),.018)
   var b=pt(x+.8*cos(next),BASE+3.285+.8*sin(next),.018)
   surface23.quad(a,b,b+Vector3.UP*(BASE+4.22-b.y),a+Vector3.UP*(BASE+4.22-a.y),normal,CREAM)
   surface23.quad(a,b,b-normal*.733,a-normal*.733,-axis*cos(theta)-Vector3.UP*sin(theta),FILL)
  for s in BOTH:part(x+s*.881,3.284,.095,.254,.101,.243,IVORY)
  part(x,4.784,.159,3.78,.175,.589,WHITE)
  kana_label("23",x+1.258,BASE+2.4,.285,.0031,SLATE)
 var extent=.176 if i==3 else .36 if i==10 else .04
 if i==2:extent=.05
 var ground=WALK.floor_sample(d,pt(x,0.,extent+.18))-BASE
 var steps=1 if i==2 else maxi(1,ceili((y-ground)/.163))
 var depth=(extent-z)/steps
 for j in steps:
  var h=lerpf(ground,y,(j+1.)/steps)
  tread(x,h,extent-(j+.5)*depth,r*2.-.011,depth,e[4]+"Step"+str(j))
 print("TW_MOS DA10 sill ",e[4]," ",ground," ",y," ",steps)

func tread(x,y,z,w,b,id):
 part(x,y-.509,z,w-.009,.914,b-.004,STONE)
 part(x,y-.026,z,w,.052,b+.006,IVORY)
 barrier(x,y-.483,z,w,.966,b,id)

func fence(x,y,z,w,b):
 for k in ceili(w/.131)+1:
  var u=x-w*.5+w*k/ceili(w/.131)
  part(u,y+.451,z,.026,.909,.024,IRON)
 for v in [.085,.915]:
  part(x,y+v,z,w,.047,.049,IRON)
  for s in BOTH:part(x+s*w*.5,y+v,z-b*.5,.044,.038,b,IRON)
 for s in BOTH:
  for j in int(b/.13):part(x+s*w*.5,y+.451,z-(j+1)*.13,.027,.917,.028,IRON)

func landing():
 tread(6.492,1.047,.614,3.564,1.228,"Landing")
 var foot=WALK.floor_sample(d,pt(9.659,0.,.6))-BASE
 var count=maxi(1,ceili((1.047-foot)/.163)-1)
 for j in count:
  tread(8.274+.271*(j+.5),lerpf(1.047,foot,(j+1.)/(count+1.)),.614,.271,1.228,"Stair"+str(j))
 for j in 28:part(4.731+j*.13,1.498,1.213,.025,.901,.027,IRON)
 part(6.492,1.94,1.213,3.564,.046,.054,IRON)
 barrier(6.492,1.498,1.213,3.564,.901,.054,"Rail")
 part(6.61,5.044,.676,3.8,.192,1.386,FILL)
 fence(6.61,5.14,1.332,3.709,1.332)

func balcony():
 part(9.29,5.056,.582,4.98,.162,1.217,IVORY)
 fence(9.29,5.14,1.149,4.884,1.149)

func salon():
 part(8.778,4.58,.162,3.87,.634,.161,INK)
 kana_label("SALON FRYZUR",8.181,BASE+4.577,.257,.0047,TRIM)
 var fashion=sign_text("fashion",10.01,BASE+4.553,.264)
 fashion.pixel_size=.00564
 var skew=fashion.basis
 skew.y+=skew.x*.21
 fashion.basis=skew
 for row in [[2.981,3.121,4.119,2.391],[8.909,3.107,.583,2.117]]:
  part(row[0],row[1],.14,row[2],row[3],.121,INK)
  if row[2]<1.:
   for j in 19:
    var t=j*.317
    box(row[0]+sin(t)*.077,BASE+3.41-j*.061,.234,.328-.091*cos(t),.082,.041,Color("b46558").darkened(j*.028),cos(t)*.2)
   continue
  for j in 12:
   var h=row[3]-.189
   var u=row[0]+row[2]*(j-5.5)/13.
   part(u,row[1],.205,row[2]*.075,h*(.58+.33*cos(j*.63)),.025,[Color("763d65"),Color("ba8281"),Color("625584"),Color("49496a")][j%4])
 part(2.981,3.353,.231,3.992,.374,.043,INK)
 for j in 9:part(1.263+.43*j,3.353,.264,.307,.041,.018,IVORY)

func roof23():
 for a in [[4.92,6.51,.91,.58,215.71],[6.27,6.53,1.03,.95,215.72],[12.12,6.52,.76,.8,215.74],
           [22.27,6.42,2.1,.9,215.82],[24.5,6.44,1.39,.93,215.82],[5.455,23.982,2.31,.827,215.24],
           [5.125,14.2,1.29,2.16,215.31],[8.09,15.935,2.1,.69,214.59],[12.08,10.505,.68,.81,215.04],
           [15.55,10.18,.94,1.72,215.16]]:
  var y=a[4]-201.54
  part(a[0],y-1.433,-a[1],a[2]-.083,2.679,a[3]-.097,FILL)
  part(a[0],y-.06,-a[1],a[2],.121,a[3],STONE)
  for j in int(maxf(a[2],a[3])/.407):
   var u=a[0] if a[2]<a[3] else a[0]-a[2]*.5+.224+j*.407
   var v=a[1] if a[2]>=a[3] else a[1]-a[3]*.5+.224+j*.407
   part(u,y+.015,-v,.21,.036,.191,IRON)
