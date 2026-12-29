extends "res://v660/zydowska.gd"

# These are the inward faces. The opposite GLB elevations already have cut
# openings. Keep their joinery intact. Eaves follow individual roof returns.
const ZINC_DARK=Color("4e5053")
const BLUE_GREY=Color("94a6aa")
const PUTTY=Color("ded5c0")

func streets(district):
 d=district
 rng.seed=458
 address=2
 m.group="Rear_D65B"
 grades[m.group]=.23
 plane(Vector2(35.255,9.622),Vector2(38.015,20.742))
 courses(9.54,.588)
 for i in 4:
  var x=L*(i+.5)/4.
  if i==1:
   portal(x,1.412,2.788,.132,1,EBONY)
   d.wall_lamp(pt(x+1.052,2.656,.29),f.basis.x,f.basis.z,f.basis.get_euler().y)
  else:plain_sash(x,1.92,1.238,1.793,PUTTY,.178)
  for y in [4.951,7.954]:
   plain_sash(x,y,1.314,1.923,PUTTY,.163)
   box(x,y+1.139,.189,1.693,.133,.227,IVORY)
 for y in [3.404,6.412]:box(L*.5,y,.138,L,.101,.153,PUTTY)
 m.group="Rear_D65D"
 grades[m.group]=-.869
 plane(Vector2(8.855,46.392),Vector2(4.805,21.302))
 courses(3.84,.186)
 for i in 9:
  var x=L*(i+.5)/9.
  if i in [1,6]:
   portal(x,1.934,2.119,.097,1,Color("58473d"),false,.187)
   box(x,2.32,.414,2.269,.083,.977,ZINC_DARK,2)
   for s in S:beam(Vector3(x+s*.828,1.962,.186),Vector3(x+s*.828,2.279,.742),.034,ZINC_DARK,2)
  else:
   plain_sash(x,1.397,1.402,1.854,EBONY,.183)
   if i in [0,2,7]:grill(x,.49,.376,1.418,1.821)
 m.group="Krakowska_3_1_DC48"
 grades[m.group]=-.55
 plane(Vector2(-59.265,-8.308),Vector2(-52.695,-11.178))
 courses(2.748,.003)
 portal(1.352,1.377,1.972,.127,1,Color("483a32"))
 for x in [3.594,5.876]:plain_sash(x,1.086,1.209,1.558,IVORY,.191)
 plane(Vector2(-52.695,-11.178),Vector2(-56.735,-20.408))
 courses(6.018,.01)
 for i in 3:
  var x=(i+.5)*L/3.
  for y in [1.207,4.337]:plain_sash(x,y,1.283,1.858,PUTTY,.204)
 box(L*.5,2.712,.136,L,.164,.243,ROCK)
 plane(Vector2(-60.445,-18.778),Vector2(-57.625,-12.348))
 courses(3.657,.043)
 for x in [1.776,5.242]:plain_sash(x,1.318,1.339,1.711,EBONY,.172)
 m.group="Service_E4AC"
 grades[m.group]=-6.076
 plane(Vector2(-211.85,185.15),Vector2(-206.62,183.37))
 courses(-3.523,-5.816)
 portal(1.604,2.527,-3.986,.106,1,Color("666859"),false,.176)
 hatch(4.289,-5.101,-4.237,1.45,true)
 for pair in [[Vector2(-206.62,183.37),Vector2(-207.53,180.7)],[Vector2(-208.49,177.86),Vector2(-207.6,177.56)],[Vector2(-207.6,177.56),Vector2(-208.5,174.9)]]:
  plane(pair[0],pair[1])
  if L>2.:
   box(L*.5,-3.572,.105,L,.127,.237,ZINC_DARK,2)
   hatch(L*.5,-5.045,-4.227,1.478,true)
 plane(Vector2(-207.53,180.7),Vector2(-208.49,177.86))
 portal(1.41,1.381,-3.948,.075,1,ZINC_DARK,false,.17)
 sw_ducha()
 install_fronts()

func courses(top,base):
 var low=minf(level(.12),level(L-.12))-.577
 box(L*.5,(low+base)*.5,.063,L,base-low,.138,ASHLAR_BASE)
 box(L*.5,base+.048,.094,L,.096,.167,ROCK)
 box(L*.5,top-.134,.045,L,.149,.206,PUTTY)
 box(L*.5,top-.041,.099,L+.033,.076,.283,ZINC_DARK,2)
 var x=L-.197
 beam(Vector3(x,level(x)-.096,.244),Vector3(x,top,.244),.064,ZINC_DARK,2)
 for k in range(1,int(top-low),2):
  box(x,low+k,.185,.179,.055,.294,ZINC_DARK,2)


