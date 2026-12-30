extends RefCounted
# Original vector motifs for side windows. For the transepts see ATTRIBUTION.md.
const PHOTOS={
 1:["mary",200,392,25,977,5],
 3:["mary",36,154,240,976,5],
 4:["mary",441,559,240,975,5],
 2:["vincent",210,425,20,981,-3],
 5:["vincent",26,157,243,982,0],
 -5:["vincent",475,608,241,982,-2]
}

# Left/right offsets follow the sloping jambs in each source photograph.
func pane_uv(id,uv):
 var rect=PHOTOS[id]
 var x=lerpf(rect[1],rect[2],uv.x)+rect[5]*uv.y
 return Vector2(x/(597. if rect[0]=="mary" else 633.),lerpf(rect[3],rect[4],uv.y)/1000.)

func photo(id):
 var file=PHOTOS[id][0]
 if not textures.has(file):
  var source=Image.new()
  var data=FileAccess.get_file_as_bytes("res://v660/misjonarzy/"+file+".jpg")
  if source.load_jpg_from_buffer(data)!=OK:
   push_error("Could not load stained glass: "+file)
   return null
  source.generate_mipmaps()
  textures[file]=ImageTexture.create_from_image(source)
 return textures[file]
var textures={}
var svg=""
func path(d,c):
 svg+='<path d="'+d+'" fill="#'+c+'"/>'
func disc(x,y,r,c):
 svg+='<circle cx="%s" cy="%s" r="%s" fill="#%s"/>'%[x,y,r,c]
func group(x,y,sx,sy):
 svg+='<g transform="translate(%s %s) scale(%s %s)">'%[x,y,sx,sy]
func end():
 svg+='</g>'
func figure(x,y,s,c,cloak,bearded=false):
 group(x,y,s,s)
 disc(0,-29,24,"f4aa28")
 disc(0,-29,19,"ffe095")
 path("M-12 -23 Q-36 -14 -35 42 L-45 133 Q0 151 45 133 L33 40 Q35 -14 12 -23Z",cloak)
 path("M-12 -25 L-9 10 -24 132 Q0 142 26 132 L8 11 13 -25Z",c)
 path("M-15 -28 Q-12 -54 8 -44 Q22 -38 15 -13 L1 -22 -12 -10Z","472b23")
 path("M-10 -33 L-1 -39 10 -33 Q11 -18 1 -15 Q-10 -18 -10 -33Z","ffd9a6")
 path("M-7 -30 L-3 -29 M3 -29 L7 -30 M-3 -21 L3 -21 M0 -29 L-1 -25 L2 -25","e39c74")
 for signum in [-1,1]:
  group(0,0,signum,1)
  path("M12 -15 Q24 17 40 22 L36 40 11 21 3 4Z",cloak)
  path("M36 28 L46 38 40 43 32 36Z","ffe2ba")
  for j in 4:
   group(5+j*5,0,1,1)
   path("M6 38Q-2 68 3 114L6 123 0 121Q-4 68 6 38","c29255")
   end()
  path("M9 35 L14 123 M18 36 L25 107 M27 47 L36 123 M13 -13 L5 4 15 28","ffdf66")
  end()
 if bearded:path("M-12 -29Q-9 -18 -4 -16L3 -16Q12 -19 11 -29L6 -23 -2 -24 -8 -22Z","654135")
 disc(-4,-30,1,"341a13")
 disc(5,-30,1,"341a13")
 disc(0,4,4,"ffe47a")
 end()

func portrait():
 if textures.has("portrait"):return textures.portrait
 svg='<svg xmlns="http://www.w3.org/2000/svg" width="160" height="270" viewBox="0 0 160 270"><g stroke="#4b3529" stroke-width="1.25" stroke-linejoin="round">'
 path("M0 0H160V270H0Z","263643")
 disc(80,61,44,"b88938")
 figure(80,91,1.11,"fff8e0","bfb1a5")
 path("M82 103L126 245 81 245Z","9ebcc6")
 path("M80 103L42 245 75 245Z","bc4436")
 return bake("portrait")

