extends "res://v660/schody.gd"

# Walowa 10. Photos 2 and 14 of the municipal savings bank series.
# Absolute elevations, with the original surveyed wall behind the reveals.
const QUARRY=Color("aa9d87")
const CARVED=Color("ead7b7")
const ZINC10=Color("493c37")
const WOOD10=Color("592823")
const INK10=Color("201b19")

func streets(district):
 d=district
 rng.seed=1870
 m.group="Walowa_10_E167"
 grades[m.group]=-2.48
 # Four faces stepping up to Walowa, each with a separate masonry bond.
 plane(Vector2(51.655,-186.968),Vector2(42.325,-190.608))
 basement(-2.66,2.668,[[5.32,.08,1.35,2.07,0]])
 tablet10(1.71,1.39,.69,1.05)
 tablet10(3.28,1.42,.67,1.)
 pipe10(.16,-1.62)
 plane(Vector2(61.035,-183.798),Vector2(51.755,-187.328))
 basement(-1.77,2.668,[[5.02,.08,1.46,2.09,1]])
 tablet10(2.15,1.36,.74,1.18,CARVED)
 tablet10(7.21,1.55,.91,.85)
 tablet10(8.81,1.54,.55,.88)
 pipe10(.14,-.16)
 plane(Vector2(67.765,-181.688),Vector2(61.135,-184.168))
 basement(-.17,2.84,[[2.21,1.02,1.37,2.34,2],[4.83,.57,1.43,2.34,1]])
 crest10()
 pipe10(.15,1.08)
 plane(Vector2(76.795,-177.788),Vector2(67.655,-181.298))
 basement(1.04,3.027,[[7.99,1.84,1.32,2.76,0]])
 tablet10(6.23,2.45,.49,.33)
 tablet10(3.91,5.48,.89,1.46)
 tablet10(8.265,5.54,1.,1.22,QUARRY)
 plane(Vector2(71.435,-159.898),Vector2(72.565,-162.798))
 mirror_hall(2.38)
 install_fronts()

func basement(bottom,top,holes):
 # Trim each course at the jambs. No triangles across panes or insets.
 var rows=ceili((top-bottom)/.355)
 var pitch=(top-bottom)/rows
 for j in rows:
  var y=top-(j+.5)*pitch
  var x=0.
  var w=.53 if j%2 else 1.07
  while x<L-.001:
   var end=minf(x+w,L)
   if L-end<.22:end=L
   var lo=x
   for hole in holes:
    if y+pitch*.5<=hole[1] or y-pitch*.5>=hole[3]:continue
    var u=hole[0]-hole[2]*.5
    var v=u+hole[2]
    if v<=lo or u>=end:continue
    block10(lo,u,y,pitch)
    lo=maxf(lo,v)
   block10(lo,end,y,pitch)
   x=end
   w=rng.randf_range(.86,1.29)
 for h in holes:opening10(h[0],h[1],h[2],h[3],h[4])
 box(L*.5,top-.051,.091,L,.104,.217,CARVED)
 box(L*.5,top-.134,.093,L,.041,.161,QUARRY.darkened(.21))

func block10(a,b,y,h):
 if b-a<.041:return
 var rock=QUARRY.darkened(rng.randf_range(.01,.165))
 box((a+b)*.5,y,.04,b-a-.007,h-.008,.089,rock.darkened(.24))
 box((a+b)*.5,y,.088,b-a-.033,h-.038,rng.randf_range(.054,.084),rock)

func opening10(x,b,w,t,style):
 var cy=(b+t)*.5
 var height=t-b
 box(x,cy,.027,w,height,.039,INK10 if style==0 else Color("aba48e"))
 for side in [-1,1]:
  box(x+side*(w*.5+.036),cy,.105,.173,height+.42,.233,QUARRY.lightened(.18))
 for yy in [b,t]:
  box(x,yy,.12,w+.27,.151,.269,QUARRY.lightened(.24))
 if style==0:
  for k in range(-3,4):
   box(x+k*w*.119,cy,.126,.024,height,.032,INK10,2)
  for yy in [cy,cy-height*.36,cy+height*.36]:
   box(x,yy,.122,w,.03,.021,ZINC10,2)
  box(x,cy,.074,.061,height,.061,CARVED)
  box(x,cy+.32*height,.07,w,.06,.055,CARVED)
 else:
  box(x,t+.116,.159,w+.42,.089,.37,QUARRY)
  box(x,t+.181,.164,w+.51,.053,.404,ZINC10,2)
  if style==2:
   box(x,t-.36,.063,.409,.4,.06,INK10)
   for k in [-1,0,1]:box(x+k*.108,t-.36,.117,.021,.39,.025,ZINC10,2)

func pipe10(x,b):
 beam(Vector3(x,b,.259),Vector3(x,15.77,.259),.066,ZINC10,2,12)
 for y in range(ceili(b),16,2):
  beam(Vector3(x,y,.259),Vector3(x,y+.068,.259),.08,INK10,2,12)
  box(x,y,.13,.06,.044,.251,ZINC10,2)

