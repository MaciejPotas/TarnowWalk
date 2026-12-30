extends "res://v660/east.gd"
# Surveyed facade planes from GUGiK. Details reference F156 (Plac Ofiar
# Katynia, Piłsudskiego 3), F112 and F119 (Wałowa 19).
const VERMILION=Color("ad5340")
const PLASTER=Color("e5d9bb")
const BASEMENT=Color("84766d")
const COURT_Y=8.356
const COURT_LEFT=Vector2(157.514,-172.703)
const COURT_RIGHT=Vector2(170.434,-179.542)
const COURT_BACK_L=Vector2(153.028,-181.86)
const COURT_BACK_R=Vector2(166.677,-189.285)

# The original grade descended more than two metres under the visible slab.
# Tie the underlying terrain to the inner yard and feather the gate apron
# back into the square. Leave the external side of the retaining walls alone.
static func court_grade(district):
 var axis=COURT_LEFT.direction_to(COURT_RIGHT)
 var mid=(COURT_LEFT+COURT_RIGHT)*.5
 var outline=PackedVector2Array([COURT_LEFT,COURT_RIGHT,COURT_BACK_R,COURT_BACK_L])
 for z in range(-190,-168):
  for x in range(152,172):
   var pos=Vector2(x,z)
   var across=(pos-mid).dot(axis)
   var out=axis.cross(pos-mid)
   var influence=(1.-smoothstep(1.38,2.52,absf(across-.59)))*(1.-smoothstep(.59,3.34,out))
   var inside=Geometry2D.is_point_in_polygon(pos,outline)
   if not inside and (out<0. or influence<=0.):continue
   var k=3*((z-district.Z)*district.W+x-district.X)
   var target=COURT_Y-.018
   if inside:district.data[k]=target
   else:district.data[k]=lerpf(district.data[k],target,influence)

func place(a:Vector2,b:Vector2,elevation:float):
 var v=b-a
 L=v.length()
 f=Transform3D(Basis(Vector3.UP,-v.angle()),Vector3(a.x,elevation,a.y))

func streets(district):
 d=district
 rng.seed=301219
 address=3
 m.group="Pilsudskiego_3_DDB5"
 grades[m.group]=-2.427
 square()
 m.group="Walowa_19_DB95"
 grades[m.group]=3.781
 bookshop()
 m.group="Katedralny_3_E16F"
 grades[m.group]=8.073
 close_footings()
 kanonia()
 m.group="Bandrowskiego_6_0F7F"
 grades[m.group]=-6.734
 barracks()
 install_fronts()

func base_course():
 box(L*.5,6.6,.046,L+.055,16.603,.203,PLASTER)
 box(L*.5,.014,.101,L+.076,3.319,.247,BASEMENT)
 for k in 10:box(L*.5,1.897+k*.364,.174,L+.031,.342,.143,Color("d4cbb9"))
 for y in [1.579,5.395,14.334,14.721]:
  box(L*.5,y,.224,L+.149,.121,.378,ROCK if y<2. else VERMILION)
 box(L*.5,14.812,.246,L+.165,.081,.423,SLATE,2)
 d.barrier(pt(L*.5,1.326,.106),Vector3(L,5.772,.356)).basis=f.basis

