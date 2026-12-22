shader_type spatial;
uniform bool wing;
uniform bool rubber;

void fragment(){
 float d=UV.y;
 float shade=0.019;
 ROUGHNESS=0.36;
 if(wing && d>143.0){
  float wrap=d/12.0+UV.x;
  float fade=1.0-smoothstep(0.18,0.65,fwidth(wrap));
  float seam=smoothstep(0.36,0.50,abs(fract(wrap)-0.5));
  vec2 dot_cell=fract(vec2(UV.x*24.0,wrap*3.0))-0.5;
  float pores=1.0-smoothstep(0.12,0.24,length(dot_cell));
  shade=0.014-fade*(seam*0.011+pores*0.006);
  ROUGHNESS=0.69+fade*seam*0.19;
 }else if(rubber){
  shade=0.011;
  ROUGHNESS=0.66;
 }else if(wing && (abs(d-127.0)<1.0 || abs(d-132.0)<1.0)){
  shade=0.039;
 }
 ALBEDO=vec3(shade)*vec3(0.93,0.96,1.05);
}
