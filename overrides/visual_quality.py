from pathlib import Path

root = Path("SPIN_POP")
tile = root / "scripts/Tile.gd"
s = tile.read_text()
start = s.index("func _setup_visuals() -> void:")
end = s.index("# Spring physics update")
replacement = '''# Cached, shader-free images ensure distinct jewel colors on Android.
static var _jelly_cache: Dictionary = {}

func _setup_visuals() -> void:
	centered = true
	offset = Vector2.ZERO
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_apply_color()

func _setup_shader() -> void:
	material = null
	shader_material = null

func set_color(index: int, skin: int = 0) -> void:
	color_index = clampi(index, 0, 5)
	skin_id = clampi(skin, 0, 7)
	_apply_color()

func _apply_color() -> void:
	var palette = [
		Color(1.0, 0.32, 0.48), Color(0.22, 0.89, 0.61),
		Color(0.27, 0.62, 1.0), Color(1.0, 0.76, 0.19),
		Color(0.71, 0.43, 1.0), Color(0.21, 0.86, 0.93)
	]
	var base: Color = palette[color_index]
	match skin_id:
		1: base = base.lerp(Color.WHITE, 0.34)
		2: base = base.lightened(0.17)
		3: base = base.darkened(0.14)
		4: base = Color.from_hsv(0.0, 0.0, 0.4 + float(color_index) * 0.105)
		5: base = Color(1.0, 0.2 + float(color_index) * 0.12, 0.06)
		6: base = Color(0.12, 0.35 + float(color_index) * 0.10, 0.95)
		7: base = Color(0.14, 0.45 + float(color_index) * 0.085, 0.33)
	var key: int = skin_id * 6 + color_index
	if not _jelly_cache.has(key):
		_jelly_cache[key] = _make_jelly_texture(base)
	texture = _jelly_cache[key]
	modulate = Color.WHITE

func _make_jelly_texture(base: Color) -> ImageTexture:
	var image = Image.create(64, 64, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	for py in range(64):
		for px in range(64):
			var v = Vector2(float(px) + 0.5 - 32.0, float(py) + 0.5 - 32.0)
			var q = Vector2(abs(v.x), abs(v.y)) - Vector2(16.5, 16.5)
			var outside = Vector2(maxf(q.x, 0.0), maxf(q.y, 0.0)).length()
			var signed_distance = outside + minf(maxf(q.x, q.y), 0.0) - 11.5
			var coverage = clampf(0.9 - signed_distance, 0.0, 1.0)
			if coverage <= 0.0:
				continue
			var inner_edge = clampf(-signed_distance / 4.0, 0.0, 1.0)
			var top_light = clampf((24.0 - v.y) / 56.0, 0.0, 1.0)
			var spec = 0.0
			var e = Vector2((v.x + 10.0) / 13.5, (v.y + 13.0) / 7.5)
			if e.length_squared() < 1.0:
				spec = pow(1.0 - e.length_squared(), 1.6) * 0.72
			var small = Vector2((v.x - 12.0) / 4.6, (v.y - 13.0) / 3.0)
			if small.length_squared() < 1.0:
				spec += pow(1.0 - small.length_squared(), 1.2) * 0.40
			var luminance = (0.79 + top_light * 0.21) * (0.77 + 0.23 * inner_edge)
			var c = Color(base.r * luminance, base.g * luminance, base.b * luminance)
			c = c.lerp(Color.WHITE, spec)
			var shine_edge = clampf((-signed_distance + 0.2) / 1.7, 0.0, 1.0) - clampf((-signed_distance - 1.9) / 1.7, 0.0, 1.0)
			c = c.lerp(Color.WHITE, shine_edge * 0.20)
			image.set_pixel(px, py, Color(c.r, c.g, c.b, coverage))
	return ImageTexture.create_from_image(image)

'''
tile.write_text(s[:start] + replacement + s[end:])

gameplay = root / "scenes/Gameplay.gd"
source = gameplay.read_text()
needle = "\t_start_new_game()\n"
if needle not in source:
	raise RuntimeError("Gameplay start not found")
source = source.replace(needle, needle + "\tvar polish = preload(\"res://scripts/GameplayPolish.gd\").new()\n\tadd_child(polish)\n", 1)
gameplay.write_text(source)

project = root / "project.godot"
config = project.read_text()
config = config.replace('window/size/orientation="portrait"', 'window/handheld/orientation=0')
if 'window/stretch/mode="canvas_items"' not in config:
	config = config.replace('window/vsync_mode=1', 'window/stretch/mode="canvas_items"\nwindow/vsync_mode=1')
project.write_text(config)

(root / "scripts/GameplayPolish.gd").write_text(Path("overrides/GameplayPolish.gd").read_text())
print("Applied mobile-responsive layout and distinctive colorful jelly tiles")


# A row is not appended to board until its seven colors are generated.
# The original generator erroneously read board[y] while building row y,
# leaving the entire board invalid and visually monochrome.
manager = root / "autoloads/GameManager.gd"
code = manager.read_text()
old = "if x >= 2 and board[y][x-1] == board[y][x-2]:\n\t\t\t\tforbidden.append(board[y][x-1])"
new = "if x >= 2 and row[x-1] == row[x-2]:\n\t\t\t\tforbidden.append(row[x-1])"
if old not in code:
    raise RuntimeError("Board-generation bug pattern not found")
manager.write_text(code.replace(old,new))
print("Fixed GameManager random board generation out-of-range indexing")
