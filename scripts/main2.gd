extends Node

@onready var main_ui: Control = $Menu/MainUI
@onready var play_button: Button = $Menu/MainUI/MarginContainer/LayoutVBox/BottomHalf/ButtonsVBox/PlayButton
@onready var page: Control = $Menu/SecondaryPage
@onready var page_title: Label = $Menu/SecondaryPage/Margin/Content/PageTitle
@onready var page_text: RichTextLabel = $Menu/SecondaryPage/Margin/Content/PageText
@onready var back_button: Button = $Menu/SecondaryPage/Margin/Content/BackButton

var _starting: bool = false

func _ready() -> void:
	River.init_game()
	play_button.pressed.connect(_start_game)
	$Menu/MainUI/MarginContainer/LayoutVBox/BottomHalf/ButtonsVBox/HowToPlayButton.pressed.connect(_show_help)
	$Menu/MainUI/MarginContainer/LayoutVBox/BottomHalf/ButtonsVBox/SettingsButton.pressed.connect(_show_settings)
	$Menu/MainUI/MarginContainer/LayoutVBox/BottomHalf/ButtonsVBox/ExitButton.pressed.connect(get_tree().quit)
	back_button.pressed.connect(_close_page)

func _show_page(title: String, text: String) -> void:
	main_ui.hide()
	page_title.text = title
	page_text.text = text
	page_text.scroll_to_line(0)
	page.show()
	back_button.grab_focus()

func _show_help() -> void:
	_show_page("How to Play", "Hold to aim.\nRelease to jump.\n\nHold longer to jump farther.\n\nLand on the leaves and stay out of the water!\n\nTouch the screen or use Space.")

func _show_settings() -> void:
	SettingsModal.open()

func _close_page() -> void:
	page.hide()
	main_ui.show()

func _start_game() -> void:
	if _starting:
		return
	_starting = true
	main_ui.hide()
	page.hide()
	var entered: bool = await $DirectionManager.frog_entrance()
	if not entered:
		_starting = false
		main_ui.show()
