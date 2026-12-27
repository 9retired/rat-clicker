extends RefCounted
class_name BpmClockMath

static func bar_beat_at_time(time_sec: float, bpm: float, beats_per_bar: int = 4) -> Dictionary:
	var beat_sec := 60.0 / maxf(1.0, bpm)
	var total_beats := maxf(0.0, time_sec) / beat_sec
	var beat_idx := int(floor(total_beats))
	var bpb := maxi(1, beats_per_bar)
	return {
		"bar": (beat_idx / bpb) + 1,
		"beat": (beat_idx % bpb) + 1,
		"beat_phase": total_beats - float(beat_idx),
	}