func finial_gable():
 # Profile cut into the attic dormer, with a round stucco medallion.
 var mid=L*.5
 for i in 36:
  var r=(i+.5)/36.
  var dist=absf(r-.5)*2.
  var rise=3.485-dist*1.438-maxf(.0,dist-.73)*2.276
  box(r*L,14.77+rise*.5,-.511,L/36.+.009,rise+.016,1.379,PLASTER)
  box(r*L,14.77+rise-.158,.217,L/36.+.009,.287,.119,VERMILION)
  box(r*L,14.77+rise+.011,-.529,L/36.+.016,.139,1.824,SLATE)
 for s in S:
  var u=mid+s*L*.217
  sash(u,15.675,1.147,1.489,DARK_OAK,2,false,.269)
  box(mid+s*.747,16.052,.242,.147,2.426,.179,VERMILION)
  box(mid+s*(mid-.139),15.422,.237,.212,1.429,.15,VERMILION)
  beam(Vector3(u-.66,16.42-s*.265,.321),Vector3(u+.66,16.42+s*.265,.321),.093,IVORY)
 arc(mid,16.749,.338,.481,.442,.065,IVORY,.0,TAU)
 for k in 12:
  var a=k*TAU/12.
  beam(Vector3(mid,16.749,.33),Vector3(mid+.378*cos(a),16.749+.354*sin(a),.339),.029,ROCK)

func paired(gable:bool):
 base_course()
 if gable:
  box(L*.5,9.899,.193,L-.146,8.941,.16,VERMILION)
  finial_gable()
 for s in S:
  var x=L*(.5+s*.229)
  box(x,.682,.237,1.301,1.55,.09,ROCK)
  box(x,.672,.31,1.091,1.398,.082,STOUT)
  for k in 6:box(x+(k-2.5)*.167,.694,.367,.032,1.431,.034,IRON,2)
  sash(x,3.426,1.265,2.644,DARK_OAK,2,false,.314)
  box(x,9.928,.302,2.291,8.294,.134,IVORY)
  box(x,9.815,.374,1.99,7.99,.093,Color("dbcfb7"))
  for y in [7.488,12.113]:
   sash(x,y,1.394,2.555,DARK_OAK,2,false,.47)
  box(x,9.807,.481,1.96,1.279,.152,IVORY)
  arc(x,9.652,.579,.448,.386,.061,LIME,0.,TAU)
  for side in S:
   arc(x+side*1.036,10.48,.57,.594,.521,.077,IVORY,PI if side>0. else PI*1.5,PI*1.5 if side>0. else TAU)
  box(x,10.526,.481,1.288,.114,.331,ROCK)
  box(x,5.833,.472,1.875,.081,.232,ROCK)
 for i in 9:
  var u=(i-4)*.134
  box(L*.5+u,13.858+absf(u)*.314,.316,.113,.481,.125,IVORY,1,u*.598)

func square():
 # The circular protrusion on the east faces the back yard. The public
 # corner is the west chamfer that turns towards Wałowa 12 (D99D).
 place(Vector2(69.595,-234.108),Vector2(69.405,-229.518),-2.427)
 base_course()
 for y in [3.411,7.441,12.113]:
  sash(L*.5,y,1.565,2.639,STOUT,2,false,.319)
  if y>4.:
   for s in S:box(L*.5+s*1.196,y,.268,.141,2.819,.146,VERMILION)
 place(Vector2(68.915,-229.518),Vector2(68.845,-227.124),-2.427)
 base_course()
 for y in [3.411,7.441,12.113]:sash(L*.5,y,1.164,2.635,STOUT,2,false,.301)
 place(Vector2(68.845,-227.124),Vector2(68.645,-220.288),-2.427)
 paired(true)
 place(Vector2(71.766,-215.234),Vector2(76.595,-209.838),-2.427)
 paired(true)
 var points=[Vector2(68.645,-220.288),Vector2(69.125,-218.568),Vector2(69.955,-217.258),Vector2(70.813,-216.3),Vector2(71.766,-215.234)]
 for i in 4:
  place(points[i],points[i+1],-2.427)
  base_course()
  var x=L*.5
  if i in [0,1,2]:
   for y in [7.462,11.882]:sash(x,y,L*.752,2.887,STOUT,2,false,.397)
   if i==1:
    box(x,2.397,.308,L,5.061,.144,STOUT)
    for s in S:
     box(x+s*.367,2.584,.596,.706,4.217,.083,STOUT)
     box(x+s*.367,2.912,.661,.571,2.77,.073,SLATE,2)
     box(x+s*.367,.989,.643,.554,.821,.096,DARK_OAK)
     box(x+s*.367,.986,.703,.412,.693,.039,WOOD)
     box(x+s*.093,1.644,.766,.04,.47,.121,GILD)
    box(x,-.183,.601,L+.148,1.359,1.297,ROCK)
    display_light(x,4.104,.811,3.991,1.369)
   else:sash(x,3.476,.956,2.601,STOUT,2,false,.356)
  box(x,13.876,.252,L-.151,.879,.17,IVORY)
  arc(x,13.896,.373,.216,.203,.061,ROCK,0.,TAU)
  dot(x,13.896,.383,.103,VERMILION)
  var extra=[.481,.437,.14,.08][i]
  box(x,10.141,.713,L+extra,.227,1.54,ROCK)
  box(x,10.019,.726,L+extra,.073,1.497,VERMILION)
  grill(x,10.263,1.435,L+extra,1.052,true)
  if i in [0,3]:
   var dx=.0 if i==0 else L
   for k in 8:box(dx,10.783,.283+k*.158,.036,1.052,.039,IRON)
   box(dx,11.317,.821,.056,.06,1.242,IRON)
 for panel in [[Vector2(83.555,-227.678),Vector2(83.745,-233.688)],[Vector2(85.095,-224.688),Vector2(85.965,-225.908)],[Vector2(85.965,-225.908),Vector2(85.395,-227.258)]]:
  place(panel[0],panel[1],-1.718)
  var count=2 if L>3. else 1
  for k in count:
   for y in [3.461,7.652,12.087]:sash(L*(k+.5)/count,y,minf(1.364,L*.619),2.421,STOUT,2,false,.218)
