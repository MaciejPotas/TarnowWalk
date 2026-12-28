extends RefCounted

# Stepped stone parapet and iron cross rails on the north terrace.
static func floor_sample(d,p):
 var x=floori(p.x)
 var z=floori(p.z)
 var u=p.x-x
 var v=p.z-z
 var m=d.height(x,z)
 var k=d.height(x+1,z+1)
 if u>=v:return m*(1.-u)+d.height(x+1,z)*(u-v)+k*v
 return m*(1.-v)+d.height(x,z+1)*(v-u)+k*u

static func build(d):
 var ways=JSON.parse_string(FileAccess.get_file_as_string("res://v660/ways.json"))
 var stone=d.material("897769",.874)
 var iron=d.material("2d3536",.39,.68)
 var cap=d.material("bfae93",.79)
 var bricks=d.material("aa8b7d",.811)
 var bulb=d.material("fddaa2",.38)
 bulb.emission_enabled=true
 bulb.emission=Color("fbd69e")
 bulb.emission_energy_multiplier=3.271
 d.street_glass.append([bulb,bulb.emission_energy_multiplier,bulb.albedo_color])
 for key in ["P9","P10"]:
  var points=ways[key][2]
  var number=0
  var total=0.
  var chain=0.
  for i in range(1,points.size()):
   total+=Vector2(points[i-1][0],points[i-1][1]).distance_to(Vector2(points[i][0],points[i][1]))
  var rests=[]
  for dist in range(10,ceili(total)-5,23):
   if dist>=30 and dist%2==1:rests.append(dist)
  for i in range(1,points.size()):
   var a=Vector3(points[i-1][0],0.,points[i-1][1])
   var b=Vector3(points[i][0],0.,points[i][1])
   var axis=(b-a).normalized()
   var right=Vector3(-axis.z,0.,axis.x)*signf(axis.x)
   var yaw=atan2(-axis.z,axis.x)
   var segments=ceili(a.distance_to(b)/1.981)
   for j in segments:
    var start=a.lerp(b,float(j)/segments)
    var end=a.lerp(b,(j+1.)/segments)
    var middle=(start+end)*.5
    var distance=chain+start.distance_to(end)*.5
    chain+=start.distance_to(end)
    var landing=false
    for pos in rests:
     if absf(distance-pos)<3.15:landing=true
    if absf(middle.x-446.17)<5.2:continue
    var u=start+right*1.704
    var v=end+right*1.704
    u.y=floor_sample(d,start+right*1.243)
    v.y=floor_sample(d,end+right*1.243)
    var p=(u+v)*.5
    var span=u.distance_to(v)
    var tilt=asin(clampf((v.y-u.y)/span,-1.,1.))
    var hit=d.barrier(p+Vector3.UP*.431,Vector3(span+.013,1.271,.112))
    hit.rotation=Vector3(0.,yaw,tilt)
    d.box(u+Vector3.UP*.523,Vector3(.069,1.154,.071),iron,yaw)
    d.box(u+Vector3.UP*1.122,Vector3(.107,.102,.107),iron,yaw)
    for h in [.161,.946,1.066]:
     d.box(p+Vector3.UP*h,Vector3(span+.037,.047,.061),iron,yaw,Color.WHITE,0.,tilt)
    for s in [-1,1]:
     var slope=atan2(v.y-u.y+s*.748,start.distance_to(end))
     var width=Vector2(start.distance_to(end),v.y-u.y+s*.748).length()
     d.box(p+Vector3.UP*.544+right*s*.014,Vector3(width,.027,.029),iron,yaw,Color.WHITE,0.,slope)
    d.box(p-Vector3.UP*.322,Vector3(span+.04,.768,.312),stone,yaw,Color.WHITE,0.,tilt)
    d.box(p+Vector3.UP*.025,Vector3(span+.03,.09,.38),cap,yaw,Color.WHITE,0.,tilt)
    if absf(p.x-446.17)>17.:
     var inner=p-right*(5.32 if landing else 3.436)
     inner.y=floor_sample(d,inner)
     d.box(inner,Vector3(span+.033,1.025,.286),bricks,yaw,Color.WHITE,0.,tilt)
     d.box(inner+Vector3.UP*.499,Vector3(span+.031,.108,.381),cap,yaw,Color.WHITE,0.,tilt)
     d.barrier(inner,Vector3(span,1.036,.304)).rotation=Vector3(0.,yaw,tilt)
     for layer in 4:
      d.box(inner+right*.149+Vector3.UP*(.023+.117*layer),Vector3(span,.011,.021),stone,yaw,Color.WHITE,0.,tilt)
    if number%12==6 and not landing:
     var at=p-right*3.417
     d.box(at+Vector3.UP*1.988,Vector3(.102,3.737,.109),iron,yaw)
     d.box(at+Vector3.UP*3.792,Vector3(.437,.082,.437),iron,yaw)
     d.box(at+Vector3.UP*3.52,Vector3(.27,.427,.27),bulb,yaw)
     for s in [-1,1]:
      for h in [-1,1]:d.box(at+Vector3(.14*s,3.52,.14*h),Vector3(.034,.49,.034),iron)
     d.box(at+Vector3.UP*3.27,Vector3(.359,.091,.359),iron,yaw)
     var lamp=OmniLight3D.new()
     lamp.position=at+Vector3.UP*3.406
     lamp.light_energy=3.114
     lamp.light_color=Color("ffc781")
     lamp.omni_range=10.4
     lamp.distance_fade_enabled=true
     lamp.distance_fade_begin=49.
     d.add_child(lamp)
    number+=1
