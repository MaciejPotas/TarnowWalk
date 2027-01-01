extends Node3D
# Ground positions and scales come from the original OSM scene instances.
# The scene keeps all of its collision objects, summer leaves and autumn tints.
const Geo=preload("res://v660/models.gd")
const S=[-1.,1.]
const BARK=Color("645344")
const WOOD=Color("594941")
const SNOW=Color("ccd7de")
var rng=RandomNumberGenerator.new()
var original=[]
var library={}
var avenue=[]
var avenue_bases=[]
var avenue_scale=[]
var climate
var previous=-1
var replacement=[]
var geo
var bark_shader=Shader.new()
var camera_crowns=[]

static func build(world,d,loader=null):
 var started=Time.get_ticks_msec()
 var garden=new()
 garden.name="WinterTrees"
 d.add_child(garden)
 garden.add_to_group("chase_canopies")
 garden.set_process(false)
 await garden.populate(world,d.a,loader)
 if loader:await loader.stage(89,"Świerki i nasadzenia")
 await garden.frost_spruces(d,loader)
 await garden.settle(d,loader)
 if loader and loader.budget_spent():await loader.stage(90,"Latarnie Krakowskiej")
 garden.set_process(true)
 garden.move_lamp(world,d)
 garden.geo=null
 print("WINTER_TREES_MS ",Time.get_ticks_msec()-started)
 if loader:await loader.stage(90,"Łączenie elementów zabudowy")

func _process(_dt):
 var season=climate.last_season
 if previous==season:return
 previous=season
 if seasonal_canopy:
  seasonal_canopy.visible=season!=2
  meadow.set_shader_parameter("season",season)
  foliage.set_shader_parameter("autumn",season==1)
  riparian_bark.set_shader_parameter("frost",season==2)
 if not replacement.is_empty():replacement[0].mesh=replacement[2 if season==2 else 1]
 for mesh in original:
  mesh.visible=season!=2
 visible=season==2

func populate(world,weather,loader=null):
 climate=weather
 bark_shader.code="""shader_type spatial;
 varying vec3 v;
 float hash3(vec3 p){
  p=fract(p*vec3(.1131,.0937,.1371));
  p+=dot(p,p.yzx+17.71);
  return fract((p.x+p.z)*p.y);
 }
 float n(vec3 p){
  vec3 c=floor(p);
  vec3 a=fract(p);
  a=a*a*(3.-2.*a);
  return mix(mix(mix(hash3(c),hash3(c+vec3(1.,0.,0.)),a.x),
  mix(hash3(c+vec3(0.,1.,0.)),hash3(c+vec3(1.,1.,0.)),a.x),a.y),
  mix(mix(hash3(c+vec3(0.,0.,1.)),hash3(c+vec3(1.,0.,1.)),a.x),
  mix(hash3(c+vec3(0.,1.,1.)),hash3(c+vec3(1.)),a.x),a.y),a.z);
 }
 void vertex(){v=VERTEX;}
 void fragment(){
  vec3 p=v*vec3(53.,6.4,53.);
  float grain=n(p+1.6*n(v*6.));
  float ridges=n(p*2.9);
  float mask=smoothstep(.18,.75,grain*.71+ridges*.29);
  float detail=1.-smoothstep(.2,1.8,length(fwidth(p)));
  vec3 base=COLOR.rgb;
  if(base.g<.65){
   float tone=mix(.81,1.17,mask);
   base*=mix(1.,tone,detail);
   base+=vec3(.048,.051,.041)*smoothstep(.61,.882,n(v*vec3(11.,9.,11.)))*detail;
  }
  ALBEDO=pow(base,vec3(2.2));
  ROUGHNESS=.947;
 }
 """
 for item in world.find_children("*","MeshInstance3D",true,false):
  if not (item.name.begins_with("Tree OSM") or item.name.begins_with("Linden")):continue
  if not item.is_visible_in_tree() or not item.mesh:continue
  if item.name=="Linden 9228493124":continue
  var mat=item.mesh.surface_get_material(0)
  if not mat or mat.resource_name.to_lower()!="bark":continue
  var index=posmod(hash(item.name),6)
  var id="Street%d"%index
  if not library.has(id):
   if loader:await loader.stage(88,"Korony lip")
   library[id]=linden(index)
   var material=ShaderMaterial.new()
   material.shader=bark_shader
   library[id]["Trunk"].surface_set_material(0,material)
  original.append(item)
  var pose=item.global_transform
  var hsh=posmod(hash(item.name+"w"),51)
  var h=.903+posmod(hash(item.name+"h"),42)*.008
  pose.basis=pose.basis.scaled_local(Vector3(.811+hsh*.009,h,.87+hsh*.006))
  place(library[id],pose,"Tilia_"+str(original.size()))
 original_spruce(world.get_node("Krakowska"))
 var old=await krakowska(world.get_node("Krakowska"),loader)
 _process(0.)
 print("WINTER_TREES street=",original.size()," avenue=",old," regional_shapes=",library.size())

func place(parts,pose,title):
 var root=Node3D.new()
 root.name=title
 add_child(root)
 root.global_transform=pose
 for name0 in parts:
  var tree=MeshInstance3D.new()
  tree.name=name0
  tree.mesh=parts[name0]
  tree.visibility_range_end=196. if name0=="Trunk" else (87. if name0=="Twigs" else 45.)
  tree.visibility_range_end_margin=7.
  if name0!="Trunk":tree.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  root.add_child(tree)

func rnd(a,b):return rng.randf_range(a,b)
func radial(angle):
 return Vector3(cos(angle),0.,sin(angle))

# A tapered woody segment. Joints are overlapped by a fraction of their
# radius so a bent growth path has no exposed ring or disconnected twig.
func stem(p,q,r,t,c:Color,ribs=5,ice=false):
 var dir=(q-p).normalized()
 var u=dir.cross(Vector3.UP if absf(dir.y)<.927 else Vector3.FORWARD).normalized()
 var v=dir.cross(u)
 var side=geo.layer(1)
 var next=p-dir*r*.291
 var end=q+dir*t*.314
 var a=u
 for i in ribs:
  var theta=TAU*(i+1)/ribs
  var b=u*cos(theta)+v*sin(theta)
  var lit=(a+b).normalized()
  var color0=c.darkened(.051*(i%3))
  if ice and lit.y>.534:color0=SNOW.darkened(.087*(i%2))
  side.quad(next+a*r,end+a*t,end+b*t,next+b*r,lit,color0,[a,a,b,b])
  a=b

func shoot(p,vector,r,depth):
 var q=p+vector
 var lateral=vector.cross(Vector3.UP).normalized()
 var point=p.lerp(q,rnd(.393,.613))+lateral*vector.length()*rnd(-.19,.166)
 var hue=WOOD.lightened(rnd(.0,.091))
 stem(p,point,r,r*.767,hue,4)
 stem(point,q,r*.767,r*.496,hue,4)
 if depth>0:
  for s in S:
   var dir=vector.rotated(Vector3.UP,s*rnd(.498,1.336))
   dir+=lateral*s*vector.length()*rnd(.163,.376)
   dir.y+=rnd(-.091,.084)
   shoot(q if s>0 else point.lerp(q,.317),dir.normalized()*vector.length()*rnd(.496,.794),r*.568,depth-1)

func fan(base,ray,scale):
 geo.group="Twigs"
 var v=ray.normalized()
 var axis=v.cross(Vector3.UP).normalized()
 var elbow=base+scale*(v*.213+axis*rnd(-.171,.177))
 stem(base,elbow,.019*scale,.015*scale,WOOD,5)
 for s in S:
  var aim=ray.normalized().rotated(Vector3.UP,rnd(.42,1.368)*s)+axis*.271*s+Vector3.UP*rnd(.081,.557)
  var q=elbow+aim.normalized()*scale*rnd(.179,.471)
  stem(elbow,q,.014*scale,.008*scale,BARK,4)
  geo.group="Tips"
  if free_root:buds.append([q,aim.normalized()])
  shoot(q,aim.normalized()*scale*rnd(.189,.371),.009*scale,2)
  geo.group="Twigs"

