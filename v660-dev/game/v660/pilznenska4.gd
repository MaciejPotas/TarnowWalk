extends RefCounted

# Brama Pilzneńska 4. Approximate footprint fitted to the cadastral
# envelope. The NW step clears Żydowska 22 and its surveyed walls.
const SW=Vector3(393.78,0.,-124.89)
const X=Vector3(.978238,0.,-.207487)
const Z=Vector3(.207487,0.,.978238)
const W=17.74
const L=15.29
const H=14.32
const RIDGE=18.15
const SOUTH=[2.5,6.1,8.9,13.1,15.2]
const EAST=[2.,3.7,6.9,8.9,12.3]
const RING=[[0.,0.],[17.74,0.],[17.74,-15.29],[.95,-15.29],[.95,-13.19],[0.,-13.19]]
var d
var lime
var chalk
var iron
var stone
var zinc
var base
var axis
var face
var yaw
var openings=[]
var st=SurfaceTool.new()
var panels=PackedVector3Array()
var threshold

static func point(x,y,z):
 return SW+X*x+Z*z+Vector3.UP*y

func orient(p,a):
 base=p
 axis=a
 face=a.cross(Vector3.UP)
 yaw=atan2(-axis.z,axis.x)

func at(x,y,z):
 return base+axis*x+Vector3.UP*y+face*z

func box(x,y,z,w,h,t,mat,rx=0.,rz=0.):
 d.box(at(x,y,z),Vector3(w,h,t),mat,yaw,Color.WHITE,rx,rz)

func triangle(a,b,c,material_color):
 var normal=(c-a).cross(b-a).normalized()
 for p in [a,b,c]:
  st.set_color(material_color)
  st.set_normal(normal)
  st.add_vertex(p)

func wall_segment(a,b):
 var v=Vector3.UP*(H-1.6)
 panels.append_array(PackedVector3Array([a,b,b+v,a,b+v,a+v]))

func shell():
 var body=StaticBody3D.new()
 body.name="Lot_BP4"
 d.add_child(body)
 for i in RING.size():
  var a=point(RING[i-1][0],0.,RING[i-1][1])
  var b=point(RING[i][0],0.,RING[i][1])
  orient(a,a.direction_to(b))
  var l=a.distance_to(b)
  if i not in [1,2]:box(l*.5,(H+1.6)*.5,-.137,l,H-1.6,.274,lime)
  var u=a+Vector3.UP*1.6
  var v=b+Vector3.UP*1.6
  if i==1:
   var left=u+X*(SOUTH[0]-.7755)
   var right=u+X*(SOUTH[0]+.7755)
   var depth=Z*.205
   wall_segment(u,left)
   wall_segment(left,left-depth)
   wall_segment(left-depth,right-depth)
   wall_segment(right-depth,right)
   wall_segment(right,v)
  else:wall_segment(u,v)
 var shape=ConcavePolygonShape3D.new()
 shape.set_faces(panels)
 shape.backface_collision=true
 var cs=CollisionShape3D.new()
 cs.shape=shape
 body.add_child(cs)

func sash(x,y,w,h,top=false):
 var bottom=y-h*.5
 base-=face*.368
 box(x,y,.017,w+.258,h+.199,.058,chalk)
 box(x,y,.068,w+.135,h+.117,.056,stone)
 box(x,y,.102,w,h,.029,iron)
 box(x,y,.123,w-.084,h-.088,.021,d.panes[0])
 for i in [-1,0,1]:
  box(x+i*(w-.071)*.5,y,.16,.073,h,.077,chalk)
 for side in [-1,1]:
  box(x,y+side*(h*.5-.041),.158,w,.082,.062,chalk)
 var rail=y+h*.137
 box(x,rail,.173,w,.105 if not top else .056,.071,chalk)
 if not top:
  box(x,y-h*.167,.163,w,.036,.057,chalk)
  box(x,y+h*.327,.163,w,.033,.057,chalk)
 base+=face*.368
 box(x,bottom-.043,-.063,w+.176,.076,.326,zinc)
 box(x,bottom-.119,.108,w+.205,.072,.149,chalk)
 openings.append([x,y])

