extends Control
## Ten-second GHOST BATTLE launch presentation; falls back to the existing menu.

const MAIN_MENU := "res://ui/main_menu/main_menu.tscn"
const VIDEO_PATH := "res://art/branding/ghost_battle_intro.ogv"
const VIDEO_ASPECT := 16.0 / 9.0

var _video := VideoStreamPlayer.new()
var _fallback := Timer.new()
var _finished := false


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var background := ColorRect.new()
	background.color = Color.BLACK
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	_video.name = "IntroVideo"
	_video.expand = true
	_video.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_video.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_video)
	get_viewport().size_changed.connect(_fit_video)
	_fit_video()
	_video.finished.connect(_open_menu)
	_fallback.one_shot = true
	_fallback.wait_time = 11.0
	_fallback.timeout.connect(_open_menu)
	add_child(_fallback)
	if not ResourceLoader.exists(VIDEO_PATH):
		_open_menu()
		return
	var stream := load(VIDEO_PATH)
	if stream == null:
		_open_menu()
		return
	_video.stream = stream
	_video.play()
	_fallback.start()


func _fit_video() -> void:
	var viewport_size := get_viewport_rect().size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return
	var fitted := Vector2(viewport_size.x, viewport_size.x / VIDEO_ASPECT)
	if fitted.y > viewport_size.y:
		fitted = Vector2(viewport_size.y * VIDEO_ASPECT, viewport_size.y)
	_video.position = (viewport_size - fitted) * 0.5
	_video.size = fitted


func _open_menu() -> void:
	if _finished:
		return
	_finished = true
	_fallback.stop()
	get_tree().change_scene_to_file.call_deferred(MAIN_MENU)
