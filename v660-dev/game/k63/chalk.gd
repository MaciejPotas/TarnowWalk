extends RefCounted

# A small handwritten drinks board, not a reconstruction of current prices.
# The same ink map is used on both faces, with a different viewing basis.
const INK={
 "K":"M4 1 L2 39 M26 1 L3 23 M12 16 Q21 28 25 39",
 "A":"M1 39 Q7 19 15 1 L26 39 M6 26 L22 25",
 "W":"M2 1 L5 39 L16 14 L22 38 L29 1",
 "H":"M4 1 L2 39 M27 1 L25 39 M4 21 L25 19",
 "E":"M26 2 L4 3 L2 39 L23 38 M4 20 L19 19",
 "R":"M4 2 L2 39 M4 2 C34 -3 32 20 4 22 M12 21 L24 39",
 "B":"M3 2 L2 38 C28 44 38 17 4 20 C27 21 32 -3 3 2",
 "T":"M1 3 L27 1 M15 3 L13 39",
 "O":"M14 2 C-2 2 -3 40 12 39 C30 38 33 0 14 2"

}

static func label(word:String,top:int,scale:float,phase:float,tone:String):
 var data=""
 var left=(512.-(word.length()*36.-8.)*scale)*.5
 for i in word.length():
  var t=phase+i*2.35
  data+='<path stroke="%s" stroke-width="%.2f" transform="translate(%.2f %.2f) scale(%.3f %.3f) rotate(%.1f 14 20)" d="%s"/>'%[tone,3.54+.32*sin(t),left+i*36.*scale,top+sin(t)*1.8,scale,scale*(1.+.037*cos(t)),sin(t+.42)*3.1,INK[word[i]]]
 return data

static func paint():
 var svg="""<svg width="512" height="640" xmlns="http://www.w3.org/2000/svg">
<g fill="none" stroke="#fff1d2" stroke-linecap="round" stroke-linejoin="round">
<path stroke-width="3" d="M66 21 Q182 18 452 20 M58 25 L58 74 M456 25 L457 72 M58 535 L58 612 L450 611 L452 546"/>
<path stroke-width="4" d="M100 578 Q242 571 411 578 M108 583 Q260 580 399 584"/>
<path stroke="#f4c778" stroke-width="4" d="M90 105 L128 110 M95 81 L141 95 M384 106 L423 97 M376 89 L416 68"/>
<path stroke-width="5" d="M179 89 C180 211 328 212 330 89 Q265 80 179 89 M331 101 C397 83 372 160 311 148 M174 187 Q246 198 344 183 Q262 223 174 187"/>
<path stroke-width="3" d="M189 102 Q211 111 318 99 M192 115 Q201 149 218 151 M336 113 C363 99 359 127 324 137"/>
<path stroke-width="5" d="M224 68 C241 52 207 51 228 33 M254 67 C278 45 235 47 263 23 M289 67 C307 54 273 48 296 32"/>
<path stroke="#f4c778" stroke-width="3" d="M129 440 Q171 435 226 439 M286 438 L383 436 M256 450 C223 433 246 419 256 433 C269 416 290 435 256 450"/>
"""
 svg+=label("KAWA",218,1.65,.9,"#fbd08d")
 svg+=label("HERBATA",288,1.08,1.7,"#ffefd4")
 svg+=label("KAKAO",356,1.01,2.1,"#fff8e6")

 svg+="</g></svg>"
 var image=Image.new()
 if image.load_svg_from_string(svg)!=OK:return null
 image.generate_mipmaps()
 return ImageTexture.create_from_image(image)

static func build():
 var ink=paint()
 if not ink:return null
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://citylife/chalk.gdshader")
 mat.set_shader_parameter("ink",ink)
 var mesh=SurfaceTool.new()
 mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
 mesh.set_material(mat)
 for sign_x in [-1.,1.]:
  for uv in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]:
   var z=-1.518-(uv.x-.5)*sign_x*.741
   mesh.set_normal(Vector3.RIGHT*sign_x)
   mesh.set_uv(uv)
   mesh.add_vertex(Vector3(sign_x*.025,2.034-uv.y*.929,z))
 var panel=MeshInstance3D.new()
 panel.name="TW_Cafe_Menu"
 panel.mesh=mesh.commit()
 panel.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 return panel
