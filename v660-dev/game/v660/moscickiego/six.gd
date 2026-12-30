extends "res://v660/zydowska.gd"

# Mościckiego 6. Keep both roof slopes, the party walls, and the original
# room shader with its per-window UVs. Coordinates along the frontage are
# measured westwards from the corner with number 4.
const SIX_PARTS=["wall650_499","wall650_599","rooms650_499","rooms650_599",
 "render650_499","render650_599","oak650_499","oak650_599","metal650_599",
 "lime650_499","lime650_599","foliage650_3"]
const SIX_PLASTER=Color("ae8975")
const TILE6=Color("e0d1bf")
const JOINT6=Color("907863")
const TRIM6=Color("f1e7d5")
const OAK6=Color("b17b51")
const TEA=Color("58382b")
const STEEL6=Color("242427")
const GATE_X=8.95
const SHOP_X=14.32
const SILL6=-6.008
const WINDOWS6=[1.62,3.8,5.92,9.04,12.25,14.4,16.49]
const DISPLAYS=[[12.45,1.66],[SHOP_X,1.10],[16.29,1.87]]

func align():
 plane(Vector2(-204.85,57.75),Vector2(-221.94,50.93))

func build(city):
 d=city
 align()
 m.group="Moscickiego_6_E0D4"
 if not replace_face() or not six_roof():
  push_error("Unexpected tile at Mościckiego 6")
  return
 if not d.entrance_points.has("E0D4"):d.entrance_points["E0D4"]=[]
 shell6()
 fittings6()
 upper6()
 passage6()
 shop6()
 east6()
 install_fronts()

# Coordinates in the same facade frame. Match all three corners, since
# adjacent buildings also use the roof650_3 material and share the eave.
const ROOF6=[
 [-3.535,2.703,-4.974],[14.574,2.673,-5.03],[0.,1.103,0.],[18.401,1.053,0.],
 [14.711,2.733,-5.225],[7.182,1.593,-15.862],[2.01,1.593,-15.09],[5.804,1.593,-17.831],
 [8.506,1.573,-8.39],[10.16,1.573,-11.666],[11.094,1.573,-10.349],[6.01,1.573,-8.385],
 [5.646,1.573,-10.081],[5.124,1.573,-10.066],[-4.815,2.113,-6.778],[-1.297,1.073,-9.915],
 [-2.633,.483,-11.697],[-6.384,1.383,-8.984],[5.124,1.013,-10.066],[11.094,2.473,-10.349]]

func six_roof():
 var node=d.get_parent().get_node("Krakowska/roof650_3")
 var tf=f.affine_inverse()*node.global_transform
 var rest=ArrayMesh.new()
 var roof=SurfaceTool.new()
 roof.begin(Mesh.PRIMITIVE_TRIANGLES)
 var count=0
 var corners={}
 for i in node.mesh.get_surface_count():
  var arr=node.mesh.surface_get_arrays(i)
  var pts=arr[Mesh.ARRAY_VERTEX]
  var indices=arr[Mesh.ARRAY_INDEX]
  if indices==null or indices.is_empty():indices=PackedInt32Array(range(pts.size()))
  var valid={}
  for k in indices:
   if valid.has(k):continue
   var p=tf*pts[k]
   valid[k]=false
   if p.x< -6.4 or p.x>L+.01 or p.z< -17.9 or p.z>.01:continue
   for j in ROOF6.size():
    var a=ROOF6[j]
    if p.distance_to(Vector3(a[0],a[1],a[2]))<.003:
     valid[k]=true
     corners[j]=true
     break
  var keep=PackedInt32Array()
  for k in range(0,indices.size(),3):
   if valid[indices[k]] and valid[indices[k+1]] and valid[indices[k+2]]:
    var a=node.to_global(pts[indices[k]])
    var b=node.to_global(pts[indices[k+1]])
    var c=node.to_global(pts[indices[k+2]])
    var n=(c-a).cross(b-a).normalized()
    for p in [a,b,c]:
     roof.set_normal(n if n.y>0. else -n)
     roof.add_vertex(p)
    count+=1
   else:
    for j in 3:keep.append(indices[k+j])
  if keep.is_empty():continue
  arr[Mesh.ARRAY_INDEX]=keep
  rest.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
  rest.surface_set_material(rest.get_surface_count()-1,node.mesh.surface_get_material(i))
 print("TW_MOS roof6 ",count," ",corners.size())
 if corners.size()!=20 or count!=19:return false
 var sheet=MeshInstance3D.new()
 sheet.mesh=roof.commit()
 sheet.name="MOS_E0D4_Slopes"
 sheet.material_override=d.roof_material("a46f5a")
 sheet.material_override.set_shader_parameter("standing_seam",true)
 sheet.material_override.set_shader_parameter("sheet_size",Vector2(.336,0.))
 d.add_child(sheet)
 node.mesh=rest
 beam(Vector3(-3.535,2.712,-4.974),Vector3(14.574,2.688,-5.03),.078,Color("925e4d"))
 return true

