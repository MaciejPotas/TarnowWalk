extends "res://v660/schody.gd"

# Krasińskiego 8. Reference series P1090371-382, 20 July 2021.
# https://podrozezmataszkami.pl/2022/04/13/kamienica-przy-ulicy-krasinskiego-8-w-tarnowie/
# Keep the 13 survey segments and the measured wall and roof triangles.
const GREEN8=Color("164637")
const OAK8=Color("67392f")
const FIRED8=Color("9f634b")
const BASALT8=Color("615c50")
const SCULPT8=Color("afa690")
const RAIL8=Color("293d33")

func street(district,ring,datum):
 d=district
 address=8
 rng.seed=678
 m.group="Smolik_D678"
 grades[m.group]=datum
 for i in [5,6,7,8,9,10]:
  plane(Vector2(ring[i][0],ring[i][1]),Vector2(ring[i-1][0],ring[i-1][1]))
  f.origin.y=datum
  # Survey triangles contain slightly non-coplanar spandrels. Lay a
  # continuous outer face 35 mm ahead of them, behind the recessed sash.
  m.group="Smolik_Masonry"
  if i==5:
   box(.5*L,5.749,.022,L+.006,9.938,.026,FIRED8)
   box(2.708,12.427,.022,5.418,3.418,.026,FIRED8)
  else:
   var height8=14.115 if i in [6,7] else 9.814
   box(.5*L,.5*(height8+.78),.022,L+.006,height8-.78,.026,FIRED8)
  m.group="Smolik_D678"
  foundation8()
  if i==6:
   tower8()
  elif i==10:
   wing8()
  elif i==5:
   # North face of the tower is blind on the exposed upper storey.
   crown8(14.16,0.,5.414)
   belt8(9.68,0.,5.414)
   belt8(5.051,0.,L)
  elif i==7:
   crown8(14.16,0.,L)
   belt8(9.68,0.,L)
   belt8(5.051,0.,L)
  else:
   belt8(5.051,0.,L)
   crown8(9.858,0.,L)
 install_fronts()
 var surface=ShaderMaterial.new()
 surface.shader=preload("res://v660/masonry.gdshader")
 surface.set_shader_parameter("powder",d.a.detail.fields.powder)
 surface.set_shader_parameter("weathered_front",true)
 d.get_node("Smolik_Masonry").material_override=surface
 return surface

func foundation8():
 var count=ceili(L/.681)
 var span=L/count
 for j in count:
  var x=(j+.5)*span
  box(x,.016,.024,span-.009,1.682,.152,ASHLAR_BASE.darkened(rng.randf()*.18))
  box(x,.535,.099,span-.013,.478,.139,SCULPT8.darkened(rng.randf()*.32))
 box(L*.5,.899,.079,L+.022,.128,.296,BASALT8)
 box(L*.5,.989,.132,L+.054,.072,.301,SCULPT8)

func belt8(y,offset,width):
 var x=offset+width*.5
 box(x,y,.066,width+.024,.106,.209,BASALT8)
 box(x,y+.096,.097,width+.044,.073,.245,FIRED8)
 var n=maxi(1,roundi(width/.32))
 for j in n:
  box(offset+(j+.5)*width/n,y-.115,.055,.143,.117,.134,FIRED8.darkened(.24))

func crown8(y,offset,width):
 belt8(y-.746,offset,width)
 var n=roundi(width/.327)
 for j in n:
  var x=offset+(j+.5)*width/n
  for k in 4:
   box(x,y-.551+.101*k,.081+.027*k,.136,.093,.194+.042*k,FIRED8.lightened(.067*((j+k)%3)))
 box(offset+width*.5,y-.141,.135,width+.061,.179,.352,FIRED8.darkened(.23))
 box(offset+width*.5,y-.011,.181,width+.146,.094,.468,BASALT8,2)

