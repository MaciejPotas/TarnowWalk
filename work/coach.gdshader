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
        float wear=smoothstep(.72,.93,dust)*detail*low;
        float shade=smoothstep(1.66,1.88,y)*(1.-smoothstep(2.42,2.665,y));
        ALBEDO=vec3(scarlet,.009,.021)*mix(vec3(1.),vec3(.593,.37,.31),evening)*(.66+.26*shade+.2*coarse);
        ALBEDO*=patina*(1.-.32*edge)*(1.-.26*low);
        ALBEDO=mix(ALBEDO,vec3(.24,.119,.041),wear*.65);
        ROUGHNESS=.29+.18*low+.17*mottle+.09*wear;
        SPECULAR=.36;
        // Clearcoat picks up a broken band of sky above the roofline.
        vec3 lacquer=(INV_VIEW_MATRIX*vec4(NORMAL,0.)).xyz;
        // The small undulations in sheet metal bend specular highlights
        // without moving the body or markings at the panel joints.
        vec3 ripple=vec3(runoff-.5,mottle,dust-.5);
        lacquer=normalize(lacquer+.037*ripple);
        NORMAL=mat3(VIEW_MATRIX)*lacquer;
        vec3 R=reflect(-V,lacquer);
        float band=smoothstep(-.19,.25,R.y+.08*mottle);
        EMISSION=.13*pool*lamp+rim*vec3(.028,.035,.057)
             +evening*ALBEDO*(.105+.14*band);
        vec3 streetlamp=normalize(vec3(23.95,4.384,-7.5)-world_pos);
        float gloss=pow(max(0.,dot(R,streetlamp)),118.);
        float fleck=smoothstep(.72,.925,dust)*detail;
        EMISSION+=lamp*(.28*gloss+.039*fleck+.031*runoff*pool);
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
        EMISSION+=lamp*light*(.062+.17*rim);
        EMISSION+=vec3(.016,.022,.035)*(1.-smoothstep(-.26,-.04,R.y))*(.4+rim);
        ROUGHNESS+=.12*fleck-.038*shade;
    }else if(layer<1.5){
        ALBEDO=COLOR.rgb*patina*(.73+.27*runoff);
        ROUGHNESS=.28+.18*runoff;
        METALLIC=.64;
        EMISSION=lamp*(.052+.017*coarse+.22*pool);
    }else if(layer<2.5){
        float grain=speckle(st*vec2(72.,2.8)+.39*coarse);
        ALBEDO=vec3(.21,.063,.024)*(.72+.58*grain)*patina;
        ROUGHNESS=.33+.16*runoff;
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
        if(y<1.65){
            float occlusion=1.-smoothstep(3.92,4.76,abs(x));
            ALBEDO*=.73-.51*occlusion;
            ROUGHNESS+=.14+.09*runoff;
            SPECULAR=.28;
        }
        EMISSION=lamp*COLOR.rgb*(.035+.16*metal+.47*pool)*undercarriage;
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
        ROUGHNESS=.34+.12*runoff;
        EMISSION=lamp*(.116+.053*coarse);
    }else if(layer<8.5){
        // Lens is dark at rest, with a silvered reflector and pilot bulb.
        vec2 q=vec2(z,y-2.079)/.127;
        float ribs=.5+.5*cos(q.x*51.);
        float core=exp(-dot(q,q)*22.);
        float glass=pow(clamp(1.-abs(length(q)-.82),0.,1.),14.);
        ALBEDO=vec3(.075,.077,.081)*(.6+.4*ribs)+glass*.13;
        ROUGHNESS=.119;
        EMISSION=lamp*(.007+.066*glass+.71*core)+vec3(.054,.078,.104)*smoothstep(.2,.8,q.y)*ribs;
    }else{
        float spot=.5+.5*cos(3.77*x);
        ALBEDO=vec3(.029,.032,.038)*patina;
        ROUGHNESS=.18;
        EMISSION=lamp*(.255+.246*spot)*patina;
        if(y<4.){
            ALBEDO=vec3(.075,.107,.136);
            EMISSION=mix(vec3(.104,.154,.215),vec3(.139,.099,.063),evening)*(.63+.38*spot);
        }
    }
    if(OUTPUT_IS_SRGB){
        ALBEDO=pow(max(ALBEDO,vec3(0.)),vec3(.55));
        if(layer<.5) EMISSION+=vec3(.04,.0007,.002)*evening;
        if(layer>2.5 && layer<3.5) EMISSION+=ALBEDO*.11*evening;
    }
}