func bookshop():
 # At the two bends in the street the earlier generator clipped a shop
 # opening between facade segments. Fit one complete bay below the sign.
 var ends=[Vector2(123.385,-203.228),Vector2(133.465,-208.908),Vector2(139.385,-211.928),Vector2(155.755,-219.788),Vector2(165.755,-223.878)]
 var axes=[[1.66,5.25,9.163],[1.23,4.865],[1.46,5.425,9.48,12.55,15.85],[2.45,5.52,8.73]]
 var leaf=Color("acc287")
 var deeper=Color("80965f")
 for i in 4:
  place(ends[i+1],ends[i],3.781)
  var y0=[10.67,10.68,10.72,10.87][i]
  var cap=[15.55,15.55,15.57,15.78][i]
  box(L*.5,12.49,.18,L+.012,5.873,.169,leaf)
  box(L*.5,cap-.217,.303,L,.13,.286,IVORY)
  box(L*.5,cap-.096,.325,L,.116,.327,ROCK)
  box(L*.5,9.726,.142,L,.493,.152,deeper)
  for j in axes[i].size():
   var u=axes[i][j]
   var center=y0+1.828
   sash(u,center,1.56,3.54,STOUT,2,false,.319)
   for side in S:
    box(u+side*.934,6.826,.144,.146,4.27,.228,IVORY)
    box(u+side*.928,8.886,.216,.306,.179,.319,LIME)
    box(u+side*.946,y0+.09,.408,.263,.421,.289,IVORY)
    for k in 6:
     box(u+side*(1.021+.025*sin(k*1.1)),center-1.304+.51*k,.361,.061,.477,.149,PLASTER)
   step_band(u,9.014,.212,2.173,IVORY)
   step_band(u,y0+3.717,.444,2.211,LIME)
   arc(u,y0+3.701,.523,.976,.541,.067,IVORY)
   dot(u,y0+3.931,.533,.199,PLASTER,.121)
   for s in S:
    arc(u+s*.463,y0+3.807,.543,.164,.124,.038,LIME,-.44,PI+.44)
    dot(u+s*.711,9.693,.261,.096,IVORY)
   if (i==1 and j==1) or (i==2 and j==0):
    # Existing gallery has its own slab, stems and wrought iron.
    sash(u,6.556,1.453,3.574,STOUT,2,false,.234)
    box(u,4.745,.244,1.856,.096,.441,ROCK)
    for s in S:
     beam(Vector3(u+s*.947,4.526,.834),Vector3(u+s*.947,3.892,.142),.109,IVORY)
  for u in [.204,L-.204]:
   for k in 9:
    box(u,4.254+.597*k,.139,.387,.568,.268,leaf)
  if i==2:
   # The second sign sat above the wrong shop. Occupy its full panel.
   box(6.179,3.398,.313,2.57,.639,.161,leaf)
   plaque(6.179,3.389,.478,"ROSSMANN",.288,Color("be3637"))
   for x in [6.179,10.896]:
    box(x,1.687,.212,2.24,2.808,.218,IVORY)
    d.box(pt(x,1.739,.345),Vector3(1.955,2.55,.063),d.panes[0],f.basis.get_euler().y)
    box(x,1.731,.392,.078,2.606,.081,STOUT)
    box(x,2.564,.399,2.01,.087,.078,STOUT)
   var e=15.611
   box(e,1.56,.158,2.359,3.522,.17,leaf)
   box(e,1.491,.298,2.036,3.149,.161,STOUT)
   for s in S:
    box(e+s*.502,1.511,.405,.901,2.782,.112,SLATE,2)
    box(e+s*.119,1.177,.511,.047,.439,.109,IVORY,2)
   d.barrier(pt(e,1.513,.211),Vector3(2.223,3.332,.51)).basis=f.basis
   for x in [6.179,10.896,15.611]:display_light(x,2.937,.772,2.166,.484)
 place(ends[1],ends[0],3.781)
 var x=1.664
 box(x,1.534,.167,2.781,3.154,.248,PATINA)
 box(x,1.618,.314,2.512,2.621,.101,STOUT)
 for j in 3:
  var c=x+.824*(j-1)
  box(c,1.64,.391,.747,2.444,.074,Color("483a35"))
  for k in 4:
   var y=.457+k*.561
   box(c,y,.479,.776,.057,.206,WOOD)
   for t in 9:
    var u=c+(t-4)*.078
    var tall=.226+((j*5+t+3*k)%6)*.035
    box(u,y+.028+tall*.5,.501,.068,tall,.137,[BRICK,SLATE,OCHRE,IVORY,PATINA][(t*3+j+k)%5])
    box(u,y+tall*.736,.576,.051,.023,.012,LIME)
  box(c,2.787,.497,.646,.057,.127,IVORY,4)
  box(c+.39,1.637,.629,.058,2.617,.064,PATINA)
 box(x,3.281,.397,2.795,.544,.174,Color("883832"))
 plaque(x,3.285,.496,"bookbook",.28,IVORY)
 box(x,.204,.446,2.877,.187,.688,ROCK)
 display_light(x,2.801,.674,2.912,.949)
 d.barrier(pt(x,1.394,.287),Vector3(2.799,3.177,.653)).basis=f.basis
 var gate=4.625
 box(gate,3.951,.636,3.306,.179,1.308,ROCK)
 grill(gate,4.056,1.271,3.282,1.072,true)
 for side in S:
  box(gate+side*1.633,4.576,.703,.049,1.088,1.169,IRON,2)
  beam(Vector3(gate+side*1.214,3.863,1.163),Vector3(gate+side*1.214,3.249,.106),.122,ROCK)
  for k in 6:box(gate+side*1.634,4.597,.241+.161*k,.028,1.036,.031,IRON,2)
 sash(gate,5.988,1.659,3.731,STOUT,2,false,.319)
 box(gate,1.544,.073,2.411,3.374,.306,PATINA)
 for side in S:
  var u=gate+side*.536
  box(u,1.368,.269,1.012,2.746,.159,STOUT)
  box(u,1.652,.364,.822,1.817,.101,SLATE,2)
  box(u,.407,.364,.804,.421,.085,WOOD)
  box(gate+side*.126,1.142,.491,.053,.449,.106,GILD,2)
  box(gate+side*1.177,1.328,.363,.187,2.844,.302,LIME)
 for k in 21:
  var u=(k-10)*.103
  var dy=.669*sqrt(maxf(0.,1.-pow(u/1.112,2.)))
  box(gate+u,2.651+dy*.5,.311,.106,dy+.023,.171,SLATE,2)
 arc(gate,2.647,.376,1.176,.72,.126,IVORY)
 box(gate,2.661,.424,2.182,.077,.067,DARK_OAK)
 box(gate,.039,.434,2.615,.139,.644,ROCK)
 d.barrier(pt(gate,1.392,.183),Vector3(2.44,3.281,.416)).basis=f.basis

