extends RefCounted

# Local +Z points into the square. Coordinates are facade metres, measured
# from the same street corner as the corresponding visible elevation.
# Closed fronts: plinth face, then projecting openings [left, right, face].
# The original Market walls stay in place behind these shallow volumes.
const SHOPS = {
 6: [.105, [0.,.16,.33], [1.68,3.54,.253],[5.24,9.12,.26],[10.78,12.58,.27]],
 7: [.07, [.91,2.31,.27],[2.43,5.1,.33],[5.22,7.36,.27],[8.2,9.53,.27],[10.28,10.48,.33]],
 8: [.23, [1.67,3.64,.52],[8.8,10.79,.39],[11.92,13.55,.4],[13.74,14.9,.38],[15.27,16.71,.42]],
 9: [.138, [0.,.2,.31], [.63,2.2,.3],[2.95,4.52,.3],[5.94,8.06,.39],[9.54,11.1,.3],[11.81,13.38,.3]],
 10: [.138, [1.13,2.61,.3],[5.1,7.43,.39],[9.13,10.73,.3],[11.8,13.3,.3],[14.36,14.5,.31]],
 11: [.24, [.57,2.59,.48],[4.,5.73,.45]],
 12: [.21, [4.15,5.63,.52],[7.32,8.94,.52],[9.98,13.2,.51]],
 15: [.06, [0.,.17,.29],[11.27,11.41,.29], [1.36,3.98,.37],[4.43,6.8,.29],[7.88,10.52,.37]],
 16: [.136, [.4,2.4,.39],[2.81,4.82,.39],[5.22,7.22,.39],[8.9,10.6,.33]],
 17: [.18, [1.1,2.43,.44],[2.89,4.39,.53],[5.82,7.62,.52],[8.78,10.26,.53],[10.71,12.14,.44]],
 22: [.138, [.71,2.14,.4],[3.32,4.77,.27],[6.06,7.37,.32],[8.64,10.08,.27],[11.32,12.76,.4]],
 23: [.138, [.55,2.,.43],[2.79,7.2,.55]],
 24: [.339]
}

var body: StaticBody3D
var length: float

func build(district, _world):
 # Resolve the shared survey frames after the inherited scripts are loaded.
 for row in load("res://v660/west.gd").WEST + load("res://v660/south.gd").MORE:
  install(district, row, row[7])
 var east = load("res://v660/east.gd").EAST
 var north = load("res://v660/north.gd").FRONT
 for i in east.size(): install(district, east[i], 13+i)
 for i in north.size(): install(district, north[i], 18+i)

func install(district,row,number):
 # The open passage through Tertila has separate walls.
 if number == 4: return
 body = StaticBody3D.new()
 body.name = "MarketContact_%02d" % number
 body.transform = Transform3D(Basis(Vector3.UP,row[4]),Vector3(row[0],row[1],row[2]))
 length = row[3]
 district.add_child(body)
 match number:
  2:
   florian_front()
   florian_canopy(district.get_node("Rynek_02"))
  3: gallery_gates()
  5:
   solid(length-.18,length-.035,.195,.38,3.8) # corner downpipe
   solid(0.,length,-.036,.23,3.94)
   var center=length*.51
   solid(center-1.437,center+1.437,.211,.533,3.317)
   for s in [-1,1]:
    solid(center+s*4.479-.811,center+s*4.479+.811,.213,.526,3.04)
  13,14: eastern_arcade()
  18: corner_returns()
  19,20,21: northern_arcade(number)
  _:
   var profile = SHOPS[number]
   solid(0., length, -.04, profile[0])
   for j in range(1,profile.size()):
    var span = profile[j]
    solid(span[0],span[1],profile[0]-.03,span[2],2.96)
   if number == 23:
    for side in [-1,1]:
     var x = length*.649 + side*2.206
     solid(x-.31,x+.31,.37,1.061,1.62)
   if number == 24:
    for u in [.101,.258,.431,.621,.851]:
     var x = length*u
     var w = .77 if u == .621 else .97
     solid(x-w,x+w,.32,.67,3.11)

func solid(left, right, back, face, top=3.95, frame=Transform3D.IDENTITY, bottom=-.48):
 var shape = CollisionShape3D.new()
 var box = BoxShape3D.new()
 box.size = Vector3(right-left,top-bottom,face-back)
 shape.shape = box
 shape.transform = frame*Transform3D(Basis.IDENTITY,Vector3((left+right)*.5,(top+bottom)*.5,(back+face)*.5))
 body.add_child(shape)

