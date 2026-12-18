extends Node

const MAIN_SCENE: PackedScene = preload("res://src/main.tscn")
const SAMPLE_TEXT: String = "세상에 나쁜 파티원은 없다"
const SAMPLE_FONT_SIZE: int = 48
const SAMPLE_POSITION: Vector2 = Vector2(80, 80)
const WAIT_FRAMES: int = 10
const COLOR_TOLERANCE: float = 0.01

var _out_path: String = ""


func _ready() -> void:
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out_path = arg.trim_prefix("--out=")
	var main: Control = MAIN_SCENE.instantiate()
	add_child(main)
	await _wait_frames()

	var viewport: SubViewport = main.get_node("PixelLayer/SubViewport")
	var view_size: Vector2i = viewport.size
	viewport.add_child(_make_checker_sprite(view_size))

	var label: Label = Label.new()
	label.text = SAMPLE_TEXT
	label.add_theme_font_size_override("font_size", SAMPLE_FONT_SIZE)
	label.position = SAMPLE_POSITION
	var backing: ColorRect = ColorRect.new()
	backing.color = Color.BLACK
	main.get_node("UILayer").add_child(backing)
	main.get_node("UILayer").add_child(label)
	await _wait_frames()
	backing.position = label.position
	backing.size = label.size
	await _wait_frames()
	await RenderingServer.frame_post_draw

	var shot: Image = get_viewport().get_texture().get_image()
	var screen_size: Vector2i = get_window().size
	var pixel_scale: int = PixelLayer.integer_scale(screen_size, PixelLayer.BASE_SIZE)
	var leftover: Vector2i = screen_size - view_size * pixel_scale
	var margin: Vector2i = Vector2i((Vector2(leftover) / 2.0).floor())
	var to_screen: Transform2D = get_viewport().get_final_transform()
	var label_rect: Rect2 = (to_screen * label.get_global_rect()).grow(4.0)
	var mismatches: int = _count_checker_mismatches(shot, view_size, pixel_scale, margin, label_rect)
	var pixel_layer: Control = main.get_node("PixelLayer")
	var layer_rect: Rect2 = to_screen * pixel_layer.get_global_rect()

	print("window=%s image=%s screen_scale=%s pixel_scale=%d view=%s margin=%s layer_rect=%s mismatches=%d" % [
		screen_size, shot.get_size(), to_screen.get_scale(), pixel_scale, view_size, margin, layer_rect, mismatches])
	if not _out_path.is_empty():
		shot.save_png(_out_path)
	get_tree().quit(0 if mismatches == 0 else 1)


func _wait_frames() -> void:
	for i: int in WAIT_FRAMES:
		await get_tree().process_frame


func _make_checker_sprite(view_size: Vector2i) -> Sprite2D:
	var checker: Image = Image.create(view_size.x, view_size.y, false, Image.FORMAT_RGBA8)
	for y: int in view_size.y:
		for x: int in view_size.x:
			checker.set_pixel(x, y, Color.WHITE if (x + y) % 2 == 0 else Color.BLACK)
	var sprite: Sprite2D = Sprite2D.new()
	sprite.centered = false
	sprite.texture = ImageTexture.create_from_image(checker)
	return sprite


func _count_checker_mismatches(shot: Image, view_size: Vector2i, pixel_scale: int,
		margin: Vector2i, skip_rect: Rect2) -> int:
	var texel_x: PackedInt32Array = PackedInt32Array()
	for sx: int in view_size.x * pixel_scale:
		texel_x.append(floori(float(sx) / pixel_scale))
	var texel_y: PackedInt32Array = PackedInt32Array()
	for sy: int in view_size.y * pixel_scale:
		texel_y.append(floori(float(sy) / pixel_scale))

	var mismatches: int = 0
	for sy: int in view_size.y * pixel_scale:
		for sx: int in view_size.x * pixel_scale:
			var screen_point: Vector2i = margin + Vector2i(sx, sy)
			if skip_rect.has_point(Vector2(screen_point)):
				continue
			var expected: float = 1.0 if (texel_x[sx] + texel_y[sy]) % 2 == 0 else 0.0
			var actual: Color = shot.get_pixelv(screen_point)
			if absf(actual.r - expected) > COLOR_TOLERANCE or absf(actual.g - expected) > COLOR_TOLERANCE:
				mismatches += 1
	return mismatches
