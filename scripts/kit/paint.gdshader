shader_type spatial;
#include "design.gdshaderinc"
uniform vec3 original : source_color;
uniform int part;
uniform float rim_width=.02;
varying vec3 pos;
void vertex(){pos=VERTEX;}
void fragment(){
 vec2 uv=vec2(atan(pos.z,pos.x)/6.283185+.5,.5-pos.y*.5);
 if(part==1)uv=vec2(atan(pos.z,pos.x)/6.283185*8.,(.315-length(pos.xz))/rim_width);
 if(part==2)uv=vec2(pos.z+.5,.5-pos.y);
 if(part==3)uv=vec2(pos.x+.5,.5-pos.y);
 vec3 finish=finish_coat(original,uv);
 float edge=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
 if(part==1){
  float weave=sin(uv.x*345.+uv.y*29.)*sin(uv.x*345.-uv.y*29.);
  finish*=.94+.055*weave;
 }
 if(part==2){
  // Ventilated toe box, stitched side panels and edge of the outsole.
  vec2 panel=pos.zy;
  float seam=abs(panel.y+.28-.14*sin(panel.x*4.+.45));
  float thread=step(.49,fract(panel.x*43.));
  float holes=length(fract(panel*vec2(23.,17.))-.5);
  float mask=smoothstep(.35,.68,-panel.x)*(1.-smoothstep(.06,.23,panel.y));
  finish*=.82-.24*thread*(1.-smoothstep(.004,.016,seam));
  finish*=1.-.64*mask*(1.-smoothstep(.11,.23,holes));
  if(panel.y<-.399)finish*=.44;
 }
 if(part==0 || part==3){
  finish*=.86;
  CLEARCOAT=.66;
  CLEARCOAT_ROUGHNESS=.22;
  finish+=edge*.048;
 }
 ALBEDO=finish;
 METALLIC=part<2?.45:.06;
 ROUGHNESS=part==2?.62:.26;
}
