extends Control

@onready var click_label : Label = $TopBar/Clicks
@onready var money_label : Label = $TopBar/Money

func _physics_process(_delta: float) -> void:
	click_label.text = str(GameLogic.clicks)+"c"
	money_label.text = str(GameLogic.money)+"$"
