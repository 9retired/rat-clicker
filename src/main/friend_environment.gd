extends Node2D

class_name FriendEnvironment

@onready var friend_scene : PackedScene = preload("res://src/friend/friend.tscn")

@onready var limit_left: Node2D = $LimitLeft
@onready var limit_right: Node2D = $LimitRight

var friend : Friend

var limits : Vector4

func _ready() -> void:
	limits = Vector4(
		limit_left.position.x,limit_right.position.x,
		limit_left.position.y,limit_right.position.y)
	GameLogic.buy_friend.connect(create_friend)
	visible = true

func scare_friend():
	if friend == null:
		return
	friend.set_state(Friend.State.SCARED)

func scare_friend_harder():
	if friend == null:
		return
	friend.animator.play("scared")

func unscare_friend_slightly():
	if friend == null:
		return
	friend.animator.stop()

func unscare_friend():
	if friend == null:
		return
	friend.set_state(Friend.State.IDLE)


func create_friend():
	var f : Friend = friend_scene.instantiate()
	f.visible = false
	add_child(f)
	f.position.x = -50.0
	f.visible = true
	f.setup(limits)
	
	friend = f
	
	# make sure x is -50.0
