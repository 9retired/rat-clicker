extends Control

@onready var label = $ColorRect/Label
@onready var animation_player := $ColorRect/AnimationPlayer

@onready var rat : TextureRect = $ColorRect/TextureRect

var stream : AudioStreamMP3
var loop_length : float

var closeable : bool = false

var last_beat : int = 0

func _ready() -> void:
	animation_player.play("RESET")
	GameLogic.code_thug_start.connect(_start)
	visible = false
	
	stream = MusicSingleton.thug_beat.stream
	@warning_ignore("integer_division")
	loop_length = (60.0 / stream.bpm) * stream.bar_beats * (stream.beat_count/stream.bar_beats)
	
	#_start()

func _start():
	label.visible = false
	print("started")
	visible = true
	MusicSingleton.play_track(MusicSingleton.Tracks.THUG)
	
	await get_tree().create_timer(10.0).timeout
	
	closeable = true
	label.visible = true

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
		visible = false
		MusicSingleton.play_track(MusicSingleton.Tracks.BASE)


func music_animation(song_data : Dictionary):
	var beat : int = song_data.get("beat")
	var bar : int = song_data.get("bar")
	if last_beat == beat:
		return
	
	if bar > 1:
		if beat == 1:
			flip_rat()
			if bar % 2 == 0:
				animation_player.play("dance_v")
			else:
				animation_player.play("dance_v")
	
	
	last_beat = beat

func flip_rat():
	match rat.flip_h:
		false:
			rat.flip_h = true
			rat.offset_transform_position.x = -255.0
		true:
			rat.flip_h = false
			rat.offset_transform_position.x = 255.0
