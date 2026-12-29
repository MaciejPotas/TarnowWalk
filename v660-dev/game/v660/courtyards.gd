extends RefCounted

# Retain the triangulated roof and original cut openings. Only work on planes
# whose exposed part has no aperture in the existing triangle survey.
static func build(d):
 var rows=JSON.parse_string(FileAccess.get_file_as_string("res://v660/facets.json"))
 var facets_count=rows.size()
 var floors=JSON.parse_string(FileAccess.get_file_as_string("res://v660/motion_thresholds.json")).openings
 var risers=d.material("897f70",.82)
 rows.append_array(JSON.parse_string(FileAccess.get_file_as_string("res://v660/elevations.json")))
 var trims=[d.material("b2a898",.88),d.material("bca68d",.86),d.material("d7cdb5",.87)]
 var doors=[d.material("61574a",.64),d.material("574136",.57),d.material("405256",.59)]
 var ledge=d.material("716861",.84)
 var zinc=d.material("6f7776",.39,.49)
 var snow=d.material("c2c7ca",.81)
 var replaced=JSON.parse_string(FileAccess.get_file_as_string("res://v660/rebase.json")).map(func(entry):return entry[0][0])
 preload("res://v660/school.gd").new().build(d)
 var done=0
 var entrance={}
 for row_i in rows.size():
  var r=rows[row_i]
  var references=floors.get(("f"+str(row_i)) if row_i<facets_count else ("e"+str(row_i-facets_count)),{})
  if r[0] in replaced or r[0]=="D74F":continue
  # School complex and Goldhammera 4,6. Their fronts are rebuilt in
  # szczepanik.gd. Omit only the adjoining party walls on the east edge.
  if r[0]=="E09D" and (r[5]>.7 or r[6]<-.91):continue
  if r[0]=="E09E" and r[5]>.95:continue
  if r[0]=="DC91" and (r[6]<-.91 or r[5]>.98 and r[1]>272.):continue
  if r[0]=="DABC" and r[6]<-.94:continue
  if r[0]=="0F7E" and r[1] in [-5.6,.21,4.62,22.75]:continue
  if r[0]=="0F78" and is_equal_approx(r[1],-28.6):continue
  if r[0] in ["1291","12D7","12D5","CEA3","E1CB","E1CA","D658"]:continue
  var u=Vector3(r[1],0.,r[2])
  var v=Vector3(r[3],0.,r[4])
  var axis=(v-u).normalized()
  var front=Vector3(r[5],0.,r[6]).normalized()
  var mid=(u+v)*.5
  if r[0]=="DD43" and r[9]=="yard":mid+=front*.249
  var yaw=atan2(-axis.z,axis.x)
  var length=u.distance_to(v)
  var floor_y=d.height(mid.x,mid.z)
  # Low roof of the service wing joins the A483 gable at 12.47 m.
  var high=12.49 if r[0]=="D7C9" else r[8]
  var height=high-floor_y
  if height<2.32 or absf(floor_y-r[7])>3.:continue
  var lower=minf(r[7],minf(d.height(u.x,u.z),d.height(v.x,v.z)))-.36
  if r[0] in ["DF7D","DECB","DE02"]:
   var depth_to_grade=high-lower
   var center=mid+Vector3.UP*(lower+high)*.5-front*.026
   var wall=Vector3(length,depth_to_grade,.082)
   d.box(center,wall,d.plaster,yaw,Color("d4bf9e") if r[0]=="DECB" else Color("cdc7b7"))
   d.barrier(center,wall).rotation.y=yaw
  if r[0] in ["D7C9","osm-213811649"]:
   # Return behind the service wing of Katedralny 1. Its GML parcel lies
   # across (and partially between) Rynek 24 and the former A483 mesh.
   var span=3.54 if r[0]=="D7C9" else 5.72
   var shell=Vector3(length+.183,high-lower,.46)
   var location=mid+Vector3.UP*(lower+high)*.5-front*.211
   var body=d.barrier(location,shell)
   body.rotation.y=yaw
   body.name="Lot_"+r[0]
   var envelope=MeshInstance3D.new()
   envelope.name="Envelope"
   envelope.mesh=BoxMesh.new()
   envelope.mesh.size=shell
   envelope.mesh.material=trims[2]
   body.add_child(envelope)
   for s in [-1,1]:
    var spout=mid+axis*s*(length*.5-.172)+front*.187
    var gutter=spout+Vector3.UP*(high+floor_y)*.5
    d.box(gutter,Vector3(.095,height,.098),zinc,yaw)
    for k in range(1,ceili(height*.53)):
     d.box(spout+Vector3.UP*(floor_y+1.79*k),Vector3(.135,.047,.142),d.metal,yaw)
    d.box(spout+Vector3.UP*(floor_y+.248)+front*.11,Vector3(.106,.38,.103),zinc,yaw,Color.WHITE,-.62)
   for side in [-1,1]:
    d.box(location+axis*side*length*.5-front*(span*.5-.219),Vector3(.191,high-lower,span),trims[2],yaw)
   if r[0]!="D7C9":d.box(mid-front*(span*.5+.011)+Vector3.UP*high,Vector3(length+.39,.282,span+.38),zinc,yaw)
  var depth=floor_y-lower+.41
  var style=absi(hash(r[0]))
  var frame=doors[style%3]
  var border=trims[(style/3)%3]
  var house=r[9]=="house"
  var service=r[9]=="service"
  var low=r[9]=="yard" or service
  var levels=clampi(roundi(height/(3.22 if house else 3.64)),1,6)
  var estate=r[9]=="estate"
  var apartment=r[9]=="apartment"
  if estate:levels=roundi(height/3.03)
  if r[0]=="DECB" and height>14.:levels=5
  if r[0]=="E0D9":levels=2
  var rowsize=height/levels
  var bays=maxi(1,roundi(length/(3.65 if service else 2.98 if house else 3.39)))
  if estate:bays=roundi(length/2.945)
  if r[0]=="DECB" and length>33.:bays=11
  var spacing=length/bays
  var base=mid+Vector3.UP*(lower+depth*.5)
  d.box(base+front*.048,Vector3(length,depth,.159),ledge,yaw)
  d.box(mid+Vector3.UP*(floor_y+.43)+front*.086,Vector3(length,.08,.173),border,yaw)
  d.box(mid+Vector3.UP*(high-.156)+front*.079,Vector3(length+.015,.131,.253),zinc,yaw)
  if house:
   for j in 3:d.box(mid+Vector3.UP*(high-.483+j*.116)+front*.079,Vector3(length,.097,.154+.06*j),border,yaw)
  for level in levels:
   var y=floor_y+rowsize*level
   if level==1 and not low:d.box(mid+Vector3.UP*y+front*.063,Vector3(length,.147,.175),border,yaw)
   for i in bays:
    var x=(i+.5)*spacing-length*.5
    var c=mid+axis*x+Vector3.UP*y
    var dimensions=references.get(str(i),null) if level==0 else null
    var first_entry=i==0
    if estate or apartment:first_entry=i==bays/2 or (estate and bays>13 and absi(i-bays/2)==7)
    if level==0 and first_entry and length>4.68 and (not entrance.has(r[0]) or estate):
     entrance[r[0]]=true
     var w=2.62 if low and spacing>3.1 else 1.53
     var h=minf(rowsize*.843,2.624)
     if dimensions!=null:
      assert(dimensions[0]==1)
      c.y=dimensions[1]
      h=dimensions[2]
      var base_height=c.y-dimensions[3]+.106
      d.box(c+front*.295-Vector3.UP*(base_height*.5),Vector3(w+.214,base_height,.565),risers,yaw)
      if base_height>.25:
       var curb=d.barrier(c+front*.295-Vector3.UP*(base_height*.5),Vector3(w+.214,base_height,.565))
       curb.name="EntrySill_"+r[0]+"_"+str(row_i)+"_"+str(i)
       curb.rotation.y=yaw
     d.box(c+Vector3.UP*h*.5+front*.111,Vector3(w+.24,h+.17,.224),border,yaw)
     d.box(c+Vector3.UP*h*.5+front*.245,Vector3(w,h,.14),frame,yaw)
     for j in 12:
      d.box(c+axis*w*(j-5.5)/12.+Vector3.UP*h*.468+front*.331,Vector3(.013,h*.91,.031),d.metal,yaw)
     for sign_x in [-1,1]:
      d.box(c+axis*.119*sign_x+front*.4+Vector3.UP*1.217,Vector3(.052,.185,.092),zinc,yaw)
     d.box(c+Vector3.UP*(h+.16)+front*.244,Vector3(w+.41,.149,.48),ledge,yaw)
     if estate or apartment:
      d.box(c+Vector3.UP*(h+.298)+front*.46,Vector3(w+.62,.109,.98),zinc,yaw)
      d.wall_lamp(c+axis*1.038+Vector3.UP*2.52,axis,front,yaw)
     continue
    var h=minf(1.882,rowsize*(.39 if low else .555))
    var w=minf(spacing*.672,1.941 if service else 1.322)
    if estate:w=1.727
    if r[9]=="shop" and level==0:
     w=spacing*.816
     h=rowsize*.715
    var pos=c+Vector3.UP*rowsize*(.64 if low else .499)
    if dimensions!=null:
     assert(dimensions[0]==0)
     h=dimensions[2]
     pos.y=dimensions[1]+h*.5
    d.box(pos+front*.041,Vector3(w+.213,h+.221,.164),border,yaw)
    d.box(pos+front*.142,Vector3(w+.032,h+.032,.107),frame,yaw)
    d.box(pos+front*.217,Vector3(w-.133,h-.135,.044),d.panes[int((style+i+level*3)%5==0)],yaw)
    for j in (2 if low else 1):
     d.box(pos+front*.24+axis*(w*(j-.5)*.321 if low else 0.),Vector3(.064,h-.074,.056),frame,yaw)
    d.box(pos+front*.248+Vector3.UP*(.189*h if not service else 0.),Vector3(w-.051,.059,.046),frame,yaw)
    d.box(pos+front*.18-Vector3.UP*(h*.5+.086),Vector3(w+.29,.147,.328),ledge,yaw)
    if estate or apartment:
     if level>0 and (i%5==1 or i%5==3 and apartment):
      d.balcony(pos-Vector3.UP*rowsize*.456,axis,front,yaw,w+.644)
     if estate:
      d.box(pos+front*.242+axis*w*.201,Vector3(.048,h-.051,.046),frame,yaw)
    if house:d.box(pos+front*.146+Vector3.UP*(h*.5+.216),Vector3(w+.451,.138,.284),border,yaw)
  if length>5.7:
   var edge=mid+axis*(length*.5-.264)+front*.164
   d.box(edge+Vector3.UP*(floor_y+height*.5),Vector3(.105,height,.103),zinc,yaw)
   for j in range(1,int(height),2):d.box(edge+Vector3.UP*(floor_y+j),Vector3(.149,.067,.153),d.metal,yaw)
  done+=1
 print("TW660 exposed elevations ",done)
