extends Control
## Shaping stays in Godot so script ligatures, fallback fonts and the two
## language editions keep their kerning. Only the shader clock changes per frame.

var text: String = "":
	set(value):
		text = value
		queue_redraw()

var horizontal_alignment: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT:
	set(value):
		horizontal_alignment = value
		queue_redraw()

func _draw() -> void:
	if text.is_empty():
		return
	var font := get_theme_font("font")
	var point := get_theme_font_size("font_size")
	var spacing := get_theme_constant("line_spacing")
	var pen := material as ShaderMaterial
	var duration := clampf(text.length() * 0.072, 0.72, 3.85)
	if point >= 44:
		duration = 1.23
	pen.set_shader_parameter("pigment", get_theme_color("font_color"))
	pen.set_shader_parameter("writing_time", duration)
	pen.set_shader_parameter("em", float(point))

	var shaper := TextServerManager.get_primary_interface()
	var canvas := get_canvas_item()
	var row_top := 0.0
	var offset := 0
	var total := float(maxi(text.length() - 1, 1))
	for row in text.split("\n", true):
		if row.is_empty():
			row_top += font.get_height(point) + spacing
			offset += 1
			continue
		var line := TextLine.new()
		line.add_string(row, font, point)
		var cursor := 0.0
		if horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER:
			cursor = roundf((size.x - line.get_size().x) * 0.5)
		var baseline := roundf(row_top + line.get_line_ascent())
		for glyph in shaper.shaped_text_get_glyphs(line.get_rid()):
			var face: RID = glyph.font_rid
			var advance: float = glyph.advance
			var delta_pos: Vector2 = glyph.offset
			var order := clampf((offset + int(glyph.start)) / total, 0.0, 1.0)
			for copy in int(glyph.get("repeat", 1)):
				if face.is_valid() and int(glyph.index) != 0:
					var pos := Vector2(cursor, baseline) + delta_pos
					# Each glyph sends its logical order and local writing origin
					# in RGB. The glyph atlas supplies the original alpha mask.
					var data := Color(order, (cursor + advance * 0.5) / 1024.0, baseline / 1024.0, 1.0)
					shaper.font_draw_glyph(face, canvas, glyph.font_size, pos, glyph.index, data)
				cursor += advance
		offset += row.length() + 1
		row_top += maxf(font.get_height(point), line.get_size().y) + spacing
