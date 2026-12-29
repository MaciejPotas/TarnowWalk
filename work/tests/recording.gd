extends SceneTree
const Clip=preload("res://k63/clip.gd")
var failures=0
func check(ok,msg):
 print("PASS " if ok else "FAIL ",msg)
 if not ok:failures+=1

class Host extends Node:
 var stability=false

class TestRecorder extends "res://k63/recorder.gd":
 var directory
 func output_dir():return directory
 func resolution():return Vector2i(640,360)
 func read_frame():
  var image=Image.create(640,360,false,Image.FORMAT_RGBA8)
  image.fill(Color("5b7398"))
  return image

func _initialize():call_deferred("run")
func run():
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
 var host=Host.new()
 root.add_child(host)
 var live=TestRecorder.new()
 live.directory=dir
 host.add_child(live)
 var key=InputEventKey.new()
 key.keycode=KEY_F7
 key.pressed=true
 live._input(key)
 check(live.clip.file!=null and live.label.text.contains("REC"),"F7 starts and shows status")
 key.echo=true
 live._input(key)
 check(live.clip.file!=null,"Ignore key repeats")
 key.echo=false
 host.stability=true
 live._process(.01)
 check(live.label.text.contains("F8 ON"),"F8 status during capture")
 live.capture()
 live._input(key)
 check(live.clip.file==null and live.clip.sizes.size()>0 and live.label.text.contains("Zapisano"),"F7 drains worker and saves")
 live._input(key)
 live.capture()
 live.start_ms-=21000
 live._process(.01)
 check(live.clip.file==null and live.label.text.contains("Zapisano"),"Time cap finalizes AVI")
 live._input(key)
 live.capture()
 host.remove_child(live)
 check(live.clip.file==null and live.label.text.contains("Zapisano"),"Exit finalizes AVI")
 live.free()
 host.free()
 quit(1 if failures else 0)
