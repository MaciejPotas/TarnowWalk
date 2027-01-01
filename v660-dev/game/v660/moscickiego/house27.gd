extends "res://v660/moscickiego/fronts.gd"

# DF44. Ordinates relative to H200.50. East gable from the museum
# courtyard photograph. Front shop lights between measured stairs
# and the far corner are an interpretation beneath the deep eave.
const BASE=-14.346
const PINK=Color("dfb2a1")
const SOFFIT=Color("a47967")
const ROCK=Color("8b7670")
const WALNUT=Color("412926")
const CLAY=Color("aa503c")
const LIGHT=Color("e9e4dc")
const AD=Color("b8bf65")
const TRIM=Color("66423b")
const DARK=Color("393238")
var lamps=0
var slopes=SurfaceTool.new()

func part(x,y,z,w,h,b,c):
 m.box(pt(x,y+BASE,z),Vector3(w,h,b),c,GEO.PAINT if c in [PINK,ROCK,SOFFIT] else GEO.MATTE,0.,rot)

func rod(x,y,z,u,v,t,r,c):
 tube(Vector3(x,BASE+y,z),Vector3(u,BASE+v,t),r,c)

func solid(x,y,z,w,h,b,id):
 var body=d.barrier(pt(x,BASE+y,z),Vector3(w,h,b))
 body.rotation.y=yaw
 body.name="DF44_"+id

func wall(a,b,low,top):
 if b-a>.001 and top-low>.001:part((a+b)*.5,(low+top)*.5,-.177,b-a,top-low,.354,PINK)

static func rear_planes(polygons):
 # ALS places the gable lip one metre beyond the dormer fronts.
 var ridge=[-679.901,50.671,9.197]
 var root=polygons[8][1][2]
 polygons[8][1]=[[-675.244,52.632,6.32],[-675.413,50.338,6.341],ridge,root]
 polygons[10][1]=[ridge,[-684.449,51.007,6.396],[-684.279,53.301,6.376],root]
 var roof=polygons[11][1]
 polygons[11][1]=roof.slice(4)+[roof[0]]

