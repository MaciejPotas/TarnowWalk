shader_type spatial;
render_mode cull_disabled;
uniform sampler2D powder:filter_linear_mipmap_anisotropic,repeat_enable;
uniform bool shell=false;
varying vec3 world;
varying vec3 nw;
void vertex(){
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 nw=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
 vec2 delta=world.xz-vec2(-151.085,-113.642);
 vec2 p=vec2(dot(delta,vec2(.728,.685)),dot(delta,vec2(-.685,.728)));
 vec2 horizontal=nw.xz;
 vec2 tangent=length(horizontal)>.27 ? normalize(vec2(horizontal.y,-horizontal.x)) : vec2(.728,.685);
 vec2 uv=vec2(dot(tangent,world.xz),abs(nw.y)>.9?world.z:world.y);
 vec4 rock=texture(powder,uv/1.82);
 vec4 micro=texture(powder,uv*.996);
 vec2 dims=vec2(.274,.093);
 vec2 scaled=(uv+(micro.xy-.5)*.0034)/dims;
 float row=floor(scaled.y);
 scaled.x+=mod(row,2.)*.5;
 vec2 key=floor(scaled);
 float tone=fract(sin(dot(mod(key,vec2(89.,197.)),vec2(51.301,83.228)))*19817.);
 vec2 border=(.5-abs(fract(scaled)-.5))*dims;
 vec2 aa=clamp(fwidth(uv),vec2(.0001),vec2(.12));
 vec2 tile=smoothstep(vec2(.0028)-aa*.51,vec2(.0092)+aa*.51,border);
 float joint=mix(tile.x*tile.y,.851,smoothstep(.02,.076,max(aa.x,aa.y)));
 float dark=1.-.49*step(.91,tone);
 vec3 fired=mix(vec3(.087,.049,.043),vec3(.314,.108,.073),tone)*dark;
 vec3 stone=fired*(.6+.47*rock.a+.27*micro.a);
 ALBEDO=mix(vec3(.389,.303,.234)*(.72+.47*rock.a),stone,joint);
 ROUGHNESS=.828+.102*micro.r;
 SPECULAR=.223;
}