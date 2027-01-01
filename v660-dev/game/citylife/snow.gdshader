shader_type spatial;
render_mode depth_draw_never, shadows_disabled;
uniform sampler2D shelter : filter_nearest,repeat_disable;
uniform bool legacy_shelter=true;
uniform float cover=.4;
uniform bool square_detail=false;
uniform bool rail_only=false;
uniform bool granite_kerb=false;
uniform bool walkway=false;
uniform bool square_contacts=false;
uniform sampler2D old_tracks : filter_linear_mipmap_anisotropic,repeat_disable,hint_default_black;
uniform sampler2D prints : filter_linear,repeat_disable,hint_default_black;
uniform vec3 print_center=vec3(0.);
uniform float print_span=10.;
varying vec3 wp;
varying vec3 wn;
uniform bool relief_pass=false;
uniform sampler2D visibility_map : filter_linear_mipmap_anisotropic,repeat_disable,hint_default_black;
uniform sampler2D micro_map : filter_linear_mipmap_anisotropic,repeat_enable;
uniform sampler2D powder_map : filter_linear_mipmap_anisotropic,repeat_enable;
uniform float dusk_shadow=0.;
uniform float restaurant_lit=0.;
uniform vec4 display_mask=vec4(0.);
// Illumination through the openings on D658. Each pool fans out across
// the sloping footpath from the base of its window, in facade coordinates.
float display_spill(vec2 pavement) {
    float depth=max(.0,pavement.y);
    vec4 delta=(pavement.x-vec4(31.306,28.057,24.858,21.757))
                /(vec4(.62,.67,.67,.91)+.21*depth);
    vec4 light=exp(-delta*delta*1.41)*display_mask;
    return dot(light,vec4(.94,1.,1.24,1.52))*exp(-.30*depth*depth)
            *smoothstep(.0,.24,depth);
}
vec2 tram_frame(vec2 p){
    vec2 delta=p-vec2(27.983,-18.802);
    return vec2(dot(delta,vec2(.89879,-.43837)),dot(delta,vec2(.43837,.89879)));
}
float grid_edge(vec2 q){
    return min(11.-abs(q.x+4.),3.25-abs(q.y+6.75));
}
float kerb_reach(vec2 p){
    return smoothstep(.0,8.,min(53.-abs(p.x-22.),36.-abs(p.y+17.)));
}
void vertex(){
    // Underlying slabs and setts sit at grades .082 and .091. The .095
    // kerb used to cut through their snow. Join the layers above its lip.
    float lift=.011;
    if(square_detail && !walkway){lift=rail_only?.015:.024;}
    // The displaced windrow already has its full thickness. A 24 mm
    // normal offset on a steep face would push a ghost edge over the setts.
    if(relief_pass && square_detail && !walkway && !rail_only && UV2.x<-.95)lift=.0008;
    // Slabs at grade .075 continue underneath both the square flags
    // (.082) and the setts (.091). Keep the extra film below both so
    // only one layer receives the footprints at the overlap.
    if(relief_pass && walkway)lift=.005;

    if(relief_pass && square_detail && !walkway && !rail_only && UV2.x>1.5){
        // The centre grid shares the flagstone datum at its perimeter.
        // Settle compacted tracks, raise the kicked-up powder, and displace
        // live player impressions. Normals below add sub-grid relief.
        vec2 pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
        vec2 q=tram_frame(pos);
        vec2 track=textureLod(old_tracks,(q+vec2(16.,10.))/vec2(24.,12.),.6).rg;
        vec2 pressed=textureLod(visibility_map,(pos+vec2(0.,32.))/vec2(50.,40.),.0).ba;
        vec2 crust=textureLod(micro_map,pos/2.8,2.4).rg-.5;
        vec2 walking=(pos-print_center.xz)/print_span+.5;
        float fresh=textureLod(prints,clamp(walking,.0,1.),.0).r;
        float compressed=max(fresh,max(track.x,pressed.x));
        float ploughed=max(track.y,pressed.y)*(1.-compressed);
        // The base grid already contains wind folds. Leave a thin layer
        // above the slab in a trough even under a freshly loaded heel.
        float crust_depth=textureLod(powder_map,pos/4.8,1.85).a-.5;
        float relief=.015+dot(crust,vec2(.013,.019))+.021*ploughed-.030*compressed;
        relief+=.040*crust_depth*(1.-compressed);
        lift+=clamp(relief,-.009,.039)*smoothstep(0.,.42,grid_edge(q));
    }
    // A normal offset separates the vertical side from the chamfer.
    // Keep frost attached to both faces of the same kerb.
    if(granite_kerb && relief_pass){
        vec2 pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
        lift=mix(lift,.002,kerb_reach(pos));
    }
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
float ground_segment(vec2 p,vec2 a,vec2 b){
    vec2 d=b-a;
    return length(p-a-d*clamp(dot(p-a,d)/dot(d,d),0.,1.));
}
// Outside the coach, the strip curves round both rows of benches.
// Use the actual imported joints in tram coordinates, including the
// returns at both ends, so the snow band has a constant metric width.
float strip_margin(vec2 q){
    float edge=4.;
    if(q.x>0.){
        edge=min(edge,ground_segment(q,vec2(5.290,-3.204),vec2(13.116,-3.281)));
        edge=min(edge,ground_segment(q,vec2(13.116,-3.281),vec2(18.548,-4.154)));
        edge=min(edge,ground_segment(q,vec2(18.548,-4.154),vec2(22.410,-5.609)));
        edge=min(edge,ground_segment(q,vec2(22.410,-5.609),vec2(25.223,-7.574)));
        edge=min(edge,ground_segment(q,vec2(25.223,-7.574),vec2(23.166,-4.498)));
        edge=min(edge,ground_segment(q,vec2(23.166,-4.498),vec2(20.799,-2.686)));
        edge=min(edge,ground_segment(q,vec2(20.799,-2.686),vec2(17.682,-1.239)));
        edge=min(edge,ground_segment(q,vec2(17.682,-1.239),vec2(14.263,-.310)));
        edge=min(edge,ground_segment(q,vec2(14.263,-.310),vec2(8.976,.263)));
        edge=min(edge,ground_segment(q,vec2(8.976,.263),vec2(3.014,.322)));
    }else{
        edge=min(edge,ground_segment(q,vec2(-12.452,-3.327),vec2(-21.841,-3.085)));
        edge=min(edge,ground_segment(q,vec2(-21.841,-3.085),vec2(-30.789,-3.369)));
        edge=min(edge,ground_segment(q,vec2(-30.789,-3.369),vec2(-34.592,-3.556)));
        edge=min(edge,ground_segment(q,vec2(-34.592,-3.556),vec2(-32.784,-1.561)));
        edge=min(edge,ground_segment(q,vec2(-32.784,-1.561),vec2(-30.463,-.615)));
        edge=min(edge,ground_segment(q,vec2(-30.463,-.615),vec2(-27.402,-.049)));
        edge=min(edge,ground_segment(q,vec2(-27.402,-.049),vec2(-21.586,.192)));
        edge=min(edge,ground_segment(q,vec2(-21.586,.192),vec2(-13.61,.188)));
        edge=min(edge,ground_segment(q,vec2(-13.61,.188),vec2(-4.962,.326)));
    }
    return edge;
}
uniform bool diag_grain_off=false;
void fragment(){
    float h=texture(shelter,(wp.xz+vec2(180.,250.))/vec2(512.,384.)).r*80.-10.;
    vec2 q=tram_frame(wp.xz);
    // The coarse district shelter texture includes the tram roof. Within
    // this footprint use the measured body and planter masks instead.
    bool windrow=relief_pass && square_detail && !walkway && !rail_only && UV2.x<-.95;
    bool apron=relief_pass && square_detail && !walkway && abs(q.x)<15.8 && abs(q.y)<10.1;
    bool rear_slab=relief_pass && walkway && abs(q.x)<13.5 && abs(q.y-2.6)<3.1;
    // The nearest-filtered city shelter mask has square pixels large
    // enough to cross the ashlar face. In the surveyed slab strip use
    // the actual wall plane, retaining the mask for interior courtyards.
    vec2 palace_offset=wp.xz-vec2(-.5,6.17);
    vec2 wall_uv=vec2(dot(palace_offset,vec2(.908136,-.418674)),
                      dot(palace_offset,vec2(-.418674,-.908136)));
    bool frontage=walkway && relief_pass && wall_uv.x>.04 && wall_uv.x<37.94 &&
        wall_uv.y>-.11 && wall_uv.y<1.46;
    // A shelter texel is 50 cm wide. At Katedralna 4, cut the snow
    // against the measured foot of the walls rather than the pixel grid.
    float corner_gap=2.;
    if(relief_pass && walkway && abs(wp.x-73.)<15. && abs(wp.z+42.)<12.){
        vec2 elbow=vec2(65.16,-34.87);
        corner_gap=min(ground_segment(wp.xz,vec2(59.455,-32.258),elbow),
                       ground_segment(wp.xz,elbow,vec2(63.095,-40.558)));
        corner_gap=min(corner_gap,ground_segment(wp.xz,vec2(63.095,-40.558),vec2(86.414,-52.338)));
    }
    // The opposite return follows the side facing the benches. Its
    // normal points towards negative X. Keep this strip on the outer
    // side so the snow cannot travel underneath the basement windows.
    if(relief_pass && walkway && wn.y>.94 && abs(wp.x-66.)<10. && abs(wp.z+17.)<17.){
        vec2 delta=wp.xz-vec2(59.455,-32.258);
        float along=dot(delta,vec2(.382979,.923757));
        float outside=dot(delta,vec2(-.923757,.382979));
        // The adjoining Targowa 2 plinth is parallel and 62 mm
        // proud. Targowa 4 turns away after the 27.236 m joint.
        float line=along<11.724?.0:(.062-.203*max(.0,along-27.236));
        if(along>-.025 && along<31.12 && outside>line-.018)
            corner_gap=min(corner_gap,max(0.,outside-line));
    }
    // Surface 1 of Street stonework, in the two DB25 elevation frames.
    // Replace the 50 cm shelter texels only on the outward pavement.
    vec2 side_delta=wp.xz-vec2(-24.4078,-.0695);
    vec2 side_uv=vec2(dot(side_delta,vec2(.87894326,-.47692634)),
                      dot(side_delta,vec2(.47692634,.87894326)));
    float side_grade=.025472*side_uv.x-.016325*side_uv.y-.279558;
    bool slab=relief_pass && walkway && wn.y>.94;
    vec2 hotel_delta=wp.xz-vec2(25.142,-30.016);
    vec2 hotel_plane=vec2(dot(hotel_delta,vec2(.923077,-.384615)),dot(hotel_delta,vec2(.384615,.923077)));
    float hotel_sill=.042+.019*hotel_plane.x;
    float hotel_grade=wp.y-.081-dot(wp.xz,vec2(.014596,-.026497));
    // The stone plaza flags (106 mm with snow) end part-way across
    // the shop. The adjacent pavement film is only 80 mm above datum.
    // Avoid cutting either down to the half-metre shelter texels.
    bool hotel_walk=relief_pass && square_detail && wn.y>.94 && !rail_only &&
        hotel_plane.x>-.02 && hotel_plane.x<23.97 && abs(hotel_grade)<.032 &&
        hotel_plane.y>hotel_sill-.034 && hotel_plane.y<hotel_sill+1.35;
    // The corner of the hotel turns twice over two short courses,
    // just beyond the last storefront. Use the actual masonry edges.
    if(slab && abs(hotel_grade)<.032 && hotel_plane.x>23.86 && hotel_plane.x<26.2){
        vec2 a=vec2(23.884,.405);
        vec2 b=vec2(24.656,-.043);
        vec2 c=vec2(24.996,-1.);
        float edge=min(ground_segment(hotel_plane,a,b),ground_segment(hotel_plane,b,c));
        float outside=hotel_plane.y+.58*(hotel_plane.x-a.x)-a.y;
        outside=max(outside,hotel_plane.y+2.815*(hotel_plane.x-b.x)-b.y);
        if(outside>-.03 && hotel_plane.y>=c.y)corner_gap=min(corner_gap,edge);
    }
    // Continue through the recessed joint to DB25 surface 0. Its
    // ochre front is 8 cm behind the datum. The 1.41 m passage has
    // returns reaching z=-1.02 and shares the same sloping pavement.
    bool recess=side_uv.x> -1.414 && side_uv.x<.003;
    float frontage_z=recess?-1.018:(side_uv.x<.0?-.081:.0);
    bool side_walk=slab && side_uv.x> -19.47 && side_uv.x<12.54 &&
        side_uv.y>frontage_z-.018 && side_uv.y<1.53 && abs(wp.y-side_grade)<.041;
    // DC6D. Ground plane fitted to Street stonework, surface 1.
    // The five shop openings sit behind the wall. Stop at the recessed
    // door or the plinth so the snow cannot run under the display floor.
    vec2 store_delta=wp.xz-vec2(34.,-9.76);
    vec2 store_uv=vec2(dot(store_delta,vec2(.903669,-.428232)),
                       dot(store_delta,vec2(.428232,.903669)));
    float store_grade=.82965+.024543*store_uv.x-.017695*store_uv.y;
    bool store_entry=store_uv.x>7.526 && store_uv.x<9.636;
    // On the uphill end the pavement overtops the sill. Continue the
    // cover up to its inset frame (18 cm), but keep the glass clear.
    float store_edge=store_entry?.41:
        ((store_uv.x>13.68 && store_uv.x<16.916)?.185:.021);
    bool targowa_walk=slab && store_uv.x>-.018 && store_uv.x<17.602 &&
        store_uv.y> -1.72 && store_uv.y<store_edge &&
        abs(wp.y-store_grade)<.04;
    vec2 veranda_delta=wp.xz-vec2(-13.525,-6.0683);
    vec2 veranda=vec2(dot(veranda_delta,vec2(-.4637,-.886)),dot(veranda_delta,vec2(.886,-.4637)));
    bool square_walk=slab && veranda.x>-.11 && veranda.x<32.8 && veranda.y>.49 && veranda.y<1.96;
    bool kerb=granite_kerb && relief_pass && wn.y>-.11 &&
        abs(wp.x-22.)<53. && abs(wp.z+17.)<36.;
    // Zydowska 7. The 50 cm shelter map samples the high edge over
    // the exposed lower slope. Keep masking the wall and pavement below.
    vec3 step_delta=wp-vec3(315.58,16.364,-132.58);
    bool lower_roof=wn.y>.80 && abs(step_delta.x)<.80 && abs(step_delta.z)<1.70 &&
        abs(dot(step_delta,vec3(.490,.863,-.126)))<.04;
    // Measured planes at Zydowska 6 and the two south ledges at 4.
    // Constrain the exception to the roof skin above the street.
    if(wn.y>.88 && wp.x>286.36 && wp.x<305.81 && wp.z> -157.84 && wp.z< -140.10 && wp.y>15.1){
        vec3 pharmacy=wp-vec3(293.8497,15.2241,-141.26);
        vec3 edge4=wp-vec3(288.88,17.9741,-142.3405);
        lower_roof=lower_roof ||
            (wp.x>289.98 && wp.z< -141.20 && abs(dot(pharmacy,vec3(.0929,1.,.3707)))<.04) ||
            (wp.x<293.90 && wp.z> -143.38 && abs(dot(edge4,vec3(.0522,1.,.2411)))<.04) ||
            (wp.x<293.30 && wp.z> -152.88 && abs(dot(edge4,vec3(.078,1.,.3283))-2.06)<.047);
    }
    if((wn.y<.40 && !kerb) || (!lower_roof && !hotel_walk && !targowa_walk && !side_walk && !square_walk && !frontage && corner_gap>1.12 && !apron && !rear_slab && legacy_shelter && wp.x> -179. && h>wp.y+1.6))discard;
    // The stones share a material with their mortar. Only draw snow
    // once, on the continuous receiving surface.
    if(rail_only && UV2.x>.01)discard;
    if(apron && !rail_only && UV2.x<1.5 && grid_edge(q)>.012)discard;
    vec2 p=wp.xz;
    // Slabs at Krakowska and Batorego share surface 1 with the palace
    // pavement. The detailed winter pass covers this continuous mesh.
    // Keep the limited footprint for the previous comparison profile.
    vec2 pavement=wall_uv;
    if(walkway && !relief_pass && (abs(pavement.x-21.)>21. || abs(pavement.y-10.)>10.))discard;
    float broad=drift(p*.49+drift(p*.22)*1.6);
    float ridge=drift(p*vec2(4.1,1.3)+broad);
    // Attenuate detail below one screen pixel before taking height derivatives.
    float pixel=max(length(dFdx(p)),length(dFdy(p)));
    float frost=mix(drift(p*25.),.5,smoothstep(.009,.042,pixel));
    ridge=mix(ridge,.5,smoothstep(.058,.30,pixel));
    float patch=.44*broad+.32*ridge+.24*frost;
    float opacity=smoothstep(.03,.70,patch+.37*cover)*smoothstep(.40,.87,wn.y);
    float near_detail=diag_grain_off?0.:1.-smoothstep(4.,24.,length(wp-CAMERA_POSITION_WORLD));
    float crust=diag_grain_off?0.:(drift(p*7.8+ridge)-.5)*(1.-smoothstep(.026,.13,pixel));
    float relief=.55*broad+.29*ridge+.09*frost+.15*crust;
    float compression=0.;
    float lip=0.;
    float slush=0.;
    float contact=0.;
    float bank=0.;
    float plaza=0.;
    // Separate material on the cobbled tram strip. The snow layer there
    // must taper to zero, not extend along the rest of the wet paving.
    float spread=rail_only?0.:1.;
    if(square_detail){
        vec2 map_uv=(q+vec2(16.,10.))/vec2(24.,12.);
        float grade=wp.y-dot(p,vec2(.014596,-.026497));
        vec2 edge=min(map_uv,1.-map_uv)*vec2(24.,12.);
        plaza=smoothstep(.02,1.15,min(edge.x,edge.y))*(1.-smoothstep(.08,.30,abs(grade-.096)));
        vec2 map_dx=dFdx(map_uv),map_dy=dFdy(map_uv);
        // Keep derivatives coherent where the 24 m track field fades
        // into the continuous snow. Never differentiate a masked step.
        vec2 micro_dx=dFdx(p)/2.8,micro_dy=dFdy(p)/2.8;
        float falloff=smoothstep(.001,.21,plaza);
        if(plaza>.001){
            vec2 boot=textureGrad(old_tracks,map_uv,map_dx,map_dy).rg;
            float imprint=boot.r;
            lip=boot.g*(1.-imprint)*plaza;
            // Preserve faint scuffs after filtering a partial tread at
            // walking height, without generating a hard outline.
            compression=imprint*(1.60-.60*imprint)*plaza;
            // Only snow thrown forward by the boot forms a lit lip.
            // A screen-space outline would read as a punched hole.
            bank=.28*lip;
            // Box centers measured in the two soil meshes, not in camera space.
            float west=relief_pass?-1.70:-3.5;
            vec2 box=vec2(min(abs(q.x-west),abs(q.x-3.5)),abs(q.y+1.723))-vec2(.893,.423);
            float planter=length(max(box,vec2(0.)));
            float car=length(max(abs(q)-vec2(4.49,.96),vec2(0.)));
            contact=plaza*max(.60*(1.-smoothstep(0.,.39,planter)),.72*(1.-smoothstep(0.,1.16,car)));
            float edge_noise=.29*(ridge-.5)+.52*(broad-.5)+.11*crust;
            float width=mix(2.42,1.65,smoothstep(3.65,5.67,abs(q.x)));
            if(relief_pass){width-=.31*(1.-smoothstep(1.31,2.88,abs(q.x)));}
            float swept=relief_pass?1.-smoothstep(.55,.91,abs(q.x+3.302)):0.;
            float border=q.y+width+edge_noise+.61*swept;
            float cap=1.-smoothstep(.055,.60,planter+edge_noise*.38);
            float fringe=1.-smoothstep(-.25,.04,abs(border)-.22);
            bank+=plaza*max(fringe*.85,cap);
            // Show bare stone along the cleared walkway between the drifts.
            float snow=1.-smoothstep(-.10,.21,border);
            snow=max(snow,cap)*(smoothstep(.08,.49,car));
            if(relief_pass){
                // Local thaw line. Salt and loose snow extend beyond the
                // windrow, with smaller isolated pieces among the setts.
                vec4 blades=textureGrad(micro_map,p/2.8,micro_dx,micro_dy);
                float fleck=dot(blades.rgb-.5,vec3(.62,.42,.19));
                float line=border+1.41*fleck+.21*(frost-.5)+.086*crust;
                float rear=.135-q.y-fleck*.58;
                float margin=min(line,rear);
                snow=1.-smoothstep(-.112,.163,margin);
                snow=max(snow,cap)*smoothstep(.0,.32,car);
                snow=max(snow,.78*smoothstep(.15,.43,fleck)*(1.-smoothstep(.14,.72,margin))*smoothstep(.0,.42,car));
                slush=plaza*(1.-smoothstep(.03,.38,abs(margin)));
                bank=mix(bank,(.15*fringe+.33*cap)*falloff,.82);
            }
            spread=mix(spread,snow,plaza);
            relief+=.87*bank-.66*compression+.49*crust*falloff;
            // Diffuse penumbra cast away from the lamps by the two planters.
            vec2 behind=vec2(min(abs(q.x-.18-west),abs(q.x-.18-3.5)),abs(q.y+1.99))-vec2(.87,.41);
            float shade=1.-smoothstep(.0,.50,length(max(behind,vec2(0.))));
            contact=max(contact,.38*plaza*shade);
            if(walkway){spread=1.;}
        }
    }
    // Dirty, partly transparent snow extends beyond the raised drifts.
    // Bind this skirt to the stone strip and the surveyed bench frames.
    float outer_strip=0.;
    if(relief_pass && rail_only){
        vec2 seat=q-vec2(-25.031,-1.347);
        if(q.x>0.)seat=q-(q.x>14.?vec2(18.745,-1.878):
            (q.y>-.89?vec2(9.328,.077):vec2(10.660,-2.017)));
        float run=abs(seat.x+.062*crust);
        float back=abs(seat.y+.22+.086*crust+.103*(ridge-.5));
        float shelf=(1.-smoothstep(.61,1.27,run))*(1.-smoothstep(.14,.49,back));
        float flecks=smoothstep(.24,.79,patch+.35*crust);
        spread=max(spread,shelf*(.16+.63*flecks));
        slush=max(slush,shelf*.72);
        float fringe=max(smoothstep(5.35,7.24,q.x),smoothstep(12.1,15.3,-q.x));
        outer_strip=fringe;
        if(fringe>.0){
            float corner=max(smoothstep(21.3,24.5,q.x),smoothstep(30.,33.8,-q.x));
            // The outermost paving stones are cut from a different mesh.
            // Keep the joint covered and let the rim thin over the heads.
            float joint=strip_margin(q);
            float gap=joint+.39*crust+.32*(ridge-.5)+.47*(broad-.5);
            float rim=1.-smoothstep(.067,.49+.16*flecks,gap);
            float soft_edge=1.-smoothstep(.118,.49,joint);
            float lay=fringe*max(corner,mix(rim*(.64+.36*flecks),1.,soft_edge));
            // Union of the salt line and the old track field. Neither film
            // should thin out at the geometric seam between paving meshes.
            spread+=lay*(1.-spread);
            slush=max(slush,.55*lay*(1.-corner)*(1.-soft_edge));
        }
    }
    if(windrow){
        // Wet snow becomes translucent where the opaque bed meets stone.
        // Cut back the last few millimetres with world-locked grain.
        float ice=clamp(UV2.y+.27*crust+.17*(frost-.5),0.,1.);
        slush=max(slush*.50,1.-ice);
        spread=smoothstep(-.22,.72,ice)*(.65+.35*ice);
    }
    vec3 n=normalize(cross(dFdx(wp),dFdy(wp)));
    if(relief_pass && square_detail && !walkway && !rail_only && UV2.x>1.5){
        // The moving pressure field displaces vertices every stride.
        // Reconstruct its slope here so depressions and the thrown ridges
        // respond to light from either direction as the viewer turns.
        vec3 face=mat3(VIEW_MATRIX)*(n.y<.0?-n:n);
        NORMAL=normalize(mix(NORMAL,face,.67));
    }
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
    if(relief_pass){
        vec2 plane=(p+vec2(0.,32.))/vec2(50.,40.);
        vec2 edge_dist=min(plane,1.-plane);
        float mask=smoothstep(.0,.055,min(edge_dist.x,edge_dist.y));
        mask*=1.-smoothstep(.2,.8,abs(wp.y-.10-dot(p,vec2(.014596,-.026497))));
        // The visibility atlas ends at x=0, x=50 and z=-32. Keep its
        // lighting and contact mask, but carry the same snow material
        // down the three streets, fading over metres along their axes.
        float coat=max(mask,outer_strip);
        float east=0.;
        if(!rail_only && !windrow && wn.y>.94 &&
           abs(wp.y-.055-dot(p,vec2(.014596,-.026497)))<.072){
            float west=ground_segment(p,vec2(4.,-7.),vec2(-18.,7.));
            float walowa=ground_segment(p,vec2(43.,-25.),vec2(65.,-36.));
            float targowa=ground_segment(p,vec2(54.,-24.),vec2(68.,4.));
            float wind_edge=2.1*(broad-.5);
            east=1.-smoothstep(9.,18.,min(walowa,targowa)+wind_edge);
            coat=max(coat,max(east,1.-smoothstep(9.,18.,west+wind_edge)));
        }
        vec4 baked_snow=texture(visibility_map,plane);
        vec2 shadow=baked_snow.rg;
        float packed_lane=baked_snow.b;
        float kicked_up=baked_snow.a*(1.-packed_lane);
        vec4 micro=texture(micro_map,p/2.8);
        if(diag_grain_off){micro=vec4(.5);}
        float chalk=(micro.r-.5)*.88+(micro.g-.5)*.43;
        // The large shadow is the projected silhouette of the tram seen from
        // both lanterns. Ambient occlusion also works at noon and in shadow.
        float shade=mask*min(.76,.77*shadow.r+.16*shadow.g*dusk_shadow);
        // A second larger, rotated scale breaks up the tile repetition.
        vec4 packed_snow=texture(micro_map,vec2(.8*p.x-.6*p.y,.6*p.x+.8*p.y)/6.7);
        if(diag_grain_off){packed_snow=vec4(.5);}
        float wind=(packed_snow.g-.5)*.8+(packed_snow.r-.5)*.6;
        float mash=smoothstep(.35,.85,.66*packed_snow.b+.34*micro.b);
        // Use the measured grade for the bed and filtered powder slopes
        // for its broken top layer. The two samples have different scales,
        // directions and wind exposure, both fixed to world coordinates.
        vec4 snow_a=texture(powder_map,p/4.8);
        mat2 prevailing=mat2(vec2(.8,.6),vec2(-.6,.8));
        vec4 snow_b=texture(powder_map,(prevailing*p)/8.71);
        if(diag_grain_off){snow_a=vec4(.5);snow_b=vec4(.5);}
        float exposure=clamp(.61+1.15*wind-.66*chalk,.11,.95);
        vec2 drift_slope=mix(transpose(prevailing)*(snow_b.rg-.5),snow_a.rg-.5,exposure);
        float cavity=mix(snow_b.b,snow_a.b,exposure);
        float kicked=mix(snow_b.a,snow_a.a,exposure)-.5;
        float pressure=max(compression,packed_lane);
        float pushed=max(kicked_up,lip)*(1.-pressure);
        // The principal contrast comes from displaced snow and cavities.
        // Diffuse sky prevents a uniformly blue shadow in the foreground.
        // With old prints the loose snow backfills the broad scuff.
        // Leave the displaced rim and tighter, freshly made tread intact.
        float settled=packed_lane*packed_lane;
        float cave=clamp(.332*compression+.295*settled+.15*slush,.0,.46);
        float loose=coat*(1.-.49*pressure)*(1.-.54*slush)*(.76+.24*smoothstep(.04,.44,pressure+pushed));
        float sheltered=clamp((cavity-.24)*.81-.115*kicked,-.087,.34);
        float grain_light=clamp(1.+.048*wind+.145*chalk-.015*mash+.082*(micro.a-.5),.80,1.19);
        vec3 clean=vec3(.84,.868,.97)*grain_light;
        clean*=vec3(.959,.972,.965)*(1.+pushed*.19+.047*bank);
        clean*=1.-loose*sheltered;
        // Diffuse blue-hour fill is weaker on the open bed than by the lanterns.
        clean*=1.-dusk_shadow*vec3(.038,.027,.039)*(1.-.72*slush);
        clean*=1.-.62*contact;
        clean*=1.-vec3(.98,.96,.85)*cave;
        clean=mix(clean,clean*vec3(.84,.80,.72),slush*.64+pressure*.16);
        float micro_height=.005*chalk+.008*wind-.003*mash+.016*pushed-.020*pressure;
        // Wet granular patches retain local clots of powder; thin gaps
        // between the clots show darker water at the stone interface.
        micro_height+=slush*(.006*wind+.011*chalk-.004*mash);
        vec3 dp=dFdx(wp),dq=dFdy(wp);
        vec3 slope=dFdx(micro_height)*cross(dq,n)+dFdy(micro_height)*cross(n,dp);
        vec3 detail=mat3(VIEW_MATRIX)*slope/max(.000001,length(cross(dp,dq)));
        vec3 granules=mat3(VIEW_MATRIX)*vec3(drift_slope.x,0.,drift_slope.y);
        NORMAL=normalize(NORMAL-coat*clamp(detail,vec3(-.43),vec3(.43))-loose*granules*1.66);
        vec3 sky=mat3(VIEW_MATRIX)*normalize(vec3(-.54,.72,.44));
        float sky_dot=dot(NORMAL,sky);
        clean*=clamp(1.+.55*(sky_dot-.72),.64,1.19);
        ALBEDO=mix(ALBEDO,clean,coat);
        ALBEDO*=vec3(1.)-vec3(.84,.79,.71)*shade;
        if(square_detail){
            ALPHA=mix(ALPHA,clamp(.40+cover*.91-.26*slush-.14*pressure,.05,.996)*spread,coat);
        }else if(east>.0 && p.x>41.){
            // Continuous cover crosses the asphalt/setts join. Preserve
            // weather and relief, without exposing a dark polygon edge.
            ALPHA=mix(ALPHA,max(ALPHA,min(.955,cover*1.36+.012)),east*smoothstep(41.,51.,p.x));
        }
        // Diffuse fill from the evening sky, attenuated at contact points.
        // The circular brick tree pit is flush with the sloped square.
        float roots=length(p-vec2(20.526,-26.48))+.072*chalk+.038*wind;
        float soil=1.-smoothstep(.76,1.08,roots);
        float canopy=1.-smoothstep(.54,2.52,roots);
        ALBEDO*=1.-mask*(.46*soil+.105*canopy);
        float open_sky=(1.-max(shade,.87*contact))*(1.-.56*soil-.12*canopy);
        EMISSION+=vec3(.149,.154,.172)*clean*coat*dusk_shadow*open_sky;
        // Partly thawed grit and hollows along the two measured kerbs
        // on the palace side of the road. Fade out at the crossings.
        if(q.y>1.92 && q.y<8.93 && q.x> -29. && q.x<20.){
            float near_kerb=q.y-(2.604+.00365*q.x-.069*max(.0,q.x-14.));
            float far_kerb=8.198+.00365*q.x-.070*max(.0,q.x-14.)-q.y;
            float kerb=min(near_kerb,far_kerb)+.097*chalk+.061*wind;
            float length_mask=smoothstep(-29.,-26.,q.x)*(1.-smoothstep(17.,20.,q.x));
            float brine=(1.-smoothstep(.0,.32,abs(kerb-.085)))*length_mask;
            float grit=smoothstep(.04,.31,chalk+.17*wind+.11*mash);
            ALBEDO*=1.-brine*(.094+.19*grit);
            ROUGHNESS=mix(ROUGHNESS,.44,brine*(.43+.54*grit));
            ALPHA*=1.-.22*brine*grit;
        }
        if(apron){
            float bounce=exp(-1.35*abs(q.y+1.42))*(1.-smoothstep(3.2,5.6,abs(q.x)));
            EMISSION+=vec3(.287,.159,.059)*bounce*dusk_shadow*(1.-contact)*grain_light;
        }
        if(dusk_shadow>.001 && mask>.001){
            float spill=display_spill(pavement)*dusk_shadow*mask;
            EMISSION+=vec3(.275,.118,.032)*spill*grain_light;
            // Snow is a diffuse receiver, without the directional streak
            // of a wet stone. Keep the two pools under the double lantern.
            vec2 lamp=p-vec2(23.4,-7.50);
            float pool=exp(-.23*dot(lamp,lamp))*(1.-shadow.g);
            EMISSION+=vec3(.131,.073,.028)*pool*mask*dusk_shadow*grain_light;
        }
        ROUGHNESS=mix(ROUGHNESS,clamp(.84+.19*chalk-.075*mash-.22*pressure-.34*slush,.29,.97),coat);
        SPECULAR=mix(SPECULAR,.24+.11*pressure+.19*slush,coat);
    }
    if(relief_pass && square_detail){
        // Nearest bench straddles the stone edging. Continue its occlusion
        // from the wet paving onto the snow behind both feet.
        vec2 post=abs(q-vec2(9.328,.064))-vec2(.62,.189);
        float shoe=1.-smoothstep(.028,.196,length(post));
        float seat=1.-smoothstep(.0,.44,length(max(post,vec2(.0))));
        float occlusion=max(.64*shoe,.22*seat);
        // Hotel lantern. The 210 mm iron foot straddles the z=-32 m
        // atlas boundary. Use the same distance on both snow receivers.
        vec2 post_base=p-vec2(40.8996,-31.9002);
        float radius2=dot(post_base,post_base);
        if(radius2<.25 && abs(wp.y-1.535)<.085){
            float gap=sqrt(radius2)-.209;
            float core=1.-smoothstep(-.016,.121,gap);
            float fringe=1.-smoothstep(.076,.279,gap);
            float iron=.362*core+(.185+.132*dusk_shadow)*fringe;
            occlusion=max(occlusion,iron);
            SPECULAR*=1.-iron;
        }
        ALBEDO*=1.-occlusion;
        EMISSION*=1.-occlusion;
    }
    vec3 local=wp-print_center;
    vec2 uv=local.xz/print_span+vec2(.5);
    if(walkway){
        float zone=1.-smoothstep(17.,21.,abs(pavement.x-21.));
        zone*=1.-smoothstep(8.,10.,abs(pavement.y-10.));
        if(rear_slab){
            float tail=(1.-smoothstep(8.7,13.4,abs(q.x)))*(1.-smoothstep(1.5,3.05,abs(q.y-2.6)));
            // The broad granite slabs sit behind the rails. Cover the
            // coarse shelter cutout with a thin damp film below the body,
            // grading into churned snow just outside the timber footings.
            float base=length(max(abs(q)-vec2(4.62,1.04),vec2(0.)));
            float timber=length(max(abs(q)-vec2(3.90,.731),vec2(0.)));
            float bollard=length(vec2(mod(q.x+.965,1.93)-.965,q.y-2.24));
            float post_shade=(1.-smoothstep(.035,.22,bollard))*(1.-smoothstep(6.,6.38,abs(q.x)));
            float track_shade=1.-smoothstep(.0,.33,timber);
            float apron_shade=1.-smoothstep(.0,.75,base);
            float under=tail*max(post_shade*.61,max(apron_shade,track_shade));
            ALBEDO=mix(ALBEDO,vec3(.31,.33,.365)*(1.+crust*.38),under);
            ROUGHNESS=mix(ROUGHNESS,.76,under);
            SPECULAR*=1.-under;
            AO=1.-.47*under;
            AO_LIGHT_AFFECT=.64;
            EMISSION=mix(EMISSION,vec3(.070,.076,.092)*dusk_shadow,under);
            ALPHA=max(ALPHA,.994*under);
        }
        if(!relief_pass)ALPHA*=zone;
    }
    // Setts on the two streets have a zero grade offset. Slabs (+75 mm)
    // and the square have separate coatings and keep pedestrian tracks.
    if(relief_pass && square_contacts && !square_detail && !walkway){
        float datum=wp.y-dot(p,vec2(.014596,-.026497));
        float road=1.-smoothstep(.002,.006,abs(datum-.011));
        float corridor=(1.-smoothstep(31.,46.,abs(p.x)))*(1.-smoothstep(20.,32.,abs(p.y)));
        // Surveyed centre lines, in metres. Compressed wheel paths become
        // narrow wet strips interspersed with wind-blown snow at the bends.
        float line=.88*(p.y-.77+.54*p.x-.05*max(.0,p.x))+.11*sin(p.x*.62);
        float turn=.86*(p.x-.59*p.y-.57)+.08*sin(p.y*.82);
        float rut=abs(abs(line-.53)-.763);
        float fork=abs(abs(turn)-.756)+.52*smoothstep(-3.,.0,p.y);
        // Intermittent compression, wheel drift and asymmetrical shoulders.
        // Match the same pair of ruts on the two different road surfaces.
        float thaw=clamp(.54+.83*(broad-.5)+.58*(ridge-.5)+.54*crust,.0,1.);
        float width=.064+.073*thaw+.056*crust+.021*(frost-.5);
        float blur=clamp(pixel*.58,.011,.26);
        float tyre=1.-smoothstep(width-blur,width+.046+blur,min(rut,fork));
        // The Targowa lane crosses both the original setts and the
        // asphalt cap. Do not restart the ruts at the mesh boundary.
        vec2 lane=p-vec2(54.34,-24.39);
        float along=dot(lane,vec2(.473,.881));
        float across=dot(lane,vec2(.881,-.473))+.061*sin(along*.79);
        float tarmac=1.-smoothstep(.002,.006,abs(datum-.035));
        float length_gate=smoothstep(-1.,2.,along)*(1.-smoothstep(25.,31.,along));
        float tread=1.-smoothstep(width-blur,width+.046+blur,abs(abs(across)-.77));
        float track=max(road*corridor*tyre,max(road,tarmac)*length_gate*tread);
        float crush=clamp(.32+.73*thaw+.25*crust,.24,.98);
        float side_strip=(road*corridor>.01)?min(rut,fork):10.;
        if(tarmac>.0 || length_gate>.0)side_strip=min(side_strip,abs(abs(across)-.77));
        float splash=(1.-smoothstep(width+.04,width+.22,side_strip))*
            smoothstep(.49,.84,patch+.36*crust);
        track=max(track*crush,splash*.61*max(road*corridor,tarmac*length_gate));
        track*=1.-smoothstep(.18,.63,pixel);
        ALBEDO*=1.-.33*track;
        ALPHA*=1.-.49*track;
        ROUGHNESS=mix(ROUGHNESS,.32,track);
        SPECULAR=mix(SPECULAR,.51,track);
    }
    // Ambient contact inside the return at Krakowska 2. Fade along
    // both frontages so the shadow cannot end at a mesh boundary.
    if(square_contacts && abs(pavement.x)<1.9 && abs(pavement.y)<1.5 && wp.y<.59){
        float rim=ground_segment(pavement,vec2(-.121,.519),vec2(-1.72,.437));
        float corner=ground_segment(pavement,vec2(-.121,.519),vec2(-.121,.05));
        float pier=ground_segment(pavement,vec2(-.121,.05),vec2(.55,.05));
        float edge=min(min(rim,corner),pier);
        float contact=(1.-smoothstep(.0,.62,edge))*(1.-smoothstep(.43,1.66,abs(pavement.x)));
        ALBEDO*=1.-(.34+.245*(1.-smoothstep(.0,.119,edge)))*contact;
    }
    // The lantern spans three different meshes. Share the occlusion term
    // on all of them so it continues from the footpath across the kerb.
    if(square_contacts && abs(pavement.x-21.)<21. && abs(pavement.y-6.)<7. && wp.y<1.6){
        // End contact at the actual D658 corner, not at the outer
        // bounds of the lamp/bin evaluation box on the next building.
        float run=clamp(pavement.x,.04,37.94);
        float wall=1.-smoothstep(.0,1.5,length(pavement-vec2(run,0.)));
        wall*=smoothstep(.0,.56,pavement.x);
        float lamp=1.-smoothstep(.0,.57,length(p-vec2(23.4,-7.5)));
        float bins=min(distance(p,vec2(15.194,-9.937)),distance(p,vec2(17.875,-4.276)));
        float base=1.-smoothstep(.10,.59,bins);
        vec2 foot=p-vec2(17.875,-4.276);
        vec2 far_foot=p-vec2(15.194,-9.937);
        float penumbra=min(length(foot-vec2(-.87,.245)*clamp(dot(foot,vec2(-1.,.28)),0.,1.4)),
                           length(far_foot-vec2(-.94,-.28)*clamp(dot(far_foot,vec2(-1.,-.3)),0.,1.65)));
        float bin_cast=(1.-smoothstep(.0,.44,penumbra))*(1.-smoothstep(.2,1.9,bins));
        float shade=max(.78*max(lamp,base),.41*bin_cast);
        ALBEDO*=1.-max(.49*wall,shade);
        ROUGHNESS=mix(ROUGHNESS,.76,shade);
    }
    if(kerb){
        // Surveyed toe 8 mm, shoulder 64 mm and crown 84 mm above
        // street datum. The lower part stays darker and wet from slush.
        float level=wp.y-dot(p,vec2(.014596,-.026497));
        float crown=smoothstep(.011,.081,level+.021*crust+.014*(ridge-.5));
        float slope=smoothstep(.0,.87,wn.y);
        float frost_line=.61+.23*crown+.13*slope;
        float reach=kerb_reach(p);
        float powder=reach*clamp(cover*1.52,.0,.98)*frost_line;
        ALPHA=max(ALPHA,powder);
        ALBEDO=mix(ALBEDO,vec3(.62,.68,.79)*(.79+.24*crown+.13*crust),reach*(1.-slope));
        NORMAL=normalize(mix(NORMAL,mat3(VIEW_MATRIX)*vec3(0.,1.,0.),reach*(1.-slope)*.74));
        EMISSION+=vec3(.077,.086,.099)*dusk_shadow*reach*(1.-slope)*(.64+.36*crown);
        ROUGHNESS=mix(ROUGHNESS,.56+.29*crown,reach*(1.-slope));
    }
    if(walkway && relief_pass && wn.y>.94 && p.x< -10. && p.x> -31. && p.y< -4.){
        // DB25 sits outside the visibility atlas. Follow the actual run
        // of the low plinth in metres, including its two deeper jambs.
        vec2 lateral=p-vec2(-13.525,-6.0683);
        float x=dot(lateral,vec2(-.4637,-.886));
        float z=dot(lateral,vec2(.886,-.4637));
        float wall=length(vec2(x-clamp(x,0.,32.791),max(z-.55,0.)));
        float entrance=abs(x-1.647);
        float post=length(max(vec2(abs(entrance-1.647)-.146,z-.819),vec2(0.)));
        float base=min(wall,post);
        float overhang_shade=1.-smoothstep(.20,2.32,wall+.084*crust);
        float foot=1.-smoothstep(.0,.48,base+.048*(ridge-.5));
        float lane=1.-smoothstep(.66,1.58,entrance+.13*crust);
        float door_slush=lane*(1.-smoothstep(.59,2.75,z+.17*crust+.17*(ridge-.5)));
        float limit=smoothstep(-.30,.16,z)*smoothstep(-.82,.05,x);
        float shade=limit*(.31*overhang_shade+.37*foot+.13*door_slush);
        ALBEDO*=1.-shade*vec3(.96,.91,.85);
        EMISSION*=1.-shade;
        SPECULAR*=1.-.52*shade;
        ALPHA*=1.-limit*(.24*foot+.35*door_slush);
        ROUGHNESS=mix(ROUGHNESS,.55,limit*door_slush);
    }
    if(corner_gap<.69){
        float thaw=1.-smoothstep(.055,.585,corner_gap+.09*crust+.072*(ridge-.5));
        ALBEDO*=1.-.33*thaw;
        EMISSION*=1.-.48*thaw;
        ALPHA*=1.-.32*thaw;
        ROUGHNESS=mix(ROUGHNESS,.57,thaw);
    }
    if(slab && store_uv.x>-.82 && store_uv.x<18.42 && abs(store_uv.y)<1.02){
        // Short damp band beneath the shop windows and recessed door.
        float outline=max(.0,max(-store_uv.x,store_uv.x-17.584));
        float reveal=(1.-smoothstep(.78,1.11,abs(store_uv.x-8.581)))*.32;
        float distance_to_shop=length(vec2(outline,store_uv.y-reveal));
        float damp=1.-smoothstep(.0,.74,distance_to_shop+.092*crust+.16*(ridge-.5));
        ALBEDO*=1.-.33*damp;
        EMISSION*=1.-.42*damp;
        ALPHA*=1.-.22*damp;
        ROUGHNESS=mix(ROUGHNESS,.55,damp);
    }
    if(frontage){
        // Damp thaw line beneath each reveal. Fade into the dry film
        // without camera-relative noise or a hard diagonal cutoff.
        float damp=1.-smoothstep(.085,.445,pavement.y+.125*crust+.114*(ridge-.5));
        ALBEDO*=1.-damp*vec3(.39,.412,.448);
        ROUGHNESS=mix(ROUGHNESS,.51,damp);
        EMISSION*=1.-.41*damp;
        ALPHA*=1.-.56*damp;
    }
    if(slab && (abs(side_uv.x+3.5)<16.9 || abs(veranda.x-16.4)<18.)){
        // Fade in continuous metres across the strip, never across the
        // inside of the building. Doors and pilasters project past it.
        float edge_side=max(-side_uv.x,side_uv.x-12.43);
        float edge_front=max(-veranda.x,veranda.x-32.79);
        float opening=max(1.-smoothstep(.85,.89,abs(side_uv.x-5.033)),
                          1.-smoothstep(.79,.83,abs(side_uv.x-11.112)));
        float base=mix(.038*smoothstep(6.43,6.46,side_uv.x),.083,opening);
        float side_dist=length(vec2(max(0.,edge_side),side_uv.y-base));
        float post=abs(mod(veranda.x+1.647,3.294)-1.647);
        float front_plane=veranda.x<3.294?.645:.541;
        front_plane+=(veranda.x<3.4?.143:.071)*(1.-smoothstep(.12,.141,post));
        float front_dist=length(vec2(max(0.,edge_front),veranda.y-front_plane));
        float neighbour=ground_segment(side_uv,vec2(-1.41,-.081),vec2(-19.445,-.076));
        if(recess){
            neighbour=min(neighbour,ground_segment(side_uv,vec2(-1.41,-.081),vec2(-1.401,-1.02)));
            neighbour=min(neighbour,ground_segment(side_uv,vec2(0.,-.078),vec2(0.,-1.023)));
        }
        float gap=min(side_dist,min(front_dist,neighbour));
        float splash=clamp(.05*crust+.072*(ridge-.5),-.035,.035);
        float wet=1.-smoothstep(.033,.326+.09*opening,gap+splash);
        float contact_edge=1.-smoothstep(.003,.128,gap);
        float damp=.37*wet+.25*contact_edge;
        ALBEDO*=1.-damp;
        EMISSION*=1.-damp;
        ROUGHNESS=mix(ROUGHNESS,.53,wet);
        ALPHA*=1.-.33*wet;
        if(restaurant_lit>.0 && dusk_shadow>.001 && gap<3.8){
            vec4 stations=vec4(1.226,3.097,7.588,9.32);
            vec4 dist=(side_uv.x-stations)/(.66+.245*side_dist);
            float light=dot(exp(-dist*dist),vec4(.77,.85,1.,.73));
            light+=.71*opening;
            light*=float(side_uv.y>.0)*exp(-.63*side_dist*side_dist);
            float window=1.-.48*exp(-post*post*5.);
            light+=float(veranda.y>.45)*window*exp(-.73*front_dist*front_dist);
            EMISSION+=restaurant_lit*dusk_shadow*vec3(.132,.065,.019)*light*
                smoothstep(.0,.17,gap)*(1.-smoothstep(2.4,3.8,gap))*(.93+.14*ridge);
        }
    }
    if(relief_pass && (square_contacts || square_detail) && wn.y>.8 && abs(hotel_grade)<.16){
        vec2 local_hotel=hotel_plane;
        // Measured front of the bottom riser, excluding the projecting
        // nosing. At its sides the staircase screens more sky towards the
        // wall. Keep the narrow joint independent of the melt pattern.
        vec2 stair=max(abs(local_hotel-vec2(4.981,.9255))-vec2(.792,.7905),vec2(.0));
        float distance_step=length(stair);
        float side=1.-smoothstep(.59,1.715,local_hotel.y);
        float sky_radius=.197+.181*side;
        float diffuse=1.-smoothstep(.0,sky_radius,distance_step);
        float seam=1.-smoothstep(.0,.065,distance_step);
        float seep=1.-smoothstep(.011,.214,distance_step+.062*crust+.021*(ridge-.5));
        float wall_gap=abs(local_hotel.y-.12-.019*local_hotel.x);
        float near_wall=(1.-smoothstep(.0,.79,wall_gap))*(1.-smoothstep(11.62,12.19,abs(local_hotel.x-11.94)));
        float shade=max(.218*diffuse+.307*seam+.134*seep,
                        .54*near_wall+.19*near_wall*(1.-smoothstep(.0,.23,wall_gap)));
        ROUGHNESS=mix(ROUGHNESS,.58,seep);
        // The zinc drip line projects beyond the support. Moisture creeps
        // further over the snow than the shade cast by the exposed foot.
        if(local_hotel.x>14.9 && local_hotel.x<24.45){
            float along=local_hotel.x;
            float offset=along<15.308?.374:(along<17.016?.365:
                (along<18.566?.436:(along<20.612?.434:(along<22.039?.502:
                (along<23.771?.494:.538)))));
            float run=abs(local_hotel.y-offset);
            float threshold=length(max(abs(local_hotel-vec2(19.589,.386))-vec2(1.023,.175),vec2(.0)));
            float contact_dist=min(run,threshold);
            float doorway=1.-smoothstep(1.00,1.137,abs(along-19.589));
            float damp=1.-smoothstep(.0,mix(.285,.178,doorway),contact_dist+.048*crust+.021*(ridge-.5));
            float core=1.-smoothstep(.0,mix(.088,.046,doorway),contact_dist);
            float end_fade=smoothstep(14.9,15.48,along)*(1.-smoothstep(23.925,24.45,along));
            float step_shade=mix(.44,.248,doorway)*damp+mix(.37,.322,doorway)*core;
            shade=mix(shade,max(shade,step_shade),end_fade);
            ROUGHNESS=mix(ROUGHNESS,.55,damp*end_fade);
            ALPHA=max(ALPHA,.994*damp*end_fade);
        }
        ALBEDO*=1.-shade;
        EMISSION*=1.-shade;
    }
    if(legacy_shelter && abs(local.y)<.8 && max(abs(local.x),abs(local.z))<print_span*.5){
        float depth=texture(prints,uv).r;
        vec2 texel=vec2(1./512.,0.);
        float edge=texture(prints,uv+texel.xy).r-texture(prints,uv-texel.xy).r;
        float slope=texture(prints,uv+texel.yx).r-texture(prints,uv-texel.yx).r;
        NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*vec3(edge,0.,slope)*.21);
        ALBEDO*=1.-.32*depth;
        EMISSION*=1.-.26*depth;
        ROUGHNESS=mix(ROUGHNESS,.47,depth);
        ALPHA*=1.-.15*depth;
    }
}
