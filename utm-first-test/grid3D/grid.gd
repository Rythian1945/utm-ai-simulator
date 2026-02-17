@tool
extends Node3D

@export var width := 5:
	set(value):
		width = value
		if Engine.is_editor_hint() and is_inside_tree():
			_ready()

@export var height := 5:
	set(value):
		height = value
		if Engine.is_editor_hint() and is_inside_tree():
			_ready()

@export var margin := 50.0:
	set(value):
		margin = value
		if Engine.is_editor_hint() and is_inside_tree():
			_ready()

@export var cellSize := 0.5:
	set(value):
		cellSize = value
		if Engine.is_editor_hint() and is_inside_tree():
			_ready()

@export var depth := 1:
	set(value):
		depth = value
		if Engine.is_editor_hint() and is_inside_tree():
			_ready()

func _ready() -> void:
	_remove_grid()
	_create_grid()

func _remove_grid():
	for node in get_children():
		node.queue_free()

func _create_grid():
	for y in range(depth):
		for z in range(height):
			for x in range(width):

				var mesh := MeshInstance3D.new()
				var sphere := SphereMesh.new()

				sphere.radius = cellSize * 0.5
				sphere.height = cellSize

				mesh.mesh = sphere
				add_child(mesh)

				mesh.global_position = global_position + Vector3(
					x * (cellSize + margin),
					y * (cellSize + margin),
					z * (cellSize + margin)
				)

				if Engine.is_editor_hint():
					mesh.owner = get_tree().edited_scene_root
