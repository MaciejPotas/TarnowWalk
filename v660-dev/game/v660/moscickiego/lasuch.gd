extends "res://v660/moscickiego/tile.gd"

# Sowińskiego 4. Original LoD2 vertices, raised to the same local datum
# as no. 2, keeping all eight roof triangles and the rear party walls.
const LOT=[
  Vector3(-228.63,-9.866,14.77),
  Vector3(-228.63,-0.296,14.77),
  Vector3(-228.23,-9.866,16.38),
  Vector3(-228.23,-0.316,16.38),
  Vector3(-225.63,-9.866,26.95),
  Vector3(-225.63,-0.456,26.95),
  Vector3(-224.2,-9.866,11.29),
  Vector3(-224.2,2.964,11.29),
  Vector3(-224.12,-9.866,26.66),
  Vector3(-224.12,0.504,26.66),
  Vector3(-223.66,3.314,11.16),
  Vector3(-223.63,-9.866,13.62),
  Vector3(-223.63,2.934,13.62),
  Vector3(-220.13,3.064,25.88),
  Vector3(-217.61,-9.866,9.73),
  Vector3(-217.61,-0.446,9.73),
  Vector3(-214.47,-9.866,24.78),
  Vector3(-214.47,-0.416,24.78)]
const START4=Vector2(-214.47,24.78)
const END4=Vector2(-217.61,9.73)
const LIFT4=1.285
const SILL4=-6.486
const ENTRY4=4.95
const IVORY4=Color("f1e7d4")
const STRAW4=Color("e9c88b")
const BASE4=Color("a28a7f")
const BRONZE4=Color("614532")
const GLAZE4=Color("eeeae2")
const METAL4=Color("473b37")
const PITCH4=Color("954332")
const INK4=Color("d36b32")
const AXES4=[1.90,4.95,8.0,11.10,14.15]
const LEVEL4=[-2.096,-2.085,-2.107,-2.085,-2.078]

func align():
 plane(START4,END4)

func face_point(p):
 return absf(p.z)<.003 and (absf(p.x)<.003 or absf(p.x-L)<.003) and (absf(p.y+9.866)<.004 or absf(p.y+.416)<.004 or absf(p.y+.446)<.004)

func build(city):
 d=city
 rng.seed=442111
 m.group="Lasuch_D7D3"
 grades[m.group]=-6.66
 var roof=[]
 for p in LOT:
  if p.y> -9.:roof.append([p.x,p.y,p.z])
 if not move_roof("D7D3",roof,8,"a34836",Vector2(.512,1.016)):return false
 d.get_node("MOS_D7D3_Slopes").position.y=LIFT4
 align()
 if not replace_tile("las",["wall650_600"],[2]):return false
 roof4()
 facade4()
 install_fronts()
 return true

func roof4():
 # Extend exposed eaves and gable tops along their original breaks.
 var ring=[15,10,7,12,1,3,5,9,13,17]
 for j in ring.size()-1:
  var p=LOT[ring[j]]
  var q=LOT[ring[j+1]]
  var u=Vector3.UP*LIFT4
  var normal=(q-p).cross(Vector3.UP).normalized()
  var offset=normal*.014
  var a=Vector3(p.x,-9.866,p.z)+offset
  var b=Vector3(q.x,-9.866,q.z)+offset
  m.layer(1).quad(a,b,q+u+offset,p+u+offset,normal,IVORY4.darkened(.131))
  m.layer(1).quad(p,q,q+u,p+u,-normal,IVORY4)
  m.tube(p+u,q+u,.048,METAL4,2,7,true)
 for chimney in [[3.26,-5.19,5.244,1.191,.659],[6.52,-5.13,5.234,1.211,.71],
   [9.35,-5.24,5.264,1.19,.804],[12.59,-4.67,5.254,.964,.618]]:
  stack4(chimney[0],chimney[1],chimney[2],chimney[3],chimney[4])
 var inv=f.affine_inverse()
 for p in [Vector3(-223.74,4.964,19.22),Vector3(-224.883,4.824,14.281)]:
  var v=inv*p
  stack4(v.x,v.z,v.y,.512 if p.z<15. else .624,.719)
 beam(Vector3(0.,.87,-.026),Vector3(L,.84,-.026),.043,PITCH4,2)
 # Extend the front slope 55 cm to the cornice.
 var a=Vector3(0.,.869,.0)
 var b=Vector3(L,.839,0.)
 var over=Vector3(0.,-.039,.547)
 m.layer(1).quad(f*a,f*b,f*(b+over),f*(a+over),Vector3.UP,PITCH4)
 for j in 30:
  var p=a.lerp(b,j/30.)
  beam(p,p+over,.014,PITCH4,2,5)
 beam(a+over,b+over,.077,METAL4,2,10)

