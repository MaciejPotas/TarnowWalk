extends "res://v660/moscickiego/fronts.gd"

# Local height H200.80. ALS and photo show a flat end wall and a separate cabinet.
const KEY="DC0E"
const BASE=-14.046
const W=39.44
const DEPTH=13.01
const PLASTER=Color("f0e2c6")
const SAND=Color("df9c7d")
const PLINTH=Color("976455")
const FRAME=Color("f7f5e9")
const CREAM=Color("fff1e0")
const RECESS=Color("eac574")
const TIN=Color("585354")
const IRON=Color("402d32")
const OAK=Color("492c27")
const CAP=Color("743233")
const SECTIONS=[[.51,3.58,4.66,6.65,7.94,9.01,9.99,12.94],[13.44,16.59,17.50,19.41,20.82,21.91,22.81,25.68],[26.39,29.40,30.42,32.28,33.70,34.73,35.72,38.84]]
const STAIRS=[6.72,19.67,32.56]
var faces=[]
var count=0

static func v(s,t,h):
 return [-866.54+.997609*s-.069116*t,69.23-.069116*s-.997609*t,BASE+h]

func side(s,t,u,r):
 var a=v(s,t,0.)
 var b=v(u,r,0.)
 plane(a[0],a[1],b[0],b[1])

func part(x,y,z,w,h,b,c):
 m.box(pt(x,BASE+y,z),Vector3(w,h,b),c,GEO.PAINT if c in [PLASTER,SAND,PLINTH,CREAM,RECESS] else GEO.MATTE,0.,rot)

func rod(x,y,z,u,h,t,r,c):
 tube(Vector3(x,BASE+y,z),Vector3(u,BASE+h,t),r,c)

func solid(x,y,z,w,h,b,id):
 var body=d.barrier(pt(x,BASE+y,z),Vector3(w,h,b))
 body.rotation.y=yaw
 body.name=KEY+"_"+id

func fill(a,b,low,high,c,z=0.):
 if b<=a or high<=low:return
 part((a+b)*.5,(low+high)*.5,z-.207,b-a,high-low,.414,c)

func light(x,y,w,h,style="",z=-.196):
 count+=1
 var cy=y+h*.5
 var entry=style.begins_with("Gate")
 var trim=OAK if entry else FRAME
 part(x,cy,z-.102,w+.03,h+.02,.034,IRON)
 glazing(x,BASE+cy,z-.052,w-.074,h-.064,count%17==3)
 for j in BOTH:
  part(x+j*(w*.5-.037),cy,z,.074,h,.107,trim)
  part(x,cy+j*(h*.5-.037),z,w,.074,.107,trim)
 if entry:
  var post=x+.238
  part(post,cy,z,.097,h,.114,OAK)
  part(x+.562,cy,z+.01,.62,h-.08,.102,OAK)
  part(x+.56,y+1.53,z+.077,.391,.332,.039,FRAME)
  part(x+.56,y+1.07,z+.084,.307,.297,.068,TIN)
  part(x-.324,y+.306,z+.012,1.08,.531,.114,OAK)
  part(x-.324,y+1.691,z+.013,1.08,.069,.113,OAK)
  rod(x+.119,y+.849,z+.121,x+.119,y+1.159,z+.121,.023,TIN)
  for dy in [.849,1.159]:rod(x+.119,y+dy,z+.121,x+.119,y+dy,z+.037,.022,TIN)
  solid(x,cy,z-.014,w,h,.136,style)
  d.entrance_points[key].append([pt(x,BASE+cy,z+.054),normal,axis,h])
  return
 if w>.981:part(x,cy,z,.075,h,.11,FRAME)
 if style=="Door":
  part(x,y+.853,z,w,.088,.114,FRAME)
 else:
  part(x,y-.033,z+.137,w+.068,.064,.362,TIN)
 if style=="Bars":rail(x-w*.5,x+w*.5,y-.053,h+.124,z+.328,0)

