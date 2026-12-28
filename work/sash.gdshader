shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D square_view : filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec2 light_state = vec2(0.);
varying vec3 world;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}

// Same two surveyed silhouettes as the room shader. Both narrow lower
// sashes and the top light see the square at the same world coordinates.
vec4 scene_layer(vec3 r,float plane,float half_index){
    vec2 axis=vec2(.908136,-.418674);
    vec2 normal=vec2(axis.y,-axis.x);
    vec2 delta=world.xz-vec2(-.5,6.17);
    float forward=dot(r.xz,normal);
    float t=(plane-dot(delta,normal))/max(.05,forward);
    vec2 p=vec2(dot(delta+t*r.xz,axis)+32.,world.y+t*r.y)/vec2(128.,32.);
    vec2 margin=min(p,1.-p);
    float cover=smoothstep(.04,.31,forward)*smoothstep(0.,.04,min(margin.x,margin.y));
    return texture(square_view,vec2(p.x,.5*(p.y+half_index)),.65)*cover;
}

void fragment(){
    vec3 n=vec3(-.418674,0.,-.908136);
    vec3 eye=normalize(CAMERA_POSITION_WORLD-world);
    vec3 ray=reflect(-eye,n);
    float f=clamp(dot(n,eye),.0,1.);
    float exposure=light_state.x;
    float night=light_state.y;
    vec3 exterior=mix(vec3(.096,.128,.156),vec3(.39,.54,.79),smoothstep(-.19,.47,ray.y));
    exterior*=1.-night*.78;
    vec4 far_layer=scene_layer(ray,32.,0.);
    vec4 tram=scene_layer(ray,11.9,1.);
    exterior=mix(exterior,exterior*(1.-far_layer.a)+far_layer.rgb,exposure);
    exterior=mix(exterior,exterior*(1.-tram.a)+tram.rgb,exposure);
    float alignment=dot(ray,normalize(vec3(22.85,3.764,-7.5)-world));
    exterior+=exposure*vec3(1.,.51,.19)*(.35*exp(51.*(alignment-1.))+4.*exp(1750.*(alignment-1.)));
    // A recessed, closed venetian blind. Filter the slats down to their
    // average radiance before they fall below a pixel.
    vec3 hit=world-.112*eye/max(.08,f);
    float s=dot(hit.xz-vec2(-.5,6.17),vec2(.908136,-.418674));
    float line=hit.y*22.4;
    float w=max(.001,fwidth(line));
    float fold=cos(line*6.2831853)*(1.-smoothstep(.15,.83,w));
    float weave=.85+.15*cos(7.5*s+2.1);
    float cord=abs(abs(s-18.49)-.378);
    float pitch=max(.003,fwidth(s));
    float thread=1.-smoothstep(.002,.003+pitch,cord);
    vec3 blind=mix(vec3(.085,.108,.14),vec3(.196,.118,.069),exposure*.68);
    blind*=weave*(.77+.22*fold)*(1.-thread*min(.58,.006/pitch));
    float edge=min(min(UV.x,1.-UV.x)*.5,min(UV.y,1.-UV.y));
    float shadow=mix(.43,1.,smoothstep(.0,.064,edge));
    float fresnel=.245+.48*pow(1.-f,3.);
    vec3 col=(blind*(1.-night*.65)+exterior*fresnel)*shadow*(.36+.44*UV.y);
    ALBEDO=OUTPUT_IS_SRGB?pow(max(col,vec3(.0001)),vec3(.49)):col;
}
