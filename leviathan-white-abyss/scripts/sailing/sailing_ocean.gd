extends Node2D

@export var ocean_extent: Vector2 = Vector2(2200, 1600)
@export var wave_grid_size: float = 96.0


func _draw() -> void:
	var area := Rect2(-ocean_extent * 0.5, ocean_extent)
	draw_rect(area, Color(0.025, 0.105, 0.135), true)
	draw_rect(area, Color(0.12, 0.22, 0.235), false, 5.0)

	var left := int(area.position.x)
	var right := int(area.end.x)
	var top := int(area.position.y)
	var bottom := int(area.end.y)
	var spacing := int(wave_grid_size)
	for y in range(top + spacing, bottom, spacing):
		var offset := spacing / 2 if posmod(y / spacing, 2) else 0
		for x in range(left + spacing, right, spacing * 2):
			draw_line(
				Vector2(x + offset - 18, y),
				Vector2(x + offset + 18, y),
				Color(0.18, 0.34, 0.36, 0.42),
				2.0
			)
