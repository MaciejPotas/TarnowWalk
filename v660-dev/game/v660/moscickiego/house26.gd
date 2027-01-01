extends "res://v660/moscickiego/fronts.gd"

# DF79 and its detached garage facade. Local heights above H201.80.
const BASE=-13.046
const CREAM=Color("ecebe1")
const GREY=Color("a4a8a6")
const SILL=Color("505457")
const ZINC=Color("747979")
const BASEMENT=Color("64676c")
const FRAME=Color("eee9de")
const PANEL=Color("54605e")
const X=1.016
const WIDTH=1.176
const LEAF=-.56
var count26=0
var gutter26={}

static func profile(space):
 var f=preload("res://v660/moscickiego/fronts.gd").new()
 f.plane(-462.52,72.49,-473.91,75.64)
 for s in [.271,.563,.921,1.436,1.796]:
  for y in [.67,1.53,2.782]:
   var p=f.pt(s,-13.046+y,0.)
   var leaf=s>.43 and s<1.6
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+f.normal*.59,p-f.normal*.86))
   if not hit or str(hit.collider.name)!=("DF79_Main" if leaf else "Lot_DF79") or hit.position.distance_to(p-f.normal*(.56 if leaf else 0.))>.008:
    print("TW_MOS miss26 ",s," ",hit)
    return false
 for i in [4,6]:
  var pos=Vector3(-464.695,-11.605,92.31) if i==4 else Vector3(-464.165,-11.605,88.765)
  var normal=Vector3(-3.52,0.,.65).normalized() if i==4 else Vector3(-3.11,0.,.63).normalized()
  for k in [-1,0,1]:
   var p=pos+normal.cross(Vector3.UP)*k*.901
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+normal*.6,p-normal*.1))
   if not hit or str(hit.collider.name)!="DF7A_Gate"+str(i) or hit.position.distance_to(p+normal*.1315)>.005:
    print("TW_MOS garage miss ",i," ",p+normal*.1315," ",hit)
    return false
 return true

static func collision(out,i,l,r,low,high):
 var list=[[l,r,low]]
 if i==0:
  var u=l.direction_to(r)
  var back=u.cross(Vector3.UP)*LEAF
  var a=l+u*(X-WIDTH*.5)
  var b=l+u*(X+WIDTH*.5)
  list=[[l,a,low],[a,a+back,low],[b+back,b,low],[b,r,low],[a,b,BASE+3.285]]
 for row in list:
  var a=row[0]
  var b=row[1]
  a.y=row[2]
  b.y=a.y
  var up=Vector3.UP*(high-a.y)
  out.append_array(PackedVector3Array([a,b,b+up,a,b+up,a+up]))

func part(x,y,z,w,h,b,c):
 m.box(pt(x,y+BASE,z),Vector3(w,h,b),c,GEO.PAINT if c in [CREAM,GREY,BASEMENT] else GEO.MATTE,0.,rot)

func rod(x,y,z,u,v,t,r,c):
 tube(Vector3(x,BASE+y,z),Vector3(u,BASE+v,t),r,c)

func solid(x,y,z,w,h,b,id):
 var body=d.barrier(pt(x,BASE+y,z),Vector3(w,h,b))
 body.rotation.y=yaw
 body.name=key+"_"+id
 return body

func build(scene,row):
 d=scene
 key=row[0]
 d.entrance_points[key]=[]
 m.group="MOS_"+key
 var ring=row[1]
 for i in ring.size():
  var a=ring[i]
  var b=ring[i-1]
  plane(a[0],a[1],b[0],b[1])
  if key=="DF7A":
   garage(i)
   continue
  match i:
   0:
    elevation([[1.2,1.31,true],[4.25,1.382,false],[7.35,1.382,false],[10.45,1.316,true]],i)
    portal()
    stacks()
   1:continue
   2:elevation([[1.62,1.22,false]],i)
   3:elevation([[3.,1.34,false],[8.702,1.473,false]],i)
   4:
    plane(-474.48,76.60,-473.18,87.67)
    elevation([[2.74,1.216,true],[7.47,1.208,false]],i)
   5:continue
   _:elevation([],i)
 if key=="DF7A":yard()
 else:
  for pair in [[0,7],[7,6],[6,4],[4,3],[3,2]]:
   var p=gutter26[pair[0]][1]
   var q=gutter26[pair[1]][0]
   m.tube(p,q,.079,ZINC,GEO.MATTE,12)
 var mesh=m.bake()[m.group]
 var node=GEO._add(d,m.group,mesh,0.)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 for j in mesh.get_surface_count():
  if mesh.surface_get_material(j)==GEO._material(GEO.PAINT):
   var finish=preload("res://v660/moscickiego/house17.gd").plaster17(scene,Color.WHITE)
   finish.set_shader_parameter("grade",BASE)
   node.set_surface_override_material(j,finish)
 print("TW_MOS ",key," ",count26," ",d.entrance_points[key].size())

func wall(a,b,low,top,color):
 if b-a>.001 and top-low>.001:part((a+b)*.5,(low+top)*.5,-.177,b-a,top-low,.354,color)

