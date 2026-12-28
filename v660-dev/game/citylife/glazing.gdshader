shader_type spatial;
render_mode cull_disabled, shadows_disabled;
uniform float evening=0.;
uniform sampler2D square_view : filter_linear_mipmap_anisotropic, repeat_disable;
varying vec3 world_pos;
void vertex(){world_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}

float light_path(vec3 ray,vec3 centre,float scale){
    float t=dot(centre,ray);
    vec3 q=(ray*t-centre)*scale;
    return exp(-dot(q,q))*step(.0,t);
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

// The glass sees four separate building planes. Each station is in
// metres along a real facade. Columns hold ground centre and half width,
// then the station of the taller sash. The hotel is missing from the
// skyline map. D658 and DC6D face the other side of the car altogether.
const vec3 hotel_bays[7]=vec3[7](
    vec3(2.220,.866,3.105),vec3(4.981,.553,5.965),vec3(8.211,1.035,8.925),
    vec3(11.786,.891,13.165),vec3(16.162,.854,17.115),
    vec3(19.589,1.023,19.970),vec3(22.905,.866,23.025));
const vec3 palace_bays[11]=vec3[11](
    vec3(2.524,1.134,2.585),vec3(6.239,.539,6.31),vec3(9.302,.510,9.27),
    vec3(12.422,.539,12.31),vec3(15.257,.964,15.35),vec3(18.49,1.106,18.62),
    vec3(21.779,1.078,21.81),vec3(24.842,.539,24.93),vec3(28.189,.539,28.27),
    vec3(31.308,.624,31.31),vec3(35.901,1.601,35.49));
const vec2 targowa_shops[5]=vec2[5](
    vec2(1.935,1.155),vec2(5.345,1.545),vec2(8.58,1.03),vec2(11.57,1.42),vec2(15.30,1.58));
const float targowa_upper[6]=float[6](1.81,4.54,7.35,10.32,13.15,15.81);

// Horizontal coordinate, height, reflected distance and incidence.
// Use a fixed-width angular footprint for the projection at oblique
// angles. No depth buffer or screen-space sampling at a window edge.
vec4 facade_hit(vec3 ray,vec2 origin,vec2 along){
    vec2 p=world_pos.xz-origin;
    vec2 facing=vec2(-along.y,along.x);
    float incidence=dot(ray.xz,facing);
    float dist=-dot(p,facing)/(abs(incidence)<.001?.001:incidence);
    return vec4(dot(p+dist*ray.xz,along),world_pos.y+dist*ray.y,dist,abs(incidence));
}
vec4 frontage(vec3 ray,float cone,bool road){
    vec4 hit;
    vec2 span;
    vec3 bay;
    vec3 wall;
    float mid;
    float half_h;
    float upper_w;
    float floor_line;
    float arch=0.;
    bool shop;
    if(road){
        // Along Walowa, the remodelled ground floor steps forward by
        // .042 + .019*u. The upper sashes retain the imported alignment.
        hit=facade_hit(ray,vec2(25.142,-30.016),vec2(.923077,-.384615));
        if(hit.x>-.05 && hit.x<24.09 && hit.z>0.){
            if(hit.y<7.08)hit=facade_hit(ray,vec2(25.1582,-29.9772),vec2(.93022,-.36701));
            span=vec2(24.07,17.19);
            shop=hit.y<7.08;
            int k=hit.x<10.25?(hit.x<3.89?0:(hit.x<6.56?1:2)):
                (hit.x<14.14?3:(hit.x<18.04?4:(hit.x<21.26?5:6)));
            bay=hotel_bays[k];
            mid=shop?4.00:(hit.y<11.?8.955:13.51);
            half_h=shop?(k<3?1.54:1.805):.79;
            upper_w=.375;
            floor_line=7.08;
            if(shop && k>=4)arch=k==6?.49:.853;
            wall=vec3(.039,.066,.081);
        }else{
            // The low return towards Plac Sobieskiego 2. Other parts
            // of that block are already present in the distant map.
            hit=facade_hit(ray,vec2(11.77,-33.684),vec2(.99830,-.05827));
            span=vec2(13.13,hit.x<9.3?13.25:5.68);
            shop=hit.y<5.02;
            bay=hit.x<1.46?vec3(.736,.741,1.15):
                (hit.x<4.96?vec3(3.28,.727,3.69):
                (hit.x<10.?vec3(7.52,1.39,7.01):vec3(11.28,.543,11.28)));
            mid=shop?2.846:(hit.y<8.51?6.28:10.58);
            half_h=shop?1.28:1.06;
            upper_w=.407;
            floor_line=4.83;
            wall=vec3(.082,.083,.086);
        }
    }else{
        // Palace ground-level cuts in D658 surface 17 and the two
        // narrower rows on 19. Three round heads under the balcony.
        hit=facade_hit(ray,vec2(-.5,6.17),vec2(.908136,-.418674));
        if(hit.x<38.0){
            span=vec2(38.,12.45);
            int k=int(clamp(round((hit.x-2.85)/3.17),0.,10.));
            bay=palace_bays[k];
            bool centre=k>=4 && k<=6;
            shop=hit.y<4.18;
            mid=shop?(centre?2.143:2.115):(hit.y<8.2?6.14:10.03);
            half_h=shop?(centre?1.51:1.08):(hit.y<8.2?.86:.65);
            upper_w=hit.y<8.2?.40:.36;
            floor_line=4.18;
            if(shop && centre)arch=bay.y;
            wall=vec3(.033,.045,.072)*(centre?1.35:1.);
        }else{
            hit=facade_hit(ray,vec2(34.,-9.76),vec2(.903669,-.428232));
            span=vec2(17.39,16.74);
            shop=hit.y<6.12;
            int k=int(clamp(floor(hit.x/3.403),0.,4.));
            int j=int(clamp(floor(hit.x/2.91),0.,5.));
            bay=vec3(targowa_shops[k],targowa_upper[j]);
            mid=shop?3.155:(hit.y<11.38?8.7:13.8);
            half_h=shop?1.94:1.61;
            upper_w=.83;
            floor_line=6.12;
            wall=vec3(.058,.061,.085);
        }
    }
    vec2 edge=min(hit.xy-vec2(0.,.70),span-hit.xy);
    if(hit.z<.05 || hit.w<.044 || min(edge.x,edge.y)<-.28)return vec4(0.);
    float blur=clamp(.019+hit.z*cone/max(.16,hit.w),.035,.49);
    float cover=smoothstep(-.26,.26,min(edge.x,edge.y))*smoothstep(.044,.17,hit.w);
    vec2 half_size=vec2(shop?bay.y:upper_w,half_h);
    vec2 q=hit.xy-vec2(shop?bay.x:bay.z,mid);
    vec2 outside=abs(q)-half_size;
    float margin=max(outside.x,outside.y);
    if(arch>.0 && q.y>half_h-arch){
        margin=length(vec2(q.x,(q.y-half_h+arch)*half_size.x/arch))-half_size.x;
    }
    float pane=1.-smoothstep(-blur,blur,margin);
    float frame=1.-smoothstep(.067,.162+blur,abs(margin-.09));
    float bars=smoothstep(.017,.062+blur,min(abs(q.x),abs(q.y-.42*half_h)));
    float band=1.-smoothstep(.083,.175+blur,min(abs(hit.y-floor_line),abs(hit.y-span.y+.41)));
    float sill=1.-smoothstep(.059,.121+blur,max(abs(q.y+half_h+.11),abs(q.x)-half_size.x-.18));
    wall*=.87+.65*frame+1.23*band+1.05*sill;
    float active_room=shop?.71+.16*cos(bay.x*2.45):.7*smoothstep(.38,.75,mist(vec2(bay.z,mid)));
    // A soft source high in each display and the darker shelf below it.
    vec2 lamp=vec2(q.x*.68,q.y-.155*half_h);
    float pool=.38+.79*exp(-dot(lamp,lamp)*2.9);
    vec3 window=vec3(.011,.022,.042)+vec3(.742,.314,.095)*evening*active_room*pool*(.10+.9*bars);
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
    // Surface 6 expands from .096 to .161 over its .301 m height.
    float blur=.019+cone*t;
    float radius=.1285+.216*q.y;
    float outside=max(length(q.xz)-radius,abs(q.y)-.1505);
    float glass=1.-smoothstep(-blur,blur,outside);
    float rib=1.-smoothstep(.004,.012+blur,abs(dot(q.xz,vec2(-R.z,R.x))));
    return glass*(1.97-.53*rib)+.39*exp(-r2*8.6)+.09*exp(-r2*1.81);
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
    vec3 bounced=vec3(dot(R.xz,axis),R.y,dot(R.xz,cross_axis));
    // The quads share a single transparent draw. Distinguish the back
    // sheet geometrically even when winding flips at a corner. Darken
    // only the transmitted street there, leaving the lamps in front.
    float exterior=step(0.,-dot(view_dir,N)*dot(p,N.xz));
    vec3 glass=vec3(.014,.023,.039)*(.78+.31*frost+.61*condensation);
    ALBEDO=OUTPUT_IS_SRGB?pow(glass,vec3(.73)):glass;
    ROUGHNESS=.153+.205*condensation+.032*frost;
    SPECULAR=.085;
    float film=clamp(.17*condensation+.024*wet,0.,.21);
    vec4 far_row=skyline(R);
    if(exterior<.5){
        // Seen through the front pane, the rear glass reflects the
        // saloon. Restrict each source to its own reflected half-ray.
        // Opals have a broad shoulder on the cool, misted rear sheet.
        float glow=0.;
        float core=0.;
        for(int i=0;i<4;i++){
            vec3 centre=vec3(-2.49+1.66*float(i),3.391,0.)-pane;
            float t=dot(centre,bounced);
            vec3 miss=t*bounced-centre;
            float r2=dot(miss,miss);
            float gain=step(.0,t)/(1.+.42*dot(centre,centre));
            glow+=gain*exp(-r2*3.47);
            core+=gain*exp(-(r2+2.7*miss.y*miss.y)*63.);
        }
        float low=light_path(bounced,vec3(-2.127,2.904,-.702)-pane,5.1)
            +light_path(bounced,vec3(.812,2.904,-.702)-pane,5.1)
            +light_path(bounced,vec3(4.157,2.904,-.644)-pane,5.1);
        // At the cut corners the sill lamp and the counter lamp are
        // close to the glass. Their spread falls off in world metres.
        vec3 cab=vec3(abs(pane.x)-4.18,pane.y-3.055,pane.z+.265);
        float return_light=1./(1.+2.35*dot(cab,cab));
        vec3 warm=vec3(1.,.62,.341);
        // Deep door reveals sit below the header and the last
        // stanchion, outside the pool from the pendant. Let reflected
        // bulbs through there but attenuate indirect light on the leaf.
        float recess=smoothstep(1.92,2.59,abs(pane.x))*(1.-smoothstep(3.41,3.87,abs(pane.x)));
        float cab_end=smoothstep(3.59,4.14,abs(pane.x));
        // A little cool transmission remains between the wooden posts.
        // An opal close to the glass lights its own side of the sheet.
        vec3 spill=vec3(.041,.062,.088)+warm*(.085*glow+(.279+.137*cab_end)*return_light);
        vec3 reading_gap=vec3(pane.x,pane.y-3.161,abs(pane.z)-.811);
        float side_light=.192/(1.+8.83*dot(reading_gap,reading_gap));
        vec3 local=spill*(1.-.81*recess)+warm*(.471*core+.329*low+side_light);
        ALPHA=clamp(.355+.132*evening+film+.18*grazing+.091*evening*recess,.31,.73);
        EMISSION=evening*(OUTPUT_IS_SRGB?local:local*local);
    }else{
        bool road=bounced.z<0.;
        vec4 near_row=frontage(R,cone,road);
        float sky=smoothstep(-.082,.49,R.y);
        vec3 scene=mix(vec3(.042,.051,.068),vec3(.195,.295,.468),sky);
        scene=scene*(1.-far_row.a)+far_row.rgb;
        scene=mix(scene,near_row.rgb,near_row.a);
        float beam=0.;
        if(evening>.001){
            // The four cage pairs live at fixed world positions on
            // City/Benches planters and lanterns, surface 6.
            if(road){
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
        }
        // Short axis of each spun bowl is vertical. Evaluate all four
        // on the actual transmitted ray so that no lamp can jump from
        // one bay to the next as the eye rounds an end of the car.
        float opal=0.;
        for(int i=0;i<4;i++){
            vec3 centre=vec3(-2.49+1.66*float(i),3.39,0.)-pane;
            float t=dot(centre,ray);
            vec3 q=ray*t-centre;
            float oblique=1.-abs(ray.y);
            opal=max(opal,step(0.,t)*exp(-37.*(dot(q,q)+5.4*oblique*oblique*q.y*q.y)));
        }
        float paper=light_path(ray,vec3(-2.127,2.900,-.702)-pane,7.18)
            +.771*light_path(ray,vec3(.812,2.900,-.702)-pane,8.31)
            +light_path(ray,vec3(4.157,2.900,-.644)-pane,7.24);
        // Only the opposite reading light can be seen from a side
        // window. Its counterpart is screened by the near timber pier.
        float wall=light_path(ray,vec3(0.,3.161,-sign(pane.z)*.811)-pane,9.66);
        wall*=smoothstep(.72,.91,abs(pane.z));
        float hot=clamp(1.37*opal+1.72*paper+wall,0.,1.);
        float fresnel=.453+.438*grazing;
        // The small departure from the optical normal is fixed in each
        // sheet, so soft reflections stay with the street as we move.
        vec3 reflection=OUTPUT_IS_SRGB?sqrt(max(scene,vec3(0.))):scene;
        float density=.408+.105*evening+film+.274*grazing;
        float angles=smoothstep(3.22,4.29,abs(pane.x));
        density-=evening*.044*angles;
        ALPHA=mix(clamp(density,.34,.81),.233,hot*evening);
        // A weak blue return on rolled glass separates the body of
        // the pane from the amber pools without lifting the fittings.
        vec3 veil=vec3(.0,.011,.036)*(.71+.51*wet+.51*condensation);
        vec3 scatter=vec3(1.,.539,.173)*(.533*opal+.801*paper+.422*wall);
        // The clear glass has a slight blue-green tint in transmission.
        // Reduce spill of the warmest reflected shop lights, keeping
        // the street lanterns as sharp, directional highlights.
        float amber=smoothstep(.04,.31,reflection.r-reflection.b);
        reflection*=vec3(1.)-vec3(.158,.069,.0)*amber;
        EMISSION=reflection*fresnel*(1.-.19*condensation)
            +evening*(scatter+veil+vec3(1.,.605,.244)*beam);
    }
}
