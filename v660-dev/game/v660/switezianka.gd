extends "res://v660/zydowska.gd"

# Street planes from the Survey tile. References and uncertainties are
# recorded in docs/v660/ITERATIONS.md. Keep the existing pitched roofs.
const BUFF=Color("dfcda8")
const GRAIN=Color("afa08b")
const PEACH=Color("ca947b")
const HONEY=Color("e2ad5b")
const MILK=Color("f1e7d4")
const CHALK=Color("dfdcd6")
const BROWN=Color("47382f")
const TRIM=Color("807771")
var panels=0

func streets(district):
 d=district
 rng.seed=1911
 address=13
 m.group="Sowinskiego_13_D721"
 grades[m.group]=-7.7
 bays()
 address=11
 m.group="Switezianka_11_D722"
 grades[m.group]=-7.56
 villa()
 address=13
 m.group="Bema_13_0F77"
 grades[m.group]=-6.22
 monastery()
 address=14
 m.group="Bema_14_12DA"
 grades[m.group]=-6.64
 crests()
 install_fronts()
 return panels

func parapet(x,y,w,depth,stone):
 var rail=GRAIN if stone else IRON
 var r=.09 if stone else .021
 box(x,y-.125,depth*.5,w+.22,.25,depth+.154,GRAIN)
 box(x,y-.084,depth+.068,w+.26,.093,.132,MILK)
 for s in S:
  box(x+s*w*.5,y+.468,depth,.132 if stone else .063,.937,.146,rail)
  for dy in [.126,.934]:
   box(x+s*w*.5,y+dy,depth*.5,.085,r*1.35,depth,rail)
  for j in 4:box(x+s*w*.5,y+.49,depth*(j+.5)/4.,r,.846,r,rail)
 for dy in [.106,.93]:
  box(x,y+dy,depth,w+.173,r*1.65,r*1.88,rail)
 var n=ceili(w/(.298 if stone else .177))
 for j in n:
  var cx=x+w*((j+.5)/n-.5)
  box(cx,y+.52,depth,r,.822,r,rail)
  if stone:
   for dy in [.289,.718]:box(cx,y+dy,depth,.151,.208,.158,GRAIN)
  elif j%2==0:
   for s in S:box(cx+.08*s,y+.49,depth,.021,.43,.031,IRON,2,.41*s)

func bays():
 plane(Vector2(-221.29,-81.62),Vector2(-219.18,-63.06))
 var mid=L*.5
 wall(9.43,.347,GRAIN,BUFF)
 box(mid,-5.985,.241,L,3.519,.151,Color("c7ab82"))
 for j in 10:box(mid,-3.948+.437*j,.256,L,.021,.019,GRAIN)
 step_band(mid,-3.999,.287,L,GRAIN)
 for j in 5:
  var x=[2.21,6.355,mid,12.31,L-2.21][j]
  if j==2:
   portal(x,1.601,-4.886,.112,1,BROWN)
   for s in S:box(x+1.018*s,-6.137,.348,.329,2.973,.286,MILK)
   box(x,-4.549,.354,2.38,.438,.242,MILK)
   box(x,-4.552,.521,.38,.454,.136,GRAIN)
  elif j==3:
   portal(x,1.58,-4.982,.121,1,WOOD,false,.372,true)
  else:plain_sash(x,-5.969,1.482,1.617,BROWN,.384)
  if j%2==0:
   var b=2.023 if j==2 else 2.409
   plain_sash(x,-2.337,1.641,b,BROWN,.385)
   dot(x,-2.337+b*.5,.416,.812,BROWN,.077)
   arc(x,-2.337+b*.5,.448,.89,.921,.073,GRAIN)
   box(x,-2.337+b*.5,.48,1.563,.091,.092,BROWN)
   if j!=2:parapet(x,-3.653,2.493,1.163,true)
  else:plain_sash(x,-1.89,1.414,2.68,BROWN,.381)
  if j==0 or j==4:
   # Paired projecting bays with narrow lights in the canted cheeks.
   box(x,5.656,.715,3.183,10.451,1.193,GRAIN)
   for s in S:
    var pivot=f
    f=f*Transform3D(Basis(Vector3.UP,s*.815),Vector3(x+s*1.923,0.,.865))
    box(0.,5.616,0.,1.319,10.486,.194,GRAIN)
    for y in [2.756,6.981]:plain_sash(0.,y,.583,2.513,IVORY,.152)
    f=pivot
    for j1 in 2:box(x+s*(.754+j1*.215),.262,.834,.092,.441,1.144,BUFF)
   for y in [2.756,6.981]:
    plain_sash(x,y,1.972,2.676,IVORY if j==4 or y<4. else BROWN,1.402)
    for s in S:box(x+s*.581,y,1.55,.064,2.662,.074,IVORY if j==4 or y<4. else BROWN)
   for y in [9.305,9.534,10.72]:step_band(x,y,1.379,3.436,BUFF)
   panels+=1
  else:
   plain_sash(x,2.152,1.66,3.126,IVORY)
   plain_sash(x,6.428,1.75,3.121,IVORY if j==3 else BROWN)
   if j!=2:parapet(x,4.846,2.892,1.328,false)
 parapet(mid,.471,L-7.498,1.246,true)
 plaque(4.621,-5.683,.398,"13",.245,EBONY)
 panels+=1

