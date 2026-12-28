extends "res://v660/north.gd"
# Wałowa 12, D99D. The street elevations meet at a three-window
# semicircular oriel. The position and level datums come from the
# original survey. Art Nouveau ornaments, frames and ironwork are
# reconstructed from A. Otrębski's F101 and F121 photographs, 2019.
const STUCCO=Color("dfc8a9")
const BONE=Color("eae4d7")
const CASING=Color("f3efe3")
const OAK=Color("624638")
const COPPER=Color("755654")
const BASALT=Color("555054")
const SILL=Color("847263")
const SHADOW=Color("716358")
const LEG=[Vector2(76.595,-209.838),Vector2(88.095,-198.848),Vector2(96.335,-198.778),Vector2(107.235,-210.358)]

func line(a:Vector2,b:Vector2):
 L=a.distance_to(b)
 f=Transform3D(Basis(Vector3.UP,atan2(a.y-b.y,b.x-a.x)),Vector3(a.x,0.,a.y))

func plaster(x,y,z,w,h,depth,c):
 d.box(pt(x,y,z),Vector3(w,h,depth),d.plaster,f.basis.get_euler().y,c)

func wrought(x,y,w):
 var iron=Color("2d2726")
 box(x,y,.579,w+.14,.175,1.224,STUCCO)
 box(x,y+.094,.619,w+.168,.055,1.225,SILL)
 box(x,y-.106,.592,w+.044,.071,1.177,ROCK)
 for sign0 in S:
  var left=x+sign0*w*.5
  for level in [.173,.527,1.002]:
   box(left,y+level,.679,.033,.036,1.054,iron,2)
  for n in 6:
   box(left,y+.584,.343+.169*n,.024,.866,.024,iron,2)
  for h in [.18,.27,1.036]:box(left,y+h,1.157,.092,.057,.091,iron,2)
  var start=Vector3(left,y-.11,.113)
  beam(start+Vector3.DOWN*.459,start+Vector3.BACK*.685,.033,ROCK,1,6)
 for level in [.182,.262,.527,.932,1.008]:
  box(x,y+level,1.157,w+.108,.034,.044,iron,2)
 var count=ceili(w/.166)
 for k in count+1:
  var posx=x+w*(float(k)/count-.5)
  box(posx,y+.584,1.157,.019,.841,.024,iron,2)
  if k%2==0:box(posx,y+.908,1.158,.048,.067,.046,iron,2)
 # Three scallops and paired scrolls on each front panel.
 var pitch=w/3.
 for i in 3:
  var X=x+(i-1)*pitch
  for n in 12:
   var a=PI*n/12.
   var b=PI*(n+1)/12.
   beam(Vector3(X+pitch*.493*cos(a),y+.829-.384*sin(a),1.182),Vector3(X+pitch*.493*cos(b),y+.829-.384*sin(b),1.182),.019,iron,2,6)
  dot(X,y+.367,1.187,.054,iron,.039,2)

func medallion(x,y,width,large=false,stamp=false):
 var gold=Color("b78c5c")
 var h=.429 if large else .294
 var w=width*.407
 box(x,y,.147,width,h*2.143,.053,STUCCO.darkened(.054))
 if large:
  for sign0 in S:
   for t in S:
    dot(x+sign0*w*.88,y+t*h*.74,.186,.114,gold,.058)
    dot(x+sign0*w*.88,y+t*h*.74,.223,.076,LIME,.041)
 arc(x,y,.198,w,h,.051,ROCK,0.,TAU)
 arc(x,y,.234,w*.889,h*.836,.044,LIME,0.,TAU)
 for k in 12:
  var t=k*TAU/12.
  dot(x+w*.794*cos(t),y+h*.683*sin(t),.215,h*.116,BONE,.032)
 if stamp:
  plaque(x,y,.261,"1912",.282,SHADOW)
 else:
  relief(x,y,.216,h*.493,LIME)

