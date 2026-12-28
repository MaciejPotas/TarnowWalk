shader_type spatial;
render_mode blend_mix,cull_back,depth_draw_never;
uniform sampler2D powder:filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 world_p;
void vertex(){world_p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec4 dust=texture(powder,(world_p.xy+world_p.zy*.384)*.56);
 float fresnel=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),2.77);
 vec3 ray=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
 float sky=smoothstep(.03,.46,ray.y);
 float pavement=1.-smoothstep(-.47,-.127,ray.y);
 vec3 hue=mix(vec3(.029,.049,.079),vec3(.218,.352,.509),sky);
 ALBEDO=hue;
 EMISSION=hue*.205+pavement*vec3(.128,.152,.173);
 SPECULAR=.855;
 METALLIC=.29;
 ROUGHNESS=.024+.071*dust.a;
 ALPHA=.271+.51*fresnel+.13*sky+.088*dust.a;
}