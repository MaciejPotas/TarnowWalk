extends RefCounted

# OSM way 1032365459. Surveyed plan. Column spacing, finishes and clearance estimated.
static func build(d):
 var a=Vector3(-74.726,0.,96.196)
 var b=Vector3(-38.989,0.,86.576)
 var axis=(b-a).normalized()
 var across=Vector3(-axis.z,0.,axis.x)
 var yaw=atan2(-axis.z,axis.x)
 var feet=preload("res://v660/promenade.gd")
 var steel=d.material("586466",.41,.7)
 var seam=d.material("98a5a2",.33,.81)
 var curb=d.material("969183",.874)
 var frame=StaticBody3D.new()
 frame.name="Lot_osm-1032365459"
 d.add_child(frame)
 for j in 7:
  var center=a.lerp(b,j/6.)
  for end in [0,1]:
   var p=center+across*(.167+4.62*end)
   p.y=feet.floor_sample(d,p)
   var h=3.128-.265*end-p.y-3.307
   var post=p+Vector3.UP*(h*.5-.053)
   d.box(post,Vector3(.128,h+.15,.128),steel,yaw)
   d.box(p,Vector3(.283,.379,.275),curb,yaw)
   d.box(p+Vector3.UP*.197,Vector3(.226,.057,.223),seam,yaw)
   var hit=CollisionShape3D.new()
   # Each footing stands at a different grade below the common roof plane.
   var shape=BoxShape3D.new()
   shape.size=Vector3(.128,h+.15,.128)
   hit.shape=shape
   hit.position=post
   hit.rotation.y=yaw
   frame.add_child(hit)
   for s in [-1,1]:
    if (j==0 and s==-1) or (j==6 and s==1):continue
    d.box(Vector3(p.x,-.598-.265*end,p.z)+axis*.322*s,Vector3(.864,.081,.099),steel,yaw,Color.WHITE,0.,s*.722)
   if end:d.box(Vector3(p.x,-1.785,p.z)+across*.101,Vector3(.085,2.658,.089),seam,yaw)
  d.box(center+across*2.479-Vector3.UP*.438,Vector3(.119,.167,5.234),steel,yaw,Color.WHITE,.058)
 var mid=(a+b)*.5+across*2.473-Vector3.UP*.312
 d.box(mid,Vector3(37.39,.082,5.266),steel,yaw,Color.WHITE,.058)
 for end in [-1,1]:
  d.box(mid+across*end*2.615-Vector3.UP*(.153*end+.048),Vector3(37.42,.204,.079),seam,yaw)
 for i in 77:
  d.box(mid+axis*(i-38)*.49+Vector3.UP*.052,Vector3(.026,.037,5.247),seam,yaw,Color.WHITE,.058)
 for x in [-12.34,-6.17,0.,6.17,12.34]:
  d.box(mid+axis*x-Vector3.UP*.264,Vector3(.094,.066,1.287),d.lit,yaw,Color.WHITE,.058)
 var roof=d.barrier(mid,Vector3(37.39,.082,5.266))
 roof.name="CarportRoof_1032365459"
 roof.rotation=Vector3(.058,yaw,0.)
