extends RefCounted

# DBC1. OSM way 229323016 and the operator identify the ticket office.
# The roof and octagonal survey envelope stay in infill.gd. Frontage
# towards footway 926328138 is a working hypothesis, pending photography.
const FRAME=Color("394248")
const TRIM7=Color("cdc8b8")
const BLUE7=Color("2e475b")
static func panel(d,i,mid,axis,front,l,yaw,base,top):
 var street=i==1
 var low=preload("res://v660/promenade.gd").floor_sample(d,mid+front*.49)
 var cap=top-.94
 var sill=low-.021 if street else low+.76
 var height=cap-sill
 if height<1.12:return
 var width=1.48 if street else l-.88
 var p=mid+Vector3.UP*(sill+height*.5)
 d.box(mid+Vector3.UP*(low+.137)+front*.103,Vector3(l,.42,.125),d.plaster,yaw,FRAME)
 d.box(mid+Vector3.UP*(top-.148)+front*.126,Vector3(l+.151,.204,.295),d.metal,yaw)
 d.box(mid+Vector3.UP*(top-.307)+front*.134,Vector3(l+.098,.079,.253),d.trim,yaw)
 d.box(p+front*.134,Vector3(width+.18,height+.131,.146),d.plaster,yaw,TRIM7)
 d.box(p+front*.205,Vector3(width,height,.092),d.metal,yaw)
 d.box(p+front*.249,Vector3(width-.16,height-.173,.052),d.panes[i%2],yaw)
 d.box(p+front*.281+Vector3.UP*(height*.5-.456),Vector3(width,.068,.071),d.metal,yaw)
 if not street:
  d.box(p+front*.277,Vector3(.059,height,.063),d.metal,yaw)
  d.box(p+front*.247-Vector3.UP*(height*.5+.039),Vector3(width+.213,.099,.321),d.trim,yaw)
  return
 d.entrance_points["DBC1"]=[[p,front,axis,height]]
 d.box(p+front*.286-axis*.304,Vector3(.072,height,.089),d.metal,yaw)
 d.box(mid+Vector3.UP*(sill+.13)+front*.289,Vector3(width,.268,.055),d.metal,yaw)
 d.box(mid+Vector3.UP*(sill+.984)+front*.332-axis*.123,Vector3(.049,.385,.074),d.trim,yaw)
 d.box(mid+Vector3.UP*(sill+.025)+front*.262,Vector3(width+.243,.102,.492),d.plaster,yaw,TRIM7)
 var fascia=mid+Vector3.UP*(top-.611)+front*.218
 d.box(fascia,Vector3(3.49,.47,.228),d.plaster,yaw,BLUE7)
 var a=atan2(front.x,front.z)
 preload("res://v660/kiosks.gd").label(d,"BIURO PODRÓŻY",fascia+front*.128,a,.005)
 var address=mid+Vector3.UP*(sill+1.93)+axis*1.1+front*.136
 d.box(address,Vector3(.267,.329,.099),d.plaster,yaw,BLUE7)
 preload("res://v660/kiosks.gd").label(d,"7",address+front*.062,a,.004)
