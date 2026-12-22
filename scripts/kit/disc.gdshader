shader_type spatial;
varying vec2 plane;
void vertex(){plane=VERTEX.yz;}
void fragment(){
 vec2 uv=plane*16.;
 float tile=mod(floor(uv.x)+floor(uv.y),2.);
 float fibre=sin(24.*(tile>.5?uv.x:uv.y));
 float fade=1.-smoothstep(.1,.45,fwidth(uv.x));
 ALBEDO=vec3(.084,.089,.102)*(.87+fade*(tile*.74+.05*fibre));
 ROUGHNESS=.39+.09*tile;
 METALLIC=.46;
}