func sash(x,y,w,h,oriel=false):
 # Three-light white casement. The transom and the drip project
 # differently on the flat walls and on the curved pier.
 var z=.09 if oriel else .059
 var head=y+.5*h
 var sill=y-.5*h
 var size=w+.224
 box(x,y,z-.037,size,h+.226,.146,BONE)
 box(x,y,z+.03,w+.068,h+.071,.078,SHADOW)
 d.box(pt(x,y,z+.086),Vector3(w-.043,h-.053,.034),d.panes[int(rng.randf()<.239)],f.basis.get_euler().y)
 for s in S:
  var post=x+s*(w*.5-.007)
  box(post,y,z+.133,.089,h+.062,.102,CASING)
  var shoulder=x+s*(w*.5+.108)
  box(shoulder,y,z+.076,.139,h+.15,.191,BONE)
  if oriel:
   for mark in [sill+.27,head-.275]:
    box(shoulder,mark,z+.188,.153,.191,.076,LIME)
    box(shoulder,mark,z+.227,.098,.157,.045,BONE)
 for level in [sill,head,y+h*.176]:
  box(x,level,z+.143,w+.036,.096,.083,CASING)
 box(x,y-h*.162,z+.166,.084,h*.672,.074,CASING)
 if w>1.54:box(x,y+h*.333,z+.152,.064,h*.289,.063,CASING)
 box(x,sill-.085,z+.126,w+.441,.083,.392,BASALT)
 box(x,sill-.152,z+.074,w+.379,.063,.267,BONE)
 if oriel:
  box(x,head+.103,z+.104,w+.361,.122,.221,LIME)
  box(x,head+.187,z+.141,w+.451,.077,.297,CASING)
  box(x,head+.127,z+.196,.271,.265,.374,BONE)
  box(x,head+.294,z+.232,.352,.073,.346,ROCK)

func pilaster(x,w,h=11.784):
 var y=7.607+h*.5
 box(x,y,.067,w,h,.176,BONE)
 for sign0 in S:
  box(x+sign0*w*.386,y,.164,.039,h-.065,.062,LIME)
 for y0 in [7.662,7.777,18.806,19.031]:
  box(x,y0,.169,w+.092,.122,.174,CASING)
 var drop=18.519
 for n in 3:
  var dy=drop-n*.231
  box(x,dy,.197,.193-.028*n,.193-.031*n,.062,LIME,1,PI*.25)
  dot(x,dy,.244,.068-.011*n,BONE,.038)

func scrolled_gable(x):
 var n=24
 var width=4.116
 for i in n:
  var left=(float(i)/n-.5)*width
  var right=(float(i+1)/n-.5)*width
  var a=crest(left/width*2.)
  var b=crest(right/width*2.)
  var h=(a+b)*.5
  box(x+(left+right)*.5,19.132+h*.5,.087,width/n+.004,h,.371,BONE)
  beam(Vector3(x+left,19.143+a,.24),Vector3(x+right,19.143+b,.24),.071,BASALT,2,7)
 for sign0 in S:
  dot(x+sign0*.935,20.738,.314,.181,LIME,.093)
  dot(x+sign0*.935,20.738,.367,.12,BONE,.059)
 # Vertical oval opening, dark interior and layered plaster lip.
 for i in 12:
  var dy=(i-5.5)*.09
  var w=.647*sqrt(maxf(.013,1.-pow(dy/.541,2.)))
  box(x,20.284+dy,.311,w,.093,.063,DARK)
 arc(x,20.284,.351,.375,.595,.063,CASING,0.,TAU)
 arc(x,20.284,.312,.452,.684,.053,LIME,0.,TAU)

func crest(t):
 var u=absf(t)
 return .442+2.142*pow(maxf(.0,1.-u*u),2.1)-.132*sin(u*TAU*1.6)+.293*exp(-pow((u-.542)/.103,2.))

func renew(district,world):
 d=district
 rng.seed=129912
 var mesh12=world.get_node("Walowa/Wałowa W12 D99D")
 if not replace_front(mesh12):return
 m.group="KrusMain"
 for i in [0,2]:
  line(LEG[i],LEG[i+1])
  wing(i==2)
 rotunda()
 stair_run(world)
 banks(world)
 var parts=m.bake()
 for group in parts:
  var holder=MeshInstance3D.new()
  holder.name=group
  holder.mesh=parts[group]
  d.add_child(holder)
  if group in ["CafeBlooms","CafeEvergreen","StairGarden"]:
   holder.visibility_range_end=52.
   if group=="CafeBlooms" or group=="StairGarden":
    var timer=Timer.new()
    timer.wait_time=.063
    var plants=holder
    var district_now=d
    timer.timeout.connect(func():plants.visible=not bool(district_now.get("winter")))
    plants.visible=not bool(district_now.get("winter"))
    holder.add_child(timer)
    timer.start()

