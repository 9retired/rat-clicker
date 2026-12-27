extends Object
class_name MathHelper

static func rand_sign() -> int:
	var rand = (randi() % 2 * 2) - 1
	return rand
