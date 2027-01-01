extends RefCounted

const ROOT="res://v660/moscickiego/"

static func grid(file):
 var f=FileAccess.open(ROOT+file+".deflate",FileAccess.READ)
 var bytes=f.get_32()
 return f.get_buffer(f.get_length()-4).decompress(bytes,FileAccess.COMPRESSION_DEFLATE).to_float32_array()

# Join the surveyed Sowińskiego profile to the imported pavement at
# the corner. The visual mesh and its collision share these vertices.
static func sowinskiego(d):
 var delta=grid("sow")
 for j in range(0,delta.size(),3):
  var i=int(delta[j])
  if absf(d.data[i]-delta[j+1])>.0001 or d.data[i+2]<0.:
   push_error("Sowinskiego grade mismatch at "+str(i))
   return
 for j in range(0,delta.size(),3):
  var i=int(delta[j])
  var grid_index=i/3
  d.street_correction[Vector2i(grid_index%d.W+d.X,grid_index/d.W+d.Z)]=delta[j+1]-delta[j+2]
  d.data[i]=delta[j+2]
 print("TW_MOS Sowinskiego grade ",delta.size()/3)

# Join the ALS frontage to the existing road and the driveway at no. 15.
static func krasinskiego(d):
 var along=Vector2(21.36,-7.43).normalized()
 for z in range(14,55):
  for x in range(-438,-395):
   var k=((z-d.Z)*d.W+x-d.X)*3
   var delta=Vector2(x+423.37,z-45.70)
   var s=delta.dot(along)
   var outward=along.cross(delta)
   var weight=smoothstep(-5.,0.,s)*(1.-smoothstep(21.,26.1,s))
   weight*=smoothstep(-8.,-1.,outward)*(1.-smoothstep(1.43,7.86,outward))
   d.data[k]=lerpf(d.data[k],-12.623+clampf(s,0.,22.62)*.0092,weight)
   # Keep the drive clear of both plinths, with a footway on the west.
   var west=-s-outward*.0052
   if west>-1. and west<6.:
    var curb=west-2.55+maxf(0.,maxf(outward-1.6,-outward-16.))
    d.data[k+1]=minf(d.data[k+1],curb)
   elif s>21. and s<25.:
    var curb=s-23.04+.049*outward+maxf(0.,outward-2.)
    d.data[k+1]=minf(d.data[k+1],curb)

# Raised garden, stair landing and inner court. Remain below the
# landing at the adjoining tenement behind the retaining wall.
static func convent(d):
 var along=Vector2(-18.27,6.44).normalized()
 for x in range(-419,-354):
  for z in range(39,87):
   var k=((z-d.Z)*d.W+x-d.X)*3
   var delta=Vector2(x+373.54,z-54.67)
   var s=delta.dot(along)
   var v=along.cross(delta)
   if v>14.68:continue
   # At no. 18 the imported road buffer painted a second roadway
   # across the actual footway. Preserve the travelled lanes.
   if v>7. and s> -4. and s<42.:
    var curb=v-14.823+maxf(0.,maxf(-s-2.75,s-38.4)*1.29)
    d.data[k+1]=minf(d.data[k+1],curb)
   var base=-11.756-.0014*maxf(0.,s-13.)
   var apron=smoothstep(1.1,18.86,s)
   var garden=base-.094*smoothstep(1.71,7.,v)-(.28+.165*apron)*smoothstep(7.,10.79,v)
   var flanks=smoothstep(-5.65,-.455,s)*(1.-smoothstep(19.412,24.334,s))
   flanks=maxf(flanks,smoothstep(2.,7.1,v)*smoothstep(-6.1,-.4,s)*(1.-smoothstep(34.,41.,s)))
   var blend=flanks*smoothstep(-8.,-2.,v)*(1.-smoothstep(9.91,14.53,v))
   var level=lerpf(d.data[k],garden,blend)
   var link=smoothstep(-6.51,-4.73,s)*(1.-smoothstep(-.4,1.58,s))
   link*=smoothstep(-10.52,-6.3,v)*(1.-smoothstep(-1.73,2.14,v))
   level=lerpf(level,-11.606,link)
   var court=smoothstep(-10.02,-5.24,s)*(1.-smoothstep(11.45,14.,s))
   court*=smoothstep(10.,14.,-v)*(1.-smoothstep(24.77,29.28,-v))
   d.data[k]=lerpf(level,-11.49,court)

static func convent_court(d):
 # The auxiliary building DF7F shares this court. Blend below its
 # neighbours, inside the garden and away from the public street.
 var heights=grid("convent")
 for z in range(68,119):
  for x in range(-407,-350):
   var k=((z-d.Z)*d.W+x-d.X)*3
   var w=smoothstep(-407.,-388.,x)*(1.-smoothstep(-365.,-351.,x))
   w*=smoothstep(68.,78.,z)*(1.-smoothstep(95.,118.,z))
   if w<=0.:continue
   # Compare inherited wall observations with the grade at survey time.
   # The Strusinska adjustment can already have lowered this vertex.
   var key=Vector2i(x,z)
   var before=d.data[k]+d.street_correction.get(key,0.)
   d.data[k]=lerpf(d.data[k],heights[(z-68)*57+x+407],w)
   d.street_correction[key]=before-d.data[k]

 # No. 20. The central drive falls 690 mm to the pavement. The two
 # garden beds retain higher ground behind the flanking masonry.
 garden20(d)
 corner22(d)

# The pavement is nearly level along F and rises to the south along K.
static func corner22(d):
 var along=Vector2(-17.93,5.43).normalized()
 var side=Vector2(1.97,13.15).normalized()
 for x in range(-443,-411):
  for z in range(52,84):
   var k=((z-d.Z)*d.W+x-d.X)*3
   var delta=Vector2(x+416.86,z-59.16)
   var s=along.dot(delta)
   var v=along.cross(delta)
   var rel=Vector2(x+434.79,z-64.59)
   var u=side.dot(rel)
   var w=side.cross(rel)
   var a=smoothstep(-1.3,1.,s)*(1.-smoothstep(18.,21.8,s))*(1.-smoothstep(1.2,4.7,absf(v)))
   var b=smoothstep(-3.,.35,u)*(1.-smoothstep(13.,17.,u))*(1.-smoothstep(1.35,5.,absf(w)))
   var bed=smoothstep(-6.,-3.74,s)*(1.-smoothstep(-.242,2.1,s))
   bed*=smoothstep(-6.34,-3.69,v)*(1.-smoothstep(1.43,4.,v))
   if maxf(a,maxf(b,bed))<=0.:continue
   var old=d.data[k]
   var h=lerpf(old,-12.568-.0096*clampf(s,0.,18.7),a)
   h=lerpf(h,-12.756+.014*clampf(u,0.,6.)+.006*clampf(u-6.,0.,7.),b)
   var key=Vector2i(x,z)
   # Spread the change across the retaining wall and planting bed.
   h=lerpf(h,clampf(-12.356-.152*v,-12.493,-11.916),bed)
   d.street_correction[key]=d.street_correction.get(key,0.)+old-h
   d.data[k]=h
   if s>-.7 and s<19.1 and v>-.7 and v<3.19:
    d.data[k+1]=minf(d.data[k+1],v-3.63)

