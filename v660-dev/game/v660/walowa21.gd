extends "res://v660/kreta.gd"

# Front measured between the green No. 19 and No. 23. The two aerial
# images resolve the four bays and parapet but not the current shop signs.
const FACE21=Color("df9d42")
const LINE21=Color("f7ce80")
const SHADE21=Color("ac6637")

func streets(district):
 d=district
 rng.seed=212121
 m.group="Walowa_21_D825"
 grades[m.group]=4.19
 address=21
 plane(Vector2(179.49,-228.54),Vector2(165.76,-223.88))
 wall(19.619,8.371,FACE21,SHADE21)
 var mid=L*.5
 var heads=[.151,.391,.609,.849]
 for t in heads:
  var x=t*L
  var w=1.735
  for k in 3:
   var y=10.154+k*3.455
   box(x,y,.249,w+.432,2.871,.124,SHADE21)
   sash_k(x,y,w,2.421,UMBER,.382)
   step_band(x,y-1.248,.433,w+.408,LINE21)
   if k==2:
    fan_head(x,y+1.184,.489,w*.5,UMBER)
    fan_head(x,y+1.184,.514,w*.5-.103,SLATE,2)
    arc(x,y+1.187,.565,w*.5+.112,w*.5+.119,.089,LINE21)
    box(x,y+1.195,.584,w+.031,.085,.089,UMBER)
    for j in 3:
     var a=PI*(j+1)/4.
     beam(Vector3(x,y+1.204,.571),Vector3(x+.782*cos(a),y+1.204+.782*sin(a),.571),.024,UMBER)
   else:
    step_band(x,y+1.381,.388,w+.471,LINE21)
    box(x,y+1.627,.291,1.467,.407,.066,Color("d48d42"))
    for s in S:dot(x+s*.575,y+1.631,.339,.081,LINE21)
  var base=level(x)
  var top=6.921
  display_light(x,top-.229,.99,3.414,1.013)
  if t>.5 and t<.7:portal(x,2.067,top,.131,1,UMBER,false,.37,true)
  else:
   var h=top-base-.351
   box(x,top-.5*h,.354,2.195,h+.168,.196,UMBER)
   d.box(pt(x,top-.5*h,.482),Vector3(1.982,h,.067),d.panes[0],f.basis.get_euler().y)
   for s in S:box(x+s*.493,top-.5*h,.534,.058,h,.067,UMBER)
   box(x,top-.341,.564,2.067,.079,.081,UMBER)
   box(x,base+.249,.328,2.286,.321,.379,ROCK)
  fan_head(x,top,.521,1.058,UMBER)
  fan_head(x,top,.546,.951,SLATE,2)
  arc(x,top,.612,1.206,1.206,.124,LINE21)
  for j in 5:
   var a=PI*(j+1)/6.
   beam(Vector3(x,top,.592),Vector3(x+.946*cos(a),top+.946*sin(a),.592),.023,UMBER)
  box(x,top,.619,2.162,.099,.098,UMBER)
 for t in [.029,.274,.5,.726,.971]:
  var x=L*t
  var low=level(x)-.54
  box(x,(low+19.414)*.5,.341,.615,19.414-low,.252,LINE21)
  for s in S:box(x+s*.202,13.763,.499,.074,10.496,.07,FACE21)
  for y in [8.207,18.918,19.207]:step_band(x,y,.522,.804,LINE21)
  box(x,low+.556,.434,.751,1.151,.392,ROCK)
 step_band(mid,8.457,.581,L,LINE21)
 step_band(mid,19.443,.574,L,LINE21)
 for j in 47:
  box((j+.5)*L/47.,19.513,.602,.152,.172,.24,SHADE21)
 # Variable-height, closed attic profile over the surveyed roof edge.
 var points=[[0.,19.854],[.118,19.854],[.216,20.023],[.304,20.883],[.404,21.214],[.5,21.531],[.596,21.214],[.696,20.883],[.784,20.023],[.882,19.854],[1.,19.854]]
 for j in range(1,points.size()):
  var x0=points[j-1][0]*L
  var x1=points[j][0]*L
  var y0=points[j-1][1]
  var y1=points[j][1]
  for side in S:
   var z=.143+side*.327
   m.layer(1).quad(pt(x0,19.441,z),pt(x0,y0,z),pt(x1,y1,z),pt(x1,19.441,z),f.basis.z*side,FACE21)
  m.layer(1).quad(pt(x0,y0,-.184),pt(x0,y0,.47),pt(x1,y1,.47),pt(x1,y1,-.184),Vector3.UP,SHADE21)
  for t in [.0,.174]:
   beam(Vector3(x0,y0-t,.504),Vector3(x1,y1-t,.504),.094,UMBER if t==0. else LINE21,1,9)
 for t in [.397,.603]:
  dot(t*L,20.163,.517,.342,LINE21,.116)
  dot(t*L,20.163,.596,.219,UMBER,.072)
 step_band(mid,19.658,.532,L,SHADE21)
 signboard(.505*L,6.446,.644,.413,"21",.164,UMBER,SHELL)
 downpipe(.127,19.521)
 downpipe(L-.331,19.521)
 print("TW660 Walowa21 ",JSON.stringify([snappedf(L,.001),heads.size(),points.size(),21.531]))
 attic_windows()
 install_fronts()


