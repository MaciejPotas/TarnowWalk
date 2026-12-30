extends "res://v660/moscickiego/fronts.gd"

# Starowolskiego 2 / Mościckiego 13. Heights above the fitted LoD2 origin.
const BAYS=[5.41,9.02,12.62,16.21,19.81]
const METAL=Color("31443c")
const GREY=Color("958a82")
const WARM=Color("b9a998")
const LIGHT=Color("d4d0c9")
const ROOF_RED=Color("714037")
const CLADDING=Color("c9cdd0")
const ZINC=Color("605b5b")
const SILL=Color("4e7061")
const BEND=Vector3(-361.81,0.,22.88)
var y0
var slabs=[]
var dormers=[]

func build(scene,row,polygons):
 d=scene
 key="E012"
 y0=row[2]
 m.group="MOS_E012"
 # The survey follows the tops of the dormers. Restore the steeper
 # lower pitch at the street, leaving the measured ridge and tower intact.
 # The plaster backing has an 11 cm thickness. Recess it under
 # the common roof, leaving the measured gable mesh intact.
 row[8][2]=23.08
 row[8][1]=20.92
 row[8][9]=20.66
 row[8][4]=20.66
 row[8][10]=20.66
 row[8][3]=20.66
 fold_roof(polygons,24,0,1,9,18)
 fold_roof(polygons,21,3,4,17,2)
 plane(-379.43,29.84,-366.81,24.97)
 wing([span-10.75,span-6.61,span-2.7],true)
 # This flue tracks the party wall above no. 15. Its axis is
 # skewed relative to the ridge. Keep the cap inside the gable.
 var party=Basis(Vector3.UP,atan2(3.24,11.56))
 stack([-380.56,24.13,.80,3.20,226.68,2.43],party)
 stack([-379.99,23.69,.80,.71,226.70],party)
 for data in [[-376.41,22.25,2.25,.78,226.71],[-377.86,19.75,.78,2.15,226.72,2.82],
    [-377.13,19.52,.74,.72,226.74,2.82],[-372.56,20.84,2.2,.81,226.70]]:
  stack(data,rot)
 plane(-362.68,17.87,-364.39,10.89)
 wing([2.25,6.15],false)
 stack([-368.17,15.19,1.91,.79,226.64],rot)
 plane(-366.87,24.7,-361.81,22.88)
 var fn=normal
 var fa=axis
 tower(true)
 plane(-361.81,22.88,-362.98,17.95)
 tower(false)
 for i in 6:
  var y=y0+(BAYS[i] if i<5 else 23.24)
  var depth=[1.24,1.22,1.23,1.21,.84,.46][i]
  var reach=[3.09,3.10,3.11,3.12,2.88,5.41][i]
  var turn=BEND+Vector3.UP*y
  var join=turn+(normal+fn)*depth/(1.+fn.dot(normal))
  var a=turn-fa*reach
  var b=turn+axis*(reach if i!=5 else 5.08)
  slab(a,turn,join,a+fn*depth,fn,false,true)
  slab(turn,b,b+normal*depth,join,normal,true,false)
  if i<5:slabs.append(join)
 plane(-367.4,24.17,-362.65,22.63)
 attic(true)
 plane(-362.65,22.63,-363.92,17.81)
 attic(false)
 var node=GEO._add(d,m.group,m.bake()[m.group],0.)
 node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
 node.set_meta("joins",slabs)
 node.set_meta("dormers",dormers)
 print("TW_MOS E012 ",y0," ",slabs.size()," ",dormers.size())

