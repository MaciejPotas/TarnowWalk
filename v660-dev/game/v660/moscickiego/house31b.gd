extends "res://v660/moscickiego/fronts.gd"

# BDOT c55f2865-f110-11ea-982f-b8ca3aa2e5c2. The thin west return
# screens an open court. Only the east half of the street wing has a roof.
const KEY="osm-1021606367"
const FLOOR=-13.746
const PLAN=[[-764.51,50.86],[-763.82,70.88],[-772.17,70.84],[-772.15,70.61],
 [-768.06,70.66],[-768.27,63.78],[-767.88,63.77],[-767.93,62.17],
 [-771.52,62.28],[-771.86,51.10]]
const STREET=[-764.12,62.051]
const SOUTH=[-767.74,62.11,-5.135]
const NORTH=[-768.17,50.99,-5.166]

static func point(p,h):
 return [p[0],p[1],h]

static func level(p,flat=false):
 var dx=p[0]+767.865
 var dz=p[1]-71.846
 var s=.999375*dx-.035358*dz
 var t=-.035358*dx-.999375*dz
 if flat:return -10.818+.0089*s+.001*t
 return minf(-5.548+.8231*s+.002*t,-4.721-.8201*s-.0034*t)

func record(scene):
 d=scene
 m.group="MOS_31B"
 key=KEY
 d.entrance_points[key]=[]
 var faces=[]
 var a=PLAN[0]
 var b=PLAN[1]
 var c=PLAN[2]
 var e=PLAN[3]
 var f=PLAN[4]
 var g=PLAN[5]
 var h=PLAN[6]
 var j=PLAN[7]
 var k=PLAN[8]
 var l=PLAN[9]
 var row=[a,STREET,b,c,e,f,g,h,j,k,l]
 for i in row.size():
  var u=row[i-1]
  var v=row[i]
  var back=i in [0,1,9,10]
  var cap=-9.81 if i in [6,7,8] else -9.76 if i==2 else -9.687
  var y=level(u) if back else cap
  var z=level(v) if back else cap
  plane(v[0],v[1],u[0],u[1])
  var cut=-8.266 if back else -11.026
  if i in [0,1,2,3,6,9,10]:
   match i:
    0:wall(faces,[[1.31,1.52],[3.57,1.58],[6.06,1.42]],true)
    1:wall(faces,[[2.46,1.39],[5.87,1.48],[9.136,1.52]],true)
    2:wall(faces,[[1.817,1.41],[4.18,1.43],[7.94,1.158,true]],false)
    3:
     wall(faces,[[5.53,1.384],[7.139,1.39]],false)
     box(4.397,-11.508,.046,.452,.243,.088,SLATE)
     kana_label("31B",4.397,-11.508,.101,.00331,IVORY)
    6:wall(faces,[[1.34,1.232],[4.119,1.475]],false)
    9:wall(faces,[[1.71,1.862]],true)
    10:wall(faces,[[2.03,1.27],[5.601,1.51],[8.741,1.48]],true)
  else:
   cut=FLOOR
   if i in [7,8]:box(span*.5,FLOOR-.133,.024,span,.861,.054,PLINTH)
  if not back:
   if i in [2,3,6,7,8]:
    box(span*.5,(cap-10.919)*.5,-.083,span,cap+10.919,.15,Color("c7bcaa"))
   box(span*.5,cap+.048,-.071,span+.036,.096,.233,TIN)
   box(span*.5,cap-.066,-.068,span,.135,.156,SLATE)
  var side=[point(u,cut),point(v,cut),point(v,z)]
  if i==0:side.append(NORTH)
  side.append(point(u,y))
  faces.append(["Wall",side])
 faces.append(["Wall",[point(STREET,-10.85),point(j,-10.85),point(j,level(j)),SOUTH,point(STREET,level(STREET))]])
 var deck=[]
 for p in [STREET,b,[-768.054,70.86],f,g,h,j]:deck.append(point(p,level(p,true)))
 # Keep a separate flat metal surface, without the pitched seam material.
 var plate=m.layer(GEO.MATTE)
 var points=[]
 for p in deck:points.append(Vector3(p[0],p[2],p[1]))
 var flat=PackedVector2Array()
 for p in points:flat.append(Vector2(p.x,p.z))
 var tris=Geometry2D.triangulate_polygon(flat)
 for i in range(0,tris.size(),3):
  var tip=points[tris[i+2]]
  plate.quad(points[tris[i]],points[tris[i+1]],tip,tip,Vector3.UP,Color("b8b8b4"))
 for i in deck.size():
  if i==3:continue
  var edge=points[i]-points[i-1]
  var shift=edge.cross(Vector3.UP).normalized()*.201+Vector3.UP*.036
  var trim=edge.normalized()*.165
  m.tube(points[i-1]+shift+trim,points[i]+shift-trim,.055,TIN,1,8)
 m.tube(Vector3(k[0],level(k),k[1]),Vector3(SOUTH[0],SOUTH[2],SOUTH[1]),.117,TIN,1,10)
 plane(j[0],j[1],STREET[0],STREET[1])
 box(.04,-8.126,0.,.162,5.232,.196,Color("c7bcaa"))
 faces.append(["Roof",[point(a,level(a)),point(STREET,level(STREET)),SOUTH,NORTH]])
 faces.append(["Roof",[point(k,level(k)),point(l,level(l)),NORTH,SOUTH]])
 for p in [[a,STREET],[STREET,SOUTH],[SOUTH,k],[k,l],[l,NORTH],[NORTH,a],[NORTH,SOUTH]]:
  var u=p[0]
  var v=p[1]
  var y=u[2] if u.size()==3 else level(u)
  var z=v[2] if v.size()==3 else level(v)
  var r=.09 if p[0]==NORTH and p[1]==SOUTH else .067
  m.tube(Vector3(u[0],y,u[1]),Vector3(v[0],z,v[1]),r,TIN,1,10)
  if p[0] in [a,k]:
   plane(v[0],v[1],u[0],u[1])
   tube(Vector3(0.,z-.077,.121),Vector3(span,y-.077,.121),.079,TIN)
   for x in [.253,span-.247]:
    var top=lerpf(z,y,x/span)-.077
    tube(Vector3(x,top,.121),Vector3(x,-13.603,.121),.068,TIN)
    for o in 3:box(x,-13.312+1.963*o,.101,.166,.057,.168,SLATE)
 screen()
 hedge(-760.04,70.82,-760.97,53.79,2.69)
 hedge(-772.58,71.64,-768.43,71.71,2.28)
 var node=GEO._add(d,m.group,m.bake()[m.group],196.)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 print("TW_MOS panes31B ",panes," ",d.entrance_points[key].size())
 print("TW_MOS 31B ",faces.size()," ",deck.size())
 return [FLOOR,faces]