# The facade has dedicated surfaces. Name and triangle counts identify
# fronts without changing either roof, rear walls or the recessed doorway.
func replace_front(item):
 var original=item.mesh
 var mask={
 "render wa_ashlar_course":90,"metric60 W12":172,"stone trim":948,
 "render masonry53 W12":120,"stone":96,"iron":1728,"plain sill":1152,
 "dark oak":108,"sandstone":2160,"cut reveal":654,"deep pane60":60,
 "upper light60":60,"ivory joinery":3024,"carved limestone60":1440,
 "dressed sill":40,"hotel street render":312,"wa bay_window41":24,
 "glass reflection":24}
 var replacement=ArrayMesh.new()
 var hits=0
 var patches=0
 for i in original.get_surface_count():
  var arrays=original.surface_get_arrays(i)
  var mat=original.surface_get_material(i)
  var code=mat.resource_name
  if code in mask:
   var idx=arrays[Mesh.ARRAY_INDEX]
   var total=idx.size() if idx!=null and not idx.is_empty() else arrays[Mesh.ARRAY_VERTEX].size()
   if total!=mask[code]*3:return false
   hits+=total/3
   patches+=1
   arrays[Mesh.ARRAY_INDEX]=PackedInt32Array([0,0,0])
  replacement.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
  replacement.surface_set_material(i,mat)
 if patches!=mask.size():return false
 item.mesh=replacement
 print("TW_W12_RETIRED ",hits," / ",patches)
 return true

func wing(right):
 var edge=L*.5
 var portal=1.804
 var gap=1.112
 var low=-1.372 if not right else 1.923
 # Continuous rendered upper storeys. The corner has its own articulated
 # geometry and is joined by stepped wings at the water table.
 plaster(edge,13.205,-.085,L+.026,11.967,.16,STUCCO)
 if right:
  basewall(0.,portal-gap,low)
  basewall(portal+gap,L,low)
  gateway(portal,gap)
  address_panel(portal+gap+.736)
 else:
  basewall(0.,L,low)
 bands(false)
 var axes=[1.971,5.842,9.814,13.654] if right else [2.024,5.885,9.935,13.884]
 var head=1 if right else 2
 var end=0 if right else 3
 for j in 4:
  var x=axes[j]
  var w=1.65 if j in [head,end] else 1.511
  box(x,13.171,.018,w+.709,11.416,.081,BONE)
  for level in 3:
   var on_balcony=(j==head and level==2) or (j==end and level!=2)
   var bottom=7.682+3.908*level+(.0 if on_balcony else .497)
   var top=10.708+level*3.939
   sash(x,.5*(top+bottom),w,top-bottom)
   if on_balcony:
    wrought(x,bottom-.083,3.257 if j==head else 3.107)
   if not on_balcony and level>0:
    medallion(x,11.473+(level-1)*3.916,1.346)
  if not right or j!=0:ground_window(x,1.87 if not right else 1.784,4.004 if not right else 4.231)
 var pilasters=[.18,3.927,7.88,11.715,L-.245]
 for j in pilasters.size():
  var x=pilasters[j]
  pilaster(x,.435 if j not in [0,4] else .274)
  if j in [0,4]:continue
  for s in S:box(x+.341*s,13.13,.061,.07,11.412,.104,LIME)
  for n in 9:
   box(x,7.018-n*.351,.047,.546,.059,.067,ROCK)
   box(x,6.968-n*.351,.047,.413,.041,.086,BONE)
 scrolled_gable(axes[head])
 var pipe_x=.069 if right else L-.069
 beam(Vector3(pipe_x,3.243,.196),Vector3(pipe_x,19.247,.196),.079,BASALT,2,11)
 for k in 6:
  box(pipe_x,3.778+k*2.841,.186,.202,.078,.199,IRON,2)

