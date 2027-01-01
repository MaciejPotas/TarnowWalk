extends "res://v660/moscickiego/fronts.gd"

# Coordinates in dom31.md, H200.95. Opening details and finishes inferred.
const BASE=-13.896
const CREAM=Color("e7d6b7")
const ZINC=Color("706960")
const TILE=Color("a64e35")
const TRIM=Color("ede6d9")
const PLINTH=Color("928272")
const FRONT=[[11.05,13.69],[11.05,10.68],[13.95,10.68],[13.95,5.29],[11.05,5.29],[11.05,1.05],[1.70,1.05],[1.70,10.68],[4.46,10.68],[4.46,13.69]]
var windows=0
var rails=0

static func vertex(s,t,h):
 return [-758.33+.999914*s-.01313*t,72.90-.01313*s-.999914*t,h]

static func outline():
 var ring=[]
 for v in FRONT:ring.append(vertex(v[0],v[1],0.).slice(0,2))
 return ring

static func slope(p,points):
 var face=[]
 for v in points:face.append(vertex(v[0],v[1],v[2]))
 p.append(["Roof",face])

static func prepare(row,p):
 p.clear()
 if row[0]=="E8F1":
  row[1]=outline()
  row[8]=[3.8,4.2,4.65,4.8,4.2,4.2,4.2,4.2,3.8,3.8]
  row[3]=3.33
  # Short street hip, then east valley with a second clipped gable.
  var a=[6.37,1.55,8.96]
  var b=[6.37,11.31,8.96]
  var c=[4.81,.16,7.36]
  var e=[7.96,.16,7.36]
  var f=[7.82,7.9,7.51]
  var g=[13.02,7.9,7.51]
  var j=[14.55,6.53,6.13]
  var k=[14.55,9.30,6.13]
  var l=[11.89,3.86,3.44]
  var n=[11.89,11.77,3.44]
  slope(p,[c,a,e])
  slope(p,[[.8,.16,3.33],c,a,b,[.8,11.31,3.33]])
  slope(p,[a,e,[11.89,.16,3.44],l,f,n,[11.89,13.17,3.44],[8.29,13.17,7.03],[8.29,11.31,7.03],b])
  slope(p,[l,f,g,j,[14.55,3.86,3.44]])
  slope(p,[n,f,g,k,[14.55,11.77,3.44]])
  slope(p,[j,g,k])
  p.append(["Wall",[vertex(11.05,10.68,3.77),vertex(11.05,10.68,4.22),vertex(6.37,10.68,8.94),vertex(1.7,10.68,4.21),vertex(1.7,10.68,3.77)]])
 else:
  p.append(["Wall",[vertex(6.79,13.69,5.06),vertex(10.61,13.69,9.),vertex(13.76,13.69,5.73),vertex(13.76,13.69,5.06)]])
  var a=[10.61,13.1,9.02]
  var b=[10.58,27.56,8.99]
  var c=[9.79,16.91,8.19]
  var e=[3.85,16.91,8.19]
  var f=[6.21,13.1,4.52]
  var g=[6.21,20.80,4.52]
  var j=[11.88,19.15,7.73]
  var k=[14.50,19.15,7.73]
  var l=[13.62,17.09,5.91]
  var n=[13.62,21.21,5.91]
  slope(p,[a,b,[6.21,27.56,4.52],g,c,f])
  slope(p,[f,c,e,[3.85,13.1,4.52]])
  slope(p,[g,c,e,[3.85,20.8,4.52]])
  slope(p,[a,b,[15.1,27.56,4.33],[15.1,13.1,4.33]])
  slope(p,[j,k,[14.5,17.09,5.91],l])
  slope(p,[j,k,[14.5,21.21,5.91],n])

func part(x,y,z,w,h,b,c):
 m.box(pt(x,y+BASE,z),Vector3(w,h,b),c,GEO.PAINT if c in [CREAM,PLINTH] else GEO.MATTE,0.,rot)

func rod(x,y,z,u,v,t,r,c):
 tube(Vector3(x,BASE+y,z),Vector3(u,BASE+v,t),r,c)

func solid(x,y,z,w,h,b,id):
 var body=d.barrier(pt(x,BASE+y,z),Vector3(w,h,b))
 body.rotation.y=yaw
 body.name=key+"_"+id

