extends RefCounted

# Bema 9/11. Measured planes 0F7E + west neighbour 0F78. Reference
# https://zseg.tarnow.pl/wp-content/uploads/2024/05/szk01.jpg
var d
var axis
var face
var angle
var origin
var chalk
var sand
var white
var grey
var blue
var brick
var flag
func edge(a,b):
 origin=a
 axis=(b-a).normalized()
 face=Vector3(-axis.z,0.,axis.x)
 angle=atan2(-axis.z,axis.x)
 return a.distance_to(b)
func pt(x,y,z):
 return origin+axis*x+Vector3.UP*y+face*z
func bar(x,y,z,w,h,depth,m,tilt=0.):
 d.box(pt(x,y,z),Vector3(w,h,depth),m,angle,Color.WHITE,0.,tilt)
func sign_text(txt,x,y,z,size):
 var label=Label3D.new()
 label.text=txt
 label.position=pt(x,y,z)
 label.rotation.y=angle
 label.font_size=64
 label.pixel_size=size
 label.outline_size=3
 label.modulate=Color("f1e8cd")
 label.visibility_range_end=46.
 d.add_child(label)
func window(x,y,w,h,bright,grille=false):
 bar(x,y,.083,w+.22,h+.22,.118,grey)
 bar(x,y,.146,w+.052,h+.05,.074,white)
 bar(x,y,.191,w-.071,h-.066,.027,d.panes[int(bright)])
 bar(x,y,.222,.082,h,.063,white)
 bar(x,y,.221,w,.089,.056,white)
 for s in [-1,1]:
  bar(x,y+h*.243*s,.218,w,.026,.032,white)
 bar(x,y-h*.5-.059,.175,w+.26,.093,.259,white)
 if grille:
  for i in 12:
   var shift=(i-5.5)*w/12.
   bar(x+shift,y,.284,.017,h+.03,.02,d.metal)
   for j in 6:
    bar(x+shift,y+(j-2.5)*h/6.,.279,.016,h*.176,.012,d.metal,.32 if (j+i)%2==0 else -.32)
