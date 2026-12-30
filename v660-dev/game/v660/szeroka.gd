extends RefCounted

# Geodetic edge endpoints and the measured wall/roof break of every street face.
# https://neodom.pl/storage/media/images/full/20240507093948_1.jpg
# https://neodom.pl/storage/media/images/full/20240221131018_1.JPG
var d
var axis
var face
var angle
var origin
var sandstone
var white
var plaster
var dark
var zinc
var frame
var sienna
var grey
var blue
var ink
var ashlar
var accents
var rng=RandomNumberGenerator.new()
func point(x,y,z):
 return origin+axis*x+Vector3.UP*y+face*z
func bar(x,y,z,w,h,depth,m,tilt=0.):
 d.box(point(x,y,z),Vector3(w,h,depth),m,angle,Color.WHITE,0.,tilt)
func line(a,b):
 origin=a
 axis=(b-a).normalized()
 face=Vector3(-axis.z,0.,axis.x)
 angle=atan2(-axis.z,axis.x)
 return a.distance_to(b)
func sash(x,y,w,h,style,lit):
 bar(x,y,.129,w+.293,h+.326,.188,sandstone)
 bar(x,y,.231,w+.057,h+.073,.126,dark)
 bar(x,y,.28,w-.036,h-.046,.036,white)
 bar(x,y,.308,w-.153,h-.178,.034,d.panes[int(lit)])
 bar(x,y-h*.098,.34,.083,h*.761,.065,white)
 bar(x,y+h*.236,.338,w-.079,.094,.069,white)
 bar(x,y-h*.5-.124,.241,w+.43,.142,.466,white)
 var level=y+h*.5+.213
 if style==1:
  for i in 12:
   var theta=.588+(i+.5)*1.9656/12.
   bar(x+1.141*cos(theta),level-.562+1.114*sin(theta),.255,.217,.132,.368,sandstone,theta+PI*.5)
  bar(x,level+.54,.273,.207,.185,.411,white)
 elif style==2:
  for s in [-1,1]:
   bar(x+s*.457,level+.29,.266,1.043,.121,.378,white,-.436*s)
   bar(x+s*.46,level+.19,.22,1.02,.054,.226,zinc,-.436*s)
 if style in [1,2]:bar(x,level+.07,.279,w+.6,.086,.416,sandstone)
 if style==3:
  bar(x,level,.213,w+.421,.145,.28,sandstone)
  bar(x,level+.113,.261,w+.637,.104,.41,white)
  for s in [-1,1]:
   bar(x+s*.672,level-.155,.248,.142,.312,.227,sandstone)
func lettering(x,y,z,text,size,col):
 var tag=Label3D.new()
 tag.text=text
 tag.font_size=64
 tag.pixel_size=size/64.
 tag.modulate=col
 tag.position=point(x,y,z)
 tag.rotation.y=angle
 tag.visibility_range_end=67.
 tag.outline_size=0
 d.add_child(tag)
func street_signs():
 var road=preload("res://v660/promenade.gd")
 for pt in [Vector3(421.28,0.,-23.03),Vector3(423.48,0.,-23.84),Vector3(425.34,0.,-25.153),Vector3(426.37,0.,-27.05)]:
  var y=road.floor_sample(d,pt)
  pt.y=y
  d.box(pt,Vector3(.228,.105,.226),grey,angle)
  d.box(pt+Vector3.UP*.423,Vector3(.112,.882,.109),white,angle)
  for level in [.28,.611]:
   d.box(pt+Vector3.UP*level,Vector3(.115,.151,.113),accents,angle)
  d.box(pt+Vector3.UP*.869,Vector3(.12,.044,.119),zinc,angle)
  d.barrier(pt+Vector3.UP*.433,Vector3(.13,.872,.13)).rotation.y=angle
 var park=Vector3(424.914,0.,-43.68)
 park.y=road.floor_sample(d,park)
 d.box(park+Vector3.UP*1.436,Vector3(.081,2.973,.087),zinc,angle)
 d.barrier(park+Vector3.UP*1.436,Vector3(.092,2.963,.097))
 d.box(park+Vector3.UP*2.569,Vector3(.674,.781,.069),white,.133)
 d.box(park+Vector3.UP*2.569+Vector3(.005,0.,.04),Vector3(.622,.729,.029),ink,.133)
 var tag=Label3D.new()
 tag.text="P"
 tag.font_size=84
 tag.pixel_size=.008
 tag.position=park+Vector3(.013,2.56,.073)
 tag.rotation.y=.133
 tag.outline_size=0
 tag.visibility_range_end=64.
 d.add_child(tag)