# Rectify individual details from the slopes of the painted webs.
func detail(source,x,y,w,h,angle,mask):
 if not textures.has(source):
  var raw=Image.new()
  if raw.load_jpg_from_buffer(FileAccess.get_file_as_bytes("res://v660/misjonarzy/"+source+".jpg"))!=OK:
   push_error("Missing fresco")
  textures[source]=raw
 var piece=Image.create(w,h,false,Image.FORMAT_RGBA8)
 var original=textures[source]
 var transform=Transform2D(angle,Vector2(x,y))
 for j in h:
  for i in w:
   var delta=Vector2(i-w*.5,j-h*.5)
   var uv=delta/Vector2(w,h)*2.
   if mask==1 and uv.length_squared()>.97:continue
   if mask==2 and (abs(uv.x)>.98-max(uv.y,0.)*.6 or (uv.y<-.54 and abs(uv.x)>.44)):continue
   var pixel=Vector2i(transform*delta)
   if pixel.x>=0 and pixel.y>=0 and pixel.x<original.get_width() and pixel.y<original.get_height():
    piece.set_pixel(i,j,original.get_pixelv(pixel))
 return piece

func medallion(i):
 var a=[[369,173,2.77],[567,167,-2.62],[713,292,-1.89],[708,463,-.99],[567,562,-.41],[377,558,.36],[240,459,.99],[234,296,1.88]][i]
 var img=detail("art82",a[0],a[1],54,50,a[2],1)
 img.generate_mipmaps()
 return ImageTexture.create_from_image(img)

func painted_pair(i):
 # Trace only the painted silhouettes, omitting the adjacent ribs and web.
 var key="web"+str(i)
 if textures.has(key):return textures[key]
 var shapes=[
  [[370,331],[389,313],[395,298],[406,301],[415,294],[425,298],[426,308],[431,309],[432,334],[424,330],[420,365],[423,375],[417,378],[408,373],[401,353],[403,332],[395,331],[395,338],[378,342]],
  [[445,306],[453,306],[454,297],[462,292],[469,294],[475,302],[488,290],[501,295],[518,324],[511,330],[502,320],[497,335],[486,338],[484,351],[473,363],[466,347],[461,325],[459,340],[446,343]],
  [[547,307],[551,278],[553,256],[561,250],[571,258],[573,250],[581,248],[587,256],[600,258],[618,279],[630,305],[607,288],[600,292],[606,324],[594,327],[580,301],[575,285],[559,299],[548,316]],
  [[594,252],[593,232],[599,234],[604,223],[614,218],[620,223],[615,210],[628,211],[639,222],[654,227],[655,241],[642,245],[670,258],[670,272],[661,279],[637,272],[649,284],[638,288],[621,261],[611,256]],
  [[215,263],[235,251],[248,247],[258,257],[264,251],[274,251],[281,259],[279,269],[290,269],[285,287],[275,284],[274,303],[266,301],[248,332],[235,324],[241,298],[243,281],[231,282],[229,271]],
  [[292,287],[304,285],[310,277],[319,277],[325,285],[335,281],[348,308],[343,325],[329,329],[322,318],[310,352],[291,358],[301,337],[303,317],[292,312]]]
 var turns=[.08,-.21,-.19,-.8,.33,.23]
 var pair=Image.create(420,210,false,Image.FORMAT_RGBA8)
 for k in 2:
  var id=[[0,1],[2,3],[4,5],[1,2],[5,0],[4,1],[3,0],[2,5]][i][k]
  var outline=PackedVector2Array()
  for p in shapes[id]:outline.append(Vector2(p[0],p[1]))
  var head=[Vector2(416,304),Vector2(464,303),Vector2(579,257),Vector2(613,229),Vector2(270,261),Vector2(316,287)][id]
  var rot=Transform2D(turns[id],head)
  var sample=detail("art70",head.x,head.y,174,174,turns[id],0)
  for y in range(-18,83):
   for x in range(-59,60):
    if not Geometry2D.is_point_in_polygon(rot*Vector2(x,y),outline):continue
    var c=sample.get_pixel(x+87,y+87)
    var dx=210+(2*k-1)*47+x
    var dy=y+109
    pair.set_pixel(dx,dy,Color(c.r*1.49,c.g*1.52,c.b*1.65,1.))
 # Leave space for the sloping edges. Heads must fit inside the tapered web.
 pair.generate_mipmaps()
 textures[key]=ImageTexture.create_from_image(pair)
 return textures[key]

