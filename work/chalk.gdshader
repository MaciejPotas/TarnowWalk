shader_type spatial;
render_mode cull_back;
uniform sampler2D ink : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float lamps;
void fragment(){
    vec2 f=UV*vec2(512.,640.);
    vec2 edge=min(UV,vec2(1.)-UV);
    vec4 mark=texture(ink,UV);
    float grain=fract(52.982*fract(dot(floor(f),vec2(.06711,.005837))));
    float crisp=1.-smoothstep(.6,2.,length(fwidth(f)));
    float abrasion=.91+.025*sin(f.y*.179+sin(f.x*.016))+.026*cos(f.y*.064-f.x*.003)+.31*crisp*(grain-.5);
    float shade=smoothstep(.0,.08,min(edge.x,edge.y));
    vec3 slate=vec3(.017,.029,.035)*(.69+.31*shade)*abrasion;
    vec3 stroke=mark.rgb*clamp(abrasion,.61,.99);
    ALBEDO=mix(OUTPUT_IS_SRGB?sqrt(slate):slate,stroke,mark.a);
    EMISSION=ALBEDO*vec3(.48,.399,.314)*lamps*(.73+.27*shade);
    ROUGHNESS=.89;
    SPECULAR=.15;
}
