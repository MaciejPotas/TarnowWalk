extends "res://v660/west.gd"

# Joint street elevation. Coordinates in local metres projected from the
# Rynek 6.0 survey and the shared D7CA cadastral perimeter at Plac Katedralny.
const MORE=[
 [251.793,5.561791,-45.897,17.239340,-2.8043046,"DC2F",16.,8],
 [265.038,5.511772,-50.442,14.003109,-2.8110347,"DC30",13.18,9],
 [278.698,5.466963,-55.31,14.501484,-2.7992552,"D7A7",12.65,10],
 [285.868,5.437454,-58.181,7.723441,-2.7607256,"DDE5",13.05,11],
 [298.425,5.419873,-63.542,13.653519,-2.7380857,"DC61",14.96,12],
 [213.852,7.617201,-118.859,13.351232,.3179609,"D7CF",11.05,22],
 [206.626,7.652229,-116.231,7.689048,.3488154,"D7D0",10.25,23],
 [185.215,7.705097,-109.298,22.504,.313034,"D7CA",14.81,24]]

func district_fronts(district,world):
 d=district
 rng.seed=1196522
 for r in MORE:
  f=Transform3D(Basis(Vector3.UP,r[4]),Vector3(r[0],r[1],r[2]))
  address=r[7]
  L=r[3]
  h=r[6]
  m.group="Rynek_%02d"%address
  grades[m.group]=f.origin.y
  var base=world.get_node("Rynek/Rynek %02d"%address)
  clear_obsolete(base)
  match address:
   8:dom_eight()
   9:efes()
   10:brewery()
   11:damaged_house()
   12:pizzeria()
   22:brick_house()
   23:dumplings()
   24:cathedral_square()
 wekslarska()
 wekslarska_seven()
 rear_house()
 install_fronts()

# For the shared fronts these controls start and end on a surveyed wall.
# The built-in aperture and detail routines retain the street-facing +Z axis.
func wall_field(color:Color,depth=.138):
 box(L*.5,h*.5-.231,depth-.136,L,h+.392,.272,color)
 box(L*.5,.135,depth+.029,L,.868,.121,ROCK)
 rainwater(L-.084)

func attic_pane(x,y,z,w):
 box(x,y,z,w+.14,.507,.126,LIME)
 box(x,y,z+.064,w,.398,.086,STOUT)
 for s in S:box(x+s*w*.216,y,z+.112,w*.37,.294,.037,SLATE)

func brick_house():
 h=9.36
 wall_field(Color("e6cd9f"))
 box(L*.5,6.462,.197,L,3.825,.148,Color("ad7b5f"))
 # Small scale masonry bonds, warm rubbed headers and pale mortar.
 for j in 35:
  var y=4.559+.11*j
  box(L*.5,y,.273,L,.012,.014,LIMESTONE)
  for k in 41:
   var x=L*(k+.227+.51*(j%2))/41.
   box(x,y+.051,.272,.009,.099,.012,LIMESTONE)
   if (j*23+k*5)%9==0 and k>0:
    box(x-.158,y+.056,.278,.303,.092,.012,Color("a3644b").lightened(rng.randf_range(.0,.196)))
 for y in [4.485,8.489]:step_band(L*.5,y,.291,L,LIME)
 var x=L*.5
 for j in 5:
  var u=L*(.108+.198*j)
  sash(u,6.547,1.279,2.117,DARK_OAK,2,false,.381)
  for s in S:
   for t in 5:box(u+.791*s,5.644+.446*t,.452,.191,.421,.139,ROCK)
  box(u,7.823,.453,1.884,.201,.291,LIME)
  box(u,7.814,.518,.179,.335,.167,ROCK)
  if j==2:
   box(u,5.042,.449,1.306,.984,.113,DARK_OAK)
   for s in S:box(u+.306*s,5.096,.528,.513,.801,.093,WOOD)
  if j in [0,4]:
   if j==0:
    # Stone landing, five treads and cast iron rails on the western entrance.
    var rise=.157
    var run=.283
    var top=.849
    door(u,top,.206,1.294,2.671,STOUT)
    for k in 6:
     var depth=.627 if k==0 else run
     var z=.506 if k==0 else .8195+run*(k-.5)
     var y=top-rise*k
     box(u,(y-.236)*.5,z,1.743,y+.236,depth,ROCK)
     box(u,y-.026,z+.021,1.779,.052,depth+.045,LIMESTONE)
     var body=d.barrier(pt(u,(y-.236)*.5,z),Vector3(1.743,y+.236,depth))
     body.basis=f.basis
     body.name="Rynek22Stair"+str(k)
    for side in S:
     var rail=u+side*.783
     for k in 7:
      var z=.376 if k==0 else .766+run*(k-1)
      var y=top-rise*maxi(0,k-1)
      beam(Vector3(rail,y-.034,z),Vector3(rail,y+.891,z),.026,IRON,2)
      if k<6:
       var dy=.0 if k==0 else rise
       var dz=.39 if k==0 else run
       beam(Vector3(rail,y+.881,z),Vector3(rail,y+.881-dy,z+dz),.042,IRON,2)
       beam(Vector3(rail,y+.257,z),Vector3(rail,y+.257-dy,z+dz),.023,IRON,2)
       for offset in [-.116,.116]:
        var at=Vector3(rail,y+.571-.5*dy+offset,z+dz*.5)
        for t in 12:
         var a=t*TAU/12.
         var b=(t+1)*TAU/12.
         beam(at+Vector3(0.,.122*sin(a),.103*cos(a)),at+Vector3(0.,.122*sin(b),.103*cos(b)),.013,IRON,2)
     var guard=d.barrier(pt(rail,.925,1.229),Vector3(.079,1.304,1.843))
     guard.basis=f.basis*Basis(Vector3.RIGHT,atan2(rise,run))
     # A single guard body owns both shapes. The contact must not
     # switch between separate bodies at the upper post.
     guard.name="Rynek22RailWest" if side==1 else "Rynek22RailEast"
     var landing=CollisionShape3D.new()
     landing.shape=BoxShape3D.new()
     landing.shape.size=Vector3(.079,.91,.39)
     landing.transform=guard.transform.affine_inverse()*Transform3D(f.basis,pt(rail,1.30,.571))
     guard.add_child(landing)
   else:
    door(u,.173,.206,1.294,3.113,STOUT)
    for k in 2:
     var depth=.614+k*.314
     var edge=.184-k*.129
     box(u,edge*.5-.154,depth,1.753,edge+.308,.353,ROCK)
     box(u,edge-.022,depth+.026,1.787,.058,.364,LIMESTONE)
     d.barrier(pt(u,edge*.5-.154,depth),Vector3(1.753,edge+.308,.353)).basis=f.basis
   continue
  sash(u,.736,1.034,.756,STOUT,2,false,.185)
  grill(u,.352,.389,1.169,.778)
  box(u,.291,.317,1.381,.111,.378,ROCK)
  sash(u,2.997,1.034,1.344,STOUT,2,false,.185)
  grill(u,2.313,.389,1.169,1.365)
  box(u,1.991,.301,1.586,.303,.351,ROCK)
  for k in 24:
   dot(u+rng.randf_range(-.679,.666),2.182+rng.randf_range(-.071,.068),.395,.078,[PATINA,Color("566939"),Color("334533")][k%3],.168)
 box(x,4.417,.837,2.983,.211,1.318,ROCK)
 grill(x,4.531,1.452,2.884,.986,true)
 for s in S:
  for k in 7:box(x+s*1.43,5.053,.452+.162*k,.039,.94,.037,IRON)
  box(x+s*1.43,5.511,.907,.049,.051,1.147,IRON)
  beam(Vector3(x+s*1.079,3.743,.171),Vector3(x+s*1.079,4.317,1.199),.064,IRON)
 for u in [L*.211,L*.81]:iron_lamp(u,3.09,.698)
 signboard(L-.574,3.54,.271,.348,"22",.125,LIME,DARK)
 # The large central dormer, tiled shoulders and attic lights belong to 22.
 box(x,8.945,-.668,L,.844,1.509,Color("b0765b"))
 for u in [1.435,L-1.426]:attic_pane(u,8.966,.234,1.039)
 for i in 12:
  var depth=.289*i
  var axis=f.basis*Basis(Vector3.RIGHT,.672)
  m.box(pt(x,9.357+.785*depth,.162-depth),Vector3(L,.074,.419),TERRA.darkened(.031*(i%3)),1,0.,axis)
 for j in 68:
  var u=L*(j+.5)/68.
  beam(Vector3(u,9.403,.171),Vector3(u,11.904,-3.015),.025,TERRA)
 x=7.327
 box(x,9.844,.195,8.678,2.697,.59,IVORY)
 for k in 3:
  var u=x+(k-1)*2.693
  sash(u,9.784,1.285,1.543,STOUT,2,false,.594)
 var apex=Vector3(x,13.61,.425)
 for s in S:
  var end=Vector3(x+s*4.378,11.169,.425)
  var mid=Vector3(x,11.127,.425)
  m.layer(1).quad(f*end,f*mid,f*apex,f*(apex+Vector3.RIGHT*.002*s),f.basis.z,LIME)
  beam(end,apex,.112,TERRA)
  m.box(pt(x+s*2.174,12.398,-1.677),Vector3(5.112,.177,4.394),TERRA,1,0.,f.basis*Basis(Vector3.BACK,-s*.51))
  box(x+s*4.268,9.781,-1.164,.132,2.865,3.376,IVORY)
 step_band(x,11.129,.479,8.769,ROCK)
 sash(x,12.125,.997,.797,STOUT,2,false,.579)
 for u in [1.029,L-.739]:
  m.box(pt(u,10.139,-.722),Vector3(1.012,.094,.595),SLATE,1,0.,f.basis*Basis(Vector3.RIGHT,.669))
 # The side wall of 21 projects eight metres in front of this house.
 # Preserve the route beneath the lateral arcade from the market.
 var main=f
 f=Transform3D(Basis(Vector3.UP,-1.24651),Vector3(226.535,7.362,-123.038))
 var span=8.008
 box(span*.5,7.808,.081,span,5.727,.211,IVORY)
 for y in [4.966,9.793,10.421]:step_band(span*.5,y,.198,span,LIME)
 for k in 13:
  var y=5.193+.343*k
  var left=.326 if k%2==0 else .609
  box(left*.5,y,.197,left,.328,.156,ROCK)
  box(span-left*.5,y,.197,left,.328,.156,ROCK)
  box(span*.5,y-.163,.179,span,.012,.038,LIMESTONE)
 for u in [2.993,5.975]:
  sash(u,7.281,.895,1.773,DARK_OAK,2,false,.269)
  step_band(u,8.498,.263,1.387,LIME)
  grill(u,6.359,.482,.996,1.808)
 for k in 4:
  var u=span*(k+.5)/4.
  box(u,11.719,.041,1.944,2.488,.341,Color("d9cdb7"))
  box(u,11.67,.236,1.619,2.237,.116,LIMESTONE)
  box(u,11.627,.303,1.318,1.944,.086,IVORY)
  box(u-.921,11.79,.188,.161,2.497,.251,LIME)
 step_band(span*.5,12.933,.233,span,LIME)
 f=main
 
func dumplings():
 wall_field(Color("e6dfce"))
 for y in [4.12,8.685,9.991]:step_band(L*.5,y,.195,L,LIME)
 for i in 3:
  var x=L*(.167+i*.333)
  sash(x,6.569,1.303,1.829,DARK_OAK,2,false,.199)
  box(x,5.501,.371,1.681,.136,.346,DARK)
  step_band(x,7.822,.198,1.864,LIME)
  for j in 3:
   var u=x+(j-1)*.434
   attic_pane(u,9.331,.21,.305)
 door(L*.166,.086,.221,1.386,2.746,STOUT)
 box(L*.166,.093,.494,1.692,.171,.623,ROCK)
 var x=L*.649
 # Glazed window with a lit counter and hand-thrown dishes behind
 # the menu boards. Do not mask the display with a second metal sheet.
 box(x,1.561,.187,4.469,2.274,.095,STOUT)
 box(x,.559,.353,4.498,.398,.365,WOOD)
 box(x,2.584,.368,4.494,.203,.396,DARK_OAK)
 for side in S:box(x+side*2.166,1.579,.39,.148,2.072,.369,WOOD)
 var yaw=f.basis.get_euler().y
 d.box(pt(x,2.452,.371),Vector3(4.187,.036,.113),d.lit,yaw)
 for side in S:
  var lamp=OmniLight3D.new()
  lamp.position=pt(x+side*1.24,2.208,.439)
  lamp.light_color=Color("ffcc94")
  lamp.omni_range=1.71
  lamp.light_energy=1.83
  lamp.distance_fade_enabled=true
  lamp.distance_fade_begin=27.
  lamp.distance_fade_length=19.
  d.add_child(lamp)
 awning(x,3.491,4.767,1.097,Color("353843"),.411)
 plaque(x,2.989,1.195,"PIEROGARNIA",.162,LIME)
 for k in 3:
  var u=x+(k-1)*1.408
  d.box(pt(u,1.616,.263),Vector3(1.364,1.842,.023),d.panes[1],yaw)
  box(u,.829,.383,1.393,.082,.232,WOOD)
  for j in 3:
   var px=u+.423*(j-1)
   profile(px,.872,.38,[[0.,.061],[.022,.088],[.101,.146],[.118,.145],[.127,.128]],IVORY)
   profile(px,.978,.38,[[.0,.141],[.019,.148]],PATINA)
   for k2 in 3:
    dot(px+(k2-1)*.061,1.006,.392,.041,OCHRE,.107)
  for side in S:
   beam(Vector3(u+.216*side,2.089,.597),Vector3(u+.216*side,2.411,.573),.009,GILD,2)
  box(u+.672,1.648,.559,.067,2.023,.081,STOUT)
  box(u,2.396,.563,1.378,.083,.061,STOUT)
  box(u,1.724,.577,.688,.824,.055,Color("744f32"))
  box(u,1.724,.609,.647,.777,.021,Color("28312b"))
  plaque(u,1.921,.638,["PIEROGI","MENU","ZUPY"][k],.092,IVORY)
  for j in 4:
   box(u,1.795-.102*j,.632,.459-.04*((k+j)%3),.011,.011,LIME)
 # Gray seam roof following the survey rise over the first 9.2 m.
 var left=Vector3(0.,10.244,.073)
 var right=Vector3(L,10.244,.073)
 var rear_l=Vector3(.442,12.582,-9.327)
 var rear_r=Vector3(8.421,12.582,-9.126)
 m.layer(1).quad(f*left,f*right,f*rear_r,f*rear_l,f.basis*Vector3(0.,.968,.239),Color("504640"))
 for j in 18:
  var v=j/17.
  beam(left.lerp(right,v),rear_l.lerp(rear_r,v),.019,Color("3c3431"),1,6)
 for u in [1.712,5.934]:
  box(u,11.181,-2.469,1.297,1.252,1.837,LIME)
  attic_pane(u,11.407,-1.509,.852)
  for side in S:
   var lo=Vector3(u+side*.742,11.799,-1.448)
   var hi=Vector3(u,12.261,-1.448)
   m.layer(1).quad(f*lo,pt(u,11.799,-1.448),f*hi,f*(hi+Vector3.RIGHT*.001*side),f.basis.z,LIME)
   m.box(pt(u+.359*side,12.031,-2.731),Vector3(.899,.077,2.743),SLATE,1,0.,f.basis*Basis(Vector3.BACK,-side*.559))
   beam(lo,hi,.047,IVORY)
 for s in S:
  var u=x+s*2.206
  box(u,.328,.714,.572,.739,.692,STOUT)
  profile(u,.619,.737,[[0.,.28],[.31,.389],[.72,.303],[1.312,.113],[1.479,.009]],Color("425234"))
  box(u,.348,1.061,.47,.379,.049,ROCK)
 signboard(.381,3.364,.217,.289,"23",.124,LIME,STOUT)
 for j in 34:
  var u=L*(j+.5)/34.
  box(u,9.805,.257,.117,.127,.148,ROCK)

func cathedral_square():
 # The main elevation crosses the division between two legacy meshes:
 # A483, 11.91 m on the west, and Rynek 24, 10.60 m on the east.
 var main=f
 chapter_front([.101,.258,.431,.621,.851],true)
 # Folded metal seams, rising to the shared roof ridge.
 for k in 46:
  var u=L*(k+.5)/46.
  var pos=pt(u,16.196,-3.881)
  m.box(pos,Vector3(L/46.+.006,.095,9.011),Color("865048").lightened(.011*(k%3)),1,0.,f.basis*Basis(Vector3.RIGHT,.331))
  beam(Vector3(u-L/92.,14.793,.386),Vector3(u-L/92.,17.69,-8.133),.026,Color("78463b"))
 for r in [[180.994,-122.534,185.216,-109.3,4],[180.476,-127.458,180.994,-122.534,1],[181.277,-141.004,180.476,-127.458,4]]:
  var delta=Vector2(r[2]-r[0],r[3]-r[1])
  L=delta.length()
  f=Transform3D(Basis(Vector3.UP,atan2(-delta.y,delta.x)),Vector3(r[0],main.origin.y,r[1]))
  var axes=[]
  for i in r[4]:axes.append((i+.5)/r[4])
  episcopal_front(3 if r[1]<-140. else (1 if r[4]==1 else 2),r[4]==1)
 f=main
 
