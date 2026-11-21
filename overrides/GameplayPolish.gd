extends Node

## Responsive gameplay presentation for portrait and landscape phones.
var game: Node2D
var board_holder: Node2D
var board_panel: Panel
var hud_panel: Panel
var title: Label
var tagline: Label
var instructions: Label
var instruction_panel: Panel
var background: TextureRect

func _ready() -> void:
	game = get_parent() as Node2D
	board_holder = game.get_node("BoardContainer")
	var old_bg: ColorRect = game.get_node("Background")
	old_bg.color = Color("0b1027")
	game.get_node("BackgroundPattern").hide()
	var gradient = Gradient.new()
	gradient.set_color(0, Color("172553"))
	gradient.set_color(1, Color("0b1026"))
	var tex = GradientTexture2D.new()
	tex.gradient = gradient
	tex.fill_from = Vector2(0.0, 0.0)
	tex.fill_to = Vector2(0.0, 1.0)
	tex.width = 8
	tex.height = 512
	background = TextureRect.new()
	background.texture = tex
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_SCALE
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	game.add_child(background)
	game.move_child(background, old_bg.get_index() + 1)
	board_panel = _panel(Color("141d3d"), Color("5779ba"), 30, 5)
	board_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	game.add_child(board_panel)
	game.move_child(board_panel, board_holder.get_index())
	var canvas: CanvasLayer = game.get_node("UILayer")
	hud_panel = _panel(Color("162449"), Color("4272aa"), 26, 2)
	canvas.add_child(hud_panel)
	hud_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.move_child(hud_panel, 0)
	title = _label("SPIN POP", 46, Color("ffdd79"))
	canvas.add_child(title)
	tagline = _label("TWIST  •  MATCH  •  POP", 18, Color("a7d8ff"))
	canvas.add_child(tagline)
	instruction_panel = _panel(Color("233258"), Color("4565a5"), 20, 2)
	instruction_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(instruction_panel)
	instructions = _label("TAP THE + BETWEEN FOUR JELLIES", 17, Color("d6ecff"))
	instructions.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	canvas.add_child(instructions)
	var top: HBoxContainer = game.get_node("UILayer/TopBar")
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	top.add_theme_constant_override("separation", 40)
	for box in top.get_children():
		for node in box.get_children():
			if node is Label:
				if node.name.ends_with("Label"):
					node.add_theme_font_size_override("font_size", 17)
				else:
					node.add_theme_font_size_override("font_size", 38)
	var pause: Button = game.get_node("UILayer/PauseButton")
	pause.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	pause.text = "Ⅱ"
	pause.add_theme_font_size_override("font_size", 33)
	pause.add_theme_stylebox_override("normal", _style(Color("223765"), Color("7299db"), 20, 2))
	pause.add_theme_stylebox_override("hover", _style(Color("334d80"), Color("90b7ff"), 20, 2))
	pause.add_theme_stylebox_override("pressed", _style(Color("14284e"), Color("93caff"), 20, 2))
	pause.add_theme_color_override("font_color", Color.WHITE)
	for y in range(1, 7):
		for x in range(1, 7):
			var marker = Label.new()
			marker.text = "+"
			marker.add_theme_font_size_override("font_size", 13)
			marker.add_theme_color_override("font_color", Color(1, 1, 1, 0.85))
			marker.position = Vector2(x * 64 - 5, y * 64 - 8)
			marker.mouse_filter = Control.MOUSE_FILTER_IGNORE
			board_holder.add_child(marker)
	get_viewport().size_changed.connect(_layout)
	call_deferred("_layout")

func _style(bg: Color, outline: Color, radius: int, border: int) -> StyleBoxFlat:
	var s = StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = outline
	s.set_border_width_all(border)
	s.set_corner_radius_all(radius)
	s.shadow_color = Color(0.01, 0.015, 0.06, 0.65)
	s.shadow_size = 12
	s.shadow_offset = Vector2(0, 7)
	return s

func _panel(bg: Color, outline: Color, radius: int, border: int) -> Panel:
	var p = Panel.new()
	p.add_theme_stylebox_override("panel", _style(bg, outline, radius, border))
	return p

func _label(value: String, size: int, color: Color) -> Label:
	var l = Label.new()
	l.text = value
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color("171936"))
	l.add_theme_constant_override("outline_size", 3)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _layout() -> void:
	if not is_instance_valid(game) or not is_instance_valid(board_holder):
		return
	var dimensions = get_viewport().get_visible_rect().size
	var w: float = dimensions.x
	var h: float = dimensions.y
	var portrait: bool = w < h * 0.9
	var header_height: float = 145.0 if portrait else 128.0
	var footer_height: float = 93.0 if portrait else 46.0
	var max_width: float = w - (38.0 if portrait else 140.0)
	var scale_factor: float = minf((max_width - 45.0) / 448.0, (h - header_height - footer_height - 75.0) / 448.0)
	scale_factor = clampf(scale_factor, 0.45, 2.6)
	var dimension: float = scale_factor * 448.0
	var panel_size: float = dimension + 34.0
	var board_y: float = maxf(header_height + 22.0, (h - panel_size) * 0.5 + 23.0)
	board_y = minf(board_y, h - panel_size - footer_height + 7.0)
	var left = (w - panel_size) * 0.5
	board_panel.position = Vector2(left, board_y)
	board_panel.size = Vector2(panel_size, panel_size)
	board_holder.scale = Vector2.ONE * scale_factor
	board_holder.position = Vector2(left + 17.0, board_y + 17.0)
	background.position = Vector2.ZERO
	background.size = dimensions
	var old_bg: ColorRect = game.get_node("Background")
	old_bg.position = Vector2.ZERO
	old_bg.size = dimensions
	var hud_width: float = minf(480.0, w * 0.62)
	hud_panel.size = Vector2(hud_width, 92)
	hud_panel.position = Vector2((w - hud_width) * 0.5, 22.0)
	var bar: HBoxContainer = game.get_node("UILayer/TopBar")
	bar.position = hud_panel.position + Vector2(20, 10)
	bar.size = hud_panel.size - Vector2(40, 20)
	var pause: Button = game.get_node("UILayer/PauseButton")
	pause.position = Vector2(w - 87, 33)
	pause.size = Vector2(65, 65)
	if portrait:
		title.position = Vector2(26, 32)
		title.add_theme_font_size_override("font_size", 32)
		tagline.visible = false
		hud_panel.position = Vector2((w - minf(w - 30.0, 395.0)) * 0.5, 120)
		hud_panel.size = Vector2(minf(w - 30.0, 395.0), 84)
		bar.position = hud_panel.position + Vector2(12, 8)
		bar.size = hud_panel.size - Vector2(24, 12)
		board_y = maxf(board_y, 224.0)
		board_panel.position.y = board_y
		board_holder.position.y = board_y + 17.0
	else:
		title.add_theme_font_size_override("font_size", 52)
		title.position = Vector2(36, 31)
		tagline.visible = true
		tagline.position = Vector2(40, 96)
	var text_width = minf(510.0, w - 34.0)
	instruction_panel.size = Vector2(text_width, 42)
	instruction_panel.position = Vector2((w - text_width) / 2.0, minf(h - 51.0, board_y + panel_size + 13.0))
	instructions.size = instruction_panel.size
	instructions.position = instruction_panel.position + Vector2(0, 5)
	instructions.add_theme_font_size_override("font_size", 15 if portrait else 17)
