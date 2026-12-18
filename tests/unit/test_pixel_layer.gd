extends GutTest

const BASE: Vector2i = Vector2i(640, 360)


func test_integer_scale_for_exact_multiples() -> void:
	assert_eq(PixelLayer.integer_scale(Vector2i(640, 360), BASE), 1)
	assert_eq(PixelLayer.integer_scale(Vector2i(1280, 720), BASE), 2)
	assert_eq(PixelLayer.integer_scale(Vector2i(1920, 1080), BASE), 3)
	assert_eq(PixelLayer.integer_scale(Vector2i(3840, 2160), BASE), 6)


func test_integer_scale_uses_the_smaller_fit() -> void:
	assert_eq(PixelLayer.integer_scale(Vector2i(1366, 768), BASE), 2)
	assert_eq(PixelLayer.integer_scale(Vector2i(1280, 800), BASE), 2)
	assert_eq(PixelLayer.integer_scale(Vector2i(2560, 1080), BASE), 3)


func test_integer_scale_is_at_least_one() -> void:
	assert_eq(PixelLayer.integer_scale(Vector2i(320, 180), BASE), 1)


func test_viewport_size_expands_to_fill_the_screen() -> void:
	assert_eq(PixelLayer.viewport_size(Vector2i(1280, 720), 2), Vector2i(640, 360))
	assert_eq(PixelLayer.viewport_size(Vector2i(1280, 800), 2), Vector2i(640, 400))
	assert_eq(PixelLayer.viewport_size(Vector2i(1366, 768), 2), Vector2i(683, 384))
	assert_eq(PixelLayer.viewport_size(Vector2i(2560, 1080), 3), Vector2i(853, 360))
