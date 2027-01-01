extends "res://v660/north.gd"

const A7=Vector3(309.255,0.,-137.348)
const B7=Vector3(313.925,0.,-138.538)
const C7=Vector3(317.465,0.,-125.718)
const D7=Vector3(312.815,0.,-124.498)
const CREAM=Color("f2e4c4")
const STRAW=Color("eac86d")
const TRIM=Color("d4b989")
const SASH=Color("f9f7ec")
const TEAK=Color("473b2d")

static func walk7(space):
 var routes=[]
 for edge in [[B7,A7,65],[C7,B7,164],[D7,C7,81]]:
  var along=edge[0].direction_to(edge[1])
  var street=along.cross(Vector3.UP)
  for offset in [.87,1.14,1.48]:
   routes.append([edge[0]+street*offset,edge[1]+street*offset,edge[2]])
 var axis=B7.direction_to(A7)
 var out=axis.cross(Vector3.UP)
 for x in [.957,1.257,1.557]:
  var door=B7+axis*x
  routes.append([door+out*1.95,door+out*.52,22])
 return preload("res://v660/wekslarska13.gd").check_tracks(space,routes,"TW_DD17_FOOT ")

func face(a,b):
 var v=b-a
 L=v.length()
 f=Transform3D(Basis(Vector3.UP,atan2(-v.z,v.x)),a)

func shell7(top,front=false):
 if front:
  # Build the masonry around the two openings, leaving the collision on the survey line.
  var last=0.
  for opening in [[.6555,1.8585,6.092,8.75],[2.969,4.159,6.5995,8.7385]]:
   var l=opening[0]
   var r=opening[1]
   box((last+l)*.5,7.35,.054,l-last,4.14,.241,STRAW)
   box((l+r)*.5,(5.28+opening[2])*.5,.054,r-l,opening[2]-5.28,.241,STRAW)
   box((l+r)*.5,(9.42+opening[3])*.5,.054,r-l,9.42-opening[3],.241,STRAW)
   last=r
  box((last+L)*.5,7.35,.054,L-last,4.14,.241,STRAW)
  for u in [.382,2.573,4.317]:
   dot(u,6.396,.178,.068,TEAK,.016)
   dot(u,6.396,.19,.05,IRON,.013)
 else:box(L*.5,7.35,.04,L,4.14,.082,STRAW)
 box(L*.5,(9.41+top)*.5,.04,L,top-9.41,.082,CREAM)
 for y in [9.42,12.746,15.92]:
  box(L*.5,y-.027,.121,L+.18,.176,.143,TRIM)
  box(L*.5,y+.055,.148,L+.252,.077,.198,CREAM)
  box(L*.5,y+.101,.161,L+.28,.031,.214,SLATE)
 box(L*.5,top-.182,.127,L+.2,.225,.161,TRIM)
 box(L*.5,top-.06,.16,L+.266,.086,.211,CREAM)
 box(L*.5,top-.012,.166,L+.288,.043,.228,IRON)

func window7(x,y,w,h,story,index,side,door=false):
 var p=pt(x,y,0.)
 if d.measuring:d.survey_bays.append(["DD17",side,story,index,door,p.x,p.z,y,w,h])
 if door:
  d.entrance_points["DD17"]=[[p,f.basis.z,f.basis.x,h]]
  if d.measuring:d.survey_doors.append(["DD17",p,f.basis.z,f.basis.x,h,w,side,index])
 var sill=y-h*.5
 var saved=f
 # Keep glazing outside the measured street wall present in the complete scene.
 if not story:f.origin=pt(0.,0.,-.078)
 var color=SASH if story else Color("30261d")
 box(x,y,.084,w+.112,h+.108,.023,TRIM if story else Color("ad8545"))
 box(x,y,.103,w,h,.025,DARK)
 box(x,y,.119,w-.08,h-.08,.018,Color("26302e") if not story else [Color("495867"),Color("334351"),Color("596372")][(index+story)%3])
 for s in S:
  box(x+s*(w*.5-.034),y,.149,.068,h,.061,color)
  box(x,y+s*(h*.5-.034),.149,w,.068,.061,color)
 if story in [1,2]:
  box(x,y,.15,.068,h,.062,color)
  box(x,y+h*.212,.151,w,.081,.066,color)
  for s in S:
   box(x+s*(w*.5+.068),y,.118,.123,h+.19,.077,TRIM)
   box(x+s*(w*.5+.119),y,.151,.031,h+.19,.065,CREAM)
  var crown=y+h*.5+.124
  box(x,crown,.136,w+.346,.178,.117,TRIM)
  box(x,crown+.067,.175,w+.435,.057,.168,CREAM)
  box(x,crown+.123,.204,w+.49,.055,.186,TRIM)
  box(x,crown+.158,.213,w+.5,.019,.191,SLATE)
 elif door:
  box(x,y+.777,.15,w,.094,.069,TEAK)
  box(x,y-.209,.143,.056,h-.521,.052,TEAK)
  box(x,sill+.197,.165,w,.358,.065,TEAK)
  box(x+.394,sill+1.056,.191,.079,.263,.052,GILD)
  box(x+.343,sill+1.107,.231,.145,.033,.052,GILD)
  box(x,sill-.034,.296,w+.09,.081,.382,ROCK)
 elif not story:
  for i in 12:
   box(x+(i-5.5)*.084,y,.135,.082,h-.154,.009,Color("474d40").darkened((i%3)*.06))
 if not door:
  box(x,sill-.044,.149,w+.185,.092,.225,TRIM)
  box(x,sill+.005,.182,w+.193,.027,.215,SLATE)

 f=saved
 if not story and not door:box(x,sill-.031,.133,w+.098,.073,.254,SLATE)

