shader_type spatial;
render_mode depth_draw_never, shadows_disabled;
uniform sampler2D shelter : filter_nearest,repeat_disable;
uniform bool legacy_shelter=true;
uniform float cover=.4;
uniform bool square_detail=false;
uniform bool rail_only=false;
uniform bool walkway=false;
uniform bool square_contacts=false;
uniform sampler2D old_tracks : filter_linear_mipmap,repeat_disable,hint_default_black;
uniform sampler2D prints : filter_linear,repeat_disable,hint_default_black;
uniform vec3 print_center=vec3(0.);
uniform float print_span=10.;
varying vec3 wp;
varying vec3 wn;
void vertex(){
    // Underlying slabs and setts sit at grades .082 and .091. The .095
    // kerb used to cut through their snow. Join the layers above its lip.
    float lift=.011;
    if(square_detail && !walkway){lift=rail_only?.015:.024;}
    VERTEX+=NORMAL*lift;
    wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    wn=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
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
    // Stonework spans the district. Confine the extra layer to the palace
    // footpath facing the tram.
    vec2 facade=p-vec2(-.5,6.17);
    vec2 pavement=vec2(dot(facade,vec2(.908136,-.418674)),dot(facade,vec2(-.418674,-.908136)));
    if(walkway && (abs(pavement.x-21.)>21. || abs(pavement.y-10.)>10.))discard;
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
    float compression=0.;
    float contact=0.;
    float bank=0.;
    float plaza=0.;
    // Separate material on the cobbled tram strip. The snow layer there
    // must taper to zero, not extend along the rest of the wet paving.
    float spread=rail_only?0.:1.;
    if(square_detail){
        vec2 delta=p-vec2(27.983,-18.802);
        vec2 q=vec2(dot(delta,vec2(.89879,-.43837)),dot(delta,vec2(.43837,.89879)));
        vec2 map_uv=(q+vec2(16.,10.))/vec2(24.,12.);
        float grade=wp.y-dot(p,vec2(.014596,-.026497));
        vec2 edge=min(map_uv,1.-map_uv)*vec2(24.,12.);
        plaza=smoothstep(.02,1.15,min(edge.x,edge.y))*(1.-smoothstep(.08,.30,abs(grade-.096)));
        vec2 map_dx=dFdx(map_uv),map_dy=dFdy(map_uv);
        if(plaza>.001){
            float imprint=textureGrad(old_tracks,map_uv,map_dx,map_dy).r;
            compression=smoothstep(.014,.67,imprint)*plaza;
            // Snow displaced to the lip of an impression catches skylight.
            float rim=textureGrad(old_tracks,map_uv+vec2(.0016,.0023),map_dx,map_dy).r;
            bank=.62*max(0.,rim-imprint)*plaza;
            // Box centers measured in the two soil meshes, not in camera space.
            vec2 box=abs(vec2(abs(q.x)-3.5,q.y+1.723)) - vec2(.893,.423);
            float planter=length(max(box,vec2(0.)));
            float car=length(max(abs(q)-vec2(4.49,.96),vec2(0.)));
            contact=plaza*max(.60*(1.-smoothstep(0.,.39,planter)),.72*(1.-smoothstep(0.,1.16,car)));
            float edge_noise=.29*(ridge-.5)+.52*(broad-.5)+.11*crust;
            float width=mix(2.42,1.65,smoothstep(3.65,5.67,abs(q.x)));
            float border=q.y+width+edge_noise;
            float cap=1.-smoothstep(.055,.60,planter+edge_noise*.38);
            float fringe=1.-smoothstep(-.25,.04,abs(border)-.22);
            bank+=plaza*max(fringe*.85,cap);
            // Show bare stone along the cleared walkway between the drifts.
            float snow=1.-smoothstep(-.10,.21,border);
            snow=max(snow,cap)*(smoothstep(.08,.49,car));
            spread=mix(spread,snow,plaza);
            relief+=1.38*bank-1.8*compression+.34*crust;
            // Diffuse penumbra cast away from the lamps by the two planters.
            vec2 behind=abs(vec2(abs(q.x-.18)-3.5,q.y+1.99))-vec2(.87,.41);
            float shade=1.-smoothstep(.0,.50,length(max(behind,vec2(0.))));
            contact=max(contact,.38*plaza*shade);
            if(walkway){spread=1.;}
        }
    }
    vec3 n=normalize(cross(dFdx(wp),dFdy(wp)));
    vec3 grad=dFdx(relief)*cross(dFdy(wp),n)+dFdy(relief)*cross(n,dFdx(wp));
    NORMAL=normalize(NORMAL-(mat3(VIEW_MATRIX)*grad)*near_detail*.015/max(.000001,length(cross(dFdx(wp),dFdy(wp)))));
    ALBEDO=mix(vec3(.39,.46,.58),vec3(.94,.955,.98),clamp(patch+.12*crust,.0,1.));
    ROUGHNESS=.92-.24*frost;
    SPECULAR=.28+.13*frost;
    ALPHA=opacity*min(.98,cover*1.12);
    if(square_detail){
        ALBEDO=mix(ALBEDO,vec3(.76,.81,.97),.33*plaza);
        ALBEDO*=1.+plaza*(.30*crust+.15*(ridge-.5));
        ALBEDO*=(1.-contact)*(1.-.53*compression)*(1.+.17*bank);
        ROUGHNESS=mix(ROUGHNESS,.57,compression);
        ALPHA=mix(ALPHA,min(.99,ALPHA+.12+.11*bank),plaza)*spread*(1.-.13*compression);
    }
    vec3 local=wp-print_center;
    vec2 uv=local.xz/print_span+vec2(.5);
    if(walkway){
        float zone=1.-smoothstep(17.,21.,abs(pavement.x-21.));
        zone*=1.-smoothstep(8.,10.,abs(pavement.y-10.));
        ALPHA*=zone;
    }
    // The lantern spans three different meshes. Share the occlusion term
    // on all of them so it continues from the footpath across the kerb.
    if(square_contacts && abs(pavement.x-21.)<21. && abs(pavement.y-6.)<7. && wp.y<1.6){
        float wall=1.-smoothstep(.0,1.5,abs(pavement.y));
        float lamp=1.-smoothstep(.0,.57,length(p-vec2(23.4,-7.5)));
        float bins=min(distance(p,vec2(15.194,-9.937)),distance(p,vec2(17.162,-5.751)));
        float base=1.-smoothstep(.10,.59,bins);
        vec2 foot=p-vec2(17.162,-5.751);
        vec2 far_foot=p-vec2(15.194,-9.937);
        float penumbra=min(length(foot-vec2(-.87,.245)*clamp(dot(foot,vec2(-1.,.28)),0.,1.4)),
                           length(far_foot-vec2(-.94,-.28)*clamp(dot(far_foot,vec2(-1.,-.3)),0.,1.65)));
        float bin_cast=(1.-smoothstep(.0,.44,penumbra))*(1.-smoothstep(.2,1.9,bins));
        float shade=max(.78*max(lamp,base),.41*bin_cast);
        ALBEDO*=1.-max(.49*wall,shade);
        ROUGHNESS=mix(ROUGHNESS,.76,shade);
    }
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