# Existing roof peaks from measured wall vertices. Frame profiles and
# colour are inferred. Do not assign architecture scores from this geometry.
func attic_windows():
 var measured=[[],[]]
 m.group="Legionow_4_D70B"
 grades[m.group]=.3
 plane(Vector2(113.805,-235.988),Vector2(106.585,-253.038))
 for x in [2.68,7.29,11.72,16.23]:
  box(x,17.349,.027,3.349,1.347,.112,Color("d4c7b1"))
  var layer=m.layer(1)
  for s in S:
   var edge=Vector3(x+1.665*s,18.022,.083)
   var apex=Vector3(x,19.745,.083)
   layer.quad(pt(x,18.,.083),pt(x,19.747,.083),pt(x+.058*s,19.705,.083),pt(edge.x,edge.y,.083),f.basis.z,Color("d4c7b1"))
   beam(edge,apex,.109,SLATE,1,7)
   beam(Vector3(x+1.721*s,18.048,.178),Vector3(x,19.838,.178),.064,SHELL,1,7)
  sash_k(x,17.716,1.301,1.627,UMBER,.161)
  measured[0].append(x)
  step_band(x,16.846,.192,1.64,SHELL)
  for s in S:box(x+s*1.526,17.349,.126,.112,1.491,.162,SHELL)
 m.group="Kosciuszki_3_DE09"
 grades[m.group]=-11.25
 plane(Vector2(-467.25,239.77),Vector2(-444.06,238.01))
 for x in [1.98,4.22,7.96,11.59,15.24,19.2,21.48]:
  var y=-.526
  box(x,y,.113,.944,.997,.068,SHELL)
  box(x,y,.169,.829,.906,.074,UMBER)
  d.box(pt(x,y,.227),Vector3(.708,.764,.036),d.panes[0],f.basis.get_euler().y)
  box(x,y,.271,.049,.794,.04,SHELL)
  measured[1].append(x)
  box(x,y-.477,.228,1.016,.087,.237,ROCK)
 # Five independent rays identified a 5.16 m step in the same facade.
 # Render this as the upper part of its wall and cap it with flashing.
 m.group="D677_UpperWall"
 grades[m.group]=-10.85
 plane(Vector2(-431.29,154.07),Vector2(-432.01,148.96))
 var lime_tint=Color("cbb7ad")
 box(.5*L,-1.214,.073,L,2.447,.127,lime_tint)
 for s in S:
  box(.5*L+s*(.5*L-.119),-1.283,.166,.23,2.195,.089,ALMOND)
 for y in [-2.397,-.24]:step_band(.5*L,y,.191,L,ALMOND)
 box(.5*L,-.024,.162,L+.047,.097,.416,SLATE,2,.0116)
 box(.5*L,.041,.161,L+.063,.047,.438,SHELL,1,.0116)
 print("TW660 measured dormer bays ",JSON.stringify(measured))
