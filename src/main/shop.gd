extends ColorRect

@onready var tab_bar : TabBar = $TabBar

@onready var apps_tab : Control = $AppsTab
@onready var upgrades_tab : Control = $UpgradesTab
@onready var codes_tab : Control = $CodesTab
@onready var options_tab : Control = $OptionsTab

func _ready() -> void:
	tab_bar.current_tab = 0
	apps_tab.visible = true
	upgrades_tab.visible = false
	codes_tab.visible = false
	tab_bar.connect("tab_changed",_on_tab_changed)

func _physics_process(_delta: float) -> void:
	$UpgradesTab/Label.text = str(GameLogic.money_per_click)+"$ per click"

func _on_tab_changed(tab : int):
	apps_tab.visible = tab == 0
	upgrades_tab.visible = tab == 1
	codes_tab.visible = tab == 2
	options_tab.visible = tab == 3