func sash8(x,bottom,w,h,arched=false,split=true):
 var y=bottom+h*.5
 var trim=GREEN8 if arched else OAK8
 box(x,y,.03,w+.137,h+.092,.051,DARK)
 d.box(pt(x,y,.074),Vector3(w,h,.031),d.panes[0],f.basis.get_euler().y)
 for side in S:
  box(x+side*(w*.5-.026),y,.101,.078,h,.094,trim)
  box(x+side*(w*.5+.068),y,.082,.092,h,.238,FIRED8.darkened(.22))
  box(x,bottom+(.032 if side<0 else h-.032),.103,w,.061,.088,trim)
 if split:box(x,y,.098,.062,h,.079,trim)
 box(x,bottom+h*.754,.119,w,.12,.099,trim)
 box(x,bottom-.092,.142,w+.423,.157,.422,BASALT8)
 box(x,bottom-.014,.203,w+.47,.049,.401,SCULPT8)
 var top=bottom+h
 if arched:
  var radius=w*.5+.127
  for i in range(-5,6):
   var u=i/5.
   box(x+u*radius*.937,top+.138-.209*u*u,.116,radius*.196,.312,.224,
       SCULPT8 if absi(i)>=4 else FIRED8.lightened(.041*(i%3)),1,-.402*u)
  box(x,top+.163,.239,.189,.399,.104,SCULPT8)
  for i in 3:
   for j in 4:dot(x+(i-1)*.047,top+.06+j*.068,.303,.019,BASALT8,.034)
  for s in S:box(x+s*(w*.5+.118),top-.636,.148,.204,.188,.186,SCULPT8)
 else:
  box(x,top+.076,.089,w+.333,.176,.281,SCULPT8)
  box(x,top+.189,.158,w+.484,.071,.327,BASALT8)

func portrait8(x,y,z,variant):
 var stone=SCULPT8.darkened(.19)
 var helmet=variant==0
 profile(x,y,z,[[0.,.162],[.041,.182],[.115,.102],[.213,.097],[.249,.191],
  [.371,.182],[.406,.105],[.443,.11],[.519,.178],[.696,.189],[.804,.133],[.867,.006]],stone)
 for side in S:
  beam(Vector3(x+side*.238,y+.312,z),Vector3(x+side*.11,y+.383,z),.079,stone)
  dot(x+.072*side,y+.628,z+.171,.028,BASALT8)
  beam(Vector3(x+.031*side,y+.676,z+.181),Vector3(x+.107*side,y+.661,z+.141),.022,stone)
  beam(Vector3(x,y+.556,z+.208),Vector3(x+.123*side,y+.513,z+.165),.029,BASALT8)
  if not helmet:
   dot(x+.165*side,y+.601,z+.017,.058,stone,.127)
 beam(Vector3(x,y+.631,z+.171),Vector3(x,y+.566,z+.212),.036,stone)
 if helmet:
  arc(x,y+.583,z+.127,.192,.224,.031,SCULPT8)
  for k in range(-4,5):box(x+k*.031,y+.789-.006*k*k,z+.174,.013,.087,.033,BASALT8)
 else:
  profile(x,y,z,[[.687,.192],[.72,.218],[.813,.206],[.858,.112],[.89,.009]],BASALT8)
  if variant==1:dot(x,y+.774,z+.214,.061,SCULPT8,.059)
  else:box(x,y+.789,z+.218,.066,.136,.051,SCULPT8)
  for j in 4:
   beam(Vector3(x-.163,y+.379-j*.029,z+.149),Vector3(x+.148,y+.298-j*.022,z+.174),.017,stone.lightened(.086))
  for side in S:
   dot(x+side*.073,y+.626,z+.194,.012,IRON,.024)
   beam(Vector3(x+side*.061,y+.558,z+.196),Vector3(x+side*.14,y+.512,z+.164),.019,BASALT8)

func tower8():
 var x=L*.5
 belt8(5.051,0.,L)
 belt8(9.68,0.,L)
 crown8(14.16,0.,L)
 sash8(x,1.96,1.114,2.407,true)
 sash8(x,5.876,1.164,2.792)
 for j in range(-1,2):sash8(x+j*.868,10.666,.741,2.136,false,false)
 for s in S:
  var u=x+s*1.53
  box(x+s*.433,11.774,.224,.119,2.212,.194,SCULPT8)
  box(x+s*.433,12.723,.245,.238,.225,.245,SCULPT8)
  box(u,7.352,.183,.344,.624,.412,BASALT8)
  box(u,7.716,.217,.527,.114,.511,stone8())
  dot(u,7.398,.391,.153,SCULPT8,.067)
  for k in 3:
   for side in S:box(u+.096*side,7.303+.078*k,.443,.204,.033,.039,BASALT8,1,.612*side)
  portrait8(u,7.77,.298,1 if s<0. else 2)
 dot(x,10.133,.091,.389,BASALT8,.213)
 portrait8(x,9.729,.252,0)
 box(L-.513,2.991,.092,.424,.331,.074,Color("19366c"))
 plaque(L-.513,3.027,.137,"8",.163,LIME)
 plaque(L-.513,2.902,.137,"UL. KRASIŃSKIEGO",.027,LIME)
 box(x,.469,.191,.523,.332,.078,IRON)

