extends RefCounted

# Street edge 0. Opening ratios from the former Studio Mody shop.
# No tenant sign assumed after the rental listing. The right edge of
# the photo only shows part of the second door. Preserve upper bays.
const OPENINGS=[[1.99,1.81,false],[4.62,1.19,true],[7.24,2.127,false],[9.727,1.213,true]]
const WOOD=Color("4c3028")
const PLINTH=Color("726b69")
const GRANITE=Color("978e87")
const PLASTER=Color("efe3b6")
var d
var f
var angle
var width
var display
var glazing
var sill
var top

func pos(x,y,z):
 return f*Vector3(x,y,z)

func box(x,y,z,w,h,depth,tone):
 d.box(pos(x,y,z),Vector3(w,h,depth),d.plaster,angle,tone)

func solid(x,y,z,w,h,depth):
 d.barrier(pos(x,y,z),Vector3(w,h,depth)).basis=f.basis

func pavement(x,z):
 return preload("res://v660/promenade.gd").floor_sample(d,pos(x,0.,z))

func build(town,origin,axis,front,length,division):
 d=town
 angle=atan2(-axis.z,axis.x)
 f=Transform3D(Basis(Vector3.UP,angle),origin)
 width=length
 display=ShaderMaterial.new()
 display.shader=preload("res://v660/dress_window.gdshader")
 glazing=display.duplicate()
 glazing.set_shader_parameter("glazed",true)
 var street=pavement(4.62,1.307)
 sill=street+.832
 top=sill+2.098
 var low=street-.561
 box(width*.5,(division+low)*.5,.117,width,division-low,.078,PLASTER)
 box(width*.5,(sill+low)*.5,.176,width,sill-low,.091,PLINTH)
 box(width*.5,sill,.197,width,.057,.137,GRANITE)
 for k in 12:
  box((k+.5)*width/12.,(sill+low)*.5,.224,width/12.-.013,sill-low-.049,.018,Color("827b79") if k%3==0 else Color("7c7674"))
 box(width*.5,division-.096,.171,width,.097,.192,Color("f7f2e3"))
 # Light and downpipe stay to the left of the first reveal.
 box(.192,(low+division)*.5,.273,.113,division-low,.129,Color("373537"))
 for v in [sill,top-.178]:box(.192,v,.282,.146,.054,.181,Color("29282a"))
 d.wall_lamp(pos(.458,division-.353,.072),axis,front,angle)
 box(6.734,street+.356,.252,.741,.724,.045,WOOD)
 box(6.734,street+.356,.284,.665,.653,.031,Color("2d2528"))
 for j in OPENINGS.size():
  var row=OPENINGS[j]
  var x=row[0]
  var w=row[1]
  var foot=sill
  var head=top
  if row[2]:
   var count=3 if j==1 else 1
   var grade=pavement(x,.41+.293*count)
   foot=grade+count*.147
   head=top if j==1 else top+.363
   entry(x,w,foot,head,count)
  else:
   shop(x,w)
  var center=pos(x,(head+foot)*.5,.373)
  if d.measuring:d.survey_bays.append(["E093",0,0,j,row[2],center.x,center.z,center.y,w,head-foot])
 if d.measuring or "--spot660" in OS.get_cmdline_user_args():
  print("TW_47_SHOP ",JSON.stringify([width,sill,top,division,OPENINGS]))

func shop(x,w):
 var h=top-sill
 var y=(sill+top)*.5
 box(x,y,.228,w+.104,h+.117,.149,Color("ac987b"))
 box(x,y,.313,w,h,.101,WOOD)
 d.box(pos(x,y,.372),Vector3(w-.132,h-.13,.035),display,angle)
 d.box(pos(x,top-.313,.395),Vector3(w-.132,.475,.024),glazing,angle)
 box(x,top-.564,.408,w-.074,.073,.044,WOOD)
 box(x,sill-.039,.316,w+.126,.062,.227,GRANITE)
 solid(x,y,.298,w,h,.237)

func entry(x,w,foot,head,count):
 var h=head-foot
 var y=(foot+head)*.5
 box(x,y,.229,w+.115,h+.125,.152,Color("ab987e"))
 box(x,y,.321,w,h,.104,WOOD)
 d.box(pos(x,y+.043,.386),Vector3(w-.139,h-.246,.036),glazing,angle)
 box(x,head-.561,.414,w-.071,.074,.042,WOOD)
 box(x,foot+.49,.414,w-.071,.102,.042,WOOD)
 box(x-w*.214,y,.418,.058,h,.067,WOOD)
 box(x-w*.14,foot+1.081,.478,.038,.281,.11,GRANITE)
 solid(x,y,.274,w,h,.198)
 if not d.entrance_points.has("E093"):d.entrance_points["E093"]=[]
 d.entrance_points["E093"].append([pos(x,y,.373),f.basis.z,f.basis.x,h])
 for j in count:
  var lip=foot-.147*j
  var depth=.303*(j+1)
  var span=w+.123+(.303 if j==2 else .019*j)
  var z=.363+depth*.5
  box(x,lip-.249,z,span,.498,depth,PLINTH)
  box(x,lip-.025,z,span+.036,.05,depth+.019,GRANITE)
  solid(x,lip-.249,z,span+.036,.498,depth)
