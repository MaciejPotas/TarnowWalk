extends "res://v660/walowa.gd"

# Urszulańska 27, east elevation. Gabriel Morvay memorial photograph, 2020.
# Recesses near the far corner and the unseen rear are not extrapolated.
var railing
var cornice4
var lintels
var rust
var cut
var finish
var wall4
var sash4
var panes4=0
var balconies4=0

func renew(city,datum):
 d=city
 set_front(Vector2(-125.57,354.92),Vector2(-124.55,340.02))
 f.origin.y=datum
 railing=d.material("423d39",.501,.33)
 cornice4=d.material("c2baaa",.895)
 lintels=d.material("b2a898",.881)
 rust=d.material("796b5e",.941)
 cut=d.material("544c45",.927)
 finish=d.material("cbbfa9",.91)
 wall4=d.material("aca194",.94)
 sash4=d.material("e6e2d7",.801)
 var h=width*.5
 solid(h,2.528,.096,width,6.311,.116,rust)
 solid(h,9.734,.097,width,8.205,.112,wall4)
 solid(h,16.046,.099,width,4.52,.111,finish)
 for j in 10:solid(h,.579+j*.537,.157,width,.032,.048,cut)
 for y in [5.733,13.886,18.127]:
  solid(h,y,.184,width,.186,.266,cornice4)
  solid(h,y+.136,.246,width,.116,.372,lintels)
  solid(h,y+.237,.218,width,.054,.303,cut)
 for x in [.381,3.737,6.732,10.031,14.499]:
  solid(x,9.821,.173,.534,7.919,.108,lintels)
  for i in 6:solid(x+(i-2.5)*.084,9.821,.239,.038,7.754,.045,wall4)
  solid(x,13.665,.246,.705,.204,.223,cornice4)
 for j in 4:
  var x=[2.033,5.283,8.268,12.514][j]
  var site=f*Vector3(x,0.,.511)
  var grade=preload("res://v660/promenade.gd").floor_sample(d,site)-datum
  if j==1:
   door27(x,grade)
  else:
   light27(x,1.654,4.852,1.872 if j==0 else 1.63,false)
   if j!=3:
    solid(x,.717,.196,1.735,1.244,.263,cut)
    solid(x,.732,.337,1.541,1.112,.062,railing)
    for k in 7:solid(x+(k-3)*.204,.732,.388,.032,1.142,.044,rust)
    for k in 4:solid(x,.292+k*.283,.395,1.528,.043,.039,rust)
  for k in 3:
   var y=[5.994,10.111,14.193][k]
   light27(x,y+(.054 if j==1 else .813),y+3.443,1.564 if j!=1 else 1.438,j==1)
   if j==1:balcony27(x,y,k)
 solid(.187,9.074,.304,.121,18.375,.146,railing)
 for i in 9:solid(.187,1.+2.*i,.309,.176,.071,.202,cut)
 print("TW660 Urszulanska ",JSON.stringify([panes4,balconies4,width,datum]))

func light27(x,bottom,top,w,exit_door):
 var mid=(bottom+top)*.5
 var height=top-bottom
 var rim=railing if exit_door and bottom<13.9 else sash4
 solid(x,mid,.202,w+.239,height+.252,.141,lintels)
 solid(x,mid,.298,w+.081,height+.082,.107,cut)
 solid(x,mid,.354,w,height,.047,rim)
 solid(x,mid,.389,w-.156,height-.167,.048,d.panes[int(x<3. and bottom>10. or x>11. and bottom<8.)])
 solid(x,top-.736,.435,w,.075,.066,rim)
 if bottom>5.:
  for i in [-1,1]:
   solid(x+i*w*.151,mid-.324,.437,.061,height-.69,.071,rim)
  solid(x,top-.354,.437,.063,.732,.071,rim)
 solid(x,bottom-.083,.383,w+.287,.112,.357,railing)
 if bottom>6. and not exit_door:
  solid(x,bottom-.425,.211,w+.103,.451,.125,cornice4)
 panes4+=1

func balcony27(x,y,level):
 solid(x,y,.722,2.165,.167,1.441,cut)
 solid(x,y+.073,.723,2.219,.047,1.451,lintels)
 for i in 15:
  solid(x+(i-7)*.146,y+.618,1.404,.031,1.063,.037,railing)
 for run in [y+.171,y+.778,y+1.123]:
  solid(x,run,1.409,2.122,.046,.057,railing)
  for side in [-1.,1.]:solid(x+side*1.019,run,.861,.048,.048,1.083,railing)
 for side in [-1.,1.]:
  for i in 7:solid(x+side*1.019,y+.619,.412+i*.146,.035,1.051,.032,railing)
  d.box(f*Vector3(x+side*.866,y-.317,.719),Vector3(.059,.069,1.237),railing,yaw,Color.WHITE,-.495)
 if level==0:solid(x,y+1.018,1.427,2.132,.155,.066,d.material("29544b",.819))
 balconies4+=1

func door27(x,grade):
 var wood4=d.material("412a21",.581)
 var top=3.665
 solid(x,(top+grade)*.5,.201,1.569,top-grade,.263,cut)
 solid(x,(top+grade)*.5,.344,1.376,top-grade,.069,wood4)
 solid(x,3.136,.393,1.262,.86,.036,d.panes[0])
 for s in [-1.,1.]:
  solid(x+s*.314,(2.634+grade)*.5,.392,.489,2.44-grade,.041,railing)
  solid(x+s*.314,3.136,.433,.049,.89,.036,wood4)
 solid(x+.185,grade+1.083,.478,.048,.53,.108,lintels)
 solid(x,grade+.034,.489,1.645,.089,.784,cut)
 solid(x+1.067,3.395,.248,.433,.437,.109,railing)
 lettering(x+1.067,3.396,.317,"27",.179,"f2eddb")
 solid(x-1.228,2.866,.229,.613,.637,.133,railing)
 solid(x-1.228,3.497,.225,.745,.385,.121,cut)
