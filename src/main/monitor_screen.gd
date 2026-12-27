extends Control

class_name Monitor

@onready var click_label : Label = $TopBar/SelectionAnchor/Clicks
@onready var money_label : Label = $TopBar/SelectionAnchor/Money
@onready var home_button : Button = $TopBar/SelectionAnchor/HomeButton

@onready var rat_cam : SubViewportContainer = $Background/RatCam
@onready var shop_window : ColorRect = $Background/Shop
@onready var code_window : ColorRect = $Background/CodeWindow
@onready var desktop_icons : Control = $Background/DesktopIcons

@onready var d_shop : Button = $Background/DesktopIcons/HBoxContainer/VBoxContainer/Shop
@onready var d_code : Button = $Background/DesktopIcons/HBoxContainer/VBoxContainer/Code
@onready var d_rat_cam : Button = $Background/DesktopIcons/HBoxContainer/VBoxContainer/RatCam

enum MonitorState {
	IDLE,
	SHOP,
	CODE_WINDOW,
	RAT_CAM,
}

var current_state : MonitorState = MonitorState.IDLE

func _ready() -> void:
	home_button.connect("pressed",_on_home_button_pressed)
	
	d_shop.connect("pressed",_on_shop_pressed)
	d_code.connect("pressed",_on_code_pressed)
	d_rat_cam.connect("pressed",_on_rat_cam_pressed)

func _on_home_button_pressed():
	current_state = MonitorState.IDLE

func _on_shop_pressed():
	current_state = MonitorState.SHOP

func _on_code_pressed():
	current_state = MonitorState.CODE_WINDOW

func _on_rat_cam_pressed():
	current_state = MonitorState.RAT_CAM

func _physics_process(_delta: float) -> void:
	click_label.text = str(GameLogic.clicks)+"c"
	money_label.text = str(GameLogic.money)+"$"
	
	desktop_icons.visible = current_state == MonitorState.IDLE
	shop_window.visible = current_state == MonitorState.SHOP
	code_window.visible = current_state == MonitorState.CODE_WINDOW
	rat_cam.visible = current_state == MonitorState.RAT_CAM
	
	d_rat_cam.visible = GameLogic.rat_cam_unlocked
