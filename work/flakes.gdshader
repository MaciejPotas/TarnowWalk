shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
uniform sampler2D shelter : filter_nearest,repeat_disable;
uniform float darkness=0.;
varying vec3 wp;
void vertex(){MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(INV_VIEW_MATRIX[0].xyz,0.),vec4(INV_VIEW_MATRIX[1].xyz,0.),vec4(INV_VIEW_MATRIX[2].xyz,0.),MODEL_MATRIX[3]);wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
    float h=texture(shelter,(wp.xz+vec2(180.,250.))/vec2(512.,384.)).r*80.-10.;
    if(wp.x> -179. && h>wp.y+.32)discard;
    float dist=length(wp-CAMERA_POSITION_WORLD);ALPHA=(1.-smoothstep(.035,.5,length(UV-vec2(.5))))*smoothstep(.25,1.2,dist)*(1.-smoothstep(11.,19.,dist))*.72;
    ALBEDO=mix(vec3(.8,.85,.9),vec3(.52,.55,.64),darkness);
}