func belt(length,breaks):
 var start=0.
 var up=.313
 var side=.173
 var end=.582
 for center in breaks:
  var left=center-end*.5-side
  for level in [7.54,7.63]:
   var mat=chalk if level<7.6 else zinc
   box((start+left)*.5,level,.116,left-start+.035,.087,.244,mat)
   box(center,level+up,.116,end+.03,.087,.244,mat)
   for sign_ in [-1,1]:
    box(center+sign_*(end+side)*.5,level+up*.5,.116,Vector2(side,up).length()+.051,.087,.244,mat,0.,-sign_*atan2(up,side))
  start=center+end*.5+side
 for level in [7.54,7.63]:
  box((start+length)*.5,level,.116,length-start+.023,.087,.244,chalk if level<7.6 else zinc)

# Build masonry between the openings so the reveals are real returns.
func facing(l,bays,south):
 var left=0.
 for j in bays.size():
  var x=bays[j]
  var right=(x+bays[j+1])*.5 if j+1<bays.size() else l
  var bottom=1.6
  for i in 3:
   var entry_bay=south and j==0 and i==0
   var w=1.551 if entry_bay else (1.078 if i==2 else 1.198)
   var foot=[4.7285,8.29,11.612][i] if not entry_bay else 1.6
   var top=[6.7655,10.302,12.826][i] if not entry_bay else 6.864
   var a=x-w*.5
   var b=x+w*.5
   if foot>bottom:box((left+right)*.5,(bottom+foot)*.5,-.168,right-left,foot-bottom,.336,lime)
   box((left+a)*.5,(foot+top)*.5,-.168,a-left,top-foot,.336,lime)
   box((b+right)*.5,(foot+top)*.5,-.168,right-b,top-foot,.336,lime)
   bottom=top
  box((left+right)*.5,(bottom+H)*.5,-.168,right-left,H-bottom,.336,lime)
  left=right

func foundation(start,end):
 var x=(start+end)*.5
 var length=end-start
 box(x,2.795,.037,length,2.065,.132,stone)
 box(x,3.887,.092,length,.126,.184,chalk)
 box(x,3.977,.109,length,.079,.218,zinc)

# A limited throw keeps the light on the plaster above each fitting.
func light_cone(x,y,up):
 var lamp=SpotLight3D.new()
 lamp.position=at(x,y+up*.038,.212)
 lamp.light_energy=2.15
 lamp.light_color=Color("ffb456")
 lamp.spot_range=1.397
 lamp.spot_angle=24.
 lamp.spot_angle_attenuation=1.429
 lamp.distance_fade_enabled=true
 lamp.distance_fade_begin=22.
 lamp.distance_fade_length=8.
 d.add_child(lamp)
 lamp.look_at(lamp.global_position+Vector3.UP*up-face*.26,axis)
 d.night_lights.append([lamp,lamp.light_energy])

func elevation(a,u,l,bays,south):
 orient(a,u)
 facing(l,bays,south)
 if south:
  foundation(0.,SOUTH[0]-.7755)
  foundation(SOUTH[0]+.7755,l)
 else:foundation(0.,l)
 for row in [[10.969,.082,.16,zinc],[13.701,.136,.172,chalk],[13.84,.098,.218,chalk],[13.973,.142,.326,chalk],[14.103,.1,.414,stone],[14.18,.106,.47,zinc]]:
  box(l*.5,row[0],row[2]*.49,l+.063,row[1],row[2],row[3])
 belt(l,[l-1.014] if south else [1.01,5.21,10.642])
 for end in [-1,1]:
  for n in 26:
   var width=.462 if n%2 else .644
   var x=width*.5 if end<0 else l-width*.5
   box(x,4.167+n*.373,.052,width,.349,.165,chalk)
  if end>0:continue
  var pipe=.124 if south else -.147
  box(pipe,8.201,.287,.104,11.967,.107,zinc)
  for n in 6:
   box(pipe,3.892+n*1.777,.287,.144,.082,.14,iron)
   box(maxf(.012,pipe),3.892+n*1.777,.138,.241,.05,.334,zinc)
 for i in bays.size():
  var x=bays[i]
  sash(x,12.219,1.046,1.214,true)
  sash(x,9.296,1.155,2.012)
  if i!=0 or not south:sash(x,5.747,1.155,2.037)
  if (south and i==4) or (not south and i in [1,2,4]):
   box(x,3.266,.124,.853,.823,.055,iron)
   for k in 5:box(x+(k-2)*.155,3.266,.159,.036,.826,.051,zinc)
 for row in [[7.831,[4.477,7.53,11.04,14.18]],[7.358,[4.477,7.53,14.18]],[11.197,[4.477,7.53,14.18]]]:
  for x in row[1]:
   if x>l-1.6:continue
   box(x,row[0],.088,.162,.137,.189,iron)
   box(x,row[0]+(-.071 if row[0]<7.5 else .071),.128,.134,.027,.134,d.lit)
   if south:light_cone(x,row[0],-1. if row[0]<7.5 else 1.)
 for x in [1.232,l-1.218]:
  box(x,3.438,.118,.24,.31,.033,iron)
 if south:
  entry()
  lantern(.417)
  dial()
 else:
  lantern(.976)

