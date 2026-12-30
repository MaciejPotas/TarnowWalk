extends "res://v660/kazimierza.gd"

# Fronts at Goldhammera 5 and 3. Keep the survey roof and other planes.
# The return of no. 3 is only partially visible in the street photograph.
const FRONTS={
 "DABC":[[302.96,-315.99],[298.46,-290.12]],
 "DAC1":[[296.47,-279.17],[295.67,-274.52],[315.82,-278.47]]
}
const PLASTER_G=Color("f7efdf")
const STONE_G=Color("c49f7d")
const OCHRE_G=Color("d4a669")
const RUST_G=Color("93554b")

static func owns(r):
 for corner in FRONTS.get(r[0],[]):
  if Vector2(r[1],r[2]).distance_to(Vector2(corner[0],corner[1]))<.002:return true
 return false

func streets(district):
 d=district
 rng.seed=503
 m.group="Goldhammera_5_DABC"
 grades[m.group]=3.46
 address=5
 plane(Vector2(302.96,-315.99),Vector2(298.46,-290.12))
 goldhammera_palace([.077,.206,.338,.496,.642,.763,.915],true)
 plane(Vector2(298.46,-290.12),Vector2(315.63,-288.64))
 goldhammera_palace([.128,.301,.576,.748,.901],false)
 m.group="Goldhammera_3_DAC1"
 grades[m.group]=3.54
 address=3
 plane(Vector2(296.47,-279.17),Vector2(295.55,-274.53))
 hotel(1,0)
 plane(Vector2(295.67,-274.52),Vector2(294.13,-265.46))
 hotel(3,1)
 plane(Vector2(315.82,-278.47),Vector2(297.23,-279.78))
 hotel(5,2)
 install_fronts()
 print("TW660 Goldhammera ",JSON.stringify([7,5,4,5]))
 return 5

func goldhammera_palace(axes,front):
 wall(20.097,9.087,PLASTER_G,STONE_G,.174,true)
 box(.5*L,4.114,.246,L,1.948,.166,STONE_G.darkened(.094))
 for j in 9:
  var y=5.353+j*.413
  box(.5*L,y,.284,L,.356,.169,STONE_G)
  box(.5*L,y-.183,.327,L,.052,.098,STONE_G.darkened(.26))
  for k in int(L/1.76):
   box((k+.32+(j%2)*.5)*1.76,y,.375,.022,.352,.021,STONE_G.darkened(.247))
 for y in [4.996,9.153,10.171,14.578,19.914]:
  step_band(L*.5,y,.368,L,STONE_G)
 for j in int(L/.75):box(.347+j*.75,19.614,.433,.192,.301,.241,STONE_G)
 for j in axes.size():
  var x=L*axes[j]
  var center=front and j==3
  var entrance=front and j in [2,6]
  if center:
   portal(x,2.526,7.13,.119,1,Color("5e3827"),true,.557)
   for k in 13:
    var a=(k+.5)*PI/13.
    box(x+1.522*cos(a),7.13+1.522*sin(a),.613,.337,.426,.362,STONE_G,1,a-PI*.5)
   for s in S:
    for k in 7:box(x+s*1.516,4.066+.472*k,.567,.501,.412,.493,STONE_G)
    box(x+s*1.315,9.306,.984,.361,.552,1.323,STONE_G)
    dot(x+s*1.315,9.177,1.501,.224,STONE_G,.321)
   box(x,8.678,.809,.496,.783,.373,STONE_G)
   parapet(x,10.054,3.713,1.786,true)
   box(x-1.383,7.649,1.15,.036,.824,.766,EBONY)
   beam(Vector3(x-1.383,8.117,.391),Vector3(x-1.383,8.117,1.629),.034,IRON,2)
  elif entrance:
   portal(x,1.811,7.892,.202,2,Color("674739"),false,.511)
   for s in S:box(x+s*.96,5.934,.692,.149,4.345,.741,STONE_G)
   box(x,8.013,.699,2.064,.193,.732,STONE_G)
  else:
   plain_sash(x,6.422,1.585,2.667,IVORY,.485)
   step_band(x,5.021,.535,1.969,STONE_G)
   for s in S:
    box(x+s*.685,8.142,.498,.48,.433,.239,STONE_G,1,-.314*s)
    dot(x+s*.103,8.237,.717,.096,STONE_G.darkened(.17))
   box(x,8.188,.574,.479,.637,.225,STONE_G)
   dot(x,8.04,.718,.146,STONE_G)
  if not center:
   box(x,9.721,.317,1.831,.633,.133,STONE_G.darkened(.314))
   for k in 5:
    var u=x+(k-2)*.317
    box(u,9.736,.438,.116,.651,.151,STONE_G)
    for h in [9.557,9.912]:box(u,h,.452,.191,.144,.164,STONE_G)
  for k in 2:
   var y=11.771+k*4.641
   var h=3.237 if center and k==0 else 2.746
   plain_sash(x,y,1.53,h,IVORY,.439)
   for s in S:
    box(x+s*.856,y,.36,.175,h+.344,.219,STONE_G)
    box(x+s*.916,y+1.401,.526,.188,.512,.329,STONE_G)
    dot(x+s*.916,y+1.366,.703,.087,STONE_G)
   step_band(x,y+1.754,.42,2.164,STONE_G)
   if k==0:
    if center:
     for e in [0.,.132]:arc(x,13.553+e,.555,1.104,.555,.077,STONE_G)
    else:
     for s in S:
      for e in [0.,.105]:box(x+s*.556,13.779+e,.549,1.269,.083,.237,STONE_G,1,-s*.406)
  box(x,18.994,.327,.847,.263,.165,STONE_G)
  box(x,18.991,.432,.698,.132,.068,EBONY)
 downpipe(L*.565 if front else L*.411,20.034)

func hotel(n,section):
 wall(22.103,9.342,OCHRE_G,RUST_G,.178,true)
 for j in 11:box(L*.5,4.114+j*.469,.288,L,.039,.092,RUST_G.darkened(.34))
 for y in [4.427,9.392,18.343,21.942]:step_band(L*.5,y,.302,L,TRIM)
 for j in n:
  var x=L*(j+.5)/n
  if section==1 and j==0:
   portal(x,1.625,7.677,.144,1,Color("4e342d"),false,.472,true)
   step_band(x,7.912,.509,2.238,TRIM)
  else:
   plain_sash(x,6.446,1.293,2.912,IVORY,.354)
   box(x,8.012,.397,1.594,.43,.224,TRIM)
   for k in 5:box(x+.211*(k-2),6.018,.529,.03,2.01,.04,IRON,2)
  if section!=2 or j<3:
   for y in [11.66,16.014]:
    plain_sash(x,y,1.534,2.742,IVORY,.348)
    box(x,y+1.423,.409,1.743,.207,.185,TRIM)
   plain_sash(x,20.075,1.444,1.662,IVORY,.371)
  var u=x+L*.385/n
  box(u,14.059,.345,.479,8.381,.316,TRIM)
  box(u,9.799,.354,.416,.416,.319,TRIM,1,PI/4.)
  box(u,17.549,.417,.542,.13,.255,TRIM)
 downpipe(.061,21.97)