func linden(index):
 rng.seed=720680+index*139
 geo=Geo.new()
 geo.group="Trunk"
 var twist=rnd(-.09,.098)
 var lean=radial(rnd(0.,TAU))*rnd(.016,.119)
 var p=Vector3.DOWN*.236
 var r=.213
 var start=[]
 # Stems in the sheltered high street are pollarded. Waterside trees
 # branch lower, with a larger difference between exposed and lee sides.
 var habit=(index-8)%5
 var basal=1.
 var radial_growth=1.
 var vertical=1.
 var bend=Vector3.ZERO
 if free_root:
  basal=[.72,1.19,.97,.88,.62][habit]
  radial_growth=[1.49,.89,1.14,1.37,1.54][habit]
  vertical=[.86,1.41,1.2,1.05,1.12][habit]
  bend=radial(rnd(0.,TAU))*[.21,.32,.61,.087,.43][habit]
 for k in 12:
  var q=lean*k/11.+Vector3.UP*(.09+.237*k)+radial(.695*k)*.012
  if free_root:
   q.y*=basal
   q+=bend*(k/11.)*(k/11.)
  var radius=.132-.037*k/11.+(.06 if k==0 else .0)
  stem(p,q,r,radius,BARK,14)
  p=q
  start.append(p)
  r=radius
 for k in 7:
  var dir=radial(k*2.398)
  stem(start[1],dir*rnd(.234,.387)+Vector3.DOWN*.149,.089,.017,BARK,7)
 for k in 11:
  var n=radial(2.398*k+index*.8)
  var tangent=n.cross(Vector3.UP)
  var anchor=start[7+k%5]
  var top=anchor+n*rnd(.622,1.389)+Vector3.UP*rnd(1.251,2.273)
  if free_root:
   var mult=1.+n.dot(bend)*.49
   top=anchor+(top-anchor)*Vector3(radial_growth*mult,vertical,radial_growth*mult)
   top.y+=rnd(-.384,.279)
   if habit==0 or habit==3:
    top.y-=.3
    if k%4==0:top.y+=1.17
   elif habit==1 and k%3==1:
    top+=Vector3.UP*.775-n*.464
   if habit==4 and k<6:top.y-=.54
  if k>7:top+=Vector3.UP*.343
  var elbow=anchor.lerp(top,.376)+n*.176+tangent*rnd(-.253,.228)
  if free_root:
   elbow+=n*rnd(-.19,.363)+Vector3.UP*rnd(-.31,.32)
  var shoulder=elbow.lerp(top,.438)+tangent*twist-Vector3.UP*.062
  if free_root:shoulder+=tangent*rnd(-.31,.436)+n*rnd(.02,.31)
  geo.group="Trunk"
  var tone=BARK.lightened(rnd(0.,.068))
  stem(anchor,elbow,.069,.056,tone,8,k%4==0)
  stem(elbow,shoulder,.057,.044,tone,7,k%2==0)
  stem(shoulder,top,.044,.023,tone,6,k%3==1)
  for s in S:
   var src=elbow if s<0. else shoulder
   var dir=n.rotated(Vector3.UP,s*rnd(.427,1.042))
   var target=src+dir*rnd(.307,.751)+Vector3.UP*rnd(.416,.932)
   if free_root:target+=dir*rnd(.04,.561)+Vector3.UP*rnd(-.43,.31)
   var mid=src.lerp(target,.493)+n*.112-Vector3.UP*rnd(.0,.163)
   geo.group="Trunk"
   stem(src,mid,.037,.024,tone,6,true)
   stem(mid,target,.025,.014,tone,5)
   fan(target,target-mid,rnd(.83,1.104))
   fan(mid,dir+Vector3.UP*rnd(.126,.668),.793)
  fan(top,top-shoulder,1.04)
  fan(shoulder,tangent+Vector3.UP*.954,.867)
 geo.group="Twigs"
 if free_root:leaves()
 else:tree_pit()
 return geo.bake()


# Recover legacy Krakowska branch anchors from its surveyed crowns.
# Each cone in landscape650.py has six vertical edges, H=2.52s, base
# radius 1.56s and crown radius .58s. Require agreement of at least five
# separately oriented crown centres before adding a tree's twig geometry.
func krakowska(region,loader=null):
 var centers={}
 for source in region.find_children("foliage650_*","MeshInstance3D",true,false):
  if not source.mesh or not source.visible:continue
  var arr=source.mesh.surface_get_arrays(0)
  var pos=arr[Mesh.ARRAY_VERTEX]
  var tri=arr[Mesh.ARRAY_INDEX]
  if tri==null or tri.is_empty():tri=PackedInt32Array(range(pos.size()))
  for j in range(0,tri.size(),3):
   for k in 3:
    var lo=pos[tri[j+k]]
    var hi=pos[tri[j+(k+1)%3]]
    if lo.y>hi.y:
     var tmp=lo
     lo=hi
     hi=tmp
    var sz=(hi.y-lo.y)/2.52
    if sz<.726 or sz>1.409:continue
    var h=Vector3(hi.x-lo.x,0.,hi.z-lo.z)
    if absf(h.length()-.98*sz)>.009:continue
    var center=source.global_transform*(lo+h*(1.56/.98)+Vector3.UP*.92*sz)
    var key=Vector3i((center*20.).round())
    if not centers.has(key):centers[key]=[center,sz]
    break
 var votes={}
 for rec in centers.values():
  var point=rec[0]
  var sz=rec[1]
  for i in 7:
   for j in 7:
    var n=radial(-(2.39*i+j))
    var anchor=point-sz*(n*(1.64+.29*(i%3))+Vector3.UP*(4.5+.33*i))
    var key=Vector3i((anchor*4.).round())
    if not votes.has(key):votes[key]=[anchor,sz,j,{}]
    votes[key][3][i]=true
 var count=0
 for rec in votes.values():
  if rec[3].size()<5:continue
  var p=rec[0]
  avenue_bases.append(p)
  avenue_scale.append(rec[1])
  var scale0=rec[1]
  var angle=rec[2]
  var size_id=roundi(scale0*1000.)
  var id="Avenue%d"%size_id
  if not library.has(id):
   if loader and loader.budget_spent():await loader.stage(88,"Aleje Krakowskiej")
   library[id]=road_crown(scale0)
  place(library[id],Transform3D(Basis(Vector3.UP,float(angle)),p),"Avenue_%d"%count)
  count+=1
  if count<7:print("TW_AVENUE ",p," ",scale0," ",angle)
 print("TREE_CROWNS ",centers.size()," ",count)
 if loader:await loader.stage(89,"Zieleń uliczna")
 pits(region)
 if loader:await loader.stage(89,"Drzewa przy chodnikach")
 isolate_crowns(region,centers.values())
 return count

# Each measured crown in landscape650.py is a closed six-sided top
# with twelve side triangles and four cap triangles. Keep every other
# face of the original batch, including nearby hedges and flower beds.
func isolate_crowns(region,observed):
 var memberships={}
 var samples=[]
 var matched={}
 var accepted=PackedByteArray()
 # One tree has seven crowns. Use the actual triangle locations of each
 # cone rather than estimating them from the common branch angle.
 for point in observed:
  var duplicate=false
  var anchor=point[0]
  for earlier in samples:
   if earlier[0].distance_squared_to(anchor)<.00001:
    duplicate=true
    break
  if duplicate:continue
  var id=samples.size()
  samples.append(point)
  matched[id]=[0,0,0]
  var sz=point[1]
  for j in 6:
   var ray=radial(j*TAU/6.)
   for ring in 2:
    var radius=1.56 if ring==0 else .58
    var y0=-.92 if ring==0 else 1.6
    var vertex0=anchor+sz*(ray*radius+Vector3.UP*y0)
    # The legacy buffer stores single precision. Look up all bins
    # touched by a two-millimetre neighbourhood of each predicted vertex.
    var token=[vertex0,id,1<<(j+6*ring)]
    for x in S:
     for y in S:
      for z in S:
       var key=Vector3i((vertex0*64.+Vector3(x,y,z)*.146).round())
       memberships[key]=token
 var ready=[]
 for src in region.find_children("foliage650_*","MeshInstance3D",true,false):
  if not src.mesh or not src.visible or src.mesh.get_surface_count()!=1:continue
  var arrays=src.mesh.surface_get_arrays(0)
  var pos=arrays[Mesh.ARRAY_VERTEX]
  var idx=arrays[Mesh.ARRAY_INDEX]
  if idx==null or idx.is_empty():idx=PackedInt32Array(range(pos.size()))
  var flags=[]
  flags.resize(pos.size())
  for i in pos.size():
   var p=src.global_transform*pos[i]
   var key=Vector3i((p*64.).round())
   if memberships.has(key) and memberships[key][0].distance_squared_to(p)<.000005:
    flags[i]=memberships[key]
  var marks=PackedInt32Array()
  for i in range(0,idx.size(),3):
   var a=flags[idx[i]]
   var b=flags[idx[i+1]]
   var c=flags[idx[i+2]]
   var claim=-1
   if a!=null and b!=null and c!=null and a[1]==b[1] and a[1]==c[1]:
    var bits=a[2]|b[2]|c[2]
    var candidate=matched[a[1]]
    if bits>63 and a[2]!=b[2] and b[2]!=c[2] and a[2]!=c[2]:
     claim=a[1]
     candidate[0]+=1
     if (bits & 63)==0:candidate[1]+=1
     candidate[2]|=bits
   marks.append(claim)
  ready.append([src,arrays,idx,marks])
 accepted.resize(samples.size())
 for i in samples.size():
  var row=matched[i]
  # Six sides, twelve side triangles, four top triangles and all twelve
  # distinct rim vertices. Leave any incomplete candidate intact.
  if row[0]==16 and row[1]==4 and row[2]==4095:
   avenue.append(samples[i])
   accepted[i]=1
  else:
   print("TW_CROWNS_UNCHANGED ",samples[i][0]," ",row)
 var count=0
 for batch in ready:
  var idx=batch[2]
  var keep=PackedInt32Array()
  var marks=batch[3]
  for k in marks.size():
   if marks[k]>=0 and accepted[marks[k]]:
    count+=1
   else:
    keep.append(idx[k*3])
    keep.append(idx[k*3+1])
    keep.append(idx[k*3+2])
  if keep.size()==idx.size():continue
  if keep.is_empty():keep=PackedInt32Array([0,0,0])
  var mesh=ArrayMesh.new()
  var arrays=batch[1]
  arrays[Mesh.ARRAY_INDEX]=keep
  mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
  mesh.surface_set_material(0,batch[0].mesh.surface_get_material(0))
  batch[0].mesh=mesh
 print("TW_CROWNS_PROOF ",count,"/",samples.size()*16," crowns=",avenue.size(),"/",samples.size())