func basewall(a,b,low):
 var width=b-a
 var x=(a+b)*.5
 plaster(x,(low+7.396)*.5,-.129,width+.011,7.396-low,.188,Color("c4a689"))
 var stone=Color("a49582")
 var limit=3.786
 var rows=ceili((limit-low)/.369)
 var pitch=(limit-low)/rows
 for j in rows:
  var n=maxi(1,roundi(width/.849)+j%2)
  for k in n:
   var t=(k+.5)/n
   var tint=stone.darkened(.009+.128*absf(sin(k*1.41+j*2.35)))
   box(a+width*t,low+(j+.5)*pitch,.014,width/n-.027,pitch-.022,.139,tint)
 if low<.0:
  for tx in [2.216,5.118,8.743]:
   box(tx,2.573,.116,1.235,.863,.111,BASALT)
   box(tx,2.612,.191,1.091,.719,.072,DARK)
   for k in 6:box(tx+(k-2.5)*.167,2.578,.236,.037,.823,.055,IRON,2)
   box(tx,2.108,.178,1.332,.113,.322,ROCK)
 for j in 10:box(x,3.841+j*.35,-.021,width,.022,.069,Color("9d836e"))
 box(x,limit,.036,width,.116,.221,SILL)
 box(x,limit+.078,.083,width,.057,.27,BASALT)
 box(x,limit-.101,.033,width,.083,.167,ROCK)

func bands(round0):
 var end=.14 if round0 else .015
 for r in [[7.275,.152,.178,LIME],[7.389,.106,.287,ROCK],[7.468,.066,.379,BASALT],
           [18.946,.096,.214,LIME],[19.057,.132,.332,BONE],[19.163,.101,.436,LIME],
           [19.261,.099,.498,BASALT]]:
  box(L*.5,r[0],r[2]*.361,L+end,r[1],r[2],r[3])
 if round0:
  plaster(L*.5,19.481,-.042,L+.208,.581,.279,BONE)
  box(L*.5,19.675,.146,L+.31,.157,.451,LIME)
  box(L*.5,19.778,.22,L+.351,.095,.46,BASALT)

func ground_window(x,w,sill):
 var hs=6.743
 var rise=.297
 var h=hs-sill
 var r=w*.5
 var white=Color("eeeae3")
 box(x,.5*(hs+sill),.014,w+.249,h+.116,.151,STUCCO)
 box(x,hs-h*.5,.089,w+.082,h,.077,TERRA.darkened(.367))
 d.box(pt(x,hs-h*.5,.138),Vector3(w-.042,h-.043,.039),d.panes[int(rng.randf()<.164)],f.basis.get_euler().y)
 # The actual head is a shallow segmental arch over three leaves.
 for i in 16:
  var t=(i+.5)/8.-1.
  var height=rise*sqrt(maxf(.0,1.-t*t))
  box(x+r*t,hs+height*.5-.01,.131,w/16.+.001,height+.036,.055,Color("53616a"),2)
 arc(x,hs,.16,r+.081,rise+.103,.058,LIME)
 arc(x,hs,.203,r,rise,.055,white)
 for sign0 in S:
  box(x+sign0*(r+.069),hs-h*.5,.14,.118,h+.052,.182,BONE)
  box(x+sign0*r,hs-h*.5,.216,.095,h+.042,.085,white)
  box(x+sign0*r*.336,hs-h*.5+rise*.451,.217,.092,h+rise*.929,.092,white)
 box(x,sill,.197,w+.114,.104,.138,white)
 box(x,hs-.696,.216,w+.062,.116,.097,white)
 box(x,sill-.095,.16,w+.341,.12,.389,ROCK)
 box(x,sill-.025,.205,w+.447,.071,.396,BASALT)