static func garden20(d):
 var along=Vector2(-22.02,8.13).normalized()
 for x in range(-421,-382):
  for z in range(45,93):
   var k=((z-d.Z)*d.W+x-d.X)*3
   var delta=Vector2(x+391.81,z-61.11)
   var s=delta.dot(along)
   var v=along.cross(delta)
   if v>15.45 or v< -25. or s< -2.6 or s>27.:continue
   var level=d.data[k]
   var w=smoothstep(-2.6,1.22,s)*(1.-smoothstep(23.27,26.83,s))
   var lane=1.-smoothstep(1.43,3.54,absf(s-11.763))
   var apron=-11.715-.059*minf(8.,maxf(0.,v))-.083*maxf(0.,v-8.)
   var fall=-.0097*s-.539
   var lawn=-11.777-.061*smoothstep(-.24,2.1,v)-.092*smoothstep(3.,9.,v)
   lawn=lerpf(lawn,-11.766+fall,smoothstep(7.857,11.149,v))
   var target=lerpf(lawn,apron,lane)
   var front=w*smoothstep(-7.3,-1.7,v)*(1.-smoothstep(10.98,15.26,v))
   if v>7. and s>15. and s<29.1:
    d.data[k+1]=minf(d.data[k+1],v-14.69+maxf(0.,s-24.65)*1.48)
   level=lerpf(level,target,front)
   var rear=smoothstep(.86,4.332,s)*(1.-smoothstep(23.53,26.78,s))
   rear*=smoothstep(6.41,12.12,-v)*(1.-smoothstep(16.55,24.88,-v))
   var court=-11.796+.398*smoothstep(4.23,7.,s)*(1.-smoothstep(15.,18.,-v))
   court=lerpf(court,-11.427,smoothstep(16.,20.,s))
   var landing=smoothstep(1.76,3.825,s)*(1.-smoothstep(16.18,19.37,-v))
   court=lerpf(court,-11.528,landing*(1.-smoothstep(5.96,9.,s)))
   level=lerpf(level,court,rear)
   var side=smoothstep(21.54,23.644,s)*(1.-smoothstep(25.71,27.34,s))
   side*=smoothstep(-1.129,1.034,-v)*(1.-smoothstep(4.7,8.234,-v))
   level=lerpf(level,-12.226,side)
   if absf(level-d.data[k])>.0001:
    var key=Vector2i(x,z)
    var before=d.data[k]+d.street_correction.get(key,0.)
    d.data[k]=level
    d.street_correction[key]=before-level

# Passage below the west loggia. Keep a single continuous terrain mesh
# through both openings. In the covered part the grade is interpolated.
static func strusinska(d):
 var along=Vector2(34.43,-8.33).normalized()
 for x in range(-499,-443):
  for z in range(22,72):
   var delta=Vector2(x+485.19,z-61.86)
   var s=along.dot(delta)
   var t=-along.cross(delta)
   var k=((z-d.Z)*d.W+x-d.X)*3
   var old=d.data[k]
   var off=absf(s+1.709-.037*t+.0019*maxf(t-12.,0.))
   var level=old
   var apron=smoothstep(-6.,-1.,s)*(1.-smoothstep(35.,39.,s))*(1.-smoothstep(1.38,4.,absf(t)))
   level=lerpf(level,-13.106+.008*s,apron)
   var court=smoothstep(8.,11.,t)*(1.-smoothstep(13.5,17.,t))
   court*=smoothstep(-2.,1.,s)*(1.-smoothstep(25.,28.,s))
   level=lerpf(level,-12.883,court)
   var lane=(1.-smoothstep(1.85,4.27,off))*smoothstep(-6.,-2.,t)*(1.-smoothstep(34.,38.,t))
   var target=-13.094+.025*clampf(t,-3.,11.)-.018*clampf(t-11.,0.,6.)-.005*maxf(t-17.,0.)
   level=lerpf(level,target,lane)
   if off<3.7 and t> -6. and t<38.:
    var span=1.745+.35*(1.-smoothstep(-3.,.1,t))
    var dist=minf(span-off,37.-t)
    if t> -.5 and t<11.5:d.data[k+1]=dist
    else:d.data[k+1]=maxf(d.data[k+1],dist)
   if absf(level-old)<.0001:continue
   var key=Vector2i(x,z)
   d.street_correction[key]=d.street_correction.get(key,0.)+old-level
   d.data[k]=level

# ALS pavement H201.56 to 201.73 at the corner house.
static func front23(d):
 var along=Vector2(31.15,-6.47).normalized()
 for x in range(-521,-486):
  for z in range(58,74):
   var delta=Vector2(x+516.34,z-68.33)
   var s=along.dot(delta)
   var t=along.cross(delta)
   var mix=smoothstep(-3.,.4,s)*(1.-smoothstep(25.3,28.,s))*(1.-smoothstep(1.37,4.7,absf(t)))
   if mix<=0.:continue
   var k=((z-d.Z)*d.W+x-d.X)*3
   var old=d.data[k]
   var level=lerpf(old,-13.294+.00645*s,mix)
   var key=Vector2i(x,z)
   d.street_correction[key]=d.street_correction.get(key,0.)+old-level
   d.data[k]=level

static func corner24(d):
 for x in range(-467,-433):
  for z in range(60,97):
   var k=((z-d.Z)*d.W+x-d.X)*3
   var old=d.data[k]
   var level=old
   for entry in [[Vector2(-445.81,67.87),Vector2(-16.71,4.62),-12.77,-.009],
                 [Vector2(-441.2,88.59),Vector2(-2.94,-19.55),-12.626,-.0091]]:
    var u=entry[1].normalized()
    var off=Vector2(x,z)-entry[0]
    var t=u.dot(off)
    var weight=smoothstep(-3.,.1,t)*(1.-smoothstep(entry[1].length(),entry[1].length()+3.,t))
    weight*=1.-smoothstep(1.02,6.51,absf(u.cross(off)))
    level=lerpf(level,entry[2]+t*entry[3],weight)
   # Rear apron at the two documented treads in the recess.
   var yard=Vector2(x+450.43,z-83.62)
   var court=Vector2(x+456.84,z-85.12)
   level=lerpf(level,-12.506,1.-smoothstep(1.47,6.42,court.length()))
   level=lerpf(level,-12.526,1.-smoothstep(1.75,6.03,yard.length()))
   if absf(level-old)<.00001:continue
   var key=Vector2i(x,z)
   d.street_correction[key]=d.street_correction.get(key,0.)+old-level
   d.data[k]=level

