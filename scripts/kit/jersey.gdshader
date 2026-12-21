shader_type spatial;
#include "design.gdshaderinc"
uniform bool skinsuit;
uniform vec3 cloth : source_color;
uniform vec3 trim : source_color;
varying vec3 local;
void vertex(){local=VERTEX;}
void fragment(){
 float t=local.y+.5;
 float panel=abs(local.x);
 float seam=t-.13*panel;
 vec3 dye=finish_coat(cloth,vec2(local.x+.5,.95-t));
 if(!skinsuit && t<.22)dye=vec3(.062,.078,.129);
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
 float knit=sin(345.*local.x)*sin(486.*local.y);
 ALBEDO=dye*(.97+.026*knit);
 ROUGHNESS=.81;
 SPECULAR=.19;
 RIM=.21;
 RIM_TINT=.78;
}
