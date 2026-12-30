extends CanvasLayer

# Local geometry preview only. Never enters the player scene or writes formal receipts.
# Camera transforms from the complete C119 survey. QA only.
const LW_FRONT=[["twL02-shop",445.58,4.14,-139.34,439.03,4.07,-141.27,54.],["twL02-front", 438.0, 4.34600019454956, -124.0, 435.08957246255875, 7.2436759285277965, -135.64170999249268, 59.0], ["twL02-left", 416.0, 4.4850001335144, -127.0, 425.11107958406603, 7.141463874827071, -134.8094960665087, 59.0], ["twL02-detail", 432.0, 4.37300062179565, -133.0, 430.02721235206917, 5.280482940310627, -144.83672711927463, 43.0]]
const SHOP47=[["E093-front", 416.326995849609, 4.05619192123413, -160.440002441406, 404.9430253539383, 8.093473637318965, -164.2354228072812, 59.0], ["E093-right", 412.898010253906, 4.02925157546997, -151.434005737305, 405.2691230826147, 7.711779011712142, -160.69683902565188, 59.0], ["E093-detail", 410.196990966797, 3.92513227462769, -162.483993530273, 398.81292546032677, 4.5187250868162065, -166.27912890920155, 43.0]]
const RYBNA29=[["DBAB-sign",275.76,6.434,-237.79,270.32,7.36,-233.86,56],["DBAB-cassette",265.94,6.81,-237.453,270.27,7.68,-233.803,39],["DBAB-front", 282.265014648438, 5.96554517745972, -246.309005737305, 273.86762864981296, 9.910366743229865, -237.7367301706835, 59.0], ["DBAB-left", 275.5, 6.17000007629395, -243.600006103516, 268.52514928068814, 11.153848815454662, -233.83519901667017, 78.0], ["DBAB-walowa", 270.100006103516, 6.80000019073486, -244.699996948242, 267.18956848142665, 8.670989629468426, -233.05828947691603, 67.0], ["DBAB-return", 284.21, 6.63, -222.72, 273.48, 11.0, -224.05, 68.0], ["DBAB-oriel", 276.35, 12.88, -240.73, 268.54, 13.4, -233.79, 66.0]]
const GOLD=[["DAC2-walowa",298.6,6.1,-230.73,300.6,11.46,-244.4,71],["DAC2-gate",297.24,5.92,-235.35,299.98,6.06,-244.48,46],["DAC2-corner",277.18,5.68,-233.9,291.5,11.67,-246.2,58],["DAC2-rail",281.87,5.85,-250.54,291.16,8.24,-250.01,56],["DAC2-dormer",296.91,17.23,-234.67,295.8,19.65,-245.49,48]]
const SCOPES={
 "court":[["E7C8"],[330,-181],["E7C8-lane","E7C8-north","E7C8-stairs","E7C8-wall","E7C8-portal","E7C8-risers","E7C8-landing","E7C8-corner","E7C8-benches","E7C8-court"]],
 "waska":[["DB72","D7A6","DB73","DB74"],[336,-198],["Waska-west","Waska-east","Waska-bima","DB72-gallery","D7A6-gallery","DB73-gallery","DB74-gallery","Waska-walk","Waska-roof"]],
 "waska8":[["DB72"],[317,-212],["DB72-gallery","DB72-yard"]],
 "waska10":[["D7A6"],[332,-206],["D7A6-gallery","D7A6-yard"]],
 "waska12":[["DB73"],[343,-202],["DB73-gallery","DB73-yard"]],
 "waska14":[["DB74"],[356,-195],["DB74-gallery","DB74-yard"]],
 "weks17":[["DC35"],[387,-97],["DC35-street","DC35-sign","DC35-roof"]],
 "weksjoin":[["DC35","DC36"],[384,-102],["DC36-corner","DC36-side","DC36-awning","DC36-lamp","DC35-street","DC35-sign","DC35-roof","DC35-join"]],
 "weks19":[["DC36"],[385,-108],["DC36-corner","DC36-side","DC36-awning","DC36-lamp"]],
 "stylframe":[["DCF6"],[367,-138],["DCF6-street","DCF6-upper"]],
 "florenceroof":[["DD16","E091","E092"],[369,-151],["DD16-street","DD16-roof","DD16-join","DD16-portal","DD16-sign"]],
 "florencejoin":[["DD16","E091","E092"],[369,-151],["DD16-sign","DD16-portal","DD16-street","DD16-roof","DD16-north","E091-front","E091-grille","E091-arch","E091-return","E091-roof","DD16-join"]],
 "gable12":[["E08F"],[335,-158],["E08F-bima","E08F-stair","E08F-grille","E08F-north","E08F-roof","E08F-front","E08F-entry","E08F-lane","E08F-gallery","E08F-view","E08F-eaves","E08F-back"]],
 "lanepair":[["E08F","E090"],[349,-163],["E090-wing","E090-gable","E090-alley","E090-join","E090-path","E08F-side","E090-plaque","E090-west","E08F-gallery"]],
 "innroof":[["E090"],[353,-161],["E090-join","E090-gable","E090-wing"]],
 "weks46":[["DCF4","DCF5"],[346,-98],["DCF5-party","DCF4-shutters","DCF4-front","DCF5-front","DCF4-lane","DCF4-loft","DCF5-tile","DCF4-cross","DCF5-glass","DCF5-east","DCF5-stara","DCF5-gable"]],
 "weks4":[["DCF5"],[337,-99],["DCF5-front","DCF5-west","DCF5-east","DCF5-arch","DCF5-door","DCF5-party","DCF5-upper","DCF5-tile","DCF5-westwall","DCF5-back","DCF5-glass","DCF5-planks","DCF5-stara","DCF5-gable","DCF5-service"]],
 "weks6":[["DCF4"],[355,-103],["DCF4-front","DCF4-pyza","DCF4-door","DCF4-shutters","DCF4-corner","DCF4-gable","DCF4-end","DCF4-lane","DCF4-loft","DCF4-tile","DCF4-yard","DCF4-steps","DCF4-numeral","DCF4-counter","DCF4-menu","DCF4-north","DCF4-roof","DCF4-cross"]],
 "tickets":[["DC94"],[394,-108],["DC94-frontage","DC94-ticket","DC94-shade","DC94-entry","DC94-stairs","DC94-handrail","DC94-upper","DC94-east","DC94-west","DC94-back","DC94-attic","DC94-threshold","DC94-day","DC94-crest"]],
 "bp5":[["E094"],[405,-105],["E094-north","E094-shop","E094-angle","E094-szeroka","E094-cross","E094-gable","E094-passage","E094-rear","E094-top","E094-cornice","E094-west","E094-long","E094-door","E094-plate","E094-gate","E094-local","E094-relief","E094-dish","E094-yard","E094-return"]],
 "hotel":[["E6DF"],[391,-87],["E6DF-west","E6DF-entry","E6DF-south","E6DF-link","E6DF-planters","E6DF-lettering","E6DF-sign","E6DF-step","E6DF-shop","E6DF-dormer","E6DF-gable","E6DF-east","E6DF-roof","E6DF-full","E6DF-facade","E6DF-portal","E6DF-annex","E6DF-windows","E6DF-return","E6DF-upright"]],
 "gate17":[["DCF7"],[352,-135],["DCF7-east","DCF7-gate","DCF7-centre","DCF7-shop","DCF7-west","DCF7-north","DCF7-crest","DCF7-roof","DCF7-arch","DCF7-wing","DCF7-rear","DCF7-oblique","DCF7-yard","DCF7-yardroof"]],
 "heritage":[["E08D"],[311,-158],["E08D-heritage","E08D-side","E08D-wall","E08D-sign","E08D-front","E08D-entry","E08D-shutters","E08D-street","E08D-roof","E08D-plaque","E08D-terrace","E08D-north","E08D-centre","E08D-steps","E08D-plinth","E08D-landing","E08D-overhead"]],
 "inn":[["E090"],[360,-151],["E090-doors","E090-hinges","E090-plaque","E090-front","E090-roof","E090-west"]],
 "florence":[["DD16","E091"],[369,-151],["DD16-sign","DD16-portal","DD16-street","DD16-roof","DD16-north","E091-front","E091-grille","E091-arch","E091-return","E091-roof"]],
 "styl":[["DCF6"],[367,-138],["DCF6-shop","DCF6-entry","DCF6-street","DCF6-upper","DCF6-north"]],
 "styljoin":[["DCF6","DCF3"],[367,-138],["DCF6-shop","DCF6-entry","DCF6-street","DCF6-upper","DCF6-north","DCF6-drain","DCF6-walk"]],
 "kreta10":[["DCF3"],[365,-120],["DCF3-east","DCF3-door","DCF3-corner","DCF3-red","DCF3-south","DCF3-upper","DCF3-steps"]],
 "garden":[["E092","BP4"],[384,-136],["E092-gable","E092-street","E092-entry","E092-side","E092-plan","E092-garden","E092-leaf","E092-bench","E092-gate","BP4-west","E092-summer"]],
 "z22":[["E092"],[381,-135],["E092-upper","E092-portal","E092-plaster","E092-entry","E092-gate"]],
 "bp4west":[["BP4"],[399,-134],["BP4-west","BP4-roof","BP4-door","BP4-walk","BP4-lamps"]],
 "bp4join":[["E092","E093","BP4"],[396,-143],["BP4-arch","BP4-plan","BP4-yard","BP4-bend","BP4-corner"]],
 "bp4":[["BP4"],[399,-134],["BP4-corner","BP4-front","BP4-plan","BP4-clock","BP4-east","BP4-door"]],
 "dac2gate":[["DAC2"],[298,-247],["DAC2-gate","DAC2-corner"]],
 "dac2roof":[["DAC2"],[298,-247],["DAC2-walowa","DAC2-corner","DAC2-dormer"]],
 "dac2front":[["DAC2"],[298,-247],["DAC2-walowa","DAC2-gate","DAC2-corner"]],
 "dac2":[["DAC2"],[298,-247],["DAC2-walowa","DAC2-gate","DAC2-corner","DAC2-rail","DAC2-dormer"]],
 "dbabsign":[["DBAB"],[270,-228],["DBAB-sign","DBAB-cassette"]],
 "dbab":[["DBAB"],[270,-228],["DBAB-front", "DBAB-left", "DBAB-walowa", "DBAB-return", "DBAB-oriel"]],
 "roof47":[["E093"],[394,-165],["E093-square","E093-right","E093-eaves","E093-front"]],
 "shop47":[["E093"],[399,-164],["E093-front", "E093-right", "E093-detail"]],
 "lwshop":[["twL02"],[434,-140],["twL02-front","twL02-shop"]],
 "lwfront":[["twL02"],[434,-140],["twL02-front", "twL02-left", "twL02-detail"]],
 "db74":[["DB74"],[361,-201],["DB74-front","DB74-door","DB74-east","DB74-forteczna","DB74-west-lower","DB74-west-upper"]],
 "dd15":[["DD15"],[378,-209],["DD15-end","DD15-chamfer"]],
 "e093":[["E093"],[392,-170],["E093-square"]],
 "twL02":[["twL02"],[420,-163],["twL02-hip","twL02-pitch","twL02-junction-east","twL02-walowa"]],
 "corner":[["E093","twL02"],[407,-163],["E093-square","twL02-hip","twL02-pitch","twL02-junction-east","twL02-walowa","walowa-turn","walowa-exit"]],
 "walowa":[["DB74","DD15"],[372,-202],["DB74-front","DB74-door","DB74-east","DB74-forteczna","DB74-west-lower","DB74-west-upper","DD15-end","DD15-chamfer"]],
 "square":[["DB74","DD15","E090","E091","E093","twL02"],[383,-183],["E093-square","square-west","square-east","square-wall","square-overview"]],
 "street":[["DB74","DD15","E090","E091","E093","twL02"],[383,-183],["E093-square","square-west","square-east","square-wall","square-overview","DB74-front","DB74-door","DB74-east","DB74-forteczna","DB74-west-lower","DB74-west-upper","DD15-end","DD15-chamfer","twL02-hip","twL02-pitch","twL02-junction-east","twL02-walowa","walowa-turn","walowa-exit"]]
}
var scene
var surface
var views=[]
var group_name
var folder
var deadline