func wall(x,u,y,h):
 if u>x and h>y:part((x+u)*.5,(y+h)*.5,-.168,u-x,h-y,.336,CREAM)

func band(lo,hi,openings,left=0.,right=-1.):
 var prev=left
 for v in openings:
  var x=v[0]
  var w=v[1]
  var y=v[2] if v.size()>2 else 1.01
  var h=v[3] if v.size()>3 else 1.54
  var door=v.size()>4
  var a=x-w*.5
  var b=x+w*.5
  wall(prev,a,lo,hi)
  wall(a,b,lo,y)
  wall(a,b,y+h,hi)
  var mid=y+h*.5
  var z=-.152 if not door else -.028
  var color=WOOD if door else TRIM
  part(x,mid,z-.116,w+.01,h+.01,.081,SLATE)
  glazing(x,mid+BASE,z-.041,w-.063,h-.055,windows%6==1)
  for sign0 in BOTH:
   part(x+sign0*(w*.5-.043),mid,z,.086,h,.107,color)
   part(x,mid+sign0*(h*.5-.045),z,w,.09,.11,color)
  part(x,y+h*.731,z,w,.071,.112,color)
  if door:
   part(x,y+.508,z,w,.984,.113,color)
   for i in 4:part(x,y+.164+i*.201,z+.065,w-.202,.169,.04,Color("74402c"))
   part(x-.292,y+1.026,z+.12,.209,.03,.044,BRASS)
   part(x-.366,y+1.012,z+.091,.046,.16,.048,BRASS)
   solid(x,mid,-.028,w,h,.112,v[4])
   d.entrance_points[key].append([pt(x,mid+BASE,.028),normal,axis,h])
  else:
   windows+=1
   part(x,mid,z,.073,h,.111,color)
   part(x,y-.042,-.067,w+.131,.081,.423,ZINC)
   part(x,y-.094,.139,w+.136,.041,.025,ZINC)
   part(x-.043,mid,z+.066,.018,.137,.037,ZINC)
  prev=b
 wall(prev,span if right<0. else right,lo,hi)

func gable(x,base,top,pitch,width,clip=10.):
 # Taper the return below each rake. Upper openings are cut through
 # the rectangular core, independently of the triangular shoulders.
 var half=width*.5
 var high=base+1.86
 var core=(top-high)/pitch-.12
 var side=(top-base)/pitch
 var limits=[maxf(0.,x-half),minf(span,x+half)]
 for sign0 in BOTH:
  var a=x+sign0*core
  var b=clampf(x+sign0*side,limits[0],limits[1])
  wedge(a,b,base,top-core*pitch,top-absf(b-x)*pitch)
  var tip=maxf(0.,(top-clip)/pitch)
  if tip>0.:wall(minf(x,x+sign0*tip),maxf(x,x+sign0*tip),high,clip)
  wedge(x+sign0*tip,a,high,minf(top,clip),top-core*pitch)
 if core>1.3:band(base,high,[[x-.791,1.04,base+.24,1.405],[x+.791,1.04,base+.24,1.405]],x-core,x+core)
 else:band(base,high,[[x,1.12,base+.26,1.356]],x-core,x+core)

func wedge(x,u,lo,h1,h2):
 var a=pt(x,BASE+lo,0.)
 var b=pt(u,BASE+lo,0.)
 var c=pt(u,BASE+h2,0.)
 var e=pt(x,BASE+h1,0.)
 if x>u:m.layer(GEO.PAINT).quad(b,a,e,c,normal,CREAM)
 else:m.layer(GEO.PAINT).quad(a,b,c,e,normal,CREAM)

