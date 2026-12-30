extends "res://v660/moscickiego/tile.gd"

# Mościckiego 4, from the seam with Krakowska 13 towards Soprano.
# Local s increases westwards, d projects into the pavement.
const PARTS4=["wall650_499","rooms650_499","render650_499","oak650_499",
 "lime650_499","metal650_499","brick650_499","m4patina650_3"]
const ROOF4=[
 [0.,15.536,0.],[.023,15.486,-1.936],[.061,18.596,-5.174],[.073,17.846,-6.386],
 [1.361,17.836,-6.377],[1.463,13.456,-13.451],[2.291,12.896,-14.319],[2.411,17.106,-.002],
 [2.464,17.036,-3.535],[4.245,13.106,-16.384],[6.878,14.156,-13.582],[7.622,13.666,-.003],
 [9.926,15.376,-10.3],[9.954,15.406,-10.125],[10.5,17.596,-6.567],[13.249,17.626,-6.463],
 [14.421,18.506,-5.016],[18.479,13.716,0.]]
const AXES=[6.23,9.04,13.6,16.3]
const OXIDE=Color("80503d")
const SAND4=Color("d79f59")
const GRAY4=Color("b8b2a9")
const EDGE4=Color("d3cabb")
const WINE=Color("933336")
const PAPER4=Color("f9f6ec")
const BLUE4=Color("1c3c77")
const INK4=Color("29242a")
const ENTRY4=2.363
const STOREYS=[[-2.28,-.51],[1.45,3.77],[5.57,7.75],[9.55,11.57]]

func align4():
 plane(Vector2(-188.15,65.66),Vector2(-204.85,57.75))

func build(city):
 d=city
 align4()
 m.group="Moscickiego_4_E4BF"
 grades[m.group]=-5.71
 rng.seed=440
 if not replace_tile("four",PARTS4,[4,48,12518,1914,282,828,12,562]) or not move_roof(4,ROOF4,17,"964e37",Vector2(.49,.85)):
  push_error("Unexpected tile at Mościckiego 4")
  return
 if not d.entrance_points.has("E4BF"):d.entrance_points["E4BF"]=[]
 base4()
 upper4()
 oriel4()
 gable4()
 roofline4()
 install_fronts()
 var node=d.get_node(m.group)
 for i in node.mesh.get_surface_count():
  var mat=node.get_surface_override_material(i)
  if mat is ShaderMaterial:mat.set_shader_parameter("barracks",true)

func face_point(v):
 if v.z< -6. and v.y>.907:
  var r=return4(v)
  return r.x>-.01 and r.x<3.8 and r.z>-.099 and r.z<.44
 if v.x>16.8 and v.x<17.7 and v.z>-.99 and v.z<-.02 and v.y>13.:return true
 return (v.x>-.006 or (v.y>15.4 and v.x>-.065)) and v.x<L+.013 and v.z>=-.007 and v.z<1.72

func room_point(p):
 if p.z< -6.:
  var q=return4(p)
  var j=0 if q.y<5. else 1 if q.y<9. else 2
  var h=(q.y-[2.066,5.826,9.586][j])/2.35
  return back4()*Vector3(2.94+(q.x-1.888)*.834,lerpf(REAR4[j][0],REAR4[j][1],h),.068)
 if p.y< -2.:
  if p.x<8.:return Vector3(6.23+(p.x-6.37)*.988,-4.862+(p.y+5.704)*.76,-.114)
  return Vector3(13.6+(p.x-13.43)*.885,-4.964+(p.y+5.704)*.656,-.521)
 var row=0 if p.y<2. else 1 if p.y<6. else 2 if p.y<9.6 else 3
 var lo=STOREYS[row][0]
 var hi=STOREYS[row][1]
 if p.x<5.4 and row==3:return Vector3(2.4+(p.x-2.75)*.935,8.73+(p.y-10.006)*.993,.054)
 var u=(p.y-[-1.514,2.536,6.466,10.406][row])/[2.59,2.64,2.67,2.45][row]
 p.y=lerpf(lo,hi,u)
 if p.x<5.4:
  if p.x<1.:return Vector3(.343,p.y,.321+(p.x-.38)*1.12)
  if p.x>4.:return Vector3(4.382,p.y,.815-(p.x-4.7)*1.101)
  return Vector3(2.396+(p.x-2.75)*.83,p.y,1.255)
 var i=0 if p.x<8. else 1 if p.x<12. else 2
 p.x=AXES[i]+(p.x-[6.37,9.97,13.43][i])*.918
 p.z=[-.221,-.201,-.287][i]
 return p

# Cross sections give the two western sills. Botti is confirmed at this
# address, but the access under the canopy is not attributed to a tenant.
const HOLES4=[
 [ENTRY4,1.42,-5.45,-2.123,-.236],[6.23,1.22,-4.862,-2.795,-.114],
 [9.04,1.38,-5.565,-2.888,-.153],[13.6,1.53,-4.964,-2.756,-.148],
 [16.3,1.33,-4.89,-2.754,-.15]]