func _ready():
 if OS.get_environment("TW660_ISOLATED")!="1" or not "--spot660" in OS.get_cmdline_user_args():
  get_tree().quit(2)
  return
 deadline=get_tree().create_timer(45.)
 deadline.timeout.connect(func():get_tree().quit(2))
 call_deferred("start")

func start():
 group_name=""
 for arg in OS.get_cmdline_user_args():
  if arg.begins_with("--area="):group_name=arg.trim_prefix("--area=")
 if not SCOPES.has(group_name):
  get_tree().quit(2)
  return
 var lines=FileAccess.get_file_as_string("res://v660/views.gd").split("\n")
 var targets=SCOPES[group_name][0]
 var ids=SCOPES[group_name][2]
 for id in ids:
  if id=="E092-summer":
   views.append([id,378.908,5.057,-130.336,381.902,6.12,-124.03,76.])
   continue
  if id=="BP4-arch":
   views.append([id,386.45,4.914,-118.763,391.429,5.476,-124.47,66.])
   continue
  if id=="BP4-yard":
   views.append([id,415.36,4.34,-144.053,400.98,7.667,-153.18,65.])
   continue
  if id=="BP4-bend":
   views.append([id,390.495,5.244,-119.398,383.0,6.853,-129.712,73.])
   continue
  if id=="BP4-clock":
   views.append([id,400.5,5.75,-119.738,403.58,8.665,-127.287,65.])
   continue
  if id=="BP4-east":
   views.append([id,416.663,5.18,-144.564,409.8,9.24,-134.603,78.])
   continue
  if group_name.begins_with("dac2"):
   for pose in GOLD:
    if pose[0]==id:views.append(pose)
   continue
  if group_name.begins_with("dbab"):
   for pose in RYBNA29:
    if pose[0]==id:views.append(pose)
   continue
  if group_name=="roof47" and id=="E093-eaves":
   views.append(["E093-eaves",411.4,10.43,-177.15,398.4,13.42,-168.15,52.])
   continue
  if group_name in ["shop47","roof47"] and id!="E093-square":
   for pose in SHOP47:
    if pose[0]==id:views.append(pose)
   continue
  if group_name in ["lwfront","lwshop"]:
   for pose in LW_FRONT:
    if pose[0]==id:views.append(pose)
   continue
  for line in lines:
   if not line.strip_edges().begins_with("[\""+id+"\","):continue
   var row=JSON.parse_string(line.strip_edges().trim_suffix(",").trim_suffix("]:"))
   if row is Array and row.size()==8:views.append(row)
 if views.size()!=ids.size():
  push_error("Missing or repeated local camera")
  get_tree().quit(2)
  return
 print("TW_SPOT begin ",group_name," ",Time.get_ticks_msec())
 surface=SubViewport.new()
 surface.size=Vector2i(1280,720)
 surface.own_world_3d=true
 surface.render_target_update_mode=SubViewport.UPDATE_DISABLED
 add_child(surface)
 scene=preload("res://v660/district.gd").new()
 surface.add_child(scene)
 scene.set_process(false)
 terrain_and_finishes(scene)
 var measure_entries=group_name in ["weks46","weks4","weks6","tickets","bp5","hotel","gate17","heritage","gable12","inn","innroof","lanepair"] or "DD16" in targets or "DCF6" in targets or "DC35" in targets or "DC36" in targets
 if measure_entries:scene.measuring=true
 var built=[]
 for row in JSON.parse_string(FileAccess.get_file_as_string("res://v660/blocks.json")):
  var bend=group_name=="gate17" and row[0]=="DCF3"
  if bend or (group_name.begins_with("waska") and "DB72" in targets and row[0]=="DC5F"):
   # Only the collision faces along the walk, never the entire neighbour.
   var body=StaticBody3D.new()
   body.name="Lot_"+row[0]
   var faces=PackedVector3Array()
   for i in ([7] if bend else [4,5]):
    var a=Vector3(row[1][i-1][0],1.,row[1][i-1][1])
    var b=Vector3(row[1][i][0],1.,row[1][i][1])
    var h=Vector3.UP*(row[2]+row[8][i]-1.)
    faces.append_array(PackedVector3Array([a,b,b+h,a,b+h,a+h]))
   var corner_shape=CollisionShape3D.new()
   corner_shape.shape=ConcavePolygonShape3D.new()
   corner_shape.shape.backface_collision=true
   corner_shape.shape.set_faces(faces)
   body.add_child(corner_shape)
   scene.add_child(body)
  if row[0] not in targets:continue
  if row[0]=="E7C8":preload("res://v660/bima.gd").new().build(scene)
  else:scene.block(row)
  built.append(row[0])
 if "E092" in targets and not original22():
  push_error("Incomplete E092 surface or overlap with DD16")
  get_tree().quit(2)
  return
 if group_name in ["roof47","bp4join"]:
  if not survey_fragment(true) or not scene.has_node("E093_Gutters") or not scene.has_node("E093_South"):
   push_error("Missing preserved E093 roof or gutters")
   get_tree().quit(2)
   return
 if "DAC2" in targets:
  for pair in JSON.parse_string(FileAccess.get_file_as_string("res://v660/infill.json")):
   if pair[0][0]!="DAC2":continue
   if not survey_fragment():
    push_error("No original street wall")
    get_tree().quit(2)
    return
   await preload("res://v660/infill.gd").build_rows(scene,[pair])
   built.append("DAC2")
 if "BP4" in targets:
  preload("res://v660/pilznenska4.gd").new().build(scene)
  built.append("BP4")
 var initial_doors=0
 if "twL02" in targets:
  for row in JSON.parse_string(FileAccess.get_file_as_string("res://v660/eastern.json")):
   if row[0]!="twL02":continue
   corner(scene,row)
   initial_doors=scene.entrance_points.get("twL02",[]).size()
   built.append(row[0])
 await scene.finish_joinery()
 if group_name=="weks4":
  if not slopes(["DCF5"]):
   push_error("No Wekslarska 4 roof")
   get_tree().quit(2)
   return
 if group_name in ["weks4","weks46"]:
  preload("res://v660/wekslarska4.gd").new().install(scene)
 if group_name in ["weks6","weks46"]:
  if not slopes(targets):
   push_error("No Wekslarska 6 roof")
   get_tree().quit(2)
   return
  preload("res://v660/wekslarska6.gd").new().install(scene)
 if group_name=="tickets":
  if not slopes(["DC94"]):
   push_error("No Pilznenska 3 roof")
   get_tree().quit(2)
   return
  preload("res://v660/pilznenska3.gd").new().install(scene)
 if group_name=="bp5":
  if not slopes(["E094"]):
   push_error("No Pilznenska 5 roof")
   get_tree().quit(2)
   return
  preload("res://v660/pilznenska5.gd").new().install(scene)
 if group_name=="hotel":
  if not slopes(["E6DF"]):
   push_error("No Zakatna 19 roof")
   get_tree().quit(2)
   return
  preload("res://v660/zakatna19.gd").new().install(scene)
 if group_name=="gate17":
  if not slopes(["DCF7"]):
   push_error("No Zydowska 17 roof")
   get_tree().quit(2)
   return
  preload("res://v660/zydowska17.gd").new().build(scene)
 if group_name=="heritage":
  if not slopes(["E08D"]):
   push_error("No Zydowska 8 roof")
   get_tree().quit(2)
   return
  preload("res://v660/zydowska8.gd").new().build(scene)
 if group_name in ["gable12","lanepair"]:
  if not slopes(["E08F"]):
   push_error("No Zydowska 12 roof")
   get_tree().quit(2)
   return
  preload("res://v660/zydowska12.gd").new().build(scene)
 if group_name in ["inn","innroof","lanepair"]:
  if not slopes(["E090"]):
   push_error("Missing roof at Zydowska 16")
   get_tree().quit(2)
   return
  preload("res://v660/zydowska16.gd").new().build(scene)
 if "DD16" in targets:
  if not slopes(["DD16","E091"]):
   push_error("Missing roof at PTTK")
   get_tree().quit(2)
   return
  preload("res://v660/florence.gd").new().build(scene)
 if "DC35" in targets:
  if not slopes(targets):
   push_error("Missing Wekslarska roof")
   get_tree().quit(2)
   return
  preload("res://v660/wekslarska17.gd").new().build(scene)
 if "DC36" in targets:preload("res://v660/wekslarska19.gd").new().build(scene)
 if "DCF6" in targets:preload("res://v660/zydowska19.gd").new().build(scene)
 if "DCF3" in targets:preload("res://v660/kreta10.gd").new().build(scene)
 if "E092" in targets:preload("res://v660/ogrod22.gd").new().build(scene,"DD16" in targets)
 if "DAC2" in targets:
  load("res://v660/gold.gd").new().local_offices(scene)
  if not scene.has_node("Goldhammera1_DAC2") or not scene.has_node("Lot_DAC2/Envelope") or scene.has_node("Walowa26_D64A"):
   push_error("Invalid isolated DAC2 envelope")
   get_tree().quit(2)
   return
 # Three front entrances plus a fourth door in the chamfer for DD15.
 var expected_doors={"DB74":3,"DD15":4}
 var initial={}
 for key in expected_doors:initial[key]=scene.entrance_points.get(key,[]).size()
 if group_name.begins_with("waska"):
  if not slopes(targets):
   push_error("No original roof above Waska")
   get_tree().quit(2)
   return
  preload("res://v660/waska.gd").new().build(scene,targets)
  expected_doors.erase("DB74")
 elif "DB74" in targets or "DD15" in targets:
  var east=preload("res://v660/walowa_east.gd").new()
  east.prepare_facade(scene)
  if "DD15" in targets:east.hungarian_square()
  if "DB74" in targets:
   var south=preload("res://v660/walowa_south.gd").new()
   south.prepare_facade(east)
   south.forteczna()
  for detail in east.merchandise.bake().values():
   if detail.get_surface_count():
    preload("res://v660/models.gd")._add(scene,"shell",detail,87.)
 if group_name in ["square","street"]:
  preload("res://v660/hungarian_square.gd").new().build(scene)
 scene.flush()
 for key in targets:
  var lot=scene.get_node_or_null("Lot_"+key)
  if built.count(key)!=1 or not lot or not lot.get_child_count():
   push_error("Missing lot "+key)
   get_tree().quit(2)
   return
  if expected_doors.has(key) and scene.entrance_points.get(key,[]).size()-initial[key]!=expected_doors[key]:
   push_error("Invalid door count "+key+" "+str(scene.entrance_points.get(key,[]).size()-initial[key]))
   get_tree().quit(2)
   return
 if group_name.begins_with("dac2"):
  if not await check_dac2():
   push_error("DAC2 doorway collision mismatch")
   get_tree().quit(2)
   return
 if "DBAB" in targets:
  if not await check_rybna():
   push_error("DBAB door or slope mismatch")
   get_tree().quit(2)
   return
  for name in ["RybnaCurve","RybnaCartouche","WalowaDisplay","DBAB_Oriel"]:
   if not scene.has_node(name):
    push_error("Missing component "+name)
    get_tree().quit(2)
    return
 if "E093" in targets and (not scene.has_node("E093_Finish") or not scene.has_node("E093_Hedge")):
  push_error("Missing E093 finish or hedge")
  get_tree().quit(2)
  return
 if "twL02" in targets and (not scene.has_node("Lwowska_twL02") or initial_doors!=8):
  push_error("Missing Lwowska corner frontage")
  get_tree().quit(2)
  return
 if group_name in ["lwfront","lwshop"]:
  var valid=await check_lwfront()
  if not valid:
   push_error("Frontage approach or collision mismatch")
   get_tree().quit(2)
   return
 if group_name.begins_with("waska"):
  await get_tree().physics_frame
  await get_tree().physics_frame
  if not preload("res://v660/waska.gd").probes(scene.get_world_3d().direct_space_state,targets):
   push_error("Waska approach")
   get_tree().quit(2)
   return
 if "E7C8" in targets:
  await get_tree().physics_frame
  await get_tree().physics_frame
  if not preload("res://v660/bima_court.gd").probes(scene.get_world_3d().direct_space_state):
   push_error("Bima courtyard")
   get_tree().quit(2)
   return
 if measure_entries:
  await get_tree().physics_frame
  await get_tree().physics_frame
  preload("res://v660/inspect.gd").check_thresholds(surface,scene.get_world_3d().direct_space_state,scene)
 if "DC35" in targets:
  await get_tree().physics_frame
  await get_tree().physics_frame
  if not preload("res://v660/wekslarska17.gd").probes(scene.get_world_3d().direct_space_state):
   push_error("Wekslarska 17 pavement")
   get_tree().quit(2)
   return
 if "DC36" in targets:
  await get_tree().physics_frame
  await get_tree().physics_frame
  if not preload("res://v660/wekslarska19.gd").probes(scene.get_world_3d().direct_space_state):
   push_error("Wekslarska 19 pavement")
   get_tree().quit(2)
   return
 if group_name in ["weks4","weks46"]:
  if not preload("res://v660/wekslarska4.gd").probes(scene.get_world_3d().direct_space_state):
   push_error("Wekslarska 4 pavement")
   get_tree().quit(2)
   return
 if group_name in ["weks6","weks46"]:
  if not preload("res://v660/wekslarska6.gd").probes(scene.get_world_3d().direct_space_state):
   push_error("Wekslarska 6 pavement")
   get_tree().quit(2)
   return
 if group_name=="tickets":
  if not preload("res://v660/pilznenska3.gd").probes(scene.get_world_3d().direct_space_state):
   push_error("Pilznenska 3 pavement")
   get_tree().quit(2)
   return
 if group_name=="bp5":
  if not preload("res://v660/pilznenska5.gd").probes(scene.get_world_3d().direct_space_state):
   push_error("Pilznenska 5 pavement")
   get_tree().quit(2)
   return
 if group_name=="hotel":
  if not preload("res://v660/zakatna19.gd").probes(scene.get_world_3d().direct_space_state):
   push_error("Zakatna 19 access")
   get_tree().quit(2)
   return
 if group_name=="gate17":
  if not preload("res://v660/zydowska17.gd").probes(scene.get_world_3d().direct_space_state):
   push_error("Zydowska 17 access")
   get_tree().quit(2)
   return
 if group_name=="heritage":
  if not preload("res://v660/rybny.gd").probes(scene.get_world_3d().direct_space_state):
   push_error("Zydowska 8 access")
   get_tree().quit(2)
   return
 if group_name in ["gable12","lanepair"]:
  if not preload("res://v660/zydowska12.gd").probes(scene.get_world_3d().direct_space_state):
   push_error("Zydowska 12 access")
   get_tree().quit(2)
   return
 if group_name in ["inn","innroof","lanepair"]:
  if not preload("res://v660/zydowska16.gd").probes(scene.get_world_3d().direct_space_state):
   push_error("Zydowska 16 access")
   get_tree().quit(2)
   return
  if not preload("res://v660/skwer.gd").probes(scene.get_world_3d().direct_space_state):
   push_error("Skwer Starej Synagogi")
   get_tree().quit(2)
   return
 if "DD16" in targets:
  if not preload("res://v660/florence.gd").probes(scene.get_world_3d().direct_space_state):
   push_error("Zydowska 18-20")
   get_tree().quit(2)
   return
 if "DCF6" in targets:
  if not preload("res://v660/zydowska19.gd").probes(scene.get_world_3d().direct_space_state):
   push_error("Zydowska 19 access")
   get_tree().quit(2)
   return
 if "DCF3" in targets:
  await get_tree().physics_frame
  await get_tree().physics_frame
  if not preload("res://v660/kreta10.gd").probes(scene.get_world_3d().direct_space_state):
   push_error("Kręta 10 thresholds")
   get_tree().quit(2)
   return
 if "E092" in targets and "DD16" not in targets:
  await get_tree().physics_frame
  await get_tree().physics_frame
  if not preload("res://v660/ogrod22.gd").probes(scene.get_world_3d().direct_space_state):
   push_error("Garden access or frontage failed")
   get_tree().quit(2)
   return
 if "BP4" in targets:
  await get_tree().physics_frame
  await get_tree().physics_frame
  if not scene.has_node("BP4_Sundial") or not preload("res://v660/pilznenska4.gd").probes(scene.get_world_3d().direct_space_state):
   push_error("BP4 threshold or yard inaccessible")
   get_tree().quit(2)
   return
 if group_name in ["shop47","roof47"]:
  var checked=await check_steps47()
  if not checked:
   push_error("E093 step or door collision")
   get_tree().quit(2)
   return
 print("TW_SPOT built ",JSON.stringify(built)," ",Time.get_ticks_msec())
 if DisplayServer.get_name()=="headless":
  print("TW_SPOT geometry only ",views.size())
  get_tree().quit(0)
  return
 folder=OS.get_executable_path().get_base_dir().path_join("spot-"+group_name)
 if DirAccess.dir_exists_absolute(folder) or DirAccess.make_dir_absolute(folder)!=OK:
  get_tree().quit(2)
  return
 await capture()