func elevation(axes,i):
 var band=GREY if i in [6,7] else CREAM
 var bottom=-.57
 for j in 3:
  var top=[4.717,8.225,11.828][j]
  var edge=0.
  for row in axes:
   var x=row[0]
   var w=row[1]
   var a=x-w*.5-.361
   var b=x+w*.5+.361
   if i==0 and x>10.:b=span
   var tone=GREY if row[2] else CREAM
   wall(edge,a,bottom,top,band)
   if i==0 and j==0 and x<2.:
    wall(a,X-WIDTH*.5,bottom,top,tone)
    wall(X+WIDTH*.5,b,bottom,top,tone)
    wall(X-WIDTH*.5,X+WIDTH*.5,3.285,top,tone)
   elif j==0 and i in [2,4]:
    wall(a,b,bottom,top,tone)
   else:
    var y=[2.318,5.825,9.392][j]
    var h=[1.918,1.971,1.886][j]
    wall(a,x-w*.5,bottom,top,tone)
    wall(x+w*.5,b,bottom,top,tone)
    wall(x-w*.5,x+w*.5,bottom,y,tone)
    wall(x-w*.5,x+w*.5,y+h,top,tone)
    sash(x,y,w,h)
   edge=b
  wall(edge,span,bottom,top,band)
  bottom=top
 if i==0:
  plinth(0.,X-WIDTH*.5)
  plinth(X+WIDTH*.5,span)
 else:plinth(0.,span)
 part(span*.5,11.737,.024,span,.214,.205,FRAME)
 part(span*.5,11.88,.067,span,.112,.313,SILL)
 rod(0.,11.945,.212,span,11.945,.212,.079,ZINC)
 gutter26[i]=[pt(0.,BASE+11.945,.212),pt(span,BASE+11.945,.212)]
 if i in [0,3,4]:
  var x=span-.189
  rod(x,.341,.131,x,11.741,.131,.071,ZINC)
  rod(x,11.74,.131,x,11.945,.213,.071,ZINC)
  rod(x,.341,.131,x,.231,.279,.075,SILL)
  for level in [.51,2.31,4.62,7.,9.26,11.603]:part(x,level,.116,.17,.052,.188,SILL)

func plinth(a,b):
 part((a+b)*.5,.155,.014,b-a,1.282,.076,BASEMENT)
 part((a+b)*.5,.804,.03,b-a,.033,.098,ZINC)

func sash(x,y,w,h):
 count26+=1
 var mid=y+h*.5
 part(x,mid,-.273,w+.021,h+.039,.094,SLATE)
 glazing(x,mid+BASE,-.19,w-.036,h-.071,count26%7==3)
 for s in BOTH:
  part(x+s*(w*.5-.039),mid,-.129,.087,h,.119,FRAME)
  part(x,mid+s*(h*.5-.037),-.135,w,.084,.12,FRAME)
  part(x+s*.051,mid-.176,-.081,.018,.116,.034,SILL)
 part(x,mid,-.115,.102,h,.123,FRAME)
 part(x,y+h*.711,-.11,w,.086,.133,FRAME)
 part(x,y-.027,-.03,w+.148,.061,.428,SILL)
 part(x,y-.061,.171,w+.152,.067,.027,SILL)
 if count26%3==0:
  for j in 12:part(x,y+.164+.097*j,-.162,w-.124,.027,.009,Color("d4cdbd"))

func portal():
 for s in BOTH:
  part(X+s*(WIDTH*.5+.04),1.661,-.377,.08,3.246,.427,GREY)
  part(X+s*.55,1.786,-.514,.088,3.,.099,SILL)
  part(X+s*.263,1.153,-.538,.438,1.46,.092,PANEL)
  part(X+s*.263,1.153,-.482,.356,1.361,.027,Color("444e4b"))
 part(X,3.339,-.342,WIDTH,.108,.54,GREY)
 part(X,1.786,-.65,WIDTH,3.,.139,SLATE)
 glazing(X,BASE+2.55,-.56,1.035,1.33)
 part(X,1.423,-.502,.074,2.281,.093,SILL)
 for y in [.38,1.898,2.532,3.23]:part(X,y,-.502,WIDTH,.097,.097,SILL)
 rod(X+.329,1.247,-.422,X+.329,1.629,-.422,.021,BRASS)
 for y in [1.25,1.62]:rod(X+.329,y,-.422,X+.329,y,-.489,.021,BRASS)
 part(1.832,1.602,.046,.183,.367,.082,SILL)
 for j in 5:part(1.832,1.514+.043*j,.091,.11,.022,.018,FRAME)
 part(1.956,2.812,.023,.525,.346,.054,Color("314864"))
 kana_label("26",1.956,BASE+2.812,.056,.00564,FRAME)
 part(X,.13,-.334,WIDTH,.294,.551,STONE)
 solid(X,.13,-.334,WIDTH,.294,.551,"Step")
 solid(X,1.781,-.634,WIDTH,3.008,.148,"Main")
 d.entrance_points[key].append([pt(X,BASE+1.781,LEAF),normal,axis,3.008])