func fresco(i):
 # Paired painted angels. The flowing folds follow the slope of each web.
 var key="angels"+str(i)
 if textures.has(key):return textures[key]
 svg='<svg xmlns="http://www.w3.org/2000/svg" width="420" height="210" viewBox="0 0 420 210"><g stroke="#6e4524" stroke-width="1.3" stroke-linejoin="round">'
 for k in 2:
  var color=["344e66","685634","4c6455","77544c","806923","3c6468"][(i+k*3)%6]
  group(166+88*k,78,1 if k==0 else -1,1)
  for d in [-1,1]:
   group(0,0,d,1)
   path("M6 38Q7 1 43 -7 Q39 38 14 67Z","d4ae62")
   for j in 7:
    group(0,j*6.8,1-j*.041,1)
    path("M8 20 Q20 6 40 1 Q36 10 13 27Z",["88856a","9f744a","667471"][(i+k)%3])
    end()
   end()
  disc(0,4,16,"af8333")
  disc(0,4,13,"d6b757")
  path("M-12 11 Q-19 -9 -1 -8 Q11 -8 12 11 L9 18H-11Z","4b3324")
  path("M-7 0L2 -5 9 2 7 11 2 14 -5 10Z","e2bb90")
  path("M-4 3L-1 4M4 4L7 3M1 4L2 7H4M0 10H4","a46f50")
  path("M-11 13L0 19 10 13Q21 20 18 42L24 106 12 102 7 111 -18 109 -23 104 -11 43 -19 25Z",color)
  path("M-9 13Q-5 28 11 39L9 46 -16 24Z","cfaa65")
  path("M-14 40L14 47 14 52 -14 46Z","dcca81")
  for j in 5:
   group(j*6-13,0,1,1)
   path("M3 52Q-4 78 1 103L5 104Q0 77 3 52","d9bf85")
   end()
  path("M-16 21Q-24 35 -18 48L4 33 0 27 -12 34Z",color)
  path("M14 19Q26 26 19 41L12 47 6 34 8 26Z",color)
  path("M0 27L6 17 9 28 5 35Z","d5a674")
  if (i+k)%2==0:
   path("M8 28L27 23 32 41 13 48Z","863c32")
   path("M17 28L21 42M14 36L25 32","d6b464")
  end()
 var out=bake(key)
 return out

