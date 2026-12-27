extends Button
class_name ShopButton

@export var item : GameLogic.ShopItem
@export var bought_text : StringName = "BOUGHT!"

@export var custom_label_text_addition : StringName = ""
@onready var label = $Label

func _ready() -> void:
	label.text = str(GameLogic.PRICES.get(item))+"$"+custom_label_text_addition

func _pressed() -> void:
	if GameLogic.money >= GameLogic.PRICES.get(item):
		GameLogic.shop_request_methods.get(item).call(self)

func buy():
	disabled = true
	text = bought_text
