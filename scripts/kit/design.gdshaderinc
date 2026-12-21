uniform vec4 base_ink : source_color = vec4(0.);
uniform vec4 graphic_ink : source_color = vec4(0.);
uniform int motif=0;
uniform sampler2D stamp : filter_nearest, repeat_enable;
vec3 finish_coat(vec3 original,vec2 coord){
 vec3 base=mix(original,base_ink.rgb,base_ink.a);
 if(motif==0)return base;
 vec2 p=fract(coord);
 float mask=0.;
 if(motif==1)mask=step(.66,fract(3.*p.y+1.25*p.x));
 if(motif==2)mask=mod(floor(8.*p.x)+floor(8.*p.y),2.);
 if(motif==3)mask=step(.69,fract(2.*p.y+abs(fract(p.x*2.)-.5)*1.6));
 if(motif==4)mask=texture(stamp,p).r;
 return mix(base,graphic_ink.rgb,mask*graphic_ink.a);
}