# Split each street pitch where the ALS profile changes inclination.
# Share every new seam vertex with the adjoining gable and tower walls.
func fold_roof(faces,index,left,right,gable_a,gable_b):
 var roof=faces[index][1]
 var feet=[]
 var shoulders=[]
 for i in [left,right]:
  var original=roof[i].duplicate()
  var next=roof[i-1] if i==left else roof[(i+1)%roof.size()]
  var distance=Vector2(next[0]-original[0],next[1]-original[1]).length()
  var foot=[original[0],original[1],20.66]
  var shoulder=[lerpf(original[0],next[0],.87/distance),lerpf(original[1],next[1],.87/distance),22.67]
  var gable=faces[gable_a if i==left else gable_b][1]
  var j=gable.find(original)
  if j<0 or distance<.87:
   push_error("Starowolskiego roof mismatch")
   return
  var advance=gable[(j+1)%gable.size()]==next
  gable.insert(j+1 if advance else j,shoulder)
  for face in faces:
   if face[0]!="Wall":continue
   var k=face[1].find(original)
   if k>=0:face[1][k]=foot
  roof[i]=shoulder
  feet.append(foot)
  shoulders.append(shoulder)
 faces.append(["Roof",[feet[0],feet[1],shoulders[1],shoulders[0]]])

# Cap heights in the fitted 2025 scan datum. Shafts crossing the
# party line reach under the lower of the two sloping surfaces.
func stack(data,ridge):
 var top=Vector3(data[0],y0+data[4]-202.335,data[1])
 var height=data[5] if data.size()>5 else 1.88
 m.box(top-Vector3.UP*(.054+height*.5),Vector3(data[2],height,data[3]),Color("976b54"),1,0.,ridge)
 m.box(top-Vector3.UP*.054,Vector3(data[2]+.086,.108,data[3]+.086),ZINC,1,.012,ridge)
 var long=data[2]>data[3]
 var w=maxf(data[2],data[3])
 var count=floori(w/.433)
 for j in count:
  var along=(ridge.x if long else ridge.z)*w*((j+.5)/count-.5)
  m.box(top+along+Vector3.UP*.012,Vector3(.229,.03,.248),SLATE,1,0.,ridge)

func base(tower_part):
 var c=span*.5
 box(c,y0+.39,.113,span,2.91,.094,Color("786b62"))
 box(c,y0+1.853,.148,span,.09,.121,GREY)
 if tower_part:
  box(c,y0+3.89,.098,span,4.01,.094,LIGHT)
 else:
  box(c,y0+3.887,.083,span,4.014,.098,GREY)
  for i in 8:box(c,y0+2.142+i*.5,.135,span,.438,.073,LIGHT)
  box(c,y0+5.865,.176,span,.15,.237,GREY)

func wing(bays,front):
 var c=span*.5
 base(false)
 box(c,y0+13.142,.092,span,14.57,.087,WARM)
 for y in [9.42,13.07,16.65]:
  box(c,y0+y,.143,span,.078,.093,GREY)
 for f in [[19.94,.104,.21],[20.13,.263,.169],[20.34,.126,.316],[20.505,.179,.46],[20.634,.065,.515]]:
  box(c,y0+f[0],f[2]*.5-.02,span,f[1],f[2],ZINC if f[0]>20.54 else GREY)
 for i in bays.size():
  var x=bays[i]
  var center=front and i==1
  var narrow=not front and i==1
  grille(x)
  opening(x,y0+3.571,1.251 if narrow else 1.82,2.15,false,true)
  for j in 4:
   var y=y0+BAYS[j]
   opening(x,y+(1.54 if center else 1.99),1.216 if narrow else 1.73,2.79 if center else 1.96,center,false)
   if center:
    var left=pt(x-1.195,y,0.)
    var right=pt(x+1.195,y,0.)
    slab(left,right,right+normal*1.18,left+normal*1.18,normal,false,false,j)
  dormer(x-.09 if center else x)
 if front:
  downpipe(span-.127,20.78)
  dish(bays[1]-1.51,13.81)

func grille(x):
 var foot=WALK.floor_sample(d,pt(x,0.,.31))
 var h=clampf(y0+1.438-foot,.42,.721)
 var y=maxf(foot+.111+h*.5,y0+1.012)
 box(x,y,.171,1.192,h+.073,.081,GREY)
 box(x,y,.219,1.101,h,.039,SLATE)
 for i in 8:box(x-.476+i*.136,y,.263,.036,h,.042,METAL)
 for i in BOTH:box(x,y+i*h*.179,.271,1.128,.033,.049,METAL)

