shader_type spatial;
render_mode cull_disabled;
uniform float layer=0.;
uniform float evening=0.;
uniform float scarlet=.64;
varying vec3 world_pos;
void vertex(){world_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}

float speckle(vec2 p){
    vec2 i=floor(p), f=fract(p);
    vec4 k=vec4(i.x,i.x+1.,i.x,i.x+1.)+vec4(i.y,i.y,i.y+1.,i.y+1.)*47.;
    k=fract(k*.1031);
    k=fract(k*(k+33.33)*(k+k));
    f=f*f*(3.-2.*f);
    return mix(mix(k.x,k.y,f.x),mix(k.z,k.w,f.x),f.y);
}
// Shade geometry in the car frame. The camera, normals, tabletops
// and fixtures are all in this same metric space.
vec3 to_coach(vec3 v){
    return vec3(dot(v.xz,vec2(.89801,-.43996)),v.y,dot(v.xz,vec2(.43996,.89801)));
}
vec2 china_light(vec3 p,vec3 n,vec3 v,vec3 lum,float radius){
    vec3 delta=lum-p;
    float r2=dot(delta,delta);
    vec3 l=delta*inversesqrt(max(.00001,r2));
    float cone=smoothstep(-.32,.08,l.y);
    float weight=radius*radius/(radius*radius+r2);
    float broad=.25+.75*max(0.,dot(n,l));
    float highlight=pow(max(0.,dot(n,normalize(l+v+vec3(.00001)))),42.);
    return vec2(broad,highlight)*weight*cone;
}
void fragment(){
    vec2 delta=world_pos.xz-vec2(27.983,-18.802);
    float x=dot(delta,vec2(.89801,-.43996));
    float z=dot(delta,vec2(.43996,.89801));
    float y=world_pos.y;
    vec2 st=vec2(x+z*.87,y+z*.23);
    vec2 footprint=fwidth(st);
    float detail=1.-smoothstep(.007,.032,max(footprint.x,footprint.y));
    float coarse=speckle(st*vec2(4.3,1.27));
    float dust=mix(.5,speckle(st*53.),detail);
    float runoff=speckle(st*vec2(27.,3.)+coarse);
    float mottle=.61*coarse+.26*runoff+.13*dust-.5;
    float patina=1.+mottle*.20+(dust-.5)*.11;
    float low=1.-smoothstep(1.69,2.24,y);
    vec3 lamp=vec3(1.,.452,.127)*evening;
    float table=min(abs(x+2.127),min(abs(x-.812),abs(x-4.157)));
    float pool=exp(-6.*table*table-4.*abs(y-2.67))*smoothstep(-.2,.7,-z);
    vec3 V=normalize(CAMERA_POSITION_WORLD-world_pos);
    float rim=pow(1.-clamp(abs(dot(NORMAL,mat3(VIEW_MATRIX)*V)),0.,1.),4.);
    ALBEDO=vec3(.11,.047,.021)*patina;
    ROUGHNESS=.52+.14*mottle;
    if(layer<.5){
        float seam=min(abs(abs(x)-.49),abs(abs(x)-2.87));
        float edge=1.-smoothstep(.01,.061,seam);
        // Water gathers under the waist bead and above the sill. The
        // narrow tracks break up as they travel down each enamel panel.
        float track=speckle(vec2(st.x*61.+mottle*.5,y*3.1));
        float stain=smoothstep(.56,.86,track)*smoothstep(2.07,2.63,y);
        float grit=low*smoothstep(.46,.79,runoff);
        float wear=smoothstep(.72,.93,dust)*detail*(.41*low+.65*grit+.29*edge);
        float shade=smoothstep(1.66,1.88,y)*(1.-smoothstep(2.42,2.665,y));
        ALBEDO=vec3(scarlet,.005,.009)*mix(vec3(1.),vec3(.67,.34,.23),evening)*(.66+.26*shade+.2*coarse);
        ALBEDO*=patina*(1.-.32*edge)*(1.-.26*low);
        ALBEDO*=1.-.27*grit-.14*stain;
        ALBEDO=mix(ALBEDO,vec3(.212,.09,.029),wear*.62);
        ROUGHNESS=.337+.153*low+.15*mottle+.09*wear-.13*stain;
        SPECULAR=.167;
        // Clearcoat picks up a broken band of sky above the roofline.
        vec3 lacquer=(INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz;
        // The small undulations in sheet metal bend specular highlights
        // without moving the body or markings at the panel joints.
        vec3 ripple=vec3(runoff-.5,mottle,dust-.5);
        lacquer=normalize(lacquer+.037*ripple);
        NORMAL=mat3(VIEW_MATRIX)*lacquer;
        vec3 R=reflect(-V,lacquer);
        float band=smoothstep(-.19,.25,R.y+.08*mottle);
        EMISSION=.15*pool*lamp+rim*vec3(.024,.024,.031)
             +evening*ALBEDO*(.105+.14*band);
        vec3 streetlamp=normalize(vec3(23.95,4.384,-7.5)-world_pos);
        float gloss=pow(max(0.,dot(R,streetlamp)),118.);
        float fleck=smoothstep(.72,.925,dust)*detail;
        EMISSION+=lamp*(.28*gloss+.018*fleck+.041*runoff*pool);
        // The large, slightly bowed side panels carry a blurred image of
        // the street on the same planes as the glass above. The enamel
        // keeps a red base even at grazing incidence.
        vec2 ray=vec2(dot(R.xz,vec2(.89801,-.43996)),dot(R.xz,vec2(.43996,.89801)));
        bool palace=ray.y>0.;
        float slope=palace?.019:.415;
        float plane=palace?10.81:-16.84;
        float div=ray.y-slope*ray.x;
        float reach=(plane-z+slope*x)/(abs(div)<.001?.001:div);
        vec2 hit=vec2(x,y)+vec2(ray.x,R.y)*clamp(reach,0.,45.);
        vec2 bay=(hit-vec2(palace?1.18:.25,1.))/(palace?vec2(2.94,3.8):vec2(2.42,3.46));
        vec2 uv=abs(fract(bay)-.5);
        float light=(1.-smoothstep(.05,.46,uv.x))*(1.-smoothstep(.10,.48,uv.y));
        light*=smoothstep(.57,.84,speckle(floor(bay)*3.147));
        light*=smoothstep(.01,2.,reach)*(1.-smoothstep(25.,45.,reach))*
               smoothstep(.5,1.8,hit.y)*(1.-smoothstep(11.,14.,hit.y));
        EMISSION+=lamp*light*(.094+.17*rim);
        EMISSION+=vec3(.013,.014,.017)*(1.-smoothstep(-.26,-.04,R.y))*(.4+rim);
        // Broad amber return below the two table lamps and the saloon
        // sconces. Preserve the saturation of the red under the varnish.
        float shoulder=exp(-19.*pow(abs(y-2.517),2.));
        EMISSION+=evening*vec3(.097,.024,.005)*shoulder*
            exp(-6.7*table*table)*smoothstep(.41,.84,-z)*(.71+.53*runoff);
        ROUGHNESS+=.12*fleck-.038*shade;
    }else if(layer<1.5){
        ALBEDO=COLOR.rgb*patina*(.85+.22*runoff);
        ROUGHNESS=.37+.16*runoff;
        METALLIC=.51;
        EMISSION=lamp*(.102+.031*coarse+.20*pool);
        // A warm streak on the milled brass drip below each table lamp.
        if(y>2.62 && y<2.74 && abs(x)<4.03){
            float ridge=exp(-19.*table*table)*smoothstep(.69,.94,-z);
            vec3 R=reflect(-V,mat3(INV_VIEW_MATRIX)*NORMAL);
            float glint=exp(-34.*(R.y-.10)*(R.y-.10));
            EMISSION+=evening*vec3(1.,.654,.312)*(.29*ridge+.064*glint)*(.72+.42*runoff);
        }
    }else if(layer<2.5){
        float grain=speckle(st*vec2(72.,2.8)+.39*coarse);
        ALBEDO=vec3(.21,.063,.024)*(.72+.58*grain)*patina;
        ROUGHNESS=.47+.12*runoff;
        SPECULAR=.217;
        EMISSION=lamp*(.032+.13*pool);
        // Spill reaches inner faces and the milled brass lip, not paint.
        float inset=1.-smoothstep(.939,1.017,abs(z));
        float cab=smoothstep(3.43,4.22,abs(x));
        float trim=smoothstep(2.62,2.733,y)*(1.-smoothstep(3.59,3.8,y));
        EMISSION+=lamp*inset*trim*(.054+.123*cab+.031*runoff);
    }else if(layer<3.5){
        ALBEDO=COLOR.rgb*patina;
        METALLIC=.27;
        ROUGHNESS=.36;
        EMISSION=evening*COLOR.rgb*.45;
    }else if(layer<5.5){
        ALBEDO=COLOR.rgb*patina;
        float metal=step(.51,COLOR.a);
        METALLIC=.55*metal;
        ROUGHNESS=mix(.46,.29,metal)+.11*mottle;
        float undercarriage=smoothstep(1.46,1.72,y);
        EMISSION=lamp*COLOR.rgb*(.035+.16*metal+.47*pool)*undercarriage;
        float window=smoothstep(2.615,2.72,y)*(1.-smoothstep(3.64,3.76,y));
        float ends=smoothstep(3.18,4.35,abs(x));
        float bevel=pow(1.-clamp(abs(dot(NORMAL,mat3(VIEW_MATRIX)*V)),0.,1.),2.);
        EMISSION+=lamp*metal*window*(.037+.168*ends+.18*bevel)*COLOR.rgb;
        if(y<1.65){
            // A narrow strip of light from the wet paving reaches the
            // faces of springs, outer wheel treads and cast-iron feet.
            vec3 normal_world=mat3(INV_VIEW_MATRIX)*NORMAL;
            float grade=.998+.02477*x-.01737*z;
            float foot=smoothstep(-.01,.082,y-grade);
            float access=max(smoothstep(.41,.95,abs(z)),smoothstep(3.51,4.56,abs(x)));
            float open=.33+.67*access;
            float sky=.26+.74*clamp(.65+.45*normal_world.y,0.,1.);
            ALBEDO*=open*(.41+.69*foot);
            METALLIC*=.67;
            ROUGHNESS+=.131+.092*runoff;
            SPECULAR=.274;
            vec3 bounce=vec3(.044,.053,.071)*sky*open*(.43+.57*foot);
            bounce*=.72+.75*smoothstep(.04,.126,COLOR.r)+.25*runoff;
            EMISSION+=bounce*evening+lamp*(.008+.017*rim)*open;
        }else if(COLOR.a<.32){
            // The broad ivory uprights are satin paint, not mirrors.
            // Keep the hard highlights on the brass beads and glass.
            float grain=speckle(st*vec2(48.,2.8)+.39*coarse);
            ALBEDO*=.83+.18*grain;
            SPECULAR=.133;
            ROUGHNESS=.586+.079*coarse;
        }
        if(layer>4.5 && COLOR.a>.34 && COLOR.a<.40){
            // Smooth painted coves flank the beaded crown. Filter the
            // shallow longitudinal grooves as the viewer crosses a bay.
            float course=z/.03;
            float resolve=1.-smoothstep(.21,.73,fwidth(course));
            float bead=pow(.5+.5*cos(course*6.2831853),5.)*resolve;
            float centre=step(3.96,y);
            float shade=smoothstep(.0,.105,abs(abs(z)-.518));
            float pendant=abs(mod(x,1.66)-.83);
            float side=smoothstep(.562,.94,abs(z));
            ALBEDO*=mix(.67,.90,shade)*(1.-.28*centre*bead)*(1.-.192*side);
            ROUGHNESS=.49+.07*coarse;
            EMISSION+=lamp*(.033+.067*exp(-3.9*pendant*pendant))*shade;
        }
        if(COLOR.a>.86 && COLOR.a<.92){
            // Fluted inner pillars, linen rollers and stacked cups.
            METALLIC=0.;
            float falloff=.25+.75*exp(-1.26*pow(abs(mod(x,1.66)-.83),2.));
            if(x< -4.26)falloff=1.;
            float trim_heat=x< -4.26?1.:.43;
            ALBEDO*=.71+.29*trim_heat;
            EMISSION+=lamp*(.105+.32*falloff)*COLOR.rgb*trim_heat;
            ROUGHNESS=.48;
            // Recessed roll under the window head. Canvas receives
            // indirect light from below, with the top in shadow.
            if(abs(x)<2.57 && y>3.536){
                float under=1.-smoothstep(3.562,3.636,y);
                ALBEDO*=.298+.13*under;
                EMISSION*=.243+.106*under;
                SPECULAR=.127;
                ROUGHNESS=.74;
            }
        }
        if(COLOR.a>.81 && COLOR.a<.85){
            // Polished returns on the lip pick up street light from
            // either side. Use the actual normals of the rolled edge.
            vec3 n=to_coach(mat3(INV_VIEW_MATRIX)*NORMAL);
            vec3 reflected=reflect(-to_coach(V),n);
            float sky=exp(-18.*(reflected.y-.16)*(reflected.y-.16));
            float slit=pow(abs(reflected.z),12.);
            float bounce=.32+.68*smoothstep(-.24,.75,-n.y);
            float strip=exp(-68.*(reflected.y+.33)*(reflected.y+.33));
            vec3 glint=vec3(.45,.44,.411)*sky*(.19+.93*slit);
            ALBEDO*=.51;
            ROUGHNESS=.219+.071*coarse;
            METALLIC=.72;
            EMISSION=glint*(.54+.48*runoff)+lamp*(.325*bounce+.36*strip);
        }
        if(abs(x)<.16 && abs(z)>.901 && abs(z)<.987){
            vec2 offset=vec2(x,y-3.157);
            EMISSION+=lamp*.236/(1.+43.*dot(offset,offset));
        }
        if(COLOR.a>.93){
            float front=clamp(abs(dot(NORMAL,mat3(VIEW_MATRIX)*V)),0.,1.);
            ALBEDO=vec3(.54,.235,.061);
            METALLIC=.0;
            ROUGHNESS=.297;
            if(COLOR.a<.97){
                float height=(y-3.161)*12.7;
                float heat=.23+.77*front*exp(-height*height);
                EMISSION=mix(vec3(.564,.132,.022),vec3(1.29,.81,.32),heat)*evening;
            }else{
                // Short optical path through the shallow opal near the
                // pole and a darker return under the rolled edge.
                float pole=1.-smoothstep(3.37,3.416,y);
                float heat=.56*front+.44*pole;
                EMISSION=mix(vec3(.806,.238,.04),vec3(1.91,1.39,.47),heat)*evening;
            }
        }
    }else if(layer<6.5){
        // Vary the optical path through the skirt and its seams with
        // the eye direction. Preserve warmer light along the lower lip.
        float fold=mix(.5,COLOR.r,1.-smoothstep(.34,1.11,fwidth(COLOR.r)));
        float front=clamp(dot(NORMAL,mat3(VIEW_MATRIX)*V),0.,1.);
        float lip=smoothstep(.04,.25,COLOR.g)*(1.-smoothstep(.86,1.,COLOR.g));
        // The narrow centre transmits the bulb directly. More cloth
        // lies along grazing rays, revealing the edges of the shade.
        float heat=(.43+.57*front*front)*(.77+.23*lip)*(.89+.21*fold);
        float paper=exp(-372.*(y-2.894)*(y-2.894));
        ALBEDO=vec3(.475,.195,.053)*(.75+.23*fold);
        vec3 amber=mix(vec3(1.18,.527,.094),vec3(1.86,1.25,.515),paper);
        // The small bulb at the middle table also has the lower
        // illuminance in the service-light calculation below.
        float output_scale=abs(x-.812)<.19?.807:1.;
        EMISSION=evening*heat*amber*output_scale;
        ROUGHNESS=.78;
    }else if(layer<7.5){
        ALBEDO=vec3(.705,.515,.32)*patina;
        ROUGHNESS=.55+.12*runoff;
        SPECULAR=.16;
        EMISSION=lamp*(.08+.042*coarse);
    }else if(layer<8.5){
        // Lens is dark at rest, with a silvered reflector and pilot bulb.
        vec2 q=vec2(z,y-2.079)/.127;
        float ribs=.5+.5*cos(q.x*51.);
        float core=exp(-dot(q,q)*22.);
        float glass=pow(clamp(1.-abs(length(q)-.82),0.,1.),14.);
        ALBEDO=vec3(.075,.077,.081)*(.6+.4*ribs)+glass*.13;
        ROUGHNESS=.119;
        EMISSION=lamp*(.007+.066*glass+.71*core)+vec3(.054,.078,.104)*smoothstep(.2,.8,q.y)*ribs;
    }else if(layer<9.5){
        float spot=.5+.5*cos(3.77*x);
        ALBEDO=vec3(.029,.032,.038)*patina;
        ROUGHNESS=.18;
        EMISSION=lamp*(.255+.246*spot)*patina;
        if(y<4.){
            ALBEDO=vec3(.075,.107,.136);
            EMISSION=mix(vec3(.104,.154,.215),vec3(.139,.099,.063),evening)*(.63+.38*spot);
        }
    }else if(layer<10.5){
        // Powder compacted underneath the rolled eave turns blue toward
        // the edge. Resolve the porous surface only within a few metres.
        vec3 n=mat3(INV_VIEW_MATRIX)*NORMAL;
        float exposed=smoothstep(-.86,.50,n.y);
        float crust=speckle(vec2(x+.52*z,y-.41*z)*17.9);
        float air=.87+.101*crust+.057*dust;
        ALBEDO=COLOR.rgb*air*mix(vec3(.64,.74,.96),vec3(1.),exposed);
        ROUGHNESS=.89+.079*dust;
        SPECULAR=.203;
        NORMAL=mat3(VIEW_MATRIX)*normalize(n+vec3(mottle,dust-.5,crust-.5)*.177);
        EMISSION=vec3(.058,.071,.089)*air*(.7+.3*exposed);
    }else if(layer<11.5){
        // Embedded rail. Its web and the exposed tread collect different
        // amounts of moisture. Wheels block the light from the pavement.
        vec3 n=mat3(INV_VIEW_MATRIX)*NORMAL;
        float top=smoothstep(.22,.91,n.y);
        float oxide=.37+.32*runoff+.21*coarse;
        float tread=top*(1.-smoothstep(.012,.036,abs(abs(z)-.502)));
        float vent=.25+.75*smoothstep(1.47,3.83,abs(x));
        float wheel=smoothstep(.20,.60,abs(abs(x)-1.356));
        float access=vent*(.29+.71*wheel);
        ALBEDO=mix(vec3(.103,.061,.037)*oxide,vec3(.119,.135,.158),tread)*(.27+.6*access);
        METALLIC=.48+.31*tread;
        ROUGHNESS=.67-.20*tread+.09*mottle;
        SPECULAR=.22;
        EMISSION=evening*access*(vec3(.023,.026,.038)+tread*vec3(.034,.042,.053))*patina;
    }else{
        // Service surface only. Illuminate the flanks, not just the
        // horizontal faces hidden below the sill from street height.
        vec3 p=vec3(x,y,z);
        vec3 n=to_coach(mat3(INV_VIEW_MATRIX)*NORMAL);
        vec3 view_car=to_coach(V);
        vec3 dye=COLOR.rgb;
        ALBEDO=pow(dye,vec3(2.2));
        if(OUTPUT_IS_SRGB)ALBEDO=pow(dye,vec3(1.81818));
        float porcelain=smoothstep(.64,.86,dye.r)*smoothstep(.55,.78,dye.g);
        float steel=1.-smoothstep(.04,.11,abs(COLOR.a-.69));
        float counter=1.-smoothstep(-3.85,-3.38,x);
        float shoulder=smoothstep(2.63,2.815,y);
        vec2 light_sum=vec2(0.);
        for(int i=0;i<4;i++){
            light_sum+=china_light(p,n,view_car,vec3(-2.49+1.66*float(i),3.411,0.),.58);
        }
        light_sum+=1.46*china_light(p,n,view_car,vec3(-2.127,2.905,-.702),.36);
        light_sum+=.77*china_light(p,n,view_car,vec3(.812,2.905,-.702),.34);
        light_sum+=1.36*china_light(p,n,view_car,vec3(4.157,2.905,-.644),.36);
        light_sum+=counter*1.72*china_light(p,n,view_car,vec3(-4.37,3.348,0.),.56);
        float edge=pow(1.-clamp(dot(n,view_car),0.,1.),3.);
        float curve=.46+.54*max(0.,dot(n,vec3(-.44,.52,-.72)));
        float trim=.20+porcelain*.67+steel*.39;
        float glint=trim*(.12*edge+.84*light_sum.y);
        float bounce=(.083+.175*curve+.16*counter)*shoulder;
        vec3 diffuse=dye*(bounce+.612*light_sum.x);
        vec3 local=diffuse*vec3(1.,.693,.405)+glint*vec3(1.,.843,.63);
        if(x> -3.76 && y>2.693){
            // The table lamps light the china rims and the little
            // bronze feet. Reading lights turn back on the rear seats.
            vec3 lamp_gap=vec3(table,y-2.895,z+(x>3.?.644:.702));
            float tap=1./(1.+8.9*dot(lamp_gap,lamp_gap));
            float reach=1./(1.+7.*x*x+4.*pow(abs(abs(z)-.811),2.));
            float rim_light=.32+.68*max(.0,n.y);
            float throw_light=(.095+.26*tap+.164*reach)*rim_light;
            // Oblique dinner service picks up the opal at its crown.
            float highlight=.55*max(.0,n.y)+.45*edge;
            local+=vec3(1.,.721,.407)*(dye*throw_light+.48*porcelain*highlight);
        }
        float projected=smoothstep(2.56,2.716,y);
        EMISSION=evening*projected*(OUTPUT_IS_SRGB?local:local*local);
        ROUGHNESS=clamp(.476-.185*porcelain-.108*steel+.035*runoff,.17,.63);
        METALLIC=.37*steel;
        SPECULAR=.34+.29*porcelain;
        if(x< -3.76){
            // Reflect the lower windows and the cup rail on the
            // turned boiler, coloured syrup bottles and grinder.
            vec3 R=reflect(-view_car,n);
            float horizon=1.-smoothstep(.17,.48,abs(R.y-.07));
            float jamb=abs(dot(R.xz,vec2(.426,.905))+.176);
            float slit=1.-smoothstep(.013,.146,jamb);
            float glimmer=pow(max(0.,dot(R,vec3(-.386,.662,-.641))),24.);
            float cup_rail=1.-smoothstep(.014,.108,abs(R.y-.73));
            vec3 sky=vec3(.317,.391,.522)*horizon*(.27+.79*slit);
            vec3 amber=vec3(1.,.693,.371)*(.26*cup_rail+.86*glimmer);
            // The service light runs under the lip of the overhead rail.
            // Sample the nearest point to the reflected ray on its length.
            vec3 rail=vec3(-4.334,3.389,0.)-p;
            float hit=dot(rail.xy,R.xy)/max(.001,dot(R.xy,R.xy));
            rail.z=clamp(hit*R.z-rail.z,-.37,.37)+rail.z;
            vec3 miss=R*hit-rail;
            float streak=exp(-dot(miss,miss)*138.)*step(.0,hit);
            vec3 gild=vec3(1.,.75,.46);
            float highlight=.18+.49*max(.0,dot(n,normalize(rail)));
            if(COLOR.a<.2){
                // Use the rounded glass normals for a narrow return
                // from the street. Absorption increases at the sides.
                float core=clamp(dot(n,view_car),0.,1.);
                local=dye*(.37+.68*core)*(.19+.59*light_sum.x);
                local+=sky*(.46+.33*edge)+amber*.66+.071*edge+gild*.41*streak;
                ALBEDO*=.21;
                METALLIC=.0;
                ROUGHNESS=.163;
                SPECULAR=.29;
            }else if(steel>.98){
                local*=.63+.55*curve;
                local+=sky*1.41+amber*1.29+gild*(1.72*streak+.48*highlight);
                ALBEDO*=.72;
                METALLIC=.76;
                ROUGHNESS=.25+.058*mottle;
            }else{
                float polish=smoothstep(.33,.51,dye.r)*(1.-smoothstep(.19,.36,dye.g));
                local+=polish*(sky*.75+amber*.67+gild*(.72*streak+.19*highlight));
                // Brass ferrules and gauge face. Keep the seal and
                // ground coffee in the grinder outside this response.
                if(COLOR.a>.74)local+=gild*(highlight*.41+.86*streak);
            }
            vec3 tone=local/(1.+.242*local);
            EMISSION=evening*projected*(OUTPUT_IS_SRGB?tone:tone*tone);
        }
    }
    if(OUTPUT_IS_SRGB){
        ALBEDO=pow(max(ALBEDO,vec3(0.)),vec3(.55));
        if(layer<.5) EMISSION+=vec3(.04,.0007,.002)*evening;
        if(layer>2.5 && layer<3.5) EMISSION+=ALBEDO*.11*evening;
    }
}