func skirt4(left,right,top,bottom):
 var w=right-left
 if w<=.001:return
 var center=(left+right)*.5
 var z=.037 if center<11.53 else -.097
 box(center,(bottom+top)*.5,z-.127,w,top-bottom,.254,SAND4)
 frontage_solid(center,bottom,top,z+.049,w,.251)
 var hi=minf(top,-3.675)
 if hi<=bottom:return
 box(center,(hi+bottom)*.5,z+.004,w,hi-bottom,.022,Color("60584f"),6)
 while hi>bottom:
  var lo=maxf(hi-.353,bottom)
  var u=left
  while u<right:
   var end=minf(u+.62+rng.randf_range(-.148,.215),right)
   if right-end<.173:end=right
   var tone=Color("a19482").lerp(Color("877e75"),rng.randf_range(.04,.77))
   box((u+end)*.5,(hi+lo)*.5,z+.024,end-u-.011,hi-lo-.012,.058,tone,6)
   u=end
  hi=lo

func base4():
 var cursor=0.
 for j in HOLES4.size():
  var hole=HOLES4[j]
  var x=hole[0]
  var w=hole[1]
  var b=hole[2]
  var t=hole[3]
  var z=hole[4]
  var a=x-w*.5
  var face=.037 if x<11.53 else -.097
  if j==3:
   skirt4(cursor,11.53,-2.44,-7.874)
   cursor=11.53
  skirt4(cursor,a,-2.44,-7.874)
  if t< -2.44:skirt4(a,a+w,-2.44,t)
  skirt4(a,a+w,b-.022,-7.874)
  var recess=face-z+.104
  for s in S:
   box(x+s*(w*.5-.025),(b+t)*.5,face-recess*.5,.051,t-b,recess,SAND4.darkened(.11))
  box(x,t-.023,face-recess*.5,w,.047,recess,SAND4.darkened(.17))
  var door=j in [0,2]
  var foot=face+(.167 if door else .11)
  var step_depth=foot-z+.115
  box(x,b-.083,foot-step_depth*.5,w+.08,.166,step_depth,Color("bead99"),6)
  frontage_solid(x,b-.166,b,foot,w+.08,step_depth)
  frontage_solid(x,b,t,z,w,.135,"MOS_Entry_E4BF" if j==0 else "")
  if j==0:
   d.entrance_points["E4BF"].append([pt(x,(t+b)*.5,z),f.basis.z,f.basis.x,t-b])
   school4(x,b,t,z)
  elif j==2:
   canopy4(x,b,t,z)
  else:
   if j>=3:shop4(x,b,t,z,w,j==3)
   frame4(x,b,t,z,w-.088,2,Color("604331"))
   if j==1:
    for i in 9:box(x-.493+i*.123,(b+t)*.5,.075,.019,t-b,.027,INK4,2)
    for y in [b+.196,t-.181]:box(x,y,.083,w,.025,.031,INK4,2)
  cursor=a+w
 skirt4(cursor,L,-2.44,-7.874)

func shop4(x,b,t,z,w,first):
 # The western displays are partly hidden in the photograph. Contents
 # and shelving are an interpretation, without branded product assets.
 if first:
  box(x,-2.544,-.027,1.862,.383,.188,PAPER4)
  plaque(x,-2.548,.081,"BOTTI",.253,INK4)
 box(x,(b+t)*.5,z-.324,w,t-b,.035,Color("897965") if first else Color("aa8868"))
 for h in [b,t]:box(x,h,z-.17,w,.021,.335,TEAK4,6)
 box(x,(b+t)*.5,z-.011,w-.097,t-b,.009,Color.WHITE,7)
 for side in S:box(x+side*(w*.5-.061),(b+t)*.5,z-.164,.088,t-b,.362,Color("716454"))
 for i in 3:
  var y=b+.157+i*(.475 if first else .521)
  box(x,y,z-.166,w-.092,.041,.309,Color("b09066"))
  for side in S:
   var u=x+side*w*.239
   var paint=[Color("874932"),Color("c39362"),INK4,WINE,Color("d8c5a5")][(i+int(side+1)+(0 if first else 2))%5]
   if i==(1 if first else 2):
    box(u,y+.142,z-.173,.327,.247,.156,paint)
    arc(u,y+.237,z-.122,.078,.115,.012,paint)
    box(u,y+.186,z-.092,.04,.031,.021,GILD,2)
   else:
    box(u,y+.041,z-.161,.331,.033,.146,TEAK4)
    box(u+.009,y+.084,z-.16,.297,.069,.136,paint)
    box(u-.081,y+.146,z-.163,.136,.092,.14,paint,1,-.128)

