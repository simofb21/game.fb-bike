shader_type spatial;
render_mode cull_disabled, diffuse_lambert_wrap;
uniform vec3 hair : source_color;
void fragment(){
 float a=UV.x*6.2831853;
 float strand=sin(a*43.+UV.y*4.)*.14+sin(a*12.)*.2+sin(a*87.)*.09;
 ALBEDO=hair*(1.+strand+UV.y*.52);
 ROUGHNESS=.48;
 SPECULAR=.19;
}