func summer_avenue():
 if avenue.is_empty():return
 rng.seed=651289
 var clusters=[]
 for i in 3:
  geo=Geo.new()
  buds.clear()
  # Seven lateral branch ends with overlapping fans. One shared mesh
  # per variant allows all roadside trees to render in compact cells.
  for j in 14:
   var v=radial(j*2.39)*rnd(.17,1.136)+Vector3.UP*rnd(-.387,1.21)
   buds.append([v,v.normalized()])
  leaves(true)
  var shape=geo.bake()["Canopy"]
  shape.surface_set_material(0,foliage)
  clusters.append(shape)
 var cells={}
 for r in avenue:
  var anchor=r[0]
  var sz=r[1]
  var pose=Transform3D(Basis(Vector3.UP,rnd(-PI,PI)).scaled_local(Vector3(sz,sz,sz)),anchor)
  var cell=Vector3i(floori(anchor.x/63.),rng.randi()%3,floori(anchor.z/63.))
  if not cells.has(cell):cells[cell]=[]
  cells[cell].append(pose)
 for cell in cells:
  var mm=MultiMesh.new()
  mm.transform_format=MultiMesh.TRANSFORM_3D
  mm.mesh=clusters[cell.y]
  mm.instance_count=cells[cell].size()
  for i in mm.instance_count:mm.set_instance_transform(i,cells[cell][i])
  var item=MultiMeshInstance3D.new()
  item.multimesh=mm
  item.name="Avenue_%02d"%seasonal_canopy.get_child_count()
  item.visibility_range_end=173.
  item.visibility_range_end_margin=7.
  seasonal_canopy.add_child(item)
 buds.clear()

func road_crown(sz):
 rng.seed=9441+roundi(sz*1000.)
 geo=Geo.new()
 geo.group="Trunk"
 for i in 7:
  var n=radial(-i*2.39)
  var side=n.cross(Vector3.UP)
  var top=Vector3.UP*sz*(4.5+.33*i)
  var mid=top+n*.88*sz-Vector3.UP*sz*1.6
  var q=top+n*sz*(1.64+.29*(i%3))
  for k in range(-1,2):
   var base=q+side*sz*k*.83+Vector3.UP*sz*(.42 if k==0 else -.1)
   var end=q+side*sz*k*.83+n*.45+Vector3.UP*(.87+.42*sz)
   for s in S:
    var tip=end+side*.39*s
    if k==0 or i%2==0:
     fan(tip,tip-base,.884)
    else:
     geo.group="Twigs"
     shoot(tip,(tip-base).normalized()*.377,.008,1)
   var heel=mid.lerp(base,rnd(.307,.662))
   var spur=heel+(n*.366+side*k*.23-Vector3.UP*rnd(.013,.283))*sz
   geo.group="Trunk"
   stem(heel,spur,.031,.018,BARK,5,i%2==0)
   fan(spur,n+side*k*.76+Vector3.UP*rnd(.316,.926),1.042)
   fan(base,n+side*k*.63+Vector3.UP*.681,.878)
   var ray=-side*.51+Vector3.UP*.37
   fan(base.lerp(end-side*.39,.51),ray,.989)
 return geo.bake()


func frost_spruces(d,loader=null):
 var along=Vector3(13.83,0.,-1.81).normalized()
 var across=along.cross(Vector3.UP)
 var anchor=Vector3(-694.35,0.,365.04)
 var shop=Vector3(-541.515,-12.28,236.555)+Basis(Vector3.UP,.01818)*Vector3(-2.379,.239,4.165)
 var records=[[shop,17.,2.279,12636],[anchor+along*7.493+across*4.52,9.182,1.355,61],[anchor+along*10.308+across*4.133,8.36,1.122,103]]
 for record in records:
  var base=record[0]
  if base.y==0.:base.y=d.height(base.x,base.z)-.085
  rng.seed=record[3]
  var height=record[1]
  var spread=record[2]
  camera_crowns.append([base,height,spread*1.35+.175])
  var high=height>10.
  var tiers=37 if high else 21
  geo=Geo.new()
  geo.group="Trunk"
  if not high:stem(Vector3.UP*height*.797,Vector3.UP*height,.081,.017,WOOD,8)
  for j in tiers:
   if loader and loader.budget_spent():await loader.stage(89,"Świerki i nasadzenia")
   var t=j/float(tiers)
   var extent=spread*(1.-pow(t,1.741) if high else pow(1.-t,.71))*rnd(.894,1.065)
   for k in 9:
    var dir=radial(j*2.39+k*TAU/9.+rnd(-.19,.25))
    var axis=dir.cross(Vector3.UP)
    var length0=extent*rnd(.721,1.092)
    var source=Vector3.UP*(lerpf(2.51 if high else 1.174,height-.156,t)+rnd(-.204,.168))
    var mid=source+dir*length0*.571-Vector3.UP*extent*rnd(.191,.341)
    var end=source+dir*length0-Vector3.UP*extent*rnd(.327,.558)
    geo.group="Trunk"
    stem(source,mid,.029,.017,WOOD,4)
    stem(mid,end,.018,.009,WOOD,4)
    var frost=rng.randf()<.47
    for i in 10:
     var R=extent*(1.-i*.069)
     var p=source.lerp(mid,.2*(i+1)) if i<5 else mid.lerp(end,.2*(i-4))
     for s in S:
      var v=p+dir*R*.134+s*axis*R*rnd(.109,.246)+Vector3.DOWN*R*rnd(.121,.24)
      var hue=Color("2a4b3b").lightened(rnd(.0,.159))
      var side=geo.layer(1)
      var blade=dir*minf(.042,R*.09)
      side.quad(p-blade,v-blade*.44,v+blade*.44,p+blade,Vector3.UP,hue)
      side.quad(p-blade,v-blade*.44,v+blade*.44,p+blade,Vector3.DOWN,hue.darkened(.232))
      if frost and rng.randf()<.67:
       var off=Vector3.UP*.015
       var tone=SNOW.darkened(rnd(.0,.221))
       var ice=geo.layer(6)
       ice.quad(p-blade+off,v-blade*.38+off,v+blade*.343+off,p+blade+off,Vector3.UP,tone)
       ice.quad(p+blade+off,v+blade*.343+off,v+blade*.444,p+blade*1.12,dir,tone.darkened(.116))
       ice.quad(p-blade+off,v-blade*.38+off,v-blade*.444,p-blade*1.12,-dir,tone.darkened(.153))
      geo.group="Tips"
      for n in 6:
       var strand=p.lerp(v,n/6.)
       var drop=strand+dir*R*rnd(.051,.116)+s*axis*R*rnd(.013,.126)+Vector3.DOWN*R*rnd(.056,.136)
       var needle=blade*.44
       geo.layer(1).quad(strand-needle,drop,drop+needle*.25,strand+needle,Vector3.UP,hue)
       geo.layer(1).quad(strand-needle,drop,drop+needle*.25,strand+needle,Vector3.DOWN,hue.darkened(.097))
      geo.group="Trunk"
  place(geo.bake(),Transform3D(Basis.IDENTITY,base),"Spruce_"+str(record[3]))
  print("TREE_FIR ",base)

func tree_pit():
 # Cast iron tree rings. The snow apron curls down through the paving
 # to meet the surveyed sidewalk slope at each trunk without a flat decal.
 var iron=Color("4b4846")
 var earth=Color("524335")
 var side=geo.layer(1)
 var top=Vector3.UP
 var tips=[]
 for k in 36:tips.append(top*rnd(.019,.084)+radial(k*TAU/36.)*rnd(.203,.341))
 for k in 36:
  var n=radial(k*TAU/36.)
  var m=radial((k+1)*TAU/36.)
  var low=.011
  var v=tips[k]
  var w=tips[(k+1)%36]
  var a=n*.406+top*.029
  var b=m*.406+top*.029
  side.quad(n*.087+top*.071,m*.087+top*.071,w,v,top,earth.lightened(rnd(.0,.13)))
  side.quad(v,w,b,a,top,SNOW.darkened(rnd(.145,.259)))
  side.quad(a,b,m*.538+top*low,n*.538+top*low,top,Color("524e4b"))
  side.quad(n*.538+top*low,m*.538+top*low,m*.632-top*.141,n*.632-top*.141,n,iron)
  for r in [.398,.539]:
   var u=n*r+top*.035
   var t=m*r+top*.035
   stem(u,t,.021,.021,iron,6,k%7<3)
  stem(n*.409+top*.031,n*.527+top*.031,.018,.018,iron,6,k%4==0)

