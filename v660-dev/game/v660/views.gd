extends Node
const OPTIC_VIEWS=[
 ["E08B-public0",283.202,8.85,-132.83,282.593,12.24,-138.33,104],
 ["E08B-public1",290.245,8.23,-135.97,284.696,10.06,-138.65,79],
 ["E08B-public2",275.622,8.73,-132.536,281.412,10.43,-137.93,84],
]
const STARA_VIEWS=[
 ["DD17-public0",310.281,8.231,-144.08,311.583,11.316,-137.927,88],
 ["DD17-public1",308.306,7.903,-141.332,311.548,9.221,-137.96,80],
 ["DD17-public2",315.358,7.751,-141.121,312.02,9.453,-138.048,79],
 ["DD17-public3",311.639,7.832,-140.89,311.747,7.542,-137.98,68],
 ["DD17-public4",312.023,7.946,-142.263,311.683,9.444,-137.963,70],
 ["DD17-walk",310.741,8.88,-141.235,311.618,7.801,-137.936,69],
 ["DDE6-walk",305.789,8.85,-140.304,304.626,7.854,-136.453,69],
]
var qa
var c
var tree
var rng=RandomNumberGenerator.new()
func run(q,start:int,count:int):
 qa=q
 tree=qa.t
 await qa.hub.begin(0,0)
 qa.hub.ui.hide()
 qa.hub.ride.active=false
 qa.hub.a.walker.hide()
 c=Camera3D.new()
 c.near=.066
 c.far=1400.
 c.fov=74.
 tree.current_scene.add_child(c)
 c.make_current()
 # In-memory change after mobility tests. Do not write the player's
 # settings or alter the lighting of normal play.
 if "--survey-daylight" in OS.get_cmdline_user_args() and "--historic-physics" not in OS.get_cmdline_user_args():
  qa.hub.a.quick_dusk=false
  qa.hub.a.city.settings.values.time=1
  qa.hub.a.city.settings.values.season=0
  qa.hub.a.city.settings.values.weather=0
  qa.hub.a.city.apply(true)
  for settle in 12:await RenderingServer.frame_post_draw
 var rows=JSON.parse_string(FileAccess.get_file_as_string("res://v660/views.json"))
 var street_cameras=JSON.parse_string(FileAccess.get_file_as_string("res://v660/street_cameras.json"))
 var offsets=JSON.parse_string(FileAccess.get_file_as_string("res://v660/view_offsets.json")) if FileAccess.file_exists("res://v660/view_offsets.json") else {}
 if "--revisit" in OS.get_cmdline_user_args():
  var order=JSON.parse_string(FileAccess.get_file_as_string("res://v660/revisit.json"))
  var index={}
  for row in rows:index[row[0]]=row
  # The supplemental building has no row in the frozen 985-parcel survey.
  index["BP4"]=["BP4",402.456,-126.73,401.97,-119.27,17.74,15.1]
  if "--facades" in OS.get_cmdline_user_args():
   order=JSON.parse_string(FileAccess.get_file_as_string("res://v660/facade_review.json"))
  # Targeted retests use the normal cameras, survey IDs and telemetry.
  for flag in OS.get_cmdline_user_args():
   if flag.begins_with("--only="):
    order=Array(flag.trim_prefix("--only=").split(",",false))
    var unique={}
    for id in order:
     if not index.has(id) or unique.has(id):
      push_error("Unknown or repeated survey id "+id)
      tree.quit(1)
      return
     unique[id]=true
    if start!=0 or count!=order.size():
     push_error("Targeted view count mismatch")
     tree.quit(1)
     return
  rows=order.map(func(id):return index[id])
 var output=qa.dir+"/views"
 DirAccess.make_dir_recursive_absolute(output)
 var space=qa.hub.a.get_world_3d().direct_space_state
 var district=tree.current_scene.find_child("OldTownEast",true,false)
 # The dummy renderer has no post-draw signal. Use the same collision probes
 # as the historic camera run without reading MultiMesh transforms or images.
 if "--historic-physics" in OS.get_cmdline_user_args():
  await tree.physics_frame
  await tree.physics_frame
  historic_physics(district,space)
  qa.log.close()
  print("TW_HISTORIC_PHYSICS_END ",qa.bad)
  tree.quit(int(qa.bad>0))
  return
 # Read the actual rendered instances. The headless renderer returns
 # identity transforms for each MultiMesh instance.
 if "--revisit" in OS.get_cmdline_user_args():
  var batch=district.get_node("CarvedAttic")
  var stones=[]
  for i in batch.multimesh.instance_count:
   var pose=batch.global_transform*batch.multimesh.get_instance_transform(i)
   var radii=pose.basis.get_scale()
   stones.append([pose.origin.x,pose.origin.y,pose.origin.z,radii.x,radii.y,radii.z])
  print("TW660 attic stones ",JSON.stringify(stones))
  preload("res://v660/market_checks.gd").weather(district)
  preload("res://v660/inspect.gd").museum_fittings(district)
 var yards=preload("res://v660/yards.gd")
 if "--rider-views" in OS.get_cmdline_user_args():
  await preload("res://v660/rider_views.gd").run(qa,tree.current_scene.find_child("OldTownEast",true,false))
  return
 if "--weather-views" in OS.get_cmdline_user_args():
  await preload("res://v660/weather_views.gd").run(qa,c,space)
  return
 if "--axes" in OS.get_cmdline_user_args():
  await preload("res://v660/axes.gd").run(qa,c,space)
  return
 for i in range(start,mini(start+count,rows.size())):
  var r=rows[i]
  var kiosks=preload("res://v660/kiosks.gd")
  if kiosks.small(r[0]):r[6]=3.38
  var face=Vector3(r[1],0,r[2])
  var street=Vector3(r[3],0,r[4])
  var forward=(face-street).normalized()
  var right=forward.cross(Vector3.UP)
  var distance=face.distance_to(street)
  var spread=clampf(r[5]*.39,2.1,10.)
  var low=clampf(r[6]*.3,1.55,9.7)
  rng.seed=hash(r[0])
  for j in 5:
   face=Vector3(r[1],0,r[2])
   var p=street+right*[0.,-spread,spread,.0,rng.randf_range(-spread,spread)][j]
   if j==3:p=p.lerp(face,.47)
   if j==4:p+=forward*rng.randf_range(-1.,1.)
   if offsets.has(r[0]):
    var pt=offsets[r[0]][j]
    p=Vector3(pt[0],0,pt[1])
   if r[0].begins_with("twLE"):
    # Public faces along the Lwowska extension. Western and courtyard
    # wings have their own axes to avoid sight lines through other wings.
    var n=int(r[0].right(2))
    var anchors={1:[591.12,-171.53,593.9,-159.99],2:[613.46,-176.32,616.42,-163.34],3:[641.93,-182.58,644.69,-170.71],4:[580.32,-199.48,560.84,-197.01],5:[644.92,-220.96,624.13,-220.72],6:[596.24,-261.08,595.19,-283.27],7:[641.94,-262.18,640.34,-283.17],9:[605.62,-153.18,602.42,-165.83],10:[624.57,-142.65,633.08,-149.76],11:[639.63,-161.14,636.98,-172.19],12:[658.04,-166.38,655.3,-177.99],13:[678.8,-170.98,676.45,-182.03]}
    var line=anchors[n]
    face=Vector3(line[0],0.,line[1])
    var center=Vector3(line[2],0.,line[3])
    var normal=(face-center).normalized()
    var lateral=normal.cross(Vector3.UP)
    var width=4.4 if n==10 else 9.5
    p=center+lateral*width*[0.,-1.,1.,.04,rng.randf_range(-.81,.81)][j]
    if j==3:p=p.lerp(face,.456)
    if j==4:p+=normal*rng.randf_range(-1.,1.)
    if n==10:
     p=Vector3([628.44,631.51,627.17,629.85,629.71][j],0.,[-146.92,-136.89,-154.49,-141.13,-150.25][j])
   if r[0]=="0CBB":
    face=Vector3(293.2,0.,225.875)
    p=Vector3([298.42,301.81,285.62,292.117,288.542][j],0.,[215.74,219.28,218.42,221.34,215.381][j])
   if r[0]=="D719" and j in [1,2,4]:
    face=Vector3(149.76,0.,-136.35)
    p=[Vector3.ZERO,Vector3(150.48,0.,-113.18),Vector3(181.12,0.,-112.7),Vector3.ZERO,Vector3(172.9,0.,-109.82)][j]
   if r[0]=="D653":
    face=Vector3(-10.,0.,-85.2)
    p=Vector3([-11.2,-10.95,-13.02,-11.2,-12.1][j],0.,[-80.8,-81.02,-81.4,-82.3,-80.72][j])
   if r[0]=="D7C9":
    face=Vector3(195.71,0.,-133.02)
    p=Vector3([195.08,197.17,192.85,195.33,193.61][j],0.,[-135.69,-134.892,-135.66,-134.76,-135.31][j])
   if r[0]=="1296":
    face=Vector3(-48.42,0.,75.102)
    p=Vector3([-44.79,-47.131,-42.213,-46.396,-43.743][j],0.,[81.048,81.237,80.882,79.18,81.151][j])
   if r[0]=="osm-221183206":
    face=Vector3(-275.55,0.,231.811)
    p=Vector3([-274.3,-278.61,-271.421,-275.333,-276.412][j],0.,[236.81,236.476,236.859,235.62,236.226][j])
   if r[0]=="0755":
    var pier=[[310.,18.16,348.,15.],[327.,10.22,346.,16.],[358.,-3.,346.,11.],[344.74,5.55,345.12,11.38],[336.526,7.53,348.,14.]][j]
    p=Vector3(pier[0],0.,pier[1])
    face=Vector3(pier[2],0.,pier[3])
   if r[0]=="0F78":
    face=Vector3(-17.1,0.,205.52)
    p=Vector3([-12.3,-24.4,-5.24,-15.98,-21.5][j],0.,[216.18,220.3,210.85,212.77,216.84][j])
   if r[0] in ["E148","E149"]:
    var south=r[0]=="E149"
    face=Vector3(418.28 if south else 416.39,0.,-71.91 if south else -83.96)
    p=face+Vector3([10.11,9.79,9.7,6.53,8.48][j],0.,[-1.28,-8.12,6.27,-1.34,2.1][j])
   if r[0]=="E14A":
    face=Vector3(420.79,0.,-56.18)
    p=Vector3([428.78,431.13,431.46,427.35,430.08][j],0.,[-57.96,-43.264,-68.41,-55.837,-63.82][j])
   if r[0]=="DB75":
    face=Vector3(423.46,0.,-38.005)
    p=Vector3([436.7,435.5,435.28,430.2,438.4][j],0.,[-40.,-16.5,-50.3,-38.22,-31.74][j])
    if j in [1,4]:face=Vector3(423.9,0.,-28.14)
   if r[0]=="0F7E":
    face=Vector3(10.98,0.,187.514)
    p=Vector3([18.72,-1.69,28.22,9.07,10.64][j],0.,[199.31,206.72,192.34,200.21,164.31][j])
    if j==3:face=Vector3(4.62,0.,190.94)
    if j==4:face=Vector3(16.29,0.,173.18)
   if r[0]=="D7D9" and j in [1,2]:
    face=Vector3(-262.04,0.,-64.3)
    p=Vector3(-248.45,0.,-79.84 if j==1 else -50.2)
   if r[0]=="DDBA":
    face=Vector3(103.2,0.,156.51)
    p=Vector3([91.973,87.33,102.55,98.33,95.03][j],0.,[153.91,153.66,146.45,154.82,151.36][j])
   if r[0] in ["osm-1009182539","osm-1009182514","osm-1009182532","osm-1009182533"]:
    var poses={
     "osm-1009182539":[210.447,78.813,204.387,78.64],
     "osm-1009182514":[106.37,61.64,111.99,58.74],
     "osm-1009182532":[108.541,65.95,114.35,63.81],
     "osm-1009182533":[103.58,70.59,105.419,76.32]}
    var setpoint=poses[r[0]]
    face=Vector3(setpoint[0],0.,setpoint[1])
    var start_point=Vector3(setpoint[2],0.,setpoint[3])
    p=face+(start_point-face).rotated(Vector3.UP,[0.,-.43,.53,0.,-.25][j])*(.55 if j==3 else .877 if j==4 else 1.)
   if r[0]=="DCEF":
    p=Vector3([332.21,328.34,338.38,333.33,331.89][j],0.,[-83.36,-81.55,-82.99,-79.86,-82.97][j])
   if r[0]=="D8DC":
    p=Vector3([264.8,261.91,270.42,263.1,267.41][j],0.,[-123.5,-125.61,-123.08,-129.3,-122.71][j])
   if r[0]=="DB95":
    face=Vector3(133.68,0.,-209.131)
    p=Vector3([127.14,136.43,120.17,130.3,146.52][j],0.,[-219.15,-223.71,-211.66,-214.31,-222.86][j])
    if j==4:face=Vector3(146.77,0.,-215.4)
    if j==3:face=Vector3(130.969,0.,-207.452)
   if r[0]=="D70A":
    face=Vector3(114.1,0.,-215.56)
    p=Vector3([121.2,110.2,131.55,118.21,122.711][j],0.,[-204.83,-203.02,-217.03,-209.61,-226.66][j])
    if j==3:face=Vector3(114.1,0.,-215.56)
    if j==4:face=Vector3(117.64,0.,-227.95)
   if r[0]=="D709":
    face=Vector3(134.12,0.,-228.05) if j==3 else Vector3(141.12,0.,-231.05)
    p=Vector3([143.7,135.24,151.31,137.63,144.23][j],0.,[-221.24,-217.63,-224.81,-221.89,-222.86][j])
   if r[0]=="D651":
    p=Vector3([188.21,182.67,195.67,187.04,189.13][j],0.,[-235.25,-235.01,-237.94,-241.29,-236.13][j])
   if r[0]=="D650":
    face=Vector3(216.8,0.,-248.63)
    p=Vector3([215.9,204.57,225.21,217.2,218.52][j],0.,[-233.85,-234.6,-238.35,-243.22,-235.9][j])
   if r[0]=="DDDE" and j==3:
    p=Vector3(187.683,0.,-235.88)
    face=Vector3(189.004,0.,-231.098)
   if r[0]=="D64B":
    face=Vector3(250.736,0.,-252.126)
    p=Vector3([239.61,239.45,257.24,246.313,243.248][j],0.,[-242.93,-258.25,-239.27,-247.934,-246.74][j])
    if j==1:face=Vector3(250.465,0.,-260.38)
    if j==2:face=Vector3(257.96,0.,-250.537)
   # Northern street elevations. Default parcel cameras faced the rear wings.
   if r[0] in ["DAC3","DAC4","DC5F","DB72","D7A6","DB73","DB74"] and "--historic" in OS.get_cmdline_user_args():
    var facades={"DAC3":[291.34,-229.915,13.4],"DAC4":[302.44,-227.65,12.2],"DC5F":[310.57,-225.59,9.92],"DB72":[321.606,-221.11,11.2],"D7A6":[335.045,-215.085,16.3],"DB73":[347.855,-209.455,14.4],"DB74":[362.27,-202.475,13.55]}
    var edge=facades[r[0]]
    var tilt=.2 if edge[0]<308. else (.29 if edge[0]<314. else .445)
    if r[0]=="DB74":tilt=7.79/14.94
    var west=Vector3(-1.,0.,-tilt).normalized()
    var north=Vector3(tilt,0.,-1.).normalized()
    face=Vector3(edge[0],0.,edge[1])
    p=face+north*[12.22,10.52,10.11,4.412,8.82][j]+west*[0.,-7.03,7.63,0.,-2.67][j]
    if r[0]=="DB74" and j==0:p=face+north*10.34
    r[6]=edge[2]+(2.21 if r[0]=="DB74" else 0.)
   if r[0]=="DABB":
    face=Vector3(321.22,0.,-236.76)
    p=Vector3([317.092,305.24,328.34,318.74,310.16][j],0.,[-226.018,-229.58,-220.43,-230.584,-228.81][j])
   if r[0] in ["twWR10","twWR9","twKU5","twWR6","twWR8","twWR4"]:
    var north=r[0] in ["twWR10","twWR8","twWR6","twWR4"]
    var offset=[.0,-7.12,8.34,-1.03,4.52][j]
    var z=-281.2
    if r[0]=="twWR10":z=-280.41
    if j==3:z+=(-2.41 if north else 2.4)
    p=Vector3(face.x+offset*(1 if north else -1),0.,z)
   if r[0]=="twGH02":
    face=Vector3(278.23,0.,-349.45)
    p=Vector3([279.18,288.16,270.86,277.43,274.91][j],0.,[-358.42,-362.77,-353.83,-355.06,-357.88][j])
   if r[0]=="E7C7":
    face=Vector3(167.,0.,-409.7)
    p=Vector3([168.,178.2,154.1,166.4,159.4][j],0.,[-426.,-424.,-419.,-417.,-422.][j])
   if r[0]=="E813":
    face=Vector3(188.85,0.,-329.17)
    p=Vector3([188.38,200.3,175.82,186.,191.71][j],0.,[-319.11,-321.21,-321.54,-323.81,-349.16][j])
    if j==3:face=Vector3(186.,0.,-329.36)
    if j==4:face=Vector3(189.,0.,-338.69)
   if r[0]=="DBAC":
    face=Vector3(178.,0.,-316.06)
    p=Vector3([177.9,201.21,146.47,190.51,185.2][j],0.,[-325.61,-325.13,-341.26,-325.32,-282.35][j])
    if j==3:face=Vector3(190.51,0.,-315.45)
    if j==4:face=Vector3(180.,0.,-299.48)
   if r[0]=="DA02":
    face=Vector3(346.61,0.,-274.01)
    p=Vector3([346.33,356.911,337.44,347.142,354.82][j],0.,[-283.21,-282.25,-284.04,-278.77,-281.74][j])
   if r[0]=="twKU1" and j==4:p=Vector3(354.42,0.,-232.528)
   if r[0]=="DD16":
    face=Vector3(371.3,0.,-151.02)
    p=Vector3([366.46,369.59,366.18,367.48,366.11][j],0.,[-148.35,-154.01,-146.72,-150.34,-148.04][j])
   if r[0]=="0508" and j==2:p=Vector3(443.23,0.,24.75)
   if r[0]=="D827" and j==0:p=Vector3(328.49,0.,11.83)
   if r[0]=="D827" and j==3:p=Vector3(328.41,0.,10.29)
   if r[0]=="D99D":
    face=Vector3(92.,0.,-199.)
    p=Vector3([93.,82.,114.,96.8,99.][j],0.,[-174.,-189.,-199.7,-191.,-182.][j])
    if j==1:face=Vector3(85.,0.,-202.)
    if j==2:face=Vector3(99.,0.,-204.)
    if j==3:face=Vector3(94.,0.,-198.)
   if r[0]=="DD15":
    face=Vector3(369.33,0.,-213.065)
    p=Vector3([365.61,353.42,379.318,366.281,355.874][j],0.,[-205.861,-210.008,-197.176,-207.517,-216.295][j])
    if j==4:face=Vector3(358.43,0.,-219.47)
   if r[0]=="DABA":
    face=Vector3(340.74,0.,-229.77)
    p=Vector3([335.81,324.34,352.88,337.74,347.63][j],0.,[-216.45,-223.53,-219.21,-223.52,-217.61][j])
    if j==4:
     face=Vector3(349.004,0.,-232.03)
     p=Vector3(355.716,0.,-226.12)
   if r[0]=="D706":
    face=Vector3(168.87,0.,-241.359)
    p=Vector3([172.5,162.6,179.75,171.9,172.6][j],0.,[-232.93,-231.5,-233.2,-236.57,-229.83][j])
   if r[0]=="DC31" and j==2:p=Vector3(301.97,0.,-39.88)
   if r[0]=="E1CB":
    var path=[[175.,-57.88,186.,-60.1],[135.,-49.71,151.,-52.9],[201.94,-63.28,185.7,-60.09],[181.62,-59.25,189.,-60.77],[157.,-54.185,184.,-59.7]][j]
    p=Vector3(path[0],0,path[1])
    face=Vector3(path[2],0,path[3])
   if r[0]=="DCF0":
    face=Vector3(325.4,0.,-72.8)
    p=Vector3([323.25, 331.1, 318.98, 324.65, 327.67][j],0.,[-81.31, -82.89, -79.57, -77.66, -81.68][j])
   if r[0]=="DCF2":
    face=Vector3(305.16,0.,-66.42)
    p=Vector3([302.4, 307.89, 295.4, 303.7, 299.16][j],0.,[-74.5, -74.26, -73.07, -70.76, -72.12][j])
   if r[0]=="D7CA":
    face=Vector3(196.15,0.,-112.74)
    p=Vector3([202.35, 214.56, 193.52, 198.68, 207.58][j],0.,[-93.51, -100.36, -90.96, -104.69, -96.21][j])
   if r[0]=="D7A8":
    face=Vector3(288.61,0.,-77.48)
    p=Vector3([277.53, 280.25, 279.72, 283.31, 272.18][j],0.,[-74.17, -81.54, -67.63, -76.53, -69.84][j])
   if r[0]=="twSZ57":
    face=Vector3(387.145,0.,350.465)
    p=Vector3([393.38,391.86,395.31,391.44,393.51][j],0.,[349.41,341.73,358.27,350.01,355.18][j])
   if r[0]=="D889":
    face=Vector3(158.65,0.,-56.31)
    p=Vector3([159.32, 155.91, 166.1, 158.02, 154.74][j],0.,[-53.75, -52.89, -55.15, -53.46, -51.92][j])
   if r[0]=="DF82":
    face=Vector3(-610.8,0.,363.2)
    p=Vector3([-587.6, -631.18, -571.44, -604.59, -587.8][j],0.,[394.7, 387.0, 350.54, 371.13, 340.41][j])
   if r[0]=="1290":
    face=Vector3(-121.83,0.,105.76)
    p=Vector3([-129.84, -140.5, -104.36, -127.028, -108.95][j],0.,[83.827, 95.26, 82.08, 96.42, 130.23][j])
   if r[0]=="osm-1032365459":
    face=Vector3(-56.87,0.,91.42)
    p=Vector3([-52.6, -68.82, -39.88, -53.41, -62.035][j],0.,[105.7, 101.65, 98.34, 86.67, 101.5][j])
   if r[0]=="osm-1032365483":
    face=Vector3(-116.5,0.,73.24)
    p=Vector3([-119.8, -123.59, -113.77, -118.66, -112.81][j],0.,[67.19, 72.31, 68.32, 70.03, 76.66][j])
    if j==4:face=Vector3(-114.69,0.,74.8)
   if r[0]=="1290" and j==4:face=Vector3(-115.,0.,114.78)
   if r[0]=="DF82" and j in [1,2,4]:face=Vector3(-626.12,0.,343.39)
   if r[0]=="osm-1032365459":r[6]=3.17
   if r[0]=="osm-1032365483":r[6]=4.33
   if r[0]=="osm-213811542":
    face=Vector3(-56.022,0.,-33.41)
    p=Vector3([-60.67,-67.23,-48.51,-57.98,-62.2][j],0.,[-46.5,-45.42,-42.74,-38.81,-47.48][j])
    r[6]=12.77
   if r[0]=="osm-213811823":
    face=Vector3(-77.66,0.,3.084)
    p=Vector3([-81.45,-80.35,-80.17,-79.52,-81.24][j],0.,[4.64,3.39,6.51,4.44,6.11][j])
    r[6]=4.14
   if r[0]=="osm-999704095":
    face=Vector3(-72.99,0.,-3.186)
    p=Vector3([-73.38,-75.69,-68.58,-73.64,-70.25][j],0.,[-9.16,-7.226,-7.71,-5.24,-10.841][j])
    r[6]=3.54
   if r[0]=="osm-999704096":
    face=Vector3(-41.343,0.,-22.006)
    p=Vector3([-42.245,-45.148,-40.601,-42.31,-43.117][j],0.,[-25.93,-24.12,-27.774,-24.939,-26.394][j])
    r[6]=7.15
   # Courtyard photographs must face an exposed service side. The nearest
   # road often gives a view through the party wall of a neighbouring yard.
   var yard_shots={
    "osm-1036392811":[-436.22,325.59,-.837,.547,9.69,3.13],
    "osm-1034298929":[-214.39,205.77,-.301,-.954,4.52,3.13],
    "osm-221183016":[-220.,203.66,.318,.948,6.081,9.39],
    "osm-221182804":[-407.66,282.73,-.974,.226,8.5,3.13],
    "E747":[-142.87,190.45,.271,.963,6.7,3.51],
    "E9B5":[-476.46,392.31,.259,.966,8.22,4.14],
    "11FD":[-172.615,160.04,.43,.903,7.618,3.48],
    "11FC":[-196.63,168.13,-.996,.085,5.641,3.41],
    "D74F":[-260.66,102.445,-.87,.494,5.323,2.99],
    "osm-1036649359":[-573.77,240.764,-.969,.245,4.276,3.13],
    "osm-1037212970":[-377.94,173.835,-.322,-.947,3.865,2.67],
    "osm-1445886827":[-320.598,133.573,-.245,-.969,3.092,2.67]}
   if r[0]=="E9B5" and j in [1,4]:
    yard_shots["E9B5"]=[-479.395,381.375,-.259,-.966,8.1,6.99]
   if yard_shots.has(r[0]):
    var st=yard_shots[r[0]]
    face=Vector3(st[0],0.,st[1])
    var out=Vector3(st[2],0.,st[3])
    var turn=out.cross(Vector3.UP)
    var slide=[0.,-1.,1.,.317,rng.randf_range(-.764,.764)][j]
    p=face+out*st[4]*(.5 if j==3 else 1.)+turn*slide*minf(3.21,st[4]*.316)
    r[6]=st[5]
   if r[0]=="DC6E":
    face=Vector3(262.221,0.,-171.21)
    p=Vector3([276.29,273.86,270.58,267.41,275.14][j],0.,[-174.48,-166.52,-179.749,-172.74,-176.421][j])
   if r[0]=="E191":
    face=Vector3(-527.756,0.,[132.41,135.22,129.33,127.727,129.56][j])
    p=Vector3([-513.232,-514.124,-514.131,-520.07,-514.723][j],0.,[132.211,123.303,141.126,127.767,135.882][j])
   if r[0]=="D888" and j in [1,4]:
    p=Vector3(119.423 if j==1 else 118.62,0.,-50.722 if j==1 else -41.968)
   if r[0]=="DC6E" and j==3:
    p=Vector3(257.726,0.,-179.833)
    face=Vector3(257.098,0.,-174.552)
   if r[0]=="DECF" and j==3:
    p=Vector3(-706.31,0.,419.171)
    face=Vector3(-703.583,0.,417.049)
   if r[0]=="DCF1":
    face=Vector3(314.13,0.,-69.51)
    p=Vector3([311.63,315.38,305.27,313.22,313.81][j],0.,[-77.24,-77.21,-75.68,-74.26,-77.84][j])
   if r[0]=="DD20" and j==3:
    p=Vector3(209.38,0.,-49.724)
    face=Vector3(204.38,0.,-48.51)
   if r[0]=="D7CA" and j==3:
    face=Vector3(187.44,0.,-109.61)
    p=Vector3(187.15,0.,-104.58)
   if r[0]=="DD51" and j==3:
    face=Vector3(193.72,0.,-92.046)
    p=Vector3(198.889,0.,-93.419)
   if r[0]=="DDB3" and j==3:
    face=Vector3(273.55,0.,-125.194)
    p=Vector3(267.91,0.,-123.796)
   if r[0]=="DE03" and j==3:
    p=Vector3(-534.077,0.,242.338)
    face=Vector3(-534.806,0.,236.649)
   if r[0]=="DD3F" and j==4:
    c.look_at(Vector3(-723.66,-10.286,305.482))
    c.fov=52.
   if r[0]=="DC43" and j==3:
    c.look_at(Vector3(131.65,1.433,84.534))
    c.fov=52.
   if r[0]=="D722" and j==3:
    c.look_at(Vector3(-218.89,.94,-56.91))
    c.fov=52.
   if r[0]=="0F77" and j==0:c.fov=maxf(c.fov,74.)
   if r[0]=="DC60" and j==3:
    c.look_at(Vector3(346.171,9.417,-7.374))
    c.fov=39.
   if r[0]=="E16F" and j!=3:
    c.look_at(Vector3(161.403,12.216,-181.481))
    c.fov=58.
   if r[0]=="0755" and j==3:
    p=Vector3(327.,0.,10.22)
    face=Vector3(346.161,0.,13.41)
   if r[0]=="E1CB" and j==2:
    p=Vector3(183.031,0.,-59.54)
    face=Vector3(169.4,0.,-56.77)
   if r[0]=="osm-1037212970" and j==4:p=Vector3(-378.65,0.,170.76)
   if r[0]=="osm-221183016" and j==4:p=Vector3(-219.16,0.,208.54)
   if r[0]=="osm-1225949162":
    r[6]=3.42
    p=Vector3([53.81,55.24,54.24,56.84,55.61][j],0.,[-92.42,-96.21,-90.84,-94.89,-92.96][j])
    face=Vector3(59.56,0.,-94.04 if j==3 else -91.61)
   if r[0] in ["D7D0","D7CF"] and j in [0,3]:
    var pierogi=r[0]=="D7D0"
    var axis=Basis(Vector3.UP,.3488154 if pierogi else .3179609)
    var datum=Vector3(206.626,0.,-116.231) if pierogi else Vector3(213.852,0.,-118.859)
    face=datum+axis*Vector3((4.99 if pierogi else 1.442) if j==3 else r[5]*.5,0.,.304)
    p=face+axis*Vector3((-1.41 if pierogi else 1.128) if j==3 else -2.741,0.,(4.18 if pierogi else 5.217) if j==3 else 14.251)
   if r[0]=="0F7F":
    face=Vector3(-376.28,0.,[321.29,325.62,315.38,321.24,322.13][j])
    p=Vector3([-349.37,-355.01,-353.804,-367.136,-351.938][j],0.,[320.141,350.956,292.348,321.17,337.513][j])
   if r[0]=="DDB5":
    face=Vector3(69.513,0.,-217.961)
    p=Vector3([49.71,48.605,59.166,64.299,55.852][j],0.,[-206.433,-222.309,-200.672,-214.863,-211.257][j])
   if r[0]=="E16F":
    p=Vector3([170.12,160.8,171.18,166.513,171.874][j],0.,[-164.43,-161.216,-167.159,-171.401,-161.812][j])
    face=Vector3(163.984,0.,-176.126)
   if r[0]=="DC34" and j==3:
    p=Vector3(322.874,0.,-49.879)
    face=Vector3(324.844,0.,-45.696)
   if r[0]=="D76F" and j==3:
    p=Vector3(350.373,0.,-58.773)
    face=Vector3(352.032,0.,-54.261)
   if r[0]=="D7C9" and j==3:
    p=Vector3(193.702,0.,-135.651)
    face=Vector3(193.214,0.,-132.598)
   if r[0]=="DF7E" and j in [3,4]:
    p=Vector3(-348.518 if j==3 else -344.639,0.,55.16 if j==3 else 51.123)
    face=Vector3(-354.94,0.,55.672)
   if r[0]=="DD3F" and j==4:
    c.look_at(Vector3(-723.66,-10.286,305.482))
    c.fov=52.
   if r[0]=="DC43" and j==3:
    c.look_at(Vector3(131.65,1.433,84.534))
    c.fov=52.
   if r[0]=="D722" and j==3:
    c.look_at(Vector3(-218.89,.94,-56.91))
    c.fov=52.
   if r[0]=="0F77" and j==0:c.fov=maxf(c.fov,74.)
   if r[0]=="DC60" and j==3:
    p=Vector3(357.104,0.,-11.236)
    face=Vector3(346.171,0.,-7.374)
   if r[0]=="DD66":
    face=Vector3(-513.238,0.,[124.21,122.4,125.58,121.633,124.91][j])
    p=Vector3([-523.68,-522.41,-522.67,-520.12,-521.69][j],0.,[124.55,116.144,133.112,121.639,128.33][j])
   if r[0]=="D70B":
    face=Vector3(110.2,0.,-244.51)
    p=Vector3([118.36,118.17,116.119,116.7,118.123][j],0.,[-248.741,-236.132,-257.018,-247.27,-252.221][j])
   if r[0]=="osm-1445886827":
    face=Vector3(-320.61,0.,133.57)
    p=Vector3([-320.76,-319.33,-318.185,-320.122,-317.78][j],0.,[131.21,131.142,130.44,131.06,131.123][j])
   if r[0]=="osm-1034601498":
    face=Vector3(-287.738,0.,194.573)
    p=Vector3([-288.116,-290.413,-286.701,-287.906,-287.117][j],0.,[191.778,192.211,192.151,192.143,191.704][j])
   if r[0]=="osm-1034601499":
    face=Vector3(-301.654,0.,208.341)
    p=Vector3([-298.411,-301.14,-297.242,-299.74,-299.178][j],0.,[213.163,212.561,210.463,211.264,214.549][j])
    r[6]=3.21
   if r[0]=="E937":
    face=Vector3(-307.9,0.,210.75)
    p=Vector3([-302.,-305.,-301.,-304.,-300.][j],0.,[211.5,208.3,215.,211.,213.9][j])
   if r[0]=="osm-221183016" and j==1:p=Vector3(-220.073,0.,208.126)
   if r[0]=="0EFF" and j==1:p=Vector3(-222.853,0.,172.661)
   if r[0]=="E198" and j==2:p=Vector3(-397.714,0.,170.194)
   if r[0]=="D718" and j==2:
    p=Vector3(135.677,0.,-128.76)
    face=Vector3(127.331,0.,-121.41)
   if r[0]=="E170" and j==2:p=Vector3(149.598,0.,-161.919)
   if r[0]=="DF83" and j==3:
    p=Vector3(-603.811,0.,294.941)
    face=Vector3(-602.158,0.,288.947)
   if r[0]=="E052" and j==3:
    p=Vector3(-417.394,0.,199.493)
    face=Vector3(-412.927,0.,198.367)
   if r[0]=="D72A" and j in [1,3]:
    p=Vector3(187.193 if j==1 else 190.719,0.,-373.352)
    face=Vector3(190.591,0.,-376.919)
   if r[0]=="D7C9" and j!=3:
    p=Vector3([195.133,197.036,191.884,193.771,194.143][j],0.,[-135.309,-135.088,-135.479,-135.93,-135.433][j])
   if r[0]=="D7CC" and j==3:
    p=Vector3(256.917,0.,-123.695)
    face=Vector3(255.734,0.,-127.65)
   if r[0] in ["E161","E165","E166"]:
    var street_x={"E166":-49.68,"E165":-66.48,"E161":-82.203}[r[0]]
    var street_z={"E166":-196.52,"E165":-197.24,"E161":-197.85}[r[0]]
    var entry_x={"E166":-49.704,"E165":-60.656,"E161":-84.055}[r[0]]
    face=Vector3(entry_x if j==3 else street_x,0.,street_z)
    p=face+Vector3([.73,9.862,-9.41,1.45,-4.19][j],0.,[-13.482,-13.938,-13.601,-5.859,-12.79][j])
   if r[0]=="D892":
    p=Vector3([211.486,212.88,209.437,210.463,197.42][j],0.,[-29.812,-25.706,-37.186,-28.217,-34.76][j])
    face=Vector3(195.055 if j==4 else 206.112,0.,-30.483 if j==4 else -27.731)
    r[6]=11.56
   if r[0]=="D945":
    p=Vector3([214.132,214.433,212.624,211.884,213.67][j],0.,[-22.749,-18.295,-26.118,-22.426,-20.56][j])
    face=Vector3(207.932,0.,-21.111)
    r[6]=7.37
   if r[0]=="E15E":
    face=Vector3(213.11,0.,[8.4,6.314,.751,6.213,7.598][j])
    p=Vector3([220.414,219.546,216.684,217.903,219.645][j],0.,[8.219,14.017,-5.339,7.39,3.717][j])
    r[6]=11.682
   if r[0]=="D891":
    p=Vector3([177.712,172.137,182.74,177.577,179.91][j],0.,[-30.296,-28.844,-31.968,-28.767,-30.817][j])
   if r[0]=="E16B":
    p=Vector3([213.85,217.192,210.12,212.823,215.107][j],0.,[-170.924,-171.207,-171.375,-172.497,-169.936][j])
   if r[0]=="D7CB":
    p=Vector3([216.697,217.666,215.7,215.436,216.561][j],0.,[-149.617,-143.212,-154.026,-148.942,-146.582][j])
   if r[0]=="E162":
    p=Vector3([-134.71,-128.12,-133.63,-125.61,-97.74][j],0.,[-139.827,-155.711,-120.872,-139.84,-121.37][j])
    face=Vector3(-95.669 if j==4 else -117.844,0.,-136.558 if j==4 else -139.592)
    r[6]=10.72 if j==4 else 13.42
   if r[0]=="osm-229322837":
    p=Vector3([-646.341,-641.918,-655.61,-654.79,-653.91][j],0.,[384.2,389.54,389.825,392.92,385.611][j])
    face=Vector3(-651.814 if j in [2,3] else -649.713,0.,392.042 if j in [2,3] else 390.207)
    r[6]=3.46
   if r[0]=="DC34" and j==1:p=Vector3(332.373,0.,-53.002)
   if r[0]=="DDC1" and j==3:
    p=Vector3(170.89,0.,-363.459)
    face=Vector3(177.001,0.,-363.331)
   if r[0]=="E86E":
    face=Vector3([-171.441,-169.597,-175.043,-172.834,-170.432][j],0.,[178.283,177.997,179.113,177.451,177.081][j])
    p=Vector3([-170.117,-153.062,-182.605,-171.843,-155.039][j],0.,[162.063,161.038,168.277,169.086,159.961][j])
    r[6]=12.56
   if r[0]=="D7D4":
    face=Vector3([-222.312,-222.514,-218.11,-212.708,-212.501][j],0.,[39.401,39.442,41.193,41.39,41.23][j])
    p=Vector3([-224.413,-232.264,-215.001,-208.529,-205.114][j],0.,[49.706,42.849,50.595,46.699,50.111][j])
    r[6]=10.221
   if r[0]=="0671":
    p=Vector3([234.52, 235.63, 233.32, 236.25, 242.11][j],0.,[181.4, 186.8, 173.62, 182.27, 190.2][j])
    face=Vector3([241.305, 241.305, 241.305, 241.69, 244.8][j],0.,[179.355, 179.355, 179.355, 180.64, 181.1][j])
   if r[0]=="E011":
    p=Vector3([-381.64, -383.52, -382.5, -384, -394.52][j],0.,[-1.34, -8.25, 5.75, -4.32, 13.07][j])
    face=Vector3([-387.515, -387.515, -387.515, -388.67, -393.89][j],0.,[0.35, 0.35, 0.35, -4.21, 8.15][j])
   if r[0]=="D7F4":
    p=Vector3([-350.33, -357.74, -351.46, -345.16, -342][j],0.,[68.42, 84.16, 54.1, 67.17, 82.71][j])
    face=Vector3([-340.03, -340.03, -342.86, -340.03, -334.49][j],0.,[65.94, 65.94, 54.5, 65.94, 67.14][j])
   if r[0]=="DDF6":
    p=Vector3([-638.7, -632, -636, -642.41, -640.5][j],0.,[227, 214, 235.9, 232.06, 229.9][j])
    face=Vector3([-644.775, -644.775, -644.775, -645.279, -645][j],0.,[226.98, 226.98, 226.98, 233.655, 230][j])
   if r[0]=="E0D1":
    p=Vector3([-321.45, -315.07, -327.32, -326.4, -327.48][j],0.,[39.95, 39.98, 44, 47.02, 51.25][j])
    face=Vector3([-320.6, -319.25, -323.1, -323.12, -323.1][j],0.,[43.35, 42.96, 46.28, 46.28, 46.28][j])
   if r[0]=="E193":
    p=Vector3([-420.12, -422.057, -423.479, -426.84, -436.453][j],0.,[202.458, 215.05, 181.012, 208.83, 217.926][j])
    face=Vector3([-433.483, -432.314, -434.17, -431.55, -436.845][j],0.,[194.65, 203.394, 191.072, 205.785, 208.84][j])
   if r[0]=="DC4D" and j==1:
    p=Vector3(-110.62,0.,64.22)
    face=Vector3(-124.7,0.,56.037)
   if r[0]=="D8A3":
    face=Vector3([-160.685,-165.4,-154.44,-155.112,-152.554][j],0.,[204.69,206.13,202.78,203.328,187.183][j])
    p=Vector3([-155.25,-172.2,-141.9,-153.006,-151.075][j],0.,[222.45,222.9,211.5,211.467,174.077][j])
    r[6]=8.392 if j!=4 else 12.11
   if r[0]=="osm-213811713":
    face=Vector3([168.267,168.767,167.12,173.026,169.367][j],0.,[39.181,39.395,38.666,40.973,39.593][j])
    p=Vector3([160.974,151.841,178.644,170.038,166.891][j],0.,[55.295,49.768,57.828,47.544,57.351][j])
    r[6]=6.145
   if r[0]=="DD3F":r[6]=6.17 if j==3 else 23.52
   if r[0]=="D88F":r[6]=16.4
   if r[0]=="D773":
    face=Vector3(166.41,0.,-23.813)
    r[6]=12.81
   if r[0]=="E08B":
    face=Vector3([276.007,276.75,270.615,285.384,281.123][j],0.,[-161.078,-161.204,-151.634,-139.117,-137.93][j])
   if r[0]=="D76E" and j in [2,4]:face=Vector3(285.231,0.,-163.572)
   if r[0] in ["D63B","D63C"]:
    face=Vector3(180.225 if r[0]=="D63B" else 165.231,0.,28.33 if r[0]=="D63B" else 25.964)
    if j==4:face=Vector3(172.73,0.,27.14)
   if r[0]=="D63D" and j in [1,3]:face=Vector3(220.548,0.,36.777)
   if r[0]=="E092" and j==3:
    face=Vector3(372.34,0.,-143.726)
   if r[0]=="BP4":
    var marks=[[400.61,-118.43,402.349,-126.69],[386.45,-118.763,391.429,-124.47],[417.44,-140.748,409.8,-134.603],[396.965,-120.674,396.257,-125.327],[412.91,-147.48,404.291,-153.196]]
    var mark=marks[j]
    p=Vector3(mark[0],0.,mark[1])
    face=Vector3(mark[2],0.,mark[3])
   if street_cameras.has(r[0]) and street_cameras[r[0]].has(str(j)):
    var calibrated=street_cameras[r[0]][str(j)]
    p=Vector3(calibrated[0],0.,calibrated[1])
    face=Vector3(calibrated[2],0.,calibrated[3])
   if r[0]=="DD17" and "--historic" in OS.get_cmdline_user_args():
    var street7=STARA_VIEWS[j]
    p=Vector3(street7[1],0.,street7[3])
    face=Vector3(street7[4],0.,street7[6])
   if r[0]=="E08B" and j<3 and "--historic" in OS.get_cmdline_user_args():
    var side2=OPTIC_VIEWS[j]
    p=Vector3(side2[1],0.,side2[3])
    face=Vector3(side2[4],0.,side2[6])
   if r[0]=="D76E":
    r[6]=11.87
    if j==0:
     p=Vector3(292.69,0.,-135.952)
     face=Vector3(291.64,0.,-140.718)
   if r[0]=="DB7B" and j in [1,3]:
    # Look across the real steps at the eastern return and at its
    # independent portal above the last landing.
    p=Vector3(223.22,0.,38.51) if j==1 else Vector3(222.668,0.,32.011)
    face=Vector3(227.05,0.,33.63) if j==1 else Vector3(226.218,0.,29.733)
    r[6]=10.544
   # For unlabelled service buildings, aim detail views at a real
   # generated door, as long as it is visible from this side of the lot.
   var opening=null
   var courtyard_wing=r[0] in ["twF06w","twF08w","twB21w","twL02w","twL01e","twL03e","twPR1","twPR2","twPR4","twPR5","twSZ41","twSZ45","twSZ46","twSZ54"]
   if j==3 and district and district.entrance_points.has(r[0]) and (courtyard_wing or yards.FACES.has(r[0]) or r[0] in ["DF7D","DF7E","D677","DAC9","D70B","E19A","DD66","E011"]):
    var best=INF
    for candidate in district.entrance_points[r[0]]:
     var delta=p-candidate[0]
     delta.y=0.
     if delta.length()<1.38 or delta.length()>15. or delta.normalized().dot(candidate[1])<.63:continue
     if delta.length()<best:
      opening=candidate
      best=delta.length()
    if opening:
     face=Vector3(opening[0].x,0.,opening[0].z)
     p=face+(p-face).normalized()*minf(best,4.632)
   var ray=PhysicsRayQueryParameters3D.create(p+Vector3.UP*13.,p-Vector3.UP*24.,1)
   var hit=space.intersect_ray(ray)
   var key="views/"+r[0]+"-"+["front","left","right","detail","control"][j]
   if hit.is_empty() or hit.normal.y<.56:
    qa.record("NO FLOOR "+key)
    continue
   p.y=hit.position.y+(rng.randf_range(1.25,1.83) if j==4 else 1.65)
   # C182 sampled the former pharmacy geometry behind the camera.
   if r[0]=="DDE6" and "--historic" in OS.get_cmdline_user_args():
    if j==2:p.y=8.29057121276855
    if j==4:p.y=11.3080978393555
   # Keep the C137 comparison viewpoint over the new low brick seats.
   # The live footway and the steps are measured separately in rybny.gd.
   if r[0]=="E7C8" and "--historic" in OS.get_cmdline_user_args():
    if j==0:p.y=7.28167676925659
    if j==1:p.y=7.15899515151978
    if j==4:p.y=6.96241664886475
   c.global_position=p
   var dist=maxf(.2,Vector2(face.x-p.x,face.z-p.z).length())
   var up=atan2(r[6]-1.55,dist)
   var down=atan2(1.95,dist)
   low=dist*tan((up-down)*.5)
   c.look_at(Vector3(face.x,p.y+(.46 if j==3 else low),face.z))
   c.fov=43. if j==3 else clampf(rad_to_deg(up+down)+7.,59.,99.)
   if r[0]=="1291" and j==4:
    c.look_at(Vector3(-92.77,-1.34,73.28))
    c.fov=52.
   if r[0]=="DD3F" and j==4:
    c.look_at(Vector3(-723.66,-10.286,305.482))
    c.fov=52.
   if r[0]=="DC43" and j==3:
    c.look_at(Vector3(131.65,1.433,84.534))
    c.fov=52.
   if r[0]=="D722" and j==3:
    c.look_at(Vector3(-218.89,.94,-56.91))
    c.fov=52.
   if r[0]=="0F77" and j==0:c.fov=maxf(c.fov,74.)
   if r[0]=="DC60" and j==3:
    c.look_at(Vector3(346.171,9.417,-7.374))
    c.fov=39.
   if r[0]=="E16F" and j!=3:
    c.look_at(Vector3(161.403,12.216,-181.481))
    c.fov=58.
   if r[0]=="0755" and j==3:
    c.look_at(Vector3(348.,10.734,13.91))
    c.fov=39.
   if j==4 and r[0] in ["E154","DDB4"]:
    var yard=[326.,43.,-86.,314.,16.,-100.,41.] if r[0]=="E154" else [318.,34.,-119.,310.,16.,-106.,54.]
    c.global_position=Vector3(yard[0],yard[1],yard[2])
    c.look_at(Vector3(yard[3],yard[4],yard[5]))
    c.fov=yard[6]
   if r[0]=="DDB4" and j==3:
    c.global_position=Vector3(278.155,8.05,-100.691)
    c.look_at(Vector3(280.53,8.146,-101.435))
    c.fov=65.
   if r[0]=="D7CE" and j==3:
    c.global_position=Vector3(233.21,9.039,-114.464)
    c.look_at(Vector3(232.91,9.324,-120.312))
    c.fov=53.
   if r[0]=="D760" and j in [1,3,4]:
    var west={1:[-262.,-5.096,38.85,-251.,-2.37,45.82,65.],3:[-254.34,-5.173,41.33,-250.95,-5.197,43.789,56.],4:[-261.,11.,42.,-249.93,-3.1,46.84,52.]}[j]
    c.global_position=Vector3(west[0],west[1],west[2])
    c.look_at(Vector3(west[3],west[4],west[5]))
    c.fov=west[6]
   if r[0]=="CEA2" and j in [3,4]:
    c.global_position=Vector3(-226.05,-4.55,153.72) if j==3 else Vector3(-221.85,13.,151.12)
    c.look_at(Vector3(-223.11,-2.61,160.41) if j==3 else Vector3(-225.37,-2.12,160.41))
    c.fov=78. if j==3 else 61.
   if r[0]=="osm-221182652" and j==4:
    c.global_position=Vector3(-218.46,-3.86,152.87)
    c.look_at(Vector3(-224.22,-1.41,160.11))
    c.fov=76.
   if r[0]=="osm-1034601500":
    var alcove=[[-327.4,-7.39,216.37,-327.74,-7.03,219.02,82.],[-325.32,-7.38,216.34,-327.38,-7.08,219.33,71.],[-323.91,-7.38,219.5,-326.69,-7.01,219.92,79.],[-326.93,-7.44,217.37,-327.66,-7.63,218.99,76.],[-323.1,2.2,215.83,-327.45,-7.42,219.88,52.]][j]
    c.global_position=Vector3(alcove[0],alcove[1],alcove[2])
    c.look_at(Vector3(alcove[3],alcove[4],alcove[5]))
    c.fov=alcove[6]
   if r[0]=="osm-942539756" and j==4:
    c.global_position=Vector3(-643.31,-6.34,398.88)
    c.look_at(Vector3(-648.67,-11.27,392.67))
    c.fov=58.
   if r[0]=="DE05" and j in [2,4]:
    c.global_position=Vector3(-466.81,-10.297,257.56) if j==2 else Vector3(-473.6,.01,256.32)
    c.look_at(Vector3(-466.36,-11.01,262.34) if j==2 else Vector3(-469.8,-11.35,264.67))
    c.fov=62. if j==2 else 55.
   if r[0]=="osm-1570125472":
    var platform=[[.12,1.61,6.52,.21,1.48,.57,43.],[-4.2,1.64,5.6,-.26,1.44,.38,45.],[4.83,1.62,4.76,.33,1.42,.26,43.],[3.91,1.49,1.33,1.73,1.24,.281,69.],[3.75,2.16,8.52,-3.18,1.27,1.13,49.]][j]
    var booth=district.get_node("Lot_osm-1570125472")
    c.global_position=booth.to_global(Vector3(platform[0],platform[1]-1.345,platform[2]))
    c.look_at(booth.to_global(Vector3(platform[3],platform[4]-1.345,platform[5])))
    c.fov=platform[6]
   if r[0]=="D749" and j==1:
    c.global_position=Vector3(-343.4,-6.47,118.45)
    c.look_at(Vector3(-330.72,-1.19,105.1))
    c.fov=65.
   if r[0] in ["D749","osm-221182520"] and j==3:
    c.global_position=Vector3(-308.62,-6.663,93.08) if r[0]=="D749" else Vector3(-309.532,-6.751,91.609)
    c.look_at(Vector3(-313.29,-6.894,94.36))
    c.fov=52.
   if r[0]=="osm-221182520" and j==4:
    c.global_position=Vector3(-281.,32.,143.)
    c.look_at(Vector3(-312.,6.,138.))
    c.fov=47.
   if r[0]=="DE03" and j==4:
    # Look across the north edge of the service lane from the road.
    c.global_position=Vector3(-515.5,-6.49,178.42)
    c.look_at(Vector3(-519.,-11.79,187.33))
    c.fov=55.
   if r[0]=="osm-910126414" and j==4:
    c.global_position=Vector3(206.91,7.53,-246.2)
    c.look_at(Vector3(207.932,13.85,-213.65))
    c.fov=32.
   if r[0]=="osm-910126414" and j==1:
    c.global_position=Vector3(213.4,22.94,-226.33)
    c.look_at(Vector3(207.932,17.78,-213.65))
    c.fov=37.
   if r[0]=="D7D1" and j==0:
    c.global_position=Vector3(224.,7.95,-46.)
    c.look_at(Vector3(241.,16.22,-75.))
    c.fov=53.
   if r[0]=="D7D1" and j==3:
    c.global_position=Vector3(233.61,8.35,-98.64)
    c.look_at(Vector3(231.3234,16.9916,-87.61))
    c.fov=32.
   if r[0]=="D7D1" and j in [1,2,4]:
    var shot={1:[216.,8.26,-110.,236.,19.8,-83.,62.],2:[274.,8.17,-91.,241.,16.7,-81.,54.],4:[260.,23.3,-107.,245.,19.91,-91.,24.]}[j]
    c.global_position=Vector3(shot[0],shot[1],shot[2])
    c.look_at(Vector3(shot[3],shot[4],shot[5]))
    c.fov=shot[6]
   if r[0]=="E0B4" and j in [0,3,4]:
    var portal={0:[222.11,11.31,-169.26,221.83,13.07,-177.82,71.],3:[221.55,11.02,-176.21,220.38,10.77,-193.55,77.],4:[219.85,10.43,-200.47,220.313,11.63,-194.018,72.]}[j]
    c.global_position=Vector3(portal[0],portal[1],portal[2])
    c.look_at(Vector3(portal[3],portal[4],portal[5]))
    c.fov=portal[6]
   if r[0]=="D7CD" and j==4 and "--historic" in OS.get_cmdline_user_args():
    c.global_position=Vector3(230.611,12.832,-175.819)
    c.look_at(Vector3(232.755,13.114,-170.651))
    c.fov=94.
   if r[0]=="D72C" and j==4 and "--historic" in OS.get_cmdline_user_args():
    c.global_position=Vector3(240.535,13.879,-178.14)
    c.look_at(Vector3(240.942,14.909,-171.734))
    c.fov=102.
   if r[0]=="DDB4" and j==4 and "--historic" in OS.get_cmdline_user_args():
    c.global_position=Vector3(327.413,9.816,-115.905)
    c.look_at(Vector3(321.615,10.89,-111.495))
    c.fov=93.
   if r[0]=="D7CC" and j==4:
    c.global_position=Vector3(246.73,13.8,-179.5)
    c.look_at(Vector3(248.442,14.54,-172.89))
    c.fov=107.
   if r[0]=="D72C" and j==3:
    c.global_position=Vector3(237.816,10.192,-176.229)
    c.look_at(Vector3(238.117,10.548,-171.286))
    c.fov=56.
   if r[0]=="DC6E" and j==3:
    c.global_position=Vector3(255.42,12.412,-180.07)
    c.look_at(Vector3(256.607,14.052,-174.605))
    c.fov=68.
   if r[0] in ["D887","D888"] and j==4:
    var st0=Vector3(150.636,0.,-52.845)
    var axis0=Vector3(35.077,0.,-7.246).normalized()
    var dist0=31.6 if r[0]=="D887" else -15.85
    c.global_position=st0+dist0*axis0+Vector3.UP*(8.18 if dist0>0. else 6.72)
    c.look_at(st0+axis0*(dist0+8.)+Vector3.UP*(9.44 if dist0>0. else 7.59))
    c.fov=65.
   if r[0]=="DD51" and j==4:
    c.global_position=Vector3(155.535,26.8,-78.327)
    c.look_at(Vector3(164.8,17.92,-78.557))
    c.fov=76.
   if r[0]=="DD20" and j==4:
    c.global_position=Vector3(168.85,11.642,-37.4)
    c.look_at(Vector3(175.715,11.522,-39.298))
    c.fov=81.
   if r[0]=="D889" and j==4:
    var basis0=Basis(Vector3.UP,atan2(7.246,35.077))
    var pivot0=Vector3(150.636,0.,-52.845)
    c.global_position=pivot0+basis0*Vector3(21.3,8.205,1.73)
    c.look_at(pivot0+basis0*Vector3(33.81,10.28,-1.23))
    c.fov=64.
   if r[0]=="D889" and j in [0,1,2,3]:
    var placement=[[164.647,7.64,-54.645,158.431,10.291,-56.322,74.],[151.44,7.66,-52.46,157.491,10.918,-56.386,76.],[169.427,7.51,-57.787,152.525,9.437,-54.232,52.],[158.021,7.32,-53.426,156.896,10.611,-56.134,48.]][j]
    c.global_position=Vector3(placement[0],placement[1],placement[2])
    c.look_at(Vector3(placement[3],placement[4],placement[5]))
    c.fov=placement[6]
   if j==3 and r[0] in ["D76F","DC34","D7C9","D70B","DDC1","E052","DF83","D72A","D677","DAC9","DF7E","DF7D"]:
    c.look_at(Vector3(face.x,p.y-.483,face.z))
    c.fov=65. if r[0]=="D7C9" else 53.
   if r[0]=="D7C9" and j!=3:
    if j==0:
     c.global_position=Vector3(194.313,10.436,-135.357)
     c.look_at(Vector3(194.115,11.946,-132.86))
     c.fov=98.
    else:
     c.look_at(Vector3(face.x,p.y+.273,face.z))
     c.fov=76.
   if r[0]=="D825" and j==3:
    c.look_at(Vector3(170.852,5.919,-225.61))
    c.fov=61.
   if j==3 and r[0] in ["D277","CEA4","D64C","DD04","D1C1","D933"]:
    c.look_at(Vector3(face.x,p.y-.155,face.z))
    c.fov=89. if r[0]=="DD04" else 45.
   if j==3 and r[0] in ["DD00","D707","D71C","D720","DDB9","E09F","E3BD"]:
    c.look_at(Vector3(face.x,p.y-.346,face.z))
    c.fov=54.
   if r[0]=="DDB9":
    # North-west garden views of the wide stair and the three smaller cones.
    var garden=[
     [-108.4,-5.151,-390.17,-74.08,3.54,-352.722,59.],
     [-117.8,-5.7,-336.22,-74.264,3.717,-356.131,52.],
     [-83.543,-5.35,-405.72,-68.03,3.717,-376.52,57.],
     [-80.54,-7.76,-387.635,-70.21,-7.893,-378.53,43.],
     [-99.542,1.219,-373.141,-72.172,4.213,-373.082,64.]][j]
    c.global_position=Vector3(garden[0],garden[1],garden[2])
    c.look_at(Vector3(garden[3],garden[4],garden[5]))
    c.fov=garden[6]
   if r[0]=="DD1B":
    var academy=[
     [123.71,8.4,-134.74,115.176,10.7,-139.296,68.],
     [115.428,8.2,-125.259,114.057,10.7,-136.404,58.],
     [127.362,9.01,-152.,122.065,11.31,-156.306,73.],
     [116.184,7.193,-127.044,111.585,7.356,-128.863,59.],
     [122.075,8.21,-139.947,117.829,9.62,-145.571,51.]][j]
    c.global_position=Vector3(academy[0],academy[1],academy[2])
    c.look_at(Vector3(academy[3],academy[4],academy[5]))
    c.fov=academy[6]
   if r[0]=="DC4C" and j==3:
    c.look_at(Vector3(-156.26,3.966,-117.71))
    c.fov=61.
   if r[0]=="E810":
    c.global_position.y=10.62 if j!=3 else 9.18
    c.look_at(Vector3(face.x,8.945,face.z))
    c.fov=61.
   if r[0]=="E810" and j==4:
    c.global_position.y=14.173
    c.look_at(Vector3(face.x,7.757,face.z))
    c.fov=83.
   if r[0]=="0EFD" and j==3:
    c.look_at(Vector3(face.x,.331,face.z))
    c.fov=52.
   if r[0]=="DDD5" and j==3:
    c.look_at(Vector3(face.x,1.713,face.z))
    c.fov=73.
   if r[0]=="twL05" and j==3:
    c.look_at(Vector3(471.396,5.021,-126.288))
    c.fov=52.
   if r[0]=="11AD" and j==3:
    c.look_at(Vector3(-125.18,p.y+.773,349.63))
    c.fov=57.
   if r[0]=="DB7A" and j==3:
    c.look_at(Vector3(248.26,-2.712,34.87))
    c.fov=49.
   if r[0]=="DD4F" and j==3:
    c.look_at(Vector3(-252.125,p.y-.155,129.275))
    c.fov=53.
   if r[0]=="E174" and j==3:
    c.look_at(Vector3(47.66,5.398,-104.53))
    c.fov=49.
   if r[0]=="D718" and j==4:
    c.look_at(Vector3(143.2,9.687,-115.3))
    c.fov=55.
   if r[0]=="D718" and j==3:
    c.look_at(Vector3(143.21,9.286,-114.55))
    c.fov=52.
   if r[0]=="D718" and j==2:
    c.look_at(Vector3(141.51,11.337,-119.66))
    c.fov=62.
   if r[0]=="D7C9" and j in [1,2]:
    if j==1:
     c.global_position=Vector3(196.367,13.813,-135.284)
     c.look_at(Vector3(193.91,15.137,-132.514))
    else:c.look_at(Vector3(face.x,p.y+2.011,face.z))
    c.fov=106.
   if r[0]=="D7C9" and j==4:
    c.global_position=Vector3(192.1,29.683,-134.785)
    c.look_at(Vector3(192.542,21.57,-130.587))
    c.fov=62.
   if r[0]=="DD3E" and j==4:
    c.global_position.y+=3.142
    c.look_at(Vector3(-745.57,-11.228,298.421))
    c.fov=51.
   if r[0] in ["DCF8","DCF9","DCFA","E08C","E08E"] and j==3:
    preload("res://v660/storefronts.gd").compose(district,space,c,r[0])
   if r[0]=="DDC1" and j==4:
    c.global_position.y+=7.
    c.look_at(Vector3(179.1,2.1,-361.731))
    c.fov=53.
   if r[0] in ["D70B","D677","DAC9","DF7D"] and j==4:
    c.global_position.y+=r[6]*.694
    c.look_at(Vector3(face.x,p.y+r[6]*.566,face.z))
    c.fov=76.
   if r[0]=="D677" and j==4:
    c.global_position=Vector3(-422.65,-.229,154.79)
    c.look_at(Vector3(-431.74,-2.14,155.34))
    c.fov=65.
   if r[0]=="DF7E" and j in [2,4]:
    c.look_at(Vector3(face.x,p.y+1.381,face.z))
    c.fov=77.
   if yards.FACES.has(r[0]) and j==3:
    c.look_at(Vector3(face.x,p.y-.357,face.z))
    c.fov=clampf(rad_to_deg(2.*atan2(1.746,dist)),42.,82.)
   if opening:
    c.look_at(opening[0])
    c.fov=clampf(rad_to_deg(2.*atan2(opening[3]*.82,dist)),39.,81.)
   if j==3 and r[0] in ["D7CC","D7CF","DECF","osm-229322837"]:
    c.look_at(Vector3(face.x,p.y-.239,face.z))
    c.fov=clampf(rad_to_deg(2.*atan2(2.237,dist)),46.,76.)
   if j==3 and r[0] in ["E161","E165","E166"]:
    c.look_at(Vector3(face.x,p.y+1.04,face.z))
    c.fov=65.
   if j==3 and r[0] in ["D892","D945","E15E","D891","D7CB","E16B"]:
    c.look_at(Vector3(face.x,p.y+.02,face.z))
    c.fov=64.
   if r[0] in ["D63B","D63C"]:
    if j==3:
     # An elevated detail shot complements the four street-level views.
     c.global_position.y=6.704
     face=Vector3(174.047,0.,29.731) if r[0]=="D63B" else Vector3(166.017,0.,26.096)
    c.look_at(Vector3(face.x,10.164 if j==3 else 8.723,face.z))
    c.fov=28. if j==3 else 46.
   if r[0]=="osm-213811713":
    c.look_at(Vector3(face.x,1.681 if j==3 else 3.273,face.z))
    c.fov=55. if j==3 else 62.
   if r[0]=="E86E":
    c.look_at(Vector3(face.x,-2.681 if j==3 else .366,face.z))
    c.fov=[58.,52.,74.,54.,55.][j]
   if r[0]=="D7D4":
    c.look_at(Vector3(face.x,-1.067 if j!=3 else .184,face.z))
    c.fov=[68.,73.,72.,61.,57.][j]
   if r[0]=="E193":
    c.look_at(Vector3(face.x,-8.119 if j==3 else -2.937,face.z))
    c.fov=[70.,65.,74.,48.,83.][j]
    if j==2:
     c.look_at(Vector3(face.x,-8.746,face.z))
     c.fov=65.
   if r[0]=="E0D1":
    c.look_at(Vector3(face.x,[-7.98,-7.42,-7.86,-8.19,-7.91][j],face.z))
    c.fov=[86.,63.,67.,61.,59.][j]
   if r[0] in ["0671","D7F4"] and j==3:
    c.look_at(Vector3(face.x,p.y-.4,face.z))
    c.fov=44.
   if r[0]=="E011" and j in [0,4]:c.fov=74. if j==0 else 62.
   if r[0]=="DDF6":
    if j in [0,4]:c.fov=90. if j==0 else 88.
    if j==3:
     c.look_at(Vector3(face.x,-11.66,face.z))
     c.fov=59.
   if r[0]=="D63B" and j==1:
    c.global_position=Vector3(178.734,5.992,39.382)
    c.look_at(Vector3(174.482,8.398,29.514))
    c.fov=65.
   if r[0]=="E1CB":
    c.look_at(Vector3(face.x,p.y+.416,face.z))
    c.fov=69.
   if r[0]=="112A" and j==3:
    c.look_at(Vector3(-150.46,-1.67,380.06))
    c.fov=67.
   if r[0]=="D651" and j==3:
    c.look_at(Vector3(face.x,p.y-.219,face.z))
    c.fov=55.
   if r[0]=="D888" and j==0:c.fov=maxf(c.fov,74.)
   if r[0]=="11F6" and j==0:
    c.look_at(Vector3(-101.92,4.27,212.71))
    c.fov=72.
   if r[0]=="twB24":
    var west_end=[
     [440.524,2.184,-34.198,450.93,6.87,-37.532,76.],
     [436.832,8.981,-48.774,451.1,7.36,-38.03,56.],
     [442.052,-.775,-19.132,453.88,6.127,-32.873,52.],
     [469.83,.14,-26.097,466.723,1.464,-34.295,47.],
     [440.698,7.441,-34.577,450.873,9.791,-37.821,55.]][j]
    c.global_position=Vector3(west_end[0],west_end[1],west_end[2])
    c.look_at(Vector3(west_end[3],west_end[4],west_end[5]))
    c.fov=west_end[6]
   if r[0]=="twB24a":
    var apse=[
     [491.386,-1.286,-29.211,486.731,5.364,-43.641,66.],
     [481.422,-1.332,-27.673,477.722,5.331,-39.991,68.],
     [505.329,2.047,-34.612,487.183,6.009,-44.01,52.],
     [497.551,6.42,-43.319,494.33,7.581,-47.613,61.],
     [509.883,10.832,-54.634,493.276,7.971,-51.843,61.]][j]
    c.global_position=Vector3(apse[0],apse[1],apse[2])
    c.look_at(Vector3(apse[3],apse[4],apse[5]))
    c.fov=apse[6]
   if r[0]=="E86D" and j==3:
    c.global_position=Vector3(-608.516,-9.327,143.809)
    c.look_at(Vector3(-615.43,-10.179,150.741))
    c.fov=55.
   if r[0]=="D678":
    var place=[
     [-424.69,-8.722,146.52,-434.61,-5.056,141.35,79.],
     [-423.32,-9.936,154.84,-434.89,-5.203,140.86,64.],
     [-426.78,-9.471,128.168,-434.82,-5.044,137.53,72.],
     [-425.749,-4.814,135.277,-433.994,-2.729,136.43,61.],
     [-427.72,-9.885,145.428,-435.741,-8.544,144.578,61.]][j]
    c.global_position=Vector3(place[0],place[1],place[2])
    c.look_at(Vector3(place[3],place[4],place[5]))
    c.fov=place[6]
   if j==3 and r[0] in ["DDB2","DDE6"]:
    var third=r[0]=="DDB2"
    c.global_position=Vector3(294.526,8.243,-138.719) if third else Vector3(306.843,8.035,-140.548)
    c.look_at(Vector3(294.956,8.411,-134.979) if third else Vector3(306.474,7.769,-137.035))
    c.fov=71. if third else 68.
   if r[0] in ["E3B3","E3B4","E424","DDC3","E2B5"]:
    preload("res://v660/market_checks.gd").compose(c,r[0],j)
   if key=="views/E197-left":c.global_position=Vector3(-403.569,-9.679,155.27)
   if r[0]=="E167":
    var place=[
     [67.8,1.26,-204.23,59.86,7.37,-184.25,57.],
     [85.3,5.61,-185.2,74.,9.1,-173.,77.],
     [49.3,-.56,-196.82,58.4,4.94,-184.8,72.],
     [76.65,5.74,-160.48,72.3,6.37,-162.12,66.],
     [57.87,.31,-191.14,56.5,1.34,-185.5,59.]][j]
    c.global_position=Vector3(place[0],place[1],place[2])
    c.look_at(Vector3(place[3],place[4],place[5]))
    c.fov=place[6]
   if key=="views/CEA8-right":
    c.global_position=Vector3(-230.594,-6.427,366.388)
    c.look_at(Vector3(-234.465,-.71,386.935))
   if key=="views/D65C-left":c.global_position=Vector3(51.386,1.794,25.709)
   if key=="views/osm-1034298916-front":c.global_position=Vector3(-200.764,-4.269,138.806)
   if key=="views/twSZ45-right":c.global_position=Vector3(463.266,-7.994,227.478)
   if j==3 and r[0] in preload("res://v660/door_audit.gd").IDS:
    preload("res://v660/door_audit.gd").detail(district,space,c,r[0])
   # Zakątna faces south. The recess between the party walls faces north.
   if r[0] in ["DC31","DC32","DC33","DC34"]:
    var zakatna={"DC31":[308.98,-23.73,9.52,10.1],"DC32":[319.3,-26.42,7.36,6.73],"DC33":[325.1,-28.38,7.34,6.94],"DC34":[330.6,-27.58,8.19,7.28]}[r[0]]
    var aim=Vector3(zakatna[0],zakatna[2],zakatna[1])
    var outward=Vector3(.286,0.,.958).normalized()
    var along=Vector3(.958,0.,-.286).normalized()
    var eye=aim+outward*zakatna[3]*[1.,.86,.94,.52,1.18][j]+along*[0.,-4.1,4.35,.81,-1.69][j]
    var paving=space.intersect_ray(PhysicsRayQueryParameters3D.create(eye+Vector3.UP,eye-Vector3.UP*10.,1))
    if not paving or paving.normal.y<.85:
     push_error("Zakątna pavement "+key)
    else:
     eye.y=paving.position.y+1.62
     if j==3:aim.y=6.57
     c.global_position=eye
     c.look_at(aim)
     c.fov=[64.,69.,71.,57.,69.][j]
     var facade=space.intersect_ray(PhysicsRayQueryParameters3D.create(eye,aim-outward*.7,1))
     print("TW660 Zakatna view ",JSON.stringify([key,paving.position.y,str(facade.collider.get_path()) if facade else "",facade.position.distance_to(aim) if facade else null]))
   c.reset_physics_interpolation()
   if r[0]=="DBAB" and j==1 and "--historic" in OS.get_cmdline_user_args():
    c.global_position=Vector3(275.5,6.17,-243.6)
    c.look_at(Vector3(270.,10.1,-235.9))
    c.fov=78.
    c.reset_physics_interpolation()
   # Let shadow maps settle after loading the first remote street.
   if i==start and j==0:
    for warmup in 12:await RenderingServer.frame_post_draw
   if key=="views/E08D-detail" and "--historic" in OS.get_cmdline_user_args():
    # Keep the previous optical axis despite the new middle door. The
    # audit above still measures the current door and reports its own target.
    c.global_position=Vector3(310.954772949219,7.64092588424683,-140.97282409668)
    c.look_at(Vector3(309.651519775391,7.46117258071899,-144.268295288086))
    c.fov=52.677490234375
    c.reset_physics_interpolation()
   if r[0]=="DD17" and "--historic" in OS.get_cmdline_user_args():
    var shot7=STARA_VIEWS[j]
    c.look_at(Vector3(shot7[4],shot7[5],shot7[6]))
    c.fov=shot7[7]
    c.reset_physics_interpolation()
   if r[0]=="E08B" and j<3 and "--historic" in OS.get_cmdline_user_args():
    var shot2=OPTIC_VIEWS[j]
    c.look_at(Vector3(shot2[4],shot2[5],shot2[6]))
    c.fov=shot2[7]
    c.reset_physics_interpolation()
   await qa.shot(key)
   if j==4 and "--historic" in OS.get_cmdline_user_args():
    var eye_walk=c.global_position-c.global_basis.x*1.15
    var lane=STARA_VIEWS[5] if r[0]=="DD17" else (STARA_VIEWS[6] if r[0]=="DDE6" else [])
    if r[0]=="E0B4":lane=["",222.26,11.31,-173.05,221.631,11.89,-177.753]
    if r[0]=="D7CD":lane=["",231.559,10.965,-173.774,232.063,11.419,-170.295]
    if r[0]=="D72C":lane=["",239.771,10.657,-176.059,240.528,12.102,-171.608]
    if r[0]=="D7CC":lane=["",248.085,10.45,-177.029,248.442,11.816,-172.89]
    if r[0]=="DDB4":lane=["",324.187,7.671,-115.531,321.365,8.398,-113.24]
    if lane:eye_walk=Vector3(lane[1],lane[2],lane[3])
    if r[0]=="D7D1":eye_walk=Vector3(257.,8.55,-98.)
    var pavement_walk=space.intersect_ray(PhysicsRayQueryParameters3D.create(eye_walk,eye_walk-Vector3.UP*3.2,1))
    if pavement_walk and pavement_walk.normal.y>.84:
     var target_walk=c.global_position-c.global_basis.z*maxf(3.,dist)
     if lane:target_walk=Vector3(lane[4],lane[5],lane[6])
     if r[0]=="D7D1":target_walk=Vector3(243.,12.5,-85.)
     c.global_position=pavement_walk.position+Vector3.UP*1.59
     if r[0]=="E7C8":c.global_position=Vector3(311.719085693359,7.23396253585815,-176.208908081055)
     c.look_at(target_walk)
     c.fov=69.
     c.reset_physics_interpolation()
     await qa.shot("views/"+r[0]+"-pedestrian")
   if j==0 and "--historic" in OS.get_cmdline_user_args():
    var saved=c.global_transform
    var prev_fov=c.fov
    var street_direction=-saved.basis.z
    street_direction.y=0.
    if street_direction.length()>.01:
     c.look_at(c.global_position+street_direction.normalized()*5.+Vector3.UP*.15)
     c.fov=61.
     c.reset_physics_interpolation()
     await qa.shot("views/"+r[0]+"-street")
     c.global_transform=saved
     c.fov=prev_fov
  print("VIEWSET ",i," ",r[0])
 if "--crosscheck" in OS.get_cmdline_user_args():
  for view in [
   ["D8DC-rybny",276.52,10.06,-174.44,262.23,14.71,-171.19,69.],
   ["D8DC-corner",272.103,16.41,-180.218,261.65,16.71,-172.735,72.],
   ["D8DC-east",267.63,9.921,-172.314,262.39,10.431,-171.19,62.],
   ["DD51-windows",197.443,8.922,-85.997,193.159,9.087,-88.381,51.],
   ["D7CA-door",190.342,9.508,-104.012,187.714,9.736,-109.597,54.],
   ["DD20-TCK",210.92,7.92,-49.962,204.61,8.397,-48.369,56.],
   ["D7CA-balcony",171.458,16.152,-122.891,180.543,19.474,-124.941,59.],
   ["D7CA-gable",172.351,21.384,-126.108,180.543,24.313,-124.941,48.],
   ["D7CA-west",162.478,10.26,-129.684,181.09,15.46,-126.44,62.],
   ["DD51-return",173.285,9.278,-102.857,175.422,11.965,-95.146,74.],
   ["D888-top",124.892,22.621,-46.836,136.72,24.924,-50.124,55.],
   ["D888-bay",134.415,15.731,-31.521,139.006,16.449,-38.917,82.],
   ["DAC2-oriel",273.184,8.48,-235.29,293.203,13.512,-245.973,57.],
   ["D889-east",171.753,9.17,-57.586,185.584,13.418,-60.092,59.],
   ["DD51-side",175.159,9.22,-104.391,186.33,13.33,-96.068,74.],
   ["P6-stairs",208.31,7.019,-29.188,214.44,8.891,-24.619,73.],
   ["E191-north",-521.444,2.117,88.983,-532.437,-2.116,102.559,73.],
   ["E191-stairs",-522.11,-11.718,125.163,-527.534,-12.017,127.891,41.],
   ["E191-landing",-524.414,-11.807,146.781,-527.614,-12.153,144.181,49.],
   ["E16F-gate",168.443,10.542,-167.627,162.866,11.911,-178.451,49.],
   ["D712-balcony",75.306,8.722,-154.933,83.477,9.381,-150.821,55.],
   ["DDDE-street",182.733,9.763,-242.773,186.923,11.812,-230.777,67.],
   ["E16F-court",163.142,10.245,-177.163,159.834,11.917,-185.514,67.],
   ["E16F-return",161.142,9.981,-182.241,155.09,10.93,-178.27,61.],
   ["0F7F-tympanum",-360.226,2.035,322.44,-376.299,3.126,321.348,36.],
   ["0F7F-corner",-358.823,-2.61,305.24,-375.838,-.235,319.817,48.],
   ["DDB5-square",45.21,1.128,-203.631,72.126,6.901,-217.75,47.],
   ["E191-roof",-511.114,19.84,146.182,-533.332,5.318,126.551,64.],
   ["DECF-roof",-706.45,-1.69,424.01,-700.13,-6.609,417.06,54.],
   ["P6-mural",209.049,6.857,-24.511,213.489,8.39,-26.192,71.],
   ["P6-slope",213.031,5.381,-13.919,213.818,8.87,-24.991,66.],
   ["DC6E-lane",258.46,10.52,-180.19,257.24,14.35,-174.42,87.],
   ["D889-arcade",155.47,8.06,-52.39,160.317,11.86,-56.847,72.],
   ["D889-overhead",161.085,20.661,-51.84,158.473,10.333,-56.812,61.],
   ["D888-square",116.23,7.881,-44.857,136.454,10.91,-51.782,54.],
   ["D8DC-rynek",268.371,10.11,-117.938,263.35,14.635,-135.66,59.],
   ["D7D0-roof",216.519,21.72,-98.094,209.83,18.483,-119.27,29.],
   ["D7CD-emblem",242.69,12.67,-106.14,244.49,13.463,-120.173,35.],
   ["D7D1-gallery",247.,39.,-103.,232.175,32.2,-85.438,35.],
   ["DABA-column",345.124,4.21,-221.17,350.,4.18,-224.81,44.],
   ["DABA-street",351.52,4.28,-216.,350.,6.38,-235.,68.],
   ["DBAC-utility",194.,24.,-351.,186.,4.,-333.,65.],
   ["DBAC-over",180.,9.,-352.,179.,19.,-316.,60.],
   ["E813-west",165.,2.77,-335.,178.,2.96,-334.,59.],
   ["Gajda-over",370.6,26.,3.1,350.9,1.8,-19.,66.],
   ["Gajda-model",353.39,3.297,-4.684,352.22,2.573,-6.14,44.],
   ["Gajda-wall",355.067,3.418,-12.638,345.45,7.672,-9.288,62.],
   ["Gajda-steps",351.114,3.475,-14.634,347.94,5.117,-28.61,64.],
   ["D6-bern",332.,.35,9.12,339.37,.68,11.22,57.],
   ["D6-north",350.4,.74,3.76,341.9,1.77,2.72,53.],
   ["DBAC-roof",137.,62.,-302.,180.,38.,-308.,46.],
   ["DBAC-west",139.91,13.63,-324.5,162.,21.49,-309.25,61.],
   ["DBAC-south",170.,18.,-260.,180.,22.,-299.,68.],
   ["D706-gate",171.6,5.722,-236.3,167.99,5.83,-241.38,48.],
   ["D70A-corner",129.2,5.014,-216.7,119.56,13.66,-219.95,76.],
   ["D70A-frieze",123.4,16.53,-208.24,114.96,17.207,-216.11,49.],
   ["D706-roof",171.,25.,-231.,167.,15.,-251.,46.],
   ["D709-roof",146.,22.,-218.,137.,13.,-232.,51.],
   ["DD15-roof",362.,19.,-200.,375.,10.,-216.,57.],
   ["D99D-dome",99.,29.,-182.,91.82,19.5,-202.,48.],
   ["D99D-relief",92.,15.6,-190.,92.,15.3,-198.,67.],
   ["D647-clearance",208.,16.,-238.,208.,8.,-224.,55.],
   ["D647-overview",210.,39.,-230.,206.,7.,-223.,57.],
   ["Bastion-detail",208.58,8.48,-219.7,208.,7.86,-217.48,52.],
   ["D889-return",145.47,7.44,-51.96,163.62,9.42,-56.9,59.],
   ["0755-gable",335.,16.,-8.,352.,11.714,14.,64.],
   ["0755-lantern",330.,27.,21.,353.,9.574,13.,54.],
   ["D647-plinth",213.52,7.814,-235.81,211.94,7.587,-230.3,37.],
   ["D647-gallery",213.57,8.335,-234.47,205.81,10.091,-218.99,51.],
   ["P6-continuation",563.52,4.027,-156.91,637.91,4.78,-173.85,59.],
   ["P6-return",687.98,3.942,-185.79,591.07,5.178,-163.08,61.],
   ["D889-passage",173.08,7.36,-57.81,152.,9.58,-55.,54.],
   ["Watok-pair",446.18,-8.126,172.806,447.207,-8.292,172.813,39.],
   ["Watok-bridge",446.297,-7.949,159.4,446.189,-8.741,169.14,62.],
   ["Watok-bend",445.572,-8.074,173.627,457.87,-10.727,170.122,64.],
   ["D7D1-F37",229.35,8.23,-52.,240.,13.875,-73.,53.],
   ["D719-finial",151.18,49.12,-106.5,127.195,61.74,-143.458,51.],
   ["D719-east",194.25,9.756,-98.51,145.,32.12,-139.,58.],
   ["D887-cornice",224.,7.14,-59.,198.,18.,-65.,61.],
   ["D887-ridge",218.,26.,-78.,187.,22.,-62.,61.],
   ["D7D1-nw",218.,8.26,-104.,236.,16.,-83.,63.],
   ["1290-yard",-102.,-.47,130.,-117.,2.1,116.,56.],
   ["DF82-east",-567.,-7.5,317.,-626.,13.,339.,65.],
   ["DE03-roof",-530.,26.,263.,-544.,2.,209.,61.],
   ["DE03-back",-548.,-7.9,158.,-545.,-3.,182.,68.],
   ["DE03-rear",-575.,-1.,171.,-551.,-3.,196.,63.],
   ["D7D1-north",244.,8.94,-117.,240.,15.,-87.,67.],
   ["D7D1-side",271.,7.86,-86.,240.,14.,-80.,58.],
   ["D719-tower",172.9,10.4,-109.82,143.,33.6,-135.,71.],
   ["D719-spire",154.,8.4,-93.,139.,29.9,-130.,74.],
   ["0F7E-west",-22.,-4.9,219.,4.,-1.,191.,57.]]:
   c.global_position=Vector3(view[1],view[2],view[3])
   c.look_at(Vector3(view[4],view[5],view[6]))
   c.fov=view[7]
   c.reset_physics_interpolation()
   await qa.shot("proof-"+view[0])
 if "--historic" in OS.get_cmdline_user_args():
  historic_physics(district,space)
  var island=district.get_node("Lot_E7C8")
  var blocked=[]
  var footing=[]
  for side in 4:
   var rot=Basis(Vector3.UP,side*PI/2.)
   for step in range(-10,11):
    var at=island.global_transform*(rot*Vector3(step*.345,0.,3.45))
    var ground=space.intersect_ray(PhysicsRayQueryParameters3D.create(at+Vector3.UP,at-Vector3.UP*2.,1))
    var reach=space.intersect_ray(PhysicsRayQueryParameters3D.create(at+Vector3.UP*.43,at+Vector3.UP*1.94,1))
    if ground.is_empty() or not reach.is_empty():blocked.append([side,step])
    else:footing.append(ground.position.y)
  print("TW_BIMA perimeter ",footing.size()," blocked ",blocked)
  if not blocked.is_empty():qa.bad+=1
  for view in [
   ["DAC3-corner",278.747,8.724,-237.937,283.855,10.693,-230.41,81.0],
   ["DAC3-front",293.304,6.69,-240.432,291.335,10.0,-229.915,74.0],
   ["DAC3-door",292.605,6.11,-236.697,291.335,6.45,-229.915,70.0],
   ["DAC3-roof",293.36,13.64,-240.727,291.335,15.15,-229.915,53.0],
   ["DAC4-front",304.808,6.16,-238.085,302.44,10.0,-227.65,74.0],
   ["DAC4-door",303.967,5.58,-234.379,302.44,5.92,-227.65,70.0],
   ["DAC4-roof",304.875,13.11,-238.377,302.44,15.68,-227.65,53.0],
   ["DC5F-front",313.541,5.81,-235.869,310.57,8.0,-225.59,74.0],
   ["DC5F-door",312.486,5.23,-232.219,310.57,5.57,-225.59,70.0],
   ["DC5F-roof",313.624,12.76,-236.157,310.57,12.03,-225.59,53.0],
   ["DB72-front",327.737,5.55,-230.068,323.27,7.23,-220.345,74.0],
   ["DB72-door",326.15,4.97,-226.615,323.27,5.31,-220.345,70.0],
   ["DB72-roof",327.862,12.5,-230.341,323.27,10.75,-220.345,53.0],
   ["D7A6-front",339.304,5.18,-224.901,335.045,9.17,-215.085,74.0],
   ["D7A6-door",337.792,4.6,-221.415,335.045,4.94,-215.085,70.0],
   ["D7A6-roof",339.424,12.13,-225.176,335.045,15.0,-215.085,53.0],
   ["DB73-front",352.199,4.87,-219.234,347.855,9.0,-209.455,74.0],
   ["DB73-door",350.656,4.29,-215.761,347.855,4.63,-209.455,70.0],
   ["DB73-roof",352.321,11.82,-219.508,347.855,14.97,-209.455,53.0],
   ["DB74-front",367.392,6.11,-212.299,362.27,8.96,-202.475,78.0],
   ["DB74-door",365.587,4.53,-208.839,362.27,4.57,-202.475,72.0],
   ["DD15-end",383.42,5.25,-194.55,387.51,6.45,-204.32,68.0],
   ["DD15-chamfer",352.32,4.87,-215.33,358.58,6.07,-219.21,75.0],
   ["DB74-forteczna",377.81,4.14,-199.78,366.97,9.37,-199.13,77.0],
   ["DB74-east",375.91,5.08,-205.38,365.24,9.12,-200.85,74.0],
   ["E093-square",384.924,6.32,-186.301,391.935,9.21,-167.57,57.0],
   ["square-west",372.72,4.68,-200.64,384.18,5.16,-181.45,72.0],
   ["square-east",400.42,3.83,-181.74,368.68,6.41,-191.67,71.0],
   ["square-overview",387.26,27.23,-201.11,380.41,2.4,-182.95,76.0],
   ["square-wall",383.57,4.66,-192.21,370.1,5.33,-173.05,64.0],
   ["walowa-turn",386.15,3.78,-195.11,406.49,5.29,-173.21,69.0],
   ["DB74-west-lower",359.319,5.23,-212.013,356.045,6.51,-205.721,78.0],
   ["DB74-west-upper",360.561,12.41,-211.369,357.29,13.58,-205.072,65.0],
   ["twL02-walowa",404.3,4.54,-171.0,417.1,7.27,-160.93,69.0],
   ["twL02-hip",392.13,11.71,-194.92,416.95,12.07,-180.08,54.0],
   ["twL02-junction-east",412.2,13.42,-135.98,426.52,12.41,-147.14,56.0],
   ["twL02-pitch",396.18,19.66,-151.97,421.98,11.27,-158.77,59.0],
   ["walowa-exit",404.0,3.6,-179.66,419.39,4.2,-124.501,69.0],
   ["DB74-roof",367.356,13.68,-212.229,362.27,15.77,-202.475,53.0],
   ["DABB-gate",312.13,5.64,-234.0,312.86,5.03,-240.38,56.0],
   ["DABB-arches",318.54,5.05,-229.4,321.0,5.46,-236.82,59.0],
   ["DABB-crown",325.92,12.95,-225.0,321.0,14.1,-237.0,54.0],
   ["D648-shops",245.0,7.14,-245.4,246.7,7.94,-235.0,78.0],
   ["DBAB-figure",277.26,6.11,-236.27,274.62,5.63,-232.48,46.0],
   ["lwowska",350.0,4.26,-216.6,388.0,5.0,-195.0,69.0],
   ["toward37",299.32,5.71,-235.01,334.15,6.06,-220.43,62.0],
   ["D719-porch",156.006,9.537,-129.999,147.555,11.44,-129.048,58.],
   ["D719-door",151.535,9.46,-129.48,146.69,9.931,-128.95,53.],
   ["D719-shrine",145.24,9.11,-115.3,143.43,12.72,-125.69,60.],
   ["D719-aisle",168.4,9.24,-116.1,157.5,13.3,-132.53,54.],
   ["E7C8-wall",326.5,5.74,-190.6,327.5,7.53,-177.6,54.],
   ["D7D1-attic",265.74,16.71,-90.84,251.73,17.73,-84.94,43.],
   ["D7D1-entry",261.86,8.12,-88.52,251.72,8.32,-84.94,56.],
   ["D648-store",240.,7.1,-242.4,239.5,8.,-236.1,72.],
   ["DBAB-walowa",270.1,6.8,-244.7,268.,8.15,-236.3,67.],
   ["DBAB-rybna",279.,6.5,-237.,272.,9.2,-230.,72.],
   ["D7D1-north",244.,8.94,-117.,240.,15.,-87.,67.],
   ["D7D1-side",271.,7.86,-86.,240.,14.,-80.,58.],
   ["D7D1-main",245.3,8.05,-65.4,242.42,9.2,-72.88,52.],
   ["E7C8-roof",315.,12.,-166.,327.57,9.3,-177.61,43.],
   ["E7C8-vault",329.32,6.83,-175.92,327.5,9.18,-177.57,77.],
   ["E7C8-path",322.51,6.84,-172.71,327.56,7.98,-177.6,71.],
   ["burek-aisle",170.,-5.1,121.5,181.,-5.6,116.4,60.],
   ["D7D1-portal",254.,7.9,-68.,251.7,9.3,-76.3,52.],
   ["rynek",283.,21.,-56.,228.,16.,-92.,58.],
   ["E7C8-corner",319.,6.62,-167.,327.57,8.35,-177.61,57.],
   ["E7C8-close",330.,6.62,-170.,327.57,8.35,-177.61,72.],
   ["E7C8-square",327.,6.62,-159.,327.57,8.35,-177.61,52.],
   ["burek",160.,-4.4,125.,185.,-4.9,116.,63.],
   ["walowa",245.44,7.73,-244.108,292.,9.,-241.,67.],
   ["east",311.86,7.51,-233.89,352.,7.,-215.,63.],
   ["DAC2-walowa",298.6,6.1,-230.73,300.6,11.46,-244.4,71],
   ["DAC2-gate",297.24,5.92,-235.35,299.98,6.06,-244.48,46],
   ["DAC2-corner",277.18,5.68,-233.9,291.5,11.67,-246.2,58],
   ["DAC2-dormer",296.91,17.23,-234.67,295.8,19.65,-245.49,48],
   ["DBAB-sign",275.76,6.434,-237.79,270.32,7.36,-233.86,56],
   ["DB72-gallery",313.409,5.23,-197.226,317.15,7.982,-209.542,56],
   ["D7A6-gallery",325.67,5.041,-192.418,330.934,9.43,-205.1,62],
   ["DB73-gallery",337.363,4.995,-188.343,342.826,9.11,-199.999,65],
   ["DB74-gallery",352.608,8.231,-186.521,356.561,10.031,-193.068,94],
   ["Waska-walk",348.161,4.591,-193.348,323.367,6.192,-205.494,71],
   ["Waska-roof",333.29,18.998,-182.059,337.731,12.761,-202.499,67],
   ["DB72-yard",317.19,5.146,-204.765,320.623,6.182,-208.713,85],
   ["D7A6-yard",328.882,4.92,-199.49,330.519,6.122,-205.18,77],
   ["DB73-yard",344.68,4.607,-192.72,345.389,6.653,-198.693,84],
   ["DB74-yard",355.457,4.384,-187.246,356.598,6.136,-193.078,84],
   ["E7C8-portal",313.409,5.646,-198.44,312.585,6.263,-191.512,58],
   ["E7C8-risers",345.174,4.611,-195.901,340.818,4.117,-191.448,69],
   ["E7C8-landing",333.528,6.444,-187.714,338.917,4.839,-190.586,78],
   ["DC35-street",374.189,5.571,-94.614,384.55,7.833,-97.101,58],
   ["DC35-sign",379.189,5.053,-99.911,384.167,5.653,-99.171,63],
   ["DC35-roof",377.699,13.787,-97.866,384.614,11.535,-96.916,60],
   ["DC35-join",377.316,5.648,-102.118,383.448,7.466,-101.646,72],
   ["DC36-side",373.33,6.41,-105.438,382.251,9.198,-107.4,79],
   ["DC36-awning",379.389,5.463,-102.872,383.178,5.52,-103.194,62],
   ["DC36-lamp",378.621,5.568,-116.542,380.987,7.166,-113.167,58],
   ["Waska-upper",328.68,6.795,-185.79,331.35,8.12,-205.18,65],
   ["DB73-lane",336.68,4.954,-192.982,342.826,7.248,-199.999,84],
   ["E7C8-benches",321.79,7.292,-157.825,320.673,5.875,-164.481,67],
   ["E7C8-court",320.779,7.551,-162.43,318.441,6.182,-189.641,66],
   ["E7C8-lane",340.054,5.176,-196.837,321.682,5.319,-190.981,76],
   ["E7C8-approach",324.257,6.439,-150.488,316.521,6.601,-191.045,49],
   ["E7C8-stairs",333.29,6.178,-180.829,340.384,5.624,-190.439,69],
   ["E7C8-north",317.027,17.093,-195.043,329.975,4.522,-181.499,71],
   ["Waska-west",312.48,5.51,-184.28,334.34,8.48,-201.54,65],
   ["Waska-east",347.16,4.84,-181.87,326.48,7.36,-205.71,60],
   ["Waska-bima",328.68,5.28,-185.79,331.35,8.12,-205.18,65],
   ["E08F-gallery",346.081,6.57,-169.187,342.586,9.463,-162.217,75],
   ["E08F-view",319.35,6.328,-170.87,334.887,10.869,-160.785,55],
   ["E08F-eaves",329.633,17.432,-165.967,333.994,14.61,-165.437,73],
   ["E08F-back",349.26,7.312,-161.923,345.069,10.12,-156.96,97],
   ["E090-wing",339.676,5.854,-175.88,352.875,9.52,-171.843,61],
   ["E090-gable",346.941,5.98,-160.879,353.671,10.223,-159.443,89],
   ["E090-alley",344.55,5.78,-174.44,352.49,6.476,-156.781,61],
   ["E090-join",346.071,16.42,-164.715,353.784,15.451,-161.295,68],
   ["E090-path",350.95,5.798,-149.076,345.65,6.585,-171.718,75],
   ["E08F-side",352.167,6.01,-155.141,345.65,10.036,-156.76,85],
   ["E08F-bima",319.84,6.12,-161.815,334.9,10.05,-159.72,59],
   ["E08F-stair",327.172,6.369,-156.536,334.965,9.561,-158.07,77],
   ["E08F-grille",330.13,6.41,-163.44,333.851,6.25,-166.19,68],
   ["E08F-north",333.26,6.418,-176.26,336.058,9.302,-170.13,86],
   ["E08F-roof",325.35,19.94,-155.18,339.2,16.91,-158.548,53],
   ["E08F-front",340.841,6.14,-144.688,341.44,8.781,-149.727,93],
   ["E08F-entry",340.63,6.171,-145.302,341.488,6.03,-149.715,68],
   ["E08F-lane",348.53,6.119,-145.71,345.396,9.01,-154.81,81],
   ["E090-doors",359.103,5.46,-146.339,359.615,5.736,-150.757,74],
   ["E090-hinges",360.279,5.168,-147.465,361.355,5.656,-150.937,77],
   ["E090-plaque",357.46,5.338,-147.747,357.426,6.51,-150.545,77],
   ["E090-front",360.023,5.604,-146.108,359.68,7.176,-150.722,96],
   ["E090-roof",360.75,14.653,-146.99,360.872,13.943,-152.162,68],
   ["E090-link",363.456,5.417,-147.219,363.676,7.49,-151.236,81],
   ["E090-west",355,5.63,-148.3,360,6.2,-150.7,74],
   ["DD16-sign",369.317,5.464,-149.966,371.012,6.536,-151.044,92],
   ["DD16-portal",367.978,5.785,-145.868,371.195,6.155,-147.764,77],
   ["DD16-street",366.966,5.233,-147.237,371.042,7.372,-150.378,91],
   ["DD16-roof",366.641,13.778,-148.889,371.614,12.859,-150.735,69],
   ["DD16-north",369.644,5.168,-158.225,370.765,6.435,-154.816,78],
   ["E091-front",367.311,5.433,-145.942,366.27,6.977,-151.411,76],
   ["E091-grille",367.305,5.011,-148.264,367.007,5.056,-151.522,56],
   ["E091-arch",369.554,5.088,-146.992,369.788,6.867,-153.756,77],
   ["E091-return",369.653,4.691,-157.825,369.653,6.079,-152.061,78],
   ["E091-roof",366.524,12.847,-146.917,365.863,11.971,-152.665,66],
   ["DD16-join",367.287,5.502,-146.839,371.571,7.182,-146.565,85],
   ["DCF6-shop",373.647,5.46,-134.81,368.397,5.714,-133.087,60],
   ["DCF6-entry",370.505,5.249,-143.903,366.145,5.168,-142.397,66],
   ["DCF6-street",372.54,5.553,-139.18,367.23,7.648,-137.895,97],
   ["DCF6-upper",372.235,10.965,-139.107,367.23,10.899,-137.895,90],
   ["DCF6-north",362.335,4.935,-150.23,362.392,5.4,-145.632,77],
   ["DCF6-walk",374.864,5.822,-122.814,367.525,6.027,-138.312,54],
   ["DCF6-pavement",371.92,5.48,-136.02,367.16,6.11,-138.18,89],
   ["DCF6-drain",372.911,5.411,-129.866,368.978,6.18,-130.689,66],
   ["DCF3-red",376.792,5.66,-117.904,373.051,5.67,-116.801,63],
   ["DCF3-south",370.849,5.727,-104.986,367.218,8.448,-112.74,80],
   ["DCF3-upper",377.424,8.841,-124.363,371.376,9.558,-122.49,92],
   ["DCF3-steps",373.753,5.491,-129.77,370.285,5.526,-126.181,68],
   ["DCF3-east",378.72,5.32,-119.98,371.54,7.17,-122.13,77],
   ["DCF3-door",375.85,5.29,-116.88,373.21,5.48,-116.81,65],
   ["DCF3-corner",379.72,5.3,-107.35,373.43,7.46,-115.14,66],
   ["DC36-blends",384.181,5.142,-119.596,385.15,5.753,-114.0,66],
   ["DC36-upper",383.52,8.231,-120.085,385.15,9.814,-114.0,93],
   ["DC36-lantern",392.8,5.044,-121.727,385.612,7.752,-114.115,63],
   ["DC36-corner",374.6,5.45,-118.97,381.16,8.11,-112.74,63],
   ["E6DF-return",398.761,7.982,-87.66,395.178,7.95,-87.634,79],
   ["E6DF-full",390.655,6.37,-72.537,391.046,8.802,-82.857,82],
   ["E6DF-facade",382.818,6.883,-92.31,386.498,8.894,-87.597,94],
   ["E6DF-portal",384.814,5.217,-88.061,386.617,5.39,-87.528,102],
   ["E6DF-annex",399.512,7.004,-80.846,395.704,7.986,-85.355,87],
   ["E6DF-windows",385.113,8.232,-87.028,386.119,8.739,-89.763,99],
   ["E6DF-south",390.244,6.052,-73.205,391.114,9.725,-82.49,71],
   ["E6DF-link",398.861,6.223,-77.765,394.687,8.314,-83.216,82],
   ["E6DF-planters",388.451,5.291,-78.843,391.693,4.27,-82.23,63],
   ["E6DF-lettering",392.073,8.836,-76.803,391.491,9.09,-82.666,48],
   ["E6DF-sign",385.159,5.538,-87.735,386.636,6.791,-87.247,81],
   ["E6DF-step",385.153,4.548,-86.927,386.448,3.719,-87.222,78],
   ["E6DF-shop",385.718,5.533,-85.542,386.331,5.362,-88.636,80],
   ["E6DF-dormer",384.591,13.858,-89.565,387.603,13.474,-87.043,92],
   ["E6DF-gable",388.521,13.15,-77.469,391.538,12.433,-82.819,66],
   ["E6DF-east",398.761,7.982,-85.142,394.875,8.299,-88.443,81],
   ["E6DF-roof",389.127,26.485,-79.963,390.101,12.014,-87.456,68],
   ["E6DF-west",382.84,5.59,-91.96,386.576,7.15,-87.77,83],
   ["E6DF-entry",385.09,5.65,-86.34,386.61,5.84,-87.19,90],
   ["DDB3-street",285.873,8.56,-138.14,281.921,12.41,-131.764,83],
   ["DDB3-corner",268.154,8.71,-133.718,274.179,13.07,-129.716,76],
   ["E092-upper",367.681,8.472,-137.575,373.624,9.282,-139.234,98],
   ["E092-portal",370.996,5.251,-134.903,374.205,5.087,-137.336,69],
   ["E092-plaster",373.392,5.301,-123.095,377.753,5.481,-125.27,72],
   ["E092-garden",379.362,5.09,-125.31,382.398,7.045,-131.477,83],
   ["E092-leaf",375.481,5.068,-127.886,379.111,5.02,-128.71,68],
   ["E092-bench",380.941,5.021,-126.245,377.753,6.011,-132.72,74],
   ["E092-gate",373.075,5.183,-121.398,376.994,5.648,-129.712,68],
   ["E092-gable",396.2,4.54,-117.09,381.04,10.06,-130.14,53],
   ["E092-street",393.23,4.94,-117.95,378.596,7.23,-133.11,53],
   ["E092-entry",368.189,4.943,-141.67,372.34,4.715,-143.726,59],
   ["E092-side",369.76,5.188,-131.087,372.382,7.738,-142.054,72],
   ["E092-plan",382.648,42.13,-134.17,382.37,4.31,-138.82,61],
   ["BP4-west",383.3,5.4,-114.56,395.65,7.53,-123.08,60],
   ["BP4-roof",382.68,15.36,-129.627,397.222,14.555,-131.83,65],
   ["BP4-door",396.965,4.832,-120.674,396.257,4.867,-125.327,59.],
   ["BP4-walk",418.169,4.474,-127.745,409.53,7.749,-135.024,66.],
   ["BP4-lamps",391.11,5.34,-116.79,403.07,8.92,-125.85,54.],
   ["BP4-corner",421.13,5.55,-121.35,402.51,9.79,-134.43,62],
   ["BP4-front",399.51,5.86,-118.67,401.31,9.47,-129.69,78],
   ["DCF8-front15",340.07,6.53,-148.28,340.81,8.06,-143.42,83],
   ["DCF8-doors15",340.47,6.54,-146.57,340.77,6.36,-143.46,86],
   ["DCF8-left15",341.81,6.57,-146.51,342.13,6.37,-143.56,68],
   ["DCF8-lamp15",341.81,7.27,-146.32,341.47,7.85,-143.54,69],
   ["DCF8-sign15",339.91,7.23,-145.86,339.82,7.53,-143.29,71],
   ["DCF8-shop15",339.24,6.22,-146.03,340.13,6.32,-143.37,63],
   ["DCF8-rise15",340.15,9.26,-147.51,340.88,9.49,-143.47,72],
   ["DCF8-roof15",339.74,11.87,-148.82,340.82,11.37,-143.44,78],
   ["DCF8-join15",338.17,7.05,-146.14,338.65,7.82,-143.1,74],
   ["DCF8-along15",343.13,6.42,-146.09,338.72,7.61,-143.12,78],
   ["DCF8-to1515",335.14,6.83,-144.97,340.38,7.45,-143.46,81],
   ["DCF8-yard15",346.62,6.56,-119.55,345.4,8.71,-123.67,88],
   ["DCF8-grille15",344.89,6.61,-120.88,344.62,6.65,-123.52,72],
   ["DCF8-gate15",347.16,6.53,-121.35,346.22,6.33,-123.88,67],
   ["DCF8-stairs15",346.82,5.75,-121.87,346.35,5.25,-123.89,69],
   ["DCF8-sash15",346.33,10.48,-120.2,345.4,11.44,-123.62,72],
   ["DCF8-ridge15",346.94,14.05,-119.16,345.23,13.43,-123.68,78],
   ["DCF8-seam15",344.23,7.19,-119.96,343.48,8.43,-123.19,74],
   ["DCF8-lane15",342.26,6.72,-120.57,346.71,7.21,-123.97,75],
   ["DCF8-end15",342.66,10.48,-147.04,342.99,11.61,-143.72,81],
   ["DCF8-endroof15",341.81,14.62,-147.8,342.48,13.27,-141.67,81],
   ["DCF8-kreta15",348.26,6.53,-121.15,347.29,6.77,-124.09,76],
   ["DCF8-kroof15",347.88,13.13,-120.68,347.19,13.89,-124.31,74],
   ["DCF9-front13",332.12,7.15,-148.13,333.51,10.03,-142.17,87],
   ["DCF9-row13",332.74,7.09,-146.07,333.53,7.04,-142.1,94],
   ["DCF9-steps13",336.09,6.78,-145.21,336.97,6.34,-142.77,75],
   ["DCF9-wood13",334.41,6.89,-145.52,335.19,6.82,-142.55,76],
   ["DCF9-case13",332.19,6.98,-145.02,332.18,7.09,-141.91,76],
   ["DCF9-sign13",329.64,7.13,-144.12,330.02,7.98,-141.52,75],
   ["DCF9-shop13",329.04,6.67,-143.73,329.98,6.73,-141.45,72],
   ["DCF9-rise13",332.29,11.63,-147.56,333.62,12.21,-142.01,85],
   ["DCF9-eave13",331.86,15.92,-148.36,333.71,15.29,-142.13,85],
   ["DCF9-from1113",326.914,7.32,-143.72,332.73,7.98,-142.06,82],
   ["DCF9-to1113",334.22,7.04,-145.64,328.52,7.84,-141.15,81],
   ["DCF9-pipes13",327.72,7.83,-144.32,328.49,8.35,-141.12,74],
   ["DCF9-roof1113",327.27,15.72,-146.39,328.53,15.86,-141.14,76],
   ["DCF9-yard13",339.77,7.15,-117.67,338.7,9.12,-122.09,92],
   ["DCF9-west13",336.46,6.82,-118.66,335.42,7.06,-121.37,77],
   ["DCF9-east13",342.76,6.81,-119.98,342.13,7.18,-122.91,77],
   ["DCF9-grates13",340.37,7.03,-119.59,339.16,7.57,-122.21,85],
   ["DCF9-upper13",339.81,10.32,-117.84,338.52,11.41,-122.1,82],
   ["DCF9-ridge13",339.93,14.07,-117.83,338.54,13.8,-122.16,83],
   ["DCF9-seam13",334.87,7.12,-118.11,334.05,7.67,-121.05,82],
   ["DCF9-sight13",332.91,7.12,-117.81,337.08,7.53,-121.71,81],
   ["DCFA-front11",324.41,7.41,-146.56,325.74,10.43,-140.52,83],
   ["DCFA-door11",323.73,7.15,-143.04,324.19,7.12,-140.18,65],
   ["DCFA-shop11",326.52,7.025,-143.9,327,7.25,-140.93,71],
   ["DCFA-feet11",325.28,6.56,-143.2,325.97,6.08,-140.48,92],
   ["DCFA-rise11",324.61,11.19,-145.21,325.79,12.41,-140.54,76],
   ["DCFA-roof11",324.27,16.35,-146.87,325.74,16.36,-140.52,75],
   ["DCFA-to911",327.17,7.48,-143.27,322.34,8.17,-139.73,77],
   ["DCFA-from911",320.74,7.475,-142.426,325.12,8.25,-140.54,75],
   ["DCFA-joint11",322.37,14.7,-143.58,323.065,15.77,-139.92,73],
   ["DCFA-yard11",332.46,7.09,-116.98,331.34,10.41,-120.44,99],
   ["DCFA-grate11",332.29,6.99,-117.84,331.17,7.15,-120.37,86],
   ["DCFA-east11",333.99,7.15,-118.48,332.77,7.03,-120.776,73],
   ["DCFA-west11",329.66,7.15,-117.73,329.94,7.195,-120.14,75],
   ["DCFA-balcony11",332.2,12.09,-116.96,331.37,12.96,-120.312,89],
   ["DCFA-rails11",332.49,14.63,-117.28,331.17,13.65,-120.45,88],
   ["DCFA-vents11",332.31,16.53,-117.03,331.34,16.41,-120.44,78],
   ["DCFA-return11",321.3,7.33,-125.85,327.61,10.29,-123.63,94],
   ["DCFA-sash11",323.58,11.452,-126.09,326.54,11.35,-126.94,86],
   ["DCFA-corner11",326.55,7.31,-118.94,328.277,9.23,-120.41,88],
   ["DCFA-behind911",322.45,9.41,-125.84,325.402,11.21,-129.53,93],
   ["DCFA-upper911",322.6,15.89,-126.01,325.66,17.92,-129.62,84],
   ["DDB2-whole3",295.716,8.243,-139.731,296.212,8.178,-135.185,73],
   ["DDB2-fixing3",297.986,9.614,-122.031,299.637,9.77,-123.582,76],
   ["DDB2-both3",293.535,8.394,-139.324,294.793,8.631,-134.785,71],
   ["DDB2-lip3",298.091,18.994,-121.979,297.768,18.919,-123.644,95],
   ["DDB2-seam3",301.062,17.933,-122.546,302.364,17.461,-124.835,56],
   ["DDB2-front3",294.89,9.25,-140.191,295.81,11.616,-134.79,94],
   ["DDB2-row3",295.18,8.35,-138.768,295.991,8.72,-134.84,93],
   ["DDB2-step3",295.133,7.777,-137.518,296.337,7.205,-135.137,68],
   ["DDB2-entry3",295.948,8.121,-138.676,296.258,8.536,-134.936,68],
   ["DDB2-mail3",294.634,8.461,-136.612,296.411,8.532,-134.872,67],
   ["DDB2-glass3",293.206,8.515,-137.138,293.456,9.418,-134.453,68],
   ["DDB2-utility3",294.13,7.565,-136.729,294.86,7.392,-134.785,66],
   ["DDB2-window3",297.43,8.157,-137.764,298.588,8.782,-135.264,72],
   ["DDB2-lamp3",294.845,10.643,-136.797,292.338,11.589,-135.078,58],
   ["DDB2-upper3",294.807,13.787,-139.277,295.953,14.407,-134.771,86],
   ["DDB2-eave3",294.902,16.843,-139.276,295.855,16.488,-134.764,88],
   ["DDB2-angle3",291.294,8.09,-136.531,296.348,9.37,-134.96,80],
   ["DDB2-east3",300.038,7.949,-137.953,293.569,8.364,-134.526,78],
   ["DDB2-join5",299.132,8.414,-138.21,299.827,9.332,-135.547,79],
   ["DDB2-roof5",298.721,16.992,-139.807,299.766,17.705,-135.475,74],
   ["DDB2-rear3",299.31,9.952,-122.172,298.764,10.183,-123.834,111],
   ["DDB2-gable3",299.21,17.288,-122.17,298.86,17.064,-123.856,111],
   ["DDE6-bracket5",302.75,9.556,-138.87,304.029,10.26,-136.873,58],
   ["DDE6-rake5",306.167,18.42,-122.148,308.209,17.607,-126.282,76],
   ["DDE6-recess5",305.889,7.805,-138.908,307.985,7.794,-137.388,71],
   ["DDE6-front5",303.348,9.027,-142.263,304.52,11.148,-136.417,92],
   ["DDE6-row5",303.536,7.93,-140.462,304.51,7.84,-136.573,94],
   ["DDE6-entry5",307.485,7.741,-140.423,308.083,7.669,-137.109,75],
   ["DDE6-step5",306.937,6.977,-139.378,307.955,6.504,-137.111,60],
   ["DDE6-windows5",303.787,7.57,-139.545,304.192,7.538,-136.33,77],
   ["DDE6-door5",300.463,7.72,-138.607,300.987,7.748,-135.742,75],
   ["DDE6-above5",303.767,11.14,-141.226,304.559,11.372,-136.511,87],
   ["DDE6-attic5",303.476,15.88,-142.054,304.531,15.459,-136.403,86],
   ["DDE6-joint7",308.56,8.063,-140.522,309.226,8.942,-137.331,74],
   ["DDE6-pipe7",308.463,14.068,-140.967,309.25,14.893,-137.34,77],
   ["DDE6-stara5",314.489,7.65,-140.307,307.459,7.91,-136.961,82],
   ["DDE6-west5",299.817,7.965,-137.236,307.265,8.61,-136.95,81],
   ["DDE6-yard5",307.44,8.413,-120.223,306.487,10.232,-125.878,86],
   ["DDE6-roof5",307.806,16.847,-120.685,306.91,16.408,-125.912,85],
   ["DD17-split7",317.718,19.68,-129.526,315.214,17.607,-132.723,78],
   ["E0B2-front14",265.992,10,-177.278,265.127,12.23,-183.67,89],
   ["E0B2-shop14",265.731,8.95,-178.837,265.077,8.97,-183.663,58],
   ["E0B2-panel14",266.382,9.1,-180.136,265.89,9.13,-183.773,54],
   ["E0B2-door14",263.77,8.92,-179.904,263.294,8.91,-183.422,64],
   ["E0B2-frame14",265.768,12.83,-178.862,265.117,12.67,-183.668,55],
   ["E0B2-top14",266.575,16.9,-178.568,265.87,16.24,-183.77,51],
   ["E0B2-join14",262.352,9.71,-177.784,261.51,12.14,-183.18,85],
   ["E0B2-lamp14",270.421,9.78,-181.087,268.675,10,-184.15,51],
   ["E0B2-stone14",270.461,8.22,-181.99,268.903,7.98,-184.181,55],
   ["E0B2-angle14",274.403,9.31,-179.032,267.971,11.86,-185.77,79],
   ["E0B2-back14",261.3,9.48,-178.994,266.465,11.2,-183.851,85],
   ["E0B2-square2",281.658,9.83,-192.178,268.668,12.38,-191.665,53],
   ["E0B2-edge2",277.179,8.76,-184.705,268.703,11.96,-190.765,69],
   ["E0B2-ground2",278.086,8.56,-191.887,268.674,8.91,-191.515,53],
   ["E0B2-gate2",272.369,8.84,-192.201,268.652,8.78,-192.054,64],
   ["E0B2-iron2",272.159,8.76,-196.006,268.502,8.87,-195.861,64],
   ["E0B2-blind2",274.187,13.97,-187.219,268.852,14.4,-187.008,72],
   ["E0B2-rail2",272.707,11.86,-188.201,268.78,11.51,-188.817,55],
   ["E0B2-middle2",275.394,14.68,-192.401,268.649,14.36,-192.134,62],
   ["E0B2-right2",274.989,13.6,-196.568,268.484,14.18,-196.311,63],
   ["E0B2-roof2",277.073,19.73,-191.947,268.35,16.71,-191.602,61],
   ["E0B2-toward2",274.659,8.88,-199.607,268.689,11.64,-191.135,69],
   ["E0B2-name2",271.994,9.82,-186.502,268.912,10.05,-185.469,51],
   ["E0B3-front12",255.264,11.44,-175.757,254.384,12.37,-182.208,83],
   ["E0B3-toward12",247.42,10.22,-175.696,253.165,12.21,-182.041,77],
   ["E0B3-back12",262.963,9.86,-177.989,255.345,12.04,-182.339,74],
   ["E0B3-left12",251.166,10.18,-176.722,250.49,10.5,-181.676,63],
   ["E0B3-right12",259.402,10,-177.604,258.694,10.41,-182.796,63],
   ["E0B3-gate12",254.884,9.9,-177.875,254.294,9.85,-182.195,61],
   ["E0B3-lamp12",253.054,10.97,-179.23,253.086,11.27,-182.03,46],
   ["E0B3-panel12",254.083,9.55,-179.754,254.275,9.5,-182.193,66],
   ["E0B3-pipe12",256.284,10.84,-178.561,255.761,10.65,-182.395,76],
   ["E0B3-frame12",252.344,13.71,-177.922,251.807,13.92,-181.856,67],
   ["E0B3-green12",257.742,14.18,-176.681,256.94,14.08,-182.556,56],
   ["E0B3-vents12",254.868,16.56,-179.246,254.463,16.15,-182.218,54],
   ["E0B3-cornice12",250.293,16.74,-177.35,250.856,15.77,-181.726,68],
   ["E0B3-base12",255.631,8.83,-179.723,255.85,8.62,-182.408,54],
   ["E0B3-join12",261.679,10.38,-178.742,261.191,11.69,-183.136,84],
   ["DC66-row10",227.123,11.1,-172.698,235.267,13.18,-179.607,77],
   ["DC66-east10",248.21,10.43,-175.572,240.222,13.22,-180.28,79],
   ["DC66-west10",232.664,11.35,-172.764,231.799,13.28,-179.136,85],
   ["DC66-main10",238.07,11,-173.831,237.249,13.22,-179.876,87],
   ["DC66-end10",243.816,10.91,-174.915,243.036,13.15,-180.662,87],
   ["DC66-shop10",230.195,11.23,-175.345,229.718,11.03,-178.853,63],
   ["DC66-door10",233.75,11.03,-175.919,233.285,11,-179.337,62],
   ["DC66-gate10",237.684,11,-176.373,237.209,10.48,-179.87,70],
   ["DC66-post10",238.52,10.7,-177.949,238.676,10.17,-180.07,54],
   ["DC66-bars10",241.169,10.6,-176.947,240.707,10.93,-180.345,64],
   ["DC66-grille10",245.233,10.4,-177.044,244.711,10.1,-180.889,70],
   ["DC66-step10",243.79,10.1,-178.675,244.889,8.94,-180.913,58],
   ["DC66-pipe10",246.646,11.19,-177.781,247.218,11,-181.23,88],
   ["DC66-light10",228.383,11.8,-175.311,227.845,13.2,-178.599,51],
   ["DC66-upper10",230.999,14.1,-174.698,230.422,15.46,-178.949,63],
   ["DC66-attic10",239.495,14.66,-174.782,238.775,15.45,-180.083,64],
   ["DC66-roof10",244.932,17.4,-175.318,243.201,16.9,-180.634,71],
   ["E0B4-tiers8",220.189,15.561,-201.346,221.486,16.3,-195.342,89],
   ["E0B4-return8",219.379,18.86,-199.113,222.398,18.59,-195.825,78],
   ["E0B4-tiles8",219.693,17.92,-199.55,216.767,18.81,-195.435,64],
   ["E0B4-front8",222.094,12.7,-171.293,221.161,15.2,-177.676,101],
   ["E0B4-row8",226.125,11.44,-173.537,220.022,13.37,-177.518,93],
   ["E0B4-left8",218.462,11.31,-173.467,217.942,11.32,-177.231,66],
   ["E0B4-right8",225.777,11.28,-174.74,225.173,11.3,-178.23,68],
   ["E0B4-shop8",218.252,11.81,-174.477,218.041,12.22,-177.244,49],
   ["E0B4-number8",221.183,11.78,-175.397,220.339,12.18,-177.562,53],
   ["E0B4-grille8",225.601,11.14,-175.574,225.619,11.19,-178.292,55],
   ["E0B4-steps8",221.6,11.06,-173.89,221.34,9.78,-177.58,63],
   ["E0B4-first8",221.754,14.18,-172.66,221.013,15.91,-177.655,78],
   ["E0B4-top8",221.918,17.29,-171.905,221.092,20.44,-177.666,81],
   ["E0B4-pair8",224.754,14.58,-174.397,224.628,15.61,-178.155,72],
   ["E0B4-end8",226.872,12.15,-174.851,227.56,13.31,-178.436,72],
   ["E0B4-angle8",216.597,11.18,-173.158,222.994,13.24,-177.929,77],
   ["E0B4-gallery8",220.02,11.6,-199.25,221.66,14.4,-194.5,89],
   ["E0B4-gold8",220.1,13.61,-197.57,222,14.13,-195,61],
   ["E0B4-rail8",219.85,14.03,-199.57,222.4,14.51,-194.6,62],
   ["E0B4-high8",219.67,16.9,-200.8,221.6,18.3,-194.4,81],
   ["E0B4-south8",222.14,11.1,-174.45,221.65,11.38,-178.4,78],
   ["E0B4-north8",220.01,10.48,-197.54,220.33,11.14,-193.8,78],
   ["E0B4-toward8",221.68,11.01,-178.69,220.3,10.81,-194,76],
   ["E0B4-back8",220.41,10.52,-192.81,221.76,11.23,-177.68,74],
   ["E0B4-box8",221.59,10.62,-182.3,220.29,10.57,-183.49,71],
   ["E0B4-window8",221.27,10.64,-185.79,220.02,10.68,-186.57,74],
   ["E0B4-east8",220.71,10.71,-184.24,222.05,10.47,-185.78,82],
   ["E0B4-west8",221.05,10.65,-188.51,219.69,10.38,-190.31,80],
   ["E0B4-lamp8",221.38,10.68,-182.66,221.04,12.25,-185.81,51],
   ["E0B4-paving8",220.7,10.64,-190.32,220.91,9.21,-187.04,63],
   ["D7CD-square20",250.678,13.318,-107.559,246.478,14.318,-120.914,66],
   ["D7CD-ground20",248.878,8.958,-113.283,246.178,9.618,-121.868,66],
   ["D7CD-portal20",245.699,8.958,-117.524,243.585,9.118,-123.778,54],
   ["D7CD-gate20",244.451,8.928,-121.493,243.261,8.668,-123.676,73],
   ["D7CD-fan20",243.709,9.018,-121.553,243.245,10.038,-123.661,54],
   ["D7CD-vent20",244.981,8.718,-121.974,244.787,8.798,-124.156,67],
   ["D7CD-paint20",248.095,8.958,-122.439,247.306,9.318,-124.948,72],
   ["D7CD-grid20",248.597,8.888,-123.509,247.306,9.098,-124.948,67],
   ["D7CD-vault20",248.047,8.768,-122.592,247.285,10.558,-125.015,66],
   ["D7CD-walk20",242.706,8.918,-121.573,247.786,9.118,-123.422,76],
   ["D7CD-return20",248.974,8.918,-123.943,243.991,8.918,-122.155,75],
   ["D7CD-left20",244.134,9.718,-117.2,243.473,9.638,-119.969,61],
   ["D7CD-dress20",247.36,9.648,-118.141,246.478,9.898,-120.914,62],
   ["D7CD-right20",250.302,9.658,-119.087,249.53,9.798,-121.874,61],
   ["D7CD-elephant20",247.56,11.638,-117.638,246.606,12.828,-120.64,43],
   ["D7CD-upper20",248.578,14.318,-114.237,246.478,14.798,-120.914,69],
   ["D7CD-sash20",246.275,13.828,-116.426,245.047,14.848,-120.464,59],
   ["D7CD-crest20",247.192,15.078,-118.277,246.421,15.028,-120.896,42],
   ["D7CD-attic20",248.413,18.758,-114.761,246.499,19.258,-120.847,75],
   ["D7CD-end20",253.401,8.928,-118.898,247.432,10.558,-121.214,74],
   ["D7CD-start20",243.088,8.928,-115.026,244.57,10.968,-120.314,69],
   ["D7CD-front9",233.289,12.41,-176.133,234.178,13.47,-170.634,93],
   ["D7CD-grid9",234.094,10.36,-172.971,234.215,10.32,-170.721,56],
   ["D7CD-middle9",234.319,13.1,-173.959,234.247,12.93,-170.645,67],
   ["D7CD-high9",232.867,15.77,-173.856,234.132,16.02,-170.667,64],
   ["D7CD-pipe9",232.324,10.33,-172.452,232.089,10.16,-170.398,66],
   ["D7CD-step9",231.859,9.74,-172.701,231.26,9.68,-170.264,64],
   ["D7CD-gate9",229.598,10.41,-172.588,230.57,10.29,-170.081,65],
   ["D7CD-crown9",230.877,11.06,-172.319,230.384,10.98,-170.041,56],
   ["D7CD-wall9",227.558,10.45,-173.677,228.117,10.49,-169.715,81],
   ["D7CD-walk9",224.288,10.58,-171.031,232.554,11.42,-170.341,84],
   ["D7CD-back9",228.908,10.71,-166.764,230.347,10.46,-169.833,79],
   ["D7CD-join11",237.011,10.41,-174.668,235.123,11.23,-170.807,79],
   ["D7CD-corner9",227.842,12.52,-171.231,232.033,13.51,-168.677,91],
   ["D7CD-pitch9",231.291,22.07,-173.328,235.06,18.42,-167.12,87],
   ["D7CD-entry9",222.472,10.55,-172.429,223.597,10.51,-165.783,83],
   ["D72C-front11",239.78,14.18,-178.068,240.917,14.88,-171.831,95],
   ["D72C-arc11",240.15,10.26,-176.336,240.917,10.49,-171.831,88],
   ["D72C-niche11",243.003,10.18,-174.565,243.87,10.2,-172.188,85],
   ["D72C-last11",236.903,10.08,-173.807,238.072,10.47,-171.208,79],
   ["D72C-sill11",239.844,9.23,-173.756,240.946,9.28,-171.785,54],
   ["D72C-window11",240.011,14.52,-175.084,240.916,14.47,-171.841,65],
   ["D72C-shield11",237.769,14.51,-173.611,237.496,14.44,-171.251,64],
   ["D72C-gable11",240.203,18.55,-175.97,240.902,18.86,-171.92,74],
   ["D72C-arch11",241.109,17.92,-174.604,240.911,17.91,-171.809,69],
   ["D72C-lion11",242.237,18.11,-174.179,243.346,17.78,-172.28,51],
   ["D72C-tile11",240.615,24.76,-176.345,241.223,19.86,-170.057,82],
   ["D72C-join13",243.375,10.38,-175.289,244.938,11.44,-172.585,81],
   ["D72C-join9",237.34,10.51,-174.918,236.785,11.73,-171.077,77],
   ["D72C-from13",248.235,10.21,-176.178,240.912,11.83,-171.86,88],
   ["D72C-from9",233.315,10.43,-173.543,240.917,11.9,-171.831,89],
   ["D7CC-front13",247.457,15.3,-179.009,248.518,15.42,-173.093,103],
   ["D7CC-arch13",247.697,10.05,-177.671,248.537,10.42,-172.985,81],
   ["D7CC-door13",246.013,10.15,-175.276,246.955,10.03,-172.742,79],
   ["D7CC-blind13",251.009,10.11,-176.365,250.158,10.36,-173.347,84],
   ["D7CC-rail13",249.255,13.16,-176.345,250.053,12.92,-173.481,65],
   ["D7CC-crown13",246.82,15.88,-176.101,246.54,15.74,-172.88,57],
   ["D7CC-rose13",247.444,18.86,-177.382,248.458,18.19,-173.144,78],
   ["D7CC-attic13",247.709,21.14,-177.602,248.519,21.27,-173.084,81],
   ["D7CC-east13",253.824,10.1,-177.266,248.317,13.15,-173.078,90],
   ["D7CC-west13",241.648,10.18,-175.651,248.118,13.11,-173.053,91],
   ["D7CC-low13",244.928,9.16,-174.695,246.903,9.32,-172.916,44],
   ["D7CC-side13",241.072,20.23,-173.201,245.663,19.65,-169.808,82],
   ["D7CC-return19",265.931,12.794,-129.236,258.208,14.274,-126.93,94],
   ["D7CC-side19",263.402,18.044,-127.975,258.175,18.464,-127,69],
   ["D7CC-sidewin19",262.952,13.535,-127.773,258.2,14.814,-126.921,62],
   ["D7CC-walk19",262.229,8.853,-127.509,256.71,9.271,-125.686,72],
   ["D7CC-join19",262.775,20.116,-123.874,258.325,18.822,-126.441,74],
   ["D7CC-square19",258.698,11.484,-109.883,254.665,14.274,-123.478,66],
   ["D7CC-ground19",257.229,8.864,-115.531,254.646,10.054,-123.472,56],
   ["D7CC-lamp19",253.756,14.624,-118.47,252.641,14.824,-122.847,62],
   ["D7CC-windows19",257.137,13.474,-116.362,254.493,15.021,-123.425,53],
   ["D7CC-lion19",254.804,12.794,-121.186,254.296,12.966,-123.363,54],
   ["D7CC-dates19",255.072,11.701,-121.028,254.321,11.874,-123.371,44],
   ["D7CC-brick19",256.428,17.924,-116.989,254.722,19.144,-123.496,53],
   ["D7CC-gold19",253.659,18.164,-120.828,252.618,18.344,-122.84,56],
   ["D7CC-crest19",257.174,18.452,-121.579,256.459,18.464,-124.038,52],
   ["D7CC-line19",256.418,19.694,-116.383,254.694,20.244,-123.487,46],
   ["D7CC-finial19",258.106,20.354,-120.844,256.798,20.356,-124.144,59],
   ["D7CC-pier19",259.732,9.042,-119.217,258.549,9.494,-124.691,68],
   ["D7CC-vault19",253.388,9.021,-118.91,251.299,9.331,-126.242,66],
   ["D7CC-door19",258.017,8.916,-120.491,255.621,9.073,-127.583,59],
   ["D7CC-angle19",264.517,10.794,-115.705,254.904,13.732,-123.553,79],
   ["D7CC-ends19",260.508,21.096,-118.251,255.456,20.216,-125.307,66],
   ["DDB4-square15",269.121,11.204,-94.486,281.876,13.764,-98.592,71],
   ["DDB4-ground15",275.331,8.064,-96.339,281.91,8.784,-98.487,61],
   ["DDB4-artes15",276.725,8.014,-100.347,280.997,8.474,-101.366,63],
   ["DDB4-pub15",278.781,8.094,-93.96,282.813,8.424,-95.637,63],
   ["DDB4-panel15",278.155,7.934,-97.16,281.925,8.094,-98.439,56],
   ["DDB4-bar15",278.108,7.874,-101.709,280.737,8.224,-102.186,66],
   ["DDB4-ironwork15",280.319,8.124,-94.636,282.97,8.214,-95.141,69],
   ["DDB4-balcony15",277.209,11.864,-98.224,281.922,12.344,-98.449,66],
   ["DDB4-sill15",278.94,13.074,-94.881,281.925,11.324,-98.439,53],
   ["DDB4-pipes15",274.989,17.044,-100.993,280.604,18.984,-102.605,72],
   ["DDB4-frieze15",274.731,18.624,-96.379,281.864,19.944,-98.63,56],
   ["DDB4-oblique15",274.518,8.294,-102.113,282.103,10.954,-97.877,79],
   ["DDB4-south15",325.954,7.36,-105.354,322.646,8.35,-108.238,84],
   ["DDB4-north15",324.95,7.43,-117.306,321.572,8.9,-112.008,84],
   ["DDB4-door15",324.51,7.38,-114.285,321.324,7.215,-113.388,63],
   ["DDB4-step15",323.523,6.574,-113.332,321.349,5.996,-113.338,47],
   ["DDB4-lamp15",323.284,10.114,-114.741,321.009,10.13,-114.787,54],
   ["DDB4-lit15",325.178,11.86,-112.635,321.483,12.531,-112.687,88],
   ["DDB4-bays15",325.196,12.81,-108.249,322.913,12.828,-107.555,78],
   ["DDB4-iron15",324.524,7.54,-109.433,322.455,8.144,-108.834,79],
   ["DDB4-joint15",325.772,9.1,-105.737,323.643,9.283,-104.225,89],
   ["DDB4-attic15",324.067,18.973,-111.995,321.263,15.283,-110.997,94],
   ["DDB4-from9",329.017,7.31,-117.548,320.697,9.771,-114.569,71],
   ["DDB4-gable15",316.328,13.97,-120.977,317.454,14.611,-114.613,76],
   ["DDB4-end15",318.392,7.443,-118.702,320.315,8.531,-115.447,82],
   ["DDB4-yard15",310.878,7.437,-117.891,312.692,8.744,-113.386,79],
   ["DDB4-gate15",322.112,7.38,-118.246,319.715,6.99,-117.967,92],
   ["DDB4-post15",322.647,7.23,-114.966,320.358,7.47,-115.749,66],
   ["DDB4-lane15",322.362,7.37,-114.945,320.417,7.1,-121.503,78],
   ["DDB4-back15",319.441,7.26,-123.719,321.978,7.22,-116.125,77],
   ["DDB4-sign15",324.547,7.36,-114.908,323.84,8.678,-118.67,52],
   ["DDB4-map15",323.25,8.56,-116.744,323.813,8.713,-118.68,42],
   ["DDB4-high15",310.821,14.785,-118.885,311.639,14.47,-113.116,80],
   ["E08E-school8",290.836,12.44,-178.738,293.912,13.3,-166.148,69],
   ["E08E-ground8",294.058,8.48,-172.33,295.226,8.45,-166.664,64],
   ["E08E-door8",293.5,8.314,-169.36,294.264,8.17,-166.226,67],
   ["E08E-step8",294.199,7.5,-168.397,294.162,6.99,-166.51,52],
   ["E08E-tile8",295.33,8.92,-168.547,295.541,8.93,-166.682,51],
   ["E08E-shade8",294.923,10.38,-169.383,294.194,9.575,-166.601,57],
   ["E08E-iron8",297.407,8.477,-169.851,297.755,8.31,-167.187,71],
   ["E08E-lamp8",296.013,10.95,-170.338,295.899,10.236,-167.102,66],
   ["E08E-logo8",297.417,14.716,-170.021,297.134,14.75,-167.062,50],
   ["E08E-light8",302.063,18.05,-170.544,300.625,17.146,-167.827,70],
   ["E08E-east8",295.253,14.72,-174.137,297.253,14.49,-166.927,76],
   ["E08E-pipe8",292.216,15.92,-169.897,292.853,15.92,-165.933,73],
   ["E08E-roof8",293.628,22.64,-172.687,295.202,18.9,-164.751,82],
   ["E08E-west8",288.328,15.552,-172.025,290.454,14.687,-165.195,81],
   ["E08E-attic8",287.764,17.34,-168.632,288.22,17.405,-164.496,67],
   ["E08E-right8",288.359,8.36,-169.867,289.622,8.21,-165.048,61],
   ["E08E-corner8",285.033,8.63,-166.81,289.099,8.34,-164.834,63],
   ["E08E-ties8",294.168,12.19,-169.663,294.346,12.14,-166.416,61],
   ["E08B-opt2",286.265,8.71,-134.992,285.535,8.99,-138.845,78],
   ["E08B-leaf2",282.748,8.59,-134.705,282.063,8.6,-137.856,76],
   ["E08B-sign2",283.824,9.85,-136.052,286.519,10.64,-138.5,52],
   ["E08B-counter2",289.784,8.2,-136.46,287.539,8.96,-139.365,72],
   ["E08B-mem2",278.313,8.9,-133.062,277.334,8.8,-136.61,83],
   ["E08B-levels2",283.204,16.57,-132.902,281.843,16.51,-137.941,94],
   ["E08B-from4",292.089,8.36,-137.435,285.896,8.91,-138.466,64],
   ["E08B-from1",275.262,8.52,-132.891,282.297,9.04,-137.909,71],
   ["E08B-steps2",284.75,7.82,-136.189,285.753,7.12,-138.5,63],
   ["E08B-ryb10",272.32,14.1,-174.69,276.135,14,-161.448,64],
   ["E08B-pipe10",281.73,20.55,-166.911,283.292,19.65,-163.73,62],
   ["E08B-joint10",281.523,11.4,-168.517,283.023,11,-163.475,81],
   ["E08B-entry10",279.184,8.94,-166.606,280.315,9.006,-162.655,65],
   ["E08B-end10",270.861,18.64,-164.006,269.157,19.41,-159.499,69],
   ["E08B-lower10",269.36,8.39,-163.412,268.973,8.87,-159.461,71],
   ["E08B-left10",278.887,9.1,-167.02,280.026,9.01,-162.571,75],
   ["E08B-right10",270.258,8.8,-164.746,271.433,9.04,-160.068,75],
   ["E08B-upper10",274.388,16.68,-169.772,276.025,16.6,-161.395,68],
   ["E08B-roof10",275.21,24.8,-167.199,277.489,21.04,-157.406,68],
   ["E08B-north3",267.098,9.033,-156.413,269.323,9.21,-156.043,85],
   ["E08B-west3",268.228,8.38,-149.835,270.541,8.89,-150.564,98],
   ["E08B-south3",268.069,8.46,-145.745,271.584,8.71,-145.981,71],
   ["E08B-upper3",267.286,16.43,-151.468,270.368,16.81,-151.55,103],
   ["E08B-east3",265.254,8.47,-160.231,269.824,9.96,-153.805,72],
   ["E08B-mid1",269.401,8.5,-139.431,272.908,8.96,-140.329,81],
   ["E08B-upper1",269.783,16.68,-139.502,272.976,16.43,-140.346,109],
   ["E08B-bend1",272.074,8.6,-134.025,273.706,9.58,-136.806,78],
   ["D76E-south4",292.819,11.44,-135.777,291.658,11.86,-140.517,102],
   ["D76E-front4",292.218,8.35,-136.381,291.706,8.4,-140.322,63],
   ["D76E-shop4",292.811,8.15,-137.535,292.777,8.1,-140.615,61],
   ["D76E-door4",290.755,8.28,-136.846,290.587,8.3,-140.1,65],
   ["D76E-foot4",291.84,7.28,-138.389,290.632,6.83,-139.956,59],
   ["D76E-level4",293.239,13.7,-136.374,291.699,13.82,-140.393,78],
   ["D76E-east4",295.579,7.94,-138.254,291.831,8.52,-140.528,80],
   ["D76E-cap4",292.197,19.65,-136.468,290.976,17.1,-142.295,68],
   ["D76E-north4",283.368,13.43,-173.47,285.202,13.42,-163.883,74],
   ["D76E-square4",284.394,8.44,-168.107,285.196,8.58,-163.913,57],
   ["D76E-iron4",284.444,8.29,-166.406,285.703,8.23,-163.979,65],
   ["D76E-fan4",285.878,9.07,-165.672,285.729,9.18,-164.055,45],
   ["D76E-step4",285.741,7.53,-166.226,285.721,7.11,-164.044,52],
   ["D76E-pane4",283.424,8.4,-165.457,284.094,8.74,-163.712,65],
   ["D76E-upper4",286.534,14.24,-170.013,285.2,13.67,-163.893,68],
   ["D76E-drain4",280.854,20.94,-166.442,283.888,19.21,-163.724,61],
   ["E08C-front6",300.894,10.4,-137.533,299.718,10.4,-142.496,84],
   ["E08C-west6",294.235,8,-137.445,299.34,9,-142.355,74],
   ["E08C-east6",306.398,7.8,-140.327,299.34,9,-142.355,74],
   ["E08C-door6",299.978,7.85,-139.525,299.309,7.62,-142.347,65],
   ["E08C-sign6",302.085,8.35,-140.744,298.127,9.3,-141.707,42],
   ["E08C-iron6",296.246,7.74,-138.847,295.853,7.64,-141.456,64],
   ["E08C-bars6",304.513,7.81,-140.908,303.304,7.64,-143.191,60],
   ["E08C-side6",298.37,7.87,-140.984,295.89,7.64,-141.301,65],
   ["E08C-step6",300.228,7.1,-140.818,299.401,6.38,-141.958,63],
   ["E08C-top6",300.66,13,-138.084,299.729,12.86,-142.447,88],
   ["E08C-roof6",300.767,19,-138.068,299.291,16,-144.296,65],
   ["E08C-pipe6",304.828,7.52,-140.88,305.483,7.37,-143.666,62],
   ["DD17-reveal7",313.964,7.236,-139.615,312.172,7.367,-138.118,84],
   ["DD17-front7",310.215,9.643,-143.636,311.583,11.44,-137.927,99],
   ["DD17-door7",312.148,7.667,-141.04,312.559,7.48,-138.147,79],
   ["DD17-glass7",309.549,7.781,-140.42,310.545,7.624,-137.68,70],
   ["DD17-ledge7",310.56,10.96,-142.113,311.384,11.23,-137.908,74],
   ["DD17-attic7",310.4,15.674,-142.65,311.61,15.4,-137.946,75],
   ["DD17-corner7",315.82,7.378,-141.143,313.801,8.52,-138.379,84],
   ["DD17-stara7",315.82,7.61,-138.86,314.48,8.28,-137.168,94],
   ["DD17-return7",318.034,10.414,-127.484,314.644,10.573,-136.21,86],
   ["DD17-side7",317.014,15.371,-132.727,315.59,16.524,-132.214,96],
   ["DD17-back7",316.3,7.45,-121.4,315.13,9.69,-125.204,92],
   ["DD17-roof7",316.73,15.789,-120.623,315.14,15.59,-125.103,79],
   ["D828-front9",318.522,7.53,-145.445,319.941,10.48,-139.235,86],
   ["D828-row9",319.239,7.48,-143.32,320,7.67,-139.248,85],
   ["D828-left9",321.153,7.32,-142.915,321.786,7.42,-139.644,72],
   ["D828-middle9",319.079,7.37,-142.752,319.951,7.35,-139.237,66],
   ["D828-right9",316.97,7.56,-142.56,317.94,7.63,-138.791,73],
   ["D828-rise9",319.087,11.31,-144.331,320.039,12.42,-139.257,78],
   ["D828-ridge9",318.131,15.84,-145.778,319.824,15.69,-139.209,73],
   ["D828-east9",322.567,7.41,-141.733,318.242,8.05,-138.858,74],
   ["D828-west9",316.541,7.51,-140.386,322.069,8.01,-139.707,74],
   ["D828-lamp9",317.164,8.61,-141.456,317.12,9.12,-138.609,66],
   ["D828-wire9",319.887,8.78,-142.019,320.009,8.73,-139.25,64],
   ["D828-yard9",323.421,7.36,-126.082,322.73,10.62,-129.042,104],
   ["D828-rear9",322.532,7.14,-126.151,322.292,7.12,-128.94,91],
   ["D828-sash9",321.557,10.43,-125.708,321.416,11.52,-128.735,86],
   ["D828-vent9",324.702,10.68,-126.401,324.435,10.35,-129.44,79],
   ["D828-high9",324.032,14.01,-126.327,323.393,14.33,-129.197,91],
   ["D828-side9",315.53,7.76,-136.995,318.388,7.53,-132.63,79],
   ["D828-sidegate9",316.211,7.32,-133.449,318.156,7.12,-133.468,88],
   ["D828-lane9",317.985,7.29,-128.689,317.369,7.47,-136.311,74],
   ["D828-vents9",316.8,12.41,-130.97,318.78,12.22,-131.46,102],
   ["D828-lantern9",318.91,9.12,-141.04,317.04,9.87,-139.29,47],
   ["D828-leaf9",317.32,7.04,-129.54,319.083,6.8,-130.02,82],
   ["D828-hinge9",318.293,7.37,-127.944,319.19,7.25,-129.77,78],
   ["DCF7-yard",354.122,8.885,-128.213,353.414,10.451,-131.361,99],
   ["DCF7-yardroof",359.614,22.276,-129.684,354.679,16.765,-135.179,82],
   ["DCF7-east",363.52,6.17,-149.16,354.68,7.004,-144.666,66],
   ["DCF7-gate",356.226,5.878,-149.363,356.397,5.665,-144.865,64],
   ["DCF7-centre",351.865,5.82,-148.298,352.862,6.184,-144.405,76],
   ["DCF7-shop",345.478,6.014,-147.745,346.942,5.604,-144.329,76],
   ["DCF7-west",339.123,6.103,-147.564,350.346,8.739,-144.629,72],
   ["DCF7-north",353.688,8.752,-150.662,353.142,10.661,-144.25,79],
   ["DCF7-crest",350.454,16.187,-151.643,351.421,14.438,-143.236,81],
   ["DCF7-roof",352.04,33.557,-147.345,352.04,11.154,-134.988,65],
   ["DCF7-arch",349.331,5.673,-121.443,349.06,5.96,-124.793,76],
   ["DCF7-wing",349.259,8.243,-120.753,349.13,8.64,-124.467,87],
   ["DCF7-rear",344.301,6.377,-120.663,349.1,6.611,-124.315,65],
   ["DCF7-oblique",360.061,8.51,-149.542,348.842,6.975,-144.538,60],
   ["E08D-north",302.292,8.925,-176.956,304.391,10.05,-169.065,67],
   ["E08D-centre",311.011,8.926,-174.418,309.148,10.448,-165.381,74],
   ["E08D-steps",314.212,6.758,-184.449,307.559,5.984,-182.147,73],
   ["E08D-plinth",315.105,7.672,-168.903,310.421,6.544,-168.443,55],
   ["E08D-landing",307.519,8.134,-181.053,310.185,7.618,-164.319,67],
   ["E08D-overhead",309.61,38.081,-179.384,309.092,5.771,-174.13,61],
   ["E08D-heritage",325.482,7.041,-158.434,310.421,9.713,-157.982,54],
   ["E08D-side",320.462,7.363,-152.641,313.79,9.836,-153.18,77],
   ["E08D-wall",319.832,6.97,-174.45,311.011,6.321,-166.351,63],
   ["E08D-sign",316.439,7.31,-166.116,309.213,8.314,-166.236,68],
   ["E08D-front",312.167,7.762,-139.853,311.139,9.48,-144.836,94],
   ["E08D-entry",314.46,7.724,-141.986,313.713,6.957,-145.274,81],
   ["E08D-shutters",311.583,7.706,-142.464,314.43,6.919,-145.365,72],
   ["E08D-street",321.48,7.394,-144.548,311.418,8.343,-144.959,65],
   ["E08D-roof",321.819,19.524,-158.275,308.468,14.55,-156.121,68],
   ["E08D-plaque",315.277,7.216,-170.21,310.648,6.017,-169.74,63],
   ["E08D-terrace",319.391,6.39,-184.126,310.585,6.462,-170.038,53],
   ["E094-north",402.241,6.174,-124.847,403.432,8.277,-117.431,94],
   ["E094-shop",404.76,4.914,-121.35,404.112,5.095,-117.763,91],
   ["E094-angle",416.22,5.223,-123.51,410.547,8.131,-117.492,84],
   ["E094-szeroka",422.16,6.212,-106.642,413.66,8.737,-103.449,91],
   ["E094-cross",418.224,4.802,-111.471,413.825,5.085,-108.16,87],
   ["E094-gable",420.567,10.229,-79.04,410.361,12.227,-90.91,67],
   ["E094-passage",400.958,6.87,-97.336,405.443,8.644,-101.86,92],
   ["E094-rear",397.761,5.338,-87.77,398.588,8.339,-92.31,93],
   ["E094-top",404.426,39.682,-100.23,405.388,10.561,-103.515,76],
   ["E094-cornice",414.739,13.191,-121.252,409.358,13.987,-118.207,77],
   ["E094-west",396.18,5.166,-119.959,400.18,6.864,-116.91,86],
   ["E094-long",418.442,4.818,-87.094,413.125,7.912,-106.633,82],
   ["E094-door",416.818,4.347,-97.758,414.612,4.661,-98.347,79],
   ["E094-plate",397.831,5.123,-119.152,398.629,5.517,-116.794,68],
   ["E094-gate",401.05,4.604,-119.86,402.12,4.694,-117.316,76],
   ["E094-local",417.344,4.099,-95.237,414.882,3.994,-95.315,87],
   ["E094-relief",403.521,13.153,-121.225,404.533,13.578,-117.413,59],
   ["E094-dish",417.82,13.168,-86.169,413.036,12.734,-89.626,61],
   ["E094-yard",402.322,4.717,-98.671,402.93,4.035,-101.34,88],
   ["E094-return",404.584,4.153,-85.473,404.518,3.825,-88.122,82],
   ["E6DF-upright",383.47,8.793,-90.896,385.832,9.578,-92.045,77],
   ["DC94-frontage",391.201,5.235,-123.151,392.209,8.35,-115.668,85],
   ["DC94-ticket",394.643,5.022,-118.97,394.316,5.573,-115.891,76],
   ["DC94-shade",395.047,6.324,-118.014,393.527,6.22,-115.825,89],
   ["DC94-entry",390.572,5.17,-118.563,390.299,5.149,-115.084,74],
   ["DC94-stairs",393.697,4.428,-117.939,394.654,3.54,-116.097,72],
   ["DC94-handrail",395.068,4.72,-117.817,394.203,3.987,-115.852,84],
   ["DC94-upper",393.64,10.521,-119.771,392.563,11.419,-115.733,90],
   ["DC94-east",397.451,5.522,-119.821,394.426,5.698,-115.99,76],
   ["DC94-west",386.873,5.195,-117.227,391.763,5.995,-115.349,81],
   ["DC94-back",394.803,6.704,-97.552,395.279,7.344,-101.242,89],
   ["DC94-attic",393.102,23.364,-117.702,393.439,12.889,-108.124,88],
   ["DC94-threshold",396.563,4.432,-98.424,396.733,4.011,-100.551,92],
   ["DC94-day",392.343,5.43,-119.112,393.58,5.532,-115.69,83],
   ["DC94-crest",394.08,7.489,-118.487,393.597,7.124,-116.163,69],
   ["DCF4-front",360.512,7.144,-85.938,358.523,9.369,-92.142,99],
   ["DCF4-pyza",353.797,6.937,-86.267,353.274,7.053,-90.581,83],
   ["DCF4-door",356.796,6.739,-88.546,356.563,6.683,-91.521,86],
   ["DCF4-shutters",350.969,6.293,-86.639,350.251,6.717,-89.438,74],
   ["DCF4-corner",373.634,6.187,-91.136,368.247,7.777,-96.617,86],
   ["DCF4-gable",373.902,6.263,-101.242,367.139,8.931,-101.727,85],
   ["DCF4-end",364.881,6.525,-90.034,364.581,7.613,-94.498,89],
   ["DCF4-lane",371.653,6.611,-94.421,353.623,6.999,-89.42,75],
   ["DCF4-loft",360.451,11.132,-87.032,357.426,11.173,-91.364,80],
   ["DCF4-tile",356.803,31.913,-88.887,356.211,10.523,-99.713,76],
   ["DCF4-yard",362.321,7.216,-109.841,359.612,7.639,-106.678,85],
   ["DCF4-steps",372.546,5.897,-98.804,367.82,5.46,-98.679,87],
   ["DCF4-numeral",357.289,7.194,-89.471,357.838,7.444,-91.939,79],
   ["DCF4-counter",352.647,6.949,-87.762,352.658,6.804,-90.231,74],
   ["DCF4-menu",355.784,6.983,-89.046,355.016,6.945,-90.782,72],
   ["DCF4-north",362.889,6.197,-110.548,363.993,5.831,-108.232,82],
   ["DCF4-roof",371.534,18.145,-102.333,363.911,14.467,-100.247,78],
   ["DCF4-cross",372.171,6.433,-106.553,366.425,7.438,-105.363,83],
   ["DCF5-front",340.596,7.331,-79.642,340.994,10.367,-86.463,94],
   ["DCF5-west",334.851,7.456,-81.483,335.594,7.714,-84.971,85],
   ["DCF5-east",346.117,7.289,-84.536,345.396,8.145,-88.137,88],
   ["DCF5-arch",341.837,7.216,-83.619,342.118,7.492,-87.032,85],
   ["DCF5-door",344.037,7.119,-84.839,344.119,7.481,-87.776,85],
   ["DCF5-party",348.466,7.813,-85.776,348.31,9.127,-88.951,88],
   ["DCF5-upper",341.089,11.27,-82.821,341.312,11.594,-86.721,85],
   ["DCF5-tile",342.933,35.824,-84.365,339.656,11.599,-101.031,77],
   ["DCF5-westwall",329.554,8.978,-87.534,330.813,10.74,-92.045,79],
   ["DCF5-back",329.216,7.266,-116.346,331.304,8.957,-113.734,84],
   ["DCF5-glass",337.766,7.166,-82.664,337.44,7.191,-85.583,76],
   ["DCF5-planks",340.936,7.485,-84.266,340.672,7.292,-86.561,82],
   ["DCF5-stara",330.343,7.336,-82.112,332.231,8.559,-86.043,88],
   ["DCF5-gable",328.937,12.657,-86.961,332.621,14.894,-89.014,87],
   ["DCF5-service",336.165,6.715,-117.285,335.753,6.453,-114.448,84],
   ["DCF4-court",350,6.426,-118.31,355.48,8.211,-110.31,55.25],
   ["DCF4-stairwell",353.347,6.625,-112.351,354.668,8.994,-107.892,89],
   ["DCF4-gallery",349.576,6.88,-108.648,350.986,8.381,-103.758,78],
   ["DCF4-loggia",350.887,10.614,-107.171,351.254,10.678,-103.725,78],
   ["DCF4-vault",349.789,6.691,-106.393,350.697,6.889,-103.394,88],
   ["DCF4-bars",359.245,6.171,-110.513,360.559,7.867,-106.873,86],
   ["DCF4-courtroof",352.945,18.825,-115.191,353.38,11.551,-106.191,72],
   ["DCF4-bin",352.622,5.992,-111.247,353.771,5.556,-107.671,69],
   ["DCF4-courteast",360.351,6.343,-109.27,357.769,7.413,-107.031,87],
   ["DCF4-survey",350,6.426,-118.31,355.48,9.291,-110.31,61.74],
   ["DCF4-flashing",351.142,16.938,-112.74,355.391,16.826,-102.331,62],
   ["DCF4-passage",347.858,6.724,-115.613,351.295,7.303,-109.164,82],
   ["DCF4-coping",350.582,5.984,-116.852,352.591,5.349,-114.848,75],
   ["DCF4-rail",356.32,6.127,-112.735,353.671,5.627,-113.41,77],
   ["DCF4-way",353.043,6.412,-116.695,357.313,6.153,-111.954,81],
   ["DCF5-bibi",324.574,6.998,-115.559,334.618,7.223,-114.516,57],
   ["DCF5-red",337.597,6.51,-117.429,337.264,6.832,-114.869,73],
   ["DCF5-pair",337.567,7.128,-117.735,338.62,8.52,-115.031,84],
   ["DCF5-plane",331.991,7.22,-116.019,334.148,8.978,-114.148,93],
   ["DCF4-bibi",341.833,7.283,-119.794,342.451,8.476,-115.983,85],
   ["DCF4-line",339.01,6.639,-118.67,348.6,7.963,-119.307,74],
   ["DCF5-axes",328.41,7.66,-115.793,335.88,8.225,-114.471,90],
   ["DCF5-alley",322.981,6.521,-114.349,353.405,7.554,-119.112,35],
   ["DCF5-return",342.08,7.048,-118.586,333.537,7.22,-113.649,76],
   ["DCF5-upperpair",338.94,11.337,-118.501,337.247,11.531,-114.833,81],
   ["DCF5-grille",336.469,6.458,-116.656,336.031,6.881,-114.573,83],
   ["DCF3-west",345.667,6.392,-120.183,351.142,8.392,-122.168,91],
   ["DCF3-elbow",347.447,6.658,-119.172,351.479,7.236,-119.588,81],
   ["DCF3-lantern",350.451,7.86,-116.698,351.67,8.54,-119.31,73],
   ["DCF3-shallow",354.916,6.716,-110.876,357.181,7.247,-114.157,80],
   ["DCF3-attic",346.081,11.771,-119.163,351.232,11.497,-122.014,83],
   ["DCF3-oblique",357.268,7.164,-109.495,354.988,8.472,-116.221,91],
   ["DCF3-seam",361.295,7.147,-108.148,360.537,9.192,-110.833,81],
   ["DC37-yard",376.225,6.17,-64.645,373.776,10.38,-72.971,88],
   ["DC37-canopy",375.289,10.341,-68.007,373.635,13.486,-72.928,85],
   ["DC37-basket",373.826,13.13,-68.824,372.451,12.956,-72.565,66],
   ["DC37-support",375.016,9.748,-68.866,373.642,12.026,-72.93,72],
   ["DC37-dish",370.905,12.817,-68.797,371.372,13.394,-72.235,61],
   ["DC37-shaft",376.389,7.85,-69.194,377.235,9.874,-74.031,81],
   ["DC37-pergola",372.187,15.542,-67.787,373.723,15.148,-72.955,75],
   ["DC37-cedar",369.608,5.927,-65.283,371.621,7.113,-72.311,79],
   ["DC37-service",376.444,5.13,-69.502,377.051,5.087,-73.974,79],
   ["DC37-ridge15",374.175,17.35,-65.908,373.629,16.217,-72.926,81],
   ["DC37-z16",385.994,5.55,-63.17,383.596,9.015,-70.507,93],
   ["DC37-yardgate",384.242,5.117,-67.156,383.415,5.544,-70.455,85],
   ["DC37-west16",377.526,5.544,-64.705,383.286,8.243,-70.418,76],
   ["DC37-east16",391.292,5.465,-66.939,384.542,7.619,-70.776,82],
   ["DC37-bars16",387.277,5.031,-68.583,386.424,5.252,-71.313,65],
   ["DC37-attic16",385.52,13.513,-64.478,383.615,13.127,-70.512,78],
   ["DC37-return16",377.539,6.861,-66.774,380.356,7.379,-69.583,87],
   ["DC37-south16",382.483,9.461,-60.123,380.899,10.557,-69.738,82],
   ["DC37-bevel",384.024,5.673,-92.672,383.248,6.544,-90.235,68],
   ["DC37-sidewalk",388.069,5.23,-75.993,383.941,5.49,-88.268,67],
   ["DC37-alley",386.661,5.3,-81.928,383.579,5.54,-89.775,64],
   ["DC37-bars",390.103,5.15,-77.799,386.593,5.17,-77.253,64],
   ["DC37-grille15",388.334,4.19,-77.497,386.607,4.32,-77.194,65],
   ["DC37-hotel15",385.123,5.29,-88.357,386.434,5.5,-77.914,72],
   ["DC37-plinth15",385.935,4.69,-84.07600000000001,385.016,4.49,-83.805,77],
   ["DC37-party",390.859,10.3,-81.622,385.954,10.3,-79.907,92],
   ["DC37-gable15",392.129,14.01,-80.19,385.907,15,-80.101,93],
   ["DC37-narrow",384.757,5.72,-89.709,384.4,6.18,-86.362,89],
   ["DC37-turn15",390.165,5.14,-71.386,386.747,5.33,-76.611,75],
   ["DC37-inn",384.72,5.499,-91.78,385.57,5.627,-86.39,76],
   ["DC37-straight",389.67,5.14,-70.11,385.1,5.54,-89,59],
   ["DC37-row",371.764,6.53,-94.486,373.908,10.48,-87.507,92],
   ["DC37-herbs",376.311,6.65,-93.744,377.61,6.64,-88.7,79],
   ["DC37-health",377.36,7.91,-91.14,377.791,7.772,-88.758,64],
   ["DC37-grocer",369.069,6.5,-90.949,370.376,6.632,-86.369,77],
   ["DC37-grate",365.833,6.64,-88.015,365.893,6.71,-84.925,68],
   ["DC37-sill15",377.168,5.31,-90.595,377.763,4.95,-88.749,69],
   ["DC37-middle",371.509,5.574,-89.277,372.528,5.41,-87.062,72],
   ["DC37-right15",368.936,5.995,-88.542,370.091,5.921,-86.277,65],
   ["DC37-portal",365.083,5.793,-87.374,365.955,5.771,-84.945,68],
   ["DC37-lamp15",374.89,8.231,-90.849,375.6,8.538,-88.052,59],
   ["DC37-ac",366.385,7.9,-87.542,367.211,7.835,-85.349,64],
   ["DC37-upper15",376.093,11.31,-95.071,378.171,12.08,-88.88,81],
   ["DC37-upperwest",367.308,11.31,-92.241,369.453,12.08,-86.072,81],
   ["DC37-loft",371.778,16.17,-94.574,373.857,16.59,-87.491,83],
   ["DC37-to13",382.075,6.72,-95.191,374.717,8.82,-87.767,75],
   ["DC37-to17",361.482,6.855,-89.117,372.933,9.321,-87.193,74],
   ["DC37-store",379.893,6.337,-92.081,380.685,6.633,-89.69,66],
   ["DC37-goods",374.031,6.328,-90.271,374.912,6.511,-87.83,67],
   ["DC38-court",366.42,7.15,-64.36,364.57,8.52,-70.13,87],
   ["DC38-porch",365.67,6.91,-66.79,364.68,6.76,-70.18,68],
   ["DC38-return14",363.01,7.03,-65.91,366.39,8.25,-70.74,78],
   ["DC38-east14",371.91,7.21,-67.61,366.67,8.29,-70.64,75],
   ["DC38-inside14",368.3,7.56,-69.21,368.37,8.538,-71.22,85],
   ["DC38-clear14",370.36,7.21,-70.05,366.67,8.29,-70.64,78],
   ["DC38-end14",368.52,7.56,-67.83,368.37,8.538,-71.22,71],
   ["DC38-green",364.54,6.31,-66.42,366.12,6.57,-70.64,78],
   ["DC38-balcony",368.36,9.33,-67.28,367.53,10.017,-71.12,77],
   ["DC38-rail",366.41,10.47,-68.37,367.31,9.95,-70.99,76],
   ["DC38-tread",365.27,5.84,-68.16,364.68,5.57,-70.18,64],
   ["DC38-elbow",363.66,6.78,-66.84,361.22,6.57,-68.66,77],
   ["DC38-eaves",366.15,13.07,-65.03,364.62,12.12,-70.14,83],
   ["DC38-yard14",364.65,7.31,-63.41,367.73,8.6,-71.14,87],
   ["DC38-street13",358.58,7.26,-88.4,360.1,8.48,-83.18,89],
   ["DC38-boutique",359.01,6.99,-86.91,360.3,7.18,-83.2,75],
   ["DC38-number",362.79,7.03,-86.53,363.7,7.44,-84.19,64],
   ["DC38-rightdoor",356.07,6.89,-84.74,356.79,6.75,-82.18,65],
   ["DC38-sign",359.74,8.49,-85.15,360.37,8.31,-83.22,54],
   ["DC38-panes",358.5,10.38,-88.63,360.1,10.57,-83.16,84],
   ["DC38-grade",359.97,5.99,-85.34,360.53,5.86,-83.31,89],
   ["DC38-crown",358.48,13.43,-88.69,360.12,12.5,-83.18,82],
   ["DC38-from15",365.78,7.17,-88.66,360.52,8.56,-83.22,74],
   ["DC38-from11",353.72,7.18,-85.5,359.86,8.38,-83.16,77],
   ["DC38-display",360.66,6.88,-85.48,361.47,6.92,-83.59,66],
   ["DC38-step13",362.91,5.96,-85.56,363.63,5.63,-84.22,70],
   ["DCF2-yard2",312.588,6.83,-43.005,311.184,8.52,-48.064,84],
   ["DCF2-unit2",310.357,7.26,-44.756,309.426,8.01,-47.558,62],
   ["DCF2-shutter2",309.972,6.32,-44.937,309.387,6.74,-47.547,64],
   ["DCF2-lamp2",306.341,6.87,-43.632,307.782,8.68,-47.085,65],
   ["DCF2-turn2",306.527,6.84,-43.78,310.569,7.44,-47.887,81],
   ["DCF2-west2",315.06,6.73,-46.817,309.551,7.06,-47.594,72],
   ["DCF2-east2",308.458,6.89,-45.386,313.231,7.19,-48.653,73],
   ["DCF2-cellar2",313.517,5.91,-45.853,311.703,5.68,-48.213,59],
   ["DCF2-detail2",313.684,6.64,-45.089,312.866,7.24,-48.548,73],
   ["DCF2-up2",311.587,10.48,-43.227,311.05,10.63,-48.025,81],
   ["DCF2-edge2",308.048,10.55,-43.884,307.504,10.11,-47.005,65],
   ["DCF2-roof2",312.454,13.21,-43.216,311.242,12.64,-48.081,77],
   ["DCF1-alley4",321.325,7.01,-45.325,319.46,9.52,-50.517,92],
   ["DCF1-west4",317.216,7.19,-45.679,316.953,7.15,-49.758,71],
   ["DCF1-east4",323.877,6.94,-48.009,323.145,7.31,-51.633,73],
   ["DCF1-window4",324.409,6.55,-49.288,323.432,6.88,-51.72,62],
   ["DCF1-walk4",315.615,6.83,-47.723,322.963,7.72,-51.578,74],
   ["DCF1-return4",324.894,7.05,-50.585,316.704,7.56,-49.682,71],
   ["DCF1-join4",322.105,7.06,-48.34,320.571,7.17,-50.853,68],
   ["DCF1-upper4",319.155,10.64,-45.451,318.341,10.12,-50.178,76],
   ["DCF1-roof4",323.547,13.54,-46.405,321.643,12.58,-51.178,76],
   ["DCF1-sill4",318.764,6.34,-47.746,318.092,6.76,-50.103,65],
   ["DCF1-grade4",320.548,6.39,-46.96,318.656,5.84,-50.274,72],
   ["DCF1-eave4",318.232,15.14,-46.018,317.479,13.21,-49.917,71],
   ["DCF1-toe4",320.031,5.477,-49.979,320.925,5.36,-50.96,62],
   ["DCF1-toe4e",322.279,5.514,-50.595,320.925,5.353,-50.96,61],
   ["DCF0-alley6",331.19,7.15,-48.41,329.46,10,-53.683,91],
   ["DCF0-low6",329.952,7.03,-49.505,328.321,7.35,-53.305,77],
   ["DCF0-right6",333.723,7.11,-50.715,332.241,7.82,-54.606,74],
   ["DCF0-left6",327.488,7.05,-49.467,326.585,7.24,-52.729,73],
   ["DCF0-balc6",333.576,9.82,-50.076,332.146,9.87,-54.575,67],
   ["DCF0-iron6",330.254,9.69,-51.418,330.808,9.49,-54.131,65],
   ["DCF0-truss6",334.37,7.09,-52.732,331.596,8.85,-54.392,72],
   ["DCF0-box6",331.738,7.21,-51.995,331.264,7.45,-54.282,59],
   ["DCF0-west6",325.478,7.18,-50.475,331.909,8,-54.496,72],
   ["DCF0-east6",334.77,7.24,-53.465,327.088,7.66,-52.896,72],
   ["DCF0-planter6",328.992,7,-50.809,327.781,7.03,-53.126,63],
   ["DCF0-pipe6",327.784,6.45,-51.019,327.135,6.48,-52.911,68],
   ["DCF0-top6",333.313,11,-49.22,331.89,12.41,-54.49,76],
   ["DCF0-tiers6",329.187,10.43,-47.618,327.135,11.62,-52.911,74],
   ["DCF0-cabinet6",328.236,7.23,-50.769,327.578,7.18,-53.058,54],
   ["DCF0-eave6",334.366,17.42,-51.982,332.165,15.92,-54.581,69],
   ["DCEF-alley8",340.462,7.23,-51.362,338.866,9.2,-56.636,90],
   ["DCEF-base8",338.54,6.78,-52.578,337.389,6.52,-56.201,57],
   ["DCEF-slope8",341.631,7.24,-54.824,337.446,8.2,-56.218,75],
   ["DCEF-cap8",339.499,8.94,-53.215,337.398,11.02,-56.203,65],
   ["DCEF-west8",336.682,7.25,-51.134,335.557,9.11,-55.66,77],
   ["DCEF-east8",341.674,7.17,-52.981,339.336,8.83,-56.775,79],
   ["DCEF-threshold8",343.087,7.2,-54.127,342.098,6.9,-57.589,65],
   ["DCEF-walk8",343.553,7.32,-56.402,336.727,7.79,-56.005,73],
   ["DCEF-return8",335,7.2,-53.693,340.707,7.52,-57.179,73],
   ["DCEF-ashlar8",336.53,6.46,-53.737,337.072,6.06,-56.107,54],
   ["DCEF-frame8",339.143,7.22,-54.424,338.683,7.29,-56.582,66],
   ["DCEF-roof8",341.055,11.53,-51.402,338.866,12.41,-56.636,76],
   ["DCEF-house",332.858,6.83,-81.812,334.605,9,-75.655,83],
   ["DCEF-gate",333.664,6.86,-79.338,334.701,6.88,-75.682,62],
   ["DCEF-shop",336.606,6.85,-79.445,337.433,6.55,-76.457,72],
   ["DCEF-iron",330.876,6.8,-78.027,331.844,6.57,-74.871,72],
   ["DCEF-upper7",333.319,10.82,-80.591,334.701,10.83,-75.682,76],
   ["DCEF-roof7",332.842,15.46,-80.768,334.316,13.58,-75.573,78],
   ["DCEF-east7",338.757,6.81,-81.427,335.644,7.55,-75.949,78],
   ["DCEF-west7",327.775,6.86,-78.405,333.277,7.7,-75.278,79],
   ["DCEF-sill7",336.033,5.87,-78.243,337.375,5.26,-76.441,65],
   ["DCEF-step7",333.011,5.9,-77.573,334.71,5.16,-75.685,67],
   ["DCEF-shield7",330.718,7.28,-77.265,331.016,8,-74.637,62],
   ["DCEF-dormers",335.827,14.61,-80.139,334.48,13.71,-75.619,68],
   ["DCF0-row5",322.329,7.53,-79.827,324.514,10.42,-72.673,88],
   ["DCF0-strata",322.621,10.63,-78.902,324.523,10.9,-72.676,91],
   ["DCF0-entry5",323.977,7.12,-76.482,325.135,7.28,-72.863,62],
   ["DCF0-glass5",326.797,7.41,-77.041,328.052,7.2,-73.754,68],
   ["DCF0-flower5",320.887,7.18,-74.995,321.817,7.24,-71.849,73],
   ["DCF0-sill5",325.406,6.61,-75.434,325.231,5.92,-72.892,67],
   ["DCF0-cornice5",321.06,11.23,-76.449,322.075,10.95,-71.928,68],
   ["DCF0-plate5",319.511,8.36,-74.501,319.961,8.66,-71.282,72],
   ["DCF0-attic5",322.318,15.46,-79.144,324.408,15.65,-72.641,77],
   ["DCF0-ridge5",321.798,19.51,-77.73,323.529,15.9,-72.372,73],
   ["DCF0-from7",329.278,7.46,-78.708,326.522,8.32,-73.286,79],
   ["DCF0-from3",316.706,7.31,-75.882,322.859,8.74,-72.167,80],
   ["DCF0-band5",324.749,13.43,-77.105,325.221,13.31,-72.889,74],
   ["DCF0-flashing",328.465,21.21,-75.072,324.351,17.92,-72.623,73],
   ["DCF0-cheek",318.406,20.36,-72.198,322.39,18.05,-72.024,78],
   ["DCF0-ridgecap",322.442,23.05,-73.943,323.184,19.65,-72.267,79],
   ["DCF1-front3",312.144,7.44,-75.643,314.123,9.12,-69.441,88],
   ["DCF1-shop3",315.826,7.53,-74.157,316.963,7.24,-70.343,75],
   ["DCF1-centre3",312.951,7.34,-72.804,314.047,7.24,-69.417,72],
   ["DCF1-right3",309.669,7.21,-72.203,311.283,7.43,-68.539,74],
   ["DCF1-bracket",313.772,8.77,-72.991,314.18,8.53,-69.459,66],
   ["DCF1-iron3",316.919,8.43,-73.822,318.317,8.82,-70.772,71],
   ["DCF1-upper3",312.149,11.38,-75.361,314.028,11.16,-69.411,86],
   ["DCF1-from5",318.374,7.46,-75.155,315.315,8.43,-69.819,81],
   ["DCF1-from1",306.828,7.4,-71.899,312.245,8.32,-68.845,82],
   ["DCF1-base3",314.933,6.67,-72.31,316.201,6.17,-70.101,74],
   ["DCF1-threshold3",312.65,6.65,-71.502,313.999,6.24,-69.402,73],
   ["DCF1-roof3",312.618,16.47,-75.374,314.276,13.93,-69.489,84],
   ["DCF1-unit3",310.868,8.93,-71.566,311.016,8.72,-68.455,65],
   ["DCF0-join7",328.397,7.53,-78.239,329.965,8.074,-74.338,74],
   ["DCF0-join3",317.337,7.6,-75.123,318.957,8.35,-70.976,76],
   ["DCF0-pipe7",328.535,14.51,-78.094,329.965,13.4,-74.338,79],
   ["DCF0-pipe3",317.449,14.35,-75.157,318.969,13.53,-70.979,76],
   ["DCF2-front1",303.165,7.22,-72.648,305.374,9.17,-66.503,84],
   ["DCF2-gate1",303.908,7.12,-70.439,305.361,7.32,-66.498,68],
   ["DCF2-left1",306.497,7.13,-70.246,307.684,7.12,-67.336,67],
   ["DCF2-right1",301.653,7.21,-68.85,303.103,7.19,-65.684,64],
   ["DCF2-canopy",303.987,8.48,-70.84,305.436,8.49,-66.525,71],
   ["DCF2-braces",305.636,6.83,-68.83,307.214,8.63,-67.166,81],
   ["DCF2-upper1",303.61,10.96,-71.267,305.257,10.84,-66.461,83],
   ["DCF2-ridge1",303.171,16.26,-71.747,305.295,13.89,-66.475,81],
   ["DCF2-from3",308.052,7.47,-71.89,305.709,8.14,-66.624,80],
   ["DCF2-corner1",298.698,7.16,-69.029,303.517,8.27,-65.834,77],
   ["DCF2-handle1",305.482,6.63,-68.817,305.408,6.87,-66.515,69],
   ["DCF2-step1",303.668,6.24,-68.482,305.342,5.72,-66.492,67],
   ["DCF2-alley1",300.582,7.16,-63.532,303.496,7.99,-59.324,76],
   ["DCF2-lane1",305.258,6.92,-48.439,305.433,7.56,-53.329,77],
   ["DCF2-shutter1",299.994,6.78,-61.156,302.703,6.68,-61.779,71],
   ["DCF2-down1",301.155,7.45,-58.894,303.407,7.59,-59.6,78],
   ["DCF2-window1",300.757,10.16,-59.249,302.737,10.85,-61.675,82],
   ["DCF2-shop1",302.519,7.07,-54.9,305.07,7.31,-54.452,76],
   ["DCF2-lamp1",304.881,8.07,-48.012,306.967,8.61,-48.581,81],
   ["DCF2-side1",303.174,10.19,-51.832,305.132,10.71,-54.262,80],
   ["DCF2-grade1",303.754,6.17,-52.997,305.147,5.58,-54.214,72],
   ["DC39-ridge",360.11,13.43,-60.72,357.21,13.41,-62.63,57],
   ["DC39-lane",351.5,7.2,-86,353,8.65,-81,80],
   ["DC39-pub",352,7,-84.45,353,6.65,-81,77],
   ["DC39-step",351.6,6,-82.33,352,5.58,-80.8,62],
   ["DC39-glass",353,6.95,-83.6,354,6.95,-81.4,55],
   ["DC39-sill",351.96,9.8,-84.6,353,10.36,-81,77],
   ["DC39-sky",351.5,13.28,-86,353,12.41,-81,78],
   ["DC39-east",357,7.03,-86,353,8.41,-81,78],
   ["DC39-west",347,7.04,-82,353,8.23,-81,72],
   ["DC39-zakatna",358.9,7.05,-56.5,357,8.68,-62,91],
   ["DC39-low",357.3,6.06,-59.2,356.6,6.17,-61.9,87],
   ["DC39-gable",365,7.12,-61,361,8.58,-66,78],
   ["DC39-return",364,7.2,-57,358,8.7,-62,75],
   ["DC39-seam",352.6,7.3,-57,353,8.4,-61,74],
   ["DC39-top",358.6,14.4,-57.2,357.2,12.7,-62,90],
   ["DC39-drain",354.4,6.5,-59,353,6.7,-60.8,68],
   ["DC39-stair",364,7.17,-66,361,7.8,-66,88],
   ["D9A4-arch7",338.978,7.287,-80.591,339.942,7.386,-77.184,66],
   ["D9A4-sconce",339.12,8.398,-79.451,339.949,8.595,-77.184,72],
   ["D9A4-overview",343.056,7.553,-84.13,344.697,9.944,-78.587,85],
   ["D9A4-south",349.454,7.56,-54.796,348.081,8.682,-59.375,92],
   ["D9A4-deck",349.457,8.659,-55.647,348.319,9.544,-59.446,85],
   ["D9A4-yellow",347.033,6.927,-55.914,345.546,7.041,-58.615,79],
   ["D9A4-grille",351.214,6.699,-57.666,350.457,6.797,-60.087,77],
   ["D9A4-garden",350.331,10.44,-56.81,348.252,10.06,-59.426,78],
   ["D9A4-eastward",341.557,7.014,-53.846,348.671,7.871,-59.552,62],
   ["D9A4-westward",355.643,7.021,-57.811,348.078,8.141,-59.374,69],
   ["D9A4-coping",349.515,6.023,-58.007,350.33,5.837,-60.049,68],
   ["D9A4-trellis",352.514,9.76,-58.463,350.25,10.106,-60.025,86],
   ["D9A4-soffit",347.134,6.643,-57.237,348.769,8.945,-59.581,84],
   ["D9A4-rearroof",349.373,13.124,-54.963,348.054,12.827,-59.367,82],
   ["D9A4-arch",348.652,7.263,-83.177,349.597,7.417,-80.037,65],
   ["D9A4-plaques",348.551,8.274,-82.001,349.79,8.773,-80.119,58],
   ["D9A4-jamb",348.338,6.182,-81.606,349.494,6.616,-80.006,76],
   ["D9A4-front",343.056,7.23,-84.13,344.697,8.52,-78.587,79],
   ["D9A4-fornax",346.244,7.176,-82.872,344.795,7.562,-78.616,67],
   ["D9A4-entry",343.708,7.03,-81.842,344.709,7.071,-78.591,60],
   ["D9A4-east",350.058,7.17,-85.138,346.135,8.37,-79.013,75],
   ["D9A4-west",336.189,7.12,-80.939,344.361,8.221,-78.488,72],
   ["D9A4-lettering",344.511,8.351,-81.047,344.846,8.854,-78.631,61],
   ["D9A4-basket",341.268,6.581,-79.952,342.198,6.858,-77.848,62],
   ["D9A4-upper",343.047,10.551,-84.064,344.658,11.759,-78.576,72],
   ["D9A4-lamp",347.096,7.811,-82.051,349.752,8.577,-80.083,65],
   ["D9A4-roof",343.182,15.181,-84.035,344.902,13.305,-78.648,80],
   ["D9A4-grade",346.362,6.042,-80.994,344.627,5.8,-78.566,66],
   ["D9A4-cellar",340.746,6.23,-79.809,342.146,6.087,-77.832,52],
   ["DCF3-courtwest",350.679,9.473,-109.699,356.01,9.473,-115.255,72],
   ["DCF3-bibi",337.429,6.842,-117.877,351.33,7.45,-121.316,37],
   ["BP4-plan",401.15,32.96,-129.65,400.84,3.54,-135.44,62]]:
   c.global_position=Vector3(view[1],view[2],view[3])
   c.look_at(Vector3(view[4],view[5],view[6]))
   c.fov=view[7]
   c.reset_physics_interpolation()
   await qa.shot("historic-"+view[0])
 qa.log.close()
 tree.quit(1 if qa.bad else 0)

