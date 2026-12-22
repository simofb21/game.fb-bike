shader_type spatial;
render_mode diffuse_lambert_wrap;
uniform vec3 complexion : source_color;
varying vec3 local;
void vertex(){
 local=VERTEX;
}
void fragment(){
 float t=local.y+.5;
 float tendon=abs(local.x)-.11-.48*(t-.21);
 float muscle=exp(-tendon*tendon*105.)-.8*exp(-pow(abs(tendon+.13),2.)*117.);
 float under_chin=1.-smoothstep(-.4,.15,local.z);
 float shadow=smoothstep(.22,.71,t)*(.29+.29*under_chin);
 ALBEDO=complexion*vec3(.94,1.02,1.06)*(1.-shadow+.105*muscle*under_chin);
 ROUGHNESS=.74;
}
