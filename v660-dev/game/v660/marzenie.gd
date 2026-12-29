extends "res://v660/zydowska.gd"

# Kino Marzenie. Photographs from the Tarnów municipal site (8 March
# 2019) and the cinema exterior on Bilety24. DB91 has two distinct planes.
const CREAM_RENDER=Color("dfd0b6")
const ROSE_RENDER=Color("bd9984")
const CHAMFER=Color("b49f8c")
const LINE=Color("d7b688")
const STEEL=Color("39383d")

func streets(district):
 d=district
 rng.seed=1913
 address=4
 m.group="Kino_Marzenie_DB91"
 grades[m.group]=-1.875
 plane(Vector2(-108.675,17.522),Vector2(-110.585,7.292))
 var x0=L*.5
 box(x0,3.911,.32,L,12.855,.17,CREAM_RENDER)
 box(x0,.001,.421,L,4.963,.182,ROSE_RENDER)
 # Three timber and glass doorways flanked by four lit programmes.
 for i in 3:
  var x=L*(i+.5)/3.
  portal(x,1.486,1.281,.104,1,Color("754a34"),false,.523,true)
  box(x,1.432,.61,1.872,.197,.327,CHAMFER)
  for y in [4.261,8.057]:
   plain_sash(x,y,1.319,1.739,Color("765841"),.463)
   box(x,y+1.031,.561,1.764,.145,.286,IVORY)
   box(x,y,.591,1.268,.038,.058,LINE)
  box(x,6.167,.451,1.64,1.284,.124,CHAMFER)
  box(x,6.167,.527,1.473,1.105,.075,CREAM_RENDER)
 for i in 4:
  var x=lerpf(.481,L-.481,i/3.)
  box(x,6.06,.478,.806,7.581,.476,CREAM_RENDER)
  for y in [2.361,9.729]:
   box(x,y,.498,.944,.181,.583,IVORY)
   box(x,y+.136,.534,1.049,.095,.624,CHAMFER)
  box(x,2.644,.781,.236,.125,.274,STEEL,2)
  display_light(x,3.25,1.13,4.796,.763)
  poster(x,.064,.677,i)
 for k in 6:
  var x=.31+k*(L-.62)/5.
  beam(Vector3(x,2.024,.57),Vector3(x,2.024,2.082),.048,STEEL,2)
  beam(Vector3(x,2.938,.608),Vector3(x,2.024,2.052),.016,STEEL,2)
 box(x0,2.071,1.237,L+.197,.063,1.724,Color("797978"),2)
 box(x0,2.072,2.111,L+.212,.141,.129,STEEL,2)
 d.barrier(pt(x0,2.071,1.237),Vector3(L+.197,.103,1.724)).basis=f.basis
 step_band(x0,10.156,.681,L+.153,IVORY)
 for k in 64:
  var x=(k+.5)*L/64.
  var h=2.284*(1.-absf(x-x0)/x0)
  box(x,10.161+h*.5,.436,L/64.+.003,h+.073,.162,CREAM_RENDER)
 for s in S:
  var span=Vector2(x0,s*2.284)
  for y in [11.183,11.413]:
   box(x0-s*x0*.5,y,.648,span.length()+.197,.149,.48,IVORY,1,span.angle())
  for j in 9:
   var u=x0+s*(.488+j*.228)
   var v=11.142-.398*j*.228
   dot(u,v,.633,.128 if j<4 else .099,LINE,.127)
   box(u+s*.087,v+.125,.628,.125,.276,.138,IVORY,1,-.739*s)
 dot(x0,11.159,.619,.571,CHAMFER,.172)
 dot(x0,11.159,.718,.461,IVORY,.118)
 for s in S:arc(x0+s*.113,11.245,.849,.084,.093,.027,CHAMFER)
 arc(x0,11.039,.857,.167,.112,.031,CHAMFER,PI,TAU)
 display_light(x0,10.735,1.183,3.17,.54)
 auditorium()
 install_fronts()

func poster(x,y,z,i):
 var hue=[Color("b55c46"),Color("427684"),Color("997945"),Color("576578")][i%4]
 box(x,y,z,1.031,1.536,.142,STEEL,2)
 box(x,y,z+.092,.883,1.398,.041,IVORY)
 box(x,y+.132,z+.125,.792,.932,.029,hue)
 dot(x-.065,y+.242,z+.152,.237,IVORY,.029)
 box(x+.035,y+.047,z+.181,.542,.103,.032,hue.darkened(.44),1,-.552)
 plaque(x,y-.473,z+.164,["ŚWIT","W DRODZE","TARNÓW","KADR"][i%4],.122,EBONY)
 display_light(x,y,z+.247,1.42,.235)