func lantern(x):
 # Tapered glazed lantern over a bracket, bolted into the quoins.
 var bronze=Color("4e433b")
 var frame=preload("res://v660/models.gd").new()
 var pos=at(x,6.392,.872)
 var rim=pos+Vector3.UP*.624
 var cap=rim+Vector3.UP*.221
 box(x,6.256,.169,.146,.543,.172,iron)
 frame.tube(at(x,6.278,.116),at(x,6.278,.899),.047,bronze,1,9)
 frame.tube(at(x,6.028,.116),at(x,6.278,.744),.031,bronze,1,8)
 frame.tube(pos-Vector3.UP*.163,pos+Vector3.UP*.087,.056,bronze,1,8)
 frame.tube(cap,cap+Vector3.UP*.139,.023,bronze,1,7)
 for side in [-1,1]:
  for flank in [-1,1]:
   var lateral=axis*side+face*flank
   var foot=pos+lateral*.128
   var top=rim+lateral*.218
   var cross=rim+(axis*side-face*flank)*.218
   var end=rim+(-axis*side+face*flank)*.218
   frame.tube(foot,top,.023,bronze,1,7)
   frame.tube(top,cap,.023,bronze,1,7)
   if flank==1:
    frame.tube(top,cross,.028,bronze,1,7)
    triangle(top,cross,cap,bronze)
   if side==1:
    frame.tube(top,end,.028,bronze,1,7)
    triangle(top,end,cap,bronze)
 box(x,6.398,.872,.298,.072,.298,iron)
 box(x,7.043,.872,.518,.052,.518,iron)
 for j in 8:
  var w=.233+j*.022
  box(x,6.46+j*.074,.872,w,.074,w,d.lit)
 var node=MeshInstance3D.new()
 node.name="Pilznenska_Lantern_"+str(int(100*x))
 node.mesh=frame.bake()["shell"]
 node.visibility_range_end=73.
 d.add_child(node)
 var bulb=OmniLight3D.new()
 bulb.light_energy=1.92
 bulb.omni_range=6.4
 bulb.light_color=Color("ffc88e")
 bulb.position=pos+Vector3.UP*.307
 bulb.distance_fade_enabled=true
 bulb.distance_fade_begin=26.
 bulb.distance_fade_length=7.
 d.add_child(bulb)