static func passage32(d):
 var axis=Vector2(-.991575,.129537)
 for x in range(-571,-529):
  for z in range(75,115):
   var k=((z-d.Z)*d.W+x-d.X)*3
   var old=d.data[k]
   var offset=Vector2(x+545.54,z-88.36)
   var s=axis.dot(offset)
   var t=-axis.cross(offset)
   var entrance=.049-.101*smoothstep(-1.,13.,s)
   var rear=.113+.19*smoothstep(-1.38,1.92,s)
   var h=lerpf(entrance,rear,smoothstep(.03,10.91,t))
   h+=.173*smoothstep(.3,3.1,t)*(1.-smoothstep(4.8,9.96,t))*(1.-smoothstep(-2.,.48,s))
   var blend=smoothstep(-14.,-4.98,s)*(1.-smoothstep(13.13,23.14,s))
   blend*=smoothstep(-10.52,-4.32,t)*(1.-smoothstep(13.22,23.,t))
   var level=lerpf(old,-13.396+h,blend)
   if absf(level-old)<.00001:continue
   var key=Vector2i(x,z)
   d.street_correction[key]=d.street_correction.get(key,0.)+old-level
   d.data[k]=level

static func corner30(d):
 passage32(d)
 var along=Vector2(-16.12,2.92).normalized()
 var side=Vector2(3.05,22.40).normalized()
 for x in range(-533,-496):
  for z in range(71,118):
   var k=((z-d.Z)*d.W+x-d.X)*3
   var old=d.data[k]
   var offset=Vector2(x+500.71,z-81.53)
   var s=along.dot(offset)
   var t=-along.cross(offset)
   var west=Vector2(x+516.83,z-84.45)
   var u=side.dot(west)
   var v=side.cross(west)
   if s>-.16 and s<17.45 and t> -6.42 and t<1.53:
    d.data[k+1]=minf(d.data[k+1],-t-5.708)
   if u>-.24 and u<22.5 and v> -1.3 and v<6.45:
    d.data[k+1]=minf(d.data[k+1],v-3.714)
   var sidewalk=.077+.18*smoothstep(3.,21.,u)-.048*(1.-smoothstep(.41,5.08,absf(u-15.1)))
   var apron=.109+.014*(1.-smoothstep(8.,15.,s))
   var level=lerpf(apron,sidewalk,smoothstep(12.37,16.23,s))
   var blend=smoothstep(-2.27,1.94,s)*(1.-smoothstep(3.26,12.83,v))
   blend*=smoothstep(-10.22,-3.22,t)*(1.-smoothstep(21.54,31.,u))
   blend*=maxf(1.-smoothstep(1.45,11.05,t),smoothstep(-11.,-2.,v))
   level=lerpf(old,-13.476+level,blend)
   if absf(level-old)<.00001:continue
   var key=Vector2i(x,z)
   d.street_correction[key]=d.street_correction.get(key,0.)+old-level
   d.data[k]=level

static func courtyard28(d):
 var along=Vector2(-18.36,3.97).normalized()
 for x in range(-514,-471):
  for z in range(70,108):
   var k=((z-d.Z)*d.W+x-d.X)*3
   var old=d.data[k]
   var offset=Vector2(x+482.18,z-79.22)
   var s=along.dot(offset)
   var t=-along.cross(offset)
   # The old raster contains an extra asphalt spur through the ramp.
   if s> -1.7 and s<29.4 and t> -5.42 and t<1.53:
    d.data[k+1]=minf(d.data[k+1],-t-5.599)
   if x>=-482 and x<=-473 and z>=74 and z<=98:
    var line=-477.79+.08885*(z-76.09)
    var left=line-1.35
    var right=line+clampf(2.698+.033*(z-79.),2.66,3.10)
    var weight=smoothstep(73.,77.,z)*(1.-smoothstep(94.,99.,z))
    d.data[k+1]=lerpf(d.data[k+1],minf(x-left,right-x),weight)
   if x< -508 or x>=-475:continue
   var apron=.296-.011*clampf(s,0.,20.)
   apron+=.035*(1.-smoothstep(.2,1.3,absf(t)))
   var court=.644+.331*smoothstep(1.,16.,s)
   var target=lerpf(apron,court,smoothstep(.35,12.36,t))
   var fade=smoothstep(-5.28,-.38,s)*(1.-smoothstep(19.89,25.01,s))
   fade*=smoothstep(-8.,-3.,t)*(1.-smoothstep(16.06,22.37,t))
   var level=lerpf(old,-13.356+target,fade)
   var drive=smoothstep(-503.,-493.,x)*(1.-smoothstep(-485.,-478.,x))
   drive*=smoothstep(91.,94.,z)*(1.-smoothstep(102.,107.,z))
   var lane=-12.982+.018*absf(x+490.)+.096*maxf(0.,100.64-z)
   # Low garage sill on the south side of the retaining fence.
   var sill=1.-smoothstep(1.37,5.87,absf(x+492.7))
   lane-=sill*.052*clampf(100.64-z,0.,1.64)
   level=lerpf(level,minf(level,lane),drive)
   if absf(level-old)<.00001:continue
   var key=Vector2i(x,z)
   d.street_correction[key]=d.street_correction.get(key,0.)+old-level
   d.data[k]=level

static func wilsona1(d):
 for x in range(-937,-919):
  for z in range(40,60):
   var k=((z-d.Z)*d.W+x-d.X)*3
   var s=.9867*(x+932.01)-.1625*(z-51.68)
   var t=-.1625*(x+932.01)-.9867*(z-51.68)
   var blend=smoothstep(-2.87,.417,s)*(1.-smoothstep(5.1,8.7,s))
   blend*=smoothstep(-6.34,-1.75,t)*(1.-smoothstep(.043,4.217,t))
   blend*=1.-(1.-smoothstep(-1.543,.449,s))*smoothstep(-.472,1.843,t)
   # Low enclosed garden between the plinth and the street wall.
   var garden=smoothstep(-3.7,-2.226,s)*(1.-smoothstep(-1.436,1.34,s))
   garden*=smoothstep(-.539,2.074,t)*(1.-smoothstep(6.7,8.5,t))
   if blend<=0. and garden<=0.:continue
   var old=d.data[k]
   var h=-.018+.046*smoothstep(1.,4.7,s)-.174*(1.-smoothstep(-2.65,.36,s))
   var level=lerpf(old,-13.996+h,blend)
   level=lerpf(level,-14.691-.006*t,garden)
   var key=Vector2i(x,z)
   d.street_correction[key]=d.street_correction.get(key,0.)+old-level
   d.data[k]=level