func close_footings():
 # The approaches mesh A556 is narrower at the back than the parcel.
 # Follow its actual footprint, including the recessed courtyard.
 var ring=[Vector2(166.418,-194.705),Vector2(164.963,-198.237),Vector2(144.887,-188.06),Vector2(152.433,-170.833),Vector2(157.514,-172.703),Vector2(153.028,-181.86),Vector2(166.677,-189.285),Vector2(170.434,-179.542),Vector2(174.763,-180.869),Vector2(172.731,-195.318),Vector2(170.271,-193.74)]
 for i in ring.size():
  place(ring[i-1],ring[i],8.073)
  var count=ceili(L/1.103)
  var width=L/count
  for j in count:
   var x=(j+.5)*width
   var low=.0
   for s in [-.5,.0,.5]:
    var point=pt(x+s*width,0.,.0)
    low=minf(low,d.height(point.x,point.z)-8.073-.707)
   box(x,(low+.883)*.5,.0,width+.042,.883-low,.296,BASEMENT)
   for k in ceili(-low/.31):
    var y=-.074-.31*k
    box(x,y,.0,width-.018,.299,.289,[ROCK,Color("ad9f8b"),Color("baad97")][(i+j+2*k)%3])
  box(L*.5,.126,.0,L+.033,.194,.382,PLASTER)
  box(L*.5,.241,.0,L+.059,.056,.402,ROCK)
  d.barrier(pt(L*.5,-2.36,.0),Vector3(L+.021,5.186,.269)).basis=f.basis