func episcopal_front(count,central):
 # The west face bends at both edges of the projecting entrance.
 # The plinth and the ashlar bands follow each angle of the survey.
 var stone=Color("836955")
 var ochre=Color("dbab55")
 wall_field(Color("e6cd9e"),.345)
 box(L*.5,3.966,.34,L,9.015,.15,stone.darkened(.24))
 for row in 24:
  var y=-.336+row*.372
  var x0=0.
  var pitch=L/ceili(L/1.118)
  for col in ceili(L/1.118)+1:
   var stop=minf(L,(col+1.-.5*(row%2))*pitch)
   if stop-x0<.022:break
   var shade=stone.darkened(.019*((row*13+col*7)%5))
   box((x0+stop)*.5,y,.41,stop-x0-.012,.316,.172,shade)
   box((x0+stop)*.5,y+.148,.479,stop-x0-.014,.019,.058,shade.lightened(.139))
   x0=stop
 for y in [.438,4.311,8.576,14.301,14.575]:
  step_band(L*.5,y,.516,L,ROCK if y<8. else LIME)
 for k in int(L/.258):
  box(.154+.258*k,14.076,.542,.122,.167,.218,ROCK)
 for i in count:
  var x=(i+.5)*L/count
  if central:
   door(x,-.071,.562,1.764,3.281,WOOD)
   for s in S:
    box(x+s*1.082,1.569,.651,.261,3.511,.342,ROCK)
    box(x+s*1.086,3.233,.764,.343,.193,.513,LIME)
   box(x,3.489,.753,2.669,.259,.637,LIME)
   box(x,.063,.862,2.793,.193,1.01,ROCK)
   display_light(x,3.546,1.148,4.382,1.554)
   signboard(x+1.623,2.699,.568,.349,"1",.141,LIME,STOUT)
  elif count==2:
   # The two tall openings south of the central balcony are glazed doors.
   var foot=d.height(pt(x,0.,.923).x,pt(x,0.,.923).z)-f.origin.y+.094
   var tall=3.157-foot
   door(x,foot,.567,1.571,tall,STOUT)
   for side in S:
    var leaf=x+.389*side
    box(leaf,foot+tall*.642,.792,.601,tall*.564,.075,SLATE)
    box(leaf,foot+tall*.792,.842,.617,.061,.041,WOOD)
    box(leaf,foot+tall*.64,.842,.046,tall*.562,.046,WOOD)
    box(x+side*.126,foot+1.123,.864,.043,.382,.083,GILD)
   box(x,foot-.088,.733,2.009,.193,.812,LIMESTONE)
   step_band(x,3.327,.65,2.081,ROCK)
  else:
   sash(x,1.852,1.133,2.133,WOOD,3,false,.565)
   grill(x,.806,.783,1.249,2.047)
  sash(x,6.277,1.449,2.305,WOOD,3,false,.603)
  for s in S:box(x+s*.864,6.271,.593,.137,2.591,.168,ROCK)
  box(x,7.597,.627,1.914,.097,.225,ROCK)
  if central:continue
  if count==2:
   glass_arch(x,9.77,.487,1.46,3.118,WOOD)
   step_band(x,9.839,.566,1.992,ROCK)
   for j in 17:
    var u=x+(j-8)*.104
    box(u,10.252,.922,.027,.819,.029,IRON,2)
    if j%2==1:arc(u,10.256,.932,.088,.203,.013,IRON,.0,TAU)
   box(x,10.691,.922,1.798,.046,.069,IRON,2)
  else:
   sash(x,11.377,1.549,2.493,WOOD,3,false,.527)
   step_band(x,12.855,.588,2.241,ROCK)
   box(x,9.914,.533,1.971,.344,.133,LIME)
 for i in range(count+1):
  var u=clampf(i*L/count,.201,L-.201)
  box(u,11.357,.498,.257,5.464,.167,LIME)
  for y in [8.829,13.858]:step_band(u,y,.571,.447,ROCK)
 d.barrier(pt(L*.5,1.665,.214),Vector3(L,4.367,.769)).basis=f.basis
 if not central:return
 var center=L*.5
 box(center,11.412,.571,L-.477,5.631,.315,ochre)
 glass_arch(center,9.019,.829,1.614,3.862,WOOD)
 box(center,13.339,.809,.41,.474,.311,LIME)
 relief(center,13.473,1.006,.169,ROCK)
 for s in S:
  var x=center+s*(L*.5-.286)
  box(x,8.712,.943,.78,.449,.986,LIME)
  step_band(x,8.924,1.024,.795,ROCK)
  profile(x,9.074,.943,[[0.,.376],[.117,.391],[.188,.286],[.316,.257],[4.436,.216],[4.617,.317],[4.722,.361]],ROCK)
  step_band(x,13.887,.972,.804,LIME)
  box(x,8.287,.813,.621,.294,.746,ROCK)
  var u=center+s*.886
  for j in 8:box(u,8.117+.103*j,.861+.053*j,.343,.115,.532+j*.124,ROCK)
  beam(Vector3(u,8.107,.688),Vector3(u,8.921,2.026),.089,IRON)
  box(center+s*1.217,9.536,.935,.053,1.019,.796,IRON,2)
 # Radial stone treads with a forged half-round guardrail.
 for i in 32:
  var a=PI*i/32.
  var b=PI*(i+1)/32.
  var lo=Vector3(center,8.889,.937)
  var pa=lo+Vector3(1.218*cos(a),0.,1.218*sin(a))
  var pb=lo+Vector3(1.218*cos(b),0.,1.218*sin(b))
  var up=Vector3.UP*.174
  m.layer(1).quad(f*pa,f*pb,f*(pb+up),f*(pa+up),f.basis*Vector3(cos(a),0.,sin(a)),ROCK)
  m.layer(1).quad(f*(lo+up),f*(pa+up),f*(pb+up),f*(lo+up),Vector3.UP,LIME)
  m.layer(1).quad(f*lo,f*pa,f*pb,f*lo,Vector3.DOWN,ROCK)
  for y in [.207,.393,1.134,1.218]:beam(pa+Vector3.UP*y,pb+Vector3.UP*y,.027,IRON,2)
  beam(pa+up,pa+Vector3.UP*1.223,.022,IRON,2)
  if i%2==0:
   var mid=pa+Vector3.UP*.769
   var tangent=Vector3(-sin(a),0.,cos(a))
   for side in S:
    var edge=mid+tangent*(side*.103)
    beam(mid+Vector3.UP*.322,edge,.015,IRON,2)
    beam(edge,mid-Vector3.UP*.322,.015,IRON,2)
 for y in [14.282,14.472,14.696]:step_band(center,y,.827,L+.348,LIME)
 box(center,15.038,.534,L+.286,.674,.786,ochre)
 step_band(center,15.429,.723,L+.421,ROCK)
 box(center,16.269,.451,2.942,1.663,.931,ochre)
 dot(center,16.886,.449,1.466,ochre,.921)
 arc(center,16.886,.957,1.474,1.467,.121,LIME)
 dot(center,16.897,.927,.568,LIME,.128)
 relief(center,16.897,1.041,.497,ROCK)
 for s in S:
  box(center+s*1.35,16.193,.916,.188,1.564,.219,LIME)
  arc(center+s*1.772,15.955,.806,.361,.401,.079,ROCK,.0,TAU)
  urn(center+s*2.087,15.512,.767,.731)

func chapter_front(axes,front):
 wall_field(Color("ebdebd"),.339)
 for y in [4.514,8.493,14.538]:step_band(L*.5,y,.439,L,LIME)
 for i in int(L/.258):
  box(.147+i*.258,14.212,.427,.139,.174,.198,ROCK)
 for i in axes.size():
  var x=axes[i]*L
  var pair=front and i==4
  if pair:
   box(x,6.528,.422,3.079,3.764,.181,Color("ddc7a6"))
   for k in 9:box(x,4.672+.439*k,.526,3.079,.024,.048,LIMESTONE)
  sash(x,6.568,1.587 if pair else 1.173,2.273,WOOD,3,false,.564)
  box(x,7.883,.659,.284,.426,.169,LIME)
  if pair:box(x,7.967,.604,2.401,.211,.242,ROCK)
  if front:
   box(x,5.374,.636,1.926,.117,.459,ROCK)
   for s in S:box(x+s*.637,5.146,.568,.161,.355,.315,ROCK)
   if not pair:
    for s in S:box(x+s*.724,6.536,.612,.123,2.19,.175,LIMESTONE)
   for k in ([-.836,.836] if pair else [0.]):
    box(x+k,9.882,.621,1.802,.126,.347,SLATE)
    for s in S:
     box(x+k+s*.679,11.027,.641,.12,2.131,.186,LIMESTONE)
     box(x+k+s*.676,12.091,.661,.221,.109,.254,ROCK)
  for k in ([-.836,.836] if pair else [0.]):
   glass_arch(x+k,10.082,.515,1.294,2.971,WOOD)
  if i==0 or (not front and i==2):
   door(x,.026,.419,1.342,2.985,DARK_OAK)
   box(x,.016,.837,1.664,.297,.721,ROCK)
  elif pair:
   display(x,.41,1.921,2.551,.443)
  else:
   sash(x,1.699,1.118,1.965,WOOD,3,false,.559)
   grill(x,.744,.764,1.172,1.938)
 if front:
  var head=L*.101
  display_light(head,2.922,1.034,3.498,1.284)
  for s in S:
   box(head+s*.934,1.506,.493,.211,3.18,.236,ROCK)
   box(head+s*.949,2.892,.607,.337,.148,.299,LIME)
  step_band(head,3.207,.543,2.347,ROCK)
  relief(head,3.59,.563,.216,LIME)
  box(head+1.153,1.839,.561,.264,.441,.122,STOUT)
  for j in 5:dot(head+1.153,1.68+.073*j,.631,.027,GILD)
  signboard(.636,3.569,.512,.41,"1",.137,BLUE,LIME)
  for u in [L*.319,L*.741]:iron_lamp(u,3.052,1.037)
  for j in 10:box(L*.5,4.699+.374*j,.349,L,.013,.024,Color("bdad97"))
  signboard(1.369,4.114,.621,1.936,"PLAC KATEDRALNY",.117,BLUE,IVORY)
  box(head,1.844,.666,1.24,2.032,.053,Color("552d18"))
  for s in S:
   var px=head+.297*s
   for k in 3:
    var yy=1.169+k*.682
    box(px,yy,.719,.511,.612,.059,Color("381d17"))
    box(px,yy,.756,.419,.516,.039,Color("683522"))
    box(px,yy,.785,.353,.441,.037,Color("4a251b"))
    relief(px,yy,.809,.116,Color("7e4830"))
   box(head+s*.093,1.436,.853,.038,.257,.081,GILD)
  box(head,2.993,.614,1.55,.085,.213,WOOD)
  for j in 17:
   var u=(j+.5)*L/17.
   if absf(u-head)<1.324:continue
   box(u,.238,.529,L/17.-.022,.572,.148,Color("b9a489").darkened((j%5)*.021))
  for j in 5:
   box(.187,.752+.629*j,.457,.347,.586,.133,ROCK)
  for u in [4.862,11.331,15.763]:
   box(u,.371,.623,1.002,.306,.093,ROCK)
   for k in 6:box(u,.247+.047*k,.689,.914,.02,.048,IRON)
  for u in [L*.258,L*.431,L*.621]:
   box(u,2.837,.544,1.616,.128,.306,ROCK)
   box(u,2.952,.538,1.527,.103,.247,IVORY)
   box(u,2.861,.678,.219,.381,.149,LIME)
   for s in S:
    box(u+.672*s,1.754,.503,.171,2.051,.15,LIMESTONE)
  var lamp=OmniLight3D.new()
  lamp.position=pt(head,3.257,1.018)
  lamp.light_color=Color("f7c187")
  lamp.light_energy=.744
  lamp.omni_range=3.739
  lamp.distance_fade_enabled=true
  lamp.distance_fade_begin=27.
  d.add_child(lamp)


# Field references Rynek w Tarnowie - 001, Kamienica Rynek 9,
# Kamienica Rynek 10 - 1, Kamienica Rynek 11, Kamienica przy Rynku 12.
func fluted_trim(x,y,z,w,shape):
 var band=Color("dfd0ba")
 step_band(x,y,z,w,band)
 if shape==1:
  for s in S:
   beam(Vector3(x+s*w*.51,y+.091,z+.18),Vector3(x,y+.657,z+.18),.081,LIME)
   beam(Vector3(x+s*w*.504,y+.152,z+.179),Vector3(x,y+.718,z+.179),.039,ROCK)
 elif shape==2:
  arc(x,y+.036,z+.177,w*.49,.478,.074,LIME)
  arc(x,y+.036,z+.177,w*.498,.566,.037,ROCK)
 else:
  box(x,y+.128,z+.144,w+.066,.071,.336,Color("764f41"))

func ashlar_edges(from_y,to_y):
 var num=int((to_y-from_y)/.319)
 var pitch=(to_y-from_y)/num
 for k in num:
  var y=from_y+(k+.5)*pitch
  var w=(.583 if k%2==0 else .409) if address==12 else (.497 if k%2==0 else .334)
  for s in S:box(L*.5+s*(L*.5-w*.5),y,.184,w,pitch-.017,.161,IVORY)

func dom_eight():
 wall_field(Color("dfdaca"))
 box(L*.5,2.067,.184,L,5.2,.093,OCHRE)
 step_band(L*.5,4.608,.254,L,LIME)
 step_band(L*.5,15.791,.156,L,LIME)
 for i in 6:
  var x=L*[.057,.225,.382,.557,.718,.884][i]
  for y in [7.616,12.734]:
   sash(x,y,1.249,2.434,STOUT,2,false,.22)
   box(x,y+.532,.369,1.231,.117,.086,DARK_OAK)
   box(x,y-1.304,.219,1.788,.132,.411,ROCK)
  for s in S:
   box(x+s*.724,7.621,.302,.173,2.381,.237,ROCK)
   box(x+s*.711,8.739,.346,.262,.256,.29,LIME)
  fluted_trim(x,9.149,.226,2.214 if i==3 else 1.827,1 if i==3 else 0)
  if i==3:
   var a=Vector3(x-1.159,9.276,.292)
   var b=a+Vector3.RIGHT*2.318
   var peak=Vector3(x,9.883,.292)
   m.layer(1).quad(f*a,f*b,f*peak,f*(peak-Vector3.RIGHT*.001),f.basis.z,Color("af997f"))
   relief(x,9.433,.317,.114,LIME)
 for j in 12:
  var u=L*(j+.5)/12.
  box(u,5.19,.189,L/12.-.039,.909,.291,IVORY)
  box(u,5.192,.353,L/12.-.219,.646,.077,ROCK)
  box(u,5.192,.401,L/12.-.317,.523,.056,LIME)
 step_band(L*.5,5.843,.266,L,ROCK)
 door(L*.569,.007,.217,1.921,2.798,Color("7c4037"),true)
 door(L*.829,.012,.209,1.041,2.646,WOOD)
 display(L*.739,.251,1.545,2.119,.6)
 display(L*.927,.255,1.269,2.523,.312)
 display(L*.154,.262,1.993,2.516,.395)
 for vendor in [[L*.154,.262,1.993,.395],[L*.739,.251,1.545,.6],[L*.927,.255,1.269,.312]]:
  var center=vendor[0]
  var depth=vendor[1]+.259
  for k in 3:
   var y=vendor[3]+.215+k*.538
   for j in 9:
    var u=center+(j-4)*vendor[2]*.092
    if (k+int(center))%3==j/3:
     if j%3==1:
      for row in 5:
       var length=vendor[2]*.236-.017*(row%3)
       box(u,y+.028+.048*row,depth-.046,length,.046,.066,[BRICK,DARK_OAK,PATINA][row%3])
       box(u+.009,y+.028+.048*row,depth-.009,length-.072,.029,.009,LIME)
     continue
    var thick=vendor[2]*rng.randf_range(.047,.079)
    var extent=rng.randf_range(.187,.36)
    var cover=[GILD,BRICK,PATINA,ROCK,Color("755a43"),Color("ac9f5b")][(j+4*k)%6]
    box(u,y+extent*.5,depth-.041,thick,extent,.052,cover)
    box(u,y+extent*.673,depth-.011,thick*.721,.024,.004,LIME)
    if j%2==0:
     for line in [.15,.88]:
      box(u,y+extent*line,depth-.011,thick*.938,.008,.006,GILD)
   d.box(pt(center,y+.379,depth-.034),Vector3(vendor[2]*.861,.021,.029),d.lit,f.basis.get_euler().y)
  var light=OmniLight3D.new()
  light.position=pt(center,1.797,.676)
  light.omni_range=2.327
  light.light_color=Color("fddcac")
  light.light_energy=.518
  d.add_child(light)
 signboard(L*.154,3.257,.302,2.295,"ANTYKWARIAT",.164,Color("385346"),LIME)
 signboard(L*.413,3.67,.285,.317,"8",.118,LIME,STOUT)
 box(L*.358,.637,.281,1.367,.811,.197,DARK_OAK)
 for k in 6:box(L*.358,.389+k*.084,.384,1.142,.022,.023,SLATE)
 for k in 3:
  var x=L*[.278,.626,.892][k]
  box(x,17.987,-3.11,.787,4.412,.857,Color("945342"))
  for i in 23:
   box(x,17.153+.131*i,-3.11,.791,.014,.864,Color("ce9d79"))
  box(x,20.233,-3.11,.946,.148,1.018,ROCK)
  for s in S:beam(Vector3(x+s*.203,20.294,-3.11),Vector3(x+s*.203,20.608,-3.11),.144,SLATE)
 