func opening(x,y,w,h,access,ground):
 var toe=y-h*.5
 var lintel=y+h*.5
 box(x,y,.158,w+.218,h+.207,.067,GREY if ground else ZINC)
 box(x,y,.198,w+.112,h+.102,.049,SLATE)
 glazing(x,y,.222,w,h,int(x*10.+y*4.)%8==0)
 for s in BOTH:
  box(x+s*(w*.5-.026),y,.264,.07,h,.063,WHITE)
  box(x,y+s*(h*.5-.024),.272,w,.058,.068,WHITE)
  box(x+s*w*.164,y,.264,.061,h,.065,WHITE)
  if not ground:box(x+s*w*.31,lintel-.247,.261,.024,.432,.048,WHITE)
 box(x,lintel-.526,.282,w,.079,.077,WHITE)
 box(x,toe-.046,.226,w+.18,.077,.374,SILL if ground else ZINC)
 if access:
  for s in BOTH:
   box(x+s*.335*w,toe+.338,.281,w*.297,.54,.081,WHITE)

func dormer(x):
 var y=y0+21.64
 box(x,y,-.566,1.667,1.458,1.334,ROOF_RED)
 box(x,y,.136,1.46,1.21,.076,WHITE)
 glazing(x,y,.197,1.312,1.041)
 for s in BOTH:
  box(x+s*.447,y+.834,-.423,.954,.108,1.392,ROOF_RED,-s*.201)
  box(x+s*.447,y+.782,.258,.922,.057,.044,IVORY,-s*.201)
 box(x,y+.73,-.462,.916,.204,1.341,ROOF_RED)
 dormers.append(pt(x,y+.99,.18))

func downpipe(x,top):
 var bottom=WALK.floor_sample(d,pt(x,0.,.35))+.146
 tube(Vector3(x,y0+top,.276),Vector3(x,bottom,.276),.068,ROOF_RED,2)
 tube(Vector3(x,bottom,.276),Vector3(x,bottom-.051,.438),.068,ROOF_RED,2)
 for i in 11:
  var y=y0+1.03+1.84*i
  tube(Vector3(x,y,.276),Vector3(x,y+.057,.276),.085,ZINC,2)

func tower(front):
 base(true)
 var c=span*.5
 box(c,y0+14.412,.096,span,17.114,.087,Color("a79688"))
 box(c,y0+22.99,.129,span,.259,.26,GREY)
 var x=span-1.837 if front else 1.816
 grille(x)
 opening(x,y0+3.777,1.756,2.25,false,true)
 for i in 5:opening(x,y0+BAYS[i]+1.62,1.724,2.79,true,false)
 if front:
  dish(1.47,9.87)
  # Recessed patches of old render visible below the upper balconies.
  for patch in [[.94,19.65,1.29,.681],[2.88,16.02,.92,.187],[4.99,12.41,.63,.227],[3.77,9.23,1.63,.213]]:
   var prev=Vector3.ZERO
   for i in 13:
    var r=1.+sin((i%12)*4.32)*.169
    var a=i*TAU/12.
    var p=pt(patch[0]+cos(a)*patch[2]*r*.5,y0+patch[1]+sin(a)*patch[3]*r*.5,.146)
    if i>0:m.layer(1).quad(pt(patch[0],y0+patch[1],.146),prev,p,p,normal,Color("bead9f"))
    prev=p
  dish(1.16,13.47)
  antenna(.242,23.14,2.78)
  # Small blue enamel plate on the corner.
  box(span-.41,y0+2.142,.177,.318,.183,.053,Color("355877"))
  kana_label("13",span-.41,y0+2.142,.219,.00176,WHITE)
 else:downpipe(span-.093,23.18)