func gateway(x,r):
 var spring=5.875
 var rise=1.267
 # The jamb returns finish at the original surveyed wall recess.
 for sign0 in S:
  var XX=x+sign0*(r-.06)
  box(XX,4.708,-.253,.189,2.431,.589,STUCCO)
  box(XX,4.74,.043,.125,2.384,.179,LIME)
  box(x+sign0*.824,4.927,-.358,.216,2.38,.122,OAK)
  box(x+sign0*.369,4.981,-.344,.694,2.287,.081,OAK)
  d.box(pt(x+sign0*.369,5.196,-.271),Vector3(.579,1.278,.036),d.glass,f.basis.get_euler().y)
  box(x+sign0*.102,4.917,-.226,.036,.424,.051,GILD,2)
  box(x+sign0*.371,4.213,-.276,.578,.512,.061,WOOD)
 box(x,6.382,-.374,r*1.84,1.191,.094,OAK)
 box(x,6.34,-.291,1.498,.441,.093,BASALT)
 for k in 5:box(x+(k-2)*.247,6.343,-.193,.044,.473,.036,IRON,2)
 for i in 28:
  var u=(i+.5)/14.-1.
  var h=rise*sqrt(maxf(.0,1.-u*u))
  var ceiling=spring+h
  var x0=x+u*r
  box(x0,(ceiling+7.396)*.5,-.206,r/14.+.004,7.396-ceiling,.35,Color("c4a689"))
  box(x0,ceiling-.04,-.207,r/14.+.003,.179,.466,LIME)
 arc(x,spring,.078,r-.055,rise,.085,BONE)
 arc(x,spring,-.216,r-.075,rise-.073,.066,STUCCO)
 for j in 3:
  var y=3.478+j*.118
  box(x,y,-.021-j*.114,1.913,.133,.694-.131*j,SILL)
  box(x,y+.068,-.015-j*.114,1.933,.031,.711-.131*j,ROCK)

func address_panel(x):
 var oxblood=Color("862d27")
 var h=5.394
 box(x,h,.022,1.068,1.169,.101,BASALT)
 for j in 4:
  var y=h+.436-.289*j
  box(x,y,.118,1.035,.261,.098,oxblood)
 for j in 3:
  var text0=["KASA ROLNICZEGO","UBEZPIECZENIA","SPOŁECZNEGO"][j]
  plaque(x,h+.361-.286*j,.169,text0,.071,CASING)
 plaque(x,h-.471,.169,"TARNÓW",.081,CASING)
 box(x,h+.789,.147,.283,.359,.081,oxblood)
 dot(x,h+.794,.191,.104,LIME,.021)
 box(.359,5.612,.151,.51,.282,.076,BONE)
 plaque(.359,5.614,.203,"12",.198,SHADOW)

func rotunda():
 # Surveyed centre of the tiled dome, radius 4.11 m. Main bays lie
 # between narrower full-height piers. Each section meets both jambs.
 var centre=Vector2(92.115,-199.808)
 var points=[LEG[1]]
 for angle in [-1.125,-.537,-.285,.285,.537,1.125]:
  points.append(centre+Vector2(sin(angle),cos(angle))*4.061)
 points.append(LEG[2])
 for i in 7:
  line(points[i],points[i+1])
  var mid=L*.5
  basewall(0.,L,1.462)
  bands(true)
  plaster(mid,13.305,-.097,L+.034,11.946,.202,BONE if i%2 else STUCCO)
  for n in 26:
   box(mid,7.715+n*.433,.012,L-.012,.011,.036,Color("b1a08c"))
  if i%2:
   ground_window(mid,minf(1.803,L-.341),4.217)
   for j in 3:
    var y=9.354+3.954*j
    sash(mid,y,1.514,2.314,true)
    if j<2:medallion(mid,y+2.056,1.547,true,i==3 and j==1)
   if i==5:lamp()
  else:
   pilaster(mid,minf(.497,L*.63),11.713)
   for sign0 in S:
    box(mid+sign0*(mid-.083),13.213,.093,.162,11.574,.141,BONE)
   if i==0 or i==6:
    beam(Vector3(mid,3.126,.167),Vector3(mid,19.614,.167),.071,BASALT,2,9)
 # Low cast guardrail, articulated into swags below the copper shingles.
 var base=Vector3(centre.x,19.954,centre.y)
 var fine=Color("443634")
 for j in 33:
  var alpha=-1.349+2.698*j/32.
  var n=Vector3(sin(alpha),0.,cos(alpha))
  var foot=base+n*4.137
  var peak=foot+Vector3.UP*.583
  m.tube(foot,peak,.019,fine,2,5,true)
  if j%4==0:m.tube(peak,peak+Vector3.UP*.09,.046,fine,2,6,true)
  if j==32:continue
  var n2=Vector3(sin(alpha+2.698/32.),0.,cos(alpha+2.698/32.))
  var next=base+n2*4.137
  for height in [.126,.557]:
   m.tube(foot+Vector3.UP*height,next+Vector3.UP*height,.028,fine,2,5,true)
  var a=.491-.291*sin((j%4)*PI*.25)
  var b=.491-.291*sin(((j+1)%4)*PI*.25)
  m.tube(foot+Vector3.UP*a,next+Vector3.UP*b,.024,fine,2,5,true)
 for r in [[19.881,4.167,.073],[20.026,4.142,.044],[23.654,2.807,.067],[23.752,2.642,.044]]:
  for i in 64:
   var p=Vector3(centre.x,r[0],centre.y)
   var t=i*TAU/64.
   m.tube(p+Vector3(sin(t),0.,cos(t))*r[1],p+Vector3(sin(t+TAU/64.),0.,cos(t+TAU/64.))*r[1],r[2],fine,2,6,true)

