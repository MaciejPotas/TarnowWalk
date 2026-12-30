extends "res://v660/kazimierza.gd"

# Former Bernardine church. The long wall follows Bernardyńska, while
# the five-bay end with the pediment faces the small square to the west.
# Working heights and the split into two lots are estimates.
const LINEN=Color("f3ebd8")
const LIMESTONE=Color("d4c7ad")
const FIR=Color("52453e")
const BAKED=Color("8c5443")
const STAIN=Color("775144")
const SLIP=Color("b38670")
var cornice_y=0.

func former_church_build(district,row,ring):
 d=district
 address=24
 rng.seed=2460
 var east=row[0]=="twB24a"
 m.group="Bernardynska_24a_Apse" if east else "Bernardynska_24_West"
 grades[m.group]=row[2]
 cornice_y=row[2]+row[3]
 hipped_roof(row,ring,east)
 if east:
  for i in [1,2,3,4,5]:
   plane(ring[i-1],ring[i])
   masonry(i in [2,3,4],i)
 else:
  plane(ring[3],ring[0])
  western()
  plane(ring[0],ring[1])
  flank(true)
  plane(ring[2],ring[3])
  flank(false)
  plane(ring[1],ring[2])
  box(1.217,cornice_y-6.824,.092,2.434,14.012,.133,BAKED)
  for j in 35:box(1.22,cornice_y-.258-j*.38,.166,2.408,.024,.027,STAIN)
  step_band(L*.5,cornice_y-.147,.201,L,LIMESTONE)
 install_fronts()
 print("TW660 monastery ",row[0]," ",JSON.stringify([ring.size(),cornice_y,row[4]-row[3],level(.5*L)]))

func hipped_roof(row,ring,east):
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 var start=(ring[0]+ring[-1])*.5
 var tip=(ring[1]+ring[-2])*.5
 var axis=(tip-start).normalized()
 var eave=cornice_y-.032
 var crown=eave+row[4]-row[3]
 var west=start+axis*(.005 if east else 5.877)
 var end=tip-axis*(.296 if east else 3.416)
 var ridge=[Vector3(west.x,crown,west.y),Vector3(end.x,crown,end.y)]
 var nodes=[0,1,1,1,1,0] if east else [0,1,1,0]
 for i in ring.size():
  var a=Vector3(ring[i-1].x,eave,ring[i-1].y)
  var b=Vector3(ring[i].x,eave,ring[i].y)
  var t=ridge[nodes[i]]
  var r=ridge[nodes[i-1]]
  for v in [a,b,t]:st.add_vertex(v)
  if r!=t:
   for v in [a,t,r]:st.add_vertex(v)
 st.generate_normals()
 var item=MeshInstance3D.new()
 item.name="Ridge"
 item.mesh=st.commit()
 item.mesh.surface_set_material(0,d.roof_material("994933" if east else "76453b"))
 d.get_node("Lot_"+row[0]).add_child(item)
 if east:
  for frac in [.137,.794]:
   var u=start.lerp(tip,frac)
   d.box(Vector3(u.x,crown+.389,u.y),Vector3(.621,1.418,.691),d.material("865141",.81),-axis.angle())
   d.box(Vector3(u.x,crown+1.141,u.y),Vector3(.818,.129,.842),d.material("74635e",.82),-axis.angle())

func casement(x,y,w,h,grated=false):
 plain_sash(x,y,w,h,LINEN,.288)
 box(x,y-h*.046,.412,w,.048,.044,LINEN)
 if grated:
  grill(x,y-h*.5,.515,w,h)
  for s in S:box(x,y+s*h*.255,.538,w+.109,.047,.049,IRON,2)

func pilaster(x):
 box(x,cornice_y-4.632,.187,.546,7.372,.187,LINEN)
 box(x,cornice_y-8.239,.226,.704,.296,.294,LIMESTONE)
 step_band(x,cornice_y-1.063,.324,.782,LINEN)
 for s in S:
  arc(x+s*.241,cornice_y-1.414,.366,.138,.139,.04,LIMESTONE,0.,TAU)
  for j in 3:box(x+s*(.063+.055*j),cornice_y-1.715,.339,.062,.589-j*.103,.093,LINEN,1,s*(.22+.151*j))

func west_trim():
 step_band(.5*L,cornice_y-.291,.382,L,LINEN)
 step_band(.5*L,cornice_y-.822,.247,L,LIMESTONE)
 box(.5*L,cornice_y-8.457,.271,L,.189,.245,LINEN)
 box(.5*L,cornice_y-11.839,.261,L,.113,.212,FIR)

