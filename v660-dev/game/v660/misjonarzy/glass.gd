extends RefCounted
# Original vector studies of the two transept cycles. All outlines in pane coordinates.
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
func figure(x,y,s,c,cloak):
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
  path("M9 35 L14 123 M18 36 L25 107 M27 47 L36 123 M13 -13 L5 4 15 28","ffdf66")
  end()
 disc(0,4,4,"ffe47a")
 end()

# Mirror the kneeling angels towards the central light.
func kneeling():
 disc(112,299,36,"eab941")
 disc(112,299,29,"ffe28b")
 path("M110 316 Q83 304 61 345 L41 408 Q39 440 78 444 L147 444 L148 429 L104 397 Q180 401 140 374 L109 359Z","a8172c")
 path("M86 334 Q62 380 73 415 L117 435 L61 436 Q27 409 67 353Z","711934")
 path("M105 318Q81 291 102 278Q119 264 142 288L147 296L141 300Q145 323 132 320L120 316L117 330Z","f1bb91")
 path("M94 303Q66 272 103 262Q130 254 143 286L119 282L115 304L106 315Z","773b21")
 path("M96 328Q102 363 126 371L151 332L139 327L124 345L117 328Z","f44536")
 path("M138 330L145 311L154 301L152 320L148 337Z","fed5a0")
 path("M81 341Q122 380 134 385L143 397Q103 399 65 373Z","cd2235")
 path("M117 281L112 291 M126 292L136 295 M136 308L141 309 M51 420L110 441 M65 411L101 428","a7533b")

func portrait():
 if textures.has("portrait"):return textures.portrait
 svg='<svg xmlns="http://www.w3.org/2000/svg" width="160" height="270" viewBox="0 0 160 270"><g stroke="#4b3529" stroke-width="1.25" stroke-linejoin="round">'
 path("M0 0H160V270H0Z","263643")
 disc(80,61,44,"b88938")
 figure(80,91,1.11,"fff8e0","bfb1a5")
 path("M82 103L126 245 81 245Z","9ebcc6")
 path("M80 103L42 245 75 245Z","bc4436")
 return bake("portrait")

func angel():
 if textures.has("angel"):return textures.angel
 svg='<svg xmlns="http://www.w3.org/2000/svg" width="270" height="250" viewBox="0 0 270 250"><g stroke="#795333" stroke-width="1.7" stroke-linejoin="round">'
 for k in [-1,1]:
  group(135,0,k,1)
  path("M17 139Q26 48 129 16Q122 113 20 163Z","d2aa70")
  for i in 9:
   group(0,i*6,1-i*.034,1)
   path("M24 96Q64 56 119 35Q85 90 24 104Z","b7c1af" if i%2 else "8ca6aa")
   end()
  end()
 figure(135,92,1.04,"ecdbb9","506c7a")
 return bake("angel")

func texture(id):
 if textures.has(id):return textures[id]
 svg='<svg xmlns="http://www.w3.org/2000/svg" width="180" height="600" viewBox="0 0 180 600"><g stroke="#191d2c" stroke-width="1.6" stroke-linejoin="round">'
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
 if id==1:
  for i in 12:
   disc(90+48*cos(i*TAU/12),167+48*sin(i*TAU/12),10,"ffb718")
  figure(90,214,1.39,"f7f5de","2252ab")
  path("M70 154L65 130 81 140 90 125 99 140 115 130 110 154Z","f3bf49")
  path("M30 416Q72 371 150 416Q114 463 30 416Z","59846c")
  for i in 7:disc(36+i*18,464+13*cos(i*2),24,"fff6e6")
  for x in [48,132]:
   path("M%d 542v-62h8v62Z"%x,"ffea95")
   disc(x+4,472,8,"e53021")
 elif id==2:
  disc(90,187,78,"fff4b5")
  figure(90,110,.63,"e9b55b","168f8e")
  path("M0 172H75V140H105V172H180V202H105V221H75V202H0Z","bc101d")
  figure(42,294,.9,"424d77","33416a")
  figure(141,296,.92,"fff4d9","d0954c")
  figure(88,292,1.19,"30332e","174838")
  figure(115,327,.37,"fff4de","f4f0e2")
  figure(48,397,.52,"e5c27b","bf3724")
 elif id==3 or id==4:
  group(8 if id==3 else 172,0,1 if id==3 else -1,1)
  for i in 12:
   group(0,i*12,1,1)
   path("M125 215Q80 66 8 48Q24 159 125 215Z",["a91431","ef503a","ebc670","16716b","166379","2277b8"][i/2])
   end()
  kneeling()
  for i in 7:disc(27+i*18,479+13*cos(i*2),24,"fff6e6")
  end()
 elif id==5:
  path("M0 84H180V120H0Z","be1726")
 elif id>=6:
  disc(90,225,65,"e9bb55")
  figure(90,285,1.44,"fff4d9",["265493","91304c","176553"][id%3])
 if id:
  for i in (38 if id==5 else 13):
   var x=rng.randi_range(22,158)
   var y=rng.randi_range(189 if id==5 else 500,581)
   group(x,y,1,1)
   path("M0 0Q-26 -5 -18 -25Q0 -20 0 0Q-4 -28 19 -21Q28 -5 0 0Z","308149")
   for k in 5:disc(8*cos(k*TAU/5),8*sin(k*TAU/5),6,"cc1a30" if id==5 else "fff4cd")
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