func efes():
 h=15.769
 wall_field(Color("e6c578"))
 ashlar_edges(.33,15.45)
 step_band(L*.5,4.128,.175,L,ROCK)
 step_band(L*.5,15.594,.261,L,IVORY)
 for k in 6:box(L*.5,.485+k*.492,.159,L,.027,.063,Color("b78f52"))
 for s in S:
  box(L*.5+s*(L*.5-.087),14.33,-2.116,.162,2.911,4.264,Color("d4b674"))
  var u=L*.5+s*1.464
  box(u,9.804,.221,.573,11.226,.183,LIME)
  box(u,14.794,.303,.635,.089,.224,ROCK)
  step_band(u,15.454,.294,.671,LIME)
 for i in 5:
  var x=L*[.102,.267,.50,.733,.898][i]
  sash(x,9.962,1.183,1.861,DARK_OAK,3,false,.208)
  sash(x,6.214,1.193,1.909,DARK_OAK,2,false,.22)
  fluted_trim(x,7.793,.189,1.803,1 if i==2 else 2)
  if i==2:
   sash(x,13.933,1.192,1.791,STOUT,3,false,.231)
   box(x,4.885,.263,1.261,1.138,.117,DARK_OAK)
   box(x,4.169,.703,2.261,.216,1.131,LIME)
   grill(x,4.281,1.195,2.116,1.018,true)
   for s in S:
    box(x+1.037*s,5.277,.742,.051,.041,1.001,IRON)
    for k in 6:box(x+1.037*s,4.723,.367+.133*k,.031,.961,.033,IRON)
   continue
  sash(x,1.777,1.136,1.957,STOUT,2,false,.218)
  box(x,13.928,.222,1.448,2.127,.19,LIME)
  box(x,13.928,.324,1.264,1.925,.063,ROCK)
  box(x,13.928,.381,1.172,1.831,.087,Color("e0c589"))
  grill(x,5.271,.525,1.873,.23)
  for k in 6:
   var u=x-.556+.221*k
   profile(u,4.294,.213,[[0.,.093],[.097,.071],[.317,.052],[.481,.097],[.624,.069],[.688,.038],[.757,.082]],LIME)
  for s in S:box(x+s*.714,4.705,.248,.18,.779,.182,LIME)
 for s in S:
  var u=L*.5+s*4.477
  for k in 11:
   var x=u+(k-5)*.428
   profile(x,15.735,.129,[[.0,.173],[.1,.138],[.38,.068],[.704,.148],[.846,.138],[1.053,.066],[1.141,.163]],IVORY)
  step_band(u,16.983,.155,5.082,LIME)
  box(L*.5+s*(L*.5-.236),16.282,.111,.402,1.311,.439,IVORY)
 for u in [.391,L*.5,L-.391]:
  box(u,17.233,.143,.568,.334,.628,LIMESTONE)
  urn(u,17.39,.119,1.79)
 var x=L*.5
 for j in 25:
  var a=PI*j/25.
  var b=PI*(j+1)/25.
  var aa=Vector3(x+2.688*cos(a),15.674+1.324*sin(a),.219)
  var bb=Vector3(x+2.688*cos(b),15.674+1.324*sin(b),.219)
  m.layer(1).quad(f*aa,f*bb,pt(bb.x,15.667,.219),pt(aa.x,15.667,.219),f.basis.z,Color("e6c578"))
 arc(x,15.673,.241,2.69,1.328,.115,LIME)
 arc(x,15.667,.156,2.782,1.402,.071,ROCK)
 door(x,.012,.206,1.966,2.338,STOUT,true)
 box(x+1.718,2.061,.278,.879,.662,.094,IRON)
 relief(x+1.721,2.611,.34,.155,IRON)
 signboard(x+1.281,3.151,.214,.329,"9",.134,LIME,STOUT)
 plaque(L*.189,3.672,.335,"E F E S",.411,Color("480904"))
 plaque(L*.189,3.221,.337,"K E B A B",.309,Color("520d06"))
 rainwater(.115)
 
func brewery():
 wall_field(Color("e5d19f"))
 for y in [4.127,8.237,12.506]:step_band(L*.5,y,.195,L,LIME)
 var positions=[.129,.431,.68,.863]
 for i in 4:
  var x=L*positions[i]
  for y in [6.127,10.288]:
   sash(x,y,1.246,1.921,DARK_OAK,3 if y>8 else 2,false,.214)
   box(x,y+.38,.36,1.176,.099,.085,DARK_OAK)
   box(x,y-1.097,.313,1.828,.14,.338,ROCK)
   if y>8.:step_band(x,y+1.221,.221,1.661,LIME)
  if i!=2:
   box(x,4.596,.232,1.663,.751,.145,IVORY)
   box(x,4.593,.314,1.314,.448,.081,ROCK)
   box(x,4.591,.359,1.198,.361,.056,LIME)
  else:
   box(x,4.71,.283,1.212,1.115,.126,DARK_OAK)
   box(x,4.164,.68,2.182,.147,1.167,ROCK)
   grill(x,4.207,1.173,2.066,1.118,true)
   for s in S:
    box(x+1.024*s,5.33,.719,.049,.043,1.013,IRON)
    for j in 7:box(x+1.024*s,4.771,.283+j*.139,.027,1.101,.031,IRON)
   signboard(x,4.658,1.194,1.551,"NOT",.213,BLUE,LIME)
  if i==1:
   door(x,.018,.213,2.187,2.246,STOUT,true)
  else:sash(x,1.719,1.131,1.996,DARK_OAK,2,false,.233)
 for k in 6:box(L*.5,.407+k*.593,.165,L,.019,.058,Color("bfad84"))
 plaque(L*.431,3.819,.227,"D O M",.256,IRON)
 plaque(L*.431,3.514,.221,"TECHNIKA",.157,IRON)
 plaque(L*.771,3.735,.332,"BROWAR",.446,Color("221411"))
 plaque(L*.771,3.374,.329,"T A R N O W S K I",.157,Color("24140c"))
 signboard(3.981,3.028,.266,.354,"10",.137,LIME,DARK)
 signboard(1.957,3.58,.289,2.097,"BROWAR",.178,Color("261d18"),IVORY)
 for u in [4.768,7.764]:
  box(u,2.294,.282,.431,.505,.127,IRON)
  box(u,2.294,.355,.388,.445,.051,GILD)
  plaque(u,2.302,.406,"NOT",.083,IRON)
 for u in [1.971,9.87,12.554]:
  beam(Vector3(u-1.057,3.063,.348),Vector3(u+1.057,3.063,.348),.071,Color("56624c"),1,16)
  for s in S:box(u+1.051*s,3.032,.294,.116,.216,.306,IRON)
 rainwater(.094)
 # In winter the canopy is furled. Leave the gate and its sightline clear.
 for x in [1.341,3.666,9.486,12.337]:
  var p=Vector3(x,.026,1.802)
  var offset=.136*sin(x*3.)
  beam(p,p+Vector3.UP*.731,.039,IRON)
  beam(p+Vector3.UP*.711,p+Vector3.UP*.796,.454,STOUT,1,16)
  for s in S:
   var chair_z=1.811+s*offset
   box(x+s*.616,.459,chair_z,.382,.072,.401,WOOD)
   box(x+s*.776,.678,chair_z,.041,.457,.411,WOOD)
   for k in S:
    for side in S:box(x+s*.616+k*.155,.244,chair_z+side*.146,.029,.44,.03,IRON)
  d.barrier(pt(x,.391,1.811),Vector3(1.67,.767,.691)).basis=f.basis
  if x in [1.341,12.337]:
   box(x,.119,2.657,.527,.145,.534,ASH)
   box(x,1.638,2.657,.062,3.041,.061,IRON)
   profile(x,1.022,2.657,[[0.,.267],[.676,.181],[.743,.216],[1.854,.083],[2.011,.019]],IVORY)
   profile(x,1.732,2.657,[[0.,.192],[.071,.188]],ROCK)
   for j in 13:
    var a=TAU*j/13.+x
    var u=Vector3(cos(a),0.,sin(a))
    var o=Vector3(x,1.022,2.657)
    var c=Color("beb5a4") if j%3 else LIME
    beam(o+u*.269,o+u*.19+Vector3.UP*.681,.016,c)
    beam(o+u*.211+Vector3.UP*.747,o+u*.091+Vector3.UP*1.828,.014,c)
   profile(x,3.017,2.657,[[0.,.061],[.117,.044],[.155,.017]],GILD,2)
   d.barrier(pt(x,1.479,2.657),Vector3(.289,2.957,.287)).basis=f.basis


func damaged_house():
 wall_field(Color("b59d7b"))
 box(L*.5,2.025,.171,L,4.817,.144,Color("c4a878"))
 box(L*.5,10.597,.155,L,4.307,.104,Color("a99d85"))
 for j in 10:box(L*.5,4.593+j*.382,.153,L,.033,.049,Color("655440"))
 for y in [3.51,8.483,12.827]:step_band(L*.5,y,.162,L,LIMESTONE)
 # Delamination follows streaks below sills, along the side and above the base.
 for patch in [[.38,4.53,.39,.983],[1.774,7.558,.642,.956],[3.3,8.907,.22,1.724],[5.886,11.996,.529,.592],[7.172,11.244,.425,.965],[4.937,6.279,.528,1.924],[5.973,5.095,.865,.437],[.584,10.62,.31,1.966],[2.619,10.233,.482,1.111],[4.914,9.854,.404,.737],[7.19,7.387,.433,1.122],[3.092,5.309,.793,.879],[3.145,2.233,.451,1.236],[6.359,1.676,1.11,1.463],[5.983,.32,1.291,.613],[2.639,.327,1.619,.296],[.427,.991,.33,.768]]:
  var x=patch[0]
  var y=patch[1]
  for k in 79:
   var u=clampf(x+rng.randf_range(-.79,.786)*patch[2],.067,L-.076)
   var v=y+rng.randf_range(-.926,.919)*patch[3]
   var w=rng.randf_range(.032,.197)
   var c=Color("694938").lightened(rng.randf_range(.034,.359)) if y>8 else Color("8c7d68").lightened(rng.randf_range(.0,.351))
   if y<.7:c=c.darkened(.411)
   var angle=rng.randf_range(-.49,.491)
   var z=.253+.00037*k
   var center=pt(u,v,z)
   # Broken mineral edges. Each chip has a recessed dark core and a
   # discontinuous, lighter lime rim following the same fracture.
   var rx=w*(.58+.28*sin(k))
   var ry=w*(.3+.16*cos(k*3.1))
   var theta=angle
   var start=Vector3(rx,0.,0.)
   for j in 7:
    var t=theta+TAU*(j+1)/7.
    var tip=Vector3(rx*cos(t),ry*sin(t),0.)*(.83+.24*sin(j*14.39+k))
    if j==6:tip=Vector3(rx,0.,0.)
    var q=f.basis*start
    var r=f.basis*tip
    m.layer(1).quad(center+q,center+r,center+r*.709,center+q*.711,f.basis.z,c.lightened(.162))
    m.layer(1).quad(center+q*.711,center+r*.709,center,center+q*.002,f.basis.z,c.darkened(.13))
    start=tip
   if k%11==0:beam(Vector3(u,v,.279),Vector3(u+.017,v-.234,.279),.006,c)
 for k in 3:
  var x=L*(.197+k*.309)
  box(x,10.512,.279,1.722,3.407,.121,Color("5a554a"))
  box(x,11.876,.339,1.177,.401,.139,LIMESTONE)
  for y in [6.231,10.491]:
   var z=.412 if y>8 else .261
   var frame=STOUT if y>8 else WOOD
   box(x,y,z,1.437,2.119,.083,ROCK)
   box(x,y,z+.064,1.277,1.987,.107,frame)
   d.box(pt(x,y,z+.131),Vector3(1.126,1.863,.054),d.panes[0],f.basis.get_euler().y)
   box(x,y,z+.154,.08,1.946,.069,frame)
   box(x,y+.371,z+.149,1.137,.079,.087,frame)
   box(x,y-.994,z+.142,1.416,.093,.198,frame)
 for row in [[.542,8.284,1.],[7.117,9.338,-1.],[3.527,3.319,.68],[1.505,9.436,-.279]]:
  var p=Vector3(row[0],row[1],.296)
  for j in 24:
   var q=p+Vector3(row[2]*rng.randf_range(-.034,.112),-.09,.0)
   beam(p,q,.009,Color("57483a"),1,6)
   if j%5==1:beam(p,p+Vector3(-.141,-.102,.0),.005,STOUT,1,6)
   p=q
 door(L*.203,.032,.311,1.795,2.321,Color("753d28"))
 box(L*.203,2.849,.366,1.751,.756,.121,DARK_OAK)
 for i in 4:
  for j in 2:box(L*.203-.644+.434*i,2.648+.348*j,.452,.373,.319,.043,SLATE)
 sash(L*.627,2.108,1.389,2.186,DARK_OAK,2,false,.319)
 grill(L*.627,.976,.508,1.457,2.214)
 for k in 6:
  var x=L*.627-.621+k*.238
  for s in S:beam(Vector3(x-s*.092,1.079,.545),Vector3(x+s*.092,3.116,.545),.013,IRON,2)
 signboard(2.812,2.997,.324,.377,"11",.119,LIME,DARK)
 box(2.921,.33,.364,.401,.496,.185,Color("caa24d"))
 box(3.616,.213,.376,.469,.404,.157,DARK)
 box(7.121,.483,.367,.639,.712,.194,ROCK)
 
