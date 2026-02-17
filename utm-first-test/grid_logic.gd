extends Node3D

@export var grid_width := 200
@export var grid_height := 200
@export var cell_size := 50.0   # 5 meters

@onready var astar := AStar3D.new()

func _ready():
	generate_grid()
	connect_neighbors()

func node_id(x, y):
	return x + y * grid_width

func generate_grid():
	for y in range(grid_height):
		for x in range(grid_width):
			var id = node_id(x, y)
			var pos = Vector3(
				x * cell_size,
				0,
				y * cell_size
			)
			astar.add_point(id, pos)

func connect_neighbors():
	for y in range(grid_height):
		for x in range(grid_width):
			var id = node_id(x, y)

			if x < grid_width - 1:
				astar.connect_points(id, node_id(x + 1, y), false)

			if y < grid_height - 1:
				astar.connect_points(id, node_id(x, y + 1), false)

			# Diagonals (optional)
			if x < grid_width - 1 and y < grid_height - 1:
				astar.connect_points(id, node_id(x + 1, y + 1), false)

			if x > 0 and y < grid_height - 1:
				astar.connect_points(id, node_id(x - 1, y + 1), false)
