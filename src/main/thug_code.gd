extends Control

@onready var label = $ColorRect/Label
@onready var animation_player := $ColorRect/AnimationPlayer

@onready var rat : TextureRect = $ColorRect/TextureRect

var stream : AudioStreamMP3
var loop_length : float

var closeable : bool = false

var last_beat : int = 0

var resume_time : float = 0.0

func _ready() -> void:
	animation_player.play("RESET")
	GameLogic.code_thug_start.connect(_start)
	visible = false
	
	stream = MusicSingleton.thug_beat.stream
	#_start()

func _start():
	rat.visible = false
	label.visible = false
	print("started")
	visible = true
	resume_time = MusicSingleton.current_track.get_playback_position()
	MusicSingleton.play_track(MusicSingleton.Tracks.THUG)
	
	while rat.flip_h == true:
		flip_rat()
	
	await get_tree().create_timer(10.0).timeout
	
	closeable = true
	label.visible = true
	await MusicSingleton.current_track.finished
	end_event()

func _physics_process(_delta: float) -> void:
	if visible == false:
		return
	var song_data = BpmClockMath.bar_beat_at_time(
		MusicSingleton.current_track.get_playback_position(),
		MusicSingleton.current_track.stream.bpm
	)
	music_animation(song_data)
	
	print(song_data)
	
	
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and closeable == true:
		end_event()

func end_event():
	if visible == false:
		return
	visible = false
	MusicSingleton.play_track(MusicSingleton.Tracks.BASE,0.0,0.0,resume_time)
	resume_time = 0.0

func music_animation(song_data : Dictionary):
	var beat : int = song_data.get("beat")
	var bar : int = song_data.get("bar")
	var phase : float = song_data.get("beat_phase")
	
	if bar == 1 and beat <= 2:
		if (phase <= 0.25) or (phase >= 0.5 and phase <= 0.75):
			rat.visible = false
		else:
			rat.visible = true
		
		if beat == 1:
			rat.offset_transform_scale = Vector2(0.2,0.2)
			if phase >= 0.5:
				rat.offset_transform_scale = Vector2(0.4,0.4)
		elif beat == 2:
			rat.offset_transform_scale = Vector2(0.6,0.6)
			if phase >= 0.5:
				rat.offset_transform_scale = Vector2(0.8,0.8)
		else:
			rat.offset_transform_scale = Vector2(1.0,1.0)
		
	else:
		rat.visible = true
		rat.offset_transform_scale = Vector2(1.0,1.0)
	
	
	
	
	if last_beat == beat:
		return
	
	
	if bar > 1:
		if beat == 1:
			flip_rat()
			if bar % 2 == 0:
				animation_player.play("dance_v")
			else:
				animation_player.play("dance_v")
	if beat == 4:
		animation_player.play("tense")
	
	
	last_beat = beat

func flip_rat():
	match rat.flip_h:
		false:
			rat.flip_h = true
			rat.offset_transform_position.x = -255.0
		true:
			rat.flip_h = false
			rat.offset_transform_position.x = 255.0
