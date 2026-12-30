extends RefCounted

# Original, illustrative cavalry scene for the blind wall. The wall is
# one surface over the existing structure, from pavement to ridge.
const RISE=5.12
const RIDER="""<g>
<path fill="#392f30" d="M37 118 Q6 85 1 152 Q18 130 33 136 L47 148 Z"/>
<path fill="#52403a" d="M38 129 L24 158 18 174 0 202 8 202 31 177 50 153 53 187 70 210 81 210 62 180 65 144 125 146 132 183 122 210 133 210 146 184 142 148 161 175 190 187 190 179 167 165 152 125 Z"/>
<path fill="#HORSE" d="M28 119 Q31 92 69 102 Q115 115 131 80 Q146 47 176 55 L179 39 186 58 207 89 Q205 101 192 98 L169 84 Q153 100 156 129 C154 155 136 160 110 150 Q96 145 71 148 L47 160 Q22 150 28 119Z"/>
<path fill="#46332e" d="M107 106 Q133 47 173 51 Q149 62 132 98 Z M185 65 L191 67 186 69Z"/>
<path fill="#deab73" d="M34 126 Q34 103 58 105 L71 111 Q48 110 34 126 M148 91 L167 66 153 74Z"/>
<path stroke="#e1c49b" fill="none" stroke-width="2.5" d="M191 77 L184 91 120 73 M141 80 L156 122"/>
<path fill="#903d34" stroke="#d4ae70" stroke-width="4" d="M64 101 L121 100 108 142 60 128Z"/>
<path fill="#51342e" d="M93 38 L88 17 111 14 112 32 106 39 110 49 95 50Z"/>
<path fill="#d79e6d" d="M99 19 L112 16 117 29 111 30 110 36 103 34Z"/>
<path fill="#COAT" d="M87 41 L105 38 116 62 138 69 136 76 109 71 100 61 107 89 87 108 52 102 73 84 78 54Z"/>
<path fill="#302d30" d="M82 94 L108 84 131 100 120 133 131 138 128 143 107 141 114 107 81 107Z M85 5 L113 3 114 17 123 20 86 23Z"/>
<path stroke="#e2bb72" stroke-width="3" fill="none" d="M88 15 L114 12 M90 44 L103 84 M99 54 L108 53 M99 62 L109 61 M98 70 L108 69"/>
</g>"""

static func paint():
 var svg="""<svg xmlns="http://www.w3.org/2000/svg" width="1280" height="1280" viewBox="0 0 1280 1280">
 <defs>
 <linearGradient id="sky" x2="0" y2="1"><stop stop-color="#779899"/><stop offset="1" stop-color="#efe0c3"/></linearGradient>
 <linearGradient id="dust" x2="0" y2="1"><stop stop-color="#977555"/><stop offset="1" stop-color="#d6c3a6"/></linearGradient>
 </defs>
 <path fill="#d6cdb8" d="M0 0H1280V1280H0Z"/>
 <path fill="url(#sky)" d="M0 372 Q225 409 403 275 T766 248 Q1028 403 1280 364V824H0Z"/>
 <path fill="#eee7d7" opacity=".66" d="M3 460 Q141 440 201 480 T543 455 Q390 517 248 510 T3 538Z M645 358 Q767 303 908 382 T1250 412 Q1140 488 900 411Z"/>
 <path fill="#979480" d="M0 604 Q262 625 505 581 T939 538 L1280 587 V881H0Z"/>
 <path fill="#69675e" d="M638 632 V559H731V527L754 507 777 527V554H860V484L881 448 901 484V548H922V576H1019V532L1044 514 1063 532V560H1133V646Z"/>
 <path fill="#b9ac8f" d="M0 646 Q388 567 862 618 T1280 617V1013H0Z"/>
 <path fill="url(#dust)" d="M0 748 Q438 604 774 711 T1280 675V1001 Q779 911 488 1017 T0 946Z"/>
 <path fill="#494346" d="M452 674 L421 293 427 292 460 674Z"/>
 <path fill="#a65140" d="M425 309 Q335 285 290 329 T136 354 L218 386 187 433 Q254 450 313 411 T435 407Z"/>
 <path fill="#ebe4cf" d="M424 309 Q335 285 290 329 T136 354 L218 386 Q258 397 310 364 T430 353Z"/>
 """
 for i in 12:
  var x=40+101*i
  var y=536+24*sin(i*1.24)
  svg+='<g transform="translate(%d %d) scale(.53)" opacity=".64">'%[x,y]+RIDER.replace("COAT","704f46").replace("HORSE","826758")+'</g>'
 for row in [[-66,596,1.12,"795442","554649"],[183,539,1.33,"a56846","374557"],[507,603,1.09,"d1b790","943f30"],[831,643,1.22,"624636","515c51"],[1080,601,.86,"a57a55","3e5052"]]:
  svg+='<g transform="translate(%d %d) scale(%.2f)">'%[row[0],row[1],row[2]]+RIDER.replace("COAT",row[4]).replace("HORSE",row[3])+'</g>'
 svg+='<path fill="#d6c7ae" opacity=".51" d="M0 839 Q384 795 577 855 T1280 796 V942 Q830 841 517 933 T0 887Z"/></svg>'
 var im=Image.new()
 if im.load_svg_from_string(svg)!=OK or im.is_empty():
  push_error("Could not draw the wall scene")
  return null
 im.generate_mipmaps()
 return ImageTexture.create_from_image(im)

static func build(d,mid,axis,front,width,yaw,low,high):
 var coating=ShaderMaterial.new()
 coating.shader=preload("res://v660/painted_lime.gdshader")
 coating.set_shader_parameter("picture",paint())
 coating.set_shader_parameter("powder",d.a.detail.fields.powder)
 var top=high+RISE
 var half=width*.5
 var points=[Vector2(-half,low),Vector2(half,low),Vector2(half,high),Vector2(0.,top),Vector2(-half,high)]
 var st=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for i in [0,2,1,0,4,2,4,3,2]:
  var p=points[i]
  st.set_uv(Vector2(.5+p.x/width,(top-p.y)/(top-low)))
  st.set_normal(front)
  st.add_vertex(mid+axis*p.x+Vector3.UP*p.y+front*.142)
 var node=MeshInstance3D.new()
 node.name="E093_Finish"
 node.mesh=st.commit()
 node.material_override=coating
 d.add_child(node)
 var edge=d.material("524440",.48,.41)
 var length=Vector2(half,RISE).length()
 for side in [-1,1]:
  var at=mid+axis*half*.5*side+Vector3.UP*((top+high)*.5)+front*.074
  d.box(at,Vector3(length+.093,.136,.324),edge,yaw,Color.WHITE,0.,-side*atan2(RISE,half))
 var street=d.height(mid.x,mid.z)
 var plate=mid-axis*(half-1.153)+front*1.398+Vector3.UP*(street+2.271)
 d.box(plate-front*.062-Vector3.UP*1.01,Vector3(.059,2.284,.06),edge,yaw)
 d.box(plate,Vector3(1.196,.244,.088),d.material("654034",.69),yaw)
 var text=Label3D.new()
 text.text="Plac Węgierski"
 text.font_size=72
 text.pixel_size=.145/72.
 text.outline_size=0
 text.position=plate+front*.052
 text.rotation.y=yaw
 text.visibility_range_end=42.
 d.add_child(text)
 if OS.get_cmdline_user_args().has("--inspect") or OS.get_cmdline_user_args().has("--spot660"):
  print("TW_47_FINISH ",JSON.stringify([width,low,high,top,length,node.mesh.get_faces().size()]))
