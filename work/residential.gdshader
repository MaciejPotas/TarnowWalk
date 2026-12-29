shader_type spatial;
uniform float night=0.;
uniform float occupancy=.65;
void fragment(){
    ALBEDO=pow(COLOR.rgb,vec3(2.2));
    ROUGHNESS=.85;
    if(UV2.x>.5){
        float seed=UV2.y;
        float on=night*step(seed,occupancy);
        float curtain=smoothstep(.33,.51,abs(UV.x-.5));
        float shade=1.-.37*curtain-.27*UV.y;
        vec3 light=mix(vec3(1.,.51,.19),vec3(1.,.82,.54),fract(seed*32.));
        EMISSION=light*on*shade*(.58+.88*fract(seed*9.));
        ROUGHNESS=.32;
    }
}
