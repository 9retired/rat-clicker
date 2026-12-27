extends Node

signal buy_code(code : StringName)
signal buy_friend

signal code_thug_start
signal code_king_start

enum ShopItem {
	CAM,
	CODE,
	FRIEND
}

const PRICES : Dictionary[ShopItem,int] = {
	ShopItem.CAM : 1500,
	ShopItem.FRIEND : 1500,
	ShopItem.CODE : 20000
}

var shop_request_methods : Dictionary[GameLogic.ShopItem,Callable] = {
	ShopItem.CAM : request_cam_upgrade,
	ShopItem.FRIEND : request_friend_upgrade,
	ShopItem.CODE : request_buy_code
}

const CODES : Array[StringName] = [ # codes can be max 12 characters
	"thug",
	"UNDERKING",
	"test1",
	"test2",
	"test3",
	"test4",
	"test5"
]

var codes_left : Array[StringName]

var clicks : int = 0

var money : int = 0
var money_per_click : int = 20000

var rat_cam_unlocked : bool = false
var friend_unlocked : bool = false

var seen_underking : bool = false

func _ready() -> void:
	codes_left.append_array(CODES)

func increment_clicks():
	clicks += 1
	
	money += money_per_click


func request_cam_upgrade(button : ShopButton):
	if money >= PRICES.get(ShopItem.CAM):
		money -= PRICES.get(ShopItem.CAM)
		rat_cam_unlocked = true
		button.buy()

func request_friend_upgrade(button : ShopButton):
	if money >= PRICES.get(ShopItem.FRIEND):
		money -= PRICES.get(ShopItem.FRIEND)
		friend_unlocked = true
		button.buy()
		buy_friend.emit()

func request_buy_code(button : ShopButton):
	if codes_left.is_empty():
		button.buy()
		return
	if money < PRICES.get(ShopItem.CODE):
		return
	var code = codes_left.pick_random()
	codes_left.erase(code)
	buy_code.emit(code)



func code_thug():
	code_thug_start.emit()

func code_underking():
	code_king_start.emit()
	seen_underking = true
