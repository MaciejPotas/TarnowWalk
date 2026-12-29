shader_type spatial;
render_mode cull_disabled;
uniform sampler2D bump : filter_linear_mipmap_anisotropic, repeat_enable;
varying vec2 world;
void vertex(){world=VERTEX.xz;}
void fragment(){
 vec2 flow=normalize(vec2(smoothstep(220.,298.,world.x)+.05,-smoothstep(215.,340.,world.y)-.07));
 vec2 a=texture(bump,world/2.5+flow*TIME*.152).xy-.5;
 vec2 b=texture(bump,world/6.6+flow*TIME*.078).yx-.5;
 vec2 n=a*.096+b*.147;
 NORMAL=normalize(mat3(VIEW_MATRIX)*vec3(n.x,1.,n.y));
 ALBEDO=vec3(.028,.073,.069)*(.87+1.6*length(n));
 ROUGHNESS=.14+.08*length(a);
 SPECULAR=.43;
}