# square653.py builds two 18-row evergreens in a single render batch.
# Each planar spray has three distinct heights. A nine-sided cone covers
# the top with 18 sides and seven cap triangles. Accept a complete match only.
func original_spruce(region):
 var item=region.get_node_or_null("render650_1692")
 if not item or item.mesh.get_surface_count()!=1:
  print("TREE_FIR_EXPECTED_BATCH ",region.find_children("*692*","MeshInstance3D",true,false))
  return
 var arr=item.mesh.surface_get_arrays(0)
 var v=arr[Mesh.ARRAY_VERTEX]
 var idx=arr[Mesh.ARRAY_INDEX]
 if idx==null or idx.is_empty():idx=PackedInt32Array(range(v.size()))
 var keep=PackedInt32Array()
 var hits=0
 for i in range(0,idx.size(),3):
  var p=item.global_transform*v[idx[i]]
  var q=item.global_transform*v[idx[i+1]]
  var r=item.global_transform*v[idx[i+2]]
  var center=(p+q+r)/3.
  var remove=false
  var xz=Vector2(center.x,center.z)
  var axis=minf(xz.distance_to(Vector2(-686.334,368.549)),xz.distance_to(Vector2(-683.593,367.8)))
  if axis<2.1 and center.y> -13.1 and center.y< -3.2:
   var y=minf(minf(p.y,q.y),r.y)
   var z=maxf(maxf(p.y,q.y),r.y)
   var mid=p.y+q.y+r.y-y-z
   remove=absf(z-y-.494)<.001 and absf(mid-y-.24)<.001
   if axis<.302 and y> -6.31:
    remove=remove or absf(z-y-.981)<.001 or (absf(z-y)<.0001 and axis<.016 and p.distance_to(q)<.021)
  if remove:hits+=1
  else:
   for j in 3:keep.append(idx[i+j])
 print("TREE_FIR_FILTER ",hits," of ",idx.size()/3.)
 if hits!=3650:return
 var mesh=ArrayMesh.new()
 arr[Mesh.ARRAY_INDEX]=keep
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
 mesh.surface_set_material(0,item.get_active_material(0))
 replacement=[item,item.mesh,mesh]


# New all-season trees. Unlike a street tree in a cast iron grille, each
# riparian tree has a free root flare and a leaf canopy linked to shoot tips.
var free_root=false
var buds=[]
var seasonal_canopy
var meadow
var foliage
var riparian_bark
func leaves(street=false):
 geo.group="Canopy"
 var side=geo.layer(1)
 for bud in buds:
  var centre=bud[0]
  var dir=bud[1]
  var hue=rnd(.12,.87)
  if street:
   geo.group="Canopy"
   var a=Vector3.DOWN*.133
   var b=centre*.591+dir*.127
   # Narrow woody shoots below the new leaf clusters follow the
   # triangulated branches of the existing tree at the same scale.
   geo.tube(a,b,.023,Color(.012,.008,.0),1,4,true)
   geo.tube(b,centre,.014,Color(.012,.006,.0),1,4,true)
  for n in 9:
   var axis=radial(rnd(0.,TAU))
   var ray=(axis*rnd(.2,.8)+dir*.52+Vector3.UP*rnd(-.3,.51)).normalized()
   var source=centre+dir*.14+ray*rnd(.07,.34)
   var width=ray.cross(Vector3.UP).normalized()
   var length0=rnd(.22,.435)
   if street:
    var link=ray.cross(width)*.009
    side.quad(centre-link,source+ray*length0-link*.6,source+ray*length0+link*.6,centre+link,width,Color(.012,.006,.0))
   for k in 6:
    var start=source+ray*(k*.156*length0)
    var across=width*(-1. if k%2==0 else 1.)
    var v=(ray*.47+across*rnd(.22,1.)+Vector3.UP*rnd(-.67,.33)).normalized()
    var plane=Vector3.UP.lerp(axis,.32)
    var lateral=v.cross(plane).normalized()*rnd(.034,.083)
    var size=rnd(.108,.264)
    var mid=start+v*size*.53
    var tip=start+v*size+Vector3.DOWN*size*.14
    var c=Color(hue,rnd(.21,.98),clampf((centre.y+(3.87 if street else 0.))/5.,.28,1.),1.)
    side.quad(start,mid-lateral,tip,mid+lateral,plane,c)

func settle(d,loader=null):
 var lifeline=Node3D.new()
 lifeline.name="Riparian"
 d.add_child(lifeline)
 seasonal_canopy=Node3D.new()
 seasonal_canopy.name="Green"
 lifeline.add_child(seasonal_canopy)
 foliage=ShaderMaterial.new()
 var leaf=Shader.new()
 leaf.code="""shader_type spatial;
 render_mode cull_disabled;
 uniform bool autumn=false;
 varying float shade;
 varying float fall;
 void vertex(){
  vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
  float wave=sin(p.x*.54+p.z*.6+TIME*1.6)+.52*sin(TIME*3.1+p.y*1.67);
  VERTEX.xz+=vec2(.024,.012)*wave*COLOR.y;
  shade=.16*COLOR.x+.43*COLOR.y+.37*COLOR.z;
  fall=fract(sin(MODEL_MATRIX[3].x*1.3+MODEL_MATRIX[3].z)*27.1);
 }
 void fragment(){
  if(!FRONT_FACING){NORMAL=-NORMAL;}
  vec3 sunny=mix(vec3(.24,.43,.18),vec3(.62,.67,.29),fall);
  vec3 low=vec3(.095,.19,.076);
  if(autumn){
   sunny=mix(vec3(.87,.285,.063),vec3(1.,.79,.154),fall);
   low=mix(vec3(.36,.097,.022),vec3(.53,.276,.038),COLOR.x);
  }
  if(COLOR.g<.08){ALBEDO=vec3(.11,.068,.035);}
  else{ALBEDO=pow(mix(low,sunny,shade),vec3(2.2));}
  ROUGHNESS=.789;
  BACKLIGHT=ALBEDO*.56;
 }
 """
 foliage.shader=leaf
 summer_avenue()
 riparian_bark=ShaderMaterial.new()
 var grain=Shader.new()
 grain.code=bark_shader.code.replace("varying vec3 v;","varying vec3 v; uniform bool frost=true;").replace("if(base.g<.65){","if(!frost && base.g>.65){base=vec3(.41,.333,.274);} if(base.g<.65){")
 riparian_bark.shader=grain
 var crown_count=0
 var records=JSON.parse_string(FileAccess.get_file_as_string("res://v660/groves.json"))
 # Skwer Szczepanika. Crown positions from Targeo aerial for
 # Goldhammera 5, adjusted to leave the registered paths unobstructed.
 records.append_array([[259.6,-376.7,.76,4],[260.9,-387.9,.85,4],
   [267.8,-382.7,.59,4],[280.6,-391.4,.85,4],[293.9,-390.6,.89,4],
   [301.1,-383.1,.64,4],[301.8,-376.4,.75,4],
   [259.2,-363.9,.721,4],[286.4,-359.9,.62,4]])
 var templates=[]
 records.append_array([[222,-422,1.18,5],[235,-424,0.862,5],[242,-428,1.11,5],[263,-422,0.93,5],[278,-424,1.131,5],[288,-432,1.013,5],[294,-420,1.184,5],[302,-435,1.243,5],[309,-424,0.938,5],[270,-440,1.22,5],[281,-437,0.929,5],[190,-422,1.312,5],[199,-426,0.974,5]])
 free_root=true
 for n in 5:
  buds.clear()
  if loader:await loader.stage(89,"Skwery i ogrody")
  templates.append(linden(8+n))
  for part in templates[n]:
   templates[n][part].surface_set_material(0,foliage if part=="Canopy" else riparian_bark)
 free_root=false
 buds.clear()
 var block=StaticBody3D.new()
 block.name="Roots"
 lifeline.add_child(block)
 # Consume each template and twist even when a measured garden replaces
 # an old proxy. Other groves keep the same seasonal crowns and RNG stream.
 var measured=[Vector2(-870.71,74.35),Vector2(-837.71,72.35),Vector2(-791.71,76.35),Vector2(-580.71,89.35),Vector2(-588.923,89.972),Vector2(-388.71,54.35),Vector2(-392.882,54.63),Vector2(-397.353,57.295),
               Vector2(-398.796,61.224),Vector2(-409.71,59.35),Vector2(-410.71,64.35)]
 var stems=records.duplicate()
 stems.append_array(JSON.parse_string(FileAccess.get_file_as_string("res://v660/moscickiego/groves.json")))
 # Surveyed trunks on the strip in front of no. 21. Last two fields
 # are the top elevation relative to H214.846 and horizontal diameter.
 stems.append_array([[-475.791,63.507,1.,8,1.644,7.1],
                     [-464.675,60.51,1.,8,-6.326,4.3],
                     [-458.198,58.781,1.,8,-6.886,2.4]])
 stems.append_array([[-466.978,70.649,1.,26,-1.326,5.58],[-465.493,97.845,1.,26,-.886,6.1],[-457.188,89.117,1.,26,3.444,7.3]])
 stems.append_array([[-483.83,74.18,1.,28,1.294,6.7],[-490.82,75.47,1.,28,.094,6.4],[-499.30,77.50,1.,28,5.174,9.]])
 stems.append_array([[-726.10,77.23,1.,29,1.044,6.1],[-716.40,76.66,1.,29,3.414,7.8],[-705.31,77.23,1.,29,-1.916,5.7]])
 stems.append_array([[-507.1,79.25,1.,30,1.764,7.44],[-516.30,81.,1.,30,-.816,7.31],[-516.77,107.12,1.,30,.814,6.31]])
 stems.append_array([[-758.18,76.83,1.,31,4.104,10.7],[-744.17,77.49,1.,31,4.024,8.2],[-736.61,71.69,1.,31,6.194,11.5]])
 stems.append_array([[-553.59,85.88,1.,32,5.194,8.],[-540.58,84.84,1.,32,3.424,8.5]])
 stems.append_array([[-778.71,71.86,1.,33,-6.276,5.1],[-777.03,69.98,1.,33,-5.346,5.6],[-775.24,64.84,1.,33,-3.196,6.1],[-776.04,60.27,1.,33,-2.206,6.4]])
 # Replace the two old corner points after consuming their random draws.
 # ALS 2025 crown envelopes. The gap at the gate stays open.
 stems.append_array([
  [-580.81,89.23,1.0,34,2.474,8.2],
  [-596.382,97.583,1.0,34,-0.686,7.5],
  [-595.915,99.768,1.0,34,0.364,7.5],
  [-595.793,102.014,1.0,34,0.734,7.5],
  [-595.501,104.387,1.0,34,-0.656,7.5],
  [-595.271,106.404,1.0,34,0.134,7.5],
  [-593.408,115.32,1.0,34,0.084,7.5],
  [-592.918,118.502,1.0,34,-0.376,7.5],
  [-592.604,121.731,1.0,34,1.314,7.5],
  [-591.933,125.12,1.0,34,2.764,7.5],
  [-591.518,127.717,1.0,34,1.834,7.5],
  [-591.048,130.135,1.0,34,-0.166,7.5],
  [-590.812,132.677,1.0,34,-3.146,6.12],
  [-590.405,134.8,1.0,34,-3.076,6.12],
  [-584.223,135.98,1.0,34,-3.156,6.12]])
 stems.append([-791.80,76.32,1.,35,-5.096,4.8])
 stems.append([-836.49,75.57,1.,730,4.294,10.16])
 stems.append([-826.74,45.31,1.,730,-1.876,8.52])
 stems.append([-879.41,75.26,1.,41,1.284,9.32])
 stems.append([-869.63,75.24,1.,41,3.224,7.57])
 stems.append_array([[-889.255,45.017,1.,43,-10.776,2.02],[-891.63,47.498,1.,43,-10.636,2.05],
                     [-903.23,49.82,1.,43,2.714,7.53],[-895.44,55.33,1.,43,-10.496,2.16]])
 var replaced_garden=0
 rng.seed=613849
 for r in stems:
  var x=float(r[0])
  var z=float(r[1])
  var scale0=float(r[2])
  var foot=Vector3(x,d.height(x,z),z)
  var twist=Basis(Vector3.UP,rnd(-PI,PI))
  var size=Vector3(rnd(.77,1.05),rnd(.958,1.18),rnd(.76,1.04))*scale0
  var pose=Transform3D(twist.scaled_local(size),foot)
  var pattern=templates[rng.randi()%5]
  if r.size()==6 and r[3] in [8,26,28,29,30,31,32,33,34,35,730,41,43]:
   var bounds=pattern["Canopy"].get_aabb()
   var width=r[5]/maxf(bounds.size.x,bounds.size.z)
   size=Vector3(width,(r[4]-foot.y)/bounds.end.y,width)
   pose=Transform3D(twist.scaled_local(size),foot)
   print("TW_MOS tree21 " if r[3]==8 else "TW_MOS tree%d "%r[3],foot," ",size)
  if Vector2(x,z) in measured:
   replaced_garden+=1
   continue
  for part in pattern:
   var obj=MeshInstance3D.new()
   obj.name="Grove_%s_%d_%d_%s"%[r[3],x,z,part]
   obj.mesh=pattern[part]
   obj.visibility_range_end={"Trunk":214.,"Twigs":112.,"Tips":44.,"Canopy":171.}[part]
   obj.visibility_range_end_margin=7.
   if part=="Twigs" or part=="Tips":obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   if part=="Canopy":
    seasonal_canopy.add_child(obj)
    crown_count+=1
   else:lifeline.add_child(obj)
   obj.global_transform=pose
  var stem_body=CollisionShape3D.new()
  var cylinder=CylinderShape3D.new()
  cylinder.radius=.132*size.x
  cylinder.height=2.496*size.y
  stem_body.shape=cylinder
  stem_body.position=foot+Vector3.UP*(cylinder.height*.5-.127)
  block.add_child(stem_body)
 print("TW_MOS trees ",stems.size()-records.size()-replaced_garden," garden replacements ",replaced_garden)
 await undergrowth(d,records,lifeline,loader)
 await banks(d,lifeline,loader)
 previous=-2
 _process(0.)
 print("TW_GROVES stems=",block.get_child_count()," crowns=",crown_count)
 if loader:await loader.stage(90,"Ogrody i dziedzińce")
 retaining(d,lifeline)
 if loader and loader.budget_spent():await loader.stage(90,"Drzewa przy podwórzach")
 north_trees(d,templates,lifeline)
 courtyard_trees(d,templates,lifeline)
 if loader and loader.budget_spent():await loader.stage(90,"Ogrody seminaryjne")
 seminary_grounds(d,templates,lifeline)
 if loader:await loader.stage(90,"Okolice Bernardyńskiej")
 var outskirts=load("res://v660/edgeview.gd").new()
 await outskirts.unfold(d,loader)