const TIN=Color("656465")
const FRAME=Color("514c46")
const PLINTH=Color("81786f")
var panes=0

func strip(faces,a,b,y,h):
 if b<=a or h<=y:return
 var u=pt(a,0.,0.)
 var v=pt(b,0.,0.)
 faces.append(["Wall",[[v.x,v.z,y],[u.x,u.z,y],[u.x,u.z,h],[v.x,v.z,h]]])

func wall(faces,axes,upper):
 for j in (2 if upper else 1):
  var low=FLOOR if j==0 else -11.026
  var high=-11.026 if j==0 else -8.266
  var prev=0.
  for pair in axes:
   var x=pair[0]
   var w=pair[1]
   var door=pair.size()==3
   var y=low+(.064 if door else .822)
   var h=2.284 if door else 1.517
   var mid=y+h*.5
   var a=x-w*.5
   var b=x+w*.5
   strip(faces,prev,a,low,high)
   strip(faces,a,b,low,y)
   strip(faces,a,b,y+h,high)
   var z=-.126 if not door else -.021
   var leaf=d.barrier(pt(x,mid,z),Vector3(w,h,.084))
   leaf.rotation.y=yaw
   leaf.name="Entry31B" if door else "Pane31B_"+str(panes)
   box(x,mid,z-.126,w+.062,h+.072,.106,SLATE)
   for sign0 in BOTH:
    box(x+sign0*(w*.5-.046),mid,z,.092,h,.103,FRAME)
    box(x+sign0*(w*.5+.054),mid,-.097,.108,h+.14,.202,IVORY)
    box(x,mid+sign0*(h*.5-.046),z,w,.095,.104,FRAME)
   box(x,y+h+.038,-.092,w+.171,.076,.193,IVORY)
   glazing(x,mid,z-.033,w-.084,h-.081,panes%7==3)
   if door:
    d.entrance_points[key].append([pt(x,mid,.021),normal,axis,h])
    box(x+.146,mid,z,.087,h,.119,FRAME)
    box(x-.174,y+1.068,z-.009,.657,2.104,.031,SLATE)
    for i in 12:box(x-.174,y+.104+i*.171,z+.035,.643,.162,.083,WOOD.lightened(.037*(i%3)))
    tube(Vector3(x+.01,y+.77,.105),Vector3(x+.01,y+1.46,.105),.019,TIN)
    for yy in [.77,1.46]:tube(Vector3(x+.01,y+yy,.105),Vector3(x+.01,y+yy,.039),.019,TIN)
    box(x,y-.038,-.011,w,.078,.19,TIN)
    box(x-.8,y+1.436,.032,.136,.328,.059,TIN)
    for i in 4:box(x-.8,y+1.523-i*.051,.072,.088,.016,.027,SLATE)
    for i in [[0.,a],[b,span]]:box((i[0]+i[1])*.5,FLOOR-.133,.024,i[1]-i[0],.861,.054,PLINTH)
   else:
    panes+=1
    box(x+.131,mid,z,.074,h,.107,FRAME)
    box(x,y-.037,-.031,w+.25,.073,.384,TIN)
    box(x,y-.088,.155,w+.25,.044,.024,FRAME)
    box(x+.196,mid,z+.067,.017,.127,.046,IVORY)
   prev=b
  strip(faces,prev,span,low,high)
 if axes[-1].size()==2:box(span*.5,FLOOR-.133,.024,span,.861,.054,PLINTH)

