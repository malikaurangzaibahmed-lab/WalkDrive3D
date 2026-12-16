extends Node
class_name SaveBackend

const SAVE_PATH := "user://savegame.json"
const TEMP_PATH := "user://savegame.tmp"
@export var api_endpoint: String = "" # Optional future cloud-save endpoint.

func save_local(player_pos: Vector3, car_pos: Vector3, cash: int) -> bool:
	var data := {
		"schema_version": 1,
		"player_pos": [player_pos.x, player_pos.y, player_pos.z],
		"car_pos": [car_pos.x, car_pos.y, car_pos.z],
		"cash": maxi(0, cash),
		"timestamp": Time.get_unix_time_from_system()
	}
	var file := FileAccess.open(TEMP_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("Could not open temporary save file: %s" % error_string(FileAccess.get_open_error()))
		return false
	file.store_string(JSON.stringify(data))
	file.flush()
	file.close()
	var absolute_temp := ProjectSettings.globalize_path(TEMP_PATH)
	var absolute_save := ProjectSettings.globalize_path(SAVE_PATH)
	if FileAccess.file_exists(SAVE_PATH):
		var remove_error := DirAccess.remove_absolute(absolute_save)
		if remove_error != OK:
			push_warning("Could not replace previous save: %s" % error_string(remove_error))
			return false
	var err := DirAccess.rename_absolute(absolute_temp, absolute_save)
	if err != OK:
		push_warning("Save replacement failed: %s" % error_string(err))
		return false
	return true

func load_local() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	if int(parsed.get("schema_version", 0)) > 1:
		return {}
	return parsed

const SETTINGS_PATH := "user://settings.cfg"

func save_settings(audio_muted: bool, quality_level: int) -> void:
	var config := ConfigFile.new()
	config.set_value("audio", "muted", audio_muted)
	config.set_value("graphics", "quality", clampi(quality_level, 0, 2))
	config.save(SETTINGS_PATH)

func load_settings() -> Dictionary:
	var config := ConfigFile.new()
	if config.load(SETTINGS_PATH) != OK:
		return {"muted": false, "quality": 1}
	return {
		"muted": bool(config.get_value("audio", "muted", false)),
		"quality": clampi(int(config.get_value("graphics", "quality", 1)), 0, 2)
	}
