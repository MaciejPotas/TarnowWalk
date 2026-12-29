shader_type spatial;
render_mode blend_mix,cull_back,depth_draw_never;
uniform sampler2D powder:filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 world_p;
void vertex(){world_p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 vec4 dust=texture(powder,(world_p.xy+world_p.zy*.384)*.56);
 float fresnel=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),2.23);
 vec3 ray=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
 float sky=smoothstep(.03,.46,ray.y);
 float pavement=1.-smoothstep(-.47,-.127,ray.y);
 vec3 hue=mix(vec3(.029,.049,.079),vec3(.218,.352,.509),sky);
 ALBEDO=hue;
 EMISSION=hue*.042+pavement*vec3(.038,.042,.049);
 SPECULAR=.94;
 METALLIC=.44;
 ROUGHNESS=.017+.038*dust.a;
 ALPHA=.391+.471*fresnel+.084*sky+.047*dust.a;
}
