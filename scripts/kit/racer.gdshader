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

void vertex(){
 float t=VERTEX.y+.5;
 distance_along=t;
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
 float crease=1.-.19*(1.-smoothstep(.0,.075,abs(t-.49)));
 ALBEDO=color*crease;
 ROUGHNESS=.72;
 SPECULAR=.26;
}
