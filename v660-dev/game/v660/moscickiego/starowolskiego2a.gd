extends "res://v660/moscickiego/starowolskiego.gd"

# Attached northern wing. The scan establishes the balcony stack and
# the stepped return. Interior divisions and railing pattern are inferred.
const PAINT=Color("dfd3b9")
const STONE_BASE=Color("88786a")
const LEVELS=[5.14,8.68,12.26,15.83]
const RAILS=[6.05,9.62,13.08,16.81]
var pavement

func build(scene,row,polygons):
 d=scene
 key="E013"
 y0=row[2]
 m.group="MOS_E013"
 # Keep the same surveyed reference as the adjoining southern wing.
 # The original planar roof stops at the tops of the four dormers.
 plane(-364.39,10.89,-368.39,-4.77)
 pavement=WALK.floor_sample(d,pt(10.6,0.,1.24))
 fold(row,polygons)
 var ridge=rot
 plane(-364.39,10.89,-365.59,5.7)
 bays([2.81],[1.68],-1)
 downpipe(.158,20.72)
 # Wrap the projecting plaster relief around the 30 cm reveal.
 plane(-365.59,5.7,-365.88,5.77)
 bays([],[],-1)
 plane(-365.88,5.77,-368.39,-4.77)
 bays([2.03,5.31,8.694],[1.464,1.682,1.611],1)
 downpipe(span-.17,20.78)
 plane(-364.39,10.89,-368.39,-4.77)
 for pos in [2.79,7.41,10.72,14.]:
  dormer(pos)
 # Position of the cross stacks and isolated pipe from the 2025 cloud.
 for data in [[-375.7,11.25,.74,2.4,226.14,2.88],[-371.64,10.11,.75,.75,226.62],
    [-369.9,7.86,3.55,.8,226.64],[-369.02,7.19,.82,1.35,226.66],
    [-373.75,1.89,2.1,.78,226.58],[-374.46,-2.78,.77,3.32,226.64],
    [-374.75,-2.01,.77,.77,226.66]]:
  stack(data,ridge)
 var pipe=Vector3(-373.96,y0+25.765,-2.98)
 m.tube(pipe-Vector3.UP*1.6,pipe,.157,ZINC,2,12)
 m.tube(pipe-Vector3.UP*.067,pipe,.197,SLATE,2,12)
 var node=GEO._add(d,m.group,m.bake()[m.group],0.)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 node.set_meta("slabs",slabs)
 node.set_meta("dormers",dormers)
 print("TW_MOS E013 ",y0," ",pavement," ",slabs.size()," ",dormers.size())

func fold(row,faces):
 # Snap the common ridge and rear slope to the E012 survey,
 # whose independently simplified vertices differ by up to 5 cm.
 for face in faces:
  for v in face[1]:
   if v==[-371.35,12.57,23.31]:
    v[0]=-371.4
    v[1]=12.59
    v[2]=23.29
   elif v==[-377.43,11.71,21.02]:v[2]=21.
   elif v==[-372.2,10.46,23.18]:v[2]=23.2
 var roof=faces[12][1]
 var lower=[]
 var upper=[]
 for i in range(1,6):
  var raw=roof[i]
  var u=(Vector3(raw[0],0.,raw[1])-start).dot(axis)
  var corner=pt(u,0.,-1.026)
  var shoulder=[corner.x,corner.z,22.764]
  var foot=[raw[0],raw[1],20.66]
  lower.append(foot)
  upper.append(shoulder)
  # Match the adjoining roof seam exactly at the southern end.
  if i==1:
   shoulder[2]=22.67
   shoulder[0]=-365.236
   shoulder[1]=11.094
  if i==1 or i==5:
   var gable=faces[4 if i==1 else 10][1]
   var j=gable.find(raw)
   if j<0:
    push_error("Missing E013 roof vertex")
    return
   gable.insert(j+1 if i==1 else j,shoulder)
  for face in faces:
   if face[0]!="Wall":continue
   var k=face[1].find(raw)
   if k>=0:face[1][k]=foot
  roof[i]=shoulder
 # The gable mesh follows the folded roof. Keep the rectangular
 # backing walls below its lowest point, including both ends.
 row[8][0]=20.60
 row[8][5]=20.60
 row[8][6]=23.08
 for i in [7,8,9,10]:row[8][i]=20.91
 for i in range(1,5):
  row[8][i]=20.66
  faces.append(["Roof",[lower[i-1],lower[i],upper[i],upper[i-1]]])
 # Standing folds on the steep apron are generated in the same shader
 # as the main roof so that they follow the measured pitch.

func band(reveal,y,out,height,depth,color):
 # Terminate each band at its own projection onto the return.
 var extent=out+depth*.5
 var u=span*.5
 var width=span
 if reveal:
  u-=extent-.006
  width+=.012
 elif start.z>10.:
  u+=extent*.5
  width+=extent
 box(u,y,out,width,height,depth,color)

func bays(centers,widths,balcony):
 var reveal=centers.is_empty()
 band(reveal,pavement+.375,.106,1.977,.112,STONE_BASE)
 band(reveal,pavement+1.377,.149,.132,.231,GREY)
 band(reveal,pavement+3.26,.092,3.725,.112,Color("c4bcb1"))
 for j in 7:band(reveal,pavement+1.675+j*.504,.148,.448,.081,Color("dbd2c5"))
 band(reveal,pavement+5.068,.17,.142,.25,GREY)
 var top=y0+20.66
 band(reveal,(top+pavement+5.102)*.5,.087,top-pavement-5.102,.098,PAINT)
 for h in [8.681,12.249,15.824]:
  band(reveal,pavement+h,.157,.053,.101,Color("b8ad99"))
 for item in [[19.94,.104,.21],[20.13,.263,.169],[20.34,.126,.316],[20.505,.179,.46],[20.634,.065,.515]]:
  band(reveal,y0+item[0],item[2]*.5-.02,item[1],item[2],ZINC if item[0]>20.54 else GREY)
 for j in centers.size():
  var x=centers[j]
  var w=widths[j]
  # The scan does not locate a door below the balconies.
  if j!=balcony:grille(x)
  opening(x,pavement+2.921,w,2.162,false,true)
  for i in 4:
   var y=pavement+LEVELS[i]
   var access=j==balcony
   opening(x,y+(1.473 if access else 1.83),w,2.595 if access else 1.974,access,false)
   if access:balcony_slab(x,y,RAILS[i]-LEVELS[i])

func balcony_slab(x,y,h):
 var mid=pt(x,y,1.178)
 slabs.append(mid)
 box(x,y-.076,.606,2.341,.152,1.146,GREY)
 box(x,y-.026,1.159,2.377,.061,.084,ZINC)
 for j in 3:
  var left=pt(x-1.148,y,1.164)
  var right=pt(x+1.148,y,1.164)
  if j==1:right=pt(x-1.148,y,.18)
  if j==2:left=pt(x+1.148,y,.18)
  var count=ceili(left.distance_to(right)/.13)
  for k in count+1:
   var p=left.lerp(right,float(k)/count)
   m.tube(p,p+Vector3.UP*h,.017 if k%4==0 else .012,METAL,1,6)
  for level in [.095,h-.147,h]:
   m.tube(left+Vector3.UP*level,right+Vector3.UP*level,.019 if level<h else .027,METAL,1,8)
