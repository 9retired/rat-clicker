extends Node

@onready var base_theme : AudioStreamPlayer = $Basic
@onready var thug_beat : AudioStreamPlayer = $ThugBeat
@onready var king_theme : AudioStreamPlayer = $KingTheme

enum Tracks {
	BASE,
	THUG,
	KING
}

var current_track : AudioStreamPlayer


func play_track(track : Tracks,fade_in : float = 0.0, delay : float = 0.0):
	if current_track != null:
		if current_track.playing:
			current_track.stop()
	match track:
		Tracks.BASE:
			current_track = base_theme
		Tracks.THUG:
			current_track = thug_beat
		Tracks.KING:
			current_track = king_theme
	
	current_track.volume_linear = 1.0
	
	if delay >= 0.0:
		delay_track_play(fade_in,delay)
		return
	
	if fade_in != 0.0:
		current_track.volume_linear = 0.0
		var tween : Tween = get_tree().create_tween()
		tween.tween_property(current_track,"volume_linear",1.0,fade_in)
	current_track.play()

func delay_track_play(fade_in : float, delay : float):
	await get_tree().create_timer(delay).timeout
	if fade_in != 0.0:
		current_track.volume_linear = 0.0
		var tween : Tween = get_tree().create_tween()
		tween.tween_property(current_track,"volume_linear",1.0,fade_in)
	current_track.play()

func stop():
	if current_track != null:
		if current_track.playing:
			current_track.stop()
