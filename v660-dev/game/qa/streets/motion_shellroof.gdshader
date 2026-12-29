shader_type spatial;
render_mode cull_disabled;
uniform sampler2D powder:filter_linear_mipmap_anisotropic,repeat_enable;
uniform bool winter=true;
varying vec3 world;
varying vec3 norm;
void vertex(){
 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 norm=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
 vec2 delta=world.xz-vec2(-151.085,-113.642);
 vec2 p=vec2(dot(delta,vec2(.728,.685)),dot(delta,vec2(-.685,.728)));
 if(p.x< -.987 && p.x> -6.68 && p.y> -3.87)discard;
 vec2 across=normalize(vec2(.0001+norm.z,-norm.x));
 vec2 uv=vec2(dot(world.xz,across)*4.66,world.y*3.86);
 float ridge=.876-.143*cos(TAU*fract(uv.x));
 float row=.737+.263*smoothstep(.0,.143,fract(uv.y));
 float peak=mix(row*ridge,.839,smoothstep(.11,.68,length(fwidth(uv))));
 float age=texture(powder,world.xz/4.7).a;
 float cover=winter?smoothstep(.45,.87,abs(norm.y)*.87+age*.24):0.;
 ALBEDO=mix(vec3(.528,.139,.043)*peak*(.646+.588*age),vec3(.721,.766,.834),cover);
 ROUGHNESS=.76+.162*age;
}