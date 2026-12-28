extends SceneTree
# Position, aim and vertical FOV in world metres and degrees.
const VIEWS=[
 ["01-reference",[18.15458,2.61375,-23.43695],[0,0,0],73],
 ["02-square",[8,2.18,-21],[26,5,-11],72],
 ["03-tram-end",[19,2.37,-15.86],[25,2.68,-17.4],63],
 ["04-tram-side",[23.96,2.7,-26.91],[27.983,3,-18.802],58],
 ["05-tram-near",[23.61,2.6,-19.6],[27,2.91,-19],67],
 ["06-palace",[21.55,2.26,-10.84],[16,5.6,-1.7],66],
 ["07-windows",[23.1,2.13,-8.1],[21.5,2.26,-3.85],56],
 ["08-pavers",[17.29,2.37,-19.72],[22,1,-15],62],
 ["09-curb",[22.1,2.38,-21.5],[24,1.14,-18.8],59],
 ["10-lantern",[20.8,2.25,-12.88],[23.43,3.98,-7.5],62],
 ["11-krakowska",[10,2.05,-10],[-26,4,8],70],
 ["12-walowa",[31,2.68,-23],[55,4,-35],68],
 ["13-targowa",[29.5,2.62,-26],[41,7,-13.1],67],
 ["14-extra",[32,2.62,-16],[24,3,-19],65],
 ["15-lantern-back",[32.8,2.55,-18.95],[23.4,1.45,-7.5],62],
 ["16-wet-edge",[21.4,1.4,-17.65],[18.1,.81,-15.6],59],
 ["17-walowa-axis",[39,3.08,-30],[46,4.2,-74],67],
 ["18-linden",[14.17,2.31,-23.25],[20.54,4.22,-26.47],60],
 ["19-linden-base",[18.80,2.44,-25.10],[20.52,1.65,-26.49],59],
 ["20-planter",[24.48,2.77,-20.71],[24.078,1.59,-18.815],62],
 ["21-hotel",[35.80,3.01,-26.14],[38.8,4.08,-35.80],71],
 ["22-snowfall",[18.15458,2.61375,-23.43695],[0,0,0],73],
 ["23-linden-sky",[11.55,2.4,-24.22],[20.54,4.46,-26.48],60],
 ["24-batorego",[-5,1.98,-21],[-18.93,6.65,-16.39],61],
 ["25-planter-side",[26.10,2.77,-21.50],[25.698,1.59,-19.605],62],
 ["26-hotel-side",[17.57,2.49,-30.79],[24.22,7.77,-32.58],74],
 ["27-sash",[14.64,1.96,-5.51],[16.29,1.99,-1.57],61],
 ["28-veranda",[-10.6,2.17,-16.46],[-17.63,2.05,-14.97],62],
 ["29-restaurant",[-18.61,1.8,-1.71],[-21.74,2.07,-5.61],59],
 ["30-ground-rim",[20.38,1.49,-24.86],[20.54,1.464,-26.44],48],
 ["31-hotel-arches",[46.26,3.8,-28.43],[42.25,7.92,-37.94],62],
 ["32-bank-stair",[32.46,3.023,-25.99],[29.753,3.073,-31.79],61],
 ["33-grocery-entry",[42.7,3.26,-33.16],[43.26,3.191,-37.32],64],
 ["34-hotel-full",[41.531,4.35,-18.14],[36.417,9.232,-34.174],65],
 ["35-phones",[18.18,2.88,-30.31],[17.31,2.83,-34.04],67],
 ["36-katedralna",[57.35,3.8,-44.05],[62.2,6.1,-33.5],59],
 ["37-katedralna-approach",[39.5,2.95,-33.7],[61.6,6.,-32.5],57],
 ["38-menu",[22.88804, 2.45, -19.22336],[24.76113, 1.69, -18.90499],47],
 ["39-menu-return",[25.15139, 2.42, -20.37678],[24.76113, 1.69, -18.90499],53],
 ["40-veranda",[-9.8,1.77,-11.28],[-13.88,2.38,-7.76],59],
 ["41-veranda-approach",[-11.6,1.76,-3.86],[-14.08,2.22,-7.85],59],
 ["42-batorego-entry",[-18.75,1.81,1.42],[-20.08,2.38,-2.62],59],
 ["43-side-door",[-17.35,1.77,1.55],[-19.98,1.56,-2.47],54],
 ["44-targowa-lights",[36.2,2.77,-21.6],[42.2,11.38,-13.7],53],
 ["45-hotel-east",[41.531,4.35,-18.14],[45.5,9.3,-34.2],65],
 ["46-threshold",[-19.204, .465,-.806],[-19.942,.01,-2.39],53],
 ["47-ceiling",[-16.44,1.56,-1.96],[-18.28,2.4,-3.95],56],
 ["48-return",[-13.50,1.87,-.264],[-16.83,1.69,-5.01],68],
 ["49-targowa-store",[37.361,2.4,-22.204],[41.87,3.085,-12.7],66],
 ["50-targowa-left",[34.28,2.425,-14.5],[39.7,2.61,-12.328],58],
 ["51-targowa-office",[44.85,2.795,-19.94],[44.87,2.49,-14.6],62],
 ["52-batorego-menu",[-18.473,1.56,-1.167],[-18.936,1.521,-2.914],40],
 ["53-batorego-join",[-24.16,1.312,3.22],[-25.892,.45,.52],68],
 ["54-cornice-pair",[34.15,8.48,-17.29],[36.85,10.15,-11.11],40],
 ["55-cornice-profile",[42.95,8.85,-19.09],[36.85,10.15,-11.11],37],
 ["56-walowa-thaw",[34.48,1.66,-25.52],[39.18,1.29,-27.72],64],
 ["57-krakowska-thaw",[12.34,1.06,-14.51],[6.5,.57,-11.56],59],
 ["58-powder",[19.72,1.354,-23.85],[23.36,.999,-22.91],54],
 ["59-shop-floor",[39.21,1.57,-14.84],[41.72,1.44,-13.21],68],
 ["60-shop-return",[45.97,1.79,-18.04],[41.72,1.37,-13.21],62],
 ["61-palace-room",[26.786,2.13,-9.423],[28.021,2.08,-6.744],56],
 ["62-palace-oblique",[24.75,2.18,-9.37],[26.66,2.06,-6.13],58],
 ["63-palace-arch",[18.132,2.12,-5.434],[19.367,2.08,-2.755],56],
 ["64-palace-west",[8.72,2.0,-2.77],[8.03,2.14,2.47],64],
 ["65-spandrel-eye",[19.302,2.06,-7.199],[20.711,3.50,-3.785],43],
 ["66-spandrel-side",[18.979,3.49,-4.484],[20.711,3.50,-3.785],42],
 ["67-spandrel-centre",[12.801,3.54,-2.957],[14.718,3.38,-.901],39],
 ["68-stair-feet",[30.79,1.976,-29.65],[29.99,1.77,-31.12],55],
 ["69-stair-plinth",[28.88,1.79,-30.26],[28.71,1.51,-31.22],60],
 ["70-katedralna-plinth",[58.57,2.52,-41.41],[58.95,2.06,-39.55],61],
 ["71-display",[-25.7285, 1.26, 3.5142],[-27.199, 1.34, 0.7624],56],
 ["72-display-side",[-24.695, 1.33, 2.0432],[-27.3835, 1.25, 0.8625],57],
 ["73-display-row",[-30.4519, 1.22, 9.4449],[-29.1414, 1.38, 1.8164],69],
 ["74-grocery-left",[41.9305, 1.98, -35.4837],[42.0901, 1.697, -36.6086],56],
 ["75-grocery-step",[43.7751, 2.127, -35.7106],[43.3616, 1.79, -37.1189],49],
 ["76-grocery-right",[46.8474, 2.18, -37.0991],[46.9878, 1.833, -38.5821],56],
 ["77-stair-return",[32.3466, 2.05, -29.9629],[30.4089, 1.443, -31.7014],54],
 ["78-bench-edge",[32.52,1.93,-24.25],[33.501,1.257,-24.988],58],
 ["79-bench-reverse",[34.69,1.69,-25.87],[33.501,1.257,-24.988],48],
 ["80-office-front",[28.2,2.13,-10.07],[28.,2.08,-6.75],56],
 ["81-office-half",[29.6,2.13,-10.72],[28.,2.08,-6.75],56],
 ["82-office-far",[31.,2.13,-11.36],[28.,2.08,-6.75],56],
 ["83-palace-gate",[29.755,2.1,-13.009],[31.710,2.32,-8.768],48],
 ["84-palace-gate-side",[30.209,2.1,-13.218],[31.710,2.32,-8.768],48],
 ["85-palace-support",[13.651,2.08,-3.272],[14.698,2.759,-1.001],44],
 ["86-palace-support-side",[13.197,2.08,-3.063],[14.698,2.759,-1.001],44],
 ["87-palace-jamb",[23.585,4.875,-9.118],[25.163,6.195,-5.694],49],
 ["88-efes-west",[59.176,3.67,-35.814],[60.641,3.962,-32.607],56],
 ["89-efes-oblique",[57.787,3.67,-35.234],[60.641,3.962,-32.607],56],
 ["90-efes-east",[62.773,3.67,-37.458],[64.239,3.962,-34.251],56],
 ["91-efes-door",[60.704,3.67,-37.227],[62.824,3.962,-32.589],56],
 ["92-roses-west",[25.86,2.52,-20.56],[25.69,1.696,-19.70],42],
 ["93-roses-east",[30.68,2.36,-23.25],[30.37,1.68,-21.89],51],
 ["94-gate-right",[32.8575,1.89,-11.5211],[32.0071,2.74,-8.8276],60],
 ["95-gate-left",[29.0042,1.96,-9.7997],[31.6413,2.68,-8.6656],60],
 ["96-gate-joint",[30.6091,2.76,-11.1672],[31.7353,3.271,-8.7244],40],
 ["97-office-two-left",[23.802,2.13,-8.447],[25.188,2.08,-5.438],56],
 ["98-office-two-centre",[25.218,2.13,-9.1],[25.188,2.08,-5.438],56],
 ["99-office-two-right",[27.252,2.13,-10.038],[25.188,2.08,-5.438],56],
 ["100-phones-display",[19.07,2.83,-32.09],[19.474,2.51,-34.49],53],
 ["101-phones-door",[14.44,2.88,-31.49],[15.11,2.565,-33.95],58],
 ["102-phones-side",[21.52,2.88,-32.16],[18.82,2.82,-34.24],62],
 ["103-phones-left",[12.58,2.82,-31.75],[12.68,2.62,-33.87],54],
 ["104-gate-east",[-.324,1.66,.7262],[1.7108,2.2,5.1398],55],
 ["105-gate-east-side",[2.6756,1.71,1.6888],[1.6942,2.17,5.1254],65]]