# Planting pattern estimated from the garden view and aerial of WSD.
# Keep its random stream independent of the trees on the public streets.
func seminary_grounds(d,templates,ring):
 var specimens=[
  [-138,-382,1.39],
  [-128,-385,1.04],
  [-90,-388,0.84],
  [-100,-372,0.67],
  [-136,-366,0.88],
  [-124,-356,0.77],
  [-111,-365,0.55],
  [-104,-348,0.55],
  [-91,-354,0.45],
  [-139,-343,1.22],
  [-126,-332,0.81],
  [-111,-326,0.72],
  [-95,-318,0.51],
  [-139,-316,1.1],
  [-122,-311,0.64],
  [-108,-311,0.61],
  [-133,-294,1.26],
  [-122,-289,0.93],
  [-100,-292,1.1]]
 var roots=StaticBody3D.new()
 roots.name="WSD_Orchard"
 ring.add_child(roots)
 for i in specimens.size():
  var rec=specimens[i]
  var foot=rooted(d,Vector3(rec[0],0.,rec[1]))
  var pose=Transform3D(Basis(Vector3.UP,i*2.398).scaled(Vector3.ONE*rec[2]),foot)
  var pattern=templates[(i*3)%templates.size()]
  for part in pattern:
   var tree=MeshInstance3D.new()
   tree.mesh=pattern[part]
   tree.name="WSD_Tree_%02d_%s"%[i,part]
   tree.transform=pose
   tree.visibility_range_end={"Trunk":189.,"Canopy":173.,"Twigs":89.,"Tips":36.}[part]
   tree.visibility_range_end_margin=6.
   if part=="Twigs" or part=="Tips":tree.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
   if part=="Canopy":seasonal_canopy.add_child(tree)
   else:ring.add_child(tree)
  var stem_body=CollisionShape3D.new()
  var trunk=CylinderShape3D.new()
  trunk.radius=.147*rec[2]
  trunk.height=2.61*rec[2]
  stem_body.shape=trunk
  stem_body.position=foot+Vector3.UP*(trunk.height*.5-.119)
  roots.add_child(stem_body)
 seminary_borders(d,ring)

func seminary_borders(d,ring):
 var local=RandomNumberGenerator.new()
 local.seed=221182594
 var stems=Geo.new()
 stems.group="Stems"
 var leaves_geo=Geo.new()
 leaves_geo.group="Blooms"
 var faces=leaves_geo.layer(1)
 var petals=leaves_geo.layer(2)
 for i in 156:
  var angle=TAU*(i+.33)/156.
  var outward=Vector3(cos(angle)/18.,0.,sin(angle)/38.).normalized()
  var offset=Vector3(18.*cos(angle),0.,38.*sin(angle))
  if absf(offset.x)<2.78 or absf(offset.z)<2.74:continue
  var center=rooted(d,Vector3(-115.,0.,-337.)+offset+outward*local.randf_range(2.17,2.51))
  var size=local.randf_range(.43,.87)
  var bloom=[Color("d98794"),Color("eedcd4"),Color("a43e58")][int(i/8.)%3]
  for j in 7:
   var axis=radial(j*2.4+i)
   var end=center+(axis*local.randf_range(.14,.66)+Vector3.UP*local.randf_range(.52,1.12))*size
   stems.tube(center-Vector3.UP*.074,end,.012,Color("584131"),1,4,false)
   for k in 13:
    var u=radial(k*2.4+i+j)
    var across=u.cross(Vector3.UP)*local.randf_range(.036,.073)
    var start=center.lerp(end,.35+.051*k)
    var tip=start+u*.173+Vector3.UP*local.randf_range(.02,.143)
    var mid=start.lerp(tip,.46)+Vector3.UP*.043
    var col=Color("426130").lightened(local.randf_range(.01,.21))
    faces.quad(start,mid+across,tip,mid-across,Vector3.UP,col)
    if k>=10 and i%7<5:
     var a=tip+Vector3.UP*.032
     petals.quad(a+across,a+u*.064,tip-across,a-u*.062,Vector3.UP,bloom)
     petals.quad(tip+across,tip+Vector3.UP*.096,tip-across,tip-Vector3.UP*.034,u,bloom.lightened(.11))
 for pair in [[stems,ring],[leaves_geo,seasonal_canopy]]:
  var part=MeshInstance3D.new()
  part.name="WSD_"+pair[0].group
  part.mesh=pair[0].bake()[pair[0].group]
  part.mesh.surface_set_material(0,riparian_bark if pair[0]==stems else meadow)
  if pair[0]==leaves_geo:
   var flowers=StandardMaterial3D.new()
   flowers.vertex_color_use_as_albedo=true
   flowers.cull_mode=BaseMaterial3D.CULL_DISABLED
   flowers.roughness=.85
   part.mesh.surface_set_material(1,flowers)
  part.visibility_range_end=66. if pair[0]==stems else 104.
  part.visibility_range_end_margin=5.
  pair[1].add_child(part)

