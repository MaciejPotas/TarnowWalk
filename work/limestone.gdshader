shader_type spatial;
uniform sampler2D limestone : source_color, filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform vec3 tint : source_color;
uniform float base_roughness;
uniform bool relief_pass=false;
uniform float dusk_shadow=0.;
uniform sampler2D micro_map : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D visibility_map : filter_linear_mipmap, repeat_disable, hint_default_black;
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
    if(relief_pass){
        // The two bench runs are exposed. The centre, including the
        // entire wheel shadow, keeps the original limestone response.
        float open=max(smoothstep(5.7,8.35,q.x),smoothstep(12.1,15.3,-q.x));
        float tip=max(smoothstep(21.3,24.5,q.x),smoothstep(30.,33.8,-q.x));
        vec3 powder=texture(micro_map,world/2.8).rgb-.5;
        float drift=dot(powder,vec3(.94,.59,.22));
        float crust=open*mix(clamp(.75+drift,.32,.94),.986,tip);
        vec2 uv=(world+vec2(.0,32.))/vec2(50.,40.);
        float shade=texture(visibility_map,uv).r;
        vec3 daylight=vec3(.801,.849,.95)*(1.+.26*drift)*(1.-.69*shade);
        ALBEDO=mix(ALBEDO,daylight,crust);
        ROUGHNESS=mix(ROUGHNESS,.87,crust);
        SPECULAR=mix(SPECULAR,.24,crust);
        EMISSION+=vec3(.135,.142,.156)*daylight*crust*dusk_shadow;
    }
}
