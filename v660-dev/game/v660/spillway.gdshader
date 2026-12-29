shader_type spatial;
varying vec3 world_p;
void vertex(){
 world_p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 vec2 p=world_p.xz;
 float drift=dot(p,vec2(.3325,.9431));
 float ripples=sin(drift*35.-TIME*12.+.8*sin(p.x*13.+TIME*2.5));
 float turbulence=.5+.5*cos(p.x*28.+p.y*6.-TIME*4.3+ripples);
 vec3 aqua=mix(vec3(.015,.178,.187),vec3(.024,.394,.267),.48+.38*sin(drift+TIME*.53));
 NORMAL=normalize(NORMAL+.092*vec3(ripples,.46,turbulence));
 ALBEDO=aqua+.081*turbulence;
 EMISSION=aqua*(.839+.421*ripples+.261*turbulence);
 ROUGHNESS=.121;
 SPECULAR=.73;
}
