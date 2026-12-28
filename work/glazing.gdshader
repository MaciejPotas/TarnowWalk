shader_type spatial;
render_mode cull_disabled, shadows_disabled;
uniform float evening=0.;
uniform sampler2D square_view : filter_linear_mipmap_anisotropic, repeat_disable;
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
// The top half of the shared atlas contains the distant, premultiplied
// skyline. The lower half contains the car itself and must not be sampled.
vec4 skyline(vec3 ray){
    vec2 axis=vec2(.908136,-.418674);
    vec2 outwards=vec2(axis.y,-axis.x);
    vec2 p=world_pos.xz-vec2(-.5,6.17);
    float forward=dot(ray.xz,outwards);
    float t=(32.-dot(p,outwards))/max(.05,forward);
    vec2 uv=vec2(dot(p+t*ray.xz,axis)+32.,world_pos.y+t*ray.y)/vec2(128.,32.);
    vec2 edge=min(uv,1.-uv);
    float weight=smoothstep(.04,.31,forward)*smoothstep(0.,.04,min(edge.x,edge.y));
    return texture(square_view,vec2(uv.x,clamp(uv.y,.01,.98)*.5),.44)*weight;
}

// The hotel is closer than the skyline and absent from its bake. Intersect
// the measured plane of Walowa/Retained hotel wings. Shop centres and
// half widths come from surface 32, the two upper rows from surface 30.
const vec3 hotel_bays[7]=vec3[7](
    vec3(2.220,.866,3.105),vec3(4.981,.553,5.965),vec3(8.211,1.035,8.925),
    vec3(11.786,.891,13.165),vec3(16.162,.854,17.115),
    vec3(19.589,1.023,19.970),vec3(22.905,.866,23.025));
vec4 hotel(vec3 ray){
    vec2 p=world_pos.xz-vec2(25.142,-30.016);
    vec2 n=vec2(.384615,.923077);
    float incidence=-dot(n,ray.xz);
    float t=dot(p,n)/max(.08,incidence);
    vec2 hit=vec2(dot(p+t*ray.xz,vec2(n.y,-n.x)),world_pos.y+t*ray.y);
    vec2 edge=min(hit-vec2(0.,1.24),vec2(23.95,17.20)-hit);
    float cover=smoothstep(-.16,.19,min(edge.x,edge.y))*smoothstep(.08,.27,incidence);
    float blur=clamp(.65*length(fwidth(hit)),.053,.39);
    if(cover<.001)return vec4(0.);
    bool shop=hit.y<7.08;
    float y=shop?4.05:(hit.y<11.?8.955:13.51);
    float x=40.;
    float width=.375;
    for(int i=0;i<7;i++){
        vec3 bay=hotel_bays[i];
        float centre=shop?bay.x:bay.z;
        if(abs(hit.x-centre)<abs(hit.x-x)){
            x=centre;
            if(shop)width=bay.y;
        }
    }
    vec2 delta=abs(hit-vec2(x,y));
    float margin=max(delta.x-width,delta.y-(shop?1.52:.80));
    if(shop && hit.y>4.82)margin=max(margin,length(vec2(delta.x,(hit.y-4.82)*width/.75))-width);
    float pane=1.-smoothstep(-blur,blur,margin);
    float frame=1.-smoothstep(.07,.22+blur,abs(margin));
    float bar=smoothstep(.0,.08+blur,min(delta.x,abs(delta.y-(shop?.69:.29))));
    float cornice=1.-smoothstep(.09,.20+blur,min(abs(hit.y-7.08),abs(hit.y-16.61)));
    vec3 wall=vec3(.118,.152,.174)*(.41+.52*frame+.71*cornice);
    float lit=shop?.80+.20*cos(x*2.45):.78*smoothstep(.31,.77,mist(vec2(x,y)));
    vec3 window=vec3(.013,.029,.045)+vec3(.99,.48,.156)*evening*lit*(.11+.89*bar);
    return vec4(mix(wall,window,pane),cover);
}