func build(scene,row):
 d=scene
 key="DF44"
 m.group="MOS_DF44"
 d.entrance_points[key]=[]
 slopes.begin(Mesh.PRIMITIVE_TRIANGLES)
 var ring=row[1]
 for i in [7,6,5,3,1,0]:
  var a=ring[i]
  var b=ring[i-1]
  plane(a[0],a[1],b[0],b[1])
  match i:
   7:
    elevation([[1.32,1.67],[3.48,1.33,"Shop"],[5.72,1.9],[8.46,1.997],[11.74,1.48],[15.18,1.48],[18.53,1.48],[21.98,1.48],[25.62,1.58],[28.51,1.34],[31.15,1.39]],5.51)
    nameplate("DORATON",4.66,3.682,.098,7.595,.634,Color("483a40"),LIGHT,.0069)
    kana_label("27",4.413,BASE+2.644,.043,.0051,DARK)
    front_roof()
   6:
    elevation([[5.65,.923,"Vet"],[9.7,1.845]],5.239)
    gable([3.4,5.7,8.1],5.239)
    clinic27()
   0:
    elevation([[1.424,1.36],[5.911,1.41],[8.31,1.39],[10.187,1.32]],5.239)
    gable([3.51,5.75,8.082],5.239)
    part(3.683,3.119,.396,1.236,.118,.911,TRIM)
    for s in BOTH:rod(3.683+s*.477,2.638,.036,3.683+s*.477,3.069,.753,.032,DARK)
   1,5:
    elevation([[1.478,1.302],[4.612,1.411],[7.678,1.383]],5.51)
    gutter(.177)
   3:
    elevation([[1.743,1.43],[5.1,1.443],[8.45,1.461],[11.995,1.409]],5.51)
    var edge=3.971
    for x in [5.08,7.156,9.232]:
     wall(edge,x-.616,5.51,7.091)
     wall(x-.616,x+.616,5.51,5.713)
     wall(x-.616,x+.616,7.046,7.091)
     sash(x,5.713,1.232,1.333,WALNUT)
     edge=x+.616
    wall(edge,10.422,5.51,7.091)
    # Opposite rakes have different slopes. Return the timber fascia
    # to the wall below each tile edge to close the deep overhang.
    tri([3.971,7.091,0.],[7.178,9.142,0.],[10.422,7.091,0.],normal)
    for side in BOTH:
     var end=2.676 if side<0. else 11.737
     var bottom=6.299 if side<0. else 6.342
     var inner=3.971 if side<0. else 10.422
     wall(minf(end,inner),maxf(end,inner),5.51,bottom)
     wall(0. if side<0. else end,end if side<0. else span,5.51,5.744)
     tri([end,bottom,0.],[inner,bottom,0.],[inner,7.091,0.],normal)
     rod(end,bottom,1.297,7.178,9.121,1.297,.096,TRIM)
     rod(end,bottom-.069,.047,7.178,9.028,.047,.085,TRIM)
     rod(end,bottom,1.297,end,bottom-.012,.036,.089,TRIM)
     rod(end,5.736,.124,0. if side<0. else span,5.736,.124,.063,TRIM)
     var dx=7.178-end
     var dy=9.111-bottom
     var shape=rot*Basis(Vector3.BACK,atan(dy/dx))
     var pos=pt((7.178+end)*.5,BASE+(9.111+bottom)*.5-.094,.644)
     m.box(pos,Vector3(Vector2(dx,dy).length(),.107,1.306),TRIM,GEO.MATTE,0.,shape)
 plane(-663.29,50.42,-696.,52.87)
 for row_d in [[6.86,7.73],[10.64,7.72],[21.73,7.70],[29.8,7.74]]:
  dormer(32.744-row_d[0],row_d[1],.016,true)
 var basis=rot*Basis(Vector3.RIGHT,atan(.622))
 var center=pt(span-25.65,BASE+6.552,-1.471)
 m.box(center,Vector3(1.05,.142,1.322),LIGHT,GEO.MATTE,0.,basis)
 m.box(center+basis.y*.081,Vector3(.899,.059,1.156),SLATE,GEO.MATTE,0.,basis)
 # Surveyed narrow overhead return beyond the central gable.
 plane(-681.18,50.43,-681.35,46.77)
 part(span*.5,4.027,0.,span,.254,.287,IVORY)
 solid(span*.5,4.027,0.,span,.254,.287,"Cross")
 for x in [.093,span-.093]:
  part(x,1.81,0.,.097,4.184,.107,STONE)
  solid(x,1.81,0.,.097,4.184,.107,"Cross"+str(int(x)))
 var extra=slopes.commit()
 extra.surface_set_material(0,d.roof_material("ad523c"))
 GEO._add(d,"MOS_DF44_Roofs",extra,0.).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 var mesh=m.bake()[m.group]
 var node=GEO._add(d,m.group,mesh,0.)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 for j in mesh.get_surface_count():
  if mesh.surface_get_material(j)==GEO._material(GEO.PAINT):
   var finish=preload("res://v660/moscickiego/house17.gd").plaster17(scene,Color.WHITE)
   finish.set_shader_parameter("grade",BASE)
   node.set_surface_override_material(j,finish)
 print("TW_MOS DF44 ",lamps," ",d.entrance_points[key].size())

func nameplate(text,x,y,z,w,h,bg,c,scale):
 part(x,y,z,w,h,.064,bg)
 kana_label(text,x,y+BASE,z+.041,scale,c)

func clinic27():
 part(5.695,4.334,.067,10.438,1.415,.093,LIGHT)
 for j in 2:
  var label=sign_text(["centrum zdrowia","małych zwierząt"][j],5.695,BASE+4.673-j*.681,.129)
  label.font_size=64
  label.pixel_size=.00912
  label.scale.x=1.89
  label.modulate=AD
  label.visibility_range_end=66.
 part(3.497,2.781,.048,2.666,.839,.081,LIGHT)
 for j in 4:
  kana_label(["gabinet weterynaryjny","salon pielęgnacji psów","sklep specjalistyczny","dla psów i kotów"][j],3.496,BASE+3.036-.172*j,.098,.00295,Color("54834a"))
 for x in [5.65,8.91]:
  rod(x,5.093,.046,x,5.116,.343,.031,DARK)
  part(x,5.084,.345,.129,.069,.112,DARK)
  part(x,5.051,.348,.112,.017,.101,LIGHT)
 part(5.65,3.516,.097,.241,.124,.203,DARK)
 part(6.914,3.148,.051,.302,.238,.076,IVORY)
 for y in [2.35,2.799]:rod(11.301,y,.022,11.301,y,.296,.037,LIGHT)

func elevation(axes,top):
 var edge=0.
 var plinth=0.
 for r in axes:
  var x=r[0]
  var w=r[1]
  var a=x-w*.5
  var b=x+w*.5
  var door=r.size()>2
  var display=span>30. and x<10.
  var low=.501 if door else .816 if display else 1.162
  var head=3.434 if span<13. else 3.153
  wall(edge,a,-.65,top)
  wall(a,b,-.65,low)
  wall(a,b,head,top)
  if door:
   plinth27(plinth,a)
   plinth=b
   entrance27(x,w,r[2])
  else:
   sash(x,low,w,head-low,LIGHT if x==9.7 else WALNUT)
  edge=b
 wall(edge,span,-.65,top)
 plinth27(plinth,span)