func tablet10(x,y,w,h,tone=ZINC10):
 box(x,y,.191,w,h,.073,tone,1)
 for s in [-1,1]:
  box(x+s*(w*.5-.021),y,.234,.025,h-.042,.023,tone.lightened(.19))
  box(x,y+s*(h*.5-.021),.234,w-.042,.025,.023,tone.lightened(.19))
 for i in [-1,1]:
  for j in [-1,1]:dot(x+i*(w*.5-.059),y+j*(h*.5-.055),.236,.017,QUARRY,.015,2)

func crest10():
 var x=L*.5
 for s in [-1,1]:
  beam(Vector3(x,17.78,.11),Vector3(x+s*3.59,16.01,.11),.116,CARVED)
  for i in 6:
   var u=x+s*(.58+i*.317)
   var h=.62-i*.078
   box(u,16.14+h*.32,.139,.118,h,.114,CARVED,1,-s*.85)
   dot(u+s*.175,16.14+h*.61,.162,.09-i*.007,CARVED)
 for j in 3:
  dot(x,16.64,.116+j*.063,.452-.087*j,CARVED if j!=1 else QUARRY,.084)
 for t in [[x,17.76],[.06,16.09],[L-.06,16.09]]:
  box(t[0],t[1]+.101,.054,.4,.214,.35,CARVED)
  for j in range(-2,3):
   box(t[0]+j*.092,t[1]+.462,.061,.092,.66-abs(j)*.103,.21,CARVED,1,-j*.222)

func mirror_hall(x):
 # Original 1.60 m opening, recessed in the centre of the paired piers.
 box(x,5.959,-.224,1.595,3.862,.114,INK10)
 box(x,6.982,-.129,1.56,.078,.147,WOOD10)
 for side in [-1,1]:
  var leaf=x+side*.386
  box(leaf,5.497,-.148,.759,2.896,.071,WOOD10.darkened(.21))
  for limits in [[4.239,4.822],[4.99,6.55],[6.68,6.823]]:
   var y=(limits[0]+limits[1])*.5
   var h=limits[1]-limits[0]
   box(leaf,y,-.089,.507,h,.064,WOOD10)
   for s in [-1,1]:
    box(leaf+s*.279,y,-.059,.047,h+.079,.053,WOOD10.lightened(.086))
    box(leaf,y+s*(h*.5+.019),-.061,.586,.049,.048,WOOD10.lightened(.067))
  dot(leaf,5.583,-.032,.137,WOOD10.darkened(.26),.072)
  for n in 10:
   var a=TAU*n/10.
   dot(leaf+cos(a)*.087,5.583+sin(a)*.087,.005,.031,WOOD10)
  dot(leaf,5.583,.009,.054,WOOD10.lightened(.1))
  box(x+side*.204,7.369,-.068,.048,.719,.055,WOOD10)
  for j in 2:
   var u=x+side*(1.111+j*.569)
   box(u,5.944,.409,.354,3.756,.251,CARVED)
   box(u,4.366,.391,.531,.828,.581,QUARRY.lightened(.226))
   for y in [4.814,4.927,5.014,7.727,8.018]:
    box(u,y,.44,.487,.065,.331,CARVED)
   for i in [-1,0,1]:
    box(u+.126*i,7.867,.544,.064,.276,.104,CARVED,1,-.38*i)
    dot(u+.163*i,7.965,.609,.064,CARVED)
    dot(u+.163*i,7.965,.637,.032,QUARRY)
  box(x+side*.866,5.545,.092,.159,2.95,.294,CARVED)
  for y in [6.931,7.023]:box(x+side*.866,y,.115,.246,.063,.366,CARVED)
 for j in 3:arc(x,7.04,.166+j*.026,.79+j*.051,.766+j*.056,.053,CARVED)
 box(x,7.879,.231,.162,.31,.215,CARVED)
 box(x,8.286,.48,4.08,.427,.437,CARVED)
 for n in range(-20,21):box(x+.099*n,8.524,.671,.061,.118,.139,CARVED)
 for j in 3:box(x,8.617+j*.081,.498,4.296+.179*j,.076,.552+.09*j,CARVED)
 box(x,5.509,-.036,.055,2.864,.091,WOOD10)
 dot(x+.084,5.24,.037,.054,Color("c49f61"),.081,2)
 beam(Vector3(x+.084,5.24,.091),Vector3(x+.236,5.149,.122),.024,Color("c49f61"),2)
 box(x,4.045,-.061,1.624,.069,.5,QUARRY)
 box(x,3.951,.211,1.792,.136,.66,QUARRY)
 box(x,3.841,.452,1.869,.117,.685,QUARRY)
 tablet10(x-2.389,5.838,.771,.294,CARVED)
 plaque(x-2.389,5.838,.241,"SALA LUSTRZANA",.059,INK10)
 tablet10(x+2.529,6.065,.532,.78,CARVED)
 display_light(x,7.31,.84,3.9,.61)
