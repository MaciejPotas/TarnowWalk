extends "res://v660/schody.gd"

# Only finish the exposed folded edge beside footway 926328141.
# No inferred entrances or glazing. Both ends of every flashing follow
# the exported survey wall, including the 59 cm pitch change at vertex 5.
func finish_return(district,row,faces):
 d=district
 m.group="Sikorskiego_Return_E86D"
 grades[m.group]=row[2]
 var wall={}
 for face in faces:
  if face[0]!="Wall":continue
  for v in face[1]:
   var key=Vector2(v[0],v[1])
   wall[key]=maxf(wall.get(key,-INF),row[2]+v[2])
 var r=row[1]
 for i in range(3,13):
  var a=Vector2(r[i][0],r[i][1])
  var b=Vector2(r[i-1][0],r[i-1][1])
  plane(a,b)
  var y=(wall[a]+wall[b])*.5
  var rise=wall[b]-wall[a]
  var slope=atan2(rise,L)
  var w=Vector2(L,rise).length()
  box(.5*L,y-.094,.041,w+.024,.188,.104,Color("d4cbbd"),1,slope)
  box(.5*L,y-.034,.058,w+.037,.052,.151,Color("655f57"),2,slope)
  box(.5*L,y-.203,.039,w+.018,.025,.113,Color("968977"),1,slope)
  var ground=row[2]
  var h=wall[a]-.23-ground
  box(.036,ground+.5*h,.018,.064,h,.054,Color("c4b8aa"))
  box(.5*L,ground+.137,.038,L+.012,.629,.094,Color("998c80"))
  box(.5*L,ground+.456,.058,L+.021,.048,.118,Color("81786e"))
 install_fronts()