static func court47(d):
 for x in range(-936,-909):
  for z in range(46,76):
   var k=((z-d.Z)*d.W+x-d.X)*3
   var s=.968401*(x+928.54)+.249398*(z-67.29)
   var t=.249398*(x+928.54)-.968401*(z-67.29)
   var blend=smoothstep(-7.3,-4.71,s)*(1.-smoothstep(15.,18.,s+.303*t))
   blend*=smoothstep(-6.34,-2.14,t)*(1.-smoothstep(14.55,20.71,t))
   blend*=smoothstep(-936.,-933.12,x)*smoothstep(46.,50.,z)*(1.-smoothstep(73.,76.,z))
   if blend<=0.:continue
   var old=d.data[k]
   var h=.13-.027*smoothstep(5.,9.,s)+.016*smoothstep(10.,15.,s)
   h=lerpf(h,.064,smoothstep(.86,10.8,t))
   h=lerpf(h,.076,1.-smoothstep(-4.66,-1.781,t))
   var yard=.05-.061*clampf(-s,0.,4.61)
   h=lerpf(h,yard,smoothstep(-2.,2.83,t)*(1.-smoothstep(-.17,1.53,s)))
   h-=.127*smoothstep(0.,4.17,-s)*(1.-smoothstep(-2.,2.83,t))
   blend*=1.-smoothstep(4.23,6.34,-s)
   var level=lerpf(old,-14.076+h,blend)
   var key=Vector2i(x,z)
   d.street_correction[key]=d.street_correction.get(key,0.)+old-level
   d.data[k]=level

static func court45(d):
 for x in range(maxi(d.X,-925),mini(d.X+d.W,-879)):
  for z in range(49,78):
   var k=((z-d.Z)*d.W+x-d.X)*3
   var s=x+913.28
   var t=71.22-z
   var blend=smoothstep(-10.,-1.,s)*(1.-smoothstep(21.,32.,s))
   blend*=smoothstep(-6.6,-2.61,t)*(1.-smoothstep(18.14,22.214,t))
   if blend<=0.:continue
   var old=d.data[k]
   var h=.079-.014*smoothstep(8.,14.,s)
   h*=smoothstep(-4.91,-2.25,t)
   h+=.026*smoothstep(-1.61,.14,t)
   h=lerpf(h,-.05+.047*smoothstep(7.,15.,s),smoothstep(.41,10.,t))
   h=lerpf(h,-.117,smoothstep(13.71,21.,t))
   var level=lerpf(old,-13.996+h,blend)
   var key=Vector2i(x,z)
   d.street_correction[key]=d.street_correction.get(key,0.)+old-level
   d.data[k]=level

static func court43(d):
 for x in range(maxi(d.X,-926),mini(d.X+d.W,-859)):
  for z in range(-38,57):
   var k=((z-d.Z)*d.W+x-d.X)*3
   var s=-.073336*(x+893.17)-.997307*(z-43.60)
   var t=-.997307*(x+893.17)+.073336*(z-43.60)
   var blend=smoothstep(-13.,-4.81,s)*(1.-smoothstep(68.,78.,s))
   blend*=smoothstep(-30.,-18.,t)*(1.-smoothstep(17.92,26.,t))
   if blend<=0.:continue
   var old=d.data[k]
   var start=1.-smoothstep(6.7,19.5,s)
   var edge=.016+.054*start
   var road=.022+.017*start-.085*smoothstep(19.5,32.7,s)+.026*smoothstep(32.7,58.6,s)
   var h=lerpf(edge,road,smoothstep(2.56,6.,-t))
   h-=.021*smoothstep(6.,8.42,-t)+(.027+.11*smoothstep(15.,31.,s))*smoothstep(8.43,10.22,-t)
   h=lerpf(h,.129-.156*smoothstep(0.,18.,s)-.12*smoothstep(19.,55.,s),smoothstep(.2,12.91,t))
   h=lerpf(h,.132-.0026*t,smoothstep(-.4,5.32,-s))
   h-=.207*smoothstep(60.61,67.1,s)*(1.-smoothstep(.1,12.8,t))
   var level=lerpf(old,-14.246+h,blend)
   var key=Vector2i(x,z)
   d.street_correction[key]=d.street_correction.get(key,0.)+old-level
   d.data[k]=level

static func garden41(d):
 # The garden straddles the shared x=-880 column. Apply once per grid.
 for x in range(maxi(d.X,-895),mini(d.X+d.W,-863)):
  for z in range(41,82):
   var k=((z-d.Z)*d.W+x-d.X)*3
   var s=.999942*(x+880.87)+.010814*(z-71.58)
   var t=.010814*(x+880.87)-.999942*(z-71.58)
   var mask=smoothstep(-13.11,-7.,s)*(1.-smoothstep(13.45,16.25,s))
   mask*=smoothstep(-9.8,-5.7,t)*(1.-smoothstep(23.53,29.52,t))
   if mask<=0.:continue
   var old=d.data[k]
   var garden=.058+.074*smoothstep(3.,7.,s)*smoothstep(2.,11.,t)
   garden-=.168*smoothstep(12.,20.,t)
   var west=.054-.0085*maxf(0.,t)
   var h=lerpf(west,garden,smoothstep(-2.,1.4,s))-.091*smoothstep(4.21,6.41,-t)
   if t< -2. and t> -9.:
    var curb=smoothstep(2.,4.,-t)*(1.-smoothstep(7.,9.,-t))
    d.data[k+1]=lerpf(d.data[k+1],-t-5.805,curb*mask)
   h+=.139*smoothstep(-2.69,-.557,s)*(1.-smoothstep(-.394,.942,s))*smoothstep(13.71,16.462,t)*(1.-smoothstep(16.45,20.,t))
   var level=lerpf(old,-13.936+h,mask)
   var key=Vector2i(x,z)
   d.street_correction[key]=d.street_correction.get(key,0.)+old-level
   d.data[k]=level