func survey_pilznenska(space):
 # Candidate infill at the junction with Lwowska. A vertical grid
 # detects roofs, and transverse rays also catch wall-only colliders.
 var blocked=[]
 var ground=[]
 var count=0
 var center=Vector3(400.87,0.,-134.22)
 var east=Vector3(.978148,0.,-.207912)
 var south=east.cross(Vector3.UP)
 for i in range(-8,9):
  for j in range(-7,8):
   var p=center+east*i+south*j
   var hit=space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*26.,p-Vector3.UP*3.,1))
   count+=1
   if hit.is_empty():
    blocked.append([i,j,"no ground"])
    continue
   ground.append(hit.position.y)
   if hit.position.y>7. or hit.normal.y<.8:blocked.append([i,j,str(hit.collider.name),hit.position.y])
 for h in [5.51,9.41,12.41]:
  for side in [east,south]:
   var across=side.cross(Vector3.UP)
   var extent=8.33 if side==east else 7.22
   for k in range(-7,8):
    var p=center+Vector3.UP*h+across*k
    var ray=space.intersect_ray(PhysicsRayQueryParameters3D.create(p-side*extent,p+side*extent,1))
    count+=1
    if ray:blocked.append([ray.position.x,ray.position.z,str(ray.collider.name),h])
 print("TW_BP4_SURVEY ",JSON.stringify([count,ground.min(),ground.max(),blocked]))