func build(scene,row,p):
 d=scene
 key=row[0]
 m.group="MOS_"+key
 d.entrance_points[key]=[]
 var ring=row[1]
 for i in ring.size():
  var a=ring[i]
  var b=ring[i-1]
  plane(a[0],a[1],b[0],b[1])
  var top=4.18
  if key=="E8F1":
   match i:
    6:
     band(-.84,top,[[2.23,1.31],[4.65,1.56],[7.32,1.45]])
     gable(4.67,top,8.94,1.01,span,8.35)
     part(8.618,2.38,.04,.392,.264,.063,TRIM)
     kana_label("31",8.618,BASE+2.38,.082,.0044,SLATE)
    3:
     top=4.49
     band(-.84,top,[[2.49,1.14,.135,2.26,"Entry"]])
     gable(2.61,top,7.44,1.066,span,6.63)
    4,2:
     top=4.62 if i==4 else 4.49
     band(-.84,top,[[1.46,1.31]])
    5:band(-.84,top,[[2.22,1.31]])
    7:band(-.84,top,[[2.11,1.42],[4.83,1.26],[7.26,1.41]])
    8:
     band(-.84,top,[[1.32,1.12]])
    1,9,0:
     top=3.78 if i!=1 else 4.19
     band(-.84,top,[])
  else:
   top=4.96 if i in [4,5,6] else 5.0 if i in [1,2] else 5.06
   match i:
    1:
     band(-.84,top,[[1.27,1.25,2.36,1.66],[3.54,1.123,1.59,2.26,"Terrace"],[5.46,1.136,2.36,1.66]])
     gable(3.34,top,8.18,.956,span)
    2:band(-.84,top,[[1.21,1.17,2.39,1.65]])
    3:band(-.84,top,[[1.58,1.45,2.39,1.65],[4.47,1.45,2.39,1.65]])
    4:
     band(-.84,top,[[1.63,1.46,2.39,1.65],[3.79,1.46,2.39,1.65],[5.98,1.46,2.39,1.65]])
     gable(3.87,top,9.,1.037,span)
    5:band(-.84,top,[[2.43,1.4,2.39,1.65],[4.98,1.4,2.39,1.65]])
    7:
     top=5.73
     band(-.84,top,[[1.501,1.37,2.39,1.65],[5.223,1.127,1.59,2.26,"Drive"]])
    _:band(-.84,top,[])
  if key=="E8F1" and i==3:
   part(.93,-.105,.019,1.86,.97,.061,PLINTH)
   part(4.25,-.105,.019,2.28,.97,.061,PLINTH)
  else:
   var base=.37 if key=="E8F1" else 1.37
   part(span*.5,(base-.7)*.5,.018,span,base+.7,.062,PLINTH)
 plane(-758.33,72.9,-748.33086,72.7687)
 if key=="E8F1":
  part(6.36,3.669,-12.24,3.97,.206,1.93,ZINC)
  rod(6.37,8.965,-1.55,6.37,8.965,-11.31,.105,TILE)
  rod(7.82,7.51,-7.9,13.02,7.51,-7.9,.101,TILE)
  chimney(6.615,10.303,2.23,.703,9.34)
  chimney(11.,7.8,.423,.412,7.86)
 else:
  rod(10.61,9.02,-13.1,10.58,8.99,-27.56,.105,TILE)
  rod(3.85,8.19,-16.91,9.79,8.19,-16.91,.101,TILE)
  chimney(8.6,14.41,.76,.65,9.21)
  chimney(8.94,22.59,1.39,1.15,9.2)
  stairs()
  var a=vertex(14.316,17.22,0.)
  var b=vertex(14.316,21.08,0.)
  plane(a[0],a[1],b[0],b[1])
  band(5.15,6.95,[[1.93,1.141,5.55,1.236]],1.114,2.746)
  for x in [0.,2.746]:wall(x,x+1.114,5.15,5.99)
  wedge(0.,1.114,5.99,6.04,6.95)
  wedge(2.746,3.86,5.99,6.95,6.04)
  wedge(1.114,1.93,6.95,6.951,7.712)
  wedge(1.93,2.746,6.95,7.712,6.951)
  for x in [.053,3.807]:part(x,5.63,-.35,.122,.74,.708,CREAM)
 plane(-758.33,72.9,-748.33086,72.7687)
 trim_roof(p)
 if key=="E8F1":boundary()
 var mesh=m.bake()[m.group]
 var node=GEO._add(d,m.group,mesh,0.)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 for j in mesh.get_surface_count():
  if mesh.surface_get_material(j)==GEO._material(GEO.PAINT):
   var finish=preload("res://v660/moscickiego/house17.gd").plaster17(scene,Color.WHITE)
   finish.set_shader_parameter("grade",BASE)
   node.set_surface_override_material(j,finish)
 print("TW_MOS ",key," ",windows," ",d.entrance_points[key].size())

