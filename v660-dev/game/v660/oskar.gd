extends "res://v660/schody.gd"

# Urszulańska 5. The north entrance and two ribbon-window floors are
# visible in KNC's 2024 photograph of DH Oskar without advertising.
# Keep both surveyed roofs and the original wall650_396 collision.
const CORTEN=Color("b05432")
const GRAPHITE=Color("41444a")
const COAL=Color("25272b")
const ALU=Color("949dab")
const STORE_GLASS=Color("293947")
const PANEL=Color("525760")
const RECESS=Color("191f27")

func streets(district):
 d=district
 rng.seed=560423
 address=5
 m.group="Oskar_5_E86E"
 grades[m.group]=-6.04
 plane(Vector2(-159.19,175.10),Vector2(-183.48,181.17))
 shop()
 plane(Vector2(-155.29,188.08),Vector2(-159.19,175.10))
 sidewall(5.301,true)
 plane(Vector2(-183.48,181.17),Vector2(-179.18,195.57))
 sidewall(5.515,false)
 m.group="Oskar_Rear_D8A3"
 grades[m.group]=-6.359
 plane(Vector2(-150.05,186.51),Vector2(-155.29,188.08))
 sidewall(5.291,false)
 plane(Vector2(-175.14,209.10),Vector2(-146.23,200.28))
 service()
 plane(Vector2(-179.18,195.57),Vector2(-178.21,198.83))
 sidewall(4.365,false)
 plane(Vector2(-178.21,198.83),Vector2(-175.14,209.1))
 sidewall(.875,false)
 plane(Vector2(-146.23,200.28),Vector2(-150.05,186.51))
 # Follow the slope of the rear wing in three measured sections.
 for i in 32:
  var x=L*(i+.5)/32.
  var upper=lerpf(.814,5.295,float(i)/15.) if i<15 else 5.295
  box(x,(upper-7.06)*.5,.111,L/32.+.003,upper+7.06,.166,PANEL)
 install_fronts()

func store_panel(x,y,z,w,b):
 box(x,y,z,w,b,.115,RECESS,2)
 box(x,y,z+.077,w-.126,b-.116,.053,STORE_GLASS if rng.randf()>.42 else Color("374855"),2)
 for s in S:box(x+s*(w*.5-.026),y,z+.111,.052,b,.066,COAL,2)

func sidewall(top,slots):
 box(L*.5,(top-7.231)*.5,.089,L+.016,top+7.231,.154,PANEL if slots else GRAPHITE)
 box(.5*L,top-.061,.135,L+.023,.122,.307,COAL,2)
 var rib_count=ceili(L/1.211)
 for i in rib_count:
  box((i+.5)*L/rib_count,(top-7.115)*.5,.167,.016,top+7.115,.018,COAL,2)
 if slots:
  for floor_y in [-2.633,.753,3.911]:
   for i in 3:store_panel(2.952+i*1.086,floor_y,.207,1.086,.892)
  for j in 17:box(L-1.534,-5.511+j*.276,.193,3.06,.027,.063,COAL,2)

func service():
 box(L*.5,-3.094,.109,L,8.073,.161,GRAPHITE)
 box(.5*L,.886,.193,L+.074,.174,.379,COAL,2)
 for i in 25:
  box((i+.5)*L/25.,-2.821,.209,.037,7.236,.051,PANEL,2)
 for x in [4.689,L*.672]:
  var p=pt(x,0.,.533)
  var low=d.height(p.x,p.z)+.094
  box(x,low+1.598,.243,3.075,3.196,.148,RECESS)
  for i in 22:box(x,low+.087+i*.142,.341,2.822,.122,.082,Color("696e77"),2)
  box(x,low-.159,.432,3.198,.318,.811,ROCK)
  d.barrier(pt(x,low-.159,.432),Vector3(3.198,.318,.811)).basis=f.basis
  box(x,low+3.282,.574,3.552,.126,.877,COAL,2)
  display_light(x,low+2.921,.946,3.593,1.055)
  d.box(pt(x,low+3.171,.757),Vector3(1.11,.073,.071),d.lit,f.basis.get_euler().y)
 d.barrier(pt(.5*L,-3.18,.181),Vector3(L,7.721,.341)).basis=f.basis