static func pulaskiego30(d):
 for x in range(-874,-821):
  for z in range(32,81):
   var k=((z-d.Z)*d.W+x-d.X)*3
   var s=.997609*(x+866.54)-.069116*(z-69.23)
   var t=-.069116*(x+866.54)-.997609*(z-69.23)
   var mask=smoothstep(-5.84,-.9,s)*(1.-smoothstep(41.38,44.18,s))
   mask*=smoothstep(-10.4,-5.,t)*(1.-smoothstep(26.41,32.16,t))
   if mask<=0.:continue
   var old=d.data[k]
   var garden=.177-.0017*s-.042*smoothstep(1.,5.,-t)
   var court=.101-.0011*s-(.039+.059*smoothstep(16.,39.,s))*smoothstep(14.46,17.92,t)
   var bed=Vector2(x+841.07,z-44.55).length()
   court=lerpf(court,.032+.176*(1.-smoothstep(.76,1.93,bed)),1.-smoothstep(3.41,6.17,bed))
   var h=lerpf(garden,court,smoothstep(0.,13.,t))
   var level=lerpf(old,-14.046+h,mask)
   var key=Vector2i(x,z)
   d.street_correction[key]=d.street_correction.get(key,0.)+old-level
   d.data[k]=level

static func pulaskiego31(d):
 # The street lies more than a metre below the old interpolated courtyard.
 # Keep the threshold and existing service court of 35 on their own profile.
 for x in range(-835,-797):
  for z in range(28,87):
   var k=((z-d.Z)*d.W+x-d.X)*3
   var old=d.data[k]
   var offset=Vector2(x+812.24,z-71.79)
   var u=Vector2(-.072561,-.997364).dot(offset)
   var v=Vector2(-.997364,.072561).dot(offset)
   var s=.999938*(x+808.85)-.011129*(z-72.83)
   var t=-.011129*(x+808.85)-.999938*(z-72.83)
   var front=.176+.037*smoothstep(-.4,4.,s)
   front-=.096*smoothstep(.78,4.42,-t)
   front-=.06*smoothstep(1.34,2.52,-t)*(1.-smoothstep(-2.,.91,s))
   var west=.104-.0101*clampf(u,0.,10.1)-.0061*clampf(u-10.1,0.,12.)
   west-=.039*smoothstep(.3,2.52,v)+.082*smoothstep(2.26,3.54,v)
   var crown=.052-.014*clampf(u,0.,10.)-.0049*clampf(u-10.,0.,25.)
   var road=lerpf(west,crown,smoothstep(3.47,6.32,v))
   road-=.082*smoothstep(6.32,9.94,v)-.143*smoothstep(10.,14.52,v)
   var level=lerpf(road,front,smoothstep(-2.87,.715,s))
   var court=-.07-.012*clampf(t-13.,0.,12.)
   level=lerpf(level,court,smoothstep(-2.81,5.86,s)*smoothstep(2.,13.14,t))
   var blend=smoothstep(-23.51,-17.84,s)*(1.-smoothstep(7.46,10.81,s))
   blend*=smoothstep(-11.,-2.95,t)*(1.-smoothstep(23.54,32.12,t-10.*smoothstep(0.,3.45,v)))
   if blend<=0.:continue
   if u> -4. and u<40. and v> -2. and v<19.:
    var curb=2.61-.006*clampf(u-7.,0.,28.)-.105*pow(maxf(2.19-u,0.),2.)
    var opposite=23.01-sqrt(maxf(0.,160.0225-pow(maxf(0.,8.53-u),2.)))-.015*maxf(0.,u-8.53)
    var mask=smoothstep(-4.,-.55,u)*(1.-smoothstep(35.,40.,u))
    mask*=smoothstep(-2.,.28,v)*(1.-smoothstep(15.,19.,v))
    d.data[k+1]=lerpf(d.data[k+1],minf(v-curb,opposite-v),mask)
   if t< -1.8 and t> -9. and s> -3.1 and s<12.31:
    var border=4.15+.351*minf(3.,s)+.038*clampf(s-3.,0.,7.)
    var strength=smoothstep(-3.1,-.38,s)*(1.-smoothstep(10.49,12.31,s))
    strength*=smoothstep(1.8,3.54,-t)*(1.-smoothstep(6.7,9.,-t))
    d.data[k+1]=lerpf(d.data[k+1],-t-border,strength)
   level=lerpf(old,-14.046+level,blend)
   var key=Vector2i(x,z)
   d.street_correction[key]=d.street_correction.get(key,0.)+old-level
   d.data[k]=level

static func approach35(d):
 var axis=Vector2(.999968,-.007943)
 for x in range(-815,-780):
  for z in range(39,81):
   var k=((z-d.Z)*d.W+x-d.X)*3
   var old=d.data[k]
   var offset=Vector2(x+797.17,z-72.7)
   var s=axis.dot(offset)
   var t=-axis.cross(offset)
   var guard=smoothstep(-16.,-3.,s)*(1.-smoothstep(8.31,10.86,s))
   guard*=smoothstep(-6.31,-2.36,t)*(1.-smoothstep(25.,32.,t))
   var h=.012+.038*smoothstep(5.,12.3,s)
   h-=lerpf(.342,.249,smoothstep(1.,6.,s))*smoothstep(-.21,11.,t)
   # ALS class 2 ground behind the annex. Higher echoes are vegetation or roof.
   var dip=.573-.112*clampf(t-20.,0.,4.)
   h-=dip*smoothstep(16.33,19.83,t)*(1.-smoothstep(1.,3.02,absf(s-1.)))
   var level=lerpf(old,-13.846+h,guard)
   if absf(level-old)<.00001:continue
   var key=Vector2i(x,z)
   d.street_correction[key]=d.street_correction.get(key,0.)+old-level
   d.data[k]=level

static func sikorskiego_yard(d):
 for x in range(-642,-609):
  for z in range(110,140):
   var k=((z-d.Z)*d.W+x-d.X)*3
   var old=d.data[k]
   var offset=Vector2(x+624.,z-94.21)
   var s=Vector2(-.999706,-.024252).dot(offset)
   var t=Vector2(-.024252,.999706).dot(offset)
   var h=.264+.014*clampf(t-20.,0.,8.)+.022*maxf(0.,t-28.)
   h+=.045*exp(-pow((t-24.)/2.2,2.))
   var yard=.318+.02*clampf(t-25.,0.,17.)
   var level=-13.606+lerpf(h,yard,smoothstep(-3.,4.,s))
   var curb=-8.12-.099*(t-22.)-.117*maxf(t-30.,0.)
   var blend=smoothstep(curb-3.1,curb-.68,s)*(1.-smoothstep(11.,16.8,s))
   blend*=smoothstep(17.,20.5,t)*(1.-smoothstep(39.,44.,t))
   if blend<=0.:continue
   var fall=.072+.042*smoothstep(31.,36.,t)
   level-=fall*clampf((-s-5.)/(-curb-5.),0.,1.)
   level-=.129*smoothstep(-.16,1.66,curb-s)
   if t>21. and s< -3.4:
    var factor=smoothstep(21.,24.,t)*(1.-smoothstep(41.,44.,t))
    d.data[k+1]=lerpf(d.data[k+1],curb-s,factor)
    if d.data[k+2]>=0.:d.data[k+2]=1.
   level=lerpf(old,level,blend)
   var key=Vector2i(x,z)
   d.street_correction[key]=d.street_correction.get(key,0.)+old-level
   d.data[k]=level

