shader_type spatial;
render_mode cull_disabled,depth_draw_never,shadows_disabled;
uniform sampler2D shelter : filter_nearest,repeat_disable;
uniform float darkness=0.;
uniform bool photographic=true;
varying vec3 wp;
varying float soft;
void vertex(){
    // Retain the per-particle size when turning the quad toward the camera.
    vec3 center=MODEL_MATRIX[3].xyz;
    float dist=length(center-CAMERA_POSITION_WORLD);
    soft=1.-smoothstep(.24,2.4,dist);
    float flake_size=length(MODEL_MATRIX[0].xyz);
    float size=photographic?(.29+.92*flake_size)*(1.+1.48*soft+.27*smoothstep(4.5,12.,dist)):.84;
    MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(INV_VIEW_MATRIX[0].xyz*size,0.),vec4(INV_VIEW_MATRIX[1].xyz*size,0.),vec4(INV_VIEW_MATRIX[2].xyz,0.),MODEL_MATRIX[3]);
    MODELVIEW_NORMAL_MATRIX=mat3(1.);
    wp=center;
}
void fragment(){
    vec2 aisle=mat2(vec2(.904752,.425939),vec2(-.425939,.904752))*(wp.xz-vec2(182.39,116.1));
    if(abs(aisle.x)<21. && abs(aisle.y)<5.27 && wp.y < -1.51-.051*aisle.y*aisle.y)discard;
    float h=texture(shelter,(wp.xz+vec2(180.,250.))/vec2(512.,384.)).r*80.-10.;
    if(wp.x> -179. && h>wp.y+.32)discard;
    float dist=length(wp-CAMERA_POSITION_WORLD);
    vec2 p=UV-.5;
    p.x+=p.y*.15;
    p.y*=photographic?.89:1.;
    float fade=smoothstep(.22,1.,dist)*(1.-smoothstep(10.,17.,dist));
    float alpha=(1.-smoothstep(.02,.46,length(p)))*fade;
    if(alpha<.004)discard;
    ALPHA=alpha*(photographic?.634-.495*soft:.72);
    ALBEDO=photographic?vec3(.86,.91,1.):vec3(0.);
    // Cool diffuse skylight on airborne ice is brighter than the
    // shadowed snow below. Warm the flakes close to the twin lanterns.
    float lit=1.-smoothstep(.0,3.6,distance(wp,vec3(23.4,4.,-7.5)));
    EMISSION=photographic?mix(vec3(.29,.32,.38),vec3(.41,.46,.535)+lit*vec3(.64,.36,.15),darkness):mix(vec3(.8,.85,.9),vec3(.52,.55,.64),darkness);
}
