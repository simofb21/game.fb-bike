shader_type spatial;
uniform sampler2D surroundings : source_color, filter_linear_mipmap;
uniform vec3 dye : source_color;
varying vec3 p;
void vertex(){
 p=VERTEX;
 // Lift the lower edge over the nose.
 VERTEX.y+=.21*exp(-125.*p.x*p.x)*(1.-smoothstep(-.49,-.13,p.y));
}
void fragment(){
 vec3 r=reflect(-VIEW,NORMAL);
 vec2 uv=clamp(vec2(.5-.46*r.x,.49-.53*r.y),vec2(.003),vec2(.997));
 vec3 env=textureLod(surroundings,uv,2.).rgb;
 float fresnel=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),2.);
 float horizon=smoothstep(-.14,.18,r.y+.24*p.y);
 float light=dot(env,vec3(.27,.58,.15));
 vec3 coating=mix(dye*.25,dye,horizon*.69+.17);
 ALBEDO=coating*.27;
 EMISSION=coating*(.39+.65*light)+env*(.16+.36*fresnel)+vec3(.02,.04,.055);
 METALLIC=.82;
 ROUGHNESS=.135;
}
