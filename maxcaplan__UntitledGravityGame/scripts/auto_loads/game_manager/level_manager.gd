extends Node
class_name LevelManager

var current_level : Level

var loading_level := false
var level_path : String
var progress := 0
var load_status := 0

signal level_loaded(level: Level)
signal level_failed_load()

func load_level_async(path: String) -> Error:
	loading_level = true
	level_path = path
	return ResourceLoader.load_threaded_request(path, "Level")

func change_current_level(level: Level) -> void:
	current_level.free()
	add_child(level)
	current_level = level

func _update_level_load_status_and_progress(path: String) -> void:
	if !loading_level: return
	var prog_arr = []
	load_status = ResourceLoader.load_threaded_get_status(path, prog_arr)
	progress = prog_arr[0]

func _get_loaded_level(path: String) -> Level:
	var res = ResourceLoader.load_threaded_get(path)
	if not (res is Level): return
	loading_level = false
	return res

func _ready():
	for child in get_tree().root.get_children():
		if child is Level:
			current_level = child
			level_loaded.emit(current_level)
			break

func _process(_delta):
	if loading_level:
		_update_level_load_status_and_progress(level_path)
		
		if load_status == ResourceLoader.THREAD_LOAD_LOADED:
			level_loaded.emit(_get_loaded_level(level_path))
			return
		
		if load_status == ResourceLoader.THREAD_LOAD_FAILED: 
			level_failed_load.emit()
			return