func entry():
 var x=SOUTH[0]
 var foot=at(x,0.,.46)
 threshold=preload("res://v660/promenade.gd").floor_sample(d,foot)
 var mid=(threshold+6.864)*.5
 var h=6.864-threshold
 base-=face*.366
 box(x,mid,.014,1.718,h+.16,.094,stone)
 box(x,mid,.078,1.446,h+.053,.061,iron)
 for side in [-1,1]:
  box(x+side*.763,mid,.167,.165,h,.282,chalk)
  box(x+side*.327,threshold+1.367,.131,.587,2.658,.06,zinc)
  for j in 3:
   box(x+side*.327,threshold+.51+.833*j,.175,.479,.695,.05,iron)
 box(x,6.337,.128,1.277,.803,.038,d.panes[0])
 box(x,5.922,.183,1.399,.107,.079,iron)
 box(x,6.918,.214,1.651,.11,.286,iron)
 box(x+.137,threshold+1.231,.232,.053,.31,.115,chalk)
 base+=face*.366
 box(x,threshold-.06,-.044,1.527,.155,.46,stone)
 box(x-1.144,threshold+2.914,.048,.217,.289,.113,chalk)
 var number=Label3D.new()
 number.text="4"
 number.position=at(x-1.144,threshold+2.914,.113)
 number.rotation.y=yaw
 number.modulate=Color("2c2a27")
 number.font_size=42
 number.outline_size=0
 number.pixel_size=.243/42.
 number.visibility_range_end=39.
 d.add_child(number)
 box(x+1.241,threshold+1.633,.047,.468,.62,.108,zinc)
 box(x+1.155,threshold+1.002,.06,.171,.282,.135,iron)
 box(x+1.155,threshold+1.049,.136,.092,.057,.024,d.lit)
 for j in 3:box(x+1.155,threshold+.982-.037*j,.137,.096,.014,.028,zinc)
 box(x+1.241,threshold+1.633,.107,.416,.56,.035,chalk)
 for j in 5:box(x+1.241,threshold+1.75-.067*j,.132,.247 if j else .29,.025,.02,zinc)

func dial():
 var svg="""<svg xmlns="http://www.w3.org/2000/svg" width="512" height="704" viewBox="0 0 512 704">
 <path fill="#d0b38c" d="M0 0H512V704H0Z"/>
 <g fill="none" stroke="#674638" stroke-width="5">
 <path d="M11 12H501V692H11Z M132 530Q256 603 380 530 M87 562Q256 676 425 562"/>
 <circle cx="256" cy="374" r="77"/><circle cx="256" cy="374" r="70"/>
 <path d="M205 348Q228 329 250 348T305 348M210 358Q228 342 243 358Q227 375 210 358M269 355Q284 372 303 354M253 356L247 381L268 383M231 399Q256 416 281 399Q268 397 257 391L247 396Z"/>
 <circle cx="227" cy="358" r="5"/>
 <path d="M256 64L274 102L318 113L285 144L291 192L256 166L221 192L227 144L194 113L238 102Z"/>
 """
 for i in 24:
  svg+='<path transform="rotate(%d 256 374)" fill="#785039" d="M245 295Q242 280 256 255Q255 278 267 295Z"/>'%(i*15)
 for side in [0,1]:
  svg+='<g transform="translate(%d 0) scale(%d 1)">'%[512*side,1-2*side]
  svg+='<path d="M245 643Q153 674 94 627C12 563 182 577 146 638Q112 671 77 635 M256 39Q212 91 172 59C99 8 26 66 57 115Q93 153 126 116T97 89 M103 73C215 111 74 164 160 219Q220 249 211 212Q200 181 174 194"/>'
  for j in 4:
   svg+='<path transform="translate(49 %d)" d="M27 89C129 83 99 -1 54 3Q13 11 31 39T61 22M27 89Q-21 39 15 16Q10 51 27 53L40 53Z"/>'%(139+98*j)
  svg+='</g>'
 for i in 9:
  var label=["VIII","IX","X","XI","XII","I","II","III","IV"][i]
  var a=(i-4)*9
  svg+='<g transform="rotate(%d 256 351)"><path d="M256 548V571"/>'%(-a)
  for k in label.length():
   var x=256+8*k-4*(label.length()-1)
   if label[k]=="V":
    svg+='<path stroke-width="3" d="M%d 575l4 24 4 -24"/>'%(x-4)
    continue
   var dx=0 if label[k]=="I" else 4
   svg+='<path stroke-width="3" d="M%d 575l%d 24"/>'%[x-dx,2*dx]
   if dx:svg+='<path stroke-width="3" d="M%d 575l%d 24"/>'%[x+dx,-2*dx]
  svg+='</g>'
 svg+='</g></svg>'
 var im=Image.new()
 if im.load_svg_from_string(svg)!=OK:
  push_error("Sundial drawing failed")
  return
 im.generate_mipmaps()
 var tile=d.material("ffffff",.968)
 tile.albedo_texture=ImageTexture.create_from_image(im)
 # A separate quad preserves UV coordinates independently of box batching.
 var panel=MeshInstance3D.new()
 panel.name="BP4_Sundial"
 panel.mesh=QuadMesh.new()
 panel.mesh.size=Vector2(1.626,2.218)
 panel.material_override=tile
 panel.position=at(11.04,9.44,.061)
 panel.rotation.y=yaw
 d.add_child(panel)
 box(11.04,9.44,.021,1.687,2.276,.065,stone)
 box(11.04,9.143,.297,.029,.028,.585,iron,.646)

