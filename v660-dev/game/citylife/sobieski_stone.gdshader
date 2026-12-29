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
    vec3 dx=dFdx(world_pos),dy=dFdy(world_pos);
    float pixel=max(length(dx),length(dy));
    float unresolved=smoothstep(.018,.105,pixel);
    bool stone_head=plaza_detail && relief_pass && UV2.x>.01;
    float face=stone_head ? mix(smoothstep(.10,.91,UV2.x),.91,unresolved) : 0.;
    float level=stone_head ? UV2.y-.5 : 0.;
    vec4 fleck=texture(micro_map,world_pos.xz/2.8);
    vec4 silt=texture(micro_map,vec2(.8*tram.x+.6*tram.y,.8*tram.y-.6*tram.x)/6.7);
    float frost=relief_pass ? dot(fleck.rg-.5,vec2(.84,.59)) : 0.;
    float rake=relief_pass ? dot(silt.gb-.5,vec2(.86,.43)) : 0.;
    vec4 chip=texture(micro_map,world_pos.xz/.73);
    float quartz=dot(chip.rga-.5,vec3(.69,.47,.23));
    if(stone_head){
        // Remap the original granite as a diffuse mineral tint. Optical
        // seams, roughness and tilt follow actual stone edges and height.
        stone=mix(vec3(.168,.163,.16),stone,.29)*(1.+level*.39+frost*.68);
        stone*=.68+.32*face;
        stone*=1.+.55*quartz;
        // Quartz veins, sand and pinprick inclusions stay attached to
        // the stone as the reflected buildings and lights move.
        stone=mix(stone,stone*vec3(1.09,1.,.90),smoothstep(.11,.39,quartz+.13*rake));
    }
    float contact=1.-smoothstep(.0,.97,length(max(abs(tram)-vec2(4.44,.95),vec2(0.))));
    float slab=dot(stone,vec3(.21,.72,.07));
    float low=sin(tram.x*1.64+.9*sin(tram.y*2.7))*.5+sin(tram.y*4.38+tram.x*.48)*.24;
    float film=smoothstep(-.46,.65,low+.55-1.6*slab);
    if(relief_pass){
        // Water follows the actual height of the cut granite. Compare
        // the crown and sunk joints with a level plane on the local grade,
        // varying slowly across courses with salt and meltwater supply.
        float height_mm=1000.*(world_pos.y-dot(world_pos.xz,vec2(.014596,-.026497))-.091);
        float supply=7.6+3.46*low+5.73*rake-2.46*frost;
        float pool=supply-height_mm-1.76*quartz;
        float aa=clamp(.32+pixel*10.,.32,1.52);
        film=.43*smoothstep(-4.3,1.8,pool)+.57*smoothstep(-aa,aa,pool);
        film=mix(film,.51+.16*low,.52*unresolved);
    }
    float elevation=(slab*.004+.0021*frost+.003*rake+(stone_head?.0017*quartz:0.))*(1.-film*.91);
    vec3 n=normalize(cross(dx,dy));
    vec3 grad=dFdx(elevation)*cross(dy,n)+dFdy(elevation)*cross(n,dx);
    NORMAL=normalize(NORMAL-mat3(VIEW_MATRIX)*grad/max(.000001,length(cross(dx,dy))));
    ALBEDO=stone*(.79-.28*film)*(1.-.7*contact);
    if(relief_pass && !stone_head){
        ALBEDO=vec3(.039,.041,.046)*(.48+.52*unresolved)*(1.-.70*contact);
    }
    ROUGHNESS=mix(.53,.19,film);
    SPECULAR=.41+.13*film;
    // A soft spill immediately below the cafe, independent of screen-space reflections.
    float spill=exp(-1.6*abs(abs(tram.y)-1.12))*(1.-smoothstep(3.,4.5,abs(tram.x)));
    EMISSION=vec3(.075,.035,.01)*spill*evening*(.5+film)*(1.-contact);
    if(plaza_detail){
        float seam=stone_head ? 1.-face : setts(tram,pixel);
        if(relief_pass && !stone_head){
            seam=mix(.82,.27,unresolved);
        }
        float west_box=relief_pass?-1.70:-3.5;
        vec2 box=vec2(min(abs(tram.x-west_box),abs(tram.x-3.5)),abs(tram.y+1.723))-vec2(.893,.423);
        float planter=length(max(box,vec2(0.)));
        float shadow=1.-smoothstep(.02,.45,planter);
        vec3 up=vec3(-.0145915,.999542,.026485);
        vec3 true_normal=mat3(INV_VIEW_MATRIX)*NORMAL;
        float variance=mix(.119,.031,film)*(1.-unresolved);
        vec3 surface_up=normalize(mix(up,true_normal,variance));
        vec3 ray=reflect(normalize(world_pos-CAMERA_POSITION_WORLD),surface_up);
        // Texture and seams break up the image into short, stable highlights.
        ray.xz+=vec2(ray.z,-ray.x)*(.046*(slab-.09)+.004*low+.021*level+.016*frost);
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
        float ripple=clamp(.79+.73*frost+.22*rake+.13*level,.34,1.);
        float wet=(.17+.83*film)*(.21+.79*ripple)*(1.-(.76-.25*film)*seam);
        float skirt=1.-smoothstep(.0,.74,length(max(abs(tram-vec2(.06,-.31))-vec2(4.62,1.14),vec2(0.))));
        ALBEDO*=(1.-.68*max(skirt,shadow))*(1.-.42*seam);
        EMISSION*=1.-.71*skirt;
        ROUGHNESS=mix(max(.17,ROUGHNESS-.07),.68,seam);
        if(relief_pass){
            vec2 plane=(world_pos.xz+vec2(0.,32.))/vec2(50.,40.);
            vec2 baked=texture(visibility_map,plane).rg;
            wet*=clamp(.97+frost*1.59-.67*rake+.34*quartz,.35,1.37);
            // Slush wicks into recessed grooves beyond the raised snow.
            // A coarse, discontinuous fringe leaves wet stone visible.
            float sweep=1.-smoothstep(.50,1.06,abs(tram.x+3.302));
            float width=mix(2.42,1.65,smoothstep(3.65,5.67,abs(tram.x)));
            width-=.31*(1.-smoothstep(1.31,2.88,abs(tram.x)));
            float dist=abs(tram.y+width+.61*sweep+.21*rake+.14*frost);
            float contact_snow=(1.-smoothstep(.063,.52,dist))*(1.-smoothstep(9.8,14.4,abs(tram.x+4.)));
            float clot=smoothstep(.047,.321,quartz+.77*rake+.81*frost+.12*seam);
            float salt=contact_snow*clot*(.25+.75*seam);
            ALBEDO=mix(ALBEDO,vec3(.38,.424,.495),salt);
            wet*=1.-.79*salt;
            ROUGHNESS=mix(ROUGHNESS,.68,salt);
            lamps+=.64*(glint(ray,vec3(23.95,4.384,-7.5),.061)
                       +glint(ray,vec3(22.85,3.764,-7.5),.061));
            // Break the broad highlights into a bright centre and a softer
            // edge. Avoid pixel-sized sine ripples at grazing view angles.
            float wet_core=smoothstep(.36,.92,lamps);
            float groove=mix(1.,.24,smoothstep(.10,.43,pixel));
            lamps*=1.+wet_core*.32*groove;
            shops*=1.10+.56*smoothstep(.33,.90,shops);
            lamps*=1.-.91*baked.g;
            // The sleeper ends and wheel contact patches darken the
            // actual paving. Blend occlusion out between the timbers.
            float tie=abs(mod(tram.x+.285,.57)-.285);
            if(abs(tram.x)>3.59)tie=abs(abs(tram.x)-3.758);
            float ballast=(1.-smoothstep(.05,.28,tie))*(1.-smoothstep(.66,.91,abs(tram.y)));
            ballast*=1.-smoothstep(3.78,4.04,abs(tram.x));
            vec2 wheel=vec2(abs(tram.x)-2.30,abs(tram.y)-.696);
            ballast=max(ballast,1.-smoothstep(.13,.41,length(wheel)));
            ballast=max(ballast,(1.-smoothstep(.03,.16,abs(abs(tram.y)-.502)))*(1.-smoothstep(3.84,4.04,abs(tram.x))));
            // The coach and its timbers block the bright environment
            // in a wet surface, even where an unshadowed room light is in
            // range. Resolve the rail ends separately from the wider body.
            float girder=length(max(abs(tram)-vec2(3.90,.736),vec2(.0)));
            float chassis=length(max(abs(tram)-vec2(4.49,1.04),vec2(.0)));
            vec2 pier=abs(tram)-vec2(4.088,.782);
            float stand=1.-smoothstep(.09,.39,length(pier));
            float under=max(1.-smoothstep(.0,.34,girder),1.-smoothstep(.0,1.15,chassis));
            float shade=max(max(shadow,stand),max(under,max(.89*ballast,.85*baked.r)));
            vec2 stair=tram-vec2(-3.302,-1.499);
            vec2 stair_edge=max(abs(stair)-vec2(.44,.431),vec2(.0));
            float entry=1.-smoothstep(.0,.235,length(stair_edge));
            float leg=length(vec2(abs(stair.x)-.365,mod(stair.y+.142,.284)-.142));
            float feet=(1.-smoothstep(.04,.137,leg))*(1.-smoothstep(.30,.46,abs(stair.y)));
            shade=max(shade,max(.64*entry,feet));
            ALBEDO*=1.-.44*entry-.30*feet;
            // Contact under the nearest bench feet, down to sub-texel
            // widths in the larger baked visibility field.
            vec2 seats=vec2(.620,.189);
            float bench=min(length(abs(tram-vec2(9.328,.064))-seats),
                            length(abs(tram-vec2(10.660,-2.030))-seats));
            bench=min(bench,length(abs(tram-vec2(18.745,-1.891))-seats));
            bench=min(bench,length(abs(tram-vec2(-25.031,-1.360))-seats));
            float foot=1.-smoothstep(.032,.19,bench);
            shade=max(shade,max(foot*.93,smoothstep(.04,.57,baked.r)*.63));
            AO=1.-.49*shade;
            AO_LIGHT_AFFECT=.62;
            ALBEDO*=(1.+frost*.69)*(1.-.55*ballast)*(1.-.38*baked.r-.15*dusk_shadow*baked.g);
            wet*=1.-max(shade,.86*baked.g);
            EMISSION*=1.-.87*shade;
            EMISSION+=vec3(.047,.054,.072)*shade*dusk_shadow*(1.-.26*ballast);
            float bounce=exp(-2.31*abs(abs(tram.y)-1.18))*(1.-smoothstep(3.2,5.1,abs(tram.x)));
            EMISSION+=vec3(.116,.059,.019)*bounce*dusk_shadow*(1.-.72*shade);
            // Under-resolved bevels average towards the broad wet face.
            // Keep the grazing sky term below independent of the direct
            // highlights. This avoids duplicate reflections in Compatibility.
            ROUGHNESS=clamp(ROUGHNESS+.17*frost+.076*rake+.09*unresolved+.52*shade,.17,.97);
            SPECULAR=mix(.105,.268,film)*(1.-shade);
            // Cool, low-frequency sky reflection remains in the water
            // between the warmer window and lantern reflections.
            float grazing=1.-clamp(ray.y,0.,1.);
            float fresnel=.032+.195*pow(grazing,4.);
            float sky=film*fresnel*(1.-shade)*(1.-baked.r)*(1.-.77*seam);
            EMISSION+=vec3(.372,.431,.549)*sky*dusk_shadow;
            // Accept diffuse sky and snow bounce across a rough reflection
            // cone even outside the narrow direct lantern lobes.
            float broad=(.78+.22*grazing)*(.87+.22*film+.29*frost+.16*level);
            broad*=(1.-.61*shade)*(1.-.21*seam)*(1.+.18*quartz);
            vec3 overcast=OUTPUT_IS_SRGB?vec3(.146,.159,.178):vec3(.058,.068,.084);
            EMISSION+=overcast*broad*dusk_shadow;
        }
        vec3 reflected=visible*wet*(vec3(.72,.39,.166)*shops*twilight+vec3(1.41,.83,.31)*lamps);
        if(relief_pass){
            // Preserve a warm core as the two lantern lobes overlap.
            reflected*=1.14/(1.+reflected.r*.43);
        }
        EMISSION+=reflected;
    }
}
