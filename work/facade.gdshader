shader_type spatial;
render_mode cull_disabled;
uniform sampler2D stone_map : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool palace=true;
uniform bool moulding=false;
uniform bool pale_stone=false;
uniform float arch_light=0.;
uniform float twilight=0.;
varying vec3 world_pos;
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
    if(pale_stone){stone=vec3(.22,.21,.19);}
    vec3 dx=dFdx(world_pos),dy=dFdy(world_pos);
    float pixel=max(length(dx),length(dy));
    float detail=1.-smoothstep(.026,.13,pixel);
    float variation=soot(local*vec2(1.7,.73));
    float stain=soot(local*vec2(9.4,.86));
    float grain=mix(.5,soot(local*21.),detail);
    float luma=dot(stone,vec3(.22,.71,.07));
    float relief=.013*clamp(luma,.04,.48)+grain*.0015+stain*.0011;
    vec3 surface=cross(dx,dy);
    vec3 n=normalize(surface);
    vec3 grad=dFdx(relief)*cross(dy,n)+dFdy(relief)*cross(n,dx);
    NORMAL=normalize(NORMAL-mat3(VIEW_MATRIX)*grad/max(.000001,length(surface)));
    float axis;
    float shadow;
    float rim;
    if(palace){
        // The bays near the central pediment are not evenly spaced.
        axis=min(min(abs(s-2.412),abs(s-6.202)),min(abs(s-9.303),abs(s-12.256)));
        axis=min(axis,min(abs(s-15.259),min(abs(s-18.409),abs(s-21.757))));
        axis=min(axis,min(min(abs(s-24.858),abs(s-28.057)),min(abs(s-31.306),abs(s-35.49))));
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
    ALBEDO=stone*tint*lift*patina*mix(vec3(1.),vec3(.14,.20,.30),occ);
    ALBEDO+=vec3(.069,.076,.094)*rim;
    ROUGHNESS=clamp(.89-.21*stain-.18*foot,.46,.94);
    SPECULAR=.27+.14*foot;
    // Diffuse spill on the stone reveal around the lit display.
    float d=length((world_pos-vec3(19.37,2.4,-2.75))*vec3(1.,.88,1.));
    float glow=arch_light*exp(-1.85*max(d-.92,0.));
    EMISSION=stone*twilight*glow*vec3(.56,.23,.062);
}
