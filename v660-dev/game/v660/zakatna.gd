extends RefCounted

# Three contiguous surveyed segments run along the sloping pavement.
# Interpolate the grade at their shared endpoints. The short third
# segment must retain its base and eave even though it has no window.
static func finish(d,face,mid,front,yaw,high,wall_color):
 var sample=preload("res://v660/promenade.gd")
 var street_normal=Vector3(.287,0.,.958).normalized()
 var a=Vector3(face[2].x,0.,face[2].y)
 var b=Vector3(face[3].x,0.,face[3].y)
 var ga=sample.floor_sample(d,a+street_normal*.2)
 var gb=sample.floor_sample(d,b+street_normal*.2)
 var slope=atan2(gb-ga,face[8])
 var span=Vector2(face[8],gb-ga).length()
 var grade=(ga+gb)*.5
 var shade=wall_color.darkened(.41)
 var body=mid+Vector3.UP*(grade+.082)+front*.095
 var cap=mid+Vector3.UP*(grade+.468)+front*.122
 d.box(body,Vector3(span+.014,.772*cos(slope),.16),d.plaster,yaw,shade,0.,slope)
 d.box(cap,Vector3(span+.014,.049,.204),d.plaster,yaw,shade.lightened(.12),0.,slope)
 d.box(mid+Vector3.UP*(high-.17)+front*.105,Vector3(face[8]+.008,.26,.23),d.trim,yaw)
 if d.measuring:
  var run=Basis.from_euler(Vector3(0.,yaw,slope)).x*span*.5
  var left=cap-run
  var right=cap+run
  print("TW660 Zakatna plinth ",JSON.stringify([face[1],[left.x,left.y,left.z],[right.x,right.y,right.z],ga,gb,high]))