# Verify actual collision planes and the floor of the recess before
# spending a GPU ticket. Short local terrain excludes the north end.
func check_lwfront():
 await get_tree().physics_frame
 await get_tree().physics_frame
 var space=scene.get_world_3d().direct_space_state
 if not space:
  push_error("Local physics world unavailable")
  return false
 var a=Vector3(424.87,0.,-137.32)
 var along=Vector3(17.95,0.,-5.69).normalized()
 var normal=along.cross(Vector3.UP)
 var samples=[]
 for item in scene.entrance_points["twL02"]:
  if item[1].dot(normal)<.999:continue
  var foot=item[0]-Vector3.UP*item[3]*.5
  for stride in [.46,.85,1.22]:
   var start=foot+normal*stride
   var back=space.intersect_ray(PhysicsRayQueryParameters3D.create(start+Vector3.UP*1.1,foot-normal*.24+Vector3.UP*1.1,1))
   var support=space.intersect_ray(PhysicsRayQueryParameters3D.create(start+Vector3.UP*.61,start-Vector3.UP*2.,1))
   if back.is_empty() or support.is_empty():
    push_error("Unsupported frontage "+str(start))
    return false
   var miss=back.position.distance_to(foot+Vector3.UP*1.1)
   var rise=foot.y-support.position.y
   samples.append([(foot-a).dot(along),(foot-a).dot(normal),stride,rise,miss])
 print("TW_LW_APPROACH ",JSON.stringify(samples))
 return samples.size()==9 and samples.all(func(v):return absf(v[3])<.2 and v[4]<.01)