func stone8():
 return SCULPT8.darkened(.142)

func wing8():
 crown8(9.86,0.,L)
 belt8(5.051,0.,L)
 for x in [1.32,4.018,6.712]:
  sash8(x,5.876,1.114,2.644)
  if x<5.:sash8(x,1.964,1.052,2.384,true)
 var center=6.712
 box(center,2.797,.109,1.892,3.721,.173,RAIL8)
 d.box(pt(center,2.831,.217),Vector3(1.659,3.405,.067),d.panes[0],f.basis.get_euler().y)
 box(center,2.772,.286,.081,3.672,.082,GREEN8)
 for side in S:
  var x=center+side*.983
  box(x,2.712,.813,.236,3.911,.354,FIRED8)
  box(x,4.593,.804,.393,.303,.598,SCULPT8)
 for j in 6:
  var z=1.927-j*.269
  box(center,.086+.162*j,z,1.682,.197,.282,ASHLAR_BASE)
  box(center,.182+.162*j,z,1.706,.039,.316,SCULPT8)
 box(center,4.891,.662,2.417,.297,1.802,BASALT8)
 for j in 6:box(center,5.14+.213*j,1.413,2.241,.204,.113,WOOD.lightened(.076*(j%3)))
 for j in 5:
  for side in S:box(center+(j-2)*.433,5.449,1.521,.043,.913,.051,IRON,2,side*.54)
 for y in [5.084,5.853,6.337]:box(center,y,1.521,2.312,.064,.083,IRON,2)
 fence8()

func fence8():
 var z=2.741
 var center=6.338
 for x in [.213,center-.946,center+.946]:
  for j in 22:box(x,.056+j*.099,z,.398,.095,.395,FIRED8.darkened(.054*(j%4)))
  box(x,2.232,z,.524,.116,.549,SCULPT8)
  profile(x,2.29,z,[[0.,.184],[.084,.176],[.142,.092],[.21,.161],[.341,.143],[.429,.019]],stone8())
  box(x,2.565,z+.142,.218,.048,.083,BASALT8,2)
  for j in range(-2,3):box(x+j*.043,2.517,z+.156,.017,.089,.059,SCULPT8)
  box(x,1.868,z+.206,.316,.169,.031,GREEN8,2)
  box(x,1.879,z+.227,.207,.013,.018,SCULPT8)
 box(2.824,.189,z,5.61,.716,.242,ASHLAR_BASE)
 for opening in [[.275,center-1.071,.514],[center-.782,center+.782,.124],[center+1.071,L,.514]]:
  var a=opening[0]
  var b=opening[1]
  var h=2.046-opening[2]
  var steps=ceili((b-a+h)/.165)
  for j in range(1,steps):
   var u=(b-a+h)*j/steps
   var lo=maxf(a,a+u-h)
   var hi=minf(b,a+u)
   for sign8 in S:
    var low8=opening[2] if sign8>0 else 2.046
    beam(Vector3(lo,low8+sign8*(a+u-lo),z),Vector3(hi,low8+sign8*(a+u-hi),z),.007,RAIL8,2,4)
  for y in [opening[2],2.046]:box((a+b)*.5,y,z,b-a,.057,.051,RAIL8,2)
 for x in [center-.758,center,center+.758]:box(x,1.062,z,.048,1.925,.063,RAIL8,2)
 box(center,.213,z,1.507,.313,.034,GREEN8,2)
 box(center-.576,1.666,z+.061,.341,.488,.128,GREEN8,2)
 box(center-.576,1.783,z+.138,.269,.057,.045,IRON,2)
 d.barrier(pt(L*.5,.842,z),Vector3(L,2.533,.242)).basis=f.basis