func fittings6():
 # The ALS eave is 214.97 m and the same edge on the mesh is 1.10 m.
 # Carry all four bases into the measured rear slopes.
 for stack in [[10.69,-9.88,4.18,.92,.674],[9.35,-12.08,2.9,.51,.61],
    [7.,-15.5,2.38,.405,.47],[4.26,-16.32,2.23,.398,.43]]:
  var x=stack[0]
  var z=stack[1]
  var top=stack[2]
  var w=stack[3]
  var depth=stack[4]
  var foot=1.327
  box(x,(top+foot)*.5,z,w,top-foot,depth,Color("ad8a75"))
  box(x,top-.041,z,w+.117,.087,depth+.106,Color("7c7169"))
  box(x,top-.129,z,w+.053,.067,depth+.068,TEA)
  if top>2.65:
   for s in S:box(x+s*w*.24,top+.011,z,w*.284,.029,.273,STEEL6)
   for i in 4:box(x,top-.246-i*.131,z,w+.012,.013,depth+.012,JOINT6)
 for pipe in [[11.18,-9.34,5.15],[11.22,-10.4,5.04]]:
  var end=Vector3(pipe[0],pipe[2],pipe[1])
  var a=Vector3(pipe[0],2.425,pipe[1])
  var b=Vector3(10.75,3.664,-9.88)
  # Turn into the masonry above the flashing. The second pipe axis
  # falls outside the lot and the roof of number eight is lower.
  var bend=Vector3(10.73,2.425,-9.88)
  beam(a-Vector3.UP*.036,end,.052,JOINT6,2)
  beam(a,bend,.056,JOINT6,2)
  beam(end-Vector3.UP*.096,end,.081,STEEL6,2)
  for y in [2.713,3.664]:beam(Vector3(b.x,y,b.z),Vector3(a.x,y,a.z),.032,STEEL6,2)
 # Short flashing along the shared western hip.
 var p=Vector3(14.55,2.876,-5.14)
 var q=Vector3(11.25,2.626,-9.64)
 beam(p,q,.098,Color("815e51"),2,8)
 var across=Vector3(q.z-p.z,0.,p.x-q.x).normalized()
 var line=p.direction_to(q)
 var frame=Basis(across,line.cross(across),line)
 m.box(f*((p+q)*.5-Vector3.UP*.417),Vector3(.208,.846,p.distance_to(q)),Color("986c58"),1,0.,f.basis*frame)

func face_point(v):
 return v.x>-.021 and v.x<L+.021 and v.z>=-.008 and v.z<1.27 and v.y>=-8.11 and v.y<1.127

func room_point(p):
 if p.y> -2.2:
  var xs=[1.65,3.8,5.95,9.2,12.5,14.7,16.9]
  for i in xs.size():
   if absf(p.x-xs[i])<.7:
    p.x=WINDOWS6[i]+(p.x-xs[i])*.855
    p.y=-1.928+(p.y+2.047)*.913
    p.z=.038
    return p
 elif p.x<6.:
  p.x=1.894+(p.x-2.75)*.486
  p.z=.028
 else:
  var i=0 if p.x<13.9 else 1 if p.x<15.5 else 2
  p.x=DISPLAYS[i][0]+(p.x-[12.65,14.75,16.78][i])*DISPLAYS[i][1]/[2.,1.22,2.07][i]
  p.z=.034
 return p

