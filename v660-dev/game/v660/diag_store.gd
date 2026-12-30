extends RefCounted
var path=""
func ensure():
 if path:return true
 for root in [OS.get_executable_path().get_base_dir(),OS.get_user_data_dir()]:
  var folder=root.path_join("Diagnostics")
  if DirAccess.make_dir_recursive_absolute(folder.path_join("screenshots"))!=OK:continue
  var temp=folder.path_join(".write-%d"%OS.get_process_id())
  var f=FileAccess.open(temp,FileAccess.WRITE)
  if f:
   f.close()
   DirAccess.remove_absolute(temp)
   path=folder
   return true
 return false

func video(source,timeline):
 if not ensure():return
 var folder=path.path_join("recordings")
 if DirAccess.make_dir_recursive_absolute(folder)!=OK:return
 var dest=folder.path_join(source.get_file())
 var f=FileAccess.open(dest+".json",FileAccess.WRITE)
 if f:f.store_string(JSON.stringify(timeline,"  "))
 # Keep the original F7 file beside the game for existing workflows.
 if not FileAccess.file_exists(dest) and DirAccess.copy_absolute(source,dest)!=OK:
  push_warning("F7: AVI only at "+source)

func save(r,image):
 if not ensure() or not image or image.is_empty():return false
 var json=path.path_join("results.json")
 var rows=[]
 if FileAccess.file_exists(json):
  rows=JSON.parse_string(FileAccess.get_file_as_string(json))
  if not rows is Array:return false
 r.shot="screenshots/%s-%06d-%02d.png"%[r.date.replace(":","-"),rows.size(),r.id]
 if image.save_png(path.path_join(r.shot))!=OK:return false
 rows.append(r)
 var f=FileAccess.open(json+".tmp",FileAccess.WRITE)
 if not f:return false
 f.store_string(JSON.stringify(rows,"  "))
 f.flush()
 if f.get_error()!=OK:return false
 f.close()
 if DirAccess.rename_absolute(json+".tmp",json)!=OK:return false
 var csv=FileAccess.open(path.path_join("results.csv"),FileAccess.WRITE)
 var html=FileAccess.open(path.path_join("report.html"),FileAccess.WRITE)
 if not csv or not html:return false
 csv.store_csv_line(["date","id","name","rating","fps","ms","gpu","renderer","driver","build","position","camera","rotation_rad","fov","mode","shot","settings"])
 html.store_string("""<!doctype html><html lang="pl"><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>Tarnów Walk | Porównanie</title>
<style>body{background:#0e2029;color:#eef8fc;font:16px system-ui;margin:3vw}h1,summary{color:#f3cb8b}main{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(445px,100%),1fr));gap:18px}article{padding:16px;background:#19343f;min-width:0}img{width:100%}select{font:inherit;padding:6px;max-width:100%;margin-bottom:10px}pre{white-space:pre-wrap;overflow-wrap:anywhere}summary{cursor:pointer}</style>
<h1>Tarnów Walk / Test obrazu</h1><p>1 - silne migotanie · 5 - stabilny obraz. Wybierz dwie próby. Kliknij zdjęcie, żeby obejrzeć cały kadr.</p>
<main><article><select aria-label="Próba A"></select><div></div></article><article><select aria-label="Próba B"></select><div></div></article></main><script>
const rows=""")
 html.store_string(JSON.stringify(rows).replace("<","\\u003c"))
 html.store_string("""
document.querySelectorAll('select').forEach((box,i)=>{
 rows.forEach((r,j)=>box.add(new Option(r.date+' | '+r.id+' '+r.name+' | '+r.rating+'/5',j)))
 box.selectedIndex=i?rows.length-1:0
 function show(){
 const r=rows[box.selectedIndex],d=box.nextElementSibling
 d.replaceChildren()
 const p=document.createElement('p'),a=document.createElement('a'),img=new Image(),more=document.createElement('details'),s=document.createElement('summary'),pre=document.createElement('pre')
 p.textContent=r.settings.gpu+' / '+r.settings.driver+' / '+r.fps+' FPS'
 a.href=img.src=r.shot;img.alt=r.name;a.target='_blank';a.append(img)
 s.textContent='Kamera i ustawienia';pre.textContent=JSON.stringify(r,null,2);more.append(s,pre);d.append(p,a,more)
 } box.onchange=show;show()
})
</script></html>""")
 for row in rows:
  var s=row.settings
  csv.store_csv_line([row.date,str(row.id),row.name,str(row.rating),str(row.fps),str(row.ms),s.gpu,s.renderer,s.driver,s.build,JSON.stringify(row.position),JSON.stringify(row.camera),JSON.stringify(row.rotation_rad),str(row.fov),str(row.mode),row.shot,JSON.stringify(s)])
 csv.flush()
 html.flush()
 return csv.get_error()==OK and html.get_error()==OK