func roof():
 var snow=Color("dfdedb")
 var ridge_l=point(3.296,RIDGE,-7.53)
 var ridge_r=point(W-5.43,RIDGE,-7.53)
 var sw=point(0.,H,.215)
 var se=point(W+.24,H,.215)
 var ne=point(W+.24,H,-L-.142)
 var nw=point(.95,H,-L-.142)
 # The western party wall rises to meet the clipped end of the roof.
 # Keep the step around No. 22 all the way up to the flashing.
 var run=7.745
 var slope=(RIDGE-H)/run
 var rear=(RIDGE-H)/(L+.142-7.53)
 var arris=H+4.718*slope
 var step_y=H+(L+.142-13.19)*rear
 var a1=point(0.,arris,.215-4.718)
 var a2=point(0.,arris,-L-.142+(arris-H)/rear)
 var step1=point(.95,step_y,-13.19)
 var step2=point(0.,step_y,-13.19)
 var q1=point(0.,H,-13.19)
 var q2=point(.95,H,-13.19)
 var wall=Color("f5eddb")
 for triangle_ in [[sw,a1,a2],[sw,a2,q1],[q1,a2,step2],[step1,q2,nw],[step1,step2,q1],[step1,q1,q2]]:
  var p0=triangle_[0]
  var p1=triangle_[1]
  var p2=triangle_[2]
  var normal=(p2-p0).cross(p1-p0)
  var desired=-X if absf(normal.dot(X))>.01 else -Z
  if normal.dot(desired)<0.:triangle(p0,p2,p1,wall)
  else:triangle(p0,p1,p2,wall)
 var flashing=[sw,a1,a2,step2,step1,nw]
 for n in 5:
  var direction=flashing[n+1]-flashing[n]
  if n==3:
   d.box((step1+step2)*.5,Vector3(1.012,.108,.174),zinc,atan2(-X.z,X.x))
   continue
  d.box((flashing[n+1]+flashing[n])*.5,Vector3(direction.length()+.045,.108,.174),zinc,atan2(Z.z,-Z.x),Color.WHITE,0.,atan2(direction.y,-direction.dot(Z)))
 for tri in [[sw,se,ridge_r],[sw,ridge_r,ridge_l],[sw,ridge_l,a1],[a1,ridge_l,a2],
             [se,ne,ridge_r],[ne,nw,ridge_l],[ne,ridge_l,ridge_r],[nw,step1,ridge_l],[step1,step2,ridge_l],[step2,a2,ridge_l]]:
  var a=tri[0]
  var b=tri[1]
  var c=tri[2]
  if (c-a).cross(b-a).y<0.:triangle(a,c,b,snow)
  else:triangle(a,b,c,snow)
 orient(SW,X)
 for j in 35:
  var x=.281+j*.498
  var portion=minf(lerpf(4.718/run,1.,minf(x/3.296,1.)),(W+.24-x)/5.67)
  box(x,H+.027+1.915*portion,.215-3.8725*portion,.035,.044,8.633*portion,zinc,.459)
 for x in [4.1,7.11,9.522,12.414]:
  box(x,15.567,-2.066,1.14,.097,1.465,zinc,.46)
  box(x,15.611,-2.063,1.011,.089,1.319,iron,.46)
  box(x,15.645,-2.063,.963,.073,1.246,d.panes[0],.46)
 orient(point(W,0.,0.),-Z)
 for x in [2.91,12.336]:
  box(x,14.95,-1.175,1.408,1.563,2.106,lime)
  triangle(at(x-.711,15.703,-2.227),at(x+.711,15.703,-2.227),at(x,16.162,-2.227),Color("f7efdf"))
  for k in 13:
   var a=k*PI/12.
   box(x+.329*cos(a),15.46+.33*sin(a),-.023,.144,.082,.226,chalk,0.,a)
  box(x,15.115,-.081,.659,.689,.163,iron)
  for k in 13:
   var dx=(k-6)*.05
   var h=sqrt(.321*.321-dx*dx)
   box(x+dx,15.456+h*.5,-.081,.051,h,.163,iron)
  box(x,15.189,.028,.052,.947,.07,chalk)
  box(x,15.118,.028,.754,.062,.07,chalk)
  for side in [-1,1]:
   box(x+side*.396,15.951,-1.085,.972,.104,2.395,zinc,0.,-side*.516)
  triangle(at(x-.711,15.703,-.115),at(x,16.162,-.115),at(x+.711,15.703,-.115),Color("f7efdf"))
 var x=7.629
 var p=at(x,17.386,-.171)
 var q=at(x-2.441,14.245,-.171)
 var r=at(x+2.441,14.245,-.171)
 var apex=at(x,17.386,-4.417)
 triangle(q,p,r,Color("f7efdf"))
 triangle(q,apex,p,snow)
 triangle(r,p,apex,snow)
 for side in [-1,1]:
  box(x+side*1.231,15.836,-.187,4.102,.125,.246,chalk,0.,-side*.911)
  box(x+side*1.248,15.925,-.207,4.119,.053,.272,zinc,0.,-side*.911)
 for x1 in [4.527,10.66]:
  box(x1,17.604,-7.228,.658,1.781,.785,stone)
  box(x1,18.48,-7.228,.815,.156,.908,chalk)

