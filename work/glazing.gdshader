shader_type spatial;
render_mode cull_disabled, shadows_disabled;
uniform float evening=0.;
varying vec3 world_pos;
void vertex(){world_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}

// Small lights behind the glass. Intersect the actual table and pendant
// planes, so a bloom slides off the pane when walking around the coach.
float halo(vec3 hit,vec2 origin,float scale){
    vec2 d=(hit.xy-origin)*scale;
    return exp(-dot(d,d));
}
void fragment(){
    vec2 p=world_pos.xz-vec2(27.983,-18.802);
    vec2 axis=vec2(.89801,-.43996);
    vec2 cross_axis=vec2(.43996,.89801);
    vec3 pane=vec3(dot(p,axis),world_pos.y,dot(p,cross_axis));
    vec3 view_dir=normalize(world_pos-CAMERA_POSITION_WORLD);
    vec3 ray=vec3(dot(view_dir.xz,axis),view_dir.y,dot(view_dir.xz,cross_axis));
    float face=abs(dot(NORMAL,mat3(VIEW_MATRIX)*view_dir));
    float edges=1.-smoothstep(.0,.148,min(pane.y-2.68,3.73-pane.y));
    float frost=.51+.49*sin(pane.x*5.2+sin(28.*pane.y+pane.x*12.));
    float grazing=pow(max(0.,1.-face),3.);
    vec3 glass=mix(vec3(.026,.046,.078),vec3(.118,.198,.307),grazing+.12*frost);
    float radiance=0.;
    if(ray.z*pane.z<0. && abs(ray.z)>.065){
        vec3 table=pane+ray*((-.702-pane.z)/ray.z);
        vec3 high=pane-ray*(pane.z/ray.z);
        float centre=clamp(floor(high.x/1.66)+.5,-1.5,1.5)*1.66;
        radiance=.87*halo(high,vec2(centre,3.444),5.2)
                +halo(table,vec2(-2.127,2.88),5.5)
                +halo(table,vec2(.812,2.88),5.5)
                +halo(table,vec2(4.157,2.88),5.5);
    }
    ALBEDO=glass;
    ROUGHNESS=.105+.114*edges+.032*frost;
    SPECULAR=.65;
    EMISSION=glass*.22+evening*vec3(1.,.407,.083)*(.036+1.93*radiance);
    ALPHA=clamp(.24+.175*edges+.43*grazing+.075*evening,.18,.77);
}
