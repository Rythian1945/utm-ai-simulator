extends MeshInstance3D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	getSize()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func getSize():
	print(get_aabb().size.x)
	print(get_aabb().size.y)
	print(get_aabb().size.z)
