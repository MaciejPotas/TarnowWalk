shader_type spatial;

// Model coordinates of TW_Cafe_Tables in metres. Only surface 0 uses
// this material. The glowing shades are a separate existing draw.
uniform float evening : hint_range(0.,1.) = 0.;
varying vec3 seat_pos;
varying vec3 seat_normal;
void vertex(){
    seat_pos=VERTEX;
    seat_normal=NORMAL;
}

// A finite area source keeps the rim under each shade from clipping.
// Soft cutoff above the lower lip of the shade limits stray light.
vec3 pool_light(vec3 p, vec3 n, vec3 centre, float radius, float power){
    vec3 delta=centre-p;
    float d2=dot(delta,delta);
    float r2=radius*radius;
    float incidence=dot(n,delta)*inversesqrt(max(d2,.00001));
    float bounce=.095+.905*max(incidence,0.);
    float shade=smoothstep(-radius,radius,delta.y);
    return vec3(1.,.57,.246)*power*shade*bounce*r2/(r2+d2);
}

float contact(vec2 p,vec2 origin,float radius,float width){
    float r=distance(p,origin);
    return 1.-smoothstep(radius-width,radius+.035+width,r);
}

const float NEAR_CUPS[6]=float[6](-2.13,-1.47,.05,.53,1.77,2.47);
const float FAR_CUPS[4]=float[4](-1.84,.22,1.49,2.06);

void fragment(){
    vec3 p=seat_pos;
    vec3 n=normalize(seat_normal);
    // Match StandardMaterial3D vertex_color_is_srgb on the original mesh.
    vec3 dye=COLOR.rgb;
    if(!OUTPUT_IS_SRGB){
        dye=mix(dye/12.92,pow((dye+.055)/1.055,vec3(2.4)),step(vec3(.04045),dye));
    }
    vec2 dxz=fwidth(p.xz);
    float aa=min(.026,.5*max(dxz.x,dxz.y));
    // The top veneer ends at 2.716. Keep the shadow on the timber,
    // never on the saucer directly above it or the sides of the cup.
    float veneer=(1.-smoothstep(.0005,.0020,abs(p.y-2.716)))*max(n.y,0.);
    float occlusion=0.;
    if(veneer>.001){
        // Centres follow the bentwood tables, lamp feet, vases and cups
        // in cafe_tables.gd. A low penumbra is visible beyond each foot.
        occlusion=max(contact(p.xz,vec2(-2.127,-.702),.084,aa),
                      contact(p.xz,vec2(.812,-.702),.084,aa));
        occlusion=max(occlusion,contact(p.xz,vec2(4.157,-.644),.084,aa));
        occlusion=max(occlusion,contact(p.xz,vec2(-1.55,-.673),.073,aa));
        occlusion=max(occlusion,contact(p.xz,vec2(2.11,-.673),.073,aa));
        occlusion=max(occlusion,contact(p.xz,vec2(.016,.54),.073,aa));
        for(int i=0;i<6;i++){
            float x=NEAR_CUPS[i];
            occlusion=max(occlusion,contact(p.xz,vec2(x,-.47+.086*sin(17.*x)),.078,aa));
        }
        for(int i=0;i<4;i++){
            occlusion=max(occlusion,contact(p.xz,vec2(FAR_CUPS[i],.52),.078,aa));
        }
    }
    vec3 diffuse=pool_light(p,n,vec3(-2.127,2.909,-.702),.228,.83)
                +pool_light(p,n,vec3(.812,2.909,-.702),.228,.51)
                +pool_light(p,n,vec3(4.157,2.909,-.644),.213,.76);
    // Fixed emitter locations in coach.gd. Include all four to avoid
    // lighting seams as a surface crosses a fixture's midpoint.
    for(int i=0;i<4;i++){
        float station=-2.49+float(i)*1.66;
        diffuse+=pool_light(p,n,vec3(station,3.419,0.),.53,.39);
    }
    // Approximate indirect light on the service counter from the ceiling.
    // There is no extra visible bulb in the end window.
    diffuse+=pool_light(p,n,vec3(-3.72,3.38,.04),.72,.125);
    float visibility=1.-.62*occlusion*veneer;
    ALBEDO=dye*visibility;
    ROUGHNESS=mix(.54,.42,veneer);
    // Linear light on Forward+, display-referred vertex colours in
    // Compatibility. Do not increase exposure of the entire carriage.
    vec3 warm=dye*diffuse;
    EMISSION=evening*visibility*(OUTPUT_IS_SRGB?.68*warm:warm);
}