func station(index):
 var key="station"+str(index)
 if textures.has(key):return textures[key]
 svg='<svg xmlns="http://www.w3.org/2000/svg" width="192" height="230" viewBox="0 0 192 230"><g stroke="#462316" stroke-width="1.6" stroke-linejoin="round">'
 path("M0 0H192V230H0Z","bb8951")
 disc(100,67,36,"e3b362")
 for k in range(13):
  var top=47+(k*31+index*11)%37
  var x=k*13+11
  group(x,top,1,1)
  path("M0 0H13V71H0Z","bb8951" if k%2 else "d3aa73")
  path("M3 16V10Q6 -1 9 10V16Z","7f5835")
  if k%4==1:path("M0 0Q7 -18 13 0Z","834637")
  end()
 path("M0 131L60 66 103 91 146 47 192 110V230H0Z","8a6654")
 path("M0 142Q63 115 108 133L192 112V230H0Z","6b5144")
 for k in 6:
  var y=136+k*12
  group(0,y,1,1)
  path("M9 0Q63 -7 99 0T183 -1","956446")
  for i in 7:disc(15+i*24+k%2*13,5,1.34,"d1955d")
  end()
 path("M7 220V45L40 19 96 5 149 20 186 44V220H176V48L96 15 16 48V220Z","dabe76")
 if index in [10,11,12]:
  path("M89 23H102V195H89ZM33 61H159V75H33Z","452c22")
 var fall=index in [2,6,8]
 var center_y=112 if fall else 83
 if index<10:
  if index in [3,5]:
   path("M55 114L60 99 109 33 118 39 76 101 152 165 144 175Z","64442a")
   path("M48 53L54 44 131 103 124 112Z","623325")
  figure(43,94,.66,"e0ac74","4d5966" if index in [3,5,7] else "724127",index in [0,1,4])
  if index in [3,4,5,7,9]:figure(147,93,.7,"e6bc84","6c3734")
  if index>0 and index<9 and not index in [3,5]:
   group(88,center_y,1,1)
   path("M-56 -32L-48 -42 85 81 73 91ZM-58 4L6 -56 14 -45 -49 13Z","593720")
   end()
  svg+='<g transform="rotate(%s 94 %s)">'%[31 if fall else 6+index,center_y]
  figure(94,center_y,.614 if fall else .84,"d6b58a","832f24",true)
  end()
  if index in [3,5,7]:
   path("M27 81Q24 57 42 57Q59 56 60 83L53 79Q53 59 39 62L34 82Z","d7b986")
   path("M53 94Q59 89 71 97L82 81 86 87 73 107 52 104Z","40597a")
   disc(83,83,4,"e4b587")
  if index==5:path("M114 94L163 97 158 135 118 128Z","e9d8b8")
 else:
  figure(43,114,.62,"b48759","474465")
  figure(146,111,.65,"a69b64","874130")
  if index<12:
   path("M43 69L87 77H105L151 67 147 74 105 85 104 121 98 170 91 170 84 121 86 87 43 75Z","d5a576")
   path("M84 110L107 115 106 130 82 124Z","f2e7cb")
   disc(95,65,11,"633628")
   disc(94,68,8,"cf9367")
  else:
   if index==13:path("M17 165H175V203H17Z","ceb38b")
   path("M18 146Q47 125 73 143L157 159 158 168 20 163Z","eed4b3")
   disc(43,141,11,"653a25")
   disc(46,138,8,"dfac83")
 return bake(key)

