extends SceneTree
func _initialize():
 var target="demo" if "demo" in OS.get_cmdline_user_args() else "web"
 var file=FileAccess.open("res://builds/%s/engine-notices.txt"%target,FileAccess.WRITE)
 file.store_string(Engine.get_license_text()+"\n")
 var licenses=Engine.get_license_info()
 for name in licenses:
  file.store_string("\n"+name+"\n"+licenses[name]+"\n")
 for component in Engine.get_copyright_info():
  file.store_string("\n"+component.name+"\n")
  for part in component.parts:
   file.store_string(part.license+"\n"+"\n".join(part.copyright)+"\n")
 file.store_string("\n"+FileAccess.get_file_as_string("res://assets/UbuntuSans-LICENSE.txt"))
 file.close()
 quit()