# Follow the exact diagonal and vertex elevations used by district.terrain.
func earth(d,x,z):
 var i=floori(x)
 var j=floori(z)
 var u=x-i
 var v=z-j
 var a=d.height(i,j)
 var b=d.height(i+1,j+1)
 if v>u:return a*(1.-v)+u*b+(v-u)*d.height(i,j+1)
 return a*(1.-u)+v*b+(u-v)*d.height(i+1,j)

func rooted(d,pos):
 return Vector3(pos.x,earth(d,pos.x,pos.z),pos.z)

func rosette(d,foot,size,damp):
 var earth_patch=geo.layer(1)
 var top=Vector3.UP
 var tone=Color("4b4032")
 var count=19
 var old=[]
 for k in count:
  var n=radial(k*TAU/count)
  var p0=rooted(d,foot+n*size*.17)+top*.071
  var p1=rooted(d,foot+n*size*rnd(.211,.312))+top*rnd(.028,.073)
  var p2=rooted(d,foot+n*size*rnd(.321,.434))-top*.063
  old.append([p0,p1,p2])
 for k in count:
  var a=old[k]
  var b=old[(k+1)%count]
  earth_patch.quad(a[0],b[0],b[1],a[1],top,tone.lightened(rnd(.0,.089)))
  earth_patch.quad(a[1],b[1],b[2],a[2],top,tone.lightened(rnd(.0,.164)))
  if k%4==0:
   var y=old[(k+2)%count][2]
   earth_patch.quad(a[1],b[2],y,b[1]+top*.046,top,tone.darkened(.24))
 # Irregular clumps of dry sedge at the root line on damp slopes.
 var grass=geo.layer(2)
 for k in (rng.randi_range(5,11) if damp else rng.randi_range(1,4)):
  var m=radial(rnd(0.,TAU))
  var x=rooted(d,foot+m*rnd(.43,1.56))
  var length0=rnd(.215,.642) if damp else rnd(.071,.231)
  var color0=Color("ba995b").darkened(rnd(.07,.53))
  for j in 17:
   var n=radial(j*2.39)
   var u=n.cross(top)*rnd(.006,.013)
   var p=x+n*rnd(.012,.091)-top*.071
   var span=length0*rnd(.57,1.07)
   var elbow=p+(top+n*.241)*span*.594
   var tip=p+(top*rnd(.57,1.09)+n*rnd(.09,.75))*span
   var c=color0.lightened(rnd(.02,.135))
   grass.quad(p+u,p-u,elbow-u*.62,elbow+u*.62,n,c)
   grass.quad(elbow+u*.62,elbow-u*.62,tip,tip+u*.11,n,c)

func undergrowth(d,records,lifeline,loader=null):
 var groups={}
 for r in records:
  var key=Vector2i(floori(r[0]/42.),floori(r[1]/42.))
  if not groups.has(key):groups[key]=[]
  groups[key].append(r)
 meadow=ShaderMaterial.new()
 var blades=Shader.new()
 blades.code="""shader_type spatial;
 render_mode cull_disabled;
 uniform int season=2;
 void vertex(){
  float twirl=sin(VERTEX.x*1.7+VERTEX.z*.4+TIME*2.7);
  VERTEX.x+=twirl*.012;
 }
 void fragment(){
  if(!FRONT_FACING){NORMAL=-NORMAL;}
  vec3 tone=COLOR.rgb;
  if(season==0){tone*=vec3(.52,1.02,.75);}
  if(season==2){tone=mix(tone,vec3(.55,.53,.42),.41);}
  ALBEDO=pow(tone,vec3(2.2));
  ROUGHNESS=.89;
 }
 """
 meadow.shader=blades
 for key in groups:
  if loader and loader.budget_spent():await loader.stage(90,"Roślinność")
  geo=Geo.new()
  geo.group="Herbs"
  for r in groups[key]:
   var p=Vector3(r[0],d.height(r[0],r[1]),r[1])
   # Imported riparian groups use letters, hand-placed square groups use integers.
   var damp=r[3] is String and r[3] in ["R","S"]
   rosette(d,p,r[2],damp)
  var obj=MeshInstance3D.new()
  obj.name="Meadow_%d_%d"%[key.x,key.y]
  obj.mesh=geo.bake()["Herbs"]
  obj.mesh.surface_set_material(0,riparian_bark)
  obj.mesh.surface_set_material(1,meadow)
  obj.visibility_range_end=73.
  obj.visibility_range_end_margin=6.
  obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  lifeline.add_child(obj)

func banks(d,root,loader=null):
 var river=JSON.parse_string(FileAccess.get_file_as_string("res://v660/river.json"))
 for j in range(17,30):
  if loader and loader.budget_spent():await loader.stage(90,"Brzegi Wątoku")
  geo=Geo.new()
  geo.group="Banks"
  var a=Vector3(river[j][0],0.,river[j][1])
  var b=Vector3(river[j+1][0],0.,river[j+1][1])
  var along=(b-a).normalized()
  var across=along.cross(Vector3.UP)
  for sign0 in S:
   for n in ceili((b-a).length()*2.9):
    var centre=a.lerp(b,rng.randf())+across*sign0*rnd(2.26,4.14)
    if absf(centre.x-446.)<1.46:continue
    var p=rooted(d,centre)
    var water=-12.25+.0012*(p.x-447.)-.0006*(p.z-171.)
    if p.y>water+1.01 or p.y<water-.26:continue
    var rock=geo.layer(1)
    var stone=Color(["786d61","9b9687","776a51","626664","817263"][rng.randi()%5]).darkened(rnd(.0,.36))
    var size=rnd(.091,.354)
    if n%17==0:size*=1.33
    var s=Vector3(size,size*rnd(.59,.98),size*rnd(.59,1.18))
    var phase=rnd(0.,TAU)
    var ring=[]
    var top=[]
    var cap=p+Vector3.UP*s.y*.88+radial(phase)*size*.23
    for i in 7:
     var rock_edge=radial(phase+i*TAU/7.)*s*rnd(.76,1.15)
     ring.append(rock_edge)
     top.append(p+rock_edge*rnd(.45,.78)+Vector3.UP*s.y*rnd(.31,.78))
    for i in 7:
     var u=ring[i]
     var v=ring[(i+1)%7]
     var high=Vector3.UP*s.y*.94
     var x=top[i]
     var z=top[(i+1)%7]
     var toe=u+Vector3.DOWN*size*.062
     var end0=v+Vector3.DOWN*size*.062
     rock.quad(p+u*.82-high,p+v*.82-high,p+end0,p+toe,u,stone.darkened(.131))
     rock.quad(p+toe,p+end0,z,x,u,stone.lightened(rnd(.0,.093)))
     rock.quad(x,z,cap,cap,Vector3.UP,stone.lightened(rnd(.025,.17)))
    if rng.randf()<.639:
     var reeds=geo.layer(2)
     var height=rnd(.2,1.135)
     for i in 23:
      var n0=radial(i*2.39)
      var source=p+n0*rnd(.09,.354)-Vector3.UP*.13
      var peak=source+(Vector3.UP+n0*rnd(.16,.76))*height*rnd(.41,1.16)
      var w=n0.cross(Vector3.UP)*rnd(.006,.021)
      var col=Color("b8a35f").darkened(rnd(.12,.49))
      reeds.quad(source-w,source+w,peak+w*.18,peak,n0,col)
  if not geo.bins.has("Banks"):continue
  var obj=MeshInstance3D.new()
  obj.name="Bank_%d"%j
  obj.mesh=geo.bake()["Banks"]
  obj.mesh.surface_set_material(0,riparian_bark)
  if obj.mesh.get_surface_count()>1:obj.mesh.surface_set_material(1,meadow)
  obj.visibility_range_end=108.
  root.add_child(obj)



# Bank alignment comes from the survey centreline. The section, length and
# planting are visual estimates from the two views of the footbridge.
# https://www.trasadlabobasa.pl/image/10506.jpg and /image/10507.jpg
func coping(side,p,q,h,r,tint):
 var axis=(q-p).normalized()
 var across=axis.cross(Vector3.UP).normalized()*r
 var up=Vector3.UP*h
 side.quad(p-across,q-across,q+up-across,p+up-across,-across,tint)
 side.quad(p+across,q+across,q+up+across,p+up+across,across,tint)
 side.quad(p-across,p+across,p+up+across,p+up-across,-axis,tint)
 side.quad(q-across,q+across,q+up+across,q+up-across,axis,tint)
 side.quad(p+up-across,q+up-across,q+up+across,p+up+across,Vector3.UP,tint.lightened(.084))

