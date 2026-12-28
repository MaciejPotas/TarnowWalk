extends SceneTree
# Standalone geometry test. The square, player and rest of the city
# need not load to check the interface with the exposed granite.
var failures=0
func check(ok,msg):
 print("PASS " if ok else "FAIL ",msg)
 if not ok:failures+=1

func _initialize():
 var start=Time.get_ticks_msec()
 var bank=preload("res://k63/banks.gd").new()
 var coat=preload("res://citylife/snow_local.gdshader")
 check(coat.get_shader_uniform_list().size()>=9,"Local snow shader compiles")
 bank.noise.seed=6517
 bank.noise.frequency=1.
 bank.noise.fractal_octaves=3
 bank.begin(StandardMaterial3D.new())
 bank.windrow()
 bank.surface.generate_normals()
 var mesh=bank.surface.commit()
 var arrays=mesh.surface_get_arrays(0)
 var p=arrays[Mesh.ARRAY_VERTEX]
 var n=arrays[Mesh.ARRAY_NORMAL]
 var uv=arrays[Mesh.ARRAY_TEX_UV2]
 var ids=arrays[Mesh.ARRAY_INDEX]
 var bad=0
 var buried=0
 var open=0
 var wet=0
 var dry=0
 var highest=-1.
 var crosses=0
 var columns=0
 var low=1.
 var high=-4.
 for x in bank.BX:
  var edge=-9.
  var previous=-2.
  for z in bank.BZ:
   var idx=z*bank.BX+x
   var pt=p[idx]
   var w=bank.FRAME*pt
   var h=pt.y-.091-.014596*w.x+.026497*w.z
   if x==0 or x==bank.BX-1 or z==0 or z==bank.BZ-1:
    if h>=0.:buried+=1
   if uv[idx].x>-.95 or not n[idx].is_finite() or n[idx].y<=.0:bad+=1
   if absf(pt.x+3.302)>.44:continue
   if pt.z> -2.63 and h>.0:open+=1
   if h>.008:
    edge=pt.z
    if uv[idx].y>.025 and uv[idx].y<.85:wet+=1
    if uv[idx].y>.86:dry+=1
   highest=maxf(highest,h)
   if previous>=.008 and h<.008:crosses+=1
   previous=h
  if edge> -8.:
   columns+=1
   low=minf(low,edge)
   high=maxf(high,edge)
 print("Wet, dry, columns, crossings, height, margin, vertices, ms: ",[wet,dry,columns,crosses,highest,low,high,p.size(),Time.get_ticks_msec()-start])
 var valid=true
 for idx in ids:
  if idx<0 or idx>=p.size():valid=false
 check(ids.size()>5*bank.BX*bank.BZ and valid,"Single indexed bank and kerb batch")
 check(not bank.has_method("clump") and not bank.has_method("broken_crust"),"No independent polygon caps")
 check(bad==0,"Upward skin normals and windrow material marker")
 check(buried==0,"Perimeter below mortar")
 check(open==0,"Aisle in front of the steps stays open")
 check(columns>40 and high-low>.086 and high-low<.39,"Broken continuous margin at the entrance")
 check(wet>50 and dry>35 and highest>.034 and highest<.092,"Wet translucent toe and raised snow core")
 check(crosses<columns*1.7,"No rows of detached pieces")
 # Each bench must retain snow between the rear feet and a worn
 # approach at the front. Four isolated round piles fail the first test.
 var offset=bank.BX*bank.BZ
 for mid in bank.FEET:
  var covered=0
  var forward_left=0
  var forward_right=0
  var rear=0
  for i in range(offset,offset+66*37):
   var pt=p[i]
   var local=(Vector2(pt.x,pt.z)-mid).rotated(.008)
   var world=bank.FRAME*pt
   var h=pt.y-.091-.014596*world.x+.026497*world.z
   if h<.008:continue
   if absf(local.x)<.38 and absf(local.y+.204)<.12:covered+=1
   if local.y<-.06:rear+=1
   if local.y>.08:
    if local.x<0:forward_left+=1
    else:forward_right+=1
  offset+=66*37
  check(covered>48 and rear>forward_left+forward_right,"Continuous rear drift under bench "+str(mid))
  check(forward_left<8 and forward_right>forward_left,"Uneven deposits at the two front supports "+str(mid))
 quit(1 if failures else 0)
