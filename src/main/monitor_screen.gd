extends Control

@onready var click_label : Label = $TopBar/Clicks
@onready var money_label : Label = $TopBar/Money
@onready var home_button : Button = $TopBar/HomeButton

@onready var rat_cam : SubViewportContainer = $Background/RatCam
@onready var code_window : ColorRect = $Background/CodeWindow
@onready var desktop_icons : Control = $Background/DesktopIcons

enum MonitorState {
	IDLE,
	RAT_CAM,
	CODE_WINDOW
}

var current_state : MonitorState = MonitorState.CODE_WINDOW

func _ready() -> void:
	home_button.connect("pressed",_on_home_button_pressed)

func _on_home_button_pressed():
	current_state = MonitorState.IDLE

func _physics_process(_delta: float) -> void:
	click_label.text = str(GameLogic.clicks)+"c"
	money_label.text = str(GameLogic.money)+"$"
	
	desktop_icons.visible = current_state == MonitorState.IDLE
	rat_cam.visible = current_state == MonitorState.RAT_CAM
	code_window.visible = current_state == MonitorState.CODE_WINDOW
