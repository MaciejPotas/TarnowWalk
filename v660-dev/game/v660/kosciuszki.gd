extends "res://v660/zydowska.gd"

# Former municipal school at Kościuszki 9, DA65. South street face,
# parapet clock and 1892 ironwork from the two Wikimedia detail photos.
const FIRED=Color("b17454")
const SHALE=Color("734637")
const COURSE=Color("c4865a")
const FACING=Color("9b6141")
const LEAD=Color("494246")
const GLAZE=Color("eee9dd")
var completed=0

func streets(district):
 d=district
 address=9
 rng.seed=1892
 m.group="Kosciuszki_9_DA65"
 grades[m.group]=-12.745
 for row in [[Vector2(-627.3,255.98),Vector2(-616.08,254.63)],[Vector2(-611.27,254.08),Vector2(-600.02,252.63)]]:
  plane(row[0],row[1])
  brick_wall()
  for i in 3:
   var x=L*(i+.54)/3.08
   kosciuszki_sash(x,-5.385,1.772,2.426)
   kosciuszki_sash(x,-9.843,1.748,2.557)
   box(x,-7.006,.237,1.581,.319,.118,CHAMFER_K)
   box(x,-7.022,.296,.26,.159,.079,LEAD,2)
  for i in 42:
   box((i+.5)*L/42.,-2.651,.324,.158,.226,.139,COURSE)
  var cx=.227*L if row[0].x< -620 else .385*L
  box(cx,-1.16,-3.,1.949,4.425,1.049,FACING)
  box(cx,1.029,-3.,2.192,.264,1.255,LEAD,2)
  box(cx,.804,-3.,2.051,.193,1.154,COURSE)
 plane(Vector2(-616.02,255.23),Vector2(-611.2,254.66))
 brick_wall()
 var x=L*.5
 for s in S:
  var post=x+s*2.114
  box(post,-6.79,.348,.581,10.818,.326,FACING)
  box(post,-1.477,.429,.884,.308,.494,CHAMFER_K)
  box(post,-1.281,.463,.967,.102,.557,LEAD,2)
  for j in 6:box(post,-1.178+.098*j,.451,.972-.144*j,.106,.56-.073*j,LEAD,2)
  kosciuszki_sash(x+s*.706,-5.371,1.227,2.457)
 voussoirs(x,-4.082,1.51,.419)
 portal(x,2.251,-8.956,.395,3,Color("422f29"),false,.412)
 voussoirs(x,-8.992,1.284,.398)
 box(x,-8.655,.467,.423,.542,.263,CHAMFER_K)
 plaque(x-1.566,-10.26,.596,"9",.239,IVORY)
 box(x-1.564,-10.758,.511,.651,.204,.081,Color("902c21"))
 box(x,-9.343,.756,2.979,.104,1.534,LEAD,2)
 for s in S:beam(Vector3(x+s*1.22,-9.342,1.427),Vector3(x+s*1.22,-8.813,.438),.021,LEAD,2)
 gable(x)
 install_fronts()
 return completed

const CHAMFER_K=Color("b8a082")
func brick_wall():
 var base=minf(level(.2),level(L-.2))-.716
 box(L*.5,(base-2.056)*.5,.079,L,-2.056-base,.191,FIRED)
 box(L*.5,(base-11.456)*.5,.183,L,-11.456-base,.193,CHAMFER_K)
 box(L*.5,-11.407,.227,L,.136,.292,SHALE)
 for k in 6:box(L*.5,-11.249+k*.594,.195,L,.087,.067,SHALE)
 for y in [-7.601,-2.966,-2.382]:
  box(L*.5,y,.252,L,.179,.241,SHALE)
  box(L*.5,y+.13,.288,L,.08,.381,COURSE)
  box(L*.5,y+.202,.297,L,.065,.411,LEAD,2)
 for i in range(1,16):
  var u=rng.randf_range(.36,L-.36)
  box(u,rng.randf_range(-11.,-2.98),.177,.238,.071,.016,COURSE if i%2 else SHALE)

 completed+=1

func kosciuszki_sash(x,y,w,b):
 plain_sash(x,y,w,b,GLAZE,.295)
 box(x,y+.393,.447,w,.093,.092,GLAZE)
 box(x,y-b*.5-.122,.367,w+.219,.154,.401,CHAMFER_K)
 for s in S:box(x+s*(w*.5+.089),y,.327,.134,b+.205,.242,SHALE)
 voussoirs(x,y+b*.5+.038,w*.5+.173,.264)

func voussoirs(x,y,r,h):
 for j in 19:
  var t=(j-9.)/9.
  var tilt=atan2(-2.*h*t,r)
  box(x+t*r,y+h*(1.-t*t),.413,2.*r/19.,.34,.279,COURSE if j%2 else FACING,1,tilt)
  box(x+t*r,y+h*(1.-t*t)+.225,.441,.112*r,.089,.302,SHALE,1,tilt)

func gable(x):
 for k in 6:
  var w=4.799-.836*k
  var y=-1.945+k*.518
  box(x,y,.111,w,.558,.741,FIRED)
  for s in S:
   var end=x+s*(w*.5-.204)
   box(end,y+.256,.172,.475,.073,.829,LEAD,2)
   box(end-s*.172,y-.547,.515,.216,.446,.113,SHALE)
 box(x,-2.539,.518,2.863,.622,.149,CHAMFER_K)
 plaque(x,-2.407,.624,"SZKOŁA LUDOWA MIEJSKA",.134,SHALE)
 plaque(x,-2.659,.624,"IMIENIA TADEUSZA KOŚCIUSZKI",.111,SHALE)
 var y=-1.326
 dot(x,y,.505,.814,SHALE,.127)
 dot(x,y,.587,.538,Color("b59564"),.119)
 for j in 36:
  var t=TAU*j/36.
  box(x+.695*cos(t),y+.695*sin(t),.599,.286,.107,.166,FIRED if j%2 else COURSE,1,t)
  if j%3==0:box(x+.441*cos(t),y+.441*sin(t),.691,.173,.041,.046,LEAD,2,t)
 dot(x,y,.674,.217,LEAD,.104)
 beam(Vector3(x,y,.774),Vector3(x-.344,y-.286,.774),.029,LEAD,2)
 beam(Vector3(x,y,.774),Vector3(x+.188,y+.163,.774),.033,LEAD,2)
 box(x,-.195,.556,.439,.49,.204,CHAMFER_K)
 for k in 8:
  var a=k*TAU/8.
  box(x+.095*cos(a),-.195+.095*sin(a),.681,.179,.034,.045,LEAD,2,a)
 beam(Vector3(x,.872,.251),Vector3(x,2.643,.251),.026,LEAD,2)
 beam(Vector3(x-.464,2.304,.251),Vector3(x+.527,2.304,.251),.019,LEAD,2)
 for s in S:
  for k in 2:arc(x+s*.107,1.031+k*.246,.243,.106,.105,.018,LEAD,0.,TAU)
 box(x+.245,2.188,.264,.478,.217,.045,LEAD,2)
 plaque(x+.245,2.188,.301,"1892",.133,IVORY)
