extends RefCounted

# Low relief on D719's bronze portal. The figures and gestures are approximations.
# The tympanum is arranged in rays and the two leaves in six horizontal registers.
var h
var parts=[]
var colors=[]
const RIDGE=Color("a48662")
const DARK=Color("484741")
const LIGHT=Color("908675")
const OLIVE=Color("716d5f")
const VERDIGRIS=Color("677269")

func form(x,y,z,rx,ry,rz,tone,tilt=0.):
 var axes=h.frame*Basis(Vector3.BACK,tilt)
 parts.append(Transform3D(axes.scaled_local(Vector3(rx,ry,rz)),h.base+h.frame*Vector3(x,y,z)))
 colors.append(tone)

func relief_figure(x,y,size,gesture,shade):
 var swing=sin(gesture*1.78)*.37
 var color=[OLIVE,LIGHT,VERDIGRIS,OLIVE,DARK][shade%5]
 form(x,y-.025*size,.281,.036*size,.089*size,.027,color,swing)
 form(x-.059*swing*size,y+.058*size,.297,.039*size,.046*size,.029,OLIVE if shade%2 else LIGHT,swing)
 form(x-.095*swing*size,y+.112*size,.307,.024*size,.031*size,.031,LIGHT,swing)
 for side in [-1,1]:
  var angle=.48+sin(gesture*.764+side)*.84
  form(x+side*.042*size,y+size*(.025-.025*cos(angle)),.301,.014*size,.055*size,.015,color,side*angle)
  form(x+(.024*side+.058*swing)*size,y-.065*size,.314,.013*size,.072*size,.011,LIGHT if shade%3==0 else OLIVE,swing+.138*side)

func build(host):
 h=host
 var leaf=h.d.material("36332e",.54,.48)
 var raised=h.d.material("574f40",.51,.45)
 h.piece(0.,1.149,.122,1.756,2.214,.132,leaf)
 for side in [-1,1]:
  h.piece(.428*side,1.142,.202,.825,2.176,.062,raised)
  h.piece(.426*side,1.157,.239,.744,2.026,.032,leaf)
  h.piece(.018*side,1.134,.254,.023,2.159,.062,h.d.metal)
  for row in 6:
   var y=.313+row*.324
   var n=[3,4,2,4,3,1][row] if side<0 else [4,2,3,3,4,2][row]
   for i in n:
    var x=(.134+((i+.5)/n)*.637)*side
    var u=row*7+i+int(side+1)
    relief_figure(x,y+.028*sin(u),1.+.11*cos(u),u,u)
   if row>0:
    form(side*.433,y-.156,.283,.341,.015,.022,OLIVE,.022*side)
  # Vine and handles at the central joint.
  for i in 23:
   var y=.574+i*.062
   var x=.062+.018*sin(.65*i)
   form(side*x,y,.277,.023,.052,.025,OLIVE,.24*cos(i*.65)*side)
   form(side*(x+.033),y,.299,.019,.04,.021,RIDGE if i%5==1 else VERDIGRIS,-side*.871)
  for j in 9:
   var u=j/8.
   form(side*(.042+.149*u),1.01+.125*u*u,.344+.057*sin(PI*u),.023,.036,.032,RIDGE,side*(u-1.42))
  for j in 14:
   var a=j*.087
   form(side*(.071+.671*sin(a)),2.294-.348*cos(a),.291,.085,.021,.031,LIGHT,side*a*.46)
 for i in 21:
  var y=(i+.5)*.041
  h.piece(0.,2.228+y,.161,2.*sqrt(.864*.864-y*y),.043,.164,leaf)
 for i in range(-8,9):
  var a=i*.084
  var x=.955*sin(a)
  var y=3.032-.973*cos(a)
  h.piece(x*.5,(y+3.031)*.5,.263,.018,.973,.024,raised,a)
  relief_figure(x,y,.792,i+8,i+8)
 form(0.,2.673,.303,.061,.142,.054,LIGHT)
 form(0.,2.842,.303,.042,.044,.038,RIDGE)
 for s in [-1,1]:form(s*.151,2.853,.305,.176,.046,.054,OLIVE,s*.458)
 var shape=SphereMesh.new()
 shape.radius=1.
 shape.height=2.
 shape.radial_segments=8
 shape.rings=4
 shape.material=h.d.material("ffffff",.495,.417)
 var group=MultiMesh.new()
 group.transform_format=MultiMesh.TRANSFORM_3D
 group.use_colors=true
 group.mesh=shape
 group.instance_count=parts.size()
 for i in parts.size():
  group.set_instance_transform(i,parts[i])
  group.set_instance_color(i,colors[i])
 var item=MultiMeshInstance3D.new()
 item.name="D719_BronzeReliefs"
 item.multimesh=group
 item.visibility_range_end=44.
 item.visibility_range_end_margin=7.
 h.d.add_child(item)