// Project a lantern onto the actual ray reflected at each pane. Filter the
// finite brass cage in metres at the lantern, with a broader scatter lobe
// on damp glass. The second head of each standard is 62 cm lower.
float lantern(vec3 R,vec3 centre,float cone){
    vec3 offset=centre-world_pos;
    float t=dot(offset,R);
    if(t<.01)return 0.;
    vec3 q=R*t-offset;
    float r2=dot(q,q);
    if(r2>3.9)return 0.;
    float blur=.037+cone*t;
    float radius=.119+.156*q.y;
    float outside=max(length(q.xz)-radius,abs(q.y)-.206);
    float glass=1.-smoothstep(-blur,blur,outside);
    return glass*1.71+.52*exp(-r2*7.1)+.14*exp(-r2*1.56);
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
    // Ripples in the rolled pane are fixed in the glass. Keep their
    // angular deviation smaller than the image of the farthest lantern.
    float wave=mist(vec2(pane.x+pane.z,pane.y)*vec2(2.87,1.56))-.5;
    N=normalize(N+vec3(wave,.43*wave,wet-.5)*.003);
    vec3 R=reflect(view_dir,N);
    float cone=clamp(.45*length(fwidth(R)),.001,.018);
    vec4 far_row=skyline(R);
    vec4 near_row=hotel(R);
    float sky=smoothstep(-.09,.49,R.y);
    vec3 scene=mix(vec3(.073,.086,.099),vec3(.27,.40,.61),sky);
    scene=scene*(1.-far_row.a)+far_row.rgb;
    scene=mix(scene,near_row.rgb,near_row.a);
    // Opposite side: the palace plane lies behind the camera when viewing
    // the car from the road. Keep its reflection out of the inner panes.
    vec3 bounced=vec3(dot(R.xz,axis),R.y,dot(R.xz,cross_axis));
    float slope=bounced.z-.019*bounced.x;
    float t=(10.81-pane.z+.019*pane.x)/max(.08,slope);
    vec2 hit=pane.xy+t*bounced.xy;
    vec2 gaps=min(hit-vec2(-36.,.59),vec2(18.,hit.x>1.43?16.4:13.)-hit);
    float palace=smoothstep(.08,.28,slope)*smoothstep(-.37,.37,min(gaps.x,gaps.y));
    vec2 grid=(hit-vec2(1.18,1.))/vec2(2.94,3.8);
    vec2 cut=abs(fract(grid)-.5);
    float lit=smoothstep(.57,.84,mist(floor(grid)*3.147));
    vec3 stone=vec3(.081,.095,.13);
    vec3 rooms=vec3(.016,.033,.052)+vec3(.40,.174,.059)*evening*lit;
    // A recessed frame, stone sill and glazing bars in the palace
    // reflection. Filter in the reflected plane, especially at the ends.
    vec2 spread=clamp(.65*fwidth(grid),vec2(.002),vec2(.18));
    vec2 jamb=1.-smoothstep(vec2(.211,.241)-spread,vec2(.211,.241)+spread,cut);
    float mullion=1.-smoothstep(.007-spread.x,.007+spread.x,cut.x);
    float sill=1.-smoothstep(.017-spread.y,.017+spread.y,abs(cut.y-.261));
    vec3 lintel=stone*(1.+.62*sill*(1.-smoothstep(.23,.29,cut.x)));
    vec3 recess=mix(rooms,stone*.51,mullion);
    scene=mix(scene,mix(lintel,recess,jamb.x*jamb.y),palace);
    // An imported transform can reverse winding. Identify the outward
    // side geometrically, including all four chamfers.
    float exterior=step(0.,-dot(view_dir,N)*dot(p,N.xz));
    vec3 glass=vec3(.024,.037,.057)*(.83+.31*frost+.7*condensation);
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
    ROUGHNESS=.157+.205*condensation+.032*frost;
    SPECULAR=.34;
    vec3 reflection=OUTPUT_IS_SRGB?pow(max(scene,vec3(0.)),vec3(.50)):scene;
    EMISSION=reflection*exterior*(.86+.25*grazing);
    EMISSION+=evening*vec3(1.,.417,.102)*(.016+.92*radiance);
    // Surveyed centres of surface 6 of Benches planters and lanterns.
    // In particular, the Walowa pair can be seen looking along the sill
    // from the cafe steps, while the palace pair appears on the road side.
    if(exterior>.5 && evening>.001){
        float beam=0.;
        if(bounced.z<0.){
            beam+=lantern(R,vec3(40.349,4.666,-31.900),cone);
            beam+=lantern(R,vec3(41.449,5.286,-31.900),cone);
            beam+=lantern(R,vec3(5.449,4.022,-26.800),cone);
            beam+=lantern(R,vec3(6.549,4.642,-26.800),cone);
        }else{
            beam+=lantern(R,vec3(22.849,3.765,-7.501),cone);
            beam+=lantern(R,vec3(23.949,4.385,-7.501),cone);
            beam+=lantern(R,vec3(42.450,4.289,-16.501),cone);
            beam+=lantern(R,vec3(43.550,4.909,-16.501),cone);
        }
        EMISSION+=vec3(1.,.584,.218)*evening*beam;
    }
    float coverage=.277+.182*condensation+.39*grazing+.032*evening+.029*wet;
    // Overlapping glass panes attenuate transmitted light. At a steep
    // angle the room is partly screened by the reflected near facade.
    float returns=palace*evening*(.117+.103*(1.-face));
    float inner=.128+.081*condensation+.08*grazing;
    ALPHA=mix(inner,clamp(coverage+returns,.21,.72),exterior);
}
