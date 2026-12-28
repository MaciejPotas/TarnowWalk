shader_type spatial;
render_mode cull_disabled;
uniform float layer=0.;
uniform float evening=0.;
uniform sampler2D enamel_map : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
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
    vec2 st=vec2(x+z*.37,y);
    vec2 footprint=fwidth(st);
    float detail=1.-smoothstep(.007,.032,max(footprint.x,footprint.y));
    float coarse=speckle(st*vec2(4.3,1.27));
    float dust=mix(.5,speckle(st*53.),detail);
    float runoff=speckle(st*vec2(27.,3.)+coarse);
    float mottle=.61*coarse+.26*runoff+.13*dust-.5;
    float patina=1.+mottle*.30+(dust-.5)*.135;
    float low=1.-smoothstep(1.69,2.24,y);
    vec3 lamp=vec3(1.,.452,.127)*evening;
    // The light from the three little table shades grazes the sill.
    float table=min(abs(x+2.127),min(abs(x-.812),abs(x-4.157)));
    float pool=exp(-6.*table*table-4.*abs(y-2.67))*smoothstep(-.2,.7,-z);
    vec3 V=normalize(CAMERA_POSITION_WORLD-world_pos);
    float rim=pow(1.-clamp(abs(dot(NORMAL,mat3(VIEW_MATRIX)*V)),0.,1.),4.);
    ALBEDO=vec3(.11,.047,.021)*patina;
    ROUGHNESS=.52+.14*mottle;
    if(layer<.5){
        // Paint has darker pressed seams, water streaks and a scuffed foot.
        float seam=abs(abs(x)-1.70);
        float edge=1.-smoothstep(.01,.085,seam);
        float wear=smoothstep(.71,.95,dust)*detail*low;
        float shade=smoothstep(1.66,1.90,y)*(1.-smoothstep(2.42,2.65,y));
        ALBEDO=mix(vec3(.33,.009,.017),vec3(.57,.024,.021),.70*shade+.27*coarse);
        ALBEDO*=patina*(1.-.39*edge)*(1.-.20*low);
        ALBEDO=mix(ALBEDO,vec3(.24,.119,.041),wear*.65);
        ROUGHNESS=.305+.16*low+.17*mottle+.09*wear;
        SPECULAR=.56;
        EMISSION=.16*pool*lamp+rim*vec3(.026,.034,.054);
    }else if(layer<1.5){
        ALBEDO=vec3(.68,.365,.096)*patina*(.65+.35*runoff);
        ROUGHNESS=.29+.18*runoff;
        METALLIC=.64;
        EMISSION=lamp*(.071+.028*coarse+.23*pool);
    }else if(layer<2.5){
        float grain=speckle(st*vec2(72.,2.8)+.39*coarse);
        ALBEDO=vec3(.159,.046,.017)*(.72+.58*grain)*patina;
        ROUGHNESS=.37+.16*runoff;
        EMISSION=lamp*(.013+.09*pool);
    }else if(layer<3.5){
        // Keep the original lettering and its spacing on the painted plaque.
        vec3 mark=texture(enamel_map,UV).rgb;
        float gilt=smoothstep(.060,.54,mark.g);
        ALBEDO=mark*patina*mix(vec3(.72,.49,.43),vec3(1.,.95,.94),gilt);
        METALLIC=.51*gilt;
        ROUGHNESS=.37;
        EMISSION=lamp*(.012+.52*gilt);
    }else if(layer<4.5){
        ALBEDO=vec3(.023,.026,.032)*patina*mix(.48,1.,smoothstep(1.18,1.80,y));
        ROUGHNESS=.52+.21*runoff;
        METALLIC=.45;
    }else if(layer<5.5){
        // The small profile mesh stores linear tints and material roles.
        ALBEDO=COLOR.rgb*patina;
        float metal=step(.51,COLOR.a);
        METALLIC=.61*metal;
        ROUGHNESS=mix(.46,.29,metal)+.11*mottle;
        float undercarriage=smoothstep(1.46,1.72,y);
        EMISSION=lamp*COLOR.rgb*(.036+.22*metal+.54*pool)*undercarriage;
        if(COLOR.a>.97){
            METALLIC=0.;
            EMISSION=vec3(3.2,1.13,.185)*evening;
        }
    }else{
        // Fine folds on the three fabric shades fade below one screen pixel.
        float d=min(abs(x+2.127),min(abs(x-.812),abs(x-4.157)));
        float band=mix(.5,.5+.5*cos(d*146.),detail);
        float heat=.61+.46*exp(-190.*(y-2.887)*(y-2.887));
        ALBEDO=vec3(.87,.41,.13)*(.79+.20*band);
        EMISSION=evening*heat*vec3(3.4,1.105,.171)*(.67+.41*band);
        ROUGHNESS=.78;
    }
}
