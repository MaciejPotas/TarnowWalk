shader_type spatial;
render_mode cull_disabled,blend_mix,depth_draw_never;
varying float t;
varying float phase;
void vertex(){
 t=VERTEX.y+.5;
 phase=TIME*1.711+length(vec2(float(INSTANCE_ID%5)-2.,float(INSTANCE_ID/5)-2.))*1.243;
 float h=1.722+1.133*sin(phase)+.129*cos(phase*3.1);
 VERTEX.xz*=.716+1.472*t*t+.117*sin(phase*4.+t*55.);
 VERTEX.xz+=.033*t*t*vec2(sin(phase*3.9+t*8.),cos(phase*2.+t*8.6));
 VERTEX.y=t*h;
}
void fragment(){
 float surge=.5+.5*cos(t*116.-TIME*21.);
 vec3 tone=mix(vec3(.026,.359,.541),vec3(.371,.752,.608),.5+.5*sin(phase*.37));
 ALBEDO=mix(tone,vec3(.862,.9,.921),t*.6+.22*surge);
 EMISSION=tone*(.91-.77*t);
 ALPHA=(.64+.348*surge)*(1.-smoothstep(.72,1.,t));
 ROUGHNESS=.126;
}