func lamp():
 var dark=Color("302c2e")
 var x=L-.065
 box(x,6.249,.106,.133,.673,.181,dark,2)
 beam(Vector3(x,6.381,.113),Vector3(x,6.381,1.03),.033,dark,2,6)
 beam(Vector3(x,5.774,.104),Vector3(x,6.369,.827),.027,dark,2,6)
 var save=f
 f=f*Transform3D(Basis(Vector3.UP,PI*.5),Vector3(x,6.141,.406))
 arc(0.,0.,0.,.156,.25,.021,dark,0.,TAU)
 f=save
 profile(x,6.358,.939,[[0.,.133],[.117,.263],[.241,.077],[.307,.028]],dark,2)
 profile(x,5.72,.939,[[0.,.041],[.106,.201],[.14,.238]],dark,2)
 d.box(pt(x,6.077,.939),Vector3(.283,.435,.291),d.lit,f.basis.get_euler().y)
 for s in S:
  for t in S:box(x+s*.153,6.081,.939+t*.153,.029,.491,.029,dark,2)


# The old 34-step run from walowa_public.py continued across the upper
# level of the square after the surrounding grade was re-surveyed.
# Identify just its two eight-sided rails and the eighteen posts.
func stair_run(world):
 var start=Vector2(97.541,-188.659)
 var end=Vector2(69.669,-214.80)
 var run=start.distance_to(end)
 var u=(end-start)/run
 var used=0
 var objects=world.get_node("Walowa").find_children("Surveyed fixtures and monuments","MeshInstance3D",true,false)
 for obj in objects:
  if not obj.mesh:continue
  var original=obj.mesh
  var garden=terrace_batches(obj,original)
  var output=ArrayMesh.new()
  var count=0
  for i in original.get_surface_count():
   var mat=original.surface_get_material(i)
   var arrays=original.surface_get_arrays(i)
   if i in garden:
    arrays[Mesh.ARRAY_INDEX]=PackedInt32Array([0,0,0])
   if mat and mat.resource_name.to_lower()=="iron":
    var points=arrays[Mesh.ARRAY_VERTEX]
    var indices=arrays[Mesh.ARRAY_INDEX]
    if indices==null or indices.is_empty():indices=PackedInt32Array(range(points.size()))
    var keep=PackedInt32Array()
    for k in range(0,indices.size(),3):
     var match0=true
     for j in 3:
      var p=obj.global_transform*points[indices[k+j]]
      var diff=Vector2(p.x,p.z)-start
      var along=diff.dot(u)
      var gap=absf(absf(diff.dot(u.orthogonal()))-1.12)
      var t=along*34./run-.5
      var extremity=absf(along-.1)<.022 or absf(along-run)<.022
      var column=absf(t-4.*roundf(t*.25))<.033 and t>-.04 and t<32.04
      if gap>.041 or not (extremity or column):
       match0=false
       break
     if match0:count+=1
     else:
      for j in 3:keep.append(indices[k+j])
    arrays[Mesh.ARRAY_INDEX]=keep
   output.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
   output.surface_set_material(i,mat)
  print("TW_W12_RAIL ",obj.name," ",count)
  if count==560:
   obj.mesh=output
   used+=1
 if used==0:
  print("TW_W12_RETAIN ",objects.map(func(node):return str(node.name)).filter(func(name0):return name0.contains("fixture")))
  return
 var previous=Vector3.ZERO
 for i in 12:
  var centre=Vector2(84.24,-198.15).lerp(Vector2(74.7,-207.01),float(i)/11.)
  var x=floorf(centre.x)
  var z=floorf(centre.y)
  var h=lerpf(lerpf(d.height(x,z),d.height(x+1.,z),centre.x-x),lerpf(d.height(x,z+1.),d.height(x+1.,z+1.),centre.x-x),centre.y-z)
  var foot=Vector3(centre.x,h,centre.y)
  var top=foot+Vector3.UP*.94
  m.tube(foot-Vector3.UP*.236,top,.046,IRON,2,8,true)
  m.tube(foot-Vector3.UP*.097,foot+Vector3.UP*.104,.097,BASALT,2,8,true)
  m.tube(top-Vector3.UP*.131,top+Vector3.UP*.045,.064,IRON,2,8,true)
  if i>0:
   var direction=top-previous
   var length0=Vector2(direction.x,direction.z).length()
   var fence=d.barrier((previous+top)*.5-Vector3.UP*.504,Vector3(length0+.007,1.119+absf(direction.y),.11))
   fence.name="Schody_W12_"+str(i)
   fence.rotation.y=atan2(-direction.z,direction.x)
   m.tube(previous,top,.059,IRON,2,8,true)
   m.tube(previous-Vector3.UP*.361,top-Vector3.UP*.361,.026,IRON,2,8,true)
  previous=top

