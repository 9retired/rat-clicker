extends ColorRect

@onready var invalid_alert : ColorRect = $CodeInvalidAlert
@onready var code_input : LineEdit = $CodeInput
@onready var submit_button : Button = $SubmitButton

const CODES : Array[StringName] = [
	"thug",
	
]

func _ready() -> void:
	submit_button.connect("pressed",_on_submit_button_pressed)

func _on_submit_button_pressed():
	if invalid_alert.visible == true:
		return
	var input : String = code_input.text
	for code in CODES:
		if input == code:
			call("code_"+code)
			code_input.text = ""
			return
	
	code_input.text = ""
	alert_invalid()

func alert_invalid():
	invalid_alert.visible = true
	await get_tree().create_timer(0.5).timeout
	invalid_alert.visible = false

func code_thug():
	pass
