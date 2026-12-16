extends SceneTree
func _initialize():
	var out=FileAccess.open(ProjectSettings.globalize_path("res://../release/Engine notices.txt"),FileAccess.WRITE)
	out.store_line("Godot Engine "+Engine.get_version_info().string+"\n")
	out.store_line(Engine.get_license_text())
	var texts=Engine.get_license_info()
	for item in Engine.get_copyright_info():
		out.store_line("\n"+item.name)
		for part in item.parts:
			for copyright in part.copyright:out.store_line(copyright)
			out.store_line(part.license)
	for key in texts:
		out.store_line("\n"+key+"\n"+texts[key])
	out.close()
	quit()