func pizzeria():
 wall_field(Color("e5ddc8"))
 box(L*.5,1.923,.156,L,4.614,.126,Color("e5af55"))
 for i in 10:box(L*.5,.596+i*.356,.218,L,.017,.041,Color("926d3b"))
 for y in [4.19,9.389,14.735]:step_band(L*.5,y,.209,L,LIME)
 ashlar_edges(4.278,14.48)
 for i in 4:
  var x=L*[.157,.357,.597,.846][i]
  for y in [6.682,11.979]:
   sash(x,y,1.155,2.294,IVORY,2,false,.247)
   box(x,y+.433,.386,1.157,.079,.077,LIME)
  if i in [1,2]:
   var width=1.347 if i==1 else 1.568
   display(x,.262,width,2.197,.842)
   box(x,3.361,.304,width+.28,.487,.127,Color("dea251"))
   for s in S:box(x+s*.216,3.356,.391,.021,.485,.039,Color("9d713e"),1,s*-.193)
   display_light(x,2.756,.864,2.643,1.219)
   signboard(x,2.193,.569,1.064,"Retro Pizza",.123,DARK_OAK,LIME)
 var x=L*.846
 door(x,.039,.266,2.591,2.362,STOUT)
 box(x,2.668,.341,2.574,.786,.118,DARK_OAK)
 arc(x,2.858,.469,1.419,.621,.134,IRON)
 for s in S:
  box(x+s*1.437,1.409,.406,.273,3.023,.266,IRON)
  box(x+s*1.432,.291,.486,.361,.648,.39,SLATE)
  d.box(pt(x+s*.613,1.66,.541),Vector3(1.021,1.797,.084),d.panes[1],f.basis.get_euler().y)
  box(x+s*.584,2.861,.492,.996,.372,.087,SLATE)
  box(x+s*.104,1.412,.637,.043,.423,.047,GILD)
  box(x+s*.802,1.83,.601,.359,.541,.057,Color("3d2922"))
  box(x+s*.802,1.829,.639,.302,.487,.025,Color("28312b"))
  plaque(x+s*.802,1.939,.668,"MENU" if s<0 else "PIZZA",.057,IVORY)
  for q in 5:box(x+s*.802,1.844-.048*q,.658,.218-.028*(q%3),.011,.012,LIME)
  for i in 2:
   var u=x+s*(1.312-.066*i)
   dot(u,2.597,.609,.056,ROCK)
 for i in 24:
  var a=PI*i/24.
  var b=PI*(i+1)/24.
  var p=Vector3(x+1.418*cos(a),2.858+.614*sin(a),.419)
  var q=Vector3(x+1.418*cos(b),2.858+.614*sin(b),.419)
  m.layer(1).quad(f*p,f*q,pt(q.x,2.849,.419),pt(p.x,2.849,.419),f.basis.z,Color("3b424d"))
  if i%4==0:beam(Vector3(x,2.854,.453),p+Vector3.BACK*.041,.021,IRON)
 box(x,2.855,.543,2.669,.42,.092,DARK_OAK)
 plaque(x,2.864,.597,"Retro Pizza",.188,IVORY)
 for u in [L*.35,L*.592]:
  box(u,.459,.667,1.625,.241,.414,Color("634938"))
  for k in 32:
   var p=Vector3(u+rng.randf_range(-.739,.739),.508,.659)
   beam(p,p+Vector3(.048,rng.randf_range(.119,.328),rng.randf_range(-.117,.181)),.051,[PATINA,Color("334533"),Color("3c5626")][k%3])
 signboard(L*.712,3.097,.292,.378,"12",.143,LIME,STOUT)
 box(L*.658,3.102,.282,.287,.298,.092,STOUT)
 for i in 6:box(L*.658,2.992+.044*i,.343,.285,.017,.024,SLATE)
 box(x+1.556,.726,.674,.401,.501,.11,Color("d4ad3e"))
 box(x+1.557,.725,.732,.141,.096,.018,ROCK)
 standing_lamp(L*.807,2.273)
 for u in [4.041,8.448,10.667]:
  box(u,17.661,-4.158,.469,3.766,.641,Color("92473c"))
  box(u,19.551,-4.158,.507,.121,.691,Color("683026"))
 rainwater(.776)
 # Corner facing the short access street.
 var corner=Vector2(298.425-304.566,46.077-63.542)
 f=Transform3D(Basis(Vector3.UP,atan2(-corner.y,corner.x)),Vector3(304.566,5.419873,-46.077))
 L=corner.length()
 wall_field(Color("d8cbb1"),.229)
 for y in [4.19,9.389,14.735]:step_band(L*.5,y,.273,L,LIME)
 for k in 4:
  var u=L*(k+.537)/4.
  for y in [6.682,11.979]:sash(u,y,1.155,2.294,IVORY,2,false,.314)
  if k==1:
   door(u,.186,.335,1.51,2.756,STOUT)
  else:
   sash(u,1.89,1.234,1.569,WOOD,2,false,.335)
   grill(u,1.079,.514,1.331,1.61)
  box(u,2.983,.336,1.583,.149,.174,ROCK)
 for i in 9:box(L*.5,.596+i*.356,.251,L,.016,.042,LIMESTONE)
 signboard(L-1.621,3.664,.331,2.097,"WEKSLARSKA",.149,BLUE,IVORY)
 # Southern return of 13 along the mapped side street. Retain arcade
 # clearance across its first four metres and the measured sloping sill.
 f=Transform3D(Basis(Vector3.UP,.25936),Vector3(290.188,5.839813,-72.788))
 L=16.001
 box(L*.5,10.349,.08,L,10.872,.201,WALL[0])
 box(10.084,1.998,.08,11.828,5.962,.203,WALL[0])
 for y in [5.236,9.834,15.557]:step_band(L*.5,y,.198,L,LIME)
 for i in 5:
  var u=L*(i+.524)/5.
  for y in [7.529,12.729]:
   sash(u,y,1.29,2.061,DARK_OAK,2,false,.251)
   step_band(u,y+1.273,.249,1.697,LIME)
   if y>10:relief(u,y-1.541,.228,.192,LIME)
  if i>0:
   if i==3:door(u,-.319,.268,1.783,2.461,STOUT,true)
   else:
    sash(u,1.684,1.143,1.778,WOOD,2,false,.243)
    grill(u,.77,.434,1.256,1.873)
   box(u,.121,.189,3.191,.854,.122,ROCK)
 iron_lamp(8.973,3.19,.816)
 rainwater(15.887)


# Wekslarska 1, DCF2. Eave 228.51 over grade 220.68 in the city survey.
# Preserve the existing GML roof, mapped footprint and colliders.
static func one_probes(space):
 var corner=Vector3(301.615,0.,-65.148)
 var routes=[]
 for i in 2:
  var start=Vector3(309.105,0.,-67.848) if i==0 else corner
  var end=corner if i==0 else Vector3(307.365,0.,-47.348)
  var along=start.direction_to(end)
  var street=along.cross(Vector3.UP)
  for offset in [.965,1.29,1.65]:
   routes.append([start+street*offset,end+street*offset,82 if i==0 else 189])
  var door=start.distance_to(end)*.5 if i==0 else 12.54
  for delta in [-.27,0.,.27]:
   var p=start+along*(door+delta)
   routes.append([p+street*.812,p+street*1.78,17])
 return preload("res://v660/wekslarska13.gd").check_tracks(space,routes,"TW_W1_FOOT ")

func one_bay(side,level,index,x,y,w,tall,entry=false):
 var p=pt(x,y,0.)
 if d.measuring:d.survey_bays.append(["DCF2",side,level,index,entry,p.x,p.z,p.y,w,tall])
 if entry:
  if not d.entrance_points.has("DCF2"):d.entrance_points["DCF2"]=[]
  d.entrance_points["DCF2"].append([p,f.basis.z,f.basis.x,tall])
  if d.measuring:d.survey_doors.append(["DCF2",p,f.basis.z,f.basis.x,tall,w,side,index])

func one_upper(i,u,side):
 var tall=2.017 if side==0 else 1.921
 var y=5.229 if side==0 else 5.013
 var w=1.115 if side==0 else .981
 one_bay(side,1,i,u,y,w,tall)
 box(u,y,.142,w+.372,tall+.366,.118,Color("eed2ac") if side==0 else Color("944e41"))
 box(u,y,.205,w+.084,tall+.085,.042,Color("85483b"))
 box(u,y,.226,w,tall,.044,IVORY)
 d.box(pt(u,y,.256),Vector3(w-.117,tall-.123,.036),d.panes[0],f.basis.get_euler().y)
 box(u,y,.282,.066,tall,.049,IVORY)
 for s in S:box(u,y+tall*.155*s,.281,w,.032,.04,IVORY)
 box(u,y-tall*.5-.027,.243,w+.143,.047,.263,Color("5f4738"))

func one_plinth(front):
 var count=14 if front else 34
 var tone=Color("726560")
 box(L*.5,-.129,.134,L,1.187,.063,tone.darkened(.13))
 for i in count:
  var x=L*(i+.5)/count
  var ground=.271-.024*x if front else .029-.014*x-.00097*x*x
  for j in 3:
   box(x,ground-.175+j*.24,.166,L/count-.014,.226,.069,tone.lightened(.026*((i+3*j)%7)))
  box(x,ground+.435,.171,L/count,.067,.098,Color("90827a"))

func one_light(u,y,z):
 var metal=Color("2e201b")
 beam(Vector3(u,y+.241,z),Vector3(u,y+.241,.114),.036,metal)
 beam(Vector3(u,y+.229,z),Vector3(u,y+.084,z),.034,metal)
 box(u,y+.128,z,.318,.074,.311,metal)
 box(u,y-.158,z,.254,.058,.251,metal)
 d.box(pt(u,y,z),Vector3(.228,.269,.226),d.lit,f.basis.get_euler().y)
 for s in S:
  for t in S:beam(Vector3(u+.116*s,y-.148,z+.116*t),Vector3(u+.141*s,y+.123,z+.14*t),.013,metal)
 display_light(u,y-.122,z+.179,2.127,.518)

func one_porch(x):
 var oak=Color("4e3120")
 for s in S:
  var u=x+s*1.854
  box(u,2.797,.236,.149,1.561,.213,oak)
  box(u,3.291,.835,.141,.129,1.381,oak)
  beam(Vector3(u,2.103,.24),Vector3(u,3.311,1.397),.074,oak)
  beam(Vector3(u,3.337,.232),Vector3(u,3.827,.232),.071,oak)
  box(u,2.161,.344,.181,.086,.07,IRON)
  one_light(x+s*1.431,2.811,1.053)
 # Weathered narrow boards overlap a continuous dark soffit.
 var tilt=f.basis*Basis(Vector3.RIGHT,.393)
 m.box(pt(x,3.59,.801),Vector3(4.401,.089,1.629),oak,1,0.,tilt)
 for j in 32:
  var u=x+(j-15.5)*.139
  m.box(pt(u,3.654,.828),Vector3(.137,.069,1.681),Color("513934").lightened(.021*((j*3)%6)),1,0.,tilt)
 box(x,3.293,1.541,4.466,.119,.131,oak)
 box(x,3.012,.239,1.511,.504,.236,oak)
 plaque(x,3.11,.361,"GOSPODA",.119,GILD)
 plaque(x,2.907,.361,"RYCERSKA",.124,LIME)
 for s in S:
  beam(Vector3(x+s*.552,2.785,.366),Vector3(x+s*.789,3.249,.357),.023,GILD,2)
  box(x+s*.976,3.02,.377,.284,.571,.054,Color("312424"))
  beam(Vector3(x+s*.976,3.252,.115),Vector3(x+s*.976,3.252,.407),.021,IRON)

func one_front():
 var x=L*.5
 var oak=Color("69422b")
 for i in 3:one_upper(i,[1.352,x,6.566][i],0)
 var bottom=.193
 one_bay(0,0,1,x,bottom+1.246,1.418,2.492,true)
 box(x,bottom+1.253,.202,1.584,2.573,.146,oak)
 box(x,bottom+1.126,.289,1.321,2.207,.085,Color("492b20"))
 for s in S:
  box(x+s*.317,bottom+1.127,.341,.561,2.116,.053,oak)
  d.box(pt(x+s*.317,bottom+1.324,.379),Vector3(.419,1.511,.041),d.panes[0],f.basis.get_euler().y)
  box(x+s*.318,bottom+.309,.365,.424,.322,.053,Color("825639"))
  box(x+s*.105,bottom+1.019,.387,.052,.245,.097,GILD,2)
  var u=x+s*2.568
  one_bay(0,0,0 if s<0. else 2,u,1.574,1.322,1.892)
  box(u,1.574,.178,1.443,2.018,.097,Color("392722"))
  d.box(pt(u,1.574,.246),Vector3(1.32,1.891,.064),d.panes[0],f.basis.get_euler().y)
  lattice(u,.643,.306,1.297,1.863)
  box(u,.636,.249,1.477,.072,.337,Color("553628"))
  box(u,.728,.343,1.157,.143,.135,Color("904524"))
  for k in 7:dot(u+.151*(k-3),.814+.036*sin(k),.363,.062,Color("415237"),.083)
  # Open iron shutters fold back beside the entrance.
  lattice(x+s*1.239,.211,.416,.879,2.374)
  for b in [.449,2.316]:
   beam(Vector3(x+s*.807,b,.12),Vector3(x+s*.807,b,.439),.034,IRON,2)
  var card=u if s>0 else x+s*1.239
  var depth=.371 if s>0 else .479
  box(card,1.57,depth,.646,.995,.116,Color("523124"))
  box(card,1.57,depth+.065,.587,.936,.034,LIME)
  for k in 9:box(card,1.854-.069*k,depth+.092,.404-.028*(k%3),.014,.021,Color("744433"))
 for j in [-1,0,1]:
  dot(x+j*.409,bottom+2.373,.287,.067,Color("42241c"),.056)
  dot(x+j*.409,bottom+2.373,.316,.025,ROCK)
 one_porch(x)
 box(L-.506,2.888,.186,.682,.213,.141,Color("403532"))
 plaque(L-.506,2.889,.265,"ul. Wekslarska",.058,LIME)
 box(L-.45,3.453,.196,.165,.758,.154,IRON)
 beam(Vector3(L-.45,3.692,.237),Vector3(L-.45,3.692,.86),.022,IRON)
 beam(Vector3(L-.45,3.144,.243),Vector3(L-.45,3.685,.688),.019,IRON)
 beam(Vector3(.183,7.597,.311),Vector3(L+.173,7.597,.311),.077,Color("5a4136"),2)
 # Small unit to the right of the drain on the lower side of the join.
 for u in [.397,.968]:
  box(u,2.679,.424,.064,.057,.639,IRON)
  beam(Vector3(u,2.452,.108),Vector3(u,2.68,.613),.021,IRON)
 box(.685,2.997,.441,.909,.599,.483,Color("d4cfc5"))
 dot(.571,2.992,.699,.228,ASH,.063)
 for j in range(-5,6):box(.571,2.992+.039*j,.733,.443-.008*j*j,.014,.017,IVORY)
 for j in 9:box(.968,2.833+.04*j,.687,.211,.017,.024,ASH)
 # Front pitch rises from the street edge to the nearer ridge vertex.
 var tilt=f.basis*Basis(Vector3.RIGHT,.476)
 m.box(pt(x,8.885,-2.496),Vector3(.992,.114,1.432),SLATE,1,0.,tilt)
 m.box(pt(x,8.949,-2.465),Vector3(.86,.053,1.277),Color("455765"),2,0.,tilt)
 for s in S:
  var u=x+s*2.23
  box(u,8.981,-4.078,.579,2.423,.647,Color("bc7a63"))
  box(u,10.177,-4.078,.708,.111,.759,SLATE)
  for j in S:beam(Vector3(u+j*.127,10.204,-4.078),Vector3(u+j*.127,10.633,-4.078),.083,ASH,2)

func one_alley():
 var rust=Color("a6533d")
 for i in 5:one_upper(i,[3.23,7.96,11.23,13.43,16.478][i],4)
 for i in 3:
  var x=[3.272,10.656,15.932][i]
  var y=[1.298,1.052,.937][i]
  one_bay(4,0,i,x,y,1.229,2.022)
  box(x,y,.172,1.341,2.135,.098,Color("3c2923"))
  for j in 12:box(x+(j-5.5)*.105,y,.228,.102,2.037,.044,Color("352925").lightened(.011*(j%3)))
  for s in S:
   box(x,y+s*.636,.273,1.428,.063,.071,IRON)
   beam(Vector3(x+s*.508,y-.902,.264),Vector3(x-s*.508,y+.902,.264),.021,IRON,2)
 var door=12.54
 var bottom=-.3
 one_bay(4,0,3,door,bottom+1.11,1.166,2.22,true)
 box(door,bottom+1.11,.182,1.302,2.294,.126,Color("623931"))
 box(door,bottom+1.13,.246,1.09,2.153,.094,Color("4b2b26"))
 box(door,bottom+.973,.303,.841,1.552,.041,Color("633530"))
 box(door+.401,bottom+.971,.333,.061,.206,.078,IRON)
 box(door+.339,bottom+1.015,.386,.168,.038,.071,GILD,2)
 box(door,bottom-.034,.259,1.326,.134,.35,ROCK)
 box(door,2.28,.181,.178,.276,.123,ASH)
 plaque(door,2.28,.251,"2",.136,IVORY)
 var u=5.891
 beam(Vector3(u,-.319,.246),Vector3(u,1.461,.246),.102,rust,2)
 beam(Vector3(u,1.437,.246),Vector3(u,7.572,.246),.078,Color("543733"),2)
 for y in [.626,1.446,3.187,5.439,7.375]:
  beam(Vector3(u,y,.092),Vector3(u,y,.281),.034,IRON,2)
  beam(Vector3(u,y-.022,.246),Vector3(u,y+.022,.246),.113,IRON,2)
 beam(Vector3(.122,7.592,.29),Vector3(L,7.592,.29),.076,Color("543733"),2)
 beam(Vector3(.264,3.129,.191),Vector3(L,2.629,.191),.014,IRON,2)
 for j in 14:box(.293+j*1.391,3.129-j*.037,.146,.039,.073,.116,IRON)


