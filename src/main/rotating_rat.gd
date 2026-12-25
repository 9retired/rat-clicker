extends MeshInstance3D

var timer : Timer

var rotation_angle : Vector3 = Vector3(0.0,0.4,0.0)

func _ready() -> void:
	timer = Timer.new()
	timer.one_shot = true
	timer.connect("timeout",_on_timer_timeout)
	add_child(timer)
	_on_timer_timeout()

func _on_timer_timeout():
	timer.start(randf_range(0.5,2.0))
	
	@warning_ignore("shadowed_global_identifier")
	var min : float = 1.0
	@warning_ignore("shadowed_global_identifier")
	var max : float = 2.0
	rotation_angle = Vector3(
		randf_range(min,max), # X
		randf_range(min,max), # Y
		randf_range(min,max)  # Z
		)



func _physics_process(delta: float) -> void:
	rotation += rotation_angle * delta
