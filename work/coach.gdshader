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
    }else if(layer<2.5){
        float grain=speckle(st*vec2(72.,2.8)+.39*coarse);
        ALBEDO=vec3(.21,.063,.024)*(.72+.58*grain)*patina;
        ROUGHNESS=.47+.12*runoff;
        SPECULAR=.217;
        EMISSION=lamp*(.032+.13*pool);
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
            ALBEDO*=mix(.67,.90,shade)*(1.-.28*centre*bead);
            ROUGHNESS=.49+.07*coarse;
            EMISSION+=lamp*(.033+.067*exp(-3.9*pendant*pendant))*shade;
        }
        if(COLOR.a>.97){
            METALLIC=0.;
            EMISSION=vec3(2.85,1.14,.26)*evening;
        }
    }else if(layer<6.5){
        float band=mix(.5,.5+.5*cos(table*146.),detail);
        float heat=.61+.46*exp(-190.*(y-2.887)*(y-2.887));
        ALBEDO=vec3(.87,.41,.13)*(.79+.20*band);
        EMISSION=evening*heat*vec3(2.74,1.11,.261)*(.67+.41*band);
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
    }else{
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
    }
    if(OUTPUT_IS_SRGB){
        ALBEDO=pow(max(ALBEDO,vec3(0.)),vec3(.55));
        if(layer<.5) EMISSION+=vec3(.04,.0007,.002)*evening;
        if(layer>2.5 && layer<3.5) EMISSION+=ALBEDO*.11*evening;
    }
}