func chimney(s,t,w,b,h):
 part(s,h-1.6,-t,w,3.16,b,Color("a3755b"))
 part(s,h-.057,-t,w+.136,.114,b+.136,ZINC)
 for i in maxi(1,int(w/.47)):
  var x=s-w*.5+(i+.5)*w/maxi(1,int(w/.47))
  part(x,h-.272,-t+b*.5,.214,.153,.015,SLATE)
  part(x,h,-t,.244,.017,.24,SLATE)

func deck(x,t,w,b,h,id):
 part(x,(h-.66)*.5,-t,w,h+.54,b,PLINTH)
 part(x,h-.06,-t,w+.016,.12,b+.016,STONE)
 solid(x,(h-.66)*.5,-t,w,h+.66,b,id)

func rail(x,t,u,v,y,h):
 var length=Vector2(x-u,t-v).length()
 var segments=maxi(1,ceili(absf(h-y)/.158))
 for i in segments:
  var f=(i+.5)/segments
  var w=.064 if x==u else length/segments
  var depth=.064 if v==t else length/segments
  solid(lerpf(x,u,f),lerpf(y,h,f)+.459,-lerpf(t,v,f),w,.97,depth,"Rail"+str(rails))
  rails+=1
 var n=ceili(length/.167)
 rod(x,y+.93,-t,u,h+.93,-v,.032,SLATE)
 rod(x,y+.13,-t,u,h+.13,-v,.022,SLATE)
 for i in n+1:
  var f=float(i)/n
  var s=lerpf(x,u,f)
  var z=-lerpf(t,v,f)
  var b=lerpf(y,h,f)
  var post=i==0 or i==n or i%6==0
  rod(s,b+(-.112 if post else .12),z,s,b+.93,z,.023 if post else .011,SLATE)

func stairs():
 deck(3.185,16.98,2.61,5.84,1.59,"TerraceSlab")
 deck(1.254,15.165,1.252,2.21,1.59,"West")
 deck(14.487,18.999,1.471,1.402,1.59,"East")
 var breaks=[20.24,19.92,19.60,19.28,18.96,18.64,18.32,17.69,16.69,16.27]
 for i in range(1,10):
  deck(14.487,14.973+i*.35,1.41,.35,i*.159,"East"+str(i))
  var bottom=breaks[i-1]
  var end=breaks[i]
  deck(1.254,(bottom+end)*.5,1.252,bottom-end,.056+i*.1534,"West"+str(i))
 rail(15.15,15.2,15.15,18.32,.08,1.59)
 rail(15.15,18.32,15.15,19.65,1.59,1.59)
 rail(15.15,19.65,14.46,19.65,1.59,1.59)
 rail(.696,14.13,.696,16.27,1.59,1.59)
 rail(.696,16.27,.696,17.67,1.59,1.32)
 rail(.696,17.67,.696,20.12,1.32,.18)
 rail(.696,14.13,4.46,14.13,1.59,1.59)
 rail(1.94,19.8,4.46,19.8,1.59,1.59)
 rail(1.94,19.8,1.94,16.3,1.59,1.59)

func trim_roof(p):
 # Close the exposed edges with timber fascia, tile caps and rainwater pipes.
 var edges={}
 for face in p:
  if face[0]!="Roof":continue
  var points=face[1]
  for i in points.size():
   var a=points[i-1]
   var b=points[i]
   if edges.has([b,a]):edges.erase([b,a])
   elif edges.has([a,b]):edges.erase([a,b])
   else:edges[[a,b]]=true
 for edge in edges:
  var a=Vector3(edge[0][0],BASE+edge[0][2],edge[0][1])
  var b=Vector3(edge[1][0],BASE+edge[1][2],edge[1][1])
  var flat=absf(a.y-b.y)<.13
  m.tube(a,b,.055,TILE,1,8)
  for j in [1,2]:m.tube(a-Vector3.UP*.075*j,b-Vector3.UP*.075*j,.058,WOOD,1,8)
  if flat and a.y<BASE+5.:
   m.tube(a-Vector3.UP*.215,b-Vector3.UP*.215,.082,ZINC,1,10)
 if key=="E8F1":
  for sign0 in BOTH:
   rod(6.37,8.96,-1.55,6.37+sign0*1.58,7.36,-.16,.09,TILE)
   rod(13.02,7.51,-7.9,14.55,6.13,-7.9+sign0*1.38,.092,TILE)
  for v in [[1.63,1.3,.8,1.3,3.33],[1.63,10.36,.8,10.36,3.33],[11.13,1.36,11.89,1.36,3.44],[13.74,5.19,13.74,3.86,3.44],[13.73,10.78,13.73,11.77,3.44]]:
   drain(v)
  part(8.336,5.284,-12.20,.135,3.28,1.82,CREAM)
  part(9.676,4.011,-13.431,2.77,.407,.519,CREAM)
  part(6.36,3.669,-13.431,3.97,.206,.512,ZINC)
  part(6.36,3.798,-11.351,3.81,.119,.113,ZINC)
 else:
  for v in [[4.83,13.58,4.83,13.10,4.52],[4.72,20.35,4.72,20.8,4.52],[6.79,26.24,6.21,26.24,4.52],[14.56,26.19,15.1,26.19,4.33],[13.86,14.03,15.1,14.03,4.33]]:
   drain(v)

