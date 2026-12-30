shader_type spatial;
render_mode cull_disabled;
uniform sampler2D powder : filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool winter=true;
varying vec3 world_p;

void vertex(){
 world_p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}

void fragment(){
 // Project in the ridge frame, shared across the surveyed triangles.
 // In particular, avoid seams that swim with interpolated vertex normals.
 vec3 n=normalize(cross(dFdx(world_p),dFdy(world_p)));
 vec3 along=vec3(.9988,0.,.049);
 vec3 side=vec3(-.049,0.,.9988);
 vec3 axis=abs(dot(n,side))>abs(dot(n,along)) ? along : side;
 float u=dot(world_p,axis)/.517;
 float span=clamp(fwidth(u),.002,1.);
 float joint=fract(u+.5)-.5;
 float seam=(1.-smoothstep(.012,.036+span*.43,abs(joint)))*(1.-smoothstep(.073,.37,span));
 float wear=texture(powder,world_p.xz/4.7).a;
 float frost=smoothstep(.43,.91,abs(n.y));
 float snow=winter?smoothstep(.52,.84,.59*wear+.55*frost+.09*seam):0.;
 vec3 zinc=vec3(.058,.071,.092)*(.68+.55*wear-.36*seam);
 ALBEDO=mix(zinc,vec3(.71,.78,.86)*(.83+.23*wear),snow);
 METALLIC=.37*(1.-snow);
 ROUGHNESS=mix(.444+.19*wear,.91,snow);
 NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*axis*sign(joint)*seam*.38*(1.-snow));
}
