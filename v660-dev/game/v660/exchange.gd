extends RefCounted

# Legionów 7a. Seven technical floors, not a residential tower. Structural
# lines are the CityGML DBAC wall endpoints. Roof furniture is indicative.
var d
var lintel
var metal
var stone
var glass
var soil
var painted
var caulk
var weather
var t:Transform3D
var yaw
var width
func wall(a,b):
 var v=b-a
 width=v.length()
 yaw=atan2(-v.y,v.x)
 t=Transform3D(Basis(Vector3.UP,yaw),Vector3(a.x,.214,a.y))
func box(x,y,z,w,h,b,m,r=0.,color=Color.WHITE):
 d.box(t*Vector3(x,y,z),Vector3(w,h,b),m,yaw,color,0.,r)
func band(y,z,h,b,m):
 box(width*.5,y,z,width,h,b,m)
func build(parent):
 d=parent
 lintel=d.material("b2a898",.865)
 metal=d.material("505855",.412,.52)
 stone=d.material("786b62",.82)
 glass=d.material("445661",.239,.31)
 soil=d.material("4e433d",.847)
 painted=d.material("cbc6b8",.887)
 caulk=d.material("958978",.931)
 weather=ShaderMaterial.new()
 weather.shader=preload("res://v660/concrete.gdshader")
 weather.set_shader_parameter("pattern",d.a.detail.fields.powder)
 wall(Vector2(196.95,-315.25),Vector2(160.64,-316.86))
 elevation(true)
 wall(Vector2(159.9,-300.18),Vector2(196.35,-298.55))
 elevation(false)
 service()
 for edge in [[156.89,-312.86,156.59,-306.13],[199.88,-304.4,200.08,-308.85]]:
  wall(Vector2(edge[0],edge[1]),Vector2(edge[2],edge[3]))
  band(19.458,.082,39.082,.139,weather)
  band(38.788,.218,.268,.478,metal)
  band(5.091,.592,.296,1.207,stone)
  for j in 13:
   var y=5.822+2.436*j
   var x=width*.73
   box(x,y,.19,2.528,1.406,.125,painted)
   box(x,y,.264,2.366,1.232,.105,glass)
   for i in [-1,0,1]:box(x+i*.597,y,.358,.059,1.31,.064,metal)
   box(x,y-.685,.263,2.624,.074,.401,metal)
 for edge in [[160.16,-305.97,159.9,-300.18],[196.35,-298.55,196.61,-304.54],[196.66,-309.,196.95,-315.25],[160.64,-316.86,160.47,-312.7]]:
  wall(Vector2(edge[0],edge[1]),Vector2(edge[2],edge[3]))
  band(18.648,.098,37.695,.157,weather)
  for j in 12:band(2.387+2.922*j,.193,.038,.06,caulk)
  for side in [.168,width-.168]:box(side,18.75,.189,.18,37.33,.152,painted)
 equipment()
func elevation(north):
 band(18.76,.062,37.93,.137,weather)
 band(32.488,.146,10.478,.073,lintel)
 band(37.729,.166,.326,.313,metal)
 band(2.,.13,4.533,.189,stone)
 var pitch=(width-4.035)/5.
 for floor_no in 7:
  var y=5.881+4.817*floor_no
  band(y+2.174,.194,.051,.08,caulk)
  for bay in 5:
   var x=3.507+(bay+.5)*pitch
   box(x,y,.188,5.152,2.979,.157,stone)
   box(x,y,.299,5.244,.113,.182,painted)
   for pane in 3:
    var u=x+(pane-1)*1.654
    box(u,y,.329,1.599,2.823,.112,lintel)
    for k in 2:
     var h=y+(k-.5)*1.424
     var light=(bay*113+floor_no*79+pane*119+41*k)%37
     var m=d.panes[1] if light==2 else (glass if light<26 else soil)
     box(u,h,.411,1.444,1.267,.067,m)
     box(u-.302,h,.464,.052,1.305,.047,metal)
     box(u,h+.353,.465,1.469,.048,.045,metal)
     if light%6==4:box(u+.212,h+.456,.502,.872,.344,.028,caulk)
   box(x,y-1.526,.369,5.252,.121,.471,metal)
   if (floor_no+2*bay)%4==2:
    box(x+1.611,y-1.987,.415,.847,.552,.581,painted)
    for i in 7:box(x+1.611,y-2.172+.061*i,.723,.662,.032,.048,metal)
  if floor_no<6:
   box(1.751,y,.237,1.649,3.187,.23,caulk)
   for i in [-1,1]:
    box(1.75+i*.389,y,.383,.684,2.943,.121,glass)
    box(1.75+i*.389,y+.43,.463,.698,.064,.082,lintel)
   box(1.75,y-1.566,.427,1.724,.121,.483,metal)
   if floor_no==0:
    box(1.75,y-1.953,.422,.941,.629,.65,painted)
    for k in 6:box(1.69,y-2.139+k*.074,.756,.557,.032,.06,metal)
 for i in 6:
  var x=3.486+pitch*i
  box(x,19.013,.216,.122,37.14,.137,lintel)
  for j in 14:box(x,1.584+2.556*j,.319,.19,.04,.113,metal)
 for j in 15:
  var x=4.47+j*2.114
  if north and j<3:continue
  box(x,2.769,.248,1.711,1.348,.253,lintel)
  box(x,2.769,.396,1.553,1.213,.081,glass)
  for k in [-1,1]:box(x+.268*k,2.769,.468,.061,1.264,.048,metal)
 if north:
  var g=t*Vector3(6.345,0.,.39)
  var start=d.height(g.x,g.z)-t.origin.y+.038
  box(6.345,start+.036,.744,5.927,.175,1.324,lintel)
  box(6.345,start+1.417,.277,5.75,3.012,.312,metal)
  for k in 5:
   var x=6.345+(k-2)*1.06
   box(x,start+1.439,.462,.98,2.563,.082,d.panes[0])
   box(x,start+1.221,.564,1.034,.112,.082,lintel)
  box(6.345,start+3.103,1.421,7.53,.277,3.04,metal)
  box(6.345,start+2.962,1.463,7.34,.116,2.912,lintel)
  for x in [3.15,9.54]:box(x,start+1.423,2.604,.133,3.142,.133,metal)