static func two_probes(space):
 var west=Vector3(307.965,0.,-47.138)
 var east=Vector3(314.675,0.,-49.068)
 var along=west.direction_to(east)
 var street=along.cross(Vector3.UP)
 var routes=[]
 for offset in [.914,1.291,1.674]:
  routes.append([west+street*offset,east+street*offset,73])
 for offset in [.873,1.254]:
  var p=Vector3(307.365,0.,-47.348)
  var path=p.direction_to(west)
  var n=path.cross(Vector3.UP)
  routes.append([p+n*offset,west+n*offset,14])
 var ground=[]
 for x in [3.632,5.996]:
  for dx in [-.367,0.,.367]:
   var u=west+along*(x+dx)+street*.322
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(u+Vector3.UP*5.82,u+Vector3.UP*4.,1))
   if not hit:return false
   ground.append(hit.position.y)
 print("TW_Z2_GRADES ",JSON.stringify(ground))
 for i in 6:
  if ground[i]+.03>(5.084 if i<3 else 5.156):return false
 return preload("res://v660/wekslarska13.gd").check_tracks(space,routes,"TW_Z2_FOOT ")

func two_lantern():
 var iron=Color("2e2723")
 var x=.26
 var z=.981
 box(x,8.376,.194,.132,.529,.169,iron)
 beam(Vector3(x,8.534,.214),Vector3(x,8.534,z),.033,iron)
 beam(Vector3(x,8.208,.214),Vector3(x,8.525,z),.024,iron)
 for i in 18:
  var a=TAU*i/18.
  var b=TAU*(i+1)/18.
  beam(Vector3(x,8.397+.105*sin(a),.463+.105*cos(a)),Vector3(x,8.397+.105*sin(b),.463+.105*cos(b)),.015,iron,1,6)
 for i in 2:
  var y=8.454+i*.031
  var u=.655+i*.159
  var r=.071-i*.021
  var last=Vector3(x,y+r,u)
  for j in 17:
   var a=(j+1)*.3696
   var size=r*(1.-.033*j)
   var point=Vector3(x,y+size*cos(a),u+size*sin(a))
   beam(last,point,.012,iron,1,6)
   last=point
 beam(Vector3(x,8.425,z),Vector3(x,8.664,z),.047,iron)
 box(x,8.656,z,.249,.073,.249,iron)
 box(x,9.047,z,.418,.068,.418,iron)
 d.box(pt(x,8.844,z),Vector3(.229,.358,.229),d.lit,f.basis.get_euler().y)
 for s in S:
  for t in S:
   beam(Vector3(x+s*.115,8.661,z+t*.115),Vector3(x+s*.189,9.047,z+t*.189),.017,iron)
   var a=pt(x+s*.218,9.077,z+t*.218)
   var b=pt(x-s*.218,9.077,z+t*.218)
   var tip=pt(x,9.282,z)
   if s>0:m.layer(1).quad(a,b,tip,tip,f.basis*Vector3(0.,.75,t*.66),iron)
   if t>0:m.layer(1).quad(a,pt(x+s*.218,9.077,z-t*.218),tip,tip,f.basis*Vector3(s*.66,.75,0.),iron)
 box(x,9.106,z,.44,.037,.44,iron)
 beam(Vector3(x,9.23,z),Vector3(x,9.359,z),.036,iron)
 display_light(x,8.756,z+.181,2.127,.518)

func zakatna_two():
 m.group="Zakatna_02"
 var corner=Vector3(307.365,0.,-47.348)
 var west=Vector3(307.965,0.,-47.138)
 var east=Vector3(314.675,0.,-49.068)
 var brick=Color("e28e70")
 var red=Color("c8583b")
 var stone=Color("786b62")
 var dark=Color("302521")
 var cream=Color("e3dfce")
 # Wrap the two outside corners between the wall normals, continuing
 # the joint courses rather than extending both boxes through each other.
 for joint in [[Vector3(301.615,0.,-65.148),corner,west],[corner,west,east]]:
  var left=joint[0].direction_to(joint[1])
  var right=joint[1].direction_to(joint[2])
  var nl=left.cross(Vector3.UP)
  var nr=right.cross(Vector3.UP)
  var layers=[[4.41,12.884,.125,brick],[4.46,8.032,.155,red],[4.483,5.595,.206,stone.darkened(.29)],[5.574,5.647,.296,stone],[12.68,12.884,.307,cream]]
  for i in 4:layers.append([4.596+i*.248,4.829+i*.248,.24,stone.lightened(.018*i)])
  for layer in layers:
   var p=joint[1]+nl*layer[2]-left*.024
   var q=joint[1]+nr*layer[2]+right*.024
   m.layer(1).quad(p+Vector3.UP*layer[0],q+Vector3.UP*layer[0],q+Vector3.UP*layer[1],p+Vector3.UP*layer[1],(nl+nr).normalized(),layer[3])
 for side in [3,2]:
  var a=corner if side==3 else west
  var b=west if side==3 else east
  var delta=b-a
  var span=delta.length()
  f=Transform3D(Basis(Vector3.UP,atan2(-delta.z,delta.x)),a)
  box(span*.5,8.649,.042,span+.036,8.492,.166,brick)
  box(span*.5,6.248,.132,span+.071,3.575,.045,red)
  box(span*.5,5.043,.164,span+.094,1.091,.082,stone.darkened(.29))
  box(span*.5,12.781,.169,span+.128,.195,.275,Color("eed2ac"))
  beam(Vector3(-.085,12.906,.284),Vector3(span+.094,12.906,.284),.069,dark)
  var count=1 if side==3 else 13
  for i in count:
   for j in 4:
    var tone=stone.lightened(((i*3+j)%5)*.032)
    box(span*(i+.5)/count,4.712+j*.248,.209,span/count-.009,.233,.061,tone)
  box(span*.5,5.612,.233,span+.087,.064,.125,stone)
  if side==3:
   two_lantern()
   continue
  for i in 3:
   var x=[1.428,3.686,5.852][i]
   var p=pt(x,10.572,0.)
   if d.measuring:d.survey_bays.append(["DCF2",2,1,i,false,p.x,p.z,p.y,1.159,1.997])
   box(x,10.572,.147,1.351,2.134,.099,Color("a85846"))
   box(x,10.572,.205,1.159,1.997,.059,cream)
   box(x,10.572,.241,1.041,1.892,.024,Color("474d55"),2)
   box(x,10.572,.266,.078,1.922,.054,cream)
   for sign in S:box(x,10.572+.331*sign,.263,1.073,.04,.031,cream)
   box(x,9.536,.281,1.37,.063,.364,Color("57382f"))
  var u=1.428
  var shutter=pt(u,6.614,0.)
  if d.measuring:d.survey_bays.append(["DCF2",2,0,0,false,shutter.x,shutter.z,6.614,1.407,1.941])
  box(u,6.614,.174,1.457,1.941,.108,Color("231e1f"))
  for i in 14:box(u+(i-6.5)*.098,6.426,.246,.094,1.506,.053,dark.lightened(.009*(i%3)))
  for y in [5.824,7.138]:
   for sign in S:
    box(u+sign*.362,y,.293,.658,.061,.045,IRON)
    dot(u+sign*.572,y,.326,.032,IRON)
  for s in S:
   var x=u+.308*s
   box(x,7.68,.358,.071,.067,.443,IRON)
   beam(Vector3(x,7.593,.158),Vector3(x,7.671,.502),.021,IRON)
  box(u,8.044,.389,.993,.681,.466,cream)
  dot(u-.144,8.045,.631,.274,ASH,.052)
  for i in range(-7,8):
   var w=sqrt(.274*.274-i*i*.034*.034)*2.
   box(u-.144+i*.034,8.045,.665,.013,w,.021,cream)
  for i in 10:box(u+.302,7.862+i*.04,.634,.251,.017,.024,ASH)
  for item in [[3.632,5.084],[5.996,5.156]]:
   var x=item[0]
   var tall=5.52-item[1]
   var y=item[1]+tall*.5
   box(x,y,.263,.733,tall,.061,Color("261f1e"))
   for j in 6:box(x+(j-2.5)*.111,y,.305,.025,tall,.041,IRON)
   box(x,y,.314,.743,.038,.057,IRON)

func wekslarska(single=false):
 zakatna_two()
 m.group="Wekslarska_01"
 address=1
 h=7.833
 for span in [[309.105,-67.848,301.615,-65.148,true],[301.615,-65.148,307.365,-47.348,false]]:
  var delta=Vector2(span[2]-span[0],span[3]-span[1])
  L=delta.length()
  f=Transform3D(Basis(Vector3.UP,atan2(-delta.y,delta.x)),Vector3(span[0],5.401,span[1]))
  var front=span[4]
  box(L*.5,3.297,.004,L,8.392,.256,Color("d8896f") if front else Color("b7624e"))
  box(L*.5,1.411,.111,L,4.646,.051,Color("ce6857") if front else Color("ae5747"))
  box(L*.5,7.429,.204,L,.171,.229,Color("eed2ac"))
  one_plinth(front)
  if front:one_front()
  else:one_alley()
 for i in 6:rng.randf()
 if not single:weks_pair()

static func six_probes(space):
 var west=Vector3(324.715,0.,-52.108)
 var east=Vector3(334.295,0.,-55.288)
 var along=west.direction_to(east)
 var street=along.cross(Vector3.UP)
 var routes=[]
 for offset in [.915,1.25,1.66]:
  routes.append([west+street*offset,east+street*offset,104])
 for offset in [.776,1.073]:
  routes.append([west+street*offset+along*5.45,west+street*offset+along*9.88,52])
 return preload("res://v660/wekslarska13.gd").check_tracks(space,routes,"TW_Z6_FOOT ")

func six_window(k,i,x,y,w,tall,parcel="DCF0",side=4):
 var p=pt(x,y,0.)
 if d.measuring:d.survey_bays.append([parcel,side,k,i,false,p.x,p.z,p.y,w,tall])
 var lime=Color("f1e9d8")
 var grey=Color("ad9f8c")
 box(x,y,.111,w+.198,tall+.209,.121,grey)
 box(x,y,.181,w+.07,tall+.07,.032,Color("3d332f"))
 box(x,y,.203,w,tall,.046,lime)
 box(x,y,.226,w-.111,tall-.125,.031,Color("535055") if k else Color("444e48"),2)
 for sign in [-1,1]:
  box(x+sign*(w*.5-.084),y,.25,.034,tall-.091,.035,lime)
  box(x,y+sign*(tall*.5-.081),.25,w-.114,.036,.035,lime)
 box(x,y,.266,.074,tall-.054,.041,lime)
 box(x,y+tall*.179,.269,w-.066,.071,.047,lime)
 if parcel=="DCF0" and k==1 and i==2:
  box(x,y-tall*.32,.252,w-.124,tall*.264,.037,Color("ded1bb"))
  box(x,y-tall*.187,.273,w-.095,.062,.032,lime)
 else:
  box(x,y-tall*.5-.074,.221,w+.234,.118,.324,grey)
  box(x,y-tall*.5-.01,.242,w+.253,.032,.362,Color("716760"))

func six_rosette(start,across,iron):
 for j in 28:
  var a=TAU*j/28.
  var b=TAU*(j+1)/28.
  var p=start+(across*cos(a)+Vector3.UP*sin(a))*(.145+.063*cos(a*6.))
  var q=start+(across*cos(b)+Vector3.UP*sin(b))*(.145+.063*cos(b*6.))
  beam(p,q,.012,iron,1,6)
 for dir in [-1.,1.]:
  beam(start+Vector3.UP*.334*dir,start+Vector3.UP*.069*dir,.012,iron,1,6)
  for sign in [-1.,1.]:
   var last=start+across*.275*sign+Vector3.UP*.321*dir
   for j in 14:
    var angle=(j+1)*.349
    var radius=.156-.008*j
    var next=start+across*(.275-sin(angle)*radius)*sign+Vector3.UP*(.165+cos(angle)*radius)*dir
    beam(last,next,.011,iron,1,5)
    last=next

func zakatna_six():
 m.group="Zakatna_06"
 var delta=Vector2(9.58,-3.18)
 f=Transform3D(Basis(Vector3.UP,atan2(-delta.y,delta.x)),Vector3(324.715,0.,-52.108))
 var lime=Color("ece2ce")
 var grey=Color("b8a68e")
 var timber=Color("493832")
 var iron=Color("332b26")
 var copper=Color("8b3826")
 var span=delta.length()
 box(span*.5,10.437,.042,span,11.154,.113,lime)
 box(span*.5,5.451,.124,span,1.12,.071,grey)
 for i in 23:
  var x=.195+.441*i
  box(x,15.854,.299,.128,.187,.812,timber)
 box(span*.5,15.961,.356,span+.034,.143,.923,timber)
 # Close the measured 160 mm rise along the street eave.
 var fascia=m.layer(1)
 for e in [[0.,15.994,9.92,16.154],[9.92,16.154,span,16.024]]:
  var a=Vector3(e[0],e[1]+.026,-.036)
  var b=Vector3(e[2],e[3]+.026,-.036)
  fascia.quad(pt(a.x,15.92,.109),pt(b.x,15.92,.109),pt(b.x,b.y,.109),pt(a.x,a.y,.109),f.basis.z,timber)
  fascia.quad(f*a,f*b,pt(b.x,b.y,.109),pt(a.x,a.y,.109),Vector3.UP,timber)
 box(7.502,7.194,.153,.118,.612,.119,iron)
 box(7.502,7.412,.228,.176,.057,.091,iron)
 for item in [[4.735,10.241,.393],[5.177,10.169,.126]]:
  beam(Vector3(item[0],item[1],.083),Vector3(item[0],item[1],item[2]),.019,iron)
 for j in 17:
  var a=j/17.
  var b=(j+1)/17.
  beam(Vector3(.193+4.542*a,10.392-.151*a-.293*sin(a*PI),.466),Vector3(.193+4.542*b,10.392-.151*b-.293*sin(b*PI),.466),.009,iron,1,6)
 beam(Vector3(.193,10.392,.352),Vector3(.193,10.392,.466),.016,iron)
 beam(Vector3(4.735,10.241,.39),Vector3(4.735,10.241,.466),.016,iron)
 beam(Vector3(4.735,10.241,.466),Vector3(5.177,10.169,.126),.011,iron)
 beam(Vector3(0.,15.986,.821),Vector3(span,15.986,.821),.093,Color("5d4b44"),1,12)
 for x in [.193,9.886]:
  beam(Vector3(x,5.065,.271),Vector3(x,15.621,.271),.084,copper,1,12)
  beam(Vector3(x,15.621,.271),Vector3(x,15.98,.818),.089,copper,1,12)
  for j in 6:
   var y=5.875+j*1.831
   box(x,y,.169,.145,.055,.183,iron)
   beam(Vector3(x,y-.05,.271),Vector3(x,y+.05,.271),.094,copper,1,12)
  beam(Vector3(x,5.064,.271),Vector3(x,6.258,.271),.102,iron,1,12)
 six_window(0,0,1.368,7.199,1.113,1.826)
 for k in [1,2]:
  for i in 4:
   var door=k==1 and i==2
   six_window(k,i,[1.36,3.737,6.166,8.535][i],10.288 if door else (10.566 if k==1 else 13.846),1.127,2.411 if door else 1.851)
 # Wall box, conduit and flower box against the west rainwater pipe.
 box(3.017,7.176,.175,.391,.654,.197,iron)
 box(3.017,7.171,.28,.317,.549,.023,Color("534943"))
 box(3.017,7.298,.313,.228,.057,.068,iron)
 beam(Vector3(3.017,5.375,.122),Vector3(3.017,6.904,.122),.024,iron)
 box(1.368,6.373,.455,1.201,.215,.239,Color("823e2a"))
 for x in [.941,1.792]:
  box(x,6.222,.33,.06,.092,.511,iron)
  box(x,6.351,.58,.06,.232,.053,iron)
 for i in 15:
  var x=.824+i*.078
  var y=6.522+.073*sin(i*3.71)
  beam(Vector3(x,6.457,.464),Vector3(x,y+.089,.464),.014,Color("394629"),1,5)
  dot(x,y+.056,.486,.057,Color("45562f"),.083)
  if i%3!=1:dot(x,y+.119,.521,.047,Color("983b32"),.045)
 # Slab and projecting corbels under the two eastern axes.
 var left=5.177
 var right=9.465
 box(7.321,8.951,.718,4.343,.211,1.397,Color("897769"))
 box(7.321,9.051,.72,4.415,.064,1.431,Color("d8d1c4"))
 for i in 6:
  var x=5.417+i*.759
  box(x,8.758,.626,.184,.199,1.214,Color("64584d"))
  box(x,8.587,.344,.202,.171,.596,grey)
 for side in [[Vector3(left,0.,1.394),Vector3.RIGHT,6],[Vector3(left,0.,.108),Vector3.BACK,2],[Vector3(right,0.,.108),Vector3.BACK,2]]:
  var start=side[0]
  var across=side[1]
  var count=side[2]
  var gap=(right-left)/6. if count==6 else .643
  for y in [9.163,9.34,10.002,10.169]:
   beam(start+Vector3.UP*y,start+Vector3.UP*y+across*count*gap,.027 if y>10.1 else .018,iron)
  for i in count+1:
   if count==2 and i==count:continue
   var p=start+across*i*gap
   beam(p+Vector3.UP*9.053,p+Vector3.UP*10.182,.024,iron,1,8)
   if i<count:six_rosette(p+across*gap*.5+Vector3.UP*9.671,across,iron)