func stack4(x,z,y,w,b):
 box(x,y-1.144,z,w,2.218,b,Color("a65f49"))
 box(x,y-.061,z,w+.14,.12,b+.125,METAL4,2)
 for side in S:
  for j in 2:
   box(x+w*(j-.5)*.454,y-.221,z+b*side*.5,w*.245,.127,.034,SLATE,2)

func segment4(a,b,h,t,paint):
 if b-a<.0001 or t-h<.0001:return
 box((a+b)*.5,(h+t)*.5,-.206,b-a,t-h,.448,paint)
 if h< -2.63:frontage_solid((a+b)*.5,h,t,.028,b-a,.387)
 if h< -6.:
  var n=maxi(1,roundi((b-a)/.47))
  for j in n:
   var u=a+(j+.5)*(b-a)/n
   var y=minf(-6.061-.0318*u,t-.029)
   box(u,y-.539,.046,(b-a)/n-.009,1.078,.087,BASE4)
   var left=a+j*(b-a)/n
   var right=a+(j+1)*(b-a)/n
   for span in [[left,minf(right,3.443)],[maxf(left,3.811),right]]:
    if span[1]>span[0]:
     box((span[0]+span[1])*.5,y,.06,span[1]-span[0],.038,.108,IVORY4)

func facade4():
 var cursor=0.
 var bottom=[-5.451,SILL4,-5.616,-5.687,-6.79]
 var widths=[2.095,1.123,1.388,1.387,1.022]
 for i in 5:
  var x=AXES4[i]
  var w=widths[i]
  var a=x-w*.5
  var b=x+w*.5
  var h=bottom[i]
  var t=-3.631 if i==0 else (-4.084 if i==1 or i==4 else -3.916)
  segment4(cursor,a,-9.867,-2.928,STRAW4)
  segment4(a,b,-9.867,h-.076,STRAW4)
  segment4(a,b,t,-2.928,STRAW4)
  if i in [1,4]:portal4(x,h,t,w,i==1)
  else:window4(x,h,t,w,i,false)
  cursor=b
 segment4(cursor,L,-9.867,-2.928,STRAW4)
 cursor=0.
 for i in 5:
  var x=AXES4[i]
  var h=LEVEL4[i]
  segment4(cursor,x-.566,-2.928,.833,IVORY4)
  segment4(x-.566,x+.566,-2.928,h,IVORY4)
  segment4(x-.566,x+.566,-.308,.833,IVORY4)
  window4(x,h,-.308,1.132,i,true)
  cursor=x+.566
 segment4(cursor,L,-2.928,.833,IVORY4)
 for band in [[-2.977,.058,.099],[-2.906,.071,.165],[.583,.132,.175],[.671,.068,.328],[.75,.125,.492]]:
  box(L*.5,band[0],band[2]*.5,L,band[1],band[2]+.018,BASE4 if band[0]<0. else IVORY4)
 for x in [.081,L-.113]:
  beam(Vector3(x,-6.426-.031*x,.136),Vector3(x,.199,.136),.062,METAL4,2)
  beam(Vector3(x,.199,.136),Vector3(x,.826,.521),.067,METAL4,2)
  beam(Vector3(x,.826,.498),Vector3(x,.826,.593),.076,METAL4,2)
  for j in 5:box(x,-5.934+j*1.418,.121,.155,.037,.173,METAL4,2)
 sign4()

