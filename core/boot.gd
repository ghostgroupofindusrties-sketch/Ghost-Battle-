extends Node
## Entry scene: routes to the dedicated-server bootstrap or the client menu
## (PLAN §3.5.2: server mode comes from the `dedicated_server` feature tag or
## the `--server` user argument, never from `--headless` alone).

const MAIN_MENU := "res://ui/main_menu/main_menu.tscn"
const SERVER_MAIN := "res://server/server_main.tscn"
const TEST_CLIENTS := "res://game/test_clients.tscn"


var _intro_finished := false
var _intro_player: VideoStreamPlayer


func _ready() -> void:
	if Platform.user_args.has("--pseudoloc"):
		_pseudolocalize()
	if Platform.user_args.has("--replay-check"):
		var check := ReplayCheck.new()
		check.finished.connect(func(_s: String) -> void: get_tree().quit())
		add_child(check)
		return
	if Platform.user_args.has("--native-parity"):
		var parity := NativeParityCheck.new()
		parity.finished.connect(func(_s: String) -> void: get_tree().quit())
		add_child(parity)
		return
	if Platform.user_args.has("--lighting-test"):
		get_tree().change_scene_to_file.call_deferred("res://maps/lighting_test/lighting_test.tscn")
		return
	if not Platform.is_dedicated_server() and not Platform.user_args.has("--test-clients"):
		if _play_brand_intro():
			return
	_continue_boot()


## Plays the supplied 10-second studio intro instead of the default engine
## splash. The game still starts normally when the optional media file is absent.
func _play_brand_intro() -> bool:
	const INTRO := "res://art/branding/ghost_battle_intro.ogv"
	if not FileAccess.file_exists(INTRO):
		return false
	var stream := load(INTRO) as VideoStream
	if stream == null:
		push_warning("Ghost Battle intro video could not be loaded: " + INTRO)
		return false
	var layer := CanvasLayer.new()
	layer.layer = 100
	add_child(layer)
	var screen := ColorRect.new()
	screen.color = Color.BLACK
	screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(screen)
	_intro_player = VideoStreamPlayer.new()
	_intro_player.stream = stream
	_intro_player.expand = true
	_intro_player.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_intro_player.finished.connect(_finish_brand_intro)
	screen.add_child(_intro_player)
	_intro_player.play()
	# Failsafe for a missing/invalid video-end signal on a device.
	get_tree().create_timer(10.5).timeout.connect(_finish_brand_intro)
	return true


func _finish_brand_intro() -> void:
	if _intro_finished:
		return
	_intro_finished = true
	_continue_boot()


func _continue_boot() -> void:
	var target := SERVER_MAIN if Platform.is_dedicated_server() else MAIN_MENU
	if not Platform.is_dedicated_server() and Platform.user_args.has("--test-clients"):
		target = TEST_CLIENTS
	get_tree().change_scene_to_file.call_deferred(target)


## Release check (PLAN §3.16): every translated string accented, 40% longer
## and bracketed, so clipped or untranslated text shows up on screenshots.
func _pseudolocalize() -> void:
	var base := "internationalization/pseudolocalization/"
	ProjectSettings.set_setting(base + "expansion_ratio", 0.4)
	ProjectSettings.set_setting(base + "replace_with_accents", true)
	ProjectSettings.set_setting(base + "double_vowels", false)
	ProjectSettings.set_setting(base + "fake_bidi", false)
	ProjectSettings.set_setting(base + "override", false)
	ProjectSettings.set_setting(base + "skip_placeholders", true)
	ProjectSettings.set_setting(base + "prefix", "[")
	ProjectSettings.set_setting(base + "suffix", "]")
	TranslationServer.pseudolocalization_enabled = true
	TranslationServer.reload_pseudolocalization()