func trimmed(x,y,z,w,h,top,wood):
 plain_sash(x,y,w,h,wood,z)
 step_band(x,y-h*.5-.079,z+.055,w+.367,MILK)
 if top:
  arc(x,y+h*.5+.054,z+.097,w*.579,.344,.084,MILK)
  box(x,y+h*.5+.333,z+.165,.267,.218,.153,MILK)
 for side in S:
  box(x+side*(w*.5+.072),y,z+.034,.118,h+.11,.132,MILK)

func villa():
 # Narrow recessed balconies against No. 13. Two pairs of windows in
 # the curved pediment, a recessed stair and the five-sided turret.
 plane(Vector2(-219.18,-63.06),Vector2(-218.51,-53.82))
 wall(2.087,-5.965,PEACH,TRIM)
 for y in [-3.675,.294]:
  plain_sash(1.622,y,1.843,2.686,IVORY)
  parapet(1.618,y-1.397,2.824,1.449,true)
 for j in 2:
  var x=4.972+2.435*j
  for y in [-3.621,.509]:trimmed(x,y,.457,1.585,2.292,true,IVORY if y<0 else BROWN)
  hatch(x,-7.207,-6.472,1.08,true)
  box(x,-1.614,.276,1.93,1.003,.13,Color("b67a62"))
 for x in [3.7,8.52]:
  box(x,-.692,.349,.418,9.25,.408,CHALK)
  for j in 14:box(x,-5.213+j*.641,.593,.463,.069,.086,GRAIN)
  box(x,3.994,.367,.582,.182,.571,BUFF)
  dot(x,3.316,.65,.209,GRAIN)
 box(6.11,2.889,.261,4.314,1.73,.251,PEACH)
 dot(6.11,3.326,.297,1.381,PEACH,.206)
 arc(6.11,3.388,.43,1.526,1.348,.147,CHALK)
 dot(6.11,3.411,.477,.523,MILK)
 dot(6.11,3.411,.517,.382,EBONY)
 box(6.11,3.127,.534,.754,.654,.119,BROWN)
 box(6.11,2.746,.481,1.235,.137,.336,MILK)
 panels+=1
 plane(Vector2(-216.85,-53.93),Vector2(-216.48,-50.35))
 wall(3.289,-5.985,BUFF,GRAIN)
 for j in 11:box(L*.5,-5.635+j*.821,.252,L,.043,.063,PEACH)
 for y in [-3.59,.523]:trimmed(L*.5,y,.377,1.962,2.236,true,IVORY)
 panels+=1
 var ring=[Vector2(-216.48,-50.35),Vector2(-217.18,-49.46),Vector2(-217.09,-48.29),Vector2(-215.78,-47.06),Vector2(-214.86,-47.06),Vector2(-214.16,-47.7)]
 for j in 5:
  plane(ring[j],ring[j+1])
  wall(5.625,-5.993,BUFF,GRAIN,.092)
  for k in 13:box(L*.5,-5.932+.843*k,.191,L+.137,.038,.073,GRAIN)
  for y in [4.685,4.973,5.323]:step_band(L*.5,y,.161,L+.191,MILK)
  if j==2:
   for y in [-3.552,.495]:trimmed(L*.5,y,.269,1.043,2.298,true,BROWN)
   hatch(L*.5,-7.135,-6.512,.74,true)
  for s in S:box(L*.5+s*.265,4.449,.214,.165,.506,.248,CHALK)
  panels+=1
 plane(Vector2(-214.16,-47.7),Vector2(-197.45,-49.11))
 wall(2.239,-5.79,PEACH,TRIM)
 for side in [[0.,4.89,3.592],[8.789,L,3.122]]:
  var width=side[1]-side[0]
  var x=(side[0]+side[1])*.5
  box(x,(side[2]+2.223)*.5,.165,width,side[2]-2.223,.153,PEACH)
  step_band(x,side[2],.269,width,MILK)
 for j in 6:
  var x=[1.639,3.689,6.845,10.038,12.788,15.46][j]
  if j==2:
   portal(x,1.694,-3.675,.483,3,BROWN,true)
   step_band(x,-3.131,.332,2.391,MILK)
  else:
   trimmed(x,-3.584,.368,1.363,2.273,true,IVORY)
   hatch(x,-6.743,-6.172,.933,true)
  trimmed(x,.501,.368,1.386,2.261,true,BROWN)
 for x in [.379,4.861,8.704,L-.36]:
  box(x,-1.39,.327,.352,8.698,.239,MILK)
  for j in 13:box(x,-5.335+.607*j,.465,.35,.035,.055,GRAIN)
 plaque(5.313,-4.669,.449,"11",.203,BROWN)
 panels+=3