func wing(start,end):
 var a=point(W,0.,-L)
 var b=Vector3(403.04,0.,-160.37)
 orient(a,a.direction_to(b))
 var mid=(start+end)*.5
 var len=end-start
 var count=ceili(len/.143)
 for j in count:
  var x=start+(j+.5)*len/count
  var floor_y=lerpf(2.538,2.31,x/a.distance_to(b))
  box(x,floor_y+1.482,0.,len/count-.012,3.051,.095,iron)
 for y in [2.805,4.021,5.332]:
  box(mid,y,-.071,len,.084,.089,zinc,0.,-.013)
 for x in [start,mid,end]:
  box(x,3.847,0.,.177,3.501,.183,zinc)
  box(x,5.614,0.,.228,.112,.227,iron)
 var body=StaticBody3D.new()
 body.name="Pilznenska_Fence_"+str(int(start))
 d.add_child(body)
 var cs=CollisionShape3D.new()
 cs.shape=BoxShape3D.new()
 cs.shape.size=Vector3(len+.177,3.498,.181)
 cs.rotation.y=yaw
 cs.position=at(mid,3.846,0.)
 body.add_child(cs)


# Closed passage from Brama Pilzneńska. The return stops between two
# existing bays, leaving the neighbouring doorway and its approach clear.
func solid(name_,length,mid_y,height):
 var body=StaticBody3D.new()
 body.name=name_
 var cs=CollisionShape3D.new()
 cs.shape=BoxShape3D.new()
 cs.shape.size=Vector3(length,height,.334)
 cs.position=at(length*.5,mid_y,-.148)
 cs.rotation.y=yaw
 body.add_child(cs)
 d.add_child(body)