func school4(x,b,t,z):
 var y=(b+t)*.5
 var bevel=Color("a84d42")
 box(x,y,z-.037,1.341,t-b,.069,WINE,6)
 for s in S:
  var u=x+s*.32
  box(u,y+.291,z+.006,.518,2.411,.019,Color("53646b"),6)
  box(u,y+.291,z+.022,.502,2.396,.013,Color.WHITE,7)
  for side in S:
   box(u+side*.272,y+.281,z+.041,.045,2.493,.069,WINE)
   box(u+side*.084,y+.081,z+.049,.016,1.928,.023,bevel,2)
  for h in [b+.677,b+1.063,b+1.251,t-.65,t-.512,t-.118]:
   box(u,h,z+.053,.531,.031,.046,WINE,6)
  # Four overlapping wrought ellipses and a carved garland per leaf.
  for j in 4:
   arc(u+(j-1.5)*.11,t-.315,z+.045,.093,.194,.0064,bevel,0.,TAU)
  arc(u,t-.791,z+.064,.215,.219,.021,WINE)
  for i in 15:
   var angle=PI*i/14.
   var leaf=Vector3(u+cos(angle)*.218,t-.796+sin(angle)*.219,z+.093)
   var axis=Vector3(cos(angle+.6),sin(angle+.6),.2)*.027
   beam(leaf-axis,leaf+axis,.021,bevel,1,7)
   dot(leaf.x,leaf.y,leaf.z+.023,.013,WINE,.016)
  box(u,b+.339,z+.042,.504,.566,.035,bevel,6)
  for i in 13:dot(x+s*.033,b+.193+i*.231,z+.069,.01,bevel,.025)
 box(x,y,z+.04,.063,t-b,.08,WINE)
 for h in [t-.081,t-.048,t-.019]:box(x,h,z+.048,1.325,.028,.098,bevel)
 box(x+.086,b+1.079,z+.085,.061,.274,.021,Color("b79259"),2)
 beam(Vector3(x+.092,b+1.148,z+.109),Vector3(x+.223,b+1.148,z+.109),.017,GILD,2)
 var n=x-1.011
 box(n,b+2.202,.059,.374,.337,.062,PAPER4)
 box(n,b+2.202,.093,.36,.321,.009,BLUE4)
 box(n,b+2.202,.099,.346,.305,.006,PAPER4)
 plaque(n,b+2.305,.105,"MOŚCICKIEGO",.031,BLUE4)
 plaque(n,b+2.163,.105,"4",.186,BLUE4)
 box(x,t+.759,.095,1.695,1.542,.146,Color("d9d9cf"))
 var red=Color("b42634")
 plaque(x,t+1.259,.177,"NAUKA",.31,red)
 plaque(x,t+.902,.177,"JAZDY",.31,red)
 plaque(x,t+.508,.177,"LUZ",.193,OXIDE)
 plaque(x,t+.208,.177,"Auto Szkoła LUZ",.136,INK4)
 box(x-.337,b+2.046,z+.131,.602,.736,.045,PAPER4)
 plaque(x-.337,b+2.309,z+.163,"NAUKA JAZDY",.054,BLUE4)
 plaque(x-.337,b+2.151,z+.163,"LUZ",.092,red)
 box(x-.337,b+2.032,z+.159,.595,.056,.015,BLUE4)
 plaque(x-.337,b+1.911,z+.176,"Auto Szkoła",.054,INK4)
 box(x-.337,b+1.823,z+.159,.591,.027,.015,GILD)
 for wire in [[.03,-.256,2.351,-.377],[2.351,-.377,4.87,-.285],[4.87,-.285,7.346,-.327],[7.346,-.327,8.036,-2.237]]:
  beam(Vector3(wire[0],wire[1],.083),Vector3(wire[2],wire[3],.083),.011,TEAK4,2,6)
  box(wire[0],wire[1],.059,.028,.028,.074,TEAK4,2)

func canopy4(x,b,t,z):
 var fabric=Color("214835")
 box(x,(t+b)*.5,z-.012,1.31,t-b,.02,Color("273436"),2)
 for s in S:
  var u=x+s*.32
  box(u,b+.351,z+.031,.61,.702,.061,Color("67442e"))
  box(u,b+.349,z+.058,.466,.517,.026,Color("805338"))
  box(u,b+1.88,z+.027,.632,.062,.07,TEAK4)
  box(x+s*.632,(b+t)*.5,z+.027,.062,t-b,.094,TEAK4)
  box(x+s*.089,b+1.045,z+.108,.034,.288,.042,GILD,2)
 box(x,(b+t)*.5,z+.034,.083,t-b,.097,TEAK4)
 # Sewn quarter cylinder, both ends closed against the side frames.
 var previous=Vector3(x,t+.109,.792)
 for i in range(1,13):
  var a=PI*.5*i/12.
  var p=Vector3(x,t+.109+.544*sin(a),.026+.766*cos(a))
  var across=Vector3.RIGHT*1.049
  var v=Vector3(0.,sin(a),cos(a))
  for side in S:
   var q=side*across
   var pin=Vector3(x,t+.109,.026)+q
   panel4(previous+q,p+q,pin,pin,Vector3.RIGHT*side,fabric)
   beam(previous+q,p+q,.019,INK4,2,6)
   panel4(previous-across,previous+across,p+across,p-across,v*side,fabric)
  previous=p
 box(x,t+.056,.785,2.111,.126,.041,fabric)
 box(x,t-.001,.797,2.121,.018,.036,INK4,2)