func auditorium():
 plane(Vector2(-110.895,7.362),Vector2(-114.935,-14.108))
 box(L*.5,2.07,.316,L,9.053,.156,ROSE_RENDER)
 box(L*.5,3.984,.408,L,3.763,.111,CREAM_RENDER)
 # Blank upper wall below the roof step. No row of invented storefronts.
 for i in 9:
  var x=(i+.5)*L/9.
  var w=L/9.
  for j in 7:
   box(x,-2.083+j*.631,.436,w-.024,.609,.133,ROSE_RENDER)
  box(x,1.997,.476,w-.057,.551,.194,CHAMFER)
  box(x-w*.5,4.127,.466,.224,3.479,.145,LINE)
  if i in [0,5,7]:portal(x,1.443,1.293,.127,1,Color("715748"),false,.559)
  if i in [2,4]:
   for s in S:poster(x+s*.531,-.201,.637,i+int(s))
 for y in [2.319,5.703,6.298]:step_band(L*.5,y,.561,L+.069,IVORY)
 for x in [.316,13.418,L-.164]:
  beam(Vector3(x,level(x),.704),Vector3(x,6.524,.704),.083,STEEL,2)
 var light=Color(.017,.254,1.)
 for i in 4:
  var x=.873+i*.541
  box(x,4.444,.662,.478,.593,.121,STEEL,2)
  plaque(x,4.444,.751,"KINO"[i],.46,Color(1.7,2.45,3.))
 neon_script()
 for x in [2.017,4.877,7.792,10.581,12.211]:
  var lamp=OmniLight3D.new()
  lamp.position=pt(x,4.,1.129)
  lamp.light_color=light
  lamp.light_energy=2.1
  lamp.omni_range=3.953
  lamp.distance_fade_enabled=true
  lamp.distance_fade_begin=42.
  lamp.distance_fade_length=19.
  d.add_child(lamp)

# The sign is a set of shaped glass tubes. Points describe the centreline,
# interpolated in metres to preserve the loops at grazing angles.
func neon_script():
 var glass=preload("res://v660/models.gd").new()
 glass.group="Marzenie"
 var strokes=[
  [0.,1.4,.15,1.77,.36,1.71,.42,.12,.43,1.4,.67,1.89,.93,1.61,.91,.1,.97,1.45,1.22,1.88,1.45,1.68,1.43,.2,1.58,.08,1.83,.47],
  [1.73,1.35,1.99,1.69,2.38,1.62,2.43,.97,2.32,1.12,1.92,.93,1.78,.41,1.93,.11,2.18,.16,2.41,.84,2.45,.18,2.67,.11,2.89,.62],
  [2.78,1.4,2.95,1.67,3.04,1.54,3.01,.14,3.07,1.35,3.38,1.71,3.64,1.49,3.61,1.11],
  [3.74,1.44,4.,1.69,4.52,1.62,4.16,.85,3.87,.15,4.28,.19,4.69,.13,4.94,.39],
  [5.06,.65,5.51,1.07,5.54,1.59,5.23,1.69,4.99,1.31,5.,.53,5.17,.13,5.52,.11,5.89,.59],
  [5.77,1.32,5.96,1.66,6.09,1.54,6.09,.13,6.13,1.21,6.41,1.68,6.72,1.47,6.71,.39,6.9,.13,7.19,.47],
  [7.28,1.59,7.27,.45,7.44,.14,7.69,.29,7.89,.7],
  [7.19,1.99,7.37,2.09,7.29,2.22,7.16,2.18],
  [7.91,.73,8.35,1.12,8.29,1.57,8.08,1.69,7.83,1.28,7.87,.54,8.09,.14,8.4,.13,8.66,.47]]
 var count=0
 for line in strokes:
  var points=PackedVector3Array()
  for i in range(0,line.size(),2):
   points.append(pt(3.21+line[i]*1.055,2.891+line[i+1]*1.029,.832))
  var start=points[0]
  for j in points.size()-1:
   for k in range(1,8):
    var end=points[j].cubic_interpolate(points[j+1],points[maxi(j-1,0)],points[mini(j+2,points.size()-1)],k/7.)
    glass.tube(start,end,.032,Color.WHITE,1,7,true)
    start=end
    count+=1
 var sign=MeshInstance3D.new()
 sign.name="Neon_Marzenie"
 sign.mesh=glass.bake()["Marzenie"]
 var material=StandardMaterial3D.new()
 material.albedo_color=Color("69ddff")
 material.emission_enabled=true
 material.emission=Color("2ac6ff")
 material.emission_energy_multiplier=4.2
 sign.material_override=material
 sign.visibility_range_end=108.
 d.add_child(sign)
 print("TW660 Marzenie glass ",count)
