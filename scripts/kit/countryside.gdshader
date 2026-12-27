shader_type spatial;
render_mode cull_disabled;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
uniform bool foliage;
uniform vec3 weather;
uniform bool ground=false;
uniform vec3 soil_color : source_color;
varying vec3 local;
varying vec3 tint;
varying float field;
void vertex(){
 local=VERTEX*vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz));
 tint=ground ? soil_color : COLOR.rgb;
 field=step(10.,length(MODEL_MATRIX[0].xyz));
}
void fragment(){
 vec2 uv=local.xz+local.y*vec2(.52,.81);
 float fine=texture(grain,uv*.14).r;
 float broad=texture(grain,uv*.016).r;
 if(foliage){
  float clusters=texture(grain,uv*.046).r;
  float speckle=fine*.68+clusters*.32;
  // Only the outer sprays have a cutout silhouette.
  if(UV.x>0. && speckle<.30+.24*UV.x)discard;
  float brightness=.34+.75*speckle+.64*broad;
  vec3 leaves=mix(tint,tint*vec3(.45,1.22,.69),weather.y);
  float snow=weather.x*smoothstep(-.35,.35,local.y+speckle-.45);
  ALBEDO=mix(leaves,vec3(.69,.81,.94),snow)*brightness*(.8+.24*UV.x);
  NORMAL=normalize(NORMAL+vec3(fine-.5,clusters-.5,.2));
  EMISSION=tint*.09;
  SPECULAR=.08;
  ROUGHNESS=.97;
 }else{
  float rows=abs(fract(local.x*.79)-.5);
  float furrow=smoothstep(.14,.37,rows+.3*(broad-.5));
  furrow=mix(furrow,.5,smoothstep(.35,1.,fwidth(local.x)));
  float grainy=.69+.38*fine+.23*broad;
  ALBEDO=tint*mix(.95+.1*fine,grainy*(.54+.37*furrow),field);
  ROUGHNESS=.88;
  SPECULAR=.17;
 }
}
