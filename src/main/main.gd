extends Control

@onready var rat_button : Button = $Rat/Rat/RatButton
@onready var rat : TextureRect = $Rat/Rat
@onready var rat_anchor : Control = $Rat

@onready var friend_environment : FriendEnvironment = $FriendEnvironment

@onready var monitor : Monitor = $Monitor/MonitorScreen

@onready var monitor_static : ColorRect = $Monitor/MonitorScreen/Static
@onready var static_sfx : AudioStreamPlayer = $Monitor/MonitorScreen/Static/Static
@onready var voice_sfx : AudioStreamPlayer = $Monitor/MonitorScreen/Static/Voice
@onready var game_background : GameBackground = $Background
@onready var black_screen : ColorRect = $BlackScreen

var rat_desired_offset_position : Vector2 = Vector2.ZERO
var rat_desired_rotation : float = 0.0
var rat_rotation_lerp_mod : float = 1.0
var rat_lerp_mod : float = 1.0
var rat_sign : int = 1

var vignette : float = 0.0

func _ready() -> void:
	rat_button.connect("pressed", _on_rat_click)
	GameLogic.code_king_start.connect(_underking_event)
	
	MusicSingleton.play_track(MusicSingleton.Tracks.BASE)
	black_screen.visible = false

func _physics_process(delta: float) -> void:
	lerp_rat_offsets(delta)
	RenderingServer.global_shader_parameter_set("vignette_power",vignette)

func lerp_rat_offsets(delta : float):
	rat.offset_transform_position_ratio = (
		rat.offset_transform_position_ratio.move_toward(rat_desired_offset_position, delta * rat_lerp_mod)
		)
	rat.offset_transform_rotation = move_toward(
		rat.offset_transform_rotation, rat_desired_rotation, delta * rat_rotation_lerp_mod
		)
	if rat.offset_transform_position_ratio == rat_desired_offset_position:
		rat_desired_offset_position = Vector2.ZERO
		rat_lerp_mod = 1.5
	if snapped(rat.offset_transform_rotation,0.00000001) == snapped(rat_desired_rotation,0.00000001):
		rat_desired_rotation = 0.0
		rat_rotation_lerp_mod = 2.5

func _on_rat_click():
	#region Animation
	rat_desired_offset_position = Vector2(0.06 * rat_sign,-0.17)
	rat_desired_rotation = deg_to_rad(12.8 * rat_sign)
	if rat.offset_transform_rotation != 0.0:
		rat_lerp_mod = 5.0
		rat.offset_transform_rotation = rat_desired_rotation*0.3
	else:
		rat_lerp_mod = 2.5
	rat_rotation_lerp_mod = 1.56
	rat_sign *= -1
	#endregion
	
	var mult : float = 1.0
	
	if monitor.current_state == Monitor.MonitorState.RAT_CAM:
		mult += 0.5
	
	if friend_environment.friend != null:
		mult += 1.0
	
	GameLogic.increment_clicks(mult)


func _underking_event():
	monitor_static.visible = true
	friend_environment.scare_friend()
	MusicSingleton.play_track(MusicSingleton.Tracks.KING,5.0, 12.0)
	static_sfx.play()
	rat_run_away()
	
	await get_tree().create_timer(4.0).timeout
	lerp_vignette()
	voice_sfx.play()
	
	await get_tree().create_timer(8.0).timeout
	
	friend_environment.scare_friend_harder()
	
	game_background.spawn_rat_king()
	
	await game_background.tween.finished
	
	await get_tree().create_timer(21.0).timeout
	voice_sfx.stop()
	await get_tree().create_timer(2.0).timeout
	
	black_screen.visible = true
	
	MusicSingleton.stop()
	static_sfx.stop()
	voice_sfx.stop()
	monitor_static.visible = false
	game_background.despawn_rat_king()
	vignette = 0.0
	rat_anchor.position.x = 0.0
	friend_environment.unscare_friend_slightly()
	
	for child in $Monitor/MonitorScreen/Background/Shop/CodesTab/Label/ColorRect/ScrollContainer/VBoxContainer.get_children():
		if child.text == "UNDERKING":
			child.queue_free()
	
	await get_tree().create_timer(5.0).timeout
	
	black_screen.visible = false
	
	# HACK
	# this will fuck up if you start the underking even during this timer most likely
	# this will cause the friend to start walking about during the event which is not correct
	# this won't happen because underking event is one time thing, unless this is changed
	await get_tree().create_timer(1.5).timeout
	MusicSingleton.play_track(MusicSingleton.Tracks.BASE)
	friend_environment.unscare_friend()

func rat_run_away():
	var tween := get_tree().create_tween()
	tween.tween_property(rat_anchor,"position", Vector2(-750.0,rat_anchor.position.y),0.75)

func lerp_vignette():
	var tween := get_tree().create_tween()
	tween.tween_property(self,"vignette",1.0,12.0)
