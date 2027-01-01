extends "res://v660/moscickiego/fronts.gd"

# Shared joinery and canopies of the two TSM blocks.
var floor_y=0.
const PLASTER=Color("f0e2c6")
const SAND=Color("df9c7d")
const PLINTH=Color("976455")
const FRAME=Color("f7f5e9")
const CREAM=Color("fff1e0")
const RECESS=Color("eac574")
const TIN=Color("585354")
const IRON=Color("402d32")
const OAK=Color("492c27")
const CAP=Color("743233")
var door_finish=OAK
var faces=[]
var count=0

func part(x,y,z,w,h,b,c):
 m.box(pt(x,floor_y+y,z),Vector3(w,h,b),c,GEO.PAINT if c in [PLASTER,SAND,PLINTH,CREAM,RECESS] else GEO.MATTE,0.,rot)

func rod(x,y,z,u,h,t,r,c):
 tube(Vector3(x,floor_y+y,z),Vector3(u,floor_y+h,t),r,c)

func solid(x,y,z,w,h,b,id):
 var body=d.barrier(pt(x,floor_y+y,z),Vector3(w,h,b))
 body.rotation.y=yaw
 body.name=key+"_"+id

func fill(a,b,low,high,c,z=0.):
 if b<=a or high<=low:return
 part((a+b)*.5,(low+high)*.5,z-.207,b-a,high-low,.414,c)

func light(x,y,w,h,style="",z=-.196):
 count+=1
 var cy=y+h*.5
 var entry=style.begins_with("Gate")
 var trim=door_finish if entry else FRAME
 part(x,cy,z-.102,w+.03,h+.02,.034,IRON)
 glazing(x,floor_y+cy,z-.052,w-.074,h-.064,count%17==3)
 for j in BOTH:
  part(x+j*(w*.5-.037),cy,z,.074,h,.107,trim)
  part(x,cy+j*(h*.5-.037),z,w,.074,.107,trim)
 if entry:
  var post=x+.238
  part(post,cy,z,.097,h,.114,trim)
  part(x+.562,cy,z+.01,.62,h-.08,.102,trim)
  part(x+.56,y+1.53,z+.077,.391,.332,.039,FRAME)
  part(x+.56,y+1.07,z+.084,.307,.297,.068,TIN)
  part(x-.324,y+.306,z+.012,1.08,.531,.114,trim)
  part(x-.324,y+1.691,z+.013,1.08,.069,.113,trim)
  rod(x+.119,y+.849,z+.121,x+.119,y+1.159,z+.121,.023,TIN)
  for dy in [.849,1.159]:rod(x+.119,y+dy,z+.121,x+.119,y+dy,z+.037,.022,TIN)
  solid(x,cy,z-.014,w,h,.136,style)
  d.entrance_points[key].append([pt(x,floor_y+cy,z+.054),normal,axis,h])
  return
 if w>.981:part(x,cy,z,.075,h,.11,FRAME)
 if style=="Door":
  part(x,y+.853,z,w,.088,.114,FRAME)
 else:
  part(x,y-.033,z+.137,w+.068,.064,.362,TIN)
 if style=="Bars":rail(x-w*.5,x+w*.5,y-.053,h+.124,z+.328,0)

func rail(a,b,y,h,z,cover):
 var w=b-a
 var x=(a+b)*.5
 if w<2.1:
  for e in BOTH:
   for q in [.113,h]:part(x+e*w*.5,y+q,z-.131,.032,.031,.286,IRON)
 var n=ceili(w/.132)
 for i in n+1:
  part(a+w*i/n,y+h*.5,z,.019 if i%5 else .034,h,.031,IRON)
 for q in [.113,h-.143,h]:part(x,y+q,z,w+.023,.041,.046,IRON)
 if cover:
  part(x,y+.428,z+.029,w-.061,.656,.033,PLINTH if cover==1 else TIN)

func course(a,b,y,h,list,c,z=0.):
 var prev=a
 for panel in list:
  var x=panel[0]
  var w=panel[1]
  var sill=panel[2]
  var high=sill+panel[3]
  var style=panel[4] if panel.size()>4 else ""
  var left=x-w*.5
  var right=x+w*.5
  fill(prev,left,y,h,c,z)
  fill(left,right,y,sill,c,z)
  fill(left,right,high,h,c,z)
  light(x,sill,w,panel[3],style,z-.196)
  prev=right
 fill(prev,b,y,h,c,z)

func pair_lights(a,b,y,flip=false):
 var join=a+.811 if flip else b-.811
 var l=[(a+join)*.5,join-a,y+.044 if flip else y+.891,2.214 if flip else 1.367,"Door" if flip else ""]
 var r=[(b+join)*.5,b-join,y+.891 if flip else y+.044,1.367 if flip else 2.214,"" if flip else "Door"]
 return [l,r]

func hood(x,h,drop=.858,depth=1.28,width=1.446,finish=CAP):
 var top=[Vector3(x-width,floor_y+h-drop,depth),Vector3(x+width,floor_y+h-drop,depth),Vector3(x+width,floor_y+h-drop,-.039),Vector3(x-width,floor_y+h-drop,-.039)]
 var l=Vector3(x-.141,floor_y+h,-.039)
 var r=Vector3(x+.141,floor_y+h,-.039)
 var layer=m.layer(1)
 for q in [[top[0],top[1],r,l],[top[1],top[2],r,r],[top[3],top[0],l,l],[top[2],top[3],l,r]]:
  var a=pt(q[0].x,q[0].y,q[0].z)
  var b=pt(q[1].x,q[1].y,q[1].z)
  var c=pt(q[2].x,q[2].y,q[2].z)
  var e=pt(q[3].x,q[3].y,q[3].z)
  var n=(b-a).cross(c-a).normalized()
  layer.quad(a,b,c,e,n,finish)
  layer.quad(e,c,b,a,-n,finish)
 for e in BOTH:
  tube(top[0 if e<0 else 1],l if e<0 else r,.036,OAK)
  rod(x+e*(width-.294),h-drop-.423,.021,x+e*(width-.294),h-drop+.006,depth-.025,.036,OAK)
 part(x,h-drop+.005,depth-.018,2.*width+.037,.046,.078,OAK)
 solid(x,h-drop+.005,depth-.018,2.*width+.037,.046,.078,"Eave"+str(int(x)))

func vertical(a,b,low,high,holes,c):
 var previous=low
 for opening in holes:
  var y=opening[2]
  var top=y+opening[3]
  fill(a,b,previous,y,c)
  course(a,b,y,top,[opening],c)
  previous=top
 fill(a,b,previous,high,c)
