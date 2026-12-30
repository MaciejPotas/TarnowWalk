shader_type spatial;
render_mode cull_disabled;
uniform sampler2D powder : filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 clay : source_color = vec3(.52,.263,.20);
uniform bool winter=true;
uniform bool profiled=true;
uniform bool standing_seam=false;
uniform vec2 sheet_size=vec2(.523,0.);
varying vec3 world_p;
varying vec3 up;
varying vec2 tile;
void vertex(){
 world_p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 up=normalize(MODEL_NORMAL_MATRIX*NORMAL);
 vec3 across=vec3(1.,0.,0.);
 if(length(up.xz)>.01)across=normalize(vec3(up.z,0.,-up.x));
 tile=vec2(dot(world_p,across),dot(world_p,cross(across,up)))/vec2(.208,.32);
}
void fragment(){
 vec4 age=texture(powder,world_p.xz/7.1);
 vec2 fw=fwidth(tile);
 float mask=profiled?1.-smoothstep(.31,.78,max(fw.x,fw.y)):0.;
 vec2 uv=fract(tile);
 float row=smoothstep(.01,.14,uv.y)*(1.-smoothstep(.94,1.,uv.y));
 float barrel=.5-.5*cos(6.283185*uv.x);
 float fold=0.;
 if(standing_seam){
  float t=tile.x*.208/sheet_size.x;
  float aa=max(.002,fw.x*.208/sheet_size.x);
  float q=fract(t+.5)-.5;
  mask=1.-smoothstep(.15,.55,aa);
  fold=(1.-smoothstep(.026-aa,.026+aa,abs(q)))*mask;
  row=1.;
  if(sheet_size.y>0.){
   float dist=abs(fract(tile.y*.32/sheet_size.y+.5)-.5);
   float dy=max(.002,fw.y*.32/sheet_size.y);
   float join=(1.-smoothstep(.017-dy,.017+dy,dist))*(1.-smoothstep(.15,.55,dy));
   row-=.51*join;
  }
  barrel=1.-fold;
 }
 float shade=mix(.88,.53+.26*row+.22*barrel,mask);
 vec3 tile_color=clay*1.29*(.674+.531*age.b+.308*age.a)*shade;
 float frost=smoothstep(.43,.91,abs(up.y));
 float cover=winter?smoothstep(.518,.82,.427*age.a+.186*age.b+.523*frost+.067*(1.-row)*mask):0.;
 ALBEDO=mix(tile_color,vec3(.69,.748,.841)*(.81+.2*age.b),cover);
 ROUGHNESS=mix(.598+.203*age.b,.91,cover);
 vec3 across=normalize(vec3(up.z+.00001,0.,-up.x));
 vec3 slope=across*sin(6.283185*uv.x)*.243+cross(up,across)*.145*(1.-row);
 if(standing_seam)slope=across*fold*.43;
 NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*slope*mask*(1.-cover));
}
