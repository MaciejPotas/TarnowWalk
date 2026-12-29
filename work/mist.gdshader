shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled, fog_disabled;
uniform float strength=0.;
uniform float haze=0.;
varying float distance_m;
void vertex(){
    // Vertices in a quad share the lamp's real center. Expand in view space.
    vec3 v=(MODELVIEW_MATRIX*vec4(VERTEX,1.)).xyz;
    distance_m=length(v);
    float radius=1.35+1.23*haze;
    // Pull the centre along its own sightline to clear the opaque glass.
    // A view-Z offset alone displaces a nearby halo off the side of its lamp.
    v*=1.-min(.10,.33/max(distance_m,.001));
    v.xy+=(2.*UV-1.)*radius;
    POSITION=PROJECTION_MATRIX*vec4(v,1.);
}
void fragment(){
    vec2 p=UV*2.-1.;
    float r=length(p);
    float envelope=1.-smoothstep(.58,1.,r);
    float core=exp(-r*r*(220.+haze*260.));
    float mist=exp(-r*4.6)*(.14+.32*haze);
    float fade=smoothstep(.45,2.,distance_m)*(1.-smoothstep(42.,105.,distance_m));
    ALBEDO=mix(vec3(1.,.51,.21),vec3(1.,.86,.64),core);
    ALPHA=strength*fade*envelope*(.86*core+mist);
}