static func four_probes(space):
 var west=Vector3(314.675,0.,-49.068)
 var east=Vector3(324.715,0.,-52.108)
 var along=west.direction_to(east)
 var street=along.cross(Vector3.UP)
 var routes=[]
 for offset in [.896,1.276,1.601]:
  routes.append([west+street*offset,east+street*offset,108])
 for offset in [-.345,0.,.345]:
  var p=Vector3(320.908325,0.,-50.951332)+along*offset
  routes.append([p+street*.771,p+street*1.72,18])
 return preload("res://v660/wekslarska13.gd").check_tracks(space,routes,"TW_Z4_FOOT ")

func zakatna_four():
 m.group="Zakatna_04"
 var wall=Color("dfd5ba")
 var base=Color("998c76")
 var metal=Color("615249")
 var wood=Color("614333")
 var cream=Color("e5dfcd")
 var start=Vector3(314.675,0.,-49.068)
 var bend=Vector3(322.155,0.,-51.328)
 var finish=Vector3(324.715,0.,-52.108)
 for side in [4,3]:
  var a=start if side==4 else bend
  var b=bend if side==4 else finish
  var delta=b-a
  var span=delta.length()
  f=Transform3D(Basis(Vector3.UP,atan2(-delta.z,delta.x)),a)
  var eave=13.844 if side==4 else 13.754
  var drop=.09 if side==4 else .03
  var pitch=atan2(-drop,span)
  box(span*.5,9.08,.048,span,9.275,.096,wall)
  box(span*.5,5.201,.106,span,1.416,.081,base)
  box(span*.5,5.932,.131,span,.058,.094,Color("c5b697"))
  box(span*.5,eave-drop*.5-.132,.21,span,.289,.612,wood,1,pitch)
  box(span*.5,eave-drop*.5-.307,.142,span,.113,.351,cream,1,pitch)
  beam(Vector3(0.,eave-.096,.495),Vector3(span,eave-drop-.096,.495),.088,metal,1,12)
  if side==4:
   for j in 3:
    var x=[1.239,3.892,6.531][j]
    six_window(1,j,x,11.632,1.112,1.896,"DCF1",side)
    if j<2:six_window(0,2-j,x,7.254+j*.045,1.117,1.765,"DCF1",side)
   # Keep the existing entrance centre, surveyed width and original height.
   # The threshold follows the measured ground at the approach.
   var x=span*5./6.
   var p=pt(x,6.589,0.)
   if d.measuring:
    d.survey_bays.append(["DCF1",4,0,0,true,p.x,p.z,p.y,1.51,2.52])
    d.survey_doors.append(["DCF1",p,f.basis.z,f.basis.x,2.52,1.51,4,0])
   if not d.entrance_points.has("DCF1"):d.entrance_points["DCF1"]=[]
   d.entrance_points["DCF1"].append([p,f.basis.z,f.basis.x,2.52])
   box(x,6.615,.128,1.766,2.606,.139,Color("baab8e"))
   box(x,6.589,.202,1.51,2.52,.053,Color("382d26"))
   for sign in [-1,1]:
    var leaf=x+sign*.363
    box(leaf,6.398,.233,.711,2.138,.025,wood)
    for k in 5:box(leaf+(k-2)*.131,6.401,.252,.113,2.032,.024,Color("78533d"))
    for y in [5.477,6.226,7.294]:box(leaf,y,.273,.687,.112,.03,wood)
    box(leaf,7.641,.238,.673,.287,.034,Color("514943"),2)
   box(x-.104,6.33,.291,.071,.165,.052,metal)
   box(x-.171,6.364,.327,.195,.037,.044,Color("a28157"))
   box(x,7.96,.237,1.915,.113,.44,cream)
  else:
   six_window(1,0,1.283,11.637,1.085,1.864,"DCF1",side)
   six_window(0,0,1.312,7.363,1.095,1.845,"DCF1",side)
   box(1.312,6.513,.461,1.149,.204,.243,Color("704530"))
   for x in [.952,1.672]:
    box(x,6.381,.343,.066,.081,.518,metal)
    box(x,6.506,.59,.056,.244,.056,metal)
   for i in 12:
    var x=.826+i*.088
    var y=6.623+.041*sin(i*2.7)
    dot(x,y,.442,.078,Color("44542c"),.103)
    if i%2==1:dot(x,y+.064,.499,.048,Color("93392c"))
   beam(Vector3(.112,5.154,.248),Vector3(.112,13.421,.248),.073,metal,1,11)
   beam(Vector3(.112,13.421,.248),Vector3(.112,13.664,.494),.081,metal,1,11)
   for y in [6.104,8.126,10.521,12.882]:
    box(.112,y,.177,.155,.061,.215,wood)
    beam(Vector3(.112,y-.045,.248),Vector3(.112,y+.045,.248),.084,metal)
   beam(Vector3(.112,5.115,.248),Vector3(.112,6.167,.248),.094,Color("342e29"),1,11)

func weks_pair(only=0):
 if only!=5:zakatna_four()
 if only!=3:zakatna_six()
 for building in [[318.965,-70.978,309.105,-67.848,5.77,7.95,3],[329.965,-74.338,318.965,-70.978,5.68,9.4,5]]:
  if only and building[6]!=only:continue
  var delta=Vector2(building[2]-building[0],building[3]-building[1])
  L=delta.length()
  f=Transform3D(Basis(Vector3.UP,atan2(-delta.y,delta.x)),Vector3(building[0],building[4],building[1]))
  address=building[6]
  h=building[5]
  m.group="Wekslarska_0%d"%address
  if address==3:cobbler()
  else:mansion()

func lattice(x,y,z,w,tall):
 var pitch=.209
 for k in range(-ceili(tall/pitch),ceili(w/pitch)):
  var left=maxf(-pitch*k,.0)
  var right=minf(tall,w-pitch*k)
  if right<=left:continue
  for s in S:
   beam(Vector3(x+s*(left+pitch*k-w*.5),y+left,z),Vector3(x+s*(right+pitch*k-w*.5),y+right,z),.014,IRON,1,6)
 for s in S:box(x+s*w*.5,y+tall*.5,z,.066,tall,.061,IRON)
 for v in [y,y+tall]:box(x,v,z,w,.049,.067,IRON)

static func three_probes(space):
 var east=Vector3(318.965,0.,-70.978)
 var west=Vector3(309.105,0.,-67.848)
 var along=east.direction_to(west)
 var street=along.cross(Vector3.UP)
 var routes=[]
 for offset in [1.01,1.35,1.75]:
  routes.append([east+street*offset,west+street*offset,105])
 for x in [1.37,5.15,6.85]:
  for offset in [-.27,0.,.27]:
   var p=east+along*(x+offset)
   routes.append([p+street*.82,p+street*1.78,17])
 return preload("res://v660/wekslarska13.gd").check_tracks(space,routes,"TW_W3_FOOT ")

func three_bay(level,index,x,y,w,tall,entry=false):
 var p=pt(x,y,0.)
 if d.measuring:d.survey_bays.append(["DCF1",0,level,index,entry,p.x,p.z,p.y,w,tall])
 if entry:
  if not d.entrance_points.has("DCF1"):d.entrance_points["DCF1"]=[]
  d.entrance_points["DCF1"].append([p,f.basis.z,f.basis.x,tall])
  if d.measuring:d.survey_doors.append(["DCF1",p,f.basis.z,f.basis.x,tall,w,0,index])

func three_door(index,x,bottom,w,tall):
 var tint=[Color("966338"),DARK_OAK,Color("824233")][index]
 var top=bottom+tall
 var center=bottom+tall*.5
 three_bay(0,index,x,center,w,tall,true)
 box(x,center,.186,w+.116,tall+.05,.101,Color("564138"))
 box(x,center,.238,w,tall,.071,tint)
 d.box(pt(x,top-.263,.281),Vector3(w-.144,.394,.033),d.panes[0],f.basis.get_euler().y)
 box(x,top-.503,.286,w,.075,.069,tint)
 if index==1:
  for i in 10:
   box(x-.546+i*.121,bottom+.949,.289,.111,1.874,.037,tint.lightened(.025*(i%3)))
  for j in 9:
   box(x-.548+.137*j,top-.264,.329,.017,.427,.029,IRON,2)
  box(x,top-.264,.331,w,.022,.031,IRON,2)
  box(x,top+.248,.199,.178,.211,.106,ROCK)
  beam(Vector3(x,top+.261,.229),Vector3(x-.221,top+.674,.919),.016,IRON,2)
  beam(Vector3(x,top+.2,.218),Vector3(x-.137,top+.469,.563),.018,IRON,2)
 elif index==0:
  d.box(pt(x,bottom+1.062,.282),Vector3(w-.207,1.427,.037),d.panes[0],f.basis.get_euler().y)
  box(x,bottom+.179,.281,w-.187,.209,.047,tint.darkened(.13))
 else:
  box(x,bottom+1.021,.285,w-.166,1.674,.034,tint.darkened(.176))
  for j in 2:box(x,bottom+.541+j*.854,.304,w-.281,.721,.021,tint)
 var grip=x+w*.347
 for y in [.923,1.144]:dot(grip,bottom+y,.327,.031,GILD,.126)
 box(grip,bottom+1.036,.385,.032,.257,.038,GILD,2)

func three_lantern():
 var u=.326
 box(u,2.733,.212,.118,.582,.153,IRON,2)
 beam(Vector3(u,2.719,.203),Vector3(u,2.719,1.189),.035,IRON,2)
 beam(Vector3(u,2.462,.197),Vector3(u,2.719,.747),.024,IRON,2)
 for j in 18:
  var a=TAU*j/18.
  var b=TAU*(j+1)/18.
  beam(Vector3(u,2.841+.117*sin(a),.73+.213*cos(a)),Vector3(u,2.841+.117*sin(b),.73+.213*cos(b)),.015,IRON,2)
 box(u,2.808,1.153,.086,.239,.092,IRON)
 beam(Vector3(u,2.891,1.153),Vector3(u,2.925,1.153),.101,IRON,2,18)
 beam(Vector3(u,3.019,1.153),Vector3(u,3.052,1.153),.185,IRON,2,18)
 beam(Vector3(u,3.461,1.153),Vector3(u,3.499,1.153),.271,IRON,2,18)
 profile(u,2.906,1.153,[[0.,.089],[.093,.138],[.134,.164]],IRON)
 d.box(pt(u,3.257,1.153),Vector3(.269,.451,.269),d.lit,f.basis.get_euler().y)
 for s in S:
  for t in S:beam(Vector3(u+s*.118,3.006,1.153+t*.118),Vector3(u+s*.174,3.507,1.153+t*.174),.016,IRON)
 profile(u,3.479,1.153,[[0.,.268],[.048,.278],[.222,.042],[.308,.017]],IRON)
 display_light(u,3.179,1.427,2.17,.556)

func three_tiles():
 # Two tapered edges of the original street pitch, slightly raised.
 var a=Vector3(-.005,8.018,.001)
 var b=Vector3(10.339,8.088,.001)
 var c=Vector3(.116,12.858,-9.834)
 var e=Vector3(10.531,12.918,-9.822)
 for j in 34:
  var left=a.lerp(c,j/34.)
  var right=b.lerp(e,j/34.)
  var back=a.lerp(c,(j+1)/34.)
  var end=b.lerp(e,(j+1)/34.)
  var tone=Color("99543d").darkened((j%3)*.035)
  m.layer(1).quad(f*left,f*right,f*end,f*back,f.basis*Vector3(0.,1.,.49),tone)
  beam(left,right,.022,Color("713a2a"),1,6)
 beam(c,e,.093,Color("854231"))
 # The generic parcel walls stop at the eaves. Bridge each rake
 # to the ridge with a triangular face behind the tile edges.
 for side in S:
  var tip=c if side<0. else e
  var foot=a if side<0. else b
  var rear=Vector3(.2232,7.954,-19.724) if side<0. else Vector3(10.7128,8.074,-19.584)
  var low=Vector3(tip.x,7.929,tip.z)
  m.layer(1).quad(f*foot,f*tip,f*low,f*low.lerp(foot,.003),f.basis.x*side,Color("dcd6c1"))
  var ridge=Vector3(.1145,12.774,-9.9277) if side<0. else tip
  if side<0.:m.layer(1).quad(f*tip,f*ridge,f*low,f*low.lerp(tip,.001),f.basis.x*side,Color("dcd6c1"))
  m.layer(1).quad(f*low,f*ridge,f*rear,f*rear.lerp(low,.003),f.basis.x*side,Color("dcd6c1"))
 for i in 52:
  var t=(i+.5)/52.
  beam(a.lerp(b,t),c.lerp(e,t),.019,Color("a15a46"),1,6)

func cobbler():
 three_tiles()
 var cream=Color("dfdfbf")
 var yellow=Color("ebcc75")
 var red=Color("c98171")
 box(L*.5,3.738,.002,L,8.48,.278,cream)
 box(2.962,1.699,.154,5.924,4.351,.064,yellow)
 box((L+5.924)*.5,1.57,.156,L-5.924,4.093,.058,red)
 box(L*.5,3.939,.186,L,.152,.172,LIME)
 box(L*.5,4.031,.221,L,.052,.203,Color("65584d"))
 step_band(L*.5,7.828,.214,L,cream)
 for pair in [[0.,.783],[1.957,4.497],[5.803,6.292],[7.408,L]]:
  box((pair[0]+pair[1])*.5,.014,.194,pair[1]-pair[0],.687,.104,Color("a99b88"))
 for i in 5:
  var x=[1.392,2.986,5.15,7.412,9.053][i]
  three_bay(1,i,x,5.548,1.057,2.438)
  five_pane(x,5.548,1.057,2.438,IVORY)
  for s in S:box(x+s*.624,5.547,.214,.107,2.681,.179,cream)
  box(x,6.841,.227,1.381,.173,.187,cream)
  box(x,6.949,.228,1.453,.061,.215,LIME)
 # Preserve seven sash calls followed by the former display's twelve draws.
 for i in 7:rng.randf()
 for i in 12:rng.randf_range(.119,.319)
 three_door(0,1.37,.056,1.055,2.521)
 three_door(1,5.15,.005,1.191,2.593)
 three_door(2,6.85,-.031,.991,2.496)
 three_bay(0,3,2.986,1.697,1.064,1.746)
 five_pane(2.986,1.697,1.064,1.746,Color("98603c"))
 box(2.986,.534,.211,1.161,.536,.119,Color("986e50"))
 for j in 7:box(2.986,.361+j*.054,.275,1.037,.018,.026,Color("714a39"))
 box(2.19,3.111,.186,3.297,.821,.015,Color("ebce7a"))
 three_lantern()
 var x=8.713
 three_bay(0,4,x,1.572,2.366,1.693)
 box(x,1.572,.208,2.482,1.822,.151,Color("794539"))
 d.box(pt(x,1.572,.288),Vector3(2.334,1.647,.036),d.panes[0],f.basis.get_euler().y)
 box(x,1.576,.321,.064,1.723,.087,WOOD)
 box(x,2.191,.331,2.414,.057,.091,WOOD)
 box(x,.682,.281,2.511,.072,.297,LIMESTONE)
 for s in S:
  var u=x+s*.598
  box(u,1.495,.337,.757,.947,.089,Color("8b6a51"))
  box(u,1.495,.386,.693,.877,.017,Color("b1a595") if s<0. else Color("895949"))
  for j in 7:box(u,1.732-j*.067,.399,.511-.045*(j%3),.019,.021,LIME)
 for u in [8.194,9.052]:
  box(u,2.597,.477,.058,.069,.655,IRON)
  beam(Vector3(u,2.437,.173),Vector3(u,2.594,.59),.022,IRON)
 box(8.632,2.951,.484,1.112,.653,.516,Color("ded9ca"))
 dot(8.486,2.947,.766,.268,ASH,.082)
 for j in range(-5,6):
  box(8.486,2.947+.043*j,.811,.512-.009*j*j,.016,.018,LIME)
 for j in 8:box(8.941,2.784+.044*j,.751,.272,.017,.027,ASH)
 box(7.902,.348,.237,.613,.564,.128,Color("544640"))
 for j in 7:box(7.902,.181+.056*j,.301,.538,.018,.024,IRON)
 var drain=L-.094
 beam(Vector3(drain,-.28,.302),Vector3(drain,7.938,.302),.092,ASH,2)
 beam(Vector3(.015,7.961,.369),Vector3(L,7.961,.369),.092,ASH,2)
 for b in [.54,2.285,4.233,6.327]:
  beam(Vector3(drain,b,.119),Vector3(drain,b,.309),.023,IRON,2)
  beam(Vector3(drain,b-.028,.302),Vector3(drain,b+.028,.302),.107,IRON,2)

