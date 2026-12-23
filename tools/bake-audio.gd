extends SceneTree

func _initialize():
 var sound=preload("res://scripts/sound.gd").new()
 sound.setup([])
 var file=FileAccess.open("res://assets/web-audio.bin",FileAccess.WRITE)
 for id in sound.voices:
  file.store_var(sound.voices[id].stream.data)
 file.close()
 sound.free()
 quit()
