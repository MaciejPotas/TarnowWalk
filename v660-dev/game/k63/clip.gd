extends RefCounted

# Single-stream RIFF AVI. Each JPEG is independently seekable.
const RATE=24
const LIMIT=20*RATE
const MAX_BYTES=320*1024*1024
var file:FileAccess
var path=""
var sizes=[]
var pixels:Vector2i
var failed=false

func begin(directory:String,stem:String,size:Vector2i)->bool:
 if file or size.x<2 or size.y<2:return false
 var factor=minf(1.,minf(1920./size.x,1080./size.y))
 pixels=Vector2i(Vector2(size)*factor)/2*2
 if pixels.x<2 or pixels.y<2:return false
 path=directory.path_join(stem+".avi")
 var suffix=1
 while FileAccess.file_exists(path):
  path=directory.path_join(stem+"_"+str(suffix)+".avi")
  suffix+=1
 file=FileAccess.open(path,FileAccess.WRITE)
 if not file:return false
 sizes.clear()
 failed=false
 file.store_string("RIFF")
 file.store_32(0)
 file.store_string("AVI LIST")
 file.store_32(192)
 file.store_string("hdrlavih")
 var raw=pixels.x*pixels.y*3
 for n in [56,roundi(1000000.0/RATE),raw*RATE,0,16,0,0,1,raw,pixels.x,pixels.y,0,0,0,0]:
  file.store_32(n)
 file.store_string("LIST")
 file.store_32(116)
 file.store_string("strlstrh")
 file.store_32(56)
 file.store_string("vidsMJPG")
 for n in [0,0,0,1,RATE,0,0,raw,0xffffffff,0,0]:
  file.store_32(n)
 file.store_16(pixels.x)
 file.store_16(pixels.y)
 file.store_string("strf")
 for n in [40,40,pixels.x,pixels.y]:file.store_32(n)
 file.store_16(1)
 file.store_16(24)
 file.store_string("MJPG")
 for n in [raw,0,0,0,0]:file.store_32(n)
 file.store_string("LIST")
 file.store_32(0)
 file.store_string("movi")
 if file.get_position()!=224 or file.get_error()!=OK:
  file.close()
  file=null
  DirAccess.remove_absolute(path)
  return false
 return true

static func encode(image:Image,size:Vector2i)->PackedByteArray:
 if image.get_size()!=size:image.resize(size.x,size.y,Image.INTERPOLATE_BILINEAR)
 image.convert(Image.FORMAT_RGB8)
 return image.save_jpg_to_buffer(.91)

func append(jpg:PackedByteArray)->bool:
 if not file or sizes.size()>=LIMIT or file.get_position()+jpg.size()+10000>MAX_BYTES:return false
 if jpg.is_empty():
  failed=true
  return false
 file.store_string("00dc")
 file.store_32(jpg.size())
 file.store_buffer(jpg)
 if jpg.size()%2:file.store_8(0)
 failed=file.get_error()!=OK
 if not failed:sizes.append(jpg.size())
 return not failed

func finish()->bool:
 if not file:return false
 if sizes.is_empty():
  file.close()
  file=null
  DirAccess.remove_absolute(path)
  return false
 var end=file.get_position()
 file.store_string("idx1")
 file.store_32(sizes.size()*16)
 var offset=4
 for n in sizes:
  file.store_string("00dc")
  for field in [16,offset,n]:file.store_32(field)
  offset+=8+n+n%2
 failed=failed or file.get_error()!=OK
 var total=file.get_position()
 for pair in [[4,total-8],[48,sizes.size()],[140,sizes.size()],[216,end-220]]:
  file.seek(pair[0])
  file.store_32(pair[1])
  failed=failed or file.get_error()!=OK
 file.flush()
 failed=failed or file.get_error()!=OK
 file.close()
 file=null
 return not failed