func panel4(a,b,c,e,n,tone):
 m.layer(6 if tone==Color("214835") else 1).quad(f*a,f*b,f*c,f*e,f.basis*n,tone)

const TEAK4=Color("724e34")
func frame4(x,b,t,z,w,panes,tone):
 for j in panes+1:
  var u=x-w*.5+j*w/panes
  box(u,(b+t)*.5,z+.036,.055,t-b,.086,tone)
 for h in [b+.022,t-.61,t-.025]:
  box(x,h,z+.041,w,.055,.087,tone)

func pier4(a,b,z,low,high):
 for pair in [[low,minf(high,.47),SAND4],[maxf(low,.47),high,GRAY4]]:
  if pair[1]>pair[0]:
   box((a+b)*.5,(pair[0]+pair[1])*.5,z-.205,b-a,pair[1]-pair[0],.41,pair[2])

func upper4():
 for strip in [[0.,11.53,.031],[11.53,L,-.103]]:
  var x=(strip[0]+strip[1])*.5
  var w=strip[1]-strip[0]
  var z=strip[2]
  var u=strip[0]
  for axis in AXES:
   if axis<u or axis>=strip[1]:continue
   if u==0.:
    pier4(0.,ENTRY4-.71,z,-2.44,12.58)
    pier4(ENTRY4-.71,ENTRY4+.71,z,-2.123,12.58)
    pier4(ENTRY4+.71,5.415,z,-2.44,12.58)
    pier4(5.415,axis-.647,z,-2.44,13.63)
   else:pier4(u,axis-.647,z,-2.44,13.63)
   var bottom=-2.44
   for row in STOREYS:
    pier4(axis-.647,axis+.647,z,bottom,row[0])
    bottom=row[1]
   pier4(axis-.647,axis+.647,z,bottom,13.63)
   u=axis+.647
  pier4(u,strip[1],z,-2.44,13.63)
  if strip[0]==0.:
   frontage_solid(0.8265,-2.44,13.63,z,1.653,.286)
   frontage_solid(ENTRY4,-2.123,13.63,z,1.42,.286)
   frontage_solid(7.3015,-2.44,13.63,z,8.457,.286)
  else:frontage_solid(x,-2.44,13.63,z,w,.286)
  for y in [.458,8.744]:
   box(x,y,z+.055,w,.104,.182,EDGE4)
   box(x,y-.092,z+.026,w,.081,.138,GRAY4.darkened(.17))
  if strip[0]==0.:
   w=11.53-5.415
   x=5.415+w*.5
  box(x,13.126,z+.055,w,.104,.182,EDGE4)
  box(x,13.034,z+.026,w,.081,.138,GRAY4.darkened(.17))
  for j in 4:
   box(x,13.25+j*.116,z+.034+j*.036,w,.127,.352+j*.082,EDGE4.darkened(.036*(3-j)))
 for x in [4.78,7.642,10.645,11.46,12.065,14.955,17.92]:
  var z=.031 if x<11.53 else -.103
  box(x,6.775,z+.034,.216,12.473,.094,GRAY4.darkened(.08))
  box(x,6.775,z+.088,.161,12.47,.038,GRAY4)
 for i in 4:
  var x=AXES[i]
  var z=.051 if i<2 else -.083
  for j in 4:
   var y=STOREYS[j]
   var b=y[0]
   var t=y[1]
   var c=GRAY4 if j else SAND4
   if i<3:frame4(x,b,t,[-.221,-.201,-.287][i],1.269,3 if i<2 or j==0 else 2,PAPER4)
   box(x,b-.014,z-.125,1.322,.041,.354,c.darkened(.142),6)
   surround4(x,b,t,z,1.317,c)
   if i==3:box(x,(b+t)*.5,-.235,1.308,t-b+.019,.034,c.darkened(.115))
   if j:ornament4(x,b,z,1.48,j)
 for x in [11.576,18.384]:
  var z=.197 if x<15. else .067
  var top=13.316
  var b=-5.89 if x<15. else 1.598
  beam(Vector3(x,b,z),Vector3(x,top,z),.054,OXIDE,2)
  beam(Vector3(x,top,z),Vector3(x,13.616,.371),.052,OXIDE,2)
  for y in [-4.56,-2.33,.68,4.282,8.55,12.69]:
   if y>b:box(x,y,z-.084,.133,.038,.286,INK4,2)
  if x>15.:
   beam(Vector3(x,b,z),Vector3(x+.309,b-.18,-.173),.057,OXIDE,2)
   beam(Vector3(x+.309,b-.18,-.173),Vector3(x+.309,1.187,-.173),.057,OXIDE,2)
  if x<15.:frontage_solid(x,b,top,z+.054,.12,.19)
 var old=f
 for pos in [[5.15,0.,0.],[6.06,0.,0.],[13.375,0.,-.133]]:
  var x=pos[0]
  f=old*Transform3D(Basis.IDENTITY,Vector3(0.,pos[1],pos[2]))
  box(x,.936,.322,.836,.606,.382,Color("d9d4c6"))
  dot(x-.068,.94,.521,.248,Color("615956"),.025)
  for i in 11:box(x-.068,.737+i*.041,.547,.48,.011,.036,EDGE4,2)
  for s in S:box(x+s*.254,.604,.282,.043,.082,.566,SLATE,2)
  box(x+.302,1.081,.523,.122,.082,.021,Color("887966"))
 f=old
 beam(Vector3(4.34,.754,.42),Vector3(4.99,.754,.42),.038,GRAY4)
 for j in 2:
  var left=Vector3(4.423,1.24+j*.057,.223)
  var right=Vector3(5.42+j*.891,1.265+j*.057,.114)
  beam(left,right,.018,Color("82786a"),2)
  beam(right,Vector3(right.x,1.056,.173),.018,Color("82786a"),2)