func replace_face():
 var changes=[]
 var cuts={}
 var cut_bodies={}
 var expected=[1,1,8,14,680,2002,456,707,588,30,82,1044]
 for part in SIX_PARTS:
  var node=d.get_parent().get_node("Krakowska/"+part)
  var local=f.affine_inverse()*node.global_transform
  var inv=local.affine_inverse()
  var replacement=ArrayMesh.new()
  var rooms=part.begins_with("rooms")
  var count=0
  for i in node.mesh.get_surface_count():
   var arr=node.mesh.surface_get_arrays(i)
   var points=arr[Mesh.ARRAY_VERTEX]
   var indices=arr[Mesh.ARRAY_INDEX]
   if indices==null or indices.is_empty():indices=PackedInt32Array(range(points.size()))
   var keep=PackedInt32Array()
   var move={}
   for k in range(0,indices.size(),3):
    var inside=true
    for j in 3:
     if not face_point(local*points[indices[k+j]]):
      inside=false
      break
    if inside:
     count+=1
     if not rooms:continue
     for j in 3:move[indices[k+j]]=true
    for j in 3:keep.append(indices[k+j])
   if keep.is_empty():continue
   for k in move:points[k]=inv*room_point(local*points[k])
   arr[Mesh.ARRAY_INDEX]=keep
   arr[Mesh.ARRAY_VERTEX]=points
   replacement.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
   replacement.surface_set_material(replacement.get_surface_count()-1,node.mesh.surface_get_material(i))
  if count!=expected[SIX_PARTS.find(part)]:
   push_error("Unexpected facade triangle selection "+str([part,count]))
   return false
  cuts[part]=count
  changes.append([node,replacement])
  # Krakowska also creates physical trim on the old lime courses.
  if rooms:continue
  var collisions=0
  for collider in node.find_children("*","CollisionShape3D",true,false):
   if not collider.shape is ConcavePolygonShape3D:continue
   var faces=collider.shape.get_faces()
   var tf=f.affine_inverse()*collider.global_transform
   var cut=0
   for k in range(faces.size()-3,-1,-3):
    if face_point(tf*faces[k]) and face_point(tf*faces[k+1]) and face_point(tf*faces[k+2]):
     for u in 3:faces.remove_at(k)
     cut+=1
   if cut:
    var shape=collider.shape.duplicate() if faces else null
    if shape:shape.set_faces(faces)
    changes.append([collider,shape])
    collisions+=cut
  if collisions:cut_bodies[part]=collisions
  if (part.begins_with("wall") or part.begins_with("lime")) and collisions!=count:
   push_error("E0D4 collision selection "+str([part,count,collisions]))
   return false
 print("TW_MOS six collisions ",JSON.stringify(cut_bodies))
 print("TW_MOS six replacement ",JSON.stringify(cuts))
 for edit in changes:
  if edit[0] is CollisionShape3D:edit[0].shape=edit[1]
  elif edit[1].get_surface_count():edit[0].mesh=edit[1]
  else:edit[0].hide()
 return true

func solid6(x,b,t,z,w,depth,name=""):
 var body=d.barrier(pt(x,(t+b)*.5,z-depth*.5),Vector3(w,t-b,depth))
 body.basis=f.basis
 if name!="":body.name=name
 return body

