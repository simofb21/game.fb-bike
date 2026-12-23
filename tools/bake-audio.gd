extends SceneTree

func _initialize():
 var sound=preload("res://scripts/sound.gd").new()
 sound.setup([])
 var file=FileAccess.open("res://assets/web-audio.bin",FileAccess.WRITE)
 if file==null:
  push_error("Impossibile creare la cache audio Web")
  sound.free()
  quit(1)
  return
 for id in sound.voices:
  file.store_var(sound.voices[id].stream.data)
 file.flush()
 var result=file.get_error()
 file.close()
 sound.free()
 if result!=OK: push_error("Scrittura incompleta della cache audio Web")
 quit(0 if result==OK else 1)