func monastery():
 # The measured wall is split at the second window. The entrance
 # belongs to the leftmost bay by the churchyard, not the second plane.
 plane(Vector2(-78.36,219.2),Vector2(-55.21,217.02))
 wall(5.365,-2.208,CHALK,Color("c4bcb4"))
 box(.5*L,-6.221,.218,L,1.581,.146,TRIM)
 for j in 10:box(L*.5,-5.408+.316*j,.252,L,.021,.051,TRIM)
 for y in [-2.143,-1.286,1.987,5.261]:step_band(.5*L,y,.273,L,TRIM if y<0 else MILK)
 for j in 7:
  var x=[1.983,4.935,8.732,12.328,15.731,18.792,21.674][j]
  if j==0:
   portal(x,1.746,-3.149,.365,2,WOOD,true)
   arc(x,-3.326,.519,1.073,.883,.156,MILK)
   for s in S:box(x+s*1.042,-4.586,.473,.167,2.553,.355,MILK)
   box(x,-2.512,.629,.277,.448,.191,MILK)
   box(x+1.754,-3.572,.377,1.06,.448,.083,Color("234783"))
   plaque(x+1.754,-3.56,.428,"13  BEMA",.169,MILK)
  else:
   plain_sash(x,-4.174,1.122,2.087,BROWN,.347)
   for k in 6:box(x+(k-2.5)*.167,-4.174,.531,.023,2.092,.028,IRON,2)
   for k in 4:box(x,-4.946+.506*k,.525,1.144,.027,.039,IRON,2)
  for y in [-.127,3.54]:
   plain_sash(x,y,1.184,2.19,BROWN)
   box(x,y-.391,.45,1.139,.053,.044,BROWN)
   if y>0:step_band(x,y-1.11,.339,1.547,TRIM)
 for x in [.253,6.677,L-.297]:downpipe(x,5.343)

func crests():
 plane(Vector2(-4.65,213.16),Vector2(-24.73,222.35))
 wall(-.252,-3.421,HONEY,BUFF)
 box(L*.5,-6.538,.225,L,1.086,.164,TRIM)
 for x in [6.481,L-6.481]:
  box(x,-1.858,.271,5.201,3.101,.103,BUFF)
 for y in [-3.519,-2.992,-.542]:step_band(L*.5,y,.353,L,MILK)
 for x in [.346,3.769,9.253,L-9.253,L-3.769,L-.346]:
  box(x,-4.813,.369,.593,2.381,.239,HONEY)
  box(x,-3.729,.437,.706,.185,.294,TRIM)
  step_band(x,-3.635,.431,.944,BUFF)
 for j in 7:
  var x=[1.962,5.377,7.953,L*.5,L-7.953,L-5.377,L-1.962][j]
  trimmed(x,-1.833,.419,1.115,1.744,false,MILK)
  if j==3:
   portal(x,2.313,-3.901,.091,1,BROWN)
   box(x,-3.281,.532,3.876,.48,.082,MILK)
   plaque(x,-3.268,.593,"RDN   MAŁOPOLSKA",.214,Color("354c71"))
   plaque(x-1.798,-4.342,.516,"14",.164,EBONY)
   continue
  trimmed(x,-4.979,.376,1.134,1.782,false,MILK)
  for s in S:box(x+s*.287,-4.669,.527,.032,1.118,.042,MILK)
 for s in S:
  var x=L*.5+s*1.139
  dot(x,-1.767,.394,.326,MILK)
  dot(x,-1.767,.437,.226,BUFF if s<0 else GRAIN)
  box(x,-1.979,.414,.406,.406,.079,MILK,1,.785)
  for j in 3:dot(x+.116*(j-1),-1.37-abs(j-1)*.059,.44,.112,MILK)
  for k in S:arc(x+k*.242,-1.873,.486,.103,.154,.034,CHALK)
  box(x,-3.973,.542,.122,.207,.262,IRON,2)
  box(x-s*2.589,-3.301,.581,.224,.19,.248,TRIM,2)
 for x in [.112,L-.138]:downpipe(x,-.238)
 # Roof lantern. Reference photo gives the shape, not its setback.
 var cx=L*.42
 beam(Vector3(cx,1.341,-4.57),Vector3(cx,3.795,-4.57),.158,IRON,2)
 for k in 9:
  var radius=.455*(1.-k*.102)
  beam(Vector3(cx,3.492+k*.103,-4.57),Vector3(cx,3.6+k*.103,-4.57),radius,SLATE,2)
 beam(Vector3(cx,4.389,-4.57),Vector3(cx,5.257,-4.57),.026,IRON,2)
 panels+=1

