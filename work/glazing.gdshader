shader_type spatial;
render_mode cull_disabled, shadows_disabled;
uniform float evening=0.;
varying vec3 world_pos;
void vertex(){world_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}

float halo(vec3 hit,vec2 origin,float scale){
    vec2 d=(hit.xy-origin)*scale;
    return exp(-dot(d,d));
}
float mist(vec2 p){
    vec2 i=floor(p), f=fract(p);
    vec4 k=vec4(i.x,i.x+1.,i.x,i.x+1.)+vec4(i.y,i.y,i.y+1.,i.y+1.)*47.;
    k=fract(k*.1031);
    k=fract(k*(k+33.33)*(k+k));
    f=f*f*(3.-2.*f);
    return mix(mix(k.x,k.y,f.x),mix(k.z,k.w,f.x),f.y);
}
void fragment(){
    vec2 p=world_pos.xz-vec2(27.983,-18.802);
    vec2 axis=vec2(.89801,-.43996);
    vec2 cross_axis=vec2(.43996,.89801);
    vec3 pane=vec3(dot(p,axis),world_pos.y,dot(p,cross_axis));
    vec3 view_dir=normalize(world_pos-CAMERA_POSITION_WORLD);
    vec3 ray=vec3(dot(view_dir.xz,axis),view_dir.y,dot(view_dir.xz,cross_axis));
    vec3 N=normalize((INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz);
    float face=abs(dot(N,view_dir));
    float wet=mist(vec2(pane.x+pane.z,pane.y)*vec2(17.,8.));
    float frost=mist(vec2(pane.x+pane.z,pane.y)*vec2(69.,37.));
    float bottom=pane.y-2.68;
    float edges=1.-smoothstep(.0,.089+.076*wet,min(bottom,3.69-pane.y));
    float condensation=edges*(.39+.61*frost)+.18*(wet-.5);
    float grazing=pow(max(0.,1.-face),3.);
    vec3 R=reflect(view_dir,N);
    // Intersect the two measured street fronts in carriage coordinates.
    // The compressed reflection changes with viewpoint on every facet.
    vec3 bounced=vec3(dot(R.xz,axis),R.y,dot(R.xz,cross_axis));
    bool palace=bounced.z>0.;
    float slope=palace?.019:.415;
    float wall=palace?10.81:-16.84;
    float denominator=bounced.z-slope*bounced.x;
    float dist=(wall-pane.z+slope*pane.x)/(abs(denominator)<.001?.001:denominator);
    vec3 hit=pane+bounced*clamp(dist,0.,65.);
    vec2 loc=hit.xy+vec2(.146,.093)*(wet-.5);
    float block=smoothstep(palace?-37.:-26.,palace?-36.:-25.,loc.x)
            *(1.-smoothstep(palace?18.:6.,palace?19.:7.,loc.x))*step(.02,dist);
    float ridge=palace && loc.x>1.43?16.4:13.;
    float sky=mix(smoothstep(.27,.53,R.y),smoothstep(ridge-.7,ridge+.8,loc.y),block);
    vec2 grid=(loc-vec2(palace?1.18:.25,1.))/(palace?vec2(2.94,3.8):vec2(2.42,3.46));
    vec2 opening=abs(fract(grid)-.5);
    float aperture=(1.-smoothstep(.172,.307,opening.x))*(1.-smoothstep(.205,.346,opening.y));
    float glazing=block*aperture*(1.-sky)*(1.-smoothstep(28.,53.,dist));
    float lit=smoothstep(.57,.84,mist(floor(grid)*3.147));
    vec3 glass=mix(vec3(.021,.034,.054),vec3(.117,.187,.274),grazing+.39*sky+.09*frost);
    float radiance=0.;
    if(ray.z*pane.z<0. && abs(ray.z)>.065){
        vec3 table=pane+ray*((-.702-pane.z)/ray.z);
        vec3 high=pane-ray*(pane.z/ray.z);
        float centre=clamp(floor(high.x/1.66)+.5,-1.5,1.5)*1.66;
        radiance=.87*halo(high,vec2(centre,3.444),5.45)
                +halo(table,vec2(-2.127,2.88),5.8)
                +halo(table,vec2(.812,2.88),5.8)
                +halo(table,vec2(4.157,2.88),5.8);
    }
    ALBEDO=OUTPUT_IS_SRGB?pow(glass,vec3(.69)):glass;
    ROUGHNESS=.094+.205*condensation+.032*frost;
    SPECULAR=.62;
    EMISSION=glass*(.24+.52*sky)+evening*vec3(1.,.45,.113)*(.038+1.19*radiance);
    float transom=smoothstep(.011,.038,opening.x)*smoothstep(.012,.034,abs(opening.y-.093));
    EMISSION+=glazing*lit*evening*vec3(.492,.274,.114)*(.58+.42*transom);
    EMISSION+=block*(1.-sky)*(1.-aperture)*vec3(.058,.071,.098);
    // Narrow highlights follow the reflected ray through the entire turn,
    // including the angled corner windows. Only the street-facing sheet
    // carries the exterior lamp reflection.
    vec3 to_lamp=vec3(23.95,4.384,-7.5)-world_pos;
    float glint=max(0.,dot(R,normalize(to_lamp)));
    float beam=.76*pow(glint,223.)+.16*pow(glint,31.);
    EMISSION+=vec3(1.,.616,.281)*evening*beam*(FRONT_FACING?1.:0.);
    ALPHA=clamp(.19+.181*condensation+.508*grazing+.063*evening+.034*wet+.093*glazing,.18,.73);
}