func entry(x,y,w):
 bar(x,y+1.86,.196,w+.576,3.98,.222,sandstone)
 bar(x,y+1.81,.219,w+.042,3.684,.227,dark)
 for side in [-1,1]:
  bar(x+side*w*.242,y+1.511,.353,w*.455,2.978,.083,frame)
  bar(x+side*w*.242,y+1.937,.407,w*.352,1.841,.039,d.panes[0])
  bar(x+side*.126,y+1.286,.459,.048,.329,.082,zinc)
 bar(x,y+3.332,.356,w-.126,.483,.064,d.panes[1])
 bar(x,y+3.878,.248,w+.789,.178,.491,white)
func soft_light(x,y,z,reach,power):
 var lamp=OmniLight3D.new()
 lamp.position=point(x,y,z)
 lamp.light_color=Color("ffdaa6")
 lamp.light_energy=power
 lamp.omni_range=reach
 lamp.distance_fade_enabled=true
 lamp.distance_fade_begin=22.
 lamp.distance_fade_length=11.
 d.add_child(lamp)

func arch(x,bottom,w,glass):
 var spring=3.116
 var radius=w*.5
 var height=spring-bottom
 var shade=d.panes[1] if glass else frame
 bar(x,bottom+.5*height,.257,w,height,.157,shade)
 for s in [-1,1]:
  bar(x+s*(radius+.118),bottom+.5*height,.316,.231,height,.316,sandstone)
  bar(x+s*(radius+.117),spring,.328,.315,.115,.369,white)
  bar(x+s*(radius-.047),bottom+.5*height,.36,.078,height,.123,dark)
  if not glass:
   for y in [.6,1.694]:
    bar(x+s*w*.231,bottom+y,.355,w*.346,.82,.078,dark)
    bar(x+s*w*.231,bottom+y,.398,w*.296,.747,.029,frame)
   bar(x+s*.095,bottom+1.215,.417,.047,.348,.093,zinc)
 for i in 28:
  var r=(i+.5)/28.*2.-1.
  var rise=radius*sqrt(1.-r*r)
  bar(x+r*radius,spring+rise*.5,.249,w/28.+.001,rise+.016,.167,d.panes[0])
 for i in 19:
  var t=(i+.5)*PI/19.
  var center=radius+.103
  bar(x+cos(t)*center,spring+sin(t)*center,.308,.187*center,.239,.226,sandstone,t+PI*.5)
  if i%3==0:
   bar(x+cos(t)*radius*.5,spring+sin(t)*radius*.5,.354,radius,.043,.049,dark,t)
 bar(x,spring+radius+.116,.376,.267,.366,.326,white)
 bar(x,spring,.369,w,.109,.133,dark)
 bar(x,bottom+.5*height,.376,.088,height,.091,dark)
 if glass:bar(x,bottom+.279,.319,w,.558,.249,grey)
 else:
  var brass=d.material("b68a49",.48,.61)
  soft_light(x,spring+.741,1.068,5.88,2.67)
  for s in [-1,1]:
   for k in 3:
    var y=bottom+(.157+(k+.5)*(height-.321)/3.)
    var h=(height-.433)/3.
    bar(x+s*w*.238,y,.425,w*.389,h,.046,dark)
    bar(x+s*w*.238,y,.454,w*.354,h-.116,.037,frame)
    for t in [-1,1]:
     bar(x+s*w*.238+t*w*.145,y,.479,.031,h-.216,.061,sienna)
     bar(x+s*w*.238,y+t*(h*.5-.108),.479,w*.303,.039,.061,sienna)
   for step in [.442,height-.513]:
    bar(x+s*.863,bottom+step,.508,.486,.072,.062,zinc)
    for k in 3:bar(x+s*(.691+.154*k),bottom+step,.548,.028,.028,.03,brass)
   bar(x+s*.154,bottom+1.316,.506,.122,.465,.064,brass)
   bar(x+s*.154,bottom+1.326,.556,.046,.276,.073,dark)
   bar(x+s*1.548,spring-.319,.47,.282,.649,.394,dark)
   bar(x+s*1.548,spring-.311,.526,.223,.519,.313,d.lit)
   soft_light(x+s*1.548,spring-.311,.98,3.377,1.179)
