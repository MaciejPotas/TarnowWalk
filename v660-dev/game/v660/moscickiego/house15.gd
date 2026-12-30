extends "res://v660/moscickiego/fronts.gd"

# Mościckiego 15, card NID 512382. U increases towards number 13.
const WASH=Color("dfd8ca")
const TRIM=Color("ece7da")
const CLOSED=Color("a99b7c")
const SEAMS=Color("827966")
const LEAD=Color("564e49")
const LIME=Color("949e39")
const TILE=Color("9c5633")
const BRICK=Color("8f4836")
const ZINC=Color("938e89")
var y0

func build(scene,datum):
 d=scene
 key="DB29"
 m.group="MOS_DB29"
 y0=datum
 plane(-399.37,37.20,-379.35,30.13)
 var c=span*.5
 box(c,y0+1.714,.097,span,4.809,.096,WASH)
 box(c,y0-.044,.138,span,1.067,.091,Color("bfb4a6"))
 for band in [[3.848,.071,.241],[3.951,.132,.284],[4.052,.07,.372]]:
  box(c,y0+band[0],band[2]*.5-.02,span,band[1],band[2],TRIM)
 for x in [1.90,3.89]:shutter(x)
 for x in [7.2,10.49,13.87]:timber(x)
 for x in [17.17,19.21]:shop(x,x<18.)
 tube(Vector3(-.106,y0+4.067,.371),Vector3(span+.09,y0+4.038,.371),.098,LEAD,2)
 for x in [.268,span-.213]:
  var foot=WALK.floor_sample(d,pt(x,0.,.42))
  tube(Vector3(x,y0+4.,.372),Vector3(x,y0+3.46,.221),.067,LEAD,2)
  tube(Vector3(x,y0+3.46,.221),Vector3(x,foot+.157,.221),.069,LEAD,2)
  tube(Vector3(x,foot+.157,.221),Vector3(x,foot+.089,.431),.071,LEAD,2)
  for yy in [.83,2.14,3.344]:
   tube(Vector3(x,y0+yy,.221),Vector3(x,y0+yy+.07,.221),.084,ZINC,2)
 chimney(7.10,6.26,10.06,1.04,.861,BRICK)
 chimney(18.07,5.95,10.03,1.23,.778,WASH)
 chimney(12.50,11.73,7.45,.654,.593,SEAMS)
 for pipe in [[17.25,3.88,8.35],[20.5,5.09,9.5],[20.91,3.62,8.04]]:
  var end=Vector3(pipe[0],y0+pipe[2],-pipe[1])
  tube(end-Vector3.UP*1.67,end-Vector3.UP*.028,.087,Color("b1b1ab"),1)
  tube(end-Vector3.UP*.046,end,.119,LEAD,2)
 skylight()
 # Ridge cap and verge follow the survey, including the small skew.
 var west=Vector3(-401.02,y0+9.21,31.35)
 var east=Vector3(-380.99,y0+9.19,24.26)
 m.tube(west,east,.098,TILE,1,10)
 m.tube(pt(-.03,y0+4.08,.12),west,.114,LEAD,1,8)
 m.tube(west,Vector3(-402.68,y0+4.15,25.46),.103,LEAD,1,8)
 plane(-402.68,25.46,-399.37,37.20)
 c=span*.5
 var old=Color("afa397")
 box(c,y0+1.771,.109,span,4.716,.086,old)
 var peak=west+normal*.152
 m.layer(1).quad(pt(0.,y0+4.129,.152),peak,peak,pt(span,y0+4.129,.152),normal,old)
 for i in 56:
  var corners=[]
  for j in [i,i+1]:
   var u=j*span/56.
   var h=.59+sin(j*.37)*.12+.071*cos(j*.833)+.061*sin(j*4.321)
   corners.append(pt(u,y0+h,.164))
   corners.append(pt(u,y0-.67,.164))
  m.layer(1).quad(corners[0],corners[1],corners[3],corners[2],normal,old.darkened(.142+.023*cos(i*.53)))
 box(span-1.118,y0+3.418,.197,.245,.031,.061,TRIM)
 for s in BOTH:box(span-1.196,y0+3.418+s*.041,.198,.104,.022,.059,TRIM,-s*.816)
 box(span-.857,y0+3.42,.18,.94,.361,.056,Color("953b35"))
 kana_label("15",span-.69,y0+3.42,.219,.00345,WHITE)
 var node=GEO._add(d,m.group,m.bake()[m.group],0.)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 print("TW_MOS DB29 ",y0," ",d.entrance_points.get(key,[]).size())