func barracks():
 # Bandrowskiego 6. The longer public elevation runs along the east edge.
 # The bays follow the photographed 5 + 3 + 3 + 3 + 5 arrangement.
 address=61
 var points=[Vector2(-374.91,349.72),Vector2(-374.97,336.41),Vector2(-376.59,336.46),Vector2(-376.66,326.4),Vector2(-376.29,326.39),Vector2(-376.3,316.19),Vector2(-376.63,316.2),Vector2(-376.66,306.53),Vector2(-374.86,306.51),Vector2(-374.67,291.38)]
 points[0]=Vector2(-374.9,351.33)
 var ashlar=Color("dfc7a6")
 var brick=Color("a05c44")
 var chalk=Color("ece7d9")
 for i in 9:
  place(points[i],points[i+1],-6.734)
  var bays=[5,0,3,0,3,0,3,0,5][i]
  var mid=L*.5
  box(mid,2.528,.096,L+.027,16.062,.146,brick)
  box(mid,-1.938,.141,L,6.661,.213,Color("724734"))
  for y in [1.341,5.447,5.711,6.363,10.013,10.321,10.601]:
   box(mid,y,.212,L+.115,.142,.332,ashlar)
  box(mid,10.714,.255,L+.144,.092,.464,SLATE,2)
  var n=ceili(L/.469)
  for k in n:
   box(L*(k+.5)/n,10.211,.299,.186,.202,.191,ashlar)
  if bays==0:continue
  if i in [0,4,8]:
   for s in S:
    var u=mid+s*(mid-.343)
    for k in 23:
     box(u,1.576+k*.368,.248,.775,.337,.271,ashlar)
    box(u,5.984,.242,.844,.652,.263,ashlar)
    box(u,9.816,.209,.913,.436,.369,ashlar)
    box(u,.086,.221,.913,2.282,.262,ROCK)
  for k in bays:
   var x=.52+(L-1.04)*(k+.5)/bays
   var center=i==4 and k==1
   if i==4:
    for s in S:
     if center:
      for j in 23:box(x+s*1.541,1.548+j*.368,.244,.699,.336,.231,ashlar)
      box(x+s*1.542,6.,.305,.776,.714,.251,ROCK)
   for level in 2:
    var door=center and level==0
    var sill=.927 if door else 1.64+4.783*level
    var spring=4.473+4.764*level
    var w=1.654 if door else 1.321
    var y=(sill+spring)*.5
    var height=spring-sill
    box(x,y,.21,w+.309,height+.089,.145,ashlar)
    box(x,y,.287,w+.126,height,.083,STOUT)
    if door:
     for s in S:
      box(x+s*.397,y,.36,.743,height-.123,.082,DARK_OAK)
      for j in 3:
       box(x+s*.397,1.486+j*1.099,.409,.59,.967,.044,WOOD)
       box(x+s*.397,1.486+j*1.099,.441,.511,.853,.041,STOUT)
      box(x+s*.106,2.325,.503,.046,.388,.092,GILD,2)
      box(x+s*1.607,2.56,.448,.427,.377,.073,ROCK)
     for j in 4:
      box(x,.133+j*.206,1.269-.278*j,2.34,.425+j*.401,.386,ROCK)
      box(x,.336+j*.206,1.267-.278*j,2.412,.041,.403,ashlar)
     d.barrier(pt(x,.473,.803),Vector3(2.439,.363,1.365)).basis=f.basis*Basis(Vector3.RIGHT,.592)
    else:
     d.box(pt(x,y,.349),Vector3(w-.064,height,.059),d.panes[1 if (k+level*5+i*7)%11==1 else 0],f.basis.get_euler().y)
     for s in [-1.,.0,1.]:box(x+s*(w*.5-.041),y,.41,.067,height,.089,chalk)
     for j in 4:box(x,sill+j*height/4.,.407,w,.038 if j!=3 else .101,.069,chalk)
     box(x,sill-.067,.356,w+.314,.109,.272,ROCK)
     if level==1:
      box(x,5.971,.243,w+.271,.521,.177,ashlar)
      box(x,5.971,.341,w-.064,.374,.058,Color("b0805d"))
    var radius=w*.5
    for j in 15:
     var u=(j-7)*w/15.
     var dy=.31*(1.-pow(u/radius,2.))
     box(x+u,spring+dy*.5,.34,w/15.+.002,dy+.008,.075,STOUT if door else SLATE,2)
    for j in 10:
     var u=(j*.2-1.)*radius
     var v=u+radius*.2
     beam(Vector3(x+u,spring+.31*(1.-pow(u/radius,2.)),.41),Vector3(x+v,spring+.31*(1.-pow(v/radius,2.)),.41),.039,chalk)
     beam(Vector3(x+u*1.192,spring+.128+.317*(1.-pow(u/radius,2.)),.286),Vector3(x+v*1.192,spring+.128+.317*(1.-pow(v/radius,2.)),.286),.117,ashlar)
    box(x,spring+.142,.404,.061,.356,.072,chalk)
    box(x,spring+.55,.396,.291,.428,.21,IVORY)
    arc(x,spring+.54,.511,.103,.155,.029,ROCK,0.,TAU)
   if not center:
    var basement=pt(x,0.,.0)
    var level_y=d.height(basement.x,basement.z)-f.origin.y
    if level_y<.893:
     box(x,.931,.269,.94,.442,.106,ROCK)
     box(x,.925,.348,.827,.349,.089,STOUT)
     for j in 6:box(x+(j-2.5)*.123,.932,.398,.018,.349,.019,IRON)
  if i==4:
   for j in 50:
    var u=(j+.5)/50.
    var rise=2.537*(1.-absf(u-.5)*2.)
    box(L*u,10.667+rise*.5,-.621,L/50.+.018,rise+.016,1.706,ashlar)
   for s in S:
    beam(Vector3(mid+s*(mid+.131),10.593,.351),Vector3(mid,13.283,.351),.161,ashlar)
    beam(Vector3(mid+s*(mid+.139),10.809,.371),Vector3(mid,13.475,.371),.083,SLATE)
    for j in 11:
     box(mid+s*(.321+.371*j),12.722-.193*j,.407,.144,.143,.174,IVORY)
    for k in 7:
     arc(mid+s*(.663+.231*k),11.093,.393,.261,.516-.044*k,.053,IVORY)
   arc(mid,11.616,.437,.521,.611,.123,IVORY,0.,TAU)
   box(mid,11.641,.431,.757,.826,.178,ROCK)
  if i in [0,8]:
   var u=L-.083 if i==0 else .094
   beam(Vector3(u,.014,.468),Vector3(u,10.473,.468),.071,SLATE,2)
  d.barrier(pt(mid,1.982,.143),Vector3(L,8.231,.376)).basis=f.basis