# Read the survey resource as data, never instantiate the city. Keep
# only the door recess or the eight triangles of the E093 roof.
func survey_fragment(gable=false):
 var packed=load("res://world/district.glb")
 if not packed:return false
 var state=packed.get_state()
 var city=Node3D.new()
 city.name="City"
 surface.add_child(city)
 var transforms={}
 var found=0
 var center=Vector3(299.44,5.86,-244.455)
 var along=Vector3(3.8,0.,.51).normalized()
 var plane=along.cross(Vector3.UP)
 var at=Transform3D(Basis(along,Vector3.UP,plane),center).affine_inverse()
 var bounds=AABB(Vector3(-1.22,-1.7,-.97),Vector3(2.44,3.54,1.43))
 if gable:
  center=Vector3(393.596,14.18,-162.515)
  along=Vector3(-15.55,0.,5.82).normalized()
  plane=along.cross(Vector3.UP)
  at=Transform3D(Basis(along,Vector3.UP,plane),center).affine_inverse()
  bounds=AABB(Vector3(-8.63,-3.22,-5.85),Vector3(17.26,9.37,11.76))
 for i in state.get_node_count():
  var pose=Transform3D.IDENTITY
  var mesh=null
  for j in state.get_node_property_count(i):
   var key=state.get_node_property_name(i,j)
   if key=="transform":pose=state.get_node_property_value(i,j)
   if key=="mesh":mesh=state.get_node_property_value(i,j)
  if i>0:pose=transforms.get(state.get_node_path(i,true),Transform3D.IDENTITY)*pose
  transforms[state.get_node_path(i)]=pose
  if mesh==null or not str(state.get_node_name(i)).begins_with("Survey backdrop"):continue
  if not (at*pose*mesh.get_aabb()).intersects(bounds):continue
  var clip=SurfaceTool.new()
  clip.begin(Mesh.PRIMITIVE_TRIANGLES)
  var count=0
  var pts=mesh.get_faces()
  for k in range(0,pts.size(),3):
   var a=pose*pts[k]
   var b=pose*pts[k+1]
   var c=pose*pts[k+2]
   var tri=AABB(at*a,Vector3.ZERO).expand(at*b).expand(at*c).grow(.001)
   if not tri.intersects(bounds):continue
   if gable:
    if not bounds.has_point(at*a) or not bounds.has_point(at*b) or not bounds.has_point(at*c):continue
    plane=(c-a).cross(b-a).normalized()
    if plane.y<-.01:plane=-plane
    if count<24:print("TW_47_TILE ",a," ",b," ",c)
   elif count<12:print("TW_GATE_SOURCE ",state.get_node_name(i)," ",a," ",b," ",c)
   for p in [a,b,c]:
    clip.set_normal(plane)
    clip.add_vertex(p)
   count+=1
  if not count:continue
  var node=MeshInstance3D.new()
  node.name=state.get_node_name(i)
  node.mesh=clip.commit()
  node.mesh.surface_set_material(0,scene.material("b2a7a3",.86) if gable else scene.plaster)
  city.add_child(node)
  found+=count
 if gable:
  print("TW_47_TILE_COUNT ",found)
  return found==8
 print("TW_GATE_LEGACY ",found)
 if found!=3:return false
 preload("res://v660/rebase.gd").trim(scene,[])
 for original in city.get_children():
  var pts=original.mesh.get_faces()
  for k in range(0,pts.size(),3):
   if (pts[k+1]-pts[k]).cross(pts[k+2]-pts[k]).length_squared()>.00001:return false
 print("TW_GATE_CLEARED ",found)
 return true