func rail(a,b,y,h,z,cover):
 var w=b-a
 var x=(a+b)*.5
 if w<2.1:
  for e in BOTH:
   for q in [.113,h]:part(x+e*w*.5,y+q,z-.131,.032,.031,.286,IRON)
 var n=ceili(w/.132)
 for i in n+1:
  part(a+w*i/n,y+h*.5,z,.019 if i%5 else .034,h,.031,IRON)
 for q in [.113,h-.143,h]:part(x,y+q,z,w+.023,.041,.046,IRON)
 if cover:
  part(x,y+.428,z+.029,w-.061,.656,.033,PLINTH if cover==1 else TIN)

func course(a,b,y,h,list,c,z=0.):
 var prev=a
 for panel in list:
  var x=panel[0]
  var w=panel[1]
  var sill=panel[2]
  var high=sill+panel[3]
  var style=panel[4] if panel.size()>4 else ""
  var left=x-w*.5
  var right=x+w*.5
  fill(prev,left,y,h,c,z)
  fill(left,right,y,sill,c,z)
  fill(left,right,high,h,c,z)
  light(x,sill,w,panel[3],style,z-.196)
  prev=right
 fill(prev,b,y,h,c,z)

func pair_lights(a,b,y,flip=false):
 var join=a+.811 if flip else b-.811
 var l=[(a+join)*.5,join-a,y+.044 if flip else y+.891,2.214 if flip else 1.367,"Door" if flip else ""]
 var r=[(b+join)*.5,b-join,y+.891 if flip else y+.044,1.367 if flip else 2.214,"" if flip else "Door"]
 return [l,r]

func front():
 side(0.,0.,W,0.)
 solid(W*.5,7.313,.049,W,17.75,.309,"South")
 var end=0.
 var i=0
 for sec in SECTIONS:
  var a=sec[1]+.414
  var b=sec[3]+.478
  for j in 5:
   var y=1.213+2.803*j
   var top=y+2.803 if j<4 else 15.184
   var x=(sec[4]+sec[5])*.5
   var bars=(i==0 and j==1) or (i==1 and j==0)
   course(a,b,y,top,pair_lights(sec[2],sec[3],y),SAND,.203)
   course(b,sec[6]-.38,y,top,[[x,sec[5]-sec[4],y+.891,1.367,"Bars" if bars else ""]],PLASTER,.203)
   rail(sec[3]-.886,sec[3]+.051,y,.933,.421,0)
  for k in [0,6]:
   var l=sec[k]
   var r=sec[k+1]
   var width=r-l
   var middle=(l+r)*.5
   for j in 5:
    var y=1.213+2.803*j
    var top=y+2.803 if j<4 else 15.184
    course(l,r,y,top,pair_lights(middle-1.071,middle+1.071,y,k==0),RECESS,-.954)
    part(middle,y-.089,-.374,width,.178,1.168,CREAM)
    rail(l+.038,r-.038,y,top-y-.174 if j==0 and i==2 and k==6 else .941,.146,2 if i==2 and k==6 and j>=3 else (1 if (i+j+k)%4==0 else 0))
   part(middle,15.279,-.374,width,.193,1.168,CREAM)
   for e in BOTH:part(middle+e*(width*.5-.042),8.184,-.38,.087,14.18,1.167,RECESS)
  fill(end,sec[0],1.21,15.19,SAND,.203)
  fill(sec[1],a,1.21,15.19,SAND,.203)
  fill(sec[6]-.38,sec[6],1.21,15.19,SAND,.203)
  end=sec[7]
  i+=1
 for e in [31.745,32.325]:part(e,7.049,.601,.038,.074,.413,TIN)
 part(32.054,7.314,.646,.781,.511,.373,FRAME)
 rod(31.971,7.322,.831,31.971,7.322,.849,.205,TIN)
 for j in 9:
  var h=(j-4)*.042
  var w=sqrt(.042-h*h)
  part(31.971,7.322+h,.859,w*2.,.012,.014,FRAME)
 fill(end,W,1.21,15.19,SAND,.203)
 fill(0.,W,-1.7,.843,PLINTH,.215)
 fill(0.,W,.843,1.213,CREAM,.203)
 fill(0.,W,15.184,16.219,PLASTER,.203)
 part(W*.5,16.209,.083,W+.186,.136,.389,TIN)

