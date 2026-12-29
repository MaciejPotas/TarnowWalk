extends "res://v660/switezianka.gd"

# Street front cut into the original four levels. The five balcony
# slabs and handrails belong to the imported mesh, not a second railing.
func batorego():
 plane(Vector2(-49.405,-51.048),Vector2(-37.015,-48.278))
 var trim_panels=load("res://v660/shop_letters.gd").new()
 trim_panels.d=d
 trim_panels.f=f
 var cut=trim_panels.strip("Stefana Batorego 3 D655",Vector3(.951,8.48,.73),Vector3(12.126,12.738,.851),"City/")
 print("TW660 Batorego screen triangles ",cut)
 var c=6.487
 wall(18.214,7.827,Color("cbbb9d"),Color("898071"),.209)
 box(L*.5,11.58,.309,L,7.474,.096,Color("938876"))
 step_band(2.393,4.041,.368,4.786,GRAIN)
 step_band((8.188+L)*.5,4.041,.368,L-8.188,GRAIN)
 for y in [7.823,11.36,14.817]:
  step_band(L*.5,y,.368,L,GRAIN)
 for j in 3:
  var x=[2.535,6.487,10.597][j]
  box(x,17.332,.332,.532,.692,.126,TRIM)
  box(x,17.332,.415,.379,.533,.052,BUFF)
  for k in 3:
   var y=[9.695,13.188,15.904][k]
   var w=3.294 if j==1 else 2.562
   var b=1.682 if k<2 else 1.361
   ribbon_sash(x,y,w,b,5 if j==1 else 3,.47,false)
   if j!=1 and k!=2:
    var h=8.57 if k==0 else 12.06
    var patina=Color("397666")
    for n in 8:box(x,h+.068+.101*n,.792,2.911,.033,.039,patina,2)
    for n in 4:box(x+(n-1.5)*.939,h+.403,.797,.037,.849,.043,patina,2)
    for s in S:
     for n in 5:box(x+1.414*s,h+.093+.163*n,.59,.041,.039,.452,patina,2)
    box(x,h+.163,.539,2.643,.52,.057,TRIM)
   if j==1 and k!=2:
    for n in 22:box(c+(n-10.5)*.147,y-1.424,.407,.106,.807,.099,Color("756c5b"))
  if j!=1:
   ribbon_sash(x,5.668,2.588,2.032,3,.421,false)
   box(x,4.479,.493,2.895,.183,.327,GRAIN)
 box(2.538,2.034,.318,4.848,3.892,.173,Color("d7996d"))
 ribbon_sash(2.716,2.406,2.388,1.609,3,.477,false)
 grill(2.716,1.612,.65,2.411,1.624)
 plaque(2.669,3.623,.458,"Stefek",.516,Color("8b342b"))
 box(10.429,2.333,.318,2.981,.952,.262,SLAB_TONE)
 for k in 8:box(10.429+(k-3.5)*.327,2.331,.483,.033,.836,.037,IRON,2)
 for s in S:
  box(c+1.289*s,3.797,.412,.397,5.72,.41,Color("655645"))
  box(c+1.139*s,3.797,.649,.093,5.72,.148,TRIM)
 box(c,6.702,.421,2.973,.477,.457,TRIM)
 portal(c,1.646,4.553,.343,3,BROWN,false,.436,true)
 box(c,5.58,.508,1.899,1.928,.34,SLAB_TONE)
 box(c,5.238,.692,1.486,.952,.086,WOOD)
 for s in S:box(c+s*.336,5.238,.754,.609,.834,.061,Color("49494a"),2)
 box(c,4.684,.756,1.732,.147,.175,BROWN)
 for n in 8:box(c+(n-3.5)*.189,6.087,.708,.128,.401,.113,TRIM)
 display_light(c+1.157,5.977,.992,3.749,.688)
 box(c+1.312,3.678,.659,.298,.42,.088,IVORY)
 plaque(c+1.312,3.666,.716,"3",.199,BROWN)

const SLAB_TONE=Color("57453b")

func ribbon_sash(x,y,w,b,count,z,transom):
 box(x,y,z-.063,w+.213,b+.247,.175,TRIM)
 box(x,y,z,w+.076,b+.09,.148,MILK)
 var step=w/count
 for j in count:
  var u=x+(j-(count-1)*.5)*step
  d.box(pt(u,y,z+.082),Vector3(step-.078,b-.081,.057),d.panes[1 if rng.randf()<.122 else 0],f.basis.get_euler().y)
 if transom:box(x,y+b*.22,z+.129,w,.083,.051,MILK)
 box(x,y-b*.5-.071,z+.094,w+.262,.089,.242,TRIM)

