extends RefCounted

# Municipal reference and the field alignment are recorded in docs/v660/east.md.
const ORIGIN=Vector3(446.17,-9.579,171.9)
static func build(d):
 var river=JSON.parse_string(FileAccess.get_file_as_string("res://v660/river.json"))
 var mesh=SurfaceTool.new()
 mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
 var prev=[]
 for i in river.size():
  var p=Vector2(river[i][0],river[i][1])
  var a=river[maxi(0,i-1)]
  var b=river[mini(i+1,river.size()-1)]
  var normal=Vector2(a[1]-b[1],b[0]-a[0]).normalized()
  var pair=[]
  for s in [-1,1]:
   var q=p+normal*s*4.2
   pair.append(Vector3(q.x,-12.25+.0012*(q.x-447.)-.0006*(q.y-171.),q.y))
  if i:
   for v in [prev[0],pair[0],prev[1],prev[1],pair[0],pair[1]]:
    mesh.set_normal(Vector3.UP)
    mesh.add_vertex(v)
  prev=pair
 var water=MeshInstance3D.new()
 water.name="Watok"
 water.mesh=mesh.commit()
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://v660/stream.gdshader")
 mat.set_shader_parameter("bump",d.a.detail.fields.powder)
 water.material_override=mat
 water.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 d.add_child(water)
 preload("res://v660/railing.gd").new().build(d,ORIGIN)
 var iron=d.material("23292b",.44,.63)
 var deck=d.material("636769",.53,.61)
 deck.normal_enabled=true
 deck.normal_texture=preload("res://world/market_market60_mineral_normal.png")
 deck.normal_scale=.46
 deck.uv1_triplanar=true
 deck.uv1_scale=Vector3.ONE*2.7
 var gold=d.material("ffffff",.33,.75)
 var concrete=d.material("847f74",.91)
 var bulb=d.material("ffe5b5",.24)
 bulb.emission_enabled=true
 bulb.emission=Color("ffcc8a")
 bulb.emission_energy_multiplier=3.1
 d.street_glass.append([bulb,bulb.emission_energy_multiplier,bulb.albedo_color])
 var rng=RandomNumberGenerator.new()
 rng.seed=65142
 d.barrier(ORIGIN+Vector3.DOWN*.108,Vector3(2.28,.216,21.4)).name="Kladka"
 d.box(ORIGIN+Vector3.DOWN*.05,Vector3(2.28,.1,21.4),deck)
 for i in range(-10,11):
  d.box(ORIGIN+Vector3(0.,-.19,i),Vector3(2.24,.19,.075),iron)
  if i%2==0:d.box(ORIGIN+Vector3(0.,.002,i),Vector3(2.18,.006,.014),iron)
 for s in [-1,1]:
  var side=ORIGIN+Vector3.RIGHT*s*1.065
  d.barrier(side+Vector3.UP*.54,Vector3(.093,1.08,20.86))
  for beam in [[-.24,.08,.42],[-.422,.24,.046],[-.13,.24,.05],[.069,.055,.064],[.321,.022,.026],[.86,.025,.026],[1.08,.063,.049]]:
   d.box(side+Vector3.UP*beam[0],Vector3(beam[1],beam[2],20.86),iron)
  for post in range(-6,7):
   d.box(side+Vector3(0.,.55,post*1.735),Vector3(.057,1.12,.057),iron)
  for j in 108:
   var p=side+Vector3.BACK*((j-53.5)*.19278)
   d.box(p+Vector3.UP*.59,Vector3(.016,.56,.018),iron)
   var cur=p+Vector3.UP*.326
   for k in range(1,10):
    var theta=k*.371
    var next=p+Vector3(0.,.323-.245*sin(theta),s*.088*(1.-cos(theta)))
    var delta=next-cur
    d.box((cur+next)*.5,Vector3(.018,delta.length()+.002,.019),iron,0.,Color.WHITE,atan2(delta.z,delta.y))
    cur=next
   if j%9 in [0,8]:
    var sign_bar=1. if j%9==0 else -1.
    var start=p+Vector3(0.,.826,0.)
    for k in range(1,17):
     var theta=k*.387
     var r=.131-.006*k
     var next=p+Vector3(0.,.683+r*cos(theta),sign_bar*(.049+r*sin(theta)))
     var delta=next-start
     d.box((start+next)*.5,Vector3(.017,delta.length()+.002,.018),iron,0.,Color.WHITE,atan2(delta.z,delta.y))
     start=next
   for q in [[0.,.966,.018,.193],[.06,1.041,.124,.016],[.114,.99,.016,.105],[.087,.943,.062,.016]]:
    d.box(p+Vector3(0.,q[1],q[0]),Vector3(.015,q[3],q[2]),iron)
   if rng.randf()<.19:
    var loc=p+Vector3(-s*.024,.934,.080)
    var c=Color(["b47636","bb9651","ac3341","c4c2b1","99343e","b0a896"][rng.randi()%6])
    d.box(loc+Vector3.DOWN*.056,Vector3(.029,.053,.048),gold,0.,c,rng.randf_range(-.24,.24))
    for k in [-1,1]:d.box(loc+Vector3(0.,-.008,k*.014),Vector3(.006,.049,.006),gold,0.,Color("b3afa4"))
    d.box(loc+Vector3.UP*.016,Vector3(.007,.007,.033),gold,0.,Color("b3afa4"))
  d.box(ORIGIN+Vector3(0.,-.52,9.94*s),Vector3(3.14,.91,.72),concrete)
  for end in [-1,1]:
   var at=side+Vector3(.116*s,0.,end*9.78)
   for piece in [[.15,.22,.38],[.435,.158,.22],[1.53,.087,2.14],[2.5,.16,.09],[2.61,.3,.056],[3.08,.43,.052],[3.14,.31,.078],[3.205,.18,.068],[3.29,.062,.106]]:
    d.box(at+Vector3.UP*piece[0],Vector3(piece[1],piece[2],piece[1]),iron,PI*.25)
   for h in [-1,1]:
    for k in [-1,1]:
     d.box(at+Vector3(h*.118,2.847,k*.118),Vector3(.024,.45,.024),iron,0.,Color.WHITE,k*.104,-h*.104)
   d.box(at+Vector3.UP*2.841,Vector3(.174,.378,.174),bulb)
   var light=OmniLight3D.new()
   light.position=at+Vector3.UP*2.72
   light.light_color=Color("ffc18c")
   light.light_energy=2.74
   light.omni_range=8.
   light.distance_fade_enabled=true
   light.distance_fade_begin=45.
   d.add_child(light)