func ends():
 for east in [false,true]:
  if east:side(W+.012,-.179,W+.012,DEPTH-.037)
  else:side(-.012,DEPTH-.037,-.012,-.179)
  fill(0.,span,-1.7,.825,PLINTH,.015)
  fill(0.,span,.825,2.38,CREAM)
  fill(0.,span,2.38,4.72,PLASTER)
  fill(0.,span,4.72,5.6,SAND if east else PLASTER)
  fill(0.,span,5.6,15.421,PLASTER)
  if east:
   kana_label("UL. PUŁASKIEGO 30",2.834,BASE+5.23,.019,.0051,IRON)
   rod(8.42,.022,.054,8.42,15.844,.054,.041,TIN)
   part(4.128,.301,.359,1.596,.514,.616,TIN)
   part(4.128,1.127,.359,1.563,1.154,.614,FRAME)
   for e in BOTH:
    part(4.128+e*.387,1.127,.687,.751,1.094,.044,CREAM)
    part(4.128+e*.072,1.15,.717,.038,.157,.038,TIN)
   solid(4.128,.88,.36,1.596,1.657,.69,"Cabinet")
  var sign0=1. if east else -1.
  var center=pt(span*.5,BASE+15.359,-.181)
  var r=rot*Basis(Vector3(0.,0.,1.),-.0601*sign0)
  m.box(center,Vector3(span+.028,.949,.349),PLASTER,GEO.PAINT,0.,r)
  m.box(center+Vector3.UP*.458,Vector3(span+.137,.133,.472),TIN,GEO.MATTE,0.,r)
  solid(span*.5,6.077,-.213,span,15.754,.418,"East" if east else "West")

func hood(x,h):
 var top=[Vector3(x-1.446,BASE+h-.858,1.28),Vector3(x+1.446,BASE+h-.858,1.28),Vector3(x+1.446,BASE+h-.858,-.039),Vector3(x-1.446,BASE+h-.858,-.039)]
 var l=Vector3(x-.141,BASE+h,-.039)
 var r=Vector3(x+.141,BASE+h,-.039)
 var layer=m.layer(1)
 for q in [[top[0],top[1],r,l],[top[1],top[2],r,r],[top[3],top[0],l,l],[top[2],top[3],l,r]]:
  var a=pt(q[0].x,q[0].y,q[0].z)
  var b=pt(q[1].x,q[1].y,q[1].z)
  var c=pt(q[2].x,q[2].y,q[2].z)
  var e=pt(q[3].x,q[3].y,q[3].z)
  var n=(b-a).cross(c-a).normalized()
  layer.quad(a,b,c,e,n,CAP)
  layer.quad(e,c,b,a,-n,CAP)
 for e in BOTH:
  tube(top[0 if e<0 else 1],l if e<0 else r,.036,OAK)
  rod(x+e*1.152,h-1.281,.021,x+e*1.152,h-.852,1.255,.036,OAK)
 part(x,h-.853,1.262,2.929,.046,.078,OAK)
 solid(x,h-.853,1.262,2.929,.046,.078,"Eave"+str(int(x)))

func vertical(a,b,low,high,holes,c):
 var previous=low
 for opening in holes:
  var y=opening[2]
  var top=y+opening[3]
  fill(a,b,previous,y,c)
  course(a,b,y,top,[opening],c)
  previous=top
 fill(a,b,previous,high,c)

