extends RefCounted

# Elevation is in metres relative to 214.676. The former plateau reached
# -6.24 m although E193 starts at 203.00 m and the road at its south corner
# is at -11.112 m. Keep original road and walkway vertices at the handover.
# Support levels interpolated from the surrounding GUGiK ground rings
# D678, D676, E0D7-E0DA, E18F, E193-E199 and Plac Kosciuszki.
const EAST=[-533,-505,-482,-461,-445,-428,-408,-389,-363,-337]
const SOUTH=[69,94,117,138,159,175,192,209,221]
const LEVELS=[
 [-12.87,-12.87,-12.91,-12.78,-12.65,-12.41,-12.16,-11.91,-11.26,-10.65],
 [-12.87,-12.87,-12.83,-12.73,-12.64,-12.32,-12.17,-11.70,-11.24,-10.56],
 [-12.87,-12.81,-12.54,-12.39,-12.19,-12.01,-11.86,-11.41,-10.69,-10.45],
 [-12.87,-12.68,-12.37,-11.98,-11.77,-11.70,-11.62,-11.31,-10.69,-10.23],
 [-12.85,-12.57,-12.07,-11.54,-11.46,-11.44,-11.38,-10.96,-10.09,-9.44],
 [-12.85,-12.36,-11.90,-11.35,-11.30,-11.28,-11.18,-10.62,-9.97,-9.32],
 [-12.75,-12.19,-11.61,-11.25,-11.23,-11.18,-10.98,-10.62,-9.94,-9.21],
 [-12.45,-11.94,-11.55,-11.18,-11.13,-11.112,-10.85,-10.56,-9.96,-9.12],
 [-11.98,-11.72,-11.24,-11.16,-11.16,-11.10,-10.85,-10.56,-9.96,-9.12]
]

static func correct(d):
 var change={}
 var changed=0
 var peak=0.
 for j in SOUTH.size()-1:
  for i in EAST.size()-1:
   for z in range(SOUTH[j],SOUTH[j+1]):
    var t=inverse_lerp(float(SOUTH[j]),float(SOUTH[j+1]),float(z))
    var a=lerpf(LEVELS[j][i],LEVELS[j+1][i],t)
    var b=lerpf(LEVELS[j][i+1],LEVELS[j+1][i+1],t)
    for x in range(EAST[i],EAST[i+1]):
     var k=3*((z-d.Z)*d.W+x-d.X)
     if d.data[k+2]<0.:continue
     var limit=lerpf(a,b,inverse_lerp(float(EAST[i]),float(EAST[i+1]),float(x)))
     var old=d.data[k]
     if old<=limit:continue
     var weight=smoothstep(-533.,-502.,x)*smoothstep(337.,385.,-x)*smoothstep(69.,105.,z)*smoothstep(-221.,-210.,-z)
     if weight<=0.:continue
     d.data[k]=lerpf(old,limit,weight)
     change[Vector2i(x,z)]=old-d.data[k]
     peak=maxf(peak,old-d.data[k])
     changed+=1
 # The SE edge meets the earlier ground650650_6 triangle strip.
 # Its vertices are 52 mm higher than the hidden DEM overlap skirt.
 # Both meshes meet the same plane from x=-434 to x=-430.
 for x in range(-434,-429):
  var boundary=210.7565-.734175*(x+434)
  for z in range(floori(boundary)-1,ceili(boundary)+2):
   var k=3*((z-d.Z)*d.W+x-d.X)
   var cell=Vector2i(x,z)
   var before=d.data[k]+change.get(cell,0.)
   d.data[k]=-11.201975+.015175*(x+431)
   change[cell]=before-d.data[k]
 print("TW660 Krasinskiego grade vertices=",changed," peak=",peak)
 return change

