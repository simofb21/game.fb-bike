shader_type spatial;
#include "design.gdshaderinc"
render_mode cull_disabled;
uniform vec3 root_joint;
uniform vec3 bend;
uniform vec3 tip;
uniform vec3 fabric : source_color;
uniform vec3 trim : source_color;
uniform vec3 skin : source_color;
uniform float width;
uniform bool leg;
uniform float sleeve;
uniform float fit;
uniform bool long_kit;
varying float distance_along;
varying vec2 radial;

void vertex(){
 float t=VERTEX.y+.5;
 distance_along=t;
 radial=vec2(cos(6.283185*UV.x),sin(6.283185*UV.x));
 vec3 a=normalize(bend-root_joint);
 vec3 b=normalize(tip-bend);
 float amount=smoothstep(.428,.572,t);
 vec3 axis=normalize(mix(a,b,amount));
 vec3 side=normalize(vec3(1.,0.,0.)-axis*axis.x);
 vec3 front=normalize(cross(side,axis));
 vec3 center=mix(root_joint,bend,min(1.,t*2.))+max(0.,t*2.-1.)*(tip-bend);
 // Fillet the inside and outside of the joint with a quadratic bend.
 if(t>.42 && t<.58){
  float u=(t-.42)/.16;
  vec3 incoming=mix(root_joint,bend,.84);
  vec3 outgoing=mix(bend,tip,.16);
  center=mix(mix(incoming,bend,u),mix(bend,outgoing,u),u);
 }
 float radius=width*(leg?.161:.11);
 if(!leg)radius*=mix(fit,1.,smoothstep(sleeve-.06,sleeve+.03,t));
 vec3 cross_section=side*VERTEX.x+front*VERTEX.z;

 VERTEX=center+radius*cross_section;
 NORMAL=normalize(side*NORMAL.x+front*NORMAL.z+axis*NORMAL.y*.19);
}
void fragment(){
 float t=distance_along;
 float angle=atan(radial.y,radial.x);
 float hem=leg?.384:sleeve;
 vec3 cloth=leg?fabric:finish_coat(fabric,vec2(UV.x,t*2.));
 if(t>hem-.023 && t<hem-.011)cloth=mix(fabric,trim,.84);
 if(t>hem-.007 && t<hem)cloth=vec3(.05,.07,.092);
 if(!leg && t>.17 && t<.187)cloth=trim;
 vec3 color=long_kit || t<hem?cloth:skin;
 if(leg && t>.808){
  color=vec3(.63,.67,.68);
  if(t<.822 || (t>.836 && t<.85))color=fabric;
 }
 if(!leg && t>.91) color=vec3(.008,.012,.02);
 float crease=1.-.15*(1.-smoothstep(.0,.075,abs(t-.49)));
 bool textile=long_kit || t<hem || (leg && t>.808);
 if(textile){
  float rib=sin(59.*angle)*sin(441.*t);
  float fold=sin(156.*t+7.*radial.y);
  float seam=1.-smoothstep(.002,.007,abs(abs(angle)/6.283-.22+.04*sin(t*8.)));
  color*=.9+.034*rib-.19*seam-.071*fold*exp(-260.*(t-hem)*(t-hem));
 }else{
  float muscle=sin(angle*3.+.8*sin(10.*t));
  color*=.925+.037*muscle;
 }
 ALBEDO=color*crease;
 ROUGHNESS=.72;
 SPECULAR=.26;
}
