shader_type spatial;
#include "design.gdshaderinc"
render_mode cull_disabled;
uniform int model;
uniform vec3 original : source_color;

// Smooth tapered openings in the shell expose a second, recessed foam mesh.
float port(vec2 p,vec2 origin,vec2 size,float rake){
 vec2 q=(p-origin)/size;
 q.x+=rake*q.y;
 return length(q);
}
float crown_vents(vec2 uv){
 float x=abs(uv.x*2.-1.);
 float y=uv.y;
 vec2 p=vec2(x,y);
 if(model==4){
  return min(port(p,vec2(.34,.067),vec2(.056,.026),.48),
             port(p,vec2(.643,.096),vec2(.05,.049),.54));
 }
 float lateral=port(p,vec2(.786,.326),vec2(.078,.167),.94);
 if(model==1){
  float brow=port(p,vec2(.19,.132),vec2(.086,.119),.78);
  return min(lateral,brow);
 }
 float arch=sin(3.14159*y);
 float a=port(p,vec2(.151+.037*arch,.475),vec2(.092,.447),.23);
 float b=port(p,vec2(.445+.04*arch,.462),vec2(.102,.424),.26);
 if(model==3)return min(lateral,min(a,b));
 float count=model==0?3.:4.;
 float track=abs(fract(x*count+.11*sin(6.*y))-.5);
 return min(lateral,length(vec2(track/.203,(y-.46)/(model==0?.33:.413))));
}
float vents(vec2 uv){
 float x=abs(uv.x*2.-1.);
 vec2 p=vec2(x,uv.y);
 float outlet=port(p,vec2(.34,.89),vec2(.18,.059),-.26);
 if(model==1) outlet=port(p,vec2(.37,.88),vec2(.135,.07),-.56);
 if(model==4) outlet=port(p,vec2(.32,.844),vec2(.115,.062),-.44);
 return min(outlet,crown_vents(uv));
}
void vertex(){
 float d=vents(UV);
 float lip=1.-smoothstep(.88,1.36,d);
 VERTEX-=NORMAL*(.005*lip);
}
// A small curved decal follows the surface even on the time-trial tail.
float badge(vec2 uv){
 float side=abs(2.*uv.x-1.);
 float y=(side-(model==4?.57:.681))/.091;
 float x=(uv.y-(model==4?.493:.615))/.143;
 x*=sign(.5-uv.x);
 x+=.5+.09*(y-.5);
 if(x<0. || x>1. || y<0. || y>1.)return 0.;
 bool spine=x<.115 || (x>.501 && x<.618);
 bool crossbar=y<.177 || abs(y-.5)<.084;
 bool loop=x>.529 && (y>.824 || (x>.868 && abs(y-.5)<.431));
 return (spine || crossbar || loop) && (x<.423 || x>.5)?1.:0.;
}
void fragment(){
 float d=vents(UV);
 if(d<1.)discard;
 float side=abs(UV.x*2.-1.);
 float rim=smoothstep(.988,1.,side);
 vec3 colour=finish_coat(original,UV);
 float seam=abs(side-.72-.085*sin(4.3*UV.y));
 colour*=.746+.073*smoothstep(.002,.012,seam);
 colour*=1.-.14*smoothstep(.72,.99,side);
 if(model==0 || model==2)colour*=1.13;
 if(model==1 || model==3 || model==4){
  float ink=dot(colour,vec3(.3,.6,.1))>.32?.06:.89;
  colour=mix(colour,vec3(ink),badge(UV));
 }
 colour*=.43+.57*smoothstep(.99,1.24,d);
 ALBEDO=mix(colour,vec3(.049,.057,.063),rim);
 METALLIC=model==1?.39:.18;
 ROUGHNESS=.405+.081*side;
 CLEARCOAT=.28;
 CLEARCOAT_ROUGHNESS=.29;
}
