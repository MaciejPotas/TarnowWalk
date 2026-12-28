shader_type spatial;
uniform sampler2D cobbles: source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float evening=0.;
varying vec3 world_pos;
void vertex(){world_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
    vec3 stone=texture(cobbles,UV).rgb;
    vec2 p=world_pos.xz-vec2(27.983,-18.802);
    vec2 tram=vec2(dot(p,vec2(.89879,-.43837)),dot(p,vec2(.43837,.89879)));
    float contact=1.-smoothstep(.0,.97,length(max(abs(tram)-vec2(4.44,.95),vec2(0.))));
    float slab=dot(stone,vec3(.21,.72,.07));
    float low=sin(tram.x*1.64+.9*sin(tram.y*2.7))*.5+sin(tram.y*4.38+tram.x*.48)*.24;
    float film=smoothstep(-.46,.65,low+.55-1.6*slab);
    float elevation=slab*.008*(1.-film*.78);
    vec3 dx=dFdx(world_pos),dy=dFdy(world_pos);
    vec3 n=normalize(cross(dx,dy));
    vec3 grad=dFdx(elevation)*cross(dy,n)+dFdy(elevation)*cross(n,dx);
    NORMAL=normalize(NORMAL-mat3(VIEW_MATRIX)*grad/max(.000001,length(cross(dx,dy))));
    ALBEDO=stone*(.79-.28*film)*(1.-.7*contact);
    ROUGHNESS=mix(.53,.19,film);
    SPECULAR=.41+.13*film;
    // A soft spill immediately below the cafe, independent of screen-space reflections.
    float spill=exp(-1.6*abs(abs(tram.y)-1.12))*(1.-smoothstep(3.,4.5,abs(tram.x)));
    EMISSION=vec3(.075,.035,.01)*spill*evening*(.5+film)*(1.-contact);
}
