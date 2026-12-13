extends Node

@onready var main_ui: Control = $Menu/MainUI
@onready var play_button: Button = $Menu/MainUI/MarginContainer/LayoutVBox/BottomHalf/ButtonsVBox/PlayButton

var _starting: bool = false

func _ready() -> void:
	River.init_game()
	play_button.pressed.connect(_start_game)
	$Menu/MainUI/MarginContainer/LayoutVBox/BottomHalf/ButtonsVBox/SettingsButton.pressed.connect(_show_settings)
	$Menu/MainUI/MarginContainer/LayoutVBox/BottomHalf/ButtonsVBox/CreditsButton.pressed.connect(_show_credits)
	$Menu/MainUI/MarginContainer/LayoutVBox/BottomHalf/ButtonsVBox/ExitButton.pressed.connect(get_tree().quit)

func _show_settings() -> void:
	SettingsModal.open()

func _show_credits() -> void:
	CreditsModal.open()

func _start_game() -> void:
	if _starting:
		return
	_starting = true
	main_ui.hide()
	var entered: bool = await $DirectionManager.frog_entrance()
	if not entered:
		_starting = false
		main_ui.show()