# Read only the original faces of No.22. The adjoining party wall
# has the same plan coordinates but its bottom vertices are 9 cm lower.
# Extract the original slopes above the galleries, without creating any other lots.
func slopes(targets):
 var ring={}
 var counts={}
 for row in JSON.parse_string(FileAccess.get_file_as_string("res://v660/blocks.json")):
  if row[0] not in targets:continue
  var poly=PackedVector2Array()
  for v in row[1]:poly.append(Vector2(v[0],v[1]))
  ring[row[0]]=poly
  counts[row[0]]=0
 var state=load("res://world/district.glb").get_state()
 var poses={}
 var box=AABB(Vector3(309.,11.69,-225.),Vector3(61.,11.,36.))
 var weks="DC35" in targets
 var arch="DCF5" in targets or "DCF4" in targets or "DC94" in targets or "E094" in targets or "E6DF" in targets or "DCF7" in targets or "E08D" in targets or "E08F" in targets or "DD16" in targets or "E090" in targets
 if arch:box=AABB(Vector3(360.,7.14,-172.),Vector3(26.,10.,27.))
 if "E090" in targets:box=AABB(Vector3(351.,11.18,-186.),Vector3(14.,11.,37.))
 if "E08F" in targets:box=AABB(Vector3(332.,14.61,-172.),Vector3(16.,10.,25.))
 if "DCF5" in targets:box=AABB(Vector3(324.,9.45,-117.),Vector3(26.,15.,35.))
 if "DCF4" in targets:box=AABB(Vector3(339.,9.45,-118.),Vector3(32.,15.,32.))
 if "DCF4" in targets and "DCF5" in targets:box=AABB(Vector3(324.,9.45,-118.),Vector3(47.,15.,36.))
 if "DC94" in targets:box=AABB(Vector3(388.,10.15,-117.),Vector3(12.,14.,18.))
 if "E094" in targets:box=AABB(Vector3(392.,10.15,-120.),Vector3(25.,14.,34.))
 if "E6DF" in targets:box=AABB(Vector3(384.,9.11,-96.),Vector3(13.,12.,16.))
 if "DCF7" in targets:box=AABB(Vector3(341.,10.21,-147.),Vector3(23.,13.,25.))
 if "E08D" in targets:box=AABB(Vector3(298.,10.21,-174.),Vector3(20.,12.,32.))
 if weks:box=AABB(Vector3(380.,11.96,-116.),Vector3(15.,10.,25.))
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in state.get_node_count():
  var pose=Transform3D.IDENTITY
  var m=null
  for j in state.get_node_property_count(i):
   var key=state.get_node_property_name(i,j)
   if key=="transform":pose=state.get_node_property_value(i,j)
   if key=="mesh":m=state.get_node_property_value(i,j)
  if i>0:pose=poses.get(state.get_node_path(i,true),Transform3D.IDENTITY)*pose
  poses[state.get_node_path(i)]=pose
  if not m or not str(state.get_node_name(i)).begins_with("Survey backdrop"):continue
  if not box.intersects(pose*m.get_aabb()):continue
  var pts=m.get_faces()
  for k in range(0,pts.size(),3):
   var a=pose*pts[k]
   if not box.has_point(a):continue
   var b=pose*pts[k+1]
   var c=pose*pts[k+2]
   if not box.has_point(b) or not box.has_point(c):continue
   var normal=(c-a).cross(b-a).normalized()
   if absf(normal.y)<.02:continue
   var mid=Vector2(a.x+b.x+c.x,a.z+b.z+c.z)/3.
   for id in targets:
    if not Geometry2D.is_point_in_polygon(mid,ring[id]):continue
    var floors={"DC35":12.44,"DC36":15.22,"E091":11.03,"DD16":7.21,"E090":11.59,"E08F":15.16,"E08D":10.63,"DCF7":10.47,"E6DF":9.21,"E094":11.44,"DC94":11.28,"DCF4":10.44,"DCF5":10.44}
    var eave=floors[id] if floors.has(id) else preload("res://v660/waska.gd").LOTS[id][4]
    if minf(a.y,minf(b.y,c.y))<eave-.061:continue
    for p in [a,b,c]:
     st.set_normal(normal if normal.y>=0. else -normal)
     st.add_vertex(p)
    counts[id]+=1
    print("TW_ARCH_SLOPE " if arch else ("TW_17_SLOPE " if weks else "TW_WASKA_SLOPE "),id," ",a," ",b," ",c)
    break
 print("TW_ARCH_SLOPES " if arch else ("TW_17_SLOPES " if weks else "TW_WASKA_SLOPES "),JSON.stringify(counts))
 if counts.size()!=targets.size() or 0 in counts.values():return false
 var node=MeshInstance3D.new()
 node.name="Arch_Survey" if arch else ("Weks_Survey" if weks else "Waska_Survey")
 node.mesh=st.commit()
 node.material_override=scene.material("9e9691",.893)
 node.material_override.cull_mode=BaseMaterial3D.CULL_DISABLED
 scene.add_child(node)
 return true

