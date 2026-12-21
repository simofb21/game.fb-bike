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
 ALBEDO=finish_coat(original,uv);
 METALLIC=part<2?.45:.06;
 ROUGHNESS=part==2?.7:.38;
}