# The four walnut-coloured boxes are the original OSM square furniture.
# Their imported mesh contains 52 spherical hedge leaves and 104 blooms.
# Check every vertex against its box and keep all other material slots.
func terrace_batches(obj,original):
 var lower=INF
 var upper=-INF
 line(Vector2(112.8,-193.8),Vector2(100.,-180.2))
 var inv=f.affine_inverse()*obj.global_transform
 var replace=[]
 for i in original.get_surface_count():
  var mat=original.surface_get_material(i)
  if not mat or mat.resource_name.to_lower() not in ["leaf","petals"]:continue
  var arrays=original.surface_get_arrays(i)
  var count=arrays[Mesh.ARRAY_VERTEX].size()
  var local_low=INF
  var local_high=-INF
  var fits=true
  for v in arrays[Mesh.ARRAY_VERTEX]:
   var q=inv*v
   if q.z<2.77 or q.z>3.317 or q.x<.535 or q.x>17.857:
    fits=false
    break
   local_low=minf(q.y,local_low)
   local_high=maxf(q.y,local_high)
  print("TW_TERRACE_MESH ",mat.resource_name," ",count," bounds ",local_low," ",local_high," matches ",fits)
  if not fits:return []
  if mat.resource_name.to_lower()=="leaf":
   lower=local_low
   upper=local_high
  replace.append(i)
 if replace.size()!=2 or upper-lower<.368 or upper-lower>.39:return []
 var datum=(upper+lower)*.5-.75
 print("TW_TERRACE_PLANTS ",datum)
 rng.seed=673291
 for u in [1.9,5.2,13.65,16.45]:
  m.group="CafeEvergreen"
  box(u,datum+.643,3.027,2.573,.028,.394,Color("3a2c25"))
  for i in 16:
   var offset=rng.randf_range(-.055,.055)
   var start=pt(u-1.206+.159*i,datum+.614,3.027+offset)
   var tip=start+Vector3.UP*rng.randf_range(.115,.262)
   m.tube(start,tip,.008,Color("524432"),1,5,false)
   for j in 17:
    var angle=rng.randf_range(.0,TAU)
    var axis=Vector3(cos(angle),0.,sin(angle))
    var cross_axis=Vector3(-sin(angle),0.,cos(angle))
    var p=start.lerp(tip,rng.randf_range(.283,.982))
    var blade=axis*rng.randf_range(.078,.199)
    var middle=p+blade*.64+Vector3.UP*rng.randf_range(.037,.095)
    var bridge=cross_axis*rng.randf_range(.028,.057)
    var tone=Color("2d4723").lerp(Color("618d41"),rng.randf())
    var end=p+blade+Vector3.UP*rng.randf_range(-.079,.092)
    var normal=Vector3.UP+axis*.227
    m.layer(1).quad(p,middle-bridge,end,middle+bridge,normal,tone)
    m.layer(1).quad(p,middle-bridge,end,middle+bridge,-normal,tone.darkened(.17))
   m.group="CafeBlooms"
   for k in 3:
    var a=i*1.72+k*2.15
    var xdir=Vector3(cos(a),0.,sin(a))
    var head=tip+xdir*rng.randf_range(.058,.136)+Vector3.UP*rng.randf_range(.074,.141)
    m.tube(start.lerp(tip,.826),head,.004,Color("537332"),1,4,false)
    var petals=[Color("e28891"),Color("bb4448"),Color("f1e2d6"),Color("d65c83")][(i/4+int(u))%4]
    var radius=rng.randf_range(.02,.037)
    var nod=(Vector3.UP+xdir*.81).normalized()
    var l1=Vector3(-sin(a),0.,cos(a))
    var l2=nod.cross(l1)
    for n in 6:
     var c=cos(n*PI/3.)
     var s=sin(n*PI/3.)
     var v=(l1*c+l2*s)*radius
     var w=(l2*c-l1*s)*radius*.43
     var centre=head+v*.572
     m.layer(1).quad(head,centre-w,head+v+nod*.009,centre+w,nod,petals)
     m.layer(1).quad(head,centre-w,head+v+nod*.009,centre+w,-nod,petals.darkened(.11))
    m.tube(head,head+nod*.009,.009,GILD,1,6)
   m.group="CafeEvergreen"
 return replace

