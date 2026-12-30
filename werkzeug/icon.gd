extends SceneTree
## Macht aus icon.svg das App-Icon als PNG ohne Transparenz.
func _init() -> void:
	var b := Image.new()
	b.load_svg_from_string(FileAccess.get_file_as_string("res://icon.svg"), 1.0)
	b.convert(Image.FORMAT_RGB8)
	b.save_png("res://icon-1024.png")
	print(b.get_size())
	quit()