func back():
 side(W,DEPTH,0.,DEPTH)
 solid(W*.5,6.872,-.531,W,16.978,.196,"North")
 var panels=[1.53,4.01,9.64,12.01,14.35,16.77,22.55,24.86,27.32,29.63,35.43,37.72]
 var edge=0.
 for j in 3:
  var x=W-STAIRS[2-j]
  var a=x-2.067
  var b=x+2.067
  var limit=W if j==2 else x+6.48
  for seg in [[edge,x-.894],[x+.894,limit]]:solid((seg[0]+seg[1])*.5,6.872,-.112,seg[1]-seg[0],16.978,.225,"Pier"+str(seg[0]))
  var ground=[.082,.099,.113][j]
  var trim=.013
  var y=ground+trim
  var doors=[[x,1.788,y,1.992,"Gate"+str(2-j)]]
  for k in 4:doors.append([x,1.402,3.985+2.804*k,.847])
  vertical(a,b,-1.57,14.978,doors,PLASTER)
  part(x,y-.067,-.051,1.811,.134,.512,TIN)
  solid(x,y-.067,-.051,1.811,.134,.512,"Sill"+str(2-j))
  hood(x,[2.981,2.986,3.042][j])
  for k in 4:
   var u=W-panels[11-j*4-k]
   var left=[edge,x-4.178,b,x+4.18][k]
   var right=[x-4.178,a,x+4.18,limit][k]
   var width=1.047 if k in [0,3] else 1.16
   var holes=[]
   for level in 5:holes.append([u,width,2.105+level*2.801,1.378])
   var shift=3.968
   fill(left,right,-1.57,.832,PLINTH,.021)
   if k<2:
    vertical(left,right,.832,shift,[holes[0]],PLASTER)
    vertical(left,right,shift,14.978,holes.slice(1),SAND)
   else:
    vertical(left,right,.832,12.41,holes.slice(0,4),SAND)
    vertical(left,right,12.41,14.978,[holes[4]],PLASTER)
   for level in 5:
    for e in BOTH:
     part(u+e*(width*.5+.054),2.783+2.801*level,.008,.109,1.595,.022,PLASTER)
     part(u,2.793+2.801*level+e*.744,.01,width,.109,.024,PLASTER)
  edge=limit
  for pipe in [edge] if j>0 else [.076,edge]:rod(pipe-.041,.194,.082,pipe-.041,15.399,.082,.062,OAK)
 fill(0.,W,14.978,15.378,PLASTER,.036)
 part(W*.5,15.391,.044,W+.082,.11,.342,TIN)

func roof():
 side(0.,0.,W,0.)
 faces.append(["Roof",[v(0.,-.203,16.215),v(W,-.203,16.215),v(W,DEPTH,15.427),v(0.,DEPTH,15.427)]])
 for j in 2:
  var z=-6.791-j*1.243
  var fields=[[4.17,6.46],[7.87,9.59],[16.99,19.17],[20.65,22.5],[29.74,32.33],[33.62,35.28]] if j==0 else [[.49,2.91],[11.,13.21],[13.31,15.57],[23.84,26.06],[26.17,28.41],[36.76,38.92]]
  for pair in fields:
   var x=(pair[0]+pair[1])*.5
   var w=pair[1]-pair[0]
   var top=16.927-.102*j
   part(x,top-.697,z,w,1.144,.758,PLASTER)
   part(x,top-.073,z,w+.117,.151,.886,TIN)
   var steps=roundi(w/.395)
   for k in steps:
    var s=pair[0]+(k+.5)*w/steps
    for e in BOTH:part(s,top-.321,z+e*.381,.199,.156,.023,IRON)
   if int(x)%3!=0:
    rod(x,top,z,x,top+.944,z,.101,TIN)
    part(x,top+.947,z,.32,.058,.327,IRON)
 part(7.7,15.719,-9.7,1.59,.316,1.273,FRAME)

func record(scene):
 d=scene
 key=KEY
 m.group="MOS_DC0E"
 d.entrance_points[key]=[]
 landscape()
 furniture()
 front()
 ends()
 back()
 roof()
 faces.append(["Wall",[v(.378,0.,0.),v(.378,DEPTH,0.),v(.378,DEPTH,15.37),v(.378,0.,16.12)]])
 var node=GEO._add(d,m.group,m.bake()[m.group],0.)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 for j in node.mesh.get_surface_count():
  if node.mesh.surface_get_material(j)==GEO._material(GEO.PAINT):
   var finish=preload("res://v660/moscickiego/house17.gd").plaster17(scene,Color.WHITE)
   finish.set_shader_parameter("grade",BASE)
   node.set_surface_override_material(j,finish)
 print("TW_MOS DC0E ",count," ",d.entrance_points[key].size())
 return [BASE,faces]

