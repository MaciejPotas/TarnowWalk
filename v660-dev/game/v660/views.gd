extends Node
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
 var rows=JSON.parse_string(FileAccess.get_file_as_string("res://v660/views.json"))
 var offsets=JSON.parse_string(FileAccess.get_file_as_string("res://v660/view_offsets.json")) if FileAccess.file_exists("res://v660/view_offsets.json") else {}
 if "--revisit" in OS.get_cmdline_user_args():
  var order=JSON.parse_string(FileAccess.get_file_as_string("res://v660/revisit.json"))
  var index={}
  for row in rows:index[row[0]]=row
  rows=order.map(func(id):return index[id])
 var output=qa.dir+"/views"
 DirAccess.make_dir_recursive_absolute(output)
 var space=qa.hub.a.get_world_3d().direct_space_state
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
    p=Vector3([18.72,-1.69,28.22,8.52,10.64][j],0.,[199.31,206.72,192.34,197.19,164.31][j])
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
    if j==4:face=Vector3(149.32,0.,-216.55)
   if r[0]=="D70A":
    face=Vector3(114.1,0.,-215.56)
    p=Vector3([121.2,110.2,131.55,118.21,122.711][j],0.,[-204.83,-203.02,-217.03,-209.61,-226.66][j])
    if j==3:face=Vector3(114.1,0.,-215.56)
    if j==4:face=Vector3(117.64,0.,-227.95)
   if r[0]=="D709":
    face=Vector3(138.65,0.,-230.0)
    p=Vector3([143.7,135.24,151.31,139.26,144.23][j],0.,[-221.24,-217.63,-224.81,-225.8,-222.86][j])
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
   var ray=PhysicsRayQueryParameters3D.create(p+Vector3.UP*13.,p-Vector3.UP*24.,1)
   var hit=space.intersect_ray(ray)
   var key="views/"+r[0]+"-"+["front","left","right","detail","control"][j]
   if hit.is_empty() or hit.normal.y<.56:
    qa.record("NO FLOOR "+key)
    continue
   p.y=hit.position.y+(rng.randf_range(1.25,1.83) if j==4 else 1.65)
   c.global_position=p
   var dist=maxf(.2,Vector2(face.x-p.x,face.z-p.z).length())
   var up=atan2(r[6]-1.55,dist)
   var down=atan2(1.95,dist)
   low=dist*tan((up-down)*.5)
   c.look_at(Vector3(face.x,p.y+(.46 if j==3 else low),face.z))
   c.fov=43. if j==3 else clampf(rad_to_deg(up+down)+7.,59.,99.)
   if r[0]=="D7D1" and j==0:
    c.global_position=Vector3(224.,7.95,-46.)
    c.look_at(Vector3(241.,16.22,-75.))
    c.fov=53.
   if r[0]=="D7C9" and j in [1,2]:
    c.global_position.y+=3.85
    c.look_at(Vector3(face.x,p.y+4.41,face.z))
   if r[0]=="E1CB":
    c.look_at(Vector3(face.x,p.y+.416,face.z))
    c.fov=69.
   c.reset_physics_interpolation()
   await qa.shot(key)
  print("VIEWSET ",i," ",r[0])
 if "--crosscheck" in OS.get_cmdline_user_args():
  for view in [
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
   ["D706-gate",171.6,5.722,-236.3,169.81,5.83,-241.72,48.],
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
 qa.log.close()
 tree.quit()