func drain(v):
 var y=v[4]-.22
 var foot=WALK.floor_sample(d,pt(v[0],0.,-v[1]))-BASE+.142
 rod(v[2],y,-v[3],v[0],y-.478,-v[1],.066,ZINC)
 rod(v[0],y-.478,-v[1],v[0],foot,-v[1],.063,ZINC)
 for j in 3:
  var h=lerpf(foot+.212,y-.591,j*.5)
  rod(v[0],h,-v[1],v[0],h+.053,-v[1],.079,SLATE)

func boundary():
 for line in [[-758.33,72.9,-741.86,73.24],[-737.86,73.302,-737.297,73.313]]:
  plane(line[0],line[1],line[2],line[3])
  var n=ceili(span/2.19)
  for j in n+1:
   var x=j*span/n
   var y=WALK.floor_sample(d,pt(x,0.,0.))-BASE
   part(x,y+.686,0.,.094,1.496,.094,ZINC)
   part(x,y+1.452,0.,.134,.05,.134,SLATE)
  for j in n:
   var x=(j+.5)*span/n
   var y=WALK.floor_sample(d,pt(x,0.,0.))-BASE
   for h in [.293,1.143]:part(x,y+h,0.,span/n,.045,.052,SLATE)
   part(x,y+.045,0.,span/n,.205,.152,PLINTH)
   var bars=ceili(span/n/.148)
   for k in bars:part((j+(k+.5)/bars)*span/n,y+.71,0.,.023,1.152,.026,SLATE)
  solid(span*.5,.809,0.,span,1.45,.124,"Fence"+str(n))
 for line in [[-758.33,72.9,-758.73,43.21],[-758.73,43.21,-737.98,42.92],[-737.98,42.92,-737.3,73.22]]:
  plane(line[0],line[1],line[2],line[3])
  var n=ceili(span/.59)
  for j in n:
   var x=span*(j+.5)/n
   var y=WALK.floor_sample(d,pt(x,0.,0.))-BASE
   var top=1.44+sin(j*.51)*.084
   part(x,y+top*.46,0.,.62,top,.49,Color("354a26"))
   for k in 23:
    var t=k*2.381+j*1.93
    var dx=.267*sin(1.7*t)
    var z=.241*signf(cos(t))+.052*sin(t)
    var h=y+top-.062-.217*(k%6)+.041*sin(t*3.)
    var c=Color("405624").lightened(.051*cos(j+k))
    m.box(pt(x+dx,BASE+h,z),Vector3(.208,.233,.192),c,GEO.MATTE,0.,rot*Basis(Vector3.UP,t)*Basis(Vector3.RIGHT,t*.31))
    for leaf in 3:
     var angle=t+leaf*2.094
     var center=pt(x+dx,BASE+h,z)+rot*Vector3(.093*cos(angle),.114*sin(angle),.125*signf(z))
     var across=rot*Vector3(.044*sin(angle),-.044*cos(angle),0.)
     var tip=rot*Vector3(.076*cos(angle),.076*sin(angle),.054*signf(z))
     m.layer(GEO.MATTE).quad(center-across,center+tip,center+across,center-tip,normal*signf(z),c.lightened(.039))
  solid(span*.5,.6,0.,span,1.63,.559,"Boundary"+str(int(line[0])))