func surround4(x,b,t,z,w,c):
 for s in S:
  box(x+s*(w*.5+.064),(b+t)*.5,z+.044,.131,t-b,.131,c.lightened(.053))
 box(x,t+.07,z+.042,w+.258,.141,.129,c)
 box(x,b-.042,z+.084,w+.336,.088,.238,c.lightened(.097))
 box(x,b-.094,z+.048,w+.263,.037,.165,c.darkened(.14))

func ornament4(x,y,z,w,level):
 var h=.602 if level==3 else .694
 box(x,y-.127-h*.5,z+.028,w,h,.103,GRAY4.darkened(.108))
 box(x,y-.127-h*.5,z+.086,w-.151,h-.114,.037,GRAY4)
 for s in S:
  box(x+s*(w*.5-.093),y-.127-h*.5,z+.116,.064,h-.05,.093,EDGE4)
 if level==3:return
 if level==1:
  for i in 7:box(x+(i-3)*.153,y-.411,z+.115,.111,.111,.021,GRAY4.darkened(.137),1,PI*.25)
  return
 for k in [-1,0,1]:
  var u=x+k*.254
  box(u,y-.31,z+.121,.101,.376,.064,EDGE4)
  box(u,y-.52,z+.154,.159,.124,.082,GRAY4)
  dot(u,y-.52,z+.192,.048,EDGE4)
 box(x,y-.872,z+.072,w+.153,.094,.212,GRAY4.darkened(.1))
 for j in 5:box(x+(j-2)*.238,y-1.026,z+.058,.166,.164,.082,EDGE4)