func window4(x,h,t,w,i,up):
 var y=(h+t)*.5
 var z=-.119
 var display=not up and i==0
 if not up:
  frontage_solid(x,h-.087,t,z,w,.16)
  frontage_solid(x,h-.158,h,.204,w+.16,.439)
 for side in S:
  box(x+side*(w*.5-.026),y,-.092,.052,t-h,.362,IVORY4 if up else STRAW4.darkened(.097))
  box(x+side*(w*.5-.084),y,z,.083,t-h,.119,GLAZE4)
  box(x,y+side*((t-h)*.5-.061),z,w-.1,.109,.113,GLAZE4)
  if up:
   box(x+side*(w*.5+.054),y,.055,.113,t-h+.105,.107,Color("d4c3ac"))
   box(x+side*(w*.5+.102),y,.067,.034,t-h+.189,.125,BASE4)
 var crossbar=t-(.627 if up else .48)
 box(x,crossbar,z+.013,w-.115,.076,.114,GLAZE4)
 box(x if up else x-w*.156,y,z+.013,.089,t-h,.112,GLAZE4)
 box(x,h-.026,-.035,w+.154,.064,.47,BRONZE4,2)
 if up:
  box(x,h-.125,.031,w+.271,.088,.297,IVORY4)
  box(x,t+.042,.092,w+.24,.125,.203,Color("d1bda5"))
  if i<2:
   for j in 17:
    var u=x+(j-8)*.056
    box(u,h+.024,.115,.049,.097,.077,BRONZE4)
    for a in S:box(u+a*.012,h+.136,.123,.009,.167,.014,BASE4,2,.119*a)
 if display:
  display4(x,y,z,w,t-h)
 else:
  box(x,y,z-.193,w,t-h,.108,BRONZE4)
  d.box(pt(x,y,z-.082),Vector3(w-.11,t-h-.109,.026),d.panes[1 if i==3 else 0],f.basis.get_euler().y)
 if not up:
  box(x,h-.349,.058,.403,.176,.084,BASE4)
  for j in 5:box(x,h-.414+.031*j,.117,.354,.019,.024,GLAZE4,1)

func display4(x,y,z,w,h):
 box(x,y,z-1.383,w,h,.14,Color("e4c9a5"))
 box(x,y,z-.073,w-.147,h-.117,.019,Color(.23,.323,.39,.189),m.GLASS)
 for side in S:
  box(x+side*(w*.5-.068),y,z-.724,.069,h,1.386,IVORY4)
  box(x,y+side*(h*.5-.034),z-.713,w,.086,1.366,IVORY4)
 for j in 12:
  box(x-.8+.061*j,y,z-.994,.047,h-.121,.037,Color("ccb495" if j%2==0 else "eed9b7"))
 box(x+.324,y-.273,z-.814,.95,.077,.746,BRONZE4)
 box(x+.324,y-.228,z-.804,.347,.022,.28,Color("c69d34"))
 for j in 3:
  var u=x+.09+j*.311
  var b=y-h*.5+.16
  box(u,b,z-.338,.176,.198,.173,IVORY4)
  for k in 6:
   var a=k*2.39
   var stem=Vector3(u,b+.038,z-.341)
   var end=stem+Vector3(.161*cos(a),.313+.146*sin(a),.124*sin(a))
   beam(stem,end,.009,Color("3c6b41"),1,5)
   box(end.x,end.y-.157,end.z,.069,.178,.046,Color("537648"),1,.464*cos(a))
   dot(end.x,end.y,end.z,.056,[Color("db6c34"),Color("aa3633"),GLAZE4][(k+j)%3],.066)