func equipment():
 wall(Vector2(159.9,-300.18),Vector2(196.35,-298.55))
 for x in [3.12,12.76,20.84,28.22,34.41]:
  var h=7.6 if x>21. and x<30. else 4.534
  box(x,38.18+h*.5,-8.71,.121,h+1.3,.121,metal)
  for i in [-1,1]:
   box(x+i*.461,38.115+h*.258,-8.72,.078,h*.567,.071,metal,.354*i)
   box(x+i*.427,38.43+h*.706,-8.71,.927,.065,.09,metal)
   box(x+i*.826,38.61+h*.721,-8.71,.319,1.429,.163,painted)
 for x in [5.661,16.481,31.817]:
  box(x,38.49,-4.76,2.341,1.665,2.935,caulk)
  box(x,39.378,-4.76,2.461,.133,3.127,metal)
  for j in 9:box(x,38.407+j*.079,-3.267,1.813,.052,.115,metal)


# Detached service house E813. Roof steps and wall dimensions follow GML.
# The opening layout is provisional until the yard can be seen in a photo.
func service():
 var enamel=d.material("898d8b",.68,.22)
 var vent=d.material("272e2e",.56,.37)
 var render=d.material("c2b9a2",.89)
 for edge in [[177.81,-329.98,198.87,-328.51],[199.52,-337.85,178.47,-339.31],[178.47,-339.31,177.81,-329.98],[198.87,-328.51,199.52,-337.85]]:
  wall(Vector2(edge[0],edge[1]),Vector2(edge[2],edge[3]))
  band(2.5,.04,5.1,.092,render)
  band(.24,.076,.64,.137,stone)
  band(4.98,.11,.136,.185,metal)
  for x in [.24,width-.24]:
   box(x,2.52,.194,.11,5.107,.11,metal)
   for h in [.66,2.3,4.76]:box(x,h,.166,.146,.094,.21,caulk)
  if edge[0]==178.47:
   for x in [2.4,6.17]:
    var w=1.36 if x<4. else 3.64
    box(x,1.77,.139,w+.267,3.54,.169,stone)
    box(x,1.7,.215,w,3.38,.12,enamel)
    box(x,1.7,.286,.043,3.38,.041,vent)
    box(x,3.62,.31,w+.51,.114,.816,metal)
    for i in 12:box(x,.231+i*.252,.308,w-.032,.02,.023,metal)
    for sign_x in [-1,1]:box(x+.127*sign_x,1.23,.371,.038,.39,.098,metal)
  else:
   var n=5 if width>10. else 2
   for i in n:
    var x=width*(i+.5)/n
    box(x,3.34,.138,2.59,1.67,.133,caulk)
    box(x,3.34,.209,2.45,1.52,.119,vent)
    for j in 12:box(x,2.64+.123*j,.283,2.409,.049,.12,enamel)
    box(x,3.34,.356,.072,1.74,.043,metal)

 wall(Vector2(177.81,-329.98),Vector2(198.87,-328.51))
 # Two roof levels above the measured service-house envelope.
 for j in 5:
  var u=width*(j+.5)/5.
  var rise=5.258 if j==0 else 5.84
  box(u,(rise+4.962)*.5,.117,width/5.+.013,rise-4.961,.129,render)
  box(u,rise,.194,width/5.+.021,.117,.186,metal)
 for u in [.047,4.611,21.014]:
  box(u,2.69,.211,.233,5.352,.328,stone)
  box(u,2.738,.427,.123,5.412,.134,metal)
 for part in [[2.391,5.761,5.171],[12.958,6.231,16.76]]:
  d.box(t*Vector3(part[0],part[1]+.081,-4.684),Vector3(part[2],.151,9.98),vent,yaw,Color.WHITE,-.115)