func shop():
 # Two adjoining, slightly offset surveyed edges behind one cladding line.
 var centre=L*.546
 var datum=-4.936
 box(L*.5,-.978,.046,L,12.001,.894,GRAPHITE)
 box(L*.5,2.104,.681,L-7.711,5.992,.281,PANEL)
 box(.5*L,-3.975,.518,L,5.93,.246,COAL)
 d.barrier(pt(L*.5,-3.961,.303),Vector3(L,6.14,.694)).basis=f.basis
 for i in 2:
  var upper=1.006+3.187*i
  for j in 4:
   var x=L*[.231,.42,.615,.79][j]
   var count=4 if j in [1,2] else 3
   var w=1.037 if j in [1,2] else .93
   box(x,upper,.842,count*w+.119,1.029,.109,COAL,2)
   for k in count:store_panel(x+w*(k-(count-1)*.5),upper,.896,w,.907)
  box(.5*L,upper-.542,.854,L-7.744,.048,.207,COAL,2)
 for k in 6:box(15.381+k*.657,2.513,.839,.024,2.097,.034,COAL,2)
 # Orange return panels, reveal joints and continuous head over the windows.
 for s in S:
  var x=L*.5+s*(.5*L-1.949)
  box(x,-.205,.528,3.895,11.577,.258,CHERRY)
  for j in 33:
   for k in S:
    box(x+k*.966,-5.788+j*.35,.698,1.909,.333,.145,CORTEN.lightened((j%3)*.008),2)
  box(x+s*1.893,-.206,.062,.133,11.588,1.476,CORTEN,2)
 for i in 19:box((i+.5)*L/19.,-.62,.838,L/19.-.017,.691,.195,CORTEN,2)
 box(L*.5,4.873,.938,L-1.067,.249,.344,COAL,2)
 for i in 4:box(L*.5,5.081+i*.191,.824,L-7.594,.091,.083,ALU,2)
 for i in 6:box(3.854+i*(L-7.708)/5.,5.362,.824,.074,.811,.084,ALU,2)
 plaque(L*.432,2.586,.877,"OSKAR",1.027,Color('c3c4c6'))
 # Large shop windows flank the glass entrance.
 for s in S:
  var edge=centre+s*2.228
  var run=absf((.263 if s<0 else L-.263)-edge)
  var count=5 if s<0 else 4
  for j in count:
   var w=run/count
   var x=edge+s*w*(j+.5)
   box(x,-5.603,.812,w-.014,1.723,.216,CORTEN,2)
   store_panel(x,-2.908,.806,w,3.757)
   box(x,-1.827,.964,w,.068,.074,ALU,2)
   box(x,-4.186,.966,w,.062,.068,ALU,2)
   for stripe in 4:box(x,-3.293+stripe*.104,.957,w-.104,.026,.027,ALU,2)
   box(x+w*.5,-2.808,.956,.062,3.799,.084,ALU,2)
  d.barrier(pt(edge+.5*run*s,-3.917,.834),Vector3(run,5.983,.317)).basis=f.basis
 box(centre,-2.922,.734,4.577,3.974,.261,CORTEN,2)
 for j in 4:
  var x=centre+(j-1.5)*.884
  store_panel(x,datum+1.421,.909,.877,2.842)
  box(x+.421,datum+1.421,1.034,.061,2.862,.093,ALU,2)
  box(x,datum+1.512,1.037,.899,.058,.086,ALU,2)
  if j in [1,2]:box(x+(.296 if j==1 else -.296),datum+1.092,1.125,.057,.695,.064,ALU,2)
 box(centre,datum+2.886,1.004,3.625,.093,.198,ALU,2)
 d.barrier(pt(centre,-3.467,.906),Vector3(4.316,3.947,.314)).basis=f.basis
 canopy(centre,datum)

func canopy(x,base):
 var stair_w=7.188
 for k in 9:
  var reach=1.721+k*.337
  var height=base-.088*k
  var thick=height+6.775
  box(x,height-.5*thick,.451+reach*.5,stair_w,thick,reach,ROCK)
  box(x,height-.028,.456+reach*.5,stair_w+.028,.056,reach+.01,LIME)
  d.barrier(pt(x,height-.5*thick,.456+reach*.5),Vector3(stair_w+.028,thick,reach+.01)).basis=f.basis
 for s in S:
  var side=x+s*3.437
  for j in 5:
   var z=1.821+j*.731
   var foot=base-j*.176
   beam(Vector3(side,foot-.124,z),Vector3(side,foot+.997,z),.042,ALU,2)
  for y in [.34,.631,.967]:
   beam(Vector3(side,base+y,1.821),Vector3(side,base+y-.704,4.745),.037,ALU,2)
  for z in [1.209,3.996]:
   var loc=pt(x+s*3.839,0.,z)
   var bottom=d.height(loc.x,loc.z)-.283
   box(x+s*3.839,(bottom-1.798)*.5,z,.143,-1.798-bottom,.141,COAL,2)
   d.barrier(pt(x+s*3.839,(bottom-1.798)*.5,z),Vector3(.158,-1.798-bottom,.158)).basis=f.basis
 for j in 18:
  var a=-4.479+j*.498
  var b=a+.498
  var l=-1.118-.046*a*a
  var r=-1.118-.046*b*b
  var span=Vector2(.498,r-l)
  box(x+.5*(a+b),.5*(l+r),2.971,span.length()+.017,.066,4.391,PANEL,2,span.angle())
  d.barrier(pt(x+.5*(a+b),.5*(l+r),2.971),Vector3(span.length()+.017,.066,4.391)).basis=f.basis*Basis(Vector3.BACK,span.angle())
  for z in [.814,2.61,4.998]:
   beam(Vector3(x+a,l-.065,z),Vector3(x+b,r-.065,z),.039,COAL,2)
   beam(Vector3(x+a,l-.066,z),Vector3(x+b,r-.285,z),.019,ALU,2)
   beam(Vector3(x+a,l-.285,z),Vector3(x+b,r-.285,z),.024,COAL,2)
   beam(Vector3(x+a,l-.285,z),Vector3(x+b,r-.065,z),.015,ALU,2)
  if j%3==0:beam(Vector3(x+a,l-.064,.814),Vector3(x+a,l-.064,5.013),.045,COAL,2)
 for u in [-1.25,1.25]:
  for z in [1.672,3.892]:
   beam(Vector3(x+u,-1.641,z),Vector3(x+u,-1.18,z),.015,COAL,2)
  d.box(pt(x+u,-1.654,2.78),Vector3(.119,.046,2.689),d.lit,f.basis.get_euler().y)
  display_light(x+u,-1.726,2.552,4.372,.751)