func landscape():
 for row in [[.08,-2.899,21.14,-4.536,2.095],[33.011,-5.17,38.94,-1.49,1.779],[2.12,14.18,4.59,14.29,1.971],[9.059,14.3,17.316,14.27,1.896],[21.866,14.286,30.212,14.296,1.536],[34.744,14.19,37.14,14.26,1.763]]:
  var a=v(row[0],row[1],0.)
  var b=v(row[2],row[3],0.)
  hedge(a[0],a[1],b[0],b[1],row[4],BASE+.075,KEY+str(row[0]))
 for bench in [[-843.9,44.24,-1.],[-837.96,45.44,1.]]:
  var x=bench[0]
  var z=bench[1]
  var e=bench[2]
  plane(x+.186*e,z-e,x-.186*e,z+e)
  var g=WALK.floor_sample(d,pt(1.,0.,0.))-BASE
  for i in 4:part(1.,g+.387,.166-.111*i,1.937,.066,.099,OAK)
  for j in BOTH:
   part(1.+j*.677,g+.143,0.,.16,.437,.342,TIN)
   part(1.+j*.677,g+.55,-.192,.048,.628,.048,IRON)
  for j in 3:part(1.,g+.537+j*.12,-.151,1.939,.107,.041,PLINTH)
  solid(1.,g+.358,0.,1.941,.799,.457,"Bench"+str(e))
 for j in 84:
  var dir=Vector3.RIGHT.rotated(Vector3.UP,TAU*j/84.)
  var p=Vector3(-841.07,BASE+.104,44.55)+dir*2.087
  m.box(p,Vector3(.128,.234,.148),CREAM,GEO.MATTE,0.,Basis(Vector3.UP,TAU*j/84.))
  for k in 3:
   var tip=p-dir*(.103+.529*k+.22*cos(j*2.4))+Vector3.UP*(.158+.04*sin(j))
   m.box(tip,Vector3(.267,.186,.292),Color("425d24"),GEO.MATTE,0.,Basis(Vector3.UP,float(j)))
   if (j+k)%3==0:
    m.box(tip+Vector3.UP*.096,Vector3(.114,.077,.131),Color("b4463d") if j%2 else Color("daa446"),GEO.MATTE,0.,Basis(Vector3.UP,float(k)))

func furniture():
 # The pedestrian heads face each other, not approaching vehicles.
 for pole in [[-823.61,66.07],[-814.76,65.]]:
  var west=pole[0]< -820.
  var x=pole[0]
  var z=pole[1]
  var sign0=1. if west else -1.
  plane(x+.073*sign0,z+.997*sign0,x-.073*sign0,z-.997*sign0)
  var g=WALK.floor_sample(d,pt(1.,0.,0.))-BASE
  rod(1.,g-.108,0.,1.,g+2.817,0.,.062,TIN)
  solid(1.,g+1.32,0.,.142,2.77,.142,"Post"+str(west))
  part(1.,g+2.466,.163,.327,.664,.234,Color("28292d"))
  for e in BOTH:
   var y=g+2.466+e*.145
   rod(1.,y,.275,1.,y,.31,.113,Color("492f2e") if e>0. else Color("273e3c"))
   part(1.,y+.124,.369,.239,.026,.173,IRON)
  part(1.,g+1.054,.073,.118,.181,.094,Color("d4a539"))
 side(0.,0.,W,0.)
 var g=WALK.floor_sample(d,pt(39.82,0.,4.94))-BASE
 rod(39.82,g-.23,4.94,39.82,11.61,5.05,.094,TIN)
 solid(39.82,5.761,5.016,.218,11.774,.231,"Lamp")
 rod(39.82,11.61,5.05,40.615,11.94,6.12,.069,TIN)
 rod(40.615,11.94,6.12,41.433,12.15,7.094,.069,TIN)
 part(41.433,12.15,7.094,.489,.201,.804,TIN)
 part(41.433,12.048,7.094,.391,.078,.724,FRAME)
