shader_type spatial;
render_mode cull_disabled;
uniform sampler2D stone_map : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool palace=true;
uniform bool moulding=false;
uniform bool pale_stone=false;
uniform float arch_light=0.;
uniform float twilight=0.;
varying vec3 world_pos;
uniform bool relief_pass=false;
uniform sampler2D visibility_map : filter_linear_mipmap,repeat_disable,hint_default_black;
uniform sampler2D micro_map : filter_linear_mipmap_anisotropic,repeat_enable;
void vertex(){world_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}

// Soft occlusion below the lip, recess and pin shadow at the joint.
// Dimensions follow the D658 and DC6D mouldings, in metres.
float overhang(float y,float height,float reach){
    float d=height-y;
    return smoothstep(-.02,.04,d)*(1.-smoothstep(.0,reach,d));
}
float arris(float s,float y,float a,float b,float w){
    float dx=max(0.,abs(s)-w);
    float dy=max(0.,max(a-y,y-b));
    float edge=length(vec2(dx,dy));
    return (1.-smoothstep(0.,.20,edge))*(1.-smoothstep(.0,.055,min(min(y-a,b-y),w-abs(s))));
}
float soot(vec2 p){
    vec2 i=floor(p),f=fract(p);
    vec4 k=vec4(i.x,i.x+1.,i.x,i.x+1.)+vec4(i.y,i.y,i.y+1.,i.y+1.)*47.;
    k=fract(k*.1031);
    k=fract(k*(k+33.33)*(k+k));
    f=f*f*(3.-2.*f);
    return mix(mix(k.x,k.y,f.x),mix(k.z,k.w,f.x),f.y);
}
void fragment(){
    vec2 origin=palace?vec2(-.5,6.17):vec2(34.,-9.76);
    vec2 along=palace?vec2(.908136,-.418674):vec2(.903669,-.428232);
    vec2 point=world_pos.xz-origin;
    float s=dot(along,point);
    float z=dot(vec2(along.y,-along.x),point);
    float y=world_pos.y;
    vec2 local=vec2(s,y);
    vec3 stone=texture(stone_map,UV).rgb;
    if(relief_pass && palace && !moulding && !pale_stone){
        // D658 surface 5 is a flat photograph behind the dressed
        // stone. The pictured jamb is still at s=27.32..27.62, even
        // though the paired modelled returns were moved 216 mm.
        // Match the horizontal courses at exactly the same UV.y.
        float bay=smoothstep(26.77,27.04,s)*(1.-smoothstep(29.20,29.45,s));
        float lower=smoothstep(4.79,4.96,y)*(1.-smoothstep(7.90,8.15,y));
        // Upstairs the smooth panel starts just before the old jamb.
        // Preserve the panel and photographed keystone above the lintel.
        float upper=smoothstep(27.08,27.28,s)*(1.-smoothstep(27.79,27.85,s));
        upper*=smoothstep(9.03,9.23,y)*(1.-smoothstep(11.25,11.38,y));
        float pole=smoothstep(29.01,29.26,s)*(1.-smoothstep(30.19,30.36,s));
        pole*=smoothstep(4.245,4.396,y)*(1.-smoothstep(8.13,8.35,y));
        float mask=max(max(bay*lower,upper),pole)*(1.-smoothstep(.007,.031,abs(z)));
        // Keep the donor inside the exposed plaster between 25.9 and
        // 27.0 m. Flip at the opening, under glass, not on the masonry.
        float donor=25.94+max(.684*(28.27-s),.508*(s-28.27));
        // Keep the bracket at 26.71 m out of the donor under the sill.
        donor=26.515-abs(donor-26.515);
        donor=mix(donor,27.209+.09*(s-27.46),smoothstep(8.6,8.96,y));
        vec3 pier=texture(stone_map,UV+vec2((s-donor)/38.001,0.)).rgb;
        stone=mix(stone,pier,mask);
    }
    if(pale_stone){stone=vec3(.22,.21,.19);}
    vec3 dx=dFdx(world_pos),dy=dFdy(world_pos);
    float pixel=max(length(dx),length(dy));
    float detail=1.-smoothstep(.026,.13,pixel);
    float variation=soot(local*vec2(1.7,.73));
    float stain=soot(local*vec2(9.4,.86));
    float grain=mix(.5,soot(local*21.),detail);
    // Side faces in the photographic mesh inherited projected front UVs.
    // Replace the stretched strips by stone in the plane of the jamb.
    if(relief_pass){
        vec3 wn=normalize(cross(dx,dy));
        float oblique=1.-smoothstep(.22,.91,abs(dot(wn.xz,vec2(along.y,-along.x))));
        float base=moulding?.37:(palace?.318:.354);
        float lum=dot(stone,vec3(.21,.72,.07));
        float keep=moulding?.68:.55;
        float remap=mix(base,lum,keep);
        stone=mix(vec3(remap),stone,.34);
        vec2 side=vec2(z*1.1,y+s*.017);
        float mineral=.06*(soot(side*7.)-.5)+.028*(soot(side*29.)-.5);
        vec3 cut=vec3(.98,.947,.91)*(base+mineral)*(.57+.41*smoothstep(-.26,.15,z));
        stone=mix(stone,cut,oblique);
        if(!palace){
            // A much paler mineral render on DC6D. Preserve the observed
            // relief below the cornice and along the shop openings.
            float render=smoothstep(5.83,6.45,y);
            vec3 ivory=vec3(.76,.725,.671);
            if(!OUTPUT_IS_SRGB)ivory=pow(ivory,vec3(2.2));
            stone=mix(stone,ivory*(.85+.28*lum),(.27+.35*render)*(1.-oblique));
        }
    }
    float luma=dot(stone,vec3(.22,.71,.07));
    float relief=.008*clamp(luma,.04,.48)+grain*.0015+stain*.0011;
    vec3 surface=cross(dx,dy);
    vec3 n=normalize(surface);
    vec3 grad=dFdx(relief)*cross(dy,n)+dFdy(relief)*cross(n,dx);
    NORMAL=normalize(NORMAL-mat3(VIEW_MATRIX)*grad/max(.000001,length(surface)));
    float axis;
    float shadow;
    float rim;
    float lantern_shift=0.;
    if(palace){
        // The bays near the central pediment are not evenly spaced.
        axis=min(min(abs(s-2.412),abs(s-6.202)),min(abs(s-9.303),abs(s-12.256)));
        axis=min(axis,min(abs(s-15.259),min(abs(s-18.409),abs(s-21.757))));
        // Fitted jambs and both horizontal returns all move 216 mm.
        // Shift the baked occlusion by the same amount at every edge.
        if(relief_pass){
            float inside=1.-smoothstep(.89,1.40,abs(s-28.273));
            inside*=smoothstep(4.5,4.91,y)*(1.-smoothstep(11.45,11.85,y));
            lantern_shift=.216*inside;
        }
        float lantern=abs(s-lantern_shift-28.057);
        axis=min(axis,min(min(abs(s-24.858),lantern),min(abs(s-31.306),abs(s-35.49))));
        float crown=(s>13.19 && s<23.874)?13.:12.504;
        shadow=.49*overhang(y,crown,.77)+.48*overhang(y,4.312,.60);
        shadow+=.29*overhang(y,8.52,.32);
        shadow+=.32*max(arris(axis,y,5.148,7.60,.78),arris(axis,y,9.24,11.24,.78));
        shadow+=.36*overhang(y,4.62,.92)*(1.-smoothstep(1.06,1.58,abs(s-18.40)));
        rim=overhang(y,4.34,.075)+overhang(y,crown+.04,.099);
    }else{
        axis=min(min(abs(s-1.811),abs(s-4.537)),min(abs(s-7.35),abs(s-10.322)));
        axis=min(axis,min(abs(s-13.153),abs(s-15.808)));
        shadow=.52*overhang(y,16.403,.73)+.47*overhang(y,6.282,.49);
        shadow+=.40*max(arris(axis,y,7.082,10.44,1.),arris(axis,y,12.197,15.557,1.));
        // Pilaster edges cast a narrow line into the neighbouring panel.
        float panel=abs(axis-1.11);
        shadow+=.29*(1.-smoothstep(.0,.11,panel))*smoothstep(6.26,6.45,y);
        rim=overhang(y,6.31,.10)+overhang(y,16.44,.095);
    }
    float occ=clamp(shadow,0.,.76)*(1.-smoothstep(.025,.25,z));
    float foot=1.-smoothstep(.0,.84,y-.10-dot(world_pos.xz,vec2(.014596,-.026497)));
    float weep=(1.-smoothstep(.05,.42,abs(axis-.69)))*stain;
    float patina=1.+.115*(variation-.5)+.095*(grain-.5)-.125*weep-.23*foot;
    // Keep detail in the masonry photos. Recesses catch cooler skylight.
    float lift=moulding?1.15:.94;
    vec3 tint=palace?vec3(.94,.922,.94):vec3(.73,.71,.74);
    if(!palace && relief_pass){
        // Skylight falls off vertically at the reveal. Depth is baked
        // separately, so only attenuate the narrow head of each opening.
        float head=max(overhang(y,10.72,.49),overhang(y,15.57,.39));
        lift*=1.24-.31*head*(1.-smoothstep(.87,1.23,axis));
        tint=vec3(.96,.926,.903);
        // Keep the pale lime render in daylight. At dusk a cool shadow
        // from the eaves catches the upper storey, irregular streaks
        // follow the two sill ends instead of a uniform noise layer.
        float upper=smoothstep(10.3,12.25,y);
        float wash=soot(vec2(s*1.35,y*.34)+.18*variation);
        float water=max(overhang(y,12.16,1.35),overhang(y,7.04,1.67));
        float streak=(1.-smoothstep(.015,.205+.09*wash,abs(axis-.84)))*water;
        float weathering=.952+.082*wash-.21*streak;
        tint*=weathering;
        // Preserve the storefront. Confine the lamp correction to
        // the chalk render between the first-floor windows above it.
        vec2 beam=(vec2(s,y)-vec2(10.49,6.37))*vec2(.221,.223);
        float lamp_patch=exp(-dot(beam,beam));
        float first=smoothstep(6.23,7.236,y)*(1.-smoothstep(9.542,11.31,y));
        lift*=mix(1.,mix(1.05,.717,upper),twilight);
        lift*=1.-twilight*first*(.189+.267*lamp_patch);
    }
    ALBEDO=stone*tint*lift*patina*mix(vec3(1.),vec3(.14,.20,.30),occ);
    ALBEDO+=vec3(.069,.076,.094)*rim;
    ROUGHNESS=clamp(.89-.21*stain-.18*foot,.46,.94);
    SPECULAR=.27+.14*foot;
    if(relief_pass){
        // Tangent-plane sky visibility integrated over the actual relief.
        vec2 uv_bake=(local+vec2(1.-lantern_shift,.5))/vec2(palace?40.:20.,19.2);
        vec2 occlusion=texture(visibility_map,uv_bake).rg;
        vec4 grit=texture(micro_map,(local+variation*.08)/2.8);
        float rough=grit.r-.5;
        float pore=grit.g-.5;
        float wear=(.7*rough+.35*pore)*(.98+.45*variation);
        float damp=foot*(.34+.42*grit.b)+.15*weep;
        float contact_shade=min(.78,.93*occlusion.r+.29*occlusion.g);
        // Keep the edges of a lit coronation band. Darken the recessed wall.
        ALBEDO*=vec3(.99,1.,1.02)*(1.+wear*(palace?.42:.23)-.27*damp);
        ALBEDO*=vec3(1.)-contact_shade*vec3(.99,.93,.84);
        ALBEDO*=mix(.91,1.08,smoothstep(.04,.31,luma));
        float skin=.002*rough+.0014*pore;
        vec3 offset=dFdx(skin)*cross(dy,n)+dFdy(skin)*cross(n,dx);
        NORMAL=normalize(NORMAL-mat3(VIEW_MATRIX)*offset/max(.000001,length(surface)));
        ROUGHNESS=clamp(ROUGHNESS+.31*rough-.24*damp,.46,.99);
    }
    // Diffuse spill on the stone reveal around the lit display.
    float d=length((world_pos-vec3(19.37,2.4,-2.75))*vec3(1.,.88,1.));
    float glow=arch_light*exp(-1.85*max(d-.92,0.));
    EMISSION=stone*twilight*glow*vec3(.56,.23,.062);
    if(relief_pass && palace){
        float spill=exp(-2.39*abs(d-1.11))*(1.-smoothstep(3.2,4.35,y));
        EMISSION+=twilight*arch_light*spill*vec3(.120,.051,.011);
    }
}