func original22():
 var data=JSON.parse_string(FileAccess.get_file_as_string("res://v660/blocks.json"))
 var ring=PackedVector2Array()
 for row in data:
  if row[0]=="E092":
   for v in row[1]:ring.append(Vector2(v[0],v[1]))
 var state=load("res://world/district.glb").get_state()
 var poses={}
 for i in state.get_node_count():
  var pose=Transform3D.IDENTITY
  var mesh
  for j in state.get_node_property_count(i):
   var key=state.get_node_property_name(i,j)
   if key=="transform":pose=state.get_node_property_value(i,j)
   if key=="mesh":mesh=state.get_node_property_value(i,j)
  if i>0:pose=poses.get(state.get_node_path(i,true),Transform3D.IDENTITY)*pose
  poses[state.get_node_path(i)]=pose
  if mesh==null or state.get_node_name(i)!="Survey backdrop 4 1":continue
  var keys={}
  var counts=[]
  for surface_id in [3,0]:
   var arrays=mesh.surface_get_arrays(surface_id)
   var pts=arrays[Mesh.ARRAY_VERTEX]
   var ids=arrays[Mesh.ARRAY_INDEX]
   if ids==null or ids.is_empty():ids=PackedInt32Array(range(pts.size()))
   var st=SurfaceTool.new()
   st.begin(Mesh.PRIMITIVE_TRIANGLES)
   var count=0
   for k in range(0,ids.size(),3):
    var corners=[]
    for j in 3:
     var p=pose*pts[ids[k+j]]
     var xz=Vector2(p.x,p.z)
     if surface_id==3:
      if p.y<13.2:break
      var inside=Geometry2D.is_point_in_polygon(xz,ring)
      if not inside:
       for n in ring.size():
        if Geometry2D.get_closest_point_to_segment(xz,ring[n-1],ring[n]).distance_to(xz)<.01:
         inside=true
         break
      if not inside:break
     elif not keys.has(Vector3i((p*100.).round())):break
     corners.append(p)
    if corners.size()!=3:continue
    var normal=(corners[2]-corners[0]).cross(corners[1]-corners[0]).normalized()
    if surface_id==3 and normal.y<0.:normal=-normal
    for p in corners:
     st.set_normal(normal)
     st.add_vertex(p)
     if surface_id==3:keys[Vector3i((p*100.).round())]=true
    if surface_id==3:print("TW_22_FACE ",corners)
    count+=1
   counts.append(count)
   if count==0:return false
   var tile=MeshInstance3D.new()
   tile.name="E092_Survey_"+str(surface_id)
   tile.mesh=st.commit()
   tile.material_override=scene.material("9d9490" if surface_id==3 else "e5d6ab",.912)
   scene.add_child(tile)
   if surface_id==3:
    for pt in ring:keys[Vector3i((Vector3(pt.x,2.1041,pt.y)*100.).round())]=true
  print("TW_22_LEGACY ",JSON.stringify([counts,keys.size()]))
  return counts==[22,42] and keys.size()==40
 return false