# Keep the surveyed OSM planting beds, including the two triangular
# fragments between the stair approach and the school. Scatter blades
# only on the part of the survey remaining above the current terrain.
func banks(world):
 var host=world.get_node_or_null("Walowa/Lower square and school street")
 if not host or not host.mesh:return
 rng.seed=173049485
 m.group="StairGarden"
 var amount=0
 for i in host.mesh.get_surface_count():
  var mat=host.mesh.surface_get_material(i)
  if not mat or mat.resource_name.to_lower()!="park grass":continue
  var a=host.mesh.surface_get_arrays(i)
  var indices=a[Mesh.ARRAY_INDEX]
  var pts=a[Mesh.ARRAY_VERTEX]
  if indices==null or indices.is_empty():indices=PackedInt32Array(range(pts.size()))
  for j in range(0,indices.size(),3):
   var p=host.global_transform*pts[indices[j]]
   var q=host.global_transform*pts[indices[j+1]]
   var r=host.global_transform*pts[indices[j+2]]
   var mid=(p+q+r)/3.
   if mid.x<68. or mid.x>94. or mid.z> -184. or mid.z< -211.:continue
   var area=(q-p).cross(r-p).length()*.5
   for k in ceili(7.5*area):
    var w=rng.randf()
    var v=rng.randf()
    if w+v>1.:
     w=1.-w
     v=1.-v
    var centre=p+(q-p)*w+(r-p)*v
    if centre.y+.03<d.height(centre.x,centre.z):continue
    amount+=1
    var brush=Color("465735").lerp(Color("ad9d52"),rng.randf())
    var h=rng.randf_range(.08,.174)
    for n in 8:
     var phi=rng.randf_range(0.,TAU)
     var radial=Vector3(cos(phi),0.,sin(phi))
     var start=centre+radial*rng.randf_range(.0,.11)-Vector3.UP*.021
     var side=Vector3(-sin(phi),0.,cos(phi))*.021
     var top=start+Vector3.UP*h*rng.randf_range(.63,1.08)+radial*rng.randf_range(.027,.091)
     m.layer(1).quad(start-side,start+side,top+side*.093,top-side*.093,radial,brush)
     m.layer(1).quad(start-side,start+side,top+side*.093,top-side*.093,-radial,brush.darkened(.18))
 print("TW_GARDEN_D99D ",amount)
