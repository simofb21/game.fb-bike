extends Node
var road_light=Basis.from_euler(Vector3(-46,-38,0)*PI/180.)
var back=MeshInstance3D.new()
var surface=ShaderMaterial.new()
var lamp=OmniLight3D.new()
var shade=MeshInstance3D.new()
var country=preload("res://assets/tuscany.png")
func setup(game):
 game.cam.add_child(back)
 back.mesh=QuadMesh.new()
 back.mesh.size=Vector2(2,2)
 back.position.z=-10
 back.extra_cull_margin=500
 back.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 surface.shader=Shader.new()
 surface.shader.code="""shader_type spatial;
 render_mode unshaded, fog_disabled, cull_disabled, depth_draw_never;
 uniform sampler2D plate: source_color,filter_linear,repeat_disable;
 uniform float pan=0.;
 uniform float offset_y=0.;
 uniform bool studio;
 uniform bool home;
 uniform bool dark;
 uniform vec3 weather=vec3(0.);
 void vertex(){POSITION=vec4(VERTEX.xy,-.99999,1.);}
 void fragment(){
 vec2 uv=vec2(UV.x,1.-UV.y);
 if(!studio){
  // Keep the valley in frame as the downhill vanishing point drops.
  float start=min(offset_y,.55);
  float span=mix(1.25,.62,smoothstep(.335,.55,start));
  uv=vec2(uv.x*.93+.035+pan,uv.y*span+start);
 }
 vec3 base=dark ? vec3(.063,.118,.11) : vec3(1.);
 if(!studio){
  base=texture(plate,uv).rgb;
  float luma=dot(base,vec3(.21,.72,.07));
  float frost=smoothstep(.04,.65,luma);
  vec3 snow=vec3(.68,.81,.97)*(.22+.78*frost);
  base=mix(base,snow,weather.x*.92);
  base=mix(base,base*vec3(.6,.95,.72),weather.y);
  base=mix(base,vec3(.55,.69,.76),smoothstep(.59,.98,uv.y)*.78);
  base=mix(base,vec3(.013,.027,.077)+base*vec3(.09,.13,.24),weather.z);
 }
 if(home){
  float aspect=VIEWPORT_SIZE.x/VIEWPORT_SIZE.y;
  float scale=min(1.,aspect*9./16.);
  vec2 center=aspect<1. ? vec2(.5,.41) : vec2(.5)+vec2(.409/aspect,-.03)*scale;
  vec2 delta=(vec2(UV.x,1.-UV.y)-center)*vec2(aspect,1.);
  float radius=length(delta)/(aspect<1. ? aspect : scale);
  float disk=1.-smoothstep(.325,.328,radius);
  float ring=1.-smoothstep(.001,.003,abs(radius-.354));
  base=mix(base,dark ? vec3(.086,.26,.212) : vec3(.81,.966,.904),disk);
  base=mix(base,dark ? vec3(.08,.48,.354) : vec3(.67,.91,.816),ring);
 }
 ALBEDO=base;
 }"""
 back.material_override=surface
 game.add_child(lamp)
 lamp.position=Vector3(-1,2.4,-1.7)
 lamp.light_color=Color("ffcc91")
 lamp.light_energy=.78
 lamp.omni_range=4
 game.add_child(shade)
 shade.mesh=PlaneMesh.new()
 shade.scale=Vector3(.32,1,1.24)
 var m=ShaderMaterial.new()
 m.shader=Shader.new()
 m.shader.code="""shader_type spatial;
 render_mode unshaded,blend_mix;
 void fragment(){
 vec2 d=(UV-.5)*2.;
 ALBEDO=vec3(.006,.006,.009);
 float contact=length(vec2(d.x*3.0,(abs(d.y)-.435)*7.0));
 ALPHA=max(.94*(1.-smoothstep(.0,1.,contact)),.82*(1.-smoothstep(.0,1.,length(d))));
 }"""
 shade.material_override=m
func show_scene(game,showroom):
 game.world.visible=not showroom
 lamp.visible=showroom
 shade.visible=showroom and game.state not in ["board","missions","loading"]
 surface.set_shader_parameter("plate",country)
 surface.set_shader_parameter("studio",showroom)
 var env=game.cam.environment
 env.fog_enabled=not showroom
 var home=game.state=="home"
 surface.set_shader_parameter("home",home)
 surface.set_shader_parameter("dark",game.p.dark)
 var portrait=game.state=="look" and game.portrait
 lamp.light_color=Color("fff3eb" if portrait else "ffcc91")
 lamp.position=Vector3(-1.1,2.1,-1.85) if portrait else Vector3(-1,2.4,-1.7)
 game.sun.light_color=Color("f3f6ff" if portrait else "fff0d6")
 env.ambient_light_energy=.47 if home else (.31 if showroom else .30)
 lamp.light_energy=.78 if home else .78
 game.sun.light_energy=.52 if home else .64
 if portrait:
  env.ambient_light_energy=.32
  lamp.light_energy=.38
  game.sun.rotation_degrees=Vector3(-29,121,0)
  game.sun.light_energy=.6
 elif showroom: game.sun.rotation_degrees=Vector3(-41,45,0)
 else: game.sun.basis=game.world.basis*road_light
