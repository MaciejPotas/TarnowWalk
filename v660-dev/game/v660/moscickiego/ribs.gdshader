shader_type spatial;

// Filter the fine ridges against the pixel footprint. Standalone slats
// below pixel width produce moving bands along this oblique street.
uniform vec3 surface_color : source_color;
uniform vec2 rows;
uniform float metal = 0.06;
// BoxMesh UVs use an atlas. Local box coordinates cover one whole panel.
varying float phase;
void vertex() {
 phase=dot(rows,VERTEX.xy+vec2(.5));
}
void fragment() {
 float t=phase;
 float pixel = max(fwidth(t),0.001);
 float detail = 1.0-smoothstep(0.24,0.88,pixel);
 float seam = abs(fract(t+0.5)-0.5);
 float edge = 1.0-smoothstep(0.045-0.42*pixel,0.055+0.42*pixel,seam);
 float shade = 0.971+detail*(0.029-0.29*edge+0.043*sin(6.283185*t));
 ALBEDO = surface_color*shade;
 METALLIC = metal;
 ROUGHNESS = 0.64;
}