func _initialize():call_deferred("run")
func run():
 var out=OS.get_environment("PHOTO_OUT")
 if out.is_empty() or DisplayServer.get_name()=="headless":
  quit(2)
  return
 DirAccess.make_dir_recursive_absolute(out)
 var selection=OS.get_environment("PHOTO_VIEWS").split(",",false)
 RenderingServer.render_loop_enabled=false
 change_scene_to_file("res://world/walk.tscn")
 for i in 7:await process_frame
 var a=current_scene.get_node("CityLife").environment
 a.study.prepare(a)
 a.study.apply_stage(a,true)
 var cam=a.study.camera
 RenderingServer.render_loop_enabled=true
 var log=FileAccess.open(out.path_join("views.jsonl"),FileAccess.WRITE)
 for row in VIEWS:
  if selection.size() and not row[0].get_slice("-",0) in selection:continue
  cam.global_position=Vector3(row[1][0],row[1][1],row[1][2])
  if row==VIEWS[0] or row[0]=="22-snowfall":cam.global_rotation=a.study.VIEW
  else:cam.look_at(Vector3(row[2][0],row[2][1],row[2][2]))
  cam.fov=row[3]
  cam.reset_physics_interpolation()
  a.update_light(0.,a.study.settings,cam,true)
  a.flakes.hide()
  a.flakes.emitting=false
  if row[0]=="22-snowfall":
   a.flakes.global_position=cam.global_position+Vector3.UP*7.
   a.flakes.use_fixed_seed=true
   a.flakes.seed=6322
   a.flakes.preprocess=4.6
   a.flakes.emitting=true
   a.flakes.show()
   a.flakes.restart(true)
  var start=Time.get_ticks_usec()
  var passes=24 if root.use_taa else 3
  for i in passes:await RenderingServer.frame_post_draw
  var ms=(Time.get_ticks_usec()-start)/(1000.*passes)
  var frame=root.get_texture().get_image()
  if frame.is_empty() or frame.save_png(out.path_join(row[0]+".png"))!=OK:
   quit(1)
   return
  var rec=a.study.renderer_info(a)
  rec.merge({"snowfall":a.flakes.visible and a.flakes.emitting,"msaa":root.msaa_3d,"id":row[0],"fov":cam.fov,"position":row[1],"rotation_rad":[cam.rotation.x,cam.rotation.y,cam.rotation.z],"settings":a.study.settings,"mean_ms":ms,"draw_calls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),"video_bytes":Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED),"static_bytes":Performance.get_monitor(Performance.MEMORY_STATIC),"actual_size":[frame.get_width(),frame.get_height()]})
  log.store_line(JSON.stringify(rec))
  log.flush()
  print("SURVEY ",row[0]," ",ms," ms ",frame.get_size())
 log.close()
 quit()
