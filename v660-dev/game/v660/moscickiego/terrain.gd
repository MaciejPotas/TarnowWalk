extends RefCounted

const ROOT="res://v660/moscickiego/"

static func grid(file):
 var f=FileAccess.open(ROOT+file+".deflate",FileAccess.READ)
 var bytes=f.get_32()
 return f.get_buffer(f.get_length()-4).decompress(bytes,FileAccess.COMPRESSION_DEFLATE).to_float32_array()

static func connect_grid(d,west_needed=true):
 var delta=grid("join")
 for j in range(0,delta.size(),4):
  var k=int(delta[j])
  d.data[k]=delta[j+1]
  d.data[k+1]=delta[j+2]
  d.data[k+2]=delta[j+3]
 if not west_needed:return
 # The adjacent district owns only its terrain. Reuse the same triangulator,
 # material and physics as the centre without changing existing sample indices.
 var west=d.get_script().new()
 west.name="MoscickiegoWest"
 d.add_child(west)
 west.set_process(false)
 west.X=-1936
 west.Z=-402
 west.W=1057
 west.H=577
 west.mat=d.mat
 west.data=grid("west")
 d.west=west

static func build(d,loader):
 var west=d.west
 for j in range(0,west.H-1,48):
  for i in range(0,west.W-1,48):
   if loader and loader.budget_spent():await loader.stage(51,"Mościckiego i Hodowlana")
   west.terrain(i,j)
 # Keep the older west boundary outside the shared 576 m seam.
 for e in [[-880,-450,.4,48],[-880,174,.4,516],[-1936,-402,.4,576],
           [-1936,-402,1056,.4],[-1936,173.6,1056,.4]]:
  d.barrier(Vector3(e[0]+e[2]*.5,0,e[1]+e[3]*.5),Vector3(e[2],55.,e[3]))

static func local(d,center,radius):
 for tile in [d,d.west]:
  if not tile:continue
  var x0=maxi(0,floori((center.x-radius-tile.X)/48.)*48)
  var z0=maxi(0,floori((center.y-radius-tile.Z)/48.)*48)
  for j in range(z0,mini(tile.H-1,ceili(center.y+radius)-tile.Z),48):
   for i in range(x0,mini(tile.W-1,ceili(center.x+radius)-tile.X),48):
    tile.terrain(i,j)
