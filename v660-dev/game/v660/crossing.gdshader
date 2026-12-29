shader_type spatial;
float edge(vec2 p,vec2 a,vec2 b){
 vec2 v=normalize(b-a);
 return dot(p-a,vec2(v.y,-v.x));
}
float shape(vec2 p,vec2 a,vec2 b,vec2 c,vec2 d){
 return max(max(edge(p,a,b),edge(p,b,c)),max(edge(p,c,d),edge(p,d,a)));
}
void fragment(){
 vec2 p=UV*100.;
 float aa=clamp(.45*length(fwidth(p)),.016,6.);
 float tri=max(abs(p.x-50.)*.866-(p.y-1.6)*.5,p.y-85.);
 vec3 ink=mix(vec3(.86),vec3(.007,.036,.311),smoothstep(.77-aa,1.05+aa,min(min(p.x,p.y),min(100.-p.x,100.-p.y))));
 ink=mix(ink,vec3(.93),1.-smoothstep(-aa,aa,tri));
 float person=length(p-vec2(50.,20.1))-4.;
 person=min(person,shape(p,vec2(50.,25.),vec2(58.,28.),vec2(60.,54.),vec2(50.,54.)));
 person=min(person,shape(p,vec2(50.,25.),vec2(54.,35.),vec2(36.,52.),vec2(35.,48.)));
 person=min(person,shape(p,vec2(55.,30.),vec2(58.,28.),vec2(66.5,39.),vec2(63.,42.)));
 person=min(person,shape(p,vec2(62.5,39.),vec2(66.5,39.),vec2(66.5,53.),vec2(62.5,55.)));
 person=min(person,shape(p,vec2(51.,50.),vec2(58.,56.),vec2(46.,68.),vec2(42.,63.)));
 person=min(person,shape(p,vec2(42.,63.),vec2(48.,64.),vec2(42.,82.),vec2(36.,82.)));
 person=min(person,shape(p,vec2(32.,79.),vec2(41.,77.),vec2(42.,82.),vec2(32.,81.)));
 person=min(person,shape(p,vec2(51.,53.),vec2(59.,51.),vec2(72.,79.),vec2(67.,79.)));
 person=min(person,shape(p,vec2(62.,81.),vec2(68.,77.),vec2(72.,79.),vec2(62.,83.)));
 float band=max(abs(p.y-69.7)-1.9,min(min(abs(p.x-26.)-12.,abs(p.x-78.)-8.),abs(p.x-53.)-5.));
 ink=mix(ink,vec3(.004),1.-smoothstep(-aa,aa,min(person,band)));
 ALBEDO=ink;
 ROUGHNESS=.435;
 SPECULAR=.56;
}