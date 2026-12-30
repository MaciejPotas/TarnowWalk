extends "res://v660/zydowska.gd"

# Facing Rybna, lot E0B1. Tile module and motifs scaled between the six
# surviving window axes. Ridge and the party walls remain on the GML lot.
const TILE_GOLD=Color("c9a96f")
const TILE_ROSE=Color("863e39")
const TILE_MORTAR=Color("8b7854")
const BUFF=Color("ead5b4")
const CREAM_STONE=Color("eed9b7")
const FOREST=Color("23433b")

func streets(district):
 d=district
 rng.seed=220211
 address=2
 m.group="Rybna_2_E0B1"
 grades[m.group]=5.76
 plane(Vector2(268.86,-198.44),Vector2(272.24,-216.89))
 wall(19.503,10.578,TILE_GOLD,BUFF)
 box(L*.5,18.653,.246,L,1.324,.114,CREAM_STONE)
 step_band(L*.5,18.046,.319,L,BUFF)
 for k in 10:box(L*.5,6.487+k*.424,.246,L,.019,.02,CARVED)
 var spacing=L/6.
 var tile=spacing/22.
 for j in 52:box(L*.5,10.684+tile*j,.246,L,.009,.014,TILE_MORTAR)
 for k in 131:box(tile*(k+1),14.313,.247,.009,7.218,.014,TILE_MORTAR)
 for j in 7:
  var cx=j*spacing
  for k in 2:
   var row=12. if k==0 else 37.
   for ix in range(-4,4):
    var u=cx+(ix+.5)*tile
    if u<.01 or u>L-.01:continue
    for iy in range(-10,11):
     var n=absf(ix+.5)+absf(iy*.625)
     if n>4.4 and abs(iy)<9 and rng.randf()>.133:continue
     var burgundy=(n>=2.95 and n<3.96) or (absf(ix+.5)<1. and abs(iy) in [0,8,9])
     var tone=TILE_ROSE if burgundy else TILE_GOLD.darkened(rng.randf_range(.032,.19))
     box(u,10.684+tile*(row+iy+.5),.258,tile-.009,tile-.009,.021,tone)
 for i in 6:
  var x=spacing*(i+.5)
  box(x,18.584,.309,.883,.288,.089,EBONY)
  box(x,18.43,.347,.937,.054,.143,ROCK,2)
  for y in [12.885,16.441]:
   box(x,y,.328,1.822,2.411,.147,CREAM_STONE)
   plain_sash(x,y,1.473,2.108,EBONY,.455)
   box(x,y-1.153,.514,1.975,.076,.287,EBONY,2)
   box(x,y-1.616,.321,1.906,.851,.141,BUFF)
   box(x,y-1.606,.401,1.565,.602,.044,CARVED)
   box(x,y-1.566,.439,1.482,.554,.061,ALMOND)
   step_band(x,y-1.991,.343,1.94,CREAM_STONE)
  var low=level(x)
  if i in [1,4,5]:
   portal(x,1.486 if i==1 else 1.334,9.405 if i!=4 else 9.842,.197,2,EBONY if i!=5 else ALMOND)
   if i==1:
    plain_sash(x,7.99,1.301,2.689,EBONY,.563)
    box(x+.504,7.744,.722,.047,.69,.067,ALMOND,2)
  elif i==0:
   plain_sash(x,8.231,1.815,2.246,EBONY,.392)
  elif i in [2,3]:
   hatch(x,low+.126,8.679,1.813,true)
   if i==3:
    for s in S:
     for k in 4:
      beam(Vector3(x,low+.19+k*.549,.539),Vector3(x+.83*s,low+1.069+k*.549,.539),.028,FOREST,2)
   box(x,9.059,.343,1.926,.671,.123,ALMOND)
   box(x,9.059,.429,1.598,.242,.062,Color("903659") if i==3 else CARVED,2)
  if i==3:iron_lamp(x-.464,9.528,1.23)
  if i==4:
   box(x-1.048,8.793,.381,.349,.425,.069,EBONY)
   plaque(x-1.048,8.793,.432,"2",.211,IVORY)
 signboard(spacing,9.936,.382,5.208,"brafitting di claudia",.32,EBONY,IVORY)
 downpipe(.072,19.373)
 rybna_corner()
 install_fronts()

# Corner from Kapitulna. Bóbraź photograph looking south along Rybna.
func rybna_corner():
 m.group="Rybna_corner_E0B2"
 grades[m.group]=6.702
 plane(Vector2(268.94,-184.77),Vector2(268.4,-198.44))
 wall(17.814,10.631,Color("ebd1ad"),Color("dd9882"))
 for i in 9:box(.5*L,7.503+i*.365,.242,L,.021,.027,Color("874c42"))
 for n in 26:
  var x=L*(n+.5)/26.
  var low=level(x)-.643
  box(x,low+.722,.267,L/26.-.007,1.444,.084,Color("6d4b44"))
  for j in 3:box(x,low+1.394-.179*j,.317,L/26.-.012,.164,.045,Color("95675c"))
 for i in 4:
  var x=L*(i+.5)*.25
  for y in [12.181,15.652]:
   var balcony=i==0 and y<13.
   plain_sash(x,y-.182 if balcony else y,1.352,2.415 if balcony else 2.007,IVORY,.393)
   for s in S:box(x+s*.817,y,.334,.171,2.299,.173,APRICOT)
   box(x,y+1.127,.375,1.891,.186,.246,APRICOT)
   if y<13.:
    for s in S:box(x+s*.491,y+1.458,.484,1.097,.125,.282,LIME,1,-s*.386)
   else:box(x,y+1.14,.554,.207,.335,.167,ALMOND)
   if !balcony:
    box(x,y-1.28,.327,1.511,.312,.138,APRICOT)
    box(x,y-1.288,.413,1.233,.199,.065,BUFF)
  if i==2:portal(x,1.212,9.96,.171,1,FOREST)
  if i==3:
   var y=level(x)
   plain_sash(x,y+1.814,1.25,2.241,EBONY)
   grill(x,y+.683,.552,1.368,2.287,true)
   box(x,y+.562,.398,1.522,.228,.61,TILE_MORTAR)
 var bx=L*.125
 box(bx,10.861,.802,2.704,.224,1.405,BUFF)
 for s in S:
  box(bx+s*1.262,11.418,.942,.063,1.024,1.096,FOREST,2)
  beam(Vector3(bx+s*.917,10.193,.298),Vector3(bx+s*.917,10.818,1.124),.088,ALMOND)
 for n in 18:
  var px=bx+(n-8.5)*.145
  beam(Vector3(px,10.951,1.478),Vector3(px,11.931,1.478),.019,FOREST,2)
  if n%2==0:arc(px+.07,11.59,1.467,.113,.208,.016,FOREST,0.,TAU)
 for y in [11.027,11.846,11.926]:box(bx,y,1.481,2.601,.045,.063,FOREST,2)
 downpipe(L-.149,17.713)