func main(length,n,door,corner=false):
 var mid=length*.5
 bar(mid,6.64,.065,length+.011,15.872,.128,plaster)
 bar(mid,1.69,.105,length+.033,6.314,.139,sandstone)
 bar(mid,-.169,.166,length+.016,2.196,.094,ashlar)
 for i in 9:bar(mid,1.004+i*.412,.181,length,.028,.044,grey)
 for y in [.94,4.959,5.214,9.748,13.859,14.379,14.567]:
  if y<1. and door>=0:
   var left=(door+.5)*length/n-1.355
   var right=length-left-2.71
   for seg in [[left*.5,left],[length-right*.5,right]]:
    bar(seg[0],y,.247,seg[1],.151,.364,sandstone)
    bar(seg[0],y-.107,.162,seg[1],.063,.17,grey)
   continue
  bar(mid,y,.247,length+.093,.151 if y!=9.748 else .088,.364,white if y>13. else sandstone)
  bar(mid,y-.107,.162,length+.059,.063,.17,zinc if y>14. else grey)
 for i in n:
  var x=(i+.5)*length/n
  var outer=(i in [0,n-1])
  var street=d.height(point(x,0.,0.).x,point(x,0.,0.).z)
  if n==8 and i==door:arch(x,street,2.273,false)
  elif i==door:entry(x,street,1.992)
  else:
   sash(x,2.846,1.44,2.127,0,rng.randf()<.23)
   bar(x,.367,.229,1.015,.643,.069,dark)
   for k in 6:bar(x+(k-2.5)*.148,.367,.285,.031,.678,.047,zinc)
  sash(x,7.218,1.355,2.34,1 if outer else 2,rng.randf()<.32)
  sash(x,11.947,1.348,2.255,3,rng.randf()<.21)
  bar(x,14.106,.198,1.12,.277,.158,grey)
  for k in range(-2,3):bar(x+.209*k,14.106,.287,.104,.189,.04,sandstone)
  if not outer and i%2:bar(x+length/n*.499,9.56,.141,.174,8.74,.117,sandstone)
 if n==5:
  lettering(mid,4.582,.402,"MAŁOPOLSKA WYŻSZA SZKOŁA EKONOMICZNA",.368,Color("19325c"))
  bar(mid-1.436,2.67,.234,.55,.72,.166,ink)
  for i in 4:bar(mid-1.436,2.872-.119*i,.332,.413,.023,.049,white)
  for sign_panel in [-1,1]:
   bar(mid+sign_panel*1.167,2.338,.314,.181,3.669,.285,ashlar)
   bar(mid+sign_panel*1.165,4.203,.343,.429,.227,.332,white)
  bar(mid,3.459,.369,1.976,.103,.096,frame)
  bar(mid,3.92,.403,.081,.598,.103,frame)
 if corner:
  bar(mid,6.066,1.421,2.614,1.041,.072,ink)
  bar(mid,5.723,1.473,2.602,.235,.047,white)
  lettering(mid-.68,6.162,1.476,"MWSE",.264,Color("fff3e1"))
  lettering(mid+.473,6.223,1.476,"Małopolska Wyższa",.114,Color("fff8e4"))
  lettering(mid+.473,6.062,1.476,"Szkoła Ekonomiczna",.114,Color("fff8e4"))
  lettering(mid,5.728,1.505,"w Tarnowie",.126,Color("213a62"))
  d.balcony(point(mid,5.92,.261),axis,face,angle,2.157)
  bar(mid,5.469,.591,2.183,.167,1.107,sandstone)
  for s in [-1,1]:
   bar(mid+.685*s,5.14,.377,.264,.478,.648,sandstone)
 else:
  var x=length-.293
  bar(x,6.986,.322,.111,14.441,.127,zinc)
  for i in 8:bar(x,.327+1.89*i,.319,.147,.072,.15,dark)