# The Brno cycle comprises two Marian subjects and the four Evangelists.
# The allocation to individual openings and the drawing of the borders are studies.
func lancet(id):
 var idx=[6,7,8,9,10,12].find(id)
 var cloak=["a92937","376092","70469a","14715c","2345a3","212b50"][idx]
 var robe=["3e8156","a44b2a","357684","83483e","fff7ce","832a36"][idx]
 var skin="955332" if idx==5 else "efba88"
 var dark="523023"
 for y in range(165,426,24):
  for x in [33,147]:
   disc(x,y,6,"eda339")
   disc(x,y,3,"edfbdf")
 for k in [-1,1]:
  group(90,0,k,1)
  path("M58 406V211L55 187 42 196 0 157 6 146 41 173 56 156 66 194V413Z","cab268")
  path("M42 410V282L33 240Q19 210 0 210V188Q29 191 48 231V412Z","56b4ca")
  for i in 12:
   disc(50,201+i*17,4,"812f30" if i%2 else "f5f0d7")
  end()
 var xp=[99,76,96,81,90,81][idx]
 group(xp,238,1,1)
 for radius in [40,35,31]:
  disc(0,-5,radius,"f7d865" if radius!=35 else "b68337")
 for i in 18:disc(36*cos(i*PI/9),-5+36*sin(i*PI/9),1.94,"ffc854")
 path("M-21 -10Q-21 -34 0 -29Q24 -28 19 -3L23 24H-23Z",dark)
 path("M-13 9L-16 20 -39 31 -43 64 -33 84 -40 153Q-18 169 25 163L35 155 28 87 42 64 33 28 12 16 11 4Z",robe)
 path("M-16 -9L-11 -22 5 -19 16 -12 13 3 4 16 -5 16 -15 5Z",skin)
 path("M-12 -7L-6 -9 -2 -7M3 -7L7 -9 12 -7M1 -6L-1 0 3 1M-4 6H5","c47a53")
 for x in [-7,7]:disc(x,-5,1.17,"363345")
 if idx in [1,2,3]:
  path("M-14 3L-9 7 0 3 11 7 14 2Q18 19 2 28Q-11 20 -14 3Z","d4c3a9" if idx==2 else dark)
  path("M-7 11L-3 19M0 10L0 21M6 10L4 18","916854")
 for signum in [-1,1]:
  group(0,0,signum,1)
  if idx>=4:path("M-5 -25Q21 -26 23 -4L34 28 17 26 12 -17Z",cloak)
  path("M13 16Q38 18 42 44L33 77 41 156 24 164 10 126Q25 51 9 44Z",cloak)
  path("M13 21Q27 58 16 109L28 158 24 158 12 110Q23 50 10 31Z","f1bb46")
  for i in 3:
   group(6*i,0,1,1)
   path("M0 85Q8 126 2 156L6 154Q10 125 0 85","f3cd81")
   end()
  path("M33 35L41 58 22 78 8 69 20 53Z",cloak)
  path("M23 63L9 52 2 59 12 72 19 73Z",skin)
  end()
 if idx<4:
  path("M-24 47L0 51 26 40 27 72 0 84 -26 78Z","f2dcab")
  path("M-21 51L-3 55 -3 75 -22 72ZM3 54L22 45 22 70 3 76Z","fffae3")
  for j in 4:
   group(0,j*4,1,1)
   path("M-18 55L-6 58 M6 56L19 51","745333")
   end()
  path("M-16 65Q-41 42 -36 23Q-23 27 -16 65Z","f9efe3")
  disc(-26,68,6,skin)
  disc(25,65,6,skin)
  # Eagle, lion, angel and ox symbols.
  group(90-xp,227,1,1)
  if idx in [0,2]:
   path("M0 5Q-19 -22 -29 -16L-17 8 0 18 17 8 29 -16Q17 -22 0 5Z","fdf5db")
   disc(0,-3,9,skin if idx==2 else "e5ebd6")
   if idx==0:path("M5 -4L16 2 5 3Z","ffb924")
  else:
   if idx==1:disc(0,0,22,"d48632")
   else:path("M-9 -6Q-28 -5 -24 -20L-8 -14H8L24 -20Q27 -4 9 -6Z","fffad6")
   disc(0,-2,14,"df9f65")
   for k in [-1,1]:disc(k*6,-4,1.5,"544632")
   disc(0,7,7,"ffe4aa")
  end()
 elif idx==4:
  path("M-23 151Q0 173 28 146Q18 180 -13 173Z","fff5bc")
  for j in 12:disc(46*cos(j*PI/6),-4+46*sin(j*PI/6),3,"ffda21")
 else:
  path("M-18 -21L-22 -39 -9 -32 0 -42 9 -32 21 -39 17 -21Z","f1ba2c")
  for j in range(0,6):
   for xx in [-31,32]:disc(xx,43+j*18,2,"e9be47")
  group(21,51,.34,.34)
  figure(0,0,1.57,"ffcd60","b43c28")
  end()
 end()