func attic(front):
 var c=span*.5
 ribbed(pt(c,y0+25.066,.098),Vector3(span,3.593,.171),CLADDING,Vector2(roundf(span/.103),0.),.18)
 box(c,y0+26.946,.072,span+.066,.208,.337,ZINC)
 for i in 22:box(i*span/21.,y0+27.165,.077,.022,.251,.023,METAL)
 box(c,y0+27.194,.077,span,.021,.022,METAL)
 if front:
  opening(c,y0+24.478,1.698,1.438,false,false)
  dish(c+1.317,24.49)
  antenna(span-.07,26.99,.96)
  antenna(.147,26.99,.817)
  for i in [0.,1.]:
   var pole=pt(.42+i*.38,y0+27.46+i*.19,-.227)
   m.tube(pole-Vector3.UP*.66,pole,.017,ZINC,1,7)
   m.tube(pole,pole+(normal+axis*.4)*.038,.169-i*.05,CLADDING,1,12)

func dish(x,level):
 var y=y0+level
 tube(Vector3(x,y-.176,.117),Vector3(x,y-.061,.691),.034,ZINC)
 var out=(normal+Vector3.UP*.483-axis*.63).normalized()
 var center=pt(x,y,.701)
 m.tube(center,center+out*.056,.316,LIGHT,1,16)
 m.tube(center-Vector3.UP*.253,center+out*.28,.018,ZINC,1,8)

func antenna(x,y,h):
 tube(Vector3(x,y0+y,.251),Vector3(x,y0+y+h,.251),.023,METAL)
 for i in 3:
  var tip=y0+y+(i+1)*h*.244
  var w=.44/(i+1)
  tube(Vector3(x-w,tip,.251),Vector3(x+w,tip,.251),.011,METAL)

func slab(a,b,c,e,n,open_left,open_right,style=-1):
 var down=Vector3.DOWN*.144
 var layer=m.layer(1)
 layer.quad(a,b,c,e,Vector3.UP,GREY)
 layer.quad(a+down,b+down,c+down,e+down,Vector3.DOWN,LIGHT)
 layer.quad(e,c,c+down,e+down,n,GREY)
 rail(e,c,n,style)
 var u=a.direction_to(b)
 if not open_left:
  layer.quad(a,e,e+down,a+down,-u,GREY)
  rail(a+n*.153,e,-u,style)
 if not open_right:
  layer.quad(c,b,b+down,c+down,u,GREY)
  rail(c,b+n*.153,u,style)

func rail(a,b,n,style):
 var u=a.direction_to(b)
 var length=a.distance_to(b)
 var count=ceili(length/.145)
 var up=Vector3.UP
 for h in [.087,.201,.821,.941]:
  m.tube(a+up*h,b+up*h,.023 if h>.92 else .014,METAL,1,6)
 for i in count+1:
  var p=a.lerp(b,i/float(count))
  m.tube(p,p+up*.948,.019 if i%5==0 else .012,METAL,1,6)
  if i%4==2 and i<count-1:
   for s in BOTH:
    m.ring(p+u*.077*s+up*.546,n,.086,.011,METAL,1,9)
 if style in [1,3]:
  for i in 4:
   m.tube(a+up*(.288+i*.138),b+up*(.288+i*.138),.019,ZINC,1,6)
 if style==2:
  for i in count:
   var p=a.lerp(b,(i+.5)/count)
   var crown=.947+.141*sin(i*1.621)
   m.tube(p+up*.17,p+up*crown,.037,Color("3a4223"),1,5)
   for j in 9:
    var turn=i*1.78+j*2.235
    var leaf=p+up*(.225+(crown-.25)*j/8.)+n*.073*sin(turn)
    var end=leaf+up*(.103+.061*cos(turn))+u*.095*cos(turn)+n*.116*sin(turn)
    m.tube(leaf,end,.067+.033*cos(turn),Color("404823").lightened((i+j)%5*.024),1,5)
