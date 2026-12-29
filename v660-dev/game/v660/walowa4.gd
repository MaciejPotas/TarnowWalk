extends "res://v660/walowa.gd"

# Wałowa 4. Keep the existing shop geometry including the 1.37 m
# recess in walowa.glb. Only its blocking collision covered the opening.
const EDGE=12.62766
const LEFT=1.746
const RIGHT=4.643
const LOW=3.72
const HIGH=6.73

func renew(city,world):
 d=city
 set_front(Vector2(45.995,-99.998),Vector2(50.385,-111.838))
 f.origin.y=0.
 var node=world.get_node("City/District walls/CollisionShape3D")
 var tr=f.affine_inverse()*node.global_transform
 var original=node.shape
 var faces=original.get_faces()
 var cut=[]
 for i in range(0,faces.size(),3):
  var a=tr*faces[i]
  if a.distance_to(Vector3(0.,18.39205,0.))>.001:continue
  var b=tr*faces[i+1]
  var c=tr*faces[i+2]
  var foot=Vector3(EDGE,3.242054,0.)
  if (b.distance_to(foot)<.001 and c.distance_to(Vector3(0.,3.020984,0.))<.001) or (b.distance_to(Vector3(EDGE,18.30205,0.))<.001 and c.distance_to(foot)<.001):
   cut.append(i)
 if cut.size()!=2:
  push_error("Wałowa 4: unexpected street collision")
  return
 var count=faces.size()
 cut.reverse()
 for i in cut:
  for j in 3:faces.remove_at(i)
 var inv=tr.affine_inverse()
 # Main plane in the winding of the original City triangles.
 for r in [[0.,LEFT,0],[RIGHT,EDGE,0],[LEFT,RIGHT,1],[LEFT,RIGHT,2]]:
  var x=r[0]
  var y=r[1]
  var xa=HIGH if r[2]==2 else lerpf(3.020984,3.242054,x/EDGE)
  var xb=LOW if r[2]==1 else lerpf(18.39205,18.30205,x/EDGE)
  var ya=HIGH if r[2]==2 else lerpf(3.020984,3.242054,y/EDGE)
  var yb=LOW if r[2]==1 else lerpf(18.39205,18.30205,y/EDGE)
  var a=inv*Vector3(x,xb,0.)
  var b=inv*Vector3(y,yb,0.)
  var c=inv*Vector3(y,ya,0.)
  var e=inv*Vector3(x,xa,0.)
  faces.append_array(PackedVector3Array([a,c,e,a,b,c]))
 var updated=original.duplicate()
 updated.set_faces(faces)
 node.shape=updated
 # Local physics for the threshold, reveals and closed oak door.
 stop(LEFT-.04,5.225,-.685,.08,3.01,1.37)
 stop(RIGHT+.04,5.225,-.685,.08,3.01,1.37)
 stop(3.1945,3.742,-.65,2.897,.084,1.42)
 stop(3.1945,5.225,-1.406,2.897,3.01,.072)
 stop(2.876,5.075,-1.22,1.506,2.68,.30)
 print("TW660 W4 opening ",JSON.stringify([count,faces.size(),cut]))
 shops()

func stop(x,y,z,w,h,b):
 var body=d.barrier(f*Vector3(x,y,z),Vector3(w,h,b))
 body.name="Walowa4Entry"+str(roundi(x*1000.))+"_"+str(roundi(y*1000.))
 body.rotation.y=yaw

func shops():
 var bronze=d.material("65513e",.427,.58)
 var pale=d.material("dacdb0",.86)
 var enamel=d.material("2c3032",.388,.238)
 var red=d.material("844431",.684)
 var fabric=d.material("64676b",.794)
 var hem=d.material("a4a19a",.735)
 # Direct photograph of the portal. The lettering records the pictured
 # use of both shops. The geometry is not tied to their present tenants.
 solid(3.195,6.536,.186,2.888,.758,.397,enamel)
 solid(3.195,6.52,.392,2.715,.676,.028,red)
 lettering(3.195,6.644,.418,"PIZZERIA",.244,"f1e0c3")
 lettering(3.195,6.345,.418,"RESTAURACJA",.123,"e3d3b8")
 solid(4.434,5.217,-.056,.283,1.832,.212,pale)
 for i in 6:lettering(4.434,5.866-.26*i,.063,"ROWERY"[i],.171,"242324")
 solid(3.821,4.728,-.491,.058,.455,.089,bronze)
 solid(2.96,4.714,-.978,.043,.368,.166,bronze)
 for x in [1.341,5.025]:
  solid(x,6.018,.132,.092,.064,.369,bronze)
  solid(x,6.089,.284,.162,.204,.156,pale)
 solid(1.256,4.113,.056,.811,.873,.119,red)
 solid(5.072,4.113,.056,.791,.873,.119,red)
 # Dark sloping canopy follows the surveyed width of the recess.
 d.box(f*Vector3(8.401,6.655,.59),Vector3(4.634,.075,1.34),fabric,yaw,Color.WHITE,.299,0.)
 for i in 32:
  var x=6.09+(i+.5)*.1445
  var h=.167+.087*sin(PI*(i%8+.5)/8.)
  solid(x,6.489-h*.5,1.209,.146,h,.048,hem)
  if i%4==0:
   d.box(f*Vector3(x-.072,6.708,.59),Vector3(.017,.018,1.34),hem,yaw,Color.WHITE,.299,0.)
 for x in [6.104,10.698]:
  d.box(f*Vector3(x,6.199,.586),Vector3(.042,.046,1.318),enamel,yaw,Color.WHITE,-.416,0.)
 for x in [6.51,7.452,8.398,9.341,10.28]:
  solid(x,5.065,-.127,.048,2.621,.065,enamel)
 solid(8.4,5.799,-.116,4.335,.072,.077,enamel)
 solid(8.4,3.924,-.078,4.383,.218,.153,enamel)
