extends RefCounted

# Reference and projection assumptions in docs/v660/basteja-walowa.md.
# Local +Z points away from Wałowa. All distances in metres from the drum origin.
const EAVE=9.51
const RADIUS=4.51
const RISE=3.96
const SEAMS=32

static func band(st,angle,step,r0,h0,r1,h1,tint):
 var axis=Vector3(sin(angle),0,cos(angle))
 var next=Vector3(sin(angle+step),0,cos(angle+step))
 var a=axis*r0+Vector3.UP*h0
 var b=axis*r1+Vector3.UP*h1
 var c=next*r1+Vector3.UP*h1
 var d=next*r0+Vector3.UP*h0
 st.set_color(tint.srgb_to_linear())
 for p in [a,b,c,a,c,d]:st.add_vertex(p)

static func finish(st,body,center,title,metal,rough):
 st.generate_normals()
 var node=MeshInstance3D.new()
 node.name=title
 var mat=StandardMaterial3D.new()
 mat.vertex_color_use_as_albedo=true
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 mat.metallic=metal
 mat.roughness=rough
 node.mesh=st.commit()
 node.material_override=mat
 node.position=center
 body.add_child(node)

static func roof(st):
 var step=TAU/SEAMS
 var ridge=EAVE+RISE
 var edge=Color("44362e")
 var fold=Color("30474a")
 var ball=Color("866638")
 var shades=["607d7e","527575","5e7978","546d73","6b8380","577476","537173"]
 # The rolled eave, radial folds and staggered horizontal laps share
 # boundaries with the sheet metal. No coplanar strips at a distance.
 for i in SEAMS:
  var a=step*i
  band(st,a,step,4.25,EAVE-.103,RADIUS,EAVE-.064,edge)
  band(st,a,step,RADIUS,EAVE-.064,RADIUS,EAVE,fold)
  var cuts=[0.,.236+.058*(i%2),.521+.047*(i%2),.804,1.]
  for j in 4:
   var lo=cuts[j]
   var hi=cuts[j+1]
   var r0=lerpf(RADIUS,.095,lo)
   var r1=lerpf(RADIUS,.095,hi)
   var h0=EAVE+RISE*lo
   var h1=EAVE+RISE*hi
   var tint=Color(shades[(3*i+floori(i/3.))%7]).darkened(.022*((i+j*3)%4))
   band(st,a,step,r0,h0,r1,h1,tint)
   if j<3:band(st,a,step,r1+.023,h1-.012,r1,h1+.012,fold)
  # Upright folded ribs extend along the actual slope to the cap.
  var dir=Vector3(sin(a),0,cos(a))
  var tangent=Vector3(dir.z,0,-dir.x)
  var start=dir*RADIUS+Vector3.UP*EAVE
  var end=dir*.095+Vector3.UP*ridge
  var profile=[[-.023,-.006],[-.008,.052],[.008,.052],[.023,-.006]]
  for k in 3:
   var l=tangent*profile[k][0]+Vector3.UP*profile[k][1]
   var r=tangent*profile[k+1][0]+Vector3.UP*profile[k+1][1]
   st.set_color((Color("88938a") if k==1 else fold).srgb_to_linear())
   for p in [start+l,end+l*.36,end+r*.36,start+l,end+r*.36,start+r]:st.add_vertex(p)
  # Turned collar, gilded sphere and needle.
  var crown=[[.173,-.08],[.112,.16],[.073,.19],[.058,.67],[.1,.71],[.086,.764]]
  for j in 9:
   var t=lerpf(-1.22,1.22,j/8.)
   crown.append([.184*cos(t),.951+.184*sin(t)])
  crown.append_array([[.045,1.15],[.027,2.295],[.062,2.323],[.006,2.55]])
  for j in range(1,crown.size()):
   var u=crown[j-1]
   var v=crown[j]
   band(st,a,step,u[0],ridge+u[1],v[0],ridge+v[1],ball if j>=6 and j<=14 else fold)

static func embrasure(st,angle,height,length,key):
 var turn=Basis(Vector3.UP,angle)
 var radius=4.13-(height-1.865)*.08/7.61
 var contour=[Vector2(-.063,length),Vector2(.063,length)]
 if key:
  for i in 17:
   var t=lerpf(1.11,-PI-1.11,i/16.)
   contour.append(Vector2(.142*cos(t),.142*sin(t)))
 else:contour.append_array([Vector2(.063,0.),Vector2(-.063,0.)])
 var axis=Vector2(0.,.043)
 for i in contour.size():
  var a=contour[i-1]
  var b=contour[i]
  var u=a+Vector2(signf(a.x)*.046,.048 if a.y>.3 else -.034)
  var v=b+Vector2(signf(b.x)*.046,.048 if b.y>.3 else -.034)
  var depth=.012
  # A dark inset face and a chamfer catching light on one side.
  for p in [axis,a,b,a,u,v,a,v,b]:
   var rim=p==u or p==v
   st.set_color(Color("79503c" if rim else "180f0b").srgb_to_linear())
   st.add_vertex(turn*Vector3(p.x,height+p.y,radius-.0105*p.y+( .049 if rim else depth)))

static func build(body,center):
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 st.set_smooth_group(-1)
 roof(st)
 finish(st,body,center,"StandingCopper",.32,.56)
 st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 st.set_smooth_group(-1)
 # Visible arc only. The rear elevation is not visible in the references.
 for level in [[16,.183,7.99,.757,false],[10,.021,5.72,.791,true],[8,.396,2.612,.72,true]]:
  for j in range(-4,5):
   var theta=level[1]+TAU*j/level[0]
   if absf(theta)<1.53:embrasure(st,PI+theta,level[2],level[3],level[4])
 finish(st,body,center,"LoopHoles",.0,.95)