func panel(x,y,w,h,face):
 solid(x-w*.5,x+w*.5,.28,face,y+h*.5,Transform3D.IDENTITY,y-h*.5)

func medallion(x,y,r,z,depth):
 var shape=CollisionShape3D.new()
 var disc=ConvexPolygonShape3D.new()
 var rim=PackedVector3Array()
 for i in 16:
  var a=TAU*i/16.
  for side in [-1,1]:rim.append(Vector3(r*cos(a),r*sin(a),side*depth*.5))
 disc.points=rim
 disc.margin=.001
 shape.shape=disc
 shape.position=Vector3(x,y,z)
 body.add_child(shape)

func florian_canopy(mesh):
 # Use the actual sloping canopy, valance and slender supports. The
 # illuminated bars are separate instances outside the facade mesh.
 var local=body.global_transform.affine_inverse()*mesh.global_transform
 var src=local*mesh.mesh.get_faces()
 var kept=PackedVector3Array()
 for i in range(0,src.size(),3):
  var overhead=true
  var projects=false
  for j in 3:
   var p=src[i+j]
   if p.x<=0. or p.x>=7. or p.y<=2.56 or p.y>=3.81 or p.z<=.01 or p.z>=2.52:
    overhead=false
    break
   if p.z>1.:projects=true
  if overhead and projects:
   for j in 3:kept.append(src[i+j])
 if kept.is_empty():
  push_error("Rynek2 missing canopy")
  return
 var shape=CollisionShape3D.new()
 var canopy=ConcavePolygonShape3D.new()
 canopy.backface_collision=true
 canopy.set_faces(kept)
 shape.shape=canopy
 body.add_child(shape)
 for i in 3:
  var x=length*(.122+.141*i)
  solid(x-.3255,x+.3255,1.1195,1.2265,2.7145,Transform3D.IDENTITY,2.6735)

# Dimensions from west.florian and east.display/door, in the same frame.
# Retain the walkable strip below the display cases and signs.
func florian_front():
 # The render's plaster band runs up to the underside of the first
 # cornice (centre 2.104 m, height 5.332 m). Avoid a 21.5 mm step
 # behind it where the generic 3.95 m shop collider used to end.
 solid(0.,length,-.04,.29,4.77)
 for i in 3:
  var x=length*(.122+.141*i)
  var y=.726+2.389*.5
  panel(x,y,1.57,2.565,.377)
  panel(x,y,1.391,2.35,.583)
  for s in [-1,1]:panel(x+s*1.442*.466,y,.074,2.389,.6385)
  panel(x,y+2.389*.298,1.442,.084,.6425)
  medallion(x,1.961,.524,.607,.042)
 var cx=length*.756
 panel(cx,1.5695,2.003,3.197,.367)
 panel(cx,1.5695,1.761,3.033,.4345)
 for s in [-1,1]:
  var center=cx+s*.245*1.761
  panel(center,.053+3.033*.483,1.761*.444,3.033*.934,.464)
  for j in 3:panel(center,.053+3.033*(.193+.298*j),1.761*.362,3.033*.246,.4965)
  panel(cx+s*.082,.053+3.033*.471,.054,.343,.597)
 panel(cx,2.116,1.243,1.499,.6395)
 medallion(cx,2.05,.414,.651,.038)

func gallery_gates():
 # The iron leaves span the two recesses behind the stone piers at 3.
 solid(0.,.9,-.35,.265)
 # Rynek 3. The limestone jambs and feet have separate profiles. The
 # original pier behind the right jamb is flush above its stone base.
 var a=length*.226+1.726+.161
 var b=length*.693-2.647-.161
 solid(a-.1775,a+.1775,-.35,.285,2.349)
 solid(a+.1775,b-.1775,-.35,.24,2.279)
 solid(b-.1775,b+.1775,-.35,.285,2.349)
 for center in [a,b]:
  solid(center-.2335,center+.2335,-.35,.3415,.5405)
 solid(4.977,5.592,-.58,0.,2.327)
 solid(5.188,5.708,-.113,.517,.74)
 solid(5.539,5.645,-.005,.101,2.327)
 solid(9.98,length,-.35,.265)
 for u in [.25,.72]:
  var x = length*u
  solid(x-2.06,x+2.06,-.81,-.745,1.86)