func seven(district):
 d=district
 m.group="Zydowska_7_DD17"
 grades[m.group]=5.84
 face(B7,A7)
 shell7(18.054,true)
 window7(1.257,7.421,1.203,2.658,0,0,1,true)
 window7(3.564,7.669,1.19,2.139,0,1,1)
 for i in 2:
  var x=[1.257,3.564][i]
  window7(x,11.148,1.182,1.991,1,i,1)
  window7(x,14.315,1.167,1.906,2,i,1)
  window7(x,16.775,.675,.559,3,i,1)
 box(2.343,7.653,.199,.103,.213,.046,IRON)
 dot(2.343,7.69,.232,.029,GILD)
 beam(Vector3(L-.128,6.17,.264),Vector3(L-.128,18.028,.264),.071,IRON)
 for y in [6.646,9.207,12.333,15.543,17.777]:
  box(L-.128,y,.164,.085,.073,.178,IRON)
  beam(Vector3(L-.128,y,.264),Vector3(L-.128,y+.048,.264),.086,ASH)
 face(C7,B7)
 shell7(16.294)
 box(L-1.384,6.779,.121,1.295,.787,.106,IRON)
 box(L-1.384,6.779,.184,1.222,.722,.027,Color("302e28"))
 dot(L-1.031,6.783,.22,.022,ASH)
 var plate=L-1.287
 box(plate,8.886,.127,1.293,.384,.093,TEAK)
 box(plate,8.886,.179,1.226,.331,.016,Color("343336"))
 var text=TextMesh.new()
 text.font=ThemeDB.fallback_font
 text.font_size=96
 text.pixel_size=.218/96.
 text.text="STARA"
 text.depth=.014
 var label=MeshInstance3D.new()
 label.mesh=text
 label.material_override=d.material("eee9d9",.81)
 label.transform=Transform3D(f.basis,pt(plate,8.886,.203))
 label.visibility_range_end=46.
 d.add_child(label)
 var split=7.11619
 beam(Vector3(split-.193,5.951,.273),Vector3(split-.193,16.337,.273),.075,IRON)
 for h in [6.417,9.784,12.551,15.731]:
  box(split-.193,h,.176,.085,.064,.186,IRON)
  beam(Vector3(split-.193,h,.273),Vector3(split-.193,h+.052,.273),.091,ASH)
 m.layer(1).quad(pt(0.,16.23,.084),pt(split,16.23,.084),pt(split,16.365,.084),pt(0.,16.295,.084),f.basis.z,CREAM)
 m.layer(1).quad(pt(split,16.23,.084),pt(L,16.23,.084),pt(L,18.044,.084),pt(split,18.064,.084),f.basis.z,CREAM)
 box((L+split)*.5,17.88,.159,L-split,.214,.203,TRIM)
 box((L+split)*.5,18.007,.171,L-split,.057,.226,IRON)
 # Vertical step between the two surveyed roof planes.
 var p=Vector3(310.81,19.144,-131.75)
 var b=Vector3(315.58,18.064,-132.58)
 var c=Vector3(315.58,16.364,-132.58)
 m.layer(1).quad(p,b,b.lerp(c,.5),c,(c-p).cross(b-p).normalized(),CREAM)
 m.layer(1).quad(c,b,pt(split,18.064,.084),pt(split,16.364,.084),-f.basis.x,CREAM)
 beam(Vector3(split,18.064,.084),Vector3(L,18.044,.084),.044,SLATE)
 face(D7,C7)
 shell7(16.294)
 m.layer(1).quad(pt(0.,16.24,.084),pt(L,16.24,.084),pt(L,16.295,.084),pt(0.,19.114,.084),f.basis.z,CREAM)
 beam(Vector3(0.,19.114,.084),Vector3(L,16.295,.084),.051,SLATE)
 face(A7,D7)
 for span in [[0.,18.075,5.003,19.105],[5.003,19.105,5.815,19.144],[5.815,19.144,L,19.114]]:
  m.layer(1).quad(pt(span[0],16.24,.017),pt(span[2],16.24,.017),pt(span[2],span[3],.017),pt(span[0],span[1],.017),f.basis.z,CREAM)
 install_fronts()
