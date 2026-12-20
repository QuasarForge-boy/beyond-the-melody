extends RefCounted
## A manifest advertises an installation. Only the game can make a slot playable.
var chapters = [
	{"id":"prologue", "order":0, "title_en":"A Little Light", "title_zh":"一点微光", "chapters_ref":"Prologue", "installed":true, "playable":true},
	{"id":"act1_hearth", "order":1, "title_en":"Hearth & Snow", "title_zh":"风雪与壁炉", "chapters_ref":"1–5", "installed":false, "playable":false},
	{"id":"act2_tulips", "order":2, "title_en":"Twenty Tulips", "title_zh":"二十朵郁金香", "chapters_ref":"6–10", "installed":false, "playable":false},
	{"id":"act3_comet", "order":3, "title_en":"Stone and Comet", "title_zh":"石之音与彗星", "chapters_ref":"11–14", "installed":false, "playable":false},
	{"id":"act4_discord", "order":4, "title_en":"Discord and the Firmament", "title_zh":"苍穹对峙与无序", "chapters_ref":"15–17", "installed":false, "playable":false},
	{"id":"act5_finale", "order":5, "title_en":"Finale in the Snow", "title_zh":"雪夜曲终", "chapters_ref":"18–20", "installed":false, "playable":false}
]
var mounted_dlcs := {}
var _packs := {}

func scan_and_mount(extra_dirs: Array = []) -> void:
	_scan_manifests()
	var dirs = ["user://dlc"]
	if !OS.has_feature("editor"):
		dirs.push_front(OS.get_executable_path().get_base_dir().path_join("dlc"))
	dirs.append_array(extra_dirs)
	for folder in dirs:
		var root := ProjectSettings.globalize_path(folder).simplify_path()
		if !DirAccess.dir_exists_absolute(root):
			continue
		for file in DirAccess.get_files_at(root):
			var path := root.path_join(file)
			if file.get_extension().to_lower() != "pck" or _packs.has(path):
				continue
			if ProjectSettings.load_resource_pack(path, false):
				_packs[path] = true
	_scan_manifests()

func _scan_manifests() -> void:
	for folder in DirAccess.get_directories_at("res://dlc"):
		var path := "res://dlc".path_join(folder).path_join("manifest.json")
		if FileAccess.file_exists(path):
			var data = JSON.parse_string(FileAccess.get_file_as_string(path))
			if data is Dictionary:
				mount_manifest_dict(data)

func mount_manifest_dict(data: Dictionary) -> bool:
	for field in ["id", "kind", "version", "title_en", "title_zh"]:
		if !(data.get(field) is String) or data[field].strip_edges().is_empty():
			return false
	if data.id != data.id.strip_edges() or has_dlc(data.id):
		return false
	if data.kind == "chapter":
		for chapter in chapters:
			if chapter.id == data.get("chapter_id"):
				chapter.installed = true
				if chapter.id in ["act1_hearth", "act2_tulips", "act3_comet", "act4_discord", "act5_finale"] and data.id == chapter.id:
					chapter.playable = true
	mounted_dlcs[data.id] = data.duplicate(true)
	return true

func has_dlc(id: String) -> bool:
	return mounted_dlcs.has(id)

func list_dlcs() -> Array:
	return mounted_dlcs.values().duplicate(true)

func list_chapters() -> Array:
	return chapters.duplicate(true)