func shell6():
 box(3.635,-3.092,-.041,1.034,.631,.363,SIX_PLASTER)
 box(3.635,-3.418,-.044,1.056,.062,.409,TRIM6)
 box(SHOP_X,-2.872,-.052,1.106,.215,.366,SIX_PLASTER)
 for s in S:box(GATE_X+s*1.454,-3.037,-.102,.142,.625,.405,SIX_PLASTER)
 # The original eave rises 5 cm towards the east.
 box(L*.5,-.87,-.135,L,3.84,.266,SIX_PLASTER)
 solid6(L*.5,-2.792,1.05,0.,L,.274)
 for segment in [[0.,3.12],[4.15,7.56],[10.34,13.77],[14.87,L]]:
  var x=(segment[0]+segment[1])*.5
  var w=segment[1]-segment[0]
  box(x,-5.43,-.143,w,5.31,.27,SIX_PLASTER)
  solid6(x,-8.09,-2.78,.116,w,.27)
 for row in [[-2.69,.097,.238],[-2.602,.097,.277],[.721,.082,.186],[.813,.115,.294],[.925,.132,.368],[1.017,.063,.425]]:
  box(L*.5,row[0],row[2]*.5-.02,L,row[1],row[2],TRIM6)
 for x in [.2,7.338,10.57,L-.2]:box(x,-.913,.049,.366,3.294,.129,TILE6)
 beam(Vector3(.03,1.083,.362),Vector3(L,1.053,.362),.071,JOINT6,2)
 for x in [.108,L-.11]:
  solid6(x,-6.29,.81,.308,.126,.184)
  beam(Vector3(x,-6.29,.251),Vector3(x,.812,.251),.059,JOINT6,2)
  beam(Vector3(x,.812,.251),Vector3(x,1.064,.362),.057,JOINT6,2)
  for y in [-5.37,-3.02,-.577]:box(x,y,.149,.136,.049,.336,STEEL6,2)

func blossoms(x,y,z,w,fall):
 box(x,y,z,w,.135,.211,TEA)
 var count=ceili(w/.088)
 for i in count:
  var u=(i+.5)/count
  var s=x+(u-.5)*w
  var drop=fall*pow(sin(u*PI),2.)*(.46+.47*pow(sin(u*7.+x),2.))
  var base=y+.126+.048*sin(i*1.7+x)
  for j in range(1+ceili(drop/.103)):
   var p=s+.026*sin(2.9*i+j)
   var h=base-.094*j
   var outer=z+.037+.06*sin(u*PI)+.035*sin(j*1.8+i)
   dot(p,h,outer,.085,Color("3b5431").darkened(.17*(i%3)),.135)
   for k in 3:
    var a=i*2.+j+2.094*k
    dot(p+.049*cos(a),h+.061*sin(a),outer+.079+.009*k,.033+.009*(k%2),TRIM6 if k!=1 else Color("f5f4ee"),.044)

func upper6():
 for x in WINDOWS6:
  for s in S:
   box(x+s*.612,-.911,.083,.167,2.35,.229,TRIM6)
   box(x+s*.513,-.927,.091,.088,2.394,.096,TEA)
   box(x+s*.031,-.924,.091,.049,2.372,.081,TEA)
   box(x+s*.056,-.92,.133,.014,2.36,.017,OAK6)
  for y in [-2.083,-.394,.221]:
   box(x,y,.088,1.103,.098,.091,TEA)
   box(x,y-.025,.139,1.097,.015,.022,OAK6)
  box(x,.298,.08,1.39,.102,.227,TRIM6)
  # Shallow segmental head with a straight soffit, as on IMG_5407.
  for j in 16:
   var a=j/8.-1.
   var b=a+.125
   var va=Vector3(x+.695*a,.494-.145*a*a,.19)
   var vb=Vector3(x+.695*b,.494-.145*b*b,.19)
   var bottom=Vector3(va.x,.343,.19)
   var bottom_b=Vector3(vb.x,.343,.19)
   m.layer(1).quad(f*bottom,f*bottom_b,f*vb,f*va,f.basis.z,TRIM6)
   m.layer(1).quad(f*va,f*vb,f*(vb-Vector3.BACK*.199),f*(va-Vector3.BACK*.199),Vector3.UP,TRIM6)
  box(x,-2.163,.098,1.398,.119,.286,TRIM6)
  box(x,-2.07,.229,1.098,.131,.239,TEA)
  blossoms(x,-2.056,.291,1.065,.488)

