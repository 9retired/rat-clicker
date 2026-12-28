extends Control

@onready var sfx = $AudioStreamPlayer

@onready var blegh1 = preload("res://music/blegh.mp3")
@onready var blegh2 = preload("res://music/blegh2.mp3")
@onready var blegh3 = preload("res://music/blegh3.mp3")

var times_puked : int = 0

func _ready() -> void:
	visible = false
	GameLogic.code_puker_start.connect(_on_puker_code_start)

func _on_puker_code_start():
	visible = true
	
	match times_puked:
		0:
			sfx.stream = blegh1
		1:
			sfx.stream = blegh2
		_:
			sfx.stream = blegh3
	times_puked += 1
	
	if times_puked > 3:
		times_puked = 0
	
	sfx.play()
	
	var resume_time : float = MusicSingleton.current_track.get_playback_position()
	MusicSingleton.stop()
	
	await sfx.finished
	visible = false
	
	MusicSingleton.play_track(MusicSingleton.Tracks.BASE,0.0,0.0,resume_time)