func willow(p,sz):
 var hue=rnd(.3,.88)
 for i in 12:
  var dir=radial(2.4*i+rnd(-.3,.3))
  var start=p+dir*rnd(.03,.25)-Vector3.UP*.15
  var mid=start+(Vector3.UP*rnd(.45,.83)+dir*rnd(.134,.48))*sz
  var end=mid+(Vector3.UP*rnd(.33,.56)+dir*rnd(.14,.41))*sz
  var bark=Color("694d2e").darkened(rnd(.0,.32))
  stem(start,mid,.037*sz,.018*sz,bark,5)
  stem(mid,end,.018*sz,.004*sz,bark,4)
  for j in 7:
   var rad=radial(j*2.39+i)
   var fork=mid.lerp(end,j*.12)
   var tip=fork+(Vector3.UP*rnd(.15,.55)+rad*rnd(.14,.31))*sz
   stem(fork,tip,.0081*sz,.002*sz,bark,3)
   geo.group="Leaves"
   var leaves=geo.layer(1)
   for k in 6:
    var a=fork.lerp(tip,k*.19)
    var normal=radial(k*2.4+j)
    var b=a+(normal+Vector3.UP*rnd(-.65,.71))*sz*.21
    var u=normal.cross(Vector3.UP)*sz*.077
    var centre=(a+b)*.5
    leaves.quad(a,centre+u,b,centre-u,normal+Vector3.UP,Color(hue,rnd(.21,.98),.75,1.))
   geo.group="Rubble"

func retaining(d,lifeline):
 var river=JSON.parse_string(FileAccess.get_file_as_string("res://v660/river.json"))
 var offset=Vector3(0.,0.,5.5)
 rng.seed=182341
 geo=Geo.new()
 geo.group="Rubble"
 var masonry=ShaderMaterial.new()
 var grit=Shader.new()
 grit.code=riparian_bark.shader.code.replace("53.,6.4,53.","23.,27.,23.")
 masonry.shader=grit
 var side=geo.layer(2)
 var top=Vector3.UP
 var blocks=0
 var length0=0.
 var bushes=0
 for i in range(22,29):
  var raw=Vector3(river[i][0],0.,river[i][1])+offset
  var end=Vector3(river[i+1][0],0.,river[i+1][1])+offset
  var axis=(end-raw)/(end.x-raw.x)
  var start=raw+axis*(maxf(393.,maxf(raw.x,450.) if raw.x>=442. else raw.x)-raw.x)
  var finish=raw+axis*(minf(505.,minf(end.x,442.) if end.x<=450. else end.x)-raw.x)
  var count=ceili((finish-start).length()/2.735)
  for j in count:
   var a=rooted(d,start.lerp(finish,float(j)/count))
   var b=rooted(d,start.lerp(finish,float(j+1)/count))
   var reach=(b-a)*Vector3(1.,0.,1.)
   var normal=reach.normalized().cross(top)
   var m=reach.length()
   var h=1.18
   var centre=(a+b)*.5+top*.21
   d.barrier(centre,Vector3(m+.007,h,.49)).rotation.y=atan2(-reach.z,reach.x)
   blocks+=1
   length0+=m
   coping(side,a-top*.423,b-top*.423,1.119,.228,Color("584d3f"))
   for row in 5:
    var width=m/5.
    var x=.0
    var shift=top*(row*.214-.374)+normal*(row-3)*.008
    var stagger=.45 if row%2 else 1.
    while x<m-.011:
     var last=minf(m,x+width*stagger)
     if m-last<.126:last=m
     stagger=1.
     var tint=Color(["93856e","8e7d63","766955","9f917b","7f7866"][rng.randi()%5]).darkened(.035*(4-row))
     coping(side,a.lerp(b,x/m)+shift,a.lerp(b,(last-.011)/m)+shift,.201,rnd(.244,.267),tint)
     x=last
   for k in 3:
    var p=a.lerp(b,k/3.)+top*.696
    var q=a.lerp(b,(k+1)/3.)+top*.696
    coping(side,p,q-reach.normalized()*.006,.124,.296,Color("908679").darkened(rnd(.0,.142)))
    coping(geo.layer(1),p+top*.123,q+top*.123,.014,.283,SNOW)
   if rng.randf()<.36 and absf(centre.x-446.)>7.23:
    willow(rooted(d,centre+normal*rnd(.84,1.38)),rnd(.86,1.76))
    bushes+=1
 var baked=geo.bake()
 for group in baked:
  var mesh=MeshInstance3D.new()
  mesh.name="Retaining"+group
  mesh.mesh=baked[group]
  mesh.mesh.surface_set_material(0,foliage if group=="Leaves" else masonry)
  if group=="Rubble":mesh.mesh.surface_set_material(1,riparian_bark)
  mesh.visibility_range_end=156. if group=="Rubble" else 121.
  if group=="Leaves":seasonal_canopy.add_child(mesh)
  else:lifeline.add_child(mesh)
 print("TW_RETAINING pieces=",blocks," length=",length0," shrubs=",bushes)

# Lamp 10 stands in the former planter by the corner of Szafa Butów.
# Move all three existing objects together: lantern, mast and halo. Only
# the vertices on the source cone profiles in road650.py are candidates.
func move_lamp(world,d):
 var src=Vector3(-245.876513,-6.963015,144.606686)
 var dest=Vector3(-253.44,-7.18547,148.66)
 var offset=dest-src
 var host=world.get_node("Krakowska")
 var mast=host.get_node("render650_597")
 var lens=host.get_node("lantern650_3")
 var mist=d.a.lamp_mist.halo
 var light=null
 for l in d.a.lamps:
  if l.global_position.distance_to(src+Vector3.UP*4.7)<.004:light=l
 if not light:return
 var work=[]
 var proofs=[]
 for obj in [mast,lens,mist]:
  if not obj.mesh or obj.mesh.get_surface_count()!=1:return
  var arr=obj.mesh.surface_get_arrays(0)
  var verts=arr[Mesh.ARRAY_VERTEX]
  var indices=arr[Mesh.ARRAY_INDEX]
  if indices==null or indices.is_empty():indices=PackedInt32Array(range(verts.size()))
  var check=PackedByteArray()
  check.resize(verts.size())
  var template=[[0.,.23],[.68,.16],[.6,.103],[4.8,.057],[5.23,.36],[5.55,.04]]
  if obj==lens:template=[[4.72,.17],[5.23,.29]]
  if obj==mist:template=[[4.975,0.]]
  for n in verts.size():
   var p=obj.global_transform*verts[n]-src
   if absf(p.x)>.37 or absf(p.z)>.37:continue
   var r=Vector2(p.x,p.z).length()
   for pair in template:
    if absf(p.y-pair[0])<.002 and absf(r-pair[1])<.002:
     check[n]=1
     break
  var total=0
  for i in range(0,indices.size(),3):
   var sum0=check[indices[i]]+check[indices[i+1]]+check[indices[i+2]]
   if sum0>0 and sum0<3:return
   if sum0==3:total+=1
  proofs.append(total)
  var motion=obj.global_basis.inverse()*offset
  for n in verts.size():
   if check[n]:verts[n]+=motion
  arr[Mesh.ARRAY_VERTEX]=verts
  work.append([obj,arr])
 print("TW_ALIGN_LAMP matching triangles ",proofs)
 if proofs!=[66,16,2]:return
 for pair in work:
  var target=pair[0]
  var next=ArrayMesh.new()
  next.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,pair[1])
  var prior=target.mesh.surface_get_material(0)
  if prior:next.surface_set_material(0,prior)
  target.mesh=next
 light.global_position+=offset
 # The historical fixtures used a continuously emissive material. All
 # of these lenses follow the same sky intensity as the actual lights.
 var glass=StandardMaterial3D.new()
 glass.albedo_color=Color("abb2b0")
 glass.roughness=.228
 glass.metallic=.276
 glass.emission_enabled=true
 glass.emission=Color("ffcd96")
 glass.emission_energy_multiplier=0.
 var controller=d.a
 for source in host.find_children("lantern650_*","MeshInstance3D",true,false):
  if source.mesh and source.mesh.get_surface_count()==1:source.set_surface_override_material(0,glass)
 var sync=Timer.new()
 sync.wait_time=.074
 sync.timeout.connect(func():glass.emission_energy_multiplier=2.852*smoothstep(.021,.87,controller.dark))
 d.add_child(sync)
 sync.start()
 var accent=Geo.new()
 var zinc=Color("3a4242")
 var trim=Color("59605a")
 var brass=Color("b29a6c")
 for row in [[.089,.284,.047,trim],[.162,.24,.046,zinc],[.662,.185,.092,trim],[.742,.142,.054,brass],
             [1.451,.111,.044,trim],[3.544,.086,.049,trim],[4.485,.112,.071,brass],[4.589,.137,.084,zinc],
             [4.689,.211,.072,trim],[5.24,.354,.047,zinc],[5.567,.074,.112,trim]]:
  var p=dest+Vector3.UP*(row[0]-row[2]*.5)
  accent.tube(p,p+Vector3.UP*row[2],row[1],row[3],2,16)
 for i in 6:
  var axis=Vector3(cos(i*PI/3.),0.,-sin(i*PI/3.))
  accent.tube(dest+Vector3.UP*4.72+axis*.17,dest+Vector3.UP*5.237+axis*.294,.023,zinc,2,6)
 var holder=MeshInstance3D.new()
 holder.mesh=accent.bake()["shell"]
 holder.name="Krakowska_10_Iron"
 d.add_child(holder)
 var body=d.barrier(dest+Vector3.UP*2.293,Vector3(.32,4.633,.32))
 body.name="Krakowska_10_Mast"
 print("TW_ALIGN_LAMP completed ",light.global_position)

