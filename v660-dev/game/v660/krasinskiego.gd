extends "res://v660/zydowska.gd"

# Krasińskiego 4. The east and south faces meet at the painted address.
# Five levels at the south end. The measured terrain rises by almost five
# metres towards the north, so apertures are tested at both jambs.
const MINT=Color("acc9ab")
const LINDEN=Color("ced8c3")
const CACAO=Color("987360")
const INK_BLUE=Color("234775")
const VINYL=Color("e0e0d9")

func streets(district):
 d=district
 rng.seed=440058
 address=4
 m.group="Krasinskiego_4_E193"
 grades[m.group]=-11.122
 plane(Vector2(-442.34,209.74),Vector2(-431.35,207.94))
 panel(false,true)
 plane(Vector2(-431.35,207.94),Vector2(-437.44,170.39))
 panel(true,true)
 plane(Vector2(-448.3,172.05),Vector2(-442.34,209.74))
 panel(true,false)
 install_fronts()

func panel(long_side,east):
 var top=4.393 if east else 4.659
 box(.5*L,(top-12.623)*.5,.135,L+.023,top+12.623,.171,LINDEN)
 d.barrier(pt(.5*L,(top-12.623)*.5,.127),Vector3(L,top+12.623,.24)).basis=f.basis
 # Connect the plaster to both surveyed ends of the sloping roof.
 var a=4.754 if !long_side else (4.434 if east else 4.714)
 var b=4.434 if !long_side else (4.394 if east else 4.754)
 var span=Vector2(L,b-a)
 var middle=.5*(a+b)
 var fascia=.411 if !long_side else .212
 box(L*.5,middle-fascia*.5,.252,span.length()+.138,fascia,.375,EBONY,2,span.angle())
 box(L*.5,middle+.032,.263,span.length()+.108,.065,.445,IVORY,2,span.angle())
 # A single level cap above the foundation and a row of basement vents.
 var edge=-10.454
 box(L*.5,(edge-12.677)*.5,.249,L,edge+12.677,.078,CACAO)
 box(L*.5,edge-.025,.27,L,.051,.097,EBONY,2)
 var n=13 if long_side else 3
 for j in n:
  var x=(j+.5)*L/n
  if !east and (absf(x-.315*L)<1.213 or absf(x-.729*L)<1.213):continue
  box(x,edge-.393,.297,.295,.324,.064,EBONY)
  for k in 4:box(x,edge-.506+.074*k,.338,.295,.017,.041,ROCK,2)
 if !long_side:
  box(L*.5,-3.067,.231,2.638,14.772,.079,MINT)
  for k in 5:casement(.5*L,-8.591+k*2.813,.813,1.203)
  return
 for offset in [.315,.729]:
  var x=L*offset
  var foot=level(x)
  box(x,(top+foot)*.5-.16,.234,3.126,top-foot-.032,.082,MINT)
  if !east:
   portal(x,1.741,foot+2.443,.253,2,Color("354837"))
   box(x,foot+2.689,.696,2.648,.107,1.193,ROCK)
   display_light(x,foot+2.548,.793,2.32,.68)
 var locations=[2.984,5.668,8.885,11.971,15.11,18.212,20.981,24.384,27.715,30.591,33.304,35.915]
 for x in locations:
  var floor_y=maxf(level(x-.752),level(x+.752))
  for k in 5:
   var y=-8.766+k*2.821
   if y-.766<floor_y+.813:continue
   if !east and (absf(x-.315*L)<1.056 or absf(x-.729*L)<1.056) and y-.766<floor_y+2.891:continue
   casement(x,y,1.526 if k<4 else 1.429,1.449 if k<4 else 1.183)
 if east:
  plaque(1.163,-8.491,.307,"4",.41,INK_BLUE)
  plaque(1.163,-8.825,.307,"ul. Krasińskiego",.151,INK_BLUE)
 for x in [.167,16.892,L-.296]:downpipe(x,top-.225)

func casement(x,y,w,b):
 box(x,y,.286,w+.175,b+.172,.122,Color("858e79"))
 box(x,y,.348,w,b,.081,VINYL)
 d.box(pt(x,y,.401),Vector3(w-.111,b-.118,.03),d.panes[1 if rng.randf()<.128 else 0],f.basis.get_euler().y)
 if w>1.:
  box(x,y,.434,.084,b,.047,VINYL,2)
 box(x,y-b*.5-.062,.416,w+.148,.061,.261,EBONY,2)