func plinth27(a,b):
 part((a+b)*.5,.024,.01,b-a,1.105,.085,ROCK)
 part((a+b)*.5,.579,.027,b-a,.044,.094,TRIM)

func sash(x,y,w,h,tone,z=-.164):
 lamps+=1
 var mid=y+h*.5
 part(x,mid,z-.09,w+.017,h+.021,.094,DARK)
 glazing(x,mid+BASE,z,w-.036,h-.071,lamps%9==0)
 for s in BOTH:
  part(x+s*(w*.5-.037),mid,z+.071,.082,h,.091,tone)
  part(x,mid+s*(h*.5-.034),z+.066,w,.074,.086,tone)
  part(x+s*.045,mid,z+.12,.021,h-.089,.015,TRIM)
 part(x,mid,z+.063,.102,h,.123,tone)
 part(x,y-.04,z+.091,w+.133,.077,.416,WALNUT)
 if h>1.55 and x!=9.7:part(x,y+h*.732,z+.068,w,.072,.077,tone)

func entrance27(x,w,id):
 var vet=id=="Vet"
 var sill=.492 if vet else .509
 var height=(3.434 if vet else 3.153)-sill
 var mid=sill+height*.5
 for s in BOTH:
  part(x+s*(w*.5-.041),mid,.024,.092,height,.115,WALNUT)
  if not vet:part(x+s*.102,1.55,.124,.036,.583,.069,BRASS)
 part(x,mid,-.075,w,height,.089,DARK)
 glazing(x,BASE+mid,-.027,w-.132,height-.141)
 for level in [sill+.049,sill+.318,2.641,3.399 if vet else 3.113]:
  part(x,level,.029,w,.083,.119,WALNUT)
 if vet:
  part(x+.313,1.599,.084,.047,.269,.079,BRASS)
  for s in BOTH:part(x+s*.126,2.443,.01,.126,.112,.017,IVORY)
 else:part(x,mid,.037,.086,height,.098,WALNUT)
 var stages=[[2.642,1.362,.196],[2.013,1.071,.348],[1.584,.753,sill]] if vet else [[2.298,.889,.349],[1.481,.561,sill]]
 for j in stages.size():
  var step=stages[j]
  var y=step[2]
  var extent=step[1]
  var h=y+.281 if j==0 else y-stages[j-1][2]
  part(x,y-h*.5,extent*.5,step[0],h,extent,STONE)
  part(x,y-.017,extent-.024,step[0]+.021,.038,.094,IVORY)
  solid(x,y-h*.5,extent*.5,step[0],h,extent,id+"Step"+str(j))
 solid(x,mid,-.032,w,height,.124,id)
 d.entrance_points[key].append([pt(x,mid+BASE,.03),normal,axis,height])

func tri(a,b,c,n,roof=false):
 var p=pt(a[0],BASE+a[1],a[2])
 var q=pt(b[0],BASE+b[1],b[2])
 var r=pt(c[0],BASE+c[1],c[2])
 var direction=(q-p).cross(r-p).normalized()
 if direction.dot(n)>0.:
  var tmp=q
  q=r
  r=tmp
 else:direction=-direction
 if roof:
  for v in [p,q,r]:
   slopes.set_normal(direction)
   slopes.add_vertex(v)
 else:
  var skin=m.layer(GEO.PAINT)
  skin.quad(p,q,q.lerp(r,.5),r,direction,PINK)

func gable(axes,y):
 var top=6.796
 var edge=2.04
 var margin=2.04
 var half=span*.5
 var peak=9.16
 var ridge=[half,peak,0.]
 for x in axes:
  wall(edge,x-.674,y,top)
  sash(x,y,1.348,1.392,WALNUT)
  wall(x-.674,x+.674,y+1.392,top)
  edge=x+.674
 wall(edge,span-margin,y,top)
 for side in BOTH:
  var end=half+side*half
  var inner=half+side*(half-margin)
  wall(minf(end,inner),maxf(end,inner),y,5.544)
  tri([end,5.544,0.],[inner,5.544,0.],[inner,top,0.],normal)
 tri([margin,top,0.],ridge,[span-margin,top,0.],normal)
 for s in BOTH:
  var x=half+s*half
  rod(x,5.537,.072,half,peak,.072,.118,WALNUT)
  rod(x,5.419,.106,half,peak-.118,.106,.088,TRIM)
  part(half+2.142*s,7.53,.125,.186,.235,.42,WALNUT)

func gutter(z):
 rod(0.,5.551,z,span,5.551,z,.079,TRIM)
 rod(.17,.117,.123,.17,5.517,z,.062,TRIM)
 for y in [.529,2.127,4.59]:part(.17,y,.102,.151,.062,.218,WALNUT)