func oriel4():
 # Straight eastern return, small radiused corner towards the condenser.
 box(2.121,4.413,.611,3.54,8.35,1.244,GRAY4)
 box(4.128,4.413,.424,.489,8.348,.855,GRAY4)
 var outline=[Vector2(.351,.011),Vector2(.351,1.247),Vector2(3.887,1.247)]
 for i in range(1,11):
  var a=i*PI/20.
  var u=3.887+.492*sin(a)
  var v=.845+.402*cos(a)
  outline.append(Vector2(u,v))
 outline.append(Vector2(4.379,.011))
 var pivot=Vector3(2.3,0.,.04)
 for i in outline.size()-1:
  var a=outline[i]
  var b=outline[i+1]
  var p=Vector3(a.x,0.,a.y)
  var q=Vector3(b.x,0.,b.y)
  var n=(q-p).cross(Vector3.UP).normalized()
  var low=Vector3.UP*.141
  var high=Vector3.UP*8.637
  panel4(p+low,q+low,q+high,p+high,n,GRAY4)
  # Curved ochre soffit under the bay. Each ring is tied to both
  # the previous course and the straight return at the facade.
  var start=p+low
  var end=q+low
  for k in range(1,9):
   var angle=k*PI/16.
   var h=.14-.341*sin(angle)
   var u=Vector3(p.x,h,p.z*cos(angle))
   var v=Vector3(q.x,h,q.z*cos(angle))
   panel4(start,end,v,u,n-Vector3.UP,SAND4)
   start=u
   end=v
  panel4(p+high,q+high,pivot+high,pivot+high,Vector3.UP,EDGE4)
  for y in [.201,.438,4.598,8.548,8.639]:
   var r=.048 if y<8. else .064
   beam(p+Vector3.UP*y,q+Vector3.UP*y,r,EDGE4,1,7)
  for y in [8.764,9.382,9.552]:
   beam(p+Vector3.UP*y,q+Vector3.UP*y,.026,INK4,2,7)
  var bars=ceili(a.distance_to(b)/.138)
  for k in bars:
   var foot=p.lerp(q,float(k)/bars)
   beam(foot+Vector3.UP*8.647,foot+Vector3.UP*9.556,.014,INK4,2,6)
 for i in 9:
  var u=.655+i*.383
  arc(u,9.113,1.25,.126,.269,.012,INK4,0.,TAU)
 frame4(2.4,8.73,11.57,.054,1.683,3,PAPER4)
 surround4(2.4,8.73,11.57,.054,1.712,GRAY4)
 # Three-part sign inside the oriel, reconstructed without contact details.
 for i in 3:
  var x=2.396+(i-1)*.625
  box(x,2.316,1.269,.618,1.664,.02,Color("942f39"),6)
  box(x,2.209+(.085 if i==1 else 0.),1.284,.611,.32,.012,Color("d9a628"),6)
 plaque(2.396,2.923,1.293,"NAUKA",.084,PAPER4)
 plaque(2.396,2.784,1.293,"JAZDY",.084,PAPER4)
 plaque(1.776,2.875,1.294,"LUZ",.117,PAPER4)
 box(2.378,1.952,1.293,1.217,.224,.009,Color("ce5547"),6)
 box(2.265,2.139,1.293,.689,.167,.009,Color("483539"),6)
 for x in [1.961,2.769]:
  dot(x,1.846,1.303,.118,INK4,.01)
  dot(x,1.846,1.31,.069,GRAY4,.008)
 for j in [1,2]:
  var b=STOREYS[j][0]
  var t=STOREYS[j][1]
  frame4(2.396,b,t,1.255,1.876,3,PAPER4)
  surround4(2.396,b,t,1.255,1.915,GRAY4)
  ornament4(2.396,b,1.255,2.035,j)
 var old=f
 for s in S:
  f=old*Transform3D(Basis(Vector3.UP,s*PI*.5),Vector3(.343 if s<0. else 4.382,0.,.601 if s<0. else .551))
  for j in [1,2]:
   var b=STOREYS[j][0]
   var t=STOREYS[j][1]
   frame4(0.,b,t,0.,.554,1,PAPER4)
   surround4(0.,b,t,0.,.576,GRAY4)
  var u=.056 if s<0. else -.096
  box(u,.867,.055,1.252,.678,.092,PAPER4)
  box(u,.614,.106,1.242,.176,.015,WINE)
  plaque(u+.135,1.089,.116,"Auto-Szkoła",.113,WINE)
  plaque(u+.114,.876,.116,"„LUZ”",.218,BLUE4)
  plaque(u,.604,.118,"NAUKA  JAZDY",.108,PAPER4)
  box(u-.403,.941,.113,.262,.248,.021,BLUE4)
  plaque(u-.405,.94,.129,"L",.179,PAPER4)
  box(.003,2.176,.126,.396,1.69,.048,PAPER4)
  box(.003,2.176,.156,.329,1.614,.025,Color("713a46"))
  var sign=f
  f=f*Transform3D(Basis(Vector3.BACK,PI*.5),Vector3(.003,2.176,.177))
  plaque(0.,0.,0.,"NAUKA  JAZDY",.128,Color("f1ca65"))
  f=sign
 f=old