func texture(id):
 if PHOTOS.has(id):return photo(id)
 if textures.has(id):return textures[id]
 svg='<svg xmlns="http://www.w3.org/2000/svg" width="180" height="600" viewBox="0 0 180 600"><g stroke="#191d2c" stroke-width="1.6" stroke-linejoin="round">'
 if id==13:
  path("M0 0H180V600H0Z","fffcec")
  path("M0 599V142Q0 77 90 2Q180 77 180 142V599Z","52a965")
  path("M10 586V152Q10 77 90 21Q170 77 170 152V586Z","ec5c45")
  path("M15 580V158Q15 90 90 30Q165 90 165 158V580Z","fffff5")
  for y in [103,193,299,412,534]:
   for i in 6:
    disc(90+10*cos(i*TAU/6),y+9*sin(i*TAU/6),6,"f3b734")
   disc(90,y,7,"fff8dd")
  for y in [245,352,473]:
   path("M5 %dh170v5H5Z"%y,"59494f")
  return bake(id)
 path("M0 0H180V600H0Z","cee4ec")
 var rng=RandomNumberGenerator.new()
 rng.seed=id+81
 for i in range(-1,11):
  for j in range(-1,23):
   var x=i*20+(j%2)*10
   var y=j*28
   group(x,y,1,1)
   path("M0 0L10 28 20 0 10 -28Z",["ccedf3","f9fbe6","c1e3ee","e0f8ff","fff5d5","85cddf"][rng.randi_range(0,5)])
   if (i+j)%3==0:disc(10,0,3,"f6b326")
   end()
 for i in 30:
  for x in [6,174]:
   disc(x,i*20,7,"ae213c" if i%2 else "144d90")
   disc(x,i*20,3,"fff3a2")
 if id in [6,7,8,9,10,12]:
  for j in range(7,48):
   for xx in [21,158]:
    disc(xx,j*11,5,"2f6985" if j%2 else "c8943c")
  for dy in ([115,465] if id in [6,7,8,9] else []):
   disc(90,dy,41,"78362b")
   disc(90,dy,36,"395284")
   for i in 8:disc(90+22*cos(i*PI/4),dy+22*sin(i*PI/4),9,"e6b458")
   disc(90,dy,12,"fff4ce")
  path("M31 221 Q29 185 90 154 Q154 185 149 221 V416H31Z","375574" if id%2 else "7e3a32")
  if id in [10,12]:marian(id)
  else:lancet(id)
 elif id==11:
  path("M27 0V600H32V0ZM148 0V600H153V0ZM88 99V600H92V99Z","584440")
  path("M6 160 Q7 98 90 48Q176 93 174 160Q164 108 90 146Q24 108 6 160Z","b82234")
  for x in [46,134]:
   disc(x,99,21,"335596")
   for k in 6:disc(x+12*cos(k*TAU/6),99+12*sin(k*TAU/6),6,"fff2de")
  disc(90,67,13,"ffe177")
 if id!=0 and id!=11:
  for i in 13:
   var x=rng.randi_range(22,158)
   var y=rng.randi_range(500,581)
   group(x,y,1,1)
   path("M0 0Q-26 -5 -18 -25Q0 -20 0 0Q-4 -28 19 -21Q28 -5 0 0Z","308149")
   for k in 5:disc(8*cos(k*TAU/5),8*sin(k*TAU/5),6,"fff4cd")
   disc(0,0,4,"f8bf43")
   end()
 for y in range(56,600,57):path("M0 %dh180v3H0Z"%y,"171c22")
 return bake(id)

func bake(id):
 svg+='</g></svg>'
 var img=Image.new()
 if img.load_svg_from_string(svg,2.)!=OK:push_error("Cannot draw lancet "+str(id))
 img.generate_mipmaps()
 textures[id]=ImageTexture.create_from_image(img)
 return textures[id]

func lilies():
 if textures.has("lilies"):return textures.lilies
 svg='<svg xmlns="http://www.w3.org/2000/svg" width="160" height="540" viewBox="0 0 160 540"><g stroke="#83593e" stroke-width="1.7" stroke-linejoin="round">'
 for y in range(485,75,-82):
  group(80,y,1,1)
  for signum in [-1,1]:
   group(0,0,signum,1)
   path("M0 51Q-12 5 31 -21Q5 8 0 51Z","879576")
   path("M0 2Q57 -9 36 -52Q53 -28 28 -12Q6 -3 0 2Z","959761")
   path("M0 -3C8 -16 36 -36 32 -60Q16 -54 18 -38Q12 -44 6 -37Z","a7a579")
   path("M36 -48Q9 -69 27 -88Q27 -70 36 -62Q40 -88 54 -94Q70 -84 40 -56Q61 -66 66 -55Z","e2d9bf")
   path("M35 -52L42 -69 45 -68 39 -51Z","a9683e")
   end()
  disc(0,-4,8,"91504a")
  disc(0,-4,4,"dab764")
  end()
 return bake("lilies")