func eastern_arcade():
 # Recessed plaster, door and display. Leave both bays and the crosswalk open.
 solid(0.,length,-2.99,-2.541)
 solid(length*.255-.84,length*.255+.84,-2.56,-2.195,2.54)
 solid(length*.738-1.305,length*.738+1.305,-2.56,-2.09,2.84)
 solid(0.,length*.064,-.44,.162)
 solid(length*.445,length*.548,-.44,.162)
 solid(length*.931,length,-.44,.162)

func northern_arcade(number):
 solid(0.,length,-4.24,-3.791)
 for x in [.138,length*.5,length-.138]:
  solid(x-.103,x+.103,-3.81,-3.578)
 if number==20:
  solid(.358,2.634,-3.81,-3.436,2.56)
  solid(.5335,2.4585,-3.81,-3.352,.1935)
  solid(2.828,3.684,-3.81,-3.494,2.708,Transform3D.IDENTITY,1.218)
  solid(3.094,3.8,-3.81,-3.47,.771)
  solid(5.464,6.756,-3.81,-3.494,2.74,Transform3D.IDENTITY,1.17)
 for i in (0 if number==20 else 2):
  var x = length*([.254,.704][i] if number==21 else [.251,.75][i])
  if i==1:
   solid(x-.976,x+.976,-3.81,-3.567,2.57)
  else:
   var offsets = [-1.088,1.088] if number==21 else [0.]
   for offset in offsets:
    solid(x+offset-.503,x+offset+.503,-3.81,-3.51,2.63)
 if number==21:
  solid(length-1.574,length-.568,-3.81,-3.51,2.63)
  solid(length-.135,length,-.08,.51,3.6)
 if number==20:
  for pair in [[0.,1.158],[3.544,4.673],[7.059,length]]:
   solid(pair[0],pair[1],-.626,.177,3.664)
   var left=pair[0]-(.281 if pair[0]==0. else .017)
   var right=pair[1]+(.281 if pair[1]==length else .017)
   solid(left,right,-.637,.545,.807)
   solid(left-.018,right+.018,-.6415,.5695,.864,Transform3D.IDENTITY,.79)
   solid(pair[0]-.041,pair[1]+.041,-.6795,.2595,2.009,Transform3D.IDENTITY,1.833)
  return
 for x in [length*.5,length-.164]:
  solid(x-.34,x+.34,-.625,.171,2.17)
 # The older masonry flares beyond the dressed stone courses.
 var returns = {19:[.27,3.90,8.39],20:[.27,3.60,7.40],21:[.46,6.38,13.45]}[number]
 solid(0.,returns[0],-.44,.03)
 solid(returns[1],length*.5,-.44,.03)
 solid(returns[2],length,-.44,.03)

func corner_returns():
 # Two sealed bays on the square, then the short return adjoining 19.
 solid(0.,length,-.08,.14)
 for x in [.158,4.,7.867]:
  solid(x-.219,x+.219,.11,.36,2.14)
 solid(-4.83,0.,-.08,.37)
 for x in [-3.627,-1.267]:
  for side in [-1,1]:
   var jamb = x+side*1.025
   solid(jamb-.095,jamb+.095,.34,.60,2.69)
 solid(7.97,9.39,-1.6,.874)
 # The face toward Plac Rybny bends twice at the corner. Keep its narrow
 # lane clear and give the forward windows their own shallower boxes.
 var side = Transform3D(Basis(Vector3.UP,1.496),Vector3(8.834,0.,-1.618))
 var start = Transform3D(Basis(Vector3.UP,1.47),Vector3(9.398,0.,.795))
 solid(0.,2.416,-.42,.124,3.95,start)
 solid(0.,17.08,-.14,.231,3.95,side)
 for x in [1.245,3.836,6.217,8.815,11.38,14.286]:
  var face = .928 if x in [6.217,11.38] else .368
  solid(x-.727,x+.727,.18,face,3.26,side)
 var continued = side.translated_local(Vector3(16.897,0.,.419))
 solid(0.,12.723,-.33,.364,3.98,continued)
 var memorial = continued.translated_local(Vector3(12.707,0.,.038))
 solid(0.,8.08,-.19,.114,3.95,memorial)
 for i in 4:
  var x = .153+2.565*i
  solid(x-.185,x+.185,.09,.335,2.56,memorial)
