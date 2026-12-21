extends SceneTree
func _initialize():
 var file=FileAccess.open("res://builds/web/engine-notices.txt",FileAccess.WRITE)
 file.store_string(Engine.get_license_text()+"\n")
 var licenses=Engine.get_license_info()
 for name in licenses:
  file.store_string("\n"+name+"\n"+licenses[name]+"\n")
 for component in Engine.get_copyright_info():
  file.store_string("\n"+component.name+"\n")
  for part in component.parts:
   file.store_string(part.license+"\n"+"\n".join(part.copyright)+"\n")
 file.close()
 quit()