func screen():
 plane(-772.90,72.93,-760.47,72.91)
 for x in [0.,2.26,4.52,6.78,9.32,12.43]:
  var height=1.617 if x>10. else 2.123
  box(x,FLOOR+height*.5-.043,0.,.144,height+.087,.174,TIN)
  box(x,FLOOR+height,0.,.164,.052,.197,SLATE)
 for i in 14:
  box(4.66,FLOOR+.201+i*.131,0.,9.32,.104,.074,FRAME)
 box(4.66,FLOOR+.045,0.,9.32,.176,.183,PLINTH)
 for x in [1.13,3.39,5.65,8.05]:
  box(x,FLOOR+1.07,-.066,.054,1.867,.041,SLATE)
 var barrier=d.barrier(pt(4.66,FLOOR+.943,0.),Vector3(9.46,2.124,.171))
 barrier.rotation.y=yaw
 barrier.name="Fence31B"
 var post=d.barrier(pt(12.43,FLOOR+.766,0.),Vector3(.144,1.704,.174))
 post.rotation.y=yaw
 post.name="Gate31B"

func hedge(x,z,u,v,height):
 plane(x,z,u,v)
 var n=ceili(span/.52)
 for i in n:
  var s=(i+.5)*span/n
  var y=WALK.floor_sample(d,pt(s,0.,0.))
  var top=height*(.84+.091*sin(i*1.41)+.073*cos(i*.531))
  var r=.372+.071*sin(i*2.519)
  tube(Vector3(s,y,0.),Vector3(s,y+top*.81,0.),.037,WOOD)
  for j in 35:
   var a=j*2.399+i
   var h=.091+.854*j/35.
   var radius=r*sqrt(1.-pow((h-.5)*2.,2.))
   var p=pt(s+radius*cos(a),y+top*h,radius*sin(a))
   var c=Color("314520").lightened(.061*cos(a)+.045*h)
   m.box(p,Vector3(.349,.429,.31),c,GEO.MATTE,0.,rot*Basis(Vector3.UP,a)*Basis(Vector3.RIGHT,a*.671))
   for k in 4:
    var direction=rot*Vector3(cos(a),.31,sin(a))
    var mid=p+direction*.231
    var edge=rot*Vector3(-sin(a),0.,cos(a))
    var b=k*1.571
    var across=(edge*sin(b)+Vector3.UP*cos(b))*.051
    var tip=direction*.096+(edge*cos(b)-Vector3.UP*sin(b))*.147
    m.layer(GEO.MATTE).quad(mid-across,mid+tip,mid+across,mid-tip*.44,direction,c.lightened(.042))
 var body=d.barrier(pt(span*.5,FLOOR+.883,0.),Vector3(span,1.85,.61))
 body.rotation.y=yaw
 body.name="Screen31B_"+str(n)