func shutter(x):
 var trim_bottom=WALK.floor_sample(d,pt(x,0.,.32))-.091
 box(x,(trim_bottom+y0+3.531)*.5,.156,1.665,y0+3.531-trim_bottom,.091,TRIM)
 box(x,y0+2.403,.213,1.427,1.918,.072,LEAD)
 var rise=0. if x<3. else .199
 box(x,y0+3.078+rise*.5,.287,1.407,.428-rise,.124,Color("d2c8ab"))
 var h=1.332+rise
 ribbed(pt(x,y0+1.446+h*.5,.293),Vector3(1.361,h,.078),CLOSED,Vector2(0.,roundf(h/.078)),.14)
 if x<3.:
  box(x-.417,y0+1.557,.343,.132,.052,.044,LEAD)
  box(x-.417,y0+1.521,.357,.047,.061,.041,LEAD)
 box(x,y0+1.379,.293,1.36,.129,.072,WASH)
 box(x,y0+3.525,.216,1.77,.066,.173,TRIM)

func timber(x):
 var y=y0+2.183
 box(x,y,.173,1.553,2.211,.101,TRIM)
 box(x,y,.244,1.42,2.083,.062,WOOD)
 glazing(x,y,.293,1.314,1.944)
 box(x,y+.488,.342,1.42,.086,.093,WOOD)
 box(x,y,.332,.068,1.96,.081,WOOD)
 box(x,y-1.049,.241,1.633,.089,.42,SEAMS)
 for s in BOTH:box(x+s*.659,y,.337,.057,1.998,.067,WOOD)

func shop(x,door):
 var floor0=entrance(x,.42,1.272,2.316) if door else y0+1.17
 var upper=y0+2.699
 var y=(upper+floor0)*.5
 var h=upper-floor0
 box(x,y,.164,1.449,h+.165,.129,WASH)
 box(x,y,.235,1.321,h+.086,.085,LEAD)
 glazing(x,y,.283,1.214,h-.081,door)
 for s in BOTH:
  box(x+s*.59,y,.331,.074,h,.061,WHITE)
  box(x,y+s*(h*.5-.026),.334,1.196,.061,.084,WHITE)
 box(x,y,.353,.054,h,.064,WHITE)
 box(x,y0+3.112,.241,1.58,.542,.117,TRIM)
 box(x,y0+3.112,.312,1.42,.408,.051,LIME)
 if door:
  box(x+.427,y-.111,.412,.048,.314,.087,LEAD)
  box(x-.258,y+.293,.336,.212,.29,.032,WHITE)
  box(x,floor0+.026,.307,1.447,.101,.481,SEAMS)
  box(x,floor0+.173,.34,1.16,.226,.083,WHITE)
 else:box(x,floor0-.095,.277,1.443,.098,.384,SEAMS)

func chimney(x,v,top,w,depth,tone):
 var y=y0+top
 var bottom=y0+(4.218 if v>10. else 8.15)
 box(x,(bottom+y-.096)*.5,-v,w,y-bottom-.096,depth,tone)
 if tone==BRICK:
  for i in 9:
   box(x,y-.147-.091*i,-v,w+.018,.014,depth+.019,SEAMS)
   for j in 3:
    box(x-.377+j*.293+(i%2)*.138,y-.19-.091*i,-v+depth*.5,.014,.078,.018,SEAMS)
 box(x,y-.071,-v,w+.181,.142,depth+.164,LEAD)
 for s in BOTH:box(x+w*s*.231,y+.008,-v,w*.324,.019,depth*.578,SLATE)

func skylight():
 var tilt=.688
 var ridge=rot*Basis(Vector3.RIGHT,tilt)
 var o=pt(18.7,y0+6.312,-2.5)
 m.box(o,Vector3(1.603,.146,.894),LEAD,1,0.,ridge)
 m.box(o+ridge.y*.094,Vector3(1.453,.046,.738),Color("536175"),2,0.,ridge)
 m.box(o+ridge.y*.119,Vector3(.048,.047,.773),ZINC,1,0.,ridge)