static func five_probes(space):
 var east=Vector3(329.965,0.,-74.338)
 var west=Vector3(318.965,0.,-70.978)
 var along=east.direction_to(west)
 var street=along.cross(Vector3.UP)
 var routes=[]
 for offset in [1.01,1.35,1.75]:
  routes.append([east+street*offset,west+street*offset,116])
 for offset in [-.27,0.,.27]:
  var p=east+along*(5.05+offset)
  routes.append([p+street*.82,p+street*1.78,17])
 return preload("res://v660/wekslarska13.gd").check_tracks(space,routes,"TW_W5_FOOT ")

func five_bay(level,index,x,y,w,tall,entry=false):
 var p=pt(x,y,0.)
 # Axis 3 lies beyond the cadastral split at 8.77 m.
 var wall=7 if index==3 else 0
 if d.measuring:d.survey_bays.append(["DCF0",wall,level,index,entry,p.x,p.z,p.y,w,tall])
 if entry:
  if not d.entrance_points.has("DCF0"):d.entrance_points["DCF0"]=[]
  d.entrance_points["DCF0"].append([p,f.basis.z,f.basis.x,tall])
  if d.measuring:d.survey_doors.append(["DCF0",p,f.basis.z,f.basis.x,tall,w,wall,index])

func five_pane(x,y,w,b,wood):
 box(x,y,.173,w+.127,b+.143,.073,Color("968b7e"))
 box(x,y,.212,w,b,.066,wood)
 d.box(pt(x,y,.248),Vector3(w-.122,b-.124,.027),d.panes[0],f.basis.get_euler().y)
 box(x,y,.273,.069,b-.034,.049,wood)
 box(x,y+.234*b,.276,w-.022,.084,.057,wood)
 box(x,y-b*.5-.062,.234,w+.264,.065,.252,Color("564940"))

func five_upper(index,x,level):
 var y=5.122 if level==1 else 8.201
 var tall=1.957 if level==1 else 1.791
 var sill=y-.5*tall-.101
 var top=y+.5*tall
 var trim=Color("dfd0b1")
 five_bay(level,index,x,y,1.103,tall)
 five_pane(x,y,1.103,tall,IVORY)
 for s in S:
  box(x+s*.636,y,.224,.117,tall+.19,.163,trim)
  box(x+s*.693,y,.296,.043,tall+.198,.061,LIME)
 box(x,sill-.067,.223,1.536,.113,.242,trim)
 box(x,top+.068,.211,1.445,.164,.143,trim)
 box(x,top+.147,.241,1.538,.058,.176,LIME)
 if level==1:
  box(x,top+.256,.217,1.473,.177,.168,trim)
  step_band(x,top+.473,.218,1.594,trim)
  box(x,top+.576,.318,1.767,.036,.425,Color("7e6a51"))
  for s in S:
   box(x+s*.628,sill-.202,.228,.139,.204,.172,trim)
   dot(x+s*.628,sill-.228,.316,.044,ROCK)
  for j in 28:
   var a=j/28.
   var b=(j+1)/28.
   beam(Vector3(x-.591+1.182*a,sill-.196+.045*cos(3.*TAU*a-PI),.195),
        Vector3(x-.591+1.182*b,sill-.196+.045*cos(3.*TAU*b-PI),.195),.044,trim,1,6)

func five_planter(x):
 box(x,1.034,.342,1.256,.058,.406,Color("50443d"))
 box(x,1.134,.364,.845,.152,.227,Color("53392c"))
 box(x,1.201,.364,.893,.049,.245,Color("714833"))
 for i in 12:
  var u=x-.421+.077*i
  var b=1.283+.087*sin(i*1.35)
  var z=.412+.048*cos(i*.86)
  beam(Vector3(x+(u-x)*.8,1.204,.354),Vector3(u,b,z),.012,Color("39402a"),1,5)
  dot(u,b,z,.067,Color("445339").darkened((i%3)*.054),.087)
  if i%3==0:dot(u+.026,b+.056,z+.039,.042,Color("a33547"),.063)

func five_attic():
 var ivory=Color("eee5d9")
 box(L*.5,10.177,-.117,L-.16,1.53,.506,ivory)
 step_band(L*.5,9.614,.223,L,ivory)
 beam(Vector3(.037,9.739,.427),Vector3(L,9.739,.427),.079,DARK_OAK,2)
 for x in [2.,5.05,7.6,9.47]:
  box(x,10.214,.141,1.628,.636,.037,Color("aaa095"))
  box(x,10.192,.158,1.548,.566,.027,ivory)
 step_band(L*.5,10.937,.193,L,ivory)
 var seam=[Vector3(318.9697,16.2941,-70.9806),Vector3(321.8598,16.3941,-61.4802),Vector3(324.5898,16.4941,-52.5502),Vector3(324.7197,15.994,-52.1104)]
 for i in seam.size()-1:
  var a=seam[i]
  var b=seam[i+1]
  m.layer(1).quad(Vector3(a.x,15.047,a.z),Vector3(b.x,15.047,b.z),b,a,f.basis.x,ivory)
  m.tube(a,b,.044,Color("765549"),1,7,true)
 # The QA survey extractor retains only sloped triangles. Join the attic
 # to the sloping edges at the measured front vertices, also in the game.
 var outline=[Vector2(-.005,9.404),Vector2(4.271,12.434),Vector2(8.767,12.474),Vector2(9.488,12.474),Vector2(11.496,10.614)]
 for j in outline.size()-1:
  var a=outline[j]
  var b=outline[j+1]
  m.layer(1).quad(pt(a.x,9.36,.018),pt(b.x,9.36,.018),pt(b.x,b.y,.018),pt(a.x,a.y,.018),f.basis.z,ivory)
  beam(Vector3(a.x,a.y,.009),Vector3(b.x,b.y,.009),.043,Color("674739"))
 # Survey ridgeline at 20.23 m, timber screen set ahead of the roof face.
 box(6.794,11.704,.044,5.21,1.634,.298,Color("402a24"))
 for j in 29:
  box(4.274+j*.18,11.741,.194,.164,1.49,.051,Color("563932").darkened((j%5)*.043))
 for x in [4.27,5.95,7.63,9.31]:
  box(x,11.743,.238,.088,1.527,.091,Color("321f1b"))
 # Close both cheeks down into the measured slopes. The back edge
 # overlaps the existing ridge while keeping the original mesh intact.
 for s in S:
  var x=6.794+s*2.605
  m.layer(1).quad(pt(x,10.837,.118),pt(x,10.837,-2.671),pt(x,14.864,-2.671),pt(x,12.58,.118),f.basis.x*s,Color("48322a"))
  for i in 12:
   var z=.058-.224*i
   var height=1.665+.1844*i
   box(x+s*.014,10.837+height*.5,z,.042,height,.206,Color("513328").darkened((i%3)*.043))
  beam(Vector3(x,12.553,.114),Vector3(x,14.829,-2.665),.058,Color("652c23"))
 box(6.794,12.837,-2.634,5.222,4.027,.087,Color("48322a"))
 box(6.794,12.477,.084,5.219,.121,.212,Color("402a24"))
 for j in 10:
  var z=.402-j*.328
  var y=12.364+j*.27
  m.box(pt(6.794,y,z),Vector3(5.584,.107,.476),Color("8c3d2c").darkened((j%3)*.051),1,0.,f.basis*Basis(Vector3.RIGHT,.689))
  beam(Vector3(4.,y-.119,z+.174),Vector3(9.588,y-.119,z+.174),.031,Color("702e21"),1,6)

func mansion():
 var wall=Color("e9e1d3")
 var oak=Color("4a2d24")
 box(L*.5,4.607,.006,L,10.09,.284,wall)
 for pair in [[0.,4.353],[5.747,L]]:
  box((pair[0]+pair[1])*.5,.221,.162,pair[1]-pair[0],.676,.097,Color("9e9082"))
 box(L*.5,3.456,.206,L,.139,.192,IVORY)
 box(L*.5,3.556,.208,L,.045,.244,Color("877665"))
 for i in 4:
  var x=[2.,5.05,7.6,9.47][i]
  for level in [1,2]:five_upper(i,x,level)
  if i==1:
   var bottom=.165
   five_bay(0,i,x,bottom+1.34,1.374,2.68,true)
   box(x,bottom+1.34,.173,1.452,2.702,.086,Color("7e6b5b"))
   box(x,bottom+1.322,.222,1.32,2.644,.087,oak)
   d.box(pt(x,bottom+2.333,.282),Vector3(1.149,.511,.041),d.panes[0],f.basis.get_euler().y)
   box(x,bottom+2.01,.291,1.318,.109,.081,Color("35211b"))
   for s in S:
    box(x+s*.321,bottom+1.,.276,.602,1.927,.067,Color("39231e"))
    for v in [.527,1.472]:
     box(x+s*.321,bottom+v,.315,.478,.806,.055,Color("54362a"))
     box(x+s*.321,bottom+v,.343,.412,.734,.019,oak)
   box(x+.065,bottom+1.051,.34,.058,.276,.082,GILD,2)
   box(x-.858,1.512,.204,.153,.391,.137,ASH,2)
   for j in 7:box(x-.858,1.453+j*.029,.276,.103,.011,.018,IRON)
   box(x+.904,.894,.181,.247,.329,.082,OCHRE)
  else:
   five_bay(0,i,x,1.943,1.077,1.746)
   five_pane(x,1.943,1.077,1.746,DARK_OAK if i==0 else IVORY)
   if i>1:five_planter(x)
 # Preserve the eleven sash draws for no. 7 and the facing block.
 for i in 11:rng.randf()
 box(3.627,.933,.183,.761,.693,.104,Color("533f34"))
 box(3.416,1.121,.241,.179,.104,.019,OCHRE)
 box(9.47,.378,.202,.741,.407,.072,DARK)
 for i in 10:box(9.17+.067*i,.378,.249,.016,.363,.029,IRON,2)
 box(L-.684,3.072,.194,.228,.237,.108,ASH)
 box(L-.684,3.072,.251,.201,.207,.023,IVORY)
 plaque(L-.684,3.072,.269,"5",.133,BLUE)
 var u=L-.083
 beam(Vector3(u,-.033,.268),Vector3(u,9.641,.268),.076,DARK_OAK,2)
 beam(Vector3(u,9.621,.268),Vector3(u,9.739,.427),.076,DARK_OAK,2)
 beam(Vector3(u,9.691,.365),Vector3(u,9.705,.385),.092,IRON,2)
 for y in [.855,3.08,5.427,7.774,9.691]:
  beam(Vector3(u,y,.123),Vector3(u,y,.298),.029,IRON)
  beam(Vector3(u,y-.033,.268),Vector3(u,y+.033,.268),.094,IRON,2)
 five_attic()

# GML D7A8, the unmodelled wing beyond the short Rynek 13 cadastral
# outline. Roof nodes retain the ridge break at 311.465, -89.818.
func rear_house():
 m.group="Wekslarska_02"
 address=13
 var ring=[
  Vector3(305.653,15.731,-76.892),Vector3(321.805,15.70,-81.168),
  Vector3(323.485,16.,-82.678),Vector3(324.365,15.71,-83.458),
  Vector3(321.795,15.98,-92.518),Vector3(311.465,19.05,-89.818),
  Vector3(304.135,19.08,-87.898),Vector3(302.989,18.846,-86.775)]
 var level=5.839813
 for i in ring.size():ring[i].y+=level
 var faces=PackedVector3Array()
 for i in ring.size():
  var a=ring[i]
  var b=ring[(i+1)%ring.size()]
  var c=Vector3(a.x,4.633,a.z)
  var e=Vector3(b.x,4.633,b.z)
  var outward=Vector3(c.z-e.z,0.,e.x-c.x).normalized()
  m.layer(1).quad(c,e,b,a,outward,Color("d4c7b9"))
  faces.append_array(PackedVector3Array([c,e,b,c,b,a]))
 for t in [[0,1,2],[0,2,5],[0,5,6],[0,6,7],[2,3,4],[2,4,5]]:
  var a=ring[t[0]]
  var b=ring[t[1]]
  var c=ring[t[2]]
  var n=(b-a).cross(c-a).normalized()
  m.layer(1).quad(a,b,c,c.lerp(a,.001),n if n.y>.0 else -n,Color("8b5545"))
 var shell=StaticBody3D.new()
 var shape=ConcavePolygonShape3D.new()
 shape.backface_collision=true
 shape.set_faces(faces)
 var area=CollisionShape3D.new()
 area.shape=shape
 shell.name="D7A8_Wekslarska_2"
 d.add_child(shell)
 shell.add_child(area)
 for span in [[0,1,5],[1,3,1],[3,4,3],[4,6,4]]:
  var start=ring[span[0]]
  var end=ring[span[1]]
  var dx=end.x-start.x
  var dz=end.z-start.z
  f=Transform3D(Basis(Vector3.UP,atan2(-dz,dx)),Vector3(start.x,level,start.z))
  L=Vector2(dx,dz).length()
  h=15.71
  var axes=span[2]
  var tint0=WALL[0] if span[0]==0 else Color("d3c8b7")
  wall_field(tint0,.107)
  box(L*.5,2.14,.186,L,6.001,.187,Color("d4b8ac"))
  for y in [5.236,9.834,15.557]:step_band(L*.5,y,.198,L,LIME)
  for j in axes:
   var u=L*(j+.487)/axes
   for y in [7.529,12.729]:
    sash(u,y,1.29,2.061,DARK_OAK,2,false,.251)
    step_band(u,y+1.273,.249,1.697,LIME)
    if y>10:relief(u,y-1.541,.228,.192,LIME)
   if (j==1 and span[0]==0) or axes==1:
    door(u,-.361,.336,1.647,2.636,STOUT,true)
    arc(u,2.283,.49,.932,.923,.111,ROCK)
    if axes==1:signboard(.368,3.54,.353,.296,"2",.123,BLUE,IVORY)
   else:
    sash(u,1.491,1.177,1.878,DARK_OAK,2,false,.347)
    grill(u,.546,.523,1.216,1.883)
   if j%2==0:
    box(u,14.67,.183,.761,.529,.172,ROCK)
    box(u,14.67,.279,.619,.438,.073,SLATE)
    box(u,14.67,.329,.046,.452,.089,LIME)
  if axes>2:
   iron_lamp(L*.587,3.073,.966)
   for j in 8:
    box(L*.5,.412+j*.45,.286,L,.018,.028,ROCK)
  if axes==1:
   signboard(L*.541,3.773,.423,1.847,"WEKSLARSKA",.164,BLUE,IVORY)
  if span[0]==0:
   for j in 27:
    var u=L*(j+.31)/27.
    beam(Vector3(u,15.773,.097),Vector3(u,18.842,-10.761),.022,Color("73453b"),1,6)

static func seven_probes(space):
 var east=Vector3(339.03,0.,-76.91)
 var west=Vector3(329.97,0.,-74.34)
 var along=east.direction_to(west)
 var street=along.cross(Vector3.UP)
 var routes=[]
 for offset in [1.01,1.35,1.75]:
  routes.append([east+street*offset,west+street*offset,98])
 for x in [1.68,4.51,7.47]:
  for offset in [-.27,0.,.27]:
   var p=east+along*(x+offset)
   routes.append([p+street*.82,p+street*1.78,17])
 return preload("res://v660/wekslarska13.gd").check_tracks(space,routes,"TW_W7_FOOT ")

static func eight_probes(space):
 var west=Vector3(334.30,0.,-55.29)
 var east=Vector3(343.56,0.,-58.02)
 var along=west.direction_to(east)
 var street=along.cross(Vector3.UP)
 var routes=[]
 for offset in [1.035,1.31,1.68]:
  routes.append([west+street*offset,east+street*offset,99])
 for offset in [.965,1.12]:
  routes.append([west+street*offset+along*2.35,west+street*offset+along*4.12,37])
 return preload("res://v660/wekslarska13.gd").check_tracks(space,routes,"TW_Z8_FOOT ")

