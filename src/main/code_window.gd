extends ColorRect

@onready var invalid_alert : ColorRect = $CodeInvalidAlert
@onready var code_input : LineEdit = $CodeInput
@onready var submit_button : Button = $SubmitButton
@onready var codes_used_label : Label = $CodesUsed

var codes_used : Array[StringName]

func _ready() -> void:
	submit_button.connect("pressed",_on_submit_button_pressed)
	update_codes_used()

func _on_submit_button_pressed():
	if GameLogic.is_suave_event_happening:
		return
	if GameLogic.underking_active:
		return
	if invalid_alert.visible == true:
		return
	var input : String = code_input.text
	for code in GameLogic.CODES:
		if input == "UNDERKING" and GameLogic.seen_underking == true:
			break
		if input == code:
			GameLogic.call("code_"+code.to_lower())
			if !codes_used.has(code):
				codes_used.append(code)
			clear()
			return
	clear()
	alert_invalid()

func clear():
	code_input.text = ""
	code_input.deselect()
	update_codes_used()

func alert_invalid():
	invalid_alert.visible = true
	await get_tree().create_timer(0.5).timeout
	invalid_alert.visible = false

func update_codes_used():
	codes_used_label.text = (
		"CODES USED "
		+ str(codes_used.size() - int(GameLogic.seen_underking))
		+ "/"
		+ str(GameLogic.CODES.size() - int(GameLogic.seen_underking)))