func check_dac2():
 await get_tree().physics_frame
 await get_tree().physics_frame
 var space=scene.get_world_3d().direct_space_state
 var samples=[]
 for item in scene.entrance_points.get("DAC2",[]):
  var n=item[1]
  var foot=item[0]-Vector3.UP*item[3]*.5
  var gate=n.z>.98
  if not gate and n.x>-.98:continue
  if not gate and absf(foot.z+257.2975)>.01:continue
  for stride in ([.46,.85,1.22,1.42,1.88,2.13] if gate else [.46,.85,1.22]):
   var u=foot+n*stride
   var back=space.intersect_ray(PhysicsRayQueryParameters3D.create(u+Vector3.UP*1.1,foot-n*.24+Vector3.UP*1.1,1))
   var support=space.intersect_ray(PhysicsRayQueryParameters3D.create(u+Vector3.UP*.61,u-Vector3.UP*2.,1))
   if support.is_empty() or back.is_empty():return false
   var height=foot.y-support.position.y
   samples.append([gate,stride,height,back.position.distance_to(foot+Vector3.UP*1.1)])
 print("TW_GOLD_STEPS ",JSON.stringify(samples))
 for row in samples:
  var expected=0. if not row[0] or row[1]<1.26 else (.146 if row[1]<1.58 else .292)
  if absf(row[2]-expected)>.07 or row[3]>.002:return false
 return samples.size()==9

func check_rybna():
 await get_tree().physics_frame
 await get_tree().physics_frame
 var space=scene.get_world_3d().direct_space_state
 var samples=[]
 var ring=[]
 for row in JSON.parse_string(FileAccess.get_file_as_string("res://v660/blocks.json")):
  if row[0]=="DBAB":ring=row[1]
 for spec in [[1,2.308],[1,8.314],[7,1.973],[7,5.083],[7,8.243]]:
  var a=ring[spec[0]-1]
  var b=ring[spec[0]]
  var along=Vector3(b[0]-a[0],0.,b[1]-a[1]).normalized()
  var n=along.cross(Vector3.UP)
  var origin=Vector3(a[0],0.,a[1])+along*spec[1]
  var found=0
  for item in scene.entrance_points["DBAB"]:
   var foot=item[0]-Vector3.UP*item[3]*.5
   if item[1].dot(n)<.999 or (foot*Vector3(1.,0.,1.)).distance_to(origin)>.002:continue
   found+=1
   for stride in [.46,.85,1.22]:
    var p=foot+n*stride
    var back=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*1.1,foot-n*.24+Vector3.UP*1.1,1))
    var ground=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*.61,p-Vector3.UP*1.5,1))
    if back.is_empty() or ground.is_empty():return false
    samples.append([spec[0],spec[1],stride,foot.y-ground.position.y,back.position.distance_to(foot+Vector3.UP*1.1)])
  if found!=1:return false
 print("TW_29_APPROACH ",JSON.stringify(samples))
 return samples.size()==15 and samples.all(func(v):return absf(v[3])<.18 and v[4]<.002)

