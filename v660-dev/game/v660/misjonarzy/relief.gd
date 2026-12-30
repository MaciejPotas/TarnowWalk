extends Node3D
# Profile-cut oak and polychrome relief. Measurements in each source's pixels.
# Local relief depth, independent of the camera. See ATTRIBUTION.md.
var sheet
var dims
var sx
var sy
var ox
var oy

func setup(id,cx,bottom,scale_x,scale_y):
 var img=Image.new()
 var data=FileAccess.get_file_as_bytes("res://v660/misjonarzy/altar%d."%id+("png" if id==38 else "jpg"))
 var status=img.load_png_from_buffer(data) if id==38 else img.load_jpg_from_buffer(data)
 if status!=OK:
  push_error("Missing reredos artwork")
  return
 dims=Vector2(img.get_size())
 img.generate_mipmaps()
 var texture=ImageTexture.create_from_image(img)
 sheet=StandardMaterial3D.new()
 sheet.albedo_texture=texture
 sheet.cull_mode=BaseMaterial3D.CULL_DISABLED
 sheet.roughness=.59
 sheet.emission_enabled=true
 sheet.emission_texture=texture
 sheet.emission=Color.BLACK
 sheet.emission_energy_multiplier=.103
 sheet.metallic_specular=.18
 ox=cx
 oy=bottom
 sx=scale_x
 sy=scale_y

func point(x,y,d):
 return Vector3((x-ox)*sx,(oy-y)*sy,d)

# Crown height follows the control points of the carved silhouette.
# Each elliptical lobe follows a head, mantle or projecting fold.
func panel(outline,floor_px,front,depth,forms=[]):
 var art=SurfaceTool.new()
 art.begin(Mesh.PRIMITIVE_TRIANGLES)
 var top=[]
 var bot=[]
 var rows=50 if forms else 5
 var previous=[]
 for i in range(1,outline.size()):
  var x0=outline[i-1][0]
  var x1=outline[i][0]
  var count=max(1,ceili(abs(x1-x0)/4.))
  for j in range(0 if i==1 else 1,count+1):
   var u=float(j)/count
   var x=lerpf(x0,x1,u)
   var y0=lerpf(outline[i-1][1],outline[i][1],u)
   var col=[]
   for k in rows+1:
    var y=lerpf(y0,floor_px,float(k)/rows)
    var z=front
    for f in forms:
     var a=(x-f[0])/f[2]
     var b=(y-f[1])/f[3]
     z+=f[4]*sqrt(max(0.,1.-a*a-b*b))*(.96+.04*cos(a*14.))
    var v=[point(x,y,z),Vector2(x,y)/dims]
    col.append(v)
    if k>0 and previous:
     for node in [previous[k-1],v,previous[k],previous[k-1],col[k-1],v]:
      art.set_uv(node[1])
      art.add_vertex(node[0])
   top.append(col[0][0])
   bot.append(col[rows][0])
   previous=col
 art.generate_normals()
 art.index()
 var face=MeshInstance3D.new()
 face.mesh=art.commit()
 face.material_override=sheet
 add_child(face)
 var back=SurfaceTool.new()
 back.begin(Mesh.PRIMITIVE_TRIANGLES)
 back.set_smooth_group(-1)
 for i in range(1,top.size()):
  var a=top[i-1]
  var b=top[i]
  var c=bot[i]
  var d=bot[i-1]
  var e=Vector3(a.x,a.y,front-depth)
  var f=Vector3(b.x,b.y,front-depth)
  var g=Vector3(c.x,c.y,front-depth)
  var h=Vector3(d.x,d.y,front-depth)
  for v in [a,e,f,a,f,b,c,g,h,c,h,d,e,h,g,e,g,f]:
   back.add_vertex(v)
  if i==1:
   for v in [a,d,h,a,h,e]:back.add_vertex(v)
  if i==top.size()-1:
   for v in [b,f,g,b,g,c]:back.add_vertex(v)
 back.generate_normals()
 var body=MeshInstance3D.new()
 body.mesh=back.commit()
 var mat=StandardMaterial3D.new()
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 mat.albedo_color=Color("4a251b")
 body.material_override=mat
 add_child(body)

func family():
 setup(41,250,823,.0101,.00996)
 # Predella, Last Supper, tabernacle, gilded wings.
 panel([[25,716],[475,716]],820,.61,.99,[[251,772,79,31,.047]])
 panel([[40,504],[459,504]],708,.236,.74,[[81,622,39,62,.051],[414,621,35,62,.056]])
 panel([[182,520],[211,453],[250,412],[288,453],[317,520]],708,.53,.27,[[250,640,45,91,.115]])
 for side in [-1,1]:
  var x=250+side*152
  panel([[x-46,298],[x-44,202],[x-16,162],[x,123],[x+22,170],[x+39,217],[x+43,321]],503,.137,.51,[[x,313,28,44,.17],[x,402,41,95,.247],[x,363,39,21,.063]])
  var a=250+side*94
  panel([[a-12,237],[a,190],[a+12,237]],496,.281,.52,[[a,298,11,38,.061]])
  panel([[x-32,148],[x-23,74],[x,17],[x+20,62],[x+31,148]],166,.064,.38)
 panel([[161,232],[178,179],[215,130],[250,63],[283,124],[321,179],[337,232]],459,.07,.63,[
  [203,275,16,24,.131],[201,366,33,78,.231],[196,339,20,47,.116],
  [284,274,16,24,.17],[291,362,34,81,.215],[305,353,16,61,.083],
  [247,323,14,18,.24],[247,388,26,66,.31],[246,363,37,13,.137]])
 panel([[163,453],[337,453]],504,.252,.71)
 panel([[204,482],[249,380],[294,482]],594,.546,.52,[[250,482,29,77,.128]])

func rosary():
 setup(38,165,684,.0172,.0139)
 panel([[49,579],[286,579]],680,.19,.61)
 panel([[72,428],[80,390],[96,354],[127,325],[161,303],[190,318],[214,336],[246,387],[259,423]],584,.085,.504,[
  [170,411,15,21,.152],[161,465,29,47,.24],[152,439,15,27,.175],
  [134,492,18,49,.169],[198,495,17,48,.162]])
 panel([[131,297],[141,246],[164,205],[193,252],[198,296]],323,.043,.432)
 for x in [61,276]:
  panel([[x-11,465],[x,433],[x+10,463]],576,.17,.48)
 panel([[172,576],[199,529],[223,575]],679,.473,.315,[[199,597,24,51,.1]])

func joseph():
 setup(39,246,568,.0147,.0145)
 panel([[168,420],[330,420]],563,.27,.68,[[249,523,29,37,.09]])
 panel([[123,419],[373,419]],456,.36,.91)
 panel([[141,309],[152,285],[175,252],[201,291],[205,232],[248,156],[293,224],[294,293],[320,254],[346,299],[354,317]],420,.16,.649,[
  [247,316,12,15,.171],[250,361,22,44,.215],[258,325,11,22,.171]])
 panel([[205,154],[247,56],[288,154]],225,.055,.52)

func anthony():
 setup(37,332,838,.00945,.00982)
 panel([[114,662],[266,640],[390,640],[543,662]],830,.221,.7,[[328,726,66,79,.077]])
 panel([[109,540],[180,393],[231,456],[242,369],[331,159],[422,364],[430,456],[476,391],[551,534]],666,.12,.646,[
  [183,498,18,21,.124],[186,578,31,76,.194],[476,500,18,22,.13],[477,578,29,78,.21],
  [338,406,20,27,.165],[333,521,42,99,.246],[314,429,22,44,.266]])
