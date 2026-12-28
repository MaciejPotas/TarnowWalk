shader_type spatial;
uniform sampler2D cobbles: source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float evening=0.;
uniform bool plaza_detail=false;
uniform vec3 west_lights=vec3(0.);
uniform vec3 east_lights=vec3(0.);
uniform float arch_light=0.;
uniform float twilight=0.;
varying vec3 world_pos;

// The long axis of a reflection follows the viewing ray, never a fixed UV.
// A wider vertical lobe represents grazing rays scattered by uneven stones.
float glint(vec3 ray,vec3 source,float width){
    vec3 delta=source-world_pos;
    float along=dot(delta,ray);
    vec3 side=vec3(-ray.z,0.,ray.x);
    float across=dot(delta,side);
    float up=delta.y-along*ray.y;
    vec2 spread=vec2(across,up)/vec2(width+.008*max(0.,along),1.25+.13*max(0.,along));
    float lobe=dot(spread,spread);
    return smoothstep(.1,2.,along)*(.72*exp(-lobe*1.35)+.28*exp(-.42*lobe));
}
float setts(vec2 p,float pixel){
    vec2 grid=p*vec2(4.5,6.6);
    grid.x+=.5*mod(floor(grid.y),2.);
    vec2 edge=min(fract(grid),1.-fract(grid));
    float border=min(edge.x,edge.y);
    float aa=clamp(pixel*2.7,.015,.4);
    float seam=1.-smoothstep(.043-aa,.043+aa,border);
    return mix(seam,.16,smoothstep(.058,.17,pixel));
}
uniform bool relief_pass=false;
uniform sampler2D visibility_map : filter_linear_mipmap,repeat_disable,hint_default_black;
uniform sampler2D micro_map : filter_linear_mipmap_anisotropic,repeat_enable;
uniform float dusk_shadow=0.;
void vertex(){world_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
    vec3 stone=texture(cobbles,UV).rgb;
    vec2 p=world_pos.xz-vec2(27.983,-18.802);
    vec2 tram=vec2(dot(p,vec2(.89879,-.43837)),dot(p,vec2(.43837,.89879)));
    float contact=1.-smoothstep(.0,.97,length(max(abs(tram)-vec2(4.44,.95),vec2(0.))));
    float slab=dot(stone,vec3(.21,.72,.07));
    float low=sin(tram.x*1.64+.9*sin(tram.y*2.7))*.5+sin(tram.y*4.38+tram.x*.48)*.24;
    float film=smoothstep(-.46,.65,low+.55-1.6*slab);
    float elevation=slab*.008*(1.-film*.78);
    vec3 dx=dFdx(world_pos),dy=dFdy(world_pos);
    vec3 n=normalize(cross(dx,dy));
    vec3 grad=dFdx(elevation)*cross(dy,n)+dFdy(elevation)*cross(n,dx);
    NORMAL=normalize(NORMAL-mat3(VIEW_MATRIX)*grad/max(.000001,length(cross(dx,dy))));
    ALBEDO=stone*(.79-.28*film)*(1.-.7*contact);
    ROUGHNESS=mix(.53,.19,film);
    SPECULAR=.41+.13*film;
    // A soft spill immediately below the cafe, independent of screen-space reflections.
    float spill=exp(-1.6*abs(abs(tram.y)-1.12))*(1.-smoothstep(3.,4.5,abs(tram.x)));
    EMISSION=vec3(.075,.035,.01)*spill*evening*(.5+film)*(1.-contact);
    if(plaza_detail){
        float pixel=max(length(dx),length(dy));
        float seam=setts(tram,pixel);
        vec2 box=abs(vec2(abs(tram.x)-3.5,tram.y+1.723))-vec2(.893,.423);
        float planter=length(max(box,vec2(0.)));
        float shadow=1.-smoothstep(.02,.45,planter);
        vec3 up=vec3(-.0145915,.999542,.026485);
        vec3 ray=reflect(normalize(world_pos-CAMERA_POSITION_WORLD),up);
        // Texture and seams break up the image into short, stable highlights.
        ray.xz+=vec2(ray.z,-ray.x)*(.13*(slab-.09)+.007*low+.012*seam);
        vec3 west=vec3(glint(ray,vec3(28.02,2.1,-6.74),.30),
                       glint(ray,vec3(25.19,2.1,-5.44),.27),
                       glint(ray,vec3(22.15,2.2,-4.04),.27));
        vec3 east=vec3(glint(ray,vec3(10.87,2.2,1.16),.26),
                       glint(ray,vec3(8.04,2.2,2.47),.26),
                       glint(ray,vec3(5.26,2.2,3.75),.26));
        float shops=dot(west,west_lights)+dot(east,east_lights)
                    +arch_light*glint(ray,vec3(19.37,2.4,-2.75),.44);
        float lamps=glint(ray,vec3(23.95,4.384,-7.5),.136)
                   +glint(ray,vec3(22.85,3.764,-7.5),.136);
        float visible=evening*(1.-contact)*(1.-shadow)*smoothstep(.06,.22,ray.z);
        float ripple=.58+.42*sin(61.*tram.y+slab*30.+low*2.)*(1.-smoothstep(.05,.13,pixel));
        float wet=(.28+.72*film)*(.21+.79*ripple)*(1.-.78*seam);
        float skirt=1.-smoothstep(.0,.74,length(max(abs(tram-vec2(.06,-.31))-vec2(4.62,1.14),vec2(0.))));
        ALBEDO*=(1.-.68*max(skirt,shadow))*(1.-.42*seam);
        EMISSION*=1.-.71*skirt;
        ROUGHNESS=mix(max(.17,ROUGHNESS-.07),.68,seam);
        if(relief_pass){
            vec2 plane=(world_pos.xz+vec2(0.,32.))/vec2(50.,40.);
            vec2 baked=texture(visibility_map,plane).rg;
            vec4 fleck=texture(micro_map,world_pos.xz/2.8);
            float frost=(fleck.g-.5)*.51+(fleck.r-.5);
            float break_up=clamp(1.+frost*2.7,.32,1.47);
            wet*=break_up;
            // At a glancing angle the long dimension of the footprint is
            // already filtered. Keep the much sharper cross-street detail.
            float waves=sin(tram.y*37.+fleck.b*11.+2.8*low);
            wet*=mix(1.09+.59*waves,1.,smoothstep(.07,.20,pixel));
            lamps+=1.46*(glint(ray,vec3(23.95,4.384,-7.5),.061)
                       +glint(ray,vec3(22.85,3.764,-7.5),.061));
            // Break the broad highlights into a bright centre and a softer
            // edge. Avoid pixel-sized sine ripples at grazing view angles.
            float wet_core=smoothstep(.36,.92,lamps);
            float groove=mix(1.,.24,smoothstep(.10,.43,pixel));
            lamps*=1.+wet_core*.87*groove;
            shops*=1.24+1.18*smoothstep(.33,.90,shops);
            lamps*=1.-.91*baked.g;
            vec2 track=max(abs(tram-vec2(-2.9,0.))-vec2(3.04,.692),vec2(0.));
            float ballast=1.-smoothstep(.02,.20,length(track));
            ALBEDO*=1.-.61*ballast;
            wet*=1.-ballast;
            ALBEDO*=(1.+frost*.76)*(1.-.41*baked.r-.15*dusk_shadow*baked.g);
            ROUGHNESS=clamp(ROUGHNESS+.19*frost,.14,.95);
        }
        EMISSION+=visible*wet*(vec3(.60,.28,.085)*shops*twilight+vec3(1.61,.91,.36)*lamps);
    }
}
