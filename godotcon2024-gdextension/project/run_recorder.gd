extends Node

@export var capture_interval := 5.0
@export var camera_path := NodePath("../Camera3D")
@export var image_prefix := "frame"
@export var metrics_filename := "metrics.json"

var _elapsed := 0.0
var _frame_idx := 0
var _output_dir := ""
var _camera: Camera3D
var _metrics_path := ""
var _latest_marker := ""

func _ready() -> void:
	_camera = get_node_or_null(camera_path)
	_output_dir = _resolve_output_dir()
	if _output_dir == "":
		push_error("RunRecorder could not resolve an output directory")
		set_process(false)
		return
	DirAccess.make_dir_recursive_absolute(_output_dir)
	_metrics_path = _output_dir.path_join(metrics_filename)
	_latest_marker = _output_dir.path_join("latest_image.txt")
	_write_run_info()
	_capture_snapshot()

func _process(delta: float) -> void:
	if capture_interval <= 0.0:
		return
	_elapsed += delta
	if _elapsed >= capture_interval:
		_elapsed = 0.0
		_capture_snapshot()

func _resolve_output_dir() -> String:
	if OS.has_environment("RUN_OUTPUT_DIR"):
		var env_path := OS.get_environment("RUN_OUTPUT_DIR").strip_edges()
		if env_path != "":
			return env_path
	return ProjectSettings.globalize_path("user://runs")

func _capture_snapshot() -> void:
	var viewport := get_viewport()
	if viewport == null or viewport.get_texture() == null:
		return
	var image := viewport.get_texture().get_image()
	if image == null:
		return
	var file_name := "%s_%05d.png" % [image_prefix, _frame_idx]
	var file_path := _output_dir.path_join(file_name)
	var err := image.save_png(file_path)
	if err != OK:
		push_warning("RunRecorder failed to save image: %s" % file_path)
		return
	_frame_idx += 1
	var latest_file := FileAccess.open(_latest_marker, FileAccess.WRITE)
	if latest_file:
		latest_file.store_string(file_name)
	_save_metrics()

func _save_metrics() -> void:
	var payload := {
		"frame": _frame_idx,
		"timestamp": Time.get_datetime_string_from_system(true),
		"camera": _serialize_camera(),
	}
	var file := FileAccess.open(_metrics_path, FileAccess.WRITE)
	if file == null:
		push_warning("RunRecorder could not open metrics file: %s" % _metrics_path)
		return
	file.store_string(JSON.stringify(payload, "\t"))

func _serialize_camera() -> Dictionary:
	if _camera == null:
		return {}
	return {
		"position": _vector_to_dict(_camera.global_position),
		"rotation_degrees": _vector_to_dict(_camera.global_rotation_degrees),
		"fov": _camera.fov,
	}

func _vector_to_dict(vec: Vector3) -> Dictionary:
	return {"x": vec.x, "y": vec.y, "z": vec.z}

func _write_run_info() -> void:
	var info := {
		"output_dir": _output_dir,
		"started_at": Time.get_datetime_string_from_system(true),
		"godot_version": Engine.get_version_info().get("string", "unknown"),
	}
	var file := FileAccess.open(_output_dir.path_join("run_info.json"), FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(info, "\t"))
