shader_type spatial;
render_mode depth_draw_never, shadows_disabled;
uniform sampler2D shelter : filter_nearest,repeat_disable;
uniform bool legacy_shelter=true;
uniform float cover=.4;
uniform sampler2D prints : filter_linear,repeat_disable,hint_default_black;
uniform vec3 print_center=vec3(0.);
uniform float print_span=10.;
varying vec3 wp;
varying vec3 wn;
void vertex(){VERTEX+=NORMAL*.011;wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;wn=normalize(MODEL_NORMAL_MATRIX*NORMAL);}
float grain(vec2 a){
    vec3 b=fract(a.xyx*vec3(.1031,.1030,.0973));
    b+=dot(b,b.yzx+33.33);
    return fract((b.x+b.y)*b.z);
}
float drift(vec2 p){
    vec2 i=floor(p),f=fract(p);
    f=f*f*(3.-2.*f);
    return mix(mix(grain(i),grain(i+vec2(1.,0.)),f.x),
        mix(grain(i+vec2(0.,1.)),grain(i+vec2(1.)),f.x),f.y);
}
void fragment(){
    float h=texture(shelter,(wp.xz+vec2(180.,250.))/vec2(512.,384.)).r*80.-10.;
    if(wn.y<.40 || (legacy_shelter && wp.x> -179. && h>wp.y+1.6))discard;
    vec2 p=wp.xz;
    float broad=drift(p*.49+drift(p*.22)*1.6);
    float ridge=drift(p*vec2(4.1,1.3)+broad);
    // Attenuate detail below one screen pixel before taking height derivatives.
    float pixel=max(length(dFdx(p)),length(dFdy(p)));
    float frost=mix(drift(p*25.),.5,smoothstep(.009,.042,pixel));
    ridge=mix(ridge,.5,smoothstep(.058,.30,pixel));
    float patch=.44*broad+.32*ridge+.24*frost;
    float opacity=smoothstep(.03,.70,patch+.37*cover)*smoothstep(.40,.87,wn.y);
    float near_detail=1.-smoothstep(4.,24.,length(wp-CAMERA_POSITION_WORLD));
    float crust=(drift(p*7.8+ridge)-.5)*(1.-smoothstep(.026,.13,pixel));
    float relief=.55*broad+.29*ridge+.09*frost+.15*crust;
    vec3 n=normalize(cross(dFdx(wp),dFdy(wp)));
    vec3 grad=dFdx(relief)*cross(dFdy(wp),n)+dFdy(relief)*cross(n,dFdx(wp));
    NORMAL=normalize(NORMAL-(mat3(VIEW_MATRIX)*grad)*near_detail*.015/max(.000001,length(cross(dFdx(wp),dFdy(wp)))));
    ALBEDO=mix(vec3(.39,.46,.58),vec3(.94,.955,.98),clamp(patch+.12*crust,.0,1.));
    ROUGHNESS=.92-.24*frost;
    SPECULAR=.28+.13*frost;
    ALPHA=opacity*min(.98,cover*1.12);
    vec3 local=wp-print_center;
    vec2 uv=local.xz/print_span+vec2(.5);
    if(legacy_shelter && abs(local.y)<.8 && max(abs(local.x),abs(local.z))<print_span*.5){
        float depth=texture(prints,uv).r;
        vec2 texel=vec2(1./512.,0.);
        float edge=texture(prints,uv+texel.xy).r-texture(prints,uv-texel.xy).r;
        float slope=texture(prints,uv+texel.yx).r-texture(prints,uv-texel.yx).r;
        NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*vec3(edge,0.,slope)*.21);
        ALBEDO*=1.-.39*depth;
        ROUGHNESS=mix(ROUGHNESS,.54,depth);
        ALPHA*=1.-.24*depth;
    }
}