func marian(id):
 # Two narrative designs for the chapel. Blue clouds and lilies alternate
 # with a dark mantle, crowns and a lower panel with the hilltop sanctuary.
 path("M17 105L90 32 163 105V577H17Z","bce0eb" if id==10 else "33689b")
 for k in [-1,1]:
  group(90,0,k,1)
  path("M69 113Q5 153 38 216T41 318T48 410T44 510L60 541","58a975")
  path("M65 94L36 62 8 114 45 150Z","fff4d0")
  for i in range(7):
   group(59,146+i*58,1 if i%2 else -1,1)
   path("M0 16Q24 -2 6 -29Q3 -15 -3 -12Q-12 -23 -25 -15Q-22 8 0 16Z","598154")
   for j in 6:disc(9*cos(j*PI/3.),9*sin(j*PI/3.),6,"e2f5ef" if id==10 else "b33039")
   disc(0,0,6,"e29925")
   end()
  end()
 if id==10:
  for i in range(23):
   disc(27+(i*61)%126,365+(i*23)%74,21,"e8edeb" if i%2 else "adc6de")
  path("M36 363L141 363 94 171Z","e8c657")
  group(0,-26,1,1)
  lancet(10)
  end()
  path("M44 432Q86 460 124 430L137 491 86 517 39 473Z","215389")
  path("M90 499Q83 463 62 454L80 456 90 465 101 451 122 447Q94 463 90 499Z","fffdf2")
  for i in 12:disc(90+34*sin(i*PI/6),106+34*cos(i*PI/6),4,"ffd436")
  disc(90,106,14,"f2d794")
 else:
  disc(90,124,39,"e7ba49")
  path("M49 103L63 142 118 142 132 103 110 118 90 92 69 117Z","c82235")
  path("M25 400Q26 253 38 198L89 162 133 198Q154 286 155 404Z","1c3251")
  disc(81,231,53,"da9e33")
  path("M33 348Q43 190 83 180Q132 192 137 380L79 394Z","172447")
  path("M54 217Q73 193 102 215L105 239 91 267 72 266 55 245Z","a56440")
  path("M59 227L72 225 75 228M85 227L94 226 98 229M79 227L76 239H82M73 248H86M61 237L72 254M65 235L76 252","51271f")
  path("M42 191L49 163 67 179 81 152 94 179 112 163 115 199Z","f0b834")
  for j in 6:
   disc(55+j*10,188,3,"952134")
   for x in [46,65]:
    disc(x,273+j*19,3,"d8b456")
  disc(116,282,24,"e3a73c")
  figure(116,310,.536,"e38349","9b2934")
  path("M50 320L77 327 94 313 103 317 82 345 54 332Z","a66544")
  path("M24 485L53 455 86 471 144 436 158 485V529H24Z","428343")
  for j in 4:
   group(48+j*28,473-12*(j%3),1,1)
   path("M-12 0V-26L0 -49 12 -26V0Z","f7eac3")
   path("M-14 -26L0 -54 14 -26Z","94232e")
   path("M-3 -5V-20H3V-5Z","5b4241")
   end()

# Tall polychrome emblem in the side aisle beside the pulpit.
func emblem(tower):
 var key="tower" if tower else "star"
 if textures.has(key):return textures[key]
 svg='<svg xmlns="http://www.w3.org/2000/svg" width="216" height="780" viewBox="0 0 216 780"><g stroke="#96683b" stroke-width="1.5" stroke-linejoin="round">'
 for k in [-1,1]:
  group(108,0,k,1)
  path("M0 739Q63 622 31 547T6 386Q41 468 43 555T0 739Z","c8965c")
  for y in [702,614,530,447]:
   group(0,y,1,1)
   path("M0 23C23 -64 71 -109 90 -59Q61 -74 40 -32Q95 -58 77 -12Q63 -30 20 -2Z","819e99")
   path("M28 -13Q44 -67 69 -48L52 -42Q74 -26 28 -13Z","c47257")
   disc(89,-64,6,"e4b764")
   end()
  for i in 10:
   var y=304-i*9
   disc(36+sin(i*.46)*34,y,17-i*.63,"b7c8c0")
   disc(34+sin(i*.46)*34,y-4,9,"e6d9bb")
  end()
 for j in 17:
  var a=PI*j/16.
  group(108,148,1,1)
  path("M0 0L%s %s %s %sZ"%[92*cos(a),-109*sin(a),76*cos(a+.063),-74*sin(a+.063)],"e5be6d")
  end()
 if tower:
  path("M70 248L83 123H133L146 248Z","c58c42")
  for y in [137,179,229]:
   group(108,y,1,1)
   path("M-35 -7H35V5H-35Z","ce7751")
   path("M-23 23V9H-10V23ZM10 23V9H23V23Z","785540")
   end()
  path("M73 122V97H87V108H98V97H118V108H129V97H143V122Z","a6573e")
 else:
  disc(108,154,61,"997445")
  disc(108,154,55,"a7c7c1")
  path("M108 87L123 139 171 141 131 166 145 210 108 184 71 210 85 166 45 141 93 139Z","f7e1a3")
 for r in [75,69,55,43]:disc(108,355,r,"e9ca7a" if r in [75,55] else "f4e3ba")
 for i in 12:
  disc(108+61*cos(i*PI/6),355+61*sin(i*PI/6),4,"8a5843")
 path("M73 367L141 367 129 382H87ZM101 314V361H77ZM109 311L137 358H109Z","7f9191")
 return bake(key)

