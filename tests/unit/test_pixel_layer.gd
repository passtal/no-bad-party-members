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


func test_scaled_viewport_fits_the_screen_with_less_than_one_pixel_left() -> void:
	var screens: Array[Vector2i] = [
		Vector2i(1280, 720), Vector2i(1366, 768), Vector2i(1280, 800),
		Vector2i(1920, 1200), Vector2i(2560, 1080), Vector2i(3440, 1440),
	]
	for screen: Vector2i in screens:
		var pixel_scale: int = PixelLayer.integer_scale(screen, BASE)
		var scaled: Vector2i = PixelLayer.viewport_size(screen, pixel_scale) * pixel_scale
		var leftover: Vector2i = screen - scaled
		assert_true(leftover.x >= 0 and leftover.y >= 0, "%s: 화면을 넘침" % screen)
		assert_true(leftover.x < pixel_scale and leftover.y < pixel_scale, "%s: 남는 띠가 도트 한 칸 이상" % screen)
