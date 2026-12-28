shader_type spatial;
uniform sampler2D limestone : source_color, filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform vec3 tint : source_color;
uniform float base_roughness;
varying vec2 world;
void vertex(){
    world=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
void fragment(){
    vec2 p=world-vec2(27.983,-18.802);
    vec2 q=vec2(dot(p,vec2(.89801,-.43996)),dot(p,vec2(.43996,.89801)));
    // Surface 2 is a separate limestone border that passes directly under
    // the floor of the carriage. Its continuous strip extends beyond both
    // ends. Keep the exposed stone clear of the underfloor shadow.
    vec2 overhang=vec2(4.49,.99)-abs(q);
    float cover=smoothstep(-.18,.54,overhang.x)*smoothstep(-.12,.46,overhang.y);
    float wheel=1.-smoothstep(.17,.61,abs(abs(q.x)-1.356));
    vec3 stone=texture(limestone,UV).rgb*tint;
    vec3 ambient=mix(vec3(.027,.043,.066),vec3(.012,.018,.028),wheel);
    if(OUTPUT_IS_SRGB)ambient=pow(ambient,vec3(.5));
    ALBEDO=stone*mix(vec3(1.),ambient,cover);
    SPECULAR=mix(.5,.057,cover);
    ROUGHNESS=mix(base_roughness,.87,cover);
}