# The legacy tree foot points refer to terrain, not the finished level
# of the sidewalk. Evaluate the triangles of the actual walk surface and
# fit each grille to its slope, including transitions at curb ramps.
func pits(region):
 var candidates={}
 var pit=Geo.new()
 var side=pit.layer(1)
 var iron=Color("4b4641")
 var earth=Color("45382d")
 var up=Vector3.UP
 for k in 40:
  var n=radial(k*TAU/40.)
  var p=radial((k+1)*TAU/40.)
  var c=earth.lightened(.025*(k%4))
  side.quad(n*.1+up*.041,p*.1+up*.041,p*.396+up*.018,n*.396+up*.018,up,c)
  side.quad(n*.396+up*.018,p*.396+up*.018,p*.627+up*.012,n*.627+up*.012,up,earth.darkened(.41))
  side.quad(n*.627+up*.012,p*.627+up*.012,p*.643-up*.112,n*.643-up*.112,n,iron)
  pit.tube(.386*n+up*.026,.619*n+up*.026,.015,iron,2,5,false)
  for r in [.39,.53,.626]:
   pit.tube(n*r+up*.026,p*r+up*.026,.017,iron,2,5,false)
 var item=pit.bake()["shell"]
 var hits=[]
 for u in region.find_children("sidewalk650_*","MeshInstance3D",true,false):
  if not u.mesh or not u.is_visible_in_tree() or not u.mesh.get_surface_count():continue
  if u.name=="sidewalk650_3":seat_planter(u)
  var arr=u.mesh.surface_get_arrays(0)
  var v=arr[Mesh.ARRAY_VERTEX]
  var ix=arr[Mesh.ARRAY_INDEX]
  if ix==null or ix.is_empty():ix=PackedInt32Array(range(v.size()))
  var tr=u.global_transform
  for i in range(0,ix.size(),3):
   var a=tr*v[ix[i]]
   var b=tr*v[ix[i+1]]
   var c=tr*v[ix[i+2]]
   var normal=(b-a).cross(c-a).normalized()
   if absf(normal.y)<.917:continue
   if normal.y<0.:normal=-normal
   var area=AABB(a,Vector3.ZERO).expand(b).expand(c).grow(.37)
   for p in avenue_bases:
    if not area.has_point(p):continue
    var y=a.y-((p.x-a.x)*normal.x+(p.z-a.z)*normal.z)/normal.y
    if y<p.y-.016 or y>p.y+.242:continue
    if candidates.has(p) and candidates[p].origin.y>=y:continue
    if not Geometry2D.point_is_inside_triangle(Vector2(p.x,p.z),Vector2(a.x,a.z),Vector2(b.x,b.z),Vector2(c.x,c.z)):continue
    var t=normal.cross(Vector3.BACK).normalized()
    candidates[p]=Transform3D(Basis(t,normal,t.cross(normal)),Vector3(p.x,y,p.z))
 for p in candidates:
  var frame=candidates[p]
  if p.distance_to(Vector3(-244.9573,-6.93598,144.0981))<.1:print("TW_SZAFABUTOW_PIT ",frame.origin)
  hits.append(frame)
 if hits.is_empty():return
 var batch=MultiMeshInstance3D.new()
 batch.name="Sidewalk_Grilles"
 batch.multimesh=MultiMesh.new()
 batch.multimesh.transform_format=MultiMesh.TRANSFORM_3D
 batch.multimesh.mesh=item
 batch.multimesh.instance_count=hits.size()
 for i in hits.size():batch.multimesh.set_instance_transform(i,hits[i])
 get_parent().add_child(batch)
 print("TW_GRILLES ",hits.size())
 # The old source has 8-sided uniform brown stems. Keep its taper,
 # anchor and collision envelope. Extra bark extends at most 18 mm.
 var saved=geo
 geo=Geo.new()
 for id in avenue_bases.size():
  var base=avenue_bases[id]
  var size0=avenue_scale[id]
  var start=base+Vector3.DOWN*.132
  var end=start+Vector3.UP*(3.52*size0)
  var hue=BARK.lightened((id%8)*.011)
  stem(start,end,size0*.22+.017,size0*.111+.014,hue,20)
  for k in 6:
   var n=radial(k*1.047+id*.546)
   var point=base+Vector3.UP*(.33+.131*sin(id+5.*k))+n*.185*size0
   stem(point,base+n*.326*size0+Vector3.DOWN*.061,.031,.083,hue,7)
  if id%3:
   var side0=radial(id*1.457)
   var center=base+Vector3.UP*size0*(1.17+.28*cos(id))
   stem(center,center+side0*(.208*size0+.03)+Vector3.UP*.096,.071,.036,hue.darkened(.094),9)
 var bark=MeshInstance3D.new()
 bark.name="Krakowska_Bark"
 bark.mesh=geo.bake()["shell"]
 var material=ShaderMaterial.new()
 material.shader=bark_shader
 bark.mesh.surface_set_material(0,material)
 get_parent().add_child(bark)
 geo=saved
 print("TW_TRUNK_SHEATH ",avenue_bases.size())


# The canopy beyond the public fence is visual scenery, derived from
# the skyline in the Goldhammera 10 orthophoto. Within the boundary the
# 13 measured planting locations use ordinary ground contact and collision.
func north_trees(d,templates,ring):
 var groups=[[],[],[]]
 var clouds=[[176.,-451.,3],[205.,-452.,3],[264.,-459.,4],[287.,-451.,3],
 [293.,-470.,3],[292.,-489.,4],[320.,-451.,3],[342.,-455.,4],
 [348.,-491.,3],[394.,-457.,4],[437.,-468.,4],[233.,-514.,3],
 [278.,-551.,4],[370.,-536.,4],[219.,-523.,4]]
 for rec in clouds:
  for i in rec[2]:
   var x=rec[0]+rnd(-6.5,6.5)
   var z=minf(-451.4,rec[1]+rnd(-6.,5.))
   var y=d.height(x,z)+sin(minf((-450.-z)*.017,1.571))*1.751
   var scale0=rnd(.921,1.37)
   var size=Vector3(scale0,rnd(.966,1.384)*scale0,scale0)
   var marker=Transform3D(Basis(Vector3.UP,rnd(-PI,PI)).scaled_local(size),Vector3(x,y-.371,z))
   var idx=rng.randi()%3
   groups[idx].append(marker)
 for i in groups.size():
  var pattern=templates[[0,2,3][i]]
  var points=groups[i]
  for part in ["Trunk","Twigs","Canopy"]:
   var obj=MultiMeshInstance3D.new()
   obj.multimesh=MultiMesh.new()
   obj.multimesh.transform_format=MultiMesh.TRANSFORM_3D
   obj.multimesh.mesh=pattern[part]
   obj.multimesh.instance_count=points.size()
   for k in points.size():obj.multimesh.set_instance_transform(k,points[k])
   obj.name="North_%d_%s"%[i,part]
   if part=="Canopy":seasonal_canopy.add_child(obj)
   else:ring.add_child(obj)
   obj.visibility_range_end=366.
   if part=="Twigs":obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 print("TW_NORTH_LINE ",groups[0].size()+groups[1].size()+groups[2].size())

# Four corners of the original raised bed. The replacement iron grate sits
# flush with the sloping footway, with the old fill below it.
func seat_planter(item:MeshInstance3D):
 if item.mesh.get_surface_count()!=1:return
 var arr=item.mesh.surface_get_arrays(0)
 var p=arr[Mesh.ARRAY_VERTEX]
 var ix=arr[Mesh.ARRAY_INDEX]
 if ix==null or ix.is_empty():ix=PackedInt32Array(range(p.size()))
 var corners=[Vector3(-247.0562,-6.84071,144.1426),Vector3(-244.868,-6.776352,142.8723),Vector3(-246.185,-6.815087,145.6432),Vector3(-243.9893,-6.75051,144.3838)]
 var hits=PackedByteArray()
 hits.resize(p.size())
 for n in p.size():
  var wp=item.global_transform*p[n]
  for cp in corners:
   if wp.distance_squared_to(cp)<.000009:
    hits[n]=1
    break
 var faces=0
 for n in range(0,ix.size(),3):
  var inside=hits[ix[n]]+hits[ix[n+1]]+hits[ix[n+2]]
  if inside==3:faces+=1
  elif inside>0:return
 if faces!=2:return
 var lower=item.global_transform.basis.inverse()*Vector3.DOWN*.101
 for n in p.size():
  if hits[n]:p[n]+=lower
 arr[Mesh.ARRAY_VERTEX]=p
 var rebuilt=ArrayMesh.new()
 rebuilt.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
 rebuilt.surface_set_material(0,item.mesh.surface_get_material(0))
 item.mesh=rebuilt
 print("TW_K20_SEATED ",faces)

func courtyard_trees(d,templates,ring):
 # No. 9 Waryńskiego. The lawn between the two stair wings has
 # one mature tree and two younger specimens. Use the seasonal canopy.
 for rec in [[431.18,-256.106,2.186],[441.219,-252.256,1.217],[424.89,-258.786,1.071]]:
  var foot=rooted(d,Vector3(rec[0],0.,rec[1]))
  var basis=Basis(Vector3.UP,rec[1]).scaled(Vector3.ONE*rec[2])
  for part in ["Trunk","Twigs","Canopy"]:
   var tree=MeshInstance3D.new()
   tree.mesh=templates[0][part]
   tree.name="Warynskiego_"+str(int(rec[0]))+"_"+part
   tree.transform=Transform3D(basis,foot-Vector3.UP*.28)
   if part=="Canopy":seasonal_canopy.add_child(tree)
   else:ring.add_child(tree)
   tree.visibility_range_end=181.
  d.barrier(foot+Vector3.UP*1.637,Vector3(.387*rec[2],3.682,.387*rec[2]))