func garden():
 var bend=point(-9.28,0.,0.)
 var brick=d.material("984e37",.878)
 var cap=d.material("854230",.837)
 var mortar=d.material("b09b85",.952)
 var wall_end=Vector3(381.379,0.,-134.036)
 for pair in [[wall_end,bend],[bend,point(-5.472,0.,0.)]]:
  orient(pair[0],pair[0].direction_to(pair[1]))
  var l=pair[0].distance_to(pair[1])
  var west=pair[0]==wall_end
  var drop=1.144 if west else 0.
  solid("Pilznenska_West" if west else "Pilznenska_South",l,5.376-drop*.5,5.006-drop)
  box(l*.5,5.376-drop*.5,-.236 if west else -.174,l,5.006-drop,.189 if west else .313,mortar)
  for j in (35 if west else 46):
   var n=ceili(l/.314)
   var shift=.5 if j%2==0 else .0
   for k in n+1:
    var start=maxf(0.,(k-shift)*l/n)
    var end=minf(l,(k+1.-shift)*l/n)
    if end-start<.02:continue
    var tone=Color.WHITE.darkened(.036*((k*41+j*13+j*k)%6))
    var jitter=sin(5.43*k+11.78*j+.37*j*k)
    var shade=tone.lerp(Color("bd957e"),.14+.12*jitter)
    var x=(start+end)*.5
    var recess=0.
    if west:
     if absf(x-5.836)<.416 and j<27:recess=.103
     elif j<25 and j>14 and (absf(x-2.382)<1.02+.27*jitter or absf(x-8.394)<.82+.37*jitter):
      recess=.072+.047*jitter
      shade=shade.darkened(.17)
    var depth=.344-recess
    d.box(at(x,3.089+j*.104,-.158+.01*jitter-.5*recess),Vector3(end-start-.013,.094,depth),brick,yaw,shade,.039*jitter,.019*jitter)
  if west:
   box(5.836,5.863,.045,.989,.202,.182,mortar)
   for x in [5.364,6.308]:box(x,4.602,.021,.109,2.411,.178,cap)
  box(l*.5,7.931-drop,-.161,l+.155,.123,.507,cap,.286)
  var tiles=ceili(l/.177)
  for k in tiles:
   d.box(at((k+.5)*l/tiles,7.997-drop,-.16),Vector3(l/tiles-.009,.061,.551),brick,yaw,Color.WHITE.darkened(.044*(k%5)),.286)
   box((k+.5)*l/tiles,8.033-drop,-.16,.057,.076,.57,cap,.286)
 orient(point(-5.472,0.,0.),X)
 solid("Pilznenska_Arch",5.472,4.774,4.828)
 var x=2.241
 var radius=1.285
 var spring=5.341
 var top=7.108
 var pink=d.material("d5b9ab",.97)
 for pair in [[0.,x-radius],[x+radius,5.472]]:
  box((pair[0]+pair[1])*.5,(top+2.52)*.5,-.177,pair[1]-pair[0],top-2.52,.38,pink)
 var slices=48
 for i in slices:
  var left=-radius+i*radius*2./slices
  var right=left+radius*2./slices
  var h1=spring+sqrt(maxf(0.,radius*radius-left*left))
  var h2=spring+sqrt(maxf(0.,radius*radius-right*right))
  for z in [.013,-.367]:
   var a=at(x+left,h1,z)
   var b=at(x+right,h2,z)
   var c=at(x+right,top,z)
   var e=at(x+left,top,z)
   triangle(a,c,b,Color("d5b9ab"))
   triangle(a,e,c,Color("d5b9ab"))
  triangle(at(x+left,h1,.013),at(x+right,h2,.013),at(x+left,h1,-.367),Color("dccdb8"))
  triangle(at(x+right,h2,.013),at(x+right,h2,-.367),at(x+left,h1,-.367),Color("dccdb8"))
 for i in 25:
  var dx=(i-12)*.102
  var h=spring+sqrt(radius*radius-dx*dx)-3.08
  box(x+dx,3.08+h*.5,-.167,.038,h,.048,iron)
 for y in [3.397,5.511]:box(x,y,-.149,2.553,.079,.062,iron)
 for side in [-1,1]:
  box(x+side*.639,3.208,-.155,1.254,.311,.127,iron)
  box(x+side*.045,4.426,-.132,.056,2.183,.081,zinc)
  box(x+.649+side*.537,4.355,-.114,.061,2.218,.069,iron)
 box(x+.649,5.448,-.114,1.118,.076,.071,iron)
 box(x+.27,4.269,-.069,.158,.046,.069,zinc)
 box(2.736,7.138,-.166,5.49,.128,.541,cap,.315)
 for i in 31:box(.08+i*.176,7.209,-.166,.067,.057,.56,brick,.315)
 box(4.672,3.994,.043,.661,.734,.078,zinc)
 box(4.672,4.755,.036,.673,.553,.063,chalk)
 box(4.672,4.748,.077,.583,.459,.037,d.trim)
 for i in 2:
  var cx=4.513+.319*i
  box(cx,3.99,.092,.304,.668,.032,iron)
  box(cx+.064,3.947,.127,.044,.107,.049,zinc)
  box(cx,4.744,.103,.154,.172,.03,chalk)
  box(cx,4.759,.128,.097,.083,.026,zinc)
 for side in [-1,1]:
  for j in 8:
   var n=1+int(2.45*sin(.47*j+.4)) if j<6 else 1
   for k in n:
    var offset=.112+.22*k+.024*(j%2)
    box(x+side*(radius+offset),3.188+.094*j,.028,.208,.084,.063,brick if j%3 else cap)

