extends "res://v660/zydowska.gd"

# TSM annex 5, records 14 and 15. Two staircases with elevators,
# eleven storeys above ground. Derive their axes from the lift overruns
# in the GUGiK model. Glazing shapes and paint remain estimates.
const CONCRETE=Color("bebeb8")
const GALV=Color("666769")

func streets(district):
 d=district
 rng.seed=1976
 retire_old_rows()
 address=2
 m.group="Glowackiego_2_DDF4"
 grades[m.group]=-12.226
 tower([Vector2(-735.36,390.41),Vector2(-727.57,384.89),Vector2(-708.74,411.47),Vector2(-716.52,416.98)],21.475,22.195,Color("d6b187"))
 address=6
 m.group="Glowackiego_6_DDF5"
 grades[m.group]=-12.171
 tower([Vector2(-781.48,410.93),Vector2(-773.35,405.25),Vector2(-754.17,431.83),Vector2(-762.18,437.60)],20.534,21.294,Color("9fb5b5"))
 # No. 10-14, TSM register item 16. The two measured lift overruns
 # on Survey backdrop -11 -6 set the stair centres. Paint, balcony
 # spacing and glazing are provisional until a street view is located.
 address=10
 m.group="Glowackiego_10_14_E01B"
 grades[m.group]=-12.916
 tower([Vector2(-828.68,414.51),Vector2(-820.62,408.83),Vector2(-801.78,435.61),Vector2(-809.82,441.27)],21.024,21.744,Color("d4d0b6"))
 install_fronts()

func tower(ring,west,east,tone):
 for j in 4:
  plane(ring[(j+1)%4],ring[j])
  var top=west if j==3 else east
  var base=level(L*.5)+.484
  var floor_h=(west-.633-base)/11.
  box(L*.5,base-.849,.051,L,1.774,.137,GALV)
  if address==10:
   box(L*.5,(top+base)*.5,.047,L,top-base,.081,Color("dcd9cf"))
   if j%2==0:
    box(L-.214,(top+base)*.5,.113,.237,top-base,.092,CONCRETE)
    box(.282,(top+base)*.5,.113,.367,top-base,.092,IVORY)
    if j==0:
     plaque(L*.5,west-4.1,.195,"10-14",1.096,Color("55524c"))
     plaque(L*.5,west-5.3,.197,"GŁOWACKIEGO",.314,EBONY)
    continue
  if j%2==0:
   var trim=Vector2(L,(east-west)*(1 if j==2 else -1))
   box(L*.5,.5*(east+west)-.127,.081,trim.length(),.201,.276,GALV,2,trim.angle())
   var u=L*(.34 if j==0 else .66)
   box(u,.5*(west+base)-.11,.072,L*.32,west-base-.22,.125,tone)
   for k in 11:
    var y=base+(k+.5)*floor_h
    plain_sash(u,y,1.382,1.538,IVORY,.213)
    box(u,y-.921,.198,1.531,.079,.26,GALV,2)
   box(L-u,west-4.12,.112,2.911,4.563,.122,IVORY)
   plaque(L-u,west-3.661,.218,str(address),2.17,Color("434a4d"))
   plaque(L-u,west-5.307,.223,"GŁOWACKIEGO",.235,EBONY)
   continue
  box(L*.5,top-.182,.156,L+.111,.329,.32,IVORY)
  box(L*.5,top+.011,.193,L+.142,.074,.412,GALV,2)
  for level_id in 11:
   var y=base+level_id*floor_h
   box(L*.5,y,.074,L,.047,.107,CONCRETE)
  for col in 12:
   var x=L*(col+.5)/12.
   var stair=j==1 and col in [3,9]
   var balcony=j==3 and col in [1,4,7,10]
   if stair and address==10:x=L*(.279 if col==3 else .774)
   elif stair:x=L*(.254 if col==3 else .746)
   elif j==1 and col in [2,8]:x-=.412
   var w=L/12.
   if stair or balcony:
    box(x,(top+base)*.5,.102,w-.104,top-base-.075,.147,tone)
   for k in 11:
    var y=base+k*floor_h
    # Local grade differs by almost two metres between these entrances.
    # Leave the structural floors horizontal. Redistribute only the
    # stairwell lights between the canopy and the unchanged top light.
    if stair and address==10:
     var half_door=.44*1.815
     var foot=maxf(level(x-half_door),maxf(level(x),level(x+half_door)))+.119
     var lowest=maxf(base+floor_h+.891,foot+3.547)
     var highest=base+10.*floor_h+.891
     if k==0:
      y=foot
      var curb=minf(level(x-half_door),level(x+half_door))
      var drop=foot-curb+.33
      box(x,foot-drop*.5-.014,.261,2.053,drop,.477,CONCRETE)
      d.barrier(pt(x,foot-drop*.5-.014,.261),Vector3(2.053,drop,.477)).basis=f.basis
      if col==3:
       for step_id in [1,2]:
        var tread=Vector3(x,foot-step_id*.17-.151,.597+step_id*.315)
        var size=Vector3(2.026,.302,.329)
        box(x,tread.y,tread.z,size.x,size.y,size.z,CONCRETE)
        d.barrier(f*tread,size).basis=f.basis
      print("TW660 E01B stair ",JSON.stringify([col,foot,y+2.199,y+2.331,lowest-.7845,highest+.7845,top]))
     else:y=lerpf(lowest,highest,float(k-1)/9.)-.891
    if stair and k==0:
     portal(x,1.815,y+2.199,.119,1,EBONY,false,.246,true)
     if address==6:
      # Use the outer handle plane so the sight lines terminate in
      # front of the solid door. Both stair cores share this datum.
      var edge=.44*1.815
      var sill=maxf(level(x-edge),maxf(level(x),level(x+edge)))+.119
      var clear=y+2.199-sill
      if not d.entrance_points.has("DDF5"):d.entrance_points["DDF5"]=[]
      d.entrance_points["DDF5"].append([pt(x,sill+clear*.5,.168),f.basis.z,f.basis.x,clear])
     box(x,y+2.425,.861,2.549,.188,1.783,GALV,2)
     box(x,y+2.543,.861,2.583,.069,1.827,IVORY)
     plaque(x,y+2.417,1.77,"10-14" if address==10 else str(address),.161,IVORY)
     for side in S:beam(Vector3(x+side*1.14,y+2.38,1.385),Vector3(x+side*1.14,y+1.958,.254),.037,GALV,2)
     display_light(x,y+2.167,.971,3.8,.56)
     continue
    var tall=balcony and k>0
    var wide=1.204 if stair else (1.903 if col%3 or address==6 else 1.456)
    plain_sash(x,y+(.891 if stair else 1.261 if tall else 1.513),wide,2.311 if tall else 1.569,IVORY,.245)
    if wide>1.8:box(x+.476,y+(1.261 if tall else 1.513),.366,.05,2.282 if tall else 1.52,.053,IVORY)
    if tall:
     box(x,y+.017,.627,2.558,.138,1.385,CONCRETE)
     box(x,y+.561,1.3,2.456,.824,.083,tone)
     for side in S:
      box(x+side*1.196,y+.539,.777,.094,.838,1.069,CONCRETE)
      box(x+side*1.198,y+1.106,.78,.053,.048,1.108,GALV,2)
     box(x,y+1.106,1.316,2.476,.047,.057,GALV,2)
     for bar in 5:box(x+(bar-2)*.598,y+.562,1.354,.029,1.082,.041,GALV,2)