# Świętego Ducha 7. Measured from the downhill party wall towards the
# lawyer's sign. Mój Tarnów, Jarosław Zbrożek, views 2, 3 and 5 (2014).
func sw_ducha():
 m.group="Sw_Ducha_7_DC43"
 grades[m.group]=-1.42
 plane(Vector2(135.695,91.862),Vector2(128.175,77.002))
 var pilaster=Color("e2d9c8")
 var lintel=Color("c4b598")
 var centre=L*.5
 box(centre,5.962,.288,L,5.238,.155,BLUE_GREY)
 box(centre,3.546,.382,L,.344,.252,pilaster)
 box(centre,3.326,.416,L,.096,.313,lintel)
 box(centre,4.608,.422,L,.142,.294,pilaster)
 box(centre,4.476,.399,L,.088,.251,lintel)
 box(centre,8.269,.436,L,.311,.374,pilaster)
 box(centre,8.477,.486,L,.108,.48,lintel)
 box(centre,8.584,.443,L+.052,.112,.516,ZINC_DARK,2)
 for i in 6:
  var x=L*(i+.5)/6.
  box(x,4.055,.384,1.827,.774,.115,pilaster)
  box(x,4.122,.451,1.694,.672,.045,Color("d4cbb8"))
  plain_sash(x,6.009,1.262,2.553,EBONY,.408)
  for s in S:box(x+s*.726,6.034,.497,.202,2.774,.227,pilaster)
  box(x,7.427,.513,1.681,.224,.219,pilaster)
  box(x,7.507,.596,.317,.389,.205,lintel)
  dot(x,7.582,.706,.082,IVORY,.032)
  box(x,4.679,.536,1.861,.108,.389,pilaster)
 # Deeply shadowed double portal, separated by the square central pier.
 for span in [[0.,.505],[2.074,2.856],[5.344,5.796],[8.216,9.054],[10.363,11.856],[13.164,14.585],[15.823,L]]:
  var x=(span[0]+span[1])*.5
  var w=span[1]-span[0]
  var floor_y=minf(level(span[0]),level(span[1]))-.458
  box(x,(3.344+floor_y)*.5,.378,w,3.344-floor_y,.507,BLUE_GREY)
  box(x,floor_y+.542,.483,w,1.084,.326,lintel)
  for s in S:box(x+s*(w*.5-.069),(floor_y+2.782)*.5,.625,.135,2.782-floor_y,.067,pilaster)
 var head=2.61
 for i in 6:
  var a=[.505,2.856,5.796,9.054,11.856,14.585][i]
  var b=[2.074,5.344,8.216,10.363,13.164,15.823][i]
  var x=(a+b)*.5
  var floor_y=maxf(level(a),level(b))
  var bottom=floor_y+(.695 if i in [0,4] else .094)
  var w=b-a
  var h=head-bottom
  var mid=(head+bottom)*.5
  box(x,2.986,.374,w,.752,.516,BLUE_GREY)
  box(x,head+.095,.597,w+.259,.197,.189,pilaster)
  box(x,mid,.233,w,h,.093,EBONY)
  box(x,mid,.297,w-.121,h-.183,.052,Color("353b40"),2)
  if i in [1,2]:
   for s in S:box(x+s*w*.245,mid+.33,.336,w*.419,h-.916,.029,Color("57504b"),2)
   box(x,mid-.399,.373,w,.059,.046,Color("ae7741"),2)
  if i in [0,4]:
   box(x,bottom-.858,.396,w,1.714,.511,BLUE_GREY)
   box(x,bottom-.064,.612,w+.13,.128,.281,PUTTY)
   box(x,bottom-.456,.661,.437,.283,.042,EBONY)
   for j in 6:box(x+(j-2.5)*.064,bottom-.456,.688,.022,.286,.031,ZINC_DARK,2)
  else:
   box(x,mid,.351,.078,h,.094,EBONY)
   box(x,head-.672,.351,w,.077,.081,ZINC_DARK)
   for s in S:box(x+.115*s,bottom+1.191,.401,.048,.347,.078,PUTTY,2)
   box(x,bottom-.446,.405,w,.892,.522,ROCK)
  d.barrier(pt(x,mid-.247,.321),Vector3(w,h+.494,.136)).basis=f.basis
  for s in S:box(x+s*(w*.5-.043),mid,.401,.091,h,.488,pilaster)
  if i in [1,2]:display_light(x,head-.054,.884,3.167,.85)
  if i==3:plaque(x,head+.385,.681,"7",.221,EBONY)
 for x in [.12,L-.114]:beam(Vector3(x,level(x),.727),Vector3(x,8.586,.727),.078,ZINC_DARK,2)
 for sign in [[2.455,"Biedronka",Color("d69c31")],[10.988,"KANCELARIA",PUTTY]]:
  var x=sign[0]
  box(x,2.388,1.215,.147,.557,1.262,EBONY,2)
  for s in S:
   box(x+s*.076,2.388,1.215,.025,.486,1.178,sign[2])
   var label=Label3D.new()
   label.text=sign[1]
   label.font_size=64
   label.pixel_size=.00233
   label.outline_size=0
   label.modulate=EBONY
   label.position=pt(x+s*.11,2.388,1.215)
   label.basis=f.basis*Basis(Vector3.UP,s*PI*.5)
   d.add_child(label)
 box(1.389,9.083,-.342,1.771,1.347,1.516,BLUE_GREY)
 plain_sash(1.389,9.094,.824,.894,PUTTY,.51)
 box(1.389,9.769,-.284,1.982,.143,1.984,ZINC_DARK,2)