func build(scene):
 d=scene
 lime=d.material("f5eddb",.936)
 chalk=d.material("fffaf1",.83)
 iron=d.material("302e2e",.515,.18)
 stone=d.material("a49782",.86)
 zinc=d.material("645e54",.547,.362)
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 shell()
 elevation(SW,X,W,SOUTH,true)
 elevation(point(W,0.,0.),-Z,L,EAST,false)
 roof()
 garden()
 var roof_node=MeshInstance3D.new()
 roof_node.name="Pilznenska_Roof"
 roof_node.mesh=st.commit()
 roof_node.material_override=d.material("ffffff",.888)
 d.add_child(roof_node)
 var span=point(W,0.,-L).distance_to(Vector3(403.04,0.,-160.37))
 wing(0.,span*.5-1.09)
 wing(span*.5+1.09,span)
 if OS.get_cmdline_user_args().has("--spot660") or d.measuring:
  print("TW_BP4_SHELL ",JSON.stringify([RING,H,RIDGE,openings.size(),threshold,span,panels.size(),roof_node.mesh.get_faces().size()]))

static func probes(space):
 var support=[]
 var passage=[]
 var streets=[]
 var capsule=CapsuleShape3D.new()
 capsule.radius=.346
 capsule.height=1.789
 var filter=PhysicsShapeQueryParameters3D.new()
 filter.shape=capsule
 filter.collision_mask=1
 var foot=point(SOUTH[0],0.,0.)
 for stride in [.46,.85,1.22]:
  var pos=foot+Z*stride
  var floor_hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(pos+Vector3.UP*4.,pos+Vector3.UP,1))
  var door=space.intersect_ray(PhysicsRayQueryParameters3D.create(pos+Vector3.UP*4.211,foot+Vector3.UP*4.211-Z*.35,1))
  if not floor_hit or not door or door.collider.name!="Lot_BP4":
   push_error("BP4 missing entrance at "+str(pos))
   return false
  var miss=door.position.distance_to(foot+Vector3.UP*4.211-Z*.205)
  if miss>.002 or absf(floor_hit.position.y-3.0745)>.055:return false
  support.append([stride,floor_hit.position.y,miss])
 var a=point(W,0.,-L)
 var b=Vector3(403.04,0.,-160.37)
 var mid=a.lerp(b,.5)
 var along=a.direction_to(b)
 var normal=along.cross(Vector3.UP)
 for x in [-1.57,-.58,0.,.58,1.57]:
  var p=mid+along*x+Vector3.UP*3.67
  var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+normal,p-normal,1))
  if (absf(x)>1.)!=(not hit.is_empty()):
   push_error("BP4 fence opening at "+str(p))
   return false
  if hit and not str(hit.collider.name).begins_with("Pilznenska_Fence_"):return false
  passage.append([x,not hit.is_empty()])
 var paths=[[mid+normal*2.,mid-normal*2.],
            [Vector3(376.865,0.,-115.501),Vector3(395.4,0.,-120.63),Vector3(419.39,0.,-124.501)],
            [mid-normal*2.,Vector3(397.557,0.,-157.719)],
            [mid-normal*2.,Vector3(389.057,0.,-148.127)]]
 for path in paths:
  var heights=[]
  for j in range(1,path.size()):
   var steps=ceili(path[j].distance_to(path[j-1])/.335)
   for k in range(0 if j==1 else 1,steps+1):
    var pos=path[j-1].lerp(path[j],float(k)/steps)
    var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(pos+Vector3.UP*5.,pos+Vector3.UP*.1,1))
    if not hit:
     push_error("BP4 missing ground at "+str(pos))
     return false
    filter.transform=Transform3D(Basis.IDENTITY,hit.position+Vector3.UP*.973)
    if not space.intersect_shape(filter,1).is_empty():
     push_error("BP4 blocked at "+str(pos))
     return false
    heights.append(hit.position.y)
  streets.append(heights)
 print("TW_BP4_ACCESS ",JSON.stringify([support,passage,streets]))
 return true