func adjacent(length):
 var mid=length*.5
 bar(mid,7.15,.059,length,14.839,.118,sienna)
 bar(mid,2.156,.116,length,4.891,.139,sandstone)
 for i in 9:bar(mid,.927+i*.431,.209,length,.033,.069,grey)
 for y in [4.93,9.591,13.886,14.424]:
  bar(mid,y,.215,length,.18,.356,white)
  bar(mid,y-.143,.201,length,.112,.276,grey)
 for j in 5:
  var center=(j+.5)*length/5.
  var pos=point(center,0.,0.)
  var bottom=d.height(pos.x,pos.z)
  if j in [0,4]:arch(center,bottom,2.307,true)
  elif j==2:entry(center,bottom,1.911)
  else:
   var width=length/5.-.584
   var h=4.217-bottom
   bar(center,bottom+h*.5,.221,width+.166,h+.126,.24,dark)
   bar(center,bottom+h*.5,.363,width,h-.328,.087,d.panes[0])
   for k in range(-1,2):bar(center+k*.25*width,bottom+h*.5,.428,.079,h-.228,.088,frame)
   bar(center,3.563,.426,width,.134,.126,frame)
   bar(center,bottom+.38,.429,width,.769,.147,frame)
   # Recessed display cabinets with shelf lights, wood dividers and glazed bays.
   for level in 3:
    var shelf_y=bottom+.873+level*.651
    bar(center,shelf_y,.417,width-.062,.053,.172,zinc)
    for bay in 4:
     var x=center+width*(bay-1.5)*.25
     var finish=[sienna,blue,ashlar,grey][(bay+j+level)%4]
     for n in 3:
      var rise=rng.randf_range(.187,.445)
      bar(x+(n-1)*.177,shelf_y+rise*.5,.436,.142,rise,.059,finish if n!=1 else sandstone)
      bar(x+(n-1)*.177,shelf_y+rise*.7,.468,.092,.03,.017,white)
     bar(x,shelf_y+.043,.507,.206,.083,.012,white)
   bar(center,3.456,.523,width,.046,.138,d.lit)
   for bay in range(-1,2):bar(center+bay*.25*width,bottom+h*.5,.531,.067,h-.192,.088,frame)
   for bay in 4:bar(center+width*(bay-1.5)*.25,2.638,.572,.018,1.813,.016,zinc,-.09)
 for i in 7:
  var x=(i+.5)*length/7.
  sash(x,7.141,1.363,2.37,1,i in [2,3,5])
  sash(x,11.828,1.367,2.297,3,i==2)
  if i==3:
   var span=length*3./7.-.291
   d.balcony(point(x,5.838,.308),axis,face,angle,span)
   for k in range(-7,8):
    var dx=k*span/16.
    bar(x+dx,6.343,1.386,.021,.928,.022,d.metal)
    for sign in [-1,1]:
     bar(x+dx+.091*sign,6.249,1.383,.022,.437,.028,d.metal,.446*sign)
     bar(x+dx+.091*sign,6.638,1.383,.022,.437,.028,d.metal,-.446*sign)
   for k in [-1,0,1]:
    bar(x+k*length/7.,5.551,.763,.313,.479,.883,sandstone)
  for offset in [-1,0,1]:bar(x+.624*offset,14.113,.292,.285,.342,.342,white)
