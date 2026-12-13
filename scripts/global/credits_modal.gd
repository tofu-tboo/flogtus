extends "res://scripts/ui/menu_modal.gd"

@onready var _close: Button = $CanvasLayer/Overlay/Center/Panel/Margin/Layout/Close

const FONT_LICENSE: Resource = preload("res://fonts/press_start_2p_license.tres")

func _ready() -> void:
	super._ready()
	_close.pressed.connect(back)

func _prepare_open() -> void:
	var text: RichTextLabel = $CanvasLayer/Overlay/Center/Panel/Margin/Layout/Scroll/Content/CreditsText
	text.clear()
	text.push_font_size(9)
	text.push_bold()
	text.add_text("FONT")
	text.pop()
	text.pop()
	text.newline()
	text.push_font_size(8)
	text.add_text("Press Start 2P")
	text.pop()
	text.newline()
	text.add_text("The Press Start 2P Project Authors")
	text.newline()
	text.newline()
	text.push_font_size(7)
	text.add_text("SIL Open Font License 1.1")
	text.pop()
	text.newline()
	text.push_font_size(6)
	text.add_text(str(FONT_LICENSE.get_meta(&"text")))
	text.pop()
	text.scroll_to_line(0)