func historic_physics(district,space):
 survey_pilznenska(space)
 if not preload("res://v660/bima_court.gd").probes(space):
  qa.bad+=1
  push_error("Bima courtyard")
 if not preload("res://v660/waska.gd").probes(space,preload("res://v660/waska.gd").LOTS.keys()):
  qa.bad+=1
  push_error("Waska approach")
 if not preload("res://v660/wekslarska17.gd").probes(space):
  qa.bad+=1
  push_error("Wekslarska 17 pavement")
 if not preload("res://v660/wekslarska19.gd").probes(space):
  qa.bad+=1
  push_error("Wekslarska 19 pavement")
 if not preload("res://v660/wekslarska9.gd").probes(space):
  qa.bad+=1
  push_error("Wekslarska 9 pavement")
 if not preload("res://v660/wekslarska11.gd").probes(space):
  qa.bad+=1
  push_error("Wekslarska 11 pavement")
 if not load("res://v660/south.gd").one_probes(space):
  qa.bad+=1
  push_error("Wekslarska 1 pavement")
 if not load("res://v660/south.gd").three_probes(space):
  qa.bad+=1
  push_error("Wekslarska 3 pavement")
 if not load("res://v660/south.gd").five_probes(space):
  qa.bad+=1
  push_error("Wekslarska 5 pavement")
 if not load("res://v660/kreta.gd").tracks15(space):
  qa.bad+=1
  push_error("Kreta 6 pavement")
 if not load("res://v660/kreta.gd").tracks13(space):
  qa.bad+=1
  push_error("Kreta 4 pavement")
 if not load("res://v660/kreta.gd").tracks11(space):
  qa.bad+=1
  push_error("Kreta 2 pavement")
 if not load("res://v660/zydowska.gd").walk3(space):
  qa.bad+=1
  push_error("Zydowska 3 pavement")
 if not load("res://v660/zydowska.gd").walk5(space):
  qa.bad+=1
  push_error("Zydowska 5 pavement")
 if not load("res://v660/zydowska.gd").walks_two(space):
  qa.bad+=1
  push_error("Zydowska 2 access")
 if not preload("res://v660/museum.gd").kap9_walk(space):
  qa.bad+=1
  push_error("Kapitulna 9 and museum gate")
 if not preload("res://v660/museum.gd").kap11_walk(space):
  qa.bad+=1
  push_error("Kapitulna 11 access")
 if not load("res://v660/market_wings.gd").kap_walk(space):
  qa.bad+=1
  push_error("Kapitulna 13 access")
 if not load("res://v660/north.gd").check20(space):
  qa.bad+=1
  push_error("Rynek 20 arcade")
 if not load("res://v660/north.gd").check19(space):
  qa.bad+=1
  push_error("Rynek 19 buttress and arcade")
 if not load("res://v660/east.gd").check15(space):
  qa.bad+=1
  push_error("Rynek 15 shopfronts")
 if not load("res://v660/market_wings.gd").stara_walk(space):
  qa.bad+=1
  push_error("Rynek 15 access from Stara")
 if not load("res://v660/zydowska.gd").school_walk(space):
  qa.bad+=1
  push_error("Rybny 8 access")
 if not load("res://v660/zydowska.gd").four_walk(space):
  qa.bad+=1
  push_error("Zydowska 4 access")
 if not load("res://v660/zydowska.gd").pharmacy_walk(space):
  qa.bad+=1
  push_error("Zydowska 6 access")
 if not load("res://v660/stara.gd").walk7(space):
  qa.bad+=1
  push_error("Stara pavement")
 if not load("res://v660/zydowska9.gd").probes(space):
  qa.bad+=1
  push_error("Zydowska 9 pavement")
 if not load("res://v660/south.gd").two_probes(space):
  qa.bad+=1
  push_error("Zakatna 2 pavement")
 if not load("res://v660/south.gd").four_probes(space):
  qa.bad+=1
  push_error("Zakatna 4 pavement")
 if not load("res://v660/south.gd").six_probes(space):
  qa.bad+=1
  push_error("Zakatna 6 pavement")
 if not load("res://v660/south.gd").eight_probes(space):
  qa.bad+=1
  push_error("Zakatna 8 pavement")
 if not load("res://v660/south.gd").seven_probes(space):
  qa.bad+=1
  push_error("Wekslarska 7 pavement")
 if not preload("res://v660/wekslarska13.gd").probes(space):
  qa.bad+=1
  push_error("Wekslarska 13 pavement")
 if not preload("res://v660/wekslarska15.gd").probes(space):
  qa.bad+=1
  push_error("Wekslarska 15 frontage")
 if not preload("res://v660/wekslarska15.gd").passage_probes(space):
  qa.bad+=1
  push_error("Wekslarska 15 passage")
 if not preload("res://v660/wekslarska15.gd").court_probes(space):
  qa.bad+=1
  push_error("Zakatna 16 courtyard")
 if not preload("res://v660/wekslarska13.gd").courtyard_probes(space):
  qa.bad+=1
  push_error("Zakatna 14 courtyard")
 if not preload("res://v660/wekslarska4.gd").probes(space):
  qa.bad+=1
  push_error("Wekslarska 4 pavement")
 if not preload("res://v660/wekslarska6.gd").probes(space):
  qa.bad+=1
  push_error("Wekslarska 6 stairs")
 if not preload("res://v660/pilznenska3.gd").probes(space):
  qa.bad+=1
  push_error("Brama Pilznenska 3 stairs")
 if not preload("res://v660/pilznenska5.gd").probes(space):
  qa.bad+=1
  push_error("Szeroka and Brama Pilznenska 5")
 if not preload("res://v660/zakatna19.gd").probes(space):
  qa.bad+=1
  push_error("Zakatna 19 access")
 if not preload("res://v660/zydowska17.gd").probes(space):
  qa.bad+=1
  push_error("Zydowska 17 access")
 if not preload("res://v660/rybny.gd").probes(space):
  qa.bad+=1
  push_error("Zydowska 8 access")
 if not preload("res://v660/skwer.gd").probes(space):
  qa.bad+=1
  push_error("Skwer Starej Synagogi")
 if not preload("res://v660/zydowska12.gd").probes(space):
  qa.bad+=1
  push_error("Zydowska 12")
 if not preload("res://v660/zydowska16.gd").probes(space):
  qa.bad+=1
  push_error("Zydowska 16")
 if not preload("res://v660/florence.gd").probes(space):
  qa.bad+=1
  push_error("Zydowska 18-20")
 if not preload("res://v660/zydowska19.gd").probes(space):
  qa.bad+=1
  push_error("Zydowska 19 access")
 if not preload("res://v660/kreta10.gd").probes(space):
  qa.bad+=1
  push_error("Kręta 10 thresholds")
 if not preload("res://v660/ogrod22.gd").probes(space):
  qa.bad+=1
  push_error("Garden passage or door inaccessible")
 if not "--baseline-geometry" in OS.get_cmdline_user_args() and not preload("res://v660/pilznenska4.gd").probes(space):
  qa.bad+=1
  push_error("BP4 junction or threshold inaccessible")
 if "--inspect" in OS.get_cmdline_user_args():
  preload("res://v660/inspect.gd").check_accesses(district.get_parent(),space)
 # Traverse the OSM centreline from Rybna to the Lwowska junction.
 var walk=qa.hub.WALOWA_EAST
 var defects=[]
 var tested=0
 var jump=0.
 for offset in [-.48,0.,.48]:
  var last_floor=null
  for segment in range(1,walk.size()):
   var a=Vector3(walk[segment-1][0],0.,walk[segment-1][1])
   var b=Vector3(walk[segment][0],0.,walk[segment][1])
   var steps=ceili(a.distance_to(b)/.42)
   for k in range(steps+int(segment==walk.size()-1)):
    var p0=a.lerp(b,k/float(steps))+(b-a).normalized().cross(Vector3.UP)*offset
    var hit0=space.intersect_ray(PhysicsRayQueryParameters3D.create(p0+Vector3.UP*7.,p0-Vector3.UP*9.,1))
    tested+=1
    if hit0.is_empty() or hit0.normal.y<.82:
     defects.append(["surface",p0.x,p0.z])
     continue
    var level=hit0.position
    if last_floor!=null:jump=maxf(jump,absf(last_floor.y-level.y))
    var block0=space.intersect_ray(PhysicsRayQueryParameters3D.create(level+Vector3.UP*.21,level+Vector3.UP*1.94,1))
    if block0:defects.append([str(block0.collider.name),p0.x,p0.z])
    last_floor=level
 print("TW_WALOWA_WALK ",JSON.stringify([tested,jump,defects]))
 if tested!=1431 or not defects.is_empty() or jump>.21:qa.bad+=1
 var pedestrian=CapsuleShape3D.new()
 pedestrian.radius=.31
 pedestrian.height=1.79
 var fit=PhysicsShapeQueryParameters3D.new()
 fit.shape=pedestrian
 fit.collision_mask=1
 var gate_errors=[]
 var gate_samples=0
 # Cross each arch along three lines perpendicular to the wall.
 for portal in [[362.222,-179.188,.788,.615],[372.264,-166.592,.398,.917]]:
  var along=Vector3(portal[2],0.,portal[3]).normalized()
  var through=along.cross(Vector3.UP)
  for offset in [-.42,0.,.42]:
   for k in range(-4,5):
    var sample=Vector3(portal[0],0.,portal[1])+along*offset+through*.321*k
    var paving=space.intersect_ray(PhysicsRayQueryParameters3D.create(sample+Vector3.UP*4.,sample,1))
    gate_samples+=1
    if paving.is_empty() or paving.normal.y<.85:
     gate_errors.append([portal[0],offset,k,"floor"])
     continue
    var base_pt=paving.position
    var obstruction=space.intersect_ray(PhysicsRayQueryParameters3D.create(base_pt+Vector3.UP*.15,base_pt+Vector3.UP*2.,1))
    if obstruction:gate_errors.append([portal[0],offset,k,"clearance"])
    fit.transform=Transform3D(Basis.IDENTITY,base_pt+Vector3.UP*.956)
    if not space.intersect_shape(fit,1).is_empty():gate_errors.append([portal[0],offset,k,"capsule"])
 print("TW_SQUARE_PASSAGES ",JSON.stringify([gate_samples,gate_errors]))
 if not gate_errors.is_empty():qa.bad+=1
 # Positive controls. Missing blockers must also fail the test.
 var controls=[]
 for body in district.get_children():
  if not body.has_meta("square_obstacle"):continue
  var pt=body.global_position
  var ray=PhysicsRayQueryParameters3D.create(pt+Vector3.UP*3.,pt,1)
  if space.intersect_ray(ray).get("collider")==body:controls.append(body.get_meta("square_obstacle"))
 controls.sort()
 print("TW_SQUARE_SOLIDS ",JSON.stringify(controls))
 if controls!=["back","back","bed","seat","seat","wall","wall","wall","wall"]:qa.bad+=1

 # Ray above the shrubs must reach the structural wall. At chest height
 # the same ray must instead meet the planting strip on the square.
 var segment_center=Vector3(391.935,0.,-167.57)
 var away=Vector3(-5.82,0.,-15.55).normalized()
 var hedge=district.get_node_or_null("E093_Hedge")
 var probes=[]
 for step in [-6.,0.,6.]:
  for altitude in [3.44,7.]:
   var pivot=segment_center+Vector3.UP*altitude+away.cross(Vector3.UP)*step
   var contact=space.intersect_ray(PhysicsRayQueryParameters3D.create(pivot+away*3.,pivot-away*.2,1))
   var found=str(contact.collider.name) if contact else ""
   probes.append(found)
   if found!=("E093_Planting" if altitude<4. else "Lot_E093"):qa.bad+=1
 var sprays=hedge.multimesh.instance_count if hedge and hedge.multimesh else 0
 if sprays!=209:qa.bad+=1
 print("TW_WALOWA_47 ",JSON.stringify([sprays,probes]))
