shader_type spatial;
render_mode depth_draw_never, shadows_disabled;
uniform sampler2D shelter : filter_nearest,repeat_disable;
uniform bool legacy_shelter=true;
uniform float cover=.4;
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
    float frost=drift(p*25.);
    float patch=.44*broad+.32*ridge+.24*frost;
    float opacity=smoothstep(.03,.70,patch+.37*cover)*smoothstep(.40,.87,wn.y);
    float near_detail=1.-smoothstep(4.,24.,length(wp-CAMERA_POSITION_WORLD));
    vec3 n=normalize(cross(dFdx(wp),dFdy(wp)));
    vec3 grad=dFdx(patch)*cross(dFdy(wp),n)+dFdy(patch)*cross(n,dFdx(wp));
    NORMAL=normalize(NORMAL-(mat3(VIEW_MATRIX)*grad)*near_detail*.004/max(.000001,length(cross(dFdx(wp),dFdy(wp)))));
    ALBEDO=mix(vec3(.42,.49,.59),vec3(.92,.93,.95),patch);
    ROUGHNESS=.96-.29*frost;
    ALPHA=opacity*min(.98,cover*1.12);
}