static func approach36(d):
 # H201.24 by the shops. Rise to H201.55 at the end of the rear wing.
 for x in range(-656,-616):
  for z in range(76,123):
   var k=((z-d.Z)*d.W+x-d.X)*3
   var old=d.data[k]
   var offset=Vector2(x+624.,z-94.21)
   var s=Vector2(-.999706,-.024252).dot(offset)
   var t=Vector2(-.024252,.999706).dot(offset)
   var front=-.021-.064*exp(-pow((s-7.)/3.5,2.))+.019*smoothstep(9.,13.,s)
   front+=.053*smoothstep(-1.6,.6,t)
   var rear=.31-.121*smoothstep(9.,16.,s)*(1.-smoothstep(17.,22.,t))
   rear-=.097*exp(-pow((t-17.)/2.2,2.)-pow((s-14.)/2.8,2.))
   var level=-13.606+lerpf(front,rear,smoothstep(.71,13.43,t))
   var west=-.104+.019*clampf(t,0.,4.)+.008*clampf(t-4.,0.,6.)+.018*clampf(t-10.,0.,6.)+.025*clampf(t-16.,0.,6.)
   level=lerpf(level,-13.606+west,smoothstep(17.,23.61,s))
   level-=.102*exp(-pow((s+4.49)/1.94,2.)-pow((t-3.68)/2.54,2.))
   var blend=smoothstep(-7.3,-3.66,s)*(1.-smoothstep(24.,31.,s))
   blend*=smoothstep(-6.,-2.67,t)*(1.-smoothstep(22.7,27.,t))
   if s> -7.3 and s<31. and t<22.:
    var curb=maxf(-4.48+.026*maxf(0.,s-4.),-3.05-.418*s)
    curb=maxf(curb,-3.87+.84*(s-22.))
    var west_edge=s-25.83-.088*(t-2.)
    var margin=maxf(curb-t,west_edge)
    if s>22.:
     margin=maxf(west_edge,minf(margin,.92*(s-25.83)-.363*(t-2.)))
    elif s<0.:
     var bend=maxf(-3.04-.553*s,-4.31-1.11*s)
     margin=maxf((bend-t)*.741,(-4.06-.472*t-s)*.908)
     if t>5.:margin=-6.55-.105*(t-7.)-s
    var mask=smoothstep(-7.3,-4.2,s)*(1.-smoothstep(28.,31.,s))
    mask*=1.-smoothstep(20.,22.,t)
    # Keep one continuous carriageway to the opposite kerb at the museum.
    if t< -4.5:
     var north=-14.84+.058*maxf(0.,s-15.)
     margin=minf(margin,t-north)
     mask*=smoothstep(-17.,-14.9,t)*smoothstep(-5.6,-.61,s)
    d.data[k+1]=lerpf(d.data[k+1],margin,mask)
    if d.data[k+2]>=0. and mask>.4:d.data[k+2]=1.
   if blend<=0.:continue
   level=lerpf(old,level,blend)
   var key=Vector2i(x,z)
   d.street_correction[key]=d.street_correction.get(key,0.)+old-level
   d.data[k]=level

static func approach34(d):
 var axis=Vector2(-.989746,.142839)
 for x in range(-632,-549):
  for z in range(72,mini(174,d.Z+d.H)):
   var k=((z-d.Z)*d.W+x-d.X)*3
   var old=d.data[k]
   var offset=Vector2(x+558.4,z-90.04)
   var s=axis.dot(offset)
   var t=-axis.cross(offset)
   var h=.013-.068*smoothstep(10.,15.,s)*(1.-smoothstep(16.,28.,s))
   h+=.084*smoothstep(31.,36.1,s)*(1.-smoothstep(1.7,6.32,absf(t-14.43)))
   h+=.063*smoothstep(29.,41.,t)
   var blend=smoothstep(.15*maxf(t,0.)+.4,6.1+.15*maxf(t,0.),s)*(1.-smoothstep(40.,48.,s))
   blend*=smoothstep(-6.47,-2.36,t)*(1.-smoothstep(41.,49.,t))
   var level=lerpf(old,-13.446+h,blend)
   if s>29. and t> -13.6:
    # Sikorskiego. Narrow on the inside of the turn, crown to the west of OSM.
    var inside=49.47-.055*t-.023*maxf(t-18.,0.)-maxf(0.,3.8-t)*.21
    inside+=.147*maxf(0.,t-50.)
    var outside=60.06+.066*minf(25.,t)-.043*maxf(0.,t-31.)
    var curve=clampf(2.-t,0.,12.)
    outside+=.05*curve*curve
    inside-=.052*curve*curve
    var edge=minf(s-inside,outside-s)
    var axis_h=-.158+.006*clampf(t,0.,15.)+.0102*clampf(t-15.,0.,25.)+.0065*clampf(t-40.,0.,16.)
    var crown=1.-smoothstep(.1,6.6,absf(s-55.55))
    var ground=axis_h-.084+.132*crown
    ground+=.104*(1.-smoothstep(-1.26,.34,edge))*smoothstep(1.43,3.8,absf(t+.84))
    ground+=.062*smoothstep(56.,61.,s)
    var influence=smoothstep(38.1,47.78,s)*(1.-smoothstep(63.,71.,s))*smoothstep(-13.6,-5.,t)
    ground-=.064*(1.-smoothstep(-6.,1.,t))
    ground+=.021*(1.-smoothstep(0.,2.1,absf(t-14.45)))
    level=lerpf(level,-13.446+ground,influence)
    if (s>40. or (s>29. and t>40.83)) and s<68.:
     var throat=edge
     if t>40.83 and t<48.62 and s<47.:
      throat=maxf(edge,minf(2.4-absf(t-45.1),s-30.))
     if t> -6. and t<52. and (s>40. or absf(t-45.1)<3.):d.data[k+1]=throat
     else:d.data[k+1]=maxf(d.data[k+1],minf(throat,13.58+t))
     if throat> -1. and t> -6. and d.data[k+2]>=0.:d.data[k+2]=1.
   if absf(level-old)<.00001:continue
   var key=Vector2i(x,z)
   d.street_correction[key]=d.street_correction.get(key,0.)+old-level
   d.data[k]=level