# DDF4 already had stock glazing on the two long sides. Its windows
# belonged to shared chunks, not to the named wall or the roof mesh.
# Test all three triangle corners in the measured east facade basis.
func retire_old_rows():
 plane(Vector2(-708.74,411.47),Vector2(-727.57,384.89))
 var counts={}
 for suffix in ["1691","1791"]:
  for material in ["render","oak","rooms","lime","metal"]:
   var chunk=material+"650_"+suffix
   var old=d.get_parent().get_node("Krakowska/"+chunk)
   var to_local=f.affine_inverse()*old.global_transform
   var replacement=ArrayMesh.new()
   var removed=0
   for part in old.mesh.get_surface_count():
    var arrays=old.mesh.surface_get_arrays(part)
    var points=arrays[Mesh.ARRAY_VERTEX]
    var indices=arrays[Mesh.ARRAY_INDEX]
    if indices==null or indices.is_empty():indices=PackedInt32Array(range(points.size()))
    var keep=PackedInt32Array()
    for k in range(0,indices.size(),3):
     var inside=true
     for j in 3:
      var p=to_local*points[indices[k+j]]
      if p.x<-.155 or p.x>L+.155 or p.y< -12.64 or p.y>22.66 or p.z< -11.28 or p.z>1.732 or (p.z<-.32 and p.z> -9.27):
       inside=false
       break
     if inside:removed+=1
     else:
      for j in 3:keep.append(indices[k+j])
    if keep.is_empty():continue
    arrays[Mesh.ARRAY_INDEX]=keep
    replacement.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
    replacement.surface_set_material(replacement.get_surface_count()-1,old.mesh.surface_get_material(part))
   if replacement.get_surface_count()>0:old.mesh=replacement
   else:old.visible=false
   counts[chunk]=removed
   if removed<1:push_error("DDF4 missing original detail batch "+chunk)
 print("TW660 DDF4 old triangles ",JSON.stringify(counts))