func passage6():
 var x=GATE_X
 var b=-5.914
 var spring=-3.341
 # Recessed paired timber leaves. The depth is from the lower ALS returns.
 box(x,-4.571,-.5,2.786,3.546,.122,Color("322821"))
 solid6(x,b-.23,-2.79,-.415,2.78,.116,"MOS_Gate_E0D4")
 solid6(x,b-.221,b,.025,2.78,.515)
 for side in S:
  solid6(x+side*1.436,b-.18,-2.783,.106,.092,.592,"MOS_Jamb_E0D4_"+str(int(side)))
 box(x,b-.098,-.236,2.78,.196,.522,JOINT6)
 for s in S:
  var center=x+s*.694
  box(x+s*1.423,-4.731,-.135,.083,3.406,.625,TILE6)
  for j in 8:
   box(x+s*1.43,b+.162+j*.321,-.125,.103,.304,.626,TILE6)
  for y in [b+.077,b+.762,spring-.123]:box(center,y,-.378,1.381,.101,.105,STEEL6,2)
  for u in S:box(center+u*.631,(b+spring)*.5,-.375,.092,spring-b,.099,STEEL6,2)
  for j in 7:box(center+(j-3)*.164,b+.421,-.406,.154,.567,.087,TEA)
  box(x+s*.113,b+1.062,-.292,.036,.262,.074,GILD,2)
  for slope in S:
   for j in range(-4,7):
    var dx=-.593+j*.288
    var u=maxf(0.,-.59-dx)
    var v=minf(1.184,.59-dx)
    if v-u<.008:continue
    var h=b+1.575
    var z=-.363+slope*.014
    beam(Vector3(center+dx+u,h+slope*(u-.592)*1.31,z),Vector3(center+dx+v,h+slope*(v-.592)*1.31,z),.014,STEEL6,2,6)
 # Continuous shallow arch with an inset soffit and cream face band.
 for j in 32:
  var a=PI*j/32.
  var c=PI*(j+1)/32.
  var p=Vector3(x+1.39*cos(a),spring+.388*sin(a),.177)
  var q=Vector3(x+1.39*cos(c),spring+.388*sin(c),.177)
  var v=Vector3.UP*.135
  var away=Vector3.BACK*.626
  m.layer(1).quad(f*p,f*q,f*(q+v),f*(p+v),f.basis.z,TRIM6)
  m.layer(1).quad(f*p,f*(p-away),f*(q-away),f*q,Vector3.DOWN,TILE6)
  var left=Vector3(p.x,-2.733,-.021)
  var right=Vector3(q.x,-2.733,-.021)
  m.layer(1).quad(f*(p+v),f*(q+v),f*right,f*left,f.basis.z,SIX_PLASTER)
  if j%4==0:beam(Vector3(x,spring,-.404),p-Vector3.BACK*.59-Vector3.UP*.016,.021,STEEL6,2)
 box(x,-2.916,.183,.182,.238,.082,TRIM6)
 box(x,spring,-.375,2.771,.097,.109,STEEL6,2)
 lantern6(x,-3.249,-.041)
 bracket6()

func lantern6(x,y,z):
 if z<0.:
  beam(Vector3(x,y+.168,z),Vector3(x,y+.37,z),.023,STEEL6,2)
 else:
  beam(Vector3(x,y-.123,z-.315),Vector3(x,y-.123,z),.027,STEEL6,2)
 beam(Vector3(x,y-.113,z),Vector3(x,y+.101,z),.084,Color("f9ead1"),1,12)
 for s in S:beam(Vector3(x+s*.092,y-.113,z),Vector3(x+s*.092,y+.111,z),.012,STEEL6,2)
 for band in [[-.134,.061],[-.103,.091],[.111,.143],[.146,.115],[.176,.068],[.201,.021]]:
  var p=Vector3(x,y+band[0],z)
  beam(p-Vector3.UP*.018,p+Vector3.UP*.018,band[1],STEEL6,2,16)
 display_light(x,y-.084,z+.127,1.486,.341)