func stacks():
 for r in [[2.94,5.26,.9,.6,218.31],[2.885,7.975,.81,.91,217.86],[6.515,5.215,1.61,.69,218.29],
           [8.76,5.24,1.2,.74,218.22],[8.79,7.6,.72,1.4,217.75],[9.085,9.345,.79,1.87,217.14]]:
  var y=r[4]-201.8
  part(r[0],y-1.397,-r[1],r[2]-.079,2.611,r[3]-.081,Color("bd8472"))
  part(r[0],y-.103,-r[1],r[2],.206,r[3],SILL)
  for k in int(r[2]/.348):part(r[0]-r[2]*.5+.213+k*.348,y+.01,-r[1],.197,.029,r[3]*.556,SLATE)
 part(8.951,14.119,-8.351,.418,2.411,.265,Color("bd8472"))
 part(8.949,15.237,-8.351,.533,.206,.164,SILL)
 rod(7.297,15.46,-5.867,7.297,17.26,-5.867,.041,ZINC)

func garage(i):
 if i==0:return
 var cap=3.387
 part(span*.5,.259,.009,span,.823,.071,BASEMENT)
 if i in [4,6]:
  # Two accessible wall sections. The leaf pattern is inferred.
  var x=span*.5
  var w=span-.541
  var grade=.299 if i==4 else .204
  var h=2.335
  var y=grade+h*.5
  for s in BOTH:
   part(x+s*(w*.5+.039),y,.048,.095,h+.1,.134,SILL)
   part(x+s*(w*.5+.169),.413,.083,.231,.561,.135,BASEMENT)
  part(x,grade+h+.061,.067,w+.17,.115,.141,ZINC)
  part(x,y,.043,w,h,.096,SLATE)
  for j in 9:
   var u=grade+(j+.5)*h/9.
   part(x,u,.099,w-.026,h/9.-.014,.055,PANEL)
   for k in BOTH:part(x,u+k*.065,.127,w-.039,.018,.009,ZINC)
  part(x,grade+.836,.166,.329,.064,.089,SLATE)
  part(x,grade+.116,.151,w,.137,.04,SILL)
  solid(x,y,.0735,w,h,.116,"Gate"+str(i))
 if i in [4,5,6,7]:
  part(span*.5,cap,.05,span,.166,.177,ZINC)
 if i!=3:return
 # Auxiliary lean-to. H205.35 at the wall and H204.80 at the outer edge.
 part(span*.5,3.863,.071,span,.914,.178,ZINC)
 var frame=rot*Basis(Vector3.RIGHT,atan(.17463))
 var center=pt(3.47,BASE+3.19,1.722)
 m.box(center,Vector3(6.02,.105,3.456),SILL,GEO.MATTE,0.,frame)
 for j in 27:
  m.box(center+frame.x*((j-13)*.226)+frame.y*.067,Vector3(.034,.04,3.455),ZINC,GEO.MATTE,0.,frame)
 for x in [.643,6.287]:
  part(x,1.493,3.207,.128,2.911,.134,PANEL)
  solid(x,1.493,3.207,.128,2.911,.134,"Post"+str(int(x)))
  rod(x,2.228,3.207,x,3.,2.357,.066,PANEL)
 solid(3.47,2.792,3.207,6.02,.178,.174,"Beam")
 solid(.607,1.724,3.386,.116,2.33,.116,"Outlet")
 for x in [.643,6.287]:
  var brace=solid(x,2.614,2.782,.132,.132,1.149,"Brace"+str(int(x)))
  brace.basis=rot*Basis(Vector3.RIGHT,atan(.772/.85))
 part(3.47,2.792,3.207,6.02,.178,.174,PANEL)
 rod(.411,2.887,3.462,6.542,2.887,3.462,.075,ZINC)
 rod(.607,.56,3.386,.607,2.887,3.386,.058,ZINC)

func yard():
 for row in [[-473.19,87.67,-472.69,91.43,2.81],[-472.3,94.96,-470.99,105.03,2.84]]:
  plane(row[0],row[1],row[2],row[3])
  var top=row[4]
  var left=.146 if span>4. else 0.
  var length=span-.146-left
  var mid=left+length*.5
  part(mid,top*.5,-.215,length,top,.43,Color("c4b8a5"))
  solid(mid,top*.5,-.215,length,top,.43,"Fence"+str(int(row[1])))
  part(mid,top-.041,-.216,length,.112,.514,ZINC)
  part(mid,.405,-.213,length,.802,.47,BASEMENT)
  var posts=[span-.27] if span<4. else [.27,3.124,6.412,span-.268]
  for x in posts:
   part(x,1.486,-.213,.529,2.971,.572,CREAM)
   part(x,2.961,-.211,.624,.131,.675,SILL)
   solid(x,1.486,-.213,.529,2.971,.572,"Pier"+str(int(row[1]))+"_"+str(int(x)))
