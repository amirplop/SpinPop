extends SceneTree

func _initialize() -> void:
	call_deferred("_smoke")

func _smoke() -> void:
	var packed: PackedScene = load("res://scenes/Gameplay.tscn")
	if packed == null:
		push_error("SMOKE: Gameplay scene failed to load")
		quit(1)
		return
	var scene: Node = packed.instantiate()
	root.add_child(scene)
	await process_frame
	var board: Node = scene.get_node_or_null("BoardContainer/Board")
	if board == null or board.get_child_count() != 49:
		push_error("SMOKE: Expected a 7x7 board, found " + str(board.get_child_count() if board != null else -1))
		quit(1)
		return
	var colors: Dictionary = {}
	for cell in board.get_children():
		if cell is Sprite2D:
			colors[cell.color_index] = true
			if cell.texture == null:
				push_error("SMOKE: Tile texture missing")
				quit(1)
				return
	if colors.size() < 3:
		push_error("SMOKE: Board did not generate multiple colors")
		quit(1)
		return
	print("SMOKE_SUCCESS: Gameplay started; 49 textured tiles, ", colors.size(), " colors")
	await create_timer(0.15).timeout
	quit()
