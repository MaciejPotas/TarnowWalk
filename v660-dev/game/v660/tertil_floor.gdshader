shader_type spatial;
render_mode cull_disabled;
uniform sampler2D powder : filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool winter=true;
float hash2(vec2 cell){
 return fract(sin(dot(cell,vec2(17.16,42.753)))*534.113);
}
void fragment(){
 vec4 fleck=texture(powder,UV/1.82);
 vec4 cloud=texture(powder,UV/6.78);
 float run=abs(UV.y-.18);
 float gutter=1.-smoothstep(.137,.151,run);
 float band=1.-smoothstep(.039,.051,abs(run-1.742));
 vec2 module=vec2(.397,.558);
 if(gutter>.5)module=vec2(.097,.098);
 vec2 tile=(UV-vec2(0.,.131))/module;
 tile.y+=.5*mod(floor(tile.x),2.);
 vec2 fw=max(fwidth(UV)/module,vec2(.0001));
 vec2 local=fract(tile);
 vec2 dist=min(local,1.-local);
 vec2 cut=smoothstep(.001/module-fw,.004/module+fw,dist);
 float groove=(1.-min(cut.x,cut.y))*(1.-smoothstep(.09,.56,max(fw.x,fw.y)));
 vec3 granite=mix(vec3(.32,.288,.269),vec3(.445,.428,.404),hash2(floor(tile)));
 granite=mix(granite,vec3(.135,.119,.114)*(.64+.55*hash2(floor(tile))),max(gutter,band));
 granite*=(.66+.36*fleck.a+.31*cloud.b)*(1.-.52*groove);
 float open_air=smoothstep(.45,2.4,UV.x)*(1.-smoothstep(31.,33.17,UV.x))*smoothstep(-2.,-1.4,UV.y);
 float frost=winter?smoothstep(.47,.86,.37*cloud.a+.23*fleck.b+.12*groove+.17*smoothstep(.75,2.,run))*open_air:0.;
 ALBEDO=mix(granite,vec3(.69,.75,.81)*(.83+.25*fleck.b),frost);
 ROUGHNESS=mix(.6+.25*fleck.a,.91,frost);
 vec3 slope=vec3(local.x-.5,0.,local.y-.5)*(.21+.26*gutter)*groove;
 NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*mat3(MODEL_MATRIX)*slope*(1.-frost));
}