func arms():
 if textures.has("arms"):return textures.arms
 svg='<svg xmlns="http://www.w3.org/2000/svg" width="200" height="368" viewBox="0 0 200 368"><g stroke="#ecd29b" stroke-width="1.9" stroke-linejoin="round">'
 for k in [-1,1]:
  group(100,0,k,1)
  path("M0 333C12 258 94 303 51 325Q94 275 21 274 25 239C29 215 86 237 73 258Q66 226 39 252Q95 252 96 205L74 166 64 174Q126 219 30 223Z","8a5539")
  path("M0 38Q55 59 78 46L60 100H0Z","923629")
  path("M32 63L95 167Q101 190 82 195L31 84Z","916541")
  disc(81,138,9,"9b7147")
  end()
 path("M35 105L96 78 165 104 154 196 100 232 46 198Z","254467")
 path("M42 110L96 87V156H47ZM100 158H155L148 193 100 224Z","9a4733")
 path("M66 103L60 141 89 128ZM117 105L128 135 151 105 145 144H113Z","e3bc69")
 path("M59 174H91L76 199ZM126 168L138 197 108 185Z","e5cd93")
 return bake("arms")

func carpet():
 if textures.has("rug"):return textures.rug
 svg='<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="400" viewBox="0 0 1200 400"><g stroke="#74322b" stroke-width="1.6" stroke-linejoin="round">'
 for i in [0,6,12,39,45,54]:
  path("M%d %dH%dV%dH%dZ"%[i,i,1200-i,400-i,i],"952433" if i in [0,12,45,54] else "ecd294")
 for i in 36:
  for y in [25,375]:
   var x=40+i*32
   disc(x,y,10,"d1ae77")
   for k in 4:disc(x+7*cos(k*PI/2),y+7*sin(k*PI/2),5,"ffe1af")
   disc(x,y,4,"5d6461")
 for i in 10:
  for x in [25,1175]:
   disc(x,56+i*32,10,"d1ae77")
   disc(x,56+i*32,6,"f3ddae")
 for i in 13:
  for j in 3:
   group(96+i*84,116+j*84,1,1)
   path("M0 -41L12 -16 41 0 12 16 0 41 -12 16 -41 0 -12 -16Z","b13d3e")
   for k in 8:
    disc(15*cos(k*PI/4),15*sin(k*PI/4),7,"caa174" if k%2 else "ebd49b")
   disc(0,0,9,"586b69")
   end()
 for k in [-1,1]:
  group(600,200,k,1)
  path("M0 -135L65 -81 128 -86 171 -36 257 0 171 36 128 86 65 81 0 135Z","d4ab6f")
  path("M0 -122L58 -68 121 -74 162 -26 220 0 162 26 121 74 58 68 0 122Z","6b2936")
  for i in 9:
   disc(124*cos((i-4)*PI/11.),68*sin((i-4)*PI/11.),10,"e8cc92")
  end()
 for k in 16:disc(600+55*cos(k*PI/8),200+55*sin(k*PI/8),24,"c58954" if k%2 else "f3d9a7")
 disc(600,200,37,"576867")
 disc(600,200,23,"eac68c")
 return bake("rug")
