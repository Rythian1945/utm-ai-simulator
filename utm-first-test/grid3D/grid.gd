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
func _process(_delta):
	if not Engine.is_editor_hint():
		_draw_debug()
func _remove_grid():
	for node in get_children():
		node.queue_free()
func _draw_debug():
	var space := get_world_3d().direct_space_state

	for y in range(depth):
		for z in range(height):
			for x in range(width):

				var cell_world_pos := global_position + Vector3(
					x * (cellSize + margin),
					y * (cellSize + margin),
					z * (cellSize + margin)
				)

				var from := Vector3(cell_world_pos.x, 1000, cell_world_pos.z)
				var to   := Vector3(cell_world_pos.x, -1000, cell_world_pos.z)

				DebugDraw3D.draw_line(from, to, Color.RED)
func _create_grid():
	var space := get_world_3d().direct_space_state

	for y in range(depth):
		for z in range(height):
			for x in range(width):

				var cell_world_pos := global_position + Vector3(
					x * (cellSize + margin),
					y * (cellSize + margin),
					z * (cellSize + margin)
				)

				var from := Vector3(cell_world_pos.x, 1000, cell_world_pos.z)
				var to   := Vector3(cell_world_pos.x, -1000, cell_world_pos.z)
				

				var query := PhysicsRayQueryParameters3D.create(from, to)
				query.collide_with_areas = false
				query.collide_with_bodies = true

				var hit := space.intersect_ray(query)
				# Only spawn if NOT underground
				if not hit or cell_world_pos.y >= hit.position.y:

					var mesh := MeshInstance3D.new()
					var sphere := SphereMesh.new()

					sphere.radius = cellSize * 0.5
					sphere.height = cellSize

					mesh.mesh = sphere
					add_child(mesh)

					mesh.global_position = cell_world_pos

					if Engine.is_editor_hint():
						mesh.owner = get_tree().edited_scene_root