func bracket6():
 var x=10.724
 var y=-3.076
 box(x,y,.792,.094,.556,.847,STEEL6,2)
 for s in S:
  var h=y+s*.316
  box(x,h,.178,.134,.063,.149,STEEL6,2)
  beam(Vector3(x,h,.173),Vector3(x,h,.667),.019,STEEL6,2)
  m.ring(pt(x,h-s*.099,.297),f.basis.x,.096,.014,STEEL6,2,14)
  m.ring(pt(x,h-s*.078,.479),f.basis.x,.066,.013,STEEL6,2,12)
  m.ring(pt(x+s*.053,y+.096,.79),f.basis.x,.132,.011,GILD,2,22)
  for i in 3:
   var p=Vector3(x+s*.059,y+.098,.796+(i-1)*.056)
   beam(p-Vector3.UP*.052,p+Vector3.UP*(.092-.04*abs(i-1)),.012,GILD,2)
  var panel=Label3D.new()
  panel.text="SOPRANO"
  panel.position=pt(x+s*.062,y-.147,.792)
  panel.basis=f.basis*Basis(Vector3.UP,s*PI*.5)
  panel.font_size=84
  panel.outline_size=0
  panel.modulate=GILD
  panel.pixel_size=.00169
  panel.double_sided=false
  panel.visibility_range_end=32.
  d.add_child(panel)
 box(11.161,-5.562,.198,.303,.332,.06,STEEL6)
 box(11.161,-5.562,.234,.265,.295,.026,Color("c99c39"))
 dot(11.164,-5.529,.252,.049,STEEL6)

func ashlar6(a,b,base,top,z):
 var w=b-a
 var n=ceili(w/.393)
 var rows=roundi((top-base)/.316)
 var h=(top-base)/rows
 box((a+b)*.5,(base+top)*.5,z-.123,w,top-base,.207,JOINT6)
 for i in rows:
  var y=base+h*(i+.5)
  for j in n:
   var col=TILE6.darkened(.012*((j*7+i*2)%4)+(.106 if i==0 else .0))
   box(a+(j+.5)*w/n,y,z-.011,w/n-.003,h-(.019 if y> -5.24 else .005),.044,col)

func menu6(x,right):
 var y=-4.362 if right else -4.223
 box(x,y,.215,.443,.714,.089,TEA)
 box(x,y,.267,.387,.613,.021,Color("f2eadc"))
 for i in 12:
  var a=i/6.-1.
  var rise=.103*(1.-a*a)
  box(x+a*.211,y+.351+rise*.5,.221,.038,rise+.016,.081,TEA)
 if right:
  for i in 4:
   for s in S:box(x+s*.087,y-.182+.063*i,.283,.112,.009,.009,TEA)
  arc(x,y+.14,.29,.066,.077,.008,JOINT6,0.,TAU)
 else:
  for i in 3:
   for j in 3:
    var tone=[TEA,OAK6,JOINT6,TILE6][(i+j*3)%4]
    box(x+(i-1)*.118,y+(j-1)*.191,.283,.102,.127,.013,tone)
    box(x+(i-1)*.118,y+(j-1)*.191-.082,.287,.084,.013,.012,TEA)
 lantern6(x,-3.04,.416)

