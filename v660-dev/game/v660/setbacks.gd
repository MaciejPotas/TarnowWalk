extends "res://v660/zydowska.gd"

# Infill elevations with more than one eaves level on the same perimeter
# edge. Derive their vertical offsets from the same datum as the shell.
const SILVER_PLASTER=Color("bebeb0")
const BISCUIT=Color("d6cab7")
const POWDER_ROSE=Color("bd8e7c")
const PORCELAIN=Color("eae4de")
const RAIL=Color("52545b")

func attach(district,code,datum):
 d=district
 address=2
 rng.seed=249165
 m.group="Setback_"+code
 grades[m.group]=datum
 if code=="D656":batorego_five()
 if code=="D4D4":stwosza(datum)
 if code=="CEA8":
  plane(Vector2(-211.,404.88),Vector2(-210.36,389.72))
  upper_face(datum,5,4.79,17.98)
  plane(Vector2(-210.36,389.72),Vector2(-218.06,389.19))
  upper_face(datum,3,4.8,17.9)
 if code=="DBDE":
  # East wall of Sokoła 5 rises to 8.85 m above the surveyed datum.
  plane(Vector2(-776.06,170.11),Vector2(-775.01,159.93))
  box(.5*L,datum+5.643,.091,L,6.214,.168,BISCUIT)
  box(.5*L,datum+8.743,.164,L+.092,.171,.344,RAIL,2)
  step_band(.5*L,datum+5.677,.231,L,ASHLAR_BASE)
  for k in 4:
   for y in [4.123,7.127]:
    plain_sash(L*(k+.5)/4.,datum+y,1.173,1.775,PORCELAIN)
  downpipe(.169,datum+8.763)
 if code=="DC7E":sokola(datum)
 if code=="E9F4":clerestory(datum)
 if code=="E0D1":annex()
 install_fronts()

func stwosza(datum):
 # Wita Stwosza 2, OSM 229326677. The 31 m return begins 1.7 m
 # behind the one-storey frontage. Storey count estimated from GML.
 plane(Vector2(-158.15,395.87),Vector2(-189.28,393.08))
 upper_face(datum,10,4.16,17.01)
 plane(Vector2(-189.28,393.08),Vector2(-189.60,407.79))
 upper_face(datum,4,4.53,17.)
 plane(Vector2(-152.27,394.89),Vector2(-158.06,394.33))
 upper_face(datum,2,4.17,17.03)

func upper_face(datum,count,sill,cap):
 box(L*.5,datum+(sill+cap)*.5,.075,L,cap-sill,.138,BISCUIT)
 box(L*.5,datum+cap-.154,.115,L+.132,.291,.354,RAIL,2)
 box(L*.5,datum+cap+.014,.119,L+.169,.078,.405,IVORY,2)
 box(L*.5,datum+sill+.144,.157,L,.269,.128,SILVER_PLASTER)
 for i in count:
  var x=L*(i+.5)/count
  var band=i in [2,3,7,8] and count==10
  if band:
   box(x,datum+(sill+cap)*.5,.162,L/count-.006,cap-sill-.541,.083,POWDER_ROSE)
  for level_id in 4:
   var y=datum+sill+(level_id+.5)*(cap-sill-.36)/4.
   var w=1.992 if i%3==0 else 1.518
   box(x,y,.228,w+.279,1.863,.136,SILVER_PLASTER)
   box(x,y,.311,w+.085,1.634,.096,PORCELAIN)
   d.box(pt(x,y,.373),Vector3(w-.079,1.502,.033),d.panes[1 if rng.randf()<.158 else 0],f.basis.get_euler().y)
   var panes=3 if w>1.8 else 2
   for k in range(1,panes):box(x+w*(float(k)/panes-.5),y,.41,.071,1.581,.049,PORCELAIN,2)
   box(x,y-.861,.342,w+.254,.074,.354,RAIL,2)
   if band:
    for m_id in 4:box(x,y-.815+.166*m_id,.595,w+.328,.024,.035,RAIL,2)
    for s in S:box(x+s*(w*.5+.132),y-.551,.559,.034,.641,.084,RAIL,2)
 for x in [.193,L-.272]:
  beam(Vector3(x,datum+sill,.355),Vector3(x,datum+cap,.355),.066,RAIL,2)
  for k in 6:box(x,datum+sill+.257+k*2.345,.287,.172,.051,.209,RAIL,2)

func sokola(datum):
 # Sokoła 7, OSM 229322880. Raised middle of the eastern slope.
 plane(Vector2(-776.10,196.23),Vector2(-775.40,190.18))
 box(L*.5,datum+6.864,.081,L,1.454,.139,POWDER_ROSE)
 box(L*.5,datum+6.137,.181,L+.062,.088,.371,RAIL,2)
 for col in 3:
  var x=(col+.5)*L/3.
  plain_sash(x,datum+6.898,1.128,.986,PORCELAIN,.296)
 for k in 3:
  var a=[0.,.917,L-.691,L][k]
  var b=[0.,.917,L-.691,L][k+1]
  var l=[7.47,8.01,8.,7.60][k]
  var r=[7.47,8.01,8.,7.60][k+1]
  var v=Vector2(b-a,r-l)
  box((a+b)*.5,datum+(l+r)*.5,.131,v.length()+.04,.119,.306,RAIL,2,v.angle())
  box((a+b)*.5,datum+(l+r)*.5+.081,.136,v.length()+.04,.051,.341,IVORY,2,v.angle())