func kanonia():
 # F235, Pałacyk Kanonicki. Courtyard slab follows the A556 footprint,
 # separate from the street so the retaining wall remains visible outside.
 var left=COURT_LEFT
 var right=COURT_RIGHT
 var back_left=COURT_BACK_L
 var back_right=COURT_BACK_R
 var level=COURT_Y
 var plaster=Color("f0dfb8")
 var oak=Color("724332")
 var iron=Color("2d2b2c")
 var a=Vector3(left.x,level,left.y)
 var b=Vector3(right.x,level,right.y)
 var c=Vector3(back_right.x,level,back_right.y)
 var e=Vector3(back_left.x,level,back_left.y)
 m.layer(1).quad(a,b,c,e,Vector3.UP,Color("938e83"))
 var floor_body=StaticBody3D.new()
 floor_body.name="Katedralny_3_Court"
 var col=CollisionShape3D.new()
 col.shape=ConcavePolygonShape3D.new()
 col.shape.backface_collision=true
 col.shape.set_faces(PackedVector3Array([a,c,b,a,e,c]))
 floor_body.add_child(col)
 d.add_child(floor_body)
 for plane in [[back_left,back_right],[left,back_left],[back_right,right]]:
  place(plane[0],plane[1],level)
  var bays=5 if plane[0]==back_left else 3
  box(L*.5,4.511,.176,L+.112,9.362,.397,plaster)
  d.barrier(pt(L*.5,1.951,.211),Vector3(L,4.33,.447)).basis=f.basis
  for y in [.29,4.138,4.372,8.936,9.172]:
   box(L*.5,y,.368,L+.088,.157,.262,ROCK if y<1. else LIME)
  for j in bays:
   var x=L*(j+.5)/bays
   sash(x,6.53,1.277,2.117,DARK_OAK,2,false,.461)
   step_band(x,7.99,.541,1.846,LIME)
   box(x,4.952,.409,1.271,.524,.116,IVORY)
   box(x,4.948,.477,1.143,.401,.067,plaster)
   if (bays==5 and j==2) or (bays==3 and j==1):
    box(x,1.536,.409,1.781,3.376,.213,ROCK)
    box(x,1.52,.527,1.576,3.061,.144,STOUT)
    for s in S:
     box(x+s*.375,1.171,.61,.697,2.32,.072,oak)
     box(x+s*.375,1.672,.671,.538,1.097,.064,SLATE,2)
     box(x+s*.093,1.16,.727,.038,.277,.083,GILD,2)
    box(x,2.696,.621,1.366,.53,.071,SLATE,2)
    box(x,.043,.674,1.991,.105,.632,ROCK)
   else:
    sash(x,2.151,1.327,2.264,STOUT,2,false,.457)
    grill(x,1.014,.662,1.291,2.227)
  for side in S:
   var u=L*.5+side*(L*.5-.427)
   beam(Vector3(u,.084,.627),Vector3(u,9.243,.627),.063,SLATE,2)
 place(left,right,level)
 var mid=L*.5
 # OSM footway 913956782 ends at the rear door. The two carriage leaves
 # are shown swung into the courtyard. Keep the wicket and fence solid.
 box(mid+.644,-.113,.23,2.577,.226,.474,ROCK)
 var sill=d.barrier(pt(mid+.644,-.113,.23),Vector3(2.577,.226,.474))
 sill.basis=f.basis
 sill.name="Katedralny_3_Sill"
 for s in S:
  var reach=mid-1.947
  var x=mid+s*(1.947+reach*.5)
  box(x,-.417,.003,reach,1.021,.441,BASEMENT)
  var fence=d.barrier(pt(x,.814,.0),Vector3(reach,3.479,.411))
  fence.basis=f.basis
  fence.name="Katedralny_3_FenceL" if s<0. else "Katedralny_3_FenceR"
  box(x,.086,.0,reach,.614,.411,ROCK)
  box(x,.766,.0,reach,.844,.32,BASEMENT)
  for k in 8:
   for j in 17:
    var px=x+reach*((j+.5)/17.-.5)
    box(px,.419+k*.103,.001,reach/17.-.012,.094,.373,[BRICK,TERRA,RUSSET,Color("904e36")][(j+3*k+int(j*k/7))%4])
  box(x,1.236,.0,reach,.139,.456,ROCK)
  for y in [1.341,2.061,2.278]:box(x,y,.031,reach,.042,.053,iron,2)
  for k in 32:
   var u=x+reach*((k+.5)/32.-.5)
   box(u,1.887,.0,.029,1.217,.033,iron,2)
   box(u,2.516,.0,.083,.086,.053,iron,2,.785)
   arc(u,2.176,.021,.076,.087,.013,iron,.0,TAU)
  for k in 3:box(x+reach*(k-1)*.349,1.926,.0,.084,1.456,.09,iron)
 var gate_frame=f
 for i in 3:
  var x=mid+(i-1)*1.289
  if i>0:
   var sign_x=1. if i==1 else -1.
   var hinge=x-sign_x*.6445
   f=gate_frame*Transform3D(Basis(Vector3.UP,sign_x*PI*.5),Vector3(hinge,0.,0.))
   x=sign_x*.6445
  var leaf=d.barrier(pt(x,1.307,.037),Vector3(1.323,2.614,.223))
  leaf.basis=f.basis
  leaf.name="Katedralny_3_Leaf%d"%i
  box(x,.831,.001,1.279,1.561,.11,STOUT)
  for j in 13:box(x+(j-6)*.097,.856,.068,.091,1.419,.048,oak.lightened(.025*(j%3)))
  for s in S:
   box(x+s*.628,1.289,.085,.081,2.613,.131,iron,2)
   beam(Vector3(x+s*.599,.467,.129),Vector3(x-s*.599,1.551,.129),.026,iron,2)
  for y in [.077,.446,1.578,2.368,2.544]:box(x,y,.104,1.284,.062,.083,iron,2)
  for k in 8:box(x+(k-3.5)*.148,2.054,.054,.032,.937,.042,iron,2)
  for k in 8:box(x,1.032,.176,.129,.582,.058,iron,2,k*PI/8.)
  dot(x,1.032,.216,.114,ROCK)
  arc(x,2.553,.142,.258,.28,.028,iron)
 f=gate_frame
 box(mid+2.318,2.032,.146,.414,.344,.105,STOUT)
 plaque(mid+2.318,2.027,.208,"3",.193,IVORY)