func shop6():
 for pair in [[10.34,11.62],[13.28,13.77],[14.87,15.355],[17.225,L]]:
  ashlar6(pair[0],pair[1],-6.273,-2.974,.174)
 for display in DISPLAYS:
  var x=display[0]
  var w=display[1]
  var door=x==SHOP_X
  var b=SILL6 if door else -5.336
  var top=-2.974
  for s in S:
   box(x+s*(w*.5-.035),(b+top)*.5,.087,.078,top-b,.093,OAK6)
   box(x+s*(w*.5-.083),(b+top)*.5,.069,.021,top-b,.051,TEA)
  for h in [top-.033,-3.647,b+.039]:box(x,h,.089,w,.079,.102,OAK6)
  if door:continue
  ashlar6(x-w*.5,x+w*.5,-6.273,b,.159)
  blossoms(x,-5.184,.26,w-.021,.048)
  box(x,-5.265,.23,w,.161,.344,TEA)
  solid6(x,-5.351,-5.114,.442,w,.343,"MOS_Box_E0D4_"+str(int(x)))
  for s in S:box(x+s*(w*.5-.032),-5.241,.297,.044,.166,.298,STEEL6,2)
  for h in [-5.306,-5.156]:box(x,h,.432,w,.024,.024,STEEL6,2)
  for j in 9:
   var a=x+(j-4)*w/9.
   arc(a,-5.232,.435,.071,.066,.009,STEEL6,0.,TAU)
   box(a+.072,-5.231,.431,.012,.145,.024,STEEL6,2)
  # Folded cover, about 70 cm projection including the glazed reveal.
  box(x,-3.078,.372,w-.108,.097,.475,TEA)
  beam(Vector3(x-w*.47,-3.141,.607),Vector3(x+w*.47,-3.141,.607),.072,Color("73604b"),1,12)
 for x in [13.52,15.114]:menu6(x,x>SHOP_X)
 var y=-3.743
 box(SHOP_X,y,.143,1.085,.211,.085,Color("ce9b68"))
 plaque(SHOP_X,y+.014,.191,"SOPRANO",.118,TEA)
 for s in S:
  arc(SHOP_X+s*.459,y,.195,.041,.039,.006,TEA,0.,TAU)
  box(SHOP_X+s*.426,-4.913,.128,.057,2.104,.056,OAK6)
 d.box(pt(SHOP_X,-4.682,.062),Vector3(.833,1.595,.042),d.panes[0],f.basis.get_euler().y)
 box(SHOP_X,SILL6+.286,.113,1.021,.535,.072,OAK6)
 box(SHOP_X,SILL6+.318,.156,.835,.251,.032,TEA)
 box(SHOP_X,SILL6+.318,.174,.788,.208,.032,Color("a96e46"))
 box(SHOP_X,-3.92,.109,.87,.121,.09,OAK6)
 box(SHOP_X-.393,-4.81,.171,.033,.194,.04,GILD,2)
 box(SHOP_X-.34,-4.782,.218,.153,.034,.046,GILD,2)
 box(SHOP_X,SILL6-.141,.156,1.149,.266,.518,Color("716860"))
 box(SHOP_X,SILL6-.007,.241,1.077,.014,.31,STEEL6)
 solid6(SHOP_X,SILL6-.244,SILL6,.415,1.149,.518)
 var h=-3.832-SILL6
 solid6(SHOP_X,SILL6,-2.767,.129,1.1,.246,"MOS_Entry_E0D4")
 d.entrance_points["E0D4"].append([pt(SHOP_X,SILL6+h*.5,.129),f.basis.z,f.basis.x,h])

func east6():
 # The recessed opening is in the ground scan. No evidence for a tenant name.
 for pair in [[0.,1.1],[2.688,3.12],[4.15,7.56]]:
  ashlar6(pair[0],pair[1],-6.131,-2.991,.146)
 var x=1.894
 ashlar6(1.1,2.688,-6.131,-5.312,.122)
 for s in S:
  box(x+s*.759,-4.159,.075,.082,2.39,.098,TEA)
  box(3.635+s*.529,-4.733,-.059,.066,2.76,.412,TILE6)
 for y in [-5.302,-3.621,-3.024]:box(x,y,.078,1.588,.082,.107,TEA)
 box(x,-4.152,.064,.061,2.357,.053,TEA)
 box(3.635,-4.564,-.289,1.03,3.571,.093,TEA)
 box(3.635,-4.299,-.206,.832,1.717,.078,Color("495350"))
 for y in [-3.65,-5.032]:box(3.635,y,-.149,.872,.063,.071,TEA)
 box(3.927,-4.84,-.095,.046,.265,.066,GILD,2)
 box(3.635,-5.936,-.028,1.031,.252,.46,JOINT6)
 solid6(3.635,-6.037,-2.783,-.151,1.03,.168,"MOS_Shop_E0D4")
 solid6(3.635,-6.121,-5.81,.202,1.029,.452)