func check_steps47():
 await get_tree().physics_frame
 await get_tree().physics_frame
 var space=scene.get_world_3d().direct_space_state
 var samples=[]
 for item in scene.entrance_points["E093"]:
  var n=item[1]
  if n.x<.94 or n.z>-.30:continue
  var foot=item[0]-Vector3.UP*item[3]*.5
  var count=3 if foot.z> -168. else 1
  for i in count+1:
   var p=foot+n*(.141+.303*i)
   var support=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*.62,p-Vector3.UP*1.5,1))
   var back=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*1.1,foot-n*.2+Vector3.UP*1.1,1))
   if support.is_empty() or back.is_empty():return false
   samples.append([count,i,foot.y-support.position.y,back.position.distance_to(foot+Vector3.UP*1.1)])
 print("TW_47_STEPS ",JSON.stringify(samples))
 return samples.size()==6 and samples.all(func(v):return absf(v[2]-v[1]*.147)<.032 and v[3]<.002)

func terrain_and_finishes(d):
 var file=FileAccess.open("res://v660/terrain.bin",FileAccess.READ)
 var dims=file.get_buffer(16).to_int32_array()
 d.X=dims[0]
 d.Z=dims[1]
 d.W=dims[2]
 d.H=dims[3]
 d.data=file.get_buffer(file.get_length()-16).to_float32_array()
 var image=Image.create_from_data(512,512,false,Image.FORMAT_RGBA8,FileAccess.get_file_as_bytes("res://k63/powder.rgba"))
 image.generate_mipmaps()
 var powder=ImageTexture.create_from_image(image)
 d.a={"detail":{"fields":{"powder":powder}}}
 d.mat.shader=preload("res://v660/paving.gdshader")
 d.mat.set_shader_parameter("stone",preload("res://world/district_setts.jpg"))
 d.mat.set_shader_parameter("slabs",preload("res://world/district_walk41.jpg"))
 d.mat.set_shader_parameter("powder",powder)
 var saved={}
 if "E7C8" in SCOPES[group_name][0] or group_name=="heritage":
  # The bank cut is outside the preview. Require the court to remain
  # disjoint from all existing surveyed threshold corrections.
  for name in ["threshold_grades","tarnovia_bank"]:
   var records=JSON.parse_string(FileAccess.get_file_as_string("res://v660/"+name+".json"))
   for rows in (records.values() if records is Dictionary else [records]):
    for item in rows:
     if Rect2(310.,-198.,41.,32.).has_point(Vector2(item[0],item[1])):
      push_error("Court overlaps a threshold")
      get_tree().quit(2)
      return
  preload("res://v660/bima.gd").landing(d,saved)
 var center=SCOPES[group_name][1]
 var half=48 if SCOPES[group_name][0].size()>1 or group_name in ["twL02","heritage"] else 24
 for x in range(int(center[0])-d.X-half,int(center[0])-d.X+half,48):
  for z in range(int(center[1])-d.Z-half,int(center[1])-d.Z+half,48):d.terrain(x,z)
 for idx in saved:d.data[idx]=saved[idx]
 for warm in [false,true]:
  var pane=ShaderMaterial.new()
  pane.shader=preload("res://v660/panes.gdshader")
  pane.set_shader_parameter("powder",powder)
  pane.set_shader_parameter("warm",warm)
  d.panes.append(pane)
 d.glass=d.material("344858",.23,.29)
 d.lit=d.material("c19867",.29,.17)
 d.trim=d.material("d6c9b2",.84)
 d.plaster=d.material("ffffff",.83)
 d.plaster.normal_enabled=true
 d.plaster.normal_texture=preload("res://world/market_market60_mineral_normal.png")
 d.plaster.normal_scale=.25
 d.plaster.uv1_triplanar=true
 d.plaster.uv1_scale=Vector3.ONE*.55
 d.tile=d.material("714739",.78)
 d.metal=d.material("303c43",.49,.47)

func corner(d,row):
 var ring=PackedVector2Array()
 var grades=[]
 for p in row[1]:
  ring.append(Vector2(p[0],p[1]))
  grades.append(d.height(p[0],p[1]))
 grades.sort()
 row[2]=grades[grades.size()/2]
 d.block(row)
 preload("res://v660/lwowska_corner_roof.gd").new().build(d,ring,row[2]+row[3],row[4]-row[3],d.roof_material("a04832"))
 var street=preload("res://v660/lwowska.gd").new()
 street.d=d
 street.rng.seed=1878
 street.address=2
 street.ground=row[2]
 street.eave_y=row[2]+row[3]
 street.m.group="Lwowska_twL02"
 street.grades[street.m.group]=street.ground
 street.plane(ring[6],ring[5])
 street.corner_house()
 street.install_fronts()

func capture():
 var sky=Environment.new()
 sky.background_mode=Environment.BG_COLOR
 sky.background_color=Color("acc6de")
 sky.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 sky.ambient_light_color=Color("d4e4ff")
 sky.ambient_light_energy=.57
 sky.tonemap_mode=Environment.TONE_MAPPER_FILMIC
 surface.world_3d.environment=sky
 var sun=DirectionalLight3D.new()
 sun.light_color=Color("ffead5")
 sun.light_energy=1.09
 sun.shadow_enabled=true
 sun.directional_shadow_max_distance=94.
 surface.add_child(sun)
 sun.look_at(Vector3(.85,-1.,.51))
 var c=Camera3D.new()
 c.near=.066
 c.far=1400.
 surface.add_child(c)
 c.make_current()
 var panel=TextureRect.new()
 panel.texture=surface.get_texture()
 panel.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 add_child(panel)
 panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 for v in views:
  if v[0]=="E092-summer":
   for canopy in scene.canopies:canopy.show()
   scene.mat.set_shader_parameter("winter",false)
  c.position=Vector3(v[1],v[2],v[3])
  c.look_at(Vector3(v[4],v[5],v[6]))
  c.fov=v[7]
  c.reset_physics_interpolation()
  surface.render_target_update_mode=SubViewport.UPDATE_ONCE
  await RenderingServer.frame_post_draw
  var img=surface.get_texture().get_image()
  if not img or img.save_jpg(folder.path_join(v[0]+".jpg"),.95)!=OK:
   get_tree().quit(2)
   return
  print("TW_SPOT shot ",v[0]," ",Time.get_ticks_msec())
 print("TW_SPOT preview only ",views.size())
 get_tree().quit(0)
