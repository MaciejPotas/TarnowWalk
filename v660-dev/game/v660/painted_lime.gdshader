shader_type spatial;
render_mode cull_disabled;
uniform sampler2D picture : source_color,filter_linear_mipmap_anisotropic,repeat_disable;
uniform sampler2D powder : filter_linear_mipmap,repeat_enable;
void fragment(){
 vec2 uv=UV;
 float grain=texture(powder,uv*4.9).r;
 float blot=texture(powder,uv*.91).g;
 vec2 jitter=texture(powder,uv*2.7).rg-.5;
 vec3 lime=vec3(.692,.629,.495);
 vec3 tint=texture(picture,vec2(uv.x,uv.y-.126)+jitter*.0023).rgb;
 float mix_paint=smoothstep(.011,.09,min(uv.x,1.-uv.x))*
   smoothstep(.293,.342,uv.y)*(1.-smoothstep(.761,.889,uv.y+.079*jitter.y));
 ALBEDO=mix(lime,tint,mix_paint*clamp(.65+.25*blot+.17*(grain-.5),.44,.95))*
    (.93+.085*grain+.082*blot-.25*smoothstep(.83,1.,uv.y));
 ROUGHNESS=.92;
}