func zakatna_eight():
 m.group="Zakatna_08"
 var delta=Vector2(9.26,-2.73)
 f=Transform3D(Basis(Vector3.UP,atan2(-delta.y,delta.x)),Vector3(334.30,0.,-55.29))
 var cream=Color("f1ddba")
 var base=Color("737780")
 var oak=Color("534138")
 var rail=Color("30614a")
 var metal=Color("63524a")
 # The imported roof rises to a ridge at the buttress, then
 # steps down at the narrower wing to the east.
 var skin=m.layer(1)
 for row in [[0.,2.751,12.584,15.424],[2.751,3.387,15.424,16.094],[3.387,3.562,16.094,15.924],[3.562,7.054,15.924,12.494]]:
  skin.quad(pt(row[0],4.93,.083),pt(row[1],4.93,.083),pt(row[1],row[3],.083),pt(row[0],row[2],.083),f.basis.z,cream)
  var a=Vector3(row[0],row[2],.632)
  var b=Vector3(row[1],row[3],.632)
  var lip=Vector3.UP*.091
  skin.quad(pt(a.x,a.y,-.034)-lip,pt(b.x,b.y,-.034)-lip,f*b-lip,f*a-lip,Vector3.DOWN,oak)
  beam(Vector3(a.x,a.y-.079,.169),Vector3(b.x,b.y-.079,.169),.082,oak,1,6)
  beam(a,b,.107,oak,1,6)
  beam(a+Vector3.UP*.072,b+Vector3.UP*.072,.057,metal)
 beam(Vector3(3.387,15.934,.095),Vector3(3.387,15.934,.635),.084,oak,1,8)
 box(8.35,7.016,.031,2.603,4.23,.118,cream)
 box(4.826,5.51,.115,9.653,1.328,.098,base)
 box(4.826,6.17,.169,9.653,.035,.038,Color("aca293"))
 # Close the exposed cheek and cover the terrace below it.
 skin.quad(pt(7.05,9.,.082),pt(7.231,9.,-6.105),pt(7.231,12.424,-6.105),pt(7.059,12.494,.082),f.basis.x,cream)
 box(8.32,9.083,-2.95,2.671,.156,6.19,metal)
 box(8.36,9.157,.266,2.598,.182,.842,oak)
 beam(Vector3(7.048,9.128,.702),Vector3(9.63,9.128,.702),.079,Color("824538"),1,12)
 beam(Vector3(7.048,9.128,.702),Vector3(6.926,9.128,.272),.058,Color("824538"))
 for i in 7:box(7.117+i*.39,9.016,.262,.111,.156,.797,oak)
 for y in [9.363,10.122,10.252]:
  box(8.36,y,.644,2.501,.044,.059,rail)
  for x in [7.108,9.588]:box(x,y,.327,.055,.044,.638,rail)
 for i in 17:
  var x=7.108+i*.155
  box(x,9.752,.64,.029,1.014,.033,rail)
  if i%2==1:dot(x,9.739,.647,.062,rail)
 for x in [7.108,9.588]:
  for j in 4:box(x,9.752,.078+j*.142,.035,1.014,.035,rail)
 # Sloping rendered masonry over the original footprint.
 for section in [[4.83,6.17,.615,.602,base],[6.17,11.86,.602,.119,cream]]:
  var y=section[0]
  var t=section[1]
  var z=section[2]
  var tip=section[3]
  skin.quad(pt(2.748,y,z),pt(3.57,y,z),pt(3.57,t,tip),pt(2.748,t,tip),f.basis*Vector3(0.,z-tip,t-y).normalized(),section[4])
  var shade=section[4].darkened(.157)
  skin.quad(pt(2.748,y,.073),pt(2.748,y,z),pt(2.748,t,tip),pt(2.748,t,.073),-f.basis.x,shade)
  skin.quad(pt(3.57,y,z),pt(3.57,y,.073),pt(3.57,t,.073),pt(3.57,t,tip),f.basis.x,shade)
 box(3.159,11.858,.112,.904,.078,.164,metal)
 for k in 2:
  var y=7.445 if k==0 else 10.798
  eight_window(6,k,0,1.422,y,1.087,1.706)
  eight_window(10,k,0,4.851,y,1.128,1.719)
  if k:eight_window(10,k,1,6.28,y,.76,1.681)
 eight_window(10,0,1,8.094,7.453,1.278,1.747)
 eight_pipe(6.926)
 beam(Vector3(4.11,10.27,.061),Vector3(4.11,10.27,.371),.024,metal)
 beam(Vector3(6.92,10.27,.341),Vector3(6.92,10.27,.371),.024,metal)
 for j in 12:
  var a=j/12.
  var b=(j+1)/12.
  beam(Vector3(4.11+2.81*a,10.27-.37*sin(a*PI),.371),Vector3(4.11+2.81*b,10.27-.37*sin(b*PI),.371),.009,metal,1,5)

func eight_window(side,level,index,x,y,w,tall):
 var p=pt(x,y,0.)
 if d.measuring:d.survey_bays.append(["DCEF",side,level,index,false,p.x,p.z,p.y,w,tall])
 var white=Color("f4f1de")
 var stone=Color("d9c39d")
 box(x,y,.111,w+.195,tall+.174,.098,stone)
 box(x,y,.167,w+.072,tall+.072,.035,Color("564e42"))
 box(x,y,.192,w,tall,.044,white)
 box(x,y,.218,w-.122,tall-.125,.018,Color("46535a"),2)
 for sign in [-1,1]:
  box(x+sign*(w*.5-.088),y,.236,.037,tall-.095,.035,white)
  box(x,y+sign*(tall*.5-.083),.237,w-.107,.043,.039,white)
 box(x,y,.244,.079,tall-.086,.043,white)
 box(x,y+tall*.179,.252,w-.078,.092,.057,white)
 box(x,y-tall*.5-.048,.195,w+.225,.094,.263,Color("a89b88"))
 box(x,y-tall*.5+.002,.205,w+.24,.036,.281,Color("555356"))

func eight_pipe(x):
 var clay=Color("973d2b")
 var iron=Color("413938")
 beam(Vector3(x,6.21,.272),Vector3(x,11.307,.272),.073,clay,1,12)
 beam(Vector3(x,11.307,.272),Vector3(x,12.354,.272),.074,clay,1,12)
 beam(Vector3(x,12.354,.272),Vector3(x,12.565,.623),.077,clay,1,12)
 for y in [6.24,7.99,9.874,11.293]:
  beam(Vector3(x,y-.038,.272),Vector3(x,y+.038,.272),.086,clay,1,12)
  box(x,y,.155,.066,.059,.139,iron)
 beam(Vector3(x,5.202,.272),Vector3(x,6.231,.272),.091,iron,1,12)
 for y in [5.934,6.19]:
  beam(Vector3(x,y-.039,.272),Vector3(x,y+.039,.272),.107,iron,1,12)
 box(x,6.047,.357,.172,.252,.078,iron)
 for i in 4:box(x,5.972+i*.047,.401,.136,.017,.024,Color("221c1a"))

func seven_bay(level,index,x,bottom,width,height):
 var p=pt(x,bottom+height*.5,0.)
 if d.measuring:d.survey_bays.append(["DCEF",2,level,index,level==0,p.x,p.z,p.y,width,height])
 if level==0:
  if not d.entrance_points.has("DCEF"):d.entrance_points["DCEF"]=[]
  d.entrance_points["DCEF"].append([p,f.basis.z,f.basis.x,height])
  if d.measuring:d.survey_doors.append(["DCEF",p,f.basis.z,f.basis.x,height,width,2,index])

func seven_leaf(x,y,side,opened):
 var color=Color("222121")
 var hinge=x+side*.687
 var step=side*(.615 if opened else -.679)
 var depth=.158 if opened else .012
 for b in [.267,1.766]:
  beam(Vector3(hinge,y+b,.141),Vector3(hinge,y+b,.365),.036,color,2)
  box(hinge,y+b,.179,.093,.149,.032,color,2)
  beam(Vector3(hinge,y+b-.059,.351),Vector3(hinge,y+b+.059,.351),.034,color,2)
 for i in 7:
  var t=i/6.
  var u=hinge+step*t
  var z=.351+depth*t
  var b=2.073+.165*sqrt(1.-pow(1.-t,2.))
  beam(Vector3(u,y,z),Vector3(u,y+b+.089,z),.018 if i%6==0 else .009,color,2,6)
  dot(u,y+b+.046,z,.022,color,.026,2)
  if i<6:
   var top=2.073+.165*sqrt(1.-pow(1.-t-1./6.,2.))
   beam(Vector3(u,y+b,z),Vector3(u+step/6.,y+top,z+depth/6.),.016,color)
 for b in [.034,.267,.607,1.363,1.766]:
  beam(Vector3(hinge,y+b,.351),Vector3(hinge+step,y+b,.351+depth),.022,color,2)
 for b in [.436,.985,1.562]:
  var r=.159 if b==.985 else .091
  for s in S:
   for j in 12:
    var pair=[]
    for k in [j,j+1]:
     var a=TAU*k/12.
     var t=.5+s*r*(1.+cos(a))
     pair.append(Vector3(hinge+step*t,y+b+1.23*r*sin(a),.353+depth*t))
    beam(pair[0],pair[1],.011,color,2,5)

func seven_arch(x,y,r,rise,z,tone):
 for j in 24:
  var a=PI*j/24.
  var b=PI*(j+1)/24.
  var p=pt(x+r*cos(a),y+rise*sin(a),z)
  var q=pt(x+r*cos(b),y+rise*sin(b),z)
  m.layer(1).quad(p,q,pt(x+r*cos(b),y-.013,z),pt(x+r*cos(a),y-.013,z),f.basis.z,tone)

func seven_dormer(x):
 var oak=Color("492e25")
 var red=Color("883628")
 box(x,8.296,-1.38,1.041,1.116,1.676,oak)
 box(x,8.379,-.514,.573,.715,.094,Color("282021"))
 box(x,8.378,-.457,.473,.619,.034,Color("4b5862"),2)
 box(x,8.381,-.432,.027,.628,.034,oak)
 var apex=pt(x,9.505,-.544)
 var a=pt(x-.529,8.839,-.544)
 var b=pt(x+.529,8.839,-.544)
 m.layer(1).quad(a,b,apex,apex.lerp(a,.001),f.basis.z,oak)
 for s in S:
  for i in 5:
   var u=x+s*(.069+.14*i)
   var run=3.429-.273*i
   box(u,9.497-.171*i,-.253-run*.5,.249,.087,run,red.lightened((i%2)*.054),1,-s*.884)
   box(u,9.497-.171*i,-.239,.248,.158,.099,red,1,-s*.884)

func wekslarska_seven():
 zakatna_eight()
 m.group="Wekslarska_07"
 address=7
 var delta=Vector2(329.97-339.03,76.91-74.34)
 f=Transform3D(Basis(Vector3.UP,atan2(-delta.y,delta.x)),Vector3(339.03,5.502,-76.91))
 L=delta.length()
 h=7.49
 var yellow=Color("e2be69")
 var lime=Color("e4e0d6")
 var oak=Color("402b23")
 box(L*.5,3.54,.014,L,7.88,.272,lime)
 box(L*.5,1.737,.152,L,4.132,.047,yellow)
 box(L*.5,3.833,.188,L,.114,.082,IVORY)
 for edge in [[0.,1.02],[2.34,3.58],[5.44,6.81],[8.13,L]]:
  box((edge[0]+edge[1])*.5,.213,.197,edge[1]-edge[0],.687,.084,Color("af957b"))
 for i in 3:
  var u=[1.86,4.46,7.26][i]
  seven_bay(1,i,u,4.5085,1.125,1.827)
  box(u,5.455,.171,1.209,1.935,.072,Color("afa497"))
  box(u,5.422,.207,1.125,1.827,.044,IVORY)
  d.box(pt(u,5.422,.232),Vector3(1.002,1.701,.021),d.panes[0],f.basis.get_euler().y)
  box(u,5.768,.262,1.051,.078,.054,IVORY)
  box(u,5.174,.262,.074,1.181,.054,IVORY)
  box(u,4.486,.241,1.229,.045,.217,Color("706862"))
 # Keep the south block's random sequence after replacing five sash calls.
 for i in 5:rng.randf()
 for u in [1.68,7.47]:
  var bottom=.255 if u<4. else .302
  seven_bay(0,0 if u<4. else 2,u,bottom,1.248,2.059)
  var top=bottom+2.059
  box(u,bottom+1.029,.204,1.248,2.058,.079,oak)
  for s in S:box(u+.595*s,bottom+1.029,.227,.072,2.058,.143,oak)
  if u<4.:
   for b in [.884,1.165]:dot(u+.487,bottom+b,.314,.026,GILD,.113)
   box(u+.487,bottom+1.022,.368,.032,.31,.033,GILD,2)
  d.box(pt(u,bottom+1.052,.252),Vector3(1.106,1.963,.035),d.panes[0],f.basis.get_euler().y)
  seven_arch(u,top,.622,.153,.245,oak)
  arc(u,top,.259,.604,.151,.032,oak)
  box(u,bottom+1.703,.281,1.159,.061,.037,oak)
  box(u,bottom,.278,1.215,.063,.193,ROCK)
  if u>4.:box(u,bottom+1.034,.292,.097,2.061,.059,oak)
  for s in S:seven_leaf(u,bottom,s,u<4.)
 var x=4.51
 var spring=2.235
 seven_bay(0,1,x,.277,1.82,2.41)
 box(x,2.731,.209,2.613,1.041,.066,yellow.lightened(.11))
 box(x,1.257,.253,1.821,1.965,.072,oak)
 seven_arch(x,spring,.91,.694,.292,oak)
 arc(x,spring,.297,.936,.713,.041,Color("ad8248"))
 for s in S:
  box(x+s*.944,1.269,.225,.084,1.976,.095,Color("bd9958"))
  box(x+s*1.107,spring,.246,.414,.082,.182,LIME)
  for j in range(-5,21):
   var points=[]
   for k in 43:
    var a=.019+k*.021
    var y=.294+.143*j+.84*a
    if y>.296 and y<spring+.685*sqrt(1.-pow(a/.91,2.)):
     points.append(Vector3(x+s*a,y,.301))
   if points.size()>1:beam(points[0],points.back(),.008,Color("241a17"),2,5)
  for j in [1,2,3]:
   var a=j*.346
   beam(Vector3(x+s*.987*sin(a),spring+.76*cos(a),.25),Vector3(x+s*j*.419,3.243,.25),.009,Color("bc9b61"))
 box(x,1.6,.313,.036,2.651,.036,Color("201715"))
 box(x-.091,1.28,.318,.072,.229,.083,IRON)
 box(x-.142,1.314,.368,.143,.029,.045,GILD,2)
 box(3.21,.776,.211,.307,.308,.085,Color("b18325"))
 box(6.068,.628,.215,.421,.721,.089,Color("372f2c"))
 for u in [4.51,7.47]:
  dot(u,3.087,.258,.092,IRON,.204)
  dot(u,3.087,.363,.067,LIME)
 box(8.799,3.489,.217,.237,.241,.097,ASH)
 box(8.799,3.489,.271,.207,.211,.021,IVORY)
 plaque(8.799,3.489,.286,"7",.131,BLUE)
 step_band(L*.5,7.299,.198,L,lime)
 for u in [.096,L-.089]:
  beam(Vector3(u,-.064,.299),Vector3(u,7.44,.299),.067,ASH if u<1. else oak,2)
  for y in [.97,3.951,6.82]:
   beam(Vector3(u,y,.299),Vector3(u,y+.041,.299),.082,IRON)
   beam(Vector3(u,y+.02,.14),Vector3(u,y+.02,.299),.019,IRON)
 beam(Vector3(.021,7.454,.367),Vector3(L-.015,7.454,.367),.093,ASH,2)
 # One continuous stack at the join, shared by both gutter levels.
 var riser=L-.089
 var fifth=Vector3(329.965,5.68,-74.338)
 var along=fifth.direction_to(Vector3(318.965,5.68,-70.978))
 var socket=f.affine_inverse()*(fifth+along*.037+Vector3.UP*9.739+along.cross(Vector3.UP)*.427)
 beam(Vector3(riser,7.408,.299),Vector3(riser,9.782,.299),.067,oak,2)
 beam(Vector3(riser,9.748,.299),socket,.067,oak,2)
 for y in [7.811,9.415]:
  beam(Vector3(riser,y,.299),Vector3(riser,y+.049,.299),.086,IRON,2)
  beam(Vector3(riser,y+.023,.299),Vector3(L+.118,y+.023,.091),.024,IRON,2)
 for u in [3.6,6.56]:seven_dormer(u)
 for j in 17:
  var z=-.327*j
  beam(Vector3(.021,7.488-.621*z,z+.172),Vector3(L-.021,7.488-.621*z,z+.172),.028,Color("713a2d"),1,6)
  m.box(pt(L*.5,7.551-.621*z,z),Vector3(L+.022,.093,.422),Color("904e3a").darkened((j%3)*.035),1,0.,f.basis*Basis(Vector3.RIGHT,.554))
 for s in S:
  var ix=L*.5+s*(L*.5-.061)
  var a=Vector3(ix,7.433,.034)
  var b=Vector3(ix,10.839,-5.274)
  var c=Vector3(ix,7.419,-5.274)
  m.layer(1).quad(f*a,f*b,f*c,f*c.lerp(a,.001),f.basis.x*s,Color("d1b785"))