const FIRED4=Color("a05c44")
func gable4():
 align4()
 beam(Vector3(.061,18.632,-5.174),Vector3(14.421,18.542,-5.016),.081,OXIDE)
 beam(Vector3(2.411,17.146,-.002),Vector3(2.464,17.076,-3.535),.071,OXIDE)
 for light in [[14.25,14.367,-.7,-.0035,.722,.692],[7.98,17.603,-6.61,.0114,.851,-.525],[5.4,15.443,-10.16,.011,.85,-.526]]:
  var p=Vector3(light[0],light[1],light[2])
  var up=Vector3(light[3],light[4],light[5]).normalized()
  var across=up.cross(Vector3.BACK).normalized()
  var rot=f.basis*Basis(across,up,across.cross(up))
  m.box(f*(p+up*.028),Vector3(.754,.139,.861),OXIDE,1,0.,rot)
  m.box(f*(p+up*.103),Vector3(.668,.046,.779),Color("bbb3a7"),2,0.,rot)
  m.box(f*(p+up*.124),Vector3(.594,.032,.712),Color("708497"),2,0.,rot)
 chimney4(6.31,-6.61,18.708,2.46,6)
 plane(Vector2(-204.85,57.75),Vector2(-202.89,65.83))
 # Retain the load-bearing triangulation. Follow the actual sloping edge
 # with a bonded brick facing and the two independently capped flues.
 var ridge=[Vector2(0.,13.739),Vector2(1.8,15.123),Vector2(3.2,16.103),
    Vector2(5.41,17.829),Vector2(6.45,18.61),Vector2(L+.048,17.729)]
 for j in ridge.size()-1:
  var a=ridge[j]
  var b=ridge[j+1]
  var p=Vector3(a.x,a.y,.033)
  var q=Vector3(b.x,b.y,.033)
  panel4(Vector3(a.x,.84,.033),p,q,Vector3(b.x,.84,.033),Vector3.BACK,FIRED4)
  if j in [0,1,3]:beam(p,q,.064,Color("934136"),2,7)
 chimney4(4.29,-.19,18.344,2.151,5)
 chimney4(7.38,-.19,19.046,1.803,5)
 # Small repointed patches on the exposed gable.
 for i in 106:
  var u=rng.randf_range(.27,8.)
  var y=snappedf(rng.randf_range(3.,13.4),.083)
  box(u,y+.041,.044,rng.randf_range(.136,.31),.072,.013,Color("86533f").lerp(Color("b67852"),rng.randf()))
 plane(Vector2(-202.89,65.83),Vector2(-200.45,67.1))
 panel4(Vector3(-.126,1.4,.046),Vector3(-.126,17.644,.046),Vector3(L,17.609,.046),Vector3(L,1.4,.046),Vector3.BACK,FIRED4)
 chimney4(2.073,-.189,18.956,1.346,4)
 align4()
 return_windows4()

func chimney4(x,z,y,w,count):
 box(x,y-1.719,z,w,3.438,.542,FIRED4)
 box(x,y-.05,z,w+.117,.104,.617,Color("877464"))
 box(x,y-.133,z,w+.037,.064,.591,Color("4e3a32"))
 for i in count:
  var u=x+w*((i+.5)/count-.5)
  box(u,y+.006,z,.179,.023,.278,INK4)

func roofline4():
 # Fill between the eave and the gable roof, with a returned coping.
 var skyline=[Vector2(0.,16.235),Vector2(.546,16.342),Vector2(.967,16.661),
  Vector2(1.23,16.793),Vector2(1.825,17.229),Vector2(2.415,17.391),
  Vector2(3.,17.212),Vector2(3.326,16.879),Vector2(3.681,16.571),
  Vector2(4.275,16.449),Vector2(5.415,16.483),Vector2(5.445,15.846),Vector2(6.429,14.543),Vector2(7.696,13.722),Vector2(L,13.716)]
 for j in skyline.size()-1:
  var a=skyline[j]
  var b=skyline[j+1]
  var p=Vector3(a.x,a.y,.187)
  var q=Vector3(b.x,b.y,.187)
  var back=Vector3.FORWARD*.274
  var foot=15.16 if a.x<4.274 else 12.58 if a.x<5.41 else 13.513
  for k in [0.,1.]:
   var off=k*back
   panel4(Vector3(a.x,foot,p.z)+off,p+off,q+off,Vector3(b.x,foot,q.z)+off,Vector3.BACK*(1.-2.*k),GRAY4)
  panel4(p,q,q+back,p+back,Vector3.UP,EDGE4)
  beam(p,q,.061,OXIDE,2)
  beam(p-Vector3.UP*.096,q-Vector3.UP*.096,.074,EDGE4)
  if j==0:
   panel4(p,p+back,Vector3(0.,15.16,p.z+back.z),Vector3(0.,15.16,p.z),Vector3.LEFT,GRAY4)
 var x=2.411
 # Two independent recesses straddle the centre of the gable. The
 # gable continues below the roof plane, without a gutter in the openings.
 for strip in [[0.,1.16],[1.92,2.92],[3.68,4.275]]:
  box((strip[0]+strip[1])*.5,13.87,-.104,strip[1]-strip[0],2.58,.582,GRAY4)
 for u in [1.54,3.3]:
  for side in S:
   for j in 18:
    var a=PI*j/18.
    var b=PI*(j+1)/18.
    var p=Vector3(u+.38*cos(a),14.039+side*.679*sin(a),.187)
    var q=Vector3(u+.38*cos(b),14.039+side*.679*sin(b),.187)
    var h=15.16 if side>0. else 12.58
    panel4(p,q,Vector3(q.x,h,.187),Vector3(p.x,h,.187),Vector3.BACK,GRAY4)
    var depth=Vector3.FORWARD*.32
    var centre=Vector3(u,14.039,.187)
    panel4(p,q,q+depth,p+depth,centre-(p+q)*.5,GRAY4.darkened(.131))
    panel4(p+depth,q+depth,centre+depth,centre+depth,Vector3.BACK,SLATE)
    beam(p+depth,q+depth,.033,PAPER4,1,6)
    beam(p,q,.021,EDGE4,1,6)
  box(u,14.039,-.118,.055,1.362,.072,PAPER4)
 box(2.7075,12.564,.097,5.415,.032,.18,GRAY4)
 box(x,12.113,.158,2.21,.164,.355,GRAY4)
 box(x,12.217,.181,2.287,.081,.398,EDGE4)
 beam(Vector3(5.415,13.647,.382),Vector3(L,13.647,.382),.072,OXIDE,2)

