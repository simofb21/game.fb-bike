shader_type spatial;
#include "design.gdshaderinc"
uniform bool skinsuit;
uniform sampler2D badge : source_color, filter_linear_mipmap, repeat_disable;
uniform vec3 cloth : source_color;
uniform vec3 trim : source_color;
varying vec3 local;
void vertex(){
 local=VERTEX;
 float t=VERTEX.y+.5;
 float fold=sin(92.*t+11.*VERTEX.x+3.*sin(12.*VERTEX.x));
 VERTEX.xz*=1.+.014*fold*exp(-58.*(t-.38)*(t-.38));
}
void fragment(){
 float t=local.y+.5;
 float panel=abs(local.x);
 float seam=t-.13*panel;
 vec3 dye=finish_coat(cloth,vec2(local.x+.5,.95-t));
 if(!skinsuit && t<.22)dye=vec3(.058,.073,.113);
 else if(!skinsuit && t<.236)dye=trim;
 else if(panel>.35)dye*=.57;
 if(t>.235 && abs(panel-.343)<.004)dye=mix(cloth,trim,.55);
 if(local.z>.0){
  if(seam>.745 && seam<.8)dye=trim;
  if(seam>.724 && seam<.731)dye=trim;
  if(t<.42 && t>.255 && (abs(panel-.124)<.004 || t>.411))dye*=.33;
 }else if(panel<.006)dye*=.3;
 if(motif==4){
  vec2 uv=vec2(local.x/.56+.5,(.704-t)/.41);
  if(uv.x>=0. && uv.x<1. && uv.y>=0. && uv.y<1.)dye=finish_coat(cloth,uv);
  else if(t>.236 && t<.725)dye=mix(cloth,base_ink.rgb,base_ink.a);
 }
 if(local.z>0. && motif!=4){
  vec2 badge_uv=vec2(local.x/.228,(.67-t)/.152)+.5;
  vec4 mark=texture(badge,badge_uv);
  if(all(lessThan(abs(badge_uv-.5),vec2(.5)))) dye=mix(dye,mark.rgb,mark.a);
 }
 float knit=sin(345.*local.x)*sin(486.*local.y);
 float tension=exp(-46.*(t-.39)*(t-.39))*.54+.08;
 float waves=sin(78.*t+16.*local.x+4.*sin(9.*local.x+5.*t));
 float wrinkles=pow(.5+.5*waves,6.)*tension;
 float stitch=1.-smoothstep(.0,.004,abs(panel-.311+.065*sin(t*4.)));
 float knit_fade=1.-smoothstep(.002,.006,fwidth(t));
 float sheen=.82+.17*(1.-max(max(dye.r,dye.g),dye.b));
 ALBEDO=dye*sheen*(.97+.042*knit*knit_fade-.085*wrinkles-.23*stitch);
 NORMAL=normalize(NORMAL+vec3(.026*knit*knit_fade,.046*waves*tension,0.));
 ROUGHNESS=.81;
 SPECULAR=.19;
 RIM=.12;
 RIM_TINT=.78;
}