func build(parent):
 d=parent
 chalk=d.material("e3dfce",.87)
 white=d.material("f1eee7",.73)
 sand=d.material("cabbab",.85)
 grey=d.material("827d73",.79)
 blue=d.material("28325a",.66)
 brick=d.material("983d34",.7)
 flag=d.material("af2233",.65)
 var length=edge(Vector3(.21,-6.531,193.32),Vector3(25.51,-6.531,179.69))
 bar(length*.5,7.63,.023,length,16.17,.085,chalk)
 bar(length*.5,1.66,.08,length,4.32,.095,sand)
 for h in [.26,3.8,4.089,7.865,11.741,15.684]:
  bar(length*.5,h,.136,length+.08,.103,.188,white if h>4.1 else grey)
 for i in 7:
  var x=1.48+2.812*i
  for f in 4:
   if f==0 and i<2:continue
   window(x,2.067+3.878*f,1.675,2.326,(i+f*2)%6==2,f==0)
 for j in 3:
  var x=21.14+j*3.
  bar(x,9.808,.087,1.81,11.27,.086,white)
  for f in 3:
   window(x,2.067+4.055*f,1.665,2.347 if f<2 else 4.92,j==0 and f==1,f==0)
  bar(x,14.971,.184,1.69,.67,.074,d.glass)
  bar(x,14.971,.227,.072,.69,.067,white)
 bar(19.51,7.927,.283,.127,15.72,.121,grey)
 for i in 9:bar(19.51,.522+i*1.72,.284,.162,.076,.159,d.metal)
 # Wind lobby, slim metal fascia and office plaque.
 bar(2.94,3.42,1.68,6.45,.161,3.24,grey)
 bar(2.94,3.527,1.68,6.52,.092,3.27,white)
 for x in [.12,2.99,5.94]:
  bar(x,1.645,3.12,.315,3.45,.351,sand)
  d.barrier(pt(x,1.525,3.12),Vector3(.32,3.25,.36)).rotation.y=angle
 for x in [1.57,4.445]:
  bar(x,1.528,.215,2.436,3.259,.16,d.metal)
  for side in [-1,1]:
   bar(x+.596*side,1.715,.302,1.061,2.344,.042,d.panes[int(x<2.)])
   bar(x+.105*side,1.128,.391,.049,.491,.126,white)
  bar(x,3.259,1.847,1.243,.053,.172,d.lit)
 bar(10.96,3.958,.254,6.63,.801,.139,blue)
 sign_text("ZESPÓŁ SZKÓŁ EKONOMICZNO-GASTRONOMICZNYCH",10.96,4.064,.335,.00391)
 sign_text("im. Józefa Piłsudskiego w Tarnowie",10.96,3.803,.335,.00334)
 bar(.12,2.34,3.34,.465,.642,.081,brick)
 sign_text("9/11",.12,2.37,3.41,.0031)
 for side in [0,1]:
  bar(3.63,3.56-side*.256,3.454,1.034,.254,.042,white if side==0 else flag)
 bar(3.094,3.325,3.458,.038,1.09,.041,d.metal)
 length=edge(Vector3(-5.6,-6.58,199.94),Vector3(1.64,-6.58,196.08))
 bar(length*.5,7.08,.04,length,15.03,.099,chalk)
 bar(length*.5,14.698,.195,length+.27,.263,.47,white)
 window(5.382,8.739,1.292,9.869,false)
 bar(3.732,1.286,.1,3.389,3.311,.116,sand)
 # East service entrance coincides with OSM node 9512080355.
 length=edge(Vector3(22.75,-6.524,170.01),Vector3(13.18,-6.524,174.88))
 bar(length*.5,7.604,.026,length,16.164,.061,chalk)
 for j in 3:
  for f in 4:
   if f==0 and j==2:continue
   window(1.735+3.128*j,2.054+3.859*f,1.753,2.124,(j+2*f)%5==0)
 bar(7.26,1.218,.059,2.667,2.532,.083,grey)
 bar(7.26,1.216,.111,2.379,2.447,.05,d.metal)
 for s in [-1,1]:
  bar(7.26+s*.558,1.734,.157,1.044,1.159,.062,d.glass)
 bar(7.26,3.101,.62,3.03,.121,1.36,grey)
 bar(7.26,3.028,.77,.843,.059,.131,d.lit)
 # Seven arched bays on the older western school wing.
 length=edge(Vector3(-28.6,-6.628,211.1),Vector3(-5.6,-6.628,199.94))
 bar(length*.5,6.964,.025,length,15.085,.096,sand)
 for h in [.45,4.36,9.47,13.63,14.468]:
  bar(length*.5,h,.137,length,.225,.264,chalk)
 for j in 7:
  var x=(j+.5)*length/7.
  window(x,2.13,1.721,2.664,j==2,true)
  window(x,6.565,1.548,2.913,j%3==0)
  window(x,11.63,1.667,2.688,j%4==0)
  for k in 13:
   var t=(k+.5)*PI/13.
   bar(x+.858*cos(t),8.04+.858*sin(t),.223,.238,.161,.19,chalk,t+PI*.5)
   bar(x+.739*cos(t),8.04+.367*sin(t),.144,.179,.74*sin(t)+.027,.058,d.glass)
  # Stepped hood, keystone and profiled surrounds on the older school.
  for side in [-1,1]:
   bar(x+side*.923,6.574,.167,.137,2.936,.174,chalk)
   bar(x+side*.927,7.991,.221,.249,.133,.251,white)
   bar(x+side*.981,2.123,.171,.172,2.765,.189,chalk)
   bar(x+side*.979,3.456,.254,.242,.139,.256,white)
   bar(x+side*.919,11.629,.139,.12,2.957,.164,chalk)
   bar(x+side*.478,3.693,.22,1.076,.164,.292,chalk,-.284*side)
   bar(x+side*.46,9.006,.222,.987,.103,.188,chalk,-.345*side)
  bar(x,8.938,.239,.259,.412,.234,white)
  bar(x,9.135,.268,.359,.099,.272,chalk)
  bar(x,8.937,.367,.127,.164,.052,grey,PI*.25)
  bar(x,3.714,.273,.241,.426,.184,white)
  bar(x,3.94,.317,.342,.086,.221,chalk)
  for s in [-1,1]:
   bar(x,4.36+s*.205,.203,length/7.,.071,.256,white)
  bar(x,10.157,.217,2.252,.119,.426,white)
  bar(x,13.21,.167,2.123,.102,.248,chalk)
  bar(x,14.023,.116,.712,.397,.138,chalk)
  bar(x,14.018,.199,.516,.29,.047,grey)
  for k in 4:bar(x,13.919+k*.067,.227,.488,.029,.045,d.metal)
 var drain=length*5./7.
 bar(drain,7.02,.377,.134,14.367,.148,grey)
 bar(drain+.013,7.02,.456,.039,14.367,.022,d.metal)
 for i in 8:bar(drain,.52+1.909*i,.387,.18,.076,.204,d.metal)
 bar(drain+.123,14.31,.378,.14,.504,.138,grey,-.621)
 bar(length*.5,14.611,.188,length+.18,.093,.438,grey)
