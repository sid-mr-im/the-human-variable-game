extends SceneTree

func _initialize() -> void:
	var file := FileAccess.open(OS.get_cmdline_user_args()[0],FileAccess.WRITE)
	if not file:
		quit(1)
		return
	file.store_line(Engine.get_license_text())
	for component in Engine.get_copyright_info():
		file.store_line(component.name)
		for part in component.parts:
			for author in part.copyright:
				file.store_line("Copyright "+author)
			file.store_line(part.license)
	var licenses := Engine.get_license_info()
	for license in licenses:
		file.store_line("\n"+license+"\n"+licenses[license])
	file.close()
	quit()
