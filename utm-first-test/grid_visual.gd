extends Node3D

@export var grid_width := 200
@export var grid_height := 200
@export var tiers := 3
@export var cell_size := 50.0
@export var tier_height := 20.0

@export var show_grid := true

func _process(_dt):
	visible = show_grid

func _draw():
	if not show_grid:
		return

	for t in range(tiers):
		for y in range(grid_height):
			for x in range(grid_width):
				var p = Vector3(
					x * cell_size,
					t * tier_height,
					y * cell_size
				)
				draw_sphere(p, 1.5)