func shop(length,tone,base,eave,sides):
 var mid=length*.5
 bar(mid,(base+eave)*.5,.046,length,eave-base,.143,tone)
 for h in [base+3.774,eave-.123]:
  bar(mid,h,.227,length,.185,.318,white)
  bar(mid,h-.156,.194,length,.128,.241,grey)
 for i in sides:
  var x=(i+.5)*length/sides
  sash(x,eave-2.14,1.221,1.984,0,rng.randf()<.21)
  var loc=point(x,0.,0.)
  var floor_y=d.height(loc.x,loc.z)
  if tone==white:
   # Two separate shop entrances below the pale, four-bay front on Szeroka.
   var pink=d.material("a0305e",.68)
   var trim=pink if i<2 else dark
   var w=length/sides-.57
   var y=floor_y
   var h=base+3.664-y
   var sign_height=.685 if i<2 else .578
   var high=h-sign_height-.127
   if i==0:
    bar(x+1.326,y+h-.432,.263,4.974,.694,.269,pink)
    lettering(x+1.319,y+h-.423,.405,"MODA",.372,Color("f6e5d6"))
   if i==2:lettering(x+1.332,y+h-.421,.282,"SALON",.424,Color("33282a"))
   if i in [1,3]:
    for s in [-1,1]:
     bar(x+.819*s,y+high*.5,.204,.223,high+.169,.263,trim)
    bar(x,y+high*.5,.208,1.49,high,.26,dark)
    bar(x,y+high*.555,.349,1.302,high-.418,.052,d.panes[int(i==1)])
    bar(x,y+high-.534,.391,1.427,.083,.061,trim)
    bar(x-.513,y+1.152,.427,.051,.502,.087,zinc)
    bar(x,y+.059,.315,1.723,.124,.547,grey)
   else:
    bar(x,y+high*.5,.203,w,high,.181,trim)
    bar(x,y+high*.5+.036,.308,w-.187,high-.273,.047,d.panes[0])
    if i==0:
     dress(x-.492,y+.411,.52,1.04,ink,.164)
     dress(x+.483,y+.411,.52,.913,plaster,-.27)
    else:
     soft_light(x,y+2.012,1.057,3.584,1.257)
     for j in 3:
      bar(x,y+.523+j*.544,.443,w-.182,.048,.224,zinc)
      for k in 6-j:
       var cx=x+(k-(5-j)*.5)*1.957/(6.-j)
       var size=.12+.035*((k+j*3)%5)
       var bottom=y+.554+j*.544
       var span=.128+.046*((k*3+j)%4)
       bar(cx,bottom+size*.5,.436,span,size,.178,[ashlar,sienna,blue,frame][(k+j)%4])
       bar(cx,bottom+.016+size,.442,span+.016,.026,.186,white)
       bar(cx,bottom+size*.56,.529,span*.522,.036,.008,dark)
       if (k+j)%3==1:
        bar(cx+.024,bottom+size+.091,.446,span*.654,.122,.112,grey)
        bar(cx+.024,bottom+size+.162,.446,span*.681,.022,.122,white)
    bar(x,y+high-.194,.468,w-.192,.047,.097,d.lit)
    bar(x,y+.278,.427,w,.194,.193,trim)
    bar(x,y+high*.5,.443,.047,high,.044,trim)
  elif i in [1,3]:
   bar(x,floor_y+1.543,.204,1.38,3.257,.169,white)
   bar(x,floor_y+1.488,.292,1.147,3.041,.084,dark)
   for side in [-1,1]:
    bar(x+.258*side,floor_y+1.579,.347,.402,2.046,.043,d.panes[0])
    bar(x+.267*side,floor_y+.319,.355,.392,.334,.036,frame)
   bar(x,floor_y+2.787,.354,1.044,.33,.041,d.panes[0])
   if i==3:
    soft_light(x,floor_y+2.241,1.079,3.554,1.214)
    bar(x,floor_y+2.794,.422,.877,.192,.058,frame)
    for s in [-1,1]:
     bar(x+s*.292,floor_y+.748,.419,.233,.301,.092,grey)
     for k in 6:bar(x+s*.292+.071*cos(k*2.7),floor_y+.941+.038*k,.438,.116,.147,.097,ink,.347*k)
    bar(x-.431,floor_y+1.346,.41,.069,.657,.08,zinc)
   else:
    bar(x+.426,floor_y+1.32,.392,.041,.443,.068,zinc)
    bar(x+.402,floor_y+1.339,.434,.143,.075,.062,white)
   bar(x,floor_y+.021,.315,1.364,.152,.532,grey)
  else:
   sash(x,floor_y+1.84,1.314,1.953,0,i==0)
