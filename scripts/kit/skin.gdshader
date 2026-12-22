shader_type spatial;
render_mode diffuse_lambert_wrap;
uniform vec3 complexion : source_color;
varying vec3 face;
float mound(vec2 p,vec2 origin,vec2 width){
 vec2 d=(p-origin)/width;
 return exp(-dot(d,d));
}
void vertex(){
 face=VERTEX;
}
void fragment(){
 vec2 p=vec2(abs(face.x),face.y+.5);
 float front=1.-smoothstep(-.36,-.12,face.z);
 float grain=fract(sin(dot(floor(face.xy*570.),vec2(73.57,31.17)))*13823.52);
 vec3 tint=complexion*vec3(.99,.95,.94);
 tint*=1.-.24*smoothstep(.39,.55,p.y);
 tint*=1.-.12*mound(p,vec2(.245,.21),vec2(.1,.16));
 tint+=vec3(.045,-.014,-.017)*mound(p,vec2(.254,.34),vec2(.149,.09));
 float shadow=mound(p,vec2(.059,.298),vec2(.027,.011));
 tint*=1.-front*.83*shadow;
 float seam=.219+.006*sin(p.x*34.)-.005*smoothstep(.086,.145,p.x);
 float lip=mound(p,vec2(.0,seam),vec2(.139,.028));
 tint=mix(tint,tint*vec3(.91,.635,.65),front*smoothstep(.19,.62,lip));
 tint*=1.-.52*front*mound(p,vec2(.0,seam),vec2(.14,.0052));
 float jaw=smoothstep(.0,.13,.26-p.y+.29*p.x)*(1.-lip);
 tint*=1.-jaw*(.063+.096*grain);
 // Eyelids and iris are visible through the round wire frames.
 vec2 eye=vec2((p.x-.195)*5.8,(p.y-.514)*16.);
 float lid=eye.y-.12*eye.x;
 float aperture=1.-smoothstep(.22,.31,abs(lid)+eye.x*eye.x*.4);
 float iris=length(vec2(eye.x,eye.y*.44));
 vec3 eye_color=mix(vec3(.57,.48,.41),vec3(.052,.026,.016),1.-smoothstep(.17,.21,iris));
 eye_color*=.21+.79*smoothstep(.06,.09,iris);
 eye_color+=vec3(.54)*mound(eye,vec2(-.07,.11),vec2(.036,.073));
 tint=mix(tint,eye_color,front*aperture);
 tint*=1.-.7*front*mound(vec2(eye.x,lid+.42*eye.x*eye.x),vec2(0.,.26),vec2(.88,.09));
 tint*=1.-.77*front*mound(vec2(eye.x,lid+.25*eye.x*eye.x),vec2(0.,.84),vec2(.94,.16));
 ALBEDO=tint*(.985+.029*grain);
 ROUGHNESS=.77+.13*grain;
 SPECULAR=.24;
 RIM=.135;
 RIM_TINT=.9;
}
