shader_type spatial;
uniform sampler2D surroundings : source_color, filter_linear_mipmap;
render_mode cull_disabled;
uniform bool original;
uniform int model = -1;
uniform vec3 rim : source_color;
uniform vec3 dye : source_color;
varying vec3 p;
void vertex(){
 p=VERTEX;
 // Lift the lower edge over the nose.
 if(model<0) VERTEX.y+=.21*exp(-125.*p.x*p.x)*(1.-smoothstep(-.49,-.13,p.y));
}
float bridge_cut(float a,float b){
 float h=max(7.-abs(a-b),0.);
 return max(a,b)+h*h/28.;
}
void fragment(){
 float x=abs(UV.x);
 float y=UV.y;
 vec3 finish=rim;
 bool frame=false;
 if(model>=0){
  // Profile measured in millimetres on the curved lens.
  float top=32.-38.*y;
  float bottom=32.+38.*y;
  float side=92.*(1.-x);
  float nose=length(vec2(x*92.,y*38.+31.))-19.;
  if(model==0){
   float circle=length(vec2((92.*x-38.)*.84,38.*y));
   bool bridge=x<.12 && abs(38.*y-5.+270.*x*x)<1.5;
   bool hinge=x>.71 && abs(38.*y-10.-15.*(x-.71))<1.6;
   frame=bridge || hinge || abs(circle-25.)<1.3;
   if(!frame && (circle>25. || original)) discard;
  }else if(model==1){
   float cut=bridge_cut(38.*y+3.,92.*x-18.+12.*y);
   float trim=top-1.5-2.*x;
   if(min(min(trim,bottom-25.*max(0.,x-.38)),side)<0. || cut<0.) discard;
   frame=cut<3. || (trim<4. && x>.52) || (x>.91 && y>.1);
  }else if(model==2){
   float cut=bridge_cut(38.*y-6.,92.*x-17.+12.*y);
   vec2 q=vec2(92.*x-81.,abs(38.*y)+6.*x*x-22.);
   float outline=11.-length(max(q,vec2(0.)));
   if(cut<0. || outline<0.) discard;
   frame=cut<5. || outline<4.5;
  }else if(model==3){
   float cut=bridge_cut(38.*y-2.,92.*x-15.+14.*y);
   float edge=bottom-max(0.,x-.57)*37.;
   if(top<0. || cut<0. || edge<0. || (x>.90 && y<-.26)) discard;
   frame=top<6.+5.*smoothstep(.5,.8,x) || cut<4. || x>.91;
   if(x>.83 && y<.22){
    if(x<.97 && fract(y*6.)<.27) discard;
    frame=true;
    finish=vec3(.025);
   }
  }else{
   if(top<0. || bottom<12.*x*x || nose<0.) discard;
   frame=(top<4. && x<.79) || (x>.89 && (abs(y-.33)<.13 || y<-.36));
   if(top<4.) finish=vec3(.95,.075,.015);
  }
 }
 vec3 r=reflect(-VIEW,NORMAL);
 vec2 uv=clamp(vec2(.5-.46*r.x,.49-.53*r.y),vec2(.003),vec2(.997));
 vec3 env=textureLod(surroundings,uv,2.).rgb;
 float fresnel=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),2.);
 float horizon=smoothstep(-.14,.18,r.y+.24*p.y);
 float light=dot(env,vec3(.27,.58,.15));
 vec3 coating=mix(dye*.25,dye,horizon*.69+.17);
 ALBEDO=coating*.27;
 EMISSION=coating*(.39+.65*light)+env*(.16+.36*fresnel)+vec3(.02,.04,.055);
 METALLIC=.82;
 ROUGHNESS=.135;
 if(model>=0){
  vec3 tint=dye;
  if(original){
   if(model==1) tint=mix(mix(vec3(1.,.19,.025),vec3(1.,.77,.16),smoothstep(.2,.72,x)),vec3(.08,.69,.97),smoothstep(.65,.97,x));
   if(model==2) tint=mix(vec3(1.,.54,.82),vec3(1.,.82,.45),smoothstep(.32,1.,x));
   if(model==3) tint=mix(vec3(1.,.3,.005),vec3(.23,.005,.066),smoothstep(-.65,.85,UV.x));
   if(model==4) tint=mix(vec3(1.,.022,.16),vec3(.45,.018,.32),smoothstep(.1,.9,x));
  }
  ALBEDO=tint*.21;
  EMISSION=tint*(.68+.21*y+.33*light)+env*(.19+.23*fresnel);
  if(frame){
   ALBEDO=finish;
   EMISSION=finish*.12;
   METALLIC=model==0 ? .62 : .18;
   ROUGHNESS=.28;
  }
 }
}
