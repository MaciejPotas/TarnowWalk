shader_type spatial;
uniform float water=0.;
varying vec3 wp;
float hash21(vec2 a) {
    vec3 b=fract(a.xyx*vec3(.1031,.103,.0973));
    b+=dot(b,b.yzx+33.33);
    return fract((b.x+b.y)*b.z);
}
float noise2d(vec2 p) {
    vec2 i=floor(p),f=fract(p);
    f=f*f*(3.-2.*f);
    return mix(mix(hash21(i),hash21(i+vec2(1.,0.)),f.x),
               mix(hash21(i+vec2(0.,1.)),hash21(i+vec2(1.)),f.x),f.y);
}
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
    vec2 p=wp.xz;
    float pixel=max(length(dFdx(p)),length(dFdy(p)));
    float detail=1.-smoothstep(.006,.036,pixel);
    float grit=(noise2d(p*32.)-.5)*detail;
    float pool=.67*noise2d(p*.61)+.33*noise2d(p*2.7);
    float film=water*smoothstep(.19,.75,pool+grit*.12);
    float height=noise2d(p*6.)*.002+grit*.0011;
    vec3 dx=dFdx(wp),dy=dFdy(wp);
    vec3 n=normalize(cross(dx,dy));
    vec3 bump=(dFdx(height)*cross(dy,n)+dFdy(height)*cross(n,dx))/max(.000001,length(cross(dx,dy)));
    NORMAL=normalize(NORMAL-mat3(VIEW_MATRIX)*bump*(1.-.86*film));
    ALBEDO=pow(max(COLOR.rgb,vec3(.01)),vec3(2.2))*(1.+grit*.38-film*.36);
    ROUGHNESS=mix(.83,.19,film)+grit*.075;
    SPECULAR=.31+film*.24;
}
