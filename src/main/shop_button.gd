extends Button
class_name ShopButton

@export var item : GameLogic.ShopItem
@export var bought_text : StringName = "BOUGHT!"

func _pressed() -> void:
	if GameLogic.money >= GameLogic.PRICES.get(item):
		GameLogic.shop_request_methods.get(item).call(self)

func buy():
	disabled = true
	text = bought_text
