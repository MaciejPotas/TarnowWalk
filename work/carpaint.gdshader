shader_type spatial;
render_mode cull_disabled;
instance uniform vec4 paint : source_color = vec4(.32,.39,.45,1.);
uniform vec4 original : source_color;
void fragment(){
    float body=1.-smoothstep(.013,.05,length(COLOR.rgb-original.rgb));
    vec3 surface=mix(COLOR.rgb,paint.rgb,body);
    ALBEDO=surface;METALLIC=.34*body;ROUGHNESS=mix(.55,.245,body);CLEARCOAT=body*.76;CLEARCOAT_ROUGHNESS=.23;
}