func western():
 var y=cornice_y
 west_trim()
 for j in 5:
  var x=L*(.158+.171*j)
  casement(x,y-10.732,1.022,1.793,true)
  casement(x,y-6.337,1.261,2.121)
  step_band(x,y-5.007,.313,1.886,LIMESTONE)
  casement(x,y-2.946,1.164,1.591)
 for u in [.038,.253,.746,.962]:pilaster(u*L)
 for u in [.223,.778]:downpipe(u*L,y-.161)
 box(.5*L,y-9.029,.318,6.707,.659,.196,Color("28252a"))
 plaque(.5*L,y-9.023,.438,"MIEJSKI ZARZĄD CMENTARZY",.295,LINEN)
 box(.915*L,y-10.054,.211,.545,.713,.129,FIR)
 for j in 6:box(.914*L,y-9.889-j*.057,.291,.36-j*.024,.021,.022,LIMESTONE)
 var w=L*.268
 for j in 54:
  var u=(j+.5)/27.-1.
  var rise=1.417*(1.-absf(u))
  box(.5*L+w*u,y-.334+rise*.5,.117,w/27.+.015,rise+.276,.613,LIMESTONE)
 for s in S:
  for k in 3:
   box(.5*L+s*w*.5,y+.632-k*.195,.469,w*1.062,.137,.472-k*.084,LINEN if k!=1 else FIR,1,-s*atan2(1.417,w))

func flank(south):
 var y=cornice_y
 west_trim()
 for j in 8:
  var x=L*(j+.5)/8.
  casement(x,y-6.337,1.254,2.101)
  step_band(x,y-5.012,.287,1.913,LIMESTONE)
  casement(x,y-2.946,1.164,1.591)
  if south and j==4:
   portal(x,1.864,y-9.721,.249,2,FIR,false,.288,true)
   box(x,y-9.204,.34,2.523,.115,1.159,STAIN,2)
  else:casement(x,y-10.732,1.032,1.771,true)
 for u in [.016,.251,.749,.984]:pilaster(u*L)
 downpipe(.109*L,y-.148)
 downpipe(.913*L,y-.148)

# Two arcs meet at the apex. A shallow recess in limewash sits behind
# the white tracery on the chamfered facets of the chancel.
func lancet(x,spring,w,height,glazed):
 var shade=Color("4a5357") if glazed else LIMESTONE
 var half=w*.5
 box(x,spring-.5*height,.203,w,height,.146,shade)
 for i in 32:
  var offset=(i-15.5)/16.
  var rise=half*1.52*sqrt(maxf(0.,1.-pow(.53+absf(offset)*.47,2.)))
  box(x+offset*half,spring+.5*rise,.207,w/32.+.005,rise+.016,.149,shade)
 for s in S:
  var prev=Vector3(x+s*half,spring,.302)
  for j in range(1,17):
   var u=1.-float(j)/16.
   var rise=half*1.52*sqrt(maxf(0.,1.-pow(.53+u*.47,2.)))
   var next=Vector3(x+s*half*u,spring+rise,.302)
   beam(prev,next,.059,LINEN if glazed else STAIN)
   prev=next
  box(x+s*half,spring-.5*height,.283,.116,height,.127,LINEN if glazed else STAIN)
 if glazed:
  box(x,spring-.48*height,.314,w,.07,.071,LINEN)
  box(x,spring+.094,.313,.068,height+.972,.068,LINEN)
  for s in S:box(x+s*half*.52,spring-.087,.313,.056,height+.598,.063,LINEN)

func masonry(facet,index):
 var y=cornice_y
 var low=level(.5*L)-1.191
 var height=y-low
 box(.5*L,y-height*.5,.084,L,height,.103,BAKED)
 # Vary individual courses and keep the relief on the brick side only.
 for j in int(height/.157):
  var yy=y-(j+.5)*.157
  box(.5*L,yy,.149,L,.011,.021,SLIP)
  for k in int(L/.408):
   var xx=(k+.31+.452*(j%2))*.408
   box(xx,yy+.078,.161,.014,.143,.024,STAIN)
   if rng.randf()<.176:box(xx+.2,yy+.078,.162,.384,.131,.035,BAKED.lightened(.114) if k%2 else STAIN)
 step_band(.5*L,y-.171,.226,L,STAIN)
 step_band(.5*L,y-.483,.203,L,SLIP)
 box(.5*L,y-8.177,.194,L,.104,.154,STAIN)
 if facet:
  var x=.5*L
  lancet(x,y-3.114,2.34,4.876,false)
  casement(x,y-5.762,1.287,1.77)
  lancet(x,y-3.185,1.476,.72,true)
  casement(x,y-9.642,1.236,2.159,true)
 else:
  var close=1.156 if index==5 else L-1.156
  lancet(close,y-3.011,1.724,4.846,false)
  for j in 4:
   var x=L*(.122+j*.211) if index==1 else L*(.245+j*.211)
   casement(x,y-2.51,1.171,1.542)
   casement(x,y-5.617,1.166,1.895)
   casement(x,y-9.542,1.111,2.061,true)
 if index in [2,3,4,5]:
  var h=y-low-7.427
  box(.091,low+.5*h,.344,.892,h,.942,STAIN)
  d.barrier(pt(.091,low+.5*h,.344),Vector3(.892,h,.942)).basis=f.basis
  for i in 7:box(.091,low+h+.119*i,.819-i*.104,.96,.197,.191,TERRA)
  box(.094,y-3.621,.19,.56,6.275,.194,BAKED)