static func gate_profile(space):
 var axis=Vector3(-17.09,0.,-6.82).normalized()
 var tr=Transform3D(Basis(axis,Vector3.UP,axis.cross(Vector3.UP)),Vector3(-204.85,0.,57.75))
 # The original cadastral midpoint is now in a recess. Require both
 # returns and the actual gate at three heights, including the lintel.
 for x in [7.28,7.88,9.2,10.05,10.58]:
  for y in [-5.48,-4.36,-2.496]:
   var gate=x>7.56 and x<10.34 and y< -2.79
   var z=-.415 if gate else .116 if y< -2.79 else 0.
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(tr*Vector3(x,y,.556),tr*Vector3(x,y,-.55)))
   if not hit or hit.position.distance_to(tr*Vector3(x,y,z))>.002:
    push_error("Gate plane "+str([x,y,z,hit]))
    return false
   if gate and hit.collider.name!="MOS_Gate_E0D4":return false
 for side in [-1.,1.]:
  for z in [-.349,-.182,-.049]:
   var p=Vector3(GATE_X,-4.414,z)
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(tr*p,tr*(p+Vector3.RIGHT*side*1.6)))
   if not hit or hit.position.distance_to(tr*(p+Vector3.RIGHT*side*1.39))>.002:
    push_error("Gate jamb "+str([side,z,hit]))
    return false
 return true

func check6(city):
 d=city
 align()
 var space=d.get_world_3d().direct_space_state
 if not gate_profile(space):
  push_error("Invalid courtyard gate profile")
  return false
 var query=PhysicsShapeQueryParameters3D.new()
 var capsule=CapsuleShape3D.new()
 capsule.radius=.38
 capsule.height=1.76
 query.shape=capsule
 var walls=0
 var walks=0
 for i in 90:
  var x=.281+i*.2
  var floor_hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(pt(x,-4.,.971),pt(x,-8.,.971)))
  if not floor_hit or not str(floor_hit.collider.name).begins_with("sidewalk"):
   push_error("E0D4 walk "+str([x,floor_hit]))
   return false
  query.transform=Transform3D(Basis.IDENTITY,floor_hit.position+Vector3.UP*.976)
  for s in S:
   query.motion=f.basis.x*s*.2
   if space.intersect_shape(query,1) or space.cast_motion(query)[0]<.999:
    push_error("E0D4 blocked "+str([x,s]))
    return false
   walks+=1
  for y in [-5.52,-4.188,-3.014,-1.246]:
   var z=.116
   if y> -2.78:z=0.
   elif x>3.12 and x<4.15:z=-.151
   elif x>7.56 and x<10.34:z=-.415
   elif x>13.77 and x<14.87:z=.129
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(pt(x,y,.65),pt(x,y,-.791)))
   if not hit or hit.position.distance_to(pt(x,y,z))>.003:
    push_error("E0D4 depth "+str([x,y,z,hit]))
    return false
   walls+=1
 var projections=0
 for obstruction in [[.108,-4.41,.308],[L-.11,-4.41,.308],[12.45,-5.22,.442],[16.29,-5.22,.442]]:
  for delta in [-.034,0.,.034]:
   var p=pt(obstruction[0]+delta,obstruction[1],obstruction[2])
   var out=f.basis.z
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+out*.52,p-out*.14))
   if not hit or hit.position.distance_to(p)>.003:return false
   projections+=1
 var steps=[]
 for door in [[3.635,.202,-5.81],[GATE_X,.025,-5.914],[SHOP_X,.415,SILL6]]:
  for side in [-.224,0.,.224]:
   var x=door[0]+side
   var from=pt(x,-5.36,door[1]-.065)
   var at=space.intersect_ray(PhysicsRayQueryParameters3D.create(from,from-Vector3.UP*1.1))
   var p=pt(x,-5.36,door[1]+.163)
   var floor_hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p,p-Vector3.UP*1.1))
   if not at or not floor_hit or absf(at.position.y-door[2])>.002:
    push_error("E0D4 sill "+str([x,at,floor_hit]))
    return false
   steps.append(snappedf(at.position.y-floor_hit.position.y,.001))
 print("TW_MOS six projections ",projections)
 print("TW_MOS six profile ",walls," ",walks," 21 ",JSON.stringify(steps))
 return true
