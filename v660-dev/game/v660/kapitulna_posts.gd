extends "res://v660/north.gd"

# Kapitulna. Interpolated from the row ending at the chamfer of no. 14.
# Leave the museum gateway and both approaches to the passage clear.
const TIN=Color("85898e")
const BLACK=Color("222529")
const EDGE=Color("35373a")
const CAP=[[.879,.036],[.887,.049],[.907,.054],[.929,.049],[.948,.033],[.957,.001]]
const BASE=[[-.067,.083],[.023,.083],[.037,.076],[.052,.075],[.061,.066],[.131,.046],[.158,.046],[.169,.04],[.832,.04],[.846,.05],[.867,.05],[.881,.033]]
var count=0

func street(district):
 d=district
 m.group="Kapitulna_Posts"
 # Ease the spacing near the stair mouth and doors rather than placing
 # posts on the shop, museum or arcade axes.
 var even={0:-.025,1:-.093,2:-.159,3:.176,4:.084,5:.035,17:.159,18:.346,19:.604,20:.392,21:.217,22:.093,23:-.056,24:.347,25:.121}
 var odd={0:-.879,1:-.592,2:-.275,3:-.11,4:-.22,5:.207,6:.112,7:-.164,8:-.378,9:-.091,10:-.302,11:-.123}
 for i in 27:
  var x=217.02+1.977*i+even.get(i,0.)
  post(x,-174.681-.136*(x-215.))
 for p in [Vector2(269.82,-182.39),Vector2(271.07,-183.97),Vector2(271.02,-185.91)]:
  post(p.x,p.y)
 for i in 17:
  var x=229.35+1.96*i+odd.get(i,0.)
  post(x,-171.639-.172*(x-229.),i==10)
 install_fronts()

func post(x,z,signpost=false):
 var p=Vector3(x,0.,z)
 p.y=preload("res://v660/promenade.gd").floor_sample(d,p)
 var height=2.93 if signpost else .957
 var body=StaticBody3D.new()
 var shape=CollisionShape3D.new()
 shape.shape=CylinderShape3D.new()
 shape.shape.radius=.066
 shape.shape.height=height+.049
 shape.position.y=(height-.049)*.5
 body.add_child(shape)
 body.name="Kapitulna_Post_"+str(count)
 d.add_child(body)
 body.position=p
 count+=1
 var front=Vector3(-1.,0.,.172).normalized()
 f=Transform3D(Basis(Vector3.UP.cross(front),Vector3.UP,front),p)
 profile(0.,0.,0.,BASE,BLACK,2)
 if not signpost:
  profile(0.,0.,0.,CAP,EDGE,2)
  return
 beam(Vector3(0.,.864,0.),Vector3(0.,2.928,0.),.037,TIN,2,12)
 for y in [2.192,2.669,2.853]:
  box(0.,y,.039,.461,.031,.023,EDGE,2)
  box(0.,y,0.,.092,.039,.092,IRON,2)
 box(0.,2.727,.063,.617,.617,.03,TIN,2)
 box(0.,2.727,.081,.606,.606,.011,ENAMEL)
 box(0.,2.727,.089,.568,.568,.009,Color("15569a"))
 plaque(0.,2.733,.099,"P",.48,ENAMEL)
 box(0.,2.191,.062,.609,.394,.033,TIN,2)
 box(0.,2.191,.082,.588,.371,.012,ENAMEL)
 # Fine print is not legible in the available photographs.
 for j in 3:
  box(0.,2.24-.045*j,.091,.262 if j==2 else .404,.012,.008,Color("989997"))

const ENAMEL=Color("f8f6e8")