static func approach33(d):
 var axis=Vector2(.998907,-.046733)
 for x in range(-809,-766):
  for z in range(26,86):
   var k=((z-d.Z)*d.W+x-d.X)*3
   var old=d.data[k]
   var offset=Vector2(x+786.33,z-53.38)
   var s=axis.dot(offset)
   var t=-axis.cross(offset)
   var h=.04+.223*(1.-smoothstep(-19.9,-9.6,t))-.059*(1.-smoothstep(-8.,-3.,t))
   h+=.054*(1.-smoothstep(-20.,-13.,t))
   h-=.148*smoothstep(5.18,8.63,s)*smoothstep(-6.,1.,t)
   h+=.671*smoothstep(2.,12.,t)*(1.-smoothstep(3.04,12.41,s))
   h+=.17*smoothstep(9.,14.,s)
   var blend=smoothstep(-21.,-4.,s)*(1.-smoothstep(8.95,14.18,s))
   blend*=smoothstep(-32.,-21.,t)*(1.-smoothstep(14.,25.,t))
   var level=lerpf(old,-14.046+h,blend)
   if absf(level-old)<.00001:continue
   var key=Vector2i(x,z)
   d.street_correction[key]=d.street_correction.get(key,0.)+old-level
   d.data[k]=level

static func approach31b(d):
 var axis=Vector2(.999375,-.035358)
 for x in range(-793,-758):
  for z in range(34,86):
   var k=((z-d.Z)*d.W+x-d.X)*3
   var old=d.data[k]
   var offset=Vector2(x+767.865,z-71.846)
   var s=axis.dot(offset)
   var t=-axis.cross(offset)
   var court=.076-.057*smoothstep(8.,18.,t)
   var drive=-.018-.067*smoothstep(9.,19.,t)
   var h=lerpf(court,drive,smoothstep(-.4,5.63,s))
   h=lerpf(-.038,h,smoothstep(-2.,.6,t))
   var blend=smoothstep(-24.,-5.,s)*(1.-smoothstep(6.41,9.,s))
   blend*=smoothstep(-12.,-2.,t)*(1.-smoothstep(23.,35.,t))
   var level=lerpf(old,-13.746+h,blend)
   if absf(level-old)<.00001:continue
   var key=Vector2i(x,z)
   d.street_correction[key]=d.street_correction.get(key,0.)+old-level
   d.data[k]=level

static func approach31(d):
 var axis=Vector2(.999914,-.01313)
 for x in range(-778,-732):
  for z in range(32,86):
   var k=((z-d.Z)*d.W+x-d.X)*3
   var old=d.data[k]
   var offset=Vector2(x+758.33,z-72.9)
   var s=axis.dot(offset)
   var t=-axis.cross(offset)
   var drive=smoothstep(14.34,17.42,s)
   var yard=.055-.087*smoothstep(10.,15.,t)+.076*smoothstep(16.,21.,t)
   yard+=.047*smoothstep(9.,14.,t)-.177*smoothstep(22.,27.,t)
   yard+=.054*smoothstep(3.,7.,t)*(1.-smoothstep(11.,14.,t))
   var h=lerpf(yard,-.109+.09*smoothstep(11.,19.,t),drive)
   h+=.155*(1.-smoothstep(-2.,4.,t))
   var blend=smoothstep(-19.,-2.,s)*(1.-smoothstep(19.5,26.,s))
   blend*=smoothstep(-12.,-2.,t)*(1.-smoothstep(29.,40.,t))
   var level=lerpf(old,-13.896+h,blend)
   if absf(level-old)<.00001:continue
   var key=Vector2i(x,z)
   d.street_correction[key]=d.street_correction.get(key,0.)+old-level
   d.data[k]=level

static func approach29(d):
 var axis=Vector2(20.38,-.98).normalized()
 for x in range(-748,-699):
  for z in range(31,83):
   var k=((z-d.Z)*d.W+x-d.X)*3
   var old=d.data[k]
   var offset=Vector2(x+724.99,z-71.15)
   var s=axis.dot(offset)
   var v=axis.cross(offset)
   var yard=-.131-.139*smoothstep(-1.,13.,s)
   var apron=.109*smoothstep(.86,3.8,v)+.021*smoothstep(3.8,7.23,v)
   var h=lerpf(yard,apron,smoothstep(-14.53,-1.3,v))
   var blend=smoothstep(-20.,-3.,s)*(1.-smoothstep(19.77,22.43,s))
   blend*=smoothstep(-36.,-24.,v)*(1.-smoothstep(76.,82.,z))
   var level=lerpf(old,-13.896+h,blend)
   if absf(level-old)<.00001:continue
   var key=Vector2i(x,z)
   d.street_correction[key]=d.street_correction.get(key,0.)+old-level
   d.data[k]=level

static func approach27(d):
 var axis=Vector2(32.67,-2.42).normalized()
 for x in range(-723,-634):
  for z in range(31,83):
   var k=((z-d.Z)*d.W+x-d.X)*3
   var old=d.data[k]
   var offset=Vector2(x+695.09,z-64.38)
   var s=axis.dot(offset)
   var v=axis.cross(offset)
   var apron=.147+.047*(1.-smoothstep(4.,8.,s))
   var yard=.019+.08*smoothstep(1.,11.,s)-.177*smoothstep(14.,25.,s)
   var rise=smoothstep(1.94,4.64,v)*(.23+.291*smoothstep(3.,21.,s))
   rise*=smoothstep(1.,8.,s)*(1.-smoothstep(26.,29.,s))
   var path=.176+.061*clampf(v-1.42,0.,8.12)
   var east=.036+.096*smoothstep(-1.,3.,v)+.094*smoothstep(1.8,5.6,s-32.76)
   var h=lerpf(yard,apron+rise,smoothstep(-11.,-2.,v))
   h=lerpf(h,path,(1.-smoothstep(1.12,4.,absf(s-2.45)))*smoothstep(.59,1.66,v))
   h=lerpf(h,east,smoothstep(30.,34.,s))
   h+=.379*smoothstep(6.11,12.486,v)*smoothstep(25.8,29.,s)
   h=lerpf(h,.042+.632*smoothstep(-4.3,9.2,v),1.-smoothstep(2.14,6.51,absf(s+4.48)))
   h=lerpf(h,.105+.392*smoothstep(.04,13.,v),smoothstep(34.4,38.2,s))
   h=lerpf(h,.684+.021*(v-8.),smoothstep(3.21,8.52,v)*(1.-smoothstep(2.1,4.8,absf(s+1.85))))
   # Tie both approaches to the unchanged public road before fading.
   h=lerpf(h,.636,smoothstep(72.,78.,z))
   var weight=smoothstep(-24.,-4.1,s)*(1.-smoothstep(38.1,58.,s))
   weight*=smoothstep(-29.,-14.,v)*(1.-smoothstep(12.,23.,v))
   weight*=1.-smoothstep(76.,82.,z)
   var level=lerpf(old,-14.346+h,weight)
   if absf(level-old)<.00001:continue
   var key=Vector2i(x,z)
   d.street_correction[key]=d.street_correction.get(key,0.)+old-level
   d.data[k]=level

