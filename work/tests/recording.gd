extends SceneTree
const Clip=preload("res://k63/clip.gd")
var failures=0
func check(ok,msg):
 print("PASS " if ok else "FAIL ",msg)
 if not ok:failures+=1

func _initialize():
 var recorder=preload("res://k63/recorder.gd").new()
 var dir=OS.get_environment("CLIP_TEST_DIR")
 if dir.is_empty():dir=OS.get_user_data_dir()
 var clip=recorder.clip
 check(not clip.begin(dir,"invalid",Vector2i.ZERO),"Reject zero size")
 check(clip.begin(dir,"motion",Vector2i(640,360)),"Open test clip")
 if not clip.file:
  quit(1)
  return
 for i in 48:
  if i in [3,4,36]:continue
  var frame=Image.create(640,360,false,Image.FORMAT_RGBA8)
  frame.fill(Color("24304a"))
  frame.fill_rect(Rect2(i*12,60,54,180),Color("eac26c"))
  recorder.pending=i
  if recorder.worker.start(Clip.encode.bind(frame,clip.pixels))!=OK or not recorder.collect():
   check(false,"Worker failed")
   break
 check(clip.sizes.size()==48,"Missed frame timing")
 check(clip.finish(),"Finalize clip")
 var first=clip.path
 print("CLIP ",first)
 check(clip.begin(dir,"motion",Vector2i(3840,2160)) and clip.path!=first,"Preserve first recording")
 check(clip.pixels==Vector2i(1920,1080),"Limit 4K readback output")
 check(not clip.finish() and not FileAccess.file_exists(clip.path),"Discard empty recording")
 recorder.label.free()
 recorder.free()
 quit(1 if failures else 0)
