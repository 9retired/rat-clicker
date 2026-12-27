extends CharacterBody2D

class_name Friend

@onready var sprite : Sprite2D = $SpriteAnchor/Sprite2D
@onready var animator : AnimationPlayer = $AnimationPlayer

enum State {
	IDLE,
	WALKING,
	SPAWNING,
	SCARED
}
var current_state : State = State.IDLE

enum FacingDirection {
	SOUTH = 0,
	WEST = 1,
	EAST = 2,
	NORTH = 3
}
var current_facing_direction : FacingDirection = FacingDirection.SOUTH
const TOTAL_STEP_DURATION : float = 0.16
var step_duration : float = 0.0
var current_walk_duration : float = 0.0

var movement_limits : Vector4
var horizontal_limit_margin : float = 20.0
var vertical_limit_margin : float = 20.0

var in_bounds : bool = true
var last_frame_bounds_state : bool = false
var just_entered_bounds : bool = false
var can_change_direction : bool = false
var time_in_bounds : float = 0.0
var walking_direction : Vector2 = Vector2.ZERO

var time_in_idle : float = 0.0

const SPEED : float = 200.0

func _physics_process(delta: float) -> void:
	
	if in_bounds:
		time_in_bounds += delta
	else:
		time_in_bounds = 0.0
	
	if current_state == State.IDLE:
		time_in_idle += delta
	else:
		time_in_idle = 0.0
	
	if current_state == State.WALKING:
		current_walk_duration += delta
	else:
		current_walk_duration = 0.0
	last_frame_bounds_state = in_bounds
	ensure_in_bounds()
	just_entered_bounds = last_frame_bounds_state != in_bounds
	
	decide_facing_direction()
	match current_state:
		State.IDLE:
			velocity = Vector2.ZERO
			if randf() < 0.075 and time_in_idle >= 0.5:
				pick_random_direction()
				set_state(State.WALKING)
			move_and_slide()
		State.WALKING:
			walk_state(delta)
			velocity = walking_direction * SPEED
			if can_change_direction:
				if randf() < 0.9 and time_in_bounds <= 0.25:
					pick_random_direction()
				if randf() < 0.25 and time_in_bounds >= 0.5:
					pick_random_direction()
			move_and_slide()
		State.SPAWNING:
			pass
		State.SCARED:
			velocity = Vector2.ZERO

#region bounds checks
func ensure_in_bounds():
	if in_bounds == true:
		in_bounds_check()
	else:
		out_bounds_check()

func in_bounds_check():
	if position.x <= movement_limits.x + (sign(movement_limits.x) * horizontal_limit_margin):
		in_bounds = false
		walking_direction = Vector2(1.0,0.0)
	elif position.x >= movement_limits.y + (sign(movement_limits.y) * horizontal_limit_margin):
		in_bounds = false
		walking_direction = Vector2(-1.0,0.0)
	elif position.y <= movement_limits.z + (sign(movement_limits.z) * vertical_limit_margin):
		in_bounds = false
		walking_direction = Vector2(0.0,1.0)
	elif position.y >= movement_limits.w + (sign(movement_limits.w) * vertical_limit_margin):
		in_bounds = false
		walking_direction = Vector2(0.0,-1.0)

func out_bounds_check():
	if position.x <= movement_limits.x:
		in_bounds = false
		walking_direction = Vector2(1.0,0.0)
	elif position.x >= movement_limits.y:
		in_bounds = false
		walking_direction = Vector2(-1.0,0.0)
	elif position.y <= movement_limits.z:
		in_bounds = false
		walking_direction = Vector2(0.0,1.0)
	elif position.y >= movement_limits.w:
		in_bounds = false
		walking_direction = Vector2(0.0,-1.0)
	else:
		in_bounds = true
#endregion

func decide_facing_direction():
	if walking_direction.x > 0.0:
		current_facing_direction = FacingDirection.EAST
	elif walking_direction.x < 0.0:
		current_facing_direction = FacingDirection.WEST
	elif walking_direction.y > 0.0:
		current_facing_direction = FacingDirection.SOUTH
	elif walking_direction.y < 0.0:
		current_facing_direction = FacingDirection.NORTH
	

func setup(new_limits:Vector4):
	movement_limits = new_limits
	set_state(State.SPAWNING)

func set_state(state : State):
	if state == current_state:
		return
	
	current_state = state
	
	match state:
		State.IDLE:
			animator.play("RESET")
			sprite.frame_coords.x = 0
		State.WALKING:
			animator.play("RESET")
			sprite.frame_coords.x = 1
		State.SPAWNING:
			sprite.frame = 0
			animator.play("spawn")
		State.SCARED:
			sprite.frame = 12

func spawning_finished():
	set_state(State.IDLE)

func walk_state(delta):
	if current_state != State.WALKING:
		return
	step_duration += delta
	if step_duration >= TOTAL_STEP_DURATION:
		can_change_direction = true
		step_duration = 0.0
		if sprite.frame_coords.x == 3:
			sprite.frame_coords.x = 0
		else:
			sprite.frame_coords.x += 1
		
		if randf() < 0.1 and time_in_bounds >= 1.0:
			set_state(State.IDLE)
	else:
		can_change_direction = false
	
	sprite.frame_coords.y = current_facing_direction


func pick_random_direction():
	if in_bounds == false:
		return
	walking_direction = Vector2.ZERO
	if randf() < 0.65:
		walking_direction.x = MathHelper.rand_sign()
	else:
		walking_direction.y = MathHelper.rand_sign()

func pick_random_perpendicular_direction():
	walking_direction = Vector2.ZERO
	walking_direction.x = MathHelper.rand_sign()