func narutowicza(base):
 plane(Vector2(-165.68,378.67),Vector2(-146.48,380.56))
 wall(base+6.939,base+3.455,Color("aa9a81"),Color("978c76"))
 var c=L*.449
 box(c,base+3.411,.243,5.621,6.945,.265,Color("a2927a"))
 for s in S:downpipe(c+s*2.841,base+6.963)
 for k in 2:
  var y=base+1.984+k*3.217
  for x in [1.357,3.887,c]:
   var w=1.392 if x!=c else 2.681
   ribbon_sash(x,y,w,1.944,3 if x==c else 2,.462,true)
   box(x,y+1.249,.397,w+.027,.388,.092,Color("83735f"))
   box(x,y+1.251,.452,w-.085,.303,.031,GRAIN)
   if x==c:
    box(c,y-.889,.648,w,.039,.063,IRON,2)
    for n in 17:box(c+(n-8)*.157,y-1.012,.648,.02,.243,.023,IRON,2)
  var start=L*.626
  var span=L-start
  var center=start+span*.5
  var floor_y=base+k*3.397
  box(center,floor_y+1.421,.312,span,2.98,.171,Color("635542"))
  ribbon_sash(center+.415,floor_y+1.382,1.732,2.261,2,.459,true)
  for x in [start+.241,L-2.716,L-.298]:
   box(x,floor_y+1.435,.75,.534,3.166,1.04,GRAIN)
   box(x,floor_y+2.771,.802,.739,.242,1.175,BUFF)
   step_band(x,floor_y+2.581,1.192,.647,TRIM)
  box(center,floor_y+3.127,.752,span,.526,1.132,GRAIN)
  box(center,floor_y+3.191,1.333,span,.061,.084,TRIM)
  if k==1:
   display_light(center+.793,floor_y+2.473,1.067,2.553,.392)
   box(center,floor_y+.303,.811,span,.449,1.235,TRIM)
   box(center,floor_y+1.184,1.278,span,.124,.324,BUFF)
   for n in 28:
    var u=start+(n+.5)*span/28.
    box(u,floor_y+.831,1.293,.116,.673,.212,GRAIN)
    dot(u,floor_y+1.012,1.329,.082,BUFF,.127)
  else:
   display_light(center-.621,floor_y+2.457,.888,3.126,.738)
   d.barrier(pt(center,floor_y+1.238,.837),Vector3(span,3.14,1.114)).basis=f.basis
 # Build the curved attic in short connected segments, returning to the
 # base cornice at each end. The measured main ridge is left intact.
 for n in 64:
  var u=(n+.5)/32.-1.
  var h=2.319/(1.+pow(absf(u)*1.927,5.))+.096
  box(c+u*3.171,base+6.714+h*.5,.34,.102,h,.771,GRAIN)
  for t in 2:box(c+u*3.171,base+6.714+h-.241*t,.745,.111,.202,.193,SLAB_TONE if t==0 else BUFF)
 ribbon_sash(c,base+7.328,2.166,1.097,3,.813,false)
 box(c,base+8.013,.825,2.108,.163,.141,TRIM)
 for s in S:box(c+s*1.164,base+7.798,.877,.167,.757,.167,TRIM,1,s*.461)
 for n in 8:box(.56+1.291*n,base+6.463,.427,.43,.251,.189,SLAB_TONE)
 downpipe(.249,base+6.942)
 box(L*.5,base+3.432,.421,L,.122,.282,TRIM)
 step_band(L*.5,base+3.521,.482,L,BUFF)

func krakowska_shop():
 plane(Vector2(-792.62,512.34),Vector2(-763.99,491.85))
 var y0=-12.05
 var cream=Color("e1bb73")
 var pale=Color("dad5ca")
 var burgundy=Color("773240")
 wall(5.084,y0+3.832,cream,pale)
 for i in 11:
  var x=(i+.5)*L/11.
  for k in 3:
   var y=y0+6.051+k*4.043
   plain_sash(x,y,1.413,2.327,IVORY,.389)
   step_band(x,y+1.384,.386,1.75,GRAIN)
   box(x,y-1.212,.581,1.668,.16,.34,TRIM)
   if i in [1,9] and k<2:parapet(x,y-1.247,2.389,.881,false)
   if i in [0,2,5,8,10]:
    for s in S:box(x+s*1.264,y,.267,.209,4.048,.128,Color("d49c62"))
  box(x,y0+16.258,.373,.862,.405,.171,TRIM)
  box(x,y0+16.254,.488,.678,.226,.083,EBONY)
  for s in S:box(x+s*.124,y0+16.262,.534,.029,.21,.067,IRON,2)
  if i in [2,5,9]:
   portal(x,1.638,y0+3.081,.126,1,WOOD,false,.377,i!=5)
   d.wall_lamp(pt(x+1.162,y0+2.653,.181),f.basis.x,f.basis.z,f.basis.get_euler().y)
  else:
   var bottom=level(x)+.59
   var h=y0+3.116-bottom
   box(x,bottom+h*.5,.263,2.328,h+.16,.214,TRIM)
   d.box(pt(x,bottom+h*.5,.424),Vector3(2.114,h,.073),d.panes[1 if i in [3,7] else 0],f.basis.get_euler().y)
   box(x,bottom+h*.773,.497,2.173,.062,.047,IVORY)
   box(x,bottom,.446,2.418,.139,.366,TRIM)
   box(x,bottom+.768,.534,.629,.873,.054,BUFF)
   for j in 4:box(x,bottom+.982-.083*j,.574,.492-.051*j,.031,.031,burgundy)
 box(.5*L,y0+3.469,.362,L,.533,.292,burgundy)
 for i in [0,4,8,10]:box((i+.5)*L/11.,y0+3.469,.531,.722,.413,.092,Color("e6ad3f"))
 for h in [3.831,4.031,15.825,16.817]:step_band(.5*L,y0+h,.397,L,BUFF)
 for x in [.12,L-.154]:downpipe(x,5.047)

func streets(district):
 d=district
 rng.seed=1925
 address=3
 m.group="Batorego_3_D655"
 grades[m.group]=.659
 batorego()
 address=22
 m.group="Narutowicza_22_112A"
 grades[m.group]=-5.74
 narutowicza(-5.74)
 address=53
 m.group="Krakowska_53_DECB"
 grades[m.group]=-12.05
 krakowska_shop()
 install_fronts()