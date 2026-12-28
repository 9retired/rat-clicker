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

@onready var suave_rat : TextureRect = $Background/Suave
@onready var suave_button : Button = $Background/Suave/StartEventButton
@onready var suave_notes_1 : TextureRect = $Background/Suave/Notes1
@onready var suave_notes_2 : TextureRect = $Background/Suave/Notes2
@onready var suave_animator : AnimationPlayer = $Background/Suave/AnimationPlayer

@onready var keyboard : TextureRect = $Background/Keyboard

var rat_desired_offset_position : Vector2 = Vector2.ZERO
var rat_desired_rotation : float = 0.0
var rat_rotation_lerp_mod : float = 1.0
var rat_lerp_mod : float = 1.0
var rat_sign : int = 1

var vignette : float = 0.0

var rat_being_held : bool = false

var last_mouse_velocity : float = 0.0
var mouse_velocity : float = 0.0

#func _input(event: InputEvent) -> void:
	#if event is not InputEventMouseMotion:
		#return
	#mouse_velocity = event.velocity.length()

func _ready() -> void:
	rat_button.connect("pressed", _on_rat_click)
	rat_button.connect("button_down", _on_rat_hold_begin)
	rat_button.connect("button_up", _on_rat_hold_end)
	
	GameLogic.connect("code_unlock_suave", _on_suave_unlock)
	suave_button.connect("pressed", _suave_rat_event)
	
	GameLogic.connect("code_unlock_keyboard", _on_keyboard_unlock)
	
	GameLogic.code_king_start.connect(_underking_event)
	
	MusicSingleton.play_track(MusicSingleton.Tracks.BASE)
	black_screen.visible = false
	
	suave_rat.visible = false
	suave_notes_1.visible = false
	suave_notes_2.visible = false
	
	keyboard.visible = false
	
	rat_anchor.visible = true

func _physics_process(delta: float) -> void:
	
	mouse_velocity = Input.get_last_mouse_velocity().length()
	
	RenderingServer.global_shader_parameter_set("vignette_power",vignette)
	
	if rat_being_held:
		_on_rat_hold(delta)
	else:
		lerp_rat_offsets(delta)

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
		mult += 1.0
	
	if friend_environment.friend != null:
		mult += 1.0
	
	GameLogic.increment_clicks(mult)

func _on_rat_hold_begin():
	if GameLogic.rat_hold_unlocked == false:
		return
	rat_being_held = true

func _on_rat_hold_end():
	rat_being_held = false
	#rat.offset_transform_position_ratio = Vector2.ZERO

func _on_rat_hold(delta : float):
	
	if mouse_velocity <= 240.0:
		return
	
	var v : Vector2 = Input.get_last_mouse_velocity().normalized()
	
	#v.y *= 0.5
	
	print(v)
	
	if v.length() != 0.0:
		rat.offset_transform_position_ratio = rat.offset_transform_position_ratio.lerp(
			v * 0.1, 
			delta * mouse_velocity * 0.001
			)
	
	var mult : float = 0.0
	mult += mouse_velocity * 0.0001
	
	if monitor.current_state == Monitor.MonitorState.RAT_CAM:
		mult += 0.2
	
	if friend_environment.friend != null:
		mult += 0.2
	
	GameLogic.increment_clicks(mult)

func _on_keyboard_unlock():
	keyboard.visible = true

func _on_suave_unlock():
	suave_rat.visible = true

func _suave_rat_event():
	if GameLogic.underking_active:
		return
	if GameLogic.is_suave_event_happening:
		return
	GameLogic.is_suave_event_happening = true
	
	var resume_time : float = MusicSingleton.current_track.get_playback_position()
	
	MusicSingleton.play_track(MusicSingleton.Tracks.SUAVE)
	suave_animator.play("suave")
	
	await MusicSingleton.current_track.finished
	
	GameLogic.is_suave_event_happening = false
	suave_animator.stop()
	
	suave_notes_1.visible = false
	suave_notes_2.visible = false
	
	print(resume_time)
	MusicSingleton.play_track(MusicSingleton.Tracks.BASE,0.0,0.0,resume_time)

func _underking_event():
	GameLogic.underking_active = true
	suave_rat.visible = false
	keyboard.visible = false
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
	suave_rat.visible = GameLogic.suave_rat_unlocked
	keyboard.visible = GameLogic.keyboard_unlocked
	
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
	GameLogic.underking_active = false

func rat_run_away():
	var tween := get_tree().create_tween()
	tween.tween_property(rat_anchor,"position", Vector2(-1250.0,rat_anchor.position.y),0.75)

func lerp_vignette():
	var tween := get_tree().create_tween()
	tween.tween_property(self,"vignette",1.0,12.0)