func portal4(x,h,t,w,shop):
 # Only the southern entrance is identified in street photography.
 # The second measured canopy covers a recessed, unlabelled wood panel.
 var z=-.232 if shop else -.167
 var y=(h+t)*.5
 var front=.195
 box(x,h-.08,(z+front)*.5,w+.096,.16,front-z+.086,BRONZE4,6)
 frontage_solid(x,h-.16,h,front,w+.096,front-z+.086)
 frontage_solid(x,h,t,z,w,.162,"MOS_Entry_D7D3" if shop else "")
 for side in S:
  var u=x+side*(w*.5+.113)
  for j in 8:
   box(u,h+(t-h)*(j+.5)/8.,-.096,.325,(t-h)/8.-.009,.423,BASE4.lightened(.043*(j%3)))
  box(x+side*(w*.5-.094),y,z+.021,.107,t-h,.125,GLAZE4 if shop else BRONZE4)
 box(x,t-.169,z*.5,w-.037,.322,.269,Color("b49f78"))
 box(x,t-.154,.031,w-.109,.231,.028,METAL4)
 if shop:
  if not d.entrance_points.has("D7D3"):d.entrance_points["D7D3"]=[]
  d.entrance_points["D7D3"].append([pt(x,(h+t-.322)*.5,z),f.basis.z,f.basis.x,t-h-.322])
  box(x,h+1.033,z-.038,w-.13,2.067,.105,GLAZE4)
  d.box(pt(x,h+1.271,z+.041),Vector3(.742,1.245,.027),d.panes[0],f.basis.get_euler().y)
  box(x,h+1.146,z+.067,.407,.229,.018,Color("c6aea3"))
  for j in 3:box(x,h+1.202-.052*j,z+.082,.251+.041*j,.016,.018,BRONZE4)
  for j in 19:box(x+.037*(j-9),h+.31,z+.029,.018,.524,.033,IVORY4)
  box(x-.388,h+.997,z+.109,.031,.185,.054,METAL4,2)
  box(x-.325,h+1.023,z+.127,.152,.036,.054,METAL4,2)
  m.box(pt(x,h-.075,.458),Vector3(.889,.018,.44),SLATE,6,0.,f.basis*Basis(Vector3.BACK,-.0327))
  box(x+1.267,-4.143,.105,.583,.475,.067,METAL4)
  box(x+1.267,-4.143,.144,.477,.364,.038,BASE4.lightened(.496))
  for j in 4:box(x+1.267,-4.023-j*.071,.173,.319,.018,.018,BASE4)
 else:
  box(x,y,z-.064,w-.116,t-h,.128,BRONZE4)
  for j in 12:box(x+(j-5.5)*.069,y,z+.012,.057,t-h-.184,.029,Color("796151"))
 var rise=.368 if shop else .474
 var width=.792 if shop else .804
 var depth=.87 if shop else .75
 for j in 16:
  var a=PI*j/16.
  var b=PI*(j+1)/16.
  var p=Vector3(x+width*cos(a),t+.046+rise*sin(a),depth)
  var q=Vector3(x+width*cos(b),t+.046+rise*sin(b),depth)
  var r=Vector3.FORWARD*(depth+.023)
  m.layer(1).quad(f*p,f*q,f*(q+r),f*(p+r),Vector3.UP,METAL4)
  m.layer(1).quad(f*p,f*q,f*(q+r),f*(p+r),Vector3.DOWN,BRONZE4)
  beam(p,q,.024,IRON,2,7)
  if j%4==0:beam(p,p+r,.019,IRON,2,6)
 for side in S:
  beam(Vector3(x+side*width,t+.046,.014),Vector3(x+side*width,t+.046,depth),.026,IRON,2)

func sign4():
 box(1.957,-3.304,.106,3.257,.676,.171,GLAZE4)
 box(1.957,-3.304,.201,3.185,.609,.049,Color("f3ece0"))
 var serif=SystemFont.new()
 serif.font_names=PackedStringArray(["Georgia","DejaVu Serif","serif"])
 for line in [["ŁASUCH",1.58,-3.202,.336],["bar mleczny",2.117,-3.527,.084]]:
  var txt=Label3D.new()
  txt.font=serif
  txt.text=line[0]
  txt.font_size=96
  txt.pixel_size=line[3]/72.
  txt.outline_size=0
  txt.modulate=INK4
  txt.double_sided=false
  txt.position=pt(line[1],line[2],.248)
  txt.basis=f.basis
  txt.visibility_range_end=45.
  d.add_child(txt)
 for j in 14:
  var a=j/14.
  var b=(j+1)/14.
  beam(Vector3(.633+2.01*a,-3.474+.029*a+.028*sin(PI*a),.242),Vector3(.633+2.01*b,-3.474+.029*b+.028*sin(PI*b),.242),.005,BRONZE4,1,6)
 for j in 3:
  var x=2.927+.216*j
  box(x,-3.382,.25,.032,.311,.028,INK4)
  if j==0:
   for k in 3:box(x+(k-1)*.035,-3.139,.25,.02,.143,.029,INK4)
   box(x,-3.213,.25,.089,.057,.028,INK4)
  elif j==1:box(x-.022,-3.17,.25,.064,.208,.027,INK4)
  else:
   dot(x,-3.148,.248,.062,INK4,.039)
   box(x,-3.198,.25,.062,.105,.029,INK4)
 box(3.627,-6.176,.068,.354,.444,.089,Color("b49f65"))
 box(3.627,-6.409,.065,.368,.032,.122,BASE4)
 box(3.627,-6.075,.116,.149,.153,.008,Color("e9cf49"))
 plaque(3.627,-6.075,.129,"G",.104,BRONZE4)
 box(3.733,-6.305,.138,.059,.034,.033,BRONZE4,2)
 box(1.46,-5.985,.087,.137,.198,.039,Color("b1c8cc"))
 box(1.46,-5.985,.115,.029,.151,.02,Color("45566b"))