# Behind the party wall a second plane turns towards the street.
# Keep the courtyard below the roof of number 6 and re-seat its upper panes.
func return4(v):
 var axis=Vector3(-.546,0.,-3.558).normalized()
 return Basis(axis,Vector3.UP,axis.cross(Vector3.UP)).transposed()*(v-Vector3(10.5,0.,-6.567))

func back4():
 var a=Vector3(-.546,0.,-3.558).normalized()
 return Transform3D(Basis(a,Vector3.UP,a.cross(Vector3.UP)),Vector3(10.5,0.,-6.567))

const REAR4=[[2.044,4.339],[5.917,8.092],[9.743,11.759]]

func return_windows4():
 var old=f
 f=f*back4()
 panel4(Vector3(0.,.931,.033),Vector3(0.,17.596,.033),Vector3(3.772,15.347,.033),Vector3(3.772,.931,.033),Vector3.BACK,FIRED4)
 for row in REAR4+[[13.2,14.321]]:
  var y=row[0]
  var t=row[1]
  if y>12.:box(2.94,(y+t)*.5,.049,1.05,t-y,.027,SLATE,2)
  frame4(2.94,y,t,.068,1.051,1 if y>12. else 2,PAPER4)
  box(2.94,y-.049,.095,1.264,.081,.224,Color("796557"))
  for i in 11:
   var a=(i-5)*.064
   box(2.94+1.886*sin(a),t+.086-1.886*(1.-cos(a)),.067,.107,.194,.073,OXIDE,1,-a)
 beam(Vector3(3.393,13.314,.067),Vector3(3.393,13.811,.566),.035,INK4,2)
 dot(3.393,13.811,.566,.303,Color("baae98"),.074)
 beam(Vector3(3.393,13.571,.603),Vector3(3.393,13.767,.872),.021,SLATE,2)
 f=old

# Independent ray stations, including the two threshold approaches, the
# change of plane by the downpipe and the blank wall below each sill.
func check4(city):
 d=city
 align4()
 var space=d.get_world_3d().direct_space_state
 var query=PhysicsShapeQueryParameters3D.new()
 var capsule=CapsuleShape3D.new()
 capsule.radius=.38
 capsule.height=1.76
 query.shape=capsule
 var walls=0
 var walks=0
 for i in 91:
  var x=.226+i*.2
  var floor_hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(pt(x,-4.,.918),pt(x,-8.,.918)))
  if not floor_hit or not str(floor_hit.collider.name).begins_with("sidewalk"):
   push_error("E4BF walk "+str([x,floor_hit]))
   return false
  query.transform=Transform3D(Basis.IDENTITY,floor_hit.position+Vector3.UP*.976)
  for s in S:
   query.motion=f.basis.x*s*.2
   if space.intersect_shape(query,1) or space.cast_motion(query)[0]<.999:
    push_error("E4BF blocked "+str([x,s]))
    return false
   walks+=1
  for y in [-5.214,-4.305,-3.209,-2.523,-1.682]:
   var z=.086 if x<11.53 else -.048
   if y> -2.44:z-=.055
   elif x>1.653 and x<3.073 and y< -2.123:z=-.236
   elif x>5.62 and x<6.84 and y> -4.862 and y< -2.795:z=-.114
   elif x>8.35 and x<9.73 and y< -2.888:z=-.153
   elif x>12.835 and x<14.365 and y> -4.964 and y< -2.756:z=-.148
   elif x>15.635 and x<16.965 and y> -4.89 and y< -2.754:z=-.15
   if absf(x-11.576)<.06:z=.251
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(pt(x,y,.762),pt(x,y,-.645)))
   if not hit or hit.position.distance_to(pt(x,y,z))>.003:
    push_error("E4BF depth "+str([x,y,z,hit]))
    return false
   walls+=1
 var steps=[]
 for j in [0,2]:
  for side in [-.225,0.,.225]:
   var x=HOLES4[j][0]+side
   var from=pt(x,-5.015,.14)
   var at=space.intersect_ray(PhysicsRayQueryParameters3D.create(from,from-Vector3.UP*1.1))
   var p=pt(x,-5.015,.36)
   var foot=space.intersect_ray(PhysicsRayQueryParameters3D.create(p,p-Vector3.UP*1.1))
   if not at or not foot or absf(at.position.y-HOLES4[j][2])>.002:return false
   var rise=at.position.y-foot.position.y
   if rise<.055 or rise>.1:return false
   steps.append(snappedf(rise,.001))
 print("TW_MOS four profile ",walls," ",walks," ",JSON.stringify(steps))
 return true
