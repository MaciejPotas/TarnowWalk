shader_type spatial;
render_mode cull_disabled;
uniform vec3 paint:source_color;
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 if(world.z> -119.2 || world.x< -155.11 && world.z> -130.12)discard;
 ALBEDO=paint;
 ROUGHNESS=.674;
}