func dress(x,y,z,scale,cloth,rotation):
 # Turned shop form with hem pleats and a small wooden neck cap.
 var mesh=SurfaceTool.new()
 mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
 var contour=[[.279,.339,.173],[.321,.337,.169],[.816,.214,.137],[1.032,.162,.109],[1.244,.228,.151],[1.309,.239,.107],[1.389,.101,.079],[1.395,.018,.023]]
 var prev=[]
 for j in contour.size():
  var row=[]
  for i in 36:
   var a=TAU*i/36.
   var pleats=1.+(.05 if j<3 else .014)*sin(9.*a)
   var pt=Vector3(cos(a)*contour[j][1]*pleats,contour[j][0]+(.016*cos(6.*a) if j==0 else .0),sin(a)*contour[j][2]*pleats)
   row.append(pt*scale)
  if j>0:
   for i in 36:
    for pt in [row[i-1],prev[i-1],prev[i],prev[i],row[i],row[i-1]]:mesh.add_vertex(pt)
  prev=row
 mesh.generate_normals()
 var n=MeshInstance3D.new()
 n.mesh=mesh.commit()
 n.material_override=cloth
 n.position=point(x,y,z)
 n.rotation.y=angle+rotation
 n.visibility_range_end=48.
 d.add_child(n)
 bar(x,y+.147,z,.035,.311,.035,zinc)
 bar(x,y+.014,z,.402,.036,.217,zinc)
 bar(x,y+1.414*scale,z,.139,.114,.131,ashlar)
 bar(x,y+1.493*scale,z,.074,.061,.071,frame)
 bar(x,y+1.008*scale,z+.098,.296*scale,.047,.028,dark)
func build(parent):
 d=parent
 rng.seed=175553
 ink=d.material("134278",.532)
 ashlar=d.material("dfcaa5",.841)
 accents=d.material("b43232",.526)
 sandstone=d.material("e3cb99",.844)
 white=d.material("ebe1cc",.814)
 plaster=d.material("ceac99",.901)
 dark=d.material("373533",.683)
 zinc=d.material("706559",.447,.533)
 frame=d.material("554337",.73)
 sienna=d.material("91786a",.889)
 grey=d.material("ac9b88",.853)
 blue=d.material("bdc2b9",.84)
 main(line(Vector3(401.3,0.,-18.78),Vector3(423.,0.,-26.93)),8,2)
 main(line(Vector3(423.,0.,-26.93),Vector3(424.67,0.,-29.6)),1,-1,true)
 main(line(Vector3(424.67,0.,-29.6),Vector3(422.25,0.,-46.41)),5,2)
 street_signs()
 adjacent(line(Vector3(422.25,0.,-46.41),Vector3(419.33,0.,-65.94)))
 shop(line(Vector3(419.33,0.,-65.94),Vector3(417.22,0.,-77.91)),white,1.06,9.56,4)
 shop(line(Vector3(417.22,0.,-77.91),Vector3(415.57,0.,-90.)),blue,1.52,9.87,5)
 for j in 11:
  bar(6.,1.61+j*.284,.126,11.97,.037,.046,grey)
 for i in 5:
  var x=1.208+i*2.445
  for s in [-1,1]:bar(x+s*.889,7.736,.161,.212,3.638,.142,white)
  bar(x,9.019,.201,1.989,.134,.224,sandstone)
 bar(6.,5.616,.203,12.113,.168,.433,white)
 bar(6.,5.432,.208,12.113,.083,.303,sandstone)
