extends RefCounted
# Roof centres in scene coordinates. The south shelter follows OSM way
# 1523677710. The north shelter follows the orthophoto and IKC photo.
const GEO=preload("res://v660/models.gd")
const WALK=preload("res://v660/promenade.gd")
const GREY=Color("aaaead")
const INK=Color("232a30")
const LIGHT=Color("eae8df")
const GLASS=Color(.45,.63,.64,.21)
const WOOD=Color("bd8344")
const BOTH=[-1.,1.]
const STOP2="4958532749"
const STOP3="T44"
var d
var m
var basis:Basis
var center:Vector3
var half:float
var side:float
var north:bool

func pt(x,y,z):
 return center+basis*Vector3(x,y,z)

func box(x,y,z,w,h,depth,tone,kind=1,tilt=0.):
 m.box(pt(x,y,z),Vector3(w,h,depth),tone,kind,0.,basis*Basis(Vector3.RIGHT,tilt))

func obstacle(x,y,z,w,h,depth):
 var hit=d.barrier(pt(x,y,z),Vector3(w,h,depth))
 hit.basis=basis

func label(text,x,y,z,scale):
 var l=Label3D.new()
 l.text=text
 l.pixel_size=scale
 l.font_size=64
 l.outline_size=0
 l.modulate=INK
 l.position=pt(x,y,z)
 l.basis=basis
 l.visibility_range_end=48.
 d.add_child(l)

func roof(z):
 return 2.414+(.245 if north else .138)*(1.-pow(z/side,2.))

func build(scene,model,id):
 d=scene
 m=model
 m.group="Shelter_"+id
 north=id==STOP3
 half=2. if north else 2.15
 side=.825 if north else .709
 center=Vector3(-1013.,0.,57.5) if north else Vector3(-891.23,0.,89.095)
 center.y=WALK.floor_sample(d,center)
 basis=Basis(Vector3.UP,-.1225 if north else PI+.0074)
 var x0=half-.131
 var z0=side-.166
 for sx in BOTH:
  for sz in BOTH:
   var x=x0*sx
   var z=z0*sz
   var foot=WALK.floor_sample(d,pt(x,0.,z))-center.y-.106
   box(x,(2.43+foot)*.5,z,.072,2.43-foot,.073,GREY,1)
   box(x,.033,z,.143,.091,.143,GREY,1)
  box(sx*x0,2.283,0.,.077,.182,2*z0+.071,GREY,1)
  box(sx*x0,.212,0.,.071,.063,2*z0+.06,GREY,1)
  box(sx*x0,1.214,0.,.012,1.948,2*z0-.069,GLASS,GEO.GLASS)
  obstacle(sx*x0,1.176,0.,.079,2.378,2*z0+.07)
  box(0.,2.281,sx*z0,2.*x0,.177,.081,GREY,1)
 box(0.,.21,-z0,2.*x0,.061,.081,GREY,1)
 for j in 3:
  var dx=2.*x0/3.
  box((j-1)*dx,1.21,-z0,.987*dx,1.963,.012,GLASS,GEO.GLASS)
  if j:box((j-1.5)*dx,1.205,-z0,.054,2.037,.067,GREY,1)
 if north:
  for i in 13:
   var x=(i/12.-.5)*2.*x0
   box(x,1.193,-z0-.039,.017,2.071,.018,GREY)
   if i==12:continue
   for j in 6:box(x+x0/12.,.332+.309*j+.121*(i%2),-z0-.039,x0/6.,.013,.018,GREY)
 obstacle(0.,1.16,-z0,2*x0,2.33,.092)
 for i in 16:
  var a=side*(i/8.-1.)
  var b=side*((i+1)/8.-1.)
  var dy=roof(b)-roof(a)
  var tilt=-atan2(dy,b-a)
  var length0=Vector2(b-a,dy).length()
  var h=(roof(b)+roof(a))*.5
  var offset=(a+b)*.5
  box(0.,h,offset,2.*half,.024,length0+.002,Color(.77,.73,.66,.54),GEO.GLASS,tilt)
  for rib in 6:
   box((rib/5.-.5)*(2.*half-.072),h-.022,offset,.046,.048,length0+.005,GREY,2,tilt)
 for s in BOTH:
  box(0.,2.403,s*side,2.*half,.064,.061,GREY,1)
  box(0.,2.362,s*(side-.27),2*x0,.131,.062,GREY,1)
 box(0.,2.291,z0+.05,1.873,.23,.05,INK)
 box(0.,2.291,z0+.079,1.843,.207,.016,LIGHT)
 label("MOŚCICKIEGO - ROLNICZA" if north else "MOŚCICKIEGO - PUŁASKIEGO",0.,2.292,z0+.094,.00183)
 bench(x0,z0)
 timetable(x0,z0)
 if not north:
  # The pole and litter bin stand west of the covered waiting area.
  var bin_x=half+1.94
  var base=pt(bin_x,0.,.19)
  base.y=WALK.floor_sample(d,base)
  m.tube(base-Vector3.UP*.112,base+Vector3.UP*.91,.054,GREY,2,10)
  m.tube(base+Vector3.UP*.209,base+Vector3.UP*.792,.212,Color("405552"),1,20)
  m.tube(base+Vector3.UP*.796,base+Vector3.UP*.806,.185,INK,1,20)
  for y in [.244,.77,.828]:m.ring(base+Vector3.UP*y,Vector3.UP,.219,.019,GREY,2,20)
  d.barrier(base+Vector3.UP*.43,Vector3(.442,.872,.443))
  box(0.,2.08,z0+.056,1.02,.18,.04,LIGHT)
  label("02   NA ŻĄDANIE",0.,2.08,z0+.087,.00165)
  for x in [-.405,.405]:box(x,2.172,z0,.027,.194,.029,GREY)
 print("TW_MOS shelter ",id," ",center)

func bench(x0,z0):
 var w=x0*1.285
 var x=x0*.314
 for j in 5:box(x,.492,-z0+.136+j*.09,w,.043,.082,WOOD.lightened(.025*(j%3)))
 for j in 2:box(x,.818+j*.109,-z0+.086,w,.099,.037,WOOD,1,-.057)
 for s in BOTH:
  var bx=x+s*(w*.5-.24)
  box(bx,.244,-z0+.258,.066,.562,.082,GREY,1)
  box(bx,.445,-z0+.289,.067,.053,.5,INK,2)
  box(bx,.709,-z0+.047,.054,.523,.037,INK,2)
 obstacle(x,.41,-z0+.294,w,.93,.513)

func timetable(x0,z0):
 var x=-x0*.645
 box(x,1.439,-z0+.092,.883,1.086,.092,GREY,1)
 box(x,1.439,-z0+.143,.805,.984,.019,Color("686969"))
 for j in 3:
  var px=x+.25*(j-1)
  box(px,1.503,-z0+.157,.229,.414,.012,LIGHT)
  box(px,1.672,-z0+.17,.201,.045,.009,Color("315780"))
  for k in 9:box(px,1.621-.031*k,-z0+.17,.19,.008,.01,INK)
 box(x,1.44,-z0+.197,.79,.972,.012,GLASS,GEO.GLASS)