func dormer(x,peak,z,rear):
 var w=1.199 if rear else 1.197
 var base=5.596 if rear else 5.566
 var hip=peak-w*.66
 var end=(peak-base)/.623+.068
 var eave=(hip-base)/.623+.068
 var a=[x,peak,z+.132]
 var b=[x,peak,-end]
 for s in BOTH:
  var u=x+s*w
  var c=[u,hip,z+.132]
  var e=[u,hip,-eave]
  tri(a,b,c,Vector3.UP,true)
  tri(c,b,e,Vector3.UP,true)
  tri([u,base-.027,z],[u,hip,z],e,axis*s)
  rod(u,hip,z+.13,x,peak,z+.13,.066,WALNUT)
  rod(u,hip,z+.131,u,hip,-eave,.062,TRIM)
  part(x+s*(w+.614)*.5,(base+hip)*.5,z-.102,w-.614,hip-base,.21,PINK)
 tri([x-w,hip,z],[x,peak,z],[x+w,hip,z],normal)
 rod(x,peak+.018,z+.134,x,peak+.018,-end,.059,CLAY)
 part(x,base+.073,z-.146,1.23,.154,.29,PINK)
 part(x,base-.054,z-.102,w*2.,.124,.213,PINK)
 part(x,hip-.073,z-.11,1.23,.154,.22,PINK)
 sash(x,base+.144,1.228,hip-base-.288,WALNUT,z-.139)

func front_roof():
 # Continuation of the front pitch over the sheltered passage.
 var l=[-.184,4.757,1.288]
 var r=[span+.184,4.795,1.288]
 var a=[-.184,5.59,-.059]
 var b=[span+.184,5.626,-.059]
 tri(l,r,a,Vector3.UP,true)
 tri(r,a,b,Vector3.UP,true)
 var basis=rot*Basis(Vector3.RIGHT,atan(.624))
 m.box(pt(span*.5,BASE+5.046,.614),Vector3(span+.359,.137,1.619),SOFFIT,GEO.MATTE,0.,basis)
 for k in 38:m.box(pt(span*k/37.,BASE+4.936,.614),Vector3(.099,.163,1.629),WALNUT,GEO.MATTE,0.,basis)
 part(span*.5,4.683,1.283,span+.425,.216,.111,WALNUT)
 rod(-.215,4.686,1.398,span+.216,4.718,1.398,.083,TRIM)
 for x in [.193,span-.191]:
  rod(x,4.694,1.39,x,4.321,.147,.069,TRIM)
  rod(x,4.321,.147,x,.36,.147,.069,TRIM)
  rod(x,.36,.147,x,.285,.321,.069,TRIM)
 for r0 in [[2.43,7.76,.05],[6.79,7.75,.10],[13.22,7.82,.09],[19.13,7.74,.07],[23.87,7.75,.09],[29.77,7.79,0.]]:
  dormer(r0[0],r0[1],r0[2],false)
 for field in [[-.21,6.75,8],[10.5,15.95,6]]:
  var width=(field[1]-field[0])/field[2]
  for j in field[2]:
   var x=field[0]+width*(j+.5)
   var center=pt(x,BASE+8.572+x*.001,-4.641)
   for side in BOTH:m.box(center-basis.y*.096+basis.z*.732*side,Vector3(width,.147,.079),STONE,GEO.MATTE,0.,basis)
   m.box(center,Vector3(width-.005,.089,2.397),Color("aaa8a1"),GEO.MATTE,0.,basis)
   m.box(center+basis.y*.052,Vector3(width-.046,.032,2.335),Color("353740"),GEO.MATTE,0.,basis)
   for k in 5:m.box(center+basis.y*.071+basis.z*(k-2)*.391,Vector3(width-.056,.011,.014),Color("585967"),GEO.MATTE,0.,basis)
 part(1.04,6.792,-10.9,1.296,2.426,.721,IVORY)
 part(1.04,8.007,-10.9,1.407,.091,.822,WALNUT)
 part(4.41,8.285,-6.81,1.056,1.77,.68,IVORY)
 part(4.41,9.181,-6.81,1.173,.095,.8,WALNUT)
 for row in [[9.17,4.62,9.27],[21.01,4.49,9.19],[26.27,6.96,9.18]]:
  var y=row[2]
  part(row[0],y-.804,-row[1],.429,1.586,.579,IVORY)
  part(row[0],y-.036,-row[1],.544,.073,.688,WALNUT)
 rod(31.88,7.71,-4.33,31.88,9.668,-4.33,.142,LIGHT)
 rod(31.88,9.586,-4.33,31.88,9.69,-4.33,.171,STONE)
