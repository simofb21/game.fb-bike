shader_type spatial;
render_mode diffuse_lambert_wrap;
uniform vec3 complexion : source_color;
uniform vec3 hair : source_color;
uniform bool female;
uniform int hair_length;
uniform int style;
varying vec3 face;
float mound(vec2 p,vec2 origin,vec2 width){
 vec2 d=(p-origin)/width;
 return exp(-dot(d,d));
}
float noise_at(vec2 p){
 vec3 a=fract(vec3(p.xyx)*vec3(.1031,.103,.0973));
 a+=dot(a,a.yzx+33.33);
 return fract((a.x+a.y)*a.z);
}
void vertex(){
 face=VERTEX*1000.;
 face.y=UV.y;
}
void fragment(){
 vec2 p=vec2(abs(face.x),face.y);
 float front=1.-smoothstep(-60.,-30.,face.z);
 float grain=noise_at(floor(face.xy*2.7+face.z*.65));
 float detail=1.-smoothstep(.48,1.9,length(fwidth(face)));
 vec3 tint=complexion*vec3(.96,1.04,1.09);
 // Soft occlusion in the folds beside the nose and under the lower lid.
 float fold=p.x-16.+.36*(p.y+46.);
 tint*=1.-front*.13*mound(vec2(fold,p.y),vec2(0.,-52.),vec2(2.6,13.));
 tint*=1.-front*.13*mound(p,vec2(13.,-39.),vec2(6.6,4.));
 tint*=1.-front*.12*mound(p,vec2(13.,1.),vec2(6.,12.));
 tint+=front*vec3(.034,.024,.021)*mound(p,vec2(.0,-29.),vec2(5.,16.));
 tint*=1.-.13*mound(p,vec2(48.,-49.),vec2(16.,13.));
 tint*=1.-front*.13*mound(p,vec2(0.,-82.),vec2(19.,5.5));
 tint*=1.-.17*mound(p,vec2(0.,-46.),vec2(14.,4.));
 tint*=1.-.86*front*mound(p,vec2(9.,-43.+.13*(p.x-9.)),vec2(3.5,1.35));
 tint+=vec3(.035,-.009,-.005)*mound(p,vec2(43.,-24.),vec2(18.,13.));
 // Soft shadow under the jaw and beside the chin.
 tint*=1.-.085*mound(p,vec2(34.,-99.),vec2(15.,14.))-.16*smoothstep(103.,116.,-p.y);
 float seam=-69.+1.4*exp(-pow(abs(p.x-6.)/5.,2.))+.004*p.x*p.x;
 if(female){
  seam+=.006*p.x*p.x;
  tint=mix(tint,complexion*vec3(1.,1.04,1.08),front*.32);
  tint+=vec3(.055,-.012,.003)*mound(p,vec2(40.,-29.),vec2(20.,15.));
 }
 float mouth=1.-smoothstep(16.,23.,p.x);
 float h=p.y-seam;
 if(female) mouth=1.-smoothstep(19.,25.,p.x);
 float lip=front*mouth*(1.-smoothstep(3.,7.,abs(h)+.007*p.x*p.x));
 tint=mix(tint,tint*vec3(.98,.68,.78),lip*.91);
 if(female){
  lip=front*mouth*(1.-smoothstep(4.5,8.5,abs(h+.8)+.009*p.x*p.x));
  tint=mix(tint,complexion*vec3(.98,.68,.85),lip*.92);
  tint+=vec3(.105,.058,.052)*mound(vec2(p.x,h),vec2(5.,-3.8),vec2(9.,1.45));
 }
 tint*=1.-front*mouth*.63*exp(-h*h/1.1);
 tint*=1.-front*.38*mound(p,vec2(21.,-68.),vec2(3.5,2.4));
 // A feathered beard line across the jaw, with shorter hair above the lip.
 float beard=smoothstep(-7.,14.,-p.y-87.+p.x*.81);
 beard=max(beard,mound(p,vec2(14.,-59.),vec2(15.,7.)));
 beard=max(beard,.8*mound(p,vec2(24.,-72.),vec2(8.,15.)));
 beard=max(beard,.72*mound(p,vec2(0.,-81.),vec2(9.,5.)));
 beard*=(1.-smoothstep(-26.,6.,face.z))*(1.-smoothstep(-36.,-24.,p.y));
 if(!female){
  float stubble=noise_at(floor(vec2(face.x*2.35+face.z*1.1,(face.y-.32*p.x)*1.23)));
  tint=mix(tint,hair*.64,beard*(1.-lip)*(.36+detail*(stubble-.5)*.22));
 }
 vec2 e=vec2(p.x-31.,p.y-.045*(p.x-31.));
 float upper=3.6-.022*e.x*e.x;
 float lower=-3.1+.016*e.x*e.x;
 if(female){
  e.y-=.08*e.x;
  upper=5.1-.023*e.x*e.x;
  lower=-4.1+.018*e.x*e.x;
 }
 float eye=front*smoothstep(-.45,.42,min(upper-e.y,e.y-lower));
 tint*=1.-.32*front*mound(e,vec2(0.,2.),vec2(20.,12.));
 float lid_mask=female?1.-smoothstep(11.,16.,abs(e.x)):1.;
 tint*=1.-.31*lid_mask*front*mound(e,vec2(0.,upper+3.),vec2(12.,1.1));
 tint*=1.-.24*lid_mask*front*mound(e,vec2(0.,lower-3.),vec2(11.,1.4));
 float iris=length(e-vec2(-.35,.8));
 vec3 iris_color=mix(vec3(.12,.25,.24),vec3(.016,.038,.045),smoothstep(3.6,5.6,iris));
 if(female) iris_color=mix(vec3(.18,.087,.037),vec3(.024,.012,.008),smoothstep(3.,5.6,iris));
 iris_color*=.72+.35*grain;
 iris_color=mix(vec3(.006,.009,.012),iris_color,smoothstep(1.9,2.5,iris));
 vec3 sclera=vec3(.48,.44,.4)*(.94-.38*smoothstep(6.,14.,abs(e.x)));
 vec3 eye_color=mix(iris_color,sclera,smoothstep(5.2,5.9,iris));
 eye_color*=1.-.52*smoothstep(.4,4.,e.y);
 eye_color+=vec3(1.1)*mound(vec2(face.x,e.y),vec2(sign(face.x)*30.2-1.6,1.7),vec2(.88,.77));
 tint=mix(tint,eye_color,eye);
 tint*=1.-.69*lid_mask*front*mound(e,vec2(0.,upper),vec2(12.,.82));
 if(female){
  float lash=upper+max(0.,e.x-12.)*.83;
  tint=mix(tint,vec3(.018,.009,.009),front*mound(e,vec2(3.,lash+.42),vec2(17.,1.18))*smoothstep(-16.,-11.,e.x)*(1.-smoothstep(14.,19.,e.x)));
  tint*=1.-.24*lid_mask*front*mound(e,vec2(0.,lower),vec2(14.,.75));
 }
 float brow=13.5+(female?2.:0.)-.014*pow(abs(e.x-2.),2.);
 if(female) brow=16.8-.011*pow(abs(e.x-4.),2.)-.012*pow(max(e.x-5.,0.),2.);
 brow+=.7*noise_at(floor(p*1.6));
 float brows=front*mound(e,vec2(0.,brow),vec2(19.,female?2.45:3.55));
 tint=mix(tint,hair*.52,smoothstep(.085,.91,brows)*(.71+.5*detail*(grain-.5)));
 if(hair_length>0){
  float line=mix(60.-.002*p.x*p.x,-53.,smoothstep(-78.,38.,face.z));
  line+=float(style-1)*4.*sin(face.x*.12);
  if(female && hair_length>1) line+=9.-46.*smoothstep(42.,66.,p.x);
  float mask=smoothstep(line-2.,line+2.,face.y+grain*3.);
  float strands=noise_at(floor(vec2(face.x*.79+face.z*.37+face.y*.44+sin(face.y*.04)*2.,face.y*.08)));
  tint=mix(tint,hair*(.62+.29*grain+.41*strands),mask);
 }
 float pore=noise_at(floor(face.xy+face.z*.3));
 detail*=female?.26:.42;
 ALBEDO=tint*(1.+detail*(.12*(grain-.5)+.047*(pore-.5)));
 ROUGHNESS=mix(.63,.24,eye);
 SPECULAR=.27;
 RIM=.095;
 RIM_TINT=.85;
}