func check4(city):
 d=city
 align()
 var space=d.get_world_3d().direct_space_state
 var query=PhysicsShapeQueryParameters3D.new()
 var capsule=CapsuleShape3D.new()
 capsule.radius=.38
 capsule.height=1.76
 query.shape=capsule
 # A continuous plinth used to occlude the bottom of both openings,
 # although the collision solids and the step test remained valid.
 var surface=d.get_node("Lasuch_D7D3").mesh.generate_triangle_mesh()
 var visible=0
 for opening in [[ENTRY4,SILL4],[14.15,-6.79]]:
  for side in [-.241,0.,.241]:
   for dy in [.086,.204,.318,.483]:
    var x=opening[0]+side
    var y=opening[1]+dy
    var front=surface.intersect_segment(pt(x,y,.523),pt(x,y,-.133))
    var leaf=surface.intersect_segment(pt(x,y,-.133),pt(x,y,-.352))
    if front or not leaf:
     push_error("S4 plinth "+str([x,dy,front,leaf]))
     return false
    visible+=1
 for x in [3.47,3.53,3.63,3.72,3.785]:
  if surface.intersect_segment(pt(x,-6.175,.32),pt(x,-6.175,.1134)):
   push_error("S4 gas meter obstructed")
   return false
 print("TW_MOS las visible ",visible)
 var rays=0
 var steps=0
 var rises=[]
 var rear
 for j in 86:
  var u=-1.24+j*.195
  var p=pt(u,-5.,.884)
  var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p,p-Vector3.UP*3.))
  if not hit or not str(hit.collider.name).begins_with("Public_624_432"):return false
  var h=hit.position.y
  if absf(h+6.407+.0327*u)>.034 or (rear!=null and (h>rear or rear-h>.018)):
   push_error("S4 pavement "+str([u,h,rear]))
   return false
  rear=h
  query.transform=Transform3D(Basis.IDENTITY,hit.position+Vector3.UP*.976)
  for side in S:
   query.motion=f.basis.x*side*.203
   if space.intersect_shape(query,1) or space.cast_motion(query)[0]<.999:
    push_error("S4 obstructed "+str([u,side]))
    return false
   steps+=1
  if u<0.:continue
  for dy in [.38,.91,1.617,2.313]:
   var a=pt(u,h+dy,.719)
   var wall=space.intersect_ray(PhysicsRayQueryParameters3D.create(a,a-f.basis.z*1.251))
   if not wall or wall.collider.get_parent()!=d:
    push_error("S4 frontage "+str([u,dy,wall]))
    return false
   rays+=1
 for side in [-.225,0.,.225]:
  var x=ENTRY4+side
  var p=pt(x,SILL4+.6,.372)
  var ground=space.intersect_ray(PhysicsRayQueryParameters3D.create(p,p-Vector3.UP))
  var v=pt(x,SILL4+.6,.129)
  var ledge=space.intersect_ray(PhysicsRayQueryParameters3D.create(v,v-Vector3.UP))
  var entry=space.intersect_ray(PhysicsRayQueryParameters3D.create(pt(x,SILL4+1.,.61),pt(x,SILL4+1.,-.471)))
  if not ground or not ledge or not entry:return false
  var rise=SILL4-ground.position.y
  if absf(ledge.position.y-SILL4)>.002 or rise<.056 or rise>.098 or str(entry.collider.name)!="MOS_Entry_D7D3" or entry.position.distance_to(pt(x,SILL4+1.,-.232))>.002:
   push_error("S4 door "+str([x,ground,ledge,entry]))
   return false
  rises.append(snappedf(rise,.001))
 print("TW_MOS las profile ",rays," ",steps," ",JSON.stringify(rises))
 return true
