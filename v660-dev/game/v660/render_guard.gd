extends "res://v660/boot.gd"

# Shared entry point, also when a disposable export replaces boot.gd.
func _ready():
 if admit(get_tree()):super()

# A normal player can start the game without Python. All automated GPU boots,
# including private spot/parish exports, require the launcher's live FIFO lease.
static func required(rendered:bool, user_args:PackedStringArray, engine_args:PackedStringArray, isolated:bool) -> bool:
 if not rendered:return false
 if isolated or not user_args.is_empty():return true
 for arg in engine_args:
  if arg in ["--quit-after","--write-movie","--fixed-fps","--quit"] or arg.begins_with("--qa") or arg.begins_with("--spot660"):
   return true
 return false

static func valid_ticket(name:String) -> bool:
 var pattern=RegEx.new()
 pattern.compile("^[0-9]{16}-[0-9]+-(preview|background|interactive)-[0-9a-f]{32}\\.ticket$")
 return not name.contains("\n") and pattern.search(name)!=null

static func granted(name:String,pid:int) -> bool:
 if OS.get_name()!="Windows" or not valid_ticket(name):return false
 var folder=OS.get_environment("SystemDrive")+"/workspace/TarnowWalk-RenderQueue"
 var entries=DirAccess.get_files_at(folder)
 if not entries.has(name):return false
 for entry in entries:
  if entry<name and valid_ticket(entry):return false
 var file=folder.path_join(name)
 # Only the Windows launcher can start the child before knowing its PID.
 # Wait briefly for it to publish the PID, never for a place in line here.
 var proof=file+".pid"
 for attempt in 100:
  if FileAccess.file_exists(proof):
   var owner=FileAccess.get_file_as_string(proof)
   if not owner.is_empty():
    if owner!=str(pid):return false
    # A leftover, readable ticket after a crash is not a reservation.
    if FileAccess.open(file,FileAccess.READ)!=null:return false
    return DirAccess.get_files_at(folder).has(name)
  OS.delay_msec(10)
 return false

static func admit(tree:SceneTree) -> bool:
 var rendered=DisplayServer.get_name()!="headless"
 var automated=OS.has_environment("TW660_ISOLATED") or OS.has_environment("TW660_RENDER_TICKET")
 for key in ["CODEX_THREAD_ID","CODEX_SESSION_ID","CODEX_TOOL_CALL_ID","CODEX_CI"]:
  if OS.has_environment(key):automated=true
 if not required(rendered,OS.get_cmdline_user_args(),OS.get_cmdline_args(),automated):
  return true
 var pid=OS.get_process_id()
 if granted(OS.get_environment("TW660_RENDER_TICKET"),pid):
  print("TW_QUEUE accepted pid=",pid)
  return true
 print("TW_QUEUE denied: use qa/engine660.py --mode preview --right-window")
 tree.quit(73)
 return false
