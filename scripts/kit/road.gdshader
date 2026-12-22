shader_type spatial;
uniform sampler2D gravel : repeat_enable, filter_linear_mipmap_anisotropic;
uniform float distance_offset;
uniform vec3 road_axis=vec3(0.,0.,1.);
uniform vec3 biome_tint=vec3(.143,.175,.196);
varying vec2 road;
void vertex(){
 // Local coordinates preserve lane widths on curves. Travel follows the recycled slabs.
 road=vec2(VERTEX.x*11.4,dot((MODEL_MATRIX*vec4(VERTEX,1.)).xyz,road_axis)-distance_offset);
}
void fragment(){
 vec2 p=road;
 float stone=texture(gravel,p*.5).r;
 float grit=texture(gravel,p*2.).r;
 float patches=texture(gravel,p*.05).r;
 float wear=texture(gravel,p*vec2(.25,.025)).r;
 float x=abs(p.x)+(stone-.5)*.045;
 float track=abs(abs(mod(p.x+1.5,3.)-1.5)-.81);
 float polished=1.-smoothstep(.07,.46,track+.085*(wear-.5));
 float albedo=.285+.28*(stone-.5)+.19*(grit-.5)+.12*(patches-.5)+.085*(wear-.5);
 albedo*=1.-.19*polished;
 vec3 base=mix(vec3(.94,.975,1.),biome_tint,.32)*albedo;
 float paint=min(abs(x-4.53),max(abs(x-1.5),abs(mod(p.y+5.,5.)-2.5)-1.15));
 float aa=clamp(fwidth(paint),.002,.08)*.55;
 float stripe=1.-smoothstep(.058-aa,.058+aa,paint);
 float chips=smoothstep(.22,.51,stone*.5+grit*.28+patches*.22);
 base=mix(base,vec3(.83,.82,.76),stripe*(.18+.82*chips));
 float edge=smoothstep(4.65,5.08,x+.44*(patches-.5)+.23*(stone-.5));
 vec3 dust=vec3(.52,.441,.326)*(.52+stone*.55+grit*.24+wear*.17);
 ALBEDO=mix(base,dust,edge);
 ROUGHNESS=.89-.19*polished+.13*(stone-.5);
 SPECULAR=.22;
}