static func passage26(d):
 var axis=Vector2(-11.39,3.15).normalized()
 for x in range(-482,-449):
  for z in range(66,111):
   var k=((z-d.Z)*d.W+x-d.X)*3
   var old=d.data[k]
   var offset=Vector2(x+462.52,z-72.49)
   var s=axis.dot(offset)
   var t=-axis.cross(offset)
   var w=smoothstep(-1.3,.77,s)*(1.-smoothstep(16.6,20.5,s))
   w*=smoothstep(-6.,-1.6,t)*(1.-smoothstep(23.,31.,t))
   var level=-12.94-.0096*clampf(s,0.,16.)
   level+=.02*smoothstep(-.8,.7,t)-.035*smoothstep(.55,3.,-t)
   var drive=-13.121+.018*clampf(z-76.75,-4.,30.)
   level=lerpf(level,drive,smoothstep(12.4,15.92,s))
   var court=-12.836+.083*smoothstep(88.,92.5,z)+.182*smoothstep(95.,104.,z)
   court+=.027*smoothstep(1.,7.,s)
   var back=smoothstep(81.,87.,z)*(1.-smoothstep(14.,18.,s))
   level=lerpf(level,court,back)
   w=maxf(w,smoothstep(-1.,2.,s)*(1.-smoothstep(16.,21.,s))*smoothstep(81.,87.,z)*(1.-smoothstep(103.,110.,z)))
   # Blend the east apron with the higher landing at no. 24.
   var east=smoothstep(-464.,-458.8,x)*smoothstep(80.,85.,z)
   var garden=1.-smoothstep(.85,5.75,Vector2(x+465.493,z-97.845).length())
   level=lerpf(level,-12.486,garden)
   level=lerpf(level,-12.506,east)
   w=maxf(w,east*(1.-smoothstep(-455.5,-449.,x))*(1.-smoothstep(93.,100.,z)))
   # Preserve the measured stair landing and the unchanged grid around it.
   w*=smoothstep(2.61,5.,Vector2(x+450.43,z-83.62).length())
   level=lerpf(old,level,w)
   if absf(level-old)<.00001:continue
   var key=Vector2i(x,z)
   d.street_correction[key]=d.street_correction.get(key,0.)+old-level
   d.data[k]=level

static func bank25(d):
 var along=Vector2(26.4,-4.62).normalized()
 for x in range(-577,-533):
  for z in range(41,76):
   var k=((z-d.Z)*d.W+x-d.X)*3
   var old=d.data[k]
   var delta=Vector2(x+566.63,z-67.89)
   var s=along.dot(delta)
   var t=-along.cross(delta)
   var weight=smoothstep(-7.,-2.,s)*(1.-smoothstep(27.,33.,s))
   weight*=smoothstep(-7.,-1.9,t)*(1.-smoothstep(18.,24.,t))
   var u=18.84-t
   var ramp=.21-.32*smoothstep(3.9,9.6,u)+.10*smoothstep(11.,18.7,u)
   var apron=.057+.104*smoothstep(.15,10.1,s)-.028*smoothstep(15.,26.,s)
   var target=lerpf(ramp,apron,smoothstep(-.8,2.9,s))
   # Measured grade at the recovered northeast corner.
   target=lerpf(target,.028,smoothstep(16.,23.,s)*smoothstep(10.,17.,t))
   weight=maxf(weight,(1.-smoothstep(1.33,5.6,Vector2(s-26.8,t-18.84).length())))
   var level=lerpf(old,-13.346+target,weight)
   if absf(level-old)<.00001:continue
   var key=Vector2i(x,z)
   d.street_correction[key]=d.street_correction.get(key,0.)+old-level
   d.data[k]=level

static func connect_grid(d,west_needed=true):
 var delta=grid("join")
 for j in range(0,delta.size(),4):
  var k=int(delta[j])
  d.data[k]=delta[j+1]
  d.data[k+1]=delta[j+2]
  d.data[k+2]=delta[j+3]
 krasinskiego(d)
 convent(d)
 strusinska(d)
 front23(d)
 bank25(d)
 approach27(d)
 approach29(d)
 approach31(d)
 approach31b(d)
 approach33(d)
 approach34(d)
 approach36(d)
 sikorskiego_yard(d)
 approach35(d)
 pulaskiego31(d)
 pulaskiego30(d)
 garden41(d)
 court43(d)
 if not west_needed:return
 # The adjacent district owns only its terrain. Reuse the same triangulator,
 # material and physics as the centre without changing existing sample indices.
 var west=d.get_script().new()
 west.name="MoscickiegoWest"
 d.add_child(west)
 west.set_process(false)
 west.X=-1936
 west.Z=-402
 west.W=1057
 west.H=577
 west.mat=d.mat
 west.data=grid("west")
 garden41(west)
 court43(west)
 court45(west)
 court47(west)
 wilsona1(west)
 d.west=west

static func build(d,loader):
 var west=d.west
 for j in range(0,west.H-1,48):
  for i in range(0,west.W-1,48):
   if loader and loader.budget_spent():await loader.stage(51,"Mościckiego i Hodowlana")
   west.terrain(i,j)
 # Keep the older west boundary outside the shared 576 m seam.
 for e in [[-880,-450,.4,48],[-880,174,.4,516],[-1936,-402,.4,576],
           [-1936,-402,1056,.4],[-1936,173.6,1056,.4]]:
  d.barrier(Vector3(e[0]+e[2]*.5,0,e[1]+e[3]*.5),Vector3(e[2],55.,e[3]))

# Both the collision triangles and the joinery must use the same revised
# datum. Preserve the historical survey and all unrelated landing fits.
static func courtyard(d,surveyed):
 var corrections=grid("yard")
 for j in range(0,corrections.size(),3):
  var k=int(corrections[j])
  var h=lerpf(d.data[k],corrections[j+1],corrections[j+2])
  d.data[k]=h
  if surveyed.has(k):surveyed[k]=h

static func local(d,center,radius):
 if center.distance_to(Vector2(-313.,40.))<radius+39.:
  # All original samples for these two landings are inside the NMT core.
  # The full game also validates the remote hotel cut before this step.
  courtyard(d,{})
 for tile in [d,d.west]:
  if not tile:continue
  var x0=maxi(0,floori((center.x-radius-tile.X)/48.)*48)
  var z0=maxi(0,floori((center.y-radius-tile.Z)/48.)*48)
  for j in range(z0,mini(tile.H-1,ceili(center.y+radius)-tile.Z),48):
   for i in range(x0,mini(tile.W-1,ceili(center.x+radius)-tile.X),48):
    tile.terrain(i,j)