func clerestory(datum):
 plane(Vector2(-250.66,452.73),Vector2(-250.7,447.76))
 box(L*.5,datum+4.058,.09,L,2.218,.149,SILVER_PLASTER)
 for k in 19:box((k+.5)*L/19.,datum+4.089,.179,.023,2.099,.044,RAIL,2)
 for j in 3:
  var x=L*(j+.5)/3.
  box(x,datum+4.32,.219,1.445,.824,.127,RAIL)
  for s in S:box(x+s*.343,datum+4.32,.308,.611,.693,.062,Color("3a4a51"),2)
 box(.5*L,datum+5.183,.145,L+.042,.128,.368,RAIL,2)
 box(.5*L,datum+5.271,.157,L+.077,.061,.398,IVORY,2)

func annex():
 # E0D1 has a blind shared wall with E0D2. Access from the west.
 plane(Vector2(-323.69,44.16),Vector2(-322.56,48.40))
 var x=L*.5
 var foot=-9.526
 var head=-7.134
 box(x,-7.989,.091,L,5.646,.171,BISCUIT)
 box(x,-5.398,.169,L+.076,.228,.366,RAIL,2)
 door(x,foot,.262,1.191,head-foot,EBONY)
 d.barrier(pt(x,(head+foot)*.5,.336),Vector3(1.382,head-foot,.292)).basis=f.basis
 for j in 3:
  var top=foot-j*.112
  var depth=.564+.327*j
  box(x,top-.438,.218+depth*.5,1.674,.876,depth,ROCK)
  box(x,top-.033,.234+depth*.5,1.699,.066,depth+.025,LIME)
  d.barrier(pt(x,top-.438,.234+depth*.5),Vector3(1.699,.876,depth+.025)).basis=f.basis
 box(x,head+.169,.675,1.996,.104,1.111,RAIL,2)
 d.box(pt(x,head+.078,.756),Vector3(.653,.047,.097),d.lit,f.basis.get_euler().y)
 display_light(x,head-.126,.933,2.929,.864)
 downpipe(.234,-5.433)

# The photograph of Batorego 3 includes the east edge of number 5.
# Place the curved balcony over the existing openings in district.glb.
func batorego_five():
 plane(Vector2(-65.635,-54.718),Vector2(-49.405,-51.048))
 var zinc=Color("65615a")
 var cream=Color("ddd3b9")
 var iron=Color("343330")
 for i in [13.531,15.342]:
  for y in [15.173]:
   for s in S:box(i+s*.849,y,.135,.071,2.658,.129,cream)
   box(i,y+1.336,.168,1.854,.123,.211,cream)
   box(i,y+1.224,.139,1.661,.088,.071,zinc)
   box(i,y-1.339,.243,1.793,.128,.296,cream)
 # One centred opening per storey below the projecting double balcony.
 for y in [7.05,11.11]:
  box(14.436,y,.284,4.019,3.985,.148,SILVER_PLASTER)
  plain_sash(14.436,y,1.597,2.526,cream,.441)
  for s in S:
   box(14.436+s*.963,y,.416,.109,2.817,.129,cream)
   box(14.436+s*.928,y-1.583,.377,.099,.441,.047,Color("aaa89b"))
  box(14.436,y+1.388,.421,2.066,.143,.174,cream)
 for k in 9:
  box(L-2.161,.809+k*.412,.295,4.225,.381,.168,Color("67483d"))
  box(L-2.161,1.007+k*.412,.362,4.223,.029,.041,cream)
 beam(Vector3(L-.055,.643,.408),Vector3(L-.055,17.274,.408),.087,zinc,2)
 for j in 7:box(L-.055,.861+j*2.559,.334,.189,.062,.197,iron,2)
 var x=14.415
 for k in 24:
  var left=-1.636+3.272*k/24.
  var right=left+3.272/24.
  var mid=(left+right)*.5
  var edge=.659+.814*sqrt(maxf(0.,1.-pow(mid/1.641,2)))
  var depth=edge-.096
  box(x+mid,13.763,.096+depth*.5,.14,.212,depth,cream)
  box(x+mid,13.632,.096+depth*.5,.14,.054,depth,zinc)
  d.barrier(pt(x+mid,13.751,.096+depth*.5),Vector3(.14,.238,depth)).basis=f.basis
  var a=.613+.794*sqrt(maxf(0.,1.-pow(left/1.641,2)))
  var b=.613+.794*sqrt(maxf(0.,1.-pow(right/1.641,2)))
  beam(Vector3(x+left,13.846,a),Vector3(x+left,14.861,a),.019,iron,2)
  for y in [13.984,14.624,14.839]:
   beam(Vector3(x+left,y,a),Vector3(x+right,y,b),.024,iron,2)
 for s in S:
  var u=x+s*1.635
  for k in 4:box(u,14.341,.223+k*.145,.03,1.039,.03,iron,2)
  for y in [13.984,14.624,14.839]:box(u,y,.414,.047,.045,.512,iron,2)
  box(x+s*1.036,13.441,.489,.262,.376,.764,cream)
