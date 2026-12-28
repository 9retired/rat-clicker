extends Node

signal buy_code(code : StringName)
signal buy_friend

signal code_thug_start
signal code_king_start
signal code_unlock_suave
signal code_unlock_keyboard
signal code_puker_start

enum ShopItem {
	CAM,
	FRIEND,
	CODE,
	PLUS_ONE_CLICK,
	PLUS_25_CLICKS,
	PLUS_1K_CLICKS,
	PLUS_10K_CLICKS,
	RAT_HOLD
}

const PRICES : Dictionary[ShopItem,int] = {
	ShopItem.CAM : 50000,
	ShopItem.FRIEND : 50000,
	ShopItem.CODE : 1000000000,
	ShopItem.PLUS_ONE_CLICK : 250,
	ShopItem.PLUS_25_CLICKS : 5500,
	ShopItem.PLUS_1K_CLICKS : 215000,
	ShopItem.PLUS_10K_CLICKS : 2000000,
	ShopItem.RAT_HOLD : 500000
}

var shop_request_methods : Dictionary[GameLogic.ShopItem,Callable] = {
	ShopItem.CAM : request_cam_upgrade,
	ShopItem.FRIEND : request_friend_upgrade,
	ShopItem.CODE : request_buy_code,
	ShopItem.PLUS_ONE_CLICK : request_buy_plus_one_click,
	ShopItem.PLUS_25_CLICKS : request_buy_plus_25_clicks,
	ShopItem.PLUS_1K_CLICKS : request_buy_plus_1K_clicks,
	ShopItem.PLUS_10K_CLICKS : request_buy_plus_10K_clicks,
	ShopItem.RAT_HOLD : request_buy_rat_hold
}

const CODES : Array[StringName] = [ # codes can be max 12 characters
	"thug",
	"UNDERKING",
	"suave",
	"keyboard",
	"puker"
]

var codes_left : Array[StringName]

var clicks : int = 0

var money : int = 0
var money_per_click : int = 2000000000 # 2 is starting value

var rat_cam_unlocked : bool = false
var friend_unlocked : bool = false
var rat_hold_unlocked : bool = false
var suave_rat_unlocked : bool = false

var is_suave_event_happening : bool = false

var underking_active : bool = false
var seen_underking : bool = false

var keyboard_unlocked : bool = false

func _ready() -> void:
	codes_left.append_array(CODES)

func increment_clicks(money_mult : float):
	clicks += 1
	if money_mult < 1.0:
		money_mult = 1.0
	money += int(ceil(float(money_per_click) * money_mult))

func click_add_money(new_money : int):
	clicks += 1
	
	money += new_money

#region purchaces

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
	money -= PRICES.get(ShopItem.CODE)
	var code = codes_left.pick_random()
	codes_left.erase(code)
	buy_code.emit(code)

func request_buy_plus_one_click(_button : ShopButton):
	if money < PRICES.get(ShopItem.PLUS_ONE_CLICK):
		return
	money -= PRICES.get(ShopItem.PLUS_ONE_CLICK)
	
	money_per_click += 1

func request_buy_plus_25_clicks(_button : ShopButton):
	if money < PRICES.get(ShopItem.PLUS_25_CLICKS):
		return
	money -= PRICES.get(ShopItem.PLUS_25_CLICKS)
	
	money_per_click += 25

func request_buy_plus_1K_clicks(_button : ShopButton):
	if money < PRICES.get(ShopItem.PLUS_1K_CLICKS):
		return
	money -= PRICES.get(ShopItem.PLUS_1K_CLICKS)
	
	money_per_click += 1000

func request_buy_plus_10K_clicks(_button : ShopButton):
	if money < PRICES.get(ShopItem.PLUS_10K_CLICKS):
		return
	money -= PRICES.get(ShopItem.PLUS_10K_CLICKS)
	
	money_per_click += 10000

func request_buy_rat_hold(button : ShopButton):
	if money < PRICES.get(ShopItem.RAT_HOLD):
		return
	money -= PRICES.get(ShopItem.RAT_HOLD)
	
	rat_hold_unlocked = true
	button.buy()

#endregion

func code_thug():
	code_thug_start.emit()

func code_underking():
	code_king_start.emit()
	seen_underking = true

func code_suave():
	if suave_rat_unlocked:
		return
	suave_rat_unlocked = true
	code_unlock_suave.emit()

func code_keyboard():
	if keyboard_unlocked:
		return
	keyboard_unlocked = true
	code_unlock_keyboard.emit()

func code_puker():
	code_puker_start.emit()
