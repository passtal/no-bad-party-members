class_name PixelLayer
extends SubViewportContainer

const BASE_SIZE: Vector2i = Vector2i(640, 360)

@onready var _viewport: SubViewport = $SubViewport


func _ready() -> void:
	get_window().size_changed.connect(_update_layout)
	_update_layout()


static func integer_scale(screen_size: Vector2i, base_size: Vector2i) -> int:
	var fit_x: int = floori(float(screen_size.x) / base_size.x)
	var fit_y: int = floori(float(screen_size.y) / base_size.y)
	return maxi(1, mini(fit_x, fit_y))


static func viewport_size(screen_size: Vector2i, pixel_scale: int) -> Vector2i:
	return Vector2i(
		floori(float(screen_size.x) / pixel_scale),
		floori(float(screen_size.y) / pixel_scale)
	)


func _update_layout() -> void:
	var screen_size: Vector2i = get_window().size
	var pixel_scale: int = integer_scale(screen_size, BASE_SIZE)
	var view_size: Vector2i = viewport_size(screen_size, pixel_scale)
	var leftover: Vector2i = screen_size - view_size * pixel_scale
	var margin: Vector2i = Vector2i((Vector2(leftover) / 2.0).floor())
	var canvas_to_screen: Transform2D = get_viewport().get_final_transform()
	_viewport.size = view_size
	size = Vector2(view_size)
	scale = Vector2(pixel_scale, pixel_scale) / canvas_to_screen.get_scale()
	position = canvas_to_screen.affine_inverse() * Vector2(margin)
